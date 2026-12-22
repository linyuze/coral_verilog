// 原始实现  hdl/chisel/src/common/Router.scala
// CoralNPU M4 | Router_11 | Chisel
module Router_11(
  input          clock,
                 reset,
  output         io_in_ready,
  input          io_in_valid,
  input  [2:0]   io_in_bits_opcode,
                 io_in_bits_param,
  input  [3:0]   io_in_bits_size,
  input  [8:0]   io_in_bits_source,
  input          io_in_bits_sink,
  input  [127:0] io_in_bits_data,
  input          io_in_bits_error,
                 io_out_0_ready,
  output         io_out_0_valid,
  output [2:0]   io_out_0_bits_opcode,
                 io_out_0_bits_param,
  output [3:0]   io_out_0_bits_size,
  output [8:0]   io_out_0_bits_source,
  output         io_out_0_bits_sink,
  output [127:0] io_out_0_bits_data,
  output         io_out_0_bits_error,
  input          io_out_1_ready,
  output         io_out_1_valid,
  output [2:0]   io_out_1_bits_opcode,
                 io_out_1_bits_param,
  output [3:0]   io_out_1_bits_size,
  output [8:0]   io_out_1_bits_source,
  output         io_out_1_bits_sink,
  output [127:0] io_out_1_bits_data,
  output         io_out_1_bits_error,
  input          io_out_2_ready,
  output         io_out_2_valid,
  output [2:0]   io_out_2_bits_opcode,
                 io_out_2_bits_param,
  output [3:0]   io_out_2_bits_size,
  output [8:0]   io_out_2_bits_source,
  output         io_out_2_bits_sink,
  output [127:0] io_out_2_bits_data,
  output         io_out_2_bits_error,
  input          io_out_3_ready,
  output         io_out_3_valid,
  output [2:0]   io_out_3_bits_opcode,
                 io_out_3_bits_param,
  output [3:0]   io_out_3_bits_size,
  output [8:0]   io_out_3_bits_source,
  output         io_out_3_bits_sink,
  output [127:0] io_out_3_bits_data,
  output         io_out_3_bits_error,
  input          io_out_4_ready,
  output         io_out_4_valid,
  output [2:0]   io_out_4_bits_opcode,
                 io_out_4_bits_param,
  output [3:0]   io_out_4_bits_size,
  output [8:0]   io_out_4_bits_source,
  output         io_out_4_bits_sink,
  output [127:0] io_out_4_bits_data,
  output         io_out_4_bits_error
);

  wire sel_0 = io_in_bits_source[2:0] == 3'h0;
  wire sel_1 = io_in_bits_source[2:0] == 3'h1;
  wire sel_2 = io_in_bits_source[2:0] == 3'h2;
  wire sel_3 = io_in_bits_source[2:0] == 3'h3;
  wire sel_4 = io_in_bits_source[2:0] == 3'h4;
  assign io_in_ready =
    sel_0 & io_out_0_ready | sel_1 & io_out_1_ready | sel_2 & io_out_2_ready | sel_3
    & io_out_3_ready | sel_4 & io_out_4_ready;
  assign io_out_0_valid = io_in_valid & sel_0;
  assign io_out_0_bits_opcode = io_in_bits_opcode;
  assign io_out_0_bits_param = io_in_bits_param;
  assign io_out_0_bits_size = io_in_bits_size;
  assign io_out_0_bits_source = io_in_bits_source;
  assign io_out_0_bits_sink = io_in_bits_sink;
  assign io_out_0_bits_data = io_in_bits_data;
  assign io_out_0_bits_error = io_in_bits_error;
  assign io_out_1_valid = io_in_valid & sel_1;
  assign io_out_1_bits_opcode = io_in_bits_opcode;
  assign io_out_1_bits_param = io_in_bits_param;
  assign io_out_1_bits_size = io_in_bits_size;
  assign io_out_1_bits_source = io_in_bits_source;
  assign io_out_1_bits_sink = io_in_bits_sink;
  assign io_out_1_bits_data = io_in_bits_data;
  assign io_out_1_bits_error = io_in_bits_error;
  assign io_out_2_valid = io_in_valid & sel_2;
  assign io_out_2_bits_opcode = io_in_bits_opcode;
  assign io_out_2_bits_param = io_in_bits_param;
  assign io_out_2_bits_size = io_in_bits_size;
  assign io_out_2_bits_source = io_in_bits_source;
  assign io_out_2_bits_sink = io_in_bits_sink;
  assign io_out_2_bits_data = io_in_bits_data;
  assign io_out_2_bits_error = io_in_bits_error;
  assign io_out_3_valid = io_in_valid & sel_3;
  assign io_out_3_bits_opcode = io_in_bits_opcode;
  assign io_out_3_bits_param = io_in_bits_param;
  assign io_out_3_bits_size = io_in_bits_size;
  assign io_out_3_bits_source = io_in_bits_source;
  assign io_out_3_bits_sink = io_in_bits_sink;
  assign io_out_3_bits_data = io_in_bits_data;
  assign io_out_3_bits_error = io_in_bits_error;
  assign io_out_4_valid = io_in_valid & sel_4;
  assign io_out_4_bits_opcode = io_in_bits_opcode;
  assign io_out_4_bits_param = io_in_bits_param;
  assign io_out_4_bits_size = io_in_bits_size;
  assign io_out_4_bits_source = io_in_bits_source;
  assign io_out_4_bits_sink = io_in_bits_sink;
  assign io_out_4_bits_data = io_in_bits_data;
  assign io_out_4_bits_error = io_in_bits_error;
endmodule
