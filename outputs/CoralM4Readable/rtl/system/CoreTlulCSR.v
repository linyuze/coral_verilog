// Coral M4 · CoreTlulCSR
// 原始实现  hdl/chisel/src/coralnpu/CoreTlulCSR.scala
// 主机 TL-UL A → 寄存器译码 ┬ 启动、时钟和复位
//                         ├ 内核状态快照
//                         └ 调试请求与应答队列 → 读回选择 → D
module CoreTlulCSR (
  input  wire            clock,
  input  wire            reset,

  // tl_a
  output wire            io_tl_a_ready,
  input  wire            io_tl_a_valid,
  input  wire [2:0]      io_tl_a_bits_opcode,
  input  wire [3:0]      io_tl_a_bits_size,
  input  wire [6:0]      io_tl_a_bits_source,
  input  wire [11:0]     io_tl_a_bits_address,
  input  wire [15:0]     io_tl_a_bits_mask,
  input  wire [127:0]    io_tl_a_bits_data,

  // tl_d
  input  wire            io_tl_d_ready,
  output wire            io_tl_d_valid,
  output wire [2:0]      io_tl_d_bits_opcode,
  output wire [3:0]      io_tl_d_bits_size,
  output wire [6:0]      io_tl_d_bits_source,
  output wire [127:0]    io_tl_d_bits_data,
  output wire            io_tl_d_bits_error,
  output wire            io_reset,
  output wire            io_cg,
  output wire [31:0]     io_pcStart,
  input  wire [31:0]     io_bootAddr,
  input  wire            io_halted,
  input  wire            io_fault,
  input  wire [31:0]     io_coralnpu_csr_value_0,
  input  wire [31:0]     io_coralnpu_csr_value_1,
  input  wire [31:0]     io_coralnpu_csr_value_2,
  input  wire [31:0]     io_coralnpu_csr_value_3,
  input  wire [31:0]     io_coralnpu_csr_value_4,
  input  wire [31:0]     io_coralnpu_csr_value_5,
  input  wire [31:0]     io_coralnpu_csr_value_6,
  input  wire [31:0]     io_coralnpu_csr_value_7,
  input  wire [31:0]     io_coralnpu_csr_value_8,

  // debug
  input  wire            io_debug_req_ready,
  output wire            io_debug_req_valid,
  output wire [31:0]     io_debug_req_bits_address,
  output wire [31:0]     io_debug_req_bits_data,
  output wire [1:0]      io_debug_req_bits_op,
  output wire            io_debug_rsp_ready,
  input  wire            io_debug_rsp_valid,
  input  wire [31:0]     io_debug_rsp_bits_data,
  input  wire [1:0]      io_debug_rsp_bits_op
);

  // ① D 通道只有一级。空闲或者上一个应答被接收时可以更新。
  reg pending;
  assign io_tl_d_valid = pending;
  assign io_tl_a_ready = !pending || io_tl_d_ready;
  wire accept = io_tl_a_valid && io_tl_a_ready;
  wire get = io_tl_a_bits_opcode == 4;
  wire put = accept && (io_tl_a_bits_opcode == 0 || io_tl_a_bits_opcode == 1);
  wire [11:0] addr = io_tl_a_bits_address;
  wire [7:0] row = addr[11:4];
  wire [15:0] mask = io_tl_a_bits_mask;
  wire [31:0] word0 = io_tl_a_bits_data[31:0];
  wire [31:0] word1 = io_tl_a_bits_data[63:32];
  wire [31:0] word2 = io_tl_a_bits_data[95:64];

  // ② 单字写按精确地址选寄存器。宽写可同时选多个字，但不能触及起始地址前的字节。
  wire wide = io_tl_a_bits_size > 2;
  wire aligned = addr[1:0] == 0;
  wire [15:0] before_start = (16'd1 << addr[3:0]) - 1'b1;
  wire legal_mask = aligned && !(|(mask & before_start));
  wire [3:0] lanes = {|mask[15:12], |mask[11:8], |mask[7:4], |mask[3:0]};
  wire hit_control = wide ? legal_mask && row == 8'h00 && lanes[0] : addr == 12'h000;
  wire hit_pc      = wide ? legal_mask && row == 8'h00 && lanes[1] : addr == 12'h004;
  wire hit_address = wide ? legal_mask && row == 8'h80 && lanes[0] : addr == 12'h800;
  wire hit_data    = wide ? legal_mask && row == 8'h80 && lanes[1] : addr == 12'h804;
  wire hit_op      = wide ? legal_mask && row == 8'h80 && lanes[2] : addr == 12'h808;
  wire hit_ack     = wide ? legal_mask && row == 8'h81 && lanes[1] : addr == 12'h814;
  wire writable = hit_control || hit_pc || hit_address || hit_data || hit_op || hit_ack;
  wire readable = aligned && (addr <= 12'h008 ||
                  (addr >= 12'h100 && addr <= 12'h120) ||
                  (addr >= 12'h800 && addr <= 12'h814));

  // ③ 复位后第一拍优先采样启动地址，此前输出端直接使用引脚值。
  reg [31:0] control, start_pc, status;
  reg capture_boot;
  assign io_reset = control[0];
  assign io_cg = control[1];
  assign io_pcStart = capture_boot ? io_bootAddr : start_pc;

  always @(posedge clock or posedge reset) begin
    if (reset) control <= 32'd3;
    else if (put && hit_control) control <= word0;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) capture_boot <= 1'b1;
    else capture_boot <= 1'b0;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) status <= 0;
    else status <= {30'b0, io_fault, io_halted};
  end


  always @(posedge clock or posedge reset) begin
    if (reset) start_pc <= 0;
    else if (capture_boot) start_pc <= io_bootAddr;
    else if (put && hit_pc) start_pc <= word1;
  end

  // ④ 调试邮箱。多字写入时，零操作码只更新参数。单独写操作码仍发一个脉冲。
  reg [31:0] debug_address, debug_data;
  reg [1:0] debug_op;
  reg request_pulse;
  wire op_with_other_words = wide && (lanes[3] || lanes[1] || lanes[0]);
  wire launch = put && hit_op && io_debug_req_ready && (!op_with_other_words || word2 != 0);
  assign io_debug_req_valid = request_pulse;
  assign io_debug_req_bits_address = debug_address;
  assign io_debug_req_bits_data = debug_data;
  assign io_debug_req_bits_op = debug_op == 3 ? 0 : debug_op;

  always @(posedge clock or posedge reset) begin
    if (reset) debug_address <= 0;
    else if (put && hit_address) debug_address <= word0;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) debug_data <= 0;
    else if (put && hit_data) debug_data <= word1;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) debug_op <= 0;
    else debug_op <= launch ? word2[1:0] : 2'd0;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) request_pulse <= 0;
    else request_pulse <= launch;
  end


  // 读调试响应不出队，软件通过写 0x814 确认。多字写时该字需为零。
  wire ack_with_other_words = wide && (lanes[3] || lanes[2] || lanes[0]);
  wire acknowledge = put && hit_ack && (!ack_with_other_words || word1 == 0);
  wire response_valid;
  wire [1:0] response_op;
  wire [31:0] response_data;
  Queue1_DebugModuleRspIO rsp_queue (
    .clock(clock), .reset(reset),
    .io_enq_ready(io_debug_rsp_ready), .io_enq_valid(io_debug_rsp_valid),
    .io_enq_bits_data(io_debug_rsp_bits_data), .io_enq_bits_op(io_debug_rsp_bits_op),
    .io_deq_ready(acknowledge), .io_deq_valid(response_valid),
    .io_deq_bits_data(response_data), .io_deq_bits_op(response_op)
  );

  // ⑤ 一行 16 字节。拼接顺序从高地址到低地址，未映射位补零。
  reg [127:0] read_line;
  always @* begin
    case (row)
      8'h00: read_line = {32'b0, status, start_pc, control};
      8'h10: read_line = {io_coralnpu_csr_value_3, io_coralnpu_csr_value_2,
                          io_coralnpu_csr_value_1, io_coralnpu_csr_value_0};
      8'h11: read_line = {io_coralnpu_csr_value_7, io_coralnpu_csr_value_6,
                          io_coralnpu_csr_value_5, io_coralnpu_csr_value_4};
      8'h12: read_line = {96'b0, io_coralnpu_csr_value_8};
      8'h80: read_line = {response_data, 30'b0, debug_op, debug_data, debug_address};
      8'h81: read_line = {64'b0, 30'b0, response_valid, io_debug_req_ready, 30'b0, response_op};
      default: read_line = 0;
    endcase
  end

  // ⑥ 返回寄存器共享同一使能，反压期间所有字段保持。
  reg [2:0] opcode_q;
  reg [3:0] size_q;
  reg [6:0] source_q;
  reg [127:0] data_q;
  reg error_q;
  always @(posedge clock or posedge reset) begin
    if (reset) pending <= 0;
    else if (io_tl_a_ready) pending <= io_tl_a_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) opcode_q <= 0;
    else if (io_tl_a_ready) opcode_q <= {2'b0, get};
  end

  always @(posedge clock or posedge reset) begin
    if (reset) size_q <= 0;
    else if (io_tl_a_ready) size_q <= io_tl_a_bits_size;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) source_q <= 0;
    else if (io_tl_a_ready) source_q <= io_tl_a_bits_source;
  end

  always @(posedge clock) begin
    if (io_tl_a_ready) data_q <= read_line;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) error_q <= 0;
    else if (io_tl_a_ready) error_q <= get ? !readable : !writable;
  end

  assign io_tl_d_bits_opcode = opcode_q;
  assign io_tl_d_bits_size = size_q;
  assign io_tl_d_bits_source = source_q;
  assign io_tl_d_bits_data = data_q;
  assign io_tl_d_bits_error = error_q;
endmodule
