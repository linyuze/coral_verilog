// Coral M4 · SRAM_1024x128_1
// 每行 16 字节，低 9 位选择行。字节写使能直接下传，读写延迟均为一拍。
module SRAM_1024x128_1 (
  input  wire            clock,
  input  wire            reset,
  input  wire [9:0]      io_addr,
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

  // 返回数据属于上一拍选中的存储体。
  reg bank_q;
  wire [127:0] low_data, high_data;
  always @(posedge clock or posedge reset) begin
    if (reset) bank_q <= 0;
    else bank_q <= io_addr[9];
  end

  assign io_rdata = bank_q ? high_data : low_data;

  Sram #(
    .GLOBAL_BASE_ADDR(81920),
    .NUM_ENTRIES(512)
  ) sramModules_0 (
    .clock                      (clock),
    .enable                     (io_enable && !io_addr[9]),
    .write                      (io_write),
    .addr                       (io_addr[8:0]),
    .wdata                      (io_wdata),
    .wmask                      (io_wmask),
    .rdata                      (low_data),
    .rvalid                     ()
  );

  Sram #(
    .GLOBAL_BASE_ADDR(90112),
    .NUM_ENTRIES(512)
  ) sramModules_1 (
    .clock                      (clock),
    .enable                     (io_enable && io_addr[9]),
    .write                      (io_write),
    .addr                       (io_addr[8:0]),
    .wdata                      (io_wdata),
    .wmask                      (io_wmask),
    .rdata                      (high_data),
    .rvalid                     ()
  );
endmodule
