// Coral M4 · SRAM_512x128
// 每行 16 字节，低 9 位选择行。字节写使能直接下传，读写延迟均为一拍。
module SRAM_512x128 (
  input  wire            clock_i,  // 输入 时钟
  input  wire [8:0]      io_addr_i,  // 输入 地址
  input  wire            io_enable_i,  // 输入 使能
  input  wire            io_write_i,  // 输入 写
  input  wire [127:0]    io_wdata_i,  // 输入 wdata
  input  wire [15:0]     io_wmask_i,  // 输入 wmask
  output wire [127:0]    io_rdata_o,  // 输出 rdata
  output wire            io_rvalid_o  // 输出 rvalid
);

  // enable 包括读和写，两者都要给上游一个完成脉冲。
  reg completed;
  always @(posedge clock_i) begin
    completed <= io_enable_i;
  end

  assign io_rvalid_o = completed;

  Sram #(
    .GLOBAL_BASE_ADDR(0),
    .NUM_ENTRIES(512)
  ) sramModules_0 (
    .clock_i                      (clock_i),
    .enable_i                     (io_enable_i),
    .write_i                      (io_write_i),
    .addr_i                       (io_addr_i[8:0]),
    .wdata_i                      (io_wdata_i),
    .wmask_i                      (io_wmask_i),
    .rdata_o                      (io_rdata_o),
    .rvalid_o                     ()
  );
endmodule
