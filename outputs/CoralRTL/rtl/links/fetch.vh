// 取指经桥进入 ITCM。本配置关闭外部取指，第二出口不接受请求。
  // fetchBridge
  CoreDomainTlulBridge fetchBridge (
    .clock                  (bus_clk),
    .reset                  (global_reset),
    .io_tl_h_a_ready        (_fetchBridge_io_tl_h_a_ready),
    .io_tl_h_a_valid        (_core_io_tlul_fetch_a_valid),
    .io_tl_h_a_bits_source  (_core_io_tlul_fetch_a_bits_source),
    .io_tl_h_a_bits_address (_core_io_tlul_fetch_a_bits_address),
    .io_tl_h_d_valid        (_fetchBridge_io_tl_h_d_valid),
    .io_tl_h_d_bits_source  (_fetchBridge_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_data    (_fetchBridge_io_tl_h_d_bits_data),
    .io_tl_h_d_bits_error   (_fetchBridge_io_tl_h_d_bits_error),
    .io_tl_d_a_ready        (_fetchRouter_io_tl_h_a_ready),
    .io_tl_d_a_valid        (_fetchBridge_io_tl_d_a_valid),
    .io_tl_d_a_bits_source  (_fetchBridge_io_tl_d_a_bits_source),
    .io_tl_d_a_bits_address (_fetchBridge_io_tl_d_a_bits_address),
    .io_tl_d_d_ready        (_fetchBridge_io_tl_d_d_ready),
    .io_tl_d_d_valid        (_fetchRouter_io_tl_h_d_valid),
    .io_tl_d_d_bits_opcode  (_fetchRouter_io_tl_h_d_bits_opcode),
    .io_tl_d_d_bits_param   (_fetchRouter_io_tl_h_d_bits_param),
    .io_tl_d_d_bits_size    (_fetchRouter_io_tl_h_d_bits_size),
    .io_tl_d_d_bits_source  (_fetchRouter_io_tl_h_d_bits_source),
    .io_tl_d_d_bits_sink    (_fetchRouter_io_tl_h_d_bits_sink),
    .io_tl_d_d_bits_data    (_fetchRouter_io_tl_h_d_bits_data),
    .io_tl_d_d_bits_error   (_fetchRouter_io_tl_h_d_bits_error),
    .io_coreClkEn           (bridge_clk_en),
    .io_coreReset           (bridge_reset)
  );

  // fetchRouter
  TlulRouter_11 fetchRouter (
    .clock                    (bus_clk),
    .reset                    (global_reset),
    .io_tl_h_a_ready          (_fetchRouter_io_tl_h_a_ready),
    .io_tl_h_a_valid          (_fetchBridge_io_tl_d_a_valid),
    .io_tl_h_a_bits_source    (_fetchBridge_io_tl_d_a_bits_source),
    .io_tl_h_a_bits_address   (_fetchBridge_io_tl_d_a_bits_address),
    .io_tl_h_d_ready          (_fetchBridge_io_tl_d_d_ready),
    .io_tl_h_d_valid          (_fetchRouter_io_tl_h_d_valid),
    .io_tl_h_d_bits_opcode    (_fetchRouter_io_tl_h_d_bits_opcode),
    .io_tl_h_d_bits_param     (_fetchRouter_io_tl_h_d_bits_param),
    .io_tl_h_d_bits_size      (_fetchRouter_io_tl_h_d_bits_size),
    .io_tl_h_d_bits_source    (_fetchRouter_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_sink      (_fetchRouter_io_tl_h_d_bits_sink),
    .io_tl_h_d_bits_data      (_fetchRouter_io_tl_h_d_bits_data),
    .io_tl_h_d_bits_error     (_fetchRouter_io_tl_h_d_bits_error),

    // 出口 0 → bankedItcm
    .io_tl_d_0_a_ready        (_bankedItcm_io_tl_h_2_a_ready),
    .io_tl_d_0_a_valid        (_fetchRouter_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_source  (_fetchRouter_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address (_fetchRouter_io_tl_d_0_a_bits_address),
    .io_tl_d_0_d_ready        (_fetchRouter_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid        (_bankedItcm_io_tl_h_2_d_valid),
    .io_tl_d_0_d_bits_opcode  (_bankedItcm_io_tl_h_2_d_bits_opcode),
    .io_tl_d_0_d_bits_param   (_bankedItcm_io_tl_h_2_d_bits_param),
    .io_tl_d_0_d_bits_size    (_bankedItcm_io_tl_h_2_d_bits_size),
    .io_tl_d_0_d_bits_source  (_bankedItcm_io_tl_h_2_d_bits_source),
    .io_tl_d_0_d_bits_sink    (_bankedItcm_io_tl_h_2_d_bits_sink),
    .io_tl_d_0_d_bits_data    (_bankedItcm_io_tl_h_2_d_bits_data),
    .io_tl_d_0_d_bits_error   (_bankedItcm_io_tl_h_2_d_bits_error)
  );
