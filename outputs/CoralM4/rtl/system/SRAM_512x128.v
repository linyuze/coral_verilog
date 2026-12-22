// 直接子实例  Sram ×1
// CoralNPU M4 | SRAM_512x128 | Chisel
module SRAM_512x128(
  input          clock,
  input  [8:0]   io_addr,
  input          io_enable,
                 io_write,
  input  [127:0] io_wdata,
  input  [15:0]  io_wmask,
  output [127:0] io_rdata,
  output         io_rvalid
);

  reg io_rvalid_REG;
  always @(posedge clock)
    io_rvalid_REG <= io_enable;

 // ENABLE_INITIAL_REG_

  // sramModules_0  |  128 位读写，16 个独立字节使能
  Sram #(
    .GLOBAL_BASE_ADDR(0),
    .NUM_ENTRIES(512)
  ) sramModules_0 (
    .clock  (clock),
    .enable (io_enable),
    .write  (io_write),
    .addr   (io_addr),
    .wdata  (io_wdata),
    .wmask  (io_wmask),
    .rdata  (io_rdata),
    .rvalid (/* unused */)
  );
  assign io_rvalid = io_rvalid_REG;
endmodule
