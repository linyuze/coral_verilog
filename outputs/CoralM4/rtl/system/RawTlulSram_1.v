// 原始实现  hdl/chisel/src/soc/RawTlulSram.scala
// 直接子实例  RawTlulToSram ×1   SRAM_1024x128_1 ×1
// CoralNPU M4 | RawTlulSram_1 | Chisel
module RawTlulSram_1(
  input          clock,
                 reset,
  output         io_tl_a_ready,
  input          io_tl_a_valid,
  input  [2:0]   io_tl_a_bits_opcode,
  input  [3:0]   io_tl_a_bits_size,
  input  [7:0]   io_tl_a_bits_source,
  input  [31:0]  io_tl_a_bits_address,
  input  [15:0]  io_tl_a_bits_mask,
  input  [127:0] io_tl_a_bits_data,
  input          io_tl_d_ready,
  output         io_tl_d_valid,
  output [2:0]   io_tl_d_bits_opcode,
                 io_tl_d_bits_param,
  output [3:0]   io_tl_d_bits_size,
  output [7:0]   io_tl_d_bits_source,
  output         io_tl_d_bits_sink,
  output [127:0] io_tl_d_bits_data,
  output         io_tl_d_bits_error
);

  wire [127:0] _sram_io_rdata;
  wire         _sram_io_rvalid;
  wire         _adapter_io_sram_enable;
  wire         _adapter_io_sram_write;
  wire [9:0]   _adapter_io_sram_addr;
  wire [127:0] _adapter_io_sram_wdata;
  wire [15:0]  _adapter_io_sram_wmask;
  RawTlulToSram adapter (
    .clock                (clock),
    .reset                (reset),
    .io_tl_a_ready        (io_tl_a_ready),
    .io_tl_a_valid        (io_tl_a_valid),
    .io_tl_a_bits_opcode  (io_tl_a_bits_opcode),
    .io_tl_a_bits_size    (io_tl_a_bits_size),
    .io_tl_a_bits_source  (io_tl_a_bits_source),
    .io_tl_a_bits_address (io_tl_a_bits_address),
    .io_tl_a_bits_mask    (io_tl_a_bits_mask),
    .io_tl_a_bits_data    (io_tl_a_bits_data),
    .io_tl_d_ready        (io_tl_d_ready),
    .io_tl_d_valid        (io_tl_d_valid),
    .io_tl_d_bits_opcode  (io_tl_d_bits_opcode),
    .io_tl_d_bits_param   (io_tl_d_bits_param),
    .io_tl_d_bits_size    (io_tl_d_bits_size),
    .io_tl_d_bits_source  (io_tl_d_bits_source),
    .io_tl_d_bits_sink    (io_tl_d_bits_sink),
    .io_tl_d_bits_data    (io_tl_d_bits_data),
    .io_tl_d_bits_error   (io_tl_d_bits_error),
    .io_sram_enable       (_adapter_io_sram_enable),
    .io_sram_write        (_adapter_io_sram_write),
    .io_sram_addr         (_adapter_io_sram_addr),
    .io_sram_wdata        (_adapter_io_sram_wdata),
    .io_sram_wmask        (_adapter_io_sram_wmask),
    .io_sram_rdata        (_sram_io_rdata),
    .io_sram_rvalid       (_sram_io_rvalid)
  );
  SRAM_1024x128_1 sram (
    .clock     (clock),
    .reset     (reset),
    .io_addr   (_adapter_io_sram_addr),
    .io_enable (_adapter_io_sram_enable),
    .io_write  (_adapter_io_sram_write),
    .io_wdata  (_adapter_io_sram_wdata),
    .io_wmask  (_adapter_io_sram_wmask),
    .io_rdata  (_sram_io_rdata),
    .io_rvalid (_sram_io_rvalid)
  );
endmodule
