// Coral M4 · RetirementBuffer
// 原始实现  hdl/chisel/src/coralnpu/RetirementBuffer.scala
// 四路发射 → 16 项环形指令队列 → 数据与控制流分别确认 → 最多八路顺序退休。
// 先看 ① 和 ⑧ 的指针及提交，再看 ⑥ 的完成判定。物理标签在队列移动时保持不变。
module RetirementBuffer (
  input  wire            clock,
  input  wire            reset,

  // inst_0
  input  wire            io_inst_0_ready,
  input  wire            io_inst_0_valid,
  input  wire [31:0]     io_inst_0_bits_addr,
  input  wire [31:0]     io_inst_0_bits_inst,

  // inst_1
  input  wire            io_inst_1_ready,
  input  wire            io_inst_1_valid,
  input  wire [31:0]     io_inst_1_bits_addr,
  input  wire [31:0]     io_inst_1_bits_inst,

  // inst_2
  input  wire            io_inst_2_ready,
  input  wire            io_inst_2_valid,
  input  wire [31:0]     io_inst_2_bits_addr,
  input  wire [31:0]     io_inst_2_bits_inst,

  // inst_3
  input  wire            io_inst_3_ready,
  input  wire            io_inst_3_valid,
  input  wire [31:0]     io_inst_3_bits_addr,
  input  wire [31:0]     io_inst_3_bits_inst,
  input  wire [31:0]     io_targets_0,
  input  wire [31:0]     io_targets_1,
  input  wire [31:0]     io_targets_2,
  input  wire [31:0]     io_targets_3,
  input  wire [31:0]     io_jalrTargets_0,
  input  wire [31:0]     io_jalrTargets_1,
  input  wire [31:0]     io_jalrTargets_2,
  input  wire [31:0]     io_jalrTargets_3,
  input  wire            io_jump_0,
  input  wire            io_jump_1,
  input  wire            io_jump_2,
  input  wire            io_jump_3,
  input  wire            io_branch_0,
  input  wire            io_branch_1,
  input  wire            io_branch_2,
  input  wire            io_branch_3,
  input  wire            io_storeComplete_valid,
  input  wire [31:0]     io_storeComplete_bits,
  input  wire            io_writeAddrScalar_0_valid,
  input  wire [4:0]      io_writeAddrScalar_0_addr,
  input  wire            io_writeAddrScalar_1_valid,
  input  wire [4:0]      io_writeAddrScalar_1_addr,
  input  wire            io_writeAddrScalar_2_valid,
  input  wire [4:0]      io_writeAddrScalar_2_addr,
  input  wire            io_writeAddrScalar_3_valid,
  input  wire [4:0]      io_writeAddrScalar_3_addr,

  // writeDataScalar_0
  input  wire            io_writeDataScalar_0_valid,
  input  wire [4:0]      io_writeDataScalar_0_bits_addr,
  input  wire [31:0]     io_writeDataScalar_0_bits_data,

  // writeDataScalar_1
  input  wire            io_writeDataScalar_1_valid,
  input  wire [4:0]      io_writeDataScalar_1_bits_addr,
  input  wire [31:0]     io_writeDataScalar_1_bits_data,

  // writeDataScalar_2
  input  wire            io_writeDataScalar_2_valid,
  input  wire [4:0]      io_writeDataScalar_2_bits_addr,
  input  wire [31:0]     io_writeDataScalar_2_bits_data,

  // writeDataScalar_3
  input  wire            io_writeDataScalar_3_valid,
  input  wire [4:0]      io_writeDataScalar_3_bits_addr,
  input  wire [31:0]     io_writeDataScalar_3_bits_data,

  // writeDataScalar_4
  input  wire            io_writeDataScalar_4_valid,
  input  wire [4:0]      io_writeDataScalar_4_bits_addr,
  input  wire [31:0]     io_writeDataScalar_4_bits_data,

  // writeDataScalar_5
  input  wire            io_writeDataScalar_5_valid,
  input  wire [4:0]      io_writeDataScalar_5_bits_addr,
  input  wire [31:0]     io_writeDataScalar_5_bits_data,
  input  wire            io_writeAddrFloat_valid,
  input  wire [4:0]      io_writeAddrFloat_addr,

  // writeDataFloat_0
  input  wire            io_writeDataFloat_0_valid,
  input  wire [4:0]      io_writeDataFloat_0_bits_addr,
  input  wire [31:0]     io_writeDataFloat_0_bits_data,

  // writeDataFloat_1
  input  wire            io_writeDataFloat_1_valid,
  input  wire [4:0]      io_writeDataFloat_1_bits_addr,
  input  wire [31:0]     io_writeDataFloat_1_bits_data,
  input  wire            io_writeAddrVector_0_valid,
  input  wire [4:0]      io_writeAddrVector_0_addr,
  input  wire            io_writeAddrVector_1_valid,
  input  wire [4:0]      io_writeAddrVector_1_addr,
  input  wire            io_writeAddrVector_2_valid,
  input  wire [4:0]      io_writeAddrVector_2_addr,
  input  wire            io_writeAddrVector_3_valid,
  input  wire [4:0]      io_writeAddrVector_3_addr,

  // writeDataVector_0
  input  wire            io_writeDataVector_0_valid,
  input  wire            io_writeDataVector_0_bits_w_valid,
  input  wire [4:0]      io_writeDataVector_0_bits_addr,
  input  wire [127:0]    io_writeDataVector_0_bits_data,
  input  wire            io_writeDataVector_0_bits_last_uop_valid,
  input  wire [3:0]      io_writeDataVector_0_bits_rob_tag,

  // writeDataVector_1
  input  wire            io_writeDataVector_1_valid,
  input  wire            io_writeDataVector_1_bits_w_valid,
  input  wire [4:0]      io_writeDataVector_1_bits_addr,
  input  wire [127:0]    io_writeDataVector_1_bits_data,
  input  wire            io_writeDataVector_1_bits_last_uop_valid,
  input  wire [3:0]      io_writeDataVector_1_bits_rob_tag,

  // writeDataVector_2
  input  wire            io_writeDataVector_2_valid,
  input  wire            io_writeDataVector_2_bits_w_valid,
  input  wire [4:0]      io_writeDataVector_2_bits_addr,
  input  wire [127:0]    io_writeDataVector_2_bits_data,
  input  wire            io_writeDataVector_2_bits_last_uop_valid,
  input  wire [3:0]      io_writeDataVector_2_bits_rob_tag,

  // writeDataVector_3
  input  wire            io_writeDataVector_3_valid,
  input  wire            io_writeDataVector_3_bits_w_valid,
  input  wire [4:0]      io_writeDataVector_3_bits_addr,
  input  wire [127:0]    io_writeDataVector_3_bits_data,
  input  wire            io_writeDataVector_3_bits_last_uop_valid,
  input  wire [3:0]      io_writeDataVector_3_bits_rob_tag,

  // writeDataVector_4
  input  wire            io_writeDataVector_4_valid,
  input  wire            io_writeDataVector_4_bits_w_valid,
  input  wire [4:0]      io_writeDataVector_4_bits_addr,
  input  wire [127:0]    io_writeDataVector_4_bits_data,
  input  wire            io_writeDataVector_4_bits_last_uop_valid,
  input  wire [3:0]      io_writeDataVector_4_bits_rob_tag,

  // writeDataVector_5
  input  wire            io_writeDataVector_5_valid,
  input  wire            io_writeDataVector_5_bits_w_valid,
  input  wire [4:0]      io_writeDataVector_5_bits_addr,
  input  wire [127:0]    io_writeDataVector_5_bits_data,
  input  wire            io_writeDataVector_5_bits_last_uop_valid,
  input  wire [3:0]      io_writeDataVector_5_bits_rob_tag,
  output wire [3:0]      io_enqPtr,

  // fault
  input  wire            io_fault_valid,
  input  wire [31:0]     io_fault_bits_mepc,
  input  wire [31:0]     io_fault_bits_mtval,
  input  wire [31:0]     io_fault_bits_mcause,
  input  wire            io_fault_bits_decode,
  input  wire            io_fault_bits_is_rvv,
  input  wire [3:0]      io_fault_bits_rob_tag,
  output wire [4:0]      io_nSpace,
  output wire [3:0]      io_nRetired,
  output wire            io_empty,
  output wire            io_trapPending,
  output wire            io_trapRetired,
  input  wire            io_isVector_0,
  input  wire            io_isVector_1,
  input  wire            io_isVector_2,
  input  wire            io_isVector_3,
  input  wire            io_isTile_0,
  input  wire            io_isTile_1,
  input  wire            io_isTile_2,
  input  wire            io_isTile_3,
  output wire            io_clearVstart,

  // writeDataTile
  input  wire            io_writeDataTile_valid,
  input  wire [3:0]      io_writeDataTile_bits_rob_tag,
  input  wire            io_writeDataTile_bits_is_store,
  input  wire [3:0]      io_writeDataTile_bits_mask,
  input  wire [3:0]      io_writeDataTile_bits_idx,
  input  wire [127:0]    io_writeDataTile_bits_data_0_0,
  input  wire [127:0]    io_writeDataTile_bits_data_0_1,
  input  wire [127:0]    io_writeDataTile_bits_data_0_2,
  input  wire [127:0]    io_writeDataTile_bits_data_0_3,
  input  wire [127:0]    io_writeDataTile_bits_data_0_4,
  input  wire [127:0]    io_writeDataTile_bits_data_0_5,
  input  wire [127:0]    io_writeDataTile_bits_data_0_6,
  input  wire [127:0]    io_writeDataTile_bits_data_0_7,
  input  wire [127:0]    io_writeDataTile_bits_data_0_8,
  input  wire [127:0]    io_writeDataTile_bits_data_0_9,
  input  wire [127:0]    io_writeDataTile_bits_data_0_10,
  input  wire [127:0]    io_writeDataTile_bits_data_0_11,
  input  wire [127:0]    io_writeDataTile_bits_data_0_12,
  input  wire [127:0]    io_writeDataTile_bits_data_0_13,
  input  wire [127:0]    io_writeDataTile_bits_data_0_14,
  input  wire [127:0]    io_writeDataTile_bits_data_0_15,
  input  wire [127:0]    io_writeDataTile_bits_data_1_0,
  input  wire [127:0]    io_writeDataTile_bits_data_1_1,
  input  wire [127:0]    io_writeDataTile_bits_data_1_2,
  input  wire [127:0]    io_writeDataTile_bits_data_1_3,
  input  wire [127:0]    io_writeDataTile_bits_data_1_4,
  input  wire [127:0]    io_writeDataTile_bits_data_1_5,
  input  wire [127:0]    io_writeDataTile_bits_data_1_6,
  input  wire [127:0]    io_writeDataTile_bits_data_1_7,
  input  wire [127:0]    io_writeDataTile_bits_data_1_8,
  input  wire [127:0]    io_writeDataTile_bits_data_1_9,
  input  wire [127:0]    io_writeDataTile_bits_data_1_10,
  input  wire [127:0]    io_writeDataTile_bits_data_1_11,
  input  wire [127:0]    io_writeDataTile_bits_data_1_12,
  input  wire [127:0]    io_writeDataTile_bits_data_1_13,
  input  wire [127:0]    io_writeDataTile_bits_data_1_14,
  input  wire [127:0]    io_writeDataTile_bits_data_1_15,
  input  wire [127:0]    io_writeDataTile_bits_data_2_0,
  input  wire [127:0]    io_writeDataTile_bits_data_2_1,
  input  wire [127:0]    io_writeDataTile_bits_data_2_2,
  input  wire [127:0]    io_writeDataTile_bits_data_2_3,
  input  wire [127:0]    io_writeDataTile_bits_data_2_4,
  input  wire [127:0]    io_writeDataTile_bits_data_2_5,
  input  wire [127:0]    io_writeDataTile_bits_data_2_6,
  input  wire [127:0]    io_writeDataTile_bits_data_2_7,
  input  wire [127:0]    io_writeDataTile_bits_data_2_8,
  input  wire [127:0]    io_writeDataTile_bits_data_2_9,
  input  wire [127:0]    io_writeDataTile_bits_data_2_10,
  input  wire [127:0]    io_writeDataTile_bits_data_2_11,
  input  wire [127:0]    io_writeDataTile_bits_data_2_12,
  input  wire [127:0]    io_writeDataTile_bits_data_2_13,
  input  wire [127:0]    io_writeDataTile_bits_data_2_14,
  input  wire [127:0]    io_writeDataTile_bits_data_2_15,
  input  wire [127:0]    io_writeDataTile_bits_data_3_0,
  input  wire [127:0]    io_writeDataTile_bits_data_3_1,
  input  wire [127:0]    io_writeDataTile_bits_data_3_2,
  input  wire [127:0]    io_writeDataTile_bits_data_3_3,
  input  wire [127:0]    io_writeDataTile_bits_data_3_4,
  input  wire [127:0]    io_writeDataTile_bits_data_3_5,
  input  wire [127:0]    io_writeDataTile_bits_data_3_6,
  input  wire [127:0]    io_writeDataTile_bits_data_3_7,
  input  wire [127:0]    io_writeDataTile_bits_data_3_8,
  input  wire [127:0]    io_writeDataTile_bits_data_3_9,
  input  wire [127:0]    io_writeDataTile_bits_data_3_10,
  input  wire [127:0]    io_writeDataTile_bits_data_3_11,
  input  wire [127:0]    io_writeDataTile_bits_data_3_12,
  input  wire [127:0]    io_writeDataTile_bits_data_3_13,
  input  wire [127:0]    io_writeDataTile_bits_data_3_14,
  input  wire [127:0]    io_writeDataTile_bits_data_3_15,

  // vmeMtypeWb_0
  input  wire            io_vmeMtypeWb_0_valid,
  input  wire [3:0]      io_vmeMtypeWb_0_bits_rob_tag,
  input  wire [31:0]     io_vmeMtypeWb_0_bits_data,

  // vmeMtypeWb_1
  input  wire            io_vmeMtypeWb_1_valid,
  input  wire [3:0]      io_vmeMtypeWb_1_bits_rob_tag,
  input  wire [31:0]     io_vmeMtypeWb_1_bits_data,

  // vmeMtypeWb_2
  input  wire            io_vmeMtypeWb_2_valid,
  input  wire [3:0]      io_vmeMtypeWb_2_bits_rob_tag,
  input  wire [31:0]     io_vmeMtypeWb_2_bits_data,

  // vmeMtypeWb_3
  input  wire            io_vmeMtypeWb_3_valid,
  input  wire [3:0]      io_vmeMtypeWb_3_bits_rob_tag,
  input  wire [31:0]     io_vmeMtypeWb_3_bits_data,

  // debug_inst_0
  output wire            io_debug_inst_0_valid,
  output wire [31:0]     io_debug_inst_0_bits_pc,
  output wire [31:0]     io_debug_inst_0_bits_inst,
  output wire [6:0]      io_debug_inst_0_bits_idx,
  output wire [127:0]    io_debug_inst_0_bits_data,
  output wire            io_debug_inst_0_bits_vecWrites_0_valid,
  output wire [127:0]    io_debug_inst_0_bits_vecWrites_0_bits_data,
  output wire [4:0]      io_debug_inst_0_bits_vecWrites_0_bits_idx,
  output wire            io_debug_inst_0_bits_vecWrites_1_valid,
  output wire [127:0]    io_debug_inst_0_bits_vecWrites_1_bits_data,
  output wire [4:0]      io_debug_inst_0_bits_vecWrites_1_bits_idx,
  output wire            io_debug_inst_0_bits_vecWrites_2_valid,
  output wire [127:0]    io_debug_inst_0_bits_vecWrites_2_bits_data,
  output wire [4:0]      io_debug_inst_0_bits_vecWrites_2_bits_idx,
  output wire            io_debug_inst_0_bits_vecWrites_3_valid,
  output wire [127:0]    io_debug_inst_0_bits_vecWrites_3_bits_data,
  output wire [4:0]      io_debug_inst_0_bits_vecWrites_3_bits_idx,
  output wire            io_debug_inst_0_bits_vecWrites_4_valid,
  output wire [127:0]    io_debug_inst_0_bits_vecWrites_4_bits_data,
  output wire [4:0]      io_debug_inst_0_bits_vecWrites_4_bits_idx,
  output wire            io_debug_inst_0_bits_vecWrites_5_valid,
  output wire [127:0]    io_debug_inst_0_bits_vecWrites_5_bits_data,
  output wire [4:0]      io_debug_inst_0_bits_vecWrites_5_bits_idx,
  output wire            io_debug_inst_0_bits_vecWrites_6_valid,
  output wire [127:0]    io_debug_inst_0_bits_vecWrites_6_bits_data,
  output wire [4:0]      io_debug_inst_0_bits_vecWrites_6_bits_idx,
  output wire            io_debug_inst_0_bits_vecWrites_7_valid,
  output wire [127:0]    io_debug_inst_0_bits_vecWrites_7_bits_data,
  output wire [4:0]      io_debug_inst_0_bits_vecWrites_7_bits_idx,
  output wire            io_debug_inst_0_bits_tileWrites_0_valid,
  output wire [3:0]      io_debug_inst_0_bits_tileWrites_0_bits_idx,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_0,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_1,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_2,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_3,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_4,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_5,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_6,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_7,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_8,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_9,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_10,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_11,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_12,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_13,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_14,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_0_bits_data_15,
  output wire            io_debug_inst_0_bits_tileWrites_1_valid,
  output wire [3:0]      io_debug_inst_0_bits_tileWrites_1_bits_idx,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_0,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_1,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_2,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_3,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_4,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_5,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_6,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_7,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_8,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_9,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_10,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_11,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_12,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_13,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_14,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_1_bits_data_15,
  output wire            io_debug_inst_0_bits_tileWrites_2_valid,
  output wire [3:0]      io_debug_inst_0_bits_tileWrites_2_bits_idx,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_0,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_1,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_2,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_3,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_4,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_5,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_6,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_7,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_8,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_9,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_10,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_11,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_12,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_13,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_14,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_2_bits_data_15,
  output wire            io_debug_inst_0_bits_tileWrites_3_valid,
  output wire [3:0]      io_debug_inst_0_bits_tileWrites_3_bits_idx,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_0,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_1,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_2,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_3,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_4,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_5,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_6,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_7,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_8,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_9,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_10,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_11,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_12,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_13,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_14,
  output wire [127:0]    io_debug_inst_0_bits_tileWrites_3_bits_data_15,
  output wire            io_debug_inst_0_bits_mtype_valid,
  output wire [31:0]     io_debug_inst_0_bits_mtype_bits,
  output wire            io_debug_inst_0_bits_trap,

  // debug_inst_1
  output wire            io_debug_inst_1_valid,
  output wire [31:0]     io_debug_inst_1_bits_pc,
  output wire [31:0]     io_debug_inst_1_bits_inst,
  output wire [6:0]      io_debug_inst_1_bits_idx,
  output wire [127:0]    io_debug_inst_1_bits_data,
  output wire            io_debug_inst_1_bits_vecWrites_0_valid,
  output wire [127:0]    io_debug_inst_1_bits_vecWrites_0_bits_data,
  output wire [4:0]      io_debug_inst_1_bits_vecWrites_0_bits_idx,
  output wire            io_debug_inst_1_bits_vecWrites_1_valid,
  output wire [127:0]    io_debug_inst_1_bits_vecWrites_1_bits_data,
  output wire [4:0]      io_debug_inst_1_bits_vecWrites_1_bits_idx,
  output wire            io_debug_inst_1_bits_vecWrites_2_valid,
  output wire [127:0]    io_debug_inst_1_bits_vecWrites_2_bits_data,
  output wire [4:0]      io_debug_inst_1_bits_vecWrites_2_bits_idx,
  output wire            io_debug_inst_1_bits_vecWrites_3_valid,
  output wire [127:0]    io_debug_inst_1_bits_vecWrites_3_bits_data,
  output wire [4:0]      io_debug_inst_1_bits_vecWrites_3_bits_idx,
  output wire            io_debug_inst_1_bits_vecWrites_4_valid,
  output wire [127:0]    io_debug_inst_1_bits_vecWrites_4_bits_data,
  output wire [4:0]      io_debug_inst_1_bits_vecWrites_4_bits_idx,
  output wire            io_debug_inst_1_bits_vecWrites_5_valid,
  output wire [127:0]    io_debug_inst_1_bits_vecWrites_5_bits_data,
  output wire [4:0]      io_debug_inst_1_bits_vecWrites_5_bits_idx,
  output wire            io_debug_inst_1_bits_vecWrites_6_valid,
  output wire [127:0]    io_debug_inst_1_bits_vecWrites_6_bits_data,
  output wire [4:0]      io_debug_inst_1_bits_vecWrites_6_bits_idx,
  output wire            io_debug_inst_1_bits_vecWrites_7_valid,
  output wire [127:0]    io_debug_inst_1_bits_vecWrites_7_bits_data,
  output wire [4:0]      io_debug_inst_1_bits_vecWrites_7_bits_idx,
  output wire            io_debug_inst_1_bits_tileWrites_0_valid,
  output wire [3:0]      io_debug_inst_1_bits_tileWrites_0_bits_idx,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_0,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_1,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_2,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_3,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_4,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_5,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_6,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_7,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_8,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_9,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_10,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_11,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_12,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_13,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_14,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_0_bits_data_15,
  output wire            io_debug_inst_1_bits_tileWrites_1_valid,
  output wire [3:0]      io_debug_inst_1_bits_tileWrites_1_bits_idx,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_0,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_1,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_2,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_3,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_4,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_5,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_6,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_7,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_8,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_9,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_10,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_11,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_12,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_13,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_14,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_1_bits_data_15,
  output wire            io_debug_inst_1_bits_tileWrites_2_valid,
  output wire [3:0]      io_debug_inst_1_bits_tileWrites_2_bits_idx,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_0,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_1,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_2,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_3,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_4,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_5,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_6,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_7,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_8,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_9,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_10,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_11,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_12,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_13,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_14,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_2_bits_data_15,
  output wire            io_debug_inst_1_bits_tileWrites_3_valid,
  output wire [3:0]      io_debug_inst_1_bits_tileWrites_3_bits_idx,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_0,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_1,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_2,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_3,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_4,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_5,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_6,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_7,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_8,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_9,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_10,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_11,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_12,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_13,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_14,
  output wire [127:0]    io_debug_inst_1_bits_tileWrites_3_bits_data_15,
  output wire            io_debug_inst_1_bits_mtype_valid,
  output wire [31:0]     io_debug_inst_1_bits_mtype_bits,
  output wire            io_debug_inst_1_bits_trap,

  // debug_inst_2
  output wire            io_debug_inst_2_valid,
  output wire [31:0]     io_debug_inst_2_bits_pc,
  output wire [31:0]     io_debug_inst_2_bits_inst,
  output wire [6:0]      io_debug_inst_2_bits_idx,
  output wire [127:0]    io_debug_inst_2_bits_data,
  output wire            io_debug_inst_2_bits_vecWrites_0_valid,
  output wire [127:0]    io_debug_inst_2_bits_vecWrites_0_bits_data,
  output wire [4:0]      io_debug_inst_2_bits_vecWrites_0_bits_idx,
  output wire            io_debug_inst_2_bits_vecWrites_1_valid,
  output wire [127:0]    io_debug_inst_2_bits_vecWrites_1_bits_data,
  output wire [4:0]      io_debug_inst_2_bits_vecWrites_1_bits_idx,
  output wire            io_debug_inst_2_bits_vecWrites_2_valid,
  output wire [127:0]    io_debug_inst_2_bits_vecWrites_2_bits_data,
  output wire [4:0]      io_debug_inst_2_bits_vecWrites_2_bits_idx,
  output wire            io_debug_inst_2_bits_vecWrites_3_valid,
  output wire [127:0]    io_debug_inst_2_bits_vecWrites_3_bits_data,
  output wire [4:0]      io_debug_inst_2_bits_vecWrites_3_bits_idx,
  output wire            io_debug_inst_2_bits_vecWrites_4_valid,
  output wire [127:0]    io_debug_inst_2_bits_vecWrites_4_bits_data,
  output wire [4:0]      io_debug_inst_2_bits_vecWrites_4_bits_idx,
  output wire            io_debug_inst_2_bits_vecWrites_5_valid,
  output wire [127:0]    io_debug_inst_2_bits_vecWrites_5_bits_data,
  output wire [4:0]      io_debug_inst_2_bits_vecWrites_5_bits_idx,
  output wire            io_debug_inst_2_bits_vecWrites_6_valid,
  output wire [127:0]    io_debug_inst_2_bits_vecWrites_6_bits_data,
  output wire [4:0]      io_debug_inst_2_bits_vecWrites_6_bits_idx,
  output wire            io_debug_inst_2_bits_vecWrites_7_valid,
  output wire [127:0]    io_debug_inst_2_bits_vecWrites_7_bits_data,
  output wire [4:0]      io_debug_inst_2_bits_vecWrites_7_bits_idx,
  output wire            io_debug_inst_2_bits_tileWrites_0_valid,
  output wire [3:0]      io_debug_inst_2_bits_tileWrites_0_bits_idx,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_0,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_1,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_2,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_3,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_4,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_5,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_6,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_7,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_8,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_9,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_10,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_11,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_12,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_13,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_14,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_0_bits_data_15,
  output wire            io_debug_inst_2_bits_tileWrites_1_valid,
  output wire [3:0]      io_debug_inst_2_bits_tileWrites_1_bits_idx,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_0,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_1,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_2,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_3,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_4,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_5,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_6,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_7,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_8,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_9,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_10,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_11,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_12,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_13,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_14,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_1_bits_data_15,
  output wire            io_debug_inst_2_bits_tileWrites_2_valid,
  output wire [3:0]      io_debug_inst_2_bits_tileWrites_2_bits_idx,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_0,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_1,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_2,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_3,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_4,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_5,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_6,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_7,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_8,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_9,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_10,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_11,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_12,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_13,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_14,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_2_bits_data_15,
  output wire            io_debug_inst_2_bits_tileWrites_3_valid,
  output wire [3:0]      io_debug_inst_2_bits_tileWrites_3_bits_idx,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_0,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_1,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_2,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_3,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_4,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_5,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_6,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_7,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_8,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_9,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_10,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_11,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_12,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_13,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_14,
  output wire [127:0]    io_debug_inst_2_bits_tileWrites_3_bits_data_15,
  output wire            io_debug_inst_2_bits_mtype_valid,
  output wire [31:0]     io_debug_inst_2_bits_mtype_bits,
  output wire            io_debug_inst_2_bits_trap,

  // debug_inst_3
  output wire            io_debug_inst_3_valid,
  output wire [31:0]     io_debug_inst_3_bits_pc,
  output wire [31:0]     io_debug_inst_3_bits_inst,
  output wire [6:0]      io_debug_inst_3_bits_idx,
  output wire [127:0]    io_debug_inst_3_bits_data,
  output wire            io_debug_inst_3_bits_vecWrites_0_valid,
  output wire [127:0]    io_debug_inst_3_bits_vecWrites_0_bits_data,
  output wire [4:0]      io_debug_inst_3_bits_vecWrites_0_bits_idx,
  output wire            io_debug_inst_3_bits_vecWrites_1_valid,
  output wire [127:0]    io_debug_inst_3_bits_vecWrites_1_bits_data,
  output wire [4:0]      io_debug_inst_3_bits_vecWrites_1_bits_idx,
  output wire            io_debug_inst_3_bits_vecWrites_2_valid,
  output wire [127:0]    io_debug_inst_3_bits_vecWrites_2_bits_data,
  output wire [4:0]      io_debug_inst_3_bits_vecWrites_2_bits_idx,
  output wire            io_debug_inst_3_bits_vecWrites_3_valid,
  output wire [127:0]    io_debug_inst_3_bits_vecWrites_3_bits_data,
  output wire [4:0]      io_debug_inst_3_bits_vecWrites_3_bits_idx,
  output wire            io_debug_inst_3_bits_vecWrites_4_valid,
  output wire [127:0]    io_debug_inst_3_bits_vecWrites_4_bits_data,
  output wire [4:0]      io_debug_inst_3_bits_vecWrites_4_bits_idx,
  output wire            io_debug_inst_3_bits_vecWrites_5_valid,
  output wire [127:0]    io_debug_inst_3_bits_vecWrites_5_bits_data,
  output wire [4:0]      io_debug_inst_3_bits_vecWrites_5_bits_idx,
  output wire            io_debug_inst_3_bits_vecWrites_6_valid,
  output wire [127:0]    io_debug_inst_3_bits_vecWrites_6_bits_data,
  output wire [4:0]      io_debug_inst_3_bits_vecWrites_6_bits_idx,
  output wire            io_debug_inst_3_bits_vecWrites_7_valid,
  output wire [127:0]    io_debug_inst_3_bits_vecWrites_7_bits_data,
  output wire [4:0]      io_debug_inst_3_bits_vecWrites_7_bits_idx,
  output wire            io_debug_inst_3_bits_tileWrites_0_valid,
  output wire [3:0]      io_debug_inst_3_bits_tileWrites_0_bits_idx,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_0,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_1,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_2,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_3,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_4,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_5,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_6,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_7,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_8,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_9,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_10,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_11,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_12,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_13,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_14,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_0_bits_data_15,
  output wire            io_debug_inst_3_bits_tileWrites_1_valid,
  output wire [3:0]      io_debug_inst_3_bits_tileWrites_1_bits_idx,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_0,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_1,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_2,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_3,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_4,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_5,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_6,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_7,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_8,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_9,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_10,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_11,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_12,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_13,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_14,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_1_bits_data_15,
  output wire            io_debug_inst_3_bits_tileWrites_2_valid,
  output wire [3:0]      io_debug_inst_3_bits_tileWrites_2_bits_idx,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_0,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_1,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_2,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_3,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_4,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_5,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_6,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_7,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_8,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_9,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_10,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_11,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_12,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_13,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_14,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_2_bits_data_15,
  output wire            io_debug_inst_3_bits_tileWrites_3_valid,
  output wire [3:0]      io_debug_inst_3_bits_tileWrites_3_bits_idx,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_0,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_1,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_2,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_3,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_4,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_5,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_6,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_7,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_8,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_9,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_10,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_11,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_12,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_13,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_14,
  output wire [127:0]    io_debug_inst_3_bits_tileWrites_3_bits_data_15,
  output wire            io_debug_inst_3_bits_mtype_valid,
  output wire [31:0]     io_debug_inst_3_bits_mtype_bits,
  output wire            io_debug_inst_3_bits_trap,

  // debug_inst_4
  output wire            io_debug_inst_4_valid,
  output wire [31:0]     io_debug_inst_4_bits_pc,
  output wire [31:0]     io_debug_inst_4_bits_inst,
  output wire [6:0]      io_debug_inst_4_bits_idx,
  output wire [127:0]    io_debug_inst_4_bits_data,
  output wire            io_debug_inst_4_bits_vecWrites_0_valid,
  output wire [127:0]    io_debug_inst_4_bits_vecWrites_0_bits_data,
  output wire [4:0]      io_debug_inst_4_bits_vecWrites_0_bits_idx,
  output wire            io_debug_inst_4_bits_vecWrites_1_valid,
  output wire [127:0]    io_debug_inst_4_bits_vecWrites_1_bits_data,
  output wire [4:0]      io_debug_inst_4_bits_vecWrites_1_bits_idx,
  output wire            io_debug_inst_4_bits_vecWrites_2_valid,
  output wire [127:0]    io_debug_inst_4_bits_vecWrites_2_bits_data,
  output wire [4:0]      io_debug_inst_4_bits_vecWrites_2_bits_idx,
  output wire            io_debug_inst_4_bits_vecWrites_3_valid,
  output wire [127:0]    io_debug_inst_4_bits_vecWrites_3_bits_data,
  output wire [4:0]      io_debug_inst_4_bits_vecWrites_3_bits_idx,
  output wire            io_debug_inst_4_bits_vecWrites_4_valid,
  output wire [127:0]    io_debug_inst_4_bits_vecWrites_4_bits_data,
  output wire [4:0]      io_debug_inst_4_bits_vecWrites_4_bits_idx,
  output wire            io_debug_inst_4_bits_vecWrites_5_valid,
  output wire [127:0]    io_debug_inst_4_bits_vecWrites_5_bits_data,
  output wire [4:0]      io_debug_inst_4_bits_vecWrites_5_bits_idx,
  output wire            io_debug_inst_4_bits_vecWrites_6_valid,
  output wire [127:0]    io_debug_inst_4_bits_vecWrites_6_bits_data,
  output wire [4:0]      io_debug_inst_4_bits_vecWrites_6_bits_idx,
  output wire            io_debug_inst_4_bits_vecWrites_7_valid,
  output wire [127:0]    io_debug_inst_4_bits_vecWrites_7_bits_data,
  output wire [4:0]      io_debug_inst_4_bits_vecWrites_7_bits_idx,
  output wire            io_debug_inst_4_bits_tileWrites_0_valid,
  output wire [3:0]      io_debug_inst_4_bits_tileWrites_0_bits_idx,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_0,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_1,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_2,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_3,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_4,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_5,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_6,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_7,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_8,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_9,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_10,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_11,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_12,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_13,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_14,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_0_bits_data_15,
  output wire            io_debug_inst_4_bits_tileWrites_1_valid,
  output wire [3:0]      io_debug_inst_4_bits_tileWrites_1_bits_idx,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_0,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_1,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_2,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_3,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_4,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_5,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_6,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_7,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_8,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_9,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_10,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_11,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_12,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_13,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_14,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_1_bits_data_15,
  output wire            io_debug_inst_4_bits_tileWrites_2_valid,
  output wire [3:0]      io_debug_inst_4_bits_tileWrites_2_bits_idx,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_0,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_1,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_2,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_3,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_4,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_5,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_6,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_7,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_8,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_9,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_10,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_11,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_12,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_13,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_14,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_2_bits_data_15,
  output wire            io_debug_inst_4_bits_tileWrites_3_valid,
  output wire [3:0]      io_debug_inst_4_bits_tileWrites_3_bits_idx,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_0,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_1,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_2,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_3,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_4,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_5,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_6,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_7,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_8,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_9,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_10,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_11,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_12,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_13,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_14,
  output wire [127:0]    io_debug_inst_4_bits_tileWrites_3_bits_data_15,
  output wire            io_debug_inst_4_bits_mtype_valid,
  output wire [31:0]     io_debug_inst_4_bits_mtype_bits,
  output wire            io_debug_inst_4_bits_trap,

  // debug_inst_5
  output wire            io_debug_inst_5_valid,
  output wire [31:0]     io_debug_inst_5_bits_pc,
  output wire [31:0]     io_debug_inst_5_bits_inst,
  output wire [6:0]      io_debug_inst_5_bits_idx,
  output wire [127:0]    io_debug_inst_5_bits_data,
  output wire            io_debug_inst_5_bits_vecWrites_0_valid,
  output wire [127:0]    io_debug_inst_5_bits_vecWrites_0_bits_data,
  output wire [4:0]      io_debug_inst_5_bits_vecWrites_0_bits_idx,
  output wire            io_debug_inst_5_bits_vecWrites_1_valid,
  output wire [127:0]    io_debug_inst_5_bits_vecWrites_1_bits_data,
  output wire [4:0]      io_debug_inst_5_bits_vecWrites_1_bits_idx,
  output wire            io_debug_inst_5_bits_vecWrites_2_valid,
  output wire [127:0]    io_debug_inst_5_bits_vecWrites_2_bits_data,
  output wire [4:0]      io_debug_inst_5_bits_vecWrites_2_bits_idx,
  output wire            io_debug_inst_5_bits_vecWrites_3_valid,
  output wire [127:0]    io_debug_inst_5_bits_vecWrites_3_bits_data,
  output wire [4:0]      io_debug_inst_5_bits_vecWrites_3_bits_idx,
  output wire            io_debug_inst_5_bits_vecWrites_4_valid,
  output wire [127:0]    io_debug_inst_5_bits_vecWrites_4_bits_data,
  output wire [4:0]      io_debug_inst_5_bits_vecWrites_4_bits_idx,
  output wire            io_debug_inst_5_bits_vecWrites_5_valid,
  output wire [127:0]    io_debug_inst_5_bits_vecWrites_5_bits_data,
  output wire [4:0]      io_debug_inst_5_bits_vecWrites_5_bits_idx,
  output wire            io_debug_inst_5_bits_vecWrites_6_valid,
  output wire [127:0]    io_debug_inst_5_bits_vecWrites_6_bits_data,
  output wire [4:0]      io_debug_inst_5_bits_vecWrites_6_bits_idx,
  output wire            io_debug_inst_5_bits_vecWrites_7_valid,
  output wire [127:0]    io_debug_inst_5_bits_vecWrites_7_bits_data,
  output wire [4:0]      io_debug_inst_5_bits_vecWrites_7_bits_idx,
  output wire            io_debug_inst_5_bits_tileWrites_0_valid,
  output wire [3:0]      io_debug_inst_5_bits_tileWrites_0_bits_idx,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_0,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_1,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_2,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_3,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_4,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_5,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_6,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_7,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_8,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_9,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_10,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_11,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_12,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_13,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_14,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_0_bits_data_15,
  output wire            io_debug_inst_5_bits_tileWrites_1_valid,
  output wire [3:0]      io_debug_inst_5_bits_tileWrites_1_bits_idx,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_0,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_1,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_2,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_3,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_4,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_5,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_6,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_7,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_8,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_9,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_10,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_11,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_12,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_13,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_14,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_1_bits_data_15,
  output wire            io_debug_inst_5_bits_tileWrites_2_valid,
  output wire [3:0]      io_debug_inst_5_bits_tileWrites_2_bits_idx,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_0,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_1,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_2,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_3,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_4,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_5,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_6,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_7,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_8,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_9,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_10,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_11,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_12,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_13,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_14,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_2_bits_data_15,
  output wire            io_debug_inst_5_bits_tileWrites_3_valid,
  output wire [3:0]      io_debug_inst_5_bits_tileWrites_3_bits_idx,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_0,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_1,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_2,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_3,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_4,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_5,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_6,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_7,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_8,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_9,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_10,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_11,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_12,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_13,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_14,
  output wire [127:0]    io_debug_inst_5_bits_tileWrites_3_bits_data_15,
  output wire            io_debug_inst_5_bits_mtype_valid,
  output wire [31:0]     io_debug_inst_5_bits_mtype_bits,
  output wire            io_debug_inst_5_bits_trap,

  // debug_inst_6
  output wire            io_debug_inst_6_valid,
  output wire [31:0]     io_debug_inst_6_bits_pc,
  output wire [31:0]     io_debug_inst_6_bits_inst,
  output wire [6:0]      io_debug_inst_6_bits_idx,
  output wire [127:0]    io_debug_inst_6_bits_data,
  output wire            io_debug_inst_6_bits_vecWrites_0_valid,
  output wire [127:0]    io_debug_inst_6_bits_vecWrites_0_bits_data,
  output wire [4:0]      io_debug_inst_6_bits_vecWrites_0_bits_idx,
  output wire            io_debug_inst_6_bits_vecWrites_1_valid,
  output wire [127:0]    io_debug_inst_6_bits_vecWrites_1_bits_data,
  output wire [4:0]      io_debug_inst_6_bits_vecWrites_1_bits_idx,
  output wire            io_debug_inst_6_bits_vecWrites_2_valid,
  output wire [127:0]    io_debug_inst_6_bits_vecWrites_2_bits_data,
  output wire [4:0]      io_debug_inst_6_bits_vecWrites_2_bits_idx,
  output wire            io_debug_inst_6_bits_vecWrites_3_valid,
  output wire [127:0]    io_debug_inst_6_bits_vecWrites_3_bits_data,
  output wire [4:0]      io_debug_inst_6_bits_vecWrites_3_bits_idx,
  output wire            io_debug_inst_6_bits_vecWrites_4_valid,
  output wire [127:0]    io_debug_inst_6_bits_vecWrites_4_bits_data,
  output wire [4:0]      io_debug_inst_6_bits_vecWrites_4_bits_idx,
  output wire            io_debug_inst_6_bits_vecWrites_5_valid,
  output wire [127:0]    io_debug_inst_6_bits_vecWrites_5_bits_data,
  output wire [4:0]      io_debug_inst_6_bits_vecWrites_5_bits_idx,
  output wire            io_debug_inst_6_bits_vecWrites_6_valid,
  output wire [127:0]    io_debug_inst_6_bits_vecWrites_6_bits_data,
  output wire [4:0]      io_debug_inst_6_bits_vecWrites_6_bits_idx,
  output wire            io_debug_inst_6_bits_vecWrites_7_valid,
  output wire [127:0]    io_debug_inst_6_bits_vecWrites_7_bits_data,
  output wire [4:0]      io_debug_inst_6_bits_vecWrites_7_bits_idx,
  output wire            io_debug_inst_6_bits_tileWrites_0_valid,
  output wire [3:0]      io_debug_inst_6_bits_tileWrites_0_bits_idx,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_0,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_1,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_2,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_3,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_4,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_5,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_6,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_7,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_8,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_9,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_10,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_11,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_12,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_13,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_14,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_0_bits_data_15,
  output wire            io_debug_inst_6_bits_tileWrites_1_valid,
  output wire [3:0]      io_debug_inst_6_bits_tileWrites_1_bits_idx,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_0,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_1,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_2,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_3,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_4,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_5,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_6,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_7,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_8,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_9,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_10,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_11,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_12,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_13,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_14,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_1_bits_data_15,
  output wire            io_debug_inst_6_bits_tileWrites_2_valid,
  output wire [3:0]      io_debug_inst_6_bits_tileWrites_2_bits_idx,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_0,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_1,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_2,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_3,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_4,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_5,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_6,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_7,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_8,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_9,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_10,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_11,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_12,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_13,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_14,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_2_bits_data_15,
  output wire            io_debug_inst_6_bits_tileWrites_3_valid,
  output wire [3:0]      io_debug_inst_6_bits_tileWrites_3_bits_idx,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_0,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_1,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_2,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_3,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_4,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_5,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_6,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_7,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_8,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_9,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_10,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_11,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_12,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_13,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_14,
  output wire [127:0]    io_debug_inst_6_bits_tileWrites_3_bits_data_15,
  output wire            io_debug_inst_6_bits_mtype_valid,
  output wire [31:0]     io_debug_inst_6_bits_mtype_bits,
  output wire            io_debug_inst_6_bits_trap,

  // debug_inst_7
  output wire            io_debug_inst_7_valid,
  output wire [31:0]     io_debug_inst_7_bits_pc,
  output wire [31:0]     io_debug_inst_7_bits_inst,
  output wire [6:0]      io_debug_inst_7_bits_idx,
  output wire [127:0]    io_debug_inst_7_bits_data,
  output wire            io_debug_inst_7_bits_vecWrites_0_valid,
  output wire [127:0]    io_debug_inst_7_bits_vecWrites_0_bits_data,
  output wire [4:0]      io_debug_inst_7_bits_vecWrites_0_bits_idx,
  output wire            io_debug_inst_7_bits_vecWrites_1_valid,
  output wire [127:0]    io_debug_inst_7_bits_vecWrites_1_bits_data,
  output wire [4:0]      io_debug_inst_7_bits_vecWrites_1_bits_idx,
  output wire            io_debug_inst_7_bits_vecWrites_2_valid,
  output wire [127:0]    io_debug_inst_7_bits_vecWrites_2_bits_data,
  output wire [4:0]      io_debug_inst_7_bits_vecWrites_2_bits_idx,
  output wire            io_debug_inst_7_bits_vecWrites_3_valid,
  output wire [127:0]    io_debug_inst_7_bits_vecWrites_3_bits_data,
  output wire [4:0]      io_debug_inst_7_bits_vecWrites_3_bits_idx,
  output wire            io_debug_inst_7_bits_vecWrites_4_valid,
  output wire [127:0]    io_debug_inst_7_bits_vecWrites_4_bits_data,
  output wire [4:0]      io_debug_inst_7_bits_vecWrites_4_bits_idx,
  output wire            io_debug_inst_7_bits_vecWrites_5_valid,
  output wire [127:0]    io_debug_inst_7_bits_vecWrites_5_bits_data,
  output wire [4:0]      io_debug_inst_7_bits_vecWrites_5_bits_idx,
  output wire            io_debug_inst_7_bits_vecWrites_6_valid,
  output wire [127:0]    io_debug_inst_7_bits_vecWrites_6_bits_data,
  output wire [4:0]      io_debug_inst_7_bits_vecWrites_6_bits_idx,
  output wire            io_debug_inst_7_bits_vecWrites_7_valid,
  output wire [127:0]    io_debug_inst_7_bits_vecWrites_7_bits_data,
  output wire [4:0]      io_debug_inst_7_bits_vecWrites_7_bits_idx,
  output wire            io_debug_inst_7_bits_tileWrites_0_valid,
  output wire [3:0]      io_debug_inst_7_bits_tileWrites_0_bits_idx,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_0,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_1,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_2,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_3,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_4,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_5,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_6,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_7,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_8,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_9,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_10,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_11,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_12,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_13,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_14,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_0_bits_data_15,
  output wire            io_debug_inst_7_bits_tileWrites_1_valid,
  output wire [3:0]      io_debug_inst_7_bits_tileWrites_1_bits_idx,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_0,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_1,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_2,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_3,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_4,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_5,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_6,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_7,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_8,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_9,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_10,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_11,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_12,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_13,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_14,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_1_bits_data_15,
  output wire            io_debug_inst_7_bits_tileWrites_2_valid,
  output wire [3:0]      io_debug_inst_7_bits_tileWrites_2_bits_idx,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_0,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_1,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_2,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_3,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_4,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_5,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_6,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_7,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_8,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_9,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_10,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_11,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_12,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_13,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_14,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_2_bits_data_15,
  output wire            io_debug_inst_7_bits_tileWrites_3_valid,
  output wire [3:0]      io_debug_inst_7_bits_tileWrites_3_bits_idx,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_0,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_1,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_2,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_3,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_4,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_5,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_6,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_7,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_8,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_9,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_10,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_11,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_12,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_13,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_14,
  output wire [127:0]    io_debug_inst_7_bits_tileWrites_3_bits_data_15,
  output wire            io_debug_inst_7_bits_mtype_valid,
  output wire [31:0]     io_debug_inst_7_bits_mtype_bits,
  output wire            io_debug_inst_7_bits_trap
);

  // ① 年龄与标签。q[0] 永远最老，物理标签 = head + 年龄，溢出回绕。
  localparam [6:0] NONE = 127, STORE = 126, LOAD_X0 = 0;
  wire [4:0] used, pushes;
  wire [3:0] pops;
  reg [3:0] head, tail;
  wire flush;
  assign io_empty = used == 0;
  assign io_enqPtr = tail;
  assign io_trapRetired = flush;
  always @(posedge clock or posedge reset) begin
    if (reset) head <= 0;
    else head <= flush ? 0 : head + pops;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) tail <= 0;
    else tail <= flush ? 0 : tail + pushes[3:0];
  end


  // ② 发射元数据。外部最多发射四条。译码故障在队尾占用一个额外位置。
  wire [3:0] fire, branch, jump, vector_mark, scalar_mark, resets_start, tile_mark;
  wire [31:0] pc [0:3], instruction [0:3], direct [0:3], indirect [0:3];
  wire [4:0] scalar_dest [0:3], vector_dest [0:3];
  wire [31:0] target [0:3];
  wire [2:0] fired = fire[0] + fire[1] + fire[2] + fire[3];
  wire decode_fault = io_fault_valid && io_fault_bits_decode;
  wire memory_fault = io_fault_bits_mcause == 5 || io_fault_bits_mcause == 7;
  wire inject = decode_fault && !fire[0] && !memory_fault && !io_fault_bits_is_rvv;
  assign pushes = {2'b0,fired} + (decode_fault && io_nSpace > fired);
  assign fire[0] = io_inst_0_valid && io_inst_0_ready;
  assign branch[0] = io_branch_0;
  assign jump[0] = io_jump_0;
  assign vector_mark[0] = io_writeAddrVector_0_valid;
  assign scalar_mark[0] = io_writeAddrScalar_0_valid;
  assign resets_start[0] = io_isVector_0;
  assign tile_mark[0] = io_isTile_0;
  assign pc[0] = io_inst_0_bits_addr;
  assign instruction[0] = io_inst_0_bits_inst;
  assign direct[0] = io_targets_0;
  assign indirect[0] = io_jalrTargets_0;
  assign scalar_dest[0] = io_writeAddrScalar_0_addr;
  assign vector_dest[0] = io_writeAddrVector_0_addr;

  assign fire[1] = io_inst_1_valid && io_inst_1_ready;
  assign branch[1] = io_branch_1;
  assign jump[1] = io_jump_1;
  assign vector_mark[1] = io_writeAddrVector_1_valid;
  assign scalar_mark[1] = io_writeAddrScalar_1_valid;
  assign resets_start[1] = io_isVector_1;
  assign tile_mark[1] = io_isTile_1;
  assign pc[1] = io_inst_1_bits_addr;
  assign instruction[1] = io_inst_1_bits_inst;
  assign direct[1] = io_targets_1;
  assign indirect[1] = io_jalrTargets_1;
  assign scalar_dest[1] = io_writeAddrScalar_1_addr;
  assign vector_dest[1] = io_writeAddrVector_1_addr;

  assign fire[2] = io_inst_2_valid && io_inst_2_ready;
  assign branch[2] = io_branch_2;
  assign jump[2] = io_jump_2;
  assign vector_mark[2] = io_writeAddrVector_2_valid;
  assign scalar_mark[2] = io_writeAddrScalar_2_valid;
  assign resets_start[2] = io_isVector_2;
  assign tile_mark[2] = io_isTile_2;
  assign pc[2] = io_inst_2_bits_addr;
  assign instruction[2] = io_inst_2_bits_inst;
  assign direct[2] = io_targets_2;
  assign indirect[2] = io_jalrTargets_2;
  assign scalar_dest[2] = io_writeAddrScalar_2_addr;
  assign vector_dest[2] = io_writeAddrVector_2_addr;

  assign fire[3] = io_inst_3_valid && io_inst_3_ready;
  assign branch[3] = io_branch_3;
  assign jump[3] = io_jump_3;
  assign vector_mark[3] = io_writeAddrVector_3_valid;
  assign scalar_mark[3] = io_writeAddrScalar_3_valid;
  assign resets_start[3] = io_isVector_3;
  assign tile_mark[3] = io_isTile_3;
  assign pc[3] = io_inst_3_bits_addr;
  assign instruction[3] = io_inst_3_bits_inst;
  assign direct[3] = io_targets_3;
  assign indirect[3] = io_jalrTargets_3;
  assign scalar_dest[3] = io_writeAddrScalar_3_addr;
  assign vector_dest[3] = io_writeAddrVector_3_addr;


  // 跨发射组保存上一条指令的两个可能后继。冲刷后的第一条无需检查链接。
  wire [1:0] youngest = fire[3] ? 3 : fire[2] ? 2 : fire[1] ? 1 : 0;
  reg [31:0] previous_target, previous_pc;
  reg previous_branch, after_flush;
  wire link0 = after_flush || pc[0] == previous_target ||
               (previous_branch && pc[0] == previous_pc + 4);
  always @(posedge clock or posedge reset) begin
    if (reset) previous_target <= 0;
    else if (|fire) previous_target <= target[youngest];
  end

  always @(posedge clock or posedge reset) begin
    if (reset) previous_pc <= 0;
    else if (|fire) previous_pc <= pc[youngest];
  end

  always @(posedge clock or posedge reset) begin
    if (reset) previous_branch <= 0;
    else if (|fire) previous_branch <= branch[youngest];
  end

  always @(posedge clock or posedge reset) begin
    if (reset) after_flush <= 1;
    else after_flush <= flush || (after_flush && !(|fire));
  end


  // 向量配置和矩阵形状更新均需等待 MTYPE 写回。
  function writes_mtype;
    input [31:0] ins;
    reg vset, mset, immediate;
    begin
      vset = !ins[31] || &ins[31:30] || ins[31:25] == 7'h40;
      mset = (ins[31:25] == 7'h42 && ins[11:7] == 0) ||
             (ins[31:25] == 7'h44 && (ins[24:20] == 1 || ins[24:20] == 2));
      immediate = ins[31:29] == 4 && ins[27:25] == 4 && ins[22:20] == 4 &&
                  ins[19:17] == 0 && ins[11:7] == 0;
      writes_mtype = ins[6:0] == 7'h57 && ins[14:12] == 7 && (vset || mset || immediate);
    end
  endfunction
  wire [31:0]   in_addr [0:3], q_addr [0:15];
  wire [31:0]   in_inst [0:3], q_inst [0:15];
  wire [6:0]    in_idx [0:3], q_idx [0:15];
  wire          in_trap [0:3], q_trap [0:15];
  wire          in_isControlFlow [0:3], q_isControlFlow [0:15];
  wire          in_isBranch [0:3], q_isBranch [0:15];
  wire          in_isVector [0:3], q_isVector [0:15];
  wire          in_resetsVstart [0:3], q_resetsVstart [0:15];
  wire          in_linkOk [0:3], q_linkOk [0:15];
  wire          in_isEcall [0:3], q_isEcall [0:15];
  wire          in_isMpause [0:3], q_isMpause [0:15];
  wire          in_isTile [0:3], q_isTile [0:15];
  wire          in_isMtypeWrite [0:3], q_isMtypeWrite [0:15];

  genvar i, j, k;
  generate
    for (i=0; i<4; i=i+1) begin : dispatch
      wire [31:0] ins = instruction[i];
      wire [6:0] opcode = ins[6:0];
      wire [2:0] width = ins[14:12];
      wire is_store = opcode == 7'h23 || opcode == 7'h27;
      wire vector_store = opcode == 7'h27 && (width == 0 || width >= 5);
      wire injected = i == 0 && inject;
      wire trap = injected || (decode_fault && io_fault_bits_mepc == pc[i]);
      wire load_zero = opcode == 3 && scalar_mark[i] && scalar_dest[i] == 0 && !trap;

      assign target[i] = opcode == 7'h67 ? {indirect[i][31:1],1'b0} :
                         opcode == 7'h6f || branch[i] ? direct[i] : pc[i] + 4;
      if (i == 0) begin : first
        assign in_linkOk[i] = injected ?
            io_fault_bits_mepc == previous_target ||
            (previous_branch && io_fault_bits_mepc == previous_pc + 4) : link0;
      end else begin : following
        assign in_linkOk[i] = pc[i] == target[i-1] || (branch[i-1] && pc[i] == pc[i-1] + 4);
      end
      // 目的空间 x1..31、f0..31、v0..31 分别从 1、32、64 开始。
      assign in_idx[i] = i == 0 && io_writeAddrFloat_valid ? {2'b01,io_writeAddrFloat_addr} :
                         vector_mark[i] ? {2'b10,vector_dest[i]} :
                         scalar_mark[i] && scalar_dest[i] != 0 ? {2'b00,scalar_dest[i]} :
                         load_zero ? LOAD_X0 : is_store ? STORE : NONE;
      assign in_addr[i] = injected ? io_fault_bits_mepc : pc[i];
      assign in_inst[i] = injected && io_fault_bits_mcause == 2 ? io_fault_bits_mtval : ins;
      assign in_trap[i] = trap;
      assign in_isBranch[i] = branch[i];
      assign in_isControlFlow[i] = jump[i] || branch[i];
      assign in_isVector[i] = vector_mark[i] || vector_store;
      assign in_resetsVstart[i] = resets_start[i];
      assign in_isEcall[i] = ins == 32'h73;
      assign in_isMpause[i] = ins == 32'h08000073;
      assign in_isTile[i] = tile_mark[i];
      assign in_isMtypeWrite[i] = writes_mtype(ins);
    end
  endgenerate

  // ③ 对齐外部事件。标量异常按最老未完成 PC 定位，向量异常直接带物理标签。
  reg store_valid, fault_valid, fault_decode, fault_vector;
  reg [31:0] store_pc, fault_pc, cause;
  reg [3:0] fault_tag;
  always @(posedge clock or posedge reset) begin
    if (reset) store_valid <= 0;
    else store_valid <= io_storeComplete_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) fault_valid <= 0;
    else fault_valid <= io_fault_valid;
  end

  always @(posedge clock) begin
    if (io_storeComplete_valid) store_pc <= io_storeComplete_bits;
  end

  always @(posedge clock) begin
    if (io_fault_valid) fault_pc <= io_fault_bits_mepc;
  end

  always @(posedge clock) begin
    if (io_fault_valid) fault_decode <= io_fault_bits_decode;
  end

  always @(posedge clock) begin
    if (io_fault_valid) fault_vector <= io_fault_bits_is_rvv;
  end

  always @(posedge clock) begin
    if (io_fault_valid) fault_tag <= io_fault_bits_rob_tag;
  end

  always @(posedge clock) begin
    if (io_fault_valid) cause <= io_fault_bits_mcause;
  end


  // 状态包 [130] 数据就绪、[129] 控制流已确认、[128] 陷阱、[127:0] 结果。
  reg [130:0] state [0:15];
  wire [130:0] next_state [0:15];
  wire [15:0] waiting_zero, waiting_store, waiting_fault;
  wire [15:0] complete, trap_now, trapped;
  wire [15:0] oldest_zero = waiting_zero & -waiting_zero;
  wire [15:0] oldest_store = waiting_store & -waiting_store;
  wire [15:0] oldest_fault = waiting_fault & -waiting_fault;
  wire zero_return = io_writeDataScalar_5_valid && io_writeDataScalar_5_bits_addr == 0;
  wire fault_by_pc = !fault_decode || cause == 5 || cause == 7;

  // ④ 写回端口统一成数组。每个结果只在第一次完成时采样。
  wire [5:0] scalar_valid;
  wire [4:0] scalar_addr [0:5];
  wire [31:0] scalar_data [0:5];
  assign scalar_valid[0] = io_writeDataScalar_0_valid;
  assign scalar_addr[0] = io_writeDataScalar_0_bits_addr;
  assign scalar_data[0] = io_writeDataScalar_0_bits_data;
  assign scalar_valid[1] = io_writeDataScalar_1_valid;
  assign scalar_addr[1] = io_writeDataScalar_1_bits_addr;
  assign scalar_data[1] = io_writeDataScalar_1_bits_data;
  assign scalar_valid[2] = io_writeDataScalar_2_valid;
  assign scalar_addr[2] = io_writeDataScalar_2_bits_addr;
  assign scalar_data[2] = io_writeDataScalar_2_bits_data;
  assign scalar_valid[3] = io_writeDataScalar_3_valid;
  assign scalar_addr[3] = io_writeDataScalar_3_bits_addr;
  assign scalar_data[3] = io_writeDataScalar_3_bits_data;
  assign scalar_valid[4] = io_writeDataScalar_4_valid;
  assign scalar_addr[4] = io_writeDataScalar_4_bits_addr;
  assign scalar_data[4] = io_writeDataScalar_4_bits_data;
  assign scalar_valid[5] = io_writeDataScalar_5_valid;
  assign scalar_addr[5] = io_writeDataScalar_5_bits_addr;
  assign scalar_data[5] = io_writeDataScalar_5_bits_data;
  wire [1:0] fp_valid;
  wire [4:0] fp_addr [0:1];
  wire [31:0] fp_data [0:1];
  assign fp_valid[0] = io_writeDataFloat_0_valid;
  assign fp_addr[0] = io_writeDataFloat_0_bits_addr;
  assign fp_data[0] = io_writeDataFloat_0_bits_data;
  assign fp_valid[1] = io_writeDataFloat_1_valid;
  assign fp_addr[1] = io_writeDataFloat_1_bits_addr;
  assign fp_data[1] = io_writeDataFloat_1_bits_data;
  wire [5:0] vec_valid;
  wire [4:0] vec_addr [0:5];
  wire [127:0] vec_data [0:5];
  wire [5:0] vec_last, vec_write;
  wire [3:0] vec_tag [0:5];
  assign vec_valid[0] = io_writeDataVector_0_valid;
  assign vec_addr[0] = io_writeDataVector_0_bits_addr;
  assign vec_data[0] = io_writeDataVector_0_bits_data;
  assign vec_last[0] = io_writeDataVector_0_bits_last_uop_valid;
  assign vec_write[0] = io_writeDataVector_0_bits_w_valid;
  assign vec_tag[0] = io_writeDataVector_0_bits_rob_tag;
  assign vec_valid[1] = io_writeDataVector_1_valid;
  assign vec_addr[1] = io_writeDataVector_1_bits_addr;
  assign vec_data[1] = io_writeDataVector_1_bits_data;
  assign vec_last[1] = io_writeDataVector_1_bits_last_uop_valid;
  assign vec_write[1] = io_writeDataVector_1_bits_w_valid;
  assign vec_tag[1] = io_writeDataVector_1_bits_rob_tag;
  assign vec_valid[2] = io_writeDataVector_2_valid;
  assign vec_addr[2] = io_writeDataVector_2_bits_addr;
  assign vec_data[2] = io_writeDataVector_2_bits_data;
  assign vec_last[2] = io_writeDataVector_2_bits_last_uop_valid;
  assign vec_write[2] = io_writeDataVector_2_bits_w_valid;
  assign vec_tag[2] = io_writeDataVector_2_bits_rob_tag;
  assign vec_valid[3] = io_writeDataVector_3_valid;
  assign vec_addr[3] = io_writeDataVector_3_bits_addr;
  assign vec_data[3] = io_writeDataVector_3_bits_data;
  assign vec_last[3] = io_writeDataVector_3_bits_last_uop_valid;
  assign vec_write[3] = io_writeDataVector_3_bits_w_valid;
  assign vec_tag[3] = io_writeDataVector_3_bits_rob_tag;
  assign vec_valid[4] = io_writeDataVector_4_valid;
  assign vec_addr[4] = io_writeDataVector_4_bits_addr;
  assign vec_data[4] = io_writeDataVector_4_bits_data;
  assign vec_last[4] = io_writeDataVector_4_bits_last_uop_valid;
  assign vec_write[4] = io_writeDataVector_4_bits_w_valid;
  assign vec_tag[4] = io_writeDataVector_4_bits_rob_tag;
  assign vec_valid[5] = io_writeDataVector_5_valid;
  assign vec_addr[5] = io_writeDataVector_5_bits_addr;
  assign vec_data[5] = io_writeDataVector_5_bits_data;
  assign vec_last[5] = io_writeDataVector_5_bits_last_uop_valid;
  assign vec_write[5] = io_writeDataVector_5_bits_w_valid;
  assign vec_tag[5] = io_writeDataVector_5_bits_rob_tag;

  // ⑤ 每个物理标签保留四组矩阵写入和一个 MTYPE，直到槽被重新分配。
  wire [3:0] tag [0:15];
  wire [3:0] age [0:15];
  wire [15:0] recycle, mtype_done, tile_seen;
  wire [31:0] mtype_value [0:15];
  wire [2047:0] tile_input [0:3];
  wire [2052:0] tile_next [0:63];
  wire [133:0] vec_next [0:127];
  assign tile_input[0] = {
      io_writeDataTile_bits_data_0_15,
      io_writeDataTile_bits_data_0_14,
      io_writeDataTile_bits_data_0_13,
      io_writeDataTile_bits_data_0_12,
      io_writeDataTile_bits_data_0_11,
      io_writeDataTile_bits_data_0_10,
      io_writeDataTile_bits_data_0_9,
      io_writeDataTile_bits_data_0_8,
      io_writeDataTile_bits_data_0_7,
      io_writeDataTile_bits_data_0_6,
      io_writeDataTile_bits_data_0_5,
      io_writeDataTile_bits_data_0_4,
      io_writeDataTile_bits_data_0_3,
      io_writeDataTile_bits_data_0_2,
      io_writeDataTile_bits_data_0_1,
      io_writeDataTile_bits_data_0_0};
  assign tile_input[1] = {
      io_writeDataTile_bits_data_1_15,
      io_writeDataTile_bits_data_1_14,
      io_writeDataTile_bits_data_1_13,
      io_writeDataTile_bits_data_1_12,
      io_writeDataTile_bits_data_1_11,
      io_writeDataTile_bits_data_1_10,
      io_writeDataTile_bits_data_1_9,
      io_writeDataTile_bits_data_1_8,
      io_writeDataTile_bits_data_1_7,
      io_writeDataTile_bits_data_1_6,
      io_writeDataTile_bits_data_1_5,
      io_writeDataTile_bits_data_1_4,
      io_writeDataTile_bits_data_1_3,
      io_writeDataTile_bits_data_1_2,
      io_writeDataTile_bits_data_1_1,
      io_writeDataTile_bits_data_1_0};
  assign tile_input[2] = {
      io_writeDataTile_bits_data_2_15,
      io_writeDataTile_bits_data_2_14,
      io_writeDataTile_bits_data_2_13,
      io_writeDataTile_bits_data_2_12,
      io_writeDataTile_bits_data_2_11,
      io_writeDataTile_bits_data_2_10,
      io_writeDataTile_bits_data_2_9,
      io_writeDataTile_bits_data_2_8,
      io_writeDataTile_bits_data_2_7,
      io_writeDataTile_bits_data_2_6,
      io_writeDataTile_bits_data_2_5,
      io_writeDataTile_bits_data_2_4,
      io_writeDataTile_bits_data_2_3,
      io_writeDataTile_bits_data_2_2,
      io_writeDataTile_bits_data_2_1,
      io_writeDataTile_bits_data_2_0};
  assign tile_input[3] = {
      io_writeDataTile_bits_data_3_15,
      io_writeDataTile_bits_data_3_14,
      io_writeDataTile_bits_data_3_13,
      io_writeDataTile_bits_data_3_12,
      io_writeDataTile_bits_data_3_11,
      io_writeDataTile_bits_data_3_10,
      io_writeDataTile_bits_data_3_9,
      io_writeDataTile_bits_data_3_8,
      io_writeDataTile_bits_data_3_7,
      io_writeDataTile_bits_data_3_6,
      io_writeDataTile_bits_data_3_5,
      io_writeDataTile_bits_data_3_4,
      io_writeDataTile_bits_data_3_3,
      io_writeDataTile_bits_data_3_2,
      io_writeDataTile_bits_data_3_1,
      io_writeDataTile_bits_data_3_0};

  generate
    for (i=0; i<16; i=i+1) begin : physical
      assign tag[i] = head + i;
      assign age[i] = i - head;
      wire [3:0] offset = i - tail;
      assign recycle[i] = flush || (offset < 4 && offset < pushes);

      reg [32:0] mtype;
      wire [3:0] hit;
      assign hit[0] = io_vmeMtypeWb_0_valid && io_vmeMtypeWb_0_bits_rob_tag == i;
      assign hit[1] = io_vmeMtypeWb_1_valid && io_vmeMtypeWb_1_bits_rob_tag == i;
      assign hit[2] = io_vmeMtypeWb_2_valid && io_vmeMtypeWb_2_bits_rob_tag == i;
      assign hit[3] = io_vmeMtypeWb_3_valid && io_vmeMtypeWb_3_bits_rob_tag == i;

      assign mtype_done[i] = mtype[32] || |hit;
      assign mtype_value[i] = hit[0] ? io_vmeMtypeWb_0_bits_data :
                              hit[1] ? io_vmeMtypeWb_1_bits_data :
                              hit[2] ? io_vmeMtypeWb_2_bits_data :
                              hit[3] ? io_vmeMtypeWb_3_bits_data : mtype[31:0];
      always @(posedge clock or posedge reset) begin
        if (reset) mtype <= 0;
        else if (recycle[i]) mtype <= 0;
        else if (|hit) mtype <= {1'b1,mtype_value[i]};
      end

      wire tile_hit = io_writeDataTile_valid && !io_writeDataTile_bits_is_store &&
                      io_writeDataTile_bits_rob_tag == i;
      wire [3:0] have_tile;
      assign tile_seen[i] = tile_hit || |have_tile;
      for (k=0; k<4; k=k+1) begin : tile
        reg [2052:0] saved;
        wire [3:0] destination = io_writeDataTile_bits_idx + k;
        wire update = tile_hit && io_writeDataTile_bits_mask[k];
        assign have_tile[k] = saved[2052];
        assign tile_next[i*4+k] = update ? {1'b1,destination,tile_input[k]} : saved;
        always @(posedge clock or posedge reset) begin
          if (reset) saved <= 0;
          else if (recycle[i]) saved <= 0;
          else if (update) saved <= tile_next[i*4+k];
        end
      end
    end
  endgenerate

  // ⑥ 数据相关按逻辑年龄比较。向量目的可重复，须按 ROB 标签匹配最后一个微操作。
  wire [5:0] vector_matches [0:15];
  generate
    for (i=0; i<16; i=i+1) begin : resolve
      wire live = i < used;
      wire [6:0] dst = q_idx[i];
      wire [3:0] id = tag[i];
      wire is_store = dst == STORE;
      wire done = state[i][130];
      wire linked = done && state[i][129];
      assign waiting_zero[i] = live && !done && dst == LOAD_X0;
      assign waiting_store[i] = live && !done && is_store && q_addr[i] == store_pc;
      assign waiting_fault[i] = live && !linked && q_addr[i] == fault_pc;
      wire fault = fault_valid && (fault_vector ? fault_tag == id : fault_by_pc && oldest_fault[i]);

      wire [5:0] scalar_hit, last_hit;
      wire [1:0] fp_hit;
      for (j=0; j<6; j=j+1) begin : match
        assign scalar_hit[j] = scalar_valid[j] && dst != LOAD_X0 && dst == {2'b0,scalar_addr[j]};
        assign last_hit[j] = vec_valid[j] && vec_last[j] && vec_tag[j] == id;
        assign vector_matches[i][j] = vec_valid[j] && (q_isVector[i] ?
            !is_store && vec_tag[j] == id : dst == {2'b10,vec_addr[j]});
      end
      for (j=0; j<2; j=j+1) begin : match_fp
        assign fp_hit[j] = fp_valid[j] && dst == {2'b01,fp_addr[j]};
      end

      wire no_dest = dst == NONE && !q_isTile[i] && (!q_isMtypeWrite[i] || mtype_done[id]);
      wire store_done = is_store && ((store_valid && oldest_store[i]) ||
                                      (q_isVector[i] && |last_hit));
      wire tile_done = q_isTile[i] && (tile_seen[id] || |last_hit);
      wire data_ready = |scalar_hit || |fp_hit || |(vector_matches[i] & vec_last) ||
                        no_dest || tile_done || store_done || (oldest_zero[i] && zero_return);

      // 控制流还需检查后继地址。队尾可直接使用本拍发射口 0 提供的下一条。
      wire next_present, next_link;
      wire [31:0] next_pc;
      if (i < 15) begin : successor
        assign next_present = i+1 < used;
        assign next_link = next_present ? q_linkOk[i+1] : link0;
        assign next_pc = next_present ? q_addr[i+1] : pc[0];
      end else begin : end_of_window
        assign next_present = 0;
        assign next_link = link0;
        assign next_pc = pc[0];
      end
      wire successor_known = next_present || io_inst_0_valid;
      wire follows = successor_known && (next_link || (q_isBranch[i] && next_pc == q_addr[i]+4));
      wire cf_done = live && (!q_isControlFlow[i] || successor_known || q_trap[i] || fault || state[i][128]);
      wire resolved_branch = q_isControlFlow[i] && cf_done;
      wire bad_path = resolved_branch && !follows && !q_isMpause[i];
      assign trap_now[i] = state[i][128] || fault || (live && q_trap[i]) || bad_path;
      wire trap_ready = q_trap[i] || resolved_branch || (fault && (!q_isVector[i] || fault_vector));
      wire capture = live && !done && (data_ready || trap_ready);

      // 多端口同时命中时编号小者优先，浮点优先于向量，最后看整数。
      wire [127:0] result =
          fp_hit[0] ? {96'b0,fp_data[0]} :
          fp_hit[1] ? {96'b0,fp_data[1]} :
          vector_matches[i][0] ? vec_data[0] :
          vector_matches[i][1] ? vec_data[1] :
          vector_matches[i][2] ? vec_data[2] :
          vector_matches[i][3] ? vec_data[3] :
          vector_matches[i][4] ? vec_data[4] :
          vector_matches[i][5] ? vec_data[5] :
          scalar_hit[0] ? {96'b0,scalar_data[0]} :
          scalar_hit[1] ? {96'b0,scalar_data[1]} :
          scalar_hit[2] ? {96'b0,scalar_data[2]} :
          scalar_hit[3] ? {96'b0,scalar_data[3]} :
          scalar_hit[4] ? {96'b0,scalar_data[4]} :
          scalar_hit[5] ? {96'b0,scalar_data[5]} :

          128'd0;
      wire [127:0] payload = trap_now[i] ? 0 : capture ? result : state[i][127:0];
      assign next_state[i] = {done || capture, linked || cf_done, trap_now[i], payload};
      assign complete[i] = (done || capture) && (linked || cf_done);
      assign trapped[i] = (done || capture) && trap_now[i];
    end
  endgenerate

  // ⑦ 向量写回按物理标签累积。组内偏移只取低三位，同一槽最多记录八个目的。
  generate
    for (i=0; i<16; i=i+1) begin : vector_group
      wire [3:0] pos = age[i];
      wire [2:0] base_index = q_idx[pos][2:0];
      wire [5:0] updating = vector_matches[pos] & vec_write;
      for (k=0; k<8; k=k+1) begin : element
        reg [133:0] saved;
        wire [5:0] hit;
        wire [2:0] index_low = base_index + k;
        for (j=0; j<6; j=j+1) begin : by_port
          assign hit[j] = pos < used && updating[j] && vec_addr[j][2:0] == index_low;
        end
        assign vec_next[i*8+k] =
            hit[0] ? {1'b1,vec_addr[0],vec_data[0]} :
            hit[1] ? {1'b1,vec_addr[1],vec_data[1]} :
            hit[2] ? {1'b1,vec_addr[2],vec_data[2]} :
            hit[3] ? {1'b1,vec_addr[3],vec_data[3]} :
            hit[4] ? {1'b1,vec_addr[4],vec_data[4]} :
            hit[5] ? {1'b1,vec_addr[5],vec_data[5]} :

            saved;
        always @(posedge clock or posedge reset) begin
          if (reset) saved <= 0;
          else if (recycle[i]) saved <= 0;
          else if (|hit) saved <= vec_next[i*8+k];
        end
      end
    end
  endgenerate

  // ⑧ 从最老项开始，最多连续退休八条。发生陷阱的指令可以退休，年轻项全部作废。
  wire [7:0] retire, clear_start, counted;
  assign retire[0] = complete[0];
  generate
    for (i=1; i<8; i=i+1) begin : prefix
      assign retire[i] = retire[i-1] && !trap_now[i-1] && complete[i];
    end
    for (i=0; i<8; i=i+1) begin : retiring
      assign clear_start[i] = retire[i] && !trap_now[i] && q_resetsVstart[i];
      assign counted[i] = retire[i] && !q_isEcall[i];
    end
  endgenerate
  function [3:0] count8;
    input [7:0] mask;
    integer bit_index;
    begin
      count8 = 0;
      for (bit_index=0; bit_index<8; bit_index=bit_index+1)
        count8 = count8 + mask[bit_index];
    end
  endfunction
  assign pops = count8(retire);
  assign flush = |(retire & trap_now[7:0]);
  assign io_clearVstart = |clear_start;
  reg pending;
  reg [3:0] retired;
  assign io_trapPending = pending;
  assign io_nRetired = retired;
  always @(posedge clock or posedge reset) begin
    if (reset) pending <= 0;
    else pending <= (|trapped) && !flush;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) retired <= 0;
    else retired <= count8(counted);
  end


  // 指令队列本身只挪动指针，结果窗口按退休数量移动，空出的位置补零。
  generate
    for (i=0; i<16; i=i+1) begin : advance
      wire [4:0] from = i + pops;
      always @(posedge clock or posedge reset) begin
        if (reset) state[i] <= 0;
        else if (flush || from >= 16) state[i] <= 0;
        else state[i] <= next_state[from[3:0]];
      end
    end
  endgenerate

  // ⑨ 环形指令队列。未占用的输入明确接零。
  CircularBufferMulti_2 instBuffer (
    .clock                           (clock),
    .reset                           (reset),
    .io_enqValid                     (pushes),
    .io_deqReady                     ({1'b0,pops}),
    .io_nSpace                       (io_nSpace),
    .io_nEnqueued                    (used),
    .io_flush                        (flush),
    .io_enqData_0_addr               (in_addr[0]),
    .io_dataOut_0_addr               (q_addr[0]),
    .io_enqData_0_inst               (in_inst[0]),
    .io_dataOut_0_inst               (q_inst[0]),
    .io_enqData_0_idx                (in_idx[0]),
    .io_dataOut_0_idx                (q_idx[0]),
    .io_enqData_0_trap               (in_trap[0]),
    .io_dataOut_0_trap               (q_trap[0]),
    .io_enqData_0_isControlFlow      (in_isControlFlow[0]),
    .io_dataOut_0_isControlFlow      (q_isControlFlow[0]),
    .io_enqData_0_isBranch           (in_isBranch[0]),
    .io_dataOut_0_isBranch           (q_isBranch[0]),
    .io_enqData_0_isVector           (in_isVector[0]),
    .io_dataOut_0_isVector           (q_isVector[0]),
    .io_enqData_0_resetsVstart       (in_resetsVstart[0]),
    .io_dataOut_0_resetsVstart       (q_resetsVstart[0]),
    .io_enqData_0_linkOk             (in_linkOk[0]),
    .io_dataOut_0_linkOk             (q_linkOk[0]),
    .io_enqData_0_isEcall            (in_isEcall[0]),
    .io_dataOut_0_isEcall            (q_isEcall[0]),
    .io_enqData_0_isMpause           (in_isMpause[0]),
    .io_dataOut_0_isMpause           (q_isMpause[0]),
    .io_enqData_0_isTile             (in_isTile[0]),
    .io_dataOut_0_isTile             (q_isTile[0]),
    .io_enqData_0_isMtypeWrite       (in_isMtypeWrite[0]),
    .io_dataOut_0_isMtypeWrite       (q_isMtypeWrite[0]),
    .io_enqData_1_addr               (in_addr[1]),
    .io_dataOut_1_addr               (q_addr[1]),
    .io_enqData_1_inst               (in_inst[1]),
    .io_dataOut_1_inst               (q_inst[1]),
    .io_enqData_1_idx                (in_idx[1]),
    .io_dataOut_1_idx                (q_idx[1]),
    .io_enqData_1_trap               (in_trap[1]),
    .io_dataOut_1_trap               (q_trap[1]),
    .io_enqData_1_isControlFlow      (in_isControlFlow[1]),
    .io_dataOut_1_isControlFlow      (q_isControlFlow[1]),
    .io_enqData_1_isBranch           (in_isBranch[1]),
    .io_dataOut_1_isBranch           (q_isBranch[1]),
    .io_enqData_1_isVector           (in_isVector[1]),
    .io_dataOut_1_isVector           (q_isVector[1]),
    .io_enqData_1_resetsVstart       (in_resetsVstart[1]),
    .io_dataOut_1_resetsVstart       (q_resetsVstart[1]),
    .io_enqData_1_linkOk             (in_linkOk[1]),
    .io_dataOut_1_linkOk             (q_linkOk[1]),
    .io_enqData_1_isEcall            (in_isEcall[1]),
    .io_dataOut_1_isEcall            (q_isEcall[1]),
    .io_enqData_1_isMpause           (in_isMpause[1]),
    .io_dataOut_1_isMpause           (q_isMpause[1]),
    .io_enqData_1_isTile             (in_isTile[1]),
    .io_dataOut_1_isTile             (q_isTile[1]),
    .io_enqData_1_isMtypeWrite       (in_isMtypeWrite[1]),
    .io_dataOut_1_isMtypeWrite       (q_isMtypeWrite[1]),
    .io_enqData_2_addr               (in_addr[2]),
    .io_dataOut_2_addr               (q_addr[2]),
    .io_enqData_2_inst               (in_inst[2]),
    .io_dataOut_2_inst               (q_inst[2]),
    .io_enqData_2_idx                (in_idx[2]),
    .io_dataOut_2_idx                (q_idx[2]),
    .io_enqData_2_trap               (in_trap[2]),
    .io_dataOut_2_trap               (q_trap[2]),
    .io_enqData_2_isControlFlow      (in_isControlFlow[2]),
    .io_dataOut_2_isControlFlow      (q_isControlFlow[2]),
    .io_enqData_2_isBranch           (in_isBranch[2]),
    .io_dataOut_2_isBranch           (q_isBranch[2]),
    .io_enqData_2_isVector           (in_isVector[2]),
    .io_dataOut_2_isVector           (q_isVector[2]),
    .io_enqData_2_resetsVstart       (in_resetsVstart[2]),
    .io_dataOut_2_resetsVstart       (q_resetsVstart[2]),
    .io_enqData_2_linkOk             (in_linkOk[2]),
    .io_dataOut_2_linkOk             (q_linkOk[2]),
    .io_enqData_2_isEcall            (in_isEcall[2]),
    .io_dataOut_2_isEcall            (q_isEcall[2]),
    .io_enqData_2_isMpause           (in_isMpause[2]),
    .io_dataOut_2_isMpause           (q_isMpause[2]),
    .io_enqData_2_isTile             (in_isTile[2]),
    .io_dataOut_2_isTile             (q_isTile[2]),
    .io_enqData_2_isMtypeWrite       (in_isMtypeWrite[2]),
    .io_dataOut_2_isMtypeWrite       (q_isMtypeWrite[2]),
    .io_enqData_3_addr               (in_addr[3]),
    .io_dataOut_3_addr               (q_addr[3]),
    .io_enqData_3_inst               (in_inst[3]),
    .io_dataOut_3_inst               (q_inst[3]),
    .io_enqData_3_idx                (in_idx[3]),
    .io_dataOut_3_idx                (q_idx[3]),
    .io_enqData_3_trap               (in_trap[3]),
    .io_dataOut_3_trap               (q_trap[3]),
    .io_enqData_3_isControlFlow      (in_isControlFlow[3]),
    .io_dataOut_3_isControlFlow      (q_isControlFlow[3]),
    .io_enqData_3_isBranch           (in_isBranch[3]),
    .io_dataOut_3_isBranch           (q_isBranch[3]),
    .io_enqData_3_isVector           (in_isVector[3]),
    .io_dataOut_3_isVector           (q_isVector[3]),
    .io_enqData_3_resetsVstart       (in_resetsVstart[3]),
    .io_dataOut_3_resetsVstart       (q_resetsVstart[3]),
    .io_enqData_3_linkOk             (in_linkOk[3]),
    .io_dataOut_3_linkOk             (q_linkOk[3]),
    .io_enqData_3_isEcall            (in_isEcall[3]),
    .io_dataOut_3_isEcall            (q_isEcall[3]),
    .io_enqData_3_isMpause           (in_isMpause[3]),
    .io_dataOut_3_isMpause           (q_isMpause[3]),
    .io_enqData_3_isTile             (in_isTile[3]),
    .io_dataOut_3_isTile             (q_isTile[3]),
    .io_enqData_3_isMtypeWrite       (in_isMtypeWrite[3]),
    .io_dataOut_3_isMtypeWrite       (q_isMtypeWrite[3]),
    .io_enqData_4_addr               (32'b0),
    .io_dataOut_4_addr               (q_addr[4]),
    .io_enqData_4_inst               (32'b0),
    .io_dataOut_4_inst               (q_inst[4]),
    .io_enqData_4_idx                (7'b0),
    .io_dataOut_4_idx                (q_idx[4]),
    .io_enqData_4_trap               (1'b0),
    .io_dataOut_4_trap               (q_trap[4]),
    .io_enqData_4_isControlFlow      (1'b0),
    .io_dataOut_4_isControlFlow      (q_isControlFlow[4]),
    .io_enqData_4_isBranch           (1'b0),
    .io_dataOut_4_isBranch           (q_isBranch[4]),
    .io_enqData_4_isVector           (1'b0),
    .io_dataOut_4_isVector           (q_isVector[4]),
    .io_enqData_4_resetsVstart       (1'b0),
    .io_dataOut_4_resetsVstart       (q_resetsVstart[4]),
    .io_enqData_4_linkOk             (1'b0),
    .io_dataOut_4_linkOk             (q_linkOk[4]),
    .io_enqData_4_isEcall            (1'b0),
    .io_dataOut_4_isEcall            (q_isEcall[4]),
    .io_enqData_4_isMpause           (1'b0),
    .io_dataOut_4_isMpause           (q_isMpause[4]),
    .io_enqData_4_isTile             (1'b0),
    .io_dataOut_4_isTile             (q_isTile[4]),
    .io_enqData_4_isMtypeWrite       (1'b0),
    .io_dataOut_4_isMtypeWrite       (q_isMtypeWrite[4]),
    .io_enqData_5_addr               (32'b0),
    .io_dataOut_5_addr               (q_addr[5]),
    .io_enqData_5_inst               (32'b0),
    .io_dataOut_5_inst               (q_inst[5]),
    .io_enqData_5_idx                (7'b0),
    .io_dataOut_5_idx                (q_idx[5]),
    .io_enqData_5_trap               (1'b0),
    .io_dataOut_5_trap               (q_trap[5]),
    .io_enqData_5_isControlFlow      (1'b0),
    .io_dataOut_5_isControlFlow      (q_isControlFlow[5]),
    .io_enqData_5_isBranch           (1'b0),
    .io_dataOut_5_isBranch           (q_isBranch[5]),
    .io_enqData_5_isVector           (1'b0),
    .io_dataOut_5_isVector           (q_isVector[5]),
    .io_enqData_5_resetsVstart       (1'b0),
    .io_dataOut_5_resetsVstart       (q_resetsVstart[5]),
    .io_enqData_5_linkOk             (1'b0),
    .io_dataOut_5_linkOk             (q_linkOk[5]),
    .io_enqData_5_isEcall            (1'b0),
    .io_dataOut_5_isEcall            (q_isEcall[5]),
    .io_enqData_5_isMpause           (1'b0),
    .io_dataOut_5_isMpause           (q_isMpause[5]),
    .io_enqData_5_isTile             (1'b0),
    .io_dataOut_5_isTile             (q_isTile[5]),
    .io_enqData_5_isMtypeWrite       (1'b0),
    .io_dataOut_5_isMtypeWrite       (q_isMtypeWrite[5]),
    .io_enqData_6_addr               (32'b0),
    .io_dataOut_6_addr               (q_addr[6]),
    .io_enqData_6_inst               (32'b0),
    .io_dataOut_6_inst               (q_inst[6]),
    .io_enqData_6_idx                (7'b0),
    .io_dataOut_6_idx                (q_idx[6]),
    .io_enqData_6_trap               (1'b0),
    .io_dataOut_6_trap               (q_trap[6]),
    .io_enqData_6_isControlFlow      (1'b0),
    .io_dataOut_6_isControlFlow      (q_isControlFlow[6]),
    .io_enqData_6_isBranch           (1'b0),
    .io_dataOut_6_isBranch           (q_isBranch[6]),
    .io_enqData_6_isVector           (1'b0),
    .io_dataOut_6_isVector           (q_isVector[6]),
    .io_enqData_6_resetsVstart       (1'b0),
    .io_dataOut_6_resetsVstart       (q_resetsVstart[6]),
    .io_enqData_6_linkOk             (1'b0),
    .io_dataOut_6_linkOk             (q_linkOk[6]),
    .io_enqData_6_isEcall            (1'b0),
    .io_dataOut_6_isEcall            (q_isEcall[6]),
    .io_enqData_6_isMpause           (1'b0),
    .io_dataOut_6_isMpause           (q_isMpause[6]),
    .io_enqData_6_isTile             (1'b0),
    .io_dataOut_6_isTile             (q_isTile[6]),
    .io_enqData_6_isMtypeWrite       (1'b0),
    .io_dataOut_6_isMtypeWrite       (q_isMtypeWrite[6]),
    .io_enqData_7_addr               (32'b0),
    .io_dataOut_7_addr               (q_addr[7]),
    .io_enqData_7_inst               (32'b0),
    .io_dataOut_7_inst               (q_inst[7]),
    .io_enqData_7_idx                (7'b0),
    .io_dataOut_7_idx                (q_idx[7]),
    .io_enqData_7_trap               (1'b0),
    .io_dataOut_7_trap               (q_trap[7]),
    .io_enqData_7_isControlFlow      (1'b0),
    .io_dataOut_7_isControlFlow      (q_isControlFlow[7]),
    .io_enqData_7_isBranch           (1'b0),
    .io_dataOut_7_isBranch           (q_isBranch[7]),
    .io_enqData_7_isVector           (1'b0),
    .io_dataOut_7_isVector           (q_isVector[7]),
    .io_enqData_7_resetsVstart       (1'b0),
    .io_dataOut_7_resetsVstart       (q_resetsVstart[7]),
    .io_enqData_7_linkOk             (1'b0),
    .io_dataOut_7_linkOk             (q_linkOk[7]),
    .io_enqData_7_isEcall            (1'b0),
    .io_dataOut_7_isEcall            (q_isEcall[7]),
    .io_enqData_7_isMpause           (1'b0),
    .io_dataOut_7_isMpause           (q_isMpause[7]),
    .io_enqData_7_isTile             (1'b0),
    .io_dataOut_7_isTile             (q_isTile[7]),
    .io_enqData_7_isMtypeWrite       (1'b0),
    .io_dataOut_7_isMtypeWrite       (q_isMtypeWrite[7]),
    .io_enqData_8_addr               (32'b0),
    .io_dataOut_8_addr               (q_addr[8]),
    .io_enqData_8_inst               (32'b0),
    .io_dataOut_8_inst               (q_inst[8]),
    .io_enqData_8_idx                (7'b0),
    .io_dataOut_8_idx                (q_idx[8]),
    .io_enqData_8_trap               (1'b0),
    .io_dataOut_8_trap               (q_trap[8]),
    .io_enqData_8_isControlFlow      (1'b0),
    .io_dataOut_8_isControlFlow      (q_isControlFlow[8]),
    .io_enqData_8_isBranch           (1'b0),
    .io_dataOut_8_isBranch           (q_isBranch[8]),
    .io_enqData_8_isVector           (1'b0),
    .io_dataOut_8_isVector           (q_isVector[8]),
    .io_enqData_8_resetsVstart       (1'b0),
    .io_dataOut_8_resetsVstart       (q_resetsVstart[8]),
    .io_enqData_8_linkOk             (1'b0),
    .io_dataOut_8_linkOk             (q_linkOk[8]),
    .io_enqData_8_isEcall            (1'b0),
    .io_dataOut_8_isEcall            (q_isEcall[8]),
    .io_enqData_8_isMpause           (1'b0),
    .io_dataOut_8_isMpause           (q_isMpause[8]),
    .io_enqData_8_isTile             (1'b0),
    .io_dataOut_8_isTile             (q_isTile[8]),
    .io_enqData_8_isMtypeWrite       (1'b0),
    .io_dataOut_8_isMtypeWrite       (q_isMtypeWrite[8]),
    .io_enqData_9_addr               (32'b0),
    .io_dataOut_9_addr               (q_addr[9]),
    .io_enqData_9_inst               (32'b0),
    .io_dataOut_9_inst               (q_inst[9]),
    .io_enqData_9_idx                (7'b0),
    .io_dataOut_9_idx                (q_idx[9]),
    .io_enqData_9_trap               (1'b0),
    .io_dataOut_9_trap               (q_trap[9]),
    .io_enqData_9_isControlFlow      (1'b0),
    .io_dataOut_9_isControlFlow      (q_isControlFlow[9]),
    .io_enqData_9_isBranch           (1'b0),
    .io_dataOut_9_isBranch           (q_isBranch[9]),
    .io_enqData_9_isVector           (1'b0),
    .io_dataOut_9_isVector           (q_isVector[9]),
    .io_enqData_9_resetsVstart       (1'b0),
    .io_dataOut_9_resetsVstart       (q_resetsVstart[9]),
    .io_enqData_9_linkOk             (1'b0),
    .io_dataOut_9_linkOk             (q_linkOk[9]),
    .io_enqData_9_isEcall            (1'b0),
    .io_dataOut_9_isEcall            (q_isEcall[9]),
    .io_enqData_9_isMpause           (1'b0),
    .io_dataOut_9_isMpause           (q_isMpause[9]),
    .io_enqData_9_isTile             (1'b0),
    .io_dataOut_9_isTile             (q_isTile[9]),
    .io_enqData_9_isMtypeWrite       (1'b0),
    .io_dataOut_9_isMtypeWrite       (q_isMtypeWrite[9]),
    .io_enqData_10_addr              (32'b0),
    .io_dataOut_10_addr              (q_addr[10]),
    .io_enqData_10_inst              (32'b0),
    .io_dataOut_10_inst              (q_inst[10]),
    .io_enqData_10_idx               (7'b0),
    .io_dataOut_10_idx               (q_idx[10]),
    .io_enqData_10_trap              (1'b0),
    .io_dataOut_10_trap              (q_trap[10]),
    .io_enqData_10_isControlFlow     (1'b0),
    .io_dataOut_10_isControlFlow     (q_isControlFlow[10]),
    .io_enqData_10_isBranch          (1'b0),
    .io_dataOut_10_isBranch          (q_isBranch[10]),
    .io_enqData_10_isVector          (1'b0),
    .io_dataOut_10_isVector          (q_isVector[10]),
    .io_enqData_10_resetsVstart      (1'b0),
    .io_dataOut_10_resetsVstart      (q_resetsVstart[10]),
    .io_enqData_10_linkOk            (1'b0),
    .io_dataOut_10_linkOk            (q_linkOk[10]),
    .io_enqData_10_isEcall           (1'b0),
    .io_dataOut_10_isEcall           (q_isEcall[10]),
    .io_enqData_10_isMpause          (1'b0),
    .io_dataOut_10_isMpause          (q_isMpause[10]),
    .io_enqData_10_isTile            (1'b0),
    .io_dataOut_10_isTile            (q_isTile[10]),
    .io_enqData_10_isMtypeWrite      (1'b0),
    .io_dataOut_10_isMtypeWrite      (q_isMtypeWrite[10]),
    .io_enqData_11_addr              (32'b0),
    .io_dataOut_11_addr              (q_addr[11]),
    .io_enqData_11_inst              (32'b0),
    .io_dataOut_11_inst              (q_inst[11]),
    .io_enqData_11_idx               (7'b0),
    .io_dataOut_11_idx               (q_idx[11]),
    .io_enqData_11_trap              (1'b0),
    .io_dataOut_11_trap              (q_trap[11]),
    .io_enqData_11_isControlFlow     (1'b0),
    .io_dataOut_11_isControlFlow     (q_isControlFlow[11]),
    .io_enqData_11_isBranch          (1'b0),
    .io_dataOut_11_isBranch          (q_isBranch[11]),
    .io_enqData_11_isVector          (1'b0),
    .io_dataOut_11_isVector          (q_isVector[11]),
    .io_enqData_11_resetsVstart      (1'b0),
    .io_dataOut_11_resetsVstart      (q_resetsVstart[11]),
    .io_enqData_11_linkOk            (1'b0),
    .io_dataOut_11_linkOk            (q_linkOk[11]),
    .io_enqData_11_isEcall           (1'b0),
    .io_dataOut_11_isEcall           (q_isEcall[11]),
    .io_enqData_11_isMpause          (1'b0),
    .io_dataOut_11_isMpause          (q_isMpause[11]),
    .io_enqData_11_isTile            (1'b0),
    .io_dataOut_11_isTile            (q_isTile[11]),
    .io_enqData_11_isMtypeWrite      (1'b0),
    .io_dataOut_11_isMtypeWrite      (q_isMtypeWrite[11]),
    .io_enqData_12_addr              (32'b0),
    .io_dataOut_12_addr              (q_addr[12]),
    .io_enqData_12_inst              (32'b0),
    .io_dataOut_12_inst              (q_inst[12]),
    .io_enqData_12_idx               (7'b0),
    .io_dataOut_12_idx               (q_idx[12]),
    .io_enqData_12_trap              (1'b0),
    .io_dataOut_12_trap              (q_trap[12]),
    .io_enqData_12_isControlFlow     (1'b0),
    .io_dataOut_12_isControlFlow     (q_isControlFlow[12]),
    .io_enqData_12_isBranch          (1'b0),
    .io_dataOut_12_isBranch          (q_isBranch[12]),
    .io_enqData_12_isVector          (1'b0),
    .io_dataOut_12_isVector          (q_isVector[12]),
    .io_enqData_12_resetsVstart      (1'b0),
    .io_dataOut_12_resetsVstart      (q_resetsVstart[12]),
    .io_enqData_12_linkOk            (1'b0),
    .io_dataOut_12_linkOk            (q_linkOk[12]),
    .io_enqData_12_isEcall           (1'b0),
    .io_dataOut_12_isEcall           (q_isEcall[12]),
    .io_enqData_12_isMpause          (1'b0),
    .io_dataOut_12_isMpause          (q_isMpause[12]),
    .io_enqData_12_isTile            (1'b0),
    .io_dataOut_12_isTile            (q_isTile[12]),
    .io_enqData_12_isMtypeWrite      (1'b0),
    .io_dataOut_12_isMtypeWrite      (q_isMtypeWrite[12]),
    .io_enqData_13_addr              (32'b0),
    .io_dataOut_13_addr              (q_addr[13]),
    .io_enqData_13_inst              (32'b0),
    .io_dataOut_13_inst              (q_inst[13]),
    .io_enqData_13_idx               (7'b0),
    .io_dataOut_13_idx               (q_idx[13]),
    .io_enqData_13_trap              (1'b0),
    .io_dataOut_13_trap              (q_trap[13]),
    .io_enqData_13_isControlFlow     (1'b0),
    .io_dataOut_13_isControlFlow     (q_isControlFlow[13]),
    .io_enqData_13_isBranch          (1'b0),
    .io_dataOut_13_isBranch          (q_isBranch[13]),
    .io_enqData_13_isVector          (1'b0),
    .io_dataOut_13_isVector          (q_isVector[13]),
    .io_enqData_13_resetsVstart      (1'b0),
    .io_dataOut_13_resetsVstart      (q_resetsVstart[13]),
    .io_enqData_13_linkOk            (1'b0),
    .io_dataOut_13_linkOk            (q_linkOk[13]),
    .io_enqData_13_isEcall           (1'b0),
    .io_dataOut_13_isEcall           (q_isEcall[13]),
    .io_enqData_13_isMpause          (1'b0),
    .io_dataOut_13_isMpause          (q_isMpause[13]),
    .io_enqData_13_isTile            (1'b0),
    .io_dataOut_13_isTile            (q_isTile[13]),
    .io_enqData_13_isMtypeWrite      (1'b0),
    .io_dataOut_13_isMtypeWrite      (q_isMtypeWrite[13]),
    .io_enqData_14_addr              (32'b0),
    .io_dataOut_14_addr              (q_addr[14]),
    .io_enqData_14_inst              (32'b0),
    .io_dataOut_14_inst              (q_inst[14]),
    .io_enqData_14_idx               (7'b0),
    .io_dataOut_14_idx               (q_idx[14]),
    .io_enqData_14_trap              (1'b0),
    .io_dataOut_14_trap              (q_trap[14]),
    .io_enqData_14_isControlFlow     (1'b0),
    .io_dataOut_14_isControlFlow     (q_isControlFlow[14]),
    .io_enqData_14_isBranch          (1'b0),
    .io_dataOut_14_isBranch          (q_isBranch[14]),
    .io_enqData_14_isVector          (1'b0),
    .io_dataOut_14_isVector          (q_isVector[14]),
    .io_enqData_14_resetsVstart      (1'b0),
    .io_dataOut_14_resetsVstart      (q_resetsVstart[14]),
    .io_enqData_14_linkOk            (1'b0),
    .io_dataOut_14_linkOk            (q_linkOk[14]),
    .io_enqData_14_isEcall           (1'b0),
    .io_dataOut_14_isEcall           (q_isEcall[14]),
    .io_enqData_14_isMpause          (1'b0),
    .io_dataOut_14_isMpause          (q_isMpause[14]),
    .io_enqData_14_isTile            (1'b0),
    .io_dataOut_14_isTile            (q_isTile[14]),
    .io_enqData_14_isMtypeWrite      (1'b0),
    .io_dataOut_14_isMtypeWrite      (q_isMtypeWrite[14]),
    .io_enqData_15_addr              (32'b0),
    .io_dataOut_15_addr              (q_addr[15]),
    .io_enqData_15_inst              (32'b0),
    .io_dataOut_15_inst              (q_inst[15]),
    .io_enqData_15_idx               (7'b0),
    .io_dataOut_15_idx               (q_idx[15]),
    .io_enqData_15_trap              (1'b0),
    .io_dataOut_15_trap              (q_trap[15]),
    .io_enqData_15_isControlFlow     (1'b0),
    .io_dataOut_15_isControlFlow     (q_isControlFlow[15]),
    .io_enqData_15_isBranch          (1'b0),
    .io_dataOut_15_isBranch          (q_isBranch[15]),
    .io_enqData_15_isVector          (1'b0),
    .io_dataOut_15_isVector          (q_isVector[15]),
    .io_enqData_15_resetsVstart      (1'b0),
    .io_dataOut_15_resetsVstart      (q_resetsVstart[15]),
    .io_enqData_15_linkOk            (1'b0),
    .io_dataOut_15_linkOk            (q_linkOk[15]),
    .io_enqData_15_isEcall           (1'b0),
    .io_dataOut_15_isEcall           (q_isEcall[15]),
    .io_enqData_15_isMpause          (1'b0),
    .io_dataOut_15_isMpause          (q_isMpause[15]),
    .io_enqData_15_isTile            (1'b0),
    .io_dataOut_15_isTile            (q_isTile[15]),
    .io_enqData_15_isMtypeWrite      (1'b0),
    .io_dataOut_15_isMtypeWrite      (q_isMtypeWrite[15])
  );

  // ⑩ RVVI 观测。普通结果按退休有效位屏蔽，向量与矩阵各自带独立有效位。
  wire [133:0] visible_vec [0:63];
  wire [2052:0] visible_tile [0:31];
  generate
    for (i=0; i<8; i=i+1) begin : view
      for (k=0; k<8; k=k+1) begin : vector_view
        assign visible_vec[i*8+k] = vec_next[tag[i]*8+k];
      end
      for (k=0; k<4; k=k+1) begin : tile_view
        assign visible_tile[i*4+k] = tile_next[tag[i]*4+k];
      end
    end
  endgenerate

  // 退休口 0
  assign io_debug_inst_0_valid = retire[0];
  assign io_debug_inst_0_bits_pc = retire[0] ? q_addr[0] : 0;
  assign io_debug_inst_0_bits_inst = retire[0] ? q_inst[0] : 0;
  assign io_debug_inst_0_bits_data = retire[0] ? next_state[0][127:0] : 0;
  assign io_debug_inst_0_bits_idx = !retire[0] ? 0 :
      trap_now[0] || q_idx[0] == LOAD_X0 ? NONE : q_idx[0];
  assign io_debug_inst_0_bits_trap = retire[0] && trap_now[0];
  assign io_debug_inst_0_bits_mtype_valid = retire[0] && !trap_now[0] && mtype_done[tag[0]];
  assign io_debug_inst_0_bits_mtype_bits = io_debug_inst_0_bits_mtype_valid ? mtype_value[tag[0]] : 0;
  assign io_debug_inst_0_bits_vecWrites_0_valid = visible_vec[0][133] && !trap_now[0];
  assign io_debug_inst_0_bits_vecWrites_0_bits_idx = visible_vec[0][132:128];
  assign io_debug_inst_0_bits_vecWrites_0_bits_data = visible_vec[0][127:0];
  assign io_debug_inst_0_bits_vecWrites_1_valid = visible_vec[1][133] && !trap_now[0];
  assign io_debug_inst_0_bits_vecWrites_1_bits_idx = visible_vec[1][132:128];
  assign io_debug_inst_0_bits_vecWrites_1_bits_data = visible_vec[1][127:0];
  assign io_debug_inst_0_bits_vecWrites_2_valid = visible_vec[2][133] && !trap_now[0];
  assign io_debug_inst_0_bits_vecWrites_2_bits_idx = visible_vec[2][132:128];
  assign io_debug_inst_0_bits_vecWrites_2_bits_data = visible_vec[2][127:0];
  assign io_debug_inst_0_bits_vecWrites_3_valid = visible_vec[3][133] && !trap_now[0];
  assign io_debug_inst_0_bits_vecWrites_3_bits_idx = visible_vec[3][132:128];
  assign io_debug_inst_0_bits_vecWrites_3_bits_data = visible_vec[3][127:0];
  assign io_debug_inst_0_bits_vecWrites_4_valid = visible_vec[4][133] && !trap_now[0];
  assign io_debug_inst_0_bits_vecWrites_4_bits_idx = visible_vec[4][132:128];
  assign io_debug_inst_0_bits_vecWrites_4_bits_data = visible_vec[4][127:0];
  assign io_debug_inst_0_bits_vecWrites_5_valid = visible_vec[5][133] && !trap_now[0];
  assign io_debug_inst_0_bits_vecWrites_5_bits_idx = visible_vec[5][132:128];
  assign io_debug_inst_0_bits_vecWrites_5_bits_data = visible_vec[5][127:0];
  assign io_debug_inst_0_bits_vecWrites_6_valid = visible_vec[6][133] && !trap_now[0];
  assign io_debug_inst_0_bits_vecWrites_6_bits_idx = visible_vec[6][132:128];
  assign io_debug_inst_0_bits_vecWrites_6_bits_data = visible_vec[6][127:0];
  assign io_debug_inst_0_bits_vecWrites_7_valid = visible_vec[7][133] && !trap_now[0];
  assign io_debug_inst_0_bits_vecWrites_7_bits_idx = visible_vec[7][132:128];
  assign io_debug_inst_0_bits_vecWrites_7_bits_data = visible_vec[7][127:0];
  assign io_debug_inst_0_bits_tileWrites_0_valid = visible_tile[0][2052] && !trap_now[0];
  assign io_debug_inst_0_bits_tileWrites_0_bits_idx = visible_tile[0][2051:2048];
  assign {
      io_debug_inst_0_bits_tileWrites_0_bits_data_15,
      io_debug_inst_0_bits_tileWrites_0_bits_data_14,
      io_debug_inst_0_bits_tileWrites_0_bits_data_13,
      io_debug_inst_0_bits_tileWrites_0_bits_data_12,
      io_debug_inst_0_bits_tileWrites_0_bits_data_11,
      io_debug_inst_0_bits_tileWrites_0_bits_data_10,
      io_debug_inst_0_bits_tileWrites_0_bits_data_9,
      io_debug_inst_0_bits_tileWrites_0_bits_data_8,
      io_debug_inst_0_bits_tileWrites_0_bits_data_7,
      io_debug_inst_0_bits_tileWrites_0_bits_data_6,
      io_debug_inst_0_bits_tileWrites_0_bits_data_5,
      io_debug_inst_0_bits_tileWrites_0_bits_data_4,
      io_debug_inst_0_bits_tileWrites_0_bits_data_3,
      io_debug_inst_0_bits_tileWrites_0_bits_data_2,
      io_debug_inst_0_bits_tileWrites_0_bits_data_1,
      io_debug_inst_0_bits_tileWrites_0_bits_data_0
  } = visible_tile[0][2047:0];
  assign io_debug_inst_0_bits_tileWrites_1_valid = visible_tile[1][2052] && !trap_now[0];
  assign io_debug_inst_0_bits_tileWrites_1_bits_idx = visible_tile[1][2051:2048];
  assign {
      io_debug_inst_0_bits_tileWrites_1_bits_data_15,
      io_debug_inst_0_bits_tileWrites_1_bits_data_14,
      io_debug_inst_0_bits_tileWrites_1_bits_data_13,
      io_debug_inst_0_bits_tileWrites_1_bits_data_12,
      io_debug_inst_0_bits_tileWrites_1_bits_data_11,
      io_debug_inst_0_bits_tileWrites_1_bits_data_10,
      io_debug_inst_0_bits_tileWrites_1_bits_data_9,
      io_debug_inst_0_bits_tileWrites_1_bits_data_8,
      io_debug_inst_0_bits_tileWrites_1_bits_data_7,
      io_debug_inst_0_bits_tileWrites_1_bits_data_6,
      io_debug_inst_0_bits_tileWrites_1_bits_data_5,
      io_debug_inst_0_bits_tileWrites_1_bits_data_4,
      io_debug_inst_0_bits_tileWrites_1_bits_data_3,
      io_debug_inst_0_bits_tileWrites_1_bits_data_2,
      io_debug_inst_0_bits_tileWrites_1_bits_data_1,
      io_debug_inst_0_bits_tileWrites_1_bits_data_0
  } = visible_tile[1][2047:0];
  assign io_debug_inst_0_bits_tileWrites_2_valid = visible_tile[2][2052] && !trap_now[0];
  assign io_debug_inst_0_bits_tileWrites_2_bits_idx = visible_tile[2][2051:2048];
  assign {
      io_debug_inst_0_bits_tileWrites_2_bits_data_15,
      io_debug_inst_0_bits_tileWrites_2_bits_data_14,
      io_debug_inst_0_bits_tileWrites_2_bits_data_13,
      io_debug_inst_0_bits_tileWrites_2_bits_data_12,
      io_debug_inst_0_bits_tileWrites_2_bits_data_11,
      io_debug_inst_0_bits_tileWrites_2_bits_data_10,
      io_debug_inst_0_bits_tileWrites_2_bits_data_9,
      io_debug_inst_0_bits_tileWrites_2_bits_data_8,
      io_debug_inst_0_bits_tileWrites_2_bits_data_7,
      io_debug_inst_0_bits_tileWrites_2_bits_data_6,
      io_debug_inst_0_bits_tileWrites_2_bits_data_5,
      io_debug_inst_0_bits_tileWrites_2_bits_data_4,
      io_debug_inst_0_bits_tileWrites_2_bits_data_3,
      io_debug_inst_0_bits_tileWrites_2_bits_data_2,
      io_debug_inst_0_bits_tileWrites_2_bits_data_1,
      io_debug_inst_0_bits_tileWrites_2_bits_data_0
  } = visible_tile[2][2047:0];
  assign io_debug_inst_0_bits_tileWrites_3_valid = visible_tile[3][2052] && !trap_now[0];
  assign io_debug_inst_0_bits_tileWrites_3_bits_idx = visible_tile[3][2051:2048];
  assign {
      io_debug_inst_0_bits_tileWrites_3_bits_data_15,
      io_debug_inst_0_bits_tileWrites_3_bits_data_14,
      io_debug_inst_0_bits_tileWrites_3_bits_data_13,
      io_debug_inst_0_bits_tileWrites_3_bits_data_12,
      io_debug_inst_0_bits_tileWrites_3_bits_data_11,
      io_debug_inst_0_bits_tileWrites_3_bits_data_10,
      io_debug_inst_0_bits_tileWrites_3_bits_data_9,
      io_debug_inst_0_bits_tileWrites_3_bits_data_8,
      io_debug_inst_0_bits_tileWrites_3_bits_data_7,
      io_debug_inst_0_bits_tileWrites_3_bits_data_6,
      io_debug_inst_0_bits_tileWrites_3_bits_data_5,
      io_debug_inst_0_bits_tileWrites_3_bits_data_4,
      io_debug_inst_0_bits_tileWrites_3_bits_data_3,
      io_debug_inst_0_bits_tileWrites_3_bits_data_2,
      io_debug_inst_0_bits_tileWrites_3_bits_data_1,
      io_debug_inst_0_bits_tileWrites_3_bits_data_0
  } = visible_tile[3][2047:0];

  // 退休口 1
  assign io_debug_inst_1_valid = retire[1];
  assign io_debug_inst_1_bits_pc = retire[1] ? q_addr[1] : 0;
  assign io_debug_inst_1_bits_inst = retire[1] ? q_inst[1] : 0;
  assign io_debug_inst_1_bits_data = retire[1] ? next_state[1][127:0] : 0;
  assign io_debug_inst_1_bits_idx = !retire[1] ? 0 :
      trap_now[1] || q_idx[1] == LOAD_X0 ? NONE : q_idx[1];
  assign io_debug_inst_1_bits_trap = retire[1] && trap_now[1];
  assign io_debug_inst_1_bits_mtype_valid = retire[1] && !trap_now[1] && mtype_done[tag[1]];
  assign io_debug_inst_1_bits_mtype_bits = io_debug_inst_1_bits_mtype_valid ? mtype_value[tag[1]] : 0;
  assign io_debug_inst_1_bits_vecWrites_0_valid = visible_vec[8][133] && !trap_now[1];
  assign io_debug_inst_1_bits_vecWrites_0_bits_idx = visible_vec[8][132:128];
  assign io_debug_inst_1_bits_vecWrites_0_bits_data = visible_vec[8][127:0];
  assign io_debug_inst_1_bits_vecWrites_1_valid = visible_vec[9][133] && !trap_now[1];
  assign io_debug_inst_1_bits_vecWrites_1_bits_idx = visible_vec[9][132:128];
  assign io_debug_inst_1_bits_vecWrites_1_bits_data = visible_vec[9][127:0];
  assign io_debug_inst_1_bits_vecWrites_2_valid = visible_vec[10][133] && !trap_now[1];
  assign io_debug_inst_1_bits_vecWrites_2_bits_idx = visible_vec[10][132:128];
  assign io_debug_inst_1_bits_vecWrites_2_bits_data = visible_vec[10][127:0];
  assign io_debug_inst_1_bits_vecWrites_3_valid = visible_vec[11][133] && !trap_now[1];
  assign io_debug_inst_1_bits_vecWrites_3_bits_idx = visible_vec[11][132:128];
  assign io_debug_inst_1_bits_vecWrites_3_bits_data = visible_vec[11][127:0];
  assign io_debug_inst_1_bits_vecWrites_4_valid = visible_vec[12][133] && !trap_now[1];
  assign io_debug_inst_1_bits_vecWrites_4_bits_idx = visible_vec[12][132:128];
  assign io_debug_inst_1_bits_vecWrites_4_bits_data = visible_vec[12][127:0];
  assign io_debug_inst_1_bits_vecWrites_5_valid = visible_vec[13][133] && !trap_now[1];
  assign io_debug_inst_1_bits_vecWrites_5_bits_idx = visible_vec[13][132:128];
  assign io_debug_inst_1_bits_vecWrites_5_bits_data = visible_vec[13][127:0];
  assign io_debug_inst_1_bits_vecWrites_6_valid = visible_vec[14][133] && !trap_now[1];
  assign io_debug_inst_1_bits_vecWrites_6_bits_idx = visible_vec[14][132:128];
  assign io_debug_inst_1_bits_vecWrites_6_bits_data = visible_vec[14][127:0];
  assign io_debug_inst_1_bits_vecWrites_7_valid = visible_vec[15][133] && !trap_now[1];
  assign io_debug_inst_1_bits_vecWrites_7_bits_idx = visible_vec[15][132:128];
  assign io_debug_inst_1_bits_vecWrites_7_bits_data = visible_vec[15][127:0];
  assign io_debug_inst_1_bits_tileWrites_0_valid = visible_tile[4][2052] && !trap_now[1];
  assign io_debug_inst_1_bits_tileWrites_0_bits_idx = visible_tile[4][2051:2048];
  assign {
      io_debug_inst_1_bits_tileWrites_0_bits_data_15,
      io_debug_inst_1_bits_tileWrites_0_bits_data_14,
      io_debug_inst_1_bits_tileWrites_0_bits_data_13,
      io_debug_inst_1_bits_tileWrites_0_bits_data_12,
      io_debug_inst_1_bits_tileWrites_0_bits_data_11,
      io_debug_inst_1_bits_tileWrites_0_bits_data_10,
      io_debug_inst_1_bits_tileWrites_0_bits_data_9,
      io_debug_inst_1_bits_tileWrites_0_bits_data_8,
      io_debug_inst_1_bits_tileWrites_0_bits_data_7,
      io_debug_inst_1_bits_tileWrites_0_bits_data_6,
      io_debug_inst_1_bits_tileWrites_0_bits_data_5,
      io_debug_inst_1_bits_tileWrites_0_bits_data_4,
      io_debug_inst_1_bits_tileWrites_0_bits_data_3,
      io_debug_inst_1_bits_tileWrites_0_bits_data_2,
      io_debug_inst_1_bits_tileWrites_0_bits_data_1,
      io_debug_inst_1_bits_tileWrites_0_bits_data_0
  } = visible_tile[4][2047:0];
  assign io_debug_inst_1_bits_tileWrites_1_valid = visible_tile[5][2052] && !trap_now[1];
  assign io_debug_inst_1_bits_tileWrites_1_bits_idx = visible_tile[5][2051:2048];
  assign {
      io_debug_inst_1_bits_tileWrites_1_bits_data_15,
      io_debug_inst_1_bits_tileWrites_1_bits_data_14,
      io_debug_inst_1_bits_tileWrites_1_bits_data_13,
      io_debug_inst_1_bits_tileWrites_1_bits_data_12,
      io_debug_inst_1_bits_tileWrites_1_bits_data_11,
      io_debug_inst_1_bits_tileWrites_1_bits_data_10,
      io_debug_inst_1_bits_tileWrites_1_bits_data_9,
      io_debug_inst_1_bits_tileWrites_1_bits_data_8,
      io_debug_inst_1_bits_tileWrites_1_bits_data_7,
      io_debug_inst_1_bits_tileWrites_1_bits_data_6,
      io_debug_inst_1_bits_tileWrites_1_bits_data_5,
      io_debug_inst_1_bits_tileWrites_1_bits_data_4,
      io_debug_inst_1_bits_tileWrites_1_bits_data_3,
      io_debug_inst_1_bits_tileWrites_1_bits_data_2,
      io_debug_inst_1_bits_tileWrites_1_bits_data_1,
      io_debug_inst_1_bits_tileWrites_1_bits_data_0
  } = visible_tile[5][2047:0];
  assign io_debug_inst_1_bits_tileWrites_2_valid = visible_tile[6][2052] && !trap_now[1];
  assign io_debug_inst_1_bits_tileWrites_2_bits_idx = visible_tile[6][2051:2048];
  assign {
      io_debug_inst_1_bits_tileWrites_2_bits_data_15,
      io_debug_inst_1_bits_tileWrites_2_bits_data_14,
      io_debug_inst_1_bits_tileWrites_2_bits_data_13,
      io_debug_inst_1_bits_tileWrites_2_bits_data_12,
      io_debug_inst_1_bits_tileWrites_2_bits_data_11,
      io_debug_inst_1_bits_tileWrites_2_bits_data_10,
      io_debug_inst_1_bits_tileWrites_2_bits_data_9,
      io_debug_inst_1_bits_tileWrites_2_bits_data_8,
      io_debug_inst_1_bits_tileWrites_2_bits_data_7,
      io_debug_inst_1_bits_tileWrites_2_bits_data_6,
      io_debug_inst_1_bits_tileWrites_2_bits_data_5,
      io_debug_inst_1_bits_tileWrites_2_bits_data_4,
      io_debug_inst_1_bits_tileWrites_2_bits_data_3,
      io_debug_inst_1_bits_tileWrites_2_bits_data_2,
      io_debug_inst_1_bits_tileWrites_2_bits_data_1,
      io_debug_inst_1_bits_tileWrites_2_bits_data_0
  } = visible_tile[6][2047:0];
  assign io_debug_inst_1_bits_tileWrites_3_valid = visible_tile[7][2052] && !trap_now[1];
  assign io_debug_inst_1_bits_tileWrites_3_bits_idx = visible_tile[7][2051:2048];
  assign {
      io_debug_inst_1_bits_tileWrites_3_bits_data_15,
      io_debug_inst_1_bits_tileWrites_3_bits_data_14,
      io_debug_inst_1_bits_tileWrites_3_bits_data_13,
      io_debug_inst_1_bits_tileWrites_3_bits_data_12,
      io_debug_inst_1_bits_tileWrites_3_bits_data_11,
      io_debug_inst_1_bits_tileWrites_3_bits_data_10,
      io_debug_inst_1_bits_tileWrites_3_bits_data_9,
      io_debug_inst_1_bits_tileWrites_3_bits_data_8,
      io_debug_inst_1_bits_tileWrites_3_bits_data_7,
      io_debug_inst_1_bits_tileWrites_3_bits_data_6,
      io_debug_inst_1_bits_tileWrites_3_bits_data_5,
      io_debug_inst_1_bits_tileWrites_3_bits_data_4,
      io_debug_inst_1_bits_tileWrites_3_bits_data_3,
      io_debug_inst_1_bits_tileWrites_3_bits_data_2,
      io_debug_inst_1_bits_tileWrites_3_bits_data_1,
      io_debug_inst_1_bits_tileWrites_3_bits_data_0
  } = visible_tile[7][2047:0];

  // 退休口 2
  assign io_debug_inst_2_valid = retire[2];
  assign io_debug_inst_2_bits_pc = retire[2] ? q_addr[2] : 0;
  assign io_debug_inst_2_bits_inst = retire[2] ? q_inst[2] : 0;
  assign io_debug_inst_2_bits_data = retire[2] ? next_state[2][127:0] : 0;
  assign io_debug_inst_2_bits_idx = !retire[2] ? 0 :
      trap_now[2] || q_idx[2] == LOAD_X0 ? NONE : q_idx[2];
  assign io_debug_inst_2_bits_trap = retire[2] && trap_now[2];
  assign io_debug_inst_2_bits_mtype_valid = retire[2] && !trap_now[2] && mtype_done[tag[2]];
  assign io_debug_inst_2_bits_mtype_bits = io_debug_inst_2_bits_mtype_valid ? mtype_value[tag[2]] : 0;
  assign io_debug_inst_2_bits_vecWrites_0_valid = visible_vec[16][133] && !trap_now[2];
  assign io_debug_inst_2_bits_vecWrites_0_bits_idx = visible_vec[16][132:128];
  assign io_debug_inst_2_bits_vecWrites_0_bits_data = visible_vec[16][127:0];
  assign io_debug_inst_2_bits_vecWrites_1_valid = visible_vec[17][133] && !trap_now[2];
  assign io_debug_inst_2_bits_vecWrites_1_bits_idx = visible_vec[17][132:128];
  assign io_debug_inst_2_bits_vecWrites_1_bits_data = visible_vec[17][127:0];
  assign io_debug_inst_2_bits_vecWrites_2_valid = visible_vec[18][133] && !trap_now[2];
  assign io_debug_inst_2_bits_vecWrites_2_bits_idx = visible_vec[18][132:128];
  assign io_debug_inst_2_bits_vecWrites_2_bits_data = visible_vec[18][127:0];
  assign io_debug_inst_2_bits_vecWrites_3_valid = visible_vec[19][133] && !trap_now[2];
  assign io_debug_inst_2_bits_vecWrites_3_bits_idx = visible_vec[19][132:128];
  assign io_debug_inst_2_bits_vecWrites_3_bits_data = visible_vec[19][127:0];
  assign io_debug_inst_2_bits_vecWrites_4_valid = visible_vec[20][133] && !trap_now[2];
  assign io_debug_inst_2_bits_vecWrites_4_bits_idx = visible_vec[20][132:128];
  assign io_debug_inst_2_bits_vecWrites_4_bits_data = visible_vec[20][127:0];
  assign io_debug_inst_2_bits_vecWrites_5_valid = visible_vec[21][133] && !trap_now[2];
  assign io_debug_inst_2_bits_vecWrites_5_bits_idx = visible_vec[21][132:128];
  assign io_debug_inst_2_bits_vecWrites_5_bits_data = visible_vec[21][127:0];
  assign io_debug_inst_2_bits_vecWrites_6_valid = visible_vec[22][133] && !trap_now[2];
  assign io_debug_inst_2_bits_vecWrites_6_bits_idx = visible_vec[22][132:128];
  assign io_debug_inst_2_bits_vecWrites_6_bits_data = visible_vec[22][127:0];
  assign io_debug_inst_2_bits_vecWrites_7_valid = visible_vec[23][133] && !trap_now[2];
  assign io_debug_inst_2_bits_vecWrites_7_bits_idx = visible_vec[23][132:128];
  assign io_debug_inst_2_bits_vecWrites_7_bits_data = visible_vec[23][127:0];
  assign io_debug_inst_2_bits_tileWrites_0_valid = visible_tile[8][2052] && !trap_now[2];
  assign io_debug_inst_2_bits_tileWrites_0_bits_idx = visible_tile[8][2051:2048];
  assign {
      io_debug_inst_2_bits_tileWrites_0_bits_data_15,
      io_debug_inst_2_bits_tileWrites_0_bits_data_14,
      io_debug_inst_2_bits_tileWrites_0_bits_data_13,
      io_debug_inst_2_bits_tileWrites_0_bits_data_12,
      io_debug_inst_2_bits_tileWrites_0_bits_data_11,
      io_debug_inst_2_bits_tileWrites_0_bits_data_10,
      io_debug_inst_2_bits_tileWrites_0_bits_data_9,
      io_debug_inst_2_bits_tileWrites_0_bits_data_8,
      io_debug_inst_2_bits_tileWrites_0_bits_data_7,
      io_debug_inst_2_bits_tileWrites_0_bits_data_6,
      io_debug_inst_2_bits_tileWrites_0_bits_data_5,
      io_debug_inst_2_bits_tileWrites_0_bits_data_4,
      io_debug_inst_2_bits_tileWrites_0_bits_data_3,
      io_debug_inst_2_bits_tileWrites_0_bits_data_2,
      io_debug_inst_2_bits_tileWrites_0_bits_data_1,
      io_debug_inst_2_bits_tileWrites_0_bits_data_0
  } = visible_tile[8][2047:0];
  assign io_debug_inst_2_bits_tileWrites_1_valid = visible_tile[9][2052] && !trap_now[2];
  assign io_debug_inst_2_bits_tileWrites_1_bits_idx = visible_tile[9][2051:2048];
  assign {
      io_debug_inst_2_bits_tileWrites_1_bits_data_15,
      io_debug_inst_2_bits_tileWrites_1_bits_data_14,
      io_debug_inst_2_bits_tileWrites_1_bits_data_13,
      io_debug_inst_2_bits_tileWrites_1_bits_data_12,
      io_debug_inst_2_bits_tileWrites_1_bits_data_11,
      io_debug_inst_2_bits_tileWrites_1_bits_data_10,
      io_debug_inst_2_bits_tileWrites_1_bits_data_9,
      io_debug_inst_2_bits_tileWrites_1_bits_data_8,
      io_debug_inst_2_bits_tileWrites_1_bits_data_7,
      io_debug_inst_2_bits_tileWrites_1_bits_data_6,
      io_debug_inst_2_bits_tileWrites_1_bits_data_5,
      io_debug_inst_2_bits_tileWrites_1_bits_data_4,
      io_debug_inst_2_bits_tileWrites_1_bits_data_3,
      io_debug_inst_2_bits_tileWrites_1_bits_data_2,
      io_debug_inst_2_bits_tileWrites_1_bits_data_1,
      io_debug_inst_2_bits_tileWrites_1_bits_data_0
  } = visible_tile[9][2047:0];
  assign io_debug_inst_2_bits_tileWrites_2_valid = visible_tile[10][2052] && !trap_now[2];
  assign io_debug_inst_2_bits_tileWrites_2_bits_idx = visible_tile[10][2051:2048];
  assign {
      io_debug_inst_2_bits_tileWrites_2_bits_data_15,
      io_debug_inst_2_bits_tileWrites_2_bits_data_14,
      io_debug_inst_2_bits_tileWrites_2_bits_data_13,
      io_debug_inst_2_bits_tileWrites_2_bits_data_12,
      io_debug_inst_2_bits_tileWrites_2_bits_data_11,
      io_debug_inst_2_bits_tileWrites_2_bits_data_10,
      io_debug_inst_2_bits_tileWrites_2_bits_data_9,
      io_debug_inst_2_bits_tileWrites_2_bits_data_8,
      io_debug_inst_2_bits_tileWrites_2_bits_data_7,
      io_debug_inst_2_bits_tileWrites_2_bits_data_6,
      io_debug_inst_2_bits_tileWrites_2_bits_data_5,
      io_debug_inst_2_bits_tileWrites_2_bits_data_4,
      io_debug_inst_2_bits_tileWrites_2_bits_data_3,
      io_debug_inst_2_bits_tileWrites_2_bits_data_2,
      io_debug_inst_2_bits_tileWrites_2_bits_data_1,
      io_debug_inst_2_bits_tileWrites_2_bits_data_0
  } = visible_tile[10][2047:0];
  assign io_debug_inst_2_bits_tileWrites_3_valid = visible_tile[11][2052] && !trap_now[2];
  assign io_debug_inst_2_bits_tileWrites_3_bits_idx = visible_tile[11][2051:2048];
  assign {
      io_debug_inst_2_bits_tileWrites_3_bits_data_15,
      io_debug_inst_2_bits_tileWrites_3_bits_data_14,
      io_debug_inst_2_bits_tileWrites_3_bits_data_13,
      io_debug_inst_2_bits_tileWrites_3_bits_data_12,
      io_debug_inst_2_bits_tileWrites_3_bits_data_11,
      io_debug_inst_2_bits_tileWrites_3_bits_data_10,
      io_debug_inst_2_bits_tileWrites_3_bits_data_9,
      io_debug_inst_2_bits_tileWrites_3_bits_data_8,
      io_debug_inst_2_bits_tileWrites_3_bits_data_7,
      io_debug_inst_2_bits_tileWrites_3_bits_data_6,
      io_debug_inst_2_bits_tileWrites_3_bits_data_5,
      io_debug_inst_2_bits_tileWrites_3_bits_data_4,
      io_debug_inst_2_bits_tileWrites_3_bits_data_3,
      io_debug_inst_2_bits_tileWrites_3_bits_data_2,
      io_debug_inst_2_bits_tileWrites_3_bits_data_1,
      io_debug_inst_2_bits_tileWrites_3_bits_data_0
  } = visible_tile[11][2047:0];

  // 退休口 3
  assign io_debug_inst_3_valid = retire[3];
  assign io_debug_inst_3_bits_pc = retire[3] ? q_addr[3] : 0;
  assign io_debug_inst_3_bits_inst = retire[3] ? q_inst[3] : 0;
  assign io_debug_inst_3_bits_data = retire[3] ? next_state[3][127:0] : 0;
  assign io_debug_inst_3_bits_idx = !retire[3] ? 0 :
      trap_now[3] || q_idx[3] == LOAD_X0 ? NONE : q_idx[3];
  assign io_debug_inst_3_bits_trap = retire[3] && trap_now[3];
  assign io_debug_inst_3_bits_mtype_valid = retire[3] && !trap_now[3] && mtype_done[tag[3]];
  assign io_debug_inst_3_bits_mtype_bits = io_debug_inst_3_bits_mtype_valid ? mtype_value[tag[3]] : 0;
  assign io_debug_inst_3_bits_vecWrites_0_valid = visible_vec[24][133] && !trap_now[3];
  assign io_debug_inst_3_bits_vecWrites_0_bits_idx = visible_vec[24][132:128];
  assign io_debug_inst_3_bits_vecWrites_0_bits_data = visible_vec[24][127:0];
  assign io_debug_inst_3_bits_vecWrites_1_valid = visible_vec[25][133] && !trap_now[3];
  assign io_debug_inst_3_bits_vecWrites_1_bits_idx = visible_vec[25][132:128];
  assign io_debug_inst_3_bits_vecWrites_1_bits_data = visible_vec[25][127:0];
  assign io_debug_inst_3_bits_vecWrites_2_valid = visible_vec[26][133] && !trap_now[3];
  assign io_debug_inst_3_bits_vecWrites_2_bits_idx = visible_vec[26][132:128];
  assign io_debug_inst_3_bits_vecWrites_2_bits_data = visible_vec[26][127:0];
  assign io_debug_inst_3_bits_vecWrites_3_valid = visible_vec[27][133] && !trap_now[3];
  assign io_debug_inst_3_bits_vecWrites_3_bits_idx = visible_vec[27][132:128];
  assign io_debug_inst_3_bits_vecWrites_3_bits_data = visible_vec[27][127:0];
  assign io_debug_inst_3_bits_vecWrites_4_valid = visible_vec[28][133] && !trap_now[3];
  assign io_debug_inst_3_bits_vecWrites_4_bits_idx = visible_vec[28][132:128];
  assign io_debug_inst_3_bits_vecWrites_4_bits_data = visible_vec[28][127:0];
  assign io_debug_inst_3_bits_vecWrites_5_valid = visible_vec[29][133] && !trap_now[3];
  assign io_debug_inst_3_bits_vecWrites_5_bits_idx = visible_vec[29][132:128];
  assign io_debug_inst_3_bits_vecWrites_5_bits_data = visible_vec[29][127:0];
  assign io_debug_inst_3_bits_vecWrites_6_valid = visible_vec[30][133] && !trap_now[3];
  assign io_debug_inst_3_bits_vecWrites_6_bits_idx = visible_vec[30][132:128];
  assign io_debug_inst_3_bits_vecWrites_6_bits_data = visible_vec[30][127:0];
  assign io_debug_inst_3_bits_vecWrites_7_valid = visible_vec[31][133] && !trap_now[3];
  assign io_debug_inst_3_bits_vecWrites_7_bits_idx = visible_vec[31][132:128];
  assign io_debug_inst_3_bits_vecWrites_7_bits_data = visible_vec[31][127:0];
  assign io_debug_inst_3_bits_tileWrites_0_valid = visible_tile[12][2052] && !trap_now[3];
  assign io_debug_inst_3_bits_tileWrites_0_bits_idx = visible_tile[12][2051:2048];
  assign {
      io_debug_inst_3_bits_tileWrites_0_bits_data_15,
      io_debug_inst_3_bits_tileWrites_0_bits_data_14,
      io_debug_inst_3_bits_tileWrites_0_bits_data_13,
      io_debug_inst_3_bits_tileWrites_0_bits_data_12,
      io_debug_inst_3_bits_tileWrites_0_bits_data_11,
      io_debug_inst_3_bits_tileWrites_0_bits_data_10,
      io_debug_inst_3_bits_tileWrites_0_bits_data_9,
      io_debug_inst_3_bits_tileWrites_0_bits_data_8,
      io_debug_inst_3_bits_tileWrites_0_bits_data_7,
      io_debug_inst_3_bits_tileWrites_0_bits_data_6,
      io_debug_inst_3_bits_tileWrites_0_bits_data_5,
      io_debug_inst_3_bits_tileWrites_0_bits_data_4,
      io_debug_inst_3_bits_tileWrites_0_bits_data_3,
      io_debug_inst_3_bits_tileWrites_0_bits_data_2,
      io_debug_inst_3_bits_tileWrites_0_bits_data_1,
      io_debug_inst_3_bits_tileWrites_0_bits_data_0
  } = visible_tile[12][2047:0];
  assign io_debug_inst_3_bits_tileWrites_1_valid = visible_tile[13][2052] && !trap_now[3];
  assign io_debug_inst_3_bits_tileWrites_1_bits_idx = visible_tile[13][2051:2048];
  assign {
      io_debug_inst_3_bits_tileWrites_1_bits_data_15,
      io_debug_inst_3_bits_tileWrites_1_bits_data_14,
      io_debug_inst_3_bits_tileWrites_1_bits_data_13,
      io_debug_inst_3_bits_tileWrites_1_bits_data_12,
      io_debug_inst_3_bits_tileWrites_1_bits_data_11,
      io_debug_inst_3_bits_tileWrites_1_bits_data_10,
      io_debug_inst_3_bits_tileWrites_1_bits_data_9,
      io_debug_inst_3_bits_tileWrites_1_bits_data_8,
      io_debug_inst_3_bits_tileWrites_1_bits_data_7,
      io_debug_inst_3_bits_tileWrites_1_bits_data_6,
      io_debug_inst_3_bits_tileWrites_1_bits_data_5,
      io_debug_inst_3_bits_tileWrites_1_bits_data_4,
      io_debug_inst_3_bits_tileWrites_1_bits_data_3,
      io_debug_inst_3_bits_tileWrites_1_bits_data_2,
      io_debug_inst_3_bits_tileWrites_1_bits_data_1,
      io_debug_inst_3_bits_tileWrites_1_bits_data_0
  } = visible_tile[13][2047:0];
  assign io_debug_inst_3_bits_tileWrites_2_valid = visible_tile[14][2052] && !trap_now[3];
  assign io_debug_inst_3_bits_tileWrites_2_bits_idx = visible_tile[14][2051:2048];
  assign {
      io_debug_inst_3_bits_tileWrites_2_bits_data_15,
      io_debug_inst_3_bits_tileWrites_2_bits_data_14,
      io_debug_inst_3_bits_tileWrites_2_bits_data_13,
      io_debug_inst_3_bits_tileWrites_2_bits_data_12,
      io_debug_inst_3_bits_tileWrites_2_bits_data_11,
      io_debug_inst_3_bits_tileWrites_2_bits_data_10,
      io_debug_inst_3_bits_tileWrites_2_bits_data_9,
      io_debug_inst_3_bits_tileWrites_2_bits_data_8,
      io_debug_inst_3_bits_tileWrites_2_bits_data_7,
      io_debug_inst_3_bits_tileWrites_2_bits_data_6,
      io_debug_inst_3_bits_tileWrites_2_bits_data_5,
      io_debug_inst_3_bits_tileWrites_2_bits_data_4,
      io_debug_inst_3_bits_tileWrites_2_bits_data_3,
      io_debug_inst_3_bits_tileWrites_2_bits_data_2,
      io_debug_inst_3_bits_tileWrites_2_bits_data_1,
      io_debug_inst_3_bits_tileWrites_2_bits_data_0
  } = visible_tile[14][2047:0];
  assign io_debug_inst_3_bits_tileWrites_3_valid = visible_tile[15][2052] && !trap_now[3];
  assign io_debug_inst_3_bits_tileWrites_3_bits_idx = visible_tile[15][2051:2048];
  assign {
      io_debug_inst_3_bits_tileWrites_3_bits_data_15,
      io_debug_inst_3_bits_tileWrites_3_bits_data_14,
      io_debug_inst_3_bits_tileWrites_3_bits_data_13,
      io_debug_inst_3_bits_tileWrites_3_bits_data_12,
      io_debug_inst_3_bits_tileWrites_3_bits_data_11,
      io_debug_inst_3_bits_tileWrites_3_bits_data_10,
      io_debug_inst_3_bits_tileWrites_3_bits_data_9,
      io_debug_inst_3_bits_tileWrites_3_bits_data_8,
      io_debug_inst_3_bits_tileWrites_3_bits_data_7,
      io_debug_inst_3_bits_tileWrites_3_bits_data_6,
      io_debug_inst_3_bits_tileWrites_3_bits_data_5,
      io_debug_inst_3_bits_tileWrites_3_bits_data_4,
      io_debug_inst_3_bits_tileWrites_3_bits_data_3,
      io_debug_inst_3_bits_tileWrites_3_bits_data_2,
      io_debug_inst_3_bits_tileWrites_3_bits_data_1,
      io_debug_inst_3_bits_tileWrites_3_bits_data_0
  } = visible_tile[15][2047:0];

  // 退休口 4
  assign io_debug_inst_4_valid = retire[4];
  assign io_debug_inst_4_bits_pc = retire[4] ? q_addr[4] : 0;
  assign io_debug_inst_4_bits_inst = retire[4] ? q_inst[4] : 0;
  assign io_debug_inst_4_bits_data = retire[4] ? next_state[4][127:0] : 0;
  assign io_debug_inst_4_bits_idx = !retire[4] ? 0 :
      trap_now[4] || q_idx[4] == LOAD_X0 ? NONE : q_idx[4];
  assign io_debug_inst_4_bits_trap = retire[4] && trap_now[4];
  assign io_debug_inst_4_bits_mtype_valid = retire[4] && !trap_now[4] && mtype_done[tag[4]];
  assign io_debug_inst_4_bits_mtype_bits = io_debug_inst_4_bits_mtype_valid ? mtype_value[tag[4]] : 0;
  assign io_debug_inst_4_bits_vecWrites_0_valid = visible_vec[32][133] && !trap_now[4];
  assign io_debug_inst_4_bits_vecWrites_0_bits_idx = visible_vec[32][132:128];
  assign io_debug_inst_4_bits_vecWrites_0_bits_data = visible_vec[32][127:0];
  assign io_debug_inst_4_bits_vecWrites_1_valid = visible_vec[33][133] && !trap_now[4];
  assign io_debug_inst_4_bits_vecWrites_1_bits_idx = visible_vec[33][132:128];
  assign io_debug_inst_4_bits_vecWrites_1_bits_data = visible_vec[33][127:0];
  assign io_debug_inst_4_bits_vecWrites_2_valid = visible_vec[34][133] && !trap_now[4];
  assign io_debug_inst_4_bits_vecWrites_2_bits_idx = visible_vec[34][132:128];
  assign io_debug_inst_4_bits_vecWrites_2_bits_data = visible_vec[34][127:0];
  assign io_debug_inst_4_bits_vecWrites_3_valid = visible_vec[35][133] && !trap_now[4];
  assign io_debug_inst_4_bits_vecWrites_3_bits_idx = visible_vec[35][132:128];
  assign io_debug_inst_4_bits_vecWrites_3_bits_data = visible_vec[35][127:0];
  assign io_debug_inst_4_bits_vecWrites_4_valid = visible_vec[36][133] && !trap_now[4];
  assign io_debug_inst_4_bits_vecWrites_4_bits_idx = visible_vec[36][132:128];
  assign io_debug_inst_4_bits_vecWrites_4_bits_data = visible_vec[36][127:0];
  assign io_debug_inst_4_bits_vecWrites_5_valid = visible_vec[37][133] && !trap_now[4];
  assign io_debug_inst_4_bits_vecWrites_5_bits_idx = visible_vec[37][132:128];
  assign io_debug_inst_4_bits_vecWrites_5_bits_data = visible_vec[37][127:0];
  assign io_debug_inst_4_bits_vecWrites_6_valid = visible_vec[38][133] && !trap_now[4];
  assign io_debug_inst_4_bits_vecWrites_6_bits_idx = visible_vec[38][132:128];
  assign io_debug_inst_4_bits_vecWrites_6_bits_data = visible_vec[38][127:0];
  assign io_debug_inst_4_bits_vecWrites_7_valid = visible_vec[39][133] && !trap_now[4];
  assign io_debug_inst_4_bits_vecWrites_7_bits_idx = visible_vec[39][132:128];
  assign io_debug_inst_4_bits_vecWrites_7_bits_data = visible_vec[39][127:0];
  assign io_debug_inst_4_bits_tileWrites_0_valid = visible_tile[16][2052] && !trap_now[4];
  assign io_debug_inst_4_bits_tileWrites_0_bits_idx = visible_tile[16][2051:2048];
  assign {
      io_debug_inst_4_bits_tileWrites_0_bits_data_15,
      io_debug_inst_4_bits_tileWrites_0_bits_data_14,
      io_debug_inst_4_bits_tileWrites_0_bits_data_13,
      io_debug_inst_4_bits_tileWrites_0_bits_data_12,
      io_debug_inst_4_bits_tileWrites_0_bits_data_11,
      io_debug_inst_4_bits_tileWrites_0_bits_data_10,
      io_debug_inst_4_bits_tileWrites_0_bits_data_9,
      io_debug_inst_4_bits_tileWrites_0_bits_data_8,
      io_debug_inst_4_bits_tileWrites_0_bits_data_7,
      io_debug_inst_4_bits_tileWrites_0_bits_data_6,
      io_debug_inst_4_bits_tileWrites_0_bits_data_5,
      io_debug_inst_4_bits_tileWrites_0_bits_data_4,
      io_debug_inst_4_bits_tileWrites_0_bits_data_3,
      io_debug_inst_4_bits_tileWrites_0_bits_data_2,
      io_debug_inst_4_bits_tileWrites_0_bits_data_1,
      io_debug_inst_4_bits_tileWrites_0_bits_data_0
  } = visible_tile[16][2047:0];
  assign io_debug_inst_4_bits_tileWrites_1_valid = visible_tile[17][2052] && !trap_now[4];
  assign io_debug_inst_4_bits_tileWrites_1_bits_idx = visible_tile[17][2051:2048];
  assign {
      io_debug_inst_4_bits_tileWrites_1_bits_data_15,
      io_debug_inst_4_bits_tileWrites_1_bits_data_14,
      io_debug_inst_4_bits_tileWrites_1_bits_data_13,
      io_debug_inst_4_bits_tileWrites_1_bits_data_12,
      io_debug_inst_4_bits_tileWrites_1_bits_data_11,
      io_debug_inst_4_bits_tileWrites_1_bits_data_10,
      io_debug_inst_4_bits_tileWrites_1_bits_data_9,
      io_debug_inst_4_bits_tileWrites_1_bits_data_8,
      io_debug_inst_4_bits_tileWrites_1_bits_data_7,
      io_debug_inst_4_bits_tileWrites_1_bits_data_6,
      io_debug_inst_4_bits_tileWrites_1_bits_data_5,
      io_debug_inst_4_bits_tileWrites_1_bits_data_4,
      io_debug_inst_4_bits_tileWrites_1_bits_data_3,
      io_debug_inst_4_bits_tileWrites_1_bits_data_2,
      io_debug_inst_4_bits_tileWrites_1_bits_data_1,
      io_debug_inst_4_bits_tileWrites_1_bits_data_0
  } = visible_tile[17][2047:0];
  assign io_debug_inst_4_bits_tileWrites_2_valid = visible_tile[18][2052] && !trap_now[4];
  assign io_debug_inst_4_bits_tileWrites_2_bits_idx = visible_tile[18][2051:2048];
  assign {
      io_debug_inst_4_bits_tileWrites_2_bits_data_15,
      io_debug_inst_4_bits_tileWrites_2_bits_data_14,
      io_debug_inst_4_bits_tileWrites_2_bits_data_13,
      io_debug_inst_4_bits_tileWrites_2_bits_data_12,
      io_debug_inst_4_bits_tileWrites_2_bits_data_11,
      io_debug_inst_4_bits_tileWrites_2_bits_data_10,
      io_debug_inst_4_bits_tileWrites_2_bits_data_9,
      io_debug_inst_4_bits_tileWrites_2_bits_data_8,
      io_debug_inst_4_bits_tileWrites_2_bits_data_7,
      io_debug_inst_4_bits_tileWrites_2_bits_data_6,
      io_debug_inst_4_bits_tileWrites_2_bits_data_5,
      io_debug_inst_4_bits_tileWrites_2_bits_data_4,
      io_debug_inst_4_bits_tileWrites_2_bits_data_3,
      io_debug_inst_4_bits_tileWrites_2_bits_data_2,
      io_debug_inst_4_bits_tileWrites_2_bits_data_1,
      io_debug_inst_4_bits_tileWrites_2_bits_data_0
  } = visible_tile[18][2047:0];
  assign io_debug_inst_4_bits_tileWrites_3_valid = visible_tile[19][2052] && !trap_now[4];
  assign io_debug_inst_4_bits_tileWrites_3_bits_idx = visible_tile[19][2051:2048];
  assign {
      io_debug_inst_4_bits_tileWrites_3_bits_data_15,
      io_debug_inst_4_bits_tileWrites_3_bits_data_14,
      io_debug_inst_4_bits_tileWrites_3_bits_data_13,
      io_debug_inst_4_bits_tileWrites_3_bits_data_12,
      io_debug_inst_4_bits_tileWrites_3_bits_data_11,
      io_debug_inst_4_bits_tileWrites_3_bits_data_10,
      io_debug_inst_4_bits_tileWrites_3_bits_data_9,
      io_debug_inst_4_bits_tileWrites_3_bits_data_8,
      io_debug_inst_4_bits_tileWrites_3_bits_data_7,
      io_debug_inst_4_bits_tileWrites_3_bits_data_6,
      io_debug_inst_4_bits_tileWrites_3_bits_data_5,
      io_debug_inst_4_bits_tileWrites_3_bits_data_4,
      io_debug_inst_4_bits_tileWrites_3_bits_data_3,
      io_debug_inst_4_bits_tileWrites_3_bits_data_2,
      io_debug_inst_4_bits_tileWrites_3_bits_data_1,
      io_debug_inst_4_bits_tileWrites_3_bits_data_0
  } = visible_tile[19][2047:0];

  // 退休口 5
  assign io_debug_inst_5_valid = retire[5];
  assign io_debug_inst_5_bits_pc = retire[5] ? q_addr[5] : 0;
  assign io_debug_inst_5_bits_inst = retire[5] ? q_inst[5] : 0;
  assign io_debug_inst_5_bits_data = retire[5] ? next_state[5][127:0] : 0;
  assign io_debug_inst_5_bits_idx = !retire[5] ? 0 :
      trap_now[5] || q_idx[5] == LOAD_X0 ? NONE : q_idx[5];
  assign io_debug_inst_5_bits_trap = retire[5] && trap_now[5];
  assign io_debug_inst_5_bits_mtype_valid = retire[5] && !trap_now[5] && mtype_done[tag[5]];
  assign io_debug_inst_5_bits_mtype_bits = io_debug_inst_5_bits_mtype_valid ? mtype_value[tag[5]] : 0;
  assign io_debug_inst_5_bits_vecWrites_0_valid = visible_vec[40][133] && !trap_now[5];
  assign io_debug_inst_5_bits_vecWrites_0_bits_idx = visible_vec[40][132:128];
  assign io_debug_inst_5_bits_vecWrites_0_bits_data = visible_vec[40][127:0];
  assign io_debug_inst_5_bits_vecWrites_1_valid = visible_vec[41][133] && !trap_now[5];
  assign io_debug_inst_5_bits_vecWrites_1_bits_idx = visible_vec[41][132:128];
  assign io_debug_inst_5_bits_vecWrites_1_bits_data = visible_vec[41][127:0];
  assign io_debug_inst_5_bits_vecWrites_2_valid = visible_vec[42][133] && !trap_now[5];
  assign io_debug_inst_5_bits_vecWrites_2_bits_idx = visible_vec[42][132:128];
  assign io_debug_inst_5_bits_vecWrites_2_bits_data = visible_vec[42][127:0];
  assign io_debug_inst_5_bits_vecWrites_3_valid = visible_vec[43][133] && !trap_now[5];
  assign io_debug_inst_5_bits_vecWrites_3_bits_idx = visible_vec[43][132:128];
  assign io_debug_inst_5_bits_vecWrites_3_bits_data = visible_vec[43][127:0];
  assign io_debug_inst_5_bits_vecWrites_4_valid = visible_vec[44][133] && !trap_now[5];
  assign io_debug_inst_5_bits_vecWrites_4_bits_idx = visible_vec[44][132:128];
  assign io_debug_inst_5_bits_vecWrites_4_bits_data = visible_vec[44][127:0];
  assign io_debug_inst_5_bits_vecWrites_5_valid = visible_vec[45][133] && !trap_now[5];
  assign io_debug_inst_5_bits_vecWrites_5_bits_idx = visible_vec[45][132:128];
  assign io_debug_inst_5_bits_vecWrites_5_bits_data = visible_vec[45][127:0];
  assign io_debug_inst_5_bits_vecWrites_6_valid = visible_vec[46][133] && !trap_now[5];
  assign io_debug_inst_5_bits_vecWrites_6_bits_idx = visible_vec[46][132:128];
  assign io_debug_inst_5_bits_vecWrites_6_bits_data = visible_vec[46][127:0];
  assign io_debug_inst_5_bits_vecWrites_7_valid = visible_vec[47][133] && !trap_now[5];
  assign io_debug_inst_5_bits_vecWrites_7_bits_idx = visible_vec[47][132:128];
  assign io_debug_inst_5_bits_vecWrites_7_bits_data = visible_vec[47][127:0];
  assign io_debug_inst_5_bits_tileWrites_0_valid = visible_tile[20][2052] && !trap_now[5];
  assign io_debug_inst_5_bits_tileWrites_0_bits_idx = visible_tile[20][2051:2048];
  assign {
      io_debug_inst_5_bits_tileWrites_0_bits_data_15,
      io_debug_inst_5_bits_tileWrites_0_bits_data_14,
      io_debug_inst_5_bits_tileWrites_0_bits_data_13,
      io_debug_inst_5_bits_tileWrites_0_bits_data_12,
      io_debug_inst_5_bits_tileWrites_0_bits_data_11,
      io_debug_inst_5_bits_tileWrites_0_bits_data_10,
      io_debug_inst_5_bits_tileWrites_0_bits_data_9,
      io_debug_inst_5_bits_tileWrites_0_bits_data_8,
      io_debug_inst_5_bits_tileWrites_0_bits_data_7,
      io_debug_inst_5_bits_tileWrites_0_bits_data_6,
      io_debug_inst_5_bits_tileWrites_0_bits_data_5,
      io_debug_inst_5_bits_tileWrites_0_bits_data_4,
      io_debug_inst_5_bits_tileWrites_0_bits_data_3,
      io_debug_inst_5_bits_tileWrites_0_bits_data_2,
      io_debug_inst_5_bits_tileWrites_0_bits_data_1,
      io_debug_inst_5_bits_tileWrites_0_bits_data_0
  } = visible_tile[20][2047:0];
  assign io_debug_inst_5_bits_tileWrites_1_valid = visible_tile[21][2052] && !trap_now[5];
  assign io_debug_inst_5_bits_tileWrites_1_bits_idx = visible_tile[21][2051:2048];
  assign {
      io_debug_inst_5_bits_tileWrites_1_bits_data_15,
      io_debug_inst_5_bits_tileWrites_1_bits_data_14,
      io_debug_inst_5_bits_tileWrites_1_bits_data_13,
      io_debug_inst_5_bits_tileWrites_1_bits_data_12,
      io_debug_inst_5_bits_tileWrites_1_bits_data_11,
      io_debug_inst_5_bits_tileWrites_1_bits_data_10,
      io_debug_inst_5_bits_tileWrites_1_bits_data_9,
      io_debug_inst_5_bits_tileWrites_1_bits_data_8,
      io_debug_inst_5_bits_tileWrites_1_bits_data_7,
      io_debug_inst_5_bits_tileWrites_1_bits_data_6,
      io_debug_inst_5_bits_tileWrites_1_bits_data_5,
      io_debug_inst_5_bits_tileWrites_1_bits_data_4,
      io_debug_inst_5_bits_tileWrites_1_bits_data_3,
      io_debug_inst_5_bits_tileWrites_1_bits_data_2,
      io_debug_inst_5_bits_tileWrites_1_bits_data_1,
      io_debug_inst_5_bits_tileWrites_1_bits_data_0
  } = visible_tile[21][2047:0];
  assign io_debug_inst_5_bits_tileWrites_2_valid = visible_tile[22][2052] && !trap_now[5];
  assign io_debug_inst_5_bits_tileWrites_2_bits_idx = visible_tile[22][2051:2048];
  assign {
      io_debug_inst_5_bits_tileWrites_2_bits_data_15,
      io_debug_inst_5_bits_tileWrites_2_bits_data_14,
      io_debug_inst_5_bits_tileWrites_2_bits_data_13,
      io_debug_inst_5_bits_tileWrites_2_bits_data_12,
      io_debug_inst_5_bits_tileWrites_2_bits_data_11,
      io_debug_inst_5_bits_tileWrites_2_bits_data_10,
      io_debug_inst_5_bits_tileWrites_2_bits_data_9,
      io_debug_inst_5_bits_tileWrites_2_bits_data_8,
      io_debug_inst_5_bits_tileWrites_2_bits_data_7,
      io_debug_inst_5_bits_tileWrites_2_bits_data_6,
      io_debug_inst_5_bits_tileWrites_2_bits_data_5,
      io_debug_inst_5_bits_tileWrites_2_bits_data_4,
      io_debug_inst_5_bits_tileWrites_2_bits_data_3,
      io_debug_inst_5_bits_tileWrites_2_bits_data_2,
      io_debug_inst_5_bits_tileWrites_2_bits_data_1,
      io_debug_inst_5_bits_tileWrites_2_bits_data_0
  } = visible_tile[22][2047:0];
  assign io_debug_inst_5_bits_tileWrites_3_valid = visible_tile[23][2052] && !trap_now[5];
  assign io_debug_inst_5_bits_tileWrites_3_bits_idx = visible_tile[23][2051:2048];
  assign {
      io_debug_inst_5_bits_tileWrites_3_bits_data_15,
      io_debug_inst_5_bits_tileWrites_3_bits_data_14,
      io_debug_inst_5_bits_tileWrites_3_bits_data_13,
      io_debug_inst_5_bits_tileWrites_3_bits_data_12,
      io_debug_inst_5_bits_tileWrites_3_bits_data_11,
      io_debug_inst_5_bits_tileWrites_3_bits_data_10,
      io_debug_inst_5_bits_tileWrites_3_bits_data_9,
      io_debug_inst_5_bits_tileWrites_3_bits_data_8,
      io_debug_inst_5_bits_tileWrites_3_bits_data_7,
      io_debug_inst_5_bits_tileWrites_3_bits_data_6,
      io_debug_inst_5_bits_tileWrites_3_bits_data_5,
      io_debug_inst_5_bits_tileWrites_3_bits_data_4,
      io_debug_inst_5_bits_tileWrites_3_bits_data_3,
      io_debug_inst_5_bits_tileWrites_3_bits_data_2,
      io_debug_inst_5_bits_tileWrites_3_bits_data_1,
      io_debug_inst_5_bits_tileWrites_3_bits_data_0
  } = visible_tile[23][2047:0];

  // 退休口 6
  assign io_debug_inst_6_valid = retire[6];
  assign io_debug_inst_6_bits_pc = retire[6] ? q_addr[6] : 0;
  assign io_debug_inst_6_bits_inst = retire[6] ? q_inst[6] : 0;
  assign io_debug_inst_6_bits_data = retire[6] ? next_state[6][127:0] : 0;
  assign io_debug_inst_6_bits_idx = !retire[6] ? 0 :
      trap_now[6] || q_idx[6] == LOAD_X0 ? NONE : q_idx[6];
  assign io_debug_inst_6_bits_trap = retire[6] && trap_now[6];
  assign io_debug_inst_6_bits_mtype_valid = retire[6] && !trap_now[6] && mtype_done[tag[6]];
  assign io_debug_inst_6_bits_mtype_bits = io_debug_inst_6_bits_mtype_valid ? mtype_value[tag[6]] : 0;
  assign io_debug_inst_6_bits_vecWrites_0_valid = visible_vec[48][133] && !trap_now[6];
  assign io_debug_inst_6_bits_vecWrites_0_bits_idx = visible_vec[48][132:128];
  assign io_debug_inst_6_bits_vecWrites_0_bits_data = visible_vec[48][127:0];
  assign io_debug_inst_6_bits_vecWrites_1_valid = visible_vec[49][133] && !trap_now[6];
  assign io_debug_inst_6_bits_vecWrites_1_bits_idx = visible_vec[49][132:128];
  assign io_debug_inst_6_bits_vecWrites_1_bits_data = visible_vec[49][127:0];
  assign io_debug_inst_6_bits_vecWrites_2_valid = visible_vec[50][133] && !trap_now[6];
  assign io_debug_inst_6_bits_vecWrites_2_bits_idx = visible_vec[50][132:128];
  assign io_debug_inst_6_bits_vecWrites_2_bits_data = visible_vec[50][127:0];
  assign io_debug_inst_6_bits_vecWrites_3_valid = visible_vec[51][133] && !trap_now[6];
  assign io_debug_inst_6_bits_vecWrites_3_bits_idx = visible_vec[51][132:128];
  assign io_debug_inst_6_bits_vecWrites_3_bits_data = visible_vec[51][127:0];
  assign io_debug_inst_6_bits_vecWrites_4_valid = visible_vec[52][133] && !trap_now[6];
  assign io_debug_inst_6_bits_vecWrites_4_bits_idx = visible_vec[52][132:128];
  assign io_debug_inst_6_bits_vecWrites_4_bits_data = visible_vec[52][127:0];
  assign io_debug_inst_6_bits_vecWrites_5_valid = visible_vec[53][133] && !trap_now[6];
  assign io_debug_inst_6_bits_vecWrites_5_bits_idx = visible_vec[53][132:128];
  assign io_debug_inst_6_bits_vecWrites_5_bits_data = visible_vec[53][127:0];
  assign io_debug_inst_6_bits_vecWrites_6_valid = visible_vec[54][133] && !trap_now[6];
  assign io_debug_inst_6_bits_vecWrites_6_bits_idx = visible_vec[54][132:128];
  assign io_debug_inst_6_bits_vecWrites_6_bits_data = visible_vec[54][127:0];
  assign io_debug_inst_6_bits_vecWrites_7_valid = visible_vec[55][133] && !trap_now[6];
  assign io_debug_inst_6_bits_vecWrites_7_bits_idx = visible_vec[55][132:128];
  assign io_debug_inst_6_bits_vecWrites_7_bits_data = visible_vec[55][127:0];
  assign io_debug_inst_6_bits_tileWrites_0_valid = visible_tile[24][2052] && !trap_now[6];
  assign io_debug_inst_6_bits_tileWrites_0_bits_idx = visible_tile[24][2051:2048];
  assign {
      io_debug_inst_6_bits_tileWrites_0_bits_data_15,
      io_debug_inst_6_bits_tileWrites_0_bits_data_14,
      io_debug_inst_6_bits_tileWrites_0_bits_data_13,
      io_debug_inst_6_bits_tileWrites_0_bits_data_12,
      io_debug_inst_6_bits_tileWrites_0_bits_data_11,
      io_debug_inst_6_bits_tileWrites_0_bits_data_10,
      io_debug_inst_6_bits_tileWrites_0_bits_data_9,
      io_debug_inst_6_bits_tileWrites_0_bits_data_8,
      io_debug_inst_6_bits_tileWrites_0_bits_data_7,
      io_debug_inst_6_bits_tileWrites_0_bits_data_6,
      io_debug_inst_6_bits_tileWrites_0_bits_data_5,
      io_debug_inst_6_bits_tileWrites_0_bits_data_4,
      io_debug_inst_6_bits_tileWrites_0_bits_data_3,
      io_debug_inst_6_bits_tileWrites_0_bits_data_2,
      io_debug_inst_6_bits_tileWrites_0_bits_data_1,
      io_debug_inst_6_bits_tileWrites_0_bits_data_0
  } = visible_tile[24][2047:0];
  assign io_debug_inst_6_bits_tileWrites_1_valid = visible_tile[25][2052] && !trap_now[6];
  assign io_debug_inst_6_bits_tileWrites_1_bits_idx = visible_tile[25][2051:2048];
  assign {
      io_debug_inst_6_bits_tileWrites_1_bits_data_15,
      io_debug_inst_6_bits_tileWrites_1_bits_data_14,
      io_debug_inst_6_bits_tileWrites_1_bits_data_13,
      io_debug_inst_6_bits_tileWrites_1_bits_data_12,
      io_debug_inst_6_bits_tileWrites_1_bits_data_11,
      io_debug_inst_6_bits_tileWrites_1_bits_data_10,
      io_debug_inst_6_bits_tileWrites_1_bits_data_9,
      io_debug_inst_6_bits_tileWrites_1_bits_data_8,
      io_debug_inst_6_bits_tileWrites_1_bits_data_7,
      io_debug_inst_6_bits_tileWrites_1_bits_data_6,
      io_debug_inst_6_bits_tileWrites_1_bits_data_5,
      io_debug_inst_6_bits_tileWrites_1_bits_data_4,
      io_debug_inst_6_bits_tileWrites_1_bits_data_3,
      io_debug_inst_6_bits_tileWrites_1_bits_data_2,
      io_debug_inst_6_bits_tileWrites_1_bits_data_1,
      io_debug_inst_6_bits_tileWrites_1_bits_data_0
  } = visible_tile[25][2047:0];
  assign io_debug_inst_6_bits_tileWrites_2_valid = visible_tile[26][2052] && !trap_now[6];
  assign io_debug_inst_6_bits_tileWrites_2_bits_idx = visible_tile[26][2051:2048];
  assign {
      io_debug_inst_6_bits_tileWrites_2_bits_data_15,
      io_debug_inst_6_bits_tileWrites_2_bits_data_14,
      io_debug_inst_6_bits_tileWrites_2_bits_data_13,
      io_debug_inst_6_bits_tileWrites_2_bits_data_12,
      io_debug_inst_6_bits_tileWrites_2_bits_data_11,
      io_debug_inst_6_bits_tileWrites_2_bits_data_10,
      io_debug_inst_6_bits_tileWrites_2_bits_data_9,
      io_debug_inst_6_bits_tileWrites_2_bits_data_8,
      io_debug_inst_6_bits_tileWrites_2_bits_data_7,
      io_debug_inst_6_bits_tileWrites_2_bits_data_6,
      io_debug_inst_6_bits_tileWrites_2_bits_data_5,
      io_debug_inst_6_bits_tileWrites_2_bits_data_4,
      io_debug_inst_6_bits_tileWrites_2_bits_data_3,
      io_debug_inst_6_bits_tileWrites_2_bits_data_2,
      io_debug_inst_6_bits_tileWrites_2_bits_data_1,
      io_debug_inst_6_bits_tileWrites_2_bits_data_0
  } = visible_tile[26][2047:0];
  assign io_debug_inst_6_bits_tileWrites_3_valid = visible_tile[27][2052] && !trap_now[6];
  assign io_debug_inst_6_bits_tileWrites_3_bits_idx = visible_tile[27][2051:2048];
  assign {
      io_debug_inst_6_bits_tileWrites_3_bits_data_15,
      io_debug_inst_6_bits_tileWrites_3_bits_data_14,
      io_debug_inst_6_bits_tileWrites_3_bits_data_13,
      io_debug_inst_6_bits_tileWrites_3_bits_data_12,
      io_debug_inst_6_bits_tileWrites_3_bits_data_11,
      io_debug_inst_6_bits_tileWrites_3_bits_data_10,
      io_debug_inst_6_bits_tileWrites_3_bits_data_9,
      io_debug_inst_6_bits_tileWrites_3_bits_data_8,
      io_debug_inst_6_bits_tileWrites_3_bits_data_7,
      io_debug_inst_6_bits_tileWrites_3_bits_data_6,
      io_debug_inst_6_bits_tileWrites_3_bits_data_5,
      io_debug_inst_6_bits_tileWrites_3_bits_data_4,
      io_debug_inst_6_bits_tileWrites_3_bits_data_3,
      io_debug_inst_6_bits_tileWrites_3_bits_data_2,
      io_debug_inst_6_bits_tileWrites_3_bits_data_1,
      io_debug_inst_6_bits_tileWrites_3_bits_data_0
  } = visible_tile[27][2047:0];

  // 退休口 7
  assign io_debug_inst_7_valid = retire[7];
  assign io_debug_inst_7_bits_pc = retire[7] ? q_addr[7] : 0;
  assign io_debug_inst_7_bits_inst = retire[7] ? q_inst[7] : 0;
  assign io_debug_inst_7_bits_data = retire[7] ? next_state[7][127:0] : 0;
  assign io_debug_inst_7_bits_idx = !retire[7] ? 0 :
      trap_now[7] || q_idx[7] == LOAD_X0 ? NONE : q_idx[7];
  assign io_debug_inst_7_bits_trap = retire[7] && trap_now[7];
  assign io_debug_inst_7_bits_mtype_valid = retire[7] && !trap_now[7] && mtype_done[tag[7]];
  assign io_debug_inst_7_bits_mtype_bits = io_debug_inst_7_bits_mtype_valid ? mtype_value[tag[7]] : 0;
  assign io_debug_inst_7_bits_vecWrites_0_valid = visible_vec[56][133] && !trap_now[7];
  assign io_debug_inst_7_bits_vecWrites_0_bits_idx = visible_vec[56][132:128];
  assign io_debug_inst_7_bits_vecWrites_0_bits_data = visible_vec[56][127:0];
  assign io_debug_inst_7_bits_vecWrites_1_valid = visible_vec[57][133] && !trap_now[7];
  assign io_debug_inst_7_bits_vecWrites_1_bits_idx = visible_vec[57][132:128];
  assign io_debug_inst_7_bits_vecWrites_1_bits_data = visible_vec[57][127:0];
  assign io_debug_inst_7_bits_vecWrites_2_valid = visible_vec[58][133] && !trap_now[7];
  assign io_debug_inst_7_bits_vecWrites_2_bits_idx = visible_vec[58][132:128];
  assign io_debug_inst_7_bits_vecWrites_2_bits_data = visible_vec[58][127:0];
  assign io_debug_inst_7_bits_vecWrites_3_valid = visible_vec[59][133] && !trap_now[7];
  assign io_debug_inst_7_bits_vecWrites_3_bits_idx = visible_vec[59][132:128];
  assign io_debug_inst_7_bits_vecWrites_3_bits_data = visible_vec[59][127:0];
  assign io_debug_inst_7_bits_vecWrites_4_valid = visible_vec[60][133] && !trap_now[7];
  assign io_debug_inst_7_bits_vecWrites_4_bits_idx = visible_vec[60][132:128];
  assign io_debug_inst_7_bits_vecWrites_4_bits_data = visible_vec[60][127:0];
  assign io_debug_inst_7_bits_vecWrites_5_valid = visible_vec[61][133] && !trap_now[7];
  assign io_debug_inst_7_bits_vecWrites_5_bits_idx = visible_vec[61][132:128];
  assign io_debug_inst_7_bits_vecWrites_5_bits_data = visible_vec[61][127:0];
  assign io_debug_inst_7_bits_vecWrites_6_valid = visible_vec[62][133] && !trap_now[7];
  assign io_debug_inst_7_bits_vecWrites_6_bits_idx = visible_vec[62][132:128];
  assign io_debug_inst_7_bits_vecWrites_6_bits_data = visible_vec[62][127:0];
  assign io_debug_inst_7_bits_vecWrites_7_valid = visible_vec[63][133] && !trap_now[7];
  assign io_debug_inst_7_bits_vecWrites_7_bits_idx = visible_vec[63][132:128];
  assign io_debug_inst_7_bits_vecWrites_7_bits_data = visible_vec[63][127:0];
  assign io_debug_inst_7_bits_tileWrites_0_valid = visible_tile[28][2052] && !trap_now[7];
  assign io_debug_inst_7_bits_tileWrites_0_bits_idx = visible_tile[28][2051:2048];
  assign {
      io_debug_inst_7_bits_tileWrites_0_bits_data_15,
      io_debug_inst_7_bits_tileWrites_0_bits_data_14,
      io_debug_inst_7_bits_tileWrites_0_bits_data_13,
      io_debug_inst_7_bits_tileWrites_0_bits_data_12,
      io_debug_inst_7_bits_tileWrites_0_bits_data_11,
      io_debug_inst_7_bits_tileWrites_0_bits_data_10,
      io_debug_inst_7_bits_tileWrites_0_bits_data_9,
      io_debug_inst_7_bits_tileWrites_0_bits_data_8,
      io_debug_inst_7_bits_tileWrites_0_bits_data_7,
      io_debug_inst_7_bits_tileWrites_0_bits_data_6,
      io_debug_inst_7_bits_tileWrites_0_bits_data_5,
      io_debug_inst_7_bits_tileWrites_0_bits_data_4,
      io_debug_inst_7_bits_tileWrites_0_bits_data_3,
      io_debug_inst_7_bits_tileWrites_0_bits_data_2,
      io_debug_inst_7_bits_tileWrites_0_bits_data_1,
      io_debug_inst_7_bits_tileWrites_0_bits_data_0
  } = visible_tile[28][2047:0];
  assign io_debug_inst_7_bits_tileWrites_1_valid = visible_tile[29][2052] && !trap_now[7];
  assign io_debug_inst_7_bits_tileWrites_1_bits_idx = visible_tile[29][2051:2048];
  assign {
      io_debug_inst_7_bits_tileWrites_1_bits_data_15,
      io_debug_inst_7_bits_tileWrites_1_bits_data_14,
      io_debug_inst_7_bits_tileWrites_1_bits_data_13,
      io_debug_inst_7_bits_tileWrites_1_bits_data_12,
      io_debug_inst_7_bits_tileWrites_1_bits_data_11,
      io_debug_inst_7_bits_tileWrites_1_bits_data_10,
      io_debug_inst_7_bits_tileWrites_1_bits_data_9,
      io_debug_inst_7_bits_tileWrites_1_bits_data_8,
      io_debug_inst_7_bits_tileWrites_1_bits_data_7,
      io_debug_inst_7_bits_tileWrites_1_bits_data_6,
      io_debug_inst_7_bits_tileWrites_1_bits_data_5,
      io_debug_inst_7_bits_tileWrites_1_bits_data_4,
      io_debug_inst_7_bits_tileWrites_1_bits_data_3,
      io_debug_inst_7_bits_tileWrites_1_bits_data_2,
      io_debug_inst_7_bits_tileWrites_1_bits_data_1,
      io_debug_inst_7_bits_tileWrites_1_bits_data_0
  } = visible_tile[29][2047:0];
  assign io_debug_inst_7_bits_tileWrites_2_valid = visible_tile[30][2052] && !trap_now[7];
  assign io_debug_inst_7_bits_tileWrites_2_bits_idx = visible_tile[30][2051:2048];
  assign {
      io_debug_inst_7_bits_tileWrites_2_bits_data_15,
      io_debug_inst_7_bits_tileWrites_2_bits_data_14,
      io_debug_inst_7_bits_tileWrites_2_bits_data_13,
      io_debug_inst_7_bits_tileWrites_2_bits_data_12,
      io_debug_inst_7_bits_tileWrites_2_bits_data_11,
      io_debug_inst_7_bits_tileWrites_2_bits_data_10,
      io_debug_inst_7_bits_tileWrites_2_bits_data_9,
      io_debug_inst_7_bits_tileWrites_2_bits_data_8,
      io_debug_inst_7_bits_tileWrites_2_bits_data_7,
      io_debug_inst_7_bits_tileWrites_2_bits_data_6,
      io_debug_inst_7_bits_tileWrites_2_bits_data_5,
      io_debug_inst_7_bits_tileWrites_2_bits_data_4,
      io_debug_inst_7_bits_tileWrites_2_bits_data_3,
      io_debug_inst_7_bits_tileWrites_2_bits_data_2,
      io_debug_inst_7_bits_tileWrites_2_bits_data_1,
      io_debug_inst_7_bits_tileWrites_2_bits_data_0
  } = visible_tile[30][2047:0];
  assign io_debug_inst_7_bits_tileWrites_3_valid = visible_tile[31][2052] && !trap_now[7];
  assign io_debug_inst_7_bits_tileWrites_3_bits_idx = visible_tile[31][2051:2048];
  assign {
      io_debug_inst_7_bits_tileWrites_3_bits_data_15,
      io_debug_inst_7_bits_tileWrites_3_bits_data_14,
      io_debug_inst_7_bits_tileWrites_3_bits_data_13,
      io_debug_inst_7_bits_tileWrites_3_bits_data_12,
      io_debug_inst_7_bits_tileWrites_3_bits_data_11,
      io_debug_inst_7_bits_tileWrites_3_bits_data_10,
      io_debug_inst_7_bits_tileWrites_3_bits_data_9,
      io_debug_inst_7_bits_tileWrites_3_bits_data_8,
      io_debug_inst_7_bits_tileWrites_3_bits_data_7,
      io_debug_inst_7_bits_tileWrites_3_bits_data_6,
      io_debug_inst_7_bits_tileWrites_3_bits_data_5,
      io_debug_inst_7_bits_tileWrites_3_bits_data_4,
      io_debug_inst_7_bits_tileWrites_3_bits_data_3,
      io_debug_inst_7_bits_tileWrites_3_bits_data_2,
      io_debug_inst_7_bits_tileWrites_3_bits_data_1,
      io_debug_inst_7_bits_tileWrites_3_bits_data_0
  } = visible_tile[31][2047:0];
endmodule
