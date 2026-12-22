// Coral M4 · Queue1_TileLink_D_ChannelBase_2
// 1 项队列。空时允许同拍直通。满时可同拍取旧换新。
module Queue1_TileLink_D_ChannelBase_2 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // enq
  output wire            io_enq_ready_o,  // 输出 enq 就绪
  input  wire            io_enq_valid_i,  // 输入 enq 有效
  input  wire [2:0]      io_enq_bits_opcode_i,  // 输入 enq 位域 操作码
  input  wire [3:0]      io_enq_bits_size_i,  // 输入 enq 位域 长度
  input  wire [8:0]      io_enq_bits_source_i,  // 输入 enq 位域 源
  input  wire [127:0]    io_enq_bits_data_i,  // 输入 enq 位域 数据

  // deq
  input  wire            io_deq_ready_i,  // 输入 deq 就绪
  output wire            io_deq_valid_o,  // 输出 deq 有效
  output wire [2:0]      io_deq_bits_opcode_o,  // 输出 deq 位域 操作码
  output wire [2:0]      io_deq_bits_param_o,  // 输出 deq 位域 param
  output wire [3:0]      io_deq_bits_size_o,  // 输出 deq 位域 长度
  output wire [8:0]      io_deq_bits_source_o,  // 输出 deq 位域 源
  output wire            io_deq_bits_sink_o,  // 输出 deq 位域 sink
  output wire [127:0]    io_deq_bits_data_o,  // 输出 deq 位域 数据
  output wire            io_deq_bits_error_o,  // 输出 deq 位域 错误
  output wire            io_count_o  // 输出 计数
);

  reg full;
  wire empty = ~full;

  // 01 接口握手。push 和 pop 只统计真正进入存储的事务。
  wire accept = ~full | io_deq_ready_i;
  assign io_enq_ready_o = accept;
  assign io_count_o = full;
  assign io_deq_valid_o = ~empty | io_enq_valid_i;
  wire pop  = ~empty & io_deq_ready_i;
  wire push = accept & io_enq_valid_i & ~(empty & io_deq_ready_i);

  // 02 控制状态。复位清空队列，不需要复位数据位。
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) full <= 1'b0;
    else full <= push | (full & ~pop);
  end

  // 03 载荷打包。输入与输出字段从高位到低位一一对应。
  wire [148:0] incoming = {
      io_enq_bits_opcode_i,
      3'd0,
      io_enq_bits_size_i,
      io_enq_bits_source_i,
      1'd0,
      io_enq_bits_data_i,
      1'd0
  };
  reg [148:0] stored;

  always @(posedge clock_i) begin
    if (push) stored <= incoming;
  end

  assign {
      io_deq_bits_opcode_o,
      io_deq_bits_param_o,
      io_deq_bits_size_o,
      io_deq_bits_source_o,
      io_deq_bits_sink_o,
      io_deq_bits_data_o,
      io_deq_bits_error_o
  } = empty ? incoming : stored;
endmodule
