// Coral M4 · CircularBufferMulti_2
// 原始实现  hdl/chisel/src/common/CircularBufferMulti.scala
// 16 槽环形缓冲区 · 16 路写入 → tail → 存储阵列 → head → 16 路读出。
// enqValid 和 deqReady 都表示本拍条数，调用方负责容量检查。
module CircularBufferMulti_2 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位
  input  wire [4:0]      io_enqValid_i,  // 输入 enqValid

  // enqData_0
  input  wire [31:0]     io_enqData_0_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_0_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_0_idx_i,  // 输入 索引
  input  wire            io_enqData_0_trap_i,  // 输入 陷阱
  input  wire            io_enqData_0_isControlFlow_i,  // 输入 enqData_0_isControlFlow
  input  wire            io_enqData_0_isBranch_i,  // 输入 enqData_0_isBranch
  input  wire            io_enqData_0_isVector_i,  // 输入 enqData_0_isVector
  input  wire            io_enqData_0_resetsVstart_i,  // 输入 enqData_0_resetsVstart
  input  wire            io_enqData_0_linkOk_i,  // 输入 enqData_0_linkOk
  input  wire            io_enqData_0_isEcall_i,  // 输入 enqData_0_isEcall
  input  wire            io_enqData_0_isMpause_i,  // 输入 enqData_0_isMpause
  input  wire            io_enqData_0_isTile_i,  // 输入 enqData_0_isTile
  input  wire            io_enqData_0_isMtypeWrite_i,  // 输入 enqData_0_isMtypeWrite

  // enqData_1
  input  wire [31:0]     io_enqData_1_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_1_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_1_idx_i,  // 输入 索引
  input  wire            io_enqData_1_trap_i,  // 输入 陷阱
  input  wire            io_enqData_1_isControlFlow_i,  // 输入 enqData_1_isControlFlow
  input  wire            io_enqData_1_isBranch_i,  // 输入 enqData_1_isBranch
  input  wire            io_enqData_1_isVector_i,  // 输入 enqData_1_isVector
  input  wire            io_enqData_1_resetsVstart_i,  // 输入 enqData_1_resetsVstart
  input  wire            io_enqData_1_linkOk_i,  // 输入 enqData_1_linkOk
  input  wire            io_enqData_1_isEcall_i,  // 输入 enqData_1_isEcall
  input  wire            io_enqData_1_isMpause_i,  // 输入 enqData_1_isMpause
  input  wire            io_enqData_1_isTile_i,  // 输入 enqData_1_isTile
  input  wire            io_enqData_1_isMtypeWrite_i,  // 输入 enqData_1_isMtypeWrite

  // enqData_2
  input  wire [31:0]     io_enqData_2_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_2_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_2_idx_i,  // 输入 索引
  input  wire            io_enqData_2_trap_i,  // 输入 陷阱
  input  wire            io_enqData_2_isControlFlow_i,  // 输入 enqData_2_isControlFlow
  input  wire            io_enqData_2_isBranch_i,  // 输入 enqData_2_isBranch
  input  wire            io_enqData_2_isVector_i,  // 输入 enqData_2_isVector
  input  wire            io_enqData_2_resetsVstart_i,  // 输入 enqData_2_resetsVstart
  input  wire            io_enqData_2_linkOk_i,  // 输入 enqData_2_linkOk
  input  wire            io_enqData_2_isEcall_i,  // 输入 enqData_2_isEcall
  input  wire            io_enqData_2_isMpause_i,  // 输入 enqData_2_isMpause
  input  wire            io_enqData_2_isTile_i,  // 输入 enqData_2_isTile
  input  wire            io_enqData_2_isMtypeWrite_i,  // 输入 enqData_2_isMtypeWrite

  // enqData_3
  input  wire [31:0]     io_enqData_3_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_3_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_3_idx_i,  // 输入 索引
  input  wire            io_enqData_3_trap_i,  // 输入 陷阱
  input  wire            io_enqData_3_isControlFlow_i,  // 输入 enqData_3_isControlFlow
  input  wire            io_enqData_3_isBranch_i,  // 输入 enqData_3_isBranch
  input  wire            io_enqData_3_isVector_i,  // 输入 enqData_3_isVector
  input  wire            io_enqData_3_resetsVstart_i,  // 输入 enqData_3_resetsVstart
  input  wire            io_enqData_3_linkOk_i,  // 输入 enqData_3_linkOk
  input  wire            io_enqData_3_isEcall_i,  // 输入 enqData_3_isEcall
  input  wire            io_enqData_3_isMpause_i,  // 输入 enqData_3_isMpause
  input  wire            io_enqData_3_isTile_i,  // 输入 enqData_3_isTile
  input  wire            io_enqData_3_isMtypeWrite_i,  // 输入 enqData_3_isMtypeWrite

  // enqData_4
  input  wire [31:0]     io_enqData_4_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_4_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_4_idx_i,  // 输入 索引
  input  wire            io_enqData_4_trap_i,  // 输入 陷阱
  input  wire            io_enqData_4_isControlFlow_i,  // 输入 enqData_4_isControlFlow
  input  wire            io_enqData_4_isBranch_i,  // 输入 enqData_4_isBranch
  input  wire            io_enqData_4_isVector_i,  // 输入 enqData_4_isVector
  input  wire            io_enqData_4_resetsVstart_i,  // 输入 enqData_4_resetsVstart
  input  wire            io_enqData_4_linkOk_i,  // 输入 enqData_4_linkOk
  input  wire            io_enqData_4_isEcall_i,  // 输入 enqData_4_isEcall
  input  wire            io_enqData_4_isMpause_i,  // 输入 enqData_4_isMpause
  input  wire            io_enqData_4_isTile_i,  // 输入 enqData_4_isTile
  input  wire            io_enqData_4_isMtypeWrite_i,  // 输入 enqData_4_isMtypeWrite

  // enqData_5
  input  wire [31:0]     io_enqData_5_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_5_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_5_idx_i,  // 输入 索引
  input  wire            io_enqData_5_trap_i,  // 输入 陷阱
  input  wire            io_enqData_5_isControlFlow_i,  // 输入 enqData_5_isControlFlow
  input  wire            io_enqData_5_isBranch_i,  // 输入 enqData_5_isBranch
  input  wire            io_enqData_5_isVector_i,  // 输入 enqData_5_isVector
  input  wire            io_enqData_5_resetsVstart_i,  // 输入 enqData_5_resetsVstart
  input  wire            io_enqData_5_linkOk_i,  // 输入 enqData_5_linkOk
  input  wire            io_enqData_5_isEcall_i,  // 输入 enqData_5_isEcall
  input  wire            io_enqData_5_isMpause_i,  // 输入 enqData_5_isMpause
  input  wire            io_enqData_5_isTile_i,  // 输入 enqData_5_isTile
  input  wire            io_enqData_5_isMtypeWrite_i,  // 输入 enqData_5_isMtypeWrite

  // enqData_6
  input  wire [31:0]     io_enqData_6_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_6_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_6_idx_i,  // 输入 索引
  input  wire            io_enqData_6_trap_i,  // 输入 陷阱
  input  wire            io_enqData_6_isControlFlow_i,  // 输入 enqData_6_isControlFlow
  input  wire            io_enqData_6_isBranch_i,  // 输入 enqData_6_isBranch
  input  wire            io_enqData_6_isVector_i,  // 输入 enqData_6_isVector
  input  wire            io_enqData_6_resetsVstart_i,  // 输入 enqData_6_resetsVstart
  input  wire            io_enqData_6_linkOk_i,  // 输入 enqData_6_linkOk
  input  wire            io_enqData_6_isEcall_i,  // 输入 enqData_6_isEcall
  input  wire            io_enqData_6_isMpause_i,  // 输入 enqData_6_isMpause
  input  wire            io_enqData_6_isTile_i,  // 输入 enqData_6_isTile
  input  wire            io_enqData_6_isMtypeWrite_i,  // 输入 enqData_6_isMtypeWrite

  // enqData_7
  input  wire [31:0]     io_enqData_7_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_7_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_7_idx_i,  // 输入 索引
  input  wire            io_enqData_7_trap_i,  // 输入 陷阱
  input  wire            io_enqData_7_isControlFlow_i,  // 输入 enqData_7_isControlFlow
  input  wire            io_enqData_7_isBranch_i,  // 输入 enqData_7_isBranch
  input  wire            io_enqData_7_isVector_i,  // 输入 enqData_7_isVector
  input  wire            io_enqData_7_resetsVstart_i,  // 输入 enqData_7_resetsVstart
  input  wire            io_enqData_7_linkOk_i,  // 输入 enqData_7_linkOk
  input  wire            io_enqData_7_isEcall_i,  // 输入 enqData_7_isEcall
  input  wire            io_enqData_7_isMpause_i,  // 输入 enqData_7_isMpause
  input  wire            io_enqData_7_isTile_i,  // 输入 enqData_7_isTile
  input  wire            io_enqData_7_isMtypeWrite_i,  // 输入 enqData_7_isMtypeWrite

  // enqData_8
  input  wire [31:0]     io_enqData_8_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_8_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_8_idx_i,  // 输入 索引
  input  wire            io_enqData_8_trap_i,  // 输入 陷阱
  input  wire            io_enqData_8_isControlFlow_i,  // 输入 enqData_8_isControlFlow
  input  wire            io_enqData_8_isBranch_i,  // 输入 enqData_8_isBranch
  input  wire            io_enqData_8_isVector_i,  // 输入 enqData_8_isVector
  input  wire            io_enqData_8_resetsVstart_i,  // 输入 enqData_8_resetsVstart
  input  wire            io_enqData_8_linkOk_i,  // 输入 enqData_8_linkOk
  input  wire            io_enqData_8_isEcall_i,  // 输入 enqData_8_isEcall
  input  wire            io_enqData_8_isMpause_i,  // 输入 enqData_8_isMpause
  input  wire            io_enqData_8_isTile_i,  // 输入 enqData_8_isTile
  input  wire            io_enqData_8_isMtypeWrite_i,  // 输入 enqData_8_isMtypeWrite

  // enqData_9
  input  wire [31:0]     io_enqData_9_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_9_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_9_idx_i,  // 输入 索引
  input  wire            io_enqData_9_trap_i,  // 输入 陷阱
  input  wire            io_enqData_9_isControlFlow_i,  // 输入 enqData_9_isControlFlow
  input  wire            io_enqData_9_isBranch_i,  // 输入 enqData_9_isBranch
  input  wire            io_enqData_9_isVector_i,  // 输入 enqData_9_isVector
  input  wire            io_enqData_9_resetsVstart_i,  // 输入 enqData_9_resetsVstart
  input  wire            io_enqData_9_linkOk_i,  // 输入 enqData_9_linkOk
  input  wire            io_enqData_9_isEcall_i,  // 输入 enqData_9_isEcall
  input  wire            io_enqData_9_isMpause_i,  // 输入 enqData_9_isMpause
  input  wire            io_enqData_9_isTile_i,  // 输入 enqData_9_isTile
  input  wire            io_enqData_9_isMtypeWrite_i,  // 输入 enqData_9_isMtypeWrite

  // enqData_10
  input  wire [31:0]     io_enqData_10_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_10_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_10_idx_i,  // 输入 索引
  input  wire            io_enqData_10_trap_i,  // 输入 陷阱
  input  wire            io_enqData_10_isControlFlow_i,  // 输入 enqData_10_isControlFlow
  input  wire            io_enqData_10_isBranch_i,  // 输入 enqData_10_isBranch
  input  wire            io_enqData_10_isVector_i,  // 输入 enqData_10_isVector
  input  wire            io_enqData_10_resetsVstart_i,  // 输入 enqData_10_resetsVstart
  input  wire            io_enqData_10_linkOk_i,  // 输入 enqData_10_linkOk
  input  wire            io_enqData_10_isEcall_i,  // 输入 enqData_10_isEcall
  input  wire            io_enqData_10_isMpause_i,  // 输入 enqData_10_isMpause
  input  wire            io_enqData_10_isTile_i,  // 输入 enqData_10_isTile
  input  wire            io_enqData_10_isMtypeWrite_i,  // 输入 enqData_10_isMtypeWrite

  // enqData_11
  input  wire [31:0]     io_enqData_11_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_11_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_11_idx_i,  // 输入 索引
  input  wire            io_enqData_11_trap_i,  // 输入 陷阱
  input  wire            io_enqData_11_isControlFlow_i,  // 输入 enqData_11_isControlFlow
  input  wire            io_enqData_11_isBranch_i,  // 输入 enqData_11_isBranch
  input  wire            io_enqData_11_isVector_i,  // 输入 enqData_11_isVector
  input  wire            io_enqData_11_resetsVstart_i,  // 输入 enqData_11_resetsVstart
  input  wire            io_enqData_11_linkOk_i,  // 输入 enqData_11_linkOk
  input  wire            io_enqData_11_isEcall_i,  // 输入 enqData_11_isEcall
  input  wire            io_enqData_11_isMpause_i,  // 输入 enqData_11_isMpause
  input  wire            io_enqData_11_isTile_i,  // 输入 enqData_11_isTile
  input  wire            io_enqData_11_isMtypeWrite_i,  // 输入 enqData_11_isMtypeWrite

  // enqData_12
  input  wire [31:0]     io_enqData_12_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_12_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_12_idx_i,  // 输入 索引
  input  wire            io_enqData_12_trap_i,  // 输入 陷阱
  input  wire            io_enqData_12_isControlFlow_i,  // 输入 enqData_12_isControlFlow
  input  wire            io_enqData_12_isBranch_i,  // 输入 enqData_12_isBranch
  input  wire            io_enqData_12_isVector_i,  // 输入 enqData_12_isVector
  input  wire            io_enqData_12_resetsVstart_i,  // 输入 enqData_12_resetsVstart
  input  wire            io_enqData_12_linkOk_i,  // 输入 enqData_12_linkOk
  input  wire            io_enqData_12_isEcall_i,  // 输入 enqData_12_isEcall
  input  wire            io_enqData_12_isMpause_i,  // 输入 enqData_12_isMpause
  input  wire            io_enqData_12_isTile_i,  // 输入 enqData_12_isTile
  input  wire            io_enqData_12_isMtypeWrite_i,  // 输入 enqData_12_isMtypeWrite

  // enqData_13
  input  wire [31:0]     io_enqData_13_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_13_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_13_idx_i,  // 输入 索引
  input  wire            io_enqData_13_trap_i,  // 输入 陷阱
  input  wire            io_enqData_13_isControlFlow_i,  // 输入 enqData_13_isControlFlow
  input  wire            io_enqData_13_isBranch_i,  // 输入 enqData_13_isBranch
  input  wire            io_enqData_13_isVector_i,  // 输入 enqData_13_isVector
  input  wire            io_enqData_13_resetsVstart_i,  // 输入 enqData_13_resetsVstart
  input  wire            io_enqData_13_linkOk_i,  // 输入 enqData_13_linkOk
  input  wire            io_enqData_13_isEcall_i,  // 输入 enqData_13_isEcall
  input  wire            io_enqData_13_isMpause_i,  // 输入 enqData_13_isMpause
  input  wire            io_enqData_13_isTile_i,  // 输入 enqData_13_isTile
  input  wire            io_enqData_13_isMtypeWrite_i,  // 输入 enqData_13_isMtypeWrite

  // enqData_14
  input  wire [31:0]     io_enqData_14_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_14_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_14_idx_i,  // 输入 索引
  input  wire            io_enqData_14_trap_i,  // 输入 陷阱
  input  wire            io_enqData_14_isControlFlow_i,  // 输入 enqData_14_isControlFlow
  input  wire            io_enqData_14_isBranch_i,  // 输入 enqData_14_isBranch
  input  wire            io_enqData_14_isVector_i,  // 输入 enqData_14_isVector
  input  wire            io_enqData_14_resetsVstart_i,  // 输入 enqData_14_resetsVstart
  input  wire            io_enqData_14_linkOk_i,  // 输入 enqData_14_linkOk
  input  wire            io_enqData_14_isEcall_i,  // 输入 enqData_14_isEcall
  input  wire            io_enqData_14_isMpause_i,  // 输入 enqData_14_isMpause
  input  wire            io_enqData_14_isTile_i,  // 输入 enqData_14_isTile
  input  wire            io_enqData_14_isMtypeWrite_i,  // 输入 enqData_14_isMtypeWrite

  // enqData_15
  input  wire [31:0]     io_enqData_15_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_15_inst_i,  // 输入 指令
  input  wire [6:0]      io_enqData_15_idx_i,  // 输入 索引
  input  wire            io_enqData_15_trap_i,  // 输入 陷阱
  input  wire            io_enqData_15_isControlFlow_i,  // 输入 enqData_15_isControlFlow
  input  wire            io_enqData_15_isBranch_i,  // 输入 enqData_15_isBranch
  input  wire            io_enqData_15_isVector_i,  // 输入 enqData_15_isVector
  input  wire            io_enqData_15_resetsVstart_i,  // 输入 enqData_15_resetsVstart
  input  wire            io_enqData_15_linkOk_i,  // 输入 enqData_15_linkOk
  input  wire            io_enqData_15_isEcall_i,  // 输入 enqData_15_isEcall
  input  wire            io_enqData_15_isMpause_i,  // 输入 enqData_15_isMpause
  input  wire            io_enqData_15_isTile_i,  // 输入 enqData_15_isTile
  input  wire            io_enqData_15_isMtypeWrite_i,  // 输入 enqData_15_isMtypeWrite
  output wire [4:0]      io_nEnqueued_o,  // 输出 nEnqueued
  output wire [4:0]      io_nSpace_o,  // 输出 nSpace

  // dataOut_0
  output wire [31:0]     io_dataOut_0_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_0_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_0_idx_o,  // 输出 索引
  output wire            io_dataOut_0_trap_o,  // 输出 陷阱
  output wire            io_dataOut_0_isControlFlow_o,  // 输出 dataOut_0_isControlFlow
  output wire            io_dataOut_0_isBranch_o,  // 输出 dataOut_0_isBranch
  output wire            io_dataOut_0_isVector_o,  // 输出 dataOut_0_isVector
  output wire            io_dataOut_0_resetsVstart_o,  // 输出 dataOut_0_resetsVstart
  output wire            io_dataOut_0_linkOk_o,  // 输出 dataOut_0_linkOk
  output wire            io_dataOut_0_isEcall_o,  // 输出 dataOut_0_isEcall
  output wire            io_dataOut_0_isMpause_o,  // 输出 dataOut_0_isMpause
  output wire            io_dataOut_0_isTile_o,  // 输出 dataOut_0_isTile
  output wire            io_dataOut_0_isMtypeWrite_o,  // 输出 dataOut_0_isMtypeWrite

  // dataOut_1
  output wire [31:0]     io_dataOut_1_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_1_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_1_idx_o,  // 输出 索引
  output wire            io_dataOut_1_trap_o,  // 输出 陷阱
  output wire            io_dataOut_1_isControlFlow_o,  // 输出 dataOut_1_isControlFlow
  output wire            io_dataOut_1_isBranch_o,  // 输出 dataOut_1_isBranch
  output wire            io_dataOut_1_isVector_o,  // 输出 dataOut_1_isVector
  output wire            io_dataOut_1_resetsVstart_o,  // 输出 dataOut_1_resetsVstart
  output wire            io_dataOut_1_linkOk_o,  // 输出 dataOut_1_linkOk
  output wire            io_dataOut_1_isEcall_o,  // 输出 dataOut_1_isEcall
  output wire            io_dataOut_1_isMpause_o,  // 输出 dataOut_1_isMpause
  output wire            io_dataOut_1_isTile_o,  // 输出 dataOut_1_isTile
  output wire            io_dataOut_1_isMtypeWrite_o,  // 输出 dataOut_1_isMtypeWrite

  // dataOut_2
  output wire [31:0]     io_dataOut_2_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_2_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_2_idx_o,  // 输出 索引
  output wire            io_dataOut_2_trap_o,  // 输出 陷阱
  output wire            io_dataOut_2_isControlFlow_o,  // 输出 dataOut_2_isControlFlow
  output wire            io_dataOut_2_isBranch_o,  // 输出 dataOut_2_isBranch
  output wire            io_dataOut_2_isVector_o,  // 输出 dataOut_2_isVector
  output wire            io_dataOut_2_resetsVstart_o,  // 输出 dataOut_2_resetsVstart
  output wire            io_dataOut_2_linkOk_o,  // 输出 dataOut_2_linkOk
  output wire            io_dataOut_2_isEcall_o,  // 输出 dataOut_2_isEcall
  output wire            io_dataOut_2_isMpause_o,  // 输出 dataOut_2_isMpause
  output wire            io_dataOut_2_isTile_o,  // 输出 dataOut_2_isTile
  output wire            io_dataOut_2_isMtypeWrite_o,  // 输出 dataOut_2_isMtypeWrite

  // dataOut_3
  output wire [31:0]     io_dataOut_3_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_3_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_3_idx_o,  // 输出 索引
  output wire            io_dataOut_3_trap_o,  // 输出 陷阱
  output wire            io_dataOut_3_isControlFlow_o,  // 输出 dataOut_3_isControlFlow
  output wire            io_dataOut_3_isBranch_o,  // 输出 dataOut_3_isBranch
  output wire            io_dataOut_3_isVector_o,  // 输出 dataOut_3_isVector
  output wire            io_dataOut_3_resetsVstart_o,  // 输出 dataOut_3_resetsVstart
  output wire            io_dataOut_3_linkOk_o,  // 输出 dataOut_3_linkOk
  output wire            io_dataOut_3_isEcall_o,  // 输出 dataOut_3_isEcall
  output wire            io_dataOut_3_isMpause_o,  // 输出 dataOut_3_isMpause
  output wire            io_dataOut_3_isTile_o,  // 输出 dataOut_3_isTile
  output wire            io_dataOut_3_isMtypeWrite_o,  // 输出 dataOut_3_isMtypeWrite

  // dataOut_4
  output wire [31:0]     io_dataOut_4_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_4_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_4_idx_o,  // 输出 索引
  output wire            io_dataOut_4_trap_o,  // 输出 陷阱
  output wire            io_dataOut_4_isControlFlow_o,  // 输出 dataOut_4_isControlFlow
  output wire            io_dataOut_4_isBranch_o,  // 输出 dataOut_4_isBranch
  output wire            io_dataOut_4_isVector_o,  // 输出 dataOut_4_isVector
  output wire            io_dataOut_4_resetsVstart_o,  // 输出 dataOut_4_resetsVstart
  output wire            io_dataOut_4_linkOk_o,  // 输出 dataOut_4_linkOk
  output wire            io_dataOut_4_isEcall_o,  // 输出 dataOut_4_isEcall
  output wire            io_dataOut_4_isMpause_o,  // 输出 dataOut_4_isMpause
  output wire            io_dataOut_4_isTile_o,  // 输出 dataOut_4_isTile
  output wire            io_dataOut_4_isMtypeWrite_o,  // 输出 dataOut_4_isMtypeWrite

  // dataOut_5
  output wire [31:0]     io_dataOut_5_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_5_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_5_idx_o,  // 输出 索引
  output wire            io_dataOut_5_trap_o,  // 输出 陷阱
  output wire            io_dataOut_5_isControlFlow_o,  // 输出 dataOut_5_isControlFlow
  output wire            io_dataOut_5_isBranch_o,  // 输出 dataOut_5_isBranch
  output wire            io_dataOut_5_isVector_o,  // 输出 dataOut_5_isVector
  output wire            io_dataOut_5_resetsVstart_o,  // 输出 dataOut_5_resetsVstart
  output wire            io_dataOut_5_linkOk_o,  // 输出 dataOut_5_linkOk
  output wire            io_dataOut_5_isEcall_o,  // 输出 dataOut_5_isEcall
  output wire            io_dataOut_5_isMpause_o,  // 输出 dataOut_5_isMpause
  output wire            io_dataOut_5_isTile_o,  // 输出 dataOut_5_isTile
  output wire            io_dataOut_5_isMtypeWrite_o,  // 输出 dataOut_5_isMtypeWrite

  // dataOut_6
  output wire [31:0]     io_dataOut_6_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_6_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_6_idx_o,  // 输出 索引
  output wire            io_dataOut_6_trap_o,  // 输出 陷阱
  output wire            io_dataOut_6_isControlFlow_o,  // 输出 dataOut_6_isControlFlow
  output wire            io_dataOut_6_isBranch_o,  // 输出 dataOut_6_isBranch
  output wire            io_dataOut_6_isVector_o,  // 输出 dataOut_6_isVector
  output wire            io_dataOut_6_resetsVstart_o,  // 输出 dataOut_6_resetsVstart
  output wire            io_dataOut_6_linkOk_o,  // 输出 dataOut_6_linkOk
  output wire            io_dataOut_6_isEcall_o,  // 输出 dataOut_6_isEcall
  output wire            io_dataOut_6_isMpause_o,  // 输出 dataOut_6_isMpause
  output wire            io_dataOut_6_isTile_o,  // 输出 dataOut_6_isTile
  output wire            io_dataOut_6_isMtypeWrite_o,  // 输出 dataOut_6_isMtypeWrite

  // dataOut_7
  output wire [31:0]     io_dataOut_7_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_7_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_7_idx_o,  // 输出 索引
  output wire            io_dataOut_7_trap_o,  // 输出 陷阱
  output wire            io_dataOut_7_isControlFlow_o,  // 输出 dataOut_7_isControlFlow
  output wire            io_dataOut_7_isBranch_o,  // 输出 dataOut_7_isBranch
  output wire            io_dataOut_7_isVector_o,  // 输出 dataOut_7_isVector
  output wire            io_dataOut_7_resetsVstart_o,  // 输出 dataOut_7_resetsVstart
  output wire            io_dataOut_7_linkOk_o,  // 输出 dataOut_7_linkOk
  output wire            io_dataOut_7_isEcall_o,  // 输出 dataOut_7_isEcall
  output wire            io_dataOut_7_isMpause_o,  // 输出 dataOut_7_isMpause
  output wire            io_dataOut_7_isTile_o,  // 输出 dataOut_7_isTile
  output wire            io_dataOut_7_isMtypeWrite_o,  // 输出 dataOut_7_isMtypeWrite

  // dataOut_8
  output wire [31:0]     io_dataOut_8_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_8_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_8_idx_o,  // 输出 索引
  output wire            io_dataOut_8_trap_o,  // 输出 陷阱
  output wire            io_dataOut_8_isControlFlow_o,  // 输出 dataOut_8_isControlFlow
  output wire            io_dataOut_8_isBranch_o,  // 输出 dataOut_8_isBranch
  output wire            io_dataOut_8_isVector_o,  // 输出 dataOut_8_isVector
  output wire            io_dataOut_8_resetsVstart_o,  // 输出 dataOut_8_resetsVstart
  output wire            io_dataOut_8_linkOk_o,  // 输出 dataOut_8_linkOk
  output wire            io_dataOut_8_isEcall_o,  // 输出 dataOut_8_isEcall
  output wire            io_dataOut_8_isMpause_o,  // 输出 dataOut_8_isMpause
  output wire            io_dataOut_8_isTile_o,  // 输出 dataOut_8_isTile
  output wire            io_dataOut_8_isMtypeWrite_o,  // 输出 dataOut_8_isMtypeWrite

  // dataOut_9
  output wire [31:0]     io_dataOut_9_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_9_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_9_idx_o,  // 输出 索引
  output wire            io_dataOut_9_trap_o,  // 输出 陷阱
  output wire            io_dataOut_9_isControlFlow_o,  // 输出 dataOut_9_isControlFlow
  output wire            io_dataOut_9_isBranch_o,  // 输出 dataOut_9_isBranch
  output wire            io_dataOut_9_isVector_o,  // 输出 dataOut_9_isVector
  output wire            io_dataOut_9_resetsVstart_o,  // 输出 dataOut_9_resetsVstart
  output wire            io_dataOut_9_linkOk_o,  // 输出 dataOut_9_linkOk
  output wire            io_dataOut_9_isEcall_o,  // 输出 dataOut_9_isEcall
  output wire            io_dataOut_9_isMpause_o,  // 输出 dataOut_9_isMpause
  output wire            io_dataOut_9_isTile_o,  // 输出 dataOut_9_isTile
  output wire            io_dataOut_9_isMtypeWrite_o,  // 输出 dataOut_9_isMtypeWrite

  // dataOut_10
  output wire [31:0]     io_dataOut_10_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_10_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_10_idx_o,  // 输出 索引
  output wire            io_dataOut_10_trap_o,  // 输出 陷阱
  output wire            io_dataOut_10_isControlFlow_o,  // 输出 dataOut_10_isControlFlow
  output wire            io_dataOut_10_isBranch_o,  // 输出 dataOut_10_isBranch
  output wire            io_dataOut_10_isVector_o,  // 输出 dataOut_10_isVector
  output wire            io_dataOut_10_resetsVstart_o,  // 输出 dataOut_10_resetsVstart
  output wire            io_dataOut_10_linkOk_o,  // 输出 dataOut_10_linkOk
  output wire            io_dataOut_10_isEcall_o,  // 输出 dataOut_10_isEcall
  output wire            io_dataOut_10_isMpause_o,  // 输出 dataOut_10_isMpause
  output wire            io_dataOut_10_isTile_o,  // 输出 dataOut_10_isTile
  output wire            io_dataOut_10_isMtypeWrite_o,  // 输出 dataOut_10_isMtypeWrite

  // dataOut_11
  output wire [31:0]     io_dataOut_11_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_11_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_11_idx_o,  // 输出 索引
  output wire            io_dataOut_11_trap_o,  // 输出 陷阱
  output wire            io_dataOut_11_isControlFlow_o,  // 输出 dataOut_11_isControlFlow
  output wire            io_dataOut_11_isBranch_o,  // 输出 dataOut_11_isBranch
  output wire            io_dataOut_11_isVector_o,  // 输出 dataOut_11_isVector
  output wire            io_dataOut_11_resetsVstart_o,  // 输出 dataOut_11_resetsVstart
  output wire            io_dataOut_11_linkOk_o,  // 输出 dataOut_11_linkOk
  output wire            io_dataOut_11_isEcall_o,  // 输出 dataOut_11_isEcall
  output wire            io_dataOut_11_isMpause_o,  // 输出 dataOut_11_isMpause
  output wire            io_dataOut_11_isTile_o,  // 输出 dataOut_11_isTile
  output wire            io_dataOut_11_isMtypeWrite_o,  // 输出 dataOut_11_isMtypeWrite

  // dataOut_12
  output wire [31:0]     io_dataOut_12_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_12_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_12_idx_o,  // 输出 索引
  output wire            io_dataOut_12_trap_o,  // 输出 陷阱
  output wire            io_dataOut_12_isControlFlow_o,  // 输出 dataOut_12_isControlFlow
  output wire            io_dataOut_12_isBranch_o,  // 输出 dataOut_12_isBranch
  output wire            io_dataOut_12_isVector_o,  // 输出 dataOut_12_isVector
  output wire            io_dataOut_12_resetsVstart_o,  // 输出 dataOut_12_resetsVstart
  output wire            io_dataOut_12_linkOk_o,  // 输出 dataOut_12_linkOk
  output wire            io_dataOut_12_isEcall_o,  // 输出 dataOut_12_isEcall
  output wire            io_dataOut_12_isMpause_o,  // 输出 dataOut_12_isMpause
  output wire            io_dataOut_12_isTile_o,  // 输出 dataOut_12_isTile
  output wire            io_dataOut_12_isMtypeWrite_o,  // 输出 dataOut_12_isMtypeWrite

  // dataOut_13
  output wire [31:0]     io_dataOut_13_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_13_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_13_idx_o,  // 输出 索引
  output wire            io_dataOut_13_trap_o,  // 输出 陷阱
  output wire            io_dataOut_13_isControlFlow_o,  // 输出 dataOut_13_isControlFlow
  output wire            io_dataOut_13_isBranch_o,  // 输出 dataOut_13_isBranch
  output wire            io_dataOut_13_isVector_o,  // 输出 dataOut_13_isVector
  output wire            io_dataOut_13_resetsVstart_o,  // 输出 dataOut_13_resetsVstart
  output wire            io_dataOut_13_linkOk_o,  // 输出 dataOut_13_linkOk
  output wire            io_dataOut_13_isEcall_o,  // 输出 dataOut_13_isEcall
  output wire            io_dataOut_13_isMpause_o,  // 输出 dataOut_13_isMpause
  output wire            io_dataOut_13_isTile_o,  // 输出 dataOut_13_isTile
  output wire            io_dataOut_13_isMtypeWrite_o,  // 输出 dataOut_13_isMtypeWrite

  // dataOut_14
  output wire [31:0]     io_dataOut_14_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_14_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_14_idx_o,  // 输出 索引
  output wire            io_dataOut_14_trap_o,  // 输出 陷阱
  output wire            io_dataOut_14_isControlFlow_o,  // 输出 dataOut_14_isControlFlow
  output wire            io_dataOut_14_isBranch_o,  // 输出 dataOut_14_isBranch
  output wire            io_dataOut_14_isVector_o,  // 输出 dataOut_14_isVector
  output wire            io_dataOut_14_resetsVstart_o,  // 输出 dataOut_14_resetsVstart
  output wire            io_dataOut_14_linkOk_o,  // 输出 dataOut_14_linkOk
  output wire            io_dataOut_14_isEcall_o,  // 输出 dataOut_14_isEcall
  output wire            io_dataOut_14_isMpause_o,  // 输出 dataOut_14_isMpause
  output wire            io_dataOut_14_isTile_o,  // 输出 dataOut_14_isTile
  output wire            io_dataOut_14_isMtypeWrite_o,  // 输出 dataOut_14_isMtypeWrite

  // dataOut_15
  output wire [31:0]     io_dataOut_15_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_15_inst_o,  // 输出 指令
  output wire [6:0]      io_dataOut_15_idx_o,  // 输出 索引
  output wire            io_dataOut_15_trap_o,  // 输出 陷阱
  output wire            io_dataOut_15_isControlFlow_o,  // 输出 dataOut_15_isControlFlow
  output wire            io_dataOut_15_isBranch_o,  // 输出 dataOut_15_isBranch
  output wire            io_dataOut_15_isVector_o,  // 输出 dataOut_15_isVector
  output wire            io_dataOut_15_resetsVstart_o,  // 输出 dataOut_15_resetsVstart
  output wire            io_dataOut_15_linkOk_o,  // 输出 dataOut_15_linkOk
  output wire            io_dataOut_15_isEcall_o,  // 输出 dataOut_15_isEcall
  output wire            io_dataOut_15_isMpause_o,  // 输出 dataOut_15_isMpause
  output wire            io_dataOut_15_isTile_o,  // 输出 dataOut_15_isTile
  output wire            io_dataOut_15_isMtypeWrite_o,  // 输出 dataOut_15_isMtypeWrite
  input  wire [4:0]      io_deqReady_i,  // 输入 deqReady
  input  wire            io_flush_i  // 输入 冲刷
);

  // ① 占用数比指针宽一位，以区分满和空。指针自然溢出完成回绕。
  localparam DEPTH = 16;
  localparam WIDTH = 81;
  reg [3:0] head, tail;
  reg [4:0] used;
  assign io_nEnqueued_o = used;
  assign io_nSpace_o = 5'd16 - used;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) head <= 0;
    else head <= io_flush_i ? 0 : head + io_deqReady_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) tail <= 0;
    else tail <= io_flush_i ? 0 : tail + io_enqValid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) used <= 0;
    else used <= io_flush_i ? 0 : used + io_enqValid_i - io_deqReady_i;
  end

  // ② 每条记录一次打包，同一个槽内的所有字段一起更新。
  wire [WIDTH-1:0] incoming [0:15];
  assign incoming[0] = {
      io_enqData_0_addr_i,
      io_enqData_0_inst_i,
      io_enqData_0_idx_i,
      io_enqData_0_trap_i,
      io_enqData_0_isControlFlow_i,
      io_enqData_0_isBranch_i,
      io_enqData_0_isVector_i,
      io_enqData_0_resetsVstart_i,
      io_enqData_0_linkOk_i,
      io_enqData_0_isEcall_i,
      io_enqData_0_isMpause_i,
      io_enqData_0_isTile_i,
      io_enqData_0_isMtypeWrite_i
  };
  assign incoming[1] = {
      io_enqData_1_addr_i,
      io_enqData_1_inst_i,
      io_enqData_1_idx_i,
      io_enqData_1_trap_i,
      io_enqData_1_isControlFlow_i,
      io_enqData_1_isBranch_i,
      io_enqData_1_isVector_i,
      io_enqData_1_resetsVstart_i,
      io_enqData_1_linkOk_i,
      io_enqData_1_isEcall_i,
      io_enqData_1_isMpause_i,
      io_enqData_1_isTile_i,
      io_enqData_1_isMtypeWrite_i
  };
  assign incoming[2] = {
      io_enqData_2_addr_i,
      io_enqData_2_inst_i,
      io_enqData_2_idx_i,
      io_enqData_2_trap_i,
      io_enqData_2_isControlFlow_i,
      io_enqData_2_isBranch_i,
      io_enqData_2_isVector_i,
      io_enqData_2_resetsVstart_i,
      io_enqData_2_linkOk_i,
      io_enqData_2_isEcall_i,
      io_enqData_2_isMpause_i,
      io_enqData_2_isTile_i,
      io_enqData_2_isMtypeWrite_i
  };
  assign incoming[3] = {
      io_enqData_3_addr_i,
      io_enqData_3_inst_i,
      io_enqData_3_idx_i,
      io_enqData_3_trap_i,
      io_enqData_3_isControlFlow_i,
      io_enqData_3_isBranch_i,
      io_enqData_3_isVector_i,
      io_enqData_3_resetsVstart_i,
      io_enqData_3_linkOk_i,
      io_enqData_3_isEcall_i,
      io_enqData_3_isMpause_i,
      io_enqData_3_isTile_i,
      io_enqData_3_isMtypeWrite_i
  };
  assign incoming[4] = {
      io_enqData_4_addr_i,
      io_enqData_4_inst_i,
      io_enqData_4_idx_i,
      io_enqData_4_trap_i,
      io_enqData_4_isControlFlow_i,
      io_enqData_4_isBranch_i,
      io_enqData_4_isVector_i,
      io_enqData_4_resetsVstart_i,
      io_enqData_4_linkOk_i,
      io_enqData_4_isEcall_i,
      io_enqData_4_isMpause_i,
      io_enqData_4_isTile_i,
      io_enqData_4_isMtypeWrite_i
  };
  assign incoming[5] = {
      io_enqData_5_addr_i,
      io_enqData_5_inst_i,
      io_enqData_5_idx_i,
      io_enqData_5_trap_i,
      io_enqData_5_isControlFlow_i,
      io_enqData_5_isBranch_i,
      io_enqData_5_isVector_i,
      io_enqData_5_resetsVstart_i,
      io_enqData_5_linkOk_i,
      io_enqData_5_isEcall_i,
      io_enqData_5_isMpause_i,
      io_enqData_5_isTile_i,
      io_enqData_5_isMtypeWrite_i
  };
  assign incoming[6] = {
      io_enqData_6_addr_i,
      io_enqData_6_inst_i,
      io_enqData_6_idx_i,
      io_enqData_6_trap_i,
      io_enqData_6_isControlFlow_i,
      io_enqData_6_isBranch_i,
      io_enqData_6_isVector_i,
      io_enqData_6_resetsVstart_i,
      io_enqData_6_linkOk_i,
      io_enqData_6_isEcall_i,
      io_enqData_6_isMpause_i,
      io_enqData_6_isTile_i,
      io_enqData_6_isMtypeWrite_i
  };
  assign incoming[7] = {
      io_enqData_7_addr_i,
      io_enqData_7_inst_i,
      io_enqData_7_idx_i,
      io_enqData_7_trap_i,
      io_enqData_7_isControlFlow_i,
      io_enqData_7_isBranch_i,
      io_enqData_7_isVector_i,
      io_enqData_7_resetsVstart_i,
      io_enqData_7_linkOk_i,
      io_enqData_7_isEcall_i,
      io_enqData_7_isMpause_i,
      io_enqData_7_isTile_i,
      io_enqData_7_isMtypeWrite_i
  };
  assign incoming[8] = {
      io_enqData_8_addr_i,
      io_enqData_8_inst_i,
      io_enqData_8_idx_i,
      io_enqData_8_trap_i,
      io_enqData_8_isControlFlow_i,
      io_enqData_8_isBranch_i,
      io_enqData_8_isVector_i,
      io_enqData_8_resetsVstart_i,
      io_enqData_8_linkOk_i,
      io_enqData_8_isEcall_i,
      io_enqData_8_isMpause_i,
      io_enqData_8_isTile_i,
      io_enqData_8_isMtypeWrite_i
  };
  assign incoming[9] = {
      io_enqData_9_addr_i,
      io_enqData_9_inst_i,
      io_enqData_9_idx_i,
      io_enqData_9_trap_i,
      io_enqData_9_isControlFlow_i,
      io_enqData_9_isBranch_i,
      io_enqData_9_isVector_i,
      io_enqData_9_resetsVstart_i,
      io_enqData_9_linkOk_i,
      io_enqData_9_isEcall_i,
      io_enqData_9_isMpause_i,
      io_enqData_9_isTile_i,
      io_enqData_9_isMtypeWrite_i
  };
  assign incoming[10] = {
      io_enqData_10_addr_i,
      io_enqData_10_inst_i,
      io_enqData_10_idx_i,
      io_enqData_10_trap_i,
      io_enqData_10_isControlFlow_i,
      io_enqData_10_isBranch_i,
      io_enqData_10_isVector_i,
      io_enqData_10_resetsVstart_i,
      io_enqData_10_linkOk_i,
      io_enqData_10_isEcall_i,
      io_enqData_10_isMpause_i,
      io_enqData_10_isTile_i,
      io_enqData_10_isMtypeWrite_i
  };
  assign incoming[11] = {
      io_enqData_11_addr_i,
      io_enqData_11_inst_i,
      io_enqData_11_idx_i,
      io_enqData_11_trap_i,
      io_enqData_11_isControlFlow_i,
      io_enqData_11_isBranch_i,
      io_enqData_11_isVector_i,
      io_enqData_11_resetsVstart_i,
      io_enqData_11_linkOk_i,
      io_enqData_11_isEcall_i,
      io_enqData_11_isMpause_i,
      io_enqData_11_isTile_i,
      io_enqData_11_isMtypeWrite_i
  };
  assign incoming[12] = {
      io_enqData_12_addr_i,
      io_enqData_12_inst_i,
      io_enqData_12_idx_i,
      io_enqData_12_trap_i,
      io_enqData_12_isControlFlow_i,
      io_enqData_12_isBranch_i,
      io_enqData_12_isVector_i,
      io_enqData_12_resetsVstart_i,
      io_enqData_12_linkOk_i,
      io_enqData_12_isEcall_i,
      io_enqData_12_isMpause_i,
      io_enqData_12_isTile_i,
      io_enqData_12_isMtypeWrite_i
  };
  assign incoming[13] = {
      io_enqData_13_addr_i,
      io_enqData_13_inst_i,
      io_enqData_13_idx_i,
      io_enqData_13_trap_i,
      io_enqData_13_isControlFlow_i,
      io_enqData_13_isBranch_i,
      io_enqData_13_isVector_i,
      io_enqData_13_resetsVstart_i,
      io_enqData_13_linkOk_i,
      io_enqData_13_isEcall_i,
      io_enqData_13_isMpause_i,
      io_enqData_13_isTile_i,
      io_enqData_13_isMtypeWrite_i
  };
  assign incoming[14] = {
      io_enqData_14_addr_i,
      io_enqData_14_inst_i,
      io_enqData_14_idx_i,
      io_enqData_14_trap_i,
      io_enqData_14_isControlFlow_i,
      io_enqData_14_isBranch_i,
      io_enqData_14_isVector_i,
      io_enqData_14_resetsVstart_i,
      io_enqData_14_linkOk_i,
      io_enqData_14_isEcall_i,
      io_enqData_14_isMpause_i,
      io_enqData_14_isTile_i,
      io_enqData_14_isMtypeWrite_i
  };
  assign incoming[15] = {
      io_enqData_15_addr_i,
      io_enqData_15_inst_i,
      io_enqData_15_idx_i,
      io_enqData_15_trap_i,
      io_enqData_15_isControlFlow_i,
      io_enqData_15_isBranch_i,
      io_enqData_15_isVector_i,
      io_enqData_15_resetsVstart_i,
      io_enqData_15_linkOk_i,
      io_enqData_15_isEcall_i,
      io_enqData_15_isMpause_i,
      io_enqData_15_isTile_i,
      io_enqData_15_isMtypeWrite_i
  };

  // ③ 槽号减尾指针得到输入通道号。只有前 enqValid 个通道有数据。
  // flush 清空逻辑占用数，物理槽保留原写入时序。
  reg [WIDTH-1:0] slot [0:DEPTH-1];
  genvar s;
  generate
    for (s=0; s<DEPTH; s=s+1) begin : write_slot
      wire [3:0] lane = s - tail;
      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) slot[s] <= 0;
        else if (lane < 16 && lane < io_enqValid_i)
          slot[s] <= incoming[lane];
      end
    end
  endgenerate

  // ④ 组合读窗口。第 0 路是最老记录，由上层根据 used 判断有效范围。
  wire [3:0] read_0 = head + 4'd0;
  assign {
      io_dataOut_0_addr_o,
      io_dataOut_0_inst_o,
      io_dataOut_0_idx_o,
      io_dataOut_0_trap_o,
      io_dataOut_0_isControlFlow_o,
      io_dataOut_0_isBranch_o,
      io_dataOut_0_isVector_o,
      io_dataOut_0_resetsVstart_o,
      io_dataOut_0_linkOk_o,
      io_dataOut_0_isEcall_o,
      io_dataOut_0_isMpause_o,
      io_dataOut_0_isTile_o,
      io_dataOut_0_isMtypeWrite_o
  } = slot[read_0];
  wire [3:0] read_1 = head + 4'd1;
  assign {
      io_dataOut_1_addr_o,
      io_dataOut_1_inst_o,
      io_dataOut_1_idx_o,
      io_dataOut_1_trap_o,
      io_dataOut_1_isControlFlow_o,
      io_dataOut_1_isBranch_o,
      io_dataOut_1_isVector_o,
      io_dataOut_1_resetsVstart_o,
      io_dataOut_1_linkOk_o,
      io_dataOut_1_isEcall_o,
      io_dataOut_1_isMpause_o,
      io_dataOut_1_isTile_o,
      io_dataOut_1_isMtypeWrite_o
  } = slot[read_1];
  wire [3:0] read_2 = head + 4'd2;
  assign {
      io_dataOut_2_addr_o,
      io_dataOut_2_inst_o,
      io_dataOut_2_idx_o,
      io_dataOut_2_trap_o,
      io_dataOut_2_isControlFlow_o,
      io_dataOut_2_isBranch_o,
      io_dataOut_2_isVector_o,
      io_dataOut_2_resetsVstart_o,
      io_dataOut_2_linkOk_o,
      io_dataOut_2_isEcall_o,
      io_dataOut_2_isMpause_o,
      io_dataOut_2_isTile_o,
      io_dataOut_2_isMtypeWrite_o
  } = slot[read_2];
  wire [3:0] read_3 = head + 4'd3;
  assign {
      io_dataOut_3_addr_o,
      io_dataOut_3_inst_o,
      io_dataOut_3_idx_o,
      io_dataOut_3_trap_o,
      io_dataOut_3_isControlFlow_o,
      io_dataOut_3_isBranch_o,
      io_dataOut_3_isVector_o,
      io_dataOut_3_resetsVstart_o,
      io_dataOut_3_linkOk_o,
      io_dataOut_3_isEcall_o,
      io_dataOut_3_isMpause_o,
      io_dataOut_3_isTile_o,
      io_dataOut_3_isMtypeWrite_o
  } = slot[read_3];
  wire [3:0] read_4 = head + 4'd4;
  assign {
      io_dataOut_4_addr_o,
      io_dataOut_4_inst_o,
      io_dataOut_4_idx_o,
      io_dataOut_4_trap_o,
      io_dataOut_4_isControlFlow_o,
      io_dataOut_4_isBranch_o,
      io_dataOut_4_isVector_o,
      io_dataOut_4_resetsVstart_o,
      io_dataOut_4_linkOk_o,
      io_dataOut_4_isEcall_o,
      io_dataOut_4_isMpause_o,
      io_dataOut_4_isTile_o,
      io_dataOut_4_isMtypeWrite_o
  } = slot[read_4];
  wire [3:0] read_5 = head + 4'd5;
  assign {
      io_dataOut_5_addr_o,
      io_dataOut_5_inst_o,
      io_dataOut_5_idx_o,
      io_dataOut_5_trap_o,
      io_dataOut_5_isControlFlow_o,
      io_dataOut_5_isBranch_o,
      io_dataOut_5_isVector_o,
      io_dataOut_5_resetsVstart_o,
      io_dataOut_5_linkOk_o,
      io_dataOut_5_isEcall_o,
      io_dataOut_5_isMpause_o,
      io_dataOut_5_isTile_o,
      io_dataOut_5_isMtypeWrite_o
  } = slot[read_5];
  wire [3:0] read_6 = head + 4'd6;
  assign {
      io_dataOut_6_addr_o,
      io_dataOut_6_inst_o,
      io_dataOut_6_idx_o,
      io_dataOut_6_trap_o,
      io_dataOut_6_isControlFlow_o,
      io_dataOut_6_isBranch_o,
      io_dataOut_6_isVector_o,
      io_dataOut_6_resetsVstart_o,
      io_dataOut_6_linkOk_o,
      io_dataOut_6_isEcall_o,
      io_dataOut_6_isMpause_o,
      io_dataOut_6_isTile_o,
      io_dataOut_6_isMtypeWrite_o
  } = slot[read_6];
  wire [3:0] read_7 = head + 4'd7;
  assign {
      io_dataOut_7_addr_o,
      io_dataOut_7_inst_o,
      io_dataOut_7_idx_o,
      io_dataOut_7_trap_o,
      io_dataOut_7_isControlFlow_o,
      io_dataOut_7_isBranch_o,
      io_dataOut_7_isVector_o,
      io_dataOut_7_resetsVstart_o,
      io_dataOut_7_linkOk_o,
      io_dataOut_7_isEcall_o,
      io_dataOut_7_isMpause_o,
      io_dataOut_7_isTile_o,
      io_dataOut_7_isMtypeWrite_o
  } = slot[read_7];
  wire [3:0] read_8 = head + 4'd8;
  assign {
      io_dataOut_8_addr_o,
      io_dataOut_8_inst_o,
      io_dataOut_8_idx_o,
      io_dataOut_8_trap_o,
      io_dataOut_8_isControlFlow_o,
      io_dataOut_8_isBranch_o,
      io_dataOut_8_isVector_o,
      io_dataOut_8_resetsVstart_o,
      io_dataOut_8_linkOk_o,
      io_dataOut_8_isEcall_o,
      io_dataOut_8_isMpause_o,
      io_dataOut_8_isTile_o,
      io_dataOut_8_isMtypeWrite_o
  } = slot[read_8];
  wire [3:0] read_9 = head + 4'd9;
  assign {
      io_dataOut_9_addr_o,
      io_dataOut_9_inst_o,
      io_dataOut_9_idx_o,
      io_dataOut_9_trap_o,
      io_dataOut_9_isControlFlow_o,
      io_dataOut_9_isBranch_o,
      io_dataOut_9_isVector_o,
      io_dataOut_9_resetsVstart_o,
      io_dataOut_9_linkOk_o,
      io_dataOut_9_isEcall_o,
      io_dataOut_9_isMpause_o,
      io_dataOut_9_isTile_o,
      io_dataOut_9_isMtypeWrite_o
  } = slot[read_9];
  wire [3:0] read_10 = head + 4'd10;
  assign {
      io_dataOut_10_addr_o,
      io_dataOut_10_inst_o,
      io_dataOut_10_idx_o,
      io_dataOut_10_trap_o,
      io_dataOut_10_isControlFlow_o,
      io_dataOut_10_isBranch_o,
      io_dataOut_10_isVector_o,
      io_dataOut_10_resetsVstart_o,
      io_dataOut_10_linkOk_o,
      io_dataOut_10_isEcall_o,
      io_dataOut_10_isMpause_o,
      io_dataOut_10_isTile_o,
      io_dataOut_10_isMtypeWrite_o
  } = slot[read_10];
  wire [3:0] read_11 = head + 4'd11;
  assign {
      io_dataOut_11_addr_o,
      io_dataOut_11_inst_o,
      io_dataOut_11_idx_o,
      io_dataOut_11_trap_o,
      io_dataOut_11_isControlFlow_o,
      io_dataOut_11_isBranch_o,
      io_dataOut_11_isVector_o,
      io_dataOut_11_resetsVstart_o,
      io_dataOut_11_linkOk_o,
      io_dataOut_11_isEcall_o,
      io_dataOut_11_isMpause_o,
      io_dataOut_11_isTile_o,
      io_dataOut_11_isMtypeWrite_o
  } = slot[read_11];
  wire [3:0] read_12 = head + 4'd12;
  assign {
      io_dataOut_12_addr_o,
      io_dataOut_12_inst_o,
      io_dataOut_12_idx_o,
      io_dataOut_12_trap_o,
      io_dataOut_12_isControlFlow_o,
      io_dataOut_12_isBranch_o,
      io_dataOut_12_isVector_o,
      io_dataOut_12_resetsVstart_o,
      io_dataOut_12_linkOk_o,
      io_dataOut_12_isEcall_o,
      io_dataOut_12_isMpause_o,
      io_dataOut_12_isTile_o,
      io_dataOut_12_isMtypeWrite_o
  } = slot[read_12];
  wire [3:0] read_13 = head + 4'd13;
  assign {
      io_dataOut_13_addr_o,
      io_dataOut_13_inst_o,
      io_dataOut_13_idx_o,
      io_dataOut_13_trap_o,
      io_dataOut_13_isControlFlow_o,
      io_dataOut_13_isBranch_o,
      io_dataOut_13_isVector_o,
      io_dataOut_13_resetsVstart_o,
      io_dataOut_13_linkOk_o,
      io_dataOut_13_isEcall_o,
      io_dataOut_13_isMpause_o,
      io_dataOut_13_isTile_o,
      io_dataOut_13_isMtypeWrite_o
  } = slot[read_13];
  wire [3:0] read_14 = head + 4'd14;
  assign {
      io_dataOut_14_addr_o,
      io_dataOut_14_inst_o,
      io_dataOut_14_idx_o,
      io_dataOut_14_trap_o,
      io_dataOut_14_isControlFlow_o,
      io_dataOut_14_isBranch_o,
      io_dataOut_14_isVector_o,
      io_dataOut_14_resetsVstart_o,
      io_dataOut_14_linkOk_o,
      io_dataOut_14_isEcall_o,
      io_dataOut_14_isMpause_o,
      io_dataOut_14_isTile_o,
      io_dataOut_14_isMtypeWrite_o
  } = slot[read_14];
  wire [3:0] read_15 = head + 4'd15;
  assign {
      io_dataOut_15_addr_o,
      io_dataOut_15_inst_o,
      io_dataOut_15_idx_o,
      io_dataOut_15_trap_o,
      io_dataOut_15_isControlFlow_o,
      io_dataOut_15_isBranch_o,
      io_dataOut_15_isVector_o,
      io_dataOut_15_resetsVstart_o,
      io_dataOut_15_linkOk_o,
      io_dataOut_15_isEcall_o,
      io_dataOut_15_isMpause_o,
      io_dataOut_15_isTile_o,
      io_dataOut_15_isMtypeWrite_o
  } = slot[read_15];
endmodule
