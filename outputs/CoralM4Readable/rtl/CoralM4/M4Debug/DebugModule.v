// Coral M4 · DebugModule
// 原始实现  hdl/chisel/src/coralnpu/scalar/Debug.scala
// 外部调试请求 → req_q → DMI 地址译码 → 控制 / 寄存器 / 访存 → io_ext_rsp_q
// 寄存器与访存共用 data0 传数据，data1 保存访存地址。命令在队首等待完成。
module DebugModule (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // ext
  output wire            io_ext_req_ready_o,  // 输出 ext 请求 就绪
  input  wire            io_ext_req_valid_i,  // 输入 ext 请求 有效
  input  wire [31:0]     io_ext_req_bits_address_i,  // 输入 ext 请求 位域 地址
  input  wire [31:0]     io_ext_req_bits_data_i,  // 输入 ext 请求 位域 数据
  input  wire [1:0]      io_ext_req_bits_op_i,  // 输入 ext 请求 位域 操作码
  input  wire            io_ext_rsp_ready_i,  // 输入 ext rsp 就绪
  output wire            io_ext_rsp_valid_o,  // 输出 ext rsp 有效
  output wire [31:0]     io_ext_rsp_bits_data_o,  // 输出 ext rsp 位域 数据
  output wire [1:0]      io_ext_rsp_bits_op_o,  // 输出 ext rsp 位域 操作码

  // csr
  output wire            io_csr_valid_o,  // 输出 控制状态寄存器 有效
  output wire [4:0]      io_csr_bits_addr_o,  // 输出 控制状态寄存器 位域 地址
  output wire [11:0]     io_csr_bits_index_o,  // 输出 控制状态寄存器 位域 索引
  output wire [4:0]      io_csr_bits_rs1_o,  // 输出 控制状态寄存器 位域 rs
  output wire [1:0]      io_csr_bits_op_o,  // 输出 控制状态寄存器 位域 操作码
  output wire [31:0]     io_csr_rs1_o,  // 输出 控制状态寄存器 rs
  input  wire            io_csr_rd_valid_i,  // 输入 控制状态寄存器 读 有效
  input  wire [31:0]     io_csr_rd_bits_i,  // 输入 控制状态寄存器 读 位域

  // scalar_rd
  input  wire            io_scalar_rd_ready_i,  // 输入 标量 读 就绪
  output wire            io_scalar_rd_valid_o,  // 输出 标量 读 有效
  output wire [4:0]      io_scalar_rd_bits_addr_o,  // 输出 标量 读 位域 地址
  output wire [31:0]     io_scalar_rd_bits_data_o,  // 输出 标量 读 位域 数据
  output wire [4:0]      io_scalar_rs_idx_o,  // 输出 标量 rs 索引
  input  wire [31:0]     io_scalar_rs_data_i,  // 输入 标量 rs 数据

  // float_rd
  output wire            io_float_rd_valid_o,  // 输出 浮点 读 有效
  output wire [4:0]      io_float_rd_addr_o,  // 输出 浮点 读 地址
  output wire [22:0]     io_float_rd_data_mantissa_o,  // 输出 浮点 读 数据 尾数
  output wire [7:0]      io_float_rd_data_exponent_o,  // 输出 浮点 读 数据
  output wire            io_float_rd_data_sign_o,  // 输出 浮点 读 数据 符号

  // float_rs
  output wire            io_float_rs_valid_o,  // 输出 浮点 rs 有效
  output wire [4:0]      io_float_rs_addr_o,  // 输出 浮点 rs 地址
  input  wire [22:0]     io_float_rs_data_mantissa_i,  // 输入 浮点 rs 数据 尾数
  input  wire [7:0]      io_float_rs_data_exponent_i,  // 输入 浮点 rs 数据
  input  wire            io_float_rs_data_sign_i,  // 输入 浮点 rs 数据 符号

  // tlul_a
  input  wire            io_tlul_a_ready_i,  // 输入 TL-UL 总线 a 就绪
  output wire            io_tlul_a_valid_o,  // 输出 TL-UL 总线 a 有效
  output wire [2:0]      io_tlul_a_bits_opcode_o,  // 输出 TL-UL 总线 a 位域 操作码
  output wire [2:0]      io_tlul_a_bits_param_o,  // 输出 TL-UL 总线 a 位域 param
  output wire [3:0]      io_tlul_a_bits_size_o,  // 输出 TL-UL 总线 a 位域 长度
  output wire [5:0]      io_tlul_a_bits_source_o,  // 输出 TL-UL 总线 a 位域 源
  output wire [31:0]     io_tlul_a_bits_address_o,  // 输出 TL-UL 总线 a 位域 地址
  output wire [15:0]     io_tlul_a_bits_mask_o,  // 输出 TL-UL 总线 a 位域 掩码
  output wire [127:0]    io_tlul_a_bits_data_o,  // 输出 TL-UL 总线 a 位域 数据

  // tlul_d
  output wire            io_tlul_d_ready_o,  // 输出 TL-UL 总线 d 就绪
  input  wire            io_tlul_d_valid_i,  // 输入 TL-UL 总线 d 有效
  input  wire [2:0]      io_tlul_d_bits_opcode_i,  // 输入 TL-UL 总线 d 位域 操作码
  input  wire [2:0]      io_tlul_d_bits_param_i,  // 输入 TL-UL 总线 d 位域 param
  input  wire [3:0]      io_tlul_d_bits_size_i,  // 输入 TL-UL 总线 d 位域 长度
  input  wire [5:0]      io_tlul_d_bits_source_i,  // 输入 TL-UL 总线 d 位域 源
  input  wire            io_tlul_d_bits_sink_i,  // 输入 TL-UL 总线 d 位域 sink
  input  wire [127:0]    io_tlul_d_bits_data_i,  // 输入 TL-UL 总线 d 位域 数据
  input  wire            io_tlul_d_bits_error_i,  // 输入 TL-UL 总线 d 位域 错误
  output wire            io_haltreq_0_o,  // 输出 haltreq_0
  output wire            io_resumereq_0_o,  // 输出 resumereq_0
  input  wire            io_resumeack_0_i,  // 输入 resumeack_0
  output wire            io_ndmreset_o,  // 输出 ndmreset
  input  wire            io_halted_0_i,  // 输入 halted_0
  input  wire            io_running_0_i,  // 输入 running_0
  input  wire            io_havereset_0_i  // 输入 havereset_0
);

  // ① 入口。这里是 DMI 的寄存器编号，与主机侧 CSR 的字节偏移不同。
  localparam DATA0 = 32'h04, DATA1 = 32'h05, CONTROL = 32'h10, STATUS = 32'h11;
  localparam HARTINFO = 32'h12, ABSTRACTCS = 32'h16, COMMAND = 32'h17, SBCS = 32'h38;
  wire valid, pop, rsp_space;
  wire [31:0] address, payload;
  wire [1:0] operation;
  Queue1_DebugModuleReqIO req_q (
    .clock_i                       (clock_i),
    .reset_i                       (reset_i),
    .io_enq_ready_o                (io_ext_req_ready_o),
    .io_enq_valid_i                (io_ext_req_valid_i),
    .io_enq_bits_address_i         (io_ext_req_bits_address_i),
    .io_enq_bits_data_i            (io_ext_req_bits_data_i),
    .io_enq_bits_op_i              (io_ext_req_bits_op_i),
    .io_deq_ready_i                (pop),
    .io_deq_valid_o                (valid),
    .io_deq_bits_address_o         (address),
    .io_deq_bits_data_o            (payload),
    .io_deq_bits_op_o              (operation)
  );

  wire reading = operation == 1;
  wire writing = operation == 2;
  wire command = valid && writing && address == COMMAND;
  wire access_reg = payload[31:24] == 0;
  wire access_mem = payload[31:24] == 2;
  wire [2:0] width = payload[22:20];
  wire increment = payload[19];
  wire store = payload[16];
  wire [15:0] regno = payload[15:0];
  wire csr = regno < 16'h1000;
  wire integer_reg = regno >= 16'h1000 && regno < 16'h1020;
  wire float_reg = regno >= 16'h1020 && regno < 16'h1040;
  wire invalid_reg = regno >= 16'h1040;
  wire write_fire = valid && pop && writing;

  // ② 单核调试控制。非零 hart 选择统一读回 1，暂停请求清除上次恢复确认。
  reg [31:0] control, data0, data1;
  reg [2:0] error_code;
  reg halt, resume_request, acknowledged;
  wire configure = write_fire && address == CONTROL;
  wire [19:0] hart = payload[25:6] == 0 ? 20'd0 : 20'd1;
  assign io_haltreq_0_o = halt;
  assign io_resumereq_0_o = resume_request;
  assign io_ndmreset_o = control[1];

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) control <= 1;
    else if (configure) control <= {6'd0, hart, 4'd0, payload[1:0]};
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) halt <= 0;
    else if (configure) halt <= payload[31];
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) resume_request <= 0;
    else resume_request <= configure ? payload[30] : resume_request && !io_resumeack_0_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) acknowledged <= 0;
    else acknowledged <= !halt && (io_resumeack_0_i || acknowledged);
  end


  // ③ 核暂停后可访问三类寄存器。整数写需要等待 ready，浮点写直接完成。
  wire register_cmd = command && access_reg && io_halted_0_i;
  wire read_csr = register_cmd && csr && !store && io_csr_rd_valid_i;
  wire read_integer = register_cmd && integer_reg && !store;
  wire read_float = register_cmd && float_reg && !store;
  wire reg_done = invalid_reg || (csr && io_csr_rd_valid_i) ||
                  (integer_reg && (!store || io_scalar_rd_ready_i)) || float_reg;
  assign io_csr_valid_o = register_cmd && csr;
  assign io_csr_bits_index_o = regno[11:0];
  assign io_csr_bits_addr_o = 0;
  assign io_csr_bits_rs1_o = 0;
  assign io_csr_bits_op_o = store ? 0 : 2;
  assign io_csr_rs1_o = store ? data0 : 0;

  assign io_scalar_rd_valid_o = register_cmd && integer_reg && store;
  assign io_scalar_rd_bits_addr_o = regno[4:0];
  assign io_scalar_rd_bits_data_o = data0;
  assign io_scalar_rs_idx_o = read_integer ? regno[4:0] : 0;

  assign io_float_rd_valid_o = register_cmd && float_reg && store;
  assign io_float_rd_addr_o = regno[4:0];
  assign io_float_rd_data_sign_o = data0[31];
  assign io_float_rd_data_exponent_o = data0[30:23];
  assign io_float_rd_data_mantissa_o = data0[22:0];
  assign io_float_rs_valid_o = read_float;
  assign io_float_rs_addr_o = regno[4:0];

  // ④ 调试访存仅允许一笔在途。命令撤销后旧响应仍需消费，但不能修改数据。
  reg inflight, orphan;
  wire memory_cmd = command && access_mem && io_halted_0_i;
  wire owns_reply = memory_cmd && inflight && !orphan;
  assign io_tlul_a_valid_o = memory_cmd && !inflight;
  assign io_tlul_d_ready_o = !owns_reply || rsp_space;
  wire issued = io_tlul_a_valid_o && io_tlul_a_ready_i;
  wire drained = io_tlul_d_valid_i && io_tlul_d_ready_o;
  wire completed = owns_reply && drained;
  wire success = completed && !io_tlul_d_bits_error_i;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) inflight <= 0;
    else inflight <= !drained && (issued || inflight);
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) orphan <= 0;
    else orphan <= !drained && !issued && (orphan || (inflight && !memory_cmd));
  end


  // 访问未对齐时以整行地址发起，读整行后移位，写仍按字节掩码。
  wire [3:0] offset = data1[3:0];
  wire [6:0] shift = {offset, 3'b0};
  wire [1:0] alignment = width[1:0] == 0 ? 0 : width[1:0] == 1 ? 1 : 3;
  wire unaligned = |(data1[1:0] & alignment);
  wire [15:0] strobe = width == 0 ? 16'h1 << offset :
                       width == 1 ? 16'h3 << offset :
                       width == 2 ? 16'hf << offset : 16'hffff;
  wire [127:0] shifted = io_tlul_d_bits_data_i >> shift;
  assign io_tlul_a_bits_opcode_o = store ? 1 : 4;
  assign io_tlul_a_bits_param_o = 0;
  assign io_tlul_a_bits_source_o = 0;
  assign io_tlul_a_bits_size_o = unaligned ? 4'd4 : {2'b0, width[1:0]};
  assign io_tlul_a_bits_address_o = unaligned ? {data1[31:4], 4'b0} : data1;
  assign io_tlul_a_bits_mask_o = !store && unaligned ? 16'hffff : strobe;
  assign io_tlul_a_bits_data_o = store ? ({96'b0, data0} << shift) : 0;

  // ⑤ 数据寄存器。成功后才递增访存地址，整数或 CSR 读同时清除高字。
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) data0 <= 0;
    else if (valid && writing && address == DATA0) data0 <= payload;
    else if (read_csr) data0 <= io_csr_rd_bits_i;
    else if (read_integer) data0 <= io_scalar_rs_data_i;
    else if (read_float) data0 <= {io_float_rs_data_sign_i, io_float_rs_data_exponent_i,
                                   io_float_rs_data_mantissa_i};
    else if (success && !store) data0 <= shifted[31:0];
    else if (!control[0]) data0 <= 0;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) data1 <= 0;
    else if (valid && writing && address == DATA1) data1 <= payload;
    else if (read_csr || read_integer) data1 <= 0;
    else if (success && increment) data1 <= data1 + (32'd1 << width);
  end

  // abstractcs 的错误位写 1 清除。4 表示核心未暂停，2 表示不支持，5 表示总线错误。
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) error_code <= 0;
    else if (write_fire && address == ABSTRACTCS) error_code <= error_code & ~payload[10:8];
    else if (command && !io_halted_0_i) error_code <= 4;
    else if (command && access_reg && width != 2) error_code <= 2;
    else if (completed && io_tlul_d_bits_error_i) error_code <= 5;
    else if (!control[0]) error_code <= 0;
  end

  // ⑥ 应答。单 hart 的 any 和 all 两套状态位相同。
  wire [31:0] status = {14'd0, {2{acknowledged}}, 4'd0,
                        {2{io_running_0_i}}, {2{io_halted_0_i}}, 8'h83};
  reg [31:0] readback;
  always @* begin
    case (address)
      DATA0:      readback = data0;
      DATA1:      readback = data1;
      CONTROL:    readback = control;
      STATUS:     readback = status;
      HARTINFO:   readback = 32'h002007b4;
      ABSTRACTCS: readback = {21'd0, error_code, 8'd1};
      default:    readback = 0;
    endcase
  end

  wire known = address == DATA0 || address == DATA1 || address == CONTROL ||
               address == STATUS || address == HARTINFO || address == ABSTRACTCS || address == SBCS;
  wire register_access = address == COMMAND && access_reg && (reading || writing);
  wire supported = (known && (reading || writing)) || register_access ||
                   (address == COMMAND && access_mem);
  wire [1:0] result = register_access && invalid_reg ? 2'd2 : supported ? 2'd0 : 2'd3;
  wire done = !command || !io_halted_0_i || (access_reg && reg_done) ||
              (owns_reply && io_tlul_d_valid_i);
  assign pop = rsp_space && done;

  Queue1_DebugModuleRspIO io_ext_rsp_q (
    .clock_i                       (clock_i),
    .reset_i                       (reset_i),
    .io_enq_ready_o                (rsp_space),
    .io_enq_valid_i                (valid && done),
    .io_enq_bits_data_i            (reading ? readback : 0),
    .io_enq_bits_op_i              (result),
    .io_deq_ready_i                (io_ext_rsp_ready_i),
    .io_deq_valid_o                (io_ext_rsp_valid_o),
    .io_deq_bits_data_o            (io_ext_rsp_bits_data_o),
    .io_deq_bits_op_o              (io_ext_rsp_bits_op_o)
  );
endmodule
