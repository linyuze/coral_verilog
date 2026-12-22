// Coral M4 · CircularBufferMulti_2
// 原始实现  hdl/chisel/src/common/CircularBufferMulti.scala
// 16 槽环形缓冲区 · 16 路写入 → tail → 存储阵列 → head → 16 路读出。
// enqValid 和 deqReady 都表示本拍条数，调用方负责容量检查。
module CircularBufferMulti_2 (
  input  wire            clock,
  input  wire            reset,
  input  wire [4:0]      io_enqValid,

  // enqData_0
  input  wire [31:0]     io_enqData_0_addr,
  input  wire [31:0]     io_enqData_0_inst,
  input  wire [6:0]      io_enqData_0_idx,
  input  wire            io_enqData_0_trap,
  input  wire            io_enqData_0_isControlFlow,
  input  wire            io_enqData_0_isBranch,
  input  wire            io_enqData_0_isVector,
  input  wire            io_enqData_0_resetsVstart,
  input  wire            io_enqData_0_linkOk,
  input  wire            io_enqData_0_isEcall,
  input  wire            io_enqData_0_isMpause,
  input  wire            io_enqData_0_isTile,
  input  wire            io_enqData_0_isMtypeWrite,

  // enqData_1
  input  wire [31:0]     io_enqData_1_addr,
  input  wire [31:0]     io_enqData_1_inst,
  input  wire [6:0]      io_enqData_1_idx,
  input  wire            io_enqData_1_trap,
  input  wire            io_enqData_1_isControlFlow,
  input  wire            io_enqData_1_isBranch,
  input  wire            io_enqData_1_isVector,
  input  wire            io_enqData_1_resetsVstart,
  input  wire            io_enqData_1_linkOk,
  input  wire            io_enqData_1_isEcall,
  input  wire            io_enqData_1_isMpause,
  input  wire            io_enqData_1_isTile,
  input  wire            io_enqData_1_isMtypeWrite,

  // enqData_2
  input  wire [31:0]     io_enqData_2_addr,
  input  wire [31:0]     io_enqData_2_inst,
  input  wire [6:0]      io_enqData_2_idx,
  input  wire            io_enqData_2_trap,
  input  wire            io_enqData_2_isControlFlow,
  input  wire            io_enqData_2_isBranch,
  input  wire            io_enqData_2_isVector,
  input  wire            io_enqData_2_resetsVstart,
  input  wire            io_enqData_2_linkOk,
  input  wire            io_enqData_2_isEcall,
  input  wire            io_enqData_2_isMpause,
  input  wire            io_enqData_2_isTile,
  input  wire            io_enqData_2_isMtypeWrite,

  // enqData_3
  input  wire [31:0]     io_enqData_3_addr,
  input  wire [31:0]     io_enqData_3_inst,
  input  wire [6:0]      io_enqData_3_idx,
  input  wire            io_enqData_3_trap,
  input  wire            io_enqData_3_isControlFlow,
  input  wire            io_enqData_3_isBranch,
  input  wire            io_enqData_3_isVector,
  input  wire            io_enqData_3_resetsVstart,
  input  wire            io_enqData_3_linkOk,
  input  wire            io_enqData_3_isEcall,
  input  wire            io_enqData_3_isMpause,
  input  wire            io_enqData_3_isTile,
  input  wire            io_enqData_3_isMtypeWrite,

  // enqData_4
  input  wire [31:0]     io_enqData_4_addr,
  input  wire [31:0]     io_enqData_4_inst,
  input  wire [6:0]      io_enqData_4_idx,
  input  wire            io_enqData_4_trap,
  input  wire            io_enqData_4_isControlFlow,
  input  wire            io_enqData_4_isBranch,
  input  wire            io_enqData_4_isVector,
  input  wire            io_enqData_4_resetsVstart,
  input  wire            io_enqData_4_linkOk,
  input  wire            io_enqData_4_isEcall,
  input  wire            io_enqData_4_isMpause,
  input  wire            io_enqData_4_isTile,
  input  wire            io_enqData_4_isMtypeWrite,

  // enqData_5
  input  wire [31:0]     io_enqData_5_addr,
  input  wire [31:0]     io_enqData_5_inst,
  input  wire [6:0]      io_enqData_5_idx,
  input  wire            io_enqData_5_trap,
  input  wire            io_enqData_5_isControlFlow,
  input  wire            io_enqData_5_isBranch,
  input  wire            io_enqData_5_isVector,
  input  wire            io_enqData_5_resetsVstart,
  input  wire            io_enqData_5_linkOk,
  input  wire            io_enqData_5_isEcall,
  input  wire            io_enqData_5_isMpause,
  input  wire            io_enqData_5_isTile,
  input  wire            io_enqData_5_isMtypeWrite,

  // enqData_6
  input  wire [31:0]     io_enqData_6_addr,
  input  wire [31:0]     io_enqData_6_inst,
  input  wire [6:0]      io_enqData_6_idx,
  input  wire            io_enqData_6_trap,
  input  wire            io_enqData_6_isControlFlow,
  input  wire            io_enqData_6_isBranch,
  input  wire            io_enqData_6_isVector,
  input  wire            io_enqData_6_resetsVstart,
  input  wire            io_enqData_6_linkOk,
  input  wire            io_enqData_6_isEcall,
  input  wire            io_enqData_6_isMpause,
  input  wire            io_enqData_6_isTile,
  input  wire            io_enqData_6_isMtypeWrite,

  // enqData_7
  input  wire [31:0]     io_enqData_7_addr,
  input  wire [31:0]     io_enqData_7_inst,
  input  wire [6:0]      io_enqData_7_idx,
  input  wire            io_enqData_7_trap,
  input  wire            io_enqData_7_isControlFlow,
  input  wire            io_enqData_7_isBranch,
  input  wire            io_enqData_7_isVector,
  input  wire            io_enqData_7_resetsVstart,
  input  wire            io_enqData_7_linkOk,
  input  wire            io_enqData_7_isEcall,
  input  wire            io_enqData_7_isMpause,
  input  wire            io_enqData_7_isTile,
  input  wire            io_enqData_7_isMtypeWrite,

  // enqData_8
  input  wire [31:0]     io_enqData_8_addr,
  input  wire [31:0]     io_enqData_8_inst,
  input  wire [6:0]      io_enqData_8_idx,
  input  wire            io_enqData_8_trap,
  input  wire            io_enqData_8_isControlFlow,
  input  wire            io_enqData_8_isBranch,
  input  wire            io_enqData_8_isVector,
  input  wire            io_enqData_8_resetsVstart,
  input  wire            io_enqData_8_linkOk,
  input  wire            io_enqData_8_isEcall,
  input  wire            io_enqData_8_isMpause,
  input  wire            io_enqData_8_isTile,
  input  wire            io_enqData_8_isMtypeWrite,

  // enqData_9
  input  wire [31:0]     io_enqData_9_addr,
  input  wire [31:0]     io_enqData_9_inst,
  input  wire [6:0]      io_enqData_9_idx,
  input  wire            io_enqData_9_trap,
  input  wire            io_enqData_9_isControlFlow,
  input  wire            io_enqData_9_isBranch,
  input  wire            io_enqData_9_isVector,
  input  wire            io_enqData_9_resetsVstart,
  input  wire            io_enqData_9_linkOk,
  input  wire            io_enqData_9_isEcall,
  input  wire            io_enqData_9_isMpause,
  input  wire            io_enqData_9_isTile,
  input  wire            io_enqData_9_isMtypeWrite,

  // enqData_10
  input  wire [31:0]     io_enqData_10_addr,
  input  wire [31:0]     io_enqData_10_inst,
  input  wire [6:0]      io_enqData_10_idx,
  input  wire            io_enqData_10_trap,
  input  wire            io_enqData_10_isControlFlow,
  input  wire            io_enqData_10_isBranch,
  input  wire            io_enqData_10_isVector,
  input  wire            io_enqData_10_resetsVstart,
  input  wire            io_enqData_10_linkOk,
  input  wire            io_enqData_10_isEcall,
  input  wire            io_enqData_10_isMpause,
  input  wire            io_enqData_10_isTile,
  input  wire            io_enqData_10_isMtypeWrite,

  // enqData_11
  input  wire [31:0]     io_enqData_11_addr,
  input  wire [31:0]     io_enqData_11_inst,
  input  wire [6:0]      io_enqData_11_idx,
  input  wire            io_enqData_11_trap,
  input  wire            io_enqData_11_isControlFlow,
  input  wire            io_enqData_11_isBranch,
  input  wire            io_enqData_11_isVector,
  input  wire            io_enqData_11_resetsVstart,
  input  wire            io_enqData_11_linkOk,
  input  wire            io_enqData_11_isEcall,
  input  wire            io_enqData_11_isMpause,
  input  wire            io_enqData_11_isTile,
  input  wire            io_enqData_11_isMtypeWrite,

  // enqData_12
  input  wire [31:0]     io_enqData_12_addr,
  input  wire [31:0]     io_enqData_12_inst,
  input  wire [6:0]      io_enqData_12_idx,
  input  wire            io_enqData_12_trap,
  input  wire            io_enqData_12_isControlFlow,
  input  wire            io_enqData_12_isBranch,
  input  wire            io_enqData_12_isVector,
  input  wire            io_enqData_12_resetsVstart,
  input  wire            io_enqData_12_linkOk,
  input  wire            io_enqData_12_isEcall,
  input  wire            io_enqData_12_isMpause,
  input  wire            io_enqData_12_isTile,
  input  wire            io_enqData_12_isMtypeWrite,

  // enqData_13
  input  wire [31:0]     io_enqData_13_addr,
  input  wire [31:0]     io_enqData_13_inst,
  input  wire [6:0]      io_enqData_13_idx,
  input  wire            io_enqData_13_trap,
  input  wire            io_enqData_13_isControlFlow,
  input  wire            io_enqData_13_isBranch,
  input  wire            io_enqData_13_isVector,
  input  wire            io_enqData_13_resetsVstart,
  input  wire            io_enqData_13_linkOk,
  input  wire            io_enqData_13_isEcall,
  input  wire            io_enqData_13_isMpause,
  input  wire            io_enqData_13_isTile,
  input  wire            io_enqData_13_isMtypeWrite,

  // enqData_14
  input  wire [31:0]     io_enqData_14_addr,
  input  wire [31:0]     io_enqData_14_inst,
  input  wire [6:0]      io_enqData_14_idx,
  input  wire            io_enqData_14_trap,
  input  wire            io_enqData_14_isControlFlow,
  input  wire            io_enqData_14_isBranch,
  input  wire            io_enqData_14_isVector,
  input  wire            io_enqData_14_resetsVstart,
  input  wire            io_enqData_14_linkOk,
  input  wire            io_enqData_14_isEcall,
  input  wire            io_enqData_14_isMpause,
  input  wire            io_enqData_14_isTile,
  input  wire            io_enqData_14_isMtypeWrite,

  // enqData_15
  input  wire [31:0]     io_enqData_15_addr,
  input  wire [31:0]     io_enqData_15_inst,
  input  wire [6:0]      io_enqData_15_idx,
  input  wire            io_enqData_15_trap,
  input  wire            io_enqData_15_isControlFlow,
  input  wire            io_enqData_15_isBranch,
  input  wire            io_enqData_15_isVector,
  input  wire            io_enqData_15_resetsVstart,
  input  wire            io_enqData_15_linkOk,
  input  wire            io_enqData_15_isEcall,
  input  wire            io_enqData_15_isMpause,
  input  wire            io_enqData_15_isTile,
  input  wire            io_enqData_15_isMtypeWrite,
  output wire [4:0]      io_nEnqueued,
  output wire [4:0]      io_nSpace,

  // dataOut_0
  output wire [31:0]     io_dataOut_0_addr,
  output wire [31:0]     io_dataOut_0_inst,
  output wire [6:0]      io_dataOut_0_idx,
  output wire            io_dataOut_0_trap,
  output wire            io_dataOut_0_isControlFlow,
  output wire            io_dataOut_0_isBranch,
  output wire            io_dataOut_0_isVector,
  output wire            io_dataOut_0_resetsVstart,
  output wire            io_dataOut_0_linkOk,
  output wire            io_dataOut_0_isEcall,
  output wire            io_dataOut_0_isMpause,
  output wire            io_dataOut_0_isTile,
  output wire            io_dataOut_0_isMtypeWrite,

  // dataOut_1
  output wire [31:0]     io_dataOut_1_addr,
  output wire [31:0]     io_dataOut_1_inst,
  output wire [6:0]      io_dataOut_1_idx,
  output wire            io_dataOut_1_trap,
  output wire            io_dataOut_1_isControlFlow,
  output wire            io_dataOut_1_isBranch,
  output wire            io_dataOut_1_isVector,
  output wire            io_dataOut_1_resetsVstart,
  output wire            io_dataOut_1_linkOk,
  output wire            io_dataOut_1_isEcall,
  output wire            io_dataOut_1_isMpause,
  output wire            io_dataOut_1_isTile,
  output wire            io_dataOut_1_isMtypeWrite,

  // dataOut_2
  output wire [31:0]     io_dataOut_2_addr,
  output wire [31:0]     io_dataOut_2_inst,
  output wire [6:0]      io_dataOut_2_idx,
  output wire            io_dataOut_2_trap,
  output wire            io_dataOut_2_isControlFlow,
  output wire            io_dataOut_2_isBranch,
  output wire            io_dataOut_2_isVector,
  output wire            io_dataOut_2_resetsVstart,
  output wire            io_dataOut_2_linkOk,
  output wire            io_dataOut_2_isEcall,
  output wire            io_dataOut_2_isMpause,
  output wire            io_dataOut_2_isTile,
  output wire            io_dataOut_2_isMtypeWrite,

  // dataOut_3
  output wire [31:0]     io_dataOut_3_addr,
  output wire [31:0]     io_dataOut_3_inst,
  output wire [6:0]      io_dataOut_3_idx,
  output wire            io_dataOut_3_trap,
  output wire            io_dataOut_3_isControlFlow,
  output wire            io_dataOut_3_isBranch,
  output wire            io_dataOut_3_isVector,
  output wire            io_dataOut_3_resetsVstart,
  output wire            io_dataOut_3_linkOk,
  output wire            io_dataOut_3_isEcall,
  output wire            io_dataOut_3_isMpause,
  output wire            io_dataOut_3_isTile,
  output wire            io_dataOut_3_isMtypeWrite,

  // dataOut_4
  output wire [31:0]     io_dataOut_4_addr,
  output wire [31:0]     io_dataOut_4_inst,
  output wire [6:0]      io_dataOut_4_idx,
  output wire            io_dataOut_4_trap,
  output wire            io_dataOut_4_isControlFlow,
  output wire            io_dataOut_4_isBranch,
  output wire            io_dataOut_4_isVector,
  output wire            io_dataOut_4_resetsVstart,
  output wire            io_dataOut_4_linkOk,
  output wire            io_dataOut_4_isEcall,
  output wire            io_dataOut_4_isMpause,
  output wire            io_dataOut_4_isTile,
  output wire            io_dataOut_4_isMtypeWrite,

  // dataOut_5
  output wire [31:0]     io_dataOut_5_addr,
  output wire [31:0]     io_dataOut_5_inst,
  output wire [6:0]      io_dataOut_5_idx,
  output wire            io_dataOut_5_trap,
  output wire            io_dataOut_5_isControlFlow,
  output wire            io_dataOut_5_isBranch,
  output wire            io_dataOut_5_isVector,
  output wire            io_dataOut_5_resetsVstart,
  output wire            io_dataOut_5_linkOk,
  output wire            io_dataOut_5_isEcall,
  output wire            io_dataOut_5_isMpause,
  output wire            io_dataOut_5_isTile,
  output wire            io_dataOut_5_isMtypeWrite,

  // dataOut_6
  output wire [31:0]     io_dataOut_6_addr,
  output wire [31:0]     io_dataOut_6_inst,
  output wire [6:0]      io_dataOut_6_idx,
  output wire            io_dataOut_6_trap,
  output wire            io_dataOut_6_isControlFlow,
  output wire            io_dataOut_6_isBranch,
  output wire            io_dataOut_6_isVector,
  output wire            io_dataOut_6_resetsVstart,
  output wire            io_dataOut_6_linkOk,
  output wire            io_dataOut_6_isEcall,
  output wire            io_dataOut_6_isMpause,
  output wire            io_dataOut_6_isTile,
  output wire            io_dataOut_6_isMtypeWrite,

  // dataOut_7
  output wire [31:0]     io_dataOut_7_addr,
  output wire [31:0]     io_dataOut_7_inst,
  output wire [6:0]      io_dataOut_7_idx,
  output wire            io_dataOut_7_trap,
  output wire            io_dataOut_7_isControlFlow,
  output wire            io_dataOut_7_isBranch,
  output wire            io_dataOut_7_isVector,
  output wire            io_dataOut_7_resetsVstart,
  output wire            io_dataOut_7_linkOk,
  output wire            io_dataOut_7_isEcall,
  output wire            io_dataOut_7_isMpause,
  output wire            io_dataOut_7_isTile,
  output wire            io_dataOut_7_isMtypeWrite,

  // dataOut_8
  output wire [31:0]     io_dataOut_8_addr,
  output wire [31:0]     io_dataOut_8_inst,
  output wire [6:0]      io_dataOut_8_idx,
  output wire            io_dataOut_8_trap,
  output wire            io_dataOut_8_isControlFlow,
  output wire            io_dataOut_8_isBranch,
  output wire            io_dataOut_8_isVector,
  output wire            io_dataOut_8_resetsVstart,
  output wire            io_dataOut_8_linkOk,
  output wire            io_dataOut_8_isEcall,
  output wire            io_dataOut_8_isMpause,
  output wire            io_dataOut_8_isTile,
  output wire            io_dataOut_8_isMtypeWrite,

  // dataOut_9
  output wire [31:0]     io_dataOut_9_addr,
  output wire [31:0]     io_dataOut_9_inst,
  output wire [6:0]      io_dataOut_9_idx,
  output wire            io_dataOut_9_trap,
  output wire            io_dataOut_9_isControlFlow,
  output wire            io_dataOut_9_isBranch,
  output wire            io_dataOut_9_isVector,
  output wire            io_dataOut_9_resetsVstart,
  output wire            io_dataOut_9_linkOk,
  output wire            io_dataOut_9_isEcall,
  output wire            io_dataOut_9_isMpause,
  output wire            io_dataOut_9_isTile,
  output wire            io_dataOut_9_isMtypeWrite,

  // dataOut_10
  output wire [31:0]     io_dataOut_10_addr,
  output wire [31:0]     io_dataOut_10_inst,
  output wire [6:0]      io_dataOut_10_idx,
  output wire            io_dataOut_10_trap,
  output wire            io_dataOut_10_isControlFlow,
  output wire            io_dataOut_10_isBranch,
  output wire            io_dataOut_10_isVector,
  output wire            io_dataOut_10_resetsVstart,
  output wire            io_dataOut_10_linkOk,
  output wire            io_dataOut_10_isEcall,
  output wire            io_dataOut_10_isMpause,
  output wire            io_dataOut_10_isTile,
  output wire            io_dataOut_10_isMtypeWrite,

  // dataOut_11
  output wire [31:0]     io_dataOut_11_addr,
  output wire [31:0]     io_dataOut_11_inst,
  output wire [6:0]      io_dataOut_11_idx,
  output wire            io_dataOut_11_trap,
  output wire            io_dataOut_11_isControlFlow,
  output wire            io_dataOut_11_isBranch,
  output wire            io_dataOut_11_isVector,
  output wire            io_dataOut_11_resetsVstart,
  output wire            io_dataOut_11_linkOk,
  output wire            io_dataOut_11_isEcall,
  output wire            io_dataOut_11_isMpause,
  output wire            io_dataOut_11_isTile,
  output wire            io_dataOut_11_isMtypeWrite,

  // dataOut_12
  output wire [31:0]     io_dataOut_12_addr,
  output wire [31:0]     io_dataOut_12_inst,
  output wire [6:0]      io_dataOut_12_idx,
  output wire            io_dataOut_12_trap,
  output wire            io_dataOut_12_isControlFlow,
  output wire            io_dataOut_12_isBranch,
  output wire            io_dataOut_12_isVector,
  output wire            io_dataOut_12_resetsVstart,
  output wire            io_dataOut_12_linkOk,
  output wire            io_dataOut_12_isEcall,
  output wire            io_dataOut_12_isMpause,
  output wire            io_dataOut_12_isTile,
  output wire            io_dataOut_12_isMtypeWrite,

  // dataOut_13
  output wire [31:0]     io_dataOut_13_addr,
  output wire [31:0]     io_dataOut_13_inst,
  output wire [6:0]      io_dataOut_13_idx,
  output wire            io_dataOut_13_trap,
  output wire            io_dataOut_13_isControlFlow,
  output wire            io_dataOut_13_isBranch,
  output wire            io_dataOut_13_isVector,
  output wire            io_dataOut_13_resetsVstart,
  output wire            io_dataOut_13_linkOk,
  output wire            io_dataOut_13_isEcall,
  output wire            io_dataOut_13_isMpause,
  output wire            io_dataOut_13_isTile,
  output wire            io_dataOut_13_isMtypeWrite,

  // dataOut_14
  output wire [31:0]     io_dataOut_14_addr,
  output wire [31:0]     io_dataOut_14_inst,
  output wire [6:0]      io_dataOut_14_idx,
  output wire            io_dataOut_14_trap,
  output wire            io_dataOut_14_isControlFlow,
  output wire            io_dataOut_14_isBranch,
  output wire            io_dataOut_14_isVector,
  output wire            io_dataOut_14_resetsVstart,
  output wire            io_dataOut_14_linkOk,
  output wire            io_dataOut_14_isEcall,
  output wire            io_dataOut_14_isMpause,
  output wire            io_dataOut_14_isTile,
  output wire            io_dataOut_14_isMtypeWrite,

  // dataOut_15
  output wire [31:0]     io_dataOut_15_addr,
  output wire [31:0]     io_dataOut_15_inst,
  output wire [6:0]      io_dataOut_15_idx,
  output wire            io_dataOut_15_trap,
  output wire            io_dataOut_15_isControlFlow,
  output wire            io_dataOut_15_isBranch,
  output wire            io_dataOut_15_isVector,
  output wire            io_dataOut_15_resetsVstart,
  output wire            io_dataOut_15_linkOk,
  output wire            io_dataOut_15_isEcall,
  output wire            io_dataOut_15_isMpause,
  output wire            io_dataOut_15_isTile,
  output wire            io_dataOut_15_isMtypeWrite,
  input  wire [4:0]      io_deqReady,
  input  wire            io_flush
);

  // ① 占用数比指针宽一位，以区分满和空。指针自然溢出完成回绕。
  localparam DEPTH = 16;
  localparam WIDTH = 81;
  reg [3:0] head, tail;
  reg [4:0] used;
  assign io_nEnqueued = used;
  assign io_nSpace = 5'd16 - used;

  always @(posedge clock or posedge reset) begin
    if (reset) head <= 0;
    else head <= io_flush ? 0 : head + io_deqReady;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) tail <= 0;
    else tail <= io_flush ? 0 : tail + io_enqValid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) used <= 0;
    else used <= io_flush ? 0 : used + io_enqValid - io_deqReady;
  end

  // ② 每条记录一次打包，同一个槽内的所有字段一起更新。
  wire [WIDTH-1:0] incoming [0:15];
  assign incoming[0] = {
      io_enqData_0_addr,
      io_enqData_0_inst,
      io_enqData_0_idx,
      io_enqData_0_trap,
      io_enqData_0_isControlFlow,
      io_enqData_0_isBranch,
      io_enqData_0_isVector,
      io_enqData_0_resetsVstart,
      io_enqData_0_linkOk,
      io_enqData_0_isEcall,
      io_enqData_0_isMpause,
      io_enqData_0_isTile,
      io_enqData_0_isMtypeWrite
  };
  assign incoming[1] = {
      io_enqData_1_addr,
      io_enqData_1_inst,
      io_enqData_1_idx,
      io_enqData_1_trap,
      io_enqData_1_isControlFlow,
      io_enqData_1_isBranch,
      io_enqData_1_isVector,
      io_enqData_1_resetsVstart,
      io_enqData_1_linkOk,
      io_enqData_1_isEcall,
      io_enqData_1_isMpause,
      io_enqData_1_isTile,
      io_enqData_1_isMtypeWrite
  };
  assign incoming[2] = {
      io_enqData_2_addr,
      io_enqData_2_inst,
      io_enqData_2_idx,
      io_enqData_2_trap,
      io_enqData_2_isControlFlow,
      io_enqData_2_isBranch,
      io_enqData_2_isVector,
      io_enqData_2_resetsVstart,
      io_enqData_2_linkOk,
      io_enqData_2_isEcall,
      io_enqData_2_isMpause,
      io_enqData_2_isTile,
      io_enqData_2_isMtypeWrite
  };
  assign incoming[3] = {
      io_enqData_3_addr,
      io_enqData_3_inst,
      io_enqData_3_idx,
      io_enqData_3_trap,
      io_enqData_3_isControlFlow,
      io_enqData_3_isBranch,
      io_enqData_3_isVector,
      io_enqData_3_resetsVstart,
      io_enqData_3_linkOk,
      io_enqData_3_isEcall,
      io_enqData_3_isMpause,
      io_enqData_3_isTile,
      io_enqData_3_isMtypeWrite
  };
  assign incoming[4] = {
      io_enqData_4_addr,
      io_enqData_4_inst,
      io_enqData_4_idx,
      io_enqData_4_trap,
      io_enqData_4_isControlFlow,
      io_enqData_4_isBranch,
      io_enqData_4_isVector,
      io_enqData_4_resetsVstart,
      io_enqData_4_linkOk,
      io_enqData_4_isEcall,
      io_enqData_4_isMpause,
      io_enqData_4_isTile,
      io_enqData_4_isMtypeWrite
  };
  assign incoming[5] = {
      io_enqData_5_addr,
      io_enqData_5_inst,
      io_enqData_5_idx,
      io_enqData_5_trap,
      io_enqData_5_isControlFlow,
      io_enqData_5_isBranch,
      io_enqData_5_isVector,
      io_enqData_5_resetsVstart,
      io_enqData_5_linkOk,
      io_enqData_5_isEcall,
      io_enqData_5_isMpause,
      io_enqData_5_isTile,
      io_enqData_5_isMtypeWrite
  };
  assign incoming[6] = {
      io_enqData_6_addr,
      io_enqData_6_inst,
      io_enqData_6_idx,
      io_enqData_6_trap,
      io_enqData_6_isControlFlow,
      io_enqData_6_isBranch,
      io_enqData_6_isVector,
      io_enqData_6_resetsVstart,
      io_enqData_6_linkOk,
      io_enqData_6_isEcall,
      io_enqData_6_isMpause,
      io_enqData_6_isTile,
      io_enqData_6_isMtypeWrite
  };
  assign incoming[7] = {
      io_enqData_7_addr,
      io_enqData_7_inst,
      io_enqData_7_idx,
      io_enqData_7_trap,
      io_enqData_7_isControlFlow,
      io_enqData_7_isBranch,
      io_enqData_7_isVector,
      io_enqData_7_resetsVstart,
      io_enqData_7_linkOk,
      io_enqData_7_isEcall,
      io_enqData_7_isMpause,
      io_enqData_7_isTile,
      io_enqData_7_isMtypeWrite
  };
  assign incoming[8] = {
      io_enqData_8_addr,
      io_enqData_8_inst,
      io_enqData_8_idx,
      io_enqData_8_trap,
      io_enqData_8_isControlFlow,
      io_enqData_8_isBranch,
      io_enqData_8_isVector,
      io_enqData_8_resetsVstart,
      io_enqData_8_linkOk,
      io_enqData_8_isEcall,
      io_enqData_8_isMpause,
      io_enqData_8_isTile,
      io_enqData_8_isMtypeWrite
  };
  assign incoming[9] = {
      io_enqData_9_addr,
      io_enqData_9_inst,
      io_enqData_9_idx,
      io_enqData_9_trap,
      io_enqData_9_isControlFlow,
      io_enqData_9_isBranch,
      io_enqData_9_isVector,
      io_enqData_9_resetsVstart,
      io_enqData_9_linkOk,
      io_enqData_9_isEcall,
      io_enqData_9_isMpause,
      io_enqData_9_isTile,
      io_enqData_9_isMtypeWrite
  };
  assign incoming[10] = {
      io_enqData_10_addr,
      io_enqData_10_inst,
      io_enqData_10_idx,
      io_enqData_10_trap,
      io_enqData_10_isControlFlow,
      io_enqData_10_isBranch,
      io_enqData_10_isVector,
      io_enqData_10_resetsVstart,
      io_enqData_10_linkOk,
      io_enqData_10_isEcall,
      io_enqData_10_isMpause,
      io_enqData_10_isTile,
      io_enqData_10_isMtypeWrite
  };
  assign incoming[11] = {
      io_enqData_11_addr,
      io_enqData_11_inst,
      io_enqData_11_idx,
      io_enqData_11_trap,
      io_enqData_11_isControlFlow,
      io_enqData_11_isBranch,
      io_enqData_11_isVector,
      io_enqData_11_resetsVstart,
      io_enqData_11_linkOk,
      io_enqData_11_isEcall,
      io_enqData_11_isMpause,
      io_enqData_11_isTile,
      io_enqData_11_isMtypeWrite
  };
  assign incoming[12] = {
      io_enqData_12_addr,
      io_enqData_12_inst,
      io_enqData_12_idx,
      io_enqData_12_trap,
      io_enqData_12_isControlFlow,
      io_enqData_12_isBranch,
      io_enqData_12_isVector,
      io_enqData_12_resetsVstart,
      io_enqData_12_linkOk,
      io_enqData_12_isEcall,
      io_enqData_12_isMpause,
      io_enqData_12_isTile,
      io_enqData_12_isMtypeWrite
  };
  assign incoming[13] = {
      io_enqData_13_addr,
      io_enqData_13_inst,
      io_enqData_13_idx,
      io_enqData_13_trap,
      io_enqData_13_isControlFlow,
      io_enqData_13_isBranch,
      io_enqData_13_isVector,
      io_enqData_13_resetsVstart,
      io_enqData_13_linkOk,
      io_enqData_13_isEcall,
      io_enqData_13_isMpause,
      io_enqData_13_isTile,
      io_enqData_13_isMtypeWrite
  };
  assign incoming[14] = {
      io_enqData_14_addr,
      io_enqData_14_inst,
      io_enqData_14_idx,
      io_enqData_14_trap,
      io_enqData_14_isControlFlow,
      io_enqData_14_isBranch,
      io_enqData_14_isVector,
      io_enqData_14_resetsVstart,
      io_enqData_14_linkOk,
      io_enqData_14_isEcall,
      io_enqData_14_isMpause,
      io_enqData_14_isTile,
      io_enqData_14_isMtypeWrite
  };
  assign incoming[15] = {
      io_enqData_15_addr,
      io_enqData_15_inst,
      io_enqData_15_idx,
      io_enqData_15_trap,
      io_enqData_15_isControlFlow,
      io_enqData_15_isBranch,
      io_enqData_15_isVector,
      io_enqData_15_resetsVstart,
      io_enqData_15_linkOk,
      io_enqData_15_isEcall,
      io_enqData_15_isMpause,
      io_enqData_15_isTile,
      io_enqData_15_isMtypeWrite
  };

  // ③ 槽号减尾指针得到输入通道号。只有前 enqValid 个通道有数据。
  // flush 清空逻辑占用数，物理槽保留原写入时序。
  reg [WIDTH-1:0] slot [0:DEPTH-1];
  genvar s;
  generate
    for (s=0; s<DEPTH; s=s+1) begin : write_slot
      wire [3:0] lane = s - tail;
      always @(posedge clock or posedge reset) begin
        if (reset) slot[s] <= 0;
        else if (lane < 16 && lane < io_enqValid)
          slot[s] <= incoming[lane];
      end
    end
  endgenerate

  // ④ 组合读窗口。第 0 路是最老记录，由上层根据 used 判断有效范围。
  wire [3:0] read_0 = head + 4'd0;
  assign {
      io_dataOut_0_addr,
      io_dataOut_0_inst,
      io_dataOut_0_idx,
      io_dataOut_0_trap,
      io_dataOut_0_isControlFlow,
      io_dataOut_0_isBranch,
      io_dataOut_0_isVector,
      io_dataOut_0_resetsVstart,
      io_dataOut_0_linkOk,
      io_dataOut_0_isEcall,
      io_dataOut_0_isMpause,
      io_dataOut_0_isTile,
      io_dataOut_0_isMtypeWrite
  } = slot[read_0];
  wire [3:0] read_1 = head + 4'd1;
  assign {
      io_dataOut_1_addr,
      io_dataOut_1_inst,
      io_dataOut_1_idx,
      io_dataOut_1_trap,
      io_dataOut_1_isControlFlow,
      io_dataOut_1_isBranch,
      io_dataOut_1_isVector,
      io_dataOut_1_resetsVstart,
      io_dataOut_1_linkOk,
      io_dataOut_1_isEcall,
      io_dataOut_1_isMpause,
      io_dataOut_1_isTile,
      io_dataOut_1_isMtypeWrite
  } = slot[read_1];
  wire [3:0] read_2 = head + 4'd2;
  assign {
      io_dataOut_2_addr,
      io_dataOut_2_inst,
      io_dataOut_2_idx,
      io_dataOut_2_trap,
      io_dataOut_2_isControlFlow,
      io_dataOut_2_isBranch,
      io_dataOut_2_isVector,
      io_dataOut_2_resetsVstart,
      io_dataOut_2_linkOk,
      io_dataOut_2_isEcall,
      io_dataOut_2_isMpause,
      io_dataOut_2_isTile,
      io_dataOut_2_isMtypeWrite
  } = slot[read_2];
  wire [3:0] read_3 = head + 4'd3;
  assign {
      io_dataOut_3_addr,
      io_dataOut_3_inst,
      io_dataOut_3_idx,
      io_dataOut_3_trap,
      io_dataOut_3_isControlFlow,
      io_dataOut_3_isBranch,
      io_dataOut_3_isVector,
      io_dataOut_3_resetsVstart,
      io_dataOut_3_linkOk,
      io_dataOut_3_isEcall,
      io_dataOut_3_isMpause,
      io_dataOut_3_isTile,
      io_dataOut_3_isMtypeWrite
  } = slot[read_3];
  wire [3:0] read_4 = head + 4'd4;
  assign {
      io_dataOut_4_addr,
      io_dataOut_4_inst,
      io_dataOut_4_idx,
      io_dataOut_4_trap,
      io_dataOut_4_isControlFlow,
      io_dataOut_4_isBranch,
      io_dataOut_4_isVector,
      io_dataOut_4_resetsVstart,
      io_dataOut_4_linkOk,
      io_dataOut_4_isEcall,
      io_dataOut_4_isMpause,
      io_dataOut_4_isTile,
      io_dataOut_4_isMtypeWrite
  } = slot[read_4];
  wire [3:0] read_5 = head + 4'd5;
  assign {
      io_dataOut_5_addr,
      io_dataOut_5_inst,
      io_dataOut_5_idx,
      io_dataOut_5_trap,
      io_dataOut_5_isControlFlow,
      io_dataOut_5_isBranch,
      io_dataOut_5_isVector,
      io_dataOut_5_resetsVstart,
      io_dataOut_5_linkOk,
      io_dataOut_5_isEcall,
      io_dataOut_5_isMpause,
      io_dataOut_5_isTile,
      io_dataOut_5_isMtypeWrite
  } = slot[read_5];
  wire [3:0] read_6 = head + 4'd6;
  assign {
      io_dataOut_6_addr,
      io_dataOut_6_inst,
      io_dataOut_6_idx,
      io_dataOut_6_trap,
      io_dataOut_6_isControlFlow,
      io_dataOut_6_isBranch,
      io_dataOut_6_isVector,
      io_dataOut_6_resetsVstart,
      io_dataOut_6_linkOk,
      io_dataOut_6_isEcall,
      io_dataOut_6_isMpause,
      io_dataOut_6_isTile,
      io_dataOut_6_isMtypeWrite
  } = slot[read_6];
  wire [3:0] read_7 = head + 4'd7;
  assign {
      io_dataOut_7_addr,
      io_dataOut_7_inst,
      io_dataOut_7_idx,
      io_dataOut_7_trap,
      io_dataOut_7_isControlFlow,
      io_dataOut_7_isBranch,
      io_dataOut_7_isVector,
      io_dataOut_7_resetsVstart,
      io_dataOut_7_linkOk,
      io_dataOut_7_isEcall,
      io_dataOut_7_isMpause,
      io_dataOut_7_isTile,
      io_dataOut_7_isMtypeWrite
  } = slot[read_7];
  wire [3:0] read_8 = head + 4'd8;
  assign {
      io_dataOut_8_addr,
      io_dataOut_8_inst,
      io_dataOut_8_idx,
      io_dataOut_8_trap,
      io_dataOut_8_isControlFlow,
      io_dataOut_8_isBranch,
      io_dataOut_8_isVector,
      io_dataOut_8_resetsVstart,
      io_dataOut_8_linkOk,
      io_dataOut_8_isEcall,
      io_dataOut_8_isMpause,
      io_dataOut_8_isTile,
      io_dataOut_8_isMtypeWrite
  } = slot[read_8];
  wire [3:0] read_9 = head + 4'd9;
  assign {
      io_dataOut_9_addr,
      io_dataOut_9_inst,
      io_dataOut_9_idx,
      io_dataOut_9_trap,
      io_dataOut_9_isControlFlow,
      io_dataOut_9_isBranch,
      io_dataOut_9_isVector,
      io_dataOut_9_resetsVstart,
      io_dataOut_9_linkOk,
      io_dataOut_9_isEcall,
      io_dataOut_9_isMpause,
      io_dataOut_9_isTile,
      io_dataOut_9_isMtypeWrite
  } = slot[read_9];
  wire [3:0] read_10 = head + 4'd10;
  assign {
      io_dataOut_10_addr,
      io_dataOut_10_inst,
      io_dataOut_10_idx,
      io_dataOut_10_trap,
      io_dataOut_10_isControlFlow,
      io_dataOut_10_isBranch,
      io_dataOut_10_isVector,
      io_dataOut_10_resetsVstart,
      io_dataOut_10_linkOk,
      io_dataOut_10_isEcall,
      io_dataOut_10_isMpause,
      io_dataOut_10_isTile,
      io_dataOut_10_isMtypeWrite
  } = slot[read_10];
  wire [3:0] read_11 = head + 4'd11;
  assign {
      io_dataOut_11_addr,
      io_dataOut_11_inst,
      io_dataOut_11_idx,
      io_dataOut_11_trap,
      io_dataOut_11_isControlFlow,
      io_dataOut_11_isBranch,
      io_dataOut_11_isVector,
      io_dataOut_11_resetsVstart,
      io_dataOut_11_linkOk,
      io_dataOut_11_isEcall,
      io_dataOut_11_isMpause,
      io_dataOut_11_isTile,
      io_dataOut_11_isMtypeWrite
  } = slot[read_11];
  wire [3:0] read_12 = head + 4'd12;
  assign {
      io_dataOut_12_addr,
      io_dataOut_12_inst,
      io_dataOut_12_idx,
      io_dataOut_12_trap,
      io_dataOut_12_isControlFlow,
      io_dataOut_12_isBranch,
      io_dataOut_12_isVector,
      io_dataOut_12_resetsVstart,
      io_dataOut_12_linkOk,
      io_dataOut_12_isEcall,
      io_dataOut_12_isMpause,
      io_dataOut_12_isTile,
      io_dataOut_12_isMtypeWrite
  } = slot[read_12];
  wire [3:0] read_13 = head + 4'd13;
  assign {
      io_dataOut_13_addr,
      io_dataOut_13_inst,
      io_dataOut_13_idx,
      io_dataOut_13_trap,
      io_dataOut_13_isControlFlow,
      io_dataOut_13_isBranch,
      io_dataOut_13_isVector,
      io_dataOut_13_resetsVstart,
      io_dataOut_13_linkOk,
      io_dataOut_13_isEcall,
      io_dataOut_13_isMpause,
      io_dataOut_13_isTile,
      io_dataOut_13_isMtypeWrite
  } = slot[read_13];
  wire [3:0] read_14 = head + 4'd14;
  assign {
      io_dataOut_14_addr,
      io_dataOut_14_inst,
      io_dataOut_14_idx,
      io_dataOut_14_trap,
      io_dataOut_14_isControlFlow,
      io_dataOut_14_isBranch,
      io_dataOut_14_isVector,
      io_dataOut_14_resetsVstart,
      io_dataOut_14_linkOk,
      io_dataOut_14_isEcall,
      io_dataOut_14_isMpause,
      io_dataOut_14_isTile,
      io_dataOut_14_isMtypeWrite
  } = slot[read_14];
  wire [3:0] read_15 = head + 4'd15;
  assign {
      io_dataOut_15_addr,
      io_dataOut_15_inst,
      io_dataOut_15_idx,
      io_dataOut_15_trap,
      io_dataOut_15_isControlFlow,
      io_dataOut_15_isBranch,
      io_dataOut_15_isVector,
      io_dataOut_15_resetsVstart,
      io_dataOut_15_linkOk,
      io_dataOut_15_isEcall,
      io_dataOut_15_isMpause,
      io_dataOut_15_isTile,
      io_dataOut_15_isMtypeWrite
  } = slot[read_15];
endmodule
