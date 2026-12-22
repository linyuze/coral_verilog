// Coral M4 · Router_11
// 原始实现  hdl/chisel/src/common/Router.scala
// 响应分发。source 低位记录发起人，未分配的编码不接收。
module Router_11 (
  input  wire            clock,
  input  wire            reset,

  // in
  output wire            io_in_ready,
  input  wire            io_in_valid,
  input  wire [2:0]      io_in_bits_opcode,
  input  wire [2:0]      io_in_bits_param,
  input  wire [3:0]      io_in_bits_size,
  input  wire [8:0]      io_in_bits_source,
  input  wire            io_in_bits_sink,
  input  wire [127:0]    io_in_bits_data,
  input  wire            io_in_bits_error,

  // out_0
  input  wire            io_out_0_ready,
  output wire            io_out_0_valid,
  output wire [2:0]      io_out_0_bits_opcode,
  output wire [2:0]      io_out_0_bits_param,
  output wire [3:0]      io_out_0_bits_size,
  output wire [8:0]      io_out_0_bits_source,
  output wire            io_out_0_bits_sink,
  output wire [127:0]    io_out_0_bits_data,
  output wire            io_out_0_bits_error,

  // out_1
  input  wire            io_out_1_ready,
  output wire            io_out_1_valid,
  output wire [2:0]      io_out_1_bits_opcode,
  output wire [2:0]      io_out_1_bits_param,
  output wire [3:0]      io_out_1_bits_size,
  output wire [8:0]      io_out_1_bits_source,
  output wire            io_out_1_bits_sink,
  output wire [127:0]    io_out_1_bits_data,
  output wire            io_out_1_bits_error,

  // out_2
  input  wire            io_out_2_ready,
  output wire            io_out_2_valid,
  output wire [2:0]      io_out_2_bits_opcode,
  output wire [2:0]      io_out_2_bits_param,
  output wire [3:0]      io_out_2_bits_size,
  output wire [8:0]      io_out_2_bits_source,
  output wire            io_out_2_bits_sink,
  output wire [127:0]    io_out_2_bits_data,
  output wire            io_out_2_bits_error,

  // out_3
  input  wire            io_out_3_ready,
  output wire            io_out_3_valid,
  output wire [2:0]      io_out_3_bits_opcode,
  output wire [2:0]      io_out_3_bits_param,
  output wire [3:0]      io_out_3_bits_size,
  output wire [8:0]      io_out_3_bits_source,
  output wire            io_out_3_bits_sink,
  output wire [127:0]    io_out_3_bits_data,
  output wire            io_out_3_bits_error,

  // out_4
  input  wire            io_out_4_ready,
  output wire            io_out_4_valid,
  output wire [2:0]      io_out_4_bits_opcode,
  output wire [2:0]      io_out_4_bits_param,
  output wire [3:0]      io_out_4_bits_size,
  output wire [8:0]      io_out_4_bits_source,
  output wire            io_out_4_bits_sink,
  output wire [127:0]    io_out_4_bits_data,
  output wire            io_out_4_bits_error
);

  wire [2:0] origin = io_in_bits_source[2:0];
  wire [4:0] route;
  assign route[0] = origin == 3'd0;
  assign route[1] = origin == 3'd1;
  assign route[2] = origin == 3'd2;
  assign route[3] = origin == 3'd3;
  assign route[4] = origin == 3'd4;

  // 选中出口的 ready 决定入口是否可以前进。
  assign io_in_ready = |(route & {io_out_4_ready, io_out_3_ready, io_out_2_ready, io_out_1_ready, io_out_0_ready});

  // 出口 0
  assign io_out_0_valid = io_in_valid & route[0];
  assign io_out_0_bits_opcode = io_in_bits_opcode;
  assign io_out_0_bits_param = io_in_bits_param;
  assign io_out_0_bits_size = io_in_bits_size;
  assign io_out_0_bits_source = io_in_bits_source;
  assign io_out_0_bits_sink = io_in_bits_sink;
  assign io_out_0_bits_data = io_in_bits_data;
  assign io_out_0_bits_error = io_in_bits_error;

  // 出口 1
  assign io_out_1_valid = io_in_valid & route[1];
  assign io_out_1_bits_opcode = io_in_bits_opcode;
  assign io_out_1_bits_param = io_in_bits_param;
  assign io_out_1_bits_size = io_in_bits_size;
  assign io_out_1_bits_source = io_in_bits_source;
  assign io_out_1_bits_sink = io_in_bits_sink;
  assign io_out_1_bits_data = io_in_bits_data;
  assign io_out_1_bits_error = io_in_bits_error;

  // 出口 2
  assign io_out_2_valid = io_in_valid & route[2];
  assign io_out_2_bits_opcode = io_in_bits_opcode;
  assign io_out_2_bits_param = io_in_bits_param;
  assign io_out_2_bits_size = io_in_bits_size;
  assign io_out_2_bits_source = io_in_bits_source;
  assign io_out_2_bits_sink = io_in_bits_sink;
  assign io_out_2_bits_data = io_in_bits_data;
  assign io_out_2_bits_error = io_in_bits_error;

  // 出口 3
  assign io_out_3_valid = io_in_valid & route[3];
  assign io_out_3_bits_opcode = io_in_bits_opcode;
  assign io_out_3_bits_param = io_in_bits_param;
  assign io_out_3_bits_size = io_in_bits_size;
  assign io_out_3_bits_source = io_in_bits_source;
  assign io_out_3_bits_sink = io_in_bits_sink;
  assign io_out_3_bits_data = io_in_bits_data;
  assign io_out_3_bits_error = io_in_bits_error;

  // 出口 4
  assign io_out_4_valid = io_in_valid & route[4];
  assign io_out_4_bits_opcode = io_in_bits_opcode;
  assign io_out_4_bits_param = io_in_bits_param;
  assign io_out_4_bits_size = io_in_bits_size;
  assign io_out_4_bits_source = io_in_bits_source;
  assign io_out_4_bits_sink = io_in_bits_sink;
  assign io_out_4_bits_data = io_in_bits_data;
  assign io_out_4_bits_error = io_in_bits_error;
endmodule
