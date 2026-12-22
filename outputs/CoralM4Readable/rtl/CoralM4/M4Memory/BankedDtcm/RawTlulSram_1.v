// Coral M4 · RawTlulSram_1
// 原始实现  hdl/chisel/src/soc/RawTlulSram.scala
// 总线 ⇄ adapter ⇄ sram。写数据向下，读数据和完成信号向上。
module RawTlulSram_1 (
  input  wire            clock,
  input  wire            reset,

  // tl_a
  output wire            io_tl_a_ready,
  input  wire            io_tl_a_valid,
  input  wire [2:0]      io_tl_a_bits_opcode,
  input  wire [3:0]      io_tl_a_bits_size,
  input  wire [7:0]      io_tl_a_bits_source,
  input  wire [31:0]     io_tl_a_bits_address,
  input  wire [15:0]     io_tl_a_bits_mask,
  input  wire [127:0]    io_tl_a_bits_data,

  // tl_d
  input  wire            io_tl_d_ready,
  output wire            io_tl_d_valid,
  output wire [2:0]      io_tl_d_bits_opcode,
  output wire [2:0]      io_tl_d_bits_param,
  output wire [3:0]      io_tl_d_bits_size,
  output wire [7:0]      io_tl_d_bits_source,
  output wire            io_tl_d_bits_sink,
  output wire [127:0]    io_tl_d_bits_data,
  output wire            io_tl_d_bits_error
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
    .clock                      (clock),
    .reset                      (reset),
    .io_tl_a_ready              (io_tl_a_ready),
    .io_tl_a_valid              (io_tl_a_valid),
    .io_tl_a_bits_opcode        (io_tl_a_bits_opcode),
    .io_tl_a_bits_size          (io_tl_a_bits_size),
    .io_tl_a_bits_source        (io_tl_a_bits_source),
    .io_tl_a_bits_address       (io_tl_a_bits_address),
    .io_tl_a_bits_mask          (io_tl_a_bits_mask),
    .io_tl_a_bits_data          (io_tl_a_bits_data),
    .io_tl_d_ready              (io_tl_d_ready),
    .io_tl_d_valid              (io_tl_d_valid),
    .io_tl_d_bits_opcode        (io_tl_d_bits_opcode),
    .io_tl_d_bits_param         (io_tl_d_bits_param),
    .io_tl_d_bits_size          (io_tl_d_bits_size),
    .io_tl_d_bits_source        (io_tl_d_bits_source),
    .io_tl_d_bits_sink          (io_tl_d_bits_sink),
    .io_tl_d_bits_data          (io_tl_d_bits_data),
    .io_tl_d_bits_error         (io_tl_d_bits_error),
    .io_sram_enable             (sram_enable),
    .io_sram_write              (sram_write),
    .io_sram_addr               (sram_addr),
    .io_sram_wdata              (sram_wdata),
    .io_sram_wmask              (sram_wmask),
    .io_sram_rdata              (sram_rdata),
    .io_sram_rvalid             (sram_rvalid)
  );

  // 存储侧只接收行地址和字节掩码。
  SRAM_1024x128_1 sram (
    .clock                      (clock),
    .reset                      (reset),
    .io_addr                    (sram_addr),
    .io_enable                  (sram_enable),
    .io_write                   (sram_write),
    .io_wdata                   (sram_wdata),
    .io_wmask                   (sram_wmask),
    .io_rdata                   (sram_rdata),
    .io_rvalid                  (sram_rvalid)
  );
endmodule
