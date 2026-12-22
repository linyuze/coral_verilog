// Coral M4 · Router_6
// 原始实现  hdl/chisel/src/common/Router.scala
// ITCM 范围检查。
module Router_6 (
  input  wire            clock,
  input  wire            reset,

  // in
  output wire            io_in_ready,
  input  wire            io_in_valid,
  input  wire [2:0]      io_in_bits_opcode,
  input  wire [3:0]      io_in_bits_size,
  input  wire [5:0]      io_in_bits_source,
  input  wire [31:0]     io_in_bits_address,
  input  wire [15:0]     io_in_bits_mask,
  input  wire [127:0]    io_in_bits_data,

  // out_0
  input  wire            io_out_0_ready,
  output wire            io_out_0_valid,
  output wire [2:0]      io_out_0_bits_opcode,
  output wire [3:0]      io_out_0_bits_size,
  output wire [5:0]      io_out_0_bits_source,
  output wire [31:0]     io_out_0_bits_address,
  output wire [15:0]     io_out_0_bits_mask,
  output wire [127:0]    io_out_0_bits_data,

  // out_1
  input  wire            io_out_1_ready,
  output wire            io_out_1_valid,
  output wire [2:0]      io_out_1_bits_opcode,
  output wire [3:0]      io_out_1_bits_size,
  output wire [5:0]      io_out_1_bits_source
);

  wire [31:0] addr = io_in_bits_address;
  wire itcm = addr < 32'h0000_2000;
  wire [1:0] route;
  assign route[0] = itcm;
  assign route[1] = ~itcm;

  // 选中出口的 ready 决定入口是否可以前进。
  assign io_in_ready = |(route & {io_out_1_ready, io_out_0_ready});

  // 出口 0
  assign io_out_0_valid = io_in_valid & route[0];
  assign io_out_0_bits_opcode = io_in_bits_opcode;
  assign io_out_0_bits_size = io_in_bits_size;
  assign io_out_0_bits_source = io_in_bits_source;
  assign io_out_0_bits_address = io_in_bits_address;
  assign io_out_0_bits_mask = io_in_bits_mask;
  assign io_out_0_bits_data = io_in_bits_data;

  // 出口 1
  assign io_out_1_valid = io_in_valid & route[1];
  assign io_out_1_bits_opcode = io_in_bits_opcode;
  assign io_out_1_bits_size = io_in_bits_size;
  assign io_out_1_bits_source = io_in_bits_source;
endmodule
