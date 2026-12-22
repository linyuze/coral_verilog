// Coral M4 · SRAM_1024x128_1
// 每行 16 字节，低 9 位选择行。字节写使能直接下传，读写延迟均为一拍。
module SRAM_1024x128_1 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位
  input  wire [9:0]      io_addr_i,  // 输入 地址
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

  // 返回数据属于上一拍选中的存储体。
  reg bank_q;
  wire [127:0] low_data, high_data;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) bank_q <= 0;
    else bank_q <= io_addr_i[9];
  end

  assign io_rdata_o = bank_q ? high_data : low_data;

  Sram #(
    .GLOBAL_BASE_ADDR(81920),
    .NUM_ENTRIES(512)
  ) sramModules_0 (
    .clock_i                      (clock_i),
    .enable_i                     (io_enable_i && !io_addr_i[9]),
    .write_i                      (io_write_i),
    .addr_i                       (io_addr_i[8:0]),
    .wdata_i                      (io_wdata_i),
    .wmask_i                      (io_wmask_i),
    .rdata_o                      (low_data),
    .rvalid_o                     ()
  );

  Sram #(
    .GLOBAL_BASE_ADDR(90112),
    .NUM_ENTRIES(512)
  ) sramModules_1 (
    .clock_i                      (clock_i),
    .enable_i                     (io_enable_i && io_addr_i[9]),
    .write_i                      (io_write_i),
    .addr_i                       (io_addr_i[8:0]),
    .wdata_i                      (io_wdata_i),
    .wmask_i                      (io_wmask_i),
    .rdata_o                      (high_data),
    .rvalid_o                     ()
  );
endmodule
