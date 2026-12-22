// Coral M4 · Bru_1
// 原始实现  hdl/chisel/src/coralnpu/scalar/Bru.scala
// 分支执行 · 请求与预测 → 锁存目标 → 比较 → 纠正取指，同时返回链接地址。从通道只负责普通跳转。
module Bru_1 (
  input  wire            clock,
  input  wire            reset,

  // req
  input  wire            io_req_valid,
  input  wire            io_req_bits_fwd,
  input  wire [3:0]      io_req_bits_op,
  input  wire [31:0]     io_req_bits_pc,
  input  wire [31:0]     io_req_bits_target,
  input  wire [4:0]      io_req_bits_link,
  input  wire            io_rs1_valid,
  input  wire [31:0]     io_rs1_data,
  input  wire            io_rs2_valid,
  input  wire [31:0]     io_rs2_data,

  // rd
  output wire            io_rd_valid,
  output wire [4:0]      io_rd_bits_addr,
  output wire [31:0]     io_rd_bits_data,
  output wire            io_taken_valid,
  output wire [31:0]     io_taken_bits,
  input  wire [31:0]     io_target_data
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
  wire [31:0] fallthrough = io_req_bits_pc + 4;
  wire [31:0] indirect = {io_target_data[31:1], 1'b0};

  wire issue = io_req_valid;
  wire [31:0] next_target = io_req_bits_fwd ? fallthrough :
                             io_req_bits_op == JALR ? indirect : io_req_bits_target;

  // ② 保存控制信息。仅 JAL/JALR 且目的寄存器非 x0 时写回链接地址。
  reg valid, predicted, link;
  reg [3:0] op;
  reg [4:0] rd;
  reg [31:0] target, link_pc;
  wire jump = io_req_bits_op == JAL || io_req_bits_op == JALR;

  always @(posedge clock or posedge reset) begin
    if (reset) valid <= 0;
    else valid <= issue;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) predicted <= 0;
    else if (issue) predicted <= io_req_valid && io_req_bits_fwd;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) op <= 0;
    else if (issue) op <= io_req_bits_op;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) target <= 0;
    else if (issue) target <= next_target;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) link <= 0;
    else if (issue) link <= io_req_valid && jump && io_req_bits_link != 0;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) rd <= 0;
    else if (issue) rd <= io_req_bits_link;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) link_pc <= 0;
    else if (issue) link_pc <= fallthrough;
  end


  // ③ 比较操作数。预测正确时无需通知取指端，即便分支实际发生。
  reg taken;
  always @* begin
    case (op)
      JAL, JALR: taken = 1'b1;
      BEQ:  taken = io_rs1_data == io_rs2_data;
      BNE:  taken = io_rs1_data != io_rs2_data;
      BLT:  taken = $signed(io_rs1_data) <  $signed(io_rs2_data);
      BGE:  taken = $signed(io_rs1_data) >= $signed(io_rs2_data);
      BLTU: taken = io_rs1_data <  io_rs2_data;
      BGEU: taken = io_rs1_data >= io_rs2_data;
      default: taken = 1'b0;
    endcase
  end
  wire correction = op <= BGEU && taken != predicted;
  assign io_rd_valid = valid && link;
  assign io_rd_bits_addr = rd;
  assign io_rd_bits_data = link_pc;

  assign io_taken_valid = valid && (correction || op == FAULT);
  assign io_taken_bits = target;
endmodule
