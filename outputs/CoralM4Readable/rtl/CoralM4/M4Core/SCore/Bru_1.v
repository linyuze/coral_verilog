// Coral M4 · Bru_1
// 原始实现  hdl/chisel/src/coralnpu/scalar/Bru.scala
// 分支执行 · 请求与预测 → 锁存目标 → 比较 → 纠正取指，同时返回链接地址。从通道只负责普通跳转。
module Bru_1 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // req
  input  wire            io_req_valid_i,  // 输入 请求 有效
  input  wire            io_req_bits_fwd_i,  // 输入 请求 位域 fwd
  input  wire [3:0]      io_req_bits_op_i,  // 输入 请求 位域 操作码
  input  wire [31:0]     io_req_bits_pc_i,  // 输入 请求 位域 程序计数
  input  wire [31:0]     io_req_bits_target_i,  // 输入 请求 位域
  input  wire [4:0]      io_req_bits_link_i,  // 输入 请求 位域 link
  input  wire            io_rs1_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs1_data_i,  // 输入 rs 数据
  input  wire            io_rs2_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs2_data_i,  // 输入 rs 数据

  // rd
  output wire            io_rd_valid_o,  // 输出 读 有效
  output wire [4:0]      io_rd_bits_addr_o,  // 输出 读 位域 地址
  output wire [31:0]     io_rd_bits_data_o,  // 输出 读 位域 数据
  output wire            io_taken_valid_o,  // 输出 taken 有效
  output wire [31:0]     io_taken_bits_o,  // 输出 taken 位域
  input  wire [31:0]     io_target_data_i  // 输入 数据
);

  localparam [3:0] JAL     = 4'd0;
  localparam [3:0] JALR    = 4'd1;
  localparam [3:0] BEQ     = 4'd2;
  localparam [3:0] BNE     = 4'd3;
  localparam [3:0] BLT     = 4'd4;
  localparam [3:0] BGE     = 4'd5;
  localparam [3:0] BLTU    = 4'd6;
  localparam [3:0] BGEU    = 4'd7;
  localparam [3:0] EBREAK  = 4'd8;
  localparam [3:0] ECALL   = 4'd9;
  localparam [3:0] MPAUSE  = 4'd10;
  localparam [3:0] MRET    = 4'd11;
  localparam [3:0] WFI     = 4'd12;
  localparam [3:0] FAULT   = 4'd13;

  // ① 预测已经跳转时，纠错地址应回到顺序 PC。JALR 的最低位强制清零。
  wire [31:0] fallthrough = io_req_bits_pc_i + 4;
  wire [31:0] indirect = {io_target_data_i[31:1], 1'b0};

  wire issue = io_req_valid_i;
  wire [31:0] next_target = io_req_bits_fwd_i ? fallthrough :
                             io_req_bits_op_i == JALR ? indirect : io_req_bits_target_i;

  // ② 保存控制信息。仅 JAL/JALR 且目的寄存器非 x0 时写回链接地址。
  reg valid, predicted, link;
  reg [3:0] op;
  reg [4:0] rd;
  reg [31:0] target, link_pc;
  wire jump = io_req_bits_op_i == JAL || io_req_bits_op_i == JALR;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) valid <= 0;
    else valid <= issue;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) predicted <= 0;
    else if (issue) predicted <= io_req_valid_i && io_req_bits_fwd_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) op <= 0;
    else if (issue) op <= io_req_bits_op_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) target <= 0;
    else if (issue) target <= next_target;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) link <= 0;
    else if (issue) link <= io_req_valid_i && jump && io_req_bits_link_i != 0;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) rd <= 0;
    else if (issue) rd <= io_req_bits_link_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) link_pc <= 0;
    else if (issue) link_pc <= fallthrough;
  end


  // ③ 比较操作数。预测正确时无需通知取指端，即便分支实际发生。
  reg taken;
  always @* begin
    case (op)
      JAL, JALR: taken = 1'b1;
      BEQ:  taken = io_rs1_data_i == io_rs2_data_i;
      BNE:  taken = io_rs1_data_i != io_rs2_data_i;
      BLT:  taken = $signed(io_rs1_data_i) <  $signed(io_rs2_data_i);
      BGE:  taken = $signed(io_rs1_data_i) >= $signed(io_rs2_data_i);
      BLTU: taken = io_rs1_data_i <  io_rs2_data_i;
      BGEU: taken = io_rs1_data_i >= io_rs2_data_i;
      default: taken = 1'b0;
    endcase
  end
  wire correction = op <= BGEU && taken != predicted;
  assign io_rd_valid_o = valid && link;
  assign io_rd_bits_addr_o = rd;
  assign io_rd_bits_data_o = link_pc;

  assign io_taken_valid_o = valid && (correction || op == FAULT);
  assign io_taken_bits_o = target;
endmodule
