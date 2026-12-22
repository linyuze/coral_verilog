// Coral M4 · TlulLocalXbar
// 原始实现  hdl/chisel/src/bus/TlulLocalXbar.scala
// 4 行 × 2 列。每行一个主机路由器，每列一个存储体仲裁器。
// 沿 h0_bank0_a 看请求，沿 h0_bank0_d 反向看应答。
module TlulLocalXbar (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // tl_h_0_a
  output wire            io_tl_h_0_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_0_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_0_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [3:0]      io_tl_h_0_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_0_a_bits_source_i,  // 输入 tl h a 位域 源
  input  wire [31:0]     io_tl_h_0_a_bits_address_i,  // 输入 tl h a 位域 地址
  input  wire [15:0]     io_tl_h_0_a_bits_mask_i,  // 输入 tl h a 位域 掩码
  input  wire [127:0]    io_tl_h_0_a_bits_data_i,  // 输入 tl h a 位域 数据

  // tl_h_0_d
  input  wire            io_tl_h_0_d_ready_i,  // 输入 tl h d 就绪
  output wire            io_tl_h_0_d_valid_o,  // 输出 tl h d 有效
  output wire [2:0]      io_tl_h_0_d_bits_opcode_o,  // 输出 tl h d 位域 操作码
  output wire [2:0]      io_tl_h_0_d_bits_param_o,  // 输出 tl h d 位域 param
  output wire [3:0]      io_tl_h_0_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_0_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire            io_tl_h_0_d_bits_sink_o,  // 输出 tl h d 位域 sink
  output wire [127:0]    io_tl_h_0_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_0_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_h_1_a
  output wire            io_tl_h_1_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_1_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_1_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [3:0]      io_tl_h_1_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_1_a_bits_source_i,  // 输入 tl h a 位域 源
  input  wire [31:0]     io_tl_h_1_a_bits_address_i,  // 输入 tl h a 位域 地址
  input  wire [15:0]     io_tl_h_1_a_bits_mask_i,  // 输入 tl h a 位域 掩码
  input  wire [127:0]    io_tl_h_1_a_bits_data_i,  // 输入 tl h a 位域 数据

  // tl_h_1_d
  input  wire            io_tl_h_1_d_ready_i,  // 输入 tl h d 就绪
  output wire            io_tl_h_1_d_valid_o,  // 输出 tl h d 有效
  output wire [2:0]      io_tl_h_1_d_bits_opcode_o,  // 输出 tl h d 位域 操作码
  output wire [2:0]      io_tl_h_1_d_bits_param_o,  // 输出 tl h d 位域 param
  output wire [3:0]      io_tl_h_1_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_1_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire            io_tl_h_1_d_bits_sink_o,  // 输出 tl h d 位域 sink
  output wire [127:0]    io_tl_h_1_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_1_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_h_2_a
  output wire            io_tl_h_2_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_2_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_2_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [3:0]      io_tl_h_2_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_2_a_bits_source_i,  // 输入 tl h a 位域 源
  input  wire [31:0]     io_tl_h_2_a_bits_address_i,  // 输入 tl h a 位域 地址
  input  wire [15:0]     io_tl_h_2_a_bits_mask_i,  // 输入 tl h a 位域 掩码
  input  wire [127:0]    io_tl_h_2_a_bits_data_i,  // 输入 tl h a 位域 数据

  // tl_h_2_d
  input  wire            io_tl_h_2_d_ready_i,  // 输入 tl h d 就绪
  output wire            io_tl_h_2_d_valid_o,  // 输出 tl h d 有效
  output wire [2:0]      io_tl_h_2_d_bits_opcode_o,  // 输出 tl h d 位域 操作码
  output wire [2:0]      io_tl_h_2_d_bits_param_o,  // 输出 tl h d 位域 param
  output wire [3:0]      io_tl_h_2_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_2_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire            io_tl_h_2_d_bits_sink_o,  // 输出 tl h d 位域 sink
  output wire [127:0]    io_tl_h_2_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_2_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_h_3_a
  output wire            io_tl_h_3_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_3_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_3_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [3:0]      io_tl_h_3_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_3_a_bits_source_i,  // 输入 tl h a 位域 源
  input  wire [31:0]     io_tl_h_3_a_bits_address_i,  // 输入 tl h a 位域 地址
  input  wire [15:0]     io_tl_h_3_a_bits_mask_i,  // 输入 tl h a 位域 掩码
  input  wire [127:0]    io_tl_h_3_a_bits_data_i,  // 输入 tl h a 位域 数据

  // tl_h_3_d
  input  wire            io_tl_h_3_d_ready_i,  // 输入 tl h d 就绪
  output wire            io_tl_h_3_d_valid_o,  // 输出 tl h d 有效
  output wire [2:0]      io_tl_h_3_d_bits_opcode_o,  // 输出 tl h d 位域 操作码
  output wire [2:0]      io_tl_h_3_d_bits_param_o,  // 输出 tl h d 位域 param
  output wire [3:0]      io_tl_h_3_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_3_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire            io_tl_h_3_d_bits_sink_o,  // 输出 tl h d 位域 sink
  output wire [127:0]    io_tl_h_3_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_3_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_d_0_a
  input  wire            io_tl_d_0_a_ready_i,  // 输入 tl d a 就绪
  output wire            io_tl_d_0_a_valid_o,  // 输出 tl d a 有效
  output wire [2:0]      io_tl_d_0_a_bits_opcode_o,  // 输出 tl d a 位域 操作码
  output wire [3:0]      io_tl_d_0_a_bits_size_o,  // 输出 tl d a 位域 长度
  output wire [7:0]      io_tl_d_0_a_bits_source_o,  // 输出 tl d a 位域 源
  output wire [31:0]     io_tl_d_0_a_bits_address_o,  // 输出 tl d a 位域 地址
  output wire [15:0]     io_tl_d_0_a_bits_mask_o,  // 输出 tl d a 位域 掩码
  output wire [127:0]    io_tl_d_0_a_bits_data_o,  // 输出 tl d a 位域 数据

  // tl_d_0_d
  output wire            io_tl_d_0_d_ready_o,  // 输出 tl d d 就绪
  input  wire            io_tl_d_0_d_valid_i,  // 输入 tl d d 有效
  input  wire [2:0]      io_tl_d_0_d_bits_opcode_i,  // 输入 tl d d 位域 操作码
  input  wire [2:0]      io_tl_d_0_d_bits_param_i,  // 输入 tl d d 位域 param
  input  wire [3:0]      io_tl_d_0_d_bits_size_i,  // 输入 tl d d 位域 长度
  input  wire [7:0]      io_tl_d_0_d_bits_source_i,  // 输入 tl d d 位域 源
  input  wire            io_tl_d_0_d_bits_sink_i,  // 输入 tl d d 位域 sink
  input  wire [127:0]    io_tl_d_0_d_bits_data_i,  // 输入 tl d d 位域 数据
  input  wire            io_tl_d_0_d_bits_error_i,  // 输入 tl d d 位域 错误

  // tl_d_1_a
  input  wire            io_tl_d_1_a_ready_i,  // 输入 tl d a 就绪
  output wire            io_tl_d_1_a_valid_o,  // 输出 tl d a 有效
  output wire [2:0]      io_tl_d_1_a_bits_opcode_o,  // 输出 tl d a 位域 操作码
  output wire [3:0]      io_tl_d_1_a_bits_size_o,  // 输出 tl d a 位域 长度
  output wire [7:0]      io_tl_d_1_a_bits_source_o,  // 输出 tl d a 位域 源
  output wire [31:0]     io_tl_d_1_a_bits_address_o,  // 输出 tl d a 位域 地址
  output wire [15:0]     io_tl_d_1_a_bits_mask_o,  // 输出 tl d a 位域 掩码
  output wire [127:0]    io_tl_d_1_a_bits_data_o,  // 输出 tl d a 位域 数据

  // tl_d_1_d
  output wire            io_tl_d_1_d_ready_o,  // 输出 tl d d 就绪
  input  wire            io_tl_d_1_d_valid_i,  // 输入 tl d d 有效
  input  wire [2:0]      io_tl_d_1_d_bits_opcode_i,  // 输入 tl d d 位域 操作码
  input  wire [2:0]      io_tl_d_1_d_bits_param_i,  // 输入 tl d d 位域 param
  input  wire [3:0]      io_tl_d_1_d_bits_size_i,  // 输入 tl d d 位域 长度
  input  wire [7:0]      io_tl_d_1_d_bits_source_i,  // 输入 tl d d 位域 源
  input  wire            io_tl_d_1_d_bits_sink_i,  // 输入 tl d d 位域 sink
  input  wire [127:0]    io_tl_d_1_d_bits_data_i,  // 输入 tl d d 位域 数据
  input  wire            io_tl_d_1_d_bits_error_i  // 输入 tl d d 位域 错误
);

  // 主机 0 对应的一行。a 表示请求，d 表示应答。
  wire           h0_bank0_a_ready;
  wire           h0_bank0_a_valid;
  wire [2:0]     h0_bank0_a_bits_opcode;
  wire [3:0]     h0_bank0_a_bits_size;
  wire [5:0]     h0_bank0_a_bits_source;
  wire [31:0]    h0_bank0_a_bits_address;
  wire [15:0]    h0_bank0_a_bits_mask;
  wire [127:0]   h0_bank0_a_bits_data;
  wire           h0_bank0_d_ready;
  wire           h0_bank0_d_valid;
  wire [2:0]     h0_bank0_d_bits_opcode;
  wire [2:0]     h0_bank0_d_bits_param;
  wire [3:0]     h0_bank0_d_bits_size;
  wire [5:0]     h0_bank0_d_bits_source;
  wire           h0_bank0_d_bits_sink;
  wire [127:0]   h0_bank0_d_bits_data;
  wire           h0_bank0_d_bits_error;
  wire           h0_bank1_a_ready;
  wire           h0_bank1_a_valid;
  wire [2:0]     h0_bank1_a_bits_opcode;
  wire [3:0]     h0_bank1_a_bits_size;
  wire [5:0]     h0_bank1_a_bits_source;
  wire [31:0]    h0_bank1_a_bits_address;
  wire [15:0]    h0_bank1_a_bits_mask;
  wire [127:0]   h0_bank1_a_bits_data;
  wire           h0_bank1_d_ready;
  wire           h0_bank1_d_valid;
  wire [2:0]     h0_bank1_d_bits_opcode;
  wire [2:0]     h0_bank1_d_bits_param;
  wire [3:0]     h0_bank1_d_bits_size;
  wire [5:0]     h0_bank1_d_bits_source;
  wire           h0_bank1_d_bits_sink;
  wire [127:0]   h0_bank1_d_bits_data;
  wire           h0_bank1_d_bits_error;
  // 主机 1 对应的一行。a 表示请求，d 表示应答。
  wire           h1_bank0_a_ready;
  wire           h1_bank0_a_valid;
  wire [2:0]     h1_bank0_a_bits_opcode;
  wire [3:0]     h1_bank0_a_bits_size;
  wire [5:0]     h1_bank0_a_bits_source;
  wire [31:0]    h1_bank0_a_bits_address;
  wire [15:0]    h1_bank0_a_bits_mask;
  wire [127:0]   h1_bank0_a_bits_data;
  wire           h1_bank0_d_ready;
  wire           h1_bank0_d_valid;
  wire [2:0]     h1_bank0_d_bits_opcode;
  wire [2:0]     h1_bank0_d_bits_param;
  wire [3:0]     h1_bank0_d_bits_size;
  wire [5:0]     h1_bank0_d_bits_source;
  wire           h1_bank0_d_bits_sink;
  wire [127:0]   h1_bank0_d_bits_data;
  wire           h1_bank0_d_bits_error;
  wire           h1_bank1_a_ready;
  wire           h1_bank1_a_valid;
  wire [2:0]     h1_bank1_a_bits_opcode;
  wire [3:0]     h1_bank1_a_bits_size;
  wire [5:0]     h1_bank1_a_bits_source;
  wire [31:0]    h1_bank1_a_bits_address;
  wire [15:0]    h1_bank1_a_bits_mask;
  wire [127:0]   h1_bank1_a_bits_data;
  wire           h1_bank1_d_ready;
  wire           h1_bank1_d_valid;
  wire [2:0]     h1_bank1_d_bits_opcode;
  wire [2:0]     h1_bank1_d_bits_param;
  wire [3:0]     h1_bank1_d_bits_size;
  wire [5:0]     h1_bank1_d_bits_source;
  wire           h1_bank1_d_bits_sink;
  wire [127:0]   h1_bank1_d_bits_data;
  wire           h1_bank1_d_bits_error;
  // 主机 2 对应的一行。a 表示请求，d 表示应答。
  wire           h2_bank0_a_ready;
  wire           h2_bank0_a_valid;
  wire [2:0]     h2_bank0_a_bits_opcode;
  wire [3:0]     h2_bank0_a_bits_size;
  wire [5:0]     h2_bank0_a_bits_source;
  wire [31:0]    h2_bank0_a_bits_address;
  wire [15:0]    h2_bank0_a_bits_mask;
  wire [127:0]   h2_bank0_a_bits_data;
  wire           h2_bank0_d_ready;
  wire           h2_bank0_d_valid;
  wire [2:0]     h2_bank0_d_bits_opcode;
  wire [2:0]     h2_bank0_d_bits_param;
  wire [3:0]     h2_bank0_d_bits_size;
  wire [5:0]     h2_bank0_d_bits_source;
  wire           h2_bank0_d_bits_sink;
  wire [127:0]   h2_bank0_d_bits_data;
  wire           h2_bank0_d_bits_error;
  wire           h2_bank1_a_ready;
  wire           h2_bank1_a_valid;
  wire [2:0]     h2_bank1_a_bits_opcode;
  wire [3:0]     h2_bank1_a_bits_size;
  wire [5:0]     h2_bank1_a_bits_source;
  wire [31:0]    h2_bank1_a_bits_address;
  wire [15:0]    h2_bank1_a_bits_mask;
  wire [127:0]   h2_bank1_a_bits_data;
  wire           h2_bank1_d_ready;
  wire           h2_bank1_d_valid;
  wire [2:0]     h2_bank1_d_bits_opcode;
  wire [2:0]     h2_bank1_d_bits_param;
  wire [3:0]     h2_bank1_d_bits_size;
  wire [5:0]     h2_bank1_d_bits_source;
  wire           h2_bank1_d_bits_sink;
  wire [127:0]   h2_bank1_d_bits_data;
  wire           h2_bank1_d_bits_error;
  // 主机 3 对应的一行。a 表示请求，d 表示应答。
  wire           h3_bank0_a_ready;
  wire           h3_bank0_a_valid;
  wire [2:0]     h3_bank0_a_bits_opcode;
  wire [3:0]     h3_bank0_a_bits_size;
  wire [5:0]     h3_bank0_a_bits_source;
  wire [31:0]    h3_bank0_a_bits_address;
  wire [15:0]    h3_bank0_a_bits_mask;
  wire [127:0]   h3_bank0_a_bits_data;
  wire           h3_bank0_d_ready;
  wire           h3_bank0_d_valid;
  wire [2:0]     h3_bank0_d_bits_opcode;
  wire [2:0]     h3_bank0_d_bits_param;
  wire [3:0]     h3_bank0_d_bits_size;
  wire [5:0]     h3_bank0_d_bits_source;
  wire           h3_bank0_d_bits_sink;
  wire [127:0]   h3_bank0_d_bits_data;
  wire           h3_bank0_d_bits_error;
  wire           h3_bank1_a_ready;
  wire           h3_bank1_a_valid;
  wire [2:0]     h3_bank1_a_bits_opcode;
  wire [3:0]     h3_bank1_a_bits_size;
  wire [5:0]     h3_bank1_a_bits_source;
  wire [31:0]    h3_bank1_a_bits_address;
  wire [15:0]    h3_bank1_a_bits_mask;
  wire [127:0]   h3_bank1_a_bits_data;
  wire           h3_bank1_d_ready;
  wire           h3_bank1_d_valid;
  wire [2:0]     h3_bank1_d_bits_opcode;
  wire [2:0]     h3_bank1_d_bits_param;
  wire [3:0]     h3_bank1_d_bits_size;
  wire [5:0]     h3_bank1_d_bits_source;
  wire           h3_bank1_d_bits_sink;
  wire [127:0]   h3_bank1_d_bits_data;
  wire           h3_bank1_d_bits_error;

  // 行 0 · 地址译码
  TlulRouter routers_0 (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_tl_h_a_ready_o            (io_tl_h_0_a_ready_o),
    .io_tl_h_a_valid_i            (io_tl_h_0_a_valid_i),
    .io_tl_h_a_bits_opcode_i      (io_tl_h_0_a_bits_opcode_i),
    .io_tl_h_a_bits_size_i        (io_tl_h_0_a_bits_size_i),
    .io_tl_h_a_bits_source_i      (io_tl_h_0_a_bits_source_i),
    .io_tl_h_a_bits_address_i     (io_tl_h_0_a_bits_address_i),
    .io_tl_h_a_bits_mask_i        (io_tl_h_0_a_bits_mask_i),
    .io_tl_h_a_bits_data_i        (io_tl_h_0_a_bits_data_i),
    .io_tl_h_d_ready_i            (io_tl_h_0_d_ready_i),
    .io_tl_h_d_valid_o            (io_tl_h_0_d_valid_o),
    .io_tl_h_d_bits_opcode_o      (io_tl_h_0_d_bits_opcode_o),
    .io_tl_h_d_bits_param_o       (io_tl_h_0_d_bits_param_o),
    .io_tl_h_d_bits_size_o        (io_tl_h_0_d_bits_size_o),
    .io_tl_h_d_bits_source_o      (io_tl_h_0_d_bits_source_o),
    .io_tl_h_d_bits_sink_o        (io_tl_h_0_d_bits_sink_o),
    .io_tl_h_d_bits_data_o        (io_tl_h_0_d_bits_data_o),
    .io_tl_h_d_bits_error_o       (io_tl_h_0_d_bits_error_o),
    .io_tl_d_0_a_ready_i          (h0_bank0_a_ready),
    .io_tl_d_0_a_valid_o          (h0_bank0_a_valid),
    .io_tl_d_0_a_bits_opcode_o    (h0_bank0_a_bits_opcode),
    .io_tl_d_0_a_bits_size_o      (h0_bank0_a_bits_size),
    .io_tl_d_0_a_bits_source_o    (h0_bank0_a_bits_source),
    .io_tl_d_0_a_bits_address_o   (h0_bank0_a_bits_address),
    .io_tl_d_0_a_bits_mask_o      (h0_bank0_a_bits_mask),
    .io_tl_d_0_a_bits_data_o      (h0_bank0_a_bits_data),
    .io_tl_d_0_d_ready_o          (h0_bank0_d_ready),
    .io_tl_d_0_d_valid_i          (h0_bank0_d_valid),
    .io_tl_d_0_d_bits_opcode_i    (h0_bank0_d_bits_opcode),
    .io_tl_d_0_d_bits_param_i     (h0_bank0_d_bits_param),
    .io_tl_d_0_d_bits_size_i      (h0_bank0_d_bits_size),
    .io_tl_d_0_d_bits_source_i    (h0_bank0_d_bits_source),
    .io_tl_d_0_d_bits_sink_i      (h0_bank0_d_bits_sink),
    .io_tl_d_0_d_bits_data_i      (h0_bank0_d_bits_data),
    .io_tl_d_0_d_bits_error_i     (h0_bank0_d_bits_error),
    .io_tl_d_1_a_ready_i          (h0_bank1_a_ready),
    .io_tl_d_1_a_valid_o          (h0_bank1_a_valid),
    .io_tl_d_1_a_bits_opcode_o    (h0_bank1_a_bits_opcode),
    .io_tl_d_1_a_bits_size_o      (h0_bank1_a_bits_size),
    .io_tl_d_1_a_bits_source_o    (h0_bank1_a_bits_source),
    .io_tl_d_1_a_bits_address_o   (h0_bank1_a_bits_address),
    .io_tl_d_1_a_bits_mask_o      (h0_bank1_a_bits_mask),
    .io_tl_d_1_a_bits_data_o      (h0_bank1_a_bits_data),
    .io_tl_d_1_d_ready_o          (h0_bank1_d_ready),
    .io_tl_d_1_d_valid_i          (h0_bank1_d_valid),
    .io_tl_d_1_d_bits_opcode_i    (h0_bank1_d_bits_opcode),
    .io_tl_d_1_d_bits_param_i     (h0_bank1_d_bits_param),
    .io_tl_d_1_d_bits_size_i      (h0_bank1_d_bits_size),
    .io_tl_d_1_d_bits_source_i    (h0_bank1_d_bits_source),
    .io_tl_d_1_d_bits_sink_i      (h0_bank1_d_bits_sink),
    .io_tl_d_1_d_bits_data_i      (h0_bank1_d_bits_data),
    .io_tl_d_1_d_bits_error_i     (h0_bank1_d_bits_error)
  );

  // 行 1 · 地址译码
  TlulRouter routers_1 (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_tl_h_a_ready_o            (io_tl_h_1_a_ready_o),
    .io_tl_h_a_valid_i            (io_tl_h_1_a_valid_i),
    .io_tl_h_a_bits_opcode_i      (io_tl_h_1_a_bits_opcode_i),
    .io_tl_h_a_bits_size_i        (io_tl_h_1_a_bits_size_i),
    .io_tl_h_a_bits_source_i      (io_tl_h_1_a_bits_source_i),
    .io_tl_h_a_bits_address_i     (io_tl_h_1_a_bits_address_i),
    .io_tl_h_a_bits_mask_i        (io_tl_h_1_a_bits_mask_i),
    .io_tl_h_a_bits_data_i        (io_tl_h_1_a_bits_data_i),
    .io_tl_h_d_ready_i            (io_tl_h_1_d_ready_i),
    .io_tl_h_d_valid_o            (io_tl_h_1_d_valid_o),
    .io_tl_h_d_bits_opcode_o      (io_tl_h_1_d_bits_opcode_o),
    .io_tl_h_d_bits_param_o       (io_tl_h_1_d_bits_param_o),
    .io_tl_h_d_bits_size_o        (io_tl_h_1_d_bits_size_o),
    .io_tl_h_d_bits_source_o      (io_tl_h_1_d_bits_source_o),
    .io_tl_h_d_bits_sink_o        (io_tl_h_1_d_bits_sink_o),
    .io_tl_h_d_bits_data_o        (io_tl_h_1_d_bits_data_o),
    .io_tl_h_d_bits_error_o       (io_tl_h_1_d_bits_error_o),
    .io_tl_d_0_a_ready_i          (h1_bank0_a_ready),
    .io_tl_d_0_a_valid_o          (h1_bank0_a_valid),
    .io_tl_d_0_a_bits_opcode_o    (h1_bank0_a_bits_opcode),
    .io_tl_d_0_a_bits_size_o      (h1_bank0_a_bits_size),
    .io_tl_d_0_a_bits_source_o    (h1_bank0_a_bits_source),
    .io_tl_d_0_a_bits_address_o   (h1_bank0_a_bits_address),
    .io_tl_d_0_a_bits_mask_o      (h1_bank0_a_bits_mask),
    .io_tl_d_0_a_bits_data_o      (h1_bank0_a_bits_data),
    .io_tl_d_0_d_ready_o          (h1_bank0_d_ready),
    .io_tl_d_0_d_valid_i          (h1_bank0_d_valid),
    .io_tl_d_0_d_bits_opcode_i    (h1_bank0_d_bits_opcode),
    .io_tl_d_0_d_bits_param_i     (h1_bank0_d_bits_param),
    .io_tl_d_0_d_bits_size_i      (h1_bank0_d_bits_size),
    .io_tl_d_0_d_bits_source_i    (h1_bank0_d_bits_source),
    .io_tl_d_0_d_bits_sink_i      (h1_bank0_d_bits_sink),
    .io_tl_d_0_d_bits_data_i      (h1_bank0_d_bits_data),
    .io_tl_d_0_d_bits_error_i     (h1_bank0_d_bits_error),
    .io_tl_d_1_a_ready_i          (h1_bank1_a_ready),
    .io_tl_d_1_a_valid_o          (h1_bank1_a_valid),
    .io_tl_d_1_a_bits_opcode_o    (h1_bank1_a_bits_opcode),
    .io_tl_d_1_a_bits_size_o      (h1_bank1_a_bits_size),
    .io_tl_d_1_a_bits_source_o    (h1_bank1_a_bits_source),
    .io_tl_d_1_a_bits_address_o   (h1_bank1_a_bits_address),
    .io_tl_d_1_a_bits_mask_o      (h1_bank1_a_bits_mask),
    .io_tl_d_1_a_bits_data_o      (h1_bank1_a_bits_data),
    .io_tl_d_1_d_ready_o          (h1_bank1_d_ready),
    .io_tl_d_1_d_valid_i          (h1_bank1_d_valid),
    .io_tl_d_1_d_bits_opcode_i    (h1_bank1_d_bits_opcode),
    .io_tl_d_1_d_bits_param_i     (h1_bank1_d_bits_param),
    .io_tl_d_1_d_bits_size_i      (h1_bank1_d_bits_size),
    .io_tl_d_1_d_bits_source_i    (h1_bank1_d_bits_source),
    .io_tl_d_1_d_bits_sink_i      (h1_bank1_d_bits_sink),
    .io_tl_d_1_d_bits_data_i      (h1_bank1_d_bits_data),
    .io_tl_d_1_d_bits_error_i     (h1_bank1_d_bits_error)
  );

  // 行 2 · 地址译码
  TlulRouter routers_2 (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_tl_h_a_ready_o            (io_tl_h_2_a_ready_o),
    .io_tl_h_a_valid_i            (io_tl_h_2_a_valid_i),
    .io_tl_h_a_bits_opcode_i      (io_tl_h_2_a_bits_opcode_i),
    .io_tl_h_a_bits_size_i        (io_tl_h_2_a_bits_size_i),
    .io_tl_h_a_bits_source_i      (io_tl_h_2_a_bits_source_i),
    .io_tl_h_a_bits_address_i     (io_tl_h_2_a_bits_address_i),
    .io_tl_h_a_bits_mask_i        (io_tl_h_2_a_bits_mask_i),
    .io_tl_h_a_bits_data_i        (io_tl_h_2_a_bits_data_i),
    .io_tl_h_d_ready_i            (io_tl_h_2_d_ready_i),
    .io_tl_h_d_valid_o            (io_tl_h_2_d_valid_o),
    .io_tl_h_d_bits_opcode_o      (io_tl_h_2_d_bits_opcode_o),
    .io_tl_h_d_bits_param_o       (io_tl_h_2_d_bits_param_o),
    .io_tl_h_d_bits_size_o        (io_tl_h_2_d_bits_size_o),
    .io_tl_h_d_bits_source_o      (io_tl_h_2_d_bits_source_o),
    .io_tl_h_d_bits_sink_o        (io_tl_h_2_d_bits_sink_o),
    .io_tl_h_d_bits_data_o        (io_tl_h_2_d_bits_data_o),
    .io_tl_h_d_bits_error_o       (io_tl_h_2_d_bits_error_o),
    .io_tl_d_0_a_ready_i          (h2_bank0_a_ready),
    .io_tl_d_0_a_valid_o          (h2_bank0_a_valid),
    .io_tl_d_0_a_bits_opcode_o    (h2_bank0_a_bits_opcode),
    .io_tl_d_0_a_bits_size_o      (h2_bank0_a_bits_size),
    .io_tl_d_0_a_bits_source_o    (h2_bank0_a_bits_source),
    .io_tl_d_0_a_bits_address_o   (h2_bank0_a_bits_address),
    .io_tl_d_0_a_bits_mask_o      (h2_bank0_a_bits_mask),
    .io_tl_d_0_a_bits_data_o      (h2_bank0_a_bits_data),
    .io_tl_d_0_d_ready_o          (h2_bank0_d_ready),
    .io_tl_d_0_d_valid_i          (h2_bank0_d_valid),
    .io_tl_d_0_d_bits_opcode_i    (h2_bank0_d_bits_opcode),
    .io_tl_d_0_d_bits_param_i     (h2_bank0_d_bits_param),
    .io_tl_d_0_d_bits_size_i      (h2_bank0_d_bits_size),
    .io_tl_d_0_d_bits_source_i    (h2_bank0_d_bits_source),
    .io_tl_d_0_d_bits_sink_i      (h2_bank0_d_bits_sink),
    .io_tl_d_0_d_bits_data_i      (h2_bank0_d_bits_data),
    .io_tl_d_0_d_bits_error_i     (h2_bank0_d_bits_error),
    .io_tl_d_1_a_ready_i          (h2_bank1_a_ready),
    .io_tl_d_1_a_valid_o          (h2_bank1_a_valid),
    .io_tl_d_1_a_bits_opcode_o    (h2_bank1_a_bits_opcode),
    .io_tl_d_1_a_bits_size_o      (h2_bank1_a_bits_size),
    .io_tl_d_1_a_bits_source_o    (h2_bank1_a_bits_source),
    .io_tl_d_1_a_bits_address_o   (h2_bank1_a_bits_address),
    .io_tl_d_1_a_bits_mask_o      (h2_bank1_a_bits_mask),
    .io_tl_d_1_a_bits_data_o      (h2_bank1_a_bits_data),
    .io_tl_d_1_d_ready_o          (h2_bank1_d_ready),
    .io_tl_d_1_d_valid_i          (h2_bank1_d_valid),
    .io_tl_d_1_d_bits_opcode_i    (h2_bank1_d_bits_opcode),
    .io_tl_d_1_d_bits_param_i     (h2_bank1_d_bits_param),
    .io_tl_d_1_d_bits_size_i      (h2_bank1_d_bits_size),
    .io_tl_d_1_d_bits_source_i    (h2_bank1_d_bits_source),
    .io_tl_d_1_d_bits_sink_i      (h2_bank1_d_bits_sink),
    .io_tl_d_1_d_bits_data_i      (h2_bank1_d_bits_data),
    .io_tl_d_1_d_bits_error_i     (h2_bank1_d_bits_error)
  );

  // 行 3 · 地址译码
  TlulRouter routers_3 (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_tl_h_a_ready_o            (io_tl_h_3_a_ready_o),
    .io_tl_h_a_valid_i            (io_tl_h_3_a_valid_i),
    .io_tl_h_a_bits_opcode_i      (io_tl_h_3_a_bits_opcode_i),
    .io_tl_h_a_bits_size_i        (io_tl_h_3_a_bits_size_i),
    .io_tl_h_a_bits_source_i      (io_tl_h_3_a_bits_source_i),
    .io_tl_h_a_bits_address_i     (io_tl_h_3_a_bits_address_i),
    .io_tl_h_a_bits_mask_i        (io_tl_h_3_a_bits_mask_i),
    .io_tl_h_a_bits_data_i        (io_tl_h_3_a_bits_data_i),
    .io_tl_h_d_ready_i            (io_tl_h_3_d_ready_i),
    .io_tl_h_d_valid_o            (io_tl_h_3_d_valid_o),
    .io_tl_h_d_bits_opcode_o      (io_tl_h_3_d_bits_opcode_o),
    .io_tl_h_d_bits_param_o       (io_tl_h_3_d_bits_param_o),
    .io_tl_h_d_bits_size_o        (io_tl_h_3_d_bits_size_o),
    .io_tl_h_d_bits_source_o      (io_tl_h_3_d_bits_source_o),
    .io_tl_h_d_bits_sink_o        (io_tl_h_3_d_bits_sink_o),
    .io_tl_h_d_bits_data_o        (io_tl_h_3_d_bits_data_o),
    .io_tl_h_d_bits_error_o       (io_tl_h_3_d_bits_error_o),
    .io_tl_d_0_a_ready_i          (h3_bank0_a_ready),
    .io_tl_d_0_a_valid_o          (h3_bank0_a_valid),
    .io_tl_d_0_a_bits_opcode_o    (h3_bank0_a_bits_opcode),
    .io_tl_d_0_a_bits_size_o      (h3_bank0_a_bits_size),
    .io_tl_d_0_a_bits_source_o    (h3_bank0_a_bits_source),
    .io_tl_d_0_a_bits_address_o   (h3_bank0_a_bits_address),
    .io_tl_d_0_a_bits_mask_o      (h3_bank0_a_bits_mask),
    .io_tl_d_0_a_bits_data_o      (h3_bank0_a_bits_data),
    .io_tl_d_0_d_ready_o          (h3_bank0_d_ready),
    .io_tl_d_0_d_valid_i          (h3_bank0_d_valid),
    .io_tl_d_0_d_bits_opcode_i    (h3_bank0_d_bits_opcode),
    .io_tl_d_0_d_bits_param_i     (h3_bank0_d_bits_param),
    .io_tl_d_0_d_bits_size_i      (h3_bank0_d_bits_size),
    .io_tl_d_0_d_bits_source_i    (h3_bank0_d_bits_source),
    .io_tl_d_0_d_bits_sink_i      (h3_bank0_d_bits_sink),
    .io_tl_d_0_d_bits_data_i      (h3_bank0_d_bits_data),
    .io_tl_d_0_d_bits_error_i     (h3_bank0_d_bits_error),
    .io_tl_d_1_a_ready_i          (h3_bank1_a_ready),
    .io_tl_d_1_a_valid_o          (h3_bank1_a_valid),
    .io_tl_d_1_a_bits_opcode_o    (h3_bank1_a_bits_opcode),
    .io_tl_d_1_a_bits_size_o      (h3_bank1_a_bits_size),
    .io_tl_d_1_a_bits_source_o    (h3_bank1_a_bits_source),
    .io_tl_d_1_a_bits_address_o   (h3_bank1_a_bits_address),
    .io_tl_d_1_a_bits_mask_o      (h3_bank1_a_bits_mask),
    .io_tl_d_1_a_bits_data_o      (h3_bank1_a_bits_data),
    .io_tl_d_1_d_ready_o          (h3_bank1_d_ready),
    .io_tl_d_1_d_valid_i          (h3_bank1_d_valid),
    .io_tl_d_1_d_bits_opcode_i    (h3_bank1_d_bits_opcode),
    .io_tl_d_1_d_bits_param_i     (h3_bank1_d_bits_param),
    .io_tl_d_1_d_bits_size_i      (h3_bank1_d_bits_size),
    .io_tl_d_1_d_bits_source_i    (h3_bank1_d_bits_source),
    .io_tl_d_1_d_bits_sink_i      (h3_bank1_d_bits_sink),
    .io_tl_d_1_d_bits_data_i      (h3_bank1_d_bits_data),
    .io_tl_d_1_d_bits_error_i     (h3_bank1_d_bits_error)
  );

  // 列 0 · 同一存储体的主机竞争
  TlulArbiter arbiters_0 (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_tl_h_0_a_ready_o          (h0_bank0_a_ready),
    .io_tl_h_0_a_valid_i          (h0_bank0_a_valid),
    .io_tl_h_0_a_bits_opcode_i    (h0_bank0_a_bits_opcode),
    .io_tl_h_0_a_bits_size_i      (h0_bank0_a_bits_size),
    .io_tl_h_0_a_bits_source_i    (h0_bank0_a_bits_source),
    .io_tl_h_0_a_bits_address_i   (h0_bank0_a_bits_address),
    .io_tl_h_0_a_bits_mask_i      (h0_bank0_a_bits_mask),
    .io_tl_h_0_a_bits_data_i      (h0_bank0_a_bits_data),
    .io_tl_h_0_d_ready_i          (h0_bank0_d_ready),
    .io_tl_h_0_d_valid_o          (h0_bank0_d_valid),
    .io_tl_h_0_d_bits_opcode_o    (h0_bank0_d_bits_opcode),
    .io_tl_h_0_d_bits_param_o     (h0_bank0_d_bits_param),
    .io_tl_h_0_d_bits_size_o      (h0_bank0_d_bits_size),
    .io_tl_h_0_d_bits_source_o    (h0_bank0_d_bits_source),
    .io_tl_h_0_d_bits_sink_o      (h0_bank0_d_bits_sink),
    .io_tl_h_0_d_bits_data_o      (h0_bank0_d_bits_data),
    .io_tl_h_0_d_bits_error_o     (h0_bank0_d_bits_error),
    .io_tl_h_1_a_ready_o          (h1_bank0_a_ready),
    .io_tl_h_1_a_valid_i          (h1_bank0_a_valid),
    .io_tl_h_1_a_bits_opcode_i    (h1_bank0_a_bits_opcode),
    .io_tl_h_1_a_bits_size_i      (h1_bank0_a_bits_size),
    .io_tl_h_1_a_bits_source_i    (h1_bank0_a_bits_source),
    .io_tl_h_1_a_bits_address_i   (h1_bank0_a_bits_address),
    .io_tl_h_1_a_bits_mask_i      (h1_bank0_a_bits_mask),
    .io_tl_h_1_a_bits_data_i      (h1_bank0_a_bits_data),
    .io_tl_h_1_d_ready_i          (h1_bank0_d_ready),
    .io_tl_h_1_d_valid_o          (h1_bank0_d_valid),
    .io_tl_h_1_d_bits_opcode_o    (h1_bank0_d_bits_opcode),
    .io_tl_h_1_d_bits_param_o     (h1_bank0_d_bits_param),
    .io_tl_h_1_d_bits_size_o      (h1_bank0_d_bits_size),
    .io_tl_h_1_d_bits_source_o    (h1_bank0_d_bits_source),
    .io_tl_h_1_d_bits_sink_o      (h1_bank0_d_bits_sink),
    .io_tl_h_1_d_bits_data_o      (h1_bank0_d_bits_data),
    .io_tl_h_1_d_bits_error_o     (h1_bank0_d_bits_error),
    .io_tl_h_2_a_ready_o          (h2_bank0_a_ready),
    .io_tl_h_2_a_valid_i          (h2_bank0_a_valid),
    .io_tl_h_2_a_bits_opcode_i    (h2_bank0_a_bits_opcode),
    .io_tl_h_2_a_bits_size_i      (h2_bank0_a_bits_size),
    .io_tl_h_2_a_bits_source_i    (h2_bank0_a_bits_source),
    .io_tl_h_2_a_bits_address_i   (h2_bank0_a_bits_address),
    .io_tl_h_2_a_bits_mask_i      (h2_bank0_a_bits_mask),
    .io_tl_h_2_a_bits_data_i      (h2_bank0_a_bits_data),
    .io_tl_h_2_d_ready_i          (h2_bank0_d_ready),
    .io_tl_h_2_d_valid_o          (h2_bank0_d_valid),
    .io_tl_h_2_d_bits_opcode_o    (h2_bank0_d_bits_opcode),
    .io_tl_h_2_d_bits_param_o     (h2_bank0_d_bits_param),
    .io_tl_h_2_d_bits_size_o      (h2_bank0_d_bits_size),
    .io_tl_h_2_d_bits_source_o    (h2_bank0_d_bits_source),
    .io_tl_h_2_d_bits_sink_o      (h2_bank0_d_bits_sink),
    .io_tl_h_2_d_bits_data_o      (h2_bank0_d_bits_data),
    .io_tl_h_2_d_bits_error_o     (h2_bank0_d_bits_error),
    .io_tl_h_3_a_ready_o          (h3_bank0_a_ready),
    .io_tl_h_3_a_valid_i          (h3_bank0_a_valid),
    .io_tl_h_3_a_bits_opcode_i    (h3_bank0_a_bits_opcode),
    .io_tl_h_3_a_bits_size_i      (h3_bank0_a_bits_size),
    .io_tl_h_3_a_bits_source_i    (h3_bank0_a_bits_source),
    .io_tl_h_3_a_bits_address_i   (h3_bank0_a_bits_address),
    .io_tl_h_3_a_bits_mask_i      (h3_bank0_a_bits_mask),
    .io_tl_h_3_a_bits_data_i      (h3_bank0_a_bits_data),
    .io_tl_h_3_d_ready_i          (h3_bank0_d_ready),
    .io_tl_h_3_d_valid_o          (h3_bank0_d_valid),
    .io_tl_h_3_d_bits_opcode_o    (h3_bank0_d_bits_opcode),
    .io_tl_h_3_d_bits_param_o     (h3_bank0_d_bits_param),
    .io_tl_h_3_d_bits_size_o      (h3_bank0_d_bits_size),
    .io_tl_h_3_d_bits_source_o    (h3_bank0_d_bits_source),
    .io_tl_h_3_d_bits_sink_o      (h3_bank0_d_bits_sink),
    .io_tl_h_3_d_bits_data_o      (h3_bank0_d_bits_data),
    .io_tl_h_3_d_bits_error_o     (h3_bank0_d_bits_error),
    .io_tl_d_a_ready_i            (io_tl_d_0_a_ready_i),
    .io_tl_d_a_valid_o            (io_tl_d_0_a_valid_o),
    .io_tl_d_a_bits_opcode_o      (io_tl_d_0_a_bits_opcode_o),
    .io_tl_d_a_bits_size_o        (io_tl_d_0_a_bits_size_o),
    .io_tl_d_a_bits_source_o      (io_tl_d_0_a_bits_source_o),
    .io_tl_d_a_bits_address_o     (io_tl_d_0_a_bits_address_o),
    .io_tl_d_a_bits_mask_o        (io_tl_d_0_a_bits_mask_o),
    .io_tl_d_a_bits_data_o        (io_tl_d_0_a_bits_data_o),
    .io_tl_d_d_ready_o            (io_tl_d_0_d_ready_o),
    .io_tl_d_d_valid_i            (io_tl_d_0_d_valid_i),
    .io_tl_d_d_bits_opcode_i      (io_tl_d_0_d_bits_opcode_i),
    .io_tl_d_d_bits_param_i       (io_tl_d_0_d_bits_param_i),
    .io_tl_d_d_bits_size_i        (io_tl_d_0_d_bits_size_i),
    .io_tl_d_d_bits_source_i      (io_tl_d_0_d_bits_source_i),
    .io_tl_d_d_bits_sink_i        (io_tl_d_0_d_bits_sink_i),
    .io_tl_d_d_bits_data_i        (io_tl_d_0_d_bits_data_i),
    .io_tl_d_d_bits_error_i       (io_tl_d_0_d_bits_error_i)
  );

  // 列 1 · 同一存储体的主机竞争
  TlulArbiter arbiters_1 (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_tl_h_0_a_ready_o          (h0_bank1_a_ready),
    .io_tl_h_0_a_valid_i          (h0_bank1_a_valid),
    .io_tl_h_0_a_bits_opcode_i    (h0_bank1_a_bits_opcode),
    .io_tl_h_0_a_bits_size_i      (h0_bank1_a_bits_size),
    .io_tl_h_0_a_bits_source_i    (h0_bank1_a_bits_source),
    .io_tl_h_0_a_bits_address_i   (h0_bank1_a_bits_address),
    .io_tl_h_0_a_bits_mask_i      (h0_bank1_a_bits_mask),
    .io_tl_h_0_a_bits_data_i      (h0_bank1_a_bits_data),
    .io_tl_h_0_d_ready_i          (h0_bank1_d_ready),
    .io_tl_h_0_d_valid_o          (h0_bank1_d_valid),
    .io_tl_h_0_d_bits_opcode_o    (h0_bank1_d_bits_opcode),
    .io_tl_h_0_d_bits_param_o     (h0_bank1_d_bits_param),
    .io_tl_h_0_d_bits_size_o      (h0_bank1_d_bits_size),
    .io_tl_h_0_d_bits_source_o    (h0_bank1_d_bits_source),
    .io_tl_h_0_d_bits_sink_o      (h0_bank1_d_bits_sink),
    .io_tl_h_0_d_bits_data_o      (h0_bank1_d_bits_data),
    .io_tl_h_0_d_bits_error_o     (h0_bank1_d_bits_error),
    .io_tl_h_1_a_ready_o          (h1_bank1_a_ready),
    .io_tl_h_1_a_valid_i          (h1_bank1_a_valid),
    .io_tl_h_1_a_bits_opcode_i    (h1_bank1_a_bits_opcode),
    .io_tl_h_1_a_bits_size_i      (h1_bank1_a_bits_size),
    .io_tl_h_1_a_bits_source_i    (h1_bank1_a_bits_source),
    .io_tl_h_1_a_bits_address_i   (h1_bank1_a_bits_address),
    .io_tl_h_1_a_bits_mask_i      (h1_bank1_a_bits_mask),
    .io_tl_h_1_a_bits_data_i      (h1_bank1_a_bits_data),
    .io_tl_h_1_d_ready_i          (h1_bank1_d_ready),
    .io_tl_h_1_d_valid_o          (h1_bank1_d_valid),
    .io_tl_h_1_d_bits_opcode_o    (h1_bank1_d_bits_opcode),
    .io_tl_h_1_d_bits_param_o     (h1_bank1_d_bits_param),
    .io_tl_h_1_d_bits_size_o      (h1_bank1_d_bits_size),
    .io_tl_h_1_d_bits_source_o    (h1_bank1_d_bits_source),
    .io_tl_h_1_d_bits_sink_o      (h1_bank1_d_bits_sink),
    .io_tl_h_1_d_bits_data_o      (h1_bank1_d_bits_data),
    .io_tl_h_1_d_bits_error_o     (h1_bank1_d_bits_error),
    .io_tl_h_2_a_ready_o          (h2_bank1_a_ready),
    .io_tl_h_2_a_valid_i          (h2_bank1_a_valid),
    .io_tl_h_2_a_bits_opcode_i    (h2_bank1_a_bits_opcode),
    .io_tl_h_2_a_bits_size_i      (h2_bank1_a_bits_size),
    .io_tl_h_2_a_bits_source_i    (h2_bank1_a_bits_source),
    .io_tl_h_2_a_bits_address_i   (h2_bank1_a_bits_address),
    .io_tl_h_2_a_bits_mask_i      (h2_bank1_a_bits_mask),
    .io_tl_h_2_a_bits_data_i      (h2_bank1_a_bits_data),
    .io_tl_h_2_d_ready_i          (h2_bank1_d_ready),
    .io_tl_h_2_d_valid_o          (h2_bank1_d_valid),
    .io_tl_h_2_d_bits_opcode_o    (h2_bank1_d_bits_opcode),
    .io_tl_h_2_d_bits_param_o     (h2_bank1_d_bits_param),
    .io_tl_h_2_d_bits_size_o      (h2_bank1_d_bits_size),
    .io_tl_h_2_d_bits_source_o    (h2_bank1_d_bits_source),
    .io_tl_h_2_d_bits_sink_o      (h2_bank1_d_bits_sink),
    .io_tl_h_2_d_bits_data_o      (h2_bank1_d_bits_data),
    .io_tl_h_2_d_bits_error_o     (h2_bank1_d_bits_error),
    .io_tl_h_3_a_ready_o          (h3_bank1_a_ready),
    .io_tl_h_3_a_valid_i          (h3_bank1_a_valid),
    .io_tl_h_3_a_bits_opcode_i    (h3_bank1_a_bits_opcode),
    .io_tl_h_3_a_bits_size_i      (h3_bank1_a_bits_size),
    .io_tl_h_3_a_bits_source_i    (h3_bank1_a_bits_source),
    .io_tl_h_3_a_bits_address_i   (h3_bank1_a_bits_address),
    .io_tl_h_3_a_bits_mask_i      (h3_bank1_a_bits_mask),
    .io_tl_h_3_a_bits_data_i      (h3_bank1_a_bits_data),
    .io_tl_h_3_d_ready_i          (h3_bank1_d_ready),
    .io_tl_h_3_d_valid_o          (h3_bank1_d_valid),
    .io_tl_h_3_d_bits_opcode_o    (h3_bank1_d_bits_opcode),
    .io_tl_h_3_d_bits_param_o     (h3_bank1_d_bits_param),
    .io_tl_h_3_d_bits_size_o      (h3_bank1_d_bits_size),
    .io_tl_h_3_d_bits_source_o    (h3_bank1_d_bits_source),
    .io_tl_h_3_d_bits_sink_o      (h3_bank1_d_bits_sink),
    .io_tl_h_3_d_bits_data_o      (h3_bank1_d_bits_data),
    .io_tl_h_3_d_bits_error_o     (h3_bank1_d_bits_error),
    .io_tl_d_a_ready_i            (io_tl_d_1_a_ready_i),
    .io_tl_d_a_valid_o            (io_tl_d_1_a_valid_o),
    .io_tl_d_a_bits_opcode_o      (io_tl_d_1_a_bits_opcode_o),
    .io_tl_d_a_bits_size_o        (io_tl_d_1_a_bits_size_o),
    .io_tl_d_a_bits_source_o      (io_tl_d_1_a_bits_source_o),
    .io_tl_d_a_bits_address_o     (io_tl_d_1_a_bits_address_o),
    .io_tl_d_a_bits_mask_o        (io_tl_d_1_a_bits_mask_o),
    .io_tl_d_a_bits_data_o        (io_tl_d_1_a_bits_data_o),
    .io_tl_d_d_ready_o            (io_tl_d_1_d_ready_o),
    .io_tl_d_d_valid_i            (io_tl_d_1_d_valid_i),
    .io_tl_d_d_bits_opcode_i      (io_tl_d_1_d_bits_opcode_i),
    .io_tl_d_d_bits_param_i       (io_tl_d_1_d_bits_param_i),
    .io_tl_d_d_bits_size_i        (io_tl_d_1_d_bits_size_i),
    .io_tl_d_d_bits_source_i      (io_tl_d_1_d_bits_source_i),
    .io_tl_d_d_bits_sink_i        (io_tl_d_1_d_bits_sink_i),
    .io_tl_d_d_bits_data_i        (io_tl_d_1_d_bits_data_i),
    .io_tl_d_d_bits_error_i       (io_tl_d_1_d_bits_error_i)
  );
endmodule
