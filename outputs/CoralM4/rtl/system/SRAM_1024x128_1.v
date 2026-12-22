// 直接子实例  Sram ×2
// CoralNPU M4 | SRAM_1024x128_1 | Chisel
module SRAM_1024x128_1(
  input          clock,
                 reset,
  input  [9:0]   io_addr,
  input          io_enable,
                 io_write,
  input  [127:0] io_wdata,
  input  [15:0]  io_wmask,
  output [127:0] io_rdata,
  output         io_rvalid
);

  wire [127:0] _sramModules_1_rdata;
  wire [127:0] _sramModules_0_rdata;
  reg          selectedSramRead;
  reg          io_rvalid_REG;
  always @(posedge clock or posedge reset) begin
    if (reset)
      selectedSramRead <= 1'h0;
    else
      selectedSramRead <= io_addr[9];
  end // always @(posedge, posedge)
  always @(posedge clock)
    io_rvalid_REG <= io_enable;

 // ENABLE_INITIAL_REG_

  // sramModules_0  |  128 位读写，16 个独立字节使能
  Sram #(
    .GLOBAL_BASE_ADDR(81920),
    .NUM_ENTRIES(512)
  ) sramModules_0 (
    .clock  (clock),
    .enable (~(io_addr[9]) & io_enable),
    .write  (io_write),
    .addr   (io_addr[8:0]),
    .wdata  (io_wdata),
    .wmask  (io_wmask),
    .rdata  (_sramModules_0_rdata),
    .rvalid (/* unused */)
  );

  // sramModules_1  |  128 位读写，16 个独立字节使能
  Sram #(
    .GLOBAL_BASE_ADDR(90112),
    .NUM_ENTRIES(512)
  ) sramModules_1 (
    .clock  (clock),
    .enable (io_addr[9] & io_enable),
    .write  (io_write),
    .addr   (io_addr[8:0]),
    .wdata  (io_wdata),
    .wmask  (io_wmask),
    .rdata  (_sramModules_1_rdata),
    .rvalid (/* unused */)
  );
  assign io_rdata = selectedSramRead ? _sramModules_1_rdata : _sramModules_0_rdata;
  assign io_rvalid = io_rvalid_REG;
endmodule
