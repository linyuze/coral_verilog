// Coral M4 · Arbiter5_TileLink_A_Channel
// 5 路固定优先级仲裁。0 号最高，ready 逆向返回。
module Arbiter5_TileLink_A_Channel (

  // in_0
  output wire            io_in_0_ready,
  input  wire            io_in_0_valid,
  input  wire [2:0]      io_in_0_bits_opcode,
  input  wire [3:0]      io_in_0_bits_size,
  input  wire [5:0]      io_in_0_bits_source,
  input  wire [31:0]     io_in_0_bits_address,
  input  wire [15:0]     io_in_0_bits_mask,
  input  wire [127:0]    io_in_0_bits_data,

  // in_1
  output wire            io_in_1_ready,
  input  wire            io_in_1_valid,
  input  wire [2:0]      io_in_1_bits_opcode,
  input  wire [3:0]      io_in_1_bits_size,
  input  wire [5:0]      io_in_1_bits_source,
  input  wire [31:0]     io_in_1_bits_address,
  input  wire [15:0]     io_in_1_bits_mask,
  input  wire [127:0]    io_in_1_bits_data,

  // in_2
  output wire            io_in_2_ready,
  input  wire            io_in_2_valid,
  input  wire [2:0]      io_in_2_bits_opcode,
  input  wire [3:0]      io_in_2_bits_size,
  input  wire [5:0]      io_in_2_bits_source,
  input  wire [31:0]     io_in_2_bits_address,
  input  wire [15:0]     io_in_2_bits_mask,
  input  wire [127:0]    io_in_2_bits_data,

  // in_3
  output wire            io_in_3_ready,
  input  wire            io_in_3_valid,
  input  wire [2:0]      io_in_3_bits_opcode,
  input  wire [3:0]      io_in_3_bits_size,
  input  wire [5:0]      io_in_3_bits_source,
  input  wire [31:0]     io_in_3_bits_address,
  input  wire [15:0]     io_in_3_bits_mask,
  input  wire [127:0]    io_in_3_bits_data,

  // in_4
  output wire            io_in_4_ready,
  input  wire            io_in_4_valid,
  input  wire [2:0]      io_in_4_bits_opcode,
  input  wire [3:0]      io_in_4_bits_size,
  input  wire [5:0]      io_in_4_bits_source,
  input  wire [31:0]     io_in_4_bits_address,
  input  wire [15:0]     io_in_4_bits_mask,
  input  wire [127:0]    io_in_4_bits_data,

  // out
  input  wire            io_out_ready,
  output wire            io_out_valid,
  output wire [2:0]      io_out_bits_opcode,
  output wire [3:0]      io_out_bits_size,
  output wire [5:0]      io_out_bits_source,
  output wire [31:0]     io_out_bits_address,
  output wire [15:0]     io_out_bits_mask,
  output wire [127:0]    io_out_bits_data,
  output wire [2:0]      io_chosen
);

  // 01 自低编号向高编号传递许可。只有排在前面的请求会阻挡本路。
  wire [5:0] eligible;
  assign eligible[0] = 1'b1;
  assign eligible[1] = eligible[0] & ~io_in_0_valid;
  assign eligible[2] = eligible[1] & ~io_in_1_valid;
  assign eligible[3] = eligible[2] & ~io_in_2_valid;
  assign eligible[4] = eligible[3] & ~io_in_3_valid;
  assign eligible[5] = eligible[4] & ~io_in_4_valid;
  assign io_out_valid = ~eligible[5];

  assign io_in_0_ready = eligible[0] & io_out_ready;
  assign io_in_1_ready = eligible[1] & io_out_ready;
  assign io_in_2_ready = eligible[2] & io_out_ready;
  assign io_in_3_ready = eligible[3] & io_out_ready;
  assign io_in_4_ready = eligible[4] & io_out_ready;

  // 空闲时沿用末路载荷，此时 valid 为零。
  wire [2:0] selected =
      io_in_0_valid ? 3'd0 :
      io_in_1_valid ? 3'd1 :
      io_in_2_valid ? 3'd2 :
      io_in_3_valid ? 3'd3 :
                      3'd4;
  assign io_chosen = selected;

  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [188:0] payload_0 = {
      io_in_0_bits_opcode,
      io_in_0_bits_size,
      io_in_0_bits_source,
      io_in_0_bits_address,
      io_in_0_bits_mask,
      io_in_0_bits_data
  };
  wire [188:0] payload_1 = {
      io_in_1_bits_opcode,
      io_in_1_bits_size,
      io_in_1_bits_source,
      io_in_1_bits_address,
      io_in_1_bits_mask,
      io_in_1_bits_data
  };
  wire [188:0] payload_2 = {
      io_in_2_bits_opcode,
      io_in_2_bits_size,
      io_in_2_bits_source,
      io_in_2_bits_address,
      io_in_2_bits_mask,
      io_in_2_bits_data
  };
  wire [188:0] payload_3 = {
      io_in_3_bits_opcode,
      io_in_3_bits_size,
      io_in_3_bits_source,
      io_in_3_bits_address,
      io_in_3_bits_mask,
      io_in_3_bits_data
  };
  wire [188:0] payload_4 = {
      io_in_4_bits_opcode,
      io_in_4_bits_size,
      io_in_4_bits_source,
      io_in_4_bits_address,
      io_in_4_bits_mask,
      io_in_4_bits_data
  };

  assign {
      io_out_bits_opcode,
      io_out_bits_size,
      io_out_bits_source,
      io_out_bits_address,
      io_out_bits_mask,
      io_out_bits_data
  } =
      (selected == 0) ? payload_0 :
      (selected == 1) ? payload_1 :
      (selected == 2) ? payload_2 :
      (selected == 3) ? payload_3 :
                        payload_4;
endmodule
