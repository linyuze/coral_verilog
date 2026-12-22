// Coral M4 · CoreTlulCSR
// 原始实现  hdl/chisel/src/coralnpu/CoreTlulCSR.scala
// 主机 TL-UL A → 寄存器译码 ┬ 启动、时钟和复位
//                         ├ 内核状态快照
//                         └ 调试请求与应答队列 → 读回选择 → D
module CoreTlulCSR (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // tl_a
  output wire            io_tl_a_ready_o,  // 输出 tl a 就绪
  input  wire            io_tl_a_valid_i,  // 输入 tl a 有效
  input  wire [2:0]      io_tl_a_bits_opcode_i,  // 输入 tl a 位域 操作码
  input  wire [3:0]      io_tl_a_bits_size_i,  // 输入 tl a 位域 长度
  input  wire [6:0]      io_tl_a_bits_source_i,  // 输入 tl a 位域 源
  input  wire [11:0]     io_tl_a_bits_address_i,  // 输入 tl a 位域 地址
  input  wire [15:0]     io_tl_a_bits_mask_i,  // 输入 tl a 位域 掩码
  input  wire [127:0]    io_tl_a_bits_data_i,  // 输入 tl a 位域 数据

  // tl_d
  input  wire            io_tl_d_ready_i,  // 输入 tl d 就绪
  output wire            io_tl_d_valid_o,  // 输出 tl d 有效
  output wire [2:0]      io_tl_d_bits_opcode_o,  // 输出 tl d 位域 操作码
  output wire [3:0]      io_tl_d_bits_size_o,  // 输出 tl d 位域 长度
  output wire [6:0]      io_tl_d_bits_source_o,  // 输出 tl d 位域 源
  output wire [127:0]    io_tl_d_bits_data_o,  // 输出 tl d 位域 数据
  output wire            io_tl_d_bits_error_o,  // 输出 tl d 位域 错误
  output wire            io_reset_o,  // 输出 复位
  output wire            io_cg_o,  // 输出 cg
  output wire [31:0]     io_pcStart_o,  // 输出 pcStart
  input  wire [31:0]     io_bootAddr_i,  // 输入 bootAddr
  input  wire            io_halted_i,  // 输入 halted
  input  wire            io_fault_i,  // 输入 fault
  input  wire [31:0]     io_coralnpu_csr_value_0_i,  // 输入 控制状态寄存器 value
  input  wire [31:0]     io_coralnpu_csr_value_1_i,  // 输入 控制状态寄存器 value
  input  wire [31:0]     io_coralnpu_csr_value_2_i,  // 输入 控制状态寄存器 value
  input  wire [31:0]     io_coralnpu_csr_value_3_i,  // 输入 控制状态寄存器 value
  input  wire [31:0]     io_coralnpu_csr_value_4_i,  // 输入 控制状态寄存器 value
  input  wire [31:0]     io_coralnpu_csr_value_5_i,  // 输入 控制状态寄存器 value
  input  wire [31:0]     io_coralnpu_csr_value_6_i,  // 输入 控制状态寄存器 value
  input  wire [31:0]     io_coralnpu_csr_value_7_i,  // 输入 控制状态寄存器 value
  input  wire [31:0]     io_coralnpu_csr_value_8_i,  // 输入 控制状态寄存器 value

  // debug
  input  wire            io_debug_req_ready_i,  // 输入 调试 请求 就绪
  output wire            io_debug_req_valid_o,  // 输出 调试 请求 有效
  output wire [31:0]     io_debug_req_bits_address_o,  // 输出 调试 请求 位域 地址
  output wire [31:0]     io_debug_req_bits_data_o,  // 输出 调试 请求 位域 数据
  output wire [1:0]      io_debug_req_bits_op_o,  // 输出 调试 请求 位域 操作码
  output wire            io_debug_rsp_ready_o,  // 输出 调试 rsp 就绪
  input  wire            io_debug_rsp_valid_i,  // 输入 调试 rsp 有效
  input  wire [31:0]     io_debug_rsp_bits_data_i,  // 输入 调试 rsp 位域 数据
  input  wire [1:0]      io_debug_rsp_bits_op_i  // 输入 调试 rsp 位域 操作码
);

  // ① D 通道只有一级。空闲或者上一个应答被接收时可以更新。
  reg pending;
  assign io_tl_d_valid_o = pending;
  assign io_tl_a_ready_o = !pending || io_tl_d_ready_i;
  wire accept = io_tl_a_valid_i && io_tl_a_ready_o;
  wire get = io_tl_a_bits_opcode_i == 4;
  wire put = accept && (io_tl_a_bits_opcode_i == 0 || io_tl_a_bits_opcode_i == 1);
  wire [11:0] addr = io_tl_a_bits_address_i;
  wire [7:0] row = addr[11:4];
  wire [15:0] mask = io_tl_a_bits_mask_i;
  wire [31:0] word0 = io_tl_a_bits_data_i[31:0];
  wire [31:0] word1 = io_tl_a_bits_data_i[63:32];
  wire [31:0] word2 = io_tl_a_bits_data_i[95:64];

  // ② 单字写按精确地址选寄存器。宽写可同时选多个字，但不能触及起始地址前的字节。
  wire wide = io_tl_a_bits_size_i > 2;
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
  assign io_reset_o = control[0];
  assign io_cg_o = control[1];
  assign io_pcStart_o = capture_boot ? io_bootAddr_i : start_pc;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) control <= 32'd3;
    else if (put && hit_control) control <= word0;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) capture_boot <= 1'b1;
    else capture_boot <= 1'b0;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) status <= 0;
    else status <= {30'b0, io_fault_i, io_halted_i};
  end


  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) start_pc <= 0;
    else if (capture_boot) start_pc <= io_bootAddr_i;
    else if (put && hit_pc) start_pc <= word1;
  end

  // ④ 调试邮箱。多字写入时，零操作码只更新参数。单独写操作码仍发一个脉冲。
  reg [31:0] debug_address, debug_data;
  reg [1:0] debug_op;
  reg request_pulse;
  wire op_with_other_words = wide && (lanes[3] || lanes[1] || lanes[0]);
  wire launch = put && hit_op && io_debug_req_ready_i && (!op_with_other_words || word2 != 0);
  assign io_debug_req_valid_o = request_pulse;
  assign io_debug_req_bits_address_o = debug_address;
  assign io_debug_req_bits_data_o = debug_data;
  assign io_debug_req_bits_op_o = debug_op == 3 ? 0 : debug_op;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) debug_address <= 0;
    else if (put && hit_address) debug_address <= word0;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) debug_data <= 0;
    else if (put && hit_data) debug_data <= word1;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) debug_op <= 0;
    else debug_op <= launch ? word2[1:0] : 2'd0;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) request_pulse <= 0;
    else request_pulse <= launch;
  end


  // 读调试响应不出队，软件通过写 0x814 确认。多字写时该字需为零。
  wire ack_with_other_words = wide && (lanes[3] || lanes[2] || lanes[0]);
  wire acknowledge = put && hit_ack && (!ack_with_other_words || word1 == 0);
  wire response_valid;
  wire [1:0] response_op;
  wire [31:0] response_data;
  Queue1_DebugModuleRspIO rsp_queue (
    .clock_i(clock_i), .reset_i(reset_i),
    .io_enq_ready_o(io_debug_rsp_ready_o), .io_enq_valid_i(io_debug_rsp_valid_i),
    .io_enq_bits_data_i(io_debug_rsp_bits_data_i), .io_enq_bits_op_i(io_debug_rsp_bits_op_i),
    .io_deq_ready_i(acknowledge), .io_deq_valid_o(response_valid),
    .io_deq_bits_data_o(response_data), .io_deq_bits_op_o(response_op)
  );

  // ⑤ 一行 16 字节。拼接顺序从高地址到低地址，未映射位补零。
  reg [127:0] read_line;
  always @* begin
    case (row)
      8'h00: read_line = {32'b0, status, start_pc, control};
      8'h10: read_line = {io_coralnpu_csr_value_3_i, io_coralnpu_csr_value_2_i,
                          io_coralnpu_csr_value_1_i, io_coralnpu_csr_value_0_i};
      8'h11: read_line = {io_coralnpu_csr_value_7_i, io_coralnpu_csr_value_6_i,
                          io_coralnpu_csr_value_5_i, io_coralnpu_csr_value_4_i};
      8'h12: read_line = {96'b0, io_coralnpu_csr_value_8_i};
      8'h80: read_line = {response_data, 30'b0, debug_op, debug_data, debug_address};
      8'h81: read_line = {64'b0, 30'b0, response_valid, io_debug_req_ready_i, 30'b0, response_op};
      default: read_line = 0;
    endcase
  end

  // ⑥ 返回寄存器共享同一使能，反压期间所有字段保持。
  reg [2:0] opcode_q;
  reg [3:0] size_q;
  reg [6:0] source_q;
  reg [127:0] data_q;
  reg error_q;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) pending <= 0;
    else if (io_tl_a_ready_o) pending <= io_tl_a_valid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) opcode_q <= 0;
    else if (io_tl_a_ready_o) opcode_q <= {2'b0, get};
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) size_q <= 0;
    else if (io_tl_a_ready_o) size_q <= io_tl_a_bits_size_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) source_q <= 0;
    else if (io_tl_a_ready_o) source_q <= io_tl_a_bits_source_i;
  end

  always @(posedge clock_i) begin
    if (io_tl_a_ready_o) data_q <= read_line;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) error_q <= 0;
    else if (io_tl_a_ready_o) error_q <= get ? !readable : !writable;
  end

  assign io_tl_d_bits_opcode_o = opcode_q;
  assign io_tl_d_bits_size_o = size_q;
  assign io_tl_d_bits_source_o = source_q;
  assign io_tl_d_bits_data_o = data_q;
  assign io_tl_d_bits_error_o = error_q;
endmodule
