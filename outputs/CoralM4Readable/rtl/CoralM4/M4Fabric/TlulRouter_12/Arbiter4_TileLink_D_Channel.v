// Coral M4 · Arbiter4_TileLink_D_Channel
// 4 路固定优先级仲裁。0 号最高，ready 逆向返回。
module Arbiter4_TileLink_D_Channel (

  // in_0
  output wire            io_in_0_ready_o,  // 输出 in 就绪
  input  wire            io_in_0_valid_i,  // 输入 in 有效
  input  wire [2:0]      io_in_0_bits_opcode_i,  // 输入 in 位域 操作码
  input  wire [2:0]      io_in_0_bits_param_i,  // 输入 in 位域 param
  input  wire [3:0]      io_in_0_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_0_bits_source_i,  // 输入 in 位域 源
  input  wire            io_in_0_bits_sink_i,  // 输入 in 位域 sink
  input  wire [127:0]    io_in_0_bits_data_i,  // 输入 in 位域 数据
  input  wire            io_in_0_bits_error_i,  // 输入 in 位域 错误

  // in_1
  output wire            io_in_1_ready_o,  // 输出 in 就绪
  input  wire            io_in_1_valid_i,  // 输入 in 有效
  input  wire [2:0]      io_in_1_bits_opcode_i,  // 输入 in 位域 操作码
  input  wire [2:0]      io_in_1_bits_param_i,  // 输入 in 位域 param
  input  wire [3:0]      io_in_1_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_1_bits_source_i,  // 输入 in 位域 源
  input  wire            io_in_1_bits_sink_i,  // 输入 in 位域 sink
  input  wire [127:0]    io_in_1_bits_data_i,  // 输入 in 位域 数据
  input  wire            io_in_1_bits_error_i,  // 输入 in 位域 错误

  // in_2
  output wire            io_in_2_ready_o,  // 输出 in 就绪
  input  wire            io_in_2_valid_i,  // 输入 in 有效
  input  wire [2:0]      io_in_2_bits_opcode_i,  // 输入 in 位域 操作码
  input  wire [2:0]      io_in_2_bits_param_i,  // 输入 in 位域 param
  input  wire [3:0]      io_in_2_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_2_bits_source_i,  // 输入 in 位域 源
  input  wire            io_in_2_bits_sink_i,  // 输入 in 位域 sink
  input  wire [127:0]    io_in_2_bits_data_i,  // 输入 in 位域 数据
  input  wire            io_in_2_bits_error_i,  // 输入 in 位域 错误

  // in_3
  output wire            io_in_3_ready_o,  // 输出 in 就绪
  input  wire            io_in_3_valid_i,  // 输入 in 有效
  input  wire [2:0]      io_in_3_bits_opcode_i,  // 输入 in 位域 操作码
  input  wire [3:0]      io_in_3_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_3_bits_source_i,  // 输入 in 位域 源
  input  wire            io_in_3_bits_error_i,  // 输入 in 位域 错误

  // out
  input  wire            io_out_ready_i,  // 输入 out 就绪
  output wire            io_out_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [2:0]      io_out_bits_param_o,  // 输出 out 位域 param
  output wire [3:0]      io_out_bits_size_o,  // 输出 out 位域 长度
  output wire [5:0]      io_out_bits_source_o,  // 输出 out 位域 源
  output wire            io_out_bits_sink_o,  // 输出 out 位域 sink
  output wire [127:0]    io_out_bits_data_o,  // 输出 out 位域 数据
  output wire            io_out_bits_error_o  // 输出 out 位域 错误
);

  // 01 自低编号向高编号传递许可。只有排在前面的请求会阻挡本路。
  wire [4:0] eligible;
  assign eligible[0] = 1'b1;
  assign eligible[1] = eligible[0] & ~io_in_0_valid_i;
  assign eligible[2] = eligible[1] & ~io_in_1_valid_i;
  assign eligible[3] = eligible[2] & ~io_in_2_valid_i;
  assign eligible[4] = eligible[3] & ~io_in_3_valid_i;
  assign io_out_valid_o = ~eligible[4];

  assign io_in_0_ready_o = eligible[0] & io_out_ready_i;
  assign io_in_1_ready_o = eligible[1] & io_out_ready_i;
  assign io_in_2_ready_o = eligible[2] & io_out_ready_i;
  assign io_in_3_ready_o = eligible[3] & io_out_ready_i;

  // 空闲时沿用末路载荷，此时 valid 为零。
  wire [1:0] selected =
      io_in_0_valid_i ? 2'd0 :
      io_in_1_valid_i ? 2'd1 :
      io_in_2_valid_i ? 2'd2 :
                      2'd3;

  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [145:0] payload_0 = {
      io_in_0_bits_opcode_i,
      io_in_0_bits_param_i,
      io_in_0_bits_size_i,
      io_in_0_bits_source_i,
      io_in_0_bits_sink_i,
      io_in_0_bits_data_i,
      io_in_0_bits_error_i
  };
  wire [145:0] payload_1 = {
      io_in_1_bits_opcode_i,
      io_in_1_bits_param_i,
      io_in_1_bits_size_i,
      io_in_1_bits_source_i,
      io_in_1_bits_sink_i,
      io_in_1_bits_data_i,
      io_in_1_bits_error_i
  };
  wire [145:0] payload_2 = {
      io_in_2_bits_opcode_i,
      io_in_2_bits_param_i,
      io_in_2_bits_size_i,
      io_in_2_bits_source_i,
      io_in_2_bits_sink_i,
      io_in_2_bits_data_i,
      io_in_2_bits_error_i
  };
  wire [145:0] payload_3 = {
      io_in_3_bits_opcode_i,
      3'd0,
      io_in_3_bits_size_i,
      io_in_3_bits_source_i,
      1'd0,
      128'd0,
      io_in_3_bits_error_i
  };

  assign {
      io_out_bits_opcode_o,
      io_out_bits_param_o,
      io_out_bits_size_o,
      io_out_bits_source_o,
      io_out_bits_sink_o,
      io_out_bits_data_o,
      io_out_bits_error_o
  } =
      (selected == 0) ? payload_0 :
      (selected == 1) ? payload_1 :
      (selected == 2) ? payload_2 :
                        payload_3;
endmodule
