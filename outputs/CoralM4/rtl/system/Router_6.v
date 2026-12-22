// 原始实现  hdl/chisel/src/common/Router.scala
// CoralNPU M4 | Router_6 | Chisel
module Router_6(
  input          clock,
                 reset,
  output         io_in_ready,
  input          io_in_valid,
  input  [2:0]   io_in_bits_opcode,
  input  [3:0]   io_in_bits_size,
  input  [5:0]   io_in_bits_source,
  input  [31:0]  io_in_bits_address,
  input  [15:0]  io_in_bits_mask,
  input  [127:0] io_in_bits_data,
  input          io_out_0_ready,
  output         io_out_0_valid,
  output [2:0]   io_out_0_bits_opcode,
  output [3:0]   io_out_0_bits_size,
  output [5:0]   io_out_0_bits_source,
  output [31:0]  io_out_0_bits_address,
  output [15:0]  io_out_0_bits_mask,
  output [127:0] io_out_0_bits_data,
  input          io_out_1_ready,
  output         io_out_1_valid,
  output [2:0]   io_out_1_bits_opcode,
  output [3:0]   io_out_1_bits_size,
  output [5:0]   io_out_1_bits_source
);

  wire sel_0 = io_in_bits_address < 32'h2000;
  assign io_in_ready =
    sel_0 & io_out_0_ready | (|(io_in_bits_address[31:13])) & io_out_1_ready;
  assign io_out_0_valid = io_in_valid & sel_0;
  assign io_out_0_bits_opcode = io_in_bits_opcode;
  assign io_out_0_bits_size = io_in_bits_size;
  assign io_out_0_bits_source = io_in_bits_source;
  assign io_out_0_bits_address = io_in_bits_address;
  assign io_out_0_bits_mask = io_in_bits_mask;
  assign io_out_0_bits_data = io_in_bits_data;
  assign io_out_1_valid = io_in_valid & (|(io_in_bits_address[31:13]));
  assign io_out_1_bits_opcode = io_in_bits_opcode;
  assign io_out_1_bits_size = io_in_bits_size;
  assign io_out_1_bits_source = io_in_bits_source;
endmodule
