// 输入复位低有效。同步器供总线域使用，门控时钟只驱动计算域。
  // rst_sync
  RstSync rst_sync (
    .clk_i  (io_aclk),
    .rstn_i (io_aresetn),
    .clk_en (1'h1),
    .te     (io_te),
    .clk_o  (bus_clk),
    .rstn_o (sync_reset_n)
  );

  // cg
  ClockGate cg (
    .clk_i  (bus_clk),
    .enable (run_core),
    .te     (io_te),
    .clk_o  (_cg_clk_o)
  );
