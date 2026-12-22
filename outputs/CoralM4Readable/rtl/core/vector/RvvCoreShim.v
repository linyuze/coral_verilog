// Coral M4 · RvvCoreShim
// 原始实现  hdl/chisel/src/coralnpu/rvv/RvvCore.scala
// 标量核 ⇄ 向量指令、源操作数、访存和写回 ⇄ RvvCoreWrapper。
// 本层维护向量 CSR 并拆分矩阵退休数据，计算单元位于子模块内。
module RvvCoreShim (
  input  wire            clock,
  input  wire            reset,

  // inst_0
  output wire            io_inst_0_ready,
  input  wire            io_inst_0_valid,
  input  wire [31:0]     io_inst_0_bits_pc,
  input  wire [1:0]      io_inst_0_bits_opcode,
  input  wire [24:0]     io_inst_0_bits_bits,
  input  wire [3:0]      io_inst_0_bits_rob_tag,

  // inst_1
  output wire            io_inst_1_ready,
  input  wire            io_inst_1_valid,
  input  wire [31:0]     io_inst_1_bits_pc,
  input  wire [1:0]      io_inst_1_bits_opcode,
  input  wire [24:0]     io_inst_1_bits_bits,
  input  wire [3:0]      io_inst_1_bits_rob_tag,

  // inst_2
  output wire            io_inst_2_ready,
  input  wire            io_inst_2_valid,
  input  wire [31:0]     io_inst_2_bits_pc,
  input  wire [1:0]      io_inst_2_bits_opcode,
  input  wire [24:0]     io_inst_2_bits_bits,
  input  wire [3:0]      io_inst_2_bits_rob_tag,

  // inst_3
  output wire            io_inst_3_ready,
  input  wire            io_inst_3_valid,
  input  wire [31:0]     io_inst_3_bits_pc,
  input  wire [1:0]      io_inst_3_bits_opcode,
  input  wire [24:0]     io_inst_3_bits_bits,
  input  wire [3:0]      io_inst_3_bits_rob_tag,
  input  wire            io_rs_0_valid,
  input  wire [31:0]     io_rs_0_data,
  input  wire            io_rs_1_valid,
  input  wire [31:0]     io_rs_1_data,
  input  wire            io_rs_2_valid,
  input  wire [31:0]     io_rs_2_data,
  input  wire            io_rs_3_valid,
  input  wire [31:0]     io_rs_3_data,
  input  wire            io_rs_4_valid,
  input  wire [31:0]     io_rs_4_data,
  input  wire            io_rs_5_valid,
  input  wire [31:0]     io_rs_5_data,
  input  wire            io_rs_6_valid,
  input  wire [31:0]     io_rs_6_data,
  input  wire            io_rs_7_valid,
  input  wire [31:0]     io_rs_7_data,

  // rd_0
  output wire            io_rd_0_valid,
  output wire [4:0]      io_rd_0_bits_addr,
  output wire [31:0]     io_rd_0_bits_data,

  // rd_1
  output wire            io_rd_1_valid,
  output wire [4:0]      io_rd_1_bits_addr,
  output wire [31:0]     io_rd_1_bits_data,

  // rd_2
  output wire            io_rd_2_valid,
  output wire [4:0]      io_rd_2_bits_addr,
  output wire [31:0]     io_rd_2_bits_data,

  // rd_3
  output wire            io_rd_3_valid,
  output wire [4:0]      io_rd_3_bits_addr,
  output wire [31:0]     io_rd_3_bits_data,
  input  wire [31:0]     io_frs_0,
  input  wire [31:0]     io_frs_1,
  input  wire [31:0]     io_frs_2,
  input  wire [31:0]     io_frs_3,

  // rvv2lsu_0
  input  wire            io_rvv2lsu_0_ready,
  output wire            io_rvv2lsu_0_valid,
  output wire            io_rvv2lsu_0_bits_idx_valid,
  output wire [127:0]    io_rvv2lsu_0_bits_idx_bits_data,
  output wire            io_rvv2lsu_0_bits_vregfile_valid,
  output wire [127:0]    io_rvv2lsu_0_bits_vregfile_bits_data,
  output wire            io_rvv2lsu_0_bits_mask_valid,
  output wire [15:0]     io_rvv2lsu_0_bits_mask_bits,

  // lsu2rvv_0
  output wire            io_lsu2rvv_0_ready,
  input  wire            io_lsu2rvv_0_valid,
  input  wire [4:0]      io_lsu2rvv_0_bits_addr,
  input  wire [127:0]    io_lsu2rvv_0_bits_data,
  input  wire            io_lsu2rvv_0_bits_last,
  input  wire [4:0]      io_lsu2rvv_0_bits_ff_tail_index,

  // vme2lsu
  input  wire            io_vme2lsu_ready,
  output wire            io_vme2lsu_valid,
  output wire [127:0]    io_vme2lsu_bits_data,

  // lsu2vme
  output wire            io_lsu2vme_ready,
  input  wire            io_lsu2vme_valid,
  input  wire [127:0]    io_lsu2vme_bits_data,

  // configState
  output wire            io_configState_valid,
  output wire [7:0]      io_configState_bits_vl,
  output wire [6:0]      io_configState_bits_vstart,
  output wire            io_configState_bits_ma,
  output wire            io_configState_bits_ta,
  output wire [2:0]      io_configState_bits_sew,
  output wire [2:0]      io_configState_bits_lmul,
  output wire [2:0]      io_configState_bits_lmul_orig,
  output wire            io_configState_bits_vill,
  output wire            io_configState_bits_altfmt,
  output wire [31:0]     io_configState_bits_mtype,
  output wire [1:0]      io_configState_bits_mtwiden,

  // async_rd
  input  wire            io_async_rd_ready,
  output wire            io_async_rd_valid,
  output wire [4:0]      io_async_rd_bits_addr,
  output wire [31:0]     io_async_rd_bits_data,

  // async_frd
  input  wire            io_async_frd_ready,
  output wire            io_async_frd_valid,
  output wire [4:0]      io_async_frd_bits_addr,
  output wire [31:0]     io_async_frd_bits_data,

  // trap
  output wire            io_trap_valid,
  output wire [31:0]     io_trap_bits_pc,
  output wire [1:0]      io_trap_bits_opcode,
  output wire [24:0]     io_trap_bits_bits,
  output wire [3:0]      io_trap_bits_rob_tag,
  output wire [6:0]      io_csr_vstart,
  output wire [1:0]      io_csr_vxrm,
  output wire            io_csr_vxsat,
  input  wire [2:0]      io_csr_frm,
  input  wire            io_csr_vstart_write_valid,
  input  wire [6:0]      io_csr_vstart_write_bits,
  input  wire            io_csr_vxrm_write_valid,
  input  wire [1:0]      io_csr_vxrm_write_bits,
  input  wire            io_csr_vxsat_write_valid,
  input  wire            io_csr_vxsat_write_bits,
  output wire            io_csr_fflags_valid,
  output wire [4:0]      io_csr_fflags_bits,
  output wire            io_rvv_idle,
  output wire [3:0]      io_queue_capacity,
  input  wire            io_flush,
  input  wire            io_clear_vstart,
  input  wire            io_vl_update_valid,
  input  wire [7:0]      io_vl_update_bits,

  // rd_rob2rt_o_0
  output wire            io_rd_rob2rt_o_0_valid,

  // rd_rob2rt_o_0_w
  output wire            io_rd_rob2rt_o_0_w_valid,
  output wire [4:0]      io_rd_rob2rt_o_0_w_index,

  // rd_rob2rt_o_0_w
  output wire [127:0]    io_rd_rob2rt_o_0_w_data,
  output wire            io_rd_rob2rt_o_0_last_uop_valid,
  output wire [3:0]      io_rd_rob2rt_o_0_rob_tag,

  // rd_rob2rt_o_1
  output wire            io_rd_rob2rt_o_1_valid,

  // rd_rob2rt_o_1_w
  output wire            io_rd_rob2rt_o_1_w_valid,
  output wire [4:0]      io_rd_rob2rt_o_1_w_index,

  // rd_rob2rt_o_1_w
  output wire [127:0]    io_rd_rob2rt_o_1_w_data,
  output wire            io_rd_rob2rt_o_1_last_uop_valid,
  output wire [3:0]      io_rd_rob2rt_o_1_rob_tag,

  // rd_rob2rt_o_2
  output wire            io_rd_rob2rt_o_2_valid,

  // rd_rob2rt_o_2_w
  output wire            io_rd_rob2rt_o_2_w_valid,
  output wire [4:0]      io_rd_rob2rt_o_2_w_index,

  // rd_rob2rt_o_2_w
  output wire [127:0]    io_rd_rob2rt_o_2_w_data,
  output wire            io_rd_rob2rt_o_2_last_uop_valid,
  output wire [3:0]      io_rd_rob2rt_o_2_rob_tag,

  // rd_rob2rt_o_3
  output wire            io_rd_rob2rt_o_3_valid,

  // rd_rob2rt_o_3_w
  output wire            io_rd_rob2rt_o_3_w_valid,
  output wire [4:0]      io_rd_rob2rt_o_3_w_index,

  // rd_rob2rt_o_3_w
  output wire [127:0]    io_rd_rob2rt_o_3_w_data,
  output wire            io_rd_rob2rt_o_3_last_uop_valid,
  output wire [3:0]      io_rd_rob2rt_o_3_rob_tag,

  // rd_rob2rt_o_4
  output wire            io_rd_rob2rt_o_4_valid,

  // rd_rob2rt_o_4_w
  output wire            io_rd_rob2rt_o_4_w_valid,
  output wire [4:0]      io_rd_rob2rt_o_4_w_index,

  // rd_rob2rt_o_4_w
  output wire [127:0]    io_rd_rob2rt_o_4_w_data,
  output wire            io_rd_rob2rt_o_4_last_uop_valid,
  output wire [3:0]      io_rd_rob2rt_o_4_rob_tag,

  // rd_rob2rt_o_5
  output wire            io_rd_rob2rt_o_5_valid,

  // rd_rob2rt_o_5_w
  output wire            io_rd_rob2rt_o_5_w_valid,
  output wire [4:0]      io_rd_rob2rt_o_5_w_index,

  // rd_rob2rt_o_5_w
  output wire [127:0]    io_rd_rob2rt_o_5_w_data,
  output wire            io_rd_rob2rt_o_5_last_uop_valid,
  output wire [3:0]      io_rd_rob2rt_o_5_rob_tag,

  // vmeRt
  output wire            io_vmeRt_valid,
  output wire [3:0]      io_vmeRt_bits_rob_tag,
  output wire            io_vmeRt_bits_is_store,
  output wire [3:0]      io_vmeRt_bits_mask,
  output wire [3:0]      io_vmeRt_bits_idx,
  output wire [127:0]    io_vmeRt_bits_data_0_0,
  output wire [127:0]    io_vmeRt_bits_data_0_1,
  output wire [127:0]    io_vmeRt_bits_data_0_2,
  output wire [127:0]    io_vmeRt_bits_data_0_3,
  output wire [127:0]    io_vmeRt_bits_data_0_4,
  output wire [127:0]    io_vmeRt_bits_data_0_5,
  output wire [127:0]    io_vmeRt_bits_data_0_6,
  output wire [127:0]    io_vmeRt_bits_data_0_7,
  output wire [127:0]    io_vmeRt_bits_data_0_8,
  output wire [127:0]    io_vmeRt_bits_data_0_9,
  output wire [127:0]    io_vmeRt_bits_data_0_10,
  output wire [127:0]    io_vmeRt_bits_data_0_11,
  output wire [127:0]    io_vmeRt_bits_data_0_12,
  output wire [127:0]    io_vmeRt_bits_data_0_13,
  output wire [127:0]    io_vmeRt_bits_data_0_14,
  output wire [127:0]    io_vmeRt_bits_data_0_15,
  output wire [127:0]    io_vmeRt_bits_data_1_0,
  output wire [127:0]    io_vmeRt_bits_data_1_1,
  output wire [127:0]    io_vmeRt_bits_data_1_2,
  output wire [127:0]    io_vmeRt_bits_data_1_3,
  output wire [127:0]    io_vmeRt_bits_data_1_4,
  output wire [127:0]    io_vmeRt_bits_data_1_5,
  output wire [127:0]    io_vmeRt_bits_data_1_6,
  output wire [127:0]    io_vmeRt_bits_data_1_7,
  output wire [127:0]    io_vmeRt_bits_data_1_8,
  output wire [127:0]    io_vmeRt_bits_data_1_9,
  output wire [127:0]    io_vmeRt_bits_data_1_10,
  output wire [127:0]    io_vmeRt_bits_data_1_11,
  output wire [127:0]    io_vmeRt_bits_data_1_12,
  output wire [127:0]    io_vmeRt_bits_data_1_13,
  output wire [127:0]    io_vmeRt_bits_data_1_14,
  output wire [127:0]    io_vmeRt_bits_data_1_15,
  output wire [127:0]    io_vmeRt_bits_data_2_0,
  output wire [127:0]    io_vmeRt_bits_data_2_1,
  output wire [127:0]    io_vmeRt_bits_data_2_2,
  output wire [127:0]    io_vmeRt_bits_data_2_3,
  output wire [127:0]    io_vmeRt_bits_data_2_4,
  output wire [127:0]    io_vmeRt_bits_data_2_5,
  output wire [127:0]    io_vmeRt_bits_data_2_6,
  output wire [127:0]    io_vmeRt_bits_data_2_7,
  output wire [127:0]    io_vmeRt_bits_data_2_8,
  output wire [127:0]    io_vmeRt_bits_data_2_9,
  output wire [127:0]    io_vmeRt_bits_data_2_10,
  output wire [127:0]    io_vmeRt_bits_data_2_11,
  output wire [127:0]    io_vmeRt_bits_data_2_12,
  output wire [127:0]    io_vmeRt_bits_data_2_13,
  output wire [127:0]    io_vmeRt_bits_data_2_14,
  output wire [127:0]    io_vmeRt_bits_data_2_15,
  output wire [127:0]    io_vmeRt_bits_data_3_0,
  output wire [127:0]    io_vmeRt_bits_data_3_1,
  output wire [127:0]    io_vmeRt_bits_data_3_2,
  output wire [127:0]    io_vmeRt_bits_data_3_3,
  output wire [127:0]    io_vmeRt_bits_data_3_4,
  output wire [127:0]    io_vmeRt_bits_data_3_5,
  output wire [127:0]    io_vmeRt_bits_data_3_6,
  output wire [127:0]    io_vmeRt_bits_data_3_7,
  output wire [127:0]    io_vmeRt_bits_data_3_8,
  output wire [127:0]    io_vmeRt_bits_data_3_9,
  output wire [127:0]    io_vmeRt_bits_data_3_10,
  output wire [127:0]    io_vmeRt_bits_data_3_11,
  output wire [127:0]    io_vmeRt_bits_data_3_12,
  output wire [127:0]    io_vmeRt_bits_data_3_13,
  output wire [127:0]    io_vmeRt_bits_data_3_14,
  output wire [127:0]    io_vmeRt_bits_data_3_15,

  // vmeMtypeWb_0
  output wire            io_vmeMtypeWb_0_valid,
  output wire [3:0]      io_vmeMtypeWb_0_bits_rob_tag,
  output wire [31:0]     io_vmeMtypeWb_0_bits_data,

  // vmeMtypeWb_1
  output wire            io_vmeMtypeWb_1_valid,
  output wire [3:0]      io_vmeMtypeWb_1_bits_rob_tag,
  output wire [31:0]     io_vmeMtypeWb_1_bits_data,

  // vmeMtypeWb_2
  output wire            io_vmeMtypeWb_2_valid,
  output wire [3:0]      io_vmeMtypeWb_2_bits_rob_tag,
  output wire [31:0]     io_vmeMtypeWb_2_bits_data,

  // vmeMtypeWb_3
  output wire            io_vmeMtypeWb_3_valid,
  output wire [3:0]      io_vmeMtypeWb_3_bits_rob_tag,
  output wire [31:0]     io_vmeMtypeWb_3_bits_data
);

  // ① 向量控制寄存器。标量 CSR 写优先于向量核回写。饱和位会累积。
  reg [6:0] vstart;
  reg [1:0] vxrm;
  reg vxsat;
  wire vector_update, vector_sat, sat_valid, sat_event;
  wire [6:0] vector_start;
  wire [1:0] vector_rm;

  always @(posedge clock or posedge reset) begin
    if (reset) vstart <= 0;
    else if (io_csr_vstart_write_valid) vstart <= io_csr_vstart_write_bits;
    else if (vector_update) vstart <= vector_start;
    else if (io_clear_vstart) vstart <= 0;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) vxrm <= 0;
    else if (io_csr_vxrm_write_valid) vxrm <= io_csr_vxrm_write_bits;
    else if (vector_update) vxrm <= vector_rm;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) vxsat <= 0;
    else if (io_csr_vxsat_write_valid) vxsat <= io_csr_vxsat_write_bits;
    else if (sat_valid) vxsat <= vxsat || sat_event;
    else if (vector_update) vxsat <= vector_sat;
  end
  assign io_csr_vstart = vstart;
  assign io_csr_vxrm = vxrm;
  assign io_csr_vxsat = vxsat;

  // ② 同拍旁路。配置变更时抑制旧快照，直到新状态稳定。
  wire [6:0] current_start = io_csr_vstart_write_valid ? io_csr_vstart_write_bits :
                             vector_update ? vector_start : vstart;
  wire [1:0] current_rm = io_csr_vxrm_write_valid ? io_csr_vxrm_write_bits : vxrm;
  wire current_sat = io_csr_vxsat_write_valid ? io_csr_vxsat_write_bits : vxsat;
  wire start_changed = io_csr_vstart_write_valid || vector_update;
  wire config_valid;
  wire [31:0] matrix_type;
  assign io_configState_valid = config_valid && !start_changed && !io_vl_update_valid &&
                                !io_csr_vxrm_write_valid && !io_csr_vxsat_write_valid;
  assign io_configState_bits_mtype = matrix_type;
  assign io_configState_bits_mtwiden = matrix_type[1:0];

  // ③ 每组 2048 位按 16 行解包，每行 128 位。第 0 行位于最低有效位。
  wire [2047:0] tile [0:3];
  assign {
      io_vmeRt_bits_data_0_15, io_vmeRt_bits_data_0_14,
      io_vmeRt_bits_data_0_13, io_vmeRt_bits_data_0_12,
      io_vmeRt_bits_data_0_11, io_vmeRt_bits_data_0_10,
      io_vmeRt_bits_data_0_9, io_vmeRt_bits_data_0_8,
      io_vmeRt_bits_data_0_7, io_vmeRt_bits_data_0_6,
      io_vmeRt_bits_data_0_5, io_vmeRt_bits_data_0_4,
      io_vmeRt_bits_data_0_3, io_vmeRt_bits_data_0_2,
      io_vmeRt_bits_data_0_1, io_vmeRt_bits_data_0_0
  } = tile[0];
  assign {
      io_vmeRt_bits_data_1_15, io_vmeRt_bits_data_1_14,
      io_vmeRt_bits_data_1_13, io_vmeRt_bits_data_1_12,
      io_vmeRt_bits_data_1_11, io_vmeRt_bits_data_1_10,
      io_vmeRt_bits_data_1_9, io_vmeRt_bits_data_1_8,
      io_vmeRt_bits_data_1_7, io_vmeRt_bits_data_1_6,
      io_vmeRt_bits_data_1_5, io_vmeRt_bits_data_1_4,
      io_vmeRt_bits_data_1_3, io_vmeRt_bits_data_1_2,
      io_vmeRt_bits_data_1_1, io_vmeRt_bits_data_1_0
  } = tile[1];
  assign {
      io_vmeRt_bits_data_2_15, io_vmeRt_bits_data_2_14,
      io_vmeRt_bits_data_2_13, io_vmeRt_bits_data_2_12,
      io_vmeRt_bits_data_2_11, io_vmeRt_bits_data_2_10,
      io_vmeRt_bits_data_2_9, io_vmeRt_bits_data_2_8,
      io_vmeRt_bits_data_2_7, io_vmeRt_bits_data_2_6,
      io_vmeRt_bits_data_2_5, io_vmeRt_bits_data_2_4,
      io_vmeRt_bits_data_2_3, io_vmeRt_bits_data_2_2,
      io_vmeRt_bits_data_2_1, io_vmeRt_bits_data_2_0
  } = tile[2];
  assign {
      io_vmeRt_bits_data_3_15, io_vmeRt_bits_data_3_14,
      io_vmeRt_bits_data_3_13, io_vmeRt_bits_data_3_12,
      io_vmeRt_bits_data_3_11, io_vmeRt_bits_data_3_10,
      io_vmeRt_bits_data_3_9, io_vmeRt_bits_data_3_8,
      io_vmeRt_bits_data_3_7, io_vmeRt_bits_data_3_6,
      io_vmeRt_bits_data_3_5, io_vmeRt_bits_data_3_4,
      io_vmeRt_bits_data_3_3, io_vmeRt_bits_data_3_2,
      io_vmeRt_bits_data_3_1, io_vmeRt_bits_data_3_0
  } = tile[3];

  // ④ 数据端口按功能分组。
  RvvCoreWrapper rvvCoreWrapper (
    // 时钟、配置及控制
    .clk                                 (clock),
    .rstn                                (!reset),
    .vstart                              (current_start),
    .vstart_valid                        (start_changed),
    .vxrm                                (current_rm),
    .vxsat                               (current_sat),
    .frm                                 (io_csr_frm),
    .flush                               (io_flush),
    .lsu_vl_update_valid                 (io_vl_update_valid),
    .lsu_vl_update_data                  (io_vl_update_bits),
    .frs_0                               (io_frs_0),
    .frs_1                               (io_frs_1),
    .frs_2                               (io_frs_2),
    .frs_3                               (io_frs_3),
    .rvv_idle                            (io_rvv_idle),
    .queue_capacity                      (io_queue_capacity),

    // 四路发射
    .inst_0_valid                        (io_inst_0_valid),
    .inst_0_bits_pc                      (io_inst_0_bits_pc),
    .inst_0_bits_opcode                  (io_inst_0_bits_opcode),
    .inst_0_bits_bits                    (io_inst_0_bits_bits),
    .inst_0_bits_rob_tag                 (io_inst_0_bits_rob_tag),
    .inst_1_valid                        (io_inst_1_valid),
    .inst_1_bits_pc                      (io_inst_1_bits_pc),
    .inst_1_bits_opcode                  (io_inst_1_bits_opcode),
    .inst_1_bits_bits                    (io_inst_1_bits_bits),
    .inst_1_bits_rob_tag                 (io_inst_1_bits_rob_tag),
    .inst_2_valid                        (io_inst_2_valid),
    .inst_2_bits_pc                      (io_inst_2_bits_pc),
    .inst_2_bits_opcode                  (io_inst_2_bits_opcode),
    .inst_2_bits_bits                    (io_inst_2_bits_bits),
    .inst_2_bits_rob_tag                 (io_inst_2_bits_rob_tag),
    .inst_3_valid                        (io_inst_3_valid),
    .inst_3_bits_pc                      (io_inst_3_bits_pc),
    .inst_3_bits_opcode                  (io_inst_3_bits_opcode),
    .inst_3_bits_bits                    (io_inst_3_bits_bits),
    .inst_3_bits_rob_tag                 (io_inst_3_bits_rob_tag),
    .inst_0_ready                        (io_inst_0_ready),
    .inst_1_ready                        (io_inst_1_ready),
    .inst_2_ready                        (io_inst_2_ready),
    .inst_3_ready                        (io_inst_3_ready),

    // 标量源操作数
    .rs_0_valid                          (io_rs_0_valid),
    .rs_0_data                           (io_rs_0_data),
    .rs_1_valid                          (io_rs_1_valid),
    .rs_1_data                           (io_rs_1_data),
    .rs_2_valid                          (io_rs_2_valid),
    .rs_2_data                           (io_rs_2_data),
    .rs_3_valid                          (io_rs_3_valid),
    .rs_3_data                           (io_rs_3_data),
    .rs_4_valid                          (io_rs_4_valid),
    .rs_4_data                           (io_rs_4_data),
    .rs_5_valid                          (io_rs_5_valid),
    .rs_5_data                           (io_rs_5_data),
    .rs_6_valid                          (io_rs_6_valid),
    .rs_6_data                           (io_rs_6_data),
    .rs_7_valid                          (io_rs_7_valid),
    .rs_7_data                           (io_rs_7_data),

    // 标量写回
    .rd_0_valid                          (io_rd_0_valid),
    .rd_0_bits_addr                      (io_rd_0_bits_addr),
    .rd_0_bits_data                      (io_rd_0_bits_data),
    .rd_1_valid                          (io_rd_1_valid),
    .rd_1_bits_addr                      (io_rd_1_bits_addr),
    .rd_1_bits_data                      (io_rd_1_bits_data),
    .rd_2_valid                          (io_rd_2_valid),
    .rd_2_bits_addr                      (io_rd_2_bits_addr),
    .rd_2_bits_data                      (io_rd_2_bits_data),
    .rd_3_valid                          (io_rd_3_valid),
    .rd_3_bits_addr                      (io_rd_3_bits_addr),
    .rd_3_bits_data                      (io_rd_3_bits_data),

    // 异步完成
    .async_rd_valid                      (io_async_rd_valid),
    .async_rd_bits_addr                  (io_async_rd_bits_addr),
    .async_rd_bits_data                  (io_async_rd_bits_data),
    .async_rd_ready                      (io_async_rd_ready),
    .async_frd_valid                     (io_async_frd_valid),
    .async_frd_bits_addr                 (io_async_frd_bits_addr),
    .async_frd_bits_data                 (io_async_frd_bits_data),
    .async_frd_ready                     (io_async_frd_ready),

    // 送往访存，第二路停用
    .rvv2lsu_0_valid                     (io_rvv2lsu_0_valid),
    .rvv2lsu_0_bits_idx_valid            (io_rvv2lsu_0_bits_idx_valid),
    .rvv2lsu_0_bits_idx_bits_data        (io_rvv2lsu_0_bits_idx_bits_data),
    .rvv2lsu_0_bits_vregfile_valid       (io_rvv2lsu_0_bits_vregfile_valid),
    .rvv2lsu_0_bits_vregfile_bits_data   (io_rvv2lsu_0_bits_vregfile_bits_data),
    .rvv2lsu_0_bits_mask_valid           (io_rvv2lsu_0_bits_mask_valid),
    .rvv2lsu_0_bits_mask_bits            (io_rvv2lsu_0_bits_mask_bits),
    .rvv2lsu_0_ready                     (io_rvv2lsu_0_ready),
    .rvv2lsu_1_ready                     (1'b0),

    // 访存返回，第二路停用
    .lsu2rvv_0_valid                     (io_lsu2rvv_0_valid),
    .lsu2rvv_0_bits_addr                 (io_lsu2rvv_0_bits_addr),
    .lsu2rvv_0_bits_data                 (io_lsu2rvv_0_bits_data),
    .lsu2rvv_0_bits_last                 (io_lsu2rvv_0_bits_last),
    .lsu2rvv_0_bits_ff_tail_index        (io_lsu2rvv_0_bits_ff_tail_index),
    .lsu2rvv_0_ready                     (io_lsu2rvv_0_ready),
    .lsu2rvv_1_valid                     (1'b0),
    .lsu2rvv_1_bits_addr                 (5'b0),
    .lsu2rvv_1_bits_data                 (128'b0),
    .lsu2rvv_1_bits_last                 (1'b0),
    .lsu2rvv_1_bits_ff_tail_index        (5'b0),
    .lsu2vme_valid                       (io_lsu2vme_valid),
    .lsu2vme_bits_data                   (io_lsu2vme_bits_data),
    .lsu2vme_ready                       (io_lsu2vme_ready),

    // 矩阵结果
    .vme2lsu_valid                       (io_vme2lsu_valid),
    .vme2lsu_bits_data                   (io_vme2lsu_bits_data),
    .vme2lsu_ready                       (io_vme2lsu_ready),
    .vmeMtypeWb_0_valid                  (io_vmeMtypeWb_0_valid),
    .vmeMtypeWb_0_bits_data              (io_vmeMtypeWb_0_bits_data),
    .vmeMtypeWb_0_bits_rob_tag           (io_vmeMtypeWb_0_bits_rob_tag),
    .vmeMtypeWb_1_valid                  (io_vmeMtypeWb_1_valid),
    .vmeMtypeWb_1_bits_data              (io_vmeMtypeWb_1_bits_data),
    .vmeMtypeWb_1_bits_rob_tag           (io_vmeMtypeWb_1_bits_rob_tag),
    .vmeMtypeWb_2_valid                  (io_vmeMtypeWb_2_valid),
    .vmeMtypeWb_2_bits_data              (io_vmeMtypeWb_2_bits_data),
    .vmeMtypeWb_2_bits_rob_tag           (io_vmeMtypeWb_2_bits_rob_tag),
    .vmeMtypeWb_3_valid                  (io_vmeMtypeWb_3_valid),
    .vmeMtypeWb_3_bits_data              (io_vmeMtypeWb_3_bits_data),
    .vmeMtypeWb_3_bits_rob_tag           (io_vmeMtypeWb_3_bits_rob_tag),
    .vmeRt_valid                         (io_vmeRt_valid),
    .vmeRt_rob_tag                       (io_vmeRt_bits_rob_tag),
    .vmeRt_is_store                      (io_vmeRt_bits_is_store),
    .vmeRt_mask                          (io_vmeRt_bits_mask),
    .vmeRt_idx                           (io_vmeRt_bits_idx),
    .vmeRt_data_0                        (tile[0]),
    .vmeRt_data_1                        (tile[1]),
    .vmeRt_data_2                        (tile[2]),
    .vmeRt_data_3                        (tile[3]),

    // 向量状态回写
    .vcsr_valid                          (vector_update),
    .vcsr_vstart                         (vector_start),
    .vcsr_xrm                            (vector_rm),
    .vcsr_vxsat                          (vector_sat),
    .vcsr_ready                          (1'b1),

    // 配置快照
    .configStateValid                    (config_valid),
    .configVl                            (io_configState_bits_vl),
    .configVstart                        (io_configState_bits_vstart),
    .configMa                            (io_configState_bits_ma),
    .configTa                            (io_configState_bits_ta),
    .configSew                           (io_configState_bits_sew),
    .configLmul                          (io_configState_bits_lmul),
    .configLmulOrig                      (io_configState_bits_lmul_orig),
    .configVill                          (io_configState_bits_vill),
    .configAltfmt                        (io_configState_bits_altfmt),
    .configMtype                         (matrix_type),

    // 退休信息，未消费的输出省略
    .rd_rob2rt_o_0_valid                 (io_rd_rob2rt_o_0_valid),
    .rd_rob2rt_o_0_w_valid               (io_rd_rob2rt_o_0_w_valid),
    .rd_rob2rt_o_0_w_index               (io_rd_rob2rt_o_0_w_index),
    .rd_rob2rt_o_0_w_data                (io_rd_rob2rt_o_0_w_data),
    .rd_rob2rt_o_0_last_uop_valid        (io_rd_rob2rt_o_0_last_uop_valid),
    .rd_rob2rt_o_0_rob_tag               (io_rd_rob2rt_o_0_rob_tag),
    .rd_rob2rt_o_1_valid                 (io_rd_rob2rt_o_1_valid),
    .rd_rob2rt_o_1_w_valid               (io_rd_rob2rt_o_1_w_valid),
    .rd_rob2rt_o_1_w_index               (io_rd_rob2rt_o_1_w_index),
    .rd_rob2rt_o_1_w_data                (io_rd_rob2rt_o_1_w_data),
    .rd_rob2rt_o_1_last_uop_valid        (io_rd_rob2rt_o_1_last_uop_valid),
    .rd_rob2rt_o_1_rob_tag               (io_rd_rob2rt_o_1_rob_tag),
    .rd_rob2rt_o_2_valid                 (io_rd_rob2rt_o_2_valid),
    .rd_rob2rt_o_2_w_valid               (io_rd_rob2rt_o_2_w_valid),
    .rd_rob2rt_o_2_w_index               (io_rd_rob2rt_o_2_w_index),
    .rd_rob2rt_o_2_w_data                (io_rd_rob2rt_o_2_w_data),
    .rd_rob2rt_o_2_last_uop_valid        (io_rd_rob2rt_o_2_last_uop_valid),
    .rd_rob2rt_o_2_rob_tag               (io_rd_rob2rt_o_2_rob_tag),
    .rd_rob2rt_o_3_valid                 (io_rd_rob2rt_o_3_valid),
    .rd_rob2rt_o_3_w_valid               (io_rd_rob2rt_o_3_w_valid),
    .rd_rob2rt_o_3_w_index               (io_rd_rob2rt_o_3_w_index),
    .rd_rob2rt_o_3_w_data                (io_rd_rob2rt_o_3_w_data),
    .rd_rob2rt_o_3_last_uop_valid        (io_rd_rob2rt_o_3_last_uop_valid),
    .rd_rob2rt_o_3_rob_tag               (io_rd_rob2rt_o_3_rob_tag),
    .rd_rob2rt_o_4_valid                 (io_rd_rob2rt_o_4_valid),
    .rd_rob2rt_o_4_w_valid               (io_rd_rob2rt_o_4_w_valid),
    .rd_rob2rt_o_4_w_index               (io_rd_rob2rt_o_4_w_index),
    .rd_rob2rt_o_4_w_data                (io_rd_rob2rt_o_4_w_data),
    .rd_rob2rt_o_4_last_uop_valid        (io_rd_rob2rt_o_4_last_uop_valid),
    .rd_rob2rt_o_4_rob_tag               (io_rd_rob2rt_o_4_rob_tag),
    .rd_rob2rt_o_5_valid                 (io_rd_rob2rt_o_5_valid),
    .rd_rob2rt_o_5_w_valid               (io_rd_rob2rt_o_5_w_valid),
    .rd_rob2rt_o_5_w_index               (io_rd_rob2rt_o_5_w_index),
    .rd_rob2rt_o_5_w_data                (io_rd_rob2rt_o_5_w_data),
    .rd_rob2rt_o_5_last_uop_valid        (io_rd_rob2rt_o_5_last_uop_valid),
    .rd_rob2rt_o_5_rob_tag               (io_rd_rob2rt_o_5_rob_tag),

    // 陷阱
    .trap_valid                          (io_trap_valid),
    .trap_bits_pc                        (io_trap_bits_pc),
    .trap_bits_opcode                    (io_trap_bits_opcode),
    .trap_bits_bits                      (io_trap_bits_bits),
    .trap_bits_rob_tag                   (io_trap_bits_rob_tag),

    // 饱和与浮点标志
    .wr_vxsat_valid_o                    (sat_valid),
    .wr_vxsat_o                          (sat_event),
    .wr_fflags_valid_o                   (io_csr_fflags_valid),
    .wr_fflags_o                         (io_csr_fflags_bits)
  );
endmodule
