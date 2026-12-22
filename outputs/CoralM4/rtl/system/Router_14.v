// 原始实现  hdl/chisel/src/common/Router.scala
// CoralNPU M4 | Router_14 | Chisel
module Router_14(
  input          clock,
                 reset,
  output         io_in_ready,
  input          io_in_valid,
  input  [2:0]   io_in_bits_opcode,
  input  [3:0]   io_in_bits_size,
  input  [6:0]   io_in_bits_source,
  input  [127:0] io_in_bits_data,
  input          io_in_bits_error,
                 io_out_0_ready,
  output         io_out_0_valid,
  output [2:0]   io_out_0_bits_opcode,
  output [3:0]   io_out_0_bits_size,
  output [6:0]   io_out_0_bits_source,
  output [127:0] io_out_0_bits_data,
  output         io_out_0_bits_error,
  input          io_out_1_ready,
  output         io_out_1_valid,
  output [2:0]   io_out_1_bits_opcode,
  output [3:0]   io_out_1_bits_size,
  output [6:0]   io_out_1_bits_source,
  output [127:0] io_out_1_bits_data,
  output         io_out_1_bits_error
);

  assign io_in_ready =
    ~(io_in_bits_source[0]) & io_out_0_ready | io_in_bits_source[0] & io_out_1_ready;
  assign io_out_0_valid = io_in_valid & ~(io_in_bits_source[0]);
  assign io_out_0_bits_opcode = io_in_bits_opcode;
  assign io_out_0_bits_size = io_in_bits_size;
  assign io_out_0_bits_source = io_in_bits_source;
  assign io_out_0_bits_data = io_in_bits_data;
  assign io_out_0_bits_error = io_in_bits_error;
  assign io_out_1_valid = io_in_valid & io_in_bits_source[0];
  assign io_out_1_bits_opcode = io_in_bits_opcode;
  assign io_out_1_bits_size = io_in_bits_size;
  assign io_out_1_bits_source = io_in_bits_source;
  assign io_out_1_bits_data = io_in_bits_data;
  assign io_out_1_bits_error = io_in_bits_error;
endmodule
