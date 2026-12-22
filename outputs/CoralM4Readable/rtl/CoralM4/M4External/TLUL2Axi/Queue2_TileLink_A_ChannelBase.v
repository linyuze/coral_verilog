// Coral M4 · Queue2_TileLink_A_ChannelBase
// 2 项队列。写入后下一拍可见。满时先出队，下一拍才能再写。
module Queue2_TileLink_A_ChannelBase (
  input  wire            clock,
  input  wire            reset,

  // enq
  output wire            io_enq_ready,
  input  wire            io_enq_valid,
  input  wire [2:0]      io_enq_bits_opcode,
  input  wire [2:0]      io_enq_bits_param,
  input  wire [3:0]      io_enq_bits_size,
  input  wire [5:0]      io_enq_bits_source,
  input  wire [31:0]     io_enq_bits_address,
  input  wire [15:0]     io_enq_bits_mask,
  input  wire [127:0]    io_enq_bits_data,
  input  wire [3:0]      io_enq_bits_user_instr_type,

  // deq
  input  wire            io_deq_ready,
  output wire            io_deq_valid,
  output wire [2:0]      io_deq_bits_opcode,
  output wire [3:0]      io_deq_bits_size,
  output wire [5:0]      io_deq_bits_source,
  output wire [31:0]     io_deq_bits_address,
  output wire [15:0]     io_deq_bits_mask,
  output wire [127:0]    io_deq_bits_data,
  output wire [3:0]      io_deq_bits_user_instr_type
);

  // 指针相等可能是空也可能是满。最后一次单向传输决定二者。
  reg  head;
  reg  tail;
  reg last_was_push;
  wire equal = head == tail;
  wire empty = equal & ~last_was_push;
  wire full  = equal &  last_was_push;

  // 01 接口握手。push 和 pop 只统计真正进入存储的事务。
  wire accept = ~full;
  assign io_enq_ready = accept;
  assign io_deq_valid = ~empty;
  wire pop  = ~empty & io_deq_ready;
  wire push = accept & io_enq_valid;

  // 02 控制状态。复位清空队列，不需要复位数据位。
  always @(posedge clock or posedge reset) begin
    if (reset) head <= 0;
    else if (pop) head <= head + 1'b1;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) tail <= 0;
    else if (push) tail <= tail + 1'b1;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) last_was_push <= 0;
    else if (push ^ pop) last_was_push <= push;
  end

  // 03 载荷打包。输入与输出字段从高位到低位一一对应。
  wire [192:0] incoming = {
      io_enq_bits_opcode,
      io_enq_bits_size,
      io_enq_bits_source,
      io_enq_bits_address,
      io_enq_bits_mask,
      io_enq_bits_data,
      io_enq_bits_user_instr_type
  };
  wire [192:0] stored;
  ram_2x193 ram_ext (
      .R0_clk(clock), .R0_en(1'b1), .R0_addr(head), .R0_data(stored),
      .W0_clk(clock), .W0_en(push), .W0_addr(tail), .W0_data(incoming)
  );

  assign {
      io_deq_bits_opcode,
      io_deq_bits_size,
      io_deq_bits_source,
      io_deq_bits_address,
      io_deq_bits_mask,
      io_deq_bits_data,
      io_deq_bits_user_instr_type
  } = stored;
endmodule
