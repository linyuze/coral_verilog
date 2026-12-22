// Coral M4 · Arbiter2_CsrCmd
// 2 路固定优先级仲裁。0 号最高，ready 逆向返回。
module Arbiter2_CsrCmd (

  // in_0
  input  wire            io_in_0_valid_i,  // 输入 in 有效
  input  wire [4:0]      io_in_0_bits_addr_i,  // 输入 in 位域 地址
  input  wire [11:0]     io_in_0_bits_index_i,  // 输入 in 位域 索引
  input  wire [4:0]      io_in_0_bits_rs1_i,  // 输入 in 位域 rs
  input  wire [1:0]      io_in_0_bits_op_i,  // 输入 in 位域 操作码

  // in_1
  input  wire            io_in_1_valid_i,  // 输入 in 有效
  input  wire [4:0]      io_in_1_bits_addr_i,  // 输入 in 位域 地址
  input  wire [11:0]     io_in_1_bits_index_i,  // 输入 in 位域 索引
  input  wire [4:0]      io_in_1_bits_rs1_i,  // 输入 in 位域 rs
  input  wire [1:0]      io_in_1_bits_op_i,  // 输入 in 位域 操作码

  // out
  output wire            io_out_valid_o,  // 输出 out 有效
  output wire [4:0]      io_out_bits_addr_o,  // 输出 out 位域 地址
  output wire [11:0]     io_out_bits_index_o,  // 输出 out 位域 索引
  output wire [4:0]      io_out_bits_rs1_o,  // 输出 out 位域 rs
  output wire [1:0]      io_out_bits_op_o  // 输出 out 位域 操作码
);

  // 01 自低编号向高编号传递许可。只有排在前面的请求会阻挡本路。
  wire [2:0] eligible;
  assign eligible[0] = 1'b1;
  assign eligible[1] = eligible[0] & ~io_in_0_valid_i;
  assign eligible[2] = eligible[1] & ~io_in_1_valid_i;
  assign io_out_valid_o = ~eligible[2];


  // 空闲时沿用末路载荷，此时 valid 为零。
  wire  selected =
      io_in_0_valid_i ? 1'd0 :
                      1'd1;

  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [23:0] payload_0 = {
      io_in_0_bits_addr_i,
      io_in_0_bits_index_i,
      io_in_0_bits_rs1_i,
      io_in_0_bits_op_i
  };
  wire [23:0] payload_1 = {
      io_in_1_bits_addr_i,
      io_in_1_bits_index_i,
      io_in_1_bits_rs1_i,
      io_in_1_bits_op_i
  };

  assign {
      io_out_bits_addr_o,
      io_out_bits_index_o,
      io_out_bits_rs1_o,
      io_out_bits_op_o
  } =
      (selected == 0) ? payload_0 :
                        payload_1;
endmodule
