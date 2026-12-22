// 原始实现  hdl/chisel/src/common/Router.scala
// CoralNPU M4 | Router_15 | Chisel
module Router_15(
  input         clock,
                reset,
  output        io_in_ready,
  input         io_in_valid,
  input  [5:0]  io_in_bits_source,
  input  [31:0] io_in_bits_address,
  input         io_out_0_ready,
  output        io_out_0_valid,
  output [5:0]  io_out_0_bits_source,
  output [31:0] io_out_0_bits_address,
  input         io_out_1_ready,
  output        io_out_1_valid,
  output [5:0]  io_out_1_bits_source,
  output [31:0] io_out_1_bits_address,
  input         io_out_2_ready,
  output        io_out_2_valid,
  output [5:0]  io_out_2_bits_source
);

  wire sel_0 = io_in_bits_address < 32'h2000;
  wire sel_2 =
    (|(io_in_bits_address[31:16])) & io_in_bits_address < 32'h18000
    | io_in_bits_address > 32'h2ffff & io_in_bits_address < 32'h31000;
  wire sel_1 = (|(io_in_bits_address[31:13])) & ~sel_2;
  assign io_in_ready =
    sel_0 & io_out_0_ready | sel_1 & io_out_1_ready | sel_2 & io_out_2_ready;
  assign io_out_0_valid = io_in_valid & sel_0;
  assign io_out_0_bits_source = io_in_bits_source;
  assign io_out_0_bits_address = io_in_bits_address;
  assign io_out_1_valid = io_in_valid & sel_1;
  assign io_out_1_bits_source = io_in_bits_source;
  assign io_out_1_bits_address = io_in_bits_address;
  assign io_out_2_valid = io_in_valid & sel_2;
  assign io_out_2_bits_source = io_in_bits_source;
endmodule
