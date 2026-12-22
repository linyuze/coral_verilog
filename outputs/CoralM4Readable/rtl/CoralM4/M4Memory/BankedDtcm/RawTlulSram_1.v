// Coral M4 · RawTlulSram_1
// 原始实现  hdl/chisel/src/soc/RawTlulSram.scala
// 总线 ⇄ adapter ⇄ sram。写数据向下，读数据和完成信号向上。
module RawTlulSram_1 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // tl_a
  output wire            io_tl_a_ready_o,  // 输出 tl a 就绪
  input  wire            io_tl_a_valid_i,  // 输入 tl a 有效
  input  wire [2:0]      io_tl_a_bits_opcode_i,  // 输入 tl a 位域 操作码
  input  wire [3:0]      io_tl_a_bits_size_i,  // 输入 tl a 位域 长度
  input  wire [7:0]      io_tl_a_bits_source_i,  // 输入 tl a 位域 源
  input  wire [31:0]     io_tl_a_bits_address_i,  // 输入 tl a 位域 地址
  input  wire [15:0]     io_tl_a_bits_mask_i,  // 输入 tl a 位域 掩码
  input  wire [127:0]    io_tl_a_bits_data_i,  // 输入 tl a 位域 数据

  // tl_d
  input  wire            io_tl_d_ready_i,  // 输入 tl d 就绪
  output wire            io_tl_d_valid_o,  // 输出 tl d 有效
  output wire [2:0]      io_tl_d_bits_opcode_o,  // 输出 tl d 位域 操作码
  output wire [2:0]      io_tl_d_bits_param_o,  // 输出 tl d 位域 param
  output wire [3:0]      io_tl_d_bits_size_o,  // 输出 tl d 位域 长度
  output wire [7:0]      io_tl_d_bits_source_o,  // 输出 tl d 位域 源
  output wire            io_tl_d_bits_sink_o,  // 输出 tl d 位域 sink
  output wire [127:0]    io_tl_d_bits_data_o,  // 输出 tl d 位域 数据
  output wire            io_tl_d_bits_error_o  // 输出 tl d 位域 错误
);

  wire           sram_enable;
  wire           sram_write;
  wire [9:0]     sram_addr;
  wire [127:0]   sram_wdata;
  wire [15:0]    sram_wmask;
  wire [127:0]   sram_rdata;
  wire           sram_rvalid;

  // 总线侧负责握手、地址换算和应答排队。
  RawTlulToSram adapter (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_tl_a_ready_o              (io_tl_a_ready_o),
    .io_tl_a_valid_i              (io_tl_a_valid_i),
    .io_tl_a_bits_opcode_i        (io_tl_a_bits_opcode_i),
    .io_tl_a_bits_size_i          (io_tl_a_bits_size_i),
    .io_tl_a_bits_source_i        (io_tl_a_bits_source_i),
    .io_tl_a_bits_address_i       (io_tl_a_bits_address_i),
    .io_tl_a_bits_mask_i          (io_tl_a_bits_mask_i),
    .io_tl_a_bits_data_i          (io_tl_a_bits_data_i),
    .io_tl_d_ready_i              (io_tl_d_ready_i),
    .io_tl_d_valid_o              (io_tl_d_valid_o),
    .io_tl_d_bits_opcode_o        (io_tl_d_bits_opcode_o),
    .io_tl_d_bits_param_o         (io_tl_d_bits_param_o),
    .io_tl_d_bits_size_o          (io_tl_d_bits_size_o),
    .io_tl_d_bits_source_o        (io_tl_d_bits_source_o),
    .io_tl_d_bits_sink_o          (io_tl_d_bits_sink_o),
    .io_tl_d_bits_data_o          (io_tl_d_bits_data_o),
    .io_tl_d_bits_error_o         (io_tl_d_bits_error_o),
    .io_sram_enable_o             (sram_enable),
    .io_sram_write_o              (sram_write),
    .io_sram_addr_o               (sram_addr),
    .io_sram_wdata_o              (sram_wdata),
    .io_sram_wmask_o              (sram_wmask),
    .io_sram_rdata_i              (sram_rdata),
    .io_sram_rvalid_i             (sram_rvalid)
  );

  // 存储侧只接收行地址和字节掩码。
  SRAM_1024x128_1 sram (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_addr_i                    (sram_addr),
    .io_enable_i                  (sram_enable),
    .io_write_i                   (sram_write),
    .io_wdata_i                   (sram_wdata),
    .io_wmask_i                   (sram_wmask),
    .io_rdata_o                   (sram_rdata),
    .io_rvalid_o                  (sram_rvalid)
  );
endmodule
