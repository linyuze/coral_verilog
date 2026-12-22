// Coral M4 · Queue1_AxiWriteData
// 1 项队列。写入后下一拍可见。满时可同拍取旧换新。
module Queue1_AxiWriteData (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // enq
  output wire            io_enq_ready_o,  // 输出 enq 就绪
  input  wire            io_enq_valid_i,  // 输入 enq 有效
  input  wire [127:0]    io_enq_bits_data_i,  // 输入 enq 位域 数据
  input  wire [15:0]     io_enq_bits_strb_i,  // 输入 enq 位域 字节选通

  // deq
  input  wire            io_deq_ready_i,  // 输入 deq 就绪
  output wire            io_deq_valid_o,  // 输出 deq 有效
  output wire [127:0]    io_deq_bits_data_o,  // 输出 deq 位域 数据
  output wire            io_deq_bits_last_o,  // 输出 deq 位域 末拍
  output wire [15:0]     io_deq_bits_strb_o  // 输出 deq 位域 字节选通
);

  reg full;
  wire empty = ~full;

  // 01 接口握手。push 和 pop 只统计真正进入存储的事务。
  wire accept = ~full | io_deq_ready_i;
  assign io_enq_ready_o = accept;
  assign io_deq_valid_o = ~empty;
  wire pop  = ~empty & io_deq_ready_i;
  wire push = accept & io_enq_valid_i;

  // 02 控制状态。复位清空队列，不需要复位数据位。
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) full <= 1'b0;
    else full <= push | (full & ~pop);
  end

  // 03 载荷打包。输入与输出字段从高位到低位一一对应。
  wire [144:0] incoming = {
      io_enq_bits_data_i,
      1'd1,
      io_enq_bits_strb_i
  };
  reg [144:0] stored;

  always @(posedge clock_i) begin
    if (push) stored <= incoming;
  end

  assign {
      io_deq_bits_data_o,
      io_deq_bits_last_o,
      io_deq_bits_strb_o
  } = stored;
endmodule
