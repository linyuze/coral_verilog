// Coral M4 · Queue1_AxiAddressGeneratorBeat
// 1 项队列。写入后下一拍可见。满时可同拍取旧换新。
module Queue1_AxiAddressGeneratorBeat (
  input  wire            clock,
  input  wire            reset,

  // enq
  input  wire            io_enq_valid,
  input  wire [31:0]     io_enq_bits_addr_addr,
  input  wire [2:0]      io_enq_bits_addr_prot,
  input  wire [5:0]      io_enq_bits_addr_id,
  input  wire [7:0]      io_enq_bits_addr_len,
  input  wire [2:0]      io_enq_bits_addr_size,
  input  wire [1:0]      io_enq_bits_addr_burst,
  input  wire            io_enq_bits_addr_lock,
  input  wire [3:0]      io_enq_bits_addr_cache,
  input  wire [3:0]      io_enq_bits_addr_qos,
  input  wire [3:0]      io_enq_bits_addr_region,
  input  wire [31:0]     io_enq_bits_wrapMask,

  // deq
  input  wire            io_deq_ready,
  output wire            io_deq_valid,
  output wire [31:0]     io_deq_bits_addr_addr,
  output wire [2:0]      io_deq_bits_addr_prot,
  output wire [5:0]      io_deq_bits_addr_id,
  output wire [7:0]      io_deq_bits_addr_len,
  output wire [2:0]      io_deq_bits_addr_size,
  output wire [1:0]      io_deq_bits_addr_burst,
  output wire            io_deq_bits_addr_lock,
  output wire [3:0]      io_deq_bits_addr_cache,
  output wire [3:0]      io_deq_bits_addr_qos,
  output wire [3:0]      io_deq_bits_addr_region,
  output wire [31:0]     io_deq_bits_wrapMask
);

  reg full;
  wire empty = ~full;

  // 01 接口握手。push 和 pop 只统计真正进入存储的事务。
  wire accept = ~full | io_deq_ready;
  assign io_deq_valid = ~empty;
  wire pop  = ~empty & io_deq_ready;
  wire push = accept & io_enq_valid;

  // 02 控制状态。复位清空队列，不需要复位数据位。
  always @(posedge clock or posedge reset) begin
    if (reset) full <= 1'b0;
    else full <= push | (full & ~pop);
  end

  // 03 载荷打包。输入与输出字段从高位到低位一一对应。
  wire [98:0] incoming = {
      io_enq_bits_addr_addr,
      io_enq_bits_addr_prot,
      io_enq_bits_addr_id,
      io_enq_bits_addr_len,
      io_enq_bits_addr_size,
      io_enq_bits_addr_burst,
      io_enq_bits_addr_lock,
      io_enq_bits_addr_cache,
      io_enq_bits_addr_qos,
      io_enq_bits_addr_region,
      io_enq_bits_wrapMask
  };
  reg [98:0] stored;

  always @(posedge clock) begin
    if (push) stored <= incoming;
  end

  assign {
      io_deq_bits_addr_addr,
      io_deq_bits_addr_prot,
      io_deq_bits_addr_id,
      io_deq_bits_addr_len,
      io_deq_bits_addr_size,
      io_deq_bits_addr_burst,
      io_deq_bits_addr_lock,
      io_deq_bits_addr_cache,
      io_deq_bits_addr_qos,
      io_deq_bits_addr_region,
      io_deq_bits_wrapMask
  } = stored;
endmodule
