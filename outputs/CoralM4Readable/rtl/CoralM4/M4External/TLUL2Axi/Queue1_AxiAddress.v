// Coral M4 · Queue1_AxiAddress
// 1 项队列。写入后下一拍可见。满时可同拍取旧换新。
module Queue1_AxiAddress (
  input  wire            clock,
  input  wire            reset,

  // enq
  output wire            io_enq_ready,
  input  wire            io_enq_valid,
  input  wire [31:0]     io_enq_bits_addr,
  input  wire [2:0]      io_enq_bits_prot,
  input  wire [5:0]      io_enq_bits_id,
  input  wire [2:0]      io_enq_bits_size,

  // deq
  input  wire            io_deq_ready,
  output wire            io_deq_valid,
  output wire [31:0]     io_deq_bits_addr,
  output wire [2:0]      io_deq_bits_prot,
  output wire [5:0]      io_deq_bits_id,
  output wire [7:0]      io_deq_bits_len,
  output wire [2:0]      io_deq_bits_size,
  output wire [1:0]      io_deq_bits_burst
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
  wire [53:0] incoming = {
      io_enq_bits_addr,
      io_enq_bits_prot,
      io_enq_bits_id,
      8'd0,
      io_enq_bits_size,
      2'd1
  };
  reg [53:0] stored;

  always @(posedge clock) begin
    if (push) stored <= incoming;
  end

  assign {
      io_deq_bits_addr,
      io_deq_bits_prot,
      io_deq_bits_id,
      io_deq_bits_len,
      io_deq_bits_size,
      io_deq_bits_burst
  } = stored;
endmodule
