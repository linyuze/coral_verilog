// Coral M4 · Dvu
// 原始实现  hdl/chisel/src/coralnpu/scalar/Dvu.scala
// 空闲 → 接收指令 → 取数对齐 → 每拍试减一位 → 等待写回。
// 一条除法独占迭代器。active 和 running 相差一拍，最后两拍依次撤销。
module Dvu (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // req
  output wire            io_req_ready_o,  // 输出 请求 就绪
  input  wire            io_req_valid_i,  // 输入 请求 有效
  input  wire [4:0]      io_req_bits_addr_i,  // 输入 请求 位域 地址
  input  wire [2:0]      io_req_bits_op_i,  // 输入 请求 位域 操作码
  input  wire [31:0]     io_rs1_data_i,  // 输入 rs 数据
  input  wire [31:0]     io_rs2_data_i,  // 输入 rs 数据

  // rd
  input  wire            io_rd_ready_i,  // 输入 读 就绪
  output wire            io_rd_valid_o,  // 输出 读 有效
  output wire [4:0]      io_rd_bits_addr_o,  // 输出 读 位域 地址
  output wire [31:0]     io_rd_bits_data_o  // 输出 读 位域 数据
);

  reg active, running;
  reg [5:0] progress;
  wire done = progress[5];
  assign io_req_ready_o = !active && !running && !done;
  wire accept = io_req_valid_i && io_req_ready_o;
  wire load_operands = active && !running;
  wire step = running && !done;

  // ① 发射。op[0] 表示无符号，op[1] 表示求余，op[2] 是 W 变体。
  reg [4:0] issue_rd;
  reg signed_op, want_quotient;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) active <= 0;
    else active <= accept || (active && progress != 6'd30);
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) running <= 0;
    else running <= active;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) issue_rd <= 0;
    else if (accept) issue_rd <= io_req_bits_addr_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) signed_op <= 0;
    else if (accept) signed_op <= !io_req_bits_op_i[0];
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) want_quotient <= 0;
    else if (accept) want_quotient <= !io_req_bits_op_i[1];
  end


  // ② 取绝对值。保留一个前导零以匹配迭代器收尾时序，最多跳过 30 位。
  wire neg_a = signed_op && io_rs1_data_i[31];
  wire neg_b = signed_op && io_rs2_data_i[31];
  wire [31:0] magnitude = neg_a ? -io_rs1_data_i : io_rs1_data_i;
  wire zero_divisor = io_rs2_data_i == 0;
  reg [4:0] skip;
  integer i;
  always @* begin
    skip = 30;
    for (i=0; i<30; i=i+1)
      if (magnitude[i]) skip = 30-i;
    if (zero_divisor || |magnitude[31:30]) skip = 0;
  end

  reg [4:0] destination;
  reg return_q, negate_q, negate_r;
  reg [31:0] divisor;

  // 除零走满 32 步。每次试减均成功，得到全 1 商，此时禁止对商取负。
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) destination <= 0;
    else if (load_operands) destination <= issue_rd;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) return_q <= 0;
    else if (load_operands) return_q <= want_quotient;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) negate_q <= 0;
    else if (load_operands) negate_q <= (neg_a ^ neg_b) && !zero_divisor;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) negate_r <= 0;
    else if (load_operands) negate_r <= neg_a;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) divisor <= 0;
    else if (load_operands) divisor <= neg_b ? -io_rs2_data_i : io_rs2_data_i;
  end


  // ③ 被除数从高位移入余数，空出的低位逐拍填入商位。
  reg [31:0] quotient, remainder;
  wire [31:0] trial = {remainder[30:0], quotient[31]};
  wire [32:0] difference = {1'b0, trial} - {1'b0, divisor};
  wire fits = !difference[32];

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) progress <= 0;
    else if (load_operands) progress <= {1'b0, skip};
    else if (step) progress <= progress + 1'b1;
    else if (done && io_rd_ready_i) progress <= 0;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) quotient <= 0;
    else if (load_operands) quotient <= magnitude << skip;
    else if (step) quotient <= {quotient[30:0], fits};
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) remainder <= 0;
    else if (load_operands) remainder <= 0;
    else if (step) remainder <= fits ? difference[31:0] : trial;
  end

  // ④ 恢复符号。等待 ready 时不再迭代，写回值和地址保持。
  wire [31:0] q = negate_q ? -quotient : quotient;
  wire [31:0] r = negate_r ? -remainder : remainder;
  assign io_rd_valid_o     = done;
  assign io_rd_bits_addr_o = destination;
  assign io_rd_bits_data_o = return_q ? q : r;
endmodule
