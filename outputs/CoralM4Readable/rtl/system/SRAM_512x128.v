// Coral M4 · SRAM_512x128
// 每行 16 字节，低 9 位选择行。字节写使能直接下传，读写延迟均为一拍。
module SRAM_512x128 (
  input  wire            clock,
  input  wire [8:0]      io_addr,
  input  wire            io_enable,
  input  wire            io_write,
  input  wire [127:0]    io_wdata,
  input  wire [15:0]     io_wmask,
  output wire [127:0]    io_rdata,
  output wire            io_rvalid
);

  // enable 包括读和写，两者都要给上游一个完成脉冲。
  reg completed;
  always @(posedge clock) begin
    completed <= io_enable;
  end

  assign io_rvalid = completed;

  Sram #(
    .GLOBAL_BASE_ADDR(0),
    .NUM_ENTRIES(512)
  ) sramModules_0 (
    .clock                      (clock),
    .enable                     (io_enable),
    .write                      (io_write),
    .addr                       (io_addr[8:0]),
    .wdata                      (io_wdata),
    .wmask                      (io_wmask),
    .rdata                      (io_rdata),
    .rvalid                     ()
  );
endmodule
