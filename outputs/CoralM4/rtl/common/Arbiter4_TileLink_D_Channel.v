// CoralNPU M4 | Arbiter4_TileLink_D_Channel | Chisel
module Arbiter4_TileLink_D_Channel(
  output         io_in_0_ready,
  input          io_in_0_valid,
  input  [2:0]   io_in_0_bits_opcode,
                 io_in_0_bits_param,
  input  [3:0]   io_in_0_bits_size,
  input  [5:0]   io_in_0_bits_source,
  input          io_in_0_bits_sink,
  input  [127:0] io_in_0_bits_data,
  input          io_in_0_bits_error,
  output         io_in_1_ready,
  input          io_in_1_valid,
  input  [2:0]   io_in_1_bits_opcode,
                 io_in_1_bits_param,
  input  [3:0]   io_in_1_bits_size,
  input  [5:0]   io_in_1_bits_source,
  input          io_in_1_bits_sink,
  input  [127:0] io_in_1_bits_data,
  input          io_in_1_bits_error,
  output         io_in_2_ready,
  input          io_in_2_valid,
  input  [2:0]   io_in_2_bits_opcode,
                 io_in_2_bits_param,
  input  [3:0]   io_in_2_bits_size,
  input  [5:0]   io_in_2_bits_source,
  input          io_in_2_bits_sink,
  input  [127:0] io_in_2_bits_data,
  input          io_in_2_bits_error,
  output         io_in_3_ready,
  input          io_in_3_valid,
  input  [2:0]   io_in_3_bits_opcode,
  input  [3:0]   io_in_3_bits_size,
  input  [5:0]   io_in_3_bits_source,
  input          io_in_3_bits_error,
                 io_out_ready,
  output         io_out_valid,
  output [2:0]   io_out_bits_opcode,
                 io_out_bits_param,
  output [3:0]   io_out_bits_size,
  output [5:0]   io_out_bits_source,
  output         io_out_bits_sink,
  output [127:0] io_out_bits_data,
  output         io_out_bits_error
);

  wire _grant_T = io_in_0_valid | io_in_1_valid;
  wire _io_out_valid_T = _grant_T | io_in_2_valid;
  assign io_in_0_ready = io_out_ready;
  assign io_in_1_ready = ~io_in_0_valid & io_out_ready;
  assign io_in_2_ready = ~_grant_T & io_out_ready;
  assign io_in_3_ready = ~_io_out_valid_T & io_out_ready;
  assign io_out_valid = _io_out_valid_T | io_in_3_valid;
  assign io_out_bits_opcode =
    io_in_0_valid
      ? io_in_0_bits_opcode
      : io_in_1_valid
          ? io_in_1_bits_opcode
          : io_in_2_valid ? io_in_2_bits_opcode : io_in_3_bits_opcode;
  assign io_out_bits_param =
    io_in_0_valid
      ? io_in_0_bits_param
      : io_in_1_valid ? io_in_1_bits_param : io_in_2_valid ? io_in_2_bits_param : 3'h0;
  assign io_out_bits_size =
    io_in_0_valid
      ? io_in_0_bits_size
      : io_in_1_valid
          ? io_in_1_bits_size
          : io_in_2_valid ? io_in_2_bits_size : io_in_3_bits_size;
  assign io_out_bits_source =
    io_in_0_valid
      ? io_in_0_bits_source
      : io_in_1_valid
          ? io_in_1_bits_source
          : io_in_2_valid ? io_in_2_bits_source : io_in_3_bits_source;
  assign io_out_bits_sink =
    io_in_0_valid
      ? io_in_0_bits_sink
      : io_in_1_valid ? io_in_1_bits_sink : io_in_2_valid & io_in_2_bits_sink;
  assign io_out_bits_data =
    io_in_0_valid
      ? io_in_0_bits_data
      : io_in_1_valid ? io_in_1_bits_data : io_in_2_valid ? io_in_2_bits_data : 128'h0;
  assign io_out_bits_error =
    io_in_0_valid
      ? io_in_0_bits_error
      : io_in_1_valid
          ? io_in_1_bits_error
          : io_in_2_valid ? io_in_2_bits_error : io_in_3_bits_error;
endmodule
