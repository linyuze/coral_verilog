// Coral M4 · SCore
// 原始实现  hdl/chisel/src/coralnpu/scalar/SCore.scala
// 标量核 · 四路顺序发射，执行单元并行，退休缓冲区按程序顺序提交。
// 局部控制和写回逻辑集中在前半部，后半部保留原端口映射以便逐线对照。
module SCore (
  input  wire            clock,
  input  wire            reset,
  input  wire [31:0]     io_csr_in_value_0,
  output wire [31:0]     io_csr_out_value_0,
  output wire [31:0]     io_csr_out_value_1,
  output wire [31:0]     io_csr_out_value_2,
  output wire [31:0]     io_csr_out_value_3,
  output wire [31:0]     io_csr_out_value_4,
  output wire [31:0]     io_csr_out_value_5,
  output wire [31:0]     io_csr_out_value_6,
  output wire [31:0]     io_csr_out_value_7,
  output wire [31:0]     io_csr_out_value_8,
  output wire            io_halted,
  output wire            io_fault,
  output wire            io_wfi,
  input  wire            io_irq,
  input  wire            io_dm_debug_req,
  input  wire            io_dm_resume_req,

  // dm_csr
  input  wire            io_dm_csr_valid,
  input  wire [4:0]      io_dm_csr_bits_addr,
  input  wire [11:0]     io_dm_csr_bits_index,
  input  wire [4:0]      io_dm_csr_bits_rs1,
  input  wire [1:0]      io_dm_csr_bits_op,
  input  wire [31:0]     io_dm_csr_rs1,
  output wire            io_dm_csr_rd_valid,
  output wire [31:0]     io_dm_csr_rd_bits,

  // dm_scalar_rd
  output wire            io_dm_scalar_rd_ready,
  input  wire            io_dm_scalar_rd_valid,
  input  wire [4:0]      io_dm_scalar_rd_bits_addr,
  input  wire [31:0]     io_dm_scalar_rd_bits_data,
  input  wire [4:0]      io_dm_scalar_rs_idx,
  output wire [31:0]     io_dm_scalar_rs_data,

  // dm_float_rd
  input  wire            io_dm_float_rd_valid,
  input  wire [4:0]      io_dm_float_rd_addr,
  input  wire [22:0]     io_dm_float_rd_data_mantissa,
  input  wire [7:0]      io_dm_float_rd_data_exponent,
  input  wire            io_dm_float_rd_data_sign,

  // dm_float_rs
  input  wire            io_dm_float_rs_valid,
  input  wire [4:0]      io_dm_float_rs_addr,
  output wire [22:0]     io_dm_float_rs_data_mantissa,
  output wire [7:0]      io_dm_float_rs_data_exponent,
  output wire            io_dm_float_rs_data_sign,
  output wire            io_dm_debug_mode,
  input  wire            io_timer_irq,
  input  wire            io_software_irq,

  // tlul_fetch_a
  input  wire            io_tlul_fetch_a_ready,
  output wire            io_tlul_fetch_a_valid,
  output wire [5:0]      io_tlul_fetch_a_bits_source,
  output wire [31:0]     io_tlul_fetch_a_bits_address,

  // tlul_fetch_d
  input  wire            io_tlul_fetch_d_valid,
  input  wire [5:0]      io_tlul_fetch_d_bits_source,
  input  wire [127:0]    io_tlul_fetch_d_bits_data,
  input  wire            io_tlul_fetch_d_bits_error,

  // tlul_lsu_a
  input  wire            io_tlul_lsu_a_ready,
  output wire            io_tlul_lsu_a_valid,
  output wire [2:0]      io_tlul_lsu_a_bits_opcode,
  output wire [3:0]      io_tlul_lsu_a_bits_size,
  output wire [5:0]      io_tlul_lsu_a_bits_source,
  output wire [31:0]     io_tlul_lsu_a_bits_address,
  output wire [15:0]     io_tlul_lsu_a_bits_mask,
  output wire [127:0]    io_tlul_lsu_a_bits_data,

  // tlul_lsu_d
  input  wire            io_tlul_lsu_d_valid,
  input  wire [5:0]      io_tlul_lsu_d_bits_source,
  input  wire [127:0]    io_tlul_lsu_d_bits_data,
  input  wire            io_tlul_lsu_d_bits_error,

  // rvvcore_inst_0
  input  wire            io_rvvcore_inst_0_ready,
  output wire            io_rvvcore_inst_0_valid,
  output wire [31:0]     io_rvvcore_inst_0_bits_pc,
  output wire [1:0]      io_rvvcore_inst_0_bits_opcode,
  output wire [24:0]     io_rvvcore_inst_0_bits_bits,
  output wire [3:0]      io_rvvcore_inst_0_bits_rob_tag,

  // rvvcore_inst_1
  input  wire            io_rvvcore_inst_1_ready,
  output wire            io_rvvcore_inst_1_valid,
  output wire [31:0]     io_rvvcore_inst_1_bits_pc,
  output wire [1:0]      io_rvvcore_inst_1_bits_opcode,
  output wire [24:0]     io_rvvcore_inst_1_bits_bits,
  output wire [3:0]      io_rvvcore_inst_1_bits_rob_tag,

  // rvvcore_inst_2
  input  wire            io_rvvcore_inst_2_ready,
  output wire            io_rvvcore_inst_2_valid,
  output wire [31:0]     io_rvvcore_inst_2_bits_pc,
  output wire [1:0]      io_rvvcore_inst_2_bits_opcode,
  output wire [24:0]     io_rvvcore_inst_2_bits_bits,
  output wire [3:0]      io_rvvcore_inst_2_bits_rob_tag,

  // rvvcore_inst_3
  input  wire            io_rvvcore_inst_3_ready,
  output wire            io_rvvcore_inst_3_valid,
  output wire [31:0]     io_rvvcore_inst_3_bits_pc,
  output wire [1:0]      io_rvvcore_inst_3_bits_opcode,
  output wire [24:0]     io_rvvcore_inst_3_bits_bits,
  output wire [3:0]      io_rvvcore_inst_3_bits_rob_tag,
  output wire            io_rvvcore_rs_0_valid,
  output wire [31:0]     io_rvvcore_rs_0_data,
  output wire            io_rvvcore_rs_1_valid,
  output wire [31:0]     io_rvvcore_rs_1_data,
  output wire            io_rvvcore_rs_2_valid,
  output wire [31:0]     io_rvvcore_rs_2_data,
  output wire            io_rvvcore_rs_3_valid,
  output wire [31:0]     io_rvvcore_rs_3_data,
  output wire            io_rvvcore_rs_4_valid,
  output wire [31:0]     io_rvvcore_rs_4_data,
  output wire            io_rvvcore_rs_5_valid,
  output wire [31:0]     io_rvvcore_rs_5_data,
  output wire            io_rvvcore_rs_6_valid,
  output wire [31:0]     io_rvvcore_rs_6_data,
  output wire            io_rvvcore_rs_7_valid,
  output wire [31:0]     io_rvvcore_rs_7_data,

  // rvvcore_rd_0
  input  wire            io_rvvcore_rd_0_valid,
  input  wire [4:0]      io_rvvcore_rd_0_bits_addr,
  input  wire [31:0]     io_rvvcore_rd_0_bits_data,

  // rvvcore_rd_1
  input  wire            io_rvvcore_rd_1_valid,
  input  wire [4:0]      io_rvvcore_rd_1_bits_addr,
  input  wire [31:0]     io_rvvcore_rd_1_bits_data,

  // rvvcore_rd_2
  input  wire            io_rvvcore_rd_2_valid,
  input  wire [4:0]      io_rvvcore_rd_2_bits_addr,
  input  wire [31:0]     io_rvvcore_rd_2_bits_data,

  // rvvcore_rd_3
  input  wire            io_rvvcore_rd_3_valid,
  input  wire [4:0]      io_rvvcore_rd_3_bits_addr,
  input  wire [31:0]     io_rvvcore_rd_3_bits_data,
  output wire [31:0]     io_rvvcore_frs_0,
  output wire [31:0]     io_rvvcore_frs_1,
  output wire [31:0]     io_rvvcore_frs_2,
  output wire [31:0]     io_rvvcore_frs_3,

  // rvvcore_rvv2lsu_0
  output wire            io_rvvcore_rvv2lsu_0_ready,
  input  wire            io_rvvcore_rvv2lsu_0_valid,
  input  wire            io_rvvcore_rvv2lsu_0_bits_idx_valid,
  input  wire [127:0]    io_rvvcore_rvv2lsu_0_bits_idx_bits_data,
  input  wire            io_rvvcore_rvv2lsu_0_bits_vregfile_valid,
  input  wire [127:0]    io_rvvcore_rvv2lsu_0_bits_vregfile_bits_data,
  input  wire            io_rvvcore_rvv2lsu_0_bits_mask_valid,
  input  wire [15:0]     io_rvvcore_rvv2lsu_0_bits_mask_bits,

  // rvvcore_lsu2rvv_0
  input  wire            io_rvvcore_lsu2rvv_0_ready,
  output wire            io_rvvcore_lsu2rvv_0_valid,
  output wire [4:0]      io_rvvcore_lsu2rvv_0_bits_addr,
  output wire [127:0]    io_rvvcore_lsu2rvv_0_bits_data,
  output wire            io_rvvcore_lsu2rvv_0_bits_last,
  output wire [4:0]      io_rvvcore_lsu2rvv_0_bits_ff_tail_index,

  // rvvcore_vme2lsu
  output wire            io_rvvcore_vme2lsu_ready,
  input  wire            io_rvvcore_vme2lsu_valid,
  input  wire [127:0]    io_rvvcore_vme2lsu_bits_data,

  // rvvcore_lsu2vme
  input  wire            io_rvvcore_lsu2vme_ready,
  output wire            io_rvvcore_lsu2vme_valid,
  output wire [127:0]    io_rvvcore_lsu2vme_bits_data,

  // rvvcore_configState
  input  wire            io_rvvcore_configState_valid,
  input  wire [7:0]      io_rvvcore_configState_bits_vl,
  input  wire [6:0]      io_rvvcore_configState_bits_vstart,
  input  wire            io_rvvcore_configState_bits_ma,
  input  wire            io_rvvcore_configState_bits_ta,
  input  wire [2:0]      io_rvvcore_configState_bits_sew,
  input  wire [2:0]      io_rvvcore_configState_bits_lmul,
  input  wire [2:0]      io_rvvcore_configState_bits_lmul_orig,
  input  wire            io_rvvcore_configState_bits_vill,
  input  wire            io_rvvcore_configState_bits_altfmt,
  input  wire [31:0]     io_rvvcore_configState_bits_mtype,
  input  wire [1:0]      io_rvvcore_configState_bits_mtwiden,

  // rvvcore_async_rd
  output wire            io_rvvcore_async_rd_ready,
  input  wire            io_rvvcore_async_rd_valid,
  input  wire [4:0]      io_rvvcore_async_rd_bits_addr,
  input  wire [31:0]     io_rvvcore_async_rd_bits_data,

  // rvvcore_async_frd
  output wire            io_rvvcore_async_frd_ready,
  input  wire            io_rvvcore_async_frd_valid,
  input  wire [4:0]      io_rvvcore_async_frd_bits_addr,
  input  wire [31:0]     io_rvvcore_async_frd_bits_data,

  // rvvcore_trap
  input  wire            io_rvvcore_trap_valid,
  input  wire [31:0]     io_rvvcore_trap_bits_pc,
  input  wire [1:0]      io_rvvcore_trap_bits_opcode,
  input  wire [24:0]     io_rvvcore_trap_bits_bits,
  input  wire [3:0]      io_rvvcore_trap_bits_rob_tag,
  input  wire [6:0]      io_rvvcore_csr_vstart,
  input  wire [1:0]      io_rvvcore_csr_vxrm,
  input  wire            io_rvvcore_csr_vxsat,
  output wire [2:0]      io_rvvcore_csr_frm,
  output wire            io_rvvcore_csr_vstart_write_valid,
  output wire [6:0]      io_rvvcore_csr_vstart_write_bits,
  output wire            io_rvvcore_csr_vxrm_write_valid,
  output wire [1:0]      io_rvvcore_csr_vxrm_write_bits,
  output wire            io_rvvcore_csr_vxsat_write_valid,
  output wire            io_rvvcore_csr_vxsat_write_bits,
  input  wire            io_rvvcore_csr_fflags_valid,
  input  wire [4:0]      io_rvvcore_csr_fflags_bits,
  input  wire            io_rvvcore_rvv_idle,
  input  wire [3:0]      io_rvvcore_queue_capacity,
  output wire            io_rvvcore_flush,
  output wire            io_rvvcore_clear_vstart,
  output wire            io_rvvcore_vl_update_valid,
  output wire [7:0]      io_rvvcore_vl_update_bits,

  // rvvcore_rd_rob2rt_o_0
  input  wire            io_rvvcore_rd_rob2rt_o_0_valid,

  // rvvcore_rd_rob2rt_o_0_w
  input  wire            io_rvvcore_rd_rob2rt_o_0_w_valid,
  input  wire [4:0]      io_rvvcore_rd_rob2rt_o_0_w_index,

  // rvvcore_rd_rob2rt_o_0_w
  input  wire [127:0]    io_rvvcore_rd_rob2rt_o_0_w_data,
  input  wire            io_rvvcore_rd_rob2rt_o_0_last_uop_valid,
  input  wire [3:0]      io_rvvcore_rd_rob2rt_o_0_rob_tag,

  // rvvcore_rd_rob2rt_o_1
  input  wire            io_rvvcore_rd_rob2rt_o_1_valid,

  // rvvcore_rd_rob2rt_o_1_w
  input  wire            io_rvvcore_rd_rob2rt_o_1_w_valid,
  input  wire [4:0]      io_rvvcore_rd_rob2rt_o_1_w_index,

  // rvvcore_rd_rob2rt_o_1_w
  input  wire [127:0]    io_rvvcore_rd_rob2rt_o_1_w_data,
  input  wire            io_rvvcore_rd_rob2rt_o_1_last_uop_valid,
  input  wire [3:0]      io_rvvcore_rd_rob2rt_o_1_rob_tag,

  // rvvcore_rd_rob2rt_o_2
  input  wire            io_rvvcore_rd_rob2rt_o_2_valid,

  // rvvcore_rd_rob2rt_o_2_w
  input  wire            io_rvvcore_rd_rob2rt_o_2_w_valid,
  input  wire [4:0]      io_rvvcore_rd_rob2rt_o_2_w_index,

  // rvvcore_rd_rob2rt_o_2_w
  input  wire [127:0]    io_rvvcore_rd_rob2rt_o_2_w_data,
  input  wire            io_rvvcore_rd_rob2rt_o_2_last_uop_valid,
  input  wire [3:0]      io_rvvcore_rd_rob2rt_o_2_rob_tag,

  // rvvcore_rd_rob2rt_o_3
  input  wire            io_rvvcore_rd_rob2rt_o_3_valid,

  // rvvcore_rd_rob2rt_o_3_w
  input  wire            io_rvvcore_rd_rob2rt_o_3_w_valid,
  input  wire [4:0]      io_rvvcore_rd_rob2rt_o_3_w_index,

  // rvvcore_rd_rob2rt_o_3_w
  input  wire [127:0]    io_rvvcore_rd_rob2rt_o_3_w_data,
  input  wire            io_rvvcore_rd_rob2rt_o_3_last_uop_valid,
  input  wire [3:0]      io_rvvcore_rd_rob2rt_o_3_rob_tag,

  // rvvcore_rd_rob2rt_o_4
  input  wire            io_rvvcore_rd_rob2rt_o_4_valid,

  // rvvcore_rd_rob2rt_o_4_w
  input  wire            io_rvvcore_rd_rob2rt_o_4_w_valid,
  input  wire [4:0]      io_rvvcore_rd_rob2rt_o_4_w_index,

  // rvvcore_rd_rob2rt_o_4_w
  input  wire [127:0]    io_rvvcore_rd_rob2rt_o_4_w_data,
  input  wire            io_rvvcore_rd_rob2rt_o_4_last_uop_valid,
  input  wire [3:0]      io_rvvcore_rd_rob2rt_o_4_rob_tag,

  // rvvcore_rd_rob2rt_o_5
  input  wire            io_rvvcore_rd_rob2rt_o_5_valid,

  // rvvcore_rd_rob2rt_o_5_w
  input  wire            io_rvvcore_rd_rob2rt_o_5_w_valid,
  input  wire [4:0]      io_rvvcore_rd_rob2rt_o_5_w_index,

  // rvvcore_rd_rob2rt_o_5_w
  input  wire [127:0]    io_rvvcore_rd_rob2rt_o_5_w_data,
  input  wire            io_rvvcore_rd_rob2rt_o_5_last_uop_valid,
  input  wire [3:0]      io_rvvcore_rd_rob2rt_o_5_rob_tag,

  // rvvcore_vmeRt
  input  wire            io_rvvcore_vmeRt_valid,
  input  wire [3:0]      io_rvvcore_vmeRt_bits_rob_tag,
  input  wire            io_rvvcore_vmeRt_bits_is_store,
  input  wire [3:0]      io_rvvcore_vmeRt_bits_mask,
  input  wire [3:0]      io_rvvcore_vmeRt_bits_idx,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_0,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_1,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_2,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_3,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_4,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_5,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_6,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_7,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_8,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_9,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_10,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_11,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_12,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_13,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_14,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_0_15,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_0,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_1,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_2,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_3,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_4,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_5,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_6,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_7,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_8,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_9,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_10,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_11,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_12,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_13,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_14,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_1_15,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_0,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_1,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_2,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_3,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_4,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_5,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_6,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_7,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_8,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_9,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_10,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_11,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_12,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_13,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_14,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_2_15,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_0,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_1,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_2,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_3,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_4,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_5,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_6,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_7,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_8,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_9,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_10,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_11,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_12,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_13,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_14,
  input  wire [127:0]    io_rvvcore_vmeRt_bits_data_3_15,

  // rvvcore_vmeMtypeWb_0
  input  wire            io_rvvcore_vmeMtypeWb_0_valid,
  input  wire [3:0]      io_rvvcore_vmeMtypeWb_0_bits_rob_tag,
  input  wire [31:0]     io_rvvcore_vmeMtypeWb_0_bits_data,

  // rvvcore_vmeMtypeWb_1
  input  wire            io_rvvcore_vmeMtypeWb_1_valid,
  input  wire [3:0]      io_rvvcore_vmeMtypeWb_1_bits_rob_tag,
  input  wire [31:0]     io_rvvcore_vmeMtypeWb_1_bits_data,

  // rvvcore_vmeMtypeWb_2
  input  wire            io_rvvcore_vmeMtypeWb_2_valid,
  input  wire [3:0]      io_rvvcore_vmeMtypeWb_2_bits_rob_tag,
  input  wire [31:0]     io_rvvcore_vmeMtypeWb_2_bits_data,

  // rvvcore_vmeMtypeWb_3
  input  wire            io_rvvcore_vmeMtypeWb_3_valid,
  input  wire [3:0]      io_rvvcore_vmeMtypeWb_3_bits_rob_tag,
  input  wire [31:0]     io_rvvcore_vmeMtypeWb_3_bits_data
);

  // ① 阅读顺序。先看这里的跨单元控制，再按下方实例编号进入各流水级。
  //   fetch → dispatch ┬→ regfile → alu / bru / mlu / dvu ┐
  //                    ├→ fRegfile → floatCore           ├→ 写回 → retirement_buffer
  //                    └→ lsu / 外部 RVV 核               ┘             │
  //   fetch ← 分支纠错 ← bru ← csr ← fault_manager 与退休异常 ──────────┘
  // 固定端口全部保留。长接口表放在控制逻辑之后，可按实例名定位。

  // 单元间连线。名字前缀标识驱动端。退休观测专线另列在文件末尾。

  // arb
  wire            arb_in_1_ready;
  wire            arb_in_3_ready;
  wire            arb_out_valid;
  wire [4:0]      arb_out_bits_addr;
  wire [31:0]     arb_out_bits_data;

  // fRegfile
  wire [22:0]     fRegfile_read_ports_0_data_mantissa;
  wire [7:0]      fRegfile_read_ports_0_data_exponent;
  wire            fRegfile_read_ports_0_data_sign;
  wire [22:0]     fRegfile_read_ports_1_data_mantissa;
  wire [7:0]      fRegfile_read_ports_1_data_exponent;
  wire            fRegfile_read_ports_1_data_sign;
  wire [22:0]     fRegfile_read_ports_2_data_mantissa;
  wire [7:0]      fRegfile_read_ports_2_data_exponent;
  wire            fRegfile_read_ports_2_data_sign;
  wire [22:0]     fRegfile_read_ports_3_data_mantissa;
  wire [7:0]      fRegfile_read_ports_3_data_exponent;
  wire            fRegfile_read_ports_3_data_sign;
  wire [31:0]     fRegfile_scoreboard;
  wire [31:0]     fRegfile_busPort_data_0;

  // floatCore
  wire            floatCore_inst_ready;
  wire            floatCore_read_ports_0_valid;
  wire [4:0]      floatCore_read_ports_0_addr;
  wire            floatCore_read_ports_1_valid;
  wire [4:0]      floatCore_read_ports_1_addr;
  wire            floatCore_read_ports_2_valid;
  wire [4:0]      floatCore_read_ports_2_addr;
  wire            floatCore_write_ports_0_valid;
  wire [4:0]      floatCore_write_ports_0_addr;
  wire [22:0]     floatCore_write_ports_0_data_mantissa;
  wire [7:0]      floatCore_write_ports_0_data_exponent;
  wire            floatCore_write_ports_0_data_sign;
  wire            floatCore_write_ports_1_valid;
  wire [4:0]      floatCore_write_ports_1_addr;
  wire [22:0]     floatCore_write_ports_1_data_mantissa;
  wire [7:0]      floatCore_write_ports_1_data_exponent;
  wire            floatCore_write_ports_1_data_sign;
  wire            floatCore_scalar_rd_valid;
  wire [4:0]      floatCore_scalar_rd_bits_addr;
  wire [31:0]     floatCore_scalar_rd_bits_data;
  wire            floatCore_csr_in_fflags_valid;
  wire [4:0]      floatCore_csr_in_fflags_bits;

  // csrReqArbiter
  wire            csrReqArbiter_out_valid;
  wire [4:0]      csrReqArbiter_out_bits_addr;
  wire [11:0]     csrReqArbiter_out_bits_index;
  wire [4:0]      csrReqArbiter_out_bits_rs1;
  wire [1:0]      csrReqArbiter_out_bits_op;

  // dvu
  wire            dvu_req_ready;
  wire            dvu_rd_valid;
  wire [4:0]      dvu_rd_bits_addr;
  wire [31:0]     dvu_rd_bits_data;

  // mlu
  wire            mlu_req_1_ready;
  wire            mlu_req_2_ready;
  wire            mlu_req_3_ready;
  wire            mlu_rd_valid;
  wire [4:0]      mlu_rd_bits_addr;
  wire [31:0]     mlu_rd_bits_data;

  // bru_3
  wire            bru_3_rd_valid;
  wire [4:0]      bru_3_rd_bits_addr;
  wire [31:0]     bru_3_rd_bits_data;
  wire            bru_3_taken_valid;
  wire [31:0]     bru_3_taken_bits;

  // bru_2
  wire            bru_2_rd_valid;
  wire [4:0]      bru_2_rd_bits_addr;
  wire [31:0]     bru_2_rd_bits_data;
  wire            bru_2_taken_valid;
  wire [31:0]     bru_2_taken_bits;

  // bru_1
  wire            bru_1_rd_valid;
  wire [4:0]      bru_1_rd_bits_addr;
  wire [31:0]     bru_1_rd_bits_data;
  wire            bru_1_taken_valid;
  wire [31:0]     bru_1_taken_bits;

  // bru_0
  wire            bru_0_csr_in_mode_valid;
  wire            bru_0_csr_in_mcause_valid;
  wire [31:0]     bru_0_csr_in_mcause_bits;
  wire            bru_0_csr_in_mepc_valid;
  wire [31:0]     bru_0_csr_in_mepc_bits;
  wire            bru_0_csr_in_mtval_valid;
  wire [31:0]     bru_0_csr_in_mtval_bits;
  wire            bru_0_csr_in_halt;
  wire            bru_0_csr_in_fault;
  wire            bru_0_csr_in_wfi;
  wire            bru_0_rd_valid;
  wire [4:0]      bru_0_rd_bits_addr;
  wire [31:0]     bru_0_rd_bits_data;
  wire            bru_0_taken_valid;
  wire [31:0]     bru_0_taken_bits;
  wire            bru_0_actually_taken;
  wire [31:0]     bru_0_real_target;
  wire            bru_0_interlock;
  wire            bru_0_bxx_fault_valid;
  wire [31:0]     bru_0_bxx_fault_bits_mepc;
  wire [31:0]     bru_0_bxx_fault_bits_mtval;

  // alu_3
  wire            alu_3_rd_valid;
  wire [4:0]      alu_3_rd_bits_addr;
  wire [31:0]     alu_3_rd_bits_data;

  // alu_2
  wire            alu_2_rd_valid;
  wire [4:0]      alu_2_rd_bits_addr;
  wire [31:0]     alu_2_rd_bits_data;

  // alu_1
  wire            alu_1_rd_valid;
  wire [4:0]      alu_1_rd_bits_addr;
  wire [31:0]     alu_1_rd_bits_data;

  // alu_0
  wire            alu_0_rd_valid;
  wire [4:0]      alu_0_rd_bits_addr;
  wire [31:0]     alu_0_rd_bits_data;

  // retirement_buffer
  wire [3:0]      retirement_buffer_enqPtr;
  wire [4:0]      retirement_buffer_nSpace;
  wire [3:0]      retirement_buffer_nRetired;
  wire            retirement_buffer_empty;
  wire            retirement_buffer_trapPending;
  wire            retirement_buffer_trapRetired;

  // fault_manager
  wire            fault_manager_out_valid;
  wire [31:0]     fault_manager_out_bits_mepc;
  wire [31:0]     fault_manager_out_bits_mtval;
  wire [31:0]     fault_manager_out_bits_mcause;
  wire            fault_manager_out_bits_decode;
  wire            fault_manager_out_bits_is_rvv;
  wire [3:0]      fault_manager_out_bits_rob_tag;
  wire            fault_manager_out_bits_vstart_valid;
  wire [6:0]      fault_manager_out_bits_vstart_bits;

  // lsu
  wire            lsu_req_0_ready;
  wire            lsu_req_1_ready;
  wire            lsu_req_2_ready;
  wire            lsu_req_3_ready;
  wire            lsu_rd_valid;
  wire [4:0]      lsu_rd_bits_addr;
  wire [31:0]     lsu_rd_bits_data;
  wire            lsu_rd_flt_valid;
  wire [4:0]      lsu_rd_flt_bits_addr;
  wire [31:0]     lsu_rd_flt_bits_data;
  wire            lsu_tlul_a_valid;
  wire [2:0]      lsu_tlul_a_bits_opcode;
  wire [31:0]     lsu_tlul_a_bits_address;
  wire [127:0]    lsu_tlul_a_bits_data;
  wire            lsu_flush_valid;
  wire [31:0]     lsu_flush_pcNext;
  wire            lsu_fault_valid;
  wire            lsu_fault_bits_write;
  wire [31:0]     lsu_fault_bits_addr;
  wire [31:0]     lsu_fault_bits_epc;
  wire            lsu_fault_bits_vstart_valid;
  wire [6:0]      lsu_fault_bits_vstart_bits;
  wire            lsu_ffLoadActive;
  wire [2:0]      lsu_queueCapacity;
  wire            lsu_active;
  wire            lsu_storeComplete_valid;
  wire [31:0]     lsu_storeComplete_bits;

  // dispatch
  wire            dispatch_csrFault_0;
  wire            dispatch_jalFault_0;
  wire            dispatch_jalFault_1;
  wire            dispatch_jalFault_2;
  wire            dispatch_jalFault_3;
  wire            dispatch_jalrFault_0;
  wire            dispatch_jalrFault_1;
  wire            dispatch_jalrFault_2;
  wire            dispatch_jalrFault_3;
  wire            dispatch_undefFault_0;
  wire            dispatch_rvvFault_0;
  wire [31:0]     dispatch_bruTarget_0;
  wire [31:0]     dispatch_bruTarget_1;
  wire [31:0]     dispatch_bruTarget_2;
  wire [31:0]     dispatch_bruTarget_3;
  wire            dispatch_inst_0_ready;
  wire            dispatch_inst_1_ready;
  wire            dispatch_inst_2_ready;
  wire            dispatch_inst_3_ready;
  wire            dispatch_rs1Read_0_valid;
  wire [4:0]      dispatch_rs1Read_0_addr;
  wire            dispatch_rs1Read_1_valid;
  wire [4:0]      dispatch_rs1Read_1_addr;
  wire            dispatch_rs1Read_2_valid;
  wire [4:0]      dispatch_rs1Read_2_addr;
  wire            dispatch_rs1Read_3_valid;
  wire [4:0]      dispatch_rs1Read_3_addr;
  wire            dispatch_rs1Set_0_valid;
  wire [31:0]     dispatch_rs1Set_0_value;
  wire            dispatch_rs1Set_1_valid;
  wire [31:0]     dispatch_rs1Set_1_value;
  wire            dispatch_rs1Set_2_valid;
  wire [31:0]     dispatch_rs1Set_2_value;
  wire            dispatch_rs1Set_3_valid;
  wire [31:0]     dispatch_rs1Set_3_value;
  wire            dispatch_rs2Read_0_valid;
  wire [4:0]      dispatch_rs2Read_0_addr;
  wire            dispatch_rs2Read_1_valid;
  wire [4:0]      dispatch_rs2Read_1_addr;
  wire            dispatch_rs2Read_2_valid;
  wire [4:0]      dispatch_rs2Read_2_addr;
  wire            dispatch_rs2Read_3_valid;
  wire [4:0]      dispatch_rs2Read_3_addr;
  wire            dispatch_rs2Set_0_valid;
  wire [31:0]     dispatch_rs2Set_0_value;
  wire            dispatch_rs2Set_1_valid;
  wire [31:0]     dispatch_rs2Set_1_value;
  wire            dispatch_rs2Set_2_valid;
  wire [31:0]     dispatch_rs2Set_2_value;
  wire            dispatch_rs2Set_3_valid;
  wire [31:0]     dispatch_rs2Set_3_value;
  wire            dispatch_rdMark_0_valid;
  wire [4:0]      dispatch_rdMark_0_addr;
  wire            dispatch_rdMark_1_valid;
  wire [4:0]      dispatch_rdMark_1_addr;
  wire            dispatch_rdMark_2_valid;
  wire [4:0]      dispatch_rdMark_2_addr;
  wire            dispatch_rdMark_3_valid;
  wire [4:0]      dispatch_rdMark_3_addr;
  wire [31:0]     dispatch_busRead_0_immed;
  wire [31:0]     dispatch_busRead_1_immed;
  wire [31:0]     dispatch_busRead_2_immed;
  wire [31:0]     dispatch_busRead_3_immed;
  wire            dispatch_rdMark_flt_valid;
  wire [4:0]      dispatch_rdMark_flt_addr;
  wire            dispatch_rvvRdMark_0_valid;
  wire [4:0]      dispatch_rvvRdMark_0_addr;
  wire            dispatch_rvvRdMark_1_valid;
  wire [4:0]      dispatch_rvvRdMark_1_addr;
  wire            dispatch_rvvRdMark_2_valid;
  wire [4:0]      dispatch_rvvRdMark_2_addr;
  wire            dispatch_rvvRdMark_3_valid;
  wire [4:0]      dispatch_rvvRdMark_3_addr;
  wire            dispatch_isVector_0;
  wire            dispatch_isVector_1;
  wire            dispatch_isVector_2;
  wire            dispatch_isVector_3;
  wire            dispatch_isTile_0;
  wire            dispatch_isTile_1;
  wire            dispatch_isTile_2;
  wire            dispatch_isTile_3;
  wire            dispatch_frs1Read_0_valid;
  wire [4:0]      dispatch_frs1Read_0_addr;
  wire            dispatch_frs1Read_1_valid;
  wire            dispatch_frs1Read_2_valid;
  wire            dispatch_frs1Read_3_valid;
  wire            dispatch_alu_0_valid;
  wire [4:0]      dispatch_alu_0_bits_addr;
  wire [5:0]      dispatch_alu_0_bits_op;
  wire            dispatch_alu_1_valid;
  wire [4:0]      dispatch_alu_1_bits_addr;
  wire [5:0]      dispatch_alu_1_bits_op;
  wire            dispatch_alu_2_valid;
  wire [4:0]      dispatch_alu_2_bits_addr;
  wire [5:0]      dispatch_alu_2_bits_op;
  wire            dispatch_alu_3_valid;
  wire [4:0]      dispatch_alu_3_bits_addr;
  wire [5:0]      dispatch_alu_3_bits_op;
  wire            dispatch_bru_0_valid;
  wire            dispatch_bru_0_bits_fwd;
  wire [3:0]      dispatch_bru_0_bits_op;
  wire [31:0]     dispatch_bru_0_bits_pc;
  wire [31:0]     dispatch_bru_0_bits_target;
  wire [4:0]      dispatch_bru_0_bits_link;
  wire            dispatch_bru_1_valid;
  wire            dispatch_bru_1_bits_fwd;
  wire [3:0]      dispatch_bru_1_bits_op;
  wire [31:0]     dispatch_bru_1_bits_pc;
  wire [31:0]     dispatch_bru_1_bits_target;
  wire [4:0]      dispatch_bru_1_bits_link;
  wire            dispatch_bru_2_valid;
  wire            dispatch_bru_2_bits_fwd;
  wire [3:0]      dispatch_bru_2_bits_op;
  wire [31:0]     dispatch_bru_2_bits_pc;
  wire [31:0]     dispatch_bru_2_bits_target;
  wire [4:0]      dispatch_bru_2_bits_link;
  wire            dispatch_bru_3_valid;
  wire            dispatch_bru_3_bits_fwd;
  wire [3:0]      dispatch_bru_3_bits_op;
  wire [31:0]     dispatch_bru_3_bits_pc;
  wire [31:0]     dispatch_bru_3_bits_target;
  wire [4:0]      dispatch_bru_3_bits_link;
  wire            dispatch_csr_valid;
  wire [4:0]      dispatch_csr_bits_addr;
  wire [11:0]     dispatch_csr_bits_index;
  wire [4:0]      dispatch_csr_bits_rs1;
  wire [1:0]      dispatch_csr_bits_op;
  wire            dispatch_lsu_0_valid;
  wire            dispatch_lsu_0_bits_store;
  wire [4:0]      dispatch_lsu_0_bits_addr;
  wire [4:0]      dispatch_lsu_0_bits_op;
  wire [31:0]     dispatch_lsu_0_bits_pc;
  wire [2:0]      dispatch_lsu_0_bits_elemWidth;
  wire [2:0]      dispatch_lsu_0_bits_nfields;
  wire [4:0]      dispatch_lsu_0_bits_bit24To20;
  wire            dispatch_lsu_0_bits_vm;
  wire            dispatch_lsu_1_valid;
  wire            dispatch_lsu_1_bits_store;
  wire [4:0]      dispatch_lsu_1_bits_addr;
  wire [4:0]      dispatch_lsu_1_bits_op;
  wire [31:0]     dispatch_lsu_1_bits_pc;
  wire [2:0]      dispatch_lsu_1_bits_elemWidth;
  wire [2:0]      dispatch_lsu_1_bits_nfields;
  wire [4:0]      dispatch_lsu_1_bits_bit24To20;
  wire            dispatch_lsu_1_bits_vm;
  wire            dispatch_lsu_1_bits_vstartCleared;
  wire            dispatch_lsu_2_valid;
  wire            dispatch_lsu_2_bits_store;
  wire [4:0]      dispatch_lsu_2_bits_addr;
  wire [4:0]      dispatch_lsu_2_bits_op;
  wire [31:0]     dispatch_lsu_2_bits_pc;
  wire [2:0]      dispatch_lsu_2_bits_elemWidth;
  wire [2:0]      dispatch_lsu_2_bits_nfields;
  wire [4:0]      dispatch_lsu_2_bits_bit24To20;
  wire            dispatch_lsu_2_bits_vm;
  wire            dispatch_lsu_2_bits_vstartCleared;
  wire            dispatch_lsu_3_valid;
  wire            dispatch_lsu_3_bits_store;
  wire [4:0]      dispatch_lsu_3_bits_addr;
  wire [4:0]      dispatch_lsu_3_bits_op;
  wire [31:0]     dispatch_lsu_3_bits_pc;
  wire [2:0]      dispatch_lsu_3_bits_elemWidth;
  wire [2:0]      dispatch_lsu_3_bits_nfields;
  wire [4:0]      dispatch_lsu_3_bits_bit24To20;
  wire            dispatch_lsu_3_bits_vm;
  wire            dispatch_lsu_3_bits_vstartCleared;
  wire            dispatch_mlu_0_valid;
  wire [4:0]      dispatch_mlu_0_bits_addr;
  wire [2:0]      dispatch_mlu_0_bits_op;
  wire            dispatch_mlu_1_valid;
  wire [4:0]      dispatch_mlu_1_bits_addr;
  wire [2:0]      dispatch_mlu_1_bits_op;
  wire            dispatch_mlu_2_valid;
  wire [4:0]      dispatch_mlu_2_bits_addr;
  wire [2:0]      dispatch_mlu_2_bits_op;
  wire            dispatch_mlu_3_valid;
  wire [4:0]      dispatch_mlu_3_bits_addr;
  wire [2:0]      dispatch_mlu_3_bits_op;
  wire            dispatch_dvu_0_valid;
  wire [4:0]      dispatch_dvu_0_bits_addr;
  wire [2:0]      dispatch_dvu_0_bits_op;
  wire            dispatch_vmeDiscard;
  wire            dispatch_vmeMsDirty;
  wire            dispatch_vmeVsDirty;
  wire            dispatch_vmeFpDirty;
  wire            dispatch_float_valid;
  wire [2:0]      dispatch_float_bits_opcode;
  wire [4:0]      dispatch_float_bits_funct5;
  wire [2:0]      dispatch_float_bits_src_fmt;
  wire [2:0]      dispatch_float_bits_dst_fmt;
  wire [4:0]      dispatch_float_bits_rs3;
  wire [4:0]      dispatch_float_bits_rs2;
  wire [4:0]      dispatch_float_bits_rs1;
  wire [2:0]      dispatch_float_bits_rm;
  wire [31:0]     dispatch_float_bits_inst;
  wire [31:0]     dispatch_float_bits_pc;
  wire            dispatch_float_bits_scalar_rd;
  wire            dispatch_float_bits_scalar_rs1;
  wire            dispatch_float_bits_float_rs1;
  wire [4:0]      dispatch_float_bits_rd;
  wire            dispatch_float_bits_uses_rs3;
  wire            dispatch_float_bits_uses_rs2;
  wire [4:0]      dispatch_fbusPortAddr;
  wire            dispatch_branch_0;
  wire            dispatch_branch_1;
  wire            dispatch_branch_2;
  wire            dispatch_branch_3;
  wire            dispatch_jump_0;
  wire            dispatch_jump_1;
  wire            dispatch_jump_2;
  wire            dispatch_jump_3;

  // csr
  wire [31:0]     csr_csr_out_value_4;
  wire            csr_rd_valid;
  wire [4:0]      csr_rd_bits_addr;
  wire [31:0]     csr_rd_bits_data;
  wire [31:0]     csr_bru_out_mepc;
  wire [31:0]     csr_bru_out_mtvec;
  wire            csr_bru_out_interrupt;
  wire [31:0]     csr_bru_out_interrupt_cause;
  wire [2:0]      csr_float_out_frm;
  wire            csr_rvv_vstart_write_valid;
  wire [6:0]      csr_rvv_vstart_write_bits;
  wire [1:0]      csr_mstatus_ms;
  wire            csr_halted;
  wire            csr_wfi;
  wire            csr_dm_debug_mode;
  wire            csr_dm_entering_debug_mode;
  wire            csr_dm_single_step;
  wire            csr_dm_dcsr_step;
  wire            csr_dm_debug_pc_valid;
  wire [31:0]     csr_dm_debug_pc_bits;
  wire            csr_trace_valid;
  wire [11:0]     csr_trace_addr;
  wire [31:0]     csr_trace_data;

  // fetch
  wire            fetch_inst_lanes_0_valid;
  wire [31:0]     fetch_inst_lanes_0_bits_addr;
  wire [31:0]     fetch_inst_lanes_0_bits_inst;
  wire            fetch_inst_lanes_0_bits_brchFwd;
  wire            fetch_inst_lanes_1_valid;
  wire [31:0]     fetch_inst_lanes_1_bits_addr;
  wire [31:0]     fetch_inst_lanes_1_bits_inst;
  wire            fetch_inst_lanes_1_bits_brchFwd;
  wire            fetch_inst_lanes_2_valid;
  wire [31:0]     fetch_inst_lanes_2_bits_addr;
  wire [31:0]     fetch_inst_lanes_2_bits_inst;
  wire            fetch_inst_lanes_2_bits_brchFwd;
  wire            fetch_inst_lanes_3_valid;
  wire [31:0]     fetch_inst_lanes_3_bits_addr;
  wire [31:0]     fetch_inst_lanes_3_bits_inst;
  wire            fetch_inst_lanes_3_bits_brchFwd;
  wire [31:0]     fetch_pc;
  wire            fetch_fault_valid;
  wire [31:0]     fetch_fault_bits;

  // regfile
  wire [31:0]     regfile_target_0_data;
  wire [31:0]     regfile_target_1_data;
  wire [31:0]     regfile_target_2_data;
  wire [31:0]     regfile_target_3_data;
  wire [31:0]     regfile_busPort_addr_0;
  wire [31:0]     regfile_busPort_addr_1;
  wire [31:0]     regfile_busPort_addr_2;
  wire [31:0]     regfile_busPort_addr_3;
  wire [31:0]     regfile_busPort_data_0;
  wire [31:0]     regfile_busPort_data_1;
  wire [31:0]     regfile_busPort_data_2;
  wire [31:0]     regfile_busPort_data_3;
  wire            regfile_readData_0_valid;
  wire [31:0]     regfile_readData_0_data;
  wire            regfile_readData_1_valid;
  wire [31:0]     regfile_readData_1_data;
  wire            regfile_readData_2_valid;
  wire [31:0]     regfile_readData_2_data;
  wire            regfile_readData_3_valid;
  wire [31:0]     regfile_readData_3_data;
  wire            regfile_readData_4_valid;
  wire [31:0]     regfile_readData_4_data;
  wire            regfile_readData_5_valid;
  wire [31:0]     regfile_readData_5_data;
  wire            regfile_readData_6_valid;
  wire [31:0]     regfile_readData_6_data;
  wire            regfile_readData_7_valid;
  wire [31:0]     regfile_readData_7_data;
  wire [31:0]     regfile_scoreboard_regd;
  wire [31:0]     regfile_scoreboard_comb;

  // ② 控制转移会屏蔽更年轻通道。单步在第 0 路成交后的下一拍请求调试。
  wire kill_lane2 = bru_0_taken_valid || bru_1_taken_valid;
  wire redirect = kill_lane2 || bru_2_taken_valid || bru_3_taken_valid;
  reg step_request;
  reg issued_csr;
  wire fire0 = dispatch_inst_0_ready && fetch_inst_lanes_0_valid;
  wire fire1 = dispatch_inst_1_ready && fetch_inst_lanes_1_valid;
  wire fire2 = dispatch_inst_2_ready && fetch_inst_lanes_2_valid;
  wire fire3 = dispatch_inst_3_ready && fetch_inst_lanes_3_valid;
  always @(posedge clock or posedge reset) begin
    if (reset) step_request <= 0;
    else step_request <= !csr_dm_debug_mode && csr_dm_dcsr_step && fire0;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) issued_csr <= 0;
    else issued_csr <= dispatch_csr_valid;
  end


  // ③ ROB 标签取当前尾指针加前面实际发射的条数。4 位加法自动回绕。
  assign io_rvvcore_inst_0_bits_rob_tag = retirement_buffer_enqPtr;
  assign io_rvvcore_inst_1_bits_rob_tag = io_rvvcore_inst_0_bits_rob_tag + fire0;
  assign io_rvvcore_inst_2_bits_rob_tag = io_rvvcore_inst_1_bits_rob_tag + fire1;
  assign io_rvvcore_inst_3_bits_rob_tag = io_rvvcore_inst_2_bits_rob_tag + fire2;

  // ④ 四路整数写回。地址与数据一起选择。每路来源互斥，按独热掩码合并。
  // 第 0 路多接一个 CSR 结果。慢速写回走独立仲裁器 arb。
  wire wb0_valid = csr_rd_valid | alu_0_rd_valid | bru_0_rd_valid | io_rvvcore_rd_0_valid;
  wire [4:0] wb0_addr;
  wire [31:0] wb0_data;
  assign {wb0_addr, wb0_data} =
      (csr_rd_valid ? {csr_rd_bits_addr, csr_rd_bits_data} : 37'd0) |
      (alu_0_rd_valid ? {alu_0_rd_bits_addr, alu_0_rd_bits_data} : 37'd0) |
      (bru_0_rd_valid ? {bru_0_rd_bits_addr, bru_0_rd_bits_data} : 37'd0) |
      (io_rvvcore_rd_0_valid ? {io_rvvcore_rd_0_bits_addr, io_rvvcore_rd_0_bits_data} : 37'd0);

  wire wb1_valid = alu_1_rd_valid | bru_1_rd_valid | io_rvvcore_rd_1_valid;
  wire [4:0] wb1_addr;
  wire [31:0] wb1_data;
  assign {wb1_addr, wb1_data} =
      (alu_1_rd_valid ? {alu_1_rd_bits_addr, alu_1_rd_bits_data} : 37'd0) |
      (bru_1_rd_valid ? {bru_1_rd_bits_addr, bru_1_rd_bits_data} : 37'd0) |
      (io_rvvcore_rd_1_valid ? {io_rvvcore_rd_1_bits_addr, io_rvvcore_rd_1_bits_data} : 37'd0);

  wire wb2_valid = alu_2_rd_valid | bru_2_rd_valid | io_rvvcore_rd_2_valid;
  wire [4:0] wb2_addr;
  wire [31:0] wb2_data;
  assign {wb2_addr, wb2_data} =
      (alu_2_rd_valid ? {alu_2_rd_bits_addr, alu_2_rd_bits_data} : 37'd0) |
      (bru_2_rd_valid ? {bru_2_rd_bits_addr, bru_2_rd_bits_data} : 37'd0) |
      (io_rvvcore_rd_2_valid ? {io_rvvcore_rd_2_bits_addr, io_rvvcore_rd_2_bits_data} : 37'd0);

  wire wb3_valid = alu_3_rd_valid | bru_3_rd_valid | io_rvvcore_rd_3_valid;
  wire [4:0] wb3_addr;
  wire [31:0] wb3_data;
  assign {wb3_addr, wb3_data} =
      (alu_3_rd_valid ? {alu_3_rd_bits_addr, alu_3_rd_bits_data} : 37'd0) |
      (bru_3_rd_valid ? {bru_3_rd_bits_addr, bru_3_rd_bits_data} : 37'd0) |
      (io_rvvcore_rd_3_valid ? {io_rvvcore_rd_3_bits_addr, io_rvvcore_rd_3_bits_data} : 37'd0);


  // ⑤ 浮点口 0 优先服务调试。口 1 优先服务加载返回，忙时反压 RVV。
  wire fp0_valid;
  wire [4:0] fp0_addr;
  wire [22:0] fp0_mantissa;
  wire [7:0] fp0_exponent;
  wire fp0_sign;
  wire fp1_valid;
  wire [4:0] fp1_addr;
  wire [22:0] fp1_mantissa;
  wire [7:0] fp1_exponent;
  wire fp1_sign;

  assign fp0_valid = io_dm_float_rd_valid || floatCore_write_ports_0_valid;
  assign {fp0_addr, fp0_sign, fp0_exponent, fp0_mantissa} =
      io_dm_float_rd_valid ? {io_dm_float_rd_addr, io_dm_float_rd_data_sign, io_dm_float_rd_data_exponent, io_dm_float_rd_data_mantissa} :
      floatCore_write_ports_0_valid ? {floatCore_write_ports_0_addr, floatCore_write_ports_0_data_sign, floatCore_write_ports_0_data_exponent, floatCore_write_ports_0_data_mantissa} : 37'd0;
  assign fp1_valid = floatCore_write_ports_1_valid || io_rvvcore_async_frd_valid;
  assign {fp1_addr, fp1_sign, fp1_exponent, fp1_mantissa} =
      floatCore_write_ports_1_valid ? {floatCore_write_ports_1_addr, floatCore_write_ports_1_data_sign, floatCore_write_ports_1_data_exponent, floatCore_write_ports_1_data_mantissa} :
      {io_rvvcore_async_frd_bits_addr, io_rvvcore_async_frd_bits_data};

  // 向量浮点源统一从读口 3 取数，打一拍对齐整数操作数。
  wire [31:0] fp_source = {fRegfile_read_ports_3_data_sign,
                           fRegfile_read_ports_3_data_exponent,
                           fRegfile_read_ports_3_data_mantissa};
  reg [31:0] float_source_0;
  always @(posedge clock) begin
    if (dispatch_frs1Read_0_valid) float_source_0 <= fp_source;
  end

  reg [31:0] float_source_1;
  always @(posedge clock) begin
    if (dispatch_frs1Read_1_valid) float_source_1 <= fp_source;
  end

  reg [31:0] float_source_2;
  always @(posedge clock) begin
    if (dispatch_frs1Read_2_valid) float_source_2 <= fp_source;
  end

  reg [31:0] float_source_3;
  always @(posedge clock) begin
    if (dispatch_frs1Read_3_valid) float_source_3 <= fp_source;
  end


  // ⑥ 退休异常向量冲刷延迟一拍，切断跨核组合反馈。冲刷前后都屏蔽错误路径。
  reg flush_q;
  wire suppress_vector = retirement_buffer_trapRetired || flush_q;
  wire suppress_matrix = suppress_vector || io_rvvcore_trap_valid;
  always @(posedge clock or posedge reset) begin
    if (reset) flush_q <= 0;
    else flush_q <= retirement_buffer_trapRetired;
  end

  reg matrix_discard;
  always @(posedge clock or posedge reset) begin
    if (reset) matrix_discard <= 0;
    else matrix_discard <= dispatch_vmeDiscard;
  end

  reg matrix_ms_dirty;
  always @(posedge clock or posedge reset) begin
    if (reset) matrix_ms_dirty <= 0;
    else matrix_ms_dirty <= dispatch_vmeMsDirty;
  end

  reg matrix_vs_dirty;
  always @(posedge clock or posedge reset) begin
    if (reset) matrix_vs_dirty <= 0;
    else matrix_vs_dirty <= dispatch_vmeVsDirty;
  end

  reg matrix_fp_dirty;
  always @(posedge clock or posedge reset) begin
    if (reset) matrix_fp_dirty <= 0;
    else matrix_fp_dirty <= dispatch_vmeFpDirty;
  end


  // 六路向量退休包同步延迟一拍。复位只清 valid，无效拍的载荷无需复位。
  wire [5:0] incoming_valid;
  reg [5:0] vector_valid;
  wire [138:0] incoming [0:5];
  reg [138:0] packet [0:5];
  wire vector_w_valid [0:5];
  wire [4:0] vector_w_index [0:5];
  wire [127:0] vector_w_data [0:5];
  wire vector_last_uop_valid [0:5];
  wire [3:0] vector_rob_tag [0:5];
  assign incoming_valid[0] = io_rvvcore_rd_rob2rt_o_0_valid;
  assign incoming[0] = {io_rvvcore_rd_rob2rt_o_0_w_valid, io_rvvcore_rd_rob2rt_o_0_w_index,
                         io_rvvcore_rd_rob2rt_o_0_w_data, io_rvvcore_rd_rob2rt_o_0_last_uop_valid,
                         io_rvvcore_rd_rob2rt_o_0_rob_tag};
  assign incoming_valid[1] = io_rvvcore_rd_rob2rt_o_1_valid;
  assign incoming[1] = {io_rvvcore_rd_rob2rt_o_1_w_valid, io_rvvcore_rd_rob2rt_o_1_w_index,
                         io_rvvcore_rd_rob2rt_o_1_w_data, io_rvvcore_rd_rob2rt_o_1_last_uop_valid,
                         io_rvvcore_rd_rob2rt_o_1_rob_tag};
  assign incoming_valid[2] = io_rvvcore_rd_rob2rt_o_2_valid;
  assign incoming[2] = {io_rvvcore_rd_rob2rt_o_2_w_valid, io_rvvcore_rd_rob2rt_o_2_w_index,
                         io_rvvcore_rd_rob2rt_o_2_w_data, io_rvvcore_rd_rob2rt_o_2_last_uop_valid,
                         io_rvvcore_rd_rob2rt_o_2_rob_tag};
  assign incoming_valid[3] = io_rvvcore_rd_rob2rt_o_3_valid;
  assign incoming[3] = {io_rvvcore_rd_rob2rt_o_3_w_valid, io_rvvcore_rd_rob2rt_o_3_w_index,
                         io_rvvcore_rd_rob2rt_o_3_w_data, io_rvvcore_rd_rob2rt_o_3_last_uop_valid,
                         io_rvvcore_rd_rob2rt_o_3_rob_tag};
  assign incoming_valid[4] = io_rvvcore_rd_rob2rt_o_4_valid;
  assign incoming[4] = {io_rvvcore_rd_rob2rt_o_4_w_valid, io_rvvcore_rd_rob2rt_o_4_w_index,
                         io_rvvcore_rd_rob2rt_o_4_w_data, io_rvvcore_rd_rob2rt_o_4_last_uop_valid,
                         io_rvvcore_rd_rob2rt_o_4_rob_tag};
  assign incoming_valid[5] = io_rvvcore_rd_rob2rt_o_5_valid;
  assign incoming[5] = {io_rvvcore_rd_rob2rt_o_5_w_valid, io_rvvcore_rd_rob2rt_o_5_w_index,
                         io_rvvcore_rd_rob2rt_o_5_w_data, io_rvvcore_rd_rob2rt_o_5_last_uop_valid,
                         io_rvvcore_rd_rob2rt_o_5_rob_tag};
  always @(posedge clock or posedge reset) begin
    if (reset) vector_valid <= 0;
    else vector_valid <= suppress_vector ? 6'b0 : incoming_valid;
  end


  genvar stream;
  generate
    for (stream=0; stream<6; stream=stream+1) begin : retire_delay
      always @(posedge clock) packet[stream] <= incoming[stream];
      assign {vector_w_valid[stream], vector_w_index[stream], vector_w_data[stream],
              vector_last_uop_valid[stream], vector_rob_tag[stream]} = packet[stream];
    end
  endgenerate

  // ⑦ 边界信号。异常报告的 vstart 优先于 CSR 写入。
  assign io_csr_out_value_4 = csr_csr_out_value_4;
  assign io_halted = csr_halted;
  assign io_wfi = csr_wfi;
  assign io_dm_csr_rd_valid = csr_rd_valid;
  assign io_dm_csr_rd_bits = csr_rd_bits_data;
  assign io_dm_float_rs_data_mantissa = fRegfile_read_ports_0_data_mantissa;
  assign io_dm_float_rs_data_exponent = fRegfile_read_ports_0_data_exponent;
  assign io_dm_float_rs_data_sign = fRegfile_read_ports_0_data_sign;
  assign io_dm_debug_mode = csr_dm_debug_mode;
  assign io_tlul_lsu_a_valid = lsu_tlul_a_valid;
  assign io_tlul_lsu_a_bits_opcode = lsu_tlul_a_bits_opcode;
  assign io_tlul_lsu_a_bits_address = lsu_tlul_a_bits_address;
  assign io_tlul_lsu_a_bits_data = lsu_tlul_a_bits_data;
  assign io_rvvcore_rs_0_valid = regfile_readData_0_valid;
  assign io_rvvcore_rs_0_data = regfile_readData_0_data;
  assign io_rvvcore_rs_1_valid = regfile_readData_1_valid;
  assign io_rvvcore_rs_1_data = regfile_readData_1_data;
  assign io_rvvcore_rs_2_valid = regfile_readData_2_valid;
  assign io_rvvcore_rs_2_data = regfile_readData_2_data;
  assign io_rvvcore_rs_3_valid = regfile_readData_3_valid;
  assign io_rvvcore_rs_3_data = regfile_readData_3_data;
  assign io_rvvcore_rs_4_valid = regfile_readData_4_valid;
  assign io_rvvcore_rs_4_data = regfile_readData_4_data;
  assign io_rvvcore_rs_5_valid = regfile_readData_5_valid;
  assign io_rvvcore_rs_5_data = regfile_readData_5_data;
  assign io_rvvcore_rs_6_valid = regfile_readData_6_valid;
  assign io_rvvcore_rs_6_data = regfile_readData_6_data;
  assign io_rvvcore_rs_7_valid = regfile_readData_7_valid;
  assign io_rvvcore_rs_7_data = regfile_readData_7_data;
  assign io_rvvcore_frs_0 = float_source_0;
  assign io_rvvcore_frs_1 = float_source_1;
  assign io_rvvcore_frs_2 = float_source_2;
  assign io_rvvcore_frs_3 = float_source_3;
  assign io_rvvcore_async_frd_ready = ~floatCore_write_ports_1_valid;
  assign io_rvvcore_csr_vstart_write_valid =
    fault_manager_out_bits_vstart_valid
      ? fault_manager_out_bits_vstart_valid
      : csr_rvv_vstart_write_valid;
  assign io_rvvcore_csr_vstart_write_bits =
    fault_manager_out_bits_vstart_valid
      ? fault_manager_out_bits_vstart_bits
      : csr_rvv_vstart_write_bits;
  assign io_rvvcore_flush = flush_q;

  // ⑧ 子模块。以下按数据流顺序连接，端口按接口名分段。

  // ──── 取指与发射 ────

  UncachedFetch fetch (
    .clock                        (clock),
    .reset                        (reset),
    .io_csr_value_0               (io_csr_in_value_0),
    .io_debug_pc_valid            (csr_dm_debug_pc_valid),
    .io_debug_pc_bits             (csr_dm_debug_pc_bits),

    // tlul
    .io_tlul_a_ready              (io_tlul_fetch_a_ready),
    .io_tlul_a_valid              (io_tlul_fetch_a_valid),
    .io_tlul_a_bits_source        (io_tlul_fetch_a_bits_source),
    .io_tlul_a_bits_address       (io_tlul_fetch_a_bits_address),
    .io_tlul_d_valid              (io_tlul_fetch_d_valid),
    .io_tlul_d_bits_source        (io_tlul_fetch_d_bits_source),
    .io_tlul_d_bits_data          (io_tlul_fetch_d_bits_data),
    .io_tlul_d_bits_error         (io_tlul_fetch_d_bits_error),

    // inst
    .io_inst_lanes_0_ready        (dispatch_inst_0_ready),
    .io_inst_lanes_0_valid        (fetch_inst_lanes_0_valid),
    .io_inst_lanes_0_bits_addr    (fetch_inst_lanes_0_bits_addr),
    .io_inst_lanes_0_bits_inst    (fetch_inst_lanes_0_bits_inst),
    .io_inst_lanes_0_bits_brchFwd (fetch_inst_lanes_0_bits_brchFwd),
    .io_inst_lanes_1_ready        (dispatch_inst_1_ready),
    .io_inst_lanes_1_valid        (fetch_inst_lanes_1_valid),
    .io_inst_lanes_1_bits_addr    (fetch_inst_lanes_1_bits_addr),
    .io_inst_lanes_1_bits_inst    (fetch_inst_lanes_1_bits_inst),
    .io_inst_lanes_1_bits_brchFwd (fetch_inst_lanes_1_bits_brchFwd),
    .io_inst_lanes_2_ready        (dispatch_inst_2_ready),
    .io_inst_lanes_2_valid        (fetch_inst_lanes_2_valid),
    .io_inst_lanes_2_bits_addr    (fetch_inst_lanes_2_bits_addr),
    .io_inst_lanes_2_bits_inst    (fetch_inst_lanes_2_bits_inst),
    .io_inst_lanes_2_bits_brchFwd (fetch_inst_lanes_2_bits_brchFwd),
    .io_inst_lanes_3_ready        (dispatch_inst_3_ready),
    .io_inst_lanes_3_valid        (fetch_inst_lanes_3_valid),
    .io_inst_lanes_3_bits_addr    (fetch_inst_lanes_3_bits_addr),
    .io_inst_lanes_3_bits_inst    (fetch_inst_lanes_3_bits_inst),
    .io_inst_lanes_3_bits_brchFwd (fetch_inst_lanes_3_bits_brchFwd),

    // branch
    .io_branch_0_valid            (bru_0_taken_valid),
    .io_branch_0_bits             (bru_0_taken_bits),
    .io_branch_1_valid            (bru_1_taken_valid),
    .io_branch_1_bits             (bru_1_taken_bits),
    .io_branch_2_valid            (bru_2_taken_valid),
    .io_branch_2_bits             (bru_2_taken_bits),
    .io_branch_3_valid            (bru_3_taken_valid),
    .io_branch_3_bits             (bru_3_taken_bits),
    .io_iflush_valid              (lsu_flush_valid),
    .io_iflush_pcNext             (lsu_flush_pcNext),
    .io_pc                        (fetch_pc),
    .io_fault_valid               (fetch_fault_valid),
    .io_fault_bits                (fetch_fault_bits)
  );

  DispatchV2 dispatch (
    .clock                             (clock),
    .reset                             (reset),
    .io_halted
      (csr_halted | csr_wfi | csr_dm_debug_mode
       | csr_dm_entering_debug_mode),
    .io_lsuActive                      (lsu_active),
    .io_scoreboard_regd                (regfile_scoreboard_regd),
    .io_scoreboard_comb                (regfile_scoreboard_comb),
    .io_fscoreboard                    (fRegfile_scoreboard),
    .io_branchTaken                    (redirect),
    .io_csrFault_0                     (dispatch_csrFault_0),
    .io_jalFault_0                     (dispatch_jalFault_0),
    .io_jalFault_1                     (dispatch_jalFault_1),
    .io_jalFault_2                     (dispatch_jalFault_2),
    .io_jalFault_3                     (dispatch_jalFault_3),
    .io_jalrFault_0                    (dispatch_jalrFault_0),
    .io_jalrFault_1                    (dispatch_jalrFault_1),
    .io_jalrFault_2                    (dispatch_jalrFault_2),
    .io_jalrFault_3                    (dispatch_jalrFault_3),
    .io_undefFault_0                   (dispatch_undefFault_0),
    .io_rvvFault_0                     (dispatch_rvvFault_0),
    .io_bruTarget_0                    (dispatch_bruTarget_0),
    .io_bruTarget_1                    (dispatch_bruTarget_1),
    .io_bruTarget_2                    (dispatch_bruTarget_2),
    .io_bruTarget_3                    (dispatch_bruTarget_3),
    .io_jalrTarget_0_data              (regfile_target_0_data),
    .io_jalrTarget_1_data              (regfile_target_1_data),
    .io_jalrTarget_2_data              (regfile_target_2_data),
    .io_jalrTarget_3_data              (regfile_target_3_data),
    .io_interlock
      (bru_0_interlock | lsu_flush_valid | io_rvvcore_trap_valid),

    // inst
    .io_inst_0_ready                   (dispatch_inst_0_ready),
    .io_inst_0_valid                   (fetch_inst_lanes_0_valid),
    .io_inst_0_bits_addr               (fetch_inst_lanes_0_bits_addr),
    .io_inst_0_bits_inst               (fetch_inst_lanes_0_bits_inst),
    .io_inst_0_bits_brchFwd            (fetch_inst_lanes_0_bits_brchFwd),
    .io_inst_1_ready                   (dispatch_inst_1_ready),
    .io_inst_1_valid                   (fetch_inst_lanes_1_valid),
    .io_inst_1_bits_addr               (fetch_inst_lanes_1_bits_addr),
    .io_inst_1_bits_inst               (fetch_inst_lanes_1_bits_inst),
    .io_inst_1_bits_brchFwd            (fetch_inst_lanes_1_bits_brchFwd),
    .io_inst_2_ready                   (dispatch_inst_2_ready),
    .io_inst_2_valid                   (fetch_inst_lanes_2_valid),
    .io_inst_2_bits_addr               (fetch_inst_lanes_2_bits_addr),
    .io_inst_2_bits_inst               (fetch_inst_lanes_2_bits_inst),
    .io_inst_2_bits_brchFwd            (fetch_inst_lanes_2_bits_brchFwd),
    .io_inst_3_ready                   (dispatch_inst_3_ready),
    .io_inst_3_valid                   (fetch_inst_lanes_3_valid),
    .io_inst_3_bits_addr               (fetch_inst_lanes_3_bits_addr),
    .io_inst_3_bits_inst               (fetch_inst_lanes_3_bits_inst),
    .io_inst_3_bits_brchFwd            (fetch_inst_lanes_3_bits_brchFwd),

    // rs1Read
    .io_rs1Read_0_valid                (dispatch_rs1Read_0_valid),
    .io_rs1Read_0_addr                 (dispatch_rs1Read_0_addr),
    .io_rs1Read_1_valid                (dispatch_rs1Read_1_valid),
    .io_rs1Read_1_addr                 (dispatch_rs1Read_1_addr),
    .io_rs1Read_2_valid                (dispatch_rs1Read_2_valid),
    .io_rs1Read_2_addr                 (dispatch_rs1Read_2_addr),
    .io_rs1Read_3_valid                (dispatch_rs1Read_3_valid),
    .io_rs1Read_3_addr                 (dispatch_rs1Read_3_addr),

    // rs1Set
    .io_rs1Set_0_valid                 (dispatch_rs1Set_0_valid),
    .io_rs1Set_0_value                 (dispatch_rs1Set_0_value),
    .io_rs1Set_1_valid                 (dispatch_rs1Set_1_valid),
    .io_rs1Set_1_value                 (dispatch_rs1Set_1_value),
    .io_rs1Set_2_valid                 (dispatch_rs1Set_2_valid),
    .io_rs1Set_2_value                 (dispatch_rs1Set_2_value),
    .io_rs1Set_3_valid                 (dispatch_rs1Set_3_valid),
    .io_rs1Set_3_value                 (dispatch_rs1Set_3_value),

    // rs2Read
    .io_rs2Read_0_valid                (dispatch_rs2Read_0_valid),
    .io_rs2Read_0_addr                 (dispatch_rs2Read_0_addr),
    .io_rs2Read_1_valid                (dispatch_rs2Read_1_valid),
    .io_rs2Read_1_addr                 (dispatch_rs2Read_1_addr),
    .io_rs2Read_2_valid                (dispatch_rs2Read_2_valid),
    .io_rs2Read_2_addr                 (dispatch_rs2Read_2_addr),
    .io_rs2Read_3_valid                (dispatch_rs2Read_3_valid),
    .io_rs2Read_3_addr                 (dispatch_rs2Read_3_addr),

    // rs2Set
    .io_rs2Set_0_valid                 (dispatch_rs2Set_0_valid),
    .io_rs2Set_0_value                 (dispatch_rs2Set_0_value),
    .io_rs2Set_1_valid                 (dispatch_rs2Set_1_valid),
    .io_rs2Set_1_value                 (dispatch_rs2Set_1_value),
    .io_rs2Set_2_valid                 (dispatch_rs2Set_2_valid),
    .io_rs2Set_2_value                 (dispatch_rs2Set_2_value),
    .io_rs2Set_3_valid                 (dispatch_rs2Set_3_valid),
    .io_rs2Set_3_value                 (dispatch_rs2Set_3_value),

    // rdMark
    .io_rdMark_0_valid                 (dispatch_rdMark_0_valid),
    .io_rdMark_0_addr                  (dispatch_rdMark_0_addr),
    .io_rdMark_1_valid                 (dispatch_rdMark_1_valid),
    .io_rdMark_1_addr                  (dispatch_rdMark_1_addr),
    .io_rdMark_2_valid                 (dispatch_rdMark_2_valid),
    .io_rdMark_2_addr                  (dispatch_rdMark_2_addr),
    .io_rdMark_3_valid                 (dispatch_rdMark_3_valid),
    .io_rdMark_3_addr                  (dispatch_rdMark_3_addr),
    .io_busRead_0_immed                (dispatch_busRead_0_immed),
    .io_busRead_1_immed                (dispatch_busRead_1_immed),
    .io_busRead_2_immed                (dispatch_busRead_2_immed),
    .io_busRead_3_immed                (dispatch_busRead_3_immed),

    // rdMark
    .io_rdMark_flt_valid               (dispatch_rdMark_flt_valid),
    .io_rdMark_flt_addr                (dispatch_rdMark_flt_addr),

    // rvvRdMark
    .io_rvvRdMark_0_valid              (dispatch_rvvRdMark_0_valid),
    .io_rvvRdMark_0_addr               (dispatch_rvvRdMark_0_addr),
    .io_rvvRdMark_1_valid              (dispatch_rvvRdMark_1_valid),
    .io_rvvRdMark_1_addr               (dispatch_rvvRdMark_1_addr),
    .io_rvvRdMark_2_valid              (dispatch_rvvRdMark_2_valid),
    .io_rvvRdMark_2_addr               (dispatch_rvvRdMark_2_addr),
    .io_rvvRdMark_3_valid              (dispatch_rvvRdMark_3_valid),
    .io_rvvRdMark_3_addr               (dispatch_rvvRdMark_3_addr),
    .io_isVector_0                     (dispatch_isVector_0),
    .io_isVector_1                     (dispatch_isVector_1),
    .io_isVector_2                     (dispatch_isVector_2),
    .io_isVector_3                     (dispatch_isVector_3),
    .io_isTile_0                       (dispatch_isTile_0),
    .io_isTile_1                       (dispatch_isTile_1),
    .io_isTile_2                       (dispatch_isTile_2),
    .io_isTile_3                       (dispatch_isTile_3),

    // frs1Read
    .io_frs1Read_0_valid               (dispatch_frs1Read_0_valid),
    .io_frs1Read_0_addr                (dispatch_frs1Read_0_addr),
    .io_frs1Read_1_valid               (dispatch_frs1Read_1_valid),
    .io_frs1Read_2_valid               (dispatch_frs1Read_2_valid),
    .io_frs1Read_3_valid               (dispatch_frs1Read_3_valid),

    // alu
    .io_alu_0_valid                    (dispatch_alu_0_valid),
    .io_alu_0_bits_addr                (dispatch_alu_0_bits_addr),
    .io_alu_0_bits_op                  (dispatch_alu_0_bits_op),
    .io_alu_1_valid                    (dispatch_alu_1_valid),
    .io_alu_1_bits_addr                (dispatch_alu_1_bits_addr),
    .io_alu_1_bits_op                  (dispatch_alu_1_bits_op),
    .io_alu_2_valid                    (dispatch_alu_2_valid),
    .io_alu_2_bits_addr                (dispatch_alu_2_bits_addr),
    .io_alu_2_bits_op                  (dispatch_alu_2_bits_op),
    .io_alu_3_valid                    (dispatch_alu_3_valid),
    .io_alu_3_bits_addr                (dispatch_alu_3_bits_addr),
    .io_alu_3_bits_op                  (dispatch_alu_3_bits_op),

    // bru
    .io_bru_0_valid                    (dispatch_bru_0_valid),
    .io_bru_0_bits_fwd                 (dispatch_bru_0_bits_fwd),
    .io_bru_0_bits_op                  (dispatch_bru_0_bits_op),
    .io_bru_0_bits_pc                  (dispatch_bru_0_bits_pc),
    .io_bru_0_bits_target              (dispatch_bru_0_bits_target),
    .io_bru_0_bits_link                (dispatch_bru_0_bits_link),
    .io_bru_1_valid                    (dispatch_bru_1_valid),
    .io_bru_1_bits_fwd                 (dispatch_bru_1_bits_fwd),
    .io_bru_1_bits_op                  (dispatch_bru_1_bits_op),
    .io_bru_1_bits_pc                  (dispatch_bru_1_bits_pc),
    .io_bru_1_bits_target              (dispatch_bru_1_bits_target),
    .io_bru_1_bits_link                (dispatch_bru_1_bits_link),
    .io_bru_2_valid                    (dispatch_bru_2_valid),
    .io_bru_2_bits_fwd                 (dispatch_bru_2_bits_fwd),
    .io_bru_2_bits_op                  (dispatch_bru_2_bits_op),
    .io_bru_2_bits_pc                  (dispatch_bru_2_bits_pc),
    .io_bru_2_bits_target              (dispatch_bru_2_bits_target),
    .io_bru_2_bits_link                (dispatch_bru_2_bits_link),
    .io_bru_3_valid                    (dispatch_bru_3_valid),
    .io_bru_3_bits_fwd                 (dispatch_bru_3_bits_fwd),
    .io_bru_3_bits_op                  (dispatch_bru_3_bits_op),
    .io_bru_3_bits_pc                  (dispatch_bru_3_bits_pc),
    .io_bru_3_bits_target              (dispatch_bru_3_bits_target),
    .io_bru_3_bits_link                (dispatch_bru_3_bits_link),

    // csr
    .io_csr_valid                      (dispatch_csr_valid),
    .io_csr_bits_addr                  (dispatch_csr_bits_addr),
    .io_csr_bits_index                 (dispatch_csr_bits_index),
    .io_csr_bits_rs1                   (dispatch_csr_bits_rs1),
    .io_csr_bits_op                    (dispatch_csr_bits_op),

    // lsu
    .io_lsu_0_ready                    (lsu_req_0_ready),
    .io_lsu_0_valid                    (dispatch_lsu_0_valid),
    .io_lsu_0_bits_store               (dispatch_lsu_0_bits_store),
    .io_lsu_0_bits_addr                (dispatch_lsu_0_bits_addr),
    .io_lsu_0_bits_op                  (dispatch_lsu_0_bits_op),
    .io_lsu_0_bits_pc                  (dispatch_lsu_0_bits_pc),
    .io_lsu_0_bits_elemWidth           (dispatch_lsu_0_bits_elemWidth),
    .io_lsu_0_bits_nfields             (dispatch_lsu_0_bits_nfields),
    .io_lsu_0_bits_bit24To20           (dispatch_lsu_0_bits_bit24To20),
    .io_lsu_0_bits_vm                  (dispatch_lsu_0_bits_vm),
    .io_lsu_1_ready                    (lsu_req_1_ready),
    .io_lsu_1_valid                    (dispatch_lsu_1_valid),
    .io_lsu_1_bits_store               (dispatch_lsu_1_bits_store),
    .io_lsu_1_bits_addr                (dispatch_lsu_1_bits_addr),
    .io_lsu_1_bits_op                  (dispatch_lsu_1_bits_op),
    .io_lsu_1_bits_pc                  (dispatch_lsu_1_bits_pc),
    .io_lsu_1_bits_elemWidth           (dispatch_lsu_1_bits_elemWidth),
    .io_lsu_1_bits_nfields             (dispatch_lsu_1_bits_nfields),
    .io_lsu_1_bits_bit24To20           (dispatch_lsu_1_bits_bit24To20),
    .io_lsu_1_bits_vm                  (dispatch_lsu_1_bits_vm),
    .io_lsu_1_bits_vstartCleared       (dispatch_lsu_1_bits_vstartCleared),
    .io_lsu_2_ready                    (lsu_req_2_ready),
    .io_lsu_2_valid                    (dispatch_lsu_2_valid),
    .io_lsu_2_bits_store               (dispatch_lsu_2_bits_store),
    .io_lsu_2_bits_addr                (dispatch_lsu_2_bits_addr),
    .io_lsu_2_bits_op                  (dispatch_lsu_2_bits_op),
    .io_lsu_2_bits_pc                  (dispatch_lsu_2_bits_pc),
    .io_lsu_2_bits_elemWidth           (dispatch_lsu_2_bits_elemWidth),
    .io_lsu_2_bits_nfields             (dispatch_lsu_2_bits_nfields),
    .io_lsu_2_bits_bit24To20           (dispatch_lsu_2_bits_bit24To20),
    .io_lsu_2_bits_vm                  (dispatch_lsu_2_bits_vm),
    .io_lsu_2_bits_vstartCleared       (dispatch_lsu_2_bits_vstartCleared),
    .io_lsu_3_ready                    (lsu_req_3_ready),
    .io_lsu_3_valid                    (dispatch_lsu_3_valid),
    .io_lsu_3_bits_store               (dispatch_lsu_3_bits_store),
    .io_lsu_3_bits_addr                (dispatch_lsu_3_bits_addr),
    .io_lsu_3_bits_op                  (dispatch_lsu_3_bits_op),
    .io_lsu_3_bits_pc                  (dispatch_lsu_3_bits_pc),
    .io_lsu_3_bits_elemWidth           (dispatch_lsu_3_bits_elemWidth),
    .io_lsu_3_bits_nfields             (dispatch_lsu_3_bits_nfields),
    .io_lsu_3_bits_bit24To20           (dispatch_lsu_3_bits_bit24To20),
    .io_lsu_3_bits_vm                  (dispatch_lsu_3_bits_vm),
    .io_lsu_3_bits_vstartCleared       (dispatch_lsu_3_bits_vstartCleared),
    .io_lsuQueueCapacity               (lsu_queueCapacity),

    // mlu
    .io_mlu_0_valid                    (dispatch_mlu_0_valid),
    .io_mlu_0_bits_addr                (dispatch_mlu_0_bits_addr),
    .io_mlu_0_bits_op                  (dispatch_mlu_0_bits_op),
    .io_mlu_1_ready                    (mlu_req_1_ready),
    .io_mlu_1_valid                    (dispatch_mlu_1_valid),
    .io_mlu_1_bits_addr                (dispatch_mlu_1_bits_addr),
    .io_mlu_1_bits_op                  (dispatch_mlu_1_bits_op),
    .io_mlu_2_ready                    (mlu_req_2_ready),
    .io_mlu_2_valid                    (dispatch_mlu_2_valid),
    .io_mlu_2_bits_addr                (dispatch_mlu_2_bits_addr),
    .io_mlu_2_bits_op                  (dispatch_mlu_2_bits_op),
    .io_mlu_3_ready                    (mlu_req_3_ready),
    .io_mlu_3_valid                    (dispatch_mlu_3_valid),
    .io_mlu_3_bits_addr                (dispatch_mlu_3_bits_addr),
    .io_mlu_3_bits_op                  (dispatch_mlu_3_bits_op),
    .io_dvu_0_ready                    (dvu_req_ready),
    .io_dvu_0_valid                    (dispatch_dvu_0_valid),
    .io_dvu_0_bits_addr                (dispatch_dvu_0_bits_addr),
    .io_dvu_0_bits_op                  (dispatch_dvu_0_bits_op),

    // rvv
    .io_rvv_0_ready                    (io_rvvcore_inst_0_ready),
    .io_rvv_0_valid                    (io_rvvcore_inst_0_valid),
    .io_rvv_0_bits_pc                  (io_rvvcore_inst_0_bits_pc),
    .io_rvv_0_bits_opcode              (io_rvvcore_inst_0_bits_opcode),
    .io_rvv_0_bits_bits                (io_rvvcore_inst_0_bits_bits),
    .io_rvv_1_ready                    (io_rvvcore_inst_1_ready),
    .io_rvv_1_valid                    (io_rvvcore_inst_1_valid),
    .io_rvv_1_bits_pc                  (io_rvvcore_inst_1_bits_pc),
    .io_rvv_1_bits_opcode              (io_rvvcore_inst_1_bits_opcode),
    .io_rvv_1_bits_bits                (io_rvvcore_inst_1_bits_bits),
    .io_rvv_2_ready                    (io_rvvcore_inst_2_ready),
    .io_rvv_2_valid                    (io_rvvcore_inst_2_valid),
    .io_rvv_2_bits_pc                  (io_rvvcore_inst_2_bits_pc),
    .io_rvv_2_bits_opcode              (io_rvvcore_inst_2_bits_opcode),
    .io_rvv_2_bits_bits                (io_rvvcore_inst_2_bits_bits),
    .io_rvv_3_ready                    (io_rvvcore_inst_3_ready),
    .io_rvv_3_valid                    (io_rvvcore_inst_3_valid),
    .io_rvv_3_bits_pc                  (io_rvvcore_inst_3_bits_pc),
    .io_rvv_3_bits_opcode              (io_rvvcore_inst_3_bits_opcode),
    .io_rvv_3_bits_bits                (io_rvvcore_inst_3_bits_bits),

    // rvvState
    .io_rvvState_valid                 (io_rvvcore_configState_valid),
    .io_rvvState_bits_vstart           (io_rvvcore_configState_bits_vstart),
    .io_rvvState_bits_sew              (io_rvvcore_configState_bits_sew),
    .io_rvvState_bits_lmul_orig        (io_rvvcore_configState_bits_lmul_orig),
    .io_rvvState_bits_vill             (io_rvvcore_configState_bits_vill),
    .io_rvvState_bits_altfmt           (io_rvvcore_configState_bits_altfmt),
    .io_rvvState_bits_mtwiden          (io_rvvcore_configState_bits_mtwiden),
    .io_rvvIdle                        (io_rvvcore_rvv_idle),
    .io_rvvQueueCapacity               (io_rvvcore_queue_capacity),
    .io_lsuFfLoadActive                (lsu_ffLoadActive),
    .io_mstatusMs                      (csr_mstatus_ms),
    .io_vmeDiscard                     (dispatch_vmeDiscard),
    .io_vmeMsDirty                     (dispatch_vmeMsDirty),
    .io_vmeVsDirty                     (dispatch_vmeVsDirty),
    .io_vmeFpDirty                     (dispatch_vmeFpDirty),

    // float
    .io_float_ready                    (floatCore_inst_ready),
    .io_float_valid                    (dispatch_float_valid),
    .io_float_bits_opcode              (dispatch_float_bits_opcode),
    .io_float_bits_funct5              (dispatch_float_bits_funct5),
    .io_float_bits_src_fmt             (dispatch_float_bits_src_fmt),
    .io_float_bits_dst_fmt             (dispatch_float_bits_dst_fmt),
    .io_float_bits_rs3                 (dispatch_float_bits_rs3),
    .io_float_bits_rs2                 (dispatch_float_bits_rs2),
    .io_float_bits_rs1                 (dispatch_float_bits_rs1),
    .io_float_bits_rm                  (dispatch_float_bits_rm),
    .io_float_bits_inst                (dispatch_float_bits_inst),
    .io_float_bits_pc                  (dispatch_float_bits_pc),
    .io_float_bits_scalar_rd           (dispatch_float_bits_scalar_rd),
    .io_float_bits_scalar_rs1          (dispatch_float_bits_scalar_rs1),
    .io_float_bits_float_rs1           (dispatch_float_bits_float_rs1),
    .io_float_bits_rd                  (dispatch_float_bits_rd),
    .io_float_bits_uses_rs3            (dispatch_float_bits_uses_rs3),
    .io_float_bits_uses_rs2            (dispatch_float_bits_uses_rs2),
    .io_csrFrm                         (csr_float_out_frm),
    .io_fbusPortAddr                   (dispatch_fbusPortAddr),
    .io_retirement_buffer_nSpace       (retirement_buffer_nSpace),
    .io_retirement_buffer_empty        (retirement_buffer_empty),
    .io_retirement_buffer_trap_pending (retirement_buffer_trapPending | flush_q),
    .io_single_step                    (csr_dm_single_step | csr_dm_dcsr_step),
    .io_branch_0                       (dispatch_branch_0),
    .io_branch_1                       (dispatch_branch_1),
    .io_branch_2                       (dispatch_branch_2),
    .io_branch_3                       (dispatch_branch_3),
    .io_jump_0                         (dispatch_jump_0),
    .io_jump_1                         (dispatch_jump_1),
    .io_jump_2                         (dispatch_jump_2),
    .io_jump_3                         (dispatch_jump_3)
  );

  // ──── 整数操作数和执行 ────

  Regfile regfile (
    .clock                    (clock),
    .reset                    (reset),

    // readAddr
    .io_readAddr_0_valid      (dispatch_rs1Read_0_valid),
    .io_readAddr_0_addr       (dispatch_rs1Read_0_addr),
    .io_readAddr_1_valid      (dispatch_rs2Read_0_valid),
    .io_readAddr_1_addr       (dispatch_rs2Read_0_addr),
    .io_readAddr_2_valid      (dispatch_rs1Read_1_valid),
    .io_readAddr_2_addr       (dispatch_rs1Read_1_addr),
    .io_readAddr_3_valid      (dispatch_rs2Read_1_valid),
    .io_readAddr_3_addr       (dispatch_rs2Read_1_addr),
    .io_readAddr_4_valid      (dispatch_rs1Read_2_valid),
    .io_readAddr_4_addr       (dispatch_rs1Read_2_addr),
    .io_readAddr_5_valid      (dispatch_rs2Read_2_valid),
    .io_readAddr_5_addr       (dispatch_rs2Read_2_addr),
    .io_readAddr_6_valid      (dispatch_rs1Read_3_valid),
    .io_readAddr_6_addr       (dispatch_rs1Read_3_addr),
    .io_readAddr_7_valid      (dispatch_rs2Read_3_valid),
    .io_readAddr_7_addr       (dispatch_rs2Read_3_addr),

    // readSet
    .io_readSet_0_valid       (dispatch_rs1Set_0_valid),
    .io_readSet_0_value       (dispatch_rs1Set_0_value),
    .io_readSet_1_valid       (dispatch_rs2Set_0_valid),
    .io_readSet_1_value       (dispatch_rs2Set_0_value),
    .io_readSet_2_valid       (dispatch_rs1Set_1_valid),
    .io_readSet_2_value       (dispatch_rs1Set_1_value),
    .io_readSet_3_valid       (dispatch_rs2Set_1_valid),
    .io_readSet_3_value       (dispatch_rs2Set_1_value),
    .io_readSet_4_valid       (dispatch_rs1Set_2_valid),
    .io_readSet_4_value       (dispatch_rs1Set_2_value),
    .io_readSet_5_valid       (dispatch_rs2Set_2_valid),
    .io_readSet_5_value       (dispatch_rs2Set_2_value),
    .io_readSet_6_valid       (dispatch_rs1Set_3_valid),
    .io_readSet_6_value       (dispatch_rs1Set_3_value),
    .io_readSet_7_valid       (dispatch_rs2Set_3_valid),
    .io_readSet_7_value       (dispatch_rs2Set_3_value),

    // writeAddr
    .io_writeAddr_0_valid     (dispatch_rdMark_0_valid),
    .io_writeAddr_0_addr      (dispatch_rdMark_0_addr),
    .io_writeAddr_1_valid     (dispatch_rdMark_1_valid),
    .io_writeAddr_1_addr      (dispatch_rdMark_1_addr),
    .io_writeAddr_2_valid     (dispatch_rdMark_2_valid),
    .io_writeAddr_2_addr      (dispatch_rdMark_2_addr),
    .io_writeAddr_3_valid     (dispatch_rdMark_3_valid),
    .io_writeAddr_3_addr      (dispatch_rdMark_3_addr),
    .io_busAddr_0_immed       (dispatch_busRead_0_immed),
    .io_busAddr_1_immed       (dispatch_busRead_1_immed),
    .io_busAddr_2_immed       (dispatch_busRead_2_immed),
    .io_busAddr_3_immed       (dispatch_busRead_3_immed),
    .io_target_0_data         (regfile_target_0_data),
    .io_target_1_data         (regfile_target_1_data),
    .io_target_2_data         (regfile_target_2_data),
    .io_target_3_data         (regfile_target_3_data),

    // busPort
    .io_busPort_addr_0        (regfile_busPort_addr_0),
    .io_busPort_addr_1        (regfile_busPort_addr_1),
    .io_busPort_addr_2        (regfile_busPort_addr_2),
    .io_busPort_addr_3        (regfile_busPort_addr_3),
    .io_busPort_data_0        (regfile_busPort_data_0),
    .io_busPort_data_1        (regfile_busPort_data_1),
    .io_busPort_data_2        (regfile_busPort_data_2),
    .io_busPort_data_3        (regfile_busPort_data_3),
    .io_debugBusPort_idx      (io_dm_scalar_rs_idx),
    .io_debugBusPort_data     (io_dm_scalar_rs_data),
    .io_debugWriteValid       (io_dm_scalar_rd_valid),

    // readData
    .io_readData_0_valid      (regfile_readData_0_valid),
    .io_readData_0_data       (regfile_readData_0_data),
    .io_readData_1_valid      (regfile_readData_1_valid),
    .io_readData_1_data       (regfile_readData_1_data),
    .io_readData_2_valid      (regfile_readData_2_valid),
    .io_readData_2_data       (regfile_readData_2_data),
    .io_readData_3_valid      (regfile_readData_3_valid),
    .io_readData_3_data       (regfile_readData_3_data),
    .io_readData_4_valid      (regfile_readData_4_valid),
    .io_readData_4_data       (regfile_readData_4_data),
    .io_readData_5_valid      (regfile_readData_5_valid),
    .io_readData_5_data       (regfile_readData_5_data),
    .io_readData_6_valid      (regfile_readData_6_valid),
    .io_readData_6_data       (regfile_readData_6_data),
    .io_readData_7_valid      (regfile_readData_7_valid),
    .io_readData_7_data       (regfile_readData_7_data),

    // writeData
    .io_writeData_0_valid     (wb0_valid),
    .io_writeData_0_bits_addr (wb0_addr),
    .io_writeData_0_bits_data (wb0_data),
    .io_writeData_1_valid     (wb1_valid),
    .io_writeData_1_bits_addr (wb1_addr),
    .io_writeData_1_bits_data (wb1_data),
    .io_writeData_2_valid     (wb2_valid),
    .io_writeData_2_bits_addr (wb2_addr),
    .io_writeData_2_bits_data (wb2_data),
    .io_writeData_3_valid     (wb3_valid),
    .io_writeData_3_bits_addr (wb3_addr),
    .io_writeData_3_bits_data (wb3_data),
    .io_writeData_4_valid     (arb_out_valid),
    .io_writeData_4_bits_addr (arb_out_bits_addr),
    .io_writeData_4_bits_data (arb_out_bits_data),
    .io_writeData_5_valid     (lsu_rd_valid),
    .io_writeData_5_bits_addr (lsu_rd_bits_addr),
    .io_writeData_5_bits_data (lsu_rd_bits_data),
    .io_writeMask_1_valid     (bru_0_taken_valid),
    .io_writeMask_2_valid     (kill_lane2),
    .io_writeMask_3_valid     (kill_lane2 | bru_2_taken_valid),
    .io_writeMask_5_valid     (lsu_fault_valid),
    .io_pipelineFlush         (retirement_buffer_trapRetired),
    .io_scoreboard_regd       (regfile_scoreboard_regd),
    .io_scoreboard_comb       (regfile_scoreboard_comb)
  );

  Alu alu_0 (
    .clock            (clock),
    .reset            (reset),
    .io_req_valid     (dispatch_alu_0_valid),
    .io_req_bits_addr (dispatch_alu_0_bits_addr),
    .io_req_bits_op   (dispatch_alu_0_bits_op),
    .io_rs1_valid     (regfile_readData_0_valid),
    .io_rs1_data      (regfile_readData_0_data),
    .io_rs2_valid     (regfile_readData_1_valid),
    .io_rs2_data      (regfile_readData_1_data),
    .io_rd_valid      (alu_0_rd_valid),
    .io_rd_bits_addr  (alu_0_rd_bits_addr),
    .io_rd_bits_data  (alu_0_rd_bits_data)
  );

  Alu alu_1 (
    .clock            (clock),
    .reset            (reset),
    .io_req_valid     (dispatch_alu_1_valid),
    .io_req_bits_addr (dispatch_alu_1_bits_addr),
    .io_req_bits_op   (dispatch_alu_1_bits_op),
    .io_rs1_valid     (regfile_readData_2_valid),
    .io_rs1_data      (regfile_readData_2_data),
    .io_rs2_valid     (regfile_readData_3_valid),
    .io_rs2_data      (regfile_readData_3_data),
    .io_rd_valid      (alu_1_rd_valid),
    .io_rd_bits_addr  (alu_1_rd_bits_addr),
    .io_rd_bits_data  (alu_1_rd_bits_data)
  );

  Alu alu_2 (
    .clock            (clock),
    .reset            (reset),
    .io_req_valid     (dispatch_alu_2_valid),
    .io_req_bits_addr (dispatch_alu_2_bits_addr),
    .io_req_bits_op   (dispatch_alu_2_bits_op),
    .io_rs1_valid     (regfile_readData_4_valid),
    .io_rs1_data      (regfile_readData_4_data),
    .io_rs2_valid     (regfile_readData_5_valid),
    .io_rs2_data      (regfile_readData_5_data),
    .io_rd_valid      (alu_2_rd_valid),
    .io_rd_bits_addr  (alu_2_rd_bits_addr),
    .io_rd_bits_data  (alu_2_rd_bits_data)
  );

  Alu alu_3 (
    .clock            (clock),
    .reset            (reset),
    .io_req_valid     (dispatch_alu_3_valid),
    .io_req_bits_addr (dispatch_alu_3_bits_addr),
    .io_req_bits_op   (dispatch_alu_3_bits_op),
    .io_rs1_valid     (regfile_readData_6_valid),
    .io_rs1_data      (regfile_readData_6_data),
    .io_rs2_valid     (regfile_readData_7_valid),
    .io_rs2_data      (regfile_readData_7_data),
    .io_rd_valid      (alu_3_rd_valid),
    .io_rd_bits_addr  (alu_3_rd_bits_addr),
    .io_rd_bits_data  (alu_3_rd_bits_data)
  );

  Bru bru_0 (
    .clock                        (clock),
    .reset                        (reset),

    // req
    .io_req_valid                 (dispatch_bru_0_valid),
    .io_req_bits_fwd              (dispatch_bru_0_bits_fwd),
    .io_req_bits_op               (dispatch_bru_0_bits_op),
    .io_req_bits_pc               (dispatch_bru_0_bits_pc),
    .io_req_bits_target           (dispatch_bru_0_bits_target),
    .io_req_bits_link             (dispatch_bru_0_bits_link),

    // csr
    .io_csr_in_mode_valid         (bru_0_csr_in_mode_valid),
    .io_csr_in_mcause_valid       (bru_0_csr_in_mcause_valid),
    .io_csr_in_mcause_bits        (bru_0_csr_in_mcause_bits),
    .io_csr_in_mepc_valid         (bru_0_csr_in_mepc_valid),
    .io_csr_in_mepc_bits          (bru_0_csr_in_mepc_bits),
    .io_csr_in_mtval_valid        (bru_0_csr_in_mtval_valid),
    .io_csr_in_mtval_bits         (bru_0_csr_in_mtval_bits),
    .io_csr_in_halt               (bru_0_csr_in_halt),
    .io_csr_in_fault              (bru_0_csr_in_fault),
    .io_csr_in_wfi                (bru_0_csr_in_wfi),
    .io_csr_out_mepc              (csr_bru_out_mepc),
    .io_csr_out_mtvec             (csr_bru_out_mtvec),
    .io_csr_out_interrupt         (csr_bru_out_interrupt),
    .io_csr_out_interrupt_cause   (csr_bru_out_interrupt_cause),
    .io_rs1_valid                 (regfile_readData_0_valid),
    .io_rs1_data                  (regfile_readData_0_data),
    .io_rs2_valid                 (regfile_readData_1_valid),
    .io_rs2_data                  (regfile_readData_1_data),
    .io_rd_valid                  (bru_0_rd_valid),
    .io_rd_bits_addr              (bru_0_rd_bits_addr),
    .io_rd_bits_data              (bru_0_rd_bits_data),
    .io_taken_valid               (bru_0_taken_valid),
    .io_taken_bits                (bru_0_taken_bits),
    .io_actually_taken            (bru_0_actually_taken),
    .io_real_target               (bru_0_real_target),
    .io_target_data               (regfile_target_0_data),
    .io_interlock                 (bru_0_interlock),
    .io_bxx_fault_valid           (bru_0_bxx_fault_valid),
    .io_bxx_fault_bits_mepc       (bru_0_bxx_fault_bits_mepc),
    .io_bxx_fault_bits_mtval      (bru_0_bxx_fault_bits_mtval),
    .io_fault_manager_valid       (fault_manager_out_valid),
    .io_fault_manager_bits_mepc   (fault_manager_out_bits_mepc),
    .io_fault_manager_bits_mtval  (fault_manager_out_bits_mtval),
    .io_fault_manager_bits_mcause (fault_manager_out_bits_mcause)
  );

  Bru_1 bru_1 (
    .clock              (clock),
    .reset              (reset),

    // req
    .io_req_valid       (dispatch_bru_1_valid),
    .io_req_bits_fwd    (dispatch_bru_1_bits_fwd),
    .io_req_bits_op     (dispatch_bru_1_bits_op),
    .io_req_bits_pc     (dispatch_bru_1_bits_pc),
    .io_req_bits_target (dispatch_bru_1_bits_target),
    .io_req_bits_link   (dispatch_bru_1_bits_link),
    .io_rs1_valid       (regfile_readData_2_valid),
    .io_rs1_data        (regfile_readData_2_data),
    .io_rs2_valid       (regfile_readData_3_valid),
    .io_rs2_data        (regfile_readData_3_data),
    .io_rd_valid        (bru_1_rd_valid),
    .io_rd_bits_addr    (bru_1_rd_bits_addr),
    .io_rd_bits_data    (bru_1_rd_bits_data),
    .io_taken_valid     (bru_1_taken_valid),
    .io_taken_bits      (bru_1_taken_bits),
    .io_target_data     (regfile_target_1_data)
  );

  Bru_1 bru_2 (
    .clock              (clock),
    .reset              (reset),

    // req
    .io_req_valid       (dispatch_bru_2_valid),
    .io_req_bits_fwd    (dispatch_bru_2_bits_fwd),
    .io_req_bits_op     (dispatch_bru_2_bits_op),
    .io_req_bits_pc     (dispatch_bru_2_bits_pc),
    .io_req_bits_target (dispatch_bru_2_bits_target),
    .io_req_bits_link   (dispatch_bru_2_bits_link),
    .io_rs1_valid       (regfile_readData_4_valid),
    .io_rs1_data        (regfile_readData_4_data),
    .io_rs2_valid       (regfile_readData_5_valid),
    .io_rs2_data        (regfile_readData_5_data),
    .io_rd_valid        (bru_2_rd_valid),
    .io_rd_bits_addr    (bru_2_rd_bits_addr),
    .io_rd_bits_data    (bru_2_rd_bits_data),
    .io_taken_valid     (bru_2_taken_valid),
    .io_taken_bits      (bru_2_taken_bits),
    .io_target_data     (regfile_target_2_data)
  );

  Bru_1 bru_3 (
    .clock              (clock),
    .reset              (reset),

    // req
    .io_req_valid       (dispatch_bru_3_valid),
    .io_req_bits_fwd    (dispatch_bru_3_bits_fwd),
    .io_req_bits_op     (dispatch_bru_3_bits_op),
    .io_req_bits_pc     (dispatch_bru_3_bits_pc),
    .io_req_bits_target (dispatch_bru_3_bits_target),
    .io_req_bits_link   (dispatch_bru_3_bits_link),
    .io_rs1_valid       (regfile_readData_6_valid),
    .io_rs1_data        (regfile_readData_6_data),
    .io_rs2_valid       (regfile_readData_7_valid),
    .io_rs2_data        (regfile_readData_7_data),
    .io_rd_valid        (bru_3_rd_valid),
    .io_rd_bits_addr    (bru_3_rd_bits_addr),
    .io_rd_bits_data    (bru_3_rd_bits_data),
    .io_taken_valid     (bru_3_taken_valid),
    .io_taken_bits      (bru_3_taken_bits),
    .io_target_data     (regfile_target_3_data)
  );

  Mlu mlu (
    .clock              (clock),
    .reset              (reset),

    // req
    .io_req_0_valid     (dispatch_mlu_0_valid),
    .io_req_0_bits_addr (dispatch_mlu_0_bits_addr),
    .io_req_0_bits_op   (dispatch_mlu_0_bits_op),
    .io_req_1_ready     (mlu_req_1_ready),
    .io_req_1_valid     (dispatch_mlu_1_valid),
    .io_req_1_bits_addr (dispatch_mlu_1_bits_addr),
    .io_req_1_bits_op   (dispatch_mlu_1_bits_op),
    .io_req_2_ready     (mlu_req_2_ready),
    .io_req_2_valid     (dispatch_mlu_2_valid),
    .io_req_2_bits_addr (dispatch_mlu_2_bits_addr),
    .io_req_2_bits_op   (dispatch_mlu_2_bits_op),
    .io_req_3_ready     (mlu_req_3_ready),
    .io_req_3_valid     (dispatch_mlu_3_valid),
    .io_req_3_bits_addr (dispatch_mlu_3_bits_addr),
    .io_req_3_bits_op   (dispatch_mlu_3_bits_op),

    // rs1
    .io_rs1_0_valid     (regfile_readData_0_valid),
    .io_rs1_0_data      (regfile_readData_0_data),
    .io_rs1_1_valid     (regfile_readData_2_valid),
    .io_rs1_1_data      (regfile_readData_2_data),
    .io_rs1_2_valid     (regfile_readData_4_valid),
    .io_rs1_2_data      (regfile_readData_4_data),
    .io_rs1_3_valid     (regfile_readData_6_valid),
    .io_rs1_3_data      (regfile_readData_6_data),

    // rs2
    .io_rs2_0_valid     (regfile_readData_1_valid),
    .io_rs2_0_data      (regfile_readData_1_data),
    .io_rs2_1_valid     (regfile_readData_3_valid),
    .io_rs2_1_data      (regfile_readData_3_data),
    .io_rs2_2_valid     (regfile_readData_5_valid),
    .io_rs2_2_data      (regfile_readData_5_data),
    .io_rs2_3_valid     (regfile_readData_7_valid),
    .io_rs2_3_data      (regfile_readData_7_data),
    .io_rd_valid        (mlu_rd_valid),
    .io_rd_bits_addr    (mlu_rd_bits_addr),
    .io_rd_bits_data    (mlu_rd_bits_data)
  );

  Dvu dvu (
    .clock            (clock),
    .reset            (reset),
    .io_req_ready     (dvu_req_ready),
    .io_req_valid     (dispatch_dvu_0_valid),
    .io_req_bits_addr (dispatch_dvu_0_bits_addr),
    .io_req_bits_op   (dispatch_dvu_0_bits_op),
    .io_rs1_data      (regfile_readData_0_data),
    .io_rs2_data      (regfile_readData_1_data),
    .io_rd_ready      (arb_in_1_ready),
    .io_rd_valid      (dvu_rd_valid),
    .io_rd_bits_addr  (dvu_rd_bits_addr),
    .io_rd_bits_data  (dvu_rd_bits_data)
  );

  // ──── 浮点操作数和执行 ────

  FRegfile fRegfile (
    .clock                          (clock),
    .reset                          (reset),

    // read
    .io_read_ports_0_valid
      (io_dm_float_rs_valid | floatCore_read_ports_0_valid),
    .io_read_ports_0_addr
      (io_dm_float_rs_valid
         ? io_dm_float_rs_addr
         : floatCore_read_ports_0_valid ? floatCore_read_ports_0_addr : 5'h0),
    .io_read_ports_0_data_mantissa  (fRegfile_read_ports_0_data_mantissa),
    .io_read_ports_0_data_exponent  (fRegfile_read_ports_0_data_exponent),
    .io_read_ports_0_data_sign      (fRegfile_read_ports_0_data_sign),
    .io_read_ports_1_valid          (floatCore_read_ports_1_valid),
    .io_read_ports_1_addr           (floatCore_read_ports_1_addr),
    .io_read_ports_1_data_mantissa  (fRegfile_read_ports_1_data_mantissa),
    .io_read_ports_1_data_exponent  (fRegfile_read_ports_1_data_exponent),
    .io_read_ports_1_data_sign      (fRegfile_read_ports_1_data_sign),
    .io_read_ports_2_valid          (floatCore_read_ports_2_valid),
    .io_read_ports_2_addr           (floatCore_read_ports_2_addr),
    .io_read_ports_2_data_mantissa  (fRegfile_read_ports_2_data_mantissa),
    .io_read_ports_2_data_exponent  (fRegfile_read_ports_2_data_exponent),
    .io_read_ports_2_data_sign      (fRegfile_read_ports_2_data_sign),
    .io_read_ports_3_valid          (dispatch_frs1Read_0_valid),
    .io_read_ports_3_addr           (dispatch_frs1Read_0_addr),
    .io_read_ports_3_data_mantissa  (fRegfile_read_ports_3_data_mantissa),
    .io_read_ports_3_data_exponent  (fRegfile_read_ports_3_data_exponent),
    .io_read_ports_3_data_sign      (fRegfile_read_ports_3_data_sign),

    // write
    .io_write_ports_0_valid         (fp0_valid),
    .io_write_ports_0_addr          (fp0_addr),
    .io_write_ports_0_data_mantissa (fp0_mantissa),
    .io_write_ports_0_data_exponent (fp0_exponent),
    .io_write_ports_0_data_sign     (fp0_sign),
    .io_write_ports_1_valid         (fp1_valid),
    .io_write_ports_1_addr          (fp1_addr),
    .io_write_ports_1_data_mantissa (fp1_mantissa),
    .io_write_ports_1_data_exponent (fp1_exponent),
    .io_write_ports_1_data_sign     (fp1_sign),
    .io_dm_write_valid              (io_dm_float_rd_valid),
    .io_pipelineFlush               (retirement_buffer_trapRetired),
    .io_scoreboard_set
      (dispatch_rdMark_flt_valid ? 32'h1 << dispatch_rdMark_flt_addr : 32'h0),
    .io_scoreboard                  (fRegfile_scoreboard),
    .io_busPort_data_0              (fRegfile_busPort_data_0),
    .io_busPortAddr                 (dispatch_fbusPortAddr)
  );

  FloatCore floatCore (
    .clock                          (clock),
    .reset                          (reset),

    // inst
    .io_inst_ready                  (floatCore_inst_ready),
    .io_inst_valid                  (dispatch_float_valid),
    .io_inst_bits_opcode            (dispatch_float_bits_opcode),
    .io_inst_bits_funct5            (dispatch_float_bits_funct5),
    .io_inst_bits_src_fmt           (dispatch_float_bits_src_fmt),
    .io_inst_bits_dst_fmt           (dispatch_float_bits_dst_fmt),
    .io_inst_bits_rs3               (dispatch_float_bits_rs3),
    .io_inst_bits_rs2               (dispatch_float_bits_rs2),
    .io_inst_bits_rs1               (dispatch_float_bits_rs1),
    .io_inst_bits_rm                (dispatch_float_bits_rm),
    .io_inst_bits_inst              (dispatch_float_bits_inst),
    .io_inst_bits_pc                (dispatch_float_bits_pc),
    .io_inst_bits_scalar_rd         (dispatch_float_bits_scalar_rd),
    .io_inst_bits_scalar_rs1        (dispatch_float_bits_scalar_rs1),
    .io_inst_bits_float_rs1         (dispatch_float_bits_float_rs1),
    .io_inst_bits_rd                (dispatch_float_bits_rd),
    .io_inst_bits_uses_rs3          (dispatch_float_bits_uses_rs3),
    .io_inst_bits_uses_rs2          (dispatch_float_bits_uses_rs2),

    // read
    .io_read_ports_0_valid          (floatCore_read_ports_0_valid),
    .io_read_ports_0_addr           (floatCore_read_ports_0_addr),
    .io_read_ports_0_data_mantissa  (fRegfile_read_ports_0_data_mantissa),
    .io_read_ports_0_data_exponent  (fRegfile_read_ports_0_data_exponent),
    .io_read_ports_0_data_sign      (fRegfile_read_ports_0_data_sign),
    .io_read_ports_1_valid          (floatCore_read_ports_1_valid),
    .io_read_ports_1_addr           (floatCore_read_ports_1_addr),
    .io_read_ports_1_data_mantissa  (fRegfile_read_ports_1_data_mantissa),
    .io_read_ports_1_data_exponent  (fRegfile_read_ports_1_data_exponent),
    .io_read_ports_1_data_sign      (fRegfile_read_ports_1_data_sign),
    .io_read_ports_2_valid          (floatCore_read_ports_2_valid),
    .io_read_ports_2_addr           (floatCore_read_ports_2_addr),
    .io_read_ports_2_data_mantissa  (fRegfile_read_ports_2_data_mantissa),
    .io_read_ports_2_data_exponent  (fRegfile_read_ports_2_data_exponent),
    .io_read_ports_2_data_sign      (fRegfile_read_ports_2_data_sign),

    // write
    .io_write_ports_0_valid         (floatCore_write_ports_0_valid),
    .io_write_ports_0_addr          (floatCore_write_ports_0_addr),
    .io_write_ports_0_data_mantissa (floatCore_write_ports_0_data_mantissa),
    .io_write_ports_0_data_exponent (floatCore_write_ports_0_data_exponent),
    .io_write_ports_0_data_sign     (floatCore_write_ports_0_data_sign),
    .io_write_ports_1_valid         (floatCore_write_ports_1_valid),
    .io_write_ports_1_addr          (floatCore_write_ports_1_addr),
    .io_write_ports_1_data_mantissa (floatCore_write_ports_1_data_mantissa),
    .io_write_ports_1_data_exponent (floatCore_write_ports_1_data_exponent),
    .io_write_ports_1_data_sign     (floatCore_write_ports_1_data_sign),
    .io_rs1_data                    (regfile_readData_0_data),
    .io_scalar_rd_ready             (arb_in_3_ready),
    .io_scalar_rd_valid             (floatCore_scalar_rd_valid),
    .io_scalar_rd_bits_addr         (floatCore_scalar_rd_bits_addr),
    .io_scalar_rd_bits_data         (floatCore_scalar_rd_bits_data),
    .io_csr_in_fflags_valid         (floatCore_csr_in_fflags_valid),
    .io_csr_in_fflags_bits          (floatCore_csr_in_fflags_bits),
    .io_csr_out_frm                 (csr_float_out_frm),
    .io_lsu_rd_valid                (lsu_rd_flt_valid),
    .io_lsu_rd_bits_addr            (lsu_rd_flt_bits_addr),
    .io_lsu_rd_bits_data            (lsu_rd_flt_bits_data)
  );

  // ──── 访存与慢速写回 ────

  LsuV3 lsu (
    .clock                                (clock),
    .reset                                (reset),

    // req
    .io_req_0_ready                       (lsu_req_0_ready),
    .io_req_0_valid                       (dispatch_lsu_0_valid),
    .io_req_0_bits_store                  (dispatch_lsu_0_bits_store),
    .io_req_0_bits_addr                   (dispatch_lsu_0_bits_addr),
    .io_req_0_bits_op                     (dispatch_lsu_0_bits_op),
    .io_req_0_bits_pc                     (dispatch_lsu_0_bits_pc),
    .io_req_0_bits_elemWidth              (dispatch_lsu_0_bits_elemWidth),
    .io_req_0_bits_nfields                (dispatch_lsu_0_bits_nfields),
    .io_req_0_bits_bit24To20              (dispatch_lsu_0_bits_bit24To20),
    .io_req_0_bits_vm                     (dispatch_lsu_0_bits_vm),
    .io_req_1_ready                       (lsu_req_1_ready),
    .io_req_1_valid                       (dispatch_lsu_1_valid),
    .io_req_1_bits_store                  (dispatch_lsu_1_bits_store),
    .io_req_1_bits_addr                   (dispatch_lsu_1_bits_addr),
    .io_req_1_bits_op                     (dispatch_lsu_1_bits_op),
    .io_req_1_bits_pc                     (dispatch_lsu_1_bits_pc),
    .io_req_1_bits_elemWidth              (dispatch_lsu_1_bits_elemWidth),
    .io_req_1_bits_nfields                (dispatch_lsu_1_bits_nfields),
    .io_req_1_bits_bit24To20              (dispatch_lsu_1_bits_bit24To20),
    .io_req_1_bits_vm                     (dispatch_lsu_1_bits_vm),
    .io_req_1_bits_vstartCleared          (dispatch_lsu_1_bits_vstartCleared),
    .io_req_2_ready                       (lsu_req_2_ready),
    .io_req_2_valid                       (dispatch_lsu_2_valid),
    .io_req_2_bits_store                  (dispatch_lsu_2_bits_store),
    .io_req_2_bits_addr                   (dispatch_lsu_2_bits_addr),
    .io_req_2_bits_op                     (dispatch_lsu_2_bits_op),
    .io_req_2_bits_pc                     (dispatch_lsu_2_bits_pc),
    .io_req_2_bits_elemWidth              (dispatch_lsu_2_bits_elemWidth),
    .io_req_2_bits_nfields                (dispatch_lsu_2_bits_nfields),
    .io_req_2_bits_bit24To20              (dispatch_lsu_2_bits_bit24To20),
    .io_req_2_bits_vm                     (dispatch_lsu_2_bits_vm),
    .io_req_2_bits_vstartCleared          (dispatch_lsu_2_bits_vstartCleared),
    .io_req_3_ready                       (lsu_req_3_ready),
    .io_req_3_valid                       (dispatch_lsu_3_valid),
    .io_req_3_bits_store                  (dispatch_lsu_3_bits_store),
    .io_req_3_bits_addr                   (dispatch_lsu_3_bits_addr),
    .io_req_3_bits_op                     (dispatch_lsu_3_bits_op),
    .io_req_3_bits_pc                     (dispatch_lsu_3_bits_pc),
    .io_req_3_bits_elemWidth              (dispatch_lsu_3_bits_elemWidth),
    .io_req_3_bits_nfields                (dispatch_lsu_3_bits_nfields),
    .io_req_3_bits_bit24To20              (dispatch_lsu_3_bits_bit24To20),
    .io_req_3_bits_vm                     (dispatch_lsu_3_bits_vm),
    .io_req_3_bits_vstartCleared          (dispatch_lsu_3_bits_vstartCleared),

    // busPort
    .io_busPort_addr_0                    (regfile_busPort_addr_0),
    .io_busPort_addr_1                    (regfile_busPort_addr_1),
    .io_busPort_addr_2                    (regfile_busPort_addr_2),
    .io_busPort_addr_3                    (regfile_busPort_addr_3),
    .io_busPort_data_0                    (regfile_busPort_data_0),
    .io_busPort_data_1                    (regfile_busPort_data_1),
    .io_busPort_data_2                    (regfile_busPort_data_2),
    .io_busPort_data_3                    (regfile_busPort_data_3),
    .io_busPort_flt_data_0                (fRegfile_busPort_data_0),

    // rd
    .io_rd_valid                          (lsu_rd_valid),
    .io_rd_bits_addr                      (lsu_rd_bits_addr),
    .io_rd_bits_data                      (lsu_rd_bits_data),
    .io_rd_flt_valid                      (lsu_rd_flt_valid),
    .io_rd_flt_bits_addr                  (lsu_rd_flt_bits_addr),
    .io_rd_flt_bits_data                  (lsu_rd_flt_bits_data),

    // tlul
    .io_tlul_a_ready                      (io_tlul_lsu_a_ready),
    .io_tlul_a_valid                      (lsu_tlul_a_valid),
    .io_tlul_a_bits_opcode                (lsu_tlul_a_bits_opcode),
    .io_tlul_a_bits_size                  (io_tlul_lsu_a_bits_size),
    .io_tlul_a_bits_source                (io_tlul_lsu_a_bits_source),
    .io_tlul_a_bits_address               (lsu_tlul_a_bits_address),
    .io_tlul_a_bits_mask                  (io_tlul_lsu_a_bits_mask),
    .io_tlul_a_bits_data                  (lsu_tlul_a_bits_data),
    .io_tlul_d_valid                      (io_tlul_lsu_d_valid),
    .io_tlul_d_bits_source                (io_tlul_lsu_d_bits_source),
    .io_tlul_d_bits_data                  (io_tlul_lsu_d_bits_data),
    .io_tlul_d_bits_error                 (io_tlul_lsu_d_bits_error),

    // rvv2lsu
    .io_rvv2lsu_0_ready                   (io_rvvcore_rvv2lsu_0_ready),
    .io_rvv2lsu_0_valid                   (io_rvvcore_rvv2lsu_0_valid),
    .io_rvv2lsu_0_bits_idx_valid          (io_rvvcore_rvv2lsu_0_bits_idx_valid),
    .io_rvv2lsu_0_bits_idx_bits_data      (io_rvvcore_rvv2lsu_0_bits_idx_bits_data),
    .io_rvv2lsu_0_bits_vregfile_valid     (io_rvvcore_rvv2lsu_0_bits_vregfile_valid),
    .io_rvv2lsu_0_bits_vregfile_bits_data (io_rvvcore_rvv2lsu_0_bits_vregfile_bits_data),
    .io_rvv2lsu_0_bits_mask_valid         (io_rvvcore_rvv2lsu_0_bits_mask_valid),
    .io_rvv2lsu_0_bits_mask_bits          (io_rvvcore_rvv2lsu_0_bits_mask_bits),

    // lsu2rvv
    .io_lsu2rvv_0_ready                   (io_rvvcore_lsu2rvv_0_ready),
    .io_lsu2rvv_0_valid                   (io_rvvcore_lsu2rvv_0_valid),
    .io_lsu2rvv_0_bits_addr               (io_rvvcore_lsu2rvv_0_bits_addr),
    .io_lsu2rvv_0_bits_data               (io_rvvcore_lsu2rvv_0_bits_data),
    .io_lsu2rvv_0_bits_last               (io_rvvcore_lsu2rvv_0_bits_last),
    .io_lsu2rvv_0_bits_ff_tail_index      (io_rvvcore_lsu2rvv_0_bits_ff_tail_index),

    // rvvState
    .io_rvvState_bits_vl                  (io_rvvcore_configState_bits_vl),
    .io_rvvState_bits_vstart              (io_rvvcore_configState_bits_vstart),
    .io_rvvState_bits_sew                 (io_rvvcore_configState_bits_sew),
    .io_rvvState_bits_lmul                (io_rvvcore_configState_bits_lmul),
    .io_rvvState_bits_lmul_orig           (io_rvvcore_configState_bits_lmul_orig),
    .io_vme2lsu_ready                     (io_rvvcore_vme2lsu_ready),
    .io_vme2lsu_valid                     (io_rvvcore_vme2lsu_valid),
    .io_vme2lsu_bits_data                 (io_rvvcore_vme2lsu_bits_data),
    .io_lsu2vme_ready                     (io_rvvcore_lsu2vme_ready),
    .io_lsu2vme_valid                     (io_rvvcore_lsu2vme_valid),
    .io_lsu2vme_bits_data                 (io_rvvcore_lsu2vme_bits_data),
    .io_flush_valid                       (lsu_flush_valid),
    .io_flush_pcNext                      (lsu_flush_pcNext),
    .io_flush_ready                       (lsu_flush_valid),

    // fault
    .io_fault_valid                       (lsu_fault_valid),
    .io_fault_bits_write                  (lsu_fault_bits_write),
    .io_fault_bits_addr                   (lsu_fault_bits_addr),
    .io_fault_bits_epc                    (lsu_fault_bits_epc),
    .io_fault_bits_vstart_valid           (lsu_fault_bits_vstart_valid),
    .io_fault_bits_vstart_bits            (lsu_fault_bits_vstart_bits),
    .io_vlUpdate_valid                    (io_rvvcore_vl_update_valid),
    .io_vlUpdate_bits                     (io_rvvcore_vl_update_bits),
    .io_ffLoadActive                      (lsu_ffLoadActive),
    .io_queueCapacity                     (lsu_queueCapacity),
    .io_active                            (lsu_active),
    .io_storeComplete_valid               (lsu_storeComplete_valid),
    .io_storeComplete_bits                (lsu_storeComplete_bits),
    .io_pipelineFlush                     (retirement_buffer_trapRetired)
  );

  Arbiter5_RegfileWriteDataIO arb (

    // in
    .io_in_0_valid     (mlu_rd_valid),
    .io_in_0_bits_addr (mlu_rd_bits_addr),
    .io_in_0_bits_data (mlu_rd_bits_data),
    .io_in_1_ready     (arb_in_1_ready),
    .io_in_1_valid     (dvu_rd_valid),
    .io_in_1_bits_addr (dvu_rd_bits_addr),
    .io_in_1_bits_data (dvu_rd_bits_data),
    .io_in_2_ready     (io_rvvcore_async_rd_ready),
    .io_in_2_valid     (io_rvvcore_async_rd_valid),
    .io_in_2_bits_addr (io_rvvcore_async_rd_bits_addr),
    .io_in_2_bits_data (io_rvvcore_async_rd_bits_data),
    .io_in_3_ready     (arb_in_3_ready),
    .io_in_3_valid     (floatCore_scalar_rd_valid),
    .io_in_3_bits_addr (floatCore_scalar_rd_bits_addr),
    .io_in_3_bits_data (floatCore_scalar_rd_bits_data),
    .io_in_4_ready     (io_dm_scalar_rd_ready),
    .io_in_4_valid     (io_dm_scalar_rd_valid),
    .io_in_4_bits_addr (io_dm_scalar_rd_bits_addr),
    .io_in_4_bits_data (io_dm_scalar_rd_bits_data),
    .io_out_valid      (arb_out_valid),
    .io_out_bits_addr  (arb_out_bits_addr),
    .io_out_bits_data  (arb_out_bits_data)
  );

  // ──── CSR 与异常 ────

  Arbiter2_CsrCmd csrReqArbiter (

    // in
    .io_in_0_valid      (dispatch_csr_valid),
    .io_in_0_bits_addr  (dispatch_csr_bits_addr),
    .io_in_0_bits_index (dispatch_csr_bits_index),
    .io_in_0_bits_rs1   (dispatch_csr_bits_rs1),
    .io_in_0_bits_op    (dispatch_csr_bits_op),
    .io_in_1_valid      (io_dm_csr_valid),
    .io_in_1_bits_addr  (io_dm_csr_bits_addr),
    .io_in_1_bits_index (io_dm_csr_bits_index),
    .io_in_1_bits_rs1   (io_dm_csr_bits_rs1),
    .io_in_1_bits_op    (io_dm_csr_bits_op),

    // out
    .io_out_valid       (csrReqArbiter_out_valid),
    .io_out_bits_addr   (csrReqArbiter_out_bits_addr),
    .io_out_bits_index  (csrReqArbiter_out_bits_index),
    .io_out_bits_rs1    (csrReqArbiter_out_bits_rs1),
    .io_out_bits_op     (csrReqArbiter_out_bits_op)
  );

  Csr csr (
    .clock                      (clock),
    .reset                      (reset),

    // csr
    .io_csr_in_value_12         (fetch_pc),
    .io_csr_out_value_0         (io_csr_out_value_0),
    .io_csr_out_value_1         (io_csr_out_value_1),
    .io_csr_out_value_2         (io_csr_out_value_2),
    .io_csr_out_value_3         (io_csr_out_value_3),
    .io_csr_out_value_4         (csr_csr_out_value_4),
    .io_csr_out_value_5         (io_csr_out_value_5),
    .io_csr_out_value_6         (io_csr_out_value_6),
    .io_csr_out_value_7         (io_csr_out_value_7),
    .io_csr_out_value_8         (io_csr_out_value_8),

    // req
    .io_req_valid               (csrReqArbiter_out_valid),
    .io_req_bits_addr           (csrReqArbiter_out_bits_addr),
    .io_req_bits_index          (csrReqArbiter_out_bits_index),
    .io_req_bits_rs1            (csrReqArbiter_out_bits_rs1),
    .io_req_bits_op             (csrReqArbiter_out_bits_op),
    .io_rs1_valid               (~issued_csr | regfile_readData_0_valid),
    .io_rs1_data
      (issued_csr ? regfile_readData_0_data : io_dm_csr_rs1),
    .io_rd_valid                (csr_rd_valid),
    .io_rd_bits_addr            (csr_rd_bits_addr),
    .io_rd_bits_data            (csr_rd_bits_data),

    // bru
    .io_bru_in_mode_valid       (bru_0_csr_in_mode_valid),
    .io_bru_in_mcause_valid     (bru_0_csr_in_mcause_valid),
    .io_bru_in_mcause_bits      (bru_0_csr_in_mcause_bits),
    .io_bru_in_mepc_valid       (bru_0_csr_in_mepc_valid),
    .io_bru_in_mepc_bits        (bru_0_csr_in_mepc_bits),
    .io_bru_in_mtval_valid      (bru_0_csr_in_mtval_valid),
    .io_bru_in_mtval_bits       (bru_0_csr_in_mtval_bits),
    .io_bru_in_halt             (bru_0_csr_in_halt),
    .io_bru_in_fault            (bru_0_csr_in_fault),
    .io_bru_in_wfi              (bru_0_csr_in_wfi),
    .io_bru_out_mepc            (csr_bru_out_mepc),
    .io_bru_out_mtvec           (csr_bru_out_mtvec),
    .io_bru_out_interrupt       (csr_bru_out_interrupt),
    .io_bru_out_interrupt_cause (csr_bru_out_interrupt_cause),
    .io_float_in_fflags_valid   (floatCore_csr_in_fflags_valid),
    .io_float_in_fflags_bits    (floatCore_csr_in_fflags_bits),
    .io_float_out_frm           (csr_float_out_frm),

    // rvv
    .io_rvv_vstart              (io_rvvcore_csr_vstart),
    .io_rvv_vl                  (io_rvvcore_configState_bits_vl),
    .io_rvv_vtype
      ({io_rvvcore_configState_bits_vill,
        22'h0,
        io_rvvcore_configState_bits_altfmt,
        io_rvvcore_configState_bits_ma,
        io_rvvcore_configState_bits_ta,
        io_rvvcore_configState_bits_sew,
        io_rvvcore_configState_bits_lmul_orig}),
    .io_rvv_vxrm                (io_rvvcore_csr_vxrm),
    .io_rvv_vxsat               (io_rvvcore_csr_vxsat),
    .io_rvv_mtype               (io_rvvcore_configState_bits_mtype),
    .io_rvv_fflags_valid        (io_rvvcore_csr_fflags_valid),
    .io_rvv_fflags_bits         (io_rvvcore_csr_fflags_bits),
    .io_rvv_vstart_write_valid  (csr_rvv_vstart_write_valid),
    .io_rvv_vstart_write_bits   (csr_rvv_vstart_write_bits),
    .io_rvv_vxrm_write_valid    (io_rvvcore_csr_vxrm_write_valid),
    .io_rvv_vxrm_write_bits     (io_rvvcore_csr_vxrm_write_bits),
    .io_rvv_vxsat_write_valid   (io_rvvcore_csr_vxsat_write_valid),
    .io_rvv_vxsat_write_bits    (io_rvvcore_csr_vxsat_write_bits),
    .io_rvv_frm                 (io_rvvcore_csr_frm),
    .io_float_dirty
      (fp0_valid | fp1_valid),

    // rvv
    .io_rvv_dirty
      (io_rvvcore_rd_rob2rt_o_0_valid | io_rvvcore_rd_rob2rt_o_1_valid
       | io_rvvcore_rd_rob2rt_o_2_valid | io_rvvcore_rd_rob2rt_o_3_valid
       | io_rvvcore_rd_rob2rt_o_4_valid | io_rvvcore_rd_rob2rt_o_5_valid
       | io_rvvcore_rd_0_valid | io_rvvcore_rd_1_valid | io_rvvcore_rd_2_valid
       | io_rvvcore_rd_3_valid),
    .io_vme_discard             (matrix_discard & ~suppress_matrix),
    .io_vme_ms_dirty            (matrix_ms_dirty & ~suppress_matrix),
    .io_vme_vs_dirty            (matrix_vs_dirty & ~suppress_matrix),
    .io_vme_fp_dirty            (matrix_fp_dirty & ~suppress_matrix),
    .io_mstatus_ms              (csr_mstatus_ms),
    .io_counters_nRetired       (retirement_buffer_nRetired),
    .io_halted                  (csr_halted),
    .io_fault                   (io_fault),
    .io_wfi                     (csr_wfi),
    .io_irq                     (io_irq),

    // dm
    .io_dm_debug_req            (io_dm_debug_req | step_request),
    .io_dm_resume_req           (io_dm_resume_req),
    .io_dm_debug_mode           (csr_dm_debug_mode),
    .io_dm_entering_debug_mode  (csr_dm_entering_debug_mode),
    .io_dm_single_step          (csr_dm_single_step),
    .io_dm_dcsr_step            (csr_dm_dcsr_step),
    .io_dm_current_pc           (fetch_inst_lanes_0_bits_addr),
    .io_dm_next_pc
      (bru_0_actually_taken
         ? bru_0_real_target
         : fetch_inst_lanes_0_bits_addr),
    .io_dm_debug_pc_valid       (csr_dm_debug_pc_valid),
    .io_dm_debug_pc_bits        (csr_dm_debug_pc_bits),
    .io_timer_irq               (io_timer_irq),
    .io_software_irq            (io_software_irq),
    .io_trace_valid             (csr_trace_valid),
    .io_trace_addr              (csr_trace_addr),
    .io_trace_data              (csr_trace_data)
  );

  FaultManager fault_manager (

    // in
    .io_in_fault_0_csr                    (dispatch_csrFault_0),
    .io_in_fault_0_jal                    (dispatch_jalFault_0),
    .io_in_fault_0_jalr                   (dispatch_jalrFault_0),
    .io_in_fault_0_undef                  (dispatch_undefFault_0),
    .io_in_fault_0_rvv                    (dispatch_rvvFault_0),
    .io_in_fault_1_jal                    (dispatch_jalFault_1),
    .io_in_fault_1_jalr                   (dispatch_jalrFault_1),
    .io_in_fault_2_jal                    (dispatch_jalFault_2),
    .io_in_fault_2_jalr                   (dispatch_jalrFault_2),
    .io_in_fault_3_jal                    (dispatch_jalFault_3),
    .io_in_fault_3_jalr                   (dispatch_jalrFault_3),
    .io_in_pc_0_pc                        (fetch_inst_lanes_0_bits_addr),
    .io_in_pc_1_pc                        (fetch_inst_lanes_1_bits_addr),
    .io_in_pc_2_pc                        (fetch_inst_lanes_2_bits_addr),
    .io_in_pc_3_pc                        (fetch_inst_lanes_3_bits_addr),
    .io_in_memory_fault_valid             (lsu_fault_valid),
    .io_in_memory_fault_bits_write        (lsu_fault_bits_write),
    .io_in_memory_fault_bits_addr         (lsu_fault_bits_addr),
    .io_in_memory_fault_bits_epc          (lsu_fault_bits_epc),
    .io_in_memory_fault_bits_vstart_valid (lsu_fault_bits_vstart_valid),
    .io_in_memory_fault_bits_vstart_bits  (lsu_fault_bits_vstart_bits),
    .io_in_rvv_fault_valid                (io_rvvcore_trap_valid),
    .io_in_rvv_fault_bits_mepc            (io_rvvcore_trap_bits_pc),
    .io_in_rvv_fault_bits_mtval
      ({io_rvvcore_trap_bits_bits,
        io_rvvcore_trap_bits_opcode == (2'h2)
          ? {1'h1,
             io_rvvcore_trap_bits_opcode == 2'h2
               & io_rvvcore_trap_bits_bits[24:19] == 6'h3c & io_rvvcore_trap_bits_bits[18]
               & (io_rvvcore_trap_bits_bits[7:5] == 3'h0
                  | io_rvvcore_trap_bits_bits[7:5] == 3'h1),
             5'h17}
          : {1'h0,
             io_rvvcore_trap_bits_opcode == (2'h1)
               ? 6'h27
               : {3'h0, {3{io_rvvcore_trap_bits_opcode == 2'h0}}}}}),
    .io_in_rvv_fault_bits_rob_tag         (io_rvvcore_trap_bits_rob_tag),
    .io_in_undef_0_inst                   (fetch_inst_lanes_0_bits_inst),
    .io_in_undef_1_inst                   (fetch_inst_lanes_1_bits_inst),
    .io_in_undef_2_inst                   (fetch_inst_lanes_2_bits_inst),
    .io_in_undef_3_inst                   (fetch_inst_lanes_3_bits_inst),
    .io_in_jal_0_target                   (dispatch_bruTarget_0),
    .io_in_jal_1_target                   (dispatch_bruTarget_1),
    .io_in_jal_2_target                   (dispatch_bruTarget_2),
    .io_in_jal_3_target                   (dispatch_bruTarget_3),
    .io_in_jalr_0_target                  (regfile_target_0_data),
    .io_in_jalr_1_target                  (regfile_target_1_data),
    .io_in_jalr_2_target                  (regfile_target_2_data),
    .io_in_jalr_3_target                  (regfile_target_3_data),
    .io_in_fetchFault_valid
      (fetch_fault_valid & ~redirect & regfile_scoreboard_regd == 32'h0
       & fRegfile_scoreboard == 32'h0 & io_rvvcore_rvv_idle & ~lsu_active
       & ~(fetch_inst_lanes_0_valid | fetch_inst_lanes_1_valid
           | fetch_inst_lanes_2_valid | fetch_inst_lanes_3_valid)),
    .io_in_fetchFault_bits                (fetch_fault_bits),

    // out
    .io_out_valid                         (fault_manager_out_valid),
    .io_out_bits_mepc                     (fault_manager_out_bits_mepc),
    .io_out_bits_mtval                    (fault_manager_out_bits_mtval),
    .io_out_bits_mcause                   (fault_manager_out_bits_mcause),
    .io_out_bits_decode                   (fault_manager_out_bits_decode),
    .io_out_bits_is_rvv                   (fault_manager_out_bits_is_rvv),
    .io_out_bits_rob_tag                  (fault_manager_out_bits_rob_tag),
    .io_out_bits_vstart_valid             (fault_manager_out_bits_vstart_valid),
    .io_out_bits_vstart_bits              (fault_manager_out_bits_vstart_bits)
  );

  // ──── 顺序退休 ────
`ifdef M4_RVVI
  wire           retirement_buffer_debug_inst_0_valid;
  wire [31:0]    retirement_buffer_debug_inst_0_bits_pc;
  wire [31:0]    retirement_buffer_debug_inst_0_bits_inst;
  wire [6:0]     retirement_buffer_debug_inst_0_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_data;
  wire           retirement_buffer_debug_inst_0_bits_vecWrites_0_valid;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_vecWrites_0_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_0_bits_vecWrites_0_bits_idx;
  wire           retirement_buffer_debug_inst_0_bits_vecWrites_1_valid;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_vecWrites_1_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_0_bits_vecWrites_1_bits_idx;
  wire           retirement_buffer_debug_inst_0_bits_vecWrites_2_valid;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_vecWrites_2_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_0_bits_vecWrites_2_bits_idx;
  wire           retirement_buffer_debug_inst_0_bits_vecWrites_3_valid;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_vecWrites_3_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_0_bits_vecWrites_3_bits_idx;
  wire           retirement_buffer_debug_inst_0_bits_vecWrites_4_valid;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_vecWrites_4_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_0_bits_vecWrites_4_bits_idx;
  wire           retirement_buffer_debug_inst_0_bits_vecWrites_5_valid;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_vecWrites_5_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_0_bits_vecWrites_5_bits_idx;
  wire           retirement_buffer_debug_inst_0_bits_vecWrites_6_valid;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_vecWrites_6_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_0_bits_vecWrites_6_bits_idx;
  wire           retirement_buffer_debug_inst_0_bits_vecWrites_7_valid;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_vecWrites_7_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_0_bits_vecWrites_7_bits_idx;
  wire           retirement_buffer_debug_inst_0_bits_tileWrites_0_valid;
  wire [3:0]     retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_15;
  wire           retirement_buffer_debug_inst_0_bits_tileWrites_1_valid;
  wire [3:0]     retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_15;
  wire           retirement_buffer_debug_inst_0_bits_tileWrites_2_valid;
  wire [3:0]     retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_15;
  wire           retirement_buffer_debug_inst_0_bits_tileWrites_3_valid;
  wire [3:0]     retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_15;
  wire           retirement_buffer_debug_inst_0_bits_mtype_valid;
  wire [31:0]    retirement_buffer_debug_inst_0_bits_mtype_bits;
  wire           retirement_buffer_debug_inst_0_bits_trap;
  wire           retirement_buffer_debug_inst_1_valid;
  wire [31:0]    retirement_buffer_debug_inst_1_bits_pc;
  wire [31:0]    retirement_buffer_debug_inst_1_bits_inst;
  wire [6:0]     retirement_buffer_debug_inst_1_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_data;
  wire           retirement_buffer_debug_inst_1_bits_vecWrites_0_valid;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_vecWrites_0_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_1_bits_vecWrites_0_bits_idx;
  wire           retirement_buffer_debug_inst_1_bits_vecWrites_1_valid;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_vecWrites_1_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_1_bits_vecWrites_1_bits_idx;
  wire           retirement_buffer_debug_inst_1_bits_vecWrites_2_valid;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_vecWrites_2_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_1_bits_vecWrites_2_bits_idx;
  wire           retirement_buffer_debug_inst_1_bits_vecWrites_3_valid;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_vecWrites_3_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_1_bits_vecWrites_3_bits_idx;
  wire           retirement_buffer_debug_inst_1_bits_vecWrites_4_valid;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_vecWrites_4_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_1_bits_vecWrites_4_bits_idx;
  wire           retirement_buffer_debug_inst_1_bits_vecWrites_5_valid;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_vecWrites_5_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_1_bits_vecWrites_5_bits_idx;
  wire           retirement_buffer_debug_inst_1_bits_vecWrites_6_valid;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_vecWrites_6_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_1_bits_vecWrites_6_bits_idx;
  wire           retirement_buffer_debug_inst_1_bits_vecWrites_7_valid;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_vecWrites_7_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_1_bits_vecWrites_7_bits_idx;
  wire           retirement_buffer_debug_inst_1_bits_tileWrites_0_valid;
  wire [3:0]     retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_15;
  wire           retirement_buffer_debug_inst_1_bits_tileWrites_1_valid;
  wire [3:0]     retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_15;
  wire           retirement_buffer_debug_inst_1_bits_tileWrites_2_valid;
  wire [3:0]     retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_15;
  wire           retirement_buffer_debug_inst_1_bits_tileWrites_3_valid;
  wire [3:0]     retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_15;
  wire           retirement_buffer_debug_inst_1_bits_mtype_valid;
  wire [31:0]    retirement_buffer_debug_inst_1_bits_mtype_bits;
  wire           retirement_buffer_debug_inst_1_bits_trap;
  wire           retirement_buffer_debug_inst_2_valid;
  wire [31:0]    retirement_buffer_debug_inst_2_bits_pc;
  wire [31:0]    retirement_buffer_debug_inst_2_bits_inst;
  wire [6:0]     retirement_buffer_debug_inst_2_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_data;
  wire           retirement_buffer_debug_inst_2_bits_vecWrites_0_valid;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_vecWrites_0_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_2_bits_vecWrites_0_bits_idx;
  wire           retirement_buffer_debug_inst_2_bits_vecWrites_1_valid;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_vecWrites_1_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_2_bits_vecWrites_1_bits_idx;
  wire           retirement_buffer_debug_inst_2_bits_vecWrites_2_valid;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_vecWrites_2_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_2_bits_vecWrites_2_bits_idx;
  wire           retirement_buffer_debug_inst_2_bits_vecWrites_3_valid;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_vecWrites_3_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_2_bits_vecWrites_3_bits_idx;
  wire           retirement_buffer_debug_inst_2_bits_vecWrites_4_valid;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_vecWrites_4_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_2_bits_vecWrites_4_bits_idx;
  wire           retirement_buffer_debug_inst_2_bits_vecWrites_5_valid;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_vecWrites_5_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_2_bits_vecWrites_5_bits_idx;
  wire           retirement_buffer_debug_inst_2_bits_vecWrites_6_valid;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_vecWrites_6_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_2_bits_vecWrites_6_bits_idx;
  wire           retirement_buffer_debug_inst_2_bits_vecWrites_7_valid;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_vecWrites_7_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_2_bits_vecWrites_7_bits_idx;
  wire           retirement_buffer_debug_inst_2_bits_tileWrites_0_valid;
  wire [3:0]     retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_15;
  wire           retirement_buffer_debug_inst_2_bits_tileWrites_1_valid;
  wire [3:0]     retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_15;
  wire           retirement_buffer_debug_inst_2_bits_tileWrites_2_valid;
  wire [3:0]     retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_15;
  wire           retirement_buffer_debug_inst_2_bits_tileWrites_3_valid;
  wire [3:0]     retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_15;
  wire           retirement_buffer_debug_inst_2_bits_mtype_valid;
  wire [31:0]    retirement_buffer_debug_inst_2_bits_mtype_bits;
  wire           retirement_buffer_debug_inst_2_bits_trap;
  wire           retirement_buffer_debug_inst_3_valid;
  wire [31:0]    retirement_buffer_debug_inst_3_bits_pc;
  wire [31:0]    retirement_buffer_debug_inst_3_bits_inst;
  wire [6:0]     retirement_buffer_debug_inst_3_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_data;
  wire           retirement_buffer_debug_inst_3_bits_vecWrites_0_valid;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_vecWrites_0_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_3_bits_vecWrites_0_bits_idx;
  wire           retirement_buffer_debug_inst_3_bits_vecWrites_1_valid;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_vecWrites_1_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_3_bits_vecWrites_1_bits_idx;
  wire           retirement_buffer_debug_inst_3_bits_vecWrites_2_valid;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_vecWrites_2_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_3_bits_vecWrites_2_bits_idx;
  wire           retirement_buffer_debug_inst_3_bits_vecWrites_3_valid;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_vecWrites_3_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_3_bits_vecWrites_3_bits_idx;
  wire           retirement_buffer_debug_inst_3_bits_vecWrites_4_valid;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_vecWrites_4_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_3_bits_vecWrites_4_bits_idx;
  wire           retirement_buffer_debug_inst_3_bits_vecWrites_5_valid;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_vecWrites_5_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_3_bits_vecWrites_5_bits_idx;
  wire           retirement_buffer_debug_inst_3_bits_vecWrites_6_valid;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_vecWrites_6_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_3_bits_vecWrites_6_bits_idx;
  wire           retirement_buffer_debug_inst_3_bits_vecWrites_7_valid;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_vecWrites_7_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_3_bits_vecWrites_7_bits_idx;
  wire           retirement_buffer_debug_inst_3_bits_tileWrites_0_valid;
  wire [3:0]     retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_15;
  wire           retirement_buffer_debug_inst_3_bits_tileWrites_1_valid;
  wire [3:0]     retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_15;
  wire           retirement_buffer_debug_inst_3_bits_tileWrites_2_valid;
  wire [3:0]     retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_15;
  wire           retirement_buffer_debug_inst_3_bits_tileWrites_3_valid;
  wire [3:0]     retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_15;
  wire           retirement_buffer_debug_inst_3_bits_mtype_valid;
  wire [31:0]    retirement_buffer_debug_inst_3_bits_mtype_bits;
  wire           retirement_buffer_debug_inst_3_bits_trap;
  wire           retirement_buffer_debug_inst_4_valid;
  wire [31:0]    retirement_buffer_debug_inst_4_bits_pc;
  wire [31:0]    retirement_buffer_debug_inst_4_bits_inst;
  wire [6:0]     retirement_buffer_debug_inst_4_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_data;
  wire           retirement_buffer_debug_inst_4_bits_vecWrites_0_valid;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_vecWrites_0_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_4_bits_vecWrites_0_bits_idx;
  wire           retirement_buffer_debug_inst_4_bits_vecWrites_1_valid;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_vecWrites_1_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_4_bits_vecWrites_1_bits_idx;
  wire           retirement_buffer_debug_inst_4_bits_vecWrites_2_valid;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_vecWrites_2_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_4_bits_vecWrites_2_bits_idx;
  wire           retirement_buffer_debug_inst_4_bits_vecWrites_3_valid;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_vecWrites_3_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_4_bits_vecWrites_3_bits_idx;
  wire           retirement_buffer_debug_inst_4_bits_vecWrites_4_valid;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_vecWrites_4_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_4_bits_vecWrites_4_bits_idx;
  wire           retirement_buffer_debug_inst_4_bits_vecWrites_5_valid;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_vecWrites_5_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_4_bits_vecWrites_5_bits_idx;
  wire           retirement_buffer_debug_inst_4_bits_vecWrites_6_valid;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_vecWrites_6_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_4_bits_vecWrites_6_bits_idx;
  wire           retirement_buffer_debug_inst_4_bits_vecWrites_7_valid;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_vecWrites_7_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_4_bits_vecWrites_7_bits_idx;
  wire           retirement_buffer_debug_inst_4_bits_tileWrites_0_valid;
  wire [3:0]     retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_15;
  wire           retirement_buffer_debug_inst_4_bits_tileWrites_1_valid;
  wire [3:0]     retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_15;
  wire           retirement_buffer_debug_inst_4_bits_tileWrites_2_valid;
  wire [3:0]     retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_15;
  wire           retirement_buffer_debug_inst_4_bits_tileWrites_3_valid;
  wire [3:0]     retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_15;
  wire           retirement_buffer_debug_inst_4_bits_mtype_valid;
  wire [31:0]    retirement_buffer_debug_inst_4_bits_mtype_bits;
  wire           retirement_buffer_debug_inst_4_bits_trap;
  wire           retirement_buffer_debug_inst_5_valid;
  wire [31:0]    retirement_buffer_debug_inst_5_bits_pc;
  wire [31:0]    retirement_buffer_debug_inst_5_bits_inst;
  wire [6:0]     retirement_buffer_debug_inst_5_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_data;
  wire           retirement_buffer_debug_inst_5_bits_vecWrites_0_valid;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_vecWrites_0_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_5_bits_vecWrites_0_bits_idx;
  wire           retirement_buffer_debug_inst_5_bits_vecWrites_1_valid;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_vecWrites_1_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_5_bits_vecWrites_1_bits_idx;
  wire           retirement_buffer_debug_inst_5_bits_vecWrites_2_valid;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_vecWrites_2_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_5_bits_vecWrites_2_bits_idx;
  wire           retirement_buffer_debug_inst_5_bits_vecWrites_3_valid;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_vecWrites_3_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_5_bits_vecWrites_3_bits_idx;
  wire           retirement_buffer_debug_inst_5_bits_vecWrites_4_valid;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_vecWrites_4_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_5_bits_vecWrites_4_bits_idx;
  wire           retirement_buffer_debug_inst_5_bits_vecWrites_5_valid;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_vecWrites_5_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_5_bits_vecWrites_5_bits_idx;
  wire           retirement_buffer_debug_inst_5_bits_vecWrites_6_valid;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_vecWrites_6_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_5_bits_vecWrites_6_bits_idx;
  wire           retirement_buffer_debug_inst_5_bits_vecWrites_7_valid;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_vecWrites_7_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_5_bits_vecWrites_7_bits_idx;
  wire           retirement_buffer_debug_inst_5_bits_tileWrites_0_valid;
  wire [3:0]     retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_15;
  wire           retirement_buffer_debug_inst_5_bits_tileWrites_1_valid;
  wire [3:0]     retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_15;
  wire           retirement_buffer_debug_inst_5_bits_tileWrites_2_valid;
  wire [3:0]     retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_15;
  wire           retirement_buffer_debug_inst_5_bits_tileWrites_3_valid;
  wire [3:0]     retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_15;
  wire           retirement_buffer_debug_inst_5_bits_mtype_valid;
  wire [31:0]    retirement_buffer_debug_inst_5_bits_mtype_bits;
  wire           retirement_buffer_debug_inst_5_bits_trap;
  wire           retirement_buffer_debug_inst_6_valid;
  wire [31:0]    retirement_buffer_debug_inst_6_bits_pc;
  wire [31:0]    retirement_buffer_debug_inst_6_bits_inst;
  wire [6:0]     retirement_buffer_debug_inst_6_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_data;
  wire           retirement_buffer_debug_inst_6_bits_vecWrites_0_valid;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_vecWrites_0_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_6_bits_vecWrites_0_bits_idx;
  wire           retirement_buffer_debug_inst_6_bits_vecWrites_1_valid;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_vecWrites_1_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_6_bits_vecWrites_1_bits_idx;
  wire           retirement_buffer_debug_inst_6_bits_vecWrites_2_valid;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_vecWrites_2_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_6_bits_vecWrites_2_bits_idx;
  wire           retirement_buffer_debug_inst_6_bits_vecWrites_3_valid;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_vecWrites_3_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_6_bits_vecWrites_3_bits_idx;
  wire           retirement_buffer_debug_inst_6_bits_vecWrites_4_valid;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_vecWrites_4_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_6_bits_vecWrites_4_bits_idx;
  wire           retirement_buffer_debug_inst_6_bits_vecWrites_5_valid;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_vecWrites_5_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_6_bits_vecWrites_5_bits_idx;
  wire           retirement_buffer_debug_inst_6_bits_vecWrites_6_valid;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_vecWrites_6_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_6_bits_vecWrites_6_bits_idx;
  wire           retirement_buffer_debug_inst_6_bits_vecWrites_7_valid;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_vecWrites_7_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_6_bits_vecWrites_7_bits_idx;
  wire           retirement_buffer_debug_inst_6_bits_tileWrites_0_valid;
  wire [3:0]     retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_15;
  wire           retirement_buffer_debug_inst_6_bits_tileWrites_1_valid;
  wire [3:0]     retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_15;
  wire           retirement_buffer_debug_inst_6_bits_tileWrites_2_valid;
  wire [3:0]     retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_15;
  wire           retirement_buffer_debug_inst_6_bits_tileWrites_3_valid;
  wire [3:0]     retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_15;
  wire           retirement_buffer_debug_inst_6_bits_mtype_valid;
  wire [31:0]    retirement_buffer_debug_inst_6_bits_mtype_bits;
  wire           retirement_buffer_debug_inst_6_bits_trap;
  wire           retirement_buffer_debug_inst_7_valid;
  wire [31:0]    retirement_buffer_debug_inst_7_bits_pc;
  wire [31:0]    retirement_buffer_debug_inst_7_bits_inst;
  wire [6:0]     retirement_buffer_debug_inst_7_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_data;
  wire           retirement_buffer_debug_inst_7_bits_vecWrites_0_valid;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_vecWrites_0_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_7_bits_vecWrites_0_bits_idx;
  wire           retirement_buffer_debug_inst_7_bits_vecWrites_1_valid;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_vecWrites_1_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_7_bits_vecWrites_1_bits_idx;
  wire           retirement_buffer_debug_inst_7_bits_vecWrites_2_valid;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_vecWrites_2_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_7_bits_vecWrites_2_bits_idx;
  wire           retirement_buffer_debug_inst_7_bits_vecWrites_3_valid;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_vecWrites_3_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_7_bits_vecWrites_3_bits_idx;
  wire           retirement_buffer_debug_inst_7_bits_vecWrites_4_valid;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_vecWrites_4_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_7_bits_vecWrites_4_bits_idx;
  wire           retirement_buffer_debug_inst_7_bits_vecWrites_5_valid;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_vecWrites_5_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_7_bits_vecWrites_5_bits_idx;
  wire           retirement_buffer_debug_inst_7_bits_vecWrites_6_valid;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_vecWrites_6_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_7_bits_vecWrites_6_bits_idx;
  wire           retirement_buffer_debug_inst_7_bits_vecWrites_7_valid;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_vecWrites_7_bits_data;
  wire [4:0]     retirement_buffer_debug_inst_7_bits_vecWrites_7_bits_idx;
  wire           retirement_buffer_debug_inst_7_bits_tileWrites_0_valid;
  wire [3:0]     retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_15;
  wire           retirement_buffer_debug_inst_7_bits_tileWrites_1_valid;
  wire [3:0]     retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_15;
  wire           retirement_buffer_debug_inst_7_bits_tileWrites_2_valid;
  wire [3:0]     retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_15;
  wire           retirement_buffer_debug_inst_7_bits_tileWrites_3_valid;
  wire [3:0]     retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_idx;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_0;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_1;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_2;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_3;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_4;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_5;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_6;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_7;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_8;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_9;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_10;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_11;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_12;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_13;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_14;
  wire [127:0]   retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_15;
  wire           retirement_buffer_debug_inst_7_bits_mtype_valid;
  wire [31:0]    retirement_buffer_debug_inst_7_bits_mtype_bits;
  wire           retirement_buffer_debug_inst_7_bits_trap;
`endif

  RetirementBuffer retirement_buffer (
    .clock                                          (clock),
    .reset                                          (reset),

    // inst
    .io_inst_0_ready                                (dispatch_inst_0_ready),
    .io_inst_0_valid                                (fetch_inst_lanes_0_valid),
    .io_inst_0_bits_addr                            (fetch_inst_lanes_0_bits_addr),
    .io_inst_0_bits_inst                            (fetch_inst_lanes_0_bits_inst),
    .io_inst_1_ready                                (dispatch_inst_1_ready),
    .io_inst_1_valid                                (fetch_inst_lanes_1_valid),
    .io_inst_1_bits_addr                            (fetch_inst_lanes_1_bits_addr),
    .io_inst_1_bits_inst                            (fetch_inst_lanes_1_bits_inst),
    .io_inst_2_ready                                (dispatch_inst_2_ready),
    .io_inst_2_valid                                (fetch_inst_lanes_2_valid),
    .io_inst_2_bits_addr                            (fetch_inst_lanes_2_bits_addr),
    .io_inst_2_bits_inst                            (fetch_inst_lanes_2_bits_inst),
    .io_inst_3_ready                                (dispatch_inst_3_ready),
    .io_inst_3_valid                                (fetch_inst_lanes_3_valid),
    .io_inst_3_bits_addr                            (fetch_inst_lanes_3_bits_addr),
    .io_inst_3_bits_inst                            (fetch_inst_lanes_3_bits_inst),
    .io_targets_0                                   (dispatch_bruTarget_0),
    .io_targets_1                                   (dispatch_bruTarget_1),
    .io_targets_2                                   (dispatch_bruTarget_2),
    .io_targets_3                                   (dispatch_bruTarget_3),
    .io_jalrTargets_0
      ({regfile_target_0_data[31:1], 1'h0}),
    .io_jalrTargets_1
      ({regfile_target_1_data[31:1], 1'h0}),
    .io_jalrTargets_2
      ({regfile_target_2_data[31:1], 1'h0}),
    .io_jalrTargets_3
      ({regfile_target_3_data[31:1], 1'h0}),
    .io_jump_0                                      (dispatch_jump_0),
    .io_jump_1                                      (dispatch_jump_1),
    .io_jump_2                                      (dispatch_jump_2),
    .io_jump_3                                      (dispatch_jump_3),
    .io_branch_0                                    (dispatch_branch_0),
    .io_branch_1                                    (dispatch_branch_1),
    .io_branch_2                                    (dispatch_branch_2),
    .io_branch_3                                    (dispatch_branch_3),
    .io_storeComplete_valid                         (lsu_storeComplete_valid),
    .io_storeComplete_bits                          (lsu_storeComplete_bits),

    // writeAddrScalar
    .io_writeAddrScalar_0_valid                     (dispatch_rdMark_0_valid),
    .io_writeAddrScalar_0_addr                      (dispatch_rdMark_0_addr),
    .io_writeAddrScalar_1_valid                     (dispatch_rdMark_1_valid),
    .io_writeAddrScalar_1_addr                      (dispatch_rdMark_1_addr),
    .io_writeAddrScalar_2_valid                     (dispatch_rdMark_2_valid),
    .io_writeAddrScalar_2_addr                      (dispatch_rdMark_2_addr),
    .io_writeAddrScalar_3_valid                     (dispatch_rdMark_3_valid),
    .io_writeAddrScalar_3_addr                      (dispatch_rdMark_3_addr),

    // writeDataScalar
    .io_writeDataScalar_0_valid                     (wb0_valid),
    .io_writeDataScalar_0_bits_addr                 (wb0_addr),
    .io_writeDataScalar_0_bits_data                 (wb0_data),
    .io_writeDataScalar_1_valid                     (wb1_valid),
    .io_writeDataScalar_1_bits_addr                 (wb1_addr),
    .io_writeDataScalar_1_bits_data                 (wb1_data),
    .io_writeDataScalar_2_valid                     (wb2_valid),
    .io_writeDataScalar_2_bits_addr                 (wb2_addr),
    .io_writeDataScalar_2_bits_data                 (wb2_data),
    .io_writeDataScalar_3_valid                     (wb3_valid),
    .io_writeDataScalar_3_bits_addr                 (wb3_addr),
    .io_writeDataScalar_3_bits_data                 (wb3_data),
    .io_writeDataScalar_4_valid                     (arb_out_valid),
    .io_writeDataScalar_4_bits_addr                 (arb_out_bits_addr),
    .io_writeDataScalar_4_bits_data                 (arb_out_bits_data),
    .io_writeDataScalar_5_valid                     (lsu_rd_valid),
    .io_writeDataScalar_5_bits_addr                 (lsu_rd_bits_addr),
    .io_writeDataScalar_5_bits_data                 (lsu_rd_bits_data),
    .io_writeAddrFloat_valid                        (dispatch_rdMark_flt_valid),
    .io_writeAddrFloat_addr                         (dispatch_rdMark_flt_addr),

    // writeDataFloat
    .io_writeDataFloat_0_valid                      (fp0_valid),
    .io_writeDataFloat_0_bits_addr                  (fp0_addr),
    .io_writeDataFloat_0_bits_data
      ({fp0_sign,
        fp0_exponent,
        fp0_mantissa}),
    .io_writeDataFloat_1_valid                      (fp1_valid),
    .io_writeDataFloat_1_bits_addr                  (fp1_addr),
    .io_writeDataFloat_1_bits_data
      ({fp1_sign,
        fp1_exponent,
        fp1_mantissa}),

    // writeAddrVector
    .io_writeAddrVector_0_valid                     (dispatch_rvvRdMark_0_valid),
    .io_writeAddrVector_0_addr                      (dispatch_rvvRdMark_0_addr),
    .io_writeAddrVector_1_valid                     (dispatch_rvvRdMark_1_valid),
    .io_writeAddrVector_1_addr                      (dispatch_rvvRdMark_1_addr),
    .io_writeAddrVector_2_valid                     (dispatch_rvvRdMark_2_valid),
    .io_writeAddrVector_2_addr                      (dispatch_rvvRdMark_2_addr),
    .io_writeAddrVector_3_valid                     (dispatch_rvvRdMark_3_valid),
    .io_writeAddrVector_3_addr                      (dispatch_rvvRdMark_3_addr),

    // writeDataVector
    .io_writeDataVector_0_valid                     (vector_valid[0]),
    .io_writeDataVector_0_bits_w_valid              (vector_w_valid[0]),
    .io_writeDataVector_0_bits_addr                 (vector_w_index[0]),
    .io_writeDataVector_0_bits_data                 (vector_w_data[0]),
    .io_writeDataVector_0_bits_last_uop_valid       (vector_last_uop_valid[0]),
    .io_writeDataVector_0_bits_rob_tag              (vector_rob_tag[0]),
    .io_writeDataVector_1_valid                     (vector_valid[1]),
    .io_writeDataVector_1_bits_w_valid              (vector_w_valid[1]),
    .io_writeDataVector_1_bits_addr                 (vector_w_index[1]),
    .io_writeDataVector_1_bits_data                 (vector_w_data[1]),
    .io_writeDataVector_1_bits_last_uop_valid       (vector_last_uop_valid[1]),
    .io_writeDataVector_1_bits_rob_tag              (vector_rob_tag[1]),
    .io_writeDataVector_2_valid                     (vector_valid[2]),
    .io_writeDataVector_2_bits_w_valid              (vector_w_valid[2]),
    .io_writeDataVector_2_bits_addr                 (vector_w_index[2]),
    .io_writeDataVector_2_bits_data                 (vector_w_data[2]),
    .io_writeDataVector_2_bits_last_uop_valid       (vector_last_uop_valid[2]),
    .io_writeDataVector_2_bits_rob_tag              (vector_rob_tag[2]),
    .io_writeDataVector_3_valid                     (vector_valid[3]),
    .io_writeDataVector_3_bits_w_valid              (vector_w_valid[3]),
    .io_writeDataVector_3_bits_addr                 (vector_w_index[3]),
    .io_writeDataVector_3_bits_data                 (vector_w_data[3]),
    .io_writeDataVector_3_bits_last_uop_valid       (vector_last_uop_valid[3]),
    .io_writeDataVector_3_bits_rob_tag              (vector_rob_tag[3]),
    .io_writeDataVector_4_valid                     (vector_valid[4]),
    .io_writeDataVector_4_bits_w_valid              (vector_w_valid[4]),
    .io_writeDataVector_4_bits_addr                 (vector_w_index[4]),
    .io_writeDataVector_4_bits_data                 (vector_w_data[4]),
    .io_writeDataVector_4_bits_last_uop_valid       (vector_last_uop_valid[4]),
    .io_writeDataVector_4_bits_rob_tag              (vector_rob_tag[4]),
    .io_writeDataVector_5_valid                     (vector_valid[5]),
    .io_writeDataVector_5_bits_w_valid              (vector_w_valid[5]),
    .io_writeDataVector_5_bits_addr                 (vector_w_index[5]),
    .io_writeDataVector_5_bits_data                 (vector_w_data[5]),
    .io_writeDataVector_5_bits_last_uop_valid       (vector_last_uop_valid[5]),
    .io_writeDataVector_5_bits_rob_tag              (vector_rob_tag[5]),
    .io_enqPtr                                      (retirement_buffer_enqPtr),

    // fault
    .io_fault_valid
      (bru_0_bxx_fault_valid
         ? bru_0_bxx_fault_valid
         : fault_manager_out_valid),
    .io_fault_bits_mepc
      (bru_0_bxx_fault_valid
         ? bru_0_bxx_fault_bits_mepc
         : fault_manager_out_bits_mepc),
    .io_fault_bits_mtval
      (bru_0_bxx_fault_valid
         ? bru_0_bxx_fault_bits_mtval
         : fault_manager_out_bits_mtval),
    .io_fault_bits_mcause
      (bru_0_bxx_fault_valid ? 32'h0 : fault_manager_out_bits_mcause),
    .io_fault_bits_decode
      (~bru_0_bxx_fault_valid & fault_manager_out_bits_decode),
    .io_fault_bits_is_rvv
      (~bru_0_bxx_fault_valid & fault_manager_out_bits_is_rvv),
    .io_fault_bits_rob_tag
      (bru_0_bxx_fault_valid ? 4'h0 : fault_manager_out_bits_rob_tag),
    .io_nSpace                                      (retirement_buffer_nSpace),
    .io_nRetired                                    (retirement_buffer_nRetired),
    .io_empty                                       (retirement_buffer_empty),
    .io_trapPending                                 (retirement_buffer_trapPending),
    .io_trapRetired                                 (retirement_buffer_trapRetired),
    .io_isVector_0                                  (dispatch_isVector_0),
    .io_isVector_1                                  (dispatch_isVector_1),
    .io_isVector_2                                  (dispatch_isVector_2),
    .io_isVector_3                                  (dispatch_isVector_3),
    .io_isTile_0                                    (dispatch_isTile_0),
    .io_isTile_1                                    (dispatch_isTile_1),
    .io_isTile_2                                    (dispatch_isTile_2),
    .io_isTile_3                                    (dispatch_isTile_3),
    .io_clearVstart                                 (io_rvvcore_clear_vstart),

    // writeDataTile
    .io_writeDataTile_valid                         (io_rvvcore_vmeRt_valid),
    .io_writeDataTile_bits_rob_tag                  (io_rvvcore_vmeRt_bits_rob_tag),
    .io_writeDataTile_bits_is_store                 (io_rvvcore_vmeRt_bits_is_store),
    .io_writeDataTile_bits_mask                     (io_rvvcore_vmeRt_bits_mask),
    .io_writeDataTile_bits_idx                      (io_rvvcore_vmeRt_bits_idx),
    .io_writeDataTile_bits_data_0_0                 (io_rvvcore_vmeRt_bits_data_0_0),
    .io_writeDataTile_bits_data_0_1                 (io_rvvcore_vmeRt_bits_data_0_1),
    .io_writeDataTile_bits_data_0_2                 (io_rvvcore_vmeRt_bits_data_0_2),
    .io_writeDataTile_bits_data_0_3                 (io_rvvcore_vmeRt_bits_data_0_3),
    .io_writeDataTile_bits_data_0_4                 (io_rvvcore_vmeRt_bits_data_0_4),
    .io_writeDataTile_bits_data_0_5                 (io_rvvcore_vmeRt_bits_data_0_5),
    .io_writeDataTile_bits_data_0_6                 (io_rvvcore_vmeRt_bits_data_0_6),
    .io_writeDataTile_bits_data_0_7                 (io_rvvcore_vmeRt_bits_data_0_7),
    .io_writeDataTile_bits_data_0_8                 (io_rvvcore_vmeRt_bits_data_0_8),
    .io_writeDataTile_bits_data_0_9                 (io_rvvcore_vmeRt_bits_data_0_9),
    .io_writeDataTile_bits_data_0_10                (io_rvvcore_vmeRt_bits_data_0_10),
    .io_writeDataTile_bits_data_0_11                (io_rvvcore_vmeRt_bits_data_0_11),
    .io_writeDataTile_bits_data_0_12                (io_rvvcore_vmeRt_bits_data_0_12),
    .io_writeDataTile_bits_data_0_13                (io_rvvcore_vmeRt_bits_data_0_13),
    .io_writeDataTile_bits_data_0_14                (io_rvvcore_vmeRt_bits_data_0_14),
    .io_writeDataTile_bits_data_0_15                (io_rvvcore_vmeRt_bits_data_0_15),
    .io_writeDataTile_bits_data_1_0                 (io_rvvcore_vmeRt_bits_data_1_0),
    .io_writeDataTile_bits_data_1_1                 (io_rvvcore_vmeRt_bits_data_1_1),
    .io_writeDataTile_bits_data_1_2                 (io_rvvcore_vmeRt_bits_data_1_2),
    .io_writeDataTile_bits_data_1_3                 (io_rvvcore_vmeRt_bits_data_1_3),
    .io_writeDataTile_bits_data_1_4                 (io_rvvcore_vmeRt_bits_data_1_4),
    .io_writeDataTile_bits_data_1_5                 (io_rvvcore_vmeRt_bits_data_1_5),
    .io_writeDataTile_bits_data_1_6                 (io_rvvcore_vmeRt_bits_data_1_6),
    .io_writeDataTile_bits_data_1_7                 (io_rvvcore_vmeRt_bits_data_1_7),
    .io_writeDataTile_bits_data_1_8                 (io_rvvcore_vmeRt_bits_data_1_8),
    .io_writeDataTile_bits_data_1_9                 (io_rvvcore_vmeRt_bits_data_1_9),
    .io_writeDataTile_bits_data_1_10                (io_rvvcore_vmeRt_bits_data_1_10),
    .io_writeDataTile_bits_data_1_11                (io_rvvcore_vmeRt_bits_data_1_11),
    .io_writeDataTile_bits_data_1_12                (io_rvvcore_vmeRt_bits_data_1_12),
    .io_writeDataTile_bits_data_1_13                (io_rvvcore_vmeRt_bits_data_1_13),
    .io_writeDataTile_bits_data_1_14                (io_rvvcore_vmeRt_bits_data_1_14),
    .io_writeDataTile_bits_data_1_15                (io_rvvcore_vmeRt_bits_data_1_15),
    .io_writeDataTile_bits_data_2_0                 (io_rvvcore_vmeRt_bits_data_2_0),
    .io_writeDataTile_bits_data_2_1                 (io_rvvcore_vmeRt_bits_data_2_1),
    .io_writeDataTile_bits_data_2_2                 (io_rvvcore_vmeRt_bits_data_2_2),
    .io_writeDataTile_bits_data_2_3                 (io_rvvcore_vmeRt_bits_data_2_3),
    .io_writeDataTile_bits_data_2_4                 (io_rvvcore_vmeRt_bits_data_2_4),
    .io_writeDataTile_bits_data_2_5                 (io_rvvcore_vmeRt_bits_data_2_5),
    .io_writeDataTile_bits_data_2_6                 (io_rvvcore_vmeRt_bits_data_2_6),
    .io_writeDataTile_bits_data_2_7                 (io_rvvcore_vmeRt_bits_data_2_7),
    .io_writeDataTile_bits_data_2_8                 (io_rvvcore_vmeRt_bits_data_2_8),
    .io_writeDataTile_bits_data_2_9                 (io_rvvcore_vmeRt_bits_data_2_9),
    .io_writeDataTile_bits_data_2_10                (io_rvvcore_vmeRt_bits_data_2_10),
    .io_writeDataTile_bits_data_2_11                (io_rvvcore_vmeRt_bits_data_2_11),
    .io_writeDataTile_bits_data_2_12                (io_rvvcore_vmeRt_bits_data_2_12),
    .io_writeDataTile_bits_data_2_13                (io_rvvcore_vmeRt_bits_data_2_13),
    .io_writeDataTile_bits_data_2_14                (io_rvvcore_vmeRt_bits_data_2_14),
    .io_writeDataTile_bits_data_2_15                (io_rvvcore_vmeRt_bits_data_2_15),
    .io_writeDataTile_bits_data_3_0                 (io_rvvcore_vmeRt_bits_data_3_0),
    .io_writeDataTile_bits_data_3_1                 (io_rvvcore_vmeRt_bits_data_3_1),
    .io_writeDataTile_bits_data_3_2                 (io_rvvcore_vmeRt_bits_data_3_2),
    .io_writeDataTile_bits_data_3_3                 (io_rvvcore_vmeRt_bits_data_3_3),
    .io_writeDataTile_bits_data_3_4                 (io_rvvcore_vmeRt_bits_data_3_4),
    .io_writeDataTile_bits_data_3_5                 (io_rvvcore_vmeRt_bits_data_3_5),
    .io_writeDataTile_bits_data_3_6                 (io_rvvcore_vmeRt_bits_data_3_6),
    .io_writeDataTile_bits_data_3_7                 (io_rvvcore_vmeRt_bits_data_3_7),
    .io_writeDataTile_bits_data_3_8                 (io_rvvcore_vmeRt_bits_data_3_8),
    .io_writeDataTile_bits_data_3_9                 (io_rvvcore_vmeRt_bits_data_3_9),
    .io_writeDataTile_bits_data_3_10                (io_rvvcore_vmeRt_bits_data_3_10),
    .io_writeDataTile_bits_data_3_11                (io_rvvcore_vmeRt_bits_data_3_11),
    .io_writeDataTile_bits_data_3_12                (io_rvvcore_vmeRt_bits_data_3_12),
    .io_writeDataTile_bits_data_3_13                (io_rvvcore_vmeRt_bits_data_3_13),
    .io_writeDataTile_bits_data_3_14                (io_rvvcore_vmeRt_bits_data_3_14),
    .io_writeDataTile_bits_data_3_15                (io_rvvcore_vmeRt_bits_data_3_15),

    // vmeMtypeWb
    .io_vmeMtypeWb_0_valid                          (io_rvvcore_vmeMtypeWb_0_valid),
    .io_vmeMtypeWb_0_bits_rob_tag
      (io_rvvcore_vmeMtypeWb_0_bits_rob_tag),
    .io_vmeMtypeWb_0_bits_data                      (io_rvvcore_vmeMtypeWb_0_bits_data),
    .io_vmeMtypeWb_1_valid                          (io_rvvcore_vmeMtypeWb_1_valid),
    .io_vmeMtypeWb_1_bits_rob_tag
      (io_rvvcore_vmeMtypeWb_1_bits_rob_tag),
    .io_vmeMtypeWb_1_bits_data                      (io_rvvcore_vmeMtypeWb_1_bits_data),
    .io_vmeMtypeWb_2_valid                          (io_rvvcore_vmeMtypeWb_2_valid),
    .io_vmeMtypeWb_2_bits_rob_tag
      (io_rvvcore_vmeMtypeWb_2_bits_rob_tag),
    .io_vmeMtypeWb_2_bits_data                      (io_rvvcore_vmeMtypeWb_2_bits_data),
    .io_vmeMtypeWb_3_valid                          (io_rvvcore_vmeMtypeWb_3_valid),
    .io_vmeMtypeWb_3_bits_rob_tag
      (io_rvvcore_vmeMtypeWb_3_bits_rob_tag),
    .io_vmeMtypeWb_3_bits_data                      (io_rvvcore_vmeMtypeWb_3_bits_data)
`ifdef M4_RVVI

    // debug
    ,.io_debug_inst_0_valid
      (retirement_buffer_debug_inst_0_valid),
    .io_debug_inst_0_bits_pc
      (retirement_buffer_debug_inst_0_bits_pc),
    .io_debug_inst_0_bits_inst
      (retirement_buffer_debug_inst_0_bits_inst),
    .io_debug_inst_0_bits_idx
      (retirement_buffer_debug_inst_0_bits_idx),
    .io_debug_inst_0_bits_data
      (retirement_buffer_debug_inst_0_bits_data),
    .io_debug_inst_0_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_0_valid),
    .io_debug_inst_0_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_0_bits_data),
    .io_debug_inst_0_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_0_bits_idx),
    .io_debug_inst_0_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_1_valid),
    .io_debug_inst_0_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_1_bits_data),
    .io_debug_inst_0_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_1_bits_idx),
    .io_debug_inst_0_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_2_valid),
    .io_debug_inst_0_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_2_bits_data),
    .io_debug_inst_0_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_2_bits_idx),
    .io_debug_inst_0_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_3_valid),
    .io_debug_inst_0_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_3_bits_data),
    .io_debug_inst_0_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_3_bits_idx),
    .io_debug_inst_0_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_4_valid),
    .io_debug_inst_0_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_4_bits_data),
    .io_debug_inst_0_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_4_bits_idx),
    .io_debug_inst_0_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_5_valid),
    .io_debug_inst_0_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_5_bits_data),
    .io_debug_inst_0_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_5_bits_idx),
    .io_debug_inst_0_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_6_valid),
    .io_debug_inst_0_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_6_bits_data),
    .io_debug_inst_0_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_6_bits_idx),
    .io_debug_inst_0_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_7_valid),
    .io_debug_inst_0_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_7_bits_data),
    .io_debug_inst_0_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_7_bits_idx),
    .io_debug_inst_0_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_valid),
    .io_debug_inst_0_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_idx),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_0),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_1),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_2),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_3),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_4),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_5),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_6),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_7),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_8),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_9),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_10),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_11),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_12),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_13),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_14),
    .io_debug_inst_0_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_15),
    .io_debug_inst_0_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_valid),
    .io_debug_inst_0_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_idx),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_0),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_1),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_2),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_3),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_4),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_5),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_6),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_7),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_8),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_9),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_10),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_11),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_12),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_13),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_14),
    .io_debug_inst_0_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_15),
    .io_debug_inst_0_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_valid),
    .io_debug_inst_0_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_idx),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_0),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_1),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_2),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_3),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_4),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_5),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_6),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_7),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_8),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_9),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_10),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_11),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_12),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_13),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_14),
    .io_debug_inst_0_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_15),
    .io_debug_inst_0_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_valid),
    .io_debug_inst_0_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_idx),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_0),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_1),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_2),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_3),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_4),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_5),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_6),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_7),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_8),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_9),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_10),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_11),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_12),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_13),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_14),
    .io_debug_inst_0_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_15),
    .io_debug_inst_0_bits_mtype_valid
      (retirement_buffer_debug_inst_0_bits_mtype_valid),
    .io_debug_inst_0_bits_mtype_bits
      (retirement_buffer_debug_inst_0_bits_mtype_bits),
    .io_debug_inst_0_bits_trap
      (retirement_buffer_debug_inst_0_bits_trap),
    .io_debug_inst_1_valid
      (retirement_buffer_debug_inst_1_valid),
    .io_debug_inst_1_bits_pc
      (retirement_buffer_debug_inst_1_bits_pc),
    .io_debug_inst_1_bits_inst
      (retirement_buffer_debug_inst_1_bits_inst),
    .io_debug_inst_1_bits_idx
      (retirement_buffer_debug_inst_1_bits_idx),
    .io_debug_inst_1_bits_data
      (retirement_buffer_debug_inst_1_bits_data),
    .io_debug_inst_1_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_0_valid),
    .io_debug_inst_1_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_0_bits_data),
    .io_debug_inst_1_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_0_bits_idx),
    .io_debug_inst_1_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_1_valid),
    .io_debug_inst_1_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_1_bits_data),
    .io_debug_inst_1_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_1_bits_idx),
    .io_debug_inst_1_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_2_valid),
    .io_debug_inst_1_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_2_bits_data),
    .io_debug_inst_1_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_2_bits_idx),
    .io_debug_inst_1_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_3_valid),
    .io_debug_inst_1_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_3_bits_data),
    .io_debug_inst_1_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_3_bits_idx),
    .io_debug_inst_1_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_4_valid),
    .io_debug_inst_1_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_4_bits_data),
    .io_debug_inst_1_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_4_bits_idx),
    .io_debug_inst_1_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_5_valid),
    .io_debug_inst_1_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_5_bits_data),
    .io_debug_inst_1_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_5_bits_idx),
    .io_debug_inst_1_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_6_valid),
    .io_debug_inst_1_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_6_bits_data),
    .io_debug_inst_1_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_6_bits_idx),
    .io_debug_inst_1_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_7_valid),
    .io_debug_inst_1_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_7_bits_data),
    .io_debug_inst_1_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_7_bits_idx),
    .io_debug_inst_1_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_valid),
    .io_debug_inst_1_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_idx),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_0),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_1),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_2),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_3),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_4),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_5),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_6),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_7),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_8),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_9),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_10),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_11),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_12),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_13),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_14),
    .io_debug_inst_1_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_15),
    .io_debug_inst_1_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_valid),
    .io_debug_inst_1_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_idx),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_0),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_1),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_2),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_3),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_4),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_5),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_6),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_7),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_8),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_9),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_10),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_11),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_12),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_13),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_14),
    .io_debug_inst_1_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_15),
    .io_debug_inst_1_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_valid),
    .io_debug_inst_1_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_idx),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_0),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_1),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_2),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_3),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_4),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_5),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_6),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_7),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_8),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_9),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_10),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_11),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_12),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_13),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_14),
    .io_debug_inst_1_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_15),
    .io_debug_inst_1_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_valid),
    .io_debug_inst_1_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_idx),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_0),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_1),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_2),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_3),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_4),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_5),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_6),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_7),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_8),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_9),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_10),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_11),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_12),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_13),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_14),
    .io_debug_inst_1_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_15),
    .io_debug_inst_1_bits_mtype_valid
      (retirement_buffer_debug_inst_1_bits_mtype_valid),
    .io_debug_inst_1_bits_mtype_bits
      (retirement_buffer_debug_inst_1_bits_mtype_bits),
    .io_debug_inst_1_bits_trap
      (retirement_buffer_debug_inst_1_bits_trap),
    .io_debug_inst_2_valid
      (retirement_buffer_debug_inst_2_valid),
    .io_debug_inst_2_bits_pc
      (retirement_buffer_debug_inst_2_bits_pc),
    .io_debug_inst_2_bits_inst
      (retirement_buffer_debug_inst_2_bits_inst),
    .io_debug_inst_2_bits_idx
      (retirement_buffer_debug_inst_2_bits_idx),
    .io_debug_inst_2_bits_data
      (retirement_buffer_debug_inst_2_bits_data),
    .io_debug_inst_2_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_0_valid),
    .io_debug_inst_2_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_0_bits_data),
    .io_debug_inst_2_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_0_bits_idx),
    .io_debug_inst_2_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_1_valid),
    .io_debug_inst_2_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_1_bits_data),
    .io_debug_inst_2_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_1_bits_idx),
    .io_debug_inst_2_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_2_valid),
    .io_debug_inst_2_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_2_bits_data),
    .io_debug_inst_2_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_2_bits_idx),
    .io_debug_inst_2_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_3_valid),
    .io_debug_inst_2_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_3_bits_data),
    .io_debug_inst_2_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_3_bits_idx),
    .io_debug_inst_2_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_4_valid),
    .io_debug_inst_2_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_4_bits_data),
    .io_debug_inst_2_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_4_bits_idx),
    .io_debug_inst_2_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_5_valid),
    .io_debug_inst_2_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_5_bits_data),
    .io_debug_inst_2_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_5_bits_idx),
    .io_debug_inst_2_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_6_valid),
    .io_debug_inst_2_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_6_bits_data),
    .io_debug_inst_2_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_6_bits_idx),
    .io_debug_inst_2_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_7_valid),
    .io_debug_inst_2_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_7_bits_data),
    .io_debug_inst_2_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_7_bits_idx),
    .io_debug_inst_2_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_valid),
    .io_debug_inst_2_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_idx),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_0),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_1),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_2),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_3),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_4),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_5),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_6),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_7),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_8),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_9),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_10),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_11),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_12),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_13),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_14),
    .io_debug_inst_2_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_15),
    .io_debug_inst_2_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_valid),
    .io_debug_inst_2_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_idx),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_0),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_1),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_2),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_3),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_4),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_5),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_6),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_7),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_8),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_9),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_10),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_11),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_12),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_13),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_14),
    .io_debug_inst_2_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_15),
    .io_debug_inst_2_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_valid),
    .io_debug_inst_2_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_idx),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_0),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_1),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_2),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_3),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_4),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_5),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_6),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_7),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_8),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_9),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_10),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_11),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_12),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_13),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_14),
    .io_debug_inst_2_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_15),
    .io_debug_inst_2_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_valid),
    .io_debug_inst_2_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_idx),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_0),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_1),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_2),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_3),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_4),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_5),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_6),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_7),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_8),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_9),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_10),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_11),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_12),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_13),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_14),
    .io_debug_inst_2_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_15),
    .io_debug_inst_2_bits_mtype_valid
      (retirement_buffer_debug_inst_2_bits_mtype_valid),
    .io_debug_inst_2_bits_mtype_bits
      (retirement_buffer_debug_inst_2_bits_mtype_bits),
    .io_debug_inst_2_bits_trap
      (retirement_buffer_debug_inst_2_bits_trap),
    .io_debug_inst_3_valid
      (retirement_buffer_debug_inst_3_valid),
    .io_debug_inst_3_bits_pc
      (retirement_buffer_debug_inst_3_bits_pc),
    .io_debug_inst_3_bits_inst
      (retirement_buffer_debug_inst_3_bits_inst),
    .io_debug_inst_3_bits_idx
      (retirement_buffer_debug_inst_3_bits_idx),
    .io_debug_inst_3_bits_data
      (retirement_buffer_debug_inst_3_bits_data),
    .io_debug_inst_3_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_0_valid),
    .io_debug_inst_3_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_0_bits_data),
    .io_debug_inst_3_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_0_bits_idx),
    .io_debug_inst_3_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_1_valid),
    .io_debug_inst_3_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_1_bits_data),
    .io_debug_inst_3_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_1_bits_idx),
    .io_debug_inst_3_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_2_valid),
    .io_debug_inst_3_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_2_bits_data),
    .io_debug_inst_3_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_2_bits_idx),
    .io_debug_inst_3_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_3_valid),
    .io_debug_inst_3_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_3_bits_data),
    .io_debug_inst_3_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_3_bits_idx),
    .io_debug_inst_3_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_4_valid),
    .io_debug_inst_3_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_4_bits_data),
    .io_debug_inst_3_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_4_bits_idx),
    .io_debug_inst_3_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_5_valid),
    .io_debug_inst_3_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_5_bits_data),
    .io_debug_inst_3_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_5_bits_idx),
    .io_debug_inst_3_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_6_valid),
    .io_debug_inst_3_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_6_bits_data),
    .io_debug_inst_3_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_6_bits_idx),
    .io_debug_inst_3_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_7_valid),
    .io_debug_inst_3_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_7_bits_data),
    .io_debug_inst_3_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_7_bits_idx),
    .io_debug_inst_3_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_valid),
    .io_debug_inst_3_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_idx),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_0),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_1),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_2),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_3),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_4),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_5),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_6),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_7),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_8),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_9),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_10),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_11),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_12),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_13),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_14),
    .io_debug_inst_3_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_15),
    .io_debug_inst_3_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_valid),
    .io_debug_inst_3_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_idx),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_0),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_1),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_2),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_3),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_4),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_5),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_6),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_7),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_8),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_9),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_10),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_11),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_12),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_13),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_14),
    .io_debug_inst_3_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_15),
    .io_debug_inst_3_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_valid),
    .io_debug_inst_3_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_idx),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_0),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_1),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_2),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_3),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_4),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_5),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_6),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_7),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_8),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_9),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_10),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_11),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_12),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_13),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_14),
    .io_debug_inst_3_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_15),
    .io_debug_inst_3_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_valid),
    .io_debug_inst_3_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_idx),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_0),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_1),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_2),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_3),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_4),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_5),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_6),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_7),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_8),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_9),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_10),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_11),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_12),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_13),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_14),
    .io_debug_inst_3_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_15),
    .io_debug_inst_3_bits_mtype_valid
      (retirement_buffer_debug_inst_3_bits_mtype_valid),
    .io_debug_inst_3_bits_mtype_bits
      (retirement_buffer_debug_inst_3_bits_mtype_bits),
    .io_debug_inst_3_bits_trap
      (retirement_buffer_debug_inst_3_bits_trap),
    .io_debug_inst_4_valid
      (retirement_buffer_debug_inst_4_valid),
    .io_debug_inst_4_bits_pc
      (retirement_buffer_debug_inst_4_bits_pc),
    .io_debug_inst_4_bits_inst
      (retirement_buffer_debug_inst_4_bits_inst),
    .io_debug_inst_4_bits_idx
      (retirement_buffer_debug_inst_4_bits_idx),
    .io_debug_inst_4_bits_data
      (retirement_buffer_debug_inst_4_bits_data),
    .io_debug_inst_4_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_0_valid),
    .io_debug_inst_4_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_0_bits_data),
    .io_debug_inst_4_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_0_bits_idx),
    .io_debug_inst_4_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_1_valid),
    .io_debug_inst_4_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_1_bits_data),
    .io_debug_inst_4_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_1_bits_idx),
    .io_debug_inst_4_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_2_valid),
    .io_debug_inst_4_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_2_bits_data),
    .io_debug_inst_4_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_2_bits_idx),
    .io_debug_inst_4_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_3_valid),
    .io_debug_inst_4_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_3_bits_data),
    .io_debug_inst_4_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_3_bits_idx),
    .io_debug_inst_4_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_4_valid),
    .io_debug_inst_4_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_4_bits_data),
    .io_debug_inst_4_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_4_bits_idx),
    .io_debug_inst_4_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_5_valid),
    .io_debug_inst_4_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_5_bits_data),
    .io_debug_inst_4_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_5_bits_idx),
    .io_debug_inst_4_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_6_valid),
    .io_debug_inst_4_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_6_bits_data),
    .io_debug_inst_4_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_6_bits_idx),
    .io_debug_inst_4_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_7_valid),
    .io_debug_inst_4_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_7_bits_data),
    .io_debug_inst_4_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_7_bits_idx),
    .io_debug_inst_4_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_valid),
    .io_debug_inst_4_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_idx),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_0),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_1),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_2),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_3),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_4),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_5),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_6),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_7),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_8),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_9),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_10),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_11),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_12),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_13),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_14),
    .io_debug_inst_4_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_15),
    .io_debug_inst_4_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_valid),
    .io_debug_inst_4_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_idx),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_0),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_1),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_2),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_3),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_4),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_5),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_6),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_7),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_8),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_9),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_10),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_11),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_12),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_13),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_14),
    .io_debug_inst_4_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_15),
    .io_debug_inst_4_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_valid),
    .io_debug_inst_4_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_idx),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_0),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_1),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_2),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_3),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_4),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_5),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_6),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_7),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_8),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_9),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_10),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_11),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_12),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_13),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_14),
    .io_debug_inst_4_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_15),
    .io_debug_inst_4_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_valid),
    .io_debug_inst_4_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_idx),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_0),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_1),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_2),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_3),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_4),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_5),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_6),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_7),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_8),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_9),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_10),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_11),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_12),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_13),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_14),
    .io_debug_inst_4_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_15),
    .io_debug_inst_4_bits_mtype_valid
      (retirement_buffer_debug_inst_4_bits_mtype_valid),
    .io_debug_inst_4_bits_mtype_bits
      (retirement_buffer_debug_inst_4_bits_mtype_bits),
    .io_debug_inst_4_bits_trap
      (retirement_buffer_debug_inst_4_bits_trap),
    .io_debug_inst_5_valid
      (retirement_buffer_debug_inst_5_valid),
    .io_debug_inst_5_bits_pc
      (retirement_buffer_debug_inst_5_bits_pc),
    .io_debug_inst_5_bits_inst
      (retirement_buffer_debug_inst_5_bits_inst),
    .io_debug_inst_5_bits_idx
      (retirement_buffer_debug_inst_5_bits_idx),
    .io_debug_inst_5_bits_data
      (retirement_buffer_debug_inst_5_bits_data),
    .io_debug_inst_5_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_0_valid),
    .io_debug_inst_5_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_0_bits_data),
    .io_debug_inst_5_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_0_bits_idx),
    .io_debug_inst_5_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_1_valid),
    .io_debug_inst_5_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_1_bits_data),
    .io_debug_inst_5_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_1_bits_idx),
    .io_debug_inst_5_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_2_valid),
    .io_debug_inst_5_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_2_bits_data),
    .io_debug_inst_5_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_2_bits_idx),
    .io_debug_inst_5_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_3_valid),
    .io_debug_inst_5_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_3_bits_data),
    .io_debug_inst_5_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_3_bits_idx),
    .io_debug_inst_5_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_4_valid),
    .io_debug_inst_5_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_4_bits_data),
    .io_debug_inst_5_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_4_bits_idx),
    .io_debug_inst_5_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_5_valid),
    .io_debug_inst_5_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_5_bits_data),
    .io_debug_inst_5_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_5_bits_idx),
    .io_debug_inst_5_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_6_valid),
    .io_debug_inst_5_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_6_bits_data),
    .io_debug_inst_5_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_6_bits_idx),
    .io_debug_inst_5_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_7_valid),
    .io_debug_inst_5_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_7_bits_data),
    .io_debug_inst_5_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_7_bits_idx),
    .io_debug_inst_5_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_valid),
    .io_debug_inst_5_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_idx),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_0),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_1),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_2),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_3),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_4),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_5),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_6),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_7),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_8),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_9),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_10),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_11),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_12),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_13),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_14),
    .io_debug_inst_5_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_15),
    .io_debug_inst_5_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_valid),
    .io_debug_inst_5_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_idx),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_0),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_1),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_2),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_3),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_4),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_5),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_6),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_7),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_8),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_9),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_10),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_11),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_12),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_13),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_14),
    .io_debug_inst_5_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_15),
    .io_debug_inst_5_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_valid),
    .io_debug_inst_5_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_idx),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_0),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_1),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_2),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_3),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_4),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_5),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_6),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_7),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_8),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_9),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_10),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_11),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_12),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_13),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_14),
    .io_debug_inst_5_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_15),
    .io_debug_inst_5_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_valid),
    .io_debug_inst_5_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_idx),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_0),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_1),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_2),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_3),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_4),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_5),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_6),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_7),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_8),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_9),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_10),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_11),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_12),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_13),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_14),
    .io_debug_inst_5_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_15),
    .io_debug_inst_5_bits_mtype_valid
      (retirement_buffer_debug_inst_5_bits_mtype_valid),
    .io_debug_inst_5_bits_mtype_bits
      (retirement_buffer_debug_inst_5_bits_mtype_bits),
    .io_debug_inst_5_bits_trap
      (retirement_buffer_debug_inst_5_bits_trap),
    .io_debug_inst_6_valid
      (retirement_buffer_debug_inst_6_valid),
    .io_debug_inst_6_bits_pc
      (retirement_buffer_debug_inst_6_bits_pc),
    .io_debug_inst_6_bits_inst
      (retirement_buffer_debug_inst_6_bits_inst),
    .io_debug_inst_6_bits_idx
      (retirement_buffer_debug_inst_6_bits_idx),
    .io_debug_inst_6_bits_data
      (retirement_buffer_debug_inst_6_bits_data),
    .io_debug_inst_6_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_0_valid),
    .io_debug_inst_6_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_0_bits_data),
    .io_debug_inst_6_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_0_bits_idx),
    .io_debug_inst_6_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_1_valid),
    .io_debug_inst_6_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_1_bits_data),
    .io_debug_inst_6_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_1_bits_idx),
    .io_debug_inst_6_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_2_valid),
    .io_debug_inst_6_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_2_bits_data),
    .io_debug_inst_6_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_2_bits_idx),
    .io_debug_inst_6_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_3_valid),
    .io_debug_inst_6_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_3_bits_data),
    .io_debug_inst_6_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_3_bits_idx),
    .io_debug_inst_6_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_4_valid),
    .io_debug_inst_6_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_4_bits_data),
    .io_debug_inst_6_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_4_bits_idx),
    .io_debug_inst_6_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_5_valid),
    .io_debug_inst_6_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_5_bits_data),
    .io_debug_inst_6_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_5_bits_idx),
    .io_debug_inst_6_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_6_valid),
    .io_debug_inst_6_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_6_bits_data),
    .io_debug_inst_6_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_6_bits_idx),
    .io_debug_inst_6_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_7_valid),
    .io_debug_inst_6_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_7_bits_data),
    .io_debug_inst_6_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_7_bits_idx),
    .io_debug_inst_6_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_valid),
    .io_debug_inst_6_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_idx),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_0),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_1),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_2),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_3),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_4),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_5),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_6),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_7),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_8),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_9),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_10),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_11),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_12),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_13),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_14),
    .io_debug_inst_6_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_15),
    .io_debug_inst_6_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_valid),
    .io_debug_inst_6_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_idx),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_0),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_1),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_2),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_3),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_4),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_5),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_6),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_7),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_8),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_9),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_10),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_11),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_12),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_13),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_14),
    .io_debug_inst_6_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_15),
    .io_debug_inst_6_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_valid),
    .io_debug_inst_6_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_idx),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_0),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_1),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_2),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_3),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_4),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_5),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_6),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_7),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_8),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_9),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_10),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_11),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_12),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_13),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_14),
    .io_debug_inst_6_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_15),
    .io_debug_inst_6_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_valid),
    .io_debug_inst_6_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_idx),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_0),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_1),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_2),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_3),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_4),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_5),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_6),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_7),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_8),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_9),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_10),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_11),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_12),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_13),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_14),
    .io_debug_inst_6_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_15),
    .io_debug_inst_6_bits_mtype_valid
      (retirement_buffer_debug_inst_6_bits_mtype_valid),
    .io_debug_inst_6_bits_mtype_bits
      (retirement_buffer_debug_inst_6_bits_mtype_bits),
    .io_debug_inst_6_bits_trap
      (retirement_buffer_debug_inst_6_bits_trap),
    .io_debug_inst_7_valid
      (retirement_buffer_debug_inst_7_valid),
    .io_debug_inst_7_bits_pc
      (retirement_buffer_debug_inst_7_bits_pc),
    .io_debug_inst_7_bits_inst
      (retirement_buffer_debug_inst_7_bits_inst),
    .io_debug_inst_7_bits_idx
      (retirement_buffer_debug_inst_7_bits_idx),
    .io_debug_inst_7_bits_data
      (retirement_buffer_debug_inst_7_bits_data),
    .io_debug_inst_7_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_0_valid),
    .io_debug_inst_7_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_0_bits_data),
    .io_debug_inst_7_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_0_bits_idx),
    .io_debug_inst_7_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_1_valid),
    .io_debug_inst_7_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_1_bits_data),
    .io_debug_inst_7_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_1_bits_idx),
    .io_debug_inst_7_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_2_valid),
    .io_debug_inst_7_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_2_bits_data),
    .io_debug_inst_7_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_2_bits_idx),
    .io_debug_inst_7_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_3_valid),
    .io_debug_inst_7_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_3_bits_data),
    .io_debug_inst_7_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_3_bits_idx),
    .io_debug_inst_7_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_4_valid),
    .io_debug_inst_7_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_4_bits_data),
    .io_debug_inst_7_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_4_bits_idx),
    .io_debug_inst_7_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_5_valid),
    .io_debug_inst_7_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_5_bits_data),
    .io_debug_inst_7_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_5_bits_idx),
    .io_debug_inst_7_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_6_valid),
    .io_debug_inst_7_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_6_bits_data),
    .io_debug_inst_7_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_6_bits_idx),
    .io_debug_inst_7_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_7_valid),
    .io_debug_inst_7_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_7_bits_data),
    .io_debug_inst_7_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_7_bits_idx),
    .io_debug_inst_7_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_valid),
    .io_debug_inst_7_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_idx),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_0),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_1),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_2),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_3),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_4),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_5),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_6),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_7),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_8),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_9),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_10),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_11),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_12),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_13),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_14),
    .io_debug_inst_7_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_15),
    .io_debug_inst_7_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_valid),
    .io_debug_inst_7_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_idx),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_0),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_1),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_2),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_3),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_4),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_5),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_6),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_7),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_8),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_9),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_10),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_11),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_12),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_13),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_14),
    .io_debug_inst_7_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_15),
    .io_debug_inst_7_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_valid),
    .io_debug_inst_7_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_idx),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_0),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_1),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_2),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_3),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_4),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_5),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_6),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_7),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_8),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_9),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_10),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_11),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_12),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_13),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_14),
    .io_debug_inst_7_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_15),
    .io_debug_inst_7_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_valid),
    .io_debug_inst_7_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_idx),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_0),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_1),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_2),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_3),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_4),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_5),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_6),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_7),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_8),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_9),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_10),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_11),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_12),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_13),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_14),
    .io_debug_inst_7_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_15),
    .io_debug_inst_7_bits_mtype_valid
      (retirement_buffer_debug_inst_7_bits_mtype_valid),
    .io_debug_inst_7_bits_mtype_bits
      (retirement_buffer_debug_inst_7_bits_mtype_bits),
    .io_debug_inst_7_bits_trap
      (retirement_buffer_debug_inst_7_bits_trap)
`endif
  );

  // ──── 仿真观测 ────
`ifdef M4_RVVI

  RvviTrace rvvi (
    .clock                                       (clock),
    .reset                                       (reset),

    // rb
    .io_rb_inst_0_valid
      (retirement_buffer_debug_inst_0_valid),
    .io_rb_inst_0_bits_pc
      (retirement_buffer_debug_inst_0_bits_pc),
    .io_rb_inst_0_bits_inst
      (retirement_buffer_debug_inst_0_bits_inst),
    .io_rb_inst_0_bits_idx
      (retirement_buffer_debug_inst_0_bits_idx),
    .io_rb_inst_0_bits_data
      (retirement_buffer_debug_inst_0_bits_data),
    .io_rb_inst_0_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_0_valid),
    .io_rb_inst_0_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_0_bits_data),
    .io_rb_inst_0_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_0_bits_idx),
    .io_rb_inst_0_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_1_valid),
    .io_rb_inst_0_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_1_bits_data),
    .io_rb_inst_0_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_1_bits_idx),
    .io_rb_inst_0_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_2_valid),
    .io_rb_inst_0_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_2_bits_data),
    .io_rb_inst_0_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_2_bits_idx),
    .io_rb_inst_0_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_3_valid),
    .io_rb_inst_0_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_3_bits_data),
    .io_rb_inst_0_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_3_bits_idx),
    .io_rb_inst_0_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_4_valid),
    .io_rb_inst_0_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_4_bits_data),
    .io_rb_inst_0_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_4_bits_idx),
    .io_rb_inst_0_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_5_valid),
    .io_rb_inst_0_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_5_bits_data),
    .io_rb_inst_0_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_5_bits_idx),
    .io_rb_inst_0_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_6_valid),
    .io_rb_inst_0_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_6_bits_data),
    .io_rb_inst_0_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_6_bits_idx),
    .io_rb_inst_0_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_0_bits_vecWrites_7_valid),
    .io_rb_inst_0_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_0_bits_vecWrites_7_bits_data),
    .io_rb_inst_0_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_0_bits_vecWrites_7_bits_idx),
    .io_rb_inst_0_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_valid),
    .io_rb_inst_0_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_idx),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_0),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_1),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_2),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_3),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_4),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_5),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_6),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_7),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_8),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_9),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_10),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_11),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_12),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_13),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_14),
    .io_rb_inst_0_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_0_bits_tileWrites_0_bits_data_15),
    .io_rb_inst_0_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_valid),
    .io_rb_inst_0_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_idx),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_0),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_1),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_2),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_3),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_4),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_5),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_6),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_7),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_8),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_9),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_10),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_11),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_12),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_13),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_14),
    .io_rb_inst_0_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_0_bits_tileWrites_1_bits_data_15),
    .io_rb_inst_0_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_valid),
    .io_rb_inst_0_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_idx),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_0),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_1),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_2),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_3),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_4),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_5),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_6),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_7),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_8),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_9),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_10),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_11),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_12),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_13),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_14),
    .io_rb_inst_0_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_0_bits_tileWrites_2_bits_data_15),
    .io_rb_inst_0_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_valid),
    .io_rb_inst_0_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_idx),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_0),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_1),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_2),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_3),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_4),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_5),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_6),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_7),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_8),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_9),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_10),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_11),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_12),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_13),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_14),
    .io_rb_inst_0_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_0_bits_tileWrites_3_bits_data_15),
    .io_rb_inst_0_bits_mtype_valid
      (retirement_buffer_debug_inst_0_bits_mtype_valid),
    .io_rb_inst_0_bits_mtype_bits
      (retirement_buffer_debug_inst_0_bits_mtype_bits),
    .io_rb_inst_0_bits_trap
      (retirement_buffer_debug_inst_0_bits_trap),
    .io_rb_inst_1_valid
      (retirement_buffer_debug_inst_1_valid),
    .io_rb_inst_1_bits_pc
      (retirement_buffer_debug_inst_1_bits_pc),
    .io_rb_inst_1_bits_inst
      (retirement_buffer_debug_inst_1_bits_inst),
    .io_rb_inst_1_bits_idx
      (retirement_buffer_debug_inst_1_bits_idx),
    .io_rb_inst_1_bits_data
      (retirement_buffer_debug_inst_1_bits_data),
    .io_rb_inst_1_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_0_valid),
    .io_rb_inst_1_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_0_bits_data),
    .io_rb_inst_1_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_0_bits_idx),
    .io_rb_inst_1_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_1_valid),
    .io_rb_inst_1_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_1_bits_data),
    .io_rb_inst_1_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_1_bits_idx),
    .io_rb_inst_1_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_2_valid),
    .io_rb_inst_1_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_2_bits_data),
    .io_rb_inst_1_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_2_bits_idx),
    .io_rb_inst_1_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_3_valid),
    .io_rb_inst_1_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_3_bits_data),
    .io_rb_inst_1_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_3_bits_idx),
    .io_rb_inst_1_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_4_valid),
    .io_rb_inst_1_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_4_bits_data),
    .io_rb_inst_1_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_4_bits_idx),
    .io_rb_inst_1_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_5_valid),
    .io_rb_inst_1_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_5_bits_data),
    .io_rb_inst_1_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_5_bits_idx),
    .io_rb_inst_1_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_6_valid),
    .io_rb_inst_1_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_6_bits_data),
    .io_rb_inst_1_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_6_bits_idx),
    .io_rb_inst_1_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_1_bits_vecWrites_7_valid),
    .io_rb_inst_1_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_1_bits_vecWrites_7_bits_data),
    .io_rb_inst_1_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_1_bits_vecWrites_7_bits_idx),
    .io_rb_inst_1_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_valid),
    .io_rb_inst_1_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_idx),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_0),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_1),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_2),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_3),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_4),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_5),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_6),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_7),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_8),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_9),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_10),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_11),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_12),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_13),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_14),
    .io_rb_inst_1_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_1_bits_tileWrites_0_bits_data_15),
    .io_rb_inst_1_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_valid),
    .io_rb_inst_1_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_idx),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_0),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_1),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_2),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_3),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_4),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_5),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_6),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_7),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_8),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_9),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_10),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_11),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_12),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_13),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_14),
    .io_rb_inst_1_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_1_bits_tileWrites_1_bits_data_15),
    .io_rb_inst_1_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_valid),
    .io_rb_inst_1_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_idx),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_0),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_1),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_2),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_3),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_4),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_5),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_6),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_7),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_8),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_9),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_10),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_11),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_12),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_13),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_14),
    .io_rb_inst_1_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_1_bits_tileWrites_2_bits_data_15),
    .io_rb_inst_1_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_valid),
    .io_rb_inst_1_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_idx),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_0),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_1),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_2),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_3),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_4),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_5),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_6),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_7),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_8),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_9),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_10),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_11),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_12),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_13),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_14),
    .io_rb_inst_1_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_1_bits_tileWrites_3_bits_data_15),
    .io_rb_inst_1_bits_mtype_valid
      (retirement_buffer_debug_inst_1_bits_mtype_valid),
    .io_rb_inst_1_bits_mtype_bits
      (retirement_buffer_debug_inst_1_bits_mtype_bits),
    .io_rb_inst_1_bits_trap
      (retirement_buffer_debug_inst_1_bits_trap),
    .io_rb_inst_2_valid
      (retirement_buffer_debug_inst_2_valid),
    .io_rb_inst_2_bits_pc
      (retirement_buffer_debug_inst_2_bits_pc),
    .io_rb_inst_2_bits_inst
      (retirement_buffer_debug_inst_2_bits_inst),
    .io_rb_inst_2_bits_idx
      (retirement_buffer_debug_inst_2_bits_idx),
    .io_rb_inst_2_bits_data
      (retirement_buffer_debug_inst_2_bits_data),
    .io_rb_inst_2_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_0_valid),
    .io_rb_inst_2_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_0_bits_data),
    .io_rb_inst_2_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_0_bits_idx),
    .io_rb_inst_2_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_1_valid),
    .io_rb_inst_2_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_1_bits_data),
    .io_rb_inst_2_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_1_bits_idx),
    .io_rb_inst_2_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_2_valid),
    .io_rb_inst_2_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_2_bits_data),
    .io_rb_inst_2_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_2_bits_idx),
    .io_rb_inst_2_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_3_valid),
    .io_rb_inst_2_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_3_bits_data),
    .io_rb_inst_2_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_3_bits_idx),
    .io_rb_inst_2_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_4_valid),
    .io_rb_inst_2_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_4_bits_data),
    .io_rb_inst_2_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_4_bits_idx),
    .io_rb_inst_2_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_5_valid),
    .io_rb_inst_2_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_5_bits_data),
    .io_rb_inst_2_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_5_bits_idx),
    .io_rb_inst_2_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_6_valid),
    .io_rb_inst_2_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_6_bits_data),
    .io_rb_inst_2_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_6_bits_idx),
    .io_rb_inst_2_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_2_bits_vecWrites_7_valid),
    .io_rb_inst_2_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_2_bits_vecWrites_7_bits_data),
    .io_rb_inst_2_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_2_bits_vecWrites_7_bits_idx),
    .io_rb_inst_2_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_valid),
    .io_rb_inst_2_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_idx),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_0),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_1),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_2),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_3),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_4),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_5),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_6),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_7),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_8),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_9),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_10),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_11),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_12),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_13),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_14),
    .io_rb_inst_2_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_2_bits_tileWrites_0_bits_data_15),
    .io_rb_inst_2_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_valid),
    .io_rb_inst_2_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_idx),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_0),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_1),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_2),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_3),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_4),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_5),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_6),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_7),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_8),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_9),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_10),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_11),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_12),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_13),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_14),
    .io_rb_inst_2_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_2_bits_tileWrites_1_bits_data_15),
    .io_rb_inst_2_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_valid),
    .io_rb_inst_2_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_idx),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_0),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_1),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_2),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_3),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_4),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_5),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_6),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_7),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_8),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_9),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_10),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_11),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_12),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_13),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_14),
    .io_rb_inst_2_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_2_bits_tileWrites_2_bits_data_15),
    .io_rb_inst_2_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_valid),
    .io_rb_inst_2_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_idx),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_0),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_1),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_2),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_3),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_4),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_5),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_6),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_7),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_8),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_9),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_10),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_11),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_12),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_13),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_14),
    .io_rb_inst_2_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_2_bits_tileWrites_3_bits_data_15),
    .io_rb_inst_2_bits_mtype_valid
      (retirement_buffer_debug_inst_2_bits_mtype_valid),
    .io_rb_inst_2_bits_mtype_bits
      (retirement_buffer_debug_inst_2_bits_mtype_bits),
    .io_rb_inst_2_bits_trap
      (retirement_buffer_debug_inst_2_bits_trap),
    .io_rb_inst_3_valid
      (retirement_buffer_debug_inst_3_valid),
    .io_rb_inst_3_bits_pc
      (retirement_buffer_debug_inst_3_bits_pc),
    .io_rb_inst_3_bits_inst
      (retirement_buffer_debug_inst_3_bits_inst),
    .io_rb_inst_3_bits_idx
      (retirement_buffer_debug_inst_3_bits_idx),
    .io_rb_inst_3_bits_data
      (retirement_buffer_debug_inst_3_bits_data),
    .io_rb_inst_3_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_0_valid),
    .io_rb_inst_3_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_0_bits_data),
    .io_rb_inst_3_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_0_bits_idx),
    .io_rb_inst_3_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_1_valid),
    .io_rb_inst_3_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_1_bits_data),
    .io_rb_inst_3_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_1_bits_idx),
    .io_rb_inst_3_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_2_valid),
    .io_rb_inst_3_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_2_bits_data),
    .io_rb_inst_3_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_2_bits_idx),
    .io_rb_inst_3_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_3_valid),
    .io_rb_inst_3_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_3_bits_data),
    .io_rb_inst_3_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_3_bits_idx),
    .io_rb_inst_3_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_4_valid),
    .io_rb_inst_3_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_4_bits_data),
    .io_rb_inst_3_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_4_bits_idx),
    .io_rb_inst_3_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_5_valid),
    .io_rb_inst_3_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_5_bits_data),
    .io_rb_inst_3_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_5_bits_idx),
    .io_rb_inst_3_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_6_valid),
    .io_rb_inst_3_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_6_bits_data),
    .io_rb_inst_3_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_6_bits_idx),
    .io_rb_inst_3_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_3_bits_vecWrites_7_valid),
    .io_rb_inst_3_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_3_bits_vecWrites_7_bits_data),
    .io_rb_inst_3_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_3_bits_vecWrites_7_bits_idx),
    .io_rb_inst_3_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_valid),
    .io_rb_inst_3_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_idx),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_0),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_1),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_2),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_3),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_4),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_5),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_6),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_7),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_8),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_9),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_10),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_11),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_12),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_13),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_14),
    .io_rb_inst_3_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_3_bits_tileWrites_0_bits_data_15),
    .io_rb_inst_3_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_valid),
    .io_rb_inst_3_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_idx),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_0),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_1),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_2),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_3),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_4),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_5),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_6),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_7),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_8),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_9),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_10),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_11),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_12),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_13),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_14),
    .io_rb_inst_3_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_3_bits_tileWrites_1_bits_data_15),
    .io_rb_inst_3_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_valid),
    .io_rb_inst_3_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_idx),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_0),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_1),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_2),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_3),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_4),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_5),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_6),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_7),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_8),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_9),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_10),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_11),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_12),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_13),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_14),
    .io_rb_inst_3_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_3_bits_tileWrites_2_bits_data_15),
    .io_rb_inst_3_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_valid),
    .io_rb_inst_3_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_idx),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_0),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_1),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_2),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_3),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_4),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_5),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_6),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_7),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_8),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_9),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_10),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_11),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_12),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_13),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_14),
    .io_rb_inst_3_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_3_bits_tileWrites_3_bits_data_15),
    .io_rb_inst_3_bits_mtype_valid
      (retirement_buffer_debug_inst_3_bits_mtype_valid),
    .io_rb_inst_3_bits_mtype_bits
      (retirement_buffer_debug_inst_3_bits_mtype_bits),
    .io_rb_inst_3_bits_trap
      (retirement_buffer_debug_inst_3_bits_trap),
    .io_rb_inst_4_valid
      (retirement_buffer_debug_inst_4_valid),
    .io_rb_inst_4_bits_pc
      (retirement_buffer_debug_inst_4_bits_pc),
    .io_rb_inst_4_bits_inst
      (retirement_buffer_debug_inst_4_bits_inst),
    .io_rb_inst_4_bits_idx
      (retirement_buffer_debug_inst_4_bits_idx),
    .io_rb_inst_4_bits_data
      (retirement_buffer_debug_inst_4_bits_data),
    .io_rb_inst_4_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_0_valid),
    .io_rb_inst_4_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_0_bits_data),
    .io_rb_inst_4_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_0_bits_idx),
    .io_rb_inst_4_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_1_valid),
    .io_rb_inst_4_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_1_bits_data),
    .io_rb_inst_4_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_1_bits_idx),
    .io_rb_inst_4_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_2_valid),
    .io_rb_inst_4_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_2_bits_data),
    .io_rb_inst_4_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_2_bits_idx),
    .io_rb_inst_4_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_3_valid),
    .io_rb_inst_4_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_3_bits_data),
    .io_rb_inst_4_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_3_bits_idx),
    .io_rb_inst_4_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_4_valid),
    .io_rb_inst_4_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_4_bits_data),
    .io_rb_inst_4_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_4_bits_idx),
    .io_rb_inst_4_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_5_valid),
    .io_rb_inst_4_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_5_bits_data),
    .io_rb_inst_4_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_5_bits_idx),
    .io_rb_inst_4_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_6_valid),
    .io_rb_inst_4_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_6_bits_data),
    .io_rb_inst_4_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_6_bits_idx),
    .io_rb_inst_4_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_4_bits_vecWrites_7_valid),
    .io_rb_inst_4_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_4_bits_vecWrites_7_bits_data),
    .io_rb_inst_4_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_4_bits_vecWrites_7_bits_idx),
    .io_rb_inst_4_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_valid),
    .io_rb_inst_4_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_idx),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_0),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_1),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_2),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_3),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_4),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_5),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_6),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_7),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_8),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_9),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_10),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_11),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_12),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_13),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_14),
    .io_rb_inst_4_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_4_bits_tileWrites_0_bits_data_15),
    .io_rb_inst_4_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_valid),
    .io_rb_inst_4_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_idx),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_0),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_1),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_2),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_3),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_4),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_5),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_6),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_7),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_8),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_9),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_10),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_11),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_12),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_13),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_14),
    .io_rb_inst_4_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_4_bits_tileWrites_1_bits_data_15),
    .io_rb_inst_4_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_valid),
    .io_rb_inst_4_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_idx),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_0),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_1),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_2),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_3),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_4),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_5),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_6),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_7),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_8),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_9),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_10),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_11),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_12),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_13),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_14),
    .io_rb_inst_4_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_4_bits_tileWrites_2_bits_data_15),
    .io_rb_inst_4_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_valid),
    .io_rb_inst_4_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_idx),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_0),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_1),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_2),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_3),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_4),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_5),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_6),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_7),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_8),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_9),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_10),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_11),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_12),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_13),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_14),
    .io_rb_inst_4_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_4_bits_tileWrites_3_bits_data_15),
    .io_rb_inst_4_bits_mtype_valid
      (retirement_buffer_debug_inst_4_bits_mtype_valid),
    .io_rb_inst_4_bits_mtype_bits
      (retirement_buffer_debug_inst_4_bits_mtype_bits),
    .io_rb_inst_4_bits_trap
      (retirement_buffer_debug_inst_4_bits_trap),
    .io_rb_inst_5_valid
      (retirement_buffer_debug_inst_5_valid),
    .io_rb_inst_5_bits_pc
      (retirement_buffer_debug_inst_5_bits_pc),
    .io_rb_inst_5_bits_inst
      (retirement_buffer_debug_inst_5_bits_inst),
    .io_rb_inst_5_bits_idx
      (retirement_buffer_debug_inst_5_bits_idx),
    .io_rb_inst_5_bits_data
      (retirement_buffer_debug_inst_5_bits_data),
    .io_rb_inst_5_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_0_valid),
    .io_rb_inst_5_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_0_bits_data),
    .io_rb_inst_5_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_0_bits_idx),
    .io_rb_inst_5_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_1_valid),
    .io_rb_inst_5_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_1_bits_data),
    .io_rb_inst_5_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_1_bits_idx),
    .io_rb_inst_5_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_2_valid),
    .io_rb_inst_5_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_2_bits_data),
    .io_rb_inst_5_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_2_bits_idx),
    .io_rb_inst_5_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_3_valid),
    .io_rb_inst_5_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_3_bits_data),
    .io_rb_inst_5_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_3_bits_idx),
    .io_rb_inst_5_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_4_valid),
    .io_rb_inst_5_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_4_bits_data),
    .io_rb_inst_5_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_4_bits_idx),
    .io_rb_inst_5_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_5_valid),
    .io_rb_inst_5_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_5_bits_data),
    .io_rb_inst_5_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_5_bits_idx),
    .io_rb_inst_5_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_6_valid),
    .io_rb_inst_5_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_6_bits_data),
    .io_rb_inst_5_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_6_bits_idx),
    .io_rb_inst_5_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_5_bits_vecWrites_7_valid),
    .io_rb_inst_5_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_5_bits_vecWrites_7_bits_data),
    .io_rb_inst_5_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_5_bits_vecWrites_7_bits_idx),
    .io_rb_inst_5_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_valid),
    .io_rb_inst_5_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_idx),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_0),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_1),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_2),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_3),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_4),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_5),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_6),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_7),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_8),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_9),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_10),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_11),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_12),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_13),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_14),
    .io_rb_inst_5_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_5_bits_tileWrites_0_bits_data_15),
    .io_rb_inst_5_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_valid),
    .io_rb_inst_5_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_idx),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_0),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_1),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_2),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_3),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_4),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_5),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_6),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_7),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_8),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_9),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_10),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_11),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_12),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_13),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_14),
    .io_rb_inst_5_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_5_bits_tileWrites_1_bits_data_15),
    .io_rb_inst_5_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_valid),
    .io_rb_inst_5_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_idx),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_0),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_1),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_2),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_3),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_4),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_5),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_6),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_7),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_8),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_9),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_10),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_11),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_12),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_13),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_14),
    .io_rb_inst_5_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_5_bits_tileWrites_2_bits_data_15),
    .io_rb_inst_5_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_valid),
    .io_rb_inst_5_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_idx),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_0),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_1),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_2),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_3),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_4),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_5),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_6),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_7),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_8),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_9),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_10),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_11),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_12),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_13),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_14),
    .io_rb_inst_5_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_5_bits_tileWrites_3_bits_data_15),
    .io_rb_inst_5_bits_mtype_valid
      (retirement_buffer_debug_inst_5_bits_mtype_valid),
    .io_rb_inst_5_bits_mtype_bits
      (retirement_buffer_debug_inst_5_bits_mtype_bits),
    .io_rb_inst_5_bits_trap
      (retirement_buffer_debug_inst_5_bits_trap),
    .io_rb_inst_6_valid
      (retirement_buffer_debug_inst_6_valid),
    .io_rb_inst_6_bits_pc
      (retirement_buffer_debug_inst_6_bits_pc),
    .io_rb_inst_6_bits_inst
      (retirement_buffer_debug_inst_6_bits_inst),
    .io_rb_inst_6_bits_idx
      (retirement_buffer_debug_inst_6_bits_idx),
    .io_rb_inst_6_bits_data
      (retirement_buffer_debug_inst_6_bits_data),
    .io_rb_inst_6_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_0_valid),
    .io_rb_inst_6_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_0_bits_data),
    .io_rb_inst_6_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_0_bits_idx),
    .io_rb_inst_6_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_1_valid),
    .io_rb_inst_6_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_1_bits_data),
    .io_rb_inst_6_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_1_bits_idx),
    .io_rb_inst_6_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_2_valid),
    .io_rb_inst_6_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_2_bits_data),
    .io_rb_inst_6_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_2_bits_idx),
    .io_rb_inst_6_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_3_valid),
    .io_rb_inst_6_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_3_bits_data),
    .io_rb_inst_6_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_3_bits_idx),
    .io_rb_inst_6_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_4_valid),
    .io_rb_inst_6_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_4_bits_data),
    .io_rb_inst_6_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_4_bits_idx),
    .io_rb_inst_6_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_5_valid),
    .io_rb_inst_6_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_5_bits_data),
    .io_rb_inst_6_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_5_bits_idx),
    .io_rb_inst_6_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_6_valid),
    .io_rb_inst_6_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_6_bits_data),
    .io_rb_inst_6_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_6_bits_idx),
    .io_rb_inst_6_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_6_bits_vecWrites_7_valid),
    .io_rb_inst_6_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_6_bits_vecWrites_7_bits_data),
    .io_rb_inst_6_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_6_bits_vecWrites_7_bits_idx),
    .io_rb_inst_6_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_valid),
    .io_rb_inst_6_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_idx),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_0),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_1),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_2),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_3),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_4),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_5),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_6),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_7),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_8),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_9),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_10),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_11),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_12),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_13),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_14),
    .io_rb_inst_6_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_6_bits_tileWrites_0_bits_data_15),
    .io_rb_inst_6_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_valid),
    .io_rb_inst_6_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_idx),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_0),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_1),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_2),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_3),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_4),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_5),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_6),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_7),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_8),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_9),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_10),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_11),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_12),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_13),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_14),
    .io_rb_inst_6_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_6_bits_tileWrites_1_bits_data_15),
    .io_rb_inst_6_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_valid),
    .io_rb_inst_6_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_idx),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_0),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_1),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_2),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_3),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_4),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_5),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_6),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_7),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_8),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_9),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_10),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_11),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_12),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_13),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_14),
    .io_rb_inst_6_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_6_bits_tileWrites_2_bits_data_15),
    .io_rb_inst_6_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_valid),
    .io_rb_inst_6_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_idx),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_0),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_1),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_2),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_3),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_4),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_5),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_6),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_7),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_8),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_9),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_10),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_11),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_12),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_13),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_14),
    .io_rb_inst_6_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_6_bits_tileWrites_3_bits_data_15),
    .io_rb_inst_6_bits_mtype_valid
      (retirement_buffer_debug_inst_6_bits_mtype_valid),
    .io_rb_inst_6_bits_mtype_bits
      (retirement_buffer_debug_inst_6_bits_mtype_bits),
    .io_rb_inst_6_bits_trap
      (retirement_buffer_debug_inst_6_bits_trap),
    .io_rb_inst_7_valid
      (retirement_buffer_debug_inst_7_valid),
    .io_rb_inst_7_bits_pc
      (retirement_buffer_debug_inst_7_bits_pc),
    .io_rb_inst_7_bits_inst
      (retirement_buffer_debug_inst_7_bits_inst),
    .io_rb_inst_7_bits_idx
      (retirement_buffer_debug_inst_7_bits_idx),
    .io_rb_inst_7_bits_data
      (retirement_buffer_debug_inst_7_bits_data),
    .io_rb_inst_7_bits_vecWrites_0_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_0_valid),
    .io_rb_inst_7_bits_vecWrites_0_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_0_bits_data),
    .io_rb_inst_7_bits_vecWrites_0_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_0_bits_idx),
    .io_rb_inst_7_bits_vecWrites_1_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_1_valid),
    .io_rb_inst_7_bits_vecWrites_1_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_1_bits_data),
    .io_rb_inst_7_bits_vecWrites_1_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_1_bits_idx),
    .io_rb_inst_7_bits_vecWrites_2_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_2_valid),
    .io_rb_inst_7_bits_vecWrites_2_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_2_bits_data),
    .io_rb_inst_7_bits_vecWrites_2_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_2_bits_idx),
    .io_rb_inst_7_bits_vecWrites_3_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_3_valid),
    .io_rb_inst_7_bits_vecWrites_3_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_3_bits_data),
    .io_rb_inst_7_bits_vecWrites_3_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_3_bits_idx),
    .io_rb_inst_7_bits_vecWrites_4_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_4_valid),
    .io_rb_inst_7_bits_vecWrites_4_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_4_bits_data),
    .io_rb_inst_7_bits_vecWrites_4_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_4_bits_idx),
    .io_rb_inst_7_bits_vecWrites_5_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_5_valid),
    .io_rb_inst_7_bits_vecWrites_5_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_5_bits_data),
    .io_rb_inst_7_bits_vecWrites_5_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_5_bits_idx),
    .io_rb_inst_7_bits_vecWrites_6_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_6_valid),
    .io_rb_inst_7_bits_vecWrites_6_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_6_bits_data),
    .io_rb_inst_7_bits_vecWrites_6_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_6_bits_idx),
    .io_rb_inst_7_bits_vecWrites_7_valid
      (retirement_buffer_debug_inst_7_bits_vecWrites_7_valid),
    .io_rb_inst_7_bits_vecWrites_7_bits_data
      (retirement_buffer_debug_inst_7_bits_vecWrites_7_bits_data),
    .io_rb_inst_7_bits_vecWrites_7_bits_idx
      (retirement_buffer_debug_inst_7_bits_vecWrites_7_bits_idx),
    .io_rb_inst_7_bits_tileWrites_0_valid
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_valid),
    .io_rb_inst_7_bits_tileWrites_0_bits_idx
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_idx),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_0
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_0),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_1
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_1),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_2
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_2),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_3
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_3),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_4
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_4),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_5
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_5),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_6
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_6),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_7
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_7),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_8
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_8),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_9
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_9),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_10
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_10),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_11
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_11),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_12
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_12),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_13
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_13),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_14
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_14),
    .io_rb_inst_7_bits_tileWrites_0_bits_data_15
      (retirement_buffer_debug_inst_7_bits_tileWrites_0_bits_data_15),
    .io_rb_inst_7_bits_tileWrites_1_valid
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_valid),
    .io_rb_inst_7_bits_tileWrites_1_bits_idx
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_idx),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_0
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_0),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_1
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_1),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_2
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_2),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_3
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_3),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_4
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_4),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_5
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_5),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_6
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_6),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_7
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_7),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_8
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_8),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_9
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_9),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_10
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_10),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_11
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_11),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_12
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_12),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_13
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_13),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_14
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_14),
    .io_rb_inst_7_bits_tileWrites_1_bits_data_15
      (retirement_buffer_debug_inst_7_bits_tileWrites_1_bits_data_15),
    .io_rb_inst_7_bits_tileWrites_2_valid
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_valid),
    .io_rb_inst_7_bits_tileWrites_2_bits_idx
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_idx),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_0
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_0),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_1
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_1),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_2
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_2),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_3
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_3),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_4
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_4),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_5
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_5),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_6
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_6),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_7
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_7),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_8
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_8),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_9
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_9),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_10
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_10),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_11
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_11),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_12
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_12),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_13
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_13),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_14
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_14),
    .io_rb_inst_7_bits_tileWrites_2_bits_data_15
      (retirement_buffer_debug_inst_7_bits_tileWrites_2_bits_data_15),
    .io_rb_inst_7_bits_tileWrites_3_valid
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_valid),
    .io_rb_inst_7_bits_tileWrites_3_bits_idx
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_idx),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_0
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_0),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_1
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_1),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_2
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_2),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_3
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_3),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_4
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_4),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_5
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_5),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_6
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_6),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_7
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_7),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_8
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_8),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_9
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_9),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_10
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_10),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_11
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_11),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_12
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_12),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_13
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_13),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_14
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_14),
    .io_rb_inst_7_bits_tileWrites_3_bits_data_15
      (retirement_buffer_debug_inst_7_bits_tileWrites_3_bits_data_15),
    .io_rb_inst_7_bits_mtype_valid
      (retirement_buffer_debug_inst_7_bits_mtype_valid),
    .io_rb_inst_7_bits_mtype_bits
      (retirement_buffer_debug_inst_7_bits_mtype_bits),
    .io_rb_inst_7_bits_trap
      (retirement_buffer_debug_inst_7_bits_trap),
    .io_csr_valid                                (csr_trace_valid),
    .io_csr_addr                                 (csr_trace_addr),
    .io_csr_data                                 (csr_trace_data)
  );
`endif
endmodule
