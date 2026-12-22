// Coral M4 · Router_15
// 原始实现  hdl/chisel/src/common/Router.scala
// 指令访问。DTCM 和控制区不可执行。
module Router_15 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // in
  output wire            io_in_ready_o,  // 输出 in 就绪
  input  wire            io_in_valid_i,  // 输入 in 有效
  input  wire [5:0]      io_in_bits_source_i,  // 输入 in 位域 源
  input  wire [31:0]     io_in_bits_address_i,  // 输入 in 位域 地址

  // out_0
  input  wire            io_out_0_ready_i,  // 输入 out 就绪
  output wire            io_out_0_valid_o,  // 输出 out 有效
  output wire [5:0]      io_out_0_bits_source_o,  // 输出 out 位域 源
  output wire [31:0]     io_out_0_bits_address_o,  // 输出 out 位域 地址

  // out_1
  input  wire            io_out_1_ready_i,  // 输入 out 就绪
  output wire            io_out_1_valid_o,  // 输出 out 有效
  output wire [5:0]      io_out_1_bits_source_o,  // 输出 out 位域 源
  output wire [31:0]     io_out_1_bits_address_o,  // 输出 out 位域 地址

  // out_2
  input  wire            io_out_2_ready_i,  // 输入 out 就绪
  output wire            io_out_2_valid_o,  // 输出 out 有效
  output wire [5:0]      io_out_2_bits_source_o  // 输出 out 位域 源
);

  wire [31:0] addr = io_in_bits_address_i;
  wire itcm = addr < 32'h0000_2000;
  wire dtcm = addr >= 32'h0001_0000 && addr < 32'h0001_8000;
  wire csr  = addr >= 32'h0003_0000 && addr < 32'h0003_1000;
  wire [2:0] route;
  assign route[0] = itcm;
  assign route[1] = ~(itcm | dtcm | csr);
  assign route[2] = dtcm | csr;

  // 选中出口的 ready 决定入口是否可以前进。
  assign io_in_ready_o = |(route & {io_out_2_ready_i, io_out_1_ready_i, io_out_0_ready_i});

  // 出口 0
  assign io_out_0_valid_o = io_in_valid_i & route[0];
  assign io_out_0_bits_source_o = io_in_bits_source_i;
  assign io_out_0_bits_address_o = io_in_bits_address_i;

  // 出口 1
  assign io_out_1_valid_o = io_in_valid_i & route[1];
  assign io_out_1_bits_source_o = io_in_bits_source_i;
  assign io_out_1_bits_address_o = io_in_bits_address_i;

  // 出口 2
  assign io_out_2_valid_o = io_in_valid_i & route[2];
  assign io_out_2_bits_source_o = io_in_bits_source_i;
endmodule
