// 标量、浮点和 RVV 在内核中。沿 fetch 和 lsu 两条独立通路访问存储。
  // core
  RvvCoreMini core (
    .clock                        (_cg_clk_o),
    .reset                        (io_te ? ~io_aresetn : soft_reset_req),

    // 启动 PC 与状态读回
    .io_csr_in_value_0            (_csr_io_pcStart),
    .io_csr_out_value_0           (_core_io_csr_out_value_0),
    .io_csr_out_value_1           (_core_io_csr_out_value_1),
    .io_csr_out_value_2           (_core_io_csr_out_value_2),
    .io_csr_out_value_3           (_core_io_csr_out_value_3),
    .io_csr_out_value_4           (_core_io_csr_out_value_4),
    .io_csr_out_value_5           (_core_io_csr_out_value_5),
    .io_csr_out_value_6           (_core_io_csr_out_value_6),
    .io_csr_out_value_7           (_core_io_csr_out_value_7),
    .io_csr_out_value_8           (_core_io_csr_out_value_8),

    // 运行状态与中断
    .io_halted                    (_core_io_halted),
    .io_fault                     (_core_io_fault),
    .io_wfi                       (_core_io_wfi),
    .io_irq                       (irq_reg | _dm_io_haltreq_0),
    .io_timer_irq                 (timer_irq_reg),
    .io_software_irq              (software_irq_reg),

    // 调试控制与寄存器访问
    .io_dm_debug_req              (_dm_io_haltreq_0),
    .io_dm_resume_req             (_dm_io_resumereq_0),
    .io_dm_csr_valid              (_dm_io_csr_valid),
    .io_dm_csr_bits_addr          (_dm_io_csr_bits_addr),
    .io_dm_csr_bits_index         (_dm_io_csr_bits_index),
    .io_dm_csr_bits_rs1           (_dm_io_csr_bits_rs1),
    .io_dm_csr_bits_op            (_dm_io_csr_bits_op),
    .io_dm_csr_rs1                (_dm_io_csr_rs1),
    .io_dm_csr_rd_valid           (_core_io_dm_csr_rd_valid),
    .io_dm_csr_rd_bits            (_core_io_dm_csr_rd_bits),
    .io_dm_scalar_rd_ready        (_core_io_dm_scalar_rd_ready),
    .io_dm_scalar_rd_valid        (_dm_io_scalar_rd_valid),
    .io_dm_scalar_rd_bits_addr    (_dm_io_scalar_rd_bits_addr),
    .io_dm_scalar_rd_bits_data    (_dm_io_scalar_rd_bits_data),
    .io_dm_scalar_rs_idx          (_dm_io_scalar_rs_idx),
    .io_dm_scalar_rs_data         (_core_io_dm_scalar_rs_data),
    .io_dm_float_rd_valid         (_dm_io_float_rd_valid),
    .io_dm_float_rd_addr          (_dm_io_float_rd_addr),
    .io_dm_float_rd_data_mantissa (_dm_io_float_rd_data_mantissa),
    .io_dm_float_rd_data_exponent (_dm_io_float_rd_data_exponent),
    .io_dm_float_rd_data_sign     (_dm_io_float_rd_data_sign),
    .io_dm_float_rs_valid         (_dm_io_float_rs_valid),
    .io_dm_float_rs_addr          (_dm_io_float_rs_addr),
    .io_dm_float_rs_data_mantissa (_core_io_dm_float_rs_data_mantissa),
    .io_dm_float_rs_data_exponent (_core_io_dm_float_rs_data_exponent),
    .io_dm_float_rs_data_sign     (_core_io_dm_float_rs_data_sign),
    .io_dm_debug_mode             (_core_io_dm_debug_mode),

    // 取指请求 → fetchBridge
    .io_tlul_fetch_a_ready        (_fetchBridge_io_tl_h_a_ready),
    .io_tlul_fetch_a_valid        (_core_io_tlul_fetch_a_valid),
    .io_tlul_fetch_a_bits_source  (_core_io_tlul_fetch_a_bits_source),
    .io_tlul_fetch_a_bits_address (_core_io_tlul_fetch_a_bits_address),
    .io_tlul_fetch_d_valid        (_fetchBridge_io_tl_h_d_valid),
    .io_tlul_fetch_d_bits_source  (_fetchBridge_io_tl_h_d_bits_source),
    .io_tlul_fetch_d_bits_data    (_fetchBridge_io_tl_h_d_bits_data),
    .io_tlul_fetch_d_bits_error   (_fetchBridge_io_tl_h_d_bits_error),

    // 数据请求 → lsuBridge
    .io_tlul_lsu_a_ready          (_lsuBridge_io_tl_h_a_ready),
    .io_tlul_lsu_a_valid          (_core_io_tlul_lsu_a_valid),
    .io_tlul_lsu_a_bits_opcode    (_core_io_tlul_lsu_a_bits_opcode),
    .io_tlul_lsu_a_bits_size      (_core_io_tlul_lsu_a_bits_size),
    .io_tlul_lsu_a_bits_source    (_core_io_tlul_lsu_a_bits_source),
    .io_tlul_lsu_a_bits_address   (_core_io_tlul_lsu_a_bits_address),
    .io_tlul_lsu_a_bits_mask      (_core_io_tlul_lsu_a_bits_mask),
    .io_tlul_lsu_a_bits_data      (_core_io_tlul_lsu_a_bits_data),
    .io_tlul_lsu_d_valid          (_lsuBridge_io_tl_h_d_valid),
    .io_tlul_lsu_d_bits_source    (_lsuBridge_io_tl_h_d_bits_source),
    .io_tlul_lsu_d_bits_data      (_lsuBridge_io_tl_h_d_bits_data),
    .io_tlul_lsu_d_bits_error     (_lsuBridge_io_tl_h_d_bits_error)
  );
