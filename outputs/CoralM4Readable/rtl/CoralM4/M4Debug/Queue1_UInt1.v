// Coral M4 · Queue1_UInt1
// 1 项队列。写入后下一拍可见。满时先出队，下一拍才能再写。
module Queue1_UInt1 (
  input  wire            clock,
  input  wire            reset,

  // enq
  output wire            io_enq_ready,
  input  wire            io_enq_valid,
  input  wire            io_enq_bits,

  // deq
  input  wire            io_deq_ready,
  output wire            io_deq_valid,
  output wire            io_deq_bits
);

  reg full;
  wire empty = ~full;

  // 01 接口握手。push 和 pop 只统计真正进入存储的事务。
  wire accept = ~full;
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
  wire  incoming = io_enq_bits;
  reg  stored;

  always @(posedge clock) begin
    if (push) stored <= incoming;
  end

  assign io_deq_bits = stored;
endmodule
