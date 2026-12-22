// Coral M4 · Queue1_FloatInstruction
// 1 项队列。写入后下一拍可见。满时先出队，下一拍才能再写。
module Queue1_FloatInstruction (
  input  wire            clock,
  input  wire            reset,

  // enq
  input  wire            io_enq_valid,
  input  wire [2:0]      io_enq_bits_opcode,
  input  wire [4:0]      io_enq_bits_funct5,
  input  wire [2:0]      io_enq_bits_src_fmt,
  input  wire [2:0]      io_enq_bits_dst_fmt,
  input  wire [4:0]      io_enq_bits_rs3,
  input  wire [4:0]      io_enq_bits_rs2,
  input  wire [4:0]      io_enq_bits_rs1,
  input  wire [2:0]      io_enq_bits_rm,
  input  wire [31:0]     io_enq_bits_inst,
  input  wire [31:0]     io_enq_bits_pc,
  input  wire            io_enq_bits_scalar_rd,
  input  wire            io_enq_bits_scalar_rs1,
  input  wire            io_enq_bits_float_rs1,
  input  wire [4:0]      io_enq_bits_rd,
  input  wire            io_enq_bits_uses_rs3,
  input  wire            io_enq_bits_uses_rs2,

  // deq
  input  wire            io_deq_ready,
  output wire            io_deq_valid,
  output wire [2:0]      io_deq_bits_opcode,
  output wire [4:0]      io_deq_bits_funct5,
  output wire [2:0]      io_deq_bits_src_fmt,
  output wire [2:0]      io_deq_bits_dst_fmt,
  output wire [4:0]      io_deq_bits_rs3,
  output wire [4:0]      io_deq_bits_rs2,
  output wire [4:0]      io_deq_bits_rs1,
  output wire [2:0]      io_deq_bits_rm,
  output wire [31:0]     io_deq_bits_inst,
  output wire            io_deq_bits_scalar_rd,
  output wire [4:0]      io_deq_bits_rd,
  output wire            io_count
);

  reg full;
  wire empty = ~full;

  // 01 接口握手。push 和 pop 只统计真正进入存储的事务。
  wire accept = ~full;
  assign io_count = full;
  assign io_deq_valid = ~empty;
  wire pop  = ~empty & io_deq_ready;
  wire push = accept & io_enq_valid;

  // 02 控制状态。复位清空队列，不需要复位数据位。
  always @(posedge clock or posedge reset) begin
    if (reset) full <= 1'b0;
    else full <= push | (full & ~pop);
  end

  // 03 载荷打包。输入与输出字段从高位到低位一一对应。
  wire [69:0] incoming = {
      io_enq_bits_opcode,
      io_enq_bits_funct5,
      io_enq_bits_src_fmt,
      io_enq_bits_dst_fmt,
      io_enq_bits_rs3,
      io_enq_bits_rs2,
      io_enq_bits_rs1,
      io_enq_bits_rm,
      io_enq_bits_inst,
      io_enq_bits_scalar_rd,
      io_enq_bits_rd
  };
  reg [69:0] stored;

  always @(posedge clock) begin
    if (push) stored <= incoming;
  end

  assign {
      io_deq_bits_opcode,
      io_deq_bits_funct5,
      io_deq_bits_src_fmt,
      io_deq_bits_dst_fmt,
      io_deq_bits_rs3,
      io_deq_bits_rs2,
      io_deq_bits_rs1,
      io_deq_bits_rm,
      io_deq_bits_inst,
      io_deq_bits_scalar_rd,
      io_deq_bits_rd
  } = stored;
endmodule
