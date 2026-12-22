// Coral M4 · BankedDtcm
// 原始实现  hdl/chisel/src/coralnpu/BankedDtcm.scala
// 4 路主机 ⇄ 本地交叉开关 ⇄ 2 个 SRAM 存储体。
module BankedDtcm (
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
  output wire            io_tl_h_3_d_bits_error_o  // 输出 tl h d 位域 错误
);

  wire           bank0_a_ready;
  wire           bank0_a_valid;
  wire [2:0]     bank0_a_bits_opcode;
  wire [3:0]     bank0_a_bits_size;
  wire [7:0]     bank0_a_bits_source;
  wire [31:0]    bank0_a_bits_address;
  wire [15:0]    bank0_a_bits_mask;
  wire [127:0]   bank0_a_bits_data;
  wire           bank0_d_ready;
  wire           bank0_d_valid;
  wire [2:0]     bank0_d_bits_opcode;
  wire [2:0]     bank0_d_bits_param;
  wire [3:0]     bank0_d_bits_size;
  wire [7:0]     bank0_d_bits_source;
  wire           bank0_d_bits_sink;
  wire [127:0]   bank0_d_bits_data;
  wire           bank0_d_bits_error;
  wire           bank1_a_ready;
  wire           bank1_a_valid;
  wire [2:0]     bank1_a_bits_opcode;
  wire [3:0]     bank1_a_bits_size;
  wire [7:0]     bank1_a_bits_source;
  wire [31:0]    bank1_a_bits_address;
  wire [15:0]    bank1_a_bits_mask;
  wire [127:0]   bank1_a_bits_data;
  wire           bank1_d_ready;
  wire           bank1_d_valid;
  wire [2:0]     bank1_d_bits_opcode;
  wire [2:0]     bank1_d_bits_param;
  wire [3:0]     bank1_d_bits_size;
  wire [7:0]     bank1_d_bits_source;
  wire           bank1_d_bits_sink;
  wire [127:0]   bank1_d_bits_data;
  wire           bank1_d_bits_error;

  // ① 主机侧选择目标存储体。
  TlulLocalXbar xbar (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_tl_h_0_a_ready_o          (io_tl_h_0_a_ready_o),
    .io_tl_h_0_a_valid_i          (io_tl_h_0_a_valid_i),
    .io_tl_h_0_a_bits_opcode_i    (io_tl_h_0_a_bits_opcode_i),
    .io_tl_h_0_a_bits_size_i      (io_tl_h_0_a_bits_size_i),
    .io_tl_h_0_a_bits_source_i    (io_tl_h_0_a_bits_source_i),
    .io_tl_h_0_a_bits_address_i   (io_tl_h_0_a_bits_address_i),
    .io_tl_h_0_a_bits_mask_i      (io_tl_h_0_a_bits_mask_i),
    .io_tl_h_0_a_bits_data_i      (io_tl_h_0_a_bits_data_i),
    .io_tl_h_0_d_ready_i          (io_tl_h_0_d_ready_i),
    .io_tl_h_0_d_valid_o          (io_tl_h_0_d_valid_o),
    .io_tl_h_0_d_bits_opcode_o    (io_tl_h_0_d_bits_opcode_o),
    .io_tl_h_0_d_bits_param_o     (io_tl_h_0_d_bits_param_o),
    .io_tl_h_0_d_bits_size_o      (io_tl_h_0_d_bits_size_o),
    .io_tl_h_0_d_bits_source_o    (io_tl_h_0_d_bits_source_o),
    .io_tl_h_0_d_bits_sink_o      (io_tl_h_0_d_bits_sink_o),
    .io_tl_h_0_d_bits_data_o      (io_tl_h_0_d_bits_data_o),
    .io_tl_h_0_d_bits_error_o     (io_tl_h_0_d_bits_error_o),
    .io_tl_h_1_a_ready_o          (io_tl_h_1_a_ready_o),
    .io_tl_h_1_a_valid_i          (io_tl_h_1_a_valid_i),
    .io_tl_h_1_a_bits_opcode_i    (io_tl_h_1_a_bits_opcode_i),
    .io_tl_h_1_a_bits_size_i      (io_tl_h_1_a_bits_size_i),
    .io_tl_h_1_a_bits_source_i    (io_tl_h_1_a_bits_source_i),
    .io_tl_h_1_a_bits_address_i   (io_tl_h_1_a_bits_address_i),
    .io_tl_h_1_a_bits_mask_i      (io_tl_h_1_a_bits_mask_i),
    .io_tl_h_1_a_bits_data_i      (io_tl_h_1_a_bits_data_i),
    .io_tl_h_1_d_ready_i          (io_tl_h_1_d_ready_i),
    .io_tl_h_1_d_valid_o          (io_tl_h_1_d_valid_o),
    .io_tl_h_1_d_bits_opcode_o    (io_tl_h_1_d_bits_opcode_o),
    .io_tl_h_1_d_bits_param_o     (io_tl_h_1_d_bits_param_o),
    .io_tl_h_1_d_bits_size_o      (io_tl_h_1_d_bits_size_o),
    .io_tl_h_1_d_bits_source_o    (io_tl_h_1_d_bits_source_o),
    .io_tl_h_1_d_bits_sink_o      (io_tl_h_1_d_bits_sink_o),
    .io_tl_h_1_d_bits_data_o      (io_tl_h_1_d_bits_data_o),
    .io_tl_h_1_d_bits_error_o     (io_tl_h_1_d_bits_error_o),
    .io_tl_h_2_a_ready_o          (io_tl_h_2_a_ready_o),
    .io_tl_h_2_a_valid_i          (io_tl_h_2_a_valid_i),
    .io_tl_h_2_a_bits_opcode_i    (io_tl_h_2_a_bits_opcode_i),
    .io_tl_h_2_a_bits_size_i      (io_tl_h_2_a_bits_size_i),
    .io_tl_h_2_a_bits_source_i    (io_tl_h_2_a_bits_source_i),
    .io_tl_h_2_a_bits_address_i   (io_tl_h_2_a_bits_address_i),
    .io_tl_h_2_a_bits_mask_i      (io_tl_h_2_a_bits_mask_i),
    .io_tl_h_2_a_bits_data_i      (io_tl_h_2_a_bits_data_i),
    .io_tl_h_2_d_ready_i          (io_tl_h_2_d_ready_i),
    .io_tl_h_2_d_valid_o          (io_tl_h_2_d_valid_o),
    .io_tl_h_2_d_bits_opcode_o    (io_tl_h_2_d_bits_opcode_o),
    .io_tl_h_2_d_bits_param_o     (io_tl_h_2_d_bits_param_o),
    .io_tl_h_2_d_bits_size_o      (io_tl_h_2_d_bits_size_o),
    .io_tl_h_2_d_bits_source_o    (io_tl_h_2_d_bits_source_o),
    .io_tl_h_2_d_bits_sink_o      (io_tl_h_2_d_bits_sink_o),
    .io_tl_h_2_d_bits_data_o      (io_tl_h_2_d_bits_data_o),
    .io_tl_h_2_d_bits_error_o     (io_tl_h_2_d_bits_error_o),
    .io_tl_h_3_a_ready_o          (io_tl_h_3_a_ready_o),
    .io_tl_h_3_a_valid_i          (io_tl_h_3_a_valid_i),
    .io_tl_h_3_a_bits_opcode_i    (io_tl_h_3_a_bits_opcode_i),
    .io_tl_h_3_a_bits_size_i      (io_tl_h_3_a_bits_size_i),
    .io_tl_h_3_a_bits_source_i    (io_tl_h_3_a_bits_source_i),
    .io_tl_h_3_a_bits_address_i   (io_tl_h_3_a_bits_address_i),
    .io_tl_h_3_a_bits_mask_i      (io_tl_h_3_a_bits_mask_i),
    .io_tl_h_3_a_bits_data_i      (io_tl_h_3_a_bits_data_i),
    .io_tl_h_3_d_ready_i          (io_tl_h_3_d_ready_i),
    .io_tl_h_3_d_valid_o          (io_tl_h_3_d_valid_o),
    .io_tl_h_3_d_bits_opcode_o    (io_tl_h_3_d_bits_opcode_o),
    .io_tl_h_3_d_bits_param_o     (io_tl_h_3_d_bits_param_o),
    .io_tl_h_3_d_bits_size_o      (io_tl_h_3_d_bits_size_o),
    .io_tl_h_3_d_bits_source_o    (io_tl_h_3_d_bits_source_o),
    .io_tl_h_3_d_bits_sink_o      (io_tl_h_3_d_bits_sink_o),
    .io_tl_h_3_d_bits_data_o      (io_tl_h_3_d_bits_data_o),
    .io_tl_h_3_d_bits_error_o     (io_tl_h_3_d_bits_error_o),
    .io_tl_d_0_a_ready_i          (bank0_a_ready),
    .io_tl_d_0_a_valid_o          (bank0_a_valid),
    .io_tl_d_0_a_bits_opcode_o    (bank0_a_bits_opcode),
    .io_tl_d_0_a_bits_size_o      (bank0_a_bits_size),
    .io_tl_d_0_a_bits_source_o    (bank0_a_bits_source),
    .io_tl_d_0_a_bits_address_o   (bank0_a_bits_address),
    .io_tl_d_0_a_bits_mask_o      (bank0_a_bits_mask),
    .io_tl_d_0_a_bits_data_o      (bank0_a_bits_data),
    .io_tl_d_0_d_ready_o          (bank0_d_ready),
    .io_tl_d_0_d_valid_i          (bank0_d_valid),
    .io_tl_d_0_d_bits_opcode_i    (bank0_d_bits_opcode),
    .io_tl_d_0_d_bits_param_i     (bank0_d_bits_param),
    .io_tl_d_0_d_bits_size_i      (bank0_d_bits_size),
    .io_tl_d_0_d_bits_source_i    (bank0_d_bits_source),
    .io_tl_d_0_d_bits_sink_i      (bank0_d_bits_sink),
    .io_tl_d_0_d_bits_data_i      (bank0_d_bits_data),
    .io_tl_d_0_d_bits_error_i     (bank0_d_bits_error),
    .io_tl_d_1_a_ready_i          (bank1_a_ready),
    .io_tl_d_1_a_valid_o          (bank1_a_valid),
    .io_tl_d_1_a_bits_opcode_o    (bank1_a_bits_opcode),
    .io_tl_d_1_a_bits_size_o      (bank1_a_bits_size),
    .io_tl_d_1_a_bits_source_o    (bank1_a_bits_source),
    .io_tl_d_1_a_bits_address_o   (bank1_a_bits_address),
    .io_tl_d_1_a_bits_mask_o      (bank1_a_bits_mask),
    .io_tl_d_1_a_bits_data_o      (bank1_a_bits_data),
    .io_tl_d_1_d_ready_o          (bank1_d_ready),
    .io_tl_d_1_d_valid_i          (bank1_d_valid),
    .io_tl_d_1_d_bits_opcode_i    (bank1_d_bits_opcode),
    .io_tl_d_1_d_bits_param_i     (bank1_d_bits_param),
    .io_tl_d_1_d_bits_size_i      (bank1_d_bits_size),
    .io_tl_d_1_d_bits_source_i    (bank1_d_bits_source),
    .io_tl_d_1_d_bits_sink_i      (bank1_d_bits_sink),
    .io_tl_d_1_d_bits_data_i      (bank1_d_bits_data),
    .io_tl_d_1_d_bits_error_i     (bank1_d_bits_error)
  );

  // 存储体 0 · 读写及应答
  RawTlulSram banks_0 (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_tl_a_ready_o              (bank0_a_ready),
    .io_tl_a_valid_i              (bank0_a_valid),
    .io_tl_a_bits_opcode_i        (bank0_a_bits_opcode),
    .io_tl_a_bits_size_i          (bank0_a_bits_size),
    .io_tl_a_bits_source_i        (bank0_a_bits_source),
    .io_tl_a_bits_address_i       (bank0_a_bits_address),
    .io_tl_a_bits_mask_i          (bank0_a_bits_mask),
    .io_tl_a_bits_data_i          (bank0_a_bits_data),
    .io_tl_d_ready_i              (bank0_d_ready),
    .io_tl_d_valid_o              (bank0_d_valid),
    .io_tl_d_bits_opcode_o        (bank0_d_bits_opcode),
    .io_tl_d_bits_param_o         (bank0_d_bits_param),
    .io_tl_d_bits_size_o          (bank0_d_bits_size),
    .io_tl_d_bits_source_o        (bank0_d_bits_source),
    .io_tl_d_bits_sink_o          (bank0_d_bits_sink),
    .io_tl_d_bits_data_o          (bank0_d_bits_data),
    .io_tl_d_bits_error_o         (bank0_d_bits_error)
  );

  // 存储体 1 · 读写及应答
  RawTlulSram_1 banks_1 (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_tl_a_ready_o              (bank1_a_ready),
    .io_tl_a_valid_i              (bank1_a_valid),
    .io_tl_a_bits_opcode_i        (bank1_a_bits_opcode),
    .io_tl_a_bits_size_i          (bank1_a_bits_size),
    .io_tl_a_bits_source_i        (bank1_a_bits_source),
    .io_tl_a_bits_address_i       (bank1_a_bits_address),
    .io_tl_a_bits_mask_i          (bank1_a_bits_mask),
    .io_tl_a_bits_data_i          (bank1_a_bits_data),
    .io_tl_d_ready_i              (bank1_d_ready),
    .io_tl_d_valid_o              (bank1_d_valid),
    .io_tl_d_bits_opcode_o        (bank1_d_bits_opcode),
    .io_tl_d_bits_param_o         (bank1_d_bits_param),
    .io_tl_d_bits_size_o          (bank1_d_bits_size),
    .io_tl_d_bits_source_o        (bank1_d_bits_source),
    .io_tl_d_bits_sink_o          (bank1_d_bits_sink),
    .io_tl_d_bits_data_o          (bank1_d_bits_data),
    .io_tl_d_bits_error_o         (bank1_d_bits_error)
  );
endmodule
