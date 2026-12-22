// CoralNPU M4 | Arbiter5_TileLink_A_Channel | Chisel
module Arbiter5_TileLink_A_Channel(
  output         io_in_0_ready,
  input          io_in_0_valid,
  input  [2:0]   io_in_0_bits_opcode,
  input  [3:0]   io_in_0_bits_size,
  input  [5:0]   io_in_0_bits_source,
  input  [31:0]  io_in_0_bits_address,
  input  [15:0]  io_in_0_bits_mask,
  input  [127:0] io_in_0_bits_data,
  output         io_in_1_ready,
  input          io_in_1_valid,
  input  [2:0]   io_in_1_bits_opcode,
  input  [3:0]   io_in_1_bits_size,
  input  [5:0]   io_in_1_bits_source,
  input  [31:0]  io_in_1_bits_address,
  input  [15:0]  io_in_1_bits_mask,
  input  [127:0] io_in_1_bits_data,
  output         io_in_2_ready,
  input          io_in_2_valid,
  input  [2:0]   io_in_2_bits_opcode,
  input  [3:0]   io_in_2_bits_size,
  input  [5:0]   io_in_2_bits_source,
  input  [31:0]  io_in_2_bits_address,
  input  [15:0]  io_in_2_bits_mask,
  input  [127:0] io_in_2_bits_data,
  output         io_in_3_ready,
  input          io_in_3_valid,
  input  [2:0]   io_in_3_bits_opcode,
  input  [3:0]   io_in_3_bits_size,
  input  [5:0]   io_in_3_bits_source,
  input  [31:0]  io_in_3_bits_address,
  input  [15:0]  io_in_3_bits_mask,
  input  [127:0] io_in_3_bits_data,
  output         io_in_4_ready,
  input          io_in_4_valid,
  input  [2:0]   io_in_4_bits_opcode,
  input  [3:0]   io_in_4_bits_size,
  input  [5:0]   io_in_4_bits_source,
  input  [31:0]  io_in_4_bits_address,
  input  [15:0]  io_in_4_bits_mask,
  input  [127:0] io_in_4_bits_data,
  input          io_out_ready,
  output         io_out_valid,
  output [2:0]   io_out_bits_opcode,
  output [3:0]   io_out_bits_size,
  output [5:0]   io_out_bits_source,
  output [31:0]  io_out_bits_address,
  output [15:0]  io_out_bits_mask,
  output [127:0] io_out_bits_data,
  output [2:0]   io_chosen
);

  wire _grant_T = io_in_0_valid | io_in_1_valid;
  wire _grant_T_1 = _grant_T | io_in_2_valid;
  wire _io_out_valid_T = _grant_T_1 | io_in_3_valid;
  assign io_in_0_ready = io_out_ready;
  assign io_in_1_ready = ~io_in_0_valid & io_out_ready;
  assign io_in_2_ready = ~_grant_T & io_out_ready;
  assign io_in_3_ready = ~_grant_T_1 & io_out_ready;
  assign io_in_4_ready = ~_io_out_valid_T & io_out_ready;
  assign io_out_valid = _io_out_valid_T | io_in_4_valid;
  assign io_out_bits_opcode =
    io_in_0_valid
      ? io_in_0_bits_opcode
      : io_in_1_valid
          ? io_in_1_bits_opcode
          : io_in_2_valid
              ? io_in_2_bits_opcode
              : io_in_3_valid ? io_in_3_bits_opcode : io_in_4_bits_opcode;
  assign io_out_bits_size =
    io_in_0_valid
      ? io_in_0_bits_size
      : io_in_1_valid
          ? io_in_1_bits_size
          : io_in_2_valid
              ? io_in_2_bits_size
              : io_in_3_valid ? io_in_3_bits_size : io_in_4_bits_size;
  assign io_out_bits_source =
    io_in_0_valid
      ? io_in_0_bits_source
      : io_in_1_valid
          ? io_in_1_bits_source
          : io_in_2_valid
              ? io_in_2_bits_source
              : io_in_3_valid ? io_in_3_bits_source : io_in_4_bits_source;
  assign io_out_bits_address =
    io_in_0_valid
      ? io_in_0_bits_address
      : io_in_1_valid
          ? io_in_1_bits_address
          : io_in_2_valid
              ? io_in_2_bits_address
              : io_in_3_valid ? io_in_3_bits_address : io_in_4_bits_address;
  assign io_out_bits_mask =
    io_in_0_valid
      ? io_in_0_bits_mask
      : io_in_1_valid
          ? io_in_1_bits_mask
          : io_in_2_valid
              ? io_in_2_bits_mask
              : io_in_3_valid ? io_in_3_bits_mask : io_in_4_bits_mask;
  assign io_out_bits_data =
    io_in_0_valid
      ? io_in_0_bits_data
      : io_in_1_valid
          ? io_in_1_bits_data
          : io_in_2_valid
              ? io_in_2_bits_data
              : io_in_3_valid ? io_in_3_bits_data : io_in_4_bits_data;
  assign io_chosen =
    io_in_0_valid
      ? 3'h0
      : io_in_1_valid ? 3'h1 : io_in_2_valid ? 3'h2 : io_in_3_valid ? 3'h3 : 3'h4;
endmodule
