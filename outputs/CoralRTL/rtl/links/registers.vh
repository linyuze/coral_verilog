  // 复位释放后的第一个总线时钟沿，分别开放 AXI 与调试接口。
  always @(posedge bus_clk or posedge global_reset)
    if (global_reset) axi_open <= 1'b0;
    else              axi_open <= 1'b1;

  always @(posedge bus_clk or posedge global_reset)
    if (global_reset) dm_open <= 1'b0;
    else              dm_open <= 1'b1;

  always @(posedge bus_clk or posedge global_reset)
    if (global_reset) irq_reg <= 1'b0;
    else              irq_reg <= io_irq;

  always @(posedge bus_clk or posedge global_reset)
    if (global_reset) timer_irq_reg <= 1'b0;
    else              timer_irq_reg <= io_timer_irq;

  always @(posedge bus_clk or posedge global_reset)
    if (global_reset) software_irq_reg <= 1'b0;
    else              software_irq_reg <= io_software_irq;

  always @(posedge bus_clk or posedge global_reset)
    if (global_reset) was_debugging <= 1'b0;
    else              was_debugging <= _core_io_dm_debug_mode;

