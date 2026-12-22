// Coral M4 · Queue2_TileLink_A_ChannelBase
// 2 项队列。写入后下一拍可见。满时先出队，下一拍才能再写。
module Queue2_TileLink_A_ChannelBase (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // enq
  output wire            io_enq_ready_o,  // 输出 enq 就绪
  input  wire            io_enq_valid_i,  // 输入 enq 有效
  input  wire [2:0]      io_enq_bits_opcode_i,  // 输入 enq 位域 操作码
  input  wire [2:0]      io_enq_bits_param_i,  // 输入 enq 位域 param
  input  wire [3:0]      io_enq_bits_size_i,  // 输入 enq 位域 长度
  input  wire [5:0]      io_enq_bits_source_i,  // 输入 enq 位域 源
  input  wire [31:0]     io_enq_bits_address_i,  // 输入 enq 位域 地址
  input  wire [15:0]     io_enq_bits_mask_i,  // 输入 enq 位域 掩码
  input  wire [127:0]    io_enq_bits_data_i,  // 输入 enq 位域 数据
  input  wire [3:0]      io_enq_bits_user_instr_type_i,  // 输入 enq 位域 user instr type

  // deq
  input  wire            io_deq_ready_i,  // 输入 deq 就绪
  output wire            io_deq_valid_o,  // 输出 deq 有效
  output wire [2:0]      io_deq_bits_opcode_o,  // 输出 deq 位域 操作码
  output wire [3:0]      io_deq_bits_size_o,  // 输出 deq 位域 长度
  output wire [5:0]      io_deq_bits_source_o,  // 输出 deq 位域 源
  output wire [31:0]     io_deq_bits_address_o,  // 输出 deq 位域 地址
  output wire [15:0]     io_deq_bits_mask_o,  // 输出 deq 位域 掩码
  output wire [127:0]    io_deq_bits_data_o,  // 输出 deq 位域 数据
  output wire [3:0]      io_deq_bits_user_instr_type_o  // 输出 deq 位域 user instr type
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
  assign io_enq_ready_o = accept;
  assign io_deq_valid_o = ~empty;
  wire pop  = ~empty & io_deq_ready_i;
  wire push = accept & io_enq_valid_i;

  // 02 控制状态。复位清空队列，不需要复位数据位。
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) head <= 0;
    else if (pop) head <= head + 1'b1;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) tail <= 0;
    else if (push) tail <= tail + 1'b1;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) last_was_push <= 0;
    else if (push ^ pop) last_was_push <= push;
  end

  // 03 载荷打包。输入与输出字段从高位到低位一一对应。
  wire [192:0] incoming = {
      io_enq_bits_opcode_i,
      io_enq_bits_size_i,
      io_enq_bits_source_i,
      io_enq_bits_address_i,
      io_enq_bits_mask_i,
      io_enq_bits_data_i,
      io_enq_bits_user_instr_type_i
  };
  wire [192:0] stored;
  ram_2x193 ram_ext (
      .R0_clk_i(clock_i), .R0_en_i(1'b1), .R0_addr_i(head), .R0_data_o(stored),
      .W0_clk_i(clock_i), .W0_en_i(push), .W0_addr_i(tail), .W0_data_i(incoming)
  );

  assign {
      io_deq_bits_opcode_o,
      io_deq_bits_size_o,
      io_deq_bits_source_o,
      io_deq_bits_address_o,
      io_deq_bits_mask_o,
      io_deq_bits_data_o,
      io_deq_bits_user_instr_type_o
  } = stored;
endmodule
