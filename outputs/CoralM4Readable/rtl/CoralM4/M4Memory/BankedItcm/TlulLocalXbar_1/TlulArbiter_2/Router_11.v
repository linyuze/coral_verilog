// Coral M4 · Router_11
// 原始实现  hdl/chisel/src/common/Router.scala
// 响应分发。source 低位记录发起人，未分配的编码不接收。
module Router_11 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // in
  output wire            io_in_ready_o,  // 输出 in 就绪
  input  wire            io_in_valid_i,  // 输入 in 有效
  input  wire [2:0]      io_in_bits_opcode_i,  // 输入 in 位域 操作码
  input  wire [2:0]      io_in_bits_param_i,  // 输入 in 位域 param
  input  wire [3:0]      io_in_bits_size_i,  // 输入 in 位域 长度
  input  wire [8:0]      io_in_bits_source_i,  // 输入 in 位域 源
  input  wire            io_in_bits_sink_i,  // 输入 in 位域 sink
  input  wire [127:0]    io_in_bits_data_i,  // 输入 in 位域 数据
  input  wire            io_in_bits_error_i,  // 输入 in 位域 错误

  // out_0
  input  wire            io_out_0_ready_i,  // 输入 out 就绪
  output wire            io_out_0_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_0_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [2:0]      io_out_0_bits_param_o,  // 输出 out 位域 param
  output wire [3:0]      io_out_0_bits_size_o,  // 输出 out 位域 长度
  output wire [8:0]      io_out_0_bits_source_o,  // 输出 out 位域 源
  output wire            io_out_0_bits_sink_o,  // 输出 out 位域 sink
  output wire [127:0]    io_out_0_bits_data_o,  // 输出 out 位域 数据
  output wire            io_out_0_bits_error_o,  // 输出 out 位域 错误

  // out_1
  input  wire            io_out_1_ready_i,  // 输入 out 就绪
  output wire            io_out_1_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_1_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [2:0]      io_out_1_bits_param_o,  // 输出 out 位域 param
  output wire [3:0]      io_out_1_bits_size_o,  // 输出 out 位域 长度
  output wire [8:0]      io_out_1_bits_source_o,  // 输出 out 位域 源
  output wire            io_out_1_bits_sink_o,  // 输出 out 位域 sink
  output wire [127:0]    io_out_1_bits_data_o,  // 输出 out 位域 数据
  output wire            io_out_1_bits_error_o,  // 输出 out 位域 错误

  // out_2
  input  wire            io_out_2_ready_i,  // 输入 out 就绪
  output wire            io_out_2_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_2_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [2:0]      io_out_2_bits_param_o,  // 输出 out 位域 param
  output wire [3:0]      io_out_2_bits_size_o,  // 输出 out 位域 长度
  output wire [8:0]      io_out_2_bits_source_o,  // 输出 out 位域 源
  output wire            io_out_2_bits_sink_o,  // 输出 out 位域 sink
  output wire [127:0]    io_out_2_bits_data_o,  // 输出 out 位域 数据
  output wire            io_out_2_bits_error_o,  // 输出 out 位域 错误

  // out_3
  input  wire            io_out_3_ready_i,  // 输入 out 就绪
  output wire            io_out_3_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_3_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [2:0]      io_out_3_bits_param_o,  // 输出 out 位域 param
  output wire [3:0]      io_out_3_bits_size_o,  // 输出 out 位域 长度
  output wire [8:0]      io_out_3_bits_source_o,  // 输出 out 位域 源
  output wire            io_out_3_bits_sink_o,  // 输出 out 位域 sink
  output wire [127:0]    io_out_3_bits_data_o,  // 输出 out 位域 数据
  output wire            io_out_3_bits_error_o,  // 输出 out 位域 错误

  // out_4
  input  wire            io_out_4_ready_i,  // 输入 out 就绪
  output wire            io_out_4_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_4_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [2:0]      io_out_4_bits_param_o,  // 输出 out 位域 param
  output wire [3:0]      io_out_4_bits_size_o,  // 输出 out 位域 长度
  output wire [8:0]      io_out_4_bits_source_o,  // 输出 out 位域 源
  output wire            io_out_4_bits_sink_o,  // 输出 out 位域 sink
  output wire [127:0]    io_out_4_bits_data_o,  // 输出 out 位域 数据
  output wire            io_out_4_bits_error_o  // 输出 out 位域 错误
);

  wire [2:0] origin = io_in_bits_source_i[2:0];
  wire [4:0] route;
  assign route[0] = origin == 3'd0;
  assign route[1] = origin == 3'd1;
  assign route[2] = origin == 3'd2;
  assign route[3] = origin == 3'd3;
  assign route[4] = origin == 3'd4;

  // 选中出口的 ready 决定入口是否可以前进。
  assign io_in_ready_o = |(route & {io_out_4_ready_i, io_out_3_ready_i, io_out_2_ready_i, io_out_1_ready_i, io_out_0_ready_i});

  // 出口 0
  assign io_out_0_valid_o = io_in_valid_i & route[0];
  assign io_out_0_bits_opcode_o = io_in_bits_opcode_i;
  assign io_out_0_bits_param_o = io_in_bits_param_i;
  assign io_out_0_bits_size_o = io_in_bits_size_i;
  assign io_out_0_bits_source_o = io_in_bits_source_i;
  assign io_out_0_bits_sink_o = io_in_bits_sink_i;
  assign io_out_0_bits_data_o = io_in_bits_data_i;
  assign io_out_0_bits_error_o = io_in_bits_error_i;

  // 出口 1
  assign io_out_1_valid_o = io_in_valid_i & route[1];
  assign io_out_1_bits_opcode_o = io_in_bits_opcode_i;
  assign io_out_1_bits_param_o = io_in_bits_param_i;
  assign io_out_1_bits_size_o = io_in_bits_size_i;
  assign io_out_1_bits_source_o = io_in_bits_source_i;
  assign io_out_1_bits_sink_o = io_in_bits_sink_i;
  assign io_out_1_bits_data_o = io_in_bits_data_i;
  assign io_out_1_bits_error_o = io_in_bits_error_i;

  // 出口 2
  assign io_out_2_valid_o = io_in_valid_i & route[2];
  assign io_out_2_bits_opcode_o = io_in_bits_opcode_i;
  assign io_out_2_bits_param_o = io_in_bits_param_i;
  assign io_out_2_bits_size_o = io_in_bits_size_i;
  assign io_out_2_bits_source_o = io_in_bits_source_i;
  assign io_out_2_bits_sink_o = io_in_bits_sink_i;
  assign io_out_2_bits_data_o = io_in_bits_data_i;
  assign io_out_2_bits_error_o = io_in_bits_error_i;

  // 出口 3
  assign io_out_3_valid_o = io_in_valid_i & route[3];
  assign io_out_3_bits_opcode_o = io_in_bits_opcode_i;
  assign io_out_3_bits_param_o = io_in_bits_param_i;
  assign io_out_3_bits_size_o = io_in_bits_size_i;
  assign io_out_3_bits_source_o = io_in_bits_source_i;
  assign io_out_3_bits_sink_o = io_in_bits_sink_i;
  assign io_out_3_bits_data_o = io_in_bits_data_i;
  assign io_out_3_bits_error_o = io_in_bits_error_i;

  // 出口 4
  assign io_out_4_valid_o = io_in_valid_i & route[4];
  assign io_out_4_bits_opcode_o = io_in_bits_opcode_i;
  assign io_out_4_bits_param_o = io_in_bits_param_i;
  assign io_out_4_bits_size_o = io_in_bits_size_i;
  assign io_out_4_bits_source_o = io_in_bits_source_i;
  assign io_out_4_bits_sink_o = io_in_bits_sink_i;
  assign io_out_4_bits_data_o = io_in_bits_data_i;
  assign io_out_4_bits_error_o = io_in_bits_error_i;
endmodule
