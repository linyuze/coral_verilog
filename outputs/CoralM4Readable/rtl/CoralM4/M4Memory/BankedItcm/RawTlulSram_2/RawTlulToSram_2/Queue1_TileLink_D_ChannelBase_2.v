// Coral M4 · Queue1_TileLink_D_ChannelBase_2
// 1 项队列。空时允许同拍直通。满时可同拍取旧换新。
module Queue1_TileLink_D_ChannelBase_2 (
  input  wire            clock,
  input  wire            reset,

  // enq
  output wire            io_enq_ready,
  input  wire            io_enq_valid,
  input  wire [2:0]      io_enq_bits_opcode,
  input  wire [3:0]      io_enq_bits_size,
  input  wire [8:0]      io_enq_bits_source,
  input  wire [127:0]    io_enq_bits_data,

  // deq
  input  wire            io_deq_ready,
  output wire            io_deq_valid,
  output wire [2:0]      io_deq_bits_opcode,
  output wire [2:0]      io_deq_bits_param,
  output wire [3:0]      io_deq_bits_size,
  output wire [8:0]      io_deq_bits_source,
  output wire            io_deq_bits_sink,
  output wire [127:0]    io_deq_bits_data,
  output wire            io_deq_bits_error,
  output wire            io_count
);

  reg full;
  wire empty = ~full;

  // 01 接口握手。push 和 pop 只统计真正进入存储的事务。
  wire accept = ~full | io_deq_ready;
  assign io_enq_ready = accept;
  assign io_count = full;
  assign io_deq_valid = ~empty | io_enq_valid;
  wire pop  = ~empty & io_deq_ready;
  wire push = accept & io_enq_valid & ~(empty & io_deq_ready);

  // 02 控制状态。复位清空队列，不需要复位数据位。
  always @(posedge clock or posedge reset) begin
    if (reset) full <= 1'b0;
    else full <= push | (full & ~pop);
  end

  // 03 载荷打包。输入与输出字段从高位到低位一一对应。
  wire [148:0] incoming = {
      io_enq_bits_opcode,
      3'd0,
      io_enq_bits_size,
      io_enq_bits_source,
      1'd0,
      io_enq_bits_data,
      1'd0
  };
  reg [148:0] stored;

  always @(posedge clock) begin
    if (push) stored <= incoming;
  end

  assign {
      io_deq_bits_opcode,
      io_deq_bits_param,
      io_deq_bits_size,
      io_deq_bits_source,
      io_deq_bits_sink,
      io_deq_bits_data,
      io_deq_bits_error
  } = empty ? incoming : stored;
endmodule
