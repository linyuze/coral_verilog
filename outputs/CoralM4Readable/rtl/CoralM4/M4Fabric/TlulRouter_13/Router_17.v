// Coral M4 · Router_17
// 原始实现  hdl/chisel/src/common/Router.scala
// 调试访存可以读写两个 TCM，控制区单独访问。
module Router_17 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // in
  output wire            io_in_ready_o,  // 输出 in 就绪
  input  wire            io_in_valid_i,  // 输入 in 有效
  input  wire [2:0]      io_in_bits_opcode_i,  // 输入 in 位域 操作码
  input  wire [2:0]      io_in_bits_param_i,  // 输入 in 位域 param
  input  wire [3:0]      io_in_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_bits_source_i,  // 输入 in 位域 源
  input  wire [31:0]     io_in_bits_address_i,  // 输入 in 位域 地址
  input  wire [15:0]     io_in_bits_mask_i,  // 输入 in 位域 掩码
  input  wire [127:0]    io_in_bits_data_i,  // 输入 in 位域 数据

  // out_0
  input  wire            io_out_0_ready_i,  // 输入 out 就绪
  output wire            io_out_0_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_0_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [3:0]      io_out_0_bits_size_o,  // 输出 out 位域 长度
  output wire [5:0]      io_out_0_bits_source_o,  // 输出 out 位域 源
  output wire [31:0]     io_out_0_bits_address_o,  // 输出 out 位域 地址
  output wire [15:0]     io_out_0_bits_mask_o,  // 输出 out 位域 掩码
  output wire [127:0]    io_out_0_bits_data_o,  // 输出 out 位域 数据

  // out_1
  input  wire            io_out_1_ready_i,  // 输入 out 就绪
  output wire            io_out_1_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_1_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [3:0]      io_out_1_bits_size_o,  // 输出 out 位域 长度
  output wire [5:0]      io_out_1_bits_source_o,  // 输出 out 位域 源
  output wire [31:0]     io_out_1_bits_address_o,  // 输出 out 位域 地址
  output wire [15:0]     io_out_1_bits_mask_o,  // 输出 out 位域 掩码
  output wire [127:0]    io_out_1_bits_data_o,  // 输出 out 位域 数据

  // out_2
  input  wire            io_out_2_ready_i,  // 输入 out 就绪
  output wire            io_out_2_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_2_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [2:0]      io_out_2_bits_param_o,  // 输出 out 位域 param
  output wire [3:0]      io_out_2_bits_size_o,  // 输出 out 位域 长度
  output wire [5:0]      io_out_2_bits_source_o,  // 输出 out 位域 源
  output wire [31:0]     io_out_2_bits_address_o,  // 输出 out 位域 地址
  output wire [15:0]     io_out_2_bits_mask_o,  // 输出 out 位域 掩码
  output wire [127:0]    io_out_2_bits_data_o,  // 输出 out 位域 数据

  // out_3
  input  wire            io_out_3_ready_i,  // 输入 out 就绪
  output wire            io_out_3_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_3_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [3:0]      io_out_3_bits_size_o,  // 输出 out 位域 长度
  output wire [5:0]      io_out_3_bits_source_o  // 输出 out 位域 源
);

  wire [31:0] addr = io_in_bits_address_i;
  wire itcm = addr < 32'h0000_2000;
  wire dtcm = addr >= 32'h0001_0000 && addr < 32'h0001_8000;
  wire csr  = addr >= 32'h0003_0000 && addr < 32'h0003_1000;
  wire [3:0] route;
  assign route[0] = itcm;
  assign route[1] = dtcm;
  assign route[2] = ~(itcm | dtcm | csr);
  assign route[3] = csr;

  // 选中出口的 ready 决定入口是否可以前进。
  assign io_in_ready_o = |(route & {io_out_3_ready_i, io_out_2_ready_i, io_out_1_ready_i, io_out_0_ready_i});

  // 出口 0
  assign io_out_0_valid_o = io_in_valid_i & route[0];
  assign io_out_0_bits_opcode_o = io_in_bits_opcode_i;
  assign io_out_0_bits_size_o = io_in_bits_size_i;
  assign io_out_0_bits_source_o = io_in_bits_source_i;
  assign io_out_0_bits_address_o = io_in_bits_address_i;
  assign io_out_0_bits_mask_o = io_in_bits_mask_i;
  assign io_out_0_bits_data_o = io_in_bits_data_i;

  // 出口 1
  assign io_out_1_valid_o = io_in_valid_i & route[1];
  assign io_out_1_bits_opcode_o = io_in_bits_opcode_i;
  assign io_out_1_bits_size_o = io_in_bits_size_i;
  assign io_out_1_bits_source_o = io_in_bits_source_i;
  assign io_out_1_bits_address_o = io_in_bits_address_i;
  assign io_out_1_bits_mask_o = io_in_bits_mask_i;
  assign io_out_1_bits_data_o = io_in_bits_data_i;

  // 出口 2
  assign io_out_2_valid_o = io_in_valid_i & route[2];
  assign io_out_2_bits_opcode_o = io_in_bits_opcode_i;
  assign io_out_2_bits_param_o = io_in_bits_param_i;
  assign io_out_2_bits_size_o = io_in_bits_size_i;
  assign io_out_2_bits_source_o = io_in_bits_source_i;
  assign io_out_2_bits_address_o = io_in_bits_address_i;
  assign io_out_2_bits_mask_o = io_in_bits_mask_i;
  assign io_out_2_bits_data_o = io_in_bits_data_i;

  // 出口 3
  assign io_out_3_valid_o = io_in_valid_i & route[3];
  assign io_out_3_bits_opcode_o = io_in_bits_opcode_i;
  assign io_out_3_bits_size_o = io_in_bits_size_i;
  assign io_out_3_bits_source_o = io_in_bits_source_i;
endmodule
