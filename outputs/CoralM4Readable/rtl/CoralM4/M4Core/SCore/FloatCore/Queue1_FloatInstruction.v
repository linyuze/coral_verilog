// Coral M4 · Queue1_FloatInstruction
// 1 项队列。写入后下一拍可见。满时先出队，下一拍才能再写。
module Queue1_FloatInstruction (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // enq
  input  wire            io_enq_valid_i,  // 输入 enq 有效
  input  wire [2:0]      io_enq_bits_opcode_i,  // 输入 enq 位域 操作码
  input  wire [4:0]      io_enq_bits_funct5_i,  // 输入 enq 位域 funct
  input  wire [2:0]      io_enq_bits_src_fmt_i,  // 输入 enq 位域 源 fmt
  input  wire [2:0]      io_enq_bits_dst_fmt_i,  // 输入 enq 位域 目的 fmt
  input  wire [4:0]      io_enq_bits_rs3_i,  // 输入 enq 位域 rs
  input  wire [4:0]      io_enq_bits_rs2_i,  // 输入 enq 位域 rs
  input  wire [4:0]      io_enq_bits_rs1_i,  // 输入 enq 位域 rs
  input  wire [2:0]      io_enq_bits_rm_i,  // 输入 enq 位域 rm
  input  wire [31:0]     io_enq_bits_inst_i,  // 输入 enq 位域 指令
  input  wire [31:0]     io_enq_bits_pc_i,  // 输入 enq 位域 程序计数
  input  wire            io_enq_bits_scalar_rd_i,  // 输入 enq 位域 标量 读
  input  wire            io_enq_bits_scalar_rs1_i,  // 输入 enq 位域 标量 rs
  input  wire            io_enq_bits_float_rs1_i,  // 输入 enq 位域 浮点 rs
  input  wire [4:0]      io_enq_bits_rd_i,  // 输入 enq 位域 读
  input  wire            io_enq_bits_uses_rs3_i,  // 输入 enq 位域 uses rs
  input  wire            io_enq_bits_uses_rs2_i,  // 输入 enq 位域 uses rs

  // deq
  input  wire            io_deq_ready_i,  // 输入 deq 就绪
  output wire            io_deq_valid_o,  // 输出 deq 有效
  output wire [2:0]      io_deq_bits_opcode_o,  // 输出 deq 位域 操作码
  output wire [4:0]      io_deq_bits_funct5_o,  // 输出 deq 位域 funct
  output wire [2:0]      io_deq_bits_src_fmt_o,  // 输出 deq 位域 源 fmt
  output wire [2:0]      io_deq_bits_dst_fmt_o,  // 输出 deq 位域 目的 fmt
  output wire [4:0]      io_deq_bits_rs3_o,  // 输出 deq 位域 rs
  output wire [4:0]      io_deq_bits_rs2_o,  // 输出 deq 位域 rs
  output wire [4:0]      io_deq_bits_rs1_o,  // 输出 deq 位域 rs
  output wire [2:0]      io_deq_bits_rm_o,  // 输出 deq 位域 rm
  output wire [31:0]     io_deq_bits_inst_o,  // 输出 deq 位域 指令
  output wire            io_deq_bits_scalar_rd_o,  // 输出 deq 位域 标量 读
  output wire [4:0]      io_deq_bits_rd_o,  // 输出 deq 位域 读
  output wire            io_count_o  // 输出 计数
);

  reg full;
  wire empty = ~full;

  // 01 接口握手。push 和 pop 只统计真正进入存储的事务。
  wire accept = ~full;
  assign io_count_o = full;
  assign io_deq_valid_o = ~empty;
  wire pop  = ~empty & io_deq_ready_i;
  wire push = accept & io_enq_valid_i;

  // 02 控制状态。复位清空队列，不需要复位数据位。
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) full <= 1'b0;
    else full <= push | (full & ~pop);
  end

  // 03 载荷打包。输入与输出字段从高位到低位一一对应。
  wire [69:0] incoming = {
      io_enq_bits_opcode_i,
      io_enq_bits_funct5_i,
      io_enq_bits_src_fmt_i,
      io_enq_bits_dst_fmt_i,
      io_enq_bits_rs3_i,
      io_enq_bits_rs2_i,
      io_enq_bits_rs1_i,
      io_enq_bits_rm_i,
      io_enq_bits_inst_i,
      io_enq_bits_scalar_rd_i,
      io_enq_bits_rd_i
  };
  reg [69:0] stored;

  always @(posedge clock_i) begin
    if (push) stored <= incoming;
  end

  assign {
      io_deq_bits_opcode_o,
      io_deq_bits_funct5_o,
      io_deq_bits_src_fmt_o,
      io_deq_bits_dst_fmt_o,
      io_deq_bits_rs3_o,
      io_deq_bits_rs2_o,
      io_deq_bits_rs1_o,
      io_deq_bits_rm_o,
      io_deq_bits_inst_o,
      io_deq_bits_scalar_rd_o,
      io_deq_bits_rd_o
  } = stored;
endmodule
