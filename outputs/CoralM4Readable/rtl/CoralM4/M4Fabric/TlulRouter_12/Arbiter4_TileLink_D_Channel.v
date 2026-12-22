// Coral M4 · Arbiter4_TileLink_D_Channel
// 4 路固定优先级仲裁。0 号最高，ready 逆向返回。
module Arbiter4_TileLink_D_Channel (

  // in_0
  output wire            io_in_0_ready,
  input  wire            io_in_0_valid,
  input  wire [2:0]      io_in_0_bits_opcode,
  input  wire [2:0]      io_in_0_bits_param,
  input  wire [3:0]      io_in_0_bits_size,
  input  wire [5:0]      io_in_0_bits_source,
  input  wire            io_in_0_bits_sink,
  input  wire [127:0]    io_in_0_bits_data,
  input  wire            io_in_0_bits_error,

  // in_1
  output wire            io_in_1_ready,
  input  wire            io_in_1_valid,
  input  wire [2:0]      io_in_1_bits_opcode,
  input  wire [2:0]      io_in_1_bits_param,
  input  wire [3:0]      io_in_1_bits_size,
  input  wire [5:0]      io_in_1_bits_source,
  input  wire            io_in_1_bits_sink,
  input  wire [127:0]    io_in_1_bits_data,
  input  wire            io_in_1_bits_error,

  // in_2
  output wire            io_in_2_ready,
  input  wire            io_in_2_valid,
  input  wire [2:0]      io_in_2_bits_opcode,
  input  wire [2:0]      io_in_2_bits_param,
  input  wire [3:0]      io_in_2_bits_size,
  input  wire [5:0]      io_in_2_bits_source,
  input  wire            io_in_2_bits_sink,
  input  wire [127:0]    io_in_2_bits_data,
  input  wire            io_in_2_bits_error,

  // in_3
  output wire            io_in_3_ready,
  input  wire            io_in_3_valid,
  input  wire [2:0]      io_in_3_bits_opcode,
  input  wire [3:0]      io_in_3_bits_size,
  input  wire [5:0]      io_in_3_bits_source,
  input  wire            io_in_3_bits_error,

  // out
  input  wire            io_out_ready,
  output wire            io_out_valid,
  output wire [2:0]      io_out_bits_opcode,
  output wire [2:0]      io_out_bits_param,
  output wire [3:0]      io_out_bits_size,
  output wire [5:0]      io_out_bits_source,
  output wire            io_out_bits_sink,
  output wire [127:0]    io_out_bits_data,
  output wire            io_out_bits_error
);

  // 01 自低编号向高编号传递许可。只有排在前面的请求会阻挡本路。
  wire [4:0] eligible;
  assign eligible[0] = 1'b1;
  assign eligible[1] = eligible[0] & ~io_in_0_valid;
  assign eligible[2] = eligible[1] & ~io_in_1_valid;
  assign eligible[3] = eligible[2] & ~io_in_2_valid;
  assign eligible[4] = eligible[3] & ~io_in_3_valid;
  assign io_out_valid = ~eligible[4];

  assign io_in_0_ready = eligible[0] & io_out_ready;
  assign io_in_1_ready = eligible[1] & io_out_ready;
  assign io_in_2_ready = eligible[2] & io_out_ready;
  assign io_in_3_ready = eligible[3] & io_out_ready;

  // 空闲时沿用末路载荷，此时 valid 为零。
  wire [1:0] selected =
      io_in_0_valid ? 2'd0 :
      io_in_1_valid ? 2'd1 :
      io_in_2_valid ? 2'd2 :
                      2'd3;

  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [145:0] payload_0 = {
      io_in_0_bits_opcode,
      io_in_0_bits_param,
      io_in_0_bits_size,
      io_in_0_bits_source,
      io_in_0_bits_sink,
      io_in_0_bits_data,
      io_in_0_bits_error
  };
  wire [145:0] payload_1 = {
      io_in_1_bits_opcode,
      io_in_1_bits_param,
      io_in_1_bits_size,
      io_in_1_bits_source,
      io_in_1_bits_sink,
      io_in_1_bits_data,
      io_in_1_bits_error
  };
  wire [145:0] payload_2 = {
      io_in_2_bits_opcode,
      io_in_2_bits_param,
      io_in_2_bits_size,
      io_in_2_bits_source,
      io_in_2_bits_sink,
      io_in_2_bits_data,
      io_in_2_bits_error
  };
  wire [145:0] payload_3 = {
      io_in_3_bits_opcode,
      3'd0,
      io_in_3_bits_size,
      io_in_3_bits_source,
      1'd0,
      128'd0,
      io_in_3_bits_error
  };

  assign {
      io_out_bits_opcode,
      io_out_bits_param,
      io_out_bits_size,
      io_out_bits_source,
      io_out_bits_sink,
      io_out_bits_data,
      io_out_bits_error
  } =
      (selected == 0) ? payload_0 :
      (selected == 1) ? payload_1 :
      (selected == 2) ? payload_2 :
                        payload_3;
endmodule
