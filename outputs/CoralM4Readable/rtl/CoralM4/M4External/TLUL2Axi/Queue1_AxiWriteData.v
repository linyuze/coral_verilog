// Coral M4 · Queue1_AxiWriteData
// 1 项队列。写入后下一拍可见。满时可同拍取旧换新。
module Queue1_AxiWriteData (
  input  wire            clock,
  input  wire            reset,

  // enq
  output wire            io_enq_ready,
  input  wire            io_enq_valid,
  input  wire [127:0]    io_enq_bits_data,
  input  wire [15:0]     io_enq_bits_strb,

  // deq
  input  wire            io_deq_ready,
  output wire            io_deq_valid,
  output wire [127:0]    io_deq_bits_data,
  output wire            io_deq_bits_last,
  output wire [15:0]     io_deq_bits_strb
);

  reg full;
  wire empty = ~full;

  // 01 接口握手。push 和 pop 只统计真正进入存储的事务。
  wire accept = ~full | io_deq_ready;
  assign io_enq_ready = accept;
  assign io_deq_valid = ~empty;
  wire pop  = ~empty & io_deq_ready;
  wire push = accept & io_enq_valid;

  // 02 控制状态。复位清空队列，不需要复位数据位。
  always @(posedge clock or posedge reset) begin
    if (reset) full <= 1'b0;
    else full <= push | (full & ~pop);
  end

  // 03 载荷打包。输入与输出字段从高位到低位一一对应。
  wire [144:0] incoming = {
      io_enq_bits_data,
      1'd1,
      io_enq_bits_strb
  };
  reg [144:0] stored;

  always @(posedge clock) begin
    if (push) stored <= incoming;
  end

  assign {
      io_deq_bits_data,
      io_deq_bits_last,
      io_deq_bits_strb
  } = stored;
endmodule
