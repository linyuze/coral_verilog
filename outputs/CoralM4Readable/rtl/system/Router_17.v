// Coral M4 · Router_17
// 原始实现  hdl/chisel/src/common/Router.scala
// 调试访存可以读写两个 TCM，控制区单独访问。
module Router_17 (
  input  wire            clock,
  input  wire            reset,

  // in
  output wire            io_in_ready,
  input  wire            io_in_valid,
  input  wire [2:0]      io_in_bits_opcode,
  input  wire [2:0]      io_in_bits_param,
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
  output wire [5:0]      io_out_1_bits_source,
  output wire [31:0]     io_out_1_bits_address,
  output wire [15:0]     io_out_1_bits_mask,
  output wire [127:0]    io_out_1_bits_data,

  // out_2
  input  wire            io_out_2_ready,
  output wire            io_out_2_valid,
  output wire [2:0]      io_out_2_bits_opcode,
  output wire [2:0]      io_out_2_bits_param,
  output wire [3:0]      io_out_2_bits_size,
  output wire [5:0]      io_out_2_bits_source,
  output wire [31:0]     io_out_2_bits_address,
  output wire [15:0]     io_out_2_bits_mask,
  output wire [127:0]    io_out_2_bits_data,

  // out_3
  input  wire            io_out_3_ready,
  output wire            io_out_3_valid,
  output wire [2:0]      io_out_3_bits_opcode,
  output wire [3:0]      io_out_3_bits_size,
  output wire [5:0]      io_out_3_bits_source
);

  wire [31:0] addr = io_in_bits_address;
  wire itcm = addr < 32'h0000_2000;
  wire dtcm = addr >= 32'h0001_0000 && addr < 32'h0001_8000;
  wire csr  = addr >= 32'h0003_0000 && addr < 32'h0003_1000;
  wire [3:0] route;
  assign route[0] = itcm;
  assign route[1] = dtcm;
  assign route[2] = ~(itcm | dtcm | csr);
  assign route[3] = csr;

  // 选中出口的 ready 决定入口是否可以前进。
  assign io_in_ready = |(route & {io_out_3_ready, io_out_2_ready, io_out_1_ready, io_out_0_ready});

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
  assign io_out_1_bits_address = io_in_bits_address;
  assign io_out_1_bits_mask = io_in_bits_mask;
  assign io_out_1_bits_data = io_in_bits_data;

  // 出口 2
  assign io_out_2_valid = io_in_valid & route[2];
  assign io_out_2_bits_opcode = io_in_bits_opcode;
  assign io_out_2_bits_param = io_in_bits_param;
  assign io_out_2_bits_size = io_in_bits_size;
  assign io_out_2_bits_source = io_in_bits_source;
  assign io_out_2_bits_address = io_in_bits_address;
  assign io_out_2_bits_mask = io_in_bits_mask;
  assign io_out_2_bits_data = io_in_bits_data;

  // 出口 3
  assign io_out_3_valid = io_in_valid & route[3];
  assign io_out_3_bits_opcode = io_in_bits_opcode;
  assign io_out_3_bits_size = io_in_bits_size;
  assign io_out_3_bits_source = io_in_bits_source;
endmodule
