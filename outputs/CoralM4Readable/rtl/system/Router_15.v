// Coral M4 · Router_15
// 原始实现  hdl/chisel/src/common/Router.scala
// 指令访问。DTCM 和控制区不可执行。
module Router_15 (
  input  wire            clock,
  input  wire            reset,

  // in
  output wire            io_in_ready,
  input  wire            io_in_valid,
  input  wire [5:0]      io_in_bits_source,
  input  wire [31:0]     io_in_bits_address,

  // out_0
  input  wire            io_out_0_ready,
  output wire            io_out_0_valid,
  output wire [5:0]      io_out_0_bits_source,
  output wire [31:0]     io_out_0_bits_address,

  // out_1
  input  wire            io_out_1_ready,
  output wire            io_out_1_valid,
  output wire [5:0]      io_out_1_bits_source,
  output wire [31:0]     io_out_1_bits_address,

  // out_2
  input  wire            io_out_2_ready,
  output wire            io_out_2_valid,
  output wire [5:0]      io_out_2_bits_source
);

  wire [31:0] addr = io_in_bits_address;
  wire itcm = addr < 32'h0000_2000;
  wire dtcm = addr >= 32'h0001_0000 && addr < 32'h0001_8000;
  wire csr  = addr >= 32'h0003_0000 && addr < 32'h0003_1000;
  wire [2:0] route;
  assign route[0] = itcm;
  assign route[1] = ~(itcm | dtcm | csr);
  assign route[2] = dtcm | csr;

  // 选中出口的 ready 决定入口是否可以前进。
  assign io_in_ready = |(route & {io_out_2_ready, io_out_1_ready, io_out_0_ready});

  // 出口 0
  assign io_out_0_valid = io_in_valid & route[0];
  assign io_out_0_bits_source = io_in_bits_source;
  assign io_out_0_bits_address = io_in_bits_address;

  // 出口 1
  assign io_out_1_valid = io_in_valid & route[1];
  assign io_out_1_bits_source = io_in_bits_source;
  assign io_out_1_bits_address = io_in_bits_address;

  // 出口 2
  assign io_out_2_valid = io_in_valid & route[2];
  assign io_out_2_bits_source = io_in_bits_source;
endmodule
