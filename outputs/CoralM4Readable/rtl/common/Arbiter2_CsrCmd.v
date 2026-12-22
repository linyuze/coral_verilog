// Coral M4 · Arbiter2_CsrCmd
// 2 路固定优先级仲裁。0 号最高，ready 逆向返回。
module Arbiter2_CsrCmd (

  // in_0
  input  wire            io_in_0_valid,
  input  wire [4:0]      io_in_0_bits_addr,
  input  wire [11:0]     io_in_0_bits_index,
  input  wire [4:0]      io_in_0_bits_rs1,
  input  wire [1:0]      io_in_0_bits_op,

  // in_1
  input  wire            io_in_1_valid,
  input  wire [4:0]      io_in_1_bits_addr,
  input  wire [11:0]     io_in_1_bits_index,
  input  wire [4:0]      io_in_1_bits_rs1,
  input  wire [1:0]      io_in_1_bits_op,

  // out
  output wire            io_out_valid,
  output wire [4:0]      io_out_bits_addr,
  output wire [11:0]     io_out_bits_index,
  output wire [4:0]      io_out_bits_rs1,
  output wire [1:0]      io_out_bits_op
);

  // 01 自低编号向高编号传递许可。只有排在前面的请求会阻挡本路。
  wire [2:0] eligible;
  assign eligible[0] = 1'b1;
  assign eligible[1] = eligible[0] & ~io_in_0_valid;
  assign eligible[2] = eligible[1] & ~io_in_1_valid;
  assign io_out_valid = ~eligible[2];


  // 空闲时沿用末路载荷，此时 valid 为零。
  wire  selected =
      io_in_0_valid ? 1'd0 :
                      1'd1;

  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [23:0] payload_0 = {
      io_in_0_bits_addr,
      io_in_0_bits_index,
      io_in_0_bits_rs1,
      io_in_0_bits_op
  };
  wire [23:0] payload_1 = {
      io_in_1_bits_addr,
      io_in_1_bits_index,
      io_in_1_bits_rs1,
      io_in_1_bits_op
  };

  assign {
      io_out_bits_addr,
      io_out_bits_index,
      io_out_bits_rs1,
      io_out_bits_op
  } =
      (selected == 0) ? payload_0 :
                        payload_1;
endmodule
