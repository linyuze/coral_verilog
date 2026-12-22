// Coral M4 · Arbiter5_TileLink_A_Channel
// 5 路固定优先级仲裁。0 号最高，ready 逆向返回。
module Arbiter5_TileLink_A_Channel (

  // in_0
  output wire            io_in_0_ready_o,  // 输出 in 就绪
  input  wire            io_in_0_valid_i,  // 输入 in 有效
  input  wire [2:0]      io_in_0_bits_opcode_i,  // 输入 in 位域 操作码
  input  wire [3:0]      io_in_0_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_0_bits_source_i,  // 输入 in 位域 源
  input  wire [31:0]     io_in_0_bits_address_i,  // 输入 in 位域 地址
  input  wire [15:0]     io_in_0_bits_mask_i,  // 输入 in 位域 掩码
  input  wire [127:0]    io_in_0_bits_data_i,  // 输入 in 位域 数据

  // in_1
  output wire            io_in_1_ready_o,  // 输出 in 就绪
  input  wire            io_in_1_valid_i,  // 输入 in 有效
  input  wire [2:0]      io_in_1_bits_opcode_i,  // 输入 in 位域 操作码
  input  wire [3:0]      io_in_1_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_1_bits_source_i,  // 输入 in 位域 源
  input  wire [31:0]     io_in_1_bits_address_i,  // 输入 in 位域 地址
  input  wire [15:0]     io_in_1_bits_mask_i,  // 输入 in 位域 掩码
  input  wire [127:0]    io_in_1_bits_data_i,  // 输入 in 位域 数据

  // in_2
  output wire            io_in_2_ready_o,  // 输出 in 就绪
  input  wire            io_in_2_valid_i,  // 输入 in 有效
  input  wire [2:0]      io_in_2_bits_opcode_i,  // 输入 in 位域 操作码
  input  wire [3:0]      io_in_2_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_2_bits_source_i,  // 输入 in 位域 源
  input  wire [31:0]     io_in_2_bits_address_i,  // 输入 in 位域 地址
  input  wire [15:0]     io_in_2_bits_mask_i,  // 输入 in 位域 掩码
  input  wire [127:0]    io_in_2_bits_data_i,  // 输入 in 位域 数据

  // in_3
  output wire            io_in_3_ready_o,  // 输出 in 就绪
  input  wire            io_in_3_valid_i,  // 输入 in 有效
  input  wire [2:0]      io_in_3_bits_opcode_i,  // 输入 in 位域 操作码
  input  wire [3:0]      io_in_3_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_3_bits_source_i,  // 输入 in 位域 源
  input  wire [31:0]     io_in_3_bits_address_i,  // 输入 in 位域 地址
  input  wire [15:0]     io_in_3_bits_mask_i,  // 输入 in 位域 掩码
  input  wire [127:0]    io_in_3_bits_data_i,  // 输入 in 位域 数据

  // in_4
  output wire            io_in_4_ready_o,  // 输出 in 就绪
  input  wire            io_in_4_valid_i,  // 输入 in 有效
  input  wire [2:0]      io_in_4_bits_opcode_i,  // 输入 in 位域 操作码
  input  wire [3:0]      io_in_4_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_4_bits_source_i,  // 输入 in 位域 源
  input  wire [31:0]     io_in_4_bits_address_i,  // 输入 in 位域 地址
  input  wire [15:0]     io_in_4_bits_mask_i,  // 输入 in 位域 掩码
  input  wire [127:0]    io_in_4_bits_data_i,  // 输入 in 位域 数据

  // out
  input  wire            io_out_ready_i,  // 输入 out 就绪
  output wire            io_out_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [3:0]      io_out_bits_size_o,  // 输出 out 位域 长度
  output wire [5:0]      io_out_bits_source_o,  // 输出 out 位域 源
  output wire [31:0]     io_out_bits_address_o,  // 输出 out 位域 地址
  output wire [15:0]     io_out_bits_mask_o,  // 输出 out 位域 掩码
  output wire [127:0]    io_out_bits_data_o,  // 输出 out 位域 数据
  output wire [2:0]      io_chosen_o  // 输出 chosen
);

  // 01 自低编号向高编号传递许可。只有排在前面的请求会阻挡本路。
  wire [5:0] eligible;
  assign eligible[0] = 1'b1;
  assign eligible[1] = eligible[0] & ~io_in_0_valid_i;
  assign eligible[2] = eligible[1] & ~io_in_1_valid_i;
  assign eligible[3] = eligible[2] & ~io_in_2_valid_i;
  assign eligible[4] = eligible[3] & ~io_in_3_valid_i;
  assign eligible[5] = eligible[4] & ~io_in_4_valid_i;
  assign io_out_valid_o = ~eligible[5];

  assign io_in_0_ready_o = eligible[0] & io_out_ready_i;
  assign io_in_1_ready_o = eligible[1] & io_out_ready_i;
  assign io_in_2_ready_o = eligible[2] & io_out_ready_i;
  assign io_in_3_ready_o = eligible[3] & io_out_ready_i;
  assign io_in_4_ready_o = eligible[4] & io_out_ready_i;

  // 空闲时沿用末路载荷，此时 valid 为零。
  wire [2:0] selected =
      io_in_0_valid_i ? 3'd0 :
      io_in_1_valid_i ? 3'd1 :
      io_in_2_valid_i ? 3'd2 :
      io_in_3_valid_i ? 3'd3 :
                      3'd4;
  assign io_chosen_o = selected;

  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [188:0] payload_0 = {
      io_in_0_bits_opcode_i,
      io_in_0_bits_size_i,
      io_in_0_bits_source_i,
      io_in_0_bits_address_i,
      io_in_0_bits_mask_i,
      io_in_0_bits_data_i
  };
  wire [188:0] payload_1 = {
      io_in_1_bits_opcode_i,
      io_in_1_bits_size_i,
      io_in_1_bits_source_i,
      io_in_1_bits_address_i,
      io_in_1_bits_mask_i,
      io_in_1_bits_data_i
  };
  wire [188:0] payload_2 = {
      io_in_2_bits_opcode_i,
      io_in_2_bits_size_i,
      io_in_2_bits_source_i,
      io_in_2_bits_address_i,
      io_in_2_bits_mask_i,
      io_in_2_bits_data_i
  };
  wire [188:0] payload_3 = {
      io_in_3_bits_opcode_i,
      io_in_3_bits_size_i,
      io_in_3_bits_source_i,
      io_in_3_bits_address_i,
      io_in_3_bits_mask_i,
      io_in_3_bits_data_i
  };
  wire [188:0] payload_4 = {
      io_in_4_bits_opcode_i,
      io_in_4_bits_size_i,
      io_in_4_bits_source_i,
      io_in_4_bits_address_i,
      io_in_4_bits_mask_i,
      io_in_4_bits_data_i
  };

  assign {
      io_out_bits_opcode_o,
      io_out_bits_size_o,
      io_out_bits_source_o,
      io_out_bits_address_o,
      io_out_bits_mask_o,
      io_out_bits_data_o
  } =
      (selected == 0) ? payload_0 :
      (selected == 1) ? payload_1 :
      (selected == 2) ? payload_2 :
      (selected == 3) ? payload_3 :
                        payload_4;
endmodule
