// 原始实现  hdl/chisel/src/common/CircularBufferMulti.scala
// CoralNPU M4 | CircularBufferMulti_2 | Chisel
module CircularBufferMulti_2(
  input         clock,
                reset,
  input  [4:0]  io_enqValid,
  input  [31:0] io_enqData_0_addr,
                io_enqData_0_inst,
  input  [6:0]  io_enqData_0_idx,
  input         io_enqData_0_trap,
                io_enqData_0_isControlFlow,
                io_enqData_0_isBranch,
                io_enqData_0_isVector,
                io_enqData_0_resetsVstart,
                io_enqData_0_linkOk,
                io_enqData_0_isEcall,
                io_enqData_0_isMpause,
                io_enqData_0_isTile,
                io_enqData_0_isMtypeWrite,
  input  [31:0] io_enqData_1_addr,
                io_enqData_1_inst,
  input  [6:0]  io_enqData_1_idx,
  input         io_enqData_1_trap,
                io_enqData_1_isControlFlow,
                io_enqData_1_isBranch,
                io_enqData_1_isVector,
                io_enqData_1_resetsVstart,
                io_enqData_1_linkOk,
                io_enqData_1_isEcall,
                io_enqData_1_isMpause,
                io_enqData_1_isTile,
                io_enqData_1_isMtypeWrite,
  input  [31:0] io_enqData_2_addr,
                io_enqData_2_inst,
  input  [6:0]  io_enqData_2_idx,
  input         io_enqData_2_trap,
                io_enqData_2_isControlFlow,
                io_enqData_2_isBranch,
                io_enqData_2_isVector,
                io_enqData_2_resetsVstart,
                io_enqData_2_linkOk,
                io_enqData_2_isEcall,
                io_enqData_2_isMpause,
                io_enqData_2_isTile,
                io_enqData_2_isMtypeWrite,
  input  [31:0] io_enqData_3_addr,
                io_enqData_3_inst,
  input  [6:0]  io_enqData_3_idx,
  input         io_enqData_3_trap,
                io_enqData_3_isControlFlow,
                io_enqData_3_isBranch,
                io_enqData_3_isVector,
                io_enqData_3_resetsVstart,
                io_enqData_3_linkOk,
                io_enqData_3_isEcall,
                io_enqData_3_isMpause,
                io_enqData_3_isTile,
                io_enqData_3_isMtypeWrite,
  input  [31:0] io_enqData_4_addr,
                io_enqData_4_inst,
  input  [6:0]  io_enqData_4_idx,
  input         io_enqData_4_trap,
                io_enqData_4_isControlFlow,
                io_enqData_4_isBranch,
                io_enqData_4_isVector,
                io_enqData_4_resetsVstart,
                io_enqData_4_linkOk,
                io_enqData_4_isEcall,
                io_enqData_4_isMpause,
                io_enqData_4_isTile,
                io_enqData_4_isMtypeWrite,
  input  [31:0] io_enqData_5_addr,
                io_enqData_5_inst,
  input  [6:0]  io_enqData_5_idx,
  input         io_enqData_5_trap,
                io_enqData_5_isControlFlow,
                io_enqData_5_isBranch,
                io_enqData_5_isVector,
                io_enqData_5_resetsVstart,
                io_enqData_5_linkOk,
                io_enqData_5_isEcall,
                io_enqData_5_isMpause,
                io_enqData_5_isTile,
                io_enqData_5_isMtypeWrite,
  input  [31:0] io_enqData_6_addr,
                io_enqData_6_inst,
  input  [6:0]  io_enqData_6_idx,
  input         io_enqData_6_trap,
                io_enqData_6_isControlFlow,
                io_enqData_6_isBranch,
                io_enqData_6_isVector,
                io_enqData_6_resetsVstart,
                io_enqData_6_linkOk,
                io_enqData_6_isEcall,
                io_enqData_6_isMpause,
                io_enqData_6_isTile,
                io_enqData_6_isMtypeWrite,
  input  [31:0] io_enqData_7_addr,
                io_enqData_7_inst,
  input  [6:0]  io_enqData_7_idx,
  input         io_enqData_7_trap,
                io_enqData_7_isControlFlow,
                io_enqData_7_isBranch,
                io_enqData_7_isVector,
                io_enqData_7_resetsVstart,
                io_enqData_7_linkOk,
                io_enqData_7_isEcall,
                io_enqData_7_isMpause,
                io_enqData_7_isTile,
                io_enqData_7_isMtypeWrite,
  input  [31:0] io_enqData_8_addr,
                io_enqData_8_inst,
  input  [6:0]  io_enqData_8_idx,
  input         io_enqData_8_trap,
                io_enqData_8_isControlFlow,
                io_enqData_8_isBranch,
                io_enqData_8_isVector,
                io_enqData_8_resetsVstart,
                io_enqData_8_linkOk,
                io_enqData_8_isEcall,
                io_enqData_8_isMpause,
                io_enqData_8_isTile,
                io_enqData_8_isMtypeWrite,
  input  [31:0] io_enqData_9_addr,
                io_enqData_9_inst,
  input  [6:0]  io_enqData_9_idx,
  input         io_enqData_9_trap,
                io_enqData_9_isControlFlow,
                io_enqData_9_isBranch,
                io_enqData_9_isVector,
                io_enqData_9_resetsVstart,
                io_enqData_9_linkOk,
                io_enqData_9_isEcall,
                io_enqData_9_isMpause,
                io_enqData_9_isTile,
                io_enqData_9_isMtypeWrite,
  input  [31:0] io_enqData_10_addr,
                io_enqData_10_inst,
  input  [6:0]  io_enqData_10_idx,
  input         io_enqData_10_trap,
                io_enqData_10_isControlFlow,
                io_enqData_10_isBranch,
                io_enqData_10_isVector,
                io_enqData_10_resetsVstart,
                io_enqData_10_linkOk,
                io_enqData_10_isEcall,
                io_enqData_10_isMpause,
                io_enqData_10_isTile,
                io_enqData_10_isMtypeWrite,
  input  [31:0] io_enqData_11_addr,
                io_enqData_11_inst,
  input  [6:0]  io_enqData_11_idx,
  input         io_enqData_11_trap,
                io_enqData_11_isControlFlow,
                io_enqData_11_isBranch,
                io_enqData_11_isVector,
                io_enqData_11_resetsVstart,
                io_enqData_11_linkOk,
                io_enqData_11_isEcall,
                io_enqData_11_isMpause,
                io_enqData_11_isTile,
                io_enqData_11_isMtypeWrite,
  input  [31:0] io_enqData_12_addr,
                io_enqData_12_inst,
  input  [6:0]  io_enqData_12_idx,
  input         io_enqData_12_trap,
                io_enqData_12_isControlFlow,
                io_enqData_12_isBranch,
                io_enqData_12_isVector,
                io_enqData_12_resetsVstart,
                io_enqData_12_linkOk,
                io_enqData_12_isEcall,
                io_enqData_12_isMpause,
                io_enqData_12_isTile,
                io_enqData_12_isMtypeWrite,
  input  [31:0] io_enqData_13_addr,
                io_enqData_13_inst,
  input  [6:0]  io_enqData_13_idx,
  input         io_enqData_13_trap,
                io_enqData_13_isControlFlow,
                io_enqData_13_isBranch,
                io_enqData_13_isVector,
                io_enqData_13_resetsVstart,
                io_enqData_13_linkOk,
                io_enqData_13_isEcall,
                io_enqData_13_isMpause,
                io_enqData_13_isTile,
                io_enqData_13_isMtypeWrite,
  input  [31:0] io_enqData_14_addr,
                io_enqData_14_inst,
  input  [6:0]  io_enqData_14_idx,
  input         io_enqData_14_trap,
                io_enqData_14_isControlFlow,
                io_enqData_14_isBranch,
                io_enqData_14_isVector,
                io_enqData_14_resetsVstart,
                io_enqData_14_linkOk,
                io_enqData_14_isEcall,
                io_enqData_14_isMpause,
                io_enqData_14_isTile,
                io_enqData_14_isMtypeWrite,
  input  [31:0] io_enqData_15_addr,
                io_enqData_15_inst,
  input  [6:0]  io_enqData_15_idx,
  input         io_enqData_15_trap,
                io_enqData_15_isControlFlow,
                io_enqData_15_isBranch,
                io_enqData_15_isVector,
                io_enqData_15_resetsVstart,
                io_enqData_15_linkOk,
                io_enqData_15_isEcall,
                io_enqData_15_isMpause,
                io_enqData_15_isTile,
                io_enqData_15_isMtypeWrite,
  output [4:0]  io_nEnqueued,
                io_nSpace,
  output [31:0] io_dataOut_0_addr,
                io_dataOut_0_inst,
  output [6:0]  io_dataOut_0_idx,
  output        io_dataOut_0_trap,
                io_dataOut_0_isControlFlow,
                io_dataOut_0_isBranch,
                io_dataOut_0_isVector,
                io_dataOut_0_resetsVstart,
                io_dataOut_0_linkOk,
                io_dataOut_0_isEcall,
                io_dataOut_0_isMpause,
                io_dataOut_0_isTile,
                io_dataOut_0_isMtypeWrite,
  output [31:0] io_dataOut_1_addr,
                io_dataOut_1_inst,
  output [6:0]  io_dataOut_1_idx,
  output        io_dataOut_1_trap,
                io_dataOut_1_isControlFlow,
                io_dataOut_1_isBranch,
                io_dataOut_1_isVector,
                io_dataOut_1_resetsVstart,
                io_dataOut_1_linkOk,
                io_dataOut_1_isEcall,
                io_dataOut_1_isMpause,
                io_dataOut_1_isTile,
                io_dataOut_1_isMtypeWrite,
  output [31:0] io_dataOut_2_addr,
                io_dataOut_2_inst,
  output [6:0]  io_dataOut_2_idx,
  output        io_dataOut_2_trap,
                io_dataOut_2_isControlFlow,
                io_dataOut_2_isBranch,
                io_dataOut_2_isVector,
                io_dataOut_2_resetsVstart,
                io_dataOut_2_linkOk,
                io_dataOut_2_isEcall,
                io_dataOut_2_isMpause,
                io_dataOut_2_isTile,
                io_dataOut_2_isMtypeWrite,
  output [31:0] io_dataOut_3_addr,
                io_dataOut_3_inst,
  output [6:0]  io_dataOut_3_idx,
  output        io_dataOut_3_trap,
                io_dataOut_3_isControlFlow,
                io_dataOut_3_isBranch,
                io_dataOut_3_isVector,
                io_dataOut_3_resetsVstart,
                io_dataOut_3_linkOk,
                io_dataOut_3_isEcall,
                io_dataOut_3_isMpause,
                io_dataOut_3_isTile,
                io_dataOut_3_isMtypeWrite,
  output [31:0] io_dataOut_4_addr,
                io_dataOut_4_inst,
  output [6:0]  io_dataOut_4_idx,
  output        io_dataOut_4_trap,
                io_dataOut_4_isControlFlow,
                io_dataOut_4_isBranch,
                io_dataOut_4_isVector,
                io_dataOut_4_resetsVstart,
                io_dataOut_4_linkOk,
                io_dataOut_4_isEcall,
                io_dataOut_4_isMpause,
                io_dataOut_4_isTile,
                io_dataOut_4_isMtypeWrite,
  output [31:0] io_dataOut_5_addr,
                io_dataOut_5_inst,
  output [6:0]  io_dataOut_5_idx,
  output        io_dataOut_5_trap,
                io_dataOut_5_isControlFlow,
                io_dataOut_5_isBranch,
                io_dataOut_5_isVector,
                io_dataOut_5_resetsVstart,
                io_dataOut_5_linkOk,
                io_dataOut_5_isEcall,
                io_dataOut_5_isMpause,
                io_dataOut_5_isTile,
                io_dataOut_5_isMtypeWrite,
  output [31:0] io_dataOut_6_addr,
                io_dataOut_6_inst,
  output [6:0]  io_dataOut_6_idx,
  output        io_dataOut_6_trap,
                io_dataOut_6_isControlFlow,
                io_dataOut_6_isBranch,
                io_dataOut_6_isVector,
                io_dataOut_6_resetsVstart,
                io_dataOut_6_linkOk,
                io_dataOut_6_isEcall,
                io_dataOut_6_isMpause,
                io_dataOut_6_isTile,
                io_dataOut_6_isMtypeWrite,
  output [31:0] io_dataOut_7_addr,
                io_dataOut_7_inst,
  output [6:0]  io_dataOut_7_idx,
  output        io_dataOut_7_trap,
                io_dataOut_7_isControlFlow,
                io_dataOut_7_isBranch,
                io_dataOut_7_isVector,
                io_dataOut_7_resetsVstart,
                io_dataOut_7_linkOk,
                io_dataOut_7_isEcall,
                io_dataOut_7_isMpause,
                io_dataOut_7_isTile,
                io_dataOut_7_isMtypeWrite,
  output [31:0] io_dataOut_8_addr,
                io_dataOut_8_inst,
  output [6:0]  io_dataOut_8_idx,
  output        io_dataOut_8_trap,
                io_dataOut_8_isControlFlow,
                io_dataOut_8_isBranch,
                io_dataOut_8_isVector,
                io_dataOut_8_resetsVstart,
                io_dataOut_8_linkOk,
                io_dataOut_8_isEcall,
                io_dataOut_8_isMpause,
                io_dataOut_8_isTile,
                io_dataOut_8_isMtypeWrite,
  output [31:0] io_dataOut_9_addr,
                io_dataOut_9_inst,
  output [6:0]  io_dataOut_9_idx,
  output        io_dataOut_9_trap,
                io_dataOut_9_isControlFlow,
                io_dataOut_9_isBranch,
                io_dataOut_9_isVector,
                io_dataOut_9_resetsVstart,
                io_dataOut_9_linkOk,
                io_dataOut_9_isEcall,
                io_dataOut_9_isMpause,
                io_dataOut_9_isTile,
                io_dataOut_9_isMtypeWrite,
  output [31:0] io_dataOut_10_addr,
                io_dataOut_10_inst,
  output [6:0]  io_dataOut_10_idx,
  output        io_dataOut_10_trap,
                io_dataOut_10_isControlFlow,
                io_dataOut_10_isBranch,
                io_dataOut_10_isVector,
                io_dataOut_10_resetsVstart,
                io_dataOut_10_linkOk,
                io_dataOut_10_isEcall,
                io_dataOut_10_isMpause,
                io_dataOut_10_isTile,
                io_dataOut_10_isMtypeWrite,
  output [31:0] io_dataOut_11_addr,
                io_dataOut_11_inst,
  output [6:0]  io_dataOut_11_idx,
  output        io_dataOut_11_trap,
                io_dataOut_11_isControlFlow,
                io_dataOut_11_isBranch,
                io_dataOut_11_isVector,
                io_dataOut_11_resetsVstart,
                io_dataOut_11_linkOk,
                io_dataOut_11_isEcall,
                io_dataOut_11_isMpause,
                io_dataOut_11_isTile,
                io_dataOut_11_isMtypeWrite,
  output [31:0] io_dataOut_12_addr,
                io_dataOut_12_inst,
  output [6:0]  io_dataOut_12_idx,
  output        io_dataOut_12_trap,
                io_dataOut_12_isControlFlow,
                io_dataOut_12_isBranch,
                io_dataOut_12_isVector,
                io_dataOut_12_resetsVstart,
                io_dataOut_12_linkOk,
                io_dataOut_12_isEcall,
                io_dataOut_12_isMpause,
                io_dataOut_12_isTile,
                io_dataOut_12_isMtypeWrite,
  output [31:0] io_dataOut_13_addr,
                io_dataOut_13_inst,
  output [6:0]  io_dataOut_13_idx,
  output        io_dataOut_13_trap,
                io_dataOut_13_isControlFlow,
                io_dataOut_13_isBranch,
                io_dataOut_13_isVector,
                io_dataOut_13_resetsVstart,
                io_dataOut_13_linkOk,
                io_dataOut_13_isEcall,
                io_dataOut_13_isMpause,
                io_dataOut_13_isTile,
                io_dataOut_13_isMtypeWrite,
  output [31:0] io_dataOut_14_addr,
                io_dataOut_14_inst,
  output [6:0]  io_dataOut_14_idx,
  output        io_dataOut_14_trap,
                io_dataOut_14_isControlFlow,
                io_dataOut_14_isBranch,
                io_dataOut_14_isVector,
                io_dataOut_14_resetsVstart,
                io_dataOut_14_linkOk,
                io_dataOut_14_isEcall,
                io_dataOut_14_isMpause,
                io_dataOut_14_isTile,
                io_dataOut_14_isMtypeWrite,
  output [31:0] io_dataOut_15_addr,
                io_dataOut_15_inst,
  output [6:0]  io_dataOut_15_idx,
  output        io_dataOut_15_trap,
                io_dataOut_15_isControlFlow,
                io_dataOut_15_isBranch,
                io_dataOut_15_isVector,
                io_dataOut_15_resetsVstart,
                io_dataOut_15_linkOk,
                io_dataOut_15_isEcall,
                io_dataOut_15_isMpause,
                io_dataOut_15_isTile,
                io_dataOut_15_isMtypeWrite,
  input  [4:0]  io_deqReady,
  input         io_flush
);

  reg  [31:0] buffer_0_addr;
  reg  [31:0] buffer_0_inst;
  reg  [6:0]  buffer_0_idx;
  reg         buffer_0_trap;
  reg         buffer_0_isControlFlow;
  reg         buffer_0_isBranch;
  reg         buffer_0_isVector;
  reg         buffer_0_resetsVstart;
  reg         buffer_0_linkOk;
  reg         buffer_0_isEcall;
  reg         buffer_0_isMpause;
  reg         buffer_0_isTile;
  reg         buffer_0_isMtypeWrite;
  reg  [31:0] buffer_1_addr;
  reg  [31:0] buffer_1_inst;
  reg  [6:0]  buffer_1_idx;
  reg         buffer_1_trap;
  reg         buffer_1_isControlFlow;
  reg         buffer_1_isBranch;
  reg         buffer_1_isVector;
  reg         buffer_1_resetsVstart;
  reg         buffer_1_linkOk;
  reg         buffer_1_isEcall;
  reg         buffer_1_isMpause;
  reg         buffer_1_isTile;
  reg         buffer_1_isMtypeWrite;
  reg  [31:0] buffer_2_addr;
  reg  [31:0] buffer_2_inst;
  reg  [6:0]  buffer_2_idx;
  reg         buffer_2_trap;
  reg         buffer_2_isControlFlow;
  reg         buffer_2_isBranch;
  reg         buffer_2_isVector;
  reg         buffer_2_resetsVstart;
  reg         buffer_2_linkOk;
  reg         buffer_2_isEcall;
  reg         buffer_2_isMpause;
  reg         buffer_2_isTile;
  reg         buffer_2_isMtypeWrite;
  reg  [31:0] buffer_3_addr;
  reg  [31:0] buffer_3_inst;
  reg  [6:0]  buffer_3_idx;
  reg         buffer_3_trap;
  reg         buffer_3_isControlFlow;
  reg         buffer_3_isBranch;
  reg         buffer_3_isVector;
  reg         buffer_3_resetsVstart;
  reg         buffer_3_linkOk;
  reg         buffer_3_isEcall;
  reg         buffer_3_isMpause;
  reg         buffer_3_isTile;
  reg         buffer_3_isMtypeWrite;
  reg  [31:0] buffer_4_addr;
  reg  [31:0] buffer_4_inst;
  reg  [6:0]  buffer_4_idx;
  reg         buffer_4_trap;
  reg         buffer_4_isControlFlow;
  reg         buffer_4_isBranch;
  reg         buffer_4_isVector;
  reg         buffer_4_resetsVstart;
  reg         buffer_4_linkOk;
  reg         buffer_4_isEcall;
  reg         buffer_4_isMpause;
  reg         buffer_4_isTile;
  reg         buffer_4_isMtypeWrite;
  reg  [31:0] buffer_5_addr;
  reg  [31:0] buffer_5_inst;
  reg  [6:0]  buffer_5_idx;
  reg         buffer_5_trap;
  reg         buffer_5_isControlFlow;
  reg         buffer_5_isBranch;
  reg         buffer_5_isVector;
  reg         buffer_5_resetsVstart;
  reg         buffer_5_linkOk;
  reg         buffer_5_isEcall;
  reg         buffer_5_isMpause;
  reg         buffer_5_isTile;
  reg         buffer_5_isMtypeWrite;
  reg  [31:0] buffer_6_addr;
  reg  [31:0] buffer_6_inst;
  reg  [6:0]  buffer_6_idx;
  reg         buffer_6_trap;
  reg         buffer_6_isControlFlow;
  reg         buffer_6_isBranch;
  reg         buffer_6_isVector;
  reg         buffer_6_resetsVstart;
  reg         buffer_6_linkOk;
  reg         buffer_6_isEcall;
  reg         buffer_6_isMpause;
  reg         buffer_6_isTile;
  reg         buffer_6_isMtypeWrite;
  reg  [31:0] buffer_7_addr;
  reg  [31:0] buffer_7_inst;
  reg  [6:0]  buffer_7_idx;
  reg         buffer_7_trap;
  reg         buffer_7_isControlFlow;
  reg         buffer_7_isBranch;
  reg         buffer_7_isVector;
  reg         buffer_7_resetsVstart;
  reg         buffer_7_linkOk;
  reg         buffer_7_isEcall;
  reg         buffer_7_isMpause;
  reg         buffer_7_isTile;
  reg         buffer_7_isMtypeWrite;
  reg  [31:0] buffer_8_addr;
  reg  [31:0] buffer_8_inst;
  reg  [6:0]  buffer_8_idx;
  reg         buffer_8_trap;
  reg         buffer_8_isControlFlow;
  reg         buffer_8_isBranch;
  reg         buffer_8_isVector;
  reg         buffer_8_resetsVstart;
  reg         buffer_8_linkOk;
  reg         buffer_8_isEcall;
  reg         buffer_8_isMpause;
  reg         buffer_8_isTile;
  reg         buffer_8_isMtypeWrite;
  reg  [31:0] buffer_9_addr;
  reg  [31:0] buffer_9_inst;
  reg  [6:0]  buffer_9_idx;
  reg         buffer_9_trap;
  reg         buffer_9_isControlFlow;
  reg         buffer_9_isBranch;
  reg         buffer_9_isVector;
  reg         buffer_9_resetsVstart;
  reg         buffer_9_linkOk;
  reg         buffer_9_isEcall;
  reg         buffer_9_isMpause;
  reg         buffer_9_isTile;
  reg         buffer_9_isMtypeWrite;
  reg  [31:0] buffer_10_addr;
  reg  [31:0] buffer_10_inst;
  reg  [6:0]  buffer_10_idx;
  reg         buffer_10_trap;
  reg         buffer_10_isControlFlow;
  reg         buffer_10_isBranch;
  reg         buffer_10_isVector;
  reg         buffer_10_resetsVstart;
  reg         buffer_10_linkOk;
  reg         buffer_10_isEcall;
  reg         buffer_10_isMpause;
  reg         buffer_10_isTile;
  reg         buffer_10_isMtypeWrite;
  reg  [31:0] buffer_11_addr;
  reg  [31:0] buffer_11_inst;
  reg  [6:0]  buffer_11_idx;
  reg         buffer_11_trap;
  reg         buffer_11_isControlFlow;
  reg         buffer_11_isBranch;
  reg         buffer_11_isVector;
  reg         buffer_11_resetsVstart;
  reg         buffer_11_linkOk;
  reg         buffer_11_isEcall;
  reg         buffer_11_isMpause;
  reg         buffer_11_isTile;
  reg         buffer_11_isMtypeWrite;
  reg  [31:0] buffer_12_addr;
  reg  [31:0] buffer_12_inst;
  reg  [6:0]  buffer_12_idx;
  reg         buffer_12_trap;
  reg         buffer_12_isControlFlow;
  reg         buffer_12_isBranch;
  reg         buffer_12_isVector;
  reg         buffer_12_resetsVstart;
  reg         buffer_12_linkOk;
  reg         buffer_12_isEcall;
  reg         buffer_12_isMpause;
  reg         buffer_12_isTile;
  reg         buffer_12_isMtypeWrite;
  reg  [31:0] buffer_13_addr;
  reg  [31:0] buffer_13_inst;
  reg  [6:0]  buffer_13_idx;
  reg         buffer_13_trap;
  reg         buffer_13_isControlFlow;
  reg         buffer_13_isBranch;
  reg         buffer_13_isVector;
  reg         buffer_13_resetsVstart;
  reg         buffer_13_linkOk;
  reg         buffer_13_isEcall;
  reg         buffer_13_isMpause;
  reg         buffer_13_isTile;
  reg         buffer_13_isMtypeWrite;
  reg  [31:0] buffer_14_addr;
  reg  [31:0] buffer_14_inst;
  reg  [6:0]  buffer_14_idx;
  reg         buffer_14_trap;
  reg         buffer_14_isControlFlow;
  reg         buffer_14_isBranch;
  reg         buffer_14_isVector;
  reg         buffer_14_resetsVstart;
  reg         buffer_14_linkOk;
  reg         buffer_14_isEcall;
  reg         buffer_14_isMpause;
  reg         buffer_14_isTile;
  reg         buffer_14_isMtypeWrite;
  reg  [31:0] buffer_15_addr;
  reg  [31:0] buffer_15_inst;
  reg  [6:0]  buffer_15_idx;
  reg         buffer_15_trap;
  reg         buffer_15_isControlFlow;
  reg         buffer_15_isBranch;
  reg         buffer_15_isVector;
  reg         buffer_15_resetsVstart;
  reg         buffer_15_linkOk;
  reg         buffer_15_isEcall;
  reg         buffer_15_isMpause;
  reg         buffer_15_isTile;
  reg         buffer_15_isMtypeWrite;
  reg  [3:0]  enqPtr;
  reg  [3:0]  deqPtr;
  reg  [4:0]  nEnqueued;
  wire [31:0] _shifted_T_13_addr = deqPtr[3] ? buffer_12_addr : buffer_4_addr;
  wire [31:0] _shifted_T_13_inst = deqPtr[3] ? buffer_12_inst : buffer_4_inst;
  wire [6:0]  _shifted_T_13_idx = deqPtr[3] ? buffer_12_idx : buffer_4_idx;
  wire        _shifted_T_13_trap = deqPtr[3] ? buffer_12_trap : buffer_4_trap;
  wire        _shifted_T_13_isControlFlow =
    deqPtr[3] ? buffer_12_isControlFlow : buffer_4_isControlFlow;
  wire        _shifted_T_13_isBranch = deqPtr[3] ? buffer_12_isBranch : buffer_4_isBranch;
  wire        _shifted_T_13_isVector = deqPtr[3] ? buffer_12_isVector : buffer_4_isVector;
  wire        _shifted_T_13_resetsVstart =
    deqPtr[3] ? buffer_12_resetsVstart : buffer_4_resetsVstart;
  wire        _shifted_T_13_linkOk = deqPtr[3] ? buffer_12_linkOk : buffer_4_linkOk;
  wire        _shifted_T_13_isEcall = deqPtr[3] ? buffer_12_isEcall : buffer_4_isEcall;
  wire        _shifted_T_13_isMpause = deqPtr[3] ? buffer_12_isMpause : buffer_4_isMpause;
  wire        _shifted_T_13_isTile = deqPtr[3] ? buffer_12_isTile : buffer_4_isTile;
  wire        _shifted_T_13_isMtypeWrite =
    deqPtr[3] ? buffer_12_isMtypeWrite : buffer_4_isMtypeWrite;
  wire [31:0] _shifted_T_16_addr = deqPtr[3] ? buffer_13_addr : buffer_5_addr;
  wire [31:0] _shifted_T_16_inst = deqPtr[3] ? buffer_13_inst : buffer_5_inst;
  wire [6:0]  _shifted_T_16_idx = deqPtr[3] ? buffer_13_idx : buffer_5_idx;
  wire        _shifted_T_16_trap = deqPtr[3] ? buffer_13_trap : buffer_5_trap;
  wire        _shifted_T_16_isControlFlow =
    deqPtr[3] ? buffer_13_isControlFlow : buffer_5_isControlFlow;
  wire        _shifted_T_16_isBranch = deqPtr[3] ? buffer_13_isBranch : buffer_5_isBranch;
  wire        _shifted_T_16_isVector = deqPtr[3] ? buffer_13_isVector : buffer_5_isVector;
  wire        _shifted_T_16_resetsVstart =
    deqPtr[3] ? buffer_13_resetsVstart : buffer_5_resetsVstart;
  wire        _shifted_T_16_linkOk = deqPtr[3] ? buffer_13_linkOk : buffer_5_linkOk;
  wire        _shifted_T_16_isEcall = deqPtr[3] ? buffer_13_isEcall : buffer_5_isEcall;
  wire        _shifted_T_16_isMpause = deqPtr[3] ? buffer_13_isMpause : buffer_5_isMpause;
  wire        _shifted_T_16_isTile = deqPtr[3] ? buffer_13_isTile : buffer_5_isTile;
  wire        _shifted_T_16_isMtypeWrite =
    deqPtr[3] ? buffer_13_isMtypeWrite : buffer_5_isMtypeWrite;
  wire [31:0] _shifted_T_19_addr = deqPtr[3] ? buffer_14_addr : buffer_6_addr;
  wire [31:0] _shifted_T_19_inst = deqPtr[3] ? buffer_14_inst : buffer_6_inst;
  wire [6:0]  _shifted_T_19_idx = deqPtr[3] ? buffer_14_idx : buffer_6_idx;
  wire        _shifted_T_19_trap = deqPtr[3] ? buffer_14_trap : buffer_6_trap;
  wire        _shifted_T_19_isControlFlow =
    deqPtr[3] ? buffer_14_isControlFlow : buffer_6_isControlFlow;
  wire        _shifted_T_19_isBranch = deqPtr[3] ? buffer_14_isBranch : buffer_6_isBranch;
  wire        _shifted_T_19_isVector = deqPtr[3] ? buffer_14_isVector : buffer_6_isVector;
  wire        _shifted_T_19_resetsVstart =
    deqPtr[3] ? buffer_14_resetsVstart : buffer_6_resetsVstart;
  wire        _shifted_T_19_linkOk = deqPtr[3] ? buffer_14_linkOk : buffer_6_linkOk;
  wire        _shifted_T_19_isEcall = deqPtr[3] ? buffer_14_isEcall : buffer_6_isEcall;
  wire        _shifted_T_19_isMpause = deqPtr[3] ? buffer_14_isMpause : buffer_6_isMpause;
  wire        _shifted_T_19_isTile = deqPtr[3] ? buffer_14_isTile : buffer_6_isTile;
  wire        _shifted_T_19_isMtypeWrite =
    deqPtr[3] ? buffer_14_isMtypeWrite : buffer_6_isMtypeWrite;
  wire [31:0] _shifted_T_8_addr =
    deqPtr[2] ? _shifted_T_19_addr : deqPtr[3] ? buffer_10_addr : buffer_2_addr;
  wire [31:0] _shifted_T_8_inst =
    deqPtr[2] ? _shifted_T_19_inst : deqPtr[3] ? buffer_10_inst : buffer_2_inst;
  wire [6:0]  _shifted_T_8_idx =
    deqPtr[2] ? _shifted_T_19_idx : deqPtr[3] ? buffer_10_idx : buffer_2_idx;
  wire        _shifted_T_8_trap =
    deqPtr[2] ? _shifted_T_19_trap : deqPtr[3] ? buffer_10_trap : buffer_2_trap;
  wire        _shifted_T_8_isControlFlow =
    deqPtr[2]
      ? _shifted_T_19_isControlFlow
      : deqPtr[3] ? buffer_10_isControlFlow : buffer_2_isControlFlow;
  wire        _shifted_T_8_isBranch =
    deqPtr[2]
      ? _shifted_T_19_isBranch
      : deqPtr[3] ? buffer_10_isBranch : buffer_2_isBranch;
  wire        _shifted_T_8_isVector =
    deqPtr[2]
      ? _shifted_T_19_isVector
      : deqPtr[3] ? buffer_10_isVector : buffer_2_isVector;
  wire        _shifted_T_8_resetsVstart =
    deqPtr[2]
      ? _shifted_T_19_resetsVstart
      : deqPtr[3] ? buffer_10_resetsVstart : buffer_2_resetsVstart;
  wire        _shifted_T_8_linkOk =
    deqPtr[2] ? _shifted_T_19_linkOk : deqPtr[3] ? buffer_10_linkOk : buffer_2_linkOk;
  wire        _shifted_T_8_isEcall =
    deqPtr[2] ? _shifted_T_19_isEcall : deqPtr[3] ? buffer_10_isEcall : buffer_2_isEcall;
  wire        _shifted_T_8_isMpause =
    deqPtr[2]
      ? _shifted_T_19_isMpause
      : deqPtr[3] ? buffer_10_isMpause : buffer_2_isMpause;
  wire        _shifted_T_8_isTile =
    deqPtr[2] ? _shifted_T_19_isTile : deqPtr[3] ? buffer_10_isTile : buffer_2_isTile;
  wire        _shifted_T_8_isMtypeWrite =
    deqPtr[2]
      ? _shifted_T_19_isMtypeWrite
      : deqPtr[3] ? buffer_10_isMtypeWrite : buffer_2_isMtypeWrite;
  wire [31:0] _shifted_T_22_addr = deqPtr[3] ? buffer_15_addr : buffer_7_addr;
  wire [31:0] _shifted_T_22_inst = deqPtr[3] ? buffer_15_inst : buffer_7_inst;
  wire [6:0]  _shifted_T_22_idx = deqPtr[3] ? buffer_15_idx : buffer_7_idx;
  wire        _shifted_T_22_trap = deqPtr[3] ? buffer_15_trap : buffer_7_trap;
  wire        _shifted_T_22_isControlFlow =
    deqPtr[3] ? buffer_15_isControlFlow : buffer_7_isControlFlow;
  wire        _shifted_T_22_isBranch = deqPtr[3] ? buffer_15_isBranch : buffer_7_isBranch;
  wire        _shifted_T_22_isVector = deqPtr[3] ? buffer_15_isVector : buffer_7_isVector;
  wire        _shifted_T_22_resetsVstart =
    deqPtr[3] ? buffer_15_resetsVstart : buffer_7_resetsVstart;
  wire        _shifted_T_22_linkOk = deqPtr[3] ? buffer_15_linkOk : buffer_7_linkOk;
  wire        _shifted_T_22_isEcall = deqPtr[3] ? buffer_15_isEcall : buffer_7_isEcall;
  wire        _shifted_T_22_isMpause = deqPtr[3] ? buffer_15_isMpause : buffer_7_isMpause;
  wire        _shifted_T_22_isTile = deqPtr[3] ? buffer_15_isTile : buffer_7_isTile;
  wire        _shifted_T_22_isMtypeWrite =
    deqPtr[3] ? buffer_15_isMtypeWrite : buffer_7_isMtypeWrite;
  wire [31:0] _shifted_T_11_addr =
    deqPtr[2] ? _shifted_T_22_addr : deqPtr[3] ? buffer_11_addr : buffer_3_addr;
  wire [31:0] _shifted_T_11_inst =
    deqPtr[2] ? _shifted_T_22_inst : deqPtr[3] ? buffer_11_inst : buffer_3_inst;
  wire [6:0]  _shifted_T_11_idx =
    deqPtr[2] ? _shifted_T_22_idx : deqPtr[3] ? buffer_11_idx : buffer_3_idx;
  wire        _shifted_T_11_trap =
    deqPtr[2] ? _shifted_T_22_trap : deqPtr[3] ? buffer_11_trap : buffer_3_trap;
  wire        _shifted_T_11_isControlFlow =
    deqPtr[2]
      ? _shifted_T_22_isControlFlow
      : deqPtr[3] ? buffer_11_isControlFlow : buffer_3_isControlFlow;
  wire        _shifted_T_11_isBranch =
    deqPtr[2]
      ? _shifted_T_22_isBranch
      : deqPtr[3] ? buffer_11_isBranch : buffer_3_isBranch;
  wire        _shifted_T_11_isVector =
    deqPtr[2]
      ? _shifted_T_22_isVector
      : deqPtr[3] ? buffer_11_isVector : buffer_3_isVector;
  wire        _shifted_T_11_resetsVstart =
    deqPtr[2]
      ? _shifted_T_22_resetsVstart
      : deqPtr[3] ? buffer_11_resetsVstart : buffer_3_resetsVstart;
  wire        _shifted_T_11_linkOk =
    deqPtr[2] ? _shifted_T_22_linkOk : deqPtr[3] ? buffer_11_linkOk : buffer_3_linkOk;
  wire        _shifted_T_11_isEcall =
    deqPtr[2] ? _shifted_T_22_isEcall : deqPtr[3] ? buffer_11_isEcall : buffer_3_isEcall;
  wire        _shifted_T_11_isMpause =
    deqPtr[2]
      ? _shifted_T_22_isMpause
      : deqPtr[3] ? buffer_11_isMpause : buffer_3_isMpause;
  wire        _shifted_T_11_isTile =
    deqPtr[2] ? _shifted_T_22_isTile : deqPtr[3] ? buffer_11_isTile : buffer_3_isTile;
  wire        _shifted_T_11_isMtypeWrite =
    deqPtr[2]
      ? _shifted_T_22_isMtypeWrite
      : deqPtr[3] ? buffer_11_isMtypeWrite : buffer_3_isMtypeWrite;
  wire [31:0] _shifted_T_25_addr = deqPtr[3] ? buffer_0_addr : buffer_8_addr;
  wire [31:0] _shifted_T_25_inst = deqPtr[3] ? buffer_0_inst : buffer_8_inst;
  wire [6:0]  _shifted_T_25_idx = deqPtr[3] ? buffer_0_idx : buffer_8_idx;
  wire        _shifted_T_25_trap = deqPtr[3] ? buffer_0_trap : buffer_8_trap;
  wire        _shifted_T_25_isControlFlow =
    deqPtr[3] ? buffer_0_isControlFlow : buffer_8_isControlFlow;
  wire        _shifted_T_25_isBranch = deqPtr[3] ? buffer_0_isBranch : buffer_8_isBranch;
  wire        _shifted_T_25_isVector = deqPtr[3] ? buffer_0_isVector : buffer_8_isVector;
  wire        _shifted_T_25_resetsVstart =
    deqPtr[3] ? buffer_0_resetsVstart : buffer_8_resetsVstart;
  wire        _shifted_T_25_linkOk = deqPtr[3] ? buffer_0_linkOk : buffer_8_linkOk;
  wire        _shifted_T_25_isEcall = deqPtr[3] ? buffer_0_isEcall : buffer_8_isEcall;
  wire        _shifted_T_25_isMpause = deqPtr[3] ? buffer_0_isMpause : buffer_8_isMpause;
  wire        _shifted_T_25_isTile = deqPtr[3] ? buffer_0_isTile : buffer_8_isTile;
  wire        _shifted_T_25_isMtypeWrite =
    deqPtr[3] ? buffer_0_isMtypeWrite : buffer_8_isMtypeWrite;
  wire [31:0] _shifted_T_14_addr = deqPtr[2] ? _shifted_T_25_addr : _shifted_T_13_addr;
  wire [31:0] _shifted_T_14_inst = deqPtr[2] ? _shifted_T_25_inst : _shifted_T_13_inst;
  wire [6:0]  _shifted_T_14_idx = deqPtr[2] ? _shifted_T_25_idx : _shifted_T_13_idx;
  wire        _shifted_T_14_trap = deqPtr[2] ? _shifted_T_25_trap : _shifted_T_13_trap;
  wire        _shifted_T_14_isControlFlow =
    deqPtr[2] ? _shifted_T_25_isControlFlow : _shifted_T_13_isControlFlow;
  wire        _shifted_T_14_isBranch =
    deqPtr[2] ? _shifted_T_25_isBranch : _shifted_T_13_isBranch;
  wire        _shifted_T_14_isVector =
    deqPtr[2] ? _shifted_T_25_isVector : _shifted_T_13_isVector;
  wire        _shifted_T_14_resetsVstart =
    deqPtr[2] ? _shifted_T_25_resetsVstart : _shifted_T_13_resetsVstart;
  wire        _shifted_T_14_linkOk =
    deqPtr[2] ? _shifted_T_25_linkOk : _shifted_T_13_linkOk;
  wire        _shifted_T_14_isEcall =
    deqPtr[2] ? _shifted_T_25_isEcall : _shifted_T_13_isEcall;
  wire        _shifted_T_14_isMpause =
    deqPtr[2] ? _shifted_T_25_isMpause : _shifted_T_13_isMpause;
  wire        _shifted_T_14_isTile =
    deqPtr[2] ? _shifted_T_25_isTile : _shifted_T_13_isTile;
  wire        _shifted_T_14_isMtypeWrite =
    deqPtr[2] ? _shifted_T_25_isMtypeWrite : _shifted_T_13_isMtypeWrite;
  wire [31:0] _shifted_T_28_addr = deqPtr[3] ? buffer_1_addr : buffer_9_addr;
  wire [31:0] _shifted_T_28_inst = deqPtr[3] ? buffer_1_inst : buffer_9_inst;
  wire [6:0]  _shifted_T_28_idx = deqPtr[3] ? buffer_1_idx : buffer_9_idx;
  wire        _shifted_T_28_trap = deqPtr[3] ? buffer_1_trap : buffer_9_trap;
  wire        _shifted_T_28_isControlFlow =
    deqPtr[3] ? buffer_1_isControlFlow : buffer_9_isControlFlow;
  wire        _shifted_T_28_isBranch = deqPtr[3] ? buffer_1_isBranch : buffer_9_isBranch;
  wire        _shifted_T_28_isVector = deqPtr[3] ? buffer_1_isVector : buffer_9_isVector;
  wire        _shifted_T_28_resetsVstart =
    deqPtr[3] ? buffer_1_resetsVstart : buffer_9_resetsVstart;
  wire        _shifted_T_28_linkOk = deqPtr[3] ? buffer_1_linkOk : buffer_9_linkOk;
  wire        _shifted_T_28_isEcall = deqPtr[3] ? buffer_1_isEcall : buffer_9_isEcall;
  wire        _shifted_T_28_isMpause = deqPtr[3] ? buffer_1_isMpause : buffer_9_isMpause;
  wire        _shifted_T_28_isTile = deqPtr[3] ? buffer_1_isTile : buffer_9_isTile;
  wire        _shifted_T_28_isMtypeWrite =
    deqPtr[3] ? buffer_1_isMtypeWrite : buffer_9_isMtypeWrite;
  wire [31:0] _shifted_T_17_addr = deqPtr[2] ? _shifted_T_28_addr : _shifted_T_16_addr;
  wire [31:0] _shifted_T_17_inst = deqPtr[2] ? _shifted_T_28_inst : _shifted_T_16_inst;
  wire [6:0]  _shifted_T_17_idx = deqPtr[2] ? _shifted_T_28_idx : _shifted_T_16_idx;
  wire        _shifted_T_17_trap = deqPtr[2] ? _shifted_T_28_trap : _shifted_T_16_trap;
  wire        _shifted_T_17_isControlFlow =
    deqPtr[2] ? _shifted_T_28_isControlFlow : _shifted_T_16_isControlFlow;
  wire        _shifted_T_17_isBranch =
    deqPtr[2] ? _shifted_T_28_isBranch : _shifted_T_16_isBranch;
  wire        _shifted_T_17_isVector =
    deqPtr[2] ? _shifted_T_28_isVector : _shifted_T_16_isVector;
  wire        _shifted_T_17_resetsVstart =
    deqPtr[2] ? _shifted_T_28_resetsVstart : _shifted_T_16_resetsVstart;
  wire        _shifted_T_17_linkOk =
    deqPtr[2] ? _shifted_T_28_linkOk : _shifted_T_16_linkOk;
  wire        _shifted_T_17_isEcall =
    deqPtr[2] ? _shifted_T_28_isEcall : _shifted_T_16_isEcall;
  wire        _shifted_T_17_isMpause =
    deqPtr[2] ? _shifted_T_28_isMpause : _shifted_T_16_isMpause;
  wire        _shifted_T_17_isTile =
    deqPtr[2] ? _shifted_T_28_isTile : _shifted_T_16_isTile;
  wire        _shifted_T_17_isMtypeWrite =
    deqPtr[2] ? _shifted_T_28_isMtypeWrite : _shifted_T_16_isMtypeWrite;
  wire [31:0] _shifted_T_31_addr = deqPtr[3] ? buffer_2_addr : buffer_10_addr;
  wire [31:0] _shifted_T_31_inst = deqPtr[3] ? buffer_2_inst : buffer_10_inst;
  wire [6:0]  _shifted_T_31_idx = deqPtr[3] ? buffer_2_idx : buffer_10_idx;
  wire        _shifted_T_31_trap = deqPtr[3] ? buffer_2_trap : buffer_10_trap;
  wire        _shifted_T_31_isControlFlow =
    deqPtr[3] ? buffer_2_isControlFlow : buffer_10_isControlFlow;
  wire        _shifted_T_31_isBranch = deqPtr[3] ? buffer_2_isBranch : buffer_10_isBranch;
  wire        _shifted_T_31_isVector = deqPtr[3] ? buffer_2_isVector : buffer_10_isVector;
  wire        _shifted_T_31_resetsVstart =
    deqPtr[3] ? buffer_2_resetsVstart : buffer_10_resetsVstart;
  wire        _shifted_T_31_linkOk = deqPtr[3] ? buffer_2_linkOk : buffer_10_linkOk;
  wire        _shifted_T_31_isEcall = deqPtr[3] ? buffer_2_isEcall : buffer_10_isEcall;
  wire        _shifted_T_31_isMpause = deqPtr[3] ? buffer_2_isMpause : buffer_10_isMpause;
  wire        _shifted_T_31_isTile = deqPtr[3] ? buffer_2_isTile : buffer_10_isTile;
  wire        _shifted_T_31_isMtypeWrite =
    deqPtr[3] ? buffer_2_isMtypeWrite : buffer_10_isMtypeWrite;
  wire [31:0] _shifted_T_20_addr = deqPtr[2] ? _shifted_T_31_addr : _shifted_T_19_addr;
  wire [31:0] _shifted_T_20_inst = deqPtr[2] ? _shifted_T_31_inst : _shifted_T_19_inst;
  wire [6:0]  _shifted_T_20_idx = deqPtr[2] ? _shifted_T_31_idx : _shifted_T_19_idx;
  wire        _shifted_T_20_trap = deqPtr[2] ? _shifted_T_31_trap : _shifted_T_19_trap;
  wire        _shifted_T_20_isControlFlow =
    deqPtr[2] ? _shifted_T_31_isControlFlow : _shifted_T_19_isControlFlow;
  wire        _shifted_T_20_isBranch =
    deqPtr[2] ? _shifted_T_31_isBranch : _shifted_T_19_isBranch;
  wire        _shifted_T_20_isVector =
    deqPtr[2] ? _shifted_T_31_isVector : _shifted_T_19_isVector;
  wire        _shifted_T_20_resetsVstart =
    deqPtr[2] ? _shifted_T_31_resetsVstart : _shifted_T_19_resetsVstart;
  wire        _shifted_T_20_linkOk =
    deqPtr[2] ? _shifted_T_31_linkOk : _shifted_T_19_linkOk;
  wire        _shifted_T_20_isEcall =
    deqPtr[2] ? _shifted_T_31_isEcall : _shifted_T_19_isEcall;
  wire        _shifted_T_20_isMpause =
    deqPtr[2] ? _shifted_T_31_isMpause : _shifted_T_19_isMpause;
  wire        _shifted_T_20_isTile =
    deqPtr[2] ? _shifted_T_31_isTile : _shifted_T_19_isTile;
  wire        _shifted_T_20_isMtypeWrite =
    deqPtr[2] ? _shifted_T_31_isMtypeWrite : _shifted_T_19_isMtypeWrite;
  wire [31:0] _shifted_T_34_addr = deqPtr[3] ? buffer_3_addr : buffer_11_addr;
  wire [31:0] _shifted_T_34_inst = deqPtr[3] ? buffer_3_inst : buffer_11_inst;
  wire [6:0]  _shifted_T_34_idx = deqPtr[3] ? buffer_3_idx : buffer_11_idx;
  wire        _shifted_T_34_trap = deqPtr[3] ? buffer_3_trap : buffer_11_trap;
  wire        _shifted_T_34_isControlFlow =
    deqPtr[3] ? buffer_3_isControlFlow : buffer_11_isControlFlow;
  wire        _shifted_T_34_isBranch = deqPtr[3] ? buffer_3_isBranch : buffer_11_isBranch;
  wire        _shifted_T_34_isVector = deqPtr[3] ? buffer_3_isVector : buffer_11_isVector;
  wire        _shifted_T_34_resetsVstart =
    deqPtr[3] ? buffer_3_resetsVstart : buffer_11_resetsVstart;
  wire        _shifted_T_34_linkOk = deqPtr[3] ? buffer_3_linkOk : buffer_11_linkOk;
  wire        _shifted_T_34_isEcall = deqPtr[3] ? buffer_3_isEcall : buffer_11_isEcall;
  wire        _shifted_T_34_isMpause = deqPtr[3] ? buffer_3_isMpause : buffer_11_isMpause;
  wire        _shifted_T_34_isTile = deqPtr[3] ? buffer_3_isTile : buffer_11_isTile;
  wire        _shifted_T_34_isMtypeWrite =
    deqPtr[3] ? buffer_3_isMtypeWrite : buffer_11_isMtypeWrite;
  wire [31:0] _shifted_T_23_addr = deqPtr[2] ? _shifted_T_34_addr : _shifted_T_22_addr;
  wire [31:0] _shifted_T_23_inst = deqPtr[2] ? _shifted_T_34_inst : _shifted_T_22_inst;
  wire [6:0]  _shifted_T_23_idx = deqPtr[2] ? _shifted_T_34_idx : _shifted_T_22_idx;
  wire        _shifted_T_23_trap = deqPtr[2] ? _shifted_T_34_trap : _shifted_T_22_trap;
  wire        _shifted_T_23_isControlFlow =
    deqPtr[2] ? _shifted_T_34_isControlFlow : _shifted_T_22_isControlFlow;
  wire        _shifted_T_23_isBranch =
    deqPtr[2] ? _shifted_T_34_isBranch : _shifted_T_22_isBranch;
  wire        _shifted_T_23_isVector =
    deqPtr[2] ? _shifted_T_34_isVector : _shifted_T_22_isVector;
  wire        _shifted_T_23_resetsVstart =
    deqPtr[2] ? _shifted_T_34_resetsVstart : _shifted_T_22_resetsVstart;
  wire        _shifted_T_23_linkOk =
    deqPtr[2] ? _shifted_T_34_linkOk : _shifted_T_22_linkOk;
  wire        _shifted_T_23_isEcall =
    deqPtr[2] ? _shifted_T_34_isEcall : _shifted_T_22_isEcall;
  wire        _shifted_T_23_isMpause =
    deqPtr[2] ? _shifted_T_34_isMpause : _shifted_T_22_isMpause;
  wire        _shifted_T_23_isTile =
    deqPtr[2] ? _shifted_T_34_isTile : _shifted_T_22_isTile;
  wire        _shifted_T_23_isMtypeWrite =
    deqPtr[2] ? _shifted_T_34_isMtypeWrite : _shifted_T_22_isMtypeWrite;
  wire [31:0] _shifted_T_37_addr = deqPtr[3] ? buffer_4_addr : buffer_12_addr;
  wire [31:0] _shifted_T_37_inst = deqPtr[3] ? buffer_4_inst : buffer_12_inst;
  wire [6:0]  _shifted_T_37_idx = deqPtr[3] ? buffer_4_idx : buffer_12_idx;
  wire        _shifted_T_37_trap = deqPtr[3] ? buffer_4_trap : buffer_12_trap;
  wire        _shifted_T_37_isControlFlow =
    deqPtr[3] ? buffer_4_isControlFlow : buffer_12_isControlFlow;
  wire        _shifted_T_37_isBranch = deqPtr[3] ? buffer_4_isBranch : buffer_12_isBranch;
  wire        _shifted_T_37_isVector = deqPtr[3] ? buffer_4_isVector : buffer_12_isVector;
  wire        _shifted_T_37_resetsVstart =
    deqPtr[3] ? buffer_4_resetsVstart : buffer_12_resetsVstart;
  wire        _shifted_T_37_linkOk = deqPtr[3] ? buffer_4_linkOk : buffer_12_linkOk;
  wire        _shifted_T_37_isEcall = deqPtr[3] ? buffer_4_isEcall : buffer_12_isEcall;
  wire        _shifted_T_37_isMpause = deqPtr[3] ? buffer_4_isMpause : buffer_12_isMpause;
  wire        _shifted_T_37_isTile = deqPtr[3] ? buffer_4_isTile : buffer_12_isTile;
  wire        _shifted_T_37_isMtypeWrite =
    deqPtr[3] ? buffer_4_isMtypeWrite : buffer_12_isMtypeWrite;
  wire [31:0] _shifted_T_26_addr = deqPtr[2] ? _shifted_T_37_addr : _shifted_T_25_addr;
  wire [31:0] _shifted_T_26_inst = deqPtr[2] ? _shifted_T_37_inst : _shifted_T_25_inst;
  wire [6:0]  _shifted_T_26_idx = deqPtr[2] ? _shifted_T_37_idx : _shifted_T_25_idx;
  wire        _shifted_T_26_trap = deqPtr[2] ? _shifted_T_37_trap : _shifted_T_25_trap;
  wire        _shifted_T_26_isControlFlow =
    deqPtr[2] ? _shifted_T_37_isControlFlow : _shifted_T_25_isControlFlow;
  wire        _shifted_T_26_isBranch =
    deqPtr[2] ? _shifted_T_37_isBranch : _shifted_T_25_isBranch;
  wire        _shifted_T_26_isVector =
    deqPtr[2] ? _shifted_T_37_isVector : _shifted_T_25_isVector;
  wire        _shifted_T_26_resetsVstart =
    deqPtr[2] ? _shifted_T_37_resetsVstart : _shifted_T_25_resetsVstart;
  wire        _shifted_T_26_linkOk =
    deqPtr[2] ? _shifted_T_37_linkOk : _shifted_T_25_linkOk;
  wire        _shifted_T_26_isEcall =
    deqPtr[2] ? _shifted_T_37_isEcall : _shifted_T_25_isEcall;
  wire        _shifted_T_26_isMpause =
    deqPtr[2] ? _shifted_T_37_isMpause : _shifted_T_25_isMpause;
  wire        _shifted_T_26_isTile =
    deqPtr[2] ? _shifted_T_37_isTile : _shifted_T_25_isTile;
  wire        _shifted_T_26_isMtypeWrite =
    deqPtr[2] ? _shifted_T_37_isMtypeWrite : _shifted_T_25_isMtypeWrite;
  wire [31:0] _shifted_T_40_addr = deqPtr[3] ? buffer_5_addr : buffer_13_addr;
  wire [31:0] _shifted_T_40_inst = deqPtr[3] ? buffer_5_inst : buffer_13_inst;
  wire [6:0]  _shifted_T_40_idx = deqPtr[3] ? buffer_5_idx : buffer_13_idx;
  wire        _shifted_T_40_trap = deqPtr[3] ? buffer_5_trap : buffer_13_trap;
  wire        _shifted_T_40_isControlFlow =
    deqPtr[3] ? buffer_5_isControlFlow : buffer_13_isControlFlow;
  wire        _shifted_T_40_isBranch = deqPtr[3] ? buffer_5_isBranch : buffer_13_isBranch;
  wire        _shifted_T_40_isVector = deqPtr[3] ? buffer_5_isVector : buffer_13_isVector;
  wire        _shifted_T_40_resetsVstart =
    deqPtr[3] ? buffer_5_resetsVstart : buffer_13_resetsVstart;
  wire        _shifted_T_40_linkOk = deqPtr[3] ? buffer_5_linkOk : buffer_13_linkOk;
  wire        _shifted_T_40_isEcall = deqPtr[3] ? buffer_5_isEcall : buffer_13_isEcall;
  wire        _shifted_T_40_isMpause = deqPtr[3] ? buffer_5_isMpause : buffer_13_isMpause;
  wire        _shifted_T_40_isTile = deqPtr[3] ? buffer_5_isTile : buffer_13_isTile;
  wire        _shifted_T_40_isMtypeWrite =
    deqPtr[3] ? buffer_5_isMtypeWrite : buffer_13_isMtypeWrite;
  wire [31:0] _shifted_T_29_addr = deqPtr[2] ? _shifted_T_40_addr : _shifted_T_28_addr;
  wire [31:0] _shifted_T_29_inst = deqPtr[2] ? _shifted_T_40_inst : _shifted_T_28_inst;
  wire [6:0]  _shifted_T_29_idx = deqPtr[2] ? _shifted_T_40_idx : _shifted_T_28_idx;
  wire        _shifted_T_29_trap = deqPtr[2] ? _shifted_T_40_trap : _shifted_T_28_trap;
  wire        _shifted_T_29_isControlFlow =
    deqPtr[2] ? _shifted_T_40_isControlFlow : _shifted_T_28_isControlFlow;
  wire        _shifted_T_29_isBranch =
    deqPtr[2] ? _shifted_T_40_isBranch : _shifted_T_28_isBranch;
  wire        _shifted_T_29_isVector =
    deqPtr[2] ? _shifted_T_40_isVector : _shifted_T_28_isVector;
  wire        _shifted_T_29_resetsVstart =
    deqPtr[2] ? _shifted_T_40_resetsVstart : _shifted_T_28_resetsVstart;
  wire        _shifted_T_29_linkOk =
    deqPtr[2] ? _shifted_T_40_linkOk : _shifted_T_28_linkOk;
  wire        _shifted_T_29_isEcall =
    deqPtr[2] ? _shifted_T_40_isEcall : _shifted_T_28_isEcall;
  wire        _shifted_T_29_isMpause =
    deqPtr[2] ? _shifted_T_40_isMpause : _shifted_T_28_isMpause;
  wire        _shifted_T_29_isTile =
    deqPtr[2] ? _shifted_T_40_isTile : _shifted_T_28_isTile;
  wire        _shifted_T_29_isMtypeWrite =
    deqPtr[2] ? _shifted_T_40_isMtypeWrite : _shifted_T_28_isMtypeWrite;
  wire [31:0] _shifted_T_43_addr = deqPtr[3] ? buffer_6_addr : buffer_14_addr;
  wire [31:0] _shifted_T_43_inst = deqPtr[3] ? buffer_6_inst : buffer_14_inst;
  wire [6:0]  _shifted_T_43_idx = deqPtr[3] ? buffer_6_idx : buffer_14_idx;
  wire        _shifted_T_43_trap = deqPtr[3] ? buffer_6_trap : buffer_14_trap;
  wire        _shifted_T_43_isControlFlow =
    deqPtr[3] ? buffer_6_isControlFlow : buffer_14_isControlFlow;
  wire        _shifted_T_43_isBranch = deqPtr[3] ? buffer_6_isBranch : buffer_14_isBranch;
  wire        _shifted_T_43_isVector = deqPtr[3] ? buffer_6_isVector : buffer_14_isVector;
  wire        _shifted_T_43_resetsVstart =
    deqPtr[3] ? buffer_6_resetsVstart : buffer_14_resetsVstart;
  wire        _shifted_T_43_linkOk = deqPtr[3] ? buffer_6_linkOk : buffer_14_linkOk;
  wire        _shifted_T_43_isEcall = deqPtr[3] ? buffer_6_isEcall : buffer_14_isEcall;
  wire        _shifted_T_43_isMpause = deqPtr[3] ? buffer_6_isMpause : buffer_14_isMpause;
  wire        _shifted_T_43_isTile = deqPtr[3] ? buffer_6_isTile : buffer_14_isTile;
  wire        _shifted_T_43_isMtypeWrite =
    deqPtr[3] ? buffer_6_isMtypeWrite : buffer_14_isMtypeWrite;
  wire [31:0] _shifted_T_32_addr = deqPtr[2] ? _shifted_T_43_addr : _shifted_T_31_addr;
  wire [31:0] _shifted_T_32_inst = deqPtr[2] ? _shifted_T_43_inst : _shifted_T_31_inst;
  wire [6:0]  _shifted_T_32_idx = deqPtr[2] ? _shifted_T_43_idx : _shifted_T_31_idx;
  wire        _shifted_T_32_trap = deqPtr[2] ? _shifted_T_43_trap : _shifted_T_31_trap;
  wire        _shifted_T_32_isControlFlow =
    deqPtr[2] ? _shifted_T_43_isControlFlow : _shifted_T_31_isControlFlow;
  wire        _shifted_T_32_isBranch =
    deqPtr[2] ? _shifted_T_43_isBranch : _shifted_T_31_isBranch;
  wire        _shifted_T_32_isVector =
    deqPtr[2] ? _shifted_T_43_isVector : _shifted_T_31_isVector;
  wire        _shifted_T_32_resetsVstart =
    deqPtr[2] ? _shifted_T_43_resetsVstart : _shifted_T_31_resetsVstart;
  wire        _shifted_T_32_linkOk =
    deqPtr[2] ? _shifted_T_43_linkOk : _shifted_T_31_linkOk;
  wire        _shifted_T_32_isEcall =
    deqPtr[2] ? _shifted_T_43_isEcall : _shifted_T_31_isEcall;
  wire        _shifted_T_32_isMpause =
    deqPtr[2] ? _shifted_T_43_isMpause : _shifted_T_31_isMpause;
  wire        _shifted_T_32_isTile =
    deqPtr[2] ? _shifted_T_43_isTile : _shifted_T_31_isTile;
  wire        _shifted_T_32_isMtypeWrite =
    deqPtr[2] ? _shifted_T_43_isMtypeWrite : _shifted_T_31_isMtypeWrite;
  wire [31:0] _shifted_T_46_addr = deqPtr[3] ? buffer_7_addr : buffer_15_addr;
  wire [31:0] _shifted_T_46_inst = deqPtr[3] ? buffer_7_inst : buffer_15_inst;
  wire [6:0]  _shifted_T_46_idx = deqPtr[3] ? buffer_7_idx : buffer_15_idx;
  wire        _shifted_T_46_trap = deqPtr[3] ? buffer_7_trap : buffer_15_trap;
  wire        _shifted_T_46_isControlFlow =
    deqPtr[3] ? buffer_7_isControlFlow : buffer_15_isControlFlow;
  wire        _shifted_T_46_isBranch = deqPtr[3] ? buffer_7_isBranch : buffer_15_isBranch;
  wire        _shifted_T_46_isVector = deqPtr[3] ? buffer_7_isVector : buffer_15_isVector;
  wire        _shifted_T_46_resetsVstart =
    deqPtr[3] ? buffer_7_resetsVstart : buffer_15_resetsVstart;
  wire        _shifted_T_46_linkOk = deqPtr[3] ? buffer_7_linkOk : buffer_15_linkOk;
  wire        _shifted_T_46_isEcall = deqPtr[3] ? buffer_7_isEcall : buffer_15_isEcall;
  wire        _shifted_T_46_isMpause = deqPtr[3] ? buffer_7_isMpause : buffer_15_isMpause;
  wire        _shifted_T_46_isTile = deqPtr[3] ? buffer_7_isTile : buffer_15_isTile;
  wire        _shifted_T_46_isMtypeWrite =
    deqPtr[3] ? buffer_7_isMtypeWrite : buffer_15_isMtypeWrite;
  wire [31:0] _shifted_T_35_addr = deqPtr[2] ? _shifted_T_46_addr : _shifted_T_34_addr;
  wire [31:0] _shifted_T_35_inst = deqPtr[2] ? _shifted_T_46_inst : _shifted_T_34_inst;
  wire [6:0]  _shifted_T_35_idx = deqPtr[2] ? _shifted_T_46_idx : _shifted_T_34_idx;
  wire        _shifted_T_35_trap = deqPtr[2] ? _shifted_T_46_trap : _shifted_T_34_trap;
  wire        _shifted_T_35_isControlFlow =
    deqPtr[2] ? _shifted_T_46_isControlFlow : _shifted_T_34_isControlFlow;
  wire        _shifted_T_35_isBranch =
    deqPtr[2] ? _shifted_T_46_isBranch : _shifted_T_34_isBranch;
  wire        _shifted_T_35_isVector =
    deqPtr[2] ? _shifted_T_46_isVector : _shifted_T_34_isVector;
  wire        _shifted_T_35_resetsVstart =
    deqPtr[2] ? _shifted_T_46_resetsVstart : _shifted_T_34_resetsVstart;
  wire        _shifted_T_35_linkOk =
    deqPtr[2] ? _shifted_T_46_linkOk : _shifted_T_34_linkOk;
  wire        _shifted_T_35_isEcall =
    deqPtr[2] ? _shifted_T_46_isEcall : _shifted_T_34_isEcall;
  wire        _shifted_T_35_isMpause =
    deqPtr[2] ? _shifted_T_46_isMpause : _shifted_T_34_isMpause;
  wire        _shifted_T_35_isTile =
    deqPtr[2] ? _shifted_T_46_isTile : _shifted_T_34_isTile;
  wire        _shifted_T_35_isMtypeWrite =
    deqPtr[2] ? _shifted_T_46_isMtypeWrite : _shifted_T_34_isMtypeWrite;
  wire [31:0] _shifted_T_49_addr = deqPtr[3] ? buffer_8_addr : buffer_0_addr;
  wire [31:0] _shifted_T_49_inst = deqPtr[3] ? buffer_8_inst : buffer_0_inst;
  wire [6:0]  _shifted_T_49_idx = deqPtr[3] ? buffer_8_idx : buffer_0_idx;
  wire        _shifted_T_49_trap = deqPtr[3] ? buffer_8_trap : buffer_0_trap;
  wire        _shifted_T_49_isControlFlow =
    deqPtr[3] ? buffer_8_isControlFlow : buffer_0_isControlFlow;
  wire        _shifted_T_49_isBranch = deqPtr[3] ? buffer_8_isBranch : buffer_0_isBranch;
  wire        _shifted_T_49_isVector = deqPtr[3] ? buffer_8_isVector : buffer_0_isVector;
  wire        _shifted_T_49_resetsVstart =
    deqPtr[3] ? buffer_8_resetsVstart : buffer_0_resetsVstart;
  wire        _shifted_T_49_linkOk = deqPtr[3] ? buffer_8_linkOk : buffer_0_linkOk;
  wire        _shifted_T_49_isEcall = deqPtr[3] ? buffer_8_isEcall : buffer_0_isEcall;
  wire        _shifted_T_49_isMpause = deqPtr[3] ? buffer_8_isMpause : buffer_0_isMpause;
  wire        _shifted_T_49_isTile = deqPtr[3] ? buffer_8_isTile : buffer_0_isTile;
  wire        _shifted_T_49_isMtypeWrite =
    deqPtr[3] ? buffer_8_isMtypeWrite : buffer_0_isMtypeWrite;
  wire [31:0] _shifted_T_38_addr = deqPtr[2] ? _shifted_T_49_addr : _shifted_T_37_addr;
  wire [31:0] _shifted_T_38_inst = deqPtr[2] ? _shifted_T_49_inst : _shifted_T_37_inst;
  wire [6:0]  _shifted_T_38_idx = deqPtr[2] ? _shifted_T_49_idx : _shifted_T_37_idx;
  wire        _shifted_T_38_trap = deqPtr[2] ? _shifted_T_49_trap : _shifted_T_37_trap;
  wire        _shifted_T_38_isControlFlow =
    deqPtr[2] ? _shifted_T_49_isControlFlow : _shifted_T_37_isControlFlow;
  wire        _shifted_T_38_isBranch =
    deqPtr[2] ? _shifted_T_49_isBranch : _shifted_T_37_isBranch;
  wire        _shifted_T_38_isVector =
    deqPtr[2] ? _shifted_T_49_isVector : _shifted_T_37_isVector;
  wire        _shifted_T_38_resetsVstart =
    deqPtr[2] ? _shifted_T_49_resetsVstart : _shifted_T_37_resetsVstart;
  wire        _shifted_T_38_linkOk =
    deqPtr[2] ? _shifted_T_49_linkOk : _shifted_T_37_linkOk;
  wire        _shifted_T_38_isEcall =
    deqPtr[2] ? _shifted_T_49_isEcall : _shifted_T_37_isEcall;
  wire        _shifted_T_38_isMpause =
    deqPtr[2] ? _shifted_T_49_isMpause : _shifted_T_37_isMpause;
  wire        _shifted_T_38_isTile =
    deqPtr[2] ? _shifted_T_49_isTile : _shifted_T_37_isTile;
  wire        _shifted_T_38_isMtypeWrite =
    deqPtr[2] ? _shifted_T_49_isMtypeWrite : _shifted_T_37_isMtypeWrite;
  wire [31:0] _shifted_T_52_addr = deqPtr[3] ? buffer_9_addr : buffer_1_addr;
  wire [31:0] _shifted_T_52_inst = deqPtr[3] ? buffer_9_inst : buffer_1_inst;
  wire [6:0]  _shifted_T_52_idx = deqPtr[3] ? buffer_9_idx : buffer_1_idx;
  wire        _shifted_T_52_trap = deqPtr[3] ? buffer_9_trap : buffer_1_trap;
  wire        _shifted_T_52_isControlFlow =
    deqPtr[3] ? buffer_9_isControlFlow : buffer_1_isControlFlow;
  wire        _shifted_T_52_isBranch = deqPtr[3] ? buffer_9_isBranch : buffer_1_isBranch;
  wire        _shifted_T_52_isVector = deqPtr[3] ? buffer_9_isVector : buffer_1_isVector;
  wire        _shifted_T_52_resetsVstart =
    deqPtr[3] ? buffer_9_resetsVstart : buffer_1_resetsVstart;
  wire        _shifted_T_52_linkOk = deqPtr[3] ? buffer_9_linkOk : buffer_1_linkOk;
  wire        _shifted_T_52_isEcall = deqPtr[3] ? buffer_9_isEcall : buffer_1_isEcall;
  wire        _shifted_T_52_isMpause = deqPtr[3] ? buffer_9_isMpause : buffer_1_isMpause;
  wire        _shifted_T_52_isTile = deqPtr[3] ? buffer_9_isTile : buffer_1_isTile;
  wire        _shifted_T_52_isMtypeWrite =
    deqPtr[3] ? buffer_9_isMtypeWrite : buffer_1_isMtypeWrite;
  wire [31:0] _shifted_T_41_addr = deqPtr[2] ? _shifted_T_52_addr : _shifted_T_40_addr;
  wire [31:0] _shifted_T_41_inst = deqPtr[2] ? _shifted_T_52_inst : _shifted_T_40_inst;
  wire [6:0]  _shifted_T_41_idx = deqPtr[2] ? _shifted_T_52_idx : _shifted_T_40_idx;
  wire        _shifted_T_41_trap = deqPtr[2] ? _shifted_T_52_trap : _shifted_T_40_trap;
  wire        _shifted_T_41_isControlFlow =
    deqPtr[2] ? _shifted_T_52_isControlFlow : _shifted_T_40_isControlFlow;
  wire        _shifted_T_41_isBranch =
    deqPtr[2] ? _shifted_T_52_isBranch : _shifted_T_40_isBranch;
  wire        _shifted_T_41_isVector =
    deqPtr[2] ? _shifted_T_52_isVector : _shifted_T_40_isVector;
  wire        _shifted_T_41_resetsVstart =
    deqPtr[2] ? _shifted_T_52_resetsVstart : _shifted_T_40_resetsVstart;
  wire        _shifted_T_41_linkOk =
    deqPtr[2] ? _shifted_T_52_linkOk : _shifted_T_40_linkOk;
  wire        _shifted_T_41_isEcall =
    deqPtr[2] ? _shifted_T_52_isEcall : _shifted_T_40_isEcall;
  wire        _shifted_T_41_isMpause =
    deqPtr[2] ? _shifted_T_52_isMpause : _shifted_T_40_isMpause;
  wire        _shifted_T_41_isTile =
    deqPtr[2] ? _shifted_T_52_isTile : _shifted_T_40_isTile;
  wire        _shifted_T_41_isMtypeWrite =
    deqPtr[2] ? _shifted_T_52_isMtypeWrite : _shifted_T_40_isMtypeWrite;
  wire [31:0] _shifted_T_55_addr = deqPtr[3] ? buffer_10_addr : buffer_2_addr;
  wire [31:0] _shifted_T_55_inst = deqPtr[3] ? buffer_10_inst : buffer_2_inst;
  wire [6:0]  _shifted_T_55_idx = deqPtr[3] ? buffer_10_idx : buffer_2_idx;
  wire        _shifted_T_55_trap = deqPtr[3] ? buffer_10_trap : buffer_2_trap;
  wire        _shifted_T_55_isControlFlow =
    deqPtr[3] ? buffer_10_isControlFlow : buffer_2_isControlFlow;
  wire        _shifted_T_55_isBranch = deqPtr[3] ? buffer_10_isBranch : buffer_2_isBranch;
  wire        _shifted_T_55_isVector = deqPtr[3] ? buffer_10_isVector : buffer_2_isVector;
  wire        _shifted_T_55_resetsVstart =
    deqPtr[3] ? buffer_10_resetsVstart : buffer_2_resetsVstart;
  wire        _shifted_T_55_linkOk = deqPtr[3] ? buffer_10_linkOk : buffer_2_linkOk;
  wire        _shifted_T_55_isEcall = deqPtr[3] ? buffer_10_isEcall : buffer_2_isEcall;
  wire        _shifted_T_55_isMpause = deqPtr[3] ? buffer_10_isMpause : buffer_2_isMpause;
  wire        _shifted_T_55_isTile = deqPtr[3] ? buffer_10_isTile : buffer_2_isTile;
  wire        _shifted_T_55_isMtypeWrite =
    deqPtr[3] ? buffer_10_isMtypeWrite : buffer_2_isMtypeWrite;
  wire [31:0] _shifted_T_44_addr = deqPtr[2] ? _shifted_T_55_addr : _shifted_T_43_addr;
  wire [31:0] _shifted_T_44_inst = deqPtr[2] ? _shifted_T_55_inst : _shifted_T_43_inst;
  wire [6:0]  _shifted_T_44_idx = deqPtr[2] ? _shifted_T_55_idx : _shifted_T_43_idx;
  wire        _shifted_T_44_trap = deqPtr[2] ? _shifted_T_55_trap : _shifted_T_43_trap;
  wire        _shifted_T_44_isControlFlow =
    deqPtr[2] ? _shifted_T_55_isControlFlow : _shifted_T_43_isControlFlow;
  wire        _shifted_T_44_isBranch =
    deqPtr[2] ? _shifted_T_55_isBranch : _shifted_T_43_isBranch;
  wire        _shifted_T_44_isVector =
    deqPtr[2] ? _shifted_T_55_isVector : _shifted_T_43_isVector;
  wire        _shifted_T_44_resetsVstart =
    deqPtr[2] ? _shifted_T_55_resetsVstart : _shifted_T_43_resetsVstart;
  wire        _shifted_T_44_linkOk =
    deqPtr[2] ? _shifted_T_55_linkOk : _shifted_T_43_linkOk;
  wire        _shifted_T_44_isEcall =
    deqPtr[2] ? _shifted_T_55_isEcall : _shifted_T_43_isEcall;
  wire        _shifted_T_44_isMpause =
    deqPtr[2] ? _shifted_T_55_isMpause : _shifted_T_43_isMpause;
  wire        _shifted_T_44_isTile =
    deqPtr[2] ? _shifted_T_55_isTile : _shifted_T_43_isTile;
  wire        _shifted_T_44_isMtypeWrite =
    deqPtr[2] ? _shifted_T_55_isMtypeWrite : _shifted_T_43_isMtypeWrite;
  wire [31:0] _shifted_T_47_addr =
    deqPtr[2] ? (deqPtr[3] ? buffer_11_addr : buffer_3_addr) : _shifted_T_46_addr;
  wire [31:0] _shifted_T_47_inst =
    deqPtr[2] ? (deqPtr[3] ? buffer_11_inst : buffer_3_inst) : _shifted_T_46_inst;
  wire [6:0]  _shifted_T_47_idx =
    deqPtr[2] ? (deqPtr[3] ? buffer_11_idx : buffer_3_idx) : _shifted_T_46_idx;
  wire        _shifted_T_47_trap =
    deqPtr[2] ? (deqPtr[3] ? buffer_11_trap : buffer_3_trap) : _shifted_T_46_trap;
  wire        _shifted_T_47_isControlFlow =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_11_isControlFlow : buffer_3_isControlFlow)
      : _shifted_T_46_isControlFlow;
  wire        _shifted_T_47_isBranch =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_11_isBranch : buffer_3_isBranch)
      : _shifted_T_46_isBranch;
  wire        _shifted_T_47_isVector =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_11_isVector : buffer_3_isVector)
      : _shifted_T_46_isVector;
  wire        _shifted_T_47_resetsVstart =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_11_resetsVstart : buffer_3_resetsVstart)
      : _shifted_T_46_resetsVstart;
  wire        _shifted_T_47_linkOk =
    deqPtr[2] ? (deqPtr[3] ? buffer_11_linkOk : buffer_3_linkOk) : _shifted_T_46_linkOk;
  wire        _shifted_T_47_isEcall =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_11_isEcall : buffer_3_isEcall)
      : _shifted_T_46_isEcall;
  wire        _shifted_T_47_isMpause =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_11_isMpause : buffer_3_isMpause)
      : _shifted_T_46_isMpause;
  wire        _shifted_T_47_isTile =
    deqPtr[2] ? (deqPtr[3] ? buffer_11_isTile : buffer_3_isTile) : _shifted_T_46_isTile;
  wire        _shifted_T_47_isMtypeWrite =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_11_isMtypeWrite : buffer_3_isMtypeWrite)
      : _shifted_T_46_isMtypeWrite;
  wire [31:0] _shifted_T_50_addr =
    deqPtr[2] ? (deqPtr[3] ? buffer_12_addr : buffer_4_addr) : _shifted_T_49_addr;
  wire [31:0] _shifted_T_50_inst =
    deqPtr[2] ? (deqPtr[3] ? buffer_12_inst : buffer_4_inst) : _shifted_T_49_inst;
  wire [6:0]  _shifted_T_50_idx =
    deqPtr[2] ? (deqPtr[3] ? buffer_12_idx : buffer_4_idx) : _shifted_T_49_idx;
  wire        _shifted_T_50_trap =
    deqPtr[2] ? (deqPtr[3] ? buffer_12_trap : buffer_4_trap) : _shifted_T_49_trap;
  wire        _shifted_T_50_isControlFlow =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_12_isControlFlow : buffer_4_isControlFlow)
      : _shifted_T_49_isControlFlow;
  wire        _shifted_T_50_isBranch =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_12_isBranch : buffer_4_isBranch)
      : _shifted_T_49_isBranch;
  wire        _shifted_T_50_isVector =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_12_isVector : buffer_4_isVector)
      : _shifted_T_49_isVector;
  wire        _shifted_T_50_resetsVstart =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_12_resetsVstart : buffer_4_resetsVstart)
      : _shifted_T_49_resetsVstart;
  wire        _shifted_T_50_linkOk =
    deqPtr[2] ? (deqPtr[3] ? buffer_12_linkOk : buffer_4_linkOk) : _shifted_T_49_linkOk;
  wire        _shifted_T_50_isEcall =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_12_isEcall : buffer_4_isEcall)
      : _shifted_T_49_isEcall;
  wire        _shifted_T_50_isMpause =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_12_isMpause : buffer_4_isMpause)
      : _shifted_T_49_isMpause;
  wire        _shifted_T_50_isTile =
    deqPtr[2] ? (deqPtr[3] ? buffer_12_isTile : buffer_4_isTile) : _shifted_T_49_isTile;
  wire        _shifted_T_50_isMtypeWrite =
    deqPtr[2]
      ? (deqPtr[3] ? buffer_12_isMtypeWrite : buffer_4_isMtypeWrite)
      : _shifted_T_49_isMtypeWrite;
  wire [31:0] _shifted_T_61_addr =
    deqPtr[1]
      ? _shifted_T_11_addr
      : deqPtr[2] ? _shifted_T_16_addr : deqPtr[3] ? buffer_9_addr : buffer_1_addr;
  wire [31:0] _shifted_T_61_inst =
    deqPtr[1]
      ? _shifted_T_11_inst
      : deqPtr[2] ? _shifted_T_16_inst : deqPtr[3] ? buffer_9_inst : buffer_1_inst;
  wire [6:0]  _shifted_T_61_idx =
    deqPtr[1]
      ? _shifted_T_11_idx
      : deqPtr[2] ? _shifted_T_16_idx : deqPtr[3] ? buffer_9_idx : buffer_1_idx;
  wire        _shifted_T_61_trap =
    deqPtr[1]
      ? _shifted_T_11_trap
      : deqPtr[2] ? _shifted_T_16_trap : deqPtr[3] ? buffer_9_trap : buffer_1_trap;
  wire        _shifted_T_61_isControlFlow =
    deqPtr[1]
      ? _shifted_T_11_isControlFlow
      : deqPtr[2]
          ? _shifted_T_16_isControlFlow
          : deqPtr[3] ? buffer_9_isControlFlow : buffer_1_isControlFlow;
  wire        _shifted_T_61_isBranch =
    deqPtr[1]
      ? _shifted_T_11_isBranch
      : deqPtr[2]
          ? _shifted_T_16_isBranch
          : deqPtr[3] ? buffer_9_isBranch : buffer_1_isBranch;
  wire        _shifted_T_61_isVector =
    deqPtr[1]
      ? _shifted_T_11_isVector
      : deqPtr[2]
          ? _shifted_T_16_isVector
          : deqPtr[3] ? buffer_9_isVector : buffer_1_isVector;
  wire        _shifted_T_61_resetsVstart =
    deqPtr[1]
      ? _shifted_T_11_resetsVstart
      : deqPtr[2]
          ? _shifted_T_16_resetsVstart
          : deqPtr[3] ? buffer_9_resetsVstart : buffer_1_resetsVstart;
  wire        _shifted_T_61_linkOk =
    deqPtr[1]
      ? _shifted_T_11_linkOk
      : deqPtr[2] ? _shifted_T_16_linkOk : deqPtr[3] ? buffer_9_linkOk : buffer_1_linkOk;
  wire        _shifted_T_61_isEcall =
    deqPtr[1]
      ? _shifted_T_11_isEcall
      : deqPtr[2]
          ? _shifted_T_16_isEcall
          : deqPtr[3] ? buffer_9_isEcall : buffer_1_isEcall;
  wire        _shifted_T_61_isMpause =
    deqPtr[1]
      ? _shifted_T_11_isMpause
      : deqPtr[2]
          ? _shifted_T_16_isMpause
          : deqPtr[3] ? buffer_9_isMpause : buffer_1_isMpause;
  wire        _shifted_T_61_isTile =
    deqPtr[1]
      ? _shifted_T_11_isTile
      : deqPtr[2] ? _shifted_T_16_isTile : deqPtr[3] ? buffer_9_isTile : buffer_1_isTile;
  wire        _shifted_T_61_isMtypeWrite =
    deqPtr[1]
      ? _shifted_T_11_isMtypeWrite
      : deqPtr[2]
          ? _shifted_T_16_isMtypeWrite
          : deqPtr[3] ? buffer_9_isMtypeWrite : buffer_1_isMtypeWrite;
  wire [31:0] _shifted_T_64_addr = deqPtr[1] ? _shifted_T_14_addr : _shifted_T_8_addr;
  wire [31:0] _shifted_T_64_inst = deqPtr[1] ? _shifted_T_14_inst : _shifted_T_8_inst;
  wire [6:0]  _shifted_T_64_idx = deqPtr[1] ? _shifted_T_14_idx : _shifted_T_8_idx;
  wire        _shifted_T_64_trap = deqPtr[1] ? _shifted_T_14_trap : _shifted_T_8_trap;
  wire        _shifted_T_64_isControlFlow =
    deqPtr[1] ? _shifted_T_14_isControlFlow : _shifted_T_8_isControlFlow;
  wire        _shifted_T_64_isBranch =
    deqPtr[1] ? _shifted_T_14_isBranch : _shifted_T_8_isBranch;
  wire        _shifted_T_64_isVector =
    deqPtr[1] ? _shifted_T_14_isVector : _shifted_T_8_isVector;
  wire        _shifted_T_64_resetsVstart =
    deqPtr[1] ? _shifted_T_14_resetsVstart : _shifted_T_8_resetsVstart;
  wire        _shifted_T_64_linkOk =
    deqPtr[1] ? _shifted_T_14_linkOk : _shifted_T_8_linkOk;
  wire        _shifted_T_64_isEcall =
    deqPtr[1] ? _shifted_T_14_isEcall : _shifted_T_8_isEcall;
  wire        _shifted_T_64_isMpause =
    deqPtr[1] ? _shifted_T_14_isMpause : _shifted_T_8_isMpause;
  wire        _shifted_T_64_isTile =
    deqPtr[1] ? _shifted_T_14_isTile : _shifted_T_8_isTile;
  wire        _shifted_T_64_isMtypeWrite =
    deqPtr[1] ? _shifted_T_14_isMtypeWrite : _shifted_T_8_isMtypeWrite;
  wire [31:0] _shifted_T_67_addr = deqPtr[1] ? _shifted_T_17_addr : _shifted_T_11_addr;
  wire [31:0] _shifted_T_67_inst = deqPtr[1] ? _shifted_T_17_inst : _shifted_T_11_inst;
  wire [6:0]  _shifted_T_67_idx = deqPtr[1] ? _shifted_T_17_idx : _shifted_T_11_idx;
  wire        _shifted_T_67_trap = deqPtr[1] ? _shifted_T_17_trap : _shifted_T_11_trap;
  wire        _shifted_T_67_isControlFlow =
    deqPtr[1] ? _shifted_T_17_isControlFlow : _shifted_T_11_isControlFlow;
  wire        _shifted_T_67_isBranch =
    deqPtr[1] ? _shifted_T_17_isBranch : _shifted_T_11_isBranch;
  wire        _shifted_T_67_isVector =
    deqPtr[1] ? _shifted_T_17_isVector : _shifted_T_11_isVector;
  wire        _shifted_T_67_resetsVstart =
    deqPtr[1] ? _shifted_T_17_resetsVstart : _shifted_T_11_resetsVstart;
  wire        _shifted_T_67_linkOk =
    deqPtr[1] ? _shifted_T_17_linkOk : _shifted_T_11_linkOk;
  wire        _shifted_T_67_isEcall =
    deqPtr[1] ? _shifted_T_17_isEcall : _shifted_T_11_isEcall;
  wire        _shifted_T_67_isMpause =
    deqPtr[1] ? _shifted_T_17_isMpause : _shifted_T_11_isMpause;
  wire        _shifted_T_67_isTile =
    deqPtr[1] ? _shifted_T_17_isTile : _shifted_T_11_isTile;
  wire        _shifted_T_67_isMtypeWrite =
    deqPtr[1] ? _shifted_T_17_isMtypeWrite : _shifted_T_11_isMtypeWrite;
  wire [31:0] _shifted_T_70_addr = deqPtr[1] ? _shifted_T_20_addr : _shifted_T_14_addr;
  wire [31:0] _shifted_T_70_inst = deqPtr[1] ? _shifted_T_20_inst : _shifted_T_14_inst;
  wire [6:0]  _shifted_T_70_idx = deqPtr[1] ? _shifted_T_20_idx : _shifted_T_14_idx;
  wire        _shifted_T_70_trap = deqPtr[1] ? _shifted_T_20_trap : _shifted_T_14_trap;
  wire        _shifted_T_70_isControlFlow =
    deqPtr[1] ? _shifted_T_20_isControlFlow : _shifted_T_14_isControlFlow;
  wire        _shifted_T_70_isBranch =
    deqPtr[1] ? _shifted_T_20_isBranch : _shifted_T_14_isBranch;
  wire        _shifted_T_70_isVector =
    deqPtr[1] ? _shifted_T_20_isVector : _shifted_T_14_isVector;
  wire        _shifted_T_70_resetsVstart =
    deqPtr[1] ? _shifted_T_20_resetsVstart : _shifted_T_14_resetsVstart;
  wire        _shifted_T_70_linkOk =
    deqPtr[1] ? _shifted_T_20_linkOk : _shifted_T_14_linkOk;
  wire        _shifted_T_70_isEcall =
    deqPtr[1] ? _shifted_T_20_isEcall : _shifted_T_14_isEcall;
  wire        _shifted_T_70_isMpause =
    deqPtr[1] ? _shifted_T_20_isMpause : _shifted_T_14_isMpause;
  wire        _shifted_T_70_isTile =
    deqPtr[1] ? _shifted_T_20_isTile : _shifted_T_14_isTile;
  wire        _shifted_T_70_isMtypeWrite =
    deqPtr[1] ? _shifted_T_20_isMtypeWrite : _shifted_T_14_isMtypeWrite;
  wire [31:0] _shifted_T_73_addr = deqPtr[1] ? _shifted_T_23_addr : _shifted_T_17_addr;
  wire [31:0] _shifted_T_73_inst = deqPtr[1] ? _shifted_T_23_inst : _shifted_T_17_inst;
  wire [6:0]  _shifted_T_73_idx = deqPtr[1] ? _shifted_T_23_idx : _shifted_T_17_idx;
  wire        _shifted_T_73_trap = deqPtr[1] ? _shifted_T_23_trap : _shifted_T_17_trap;
  wire        _shifted_T_73_isControlFlow =
    deqPtr[1] ? _shifted_T_23_isControlFlow : _shifted_T_17_isControlFlow;
  wire        _shifted_T_73_isBranch =
    deqPtr[1] ? _shifted_T_23_isBranch : _shifted_T_17_isBranch;
  wire        _shifted_T_73_isVector =
    deqPtr[1] ? _shifted_T_23_isVector : _shifted_T_17_isVector;
  wire        _shifted_T_73_resetsVstart =
    deqPtr[1] ? _shifted_T_23_resetsVstart : _shifted_T_17_resetsVstart;
  wire        _shifted_T_73_linkOk =
    deqPtr[1] ? _shifted_T_23_linkOk : _shifted_T_17_linkOk;
  wire        _shifted_T_73_isEcall =
    deqPtr[1] ? _shifted_T_23_isEcall : _shifted_T_17_isEcall;
  wire        _shifted_T_73_isMpause =
    deqPtr[1] ? _shifted_T_23_isMpause : _shifted_T_17_isMpause;
  wire        _shifted_T_73_isTile =
    deqPtr[1] ? _shifted_T_23_isTile : _shifted_T_17_isTile;
  wire        _shifted_T_73_isMtypeWrite =
    deqPtr[1] ? _shifted_T_23_isMtypeWrite : _shifted_T_17_isMtypeWrite;
  wire [31:0] _shifted_T_76_addr = deqPtr[1] ? _shifted_T_26_addr : _shifted_T_20_addr;
  wire [31:0] _shifted_T_76_inst = deqPtr[1] ? _shifted_T_26_inst : _shifted_T_20_inst;
  wire [6:0]  _shifted_T_76_idx = deqPtr[1] ? _shifted_T_26_idx : _shifted_T_20_idx;
  wire        _shifted_T_76_trap = deqPtr[1] ? _shifted_T_26_trap : _shifted_T_20_trap;
  wire        _shifted_T_76_isControlFlow =
    deqPtr[1] ? _shifted_T_26_isControlFlow : _shifted_T_20_isControlFlow;
  wire        _shifted_T_76_isBranch =
    deqPtr[1] ? _shifted_T_26_isBranch : _shifted_T_20_isBranch;
  wire        _shifted_T_76_isVector =
    deqPtr[1] ? _shifted_T_26_isVector : _shifted_T_20_isVector;
  wire        _shifted_T_76_resetsVstart =
    deqPtr[1] ? _shifted_T_26_resetsVstart : _shifted_T_20_resetsVstart;
  wire        _shifted_T_76_linkOk =
    deqPtr[1] ? _shifted_T_26_linkOk : _shifted_T_20_linkOk;
  wire        _shifted_T_76_isEcall =
    deqPtr[1] ? _shifted_T_26_isEcall : _shifted_T_20_isEcall;
  wire        _shifted_T_76_isMpause =
    deqPtr[1] ? _shifted_T_26_isMpause : _shifted_T_20_isMpause;
  wire        _shifted_T_76_isTile =
    deqPtr[1] ? _shifted_T_26_isTile : _shifted_T_20_isTile;
  wire        _shifted_T_76_isMtypeWrite =
    deqPtr[1] ? _shifted_T_26_isMtypeWrite : _shifted_T_20_isMtypeWrite;
  wire [31:0] _shifted_T_79_addr = deqPtr[1] ? _shifted_T_29_addr : _shifted_T_23_addr;
  wire [31:0] _shifted_T_79_inst = deqPtr[1] ? _shifted_T_29_inst : _shifted_T_23_inst;
  wire [6:0]  _shifted_T_79_idx = deqPtr[1] ? _shifted_T_29_idx : _shifted_T_23_idx;
  wire        _shifted_T_79_trap = deqPtr[1] ? _shifted_T_29_trap : _shifted_T_23_trap;
  wire        _shifted_T_79_isControlFlow =
    deqPtr[1] ? _shifted_T_29_isControlFlow : _shifted_T_23_isControlFlow;
  wire        _shifted_T_79_isBranch =
    deqPtr[1] ? _shifted_T_29_isBranch : _shifted_T_23_isBranch;
  wire        _shifted_T_79_isVector =
    deqPtr[1] ? _shifted_T_29_isVector : _shifted_T_23_isVector;
  wire        _shifted_T_79_resetsVstart =
    deqPtr[1] ? _shifted_T_29_resetsVstart : _shifted_T_23_resetsVstart;
  wire        _shifted_T_79_linkOk =
    deqPtr[1] ? _shifted_T_29_linkOk : _shifted_T_23_linkOk;
  wire        _shifted_T_79_isEcall =
    deqPtr[1] ? _shifted_T_29_isEcall : _shifted_T_23_isEcall;
  wire        _shifted_T_79_isMpause =
    deqPtr[1] ? _shifted_T_29_isMpause : _shifted_T_23_isMpause;
  wire        _shifted_T_79_isTile =
    deqPtr[1] ? _shifted_T_29_isTile : _shifted_T_23_isTile;
  wire        _shifted_T_79_isMtypeWrite =
    deqPtr[1] ? _shifted_T_29_isMtypeWrite : _shifted_T_23_isMtypeWrite;
  wire [31:0] _shifted_T_82_addr = deqPtr[1] ? _shifted_T_32_addr : _shifted_T_26_addr;
  wire [31:0] _shifted_T_82_inst = deqPtr[1] ? _shifted_T_32_inst : _shifted_T_26_inst;
  wire [6:0]  _shifted_T_82_idx = deqPtr[1] ? _shifted_T_32_idx : _shifted_T_26_idx;
  wire        _shifted_T_82_trap = deqPtr[1] ? _shifted_T_32_trap : _shifted_T_26_trap;
  wire        _shifted_T_82_isControlFlow =
    deqPtr[1] ? _shifted_T_32_isControlFlow : _shifted_T_26_isControlFlow;
  wire        _shifted_T_82_isBranch =
    deqPtr[1] ? _shifted_T_32_isBranch : _shifted_T_26_isBranch;
  wire        _shifted_T_82_isVector =
    deqPtr[1] ? _shifted_T_32_isVector : _shifted_T_26_isVector;
  wire        _shifted_T_82_resetsVstart =
    deqPtr[1] ? _shifted_T_32_resetsVstart : _shifted_T_26_resetsVstart;
  wire        _shifted_T_82_linkOk =
    deqPtr[1] ? _shifted_T_32_linkOk : _shifted_T_26_linkOk;
  wire        _shifted_T_82_isEcall =
    deqPtr[1] ? _shifted_T_32_isEcall : _shifted_T_26_isEcall;
  wire        _shifted_T_82_isMpause =
    deqPtr[1] ? _shifted_T_32_isMpause : _shifted_T_26_isMpause;
  wire        _shifted_T_82_isTile =
    deqPtr[1] ? _shifted_T_32_isTile : _shifted_T_26_isTile;
  wire        _shifted_T_82_isMtypeWrite =
    deqPtr[1] ? _shifted_T_32_isMtypeWrite : _shifted_T_26_isMtypeWrite;
  wire [31:0] _shifted_T_85_addr = deqPtr[1] ? _shifted_T_35_addr : _shifted_T_29_addr;
  wire [31:0] _shifted_T_85_inst = deqPtr[1] ? _shifted_T_35_inst : _shifted_T_29_inst;
  wire [6:0]  _shifted_T_85_idx = deqPtr[1] ? _shifted_T_35_idx : _shifted_T_29_idx;
  wire        _shifted_T_85_trap = deqPtr[1] ? _shifted_T_35_trap : _shifted_T_29_trap;
  wire        _shifted_T_85_isControlFlow =
    deqPtr[1] ? _shifted_T_35_isControlFlow : _shifted_T_29_isControlFlow;
  wire        _shifted_T_85_isBranch =
    deqPtr[1] ? _shifted_T_35_isBranch : _shifted_T_29_isBranch;
  wire        _shifted_T_85_isVector =
    deqPtr[1] ? _shifted_T_35_isVector : _shifted_T_29_isVector;
  wire        _shifted_T_85_resetsVstart =
    deqPtr[1] ? _shifted_T_35_resetsVstart : _shifted_T_29_resetsVstart;
  wire        _shifted_T_85_linkOk =
    deqPtr[1] ? _shifted_T_35_linkOk : _shifted_T_29_linkOk;
  wire        _shifted_T_85_isEcall =
    deqPtr[1] ? _shifted_T_35_isEcall : _shifted_T_29_isEcall;
  wire        _shifted_T_85_isMpause =
    deqPtr[1] ? _shifted_T_35_isMpause : _shifted_T_29_isMpause;
  wire        _shifted_T_85_isTile =
    deqPtr[1] ? _shifted_T_35_isTile : _shifted_T_29_isTile;
  wire        _shifted_T_85_isMtypeWrite =
    deqPtr[1] ? _shifted_T_35_isMtypeWrite : _shifted_T_29_isMtypeWrite;
  wire [31:0] _shifted_T_88_addr = deqPtr[1] ? _shifted_T_38_addr : _shifted_T_32_addr;
  wire [31:0] _shifted_T_88_inst = deqPtr[1] ? _shifted_T_38_inst : _shifted_T_32_inst;
  wire [6:0]  _shifted_T_88_idx = deqPtr[1] ? _shifted_T_38_idx : _shifted_T_32_idx;
  wire        _shifted_T_88_trap = deqPtr[1] ? _shifted_T_38_trap : _shifted_T_32_trap;
  wire        _shifted_T_88_isControlFlow =
    deqPtr[1] ? _shifted_T_38_isControlFlow : _shifted_T_32_isControlFlow;
  wire        _shifted_T_88_isBranch =
    deqPtr[1] ? _shifted_T_38_isBranch : _shifted_T_32_isBranch;
  wire        _shifted_T_88_isVector =
    deqPtr[1] ? _shifted_T_38_isVector : _shifted_T_32_isVector;
  wire        _shifted_T_88_resetsVstart =
    deqPtr[1] ? _shifted_T_38_resetsVstart : _shifted_T_32_resetsVstart;
  wire        _shifted_T_88_linkOk =
    deqPtr[1] ? _shifted_T_38_linkOk : _shifted_T_32_linkOk;
  wire        _shifted_T_88_isEcall =
    deqPtr[1] ? _shifted_T_38_isEcall : _shifted_T_32_isEcall;
  wire        _shifted_T_88_isMpause =
    deqPtr[1] ? _shifted_T_38_isMpause : _shifted_T_32_isMpause;
  wire        _shifted_T_88_isTile =
    deqPtr[1] ? _shifted_T_38_isTile : _shifted_T_32_isTile;
  wire        _shifted_T_88_isMtypeWrite =
    deqPtr[1] ? _shifted_T_38_isMtypeWrite : _shifted_T_32_isMtypeWrite;
  wire [31:0] _shifted_T_91_addr = deqPtr[1] ? _shifted_T_41_addr : _shifted_T_35_addr;
  wire [31:0] _shifted_T_91_inst = deqPtr[1] ? _shifted_T_41_inst : _shifted_T_35_inst;
  wire [6:0]  _shifted_T_91_idx = deqPtr[1] ? _shifted_T_41_idx : _shifted_T_35_idx;
  wire        _shifted_T_91_trap = deqPtr[1] ? _shifted_T_41_trap : _shifted_T_35_trap;
  wire        _shifted_T_91_isControlFlow =
    deqPtr[1] ? _shifted_T_41_isControlFlow : _shifted_T_35_isControlFlow;
  wire        _shifted_T_91_isBranch =
    deqPtr[1] ? _shifted_T_41_isBranch : _shifted_T_35_isBranch;
  wire        _shifted_T_91_isVector =
    deqPtr[1] ? _shifted_T_41_isVector : _shifted_T_35_isVector;
  wire        _shifted_T_91_resetsVstart =
    deqPtr[1] ? _shifted_T_41_resetsVstart : _shifted_T_35_resetsVstart;
  wire        _shifted_T_91_linkOk =
    deqPtr[1] ? _shifted_T_41_linkOk : _shifted_T_35_linkOk;
  wire        _shifted_T_91_isEcall =
    deqPtr[1] ? _shifted_T_41_isEcall : _shifted_T_35_isEcall;
  wire        _shifted_T_91_isMpause =
    deqPtr[1] ? _shifted_T_41_isMpause : _shifted_T_35_isMpause;
  wire        _shifted_T_91_isTile =
    deqPtr[1] ? _shifted_T_41_isTile : _shifted_T_35_isTile;
  wire        _shifted_T_91_isMtypeWrite =
    deqPtr[1] ? _shifted_T_41_isMtypeWrite : _shifted_T_35_isMtypeWrite;
  wire [31:0] _shifted_T_94_addr = deqPtr[1] ? _shifted_T_44_addr : _shifted_T_38_addr;
  wire [31:0] _shifted_T_94_inst = deqPtr[1] ? _shifted_T_44_inst : _shifted_T_38_inst;
  wire [6:0]  _shifted_T_94_idx = deqPtr[1] ? _shifted_T_44_idx : _shifted_T_38_idx;
  wire        _shifted_T_94_trap = deqPtr[1] ? _shifted_T_44_trap : _shifted_T_38_trap;
  wire        _shifted_T_94_isControlFlow =
    deqPtr[1] ? _shifted_T_44_isControlFlow : _shifted_T_38_isControlFlow;
  wire        _shifted_T_94_isBranch =
    deqPtr[1] ? _shifted_T_44_isBranch : _shifted_T_38_isBranch;
  wire        _shifted_T_94_isVector =
    deqPtr[1] ? _shifted_T_44_isVector : _shifted_T_38_isVector;
  wire        _shifted_T_94_resetsVstart =
    deqPtr[1] ? _shifted_T_44_resetsVstart : _shifted_T_38_resetsVstart;
  wire        _shifted_T_94_linkOk =
    deqPtr[1] ? _shifted_T_44_linkOk : _shifted_T_38_linkOk;
  wire        _shifted_T_94_isEcall =
    deqPtr[1] ? _shifted_T_44_isEcall : _shifted_T_38_isEcall;
  wire        _shifted_T_94_isMpause =
    deqPtr[1] ? _shifted_T_44_isMpause : _shifted_T_38_isMpause;
  wire        _shifted_T_94_isTile =
    deqPtr[1] ? _shifted_T_44_isTile : _shifted_T_38_isTile;
  wire        _shifted_T_94_isMtypeWrite =
    deqPtr[1] ? _shifted_T_44_isMtypeWrite : _shifted_T_38_isMtypeWrite;
  wire [31:0] _shifted_T_97_addr = deqPtr[1] ? _shifted_T_47_addr : _shifted_T_41_addr;
  wire [31:0] _shifted_T_97_inst = deqPtr[1] ? _shifted_T_47_inst : _shifted_T_41_inst;
  wire [6:0]  _shifted_T_97_idx = deqPtr[1] ? _shifted_T_47_idx : _shifted_T_41_idx;
  wire        _shifted_T_97_trap = deqPtr[1] ? _shifted_T_47_trap : _shifted_T_41_trap;
  wire        _shifted_T_97_isControlFlow =
    deqPtr[1] ? _shifted_T_47_isControlFlow : _shifted_T_41_isControlFlow;
  wire        _shifted_T_97_isBranch =
    deqPtr[1] ? _shifted_T_47_isBranch : _shifted_T_41_isBranch;
  wire        _shifted_T_97_isVector =
    deqPtr[1] ? _shifted_T_47_isVector : _shifted_T_41_isVector;
  wire        _shifted_T_97_resetsVstart =
    deqPtr[1] ? _shifted_T_47_resetsVstart : _shifted_T_41_resetsVstart;
  wire        _shifted_T_97_linkOk =
    deqPtr[1] ? _shifted_T_47_linkOk : _shifted_T_41_linkOk;
  wire        _shifted_T_97_isEcall =
    deqPtr[1] ? _shifted_T_47_isEcall : _shifted_T_41_isEcall;
  wire        _shifted_T_97_isMpause =
    deqPtr[1] ? _shifted_T_47_isMpause : _shifted_T_41_isMpause;
  wire        _shifted_T_97_isTile =
    deqPtr[1] ? _shifted_T_47_isTile : _shifted_T_41_isTile;
  wire        _shifted_T_97_isMtypeWrite =
    deqPtr[1] ? _shifted_T_47_isMtypeWrite : _shifted_T_41_isMtypeWrite;
  wire [31:0] _shifted_T_100_addr = deqPtr[1] ? _shifted_T_50_addr : _shifted_T_44_addr;
  wire [31:0] _shifted_T_100_inst = deqPtr[1] ? _shifted_T_50_inst : _shifted_T_44_inst;
  wire [6:0]  _shifted_T_100_idx = deqPtr[1] ? _shifted_T_50_idx : _shifted_T_44_idx;
  wire        _shifted_T_100_trap = deqPtr[1] ? _shifted_T_50_trap : _shifted_T_44_trap;
  wire        _shifted_T_100_isControlFlow =
    deqPtr[1] ? _shifted_T_50_isControlFlow : _shifted_T_44_isControlFlow;
  wire        _shifted_T_100_isBranch =
    deqPtr[1] ? _shifted_T_50_isBranch : _shifted_T_44_isBranch;
  wire        _shifted_T_100_isVector =
    deqPtr[1] ? _shifted_T_50_isVector : _shifted_T_44_isVector;
  wire        _shifted_T_100_resetsVstart =
    deqPtr[1] ? _shifted_T_50_resetsVstart : _shifted_T_44_resetsVstart;
  wire        _shifted_T_100_linkOk =
    deqPtr[1] ? _shifted_T_50_linkOk : _shifted_T_44_linkOk;
  wire        _shifted_T_100_isEcall =
    deqPtr[1] ? _shifted_T_50_isEcall : _shifted_T_44_isEcall;
  wire        _shifted_T_100_isMpause =
    deqPtr[1] ? _shifted_T_50_isMpause : _shifted_T_44_isMpause;
  wire        _shifted_T_100_isTile =
    deqPtr[1] ? _shifted_T_50_isTile : _shifted_T_44_isTile;
  wire        _shifted_T_100_isMtypeWrite =
    deqPtr[1] ? _shifted_T_50_isMtypeWrite : _shifted_T_44_isMtypeWrite;
  wire [31:0] _shifted_T_103_addr =
    deqPtr[1]
      ? (deqPtr[2] ? (deqPtr[3] ? buffer_13_addr : buffer_5_addr) : _shifted_T_52_addr)
      : _shifted_T_47_addr;
  wire [31:0] _shifted_T_103_inst =
    deqPtr[1]
      ? (deqPtr[2] ? (deqPtr[3] ? buffer_13_inst : buffer_5_inst) : _shifted_T_52_inst)
      : _shifted_T_47_inst;
  wire [6:0]  _shifted_T_103_idx =
    deqPtr[1]
      ? (deqPtr[2] ? (deqPtr[3] ? buffer_13_idx : buffer_5_idx) : _shifted_T_52_idx)
      : _shifted_T_47_idx;
  wire        _shifted_T_103_trap =
    deqPtr[1]
      ? (deqPtr[2] ? (deqPtr[3] ? buffer_13_trap : buffer_5_trap) : _shifted_T_52_trap)
      : _shifted_T_47_trap;
  wire        _shifted_T_103_isControlFlow =
    deqPtr[1]
      ? (deqPtr[2]
           ? (deqPtr[3] ? buffer_13_isControlFlow : buffer_5_isControlFlow)
           : _shifted_T_52_isControlFlow)
      : _shifted_T_47_isControlFlow;
  wire        _shifted_T_103_isBranch =
    deqPtr[1]
      ? (deqPtr[2]
           ? (deqPtr[3] ? buffer_13_isBranch : buffer_5_isBranch)
           : _shifted_T_52_isBranch)
      : _shifted_T_47_isBranch;
  wire        _shifted_T_103_isVector =
    deqPtr[1]
      ? (deqPtr[2]
           ? (deqPtr[3] ? buffer_13_isVector : buffer_5_isVector)
           : _shifted_T_52_isVector)
      : _shifted_T_47_isVector;
  wire        _shifted_T_103_resetsVstart =
    deqPtr[1]
      ? (deqPtr[2]
           ? (deqPtr[3] ? buffer_13_resetsVstart : buffer_5_resetsVstart)
           : _shifted_T_52_resetsVstart)
      : _shifted_T_47_resetsVstart;
  wire        _shifted_T_103_linkOk =
    deqPtr[1]
      ? (deqPtr[2]
           ? (deqPtr[3] ? buffer_13_linkOk : buffer_5_linkOk)
           : _shifted_T_52_linkOk)
      : _shifted_T_47_linkOk;
  wire        _shifted_T_103_isEcall =
    deqPtr[1]
      ? (deqPtr[2]
           ? (deqPtr[3] ? buffer_13_isEcall : buffer_5_isEcall)
           : _shifted_T_52_isEcall)
      : _shifted_T_47_isEcall;
  wire        _shifted_T_103_isMpause =
    deqPtr[1]
      ? (deqPtr[2]
           ? (deqPtr[3] ? buffer_13_isMpause : buffer_5_isMpause)
           : _shifted_T_52_isMpause)
      : _shifted_T_47_isMpause;
  wire        _shifted_T_103_isTile =
    deqPtr[1]
      ? (deqPtr[2]
           ? (deqPtr[3] ? buffer_13_isTile : buffer_5_isTile)
           : _shifted_T_52_isTile)
      : _shifted_T_47_isTile;
  wire        _shifted_T_103_isMtypeWrite =
    deqPtr[1]
      ? (deqPtr[2]
           ? (deqPtr[3] ? buffer_13_isMtypeWrite : buffer_5_isMtypeWrite)
           : _shifted_T_52_isMtypeWrite)
      : _shifted_T_47_isMtypeWrite;
  wire        matches_isTargetSlot = enqPtr == 4'h0;
  wire        matches_0 = (|io_enqValid) & matches_isTargetSlot;
  wire        matches_1 = (|(io_enqValid[4:1])) & (&enqPtr);
  wire        matches_isTargetSlot_2 = enqPtr == 4'he;
  wire        _matches_T_484 = io_enqValid > 5'h2;
  wire        matches_2 = _matches_T_484 & matches_isTargetSlot_2;
  wire        matches_isTargetSlot_3 = enqPtr == 4'hd;
  wire        matches_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_3;
  wire        matches_isTargetSlot_4 = enqPtr == 4'hc;
  wire        _matches_T_488 = io_enqValid > 5'h4;
  wire        matches_4 = _matches_T_488 & matches_isTargetSlot_4;
  wire        matches_isTargetSlot_5 = enqPtr == 4'hb;
  wire        _matches_T_490 = io_enqValid > 5'h5;
  wire        matches_5 = _matches_T_490 & matches_isTargetSlot_5;
  wire        matches_isTargetSlot_6 = enqPtr == 4'ha;
  wire        _matches_T_492 = io_enqValid > 5'h6;
  wire        matches_6 = _matches_T_492 & matches_isTargetSlot_6;
  wire        matches_isTargetSlot_7 = enqPtr == 4'h9;
  wire        matches_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_7;
  wire        matches_isTargetSlot_8 = enqPtr == 4'h8;
  wire        _matches_T_496 = io_enqValid > 5'h8;
  wire        matches_8 = _matches_T_496 & matches_isTargetSlot_8;
  wire        matches_isTargetSlot_9 = enqPtr == 4'h7;
  wire        _matches_T_498 = io_enqValid > 5'h9;
  wire        matches_9 = _matches_T_498 & matches_isTargetSlot_9;
  wire        matches_isTargetSlot_10 = enqPtr == 4'h6;
  wire        _matches_T_500 = io_enqValid > 5'ha;
  wire        matches_10 = _matches_T_500 & matches_isTargetSlot_10;
  wire        matches_isTargetSlot_11 = enqPtr == 4'h5;
  wire        _matches_T_502 = io_enqValid > 5'hb;
  wire        matches_11 = _matches_T_502 & matches_isTargetSlot_11;
  wire        matches_isTargetSlot_12 = enqPtr == 4'h4;
  wire        _matches_T_504 = io_enqValid > 5'hc;
  wire        matches_12 = _matches_T_504 & matches_isTargetSlot_12;
  wire        matches_isTargetSlot_13 = enqPtr == 4'h3;
  wire        _matches_T_506 = io_enqValid > 5'hd;
  wire        matches_13 = _matches_T_506 & matches_isTargetSlot_13;
  wire        matches_isTargetSlot_14 = enqPtr == 4'h2;
  wire        _matches_T_508 = io_enqValid > 5'he;
  wire        matches_14 = _matches_T_508 & matches_isTargetSlot_14;
  wire        matches_isTargetSlot_15 = enqPtr == 4'h1;
  wire        matches_15 = io_enqValid[4] & matches_isTargetSlot_15;
  wire        matches_1_0 = (|io_enqValid) & matches_isTargetSlot_15;
  wire        matches_1_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot;
  wire        matches_1_2 = _matches_T_484 & (&enqPtr);
  wire        matches_1_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_2;
  wire        matches_1_4 = _matches_T_488 & matches_isTargetSlot_3;
  wire        matches_1_5 = _matches_T_490 & matches_isTargetSlot_4;
  wire        matches_1_6 = _matches_T_492 & matches_isTargetSlot_5;
  wire        matches_1_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_6;
  wire        matches_1_8 = _matches_T_496 & matches_isTargetSlot_7;
  wire        matches_1_9 = _matches_T_498 & matches_isTargetSlot_8;
  wire        matches_1_10 = _matches_T_500 & matches_isTargetSlot_9;
  wire        matches_1_11 = _matches_T_502 & matches_isTargetSlot_10;
  wire        matches_1_12 = _matches_T_504 & matches_isTargetSlot_11;
  wire        matches_1_13 = _matches_T_506 & matches_isTargetSlot_12;
  wire        matches_1_14 = _matches_T_508 & matches_isTargetSlot_13;
  wire        matches_1_15 = io_enqValid[4] & matches_isTargetSlot_14;
  wire        matches_2_0 = (|io_enqValid) & matches_isTargetSlot_14;
  wire        matches_2_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_15;
  wire        matches_2_2 = _matches_T_484 & matches_isTargetSlot;
  wire        matches_2_3 = (|(io_enqValid[4:2])) & (&enqPtr);
  wire        matches_2_4 = _matches_T_488 & matches_isTargetSlot_2;
  wire        matches_2_5 = _matches_T_490 & matches_isTargetSlot_3;
  wire        matches_2_6 = _matches_T_492 & matches_isTargetSlot_4;
  wire        matches_2_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_5;
  wire        matches_2_8 = _matches_T_496 & matches_isTargetSlot_6;
  wire        matches_2_9 = _matches_T_498 & matches_isTargetSlot_7;
  wire        matches_2_10 = _matches_T_500 & matches_isTargetSlot_8;
  wire        matches_2_11 = _matches_T_502 & matches_isTargetSlot_9;
  wire        matches_2_12 = _matches_T_504 & matches_isTargetSlot_10;
  wire        matches_2_13 = _matches_T_506 & matches_isTargetSlot_11;
  wire        matches_2_14 = _matches_T_508 & matches_isTargetSlot_12;
  wire        matches_2_15 = io_enqValid[4] & matches_isTargetSlot_13;
  wire        matches_3_0 = (|io_enqValid) & matches_isTargetSlot_13;
  wire        matches_3_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_14;
  wire        matches_3_2 = _matches_T_484 & matches_isTargetSlot_15;
  wire        matches_3_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot;
  wire        matches_3_4 = _matches_T_488 & (&enqPtr);
  wire        matches_3_5 = _matches_T_490 & matches_isTargetSlot_2;
  wire        matches_3_6 = _matches_T_492 & matches_isTargetSlot_3;
  wire        matches_3_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_4;
  wire        matches_3_8 = _matches_T_496 & matches_isTargetSlot_5;
  wire        matches_3_9 = _matches_T_498 & matches_isTargetSlot_6;
  wire        matches_3_10 = _matches_T_500 & matches_isTargetSlot_7;
  wire        matches_3_11 = _matches_T_502 & matches_isTargetSlot_8;
  wire        matches_3_12 = _matches_T_504 & matches_isTargetSlot_9;
  wire        matches_3_13 = _matches_T_506 & matches_isTargetSlot_10;
  wire        matches_3_14 = _matches_T_508 & matches_isTargetSlot_11;
  wire        matches_3_15 = io_enqValid[4] & matches_isTargetSlot_12;
  wire        matches_4_0 = (|io_enqValid) & matches_isTargetSlot_12;
  wire        matches_4_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_13;
  wire        matches_4_2 = _matches_T_484 & matches_isTargetSlot_14;
  wire        matches_4_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_15;
  wire        matches_4_4 = _matches_T_488 & matches_isTargetSlot;
  wire        matches_4_5 = _matches_T_490 & (&enqPtr);
  wire        matches_4_6 = _matches_T_492 & matches_isTargetSlot_2;
  wire        matches_4_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_3;
  wire        matches_4_8 = _matches_T_496 & matches_isTargetSlot_4;
  wire        matches_4_9 = _matches_T_498 & matches_isTargetSlot_5;
  wire        matches_4_10 = _matches_T_500 & matches_isTargetSlot_6;
  wire        matches_4_11 = _matches_T_502 & matches_isTargetSlot_7;
  wire        matches_4_12 = _matches_T_504 & matches_isTargetSlot_8;
  wire        matches_4_13 = _matches_T_506 & matches_isTargetSlot_9;
  wire        matches_4_14 = _matches_T_508 & matches_isTargetSlot_10;
  wire        matches_4_15 = io_enqValid[4] & matches_isTargetSlot_11;
  wire        matches_5_0 = (|io_enqValid) & matches_isTargetSlot_11;
  wire        matches_5_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_12;
  wire        matches_5_2 = _matches_T_484 & matches_isTargetSlot_13;
  wire        matches_5_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_14;
  wire        matches_5_4 = _matches_T_488 & matches_isTargetSlot_15;
  wire        matches_5_5 = _matches_T_490 & matches_isTargetSlot;
  wire        matches_5_6 = _matches_T_492 & (&enqPtr);
  wire        matches_5_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_2;
  wire        matches_5_8 = _matches_T_496 & matches_isTargetSlot_3;
  wire        matches_5_9 = _matches_T_498 & matches_isTargetSlot_4;
  wire        matches_5_10 = _matches_T_500 & matches_isTargetSlot_5;
  wire        matches_5_11 = _matches_T_502 & matches_isTargetSlot_6;
  wire        matches_5_12 = _matches_T_504 & matches_isTargetSlot_7;
  wire        matches_5_13 = _matches_T_506 & matches_isTargetSlot_8;
  wire        matches_5_14 = _matches_T_508 & matches_isTargetSlot_9;
  wire        matches_5_15 = io_enqValid[4] & matches_isTargetSlot_10;
  wire        matches_6_0 = (|io_enqValid) & matches_isTargetSlot_10;
  wire        matches_6_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_11;
  wire        matches_6_2 = _matches_T_484 & matches_isTargetSlot_12;
  wire        matches_6_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_13;
  wire        matches_6_4 = _matches_T_488 & matches_isTargetSlot_14;
  wire        matches_6_5 = _matches_T_490 & matches_isTargetSlot_15;
  wire        matches_6_6 = _matches_T_492 & matches_isTargetSlot;
  wire        matches_6_7 = (|(io_enqValid[4:3])) & (&enqPtr);
  wire        matches_6_8 = _matches_T_496 & matches_isTargetSlot_2;
  wire        matches_6_9 = _matches_T_498 & matches_isTargetSlot_3;
  wire        matches_6_10 = _matches_T_500 & matches_isTargetSlot_4;
  wire        matches_6_11 = _matches_T_502 & matches_isTargetSlot_5;
  wire        matches_6_12 = _matches_T_504 & matches_isTargetSlot_6;
  wire        matches_6_13 = _matches_T_506 & matches_isTargetSlot_7;
  wire        matches_6_14 = _matches_T_508 & matches_isTargetSlot_8;
  wire        matches_6_15 = io_enqValid[4] & matches_isTargetSlot_9;
  wire        matches_7_0 = (|io_enqValid) & matches_isTargetSlot_9;
  wire        matches_7_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_10;
  wire        matches_7_2 = _matches_T_484 & matches_isTargetSlot_11;
  wire        matches_7_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_12;
  wire        matches_7_4 = _matches_T_488 & matches_isTargetSlot_13;
  wire        matches_7_5 = _matches_T_490 & matches_isTargetSlot_14;
  wire        matches_7_6 = _matches_T_492 & matches_isTargetSlot_15;
  wire        matches_7_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot;
  wire        matches_7_8 = _matches_T_496 & (&enqPtr);
  wire        matches_7_9 = _matches_T_498 & matches_isTargetSlot_2;
  wire        matches_7_10 = _matches_T_500 & matches_isTargetSlot_3;
  wire        matches_7_11 = _matches_T_502 & matches_isTargetSlot_4;
  wire        matches_7_12 = _matches_T_504 & matches_isTargetSlot_5;
  wire        matches_7_13 = _matches_T_506 & matches_isTargetSlot_6;
  wire        matches_7_14 = _matches_T_508 & matches_isTargetSlot_7;
  wire        matches_7_15 = io_enqValid[4] & matches_isTargetSlot_8;
  wire        matches_8_0 = (|io_enqValid) & matches_isTargetSlot_8;
  wire        matches_8_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_9;
  wire        matches_8_2 = _matches_T_484 & matches_isTargetSlot_10;
  wire        matches_8_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_11;
  wire        matches_8_4 = _matches_T_488 & matches_isTargetSlot_12;
  wire        matches_8_5 = _matches_T_490 & matches_isTargetSlot_13;
  wire        matches_8_6 = _matches_T_492 & matches_isTargetSlot_14;
  wire        matches_8_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_15;
  wire        matches_8_8 = _matches_T_496 & matches_isTargetSlot;
  wire        matches_8_9 = _matches_T_498 & (&enqPtr);
  wire        matches_8_10 = _matches_T_500 & matches_isTargetSlot_2;
  wire        matches_8_11 = _matches_T_502 & matches_isTargetSlot_3;
  wire        matches_8_12 = _matches_T_504 & matches_isTargetSlot_4;
  wire        matches_8_13 = _matches_T_506 & matches_isTargetSlot_5;
  wire        matches_8_14 = _matches_T_508 & matches_isTargetSlot_6;
  wire        matches_8_15 = io_enqValid[4] & matches_isTargetSlot_7;
  wire        matches_9_0 = (|io_enqValid) & matches_isTargetSlot_7;
  wire        matches_9_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_8;
  wire        matches_9_2 = _matches_T_484 & matches_isTargetSlot_9;
  wire        matches_9_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_10;
  wire        matches_9_4 = _matches_T_488 & matches_isTargetSlot_11;
  wire        matches_9_5 = _matches_T_490 & matches_isTargetSlot_12;
  wire        matches_9_6 = _matches_T_492 & matches_isTargetSlot_13;
  wire        matches_9_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_14;
  wire        matches_9_8 = _matches_T_496 & matches_isTargetSlot_15;
  wire        matches_9_9 = _matches_T_498 & matches_isTargetSlot;
  wire        matches_9_10 = _matches_T_500 & (&enqPtr);
  wire        matches_9_11 = _matches_T_502 & matches_isTargetSlot_2;
  wire        matches_9_12 = _matches_T_504 & matches_isTargetSlot_3;
  wire        matches_9_13 = _matches_T_506 & matches_isTargetSlot_4;
  wire        matches_9_14 = _matches_T_508 & matches_isTargetSlot_5;
  wire        matches_9_15 = io_enqValid[4] & matches_isTargetSlot_6;
  wire        matches_10_0 = (|io_enqValid) & matches_isTargetSlot_6;
  wire        matches_10_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_7;
  wire        matches_10_2 = _matches_T_484 & matches_isTargetSlot_8;
  wire        matches_10_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_9;
  wire        matches_10_4 = _matches_T_488 & matches_isTargetSlot_10;
  wire        matches_10_5 = _matches_T_490 & matches_isTargetSlot_11;
  wire        matches_10_6 = _matches_T_492 & matches_isTargetSlot_12;
  wire        matches_10_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_13;
  wire        matches_10_8 = _matches_T_496 & matches_isTargetSlot_14;
  wire        matches_10_9 = _matches_T_498 & matches_isTargetSlot_15;
  wire        matches_10_10 = _matches_T_500 & matches_isTargetSlot;
  wire        matches_10_11 = _matches_T_502 & (&enqPtr);
  wire        matches_10_12 = _matches_T_504 & matches_isTargetSlot_2;
  wire        matches_10_13 = _matches_T_506 & matches_isTargetSlot_3;
  wire        matches_10_14 = _matches_T_508 & matches_isTargetSlot_4;
  wire        matches_10_15 = io_enqValid[4] & matches_isTargetSlot_5;
  wire        matches_11_0 = (|io_enqValid) & matches_isTargetSlot_5;
  wire        matches_11_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_6;
  wire        matches_11_2 = _matches_T_484 & matches_isTargetSlot_7;
  wire        matches_11_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_8;
  wire        matches_11_4 = _matches_T_488 & matches_isTargetSlot_9;
  wire        matches_11_5 = _matches_T_490 & matches_isTargetSlot_10;
  wire        matches_11_6 = _matches_T_492 & matches_isTargetSlot_11;
  wire        matches_11_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_12;
  wire        matches_11_8 = _matches_T_496 & matches_isTargetSlot_13;
  wire        matches_11_9 = _matches_T_498 & matches_isTargetSlot_14;
  wire        matches_11_10 = _matches_T_500 & matches_isTargetSlot_15;
  wire        matches_11_11 = _matches_T_502 & matches_isTargetSlot;
  wire        matches_11_12 = _matches_T_504 & (&enqPtr);
  wire        matches_11_13 = _matches_T_506 & matches_isTargetSlot_2;
  wire        matches_11_14 = _matches_T_508 & matches_isTargetSlot_3;
  wire        matches_11_15 = io_enqValid[4] & matches_isTargetSlot_4;
  wire        matches_12_0 = (|io_enqValid) & matches_isTargetSlot_4;
  wire        matches_12_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_5;
  wire        matches_12_2 = _matches_T_484 & matches_isTargetSlot_6;
  wire        matches_12_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_7;
  wire        matches_12_4 = _matches_T_488 & matches_isTargetSlot_8;
  wire        matches_12_5 = _matches_T_490 & matches_isTargetSlot_9;
  wire        matches_12_6 = _matches_T_492 & matches_isTargetSlot_10;
  wire        matches_12_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_11;
  wire        matches_12_8 = _matches_T_496 & matches_isTargetSlot_12;
  wire        matches_12_9 = _matches_T_498 & matches_isTargetSlot_13;
  wire        matches_12_10 = _matches_T_500 & matches_isTargetSlot_14;
  wire        matches_12_11 = _matches_T_502 & matches_isTargetSlot_15;
  wire        matches_12_12 = _matches_T_504 & matches_isTargetSlot;
  wire        matches_12_13 = _matches_T_506 & (&enqPtr);
  wire        matches_12_14 = _matches_T_508 & matches_isTargetSlot_2;
  wire        matches_12_15 = io_enqValid[4] & matches_isTargetSlot_3;
  wire        matches_13_0 = (|io_enqValid) & matches_isTargetSlot_3;
  wire        matches_13_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_4;
  wire        matches_13_2 = _matches_T_484 & matches_isTargetSlot_5;
  wire        matches_13_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_6;
  wire        matches_13_4 = _matches_T_488 & matches_isTargetSlot_7;
  wire        matches_13_5 = _matches_T_490 & matches_isTargetSlot_8;
  wire        matches_13_6 = _matches_T_492 & matches_isTargetSlot_9;
  wire        matches_13_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_10;
  wire        matches_13_8 = _matches_T_496 & matches_isTargetSlot_11;
  wire        matches_13_9 = _matches_T_498 & matches_isTargetSlot_12;
  wire        matches_13_10 = _matches_T_500 & matches_isTargetSlot_13;
  wire        matches_13_11 = _matches_T_502 & matches_isTargetSlot_14;
  wire        matches_13_12 = _matches_T_504 & matches_isTargetSlot_15;
  wire        matches_13_13 = _matches_T_506 & matches_isTargetSlot;
  wire        matches_13_14 = _matches_T_508 & (&enqPtr);
  wire        matches_13_15 = io_enqValid[4] & matches_isTargetSlot_2;
  wire        matches_14_0 = (|io_enqValid) & matches_isTargetSlot_2;
  wire        matches_14_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_3;
  wire        matches_14_2 = _matches_T_484 & matches_isTargetSlot_4;
  wire        matches_14_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_5;
  wire        matches_14_4 = _matches_T_488 & matches_isTargetSlot_6;
  wire        matches_14_5 = _matches_T_490 & matches_isTargetSlot_7;
  wire        matches_14_6 = _matches_T_492 & matches_isTargetSlot_8;
  wire        matches_14_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_9;
  wire        matches_14_8 = _matches_T_496 & matches_isTargetSlot_10;
  wire        matches_14_9 = _matches_T_498 & matches_isTargetSlot_11;
  wire        matches_14_10 = _matches_T_500 & matches_isTargetSlot_12;
  wire        matches_14_11 = _matches_T_502 & matches_isTargetSlot_13;
  wire        matches_14_12 = _matches_T_504 & matches_isTargetSlot_14;
  wire        matches_14_13 = _matches_T_506 & matches_isTargetSlot_15;
  wire        matches_14_14 = _matches_T_508 & matches_isTargetSlot;
  wire        matches_14_15 = io_enqValid[4] & (&enqPtr);
  wire        matches_15_0 = (|io_enqValid) & (&enqPtr);
  wire        matches_15_1 = (|(io_enqValid[4:1])) & matches_isTargetSlot_2;
  wire        matches_15_2 = _matches_T_484 & matches_isTargetSlot_3;
  wire        matches_15_3 = (|(io_enqValid[4:2])) & matches_isTargetSlot_4;
  wire        matches_15_4 = _matches_T_488 & matches_isTargetSlot_5;
  wire        matches_15_5 = _matches_T_490 & matches_isTargetSlot_6;
  wire        matches_15_6 = _matches_T_492 & matches_isTargetSlot_7;
  wire        matches_15_7 = (|(io_enqValid[4:3])) & matches_isTargetSlot_8;
  wire        matches_15_8 = _matches_T_496 & matches_isTargetSlot_9;
  wire        matches_15_9 = _matches_T_498 & matches_isTargetSlot_10;
  wire        matches_15_10 = _matches_T_500 & matches_isTargetSlot_11;
  wire        matches_15_11 = _matches_T_502 & matches_isTargetSlot_12;
  wire        matches_15_12 = _matches_T_504 & matches_isTargetSlot_13;
  wire        matches_15_13 = _matches_T_506 & matches_isTargetSlot_14;
  wire        matches_15_14 = _matches_T_508 & matches_isTargetSlot_15;
  wire        matches_15_15 = io_enqValid[4] & matches_isTargetSlot;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      buffer_0_addr <= 32'h0;
      buffer_0_inst <= 32'h0;
      buffer_0_idx <= 7'h0;
      buffer_0_trap <= 1'h0;
      buffer_0_isControlFlow <= 1'h0;
      buffer_0_isBranch <= 1'h0;
      buffer_0_isVector <= 1'h0;
      buffer_0_resetsVstart <= 1'h0;
      buffer_0_linkOk <= 1'h0;
      buffer_0_isEcall <= 1'h0;
      buffer_0_isMpause <= 1'h0;
      buffer_0_isTile <= 1'h0;
      buffer_0_isMtypeWrite <= 1'h0;
      buffer_1_addr <= 32'h0;
      buffer_1_inst <= 32'h0;
      buffer_1_idx <= 7'h0;
      buffer_1_trap <= 1'h0;
      buffer_1_isControlFlow <= 1'h0;
      buffer_1_isBranch <= 1'h0;
      buffer_1_isVector <= 1'h0;
      buffer_1_resetsVstart <= 1'h0;
      buffer_1_linkOk <= 1'h0;
      buffer_1_isEcall <= 1'h0;
      buffer_1_isMpause <= 1'h0;
      buffer_1_isTile <= 1'h0;
      buffer_1_isMtypeWrite <= 1'h0;
      buffer_2_addr <= 32'h0;
      buffer_2_inst <= 32'h0;
      buffer_2_idx <= 7'h0;
      buffer_2_trap <= 1'h0;
      buffer_2_isControlFlow <= 1'h0;
      buffer_2_isBranch <= 1'h0;
      buffer_2_isVector <= 1'h0;
      buffer_2_resetsVstart <= 1'h0;
      buffer_2_linkOk <= 1'h0;
      buffer_2_isEcall <= 1'h0;
      buffer_2_isMpause <= 1'h0;
      buffer_2_isTile <= 1'h0;
      buffer_2_isMtypeWrite <= 1'h0;
      buffer_3_addr <= 32'h0;
      buffer_3_inst <= 32'h0;
      buffer_3_idx <= 7'h0;
      buffer_3_trap <= 1'h0;
      buffer_3_isControlFlow <= 1'h0;
      buffer_3_isBranch <= 1'h0;
      buffer_3_isVector <= 1'h0;
      buffer_3_resetsVstart <= 1'h0;
      buffer_3_linkOk <= 1'h0;
      buffer_3_isEcall <= 1'h0;
      buffer_3_isMpause <= 1'h0;
      buffer_3_isTile <= 1'h0;
      buffer_3_isMtypeWrite <= 1'h0;
      buffer_4_addr <= 32'h0;
      buffer_4_inst <= 32'h0;
      buffer_4_idx <= 7'h0;
      buffer_4_trap <= 1'h0;
      buffer_4_isControlFlow <= 1'h0;
      buffer_4_isBranch <= 1'h0;
      buffer_4_isVector <= 1'h0;
      buffer_4_resetsVstart <= 1'h0;
      buffer_4_linkOk <= 1'h0;
      buffer_4_isEcall <= 1'h0;
      buffer_4_isMpause <= 1'h0;
      buffer_4_isTile <= 1'h0;
      buffer_4_isMtypeWrite <= 1'h0;
      buffer_5_addr <= 32'h0;
      buffer_5_inst <= 32'h0;
      buffer_5_idx <= 7'h0;
      buffer_5_trap <= 1'h0;
      buffer_5_isControlFlow <= 1'h0;
      buffer_5_isBranch <= 1'h0;
      buffer_5_isVector <= 1'h0;
      buffer_5_resetsVstart <= 1'h0;
      buffer_5_linkOk <= 1'h0;
      buffer_5_isEcall <= 1'h0;
      buffer_5_isMpause <= 1'h0;
      buffer_5_isTile <= 1'h0;
      buffer_5_isMtypeWrite <= 1'h0;
      buffer_6_addr <= 32'h0;
      buffer_6_inst <= 32'h0;
      buffer_6_idx <= 7'h0;
      buffer_6_trap <= 1'h0;
      buffer_6_isControlFlow <= 1'h0;
      buffer_6_isBranch <= 1'h0;
      buffer_6_isVector <= 1'h0;
      buffer_6_resetsVstart <= 1'h0;
      buffer_6_linkOk <= 1'h0;
      buffer_6_isEcall <= 1'h0;
      buffer_6_isMpause <= 1'h0;
      buffer_6_isTile <= 1'h0;
      buffer_6_isMtypeWrite <= 1'h0;
      buffer_7_addr <= 32'h0;
      buffer_7_inst <= 32'h0;
      buffer_7_idx <= 7'h0;
      buffer_7_trap <= 1'h0;
      buffer_7_isControlFlow <= 1'h0;
      buffer_7_isBranch <= 1'h0;
      buffer_7_isVector <= 1'h0;
      buffer_7_resetsVstart <= 1'h0;
      buffer_7_linkOk <= 1'h0;
      buffer_7_isEcall <= 1'h0;
      buffer_7_isMpause <= 1'h0;
      buffer_7_isTile <= 1'h0;
      buffer_7_isMtypeWrite <= 1'h0;
      buffer_8_addr <= 32'h0;
      buffer_8_inst <= 32'h0;
      buffer_8_idx <= 7'h0;
      buffer_8_trap <= 1'h0;
      buffer_8_isControlFlow <= 1'h0;
      buffer_8_isBranch <= 1'h0;
      buffer_8_isVector <= 1'h0;
      buffer_8_resetsVstart <= 1'h0;
      buffer_8_linkOk <= 1'h0;
      buffer_8_isEcall <= 1'h0;
      buffer_8_isMpause <= 1'h0;
      buffer_8_isTile <= 1'h0;
      buffer_8_isMtypeWrite <= 1'h0;
      buffer_9_addr <= 32'h0;
      buffer_9_inst <= 32'h0;
      buffer_9_idx <= 7'h0;
      buffer_9_trap <= 1'h0;
      buffer_9_isControlFlow <= 1'h0;
      buffer_9_isBranch <= 1'h0;
      buffer_9_isVector <= 1'h0;
      buffer_9_resetsVstart <= 1'h0;
      buffer_9_linkOk <= 1'h0;
      buffer_9_isEcall <= 1'h0;
      buffer_9_isMpause <= 1'h0;
      buffer_9_isTile <= 1'h0;
      buffer_9_isMtypeWrite <= 1'h0;
      buffer_10_addr <= 32'h0;
      buffer_10_inst <= 32'h0;
      buffer_10_idx <= 7'h0;
      buffer_10_trap <= 1'h0;
      buffer_10_isControlFlow <= 1'h0;
      buffer_10_isBranch <= 1'h0;
      buffer_10_isVector <= 1'h0;
      buffer_10_resetsVstart <= 1'h0;
      buffer_10_linkOk <= 1'h0;
      buffer_10_isEcall <= 1'h0;
      buffer_10_isMpause <= 1'h0;
      buffer_10_isTile <= 1'h0;
      buffer_10_isMtypeWrite <= 1'h0;
      buffer_11_addr <= 32'h0;
      buffer_11_inst <= 32'h0;
      buffer_11_idx <= 7'h0;
      buffer_11_trap <= 1'h0;
      buffer_11_isControlFlow <= 1'h0;
      buffer_11_isBranch <= 1'h0;
      buffer_11_isVector <= 1'h0;
      buffer_11_resetsVstart <= 1'h0;
      buffer_11_linkOk <= 1'h0;
      buffer_11_isEcall <= 1'h0;
      buffer_11_isMpause <= 1'h0;
      buffer_11_isTile <= 1'h0;
      buffer_11_isMtypeWrite <= 1'h0;
      buffer_12_addr <= 32'h0;
      buffer_12_inst <= 32'h0;
      buffer_12_idx <= 7'h0;
      buffer_12_trap <= 1'h0;
      buffer_12_isControlFlow <= 1'h0;
      buffer_12_isBranch <= 1'h0;
      buffer_12_isVector <= 1'h0;
      buffer_12_resetsVstart <= 1'h0;
      buffer_12_linkOk <= 1'h0;
      buffer_12_isEcall <= 1'h0;
      buffer_12_isMpause <= 1'h0;
      buffer_12_isTile <= 1'h0;
      buffer_12_isMtypeWrite <= 1'h0;
      buffer_13_addr <= 32'h0;
      buffer_13_inst <= 32'h0;
      buffer_13_idx <= 7'h0;
      buffer_13_trap <= 1'h0;
      buffer_13_isControlFlow <= 1'h0;
      buffer_13_isBranch <= 1'h0;
      buffer_13_isVector <= 1'h0;
      buffer_13_resetsVstart <= 1'h0;
      buffer_13_linkOk <= 1'h0;
      buffer_13_isEcall <= 1'h0;
      buffer_13_isMpause <= 1'h0;
      buffer_13_isTile <= 1'h0;
      buffer_13_isMtypeWrite <= 1'h0;
      buffer_14_addr <= 32'h0;
      buffer_14_inst <= 32'h0;
      buffer_14_idx <= 7'h0;
      buffer_14_trap <= 1'h0;
      buffer_14_isControlFlow <= 1'h0;
      buffer_14_isBranch <= 1'h0;
      buffer_14_isVector <= 1'h0;
      buffer_14_resetsVstart <= 1'h0;
      buffer_14_linkOk <= 1'h0;
      buffer_14_isEcall <= 1'h0;
      buffer_14_isMpause <= 1'h0;
      buffer_14_isTile <= 1'h0;
      buffer_14_isMtypeWrite <= 1'h0;
      buffer_15_addr <= 32'h0;
      buffer_15_inst <= 32'h0;
      buffer_15_idx <= 7'h0;
      buffer_15_trap <= 1'h0;
      buffer_15_isControlFlow <= 1'h0;
      buffer_15_isBranch <= 1'h0;
      buffer_15_isVector <= 1'h0;
      buffer_15_resetsVstart <= 1'h0;
      buffer_15_linkOk <= 1'h0;
      buffer_15_isEcall <= 1'h0;
      buffer_15_isMpause <= 1'h0;
      buffer_15_isTile <= 1'h0;
      buffer_15_isMtypeWrite <= 1'h0;
      enqPtr <= 4'h0;
      deqPtr <= 4'h0;
      nEnqueued <= 5'h0;
    end
    else begin
      if (|{matches_15,
            matches_14,
            matches_13,
            matches_12,
            matches_11,
            matches_10,
            matches_9,
            matches_8,
            matches_7,
            matches_6,
            matches_5,
            matches_4,
            matches_3,
            matches_2,
            matches_1,
            matches_0}) begin
        buffer_0_addr <=
          (matches_0 ? io_enqData_0_addr : 32'h0)
          | (matches_1 ? io_enqData_1_addr : 32'h0)
          | (matches_2 ? io_enqData_2_addr : 32'h0)
          | (matches_3 ? io_enqData_3_addr : 32'h0)
          | (matches_4 ? io_enqData_4_addr : 32'h0)
          | (matches_5 ? io_enqData_5_addr : 32'h0)
          | (matches_6 ? io_enqData_6_addr : 32'h0)
          | (matches_7 ? io_enqData_7_addr : 32'h0)
          | (matches_8 ? io_enqData_8_addr : 32'h0)
          | (matches_9 ? io_enqData_9_addr : 32'h0)
          | (matches_10 ? io_enqData_10_addr : 32'h0)
          | (matches_11 ? io_enqData_11_addr : 32'h0)
          | (matches_12 ? io_enqData_12_addr : 32'h0)
          | (matches_13 ? io_enqData_13_addr : 32'h0)
          | (matches_14 ? io_enqData_14_addr : 32'h0)
          | (matches_15 ? io_enqData_15_addr : 32'h0);
        buffer_0_inst <=
          (matches_0 ? io_enqData_0_inst : 32'h0)
          | (matches_1 ? io_enqData_1_inst : 32'h0)
          | (matches_2 ? io_enqData_2_inst : 32'h0)
          | (matches_3 ? io_enqData_3_inst : 32'h0)
          | (matches_4 ? io_enqData_4_inst : 32'h0)
          | (matches_5 ? io_enqData_5_inst : 32'h0)
          | (matches_6 ? io_enqData_6_inst : 32'h0)
          | (matches_7 ? io_enqData_7_inst : 32'h0)
          | (matches_8 ? io_enqData_8_inst : 32'h0)
          | (matches_9 ? io_enqData_9_inst : 32'h0)
          | (matches_10 ? io_enqData_10_inst : 32'h0)
          | (matches_11 ? io_enqData_11_inst : 32'h0)
          | (matches_12 ? io_enqData_12_inst : 32'h0)
          | (matches_13 ? io_enqData_13_inst : 32'h0)
          | (matches_14 ? io_enqData_14_inst : 32'h0)
          | (matches_15 ? io_enqData_15_inst : 32'h0);
        buffer_0_idx <=
          (matches_0 ? io_enqData_0_idx : 7'h0) | (matches_1 ? io_enqData_1_idx : 7'h0)
          | (matches_2 ? io_enqData_2_idx : 7'h0) | (matches_3 ? io_enqData_3_idx : 7'h0)
          | (matches_4 ? io_enqData_4_idx : 7'h0) | (matches_5 ? io_enqData_5_idx : 7'h0)
          | (matches_6 ? io_enqData_6_idx : 7'h0) | (matches_7 ? io_enqData_7_idx : 7'h0)
          | (matches_8 ? io_enqData_8_idx : 7'h0) | (matches_9 ? io_enqData_9_idx : 7'h0)
          | (matches_10 ? io_enqData_10_idx : 7'h0)
          | (matches_11 ? io_enqData_11_idx : 7'h0)
          | (matches_12 ? io_enqData_12_idx : 7'h0)
          | (matches_13 ? io_enqData_13_idx : 7'h0)
          | (matches_14 ? io_enqData_14_idx : 7'h0)
          | (matches_15 ? io_enqData_15_idx : 7'h0);
        buffer_0_trap <=
          matches_0 & io_enqData_0_trap | matches_1 & io_enqData_1_trap | matches_2
          & io_enqData_2_trap | matches_3 & io_enqData_3_trap | matches_4
          & io_enqData_4_trap | matches_5 & io_enqData_5_trap | matches_6
          & io_enqData_6_trap | matches_7 & io_enqData_7_trap | matches_8
          & io_enqData_8_trap | matches_9 & io_enqData_9_trap | matches_10
          & io_enqData_10_trap | matches_11 & io_enqData_11_trap | matches_12
          & io_enqData_12_trap | matches_13 & io_enqData_13_trap | matches_14
          & io_enqData_14_trap | matches_15 & io_enqData_15_trap;
        buffer_0_isControlFlow <=
          matches_0 & io_enqData_0_isControlFlow | matches_1 & io_enqData_1_isControlFlow
          | matches_2 & io_enqData_2_isControlFlow | matches_3
          & io_enqData_3_isControlFlow | matches_4 & io_enqData_4_isControlFlow
          | matches_5 & io_enqData_5_isControlFlow | matches_6
          & io_enqData_6_isControlFlow | matches_7 & io_enqData_7_isControlFlow
          | matches_8 & io_enqData_8_isControlFlow | matches_9
          & io_enqData_9_isControlFlow | matches_10 & io_enqData_10_isControlFlow
          | matches_11 & io_enqData_11_isControlFlow | matches_12
          & io_enqData_12_isControlFlow | matches_13 & io_enqData_13_isControlFlow
          | matches_14 & io_enqData_14_isControlFlow | matches_15
          & io_enqData_15_isControlFlow;
        buffer_0_isBranch <=
          matches_0 & io_enqData_0_isBranch | matches_1 & io_enqData_1_isBranch
          | matches_2 & io_enqData_2_isBranch | matches_3 & io_enqData_3_isBranch
          | matches_4 & io_enqData_4_isBranch | matches_5 & io_enqData_5_isBranch
          | matches_6 & io_enqData_6_isBranch | matches_7 & io_enqData_7_isBranch
          | matches_8 & io_enqData_8_isBranch | matches_9 & io_enqData_9_isBranch
          | matches_10 & io_enqData_10_isBranch | matches_11 & io_enqData_11_isBranch
          | matches_12 & io_enqData_12_isBranch | matches_13 & io_enqData_13_isBranch
          | matches_14 & io_enqData_14_isBranch | matches_15 & io_enqData_15_isBranch;
        buffer_0_isVector <=
          matches_0 & io_enqData_0_isVector | matches_1 & io_enqData_1_isVector
          | matches_2 & io_enqData_2_isVector | matches_3 & io_enqData_3_isVector
          | matches_4 & io_enqData_4_isVector | matches_5 & io_enqData_5_isVector
          | matches_6 & io_enqData_6_isVector | matches_7 & io_enqData_7_isVector
          | matches_8 & io_enqData_8_isVector | matches_9 & io_enqData_9_isVector
          | matches_10 & io_enqData_10_isVector | matches_11 & io_enqData_11_isVector
          | matches_12 & io_enqData_12_isVector | matches_13 & io_enqData_13_isVector
          | matches_14 & io_enqData_14_isVector | matches_15 & io_enqData_15_isVector;
        buffer_0_resetsVstart <=
          matches_0 & io_enqData_0_resetsVstart | matches_1 & io_enqData_1_resetsVstart
          | matches_2 & io_enqData_2_resetsVstart | matches_3 & io_enqData_3_resetsVstart
          | matches_4 & io_enqData_4_resetsVstart | matches_5 & io_enqData_5_resetsVstart
          | matches_6 & io_enqData_6_resetsVstart | matches_7 & io_enqData_7_resetsVstart
          | matches_8 & io_enqData_8_resetsVstart | matches_9 & io_enqData_9_resetsVstart
          | matches_10 & io_enqData_10_resetsVstart | matches_11
          & io_enqData_11_resetsVstart | matches_12 & io_enqData_12_resetsVstart
          | matches_13 & io_enqData_13_resetsVstart | matches_14
          & io_enqData_14_resetsVstart | matches_15 & io_enqData_15_resetsVstart;
        buffer_0_linkOk <=
          matches_0 & io_enqData_0_linkOk | matches_1 & io_enqData_1_linkOk | matches_2
          & io_enqData_2_linkOk | matches_3 & io_enqData_3_linkOk | matches_4
          & io_enqData_4_linkOk | matches_5 & io_enqData_5_linkOk | matches_6
          & io_enqData_6_linkOk | matches_7 & io_enqData_7_linkOk | matches_8
          & io_enqData_8_linkOk | matches_9 & io_enqData_9_linkOk | matches_10
          & io_enqData_10_linkOk | matches_11 & io_enqData_11_linkOk | matches_12
          & io_enqData_12_linkOk | matches_13 & io_enqData_13_linkOk | matches_14
          & io_enqData_14_linkOk | matches_15 & io_enqData_15_linkOk;
        buffer_0_isEcall <=
          matches_0 & io_enqData_0_isEcall | matches_1 & io_enqData_1_isEcall | matches_2
          & io_enqData_2_isEcall | matches_3 & io_enqData_3_isEcall | matches_4
          & io_enqData_4_isEcall | matches_5 & io_enqData_5_isEcall | matches_6
          & io_enqData_6_isEcall | matches_7 & io_enqData_7_isEcall | matches_8
          & io_enqData_8_isEcall | matches_9 & io_enqData_9_isEcall | matches_10
          & io_enqData_10_isEcall | matches_11 & io_enqData_11_isEcall | matches_12
          & io_enqData_12_isEcall | matches_13 & io_enqData_13_isEcall | matches_14
          & io_enqData_14_isEcall | matches_15 & io_enqData_15_isEcall;
        buffer_0_isMpause <=
          matches_0 & io_enqData_0_isMpause | matches_1 & io_enqData_1_isMpause
          | matches_2 & io_enqData_2_isMpause | matches_3 & io_enqData_3_isMpause
          | matches_4 & io_enqData_4_isMpause | matches_5 & io_enqData_5_isMpause
          | matches_6 & io_enqData_6_isMpause | matches_7 & io_enqData_7_isMpause
          | matches_8 & io_enqData_8_isMpause | matches_9 & io_enqData_9_isMpause
          | matches_10 & io_enqData_10_isMpause | matches_11 & io_enqData_11_isMpause
          | matches_12 & io_enqData_12_isMpause | matches_13 & io_enqData_13_isMpause
          | matches_14 & io_enqData_14_isMpause | matches_15 & io_enqData_15_isMpause;
        buffer_0_isTile <=
          matches_0 & io_enqData_0_isTile | matches_1 & io_enqData_1_isTile | matches_2
          & io_enqData_2_isTile | matches_3 & io_enqData_3_isTile | matches_4
          & io_enqData_4_isTile | matches_5 & io_enqData_5_isTile | matches_6
          & io_enqData_6_isTile | matches_7 & io_enqData_7_isTile | matches_8
          & io_enqData_8_isTile | matches_9 & io_enqData_9_isTile | matches_10
          & io_enqData_10_isTile | matches_11 & io_enqData_11_isTile | matches_12
          & io_enqData_12_isTile | matches_13 & io_enqData_13_isTile | matches_14
          & io_enqData_14_isTile | matches_15 & io_enqData_15_isTile;
        buffer_0_isMtypeWrite <=
          matches_0 & io_enqData_0_isMtypeWrite | matches_1 & io_enqData_1_isMtypeWrite
          | matches_2 & io_enqData_2_isMtypeWrite | matches_3 & io_enqData_3_isMtypeWrite
          | matches_4 & io_enqData_4_isMtypeWrite | matches_5 & io_enqData_5_isMtypeWrite
          | matches_6 & io_enqData_6_isMtypeWrite | matches_7 & io_enqData_7_isMtypeWrite
          | matches_8 & io_enqData_8_isMtypeWrite | matches_9 & io_enqData_9_isMtypeWrite
          | matches_10 & io_enqData_10_isMtypeWrite | matches_11
          & io_enqData_11_isMtypeWrite | matches_12 & io_enqData_12_isMtypeWrite
          | matches_13 & io_enqData_13_isMtypeWrite | matches_14
          & io_enqData_14_isMtypeWrite | matches_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_1_15,
            matches_1_14,
            matches_1_13,
            matches_1_12,
            matches_1_11,
            matches_1_10,
            matches_1_9,
            matches_1_8,
            matches_1_7,
            matches_1_6,
            matches_1_5,
            matches_1_4,
            matches_1_3,
            matches_1_2,
            matches_1_1,
            matches_1_0}) begin
        buffer_1_addr <=
          (matches_1_0 ? io_enqData_0_addr : 32'h0)
          | (matches_1_1 ? io_enqData_1_addr : 32'h0)
          | (matches_1_2 ? io_enqData_2_addr : 32'h0)
          | (matches_1_3 ? io_enqData_3_addr : 32'h0)
          | (matches_1_4 ? io_enqData_4_addr : 32'h0)
          | (matches_1_5 ? io_enqData_5_addr : 32'h0)
          | (matches_1_6 ? io_enqData_6_addr : 32'h0)
          | (matches_1_7 ? io_enqData_7_addr : 32'h0)
          | (matches_1_8 ? io_enqData_8_addr : 32'h0)
          | (matches_1_9 ? io_enqData_9_addr : 32'h0)
          | (matches_1_10 ? io_enqData_10_addr : 32'h0)
          | (matches_1_11 ? io_enqData_11_addr : 32'h0)
          | (matches_1_12 ? io_enqData_12_addr : 32'h0)
          | (matches_1_13 ? io_enqData_13_addr : 32'h0)
          | (matches_1_14 ? io_enqData_14_addr : 32'h0)
          | (matches_1_15 ? io_enqData_15_addr : 32'h0);
        buffer_1_inst <=
          (matches_1_0 ? io_enqData_0_inst : 32'h0)
          | (matches_1_1 ? io_enqData_1_inst : 32'h0)
          | (matches_1_2 ? io_enqData_2_inst : 32'h0)
          | (matches_1_3 ? io_enqData_3_inst : 32'h0)
          | (matches_1_4 ? io_enqData_4_inst : 32'h0)
          | (matches_1_5 ? io_enqData_5_inst : 32'h0)
          | (matches_1_6 ? io_enqData_6_inst : 32'h0)
          | (matches_1_7 ? io_enqData_7_inst : 32'h0)
          | (matches_1_8 ? io_enqData_8_inst : 32'h0)
          | (matches_1_9 ? io_enqData_9_inst : 32'h0)
          | (matches_1_10 ? io_enqData_10_inst : 32'h0)
          | (matches_1_11 ? io_enqData_11_inst : 32'h0)
          | (matches_1_12 ? io_enqData_12_inst : 32'h0)
          | (matches_1_13 ? io_enqData_13_inst : 32'h0)
          | (matches_1_14 ? io_enqData_14_inst : 32'h0)
          | (matches_1_15 ? io_enqData_15_inst : 32'h0);
        buffer_1_idx <=
          (matches_1_0 ? io_enqData_0_idx : 7'h0)
          | (matches_1_1 ? io_enqData_1_idx : 7'h0)
          | (matches_1_2 ? io_enqData_2_idx : 7'h0)
          | (matches_1_3 ? io_enqData_3_idx : 7'h0)
          | (matches_1_4 ? io_enqData_4_idx : 7'h0)
          | (matches_1_5 ? io_enqData_5_idx : 7'h0)
          | (matches_1_6 ? io_enqData_6_idx : 7'h0)
          | (matches_1_7 ? io_enqData_7_idx : 7'h0)
          | (matches_1_8 ? io_enqData_8_idx : 7'h0)
          | (matches_1_9 ? io_enqData_9_idx : 7'h0)
          | (matches_1_10 ? io_enqData_10_idx : 7'h0)
          | (matches_1_11 ? io_enqData_11_idx : 7'h0)
          | (matches_1_12 ? io_enqData_12_idx : 7'h0)
          | (matches_1_13 ? io_enqData_13_idx : 7'h0)
          | (matches_1_14 ? io_enqData_14_idx : 7'h0)
          | (matches_1_15 ? io_enqData_15_idx : 7'h0);
        buffer_1_trap <=
          matches_1_0 & io_enqData_0_trap | matches_1_1 & io_enqData_1_trap | matches_1_2
          & io_enqData_2_trap | matches_1_3 & io_enqData_3_trap | matches_1_4
          & io_enqData_4_trap | matches_1_5 & io_enqData_5_trap | matches_1_6
          & io_enqData_6_trap | matches_1_7 & io_enqData_7_trap | matches_1_8
          & io_enqData_8_trap | matches_1_9 & io_enqData_9_trap | matches_1_10
          & io_enqData_10_trap | matches_1_11 & io_enqData_11_trap | matches_1_12
          & io_enqData_12_trap | matches_1_13 & io_enqData_13_trap | matches_1_14
          & io_enqData_14_trap | matches_1_15 & io_enqData_15_trap;
        buffer_1_isControlFlow <=
          matches_1_0 & io_enqData_0_isControlFlow | matches_1_1
          & io_enqData_1_isControlFlow | matches_1_2 & io_enqData_2_isControlFlow
          | matches_1_3 & io_enqData_3_isControlFlow | matches_1_4
          & io_enqData_4_isControlFlow | matches_1_5 & io_enqData_5_isControlFlow
          | matches_1_6 & io_enqData_6_isControlFlow | matches_1_7
          & io_enqData_7_isControlFlow | matches_1_8 & io_enqData_8_isControlFlow
          | matches_1_9 & io_enqData_9_isControlFlow | matches_1_10
          & io_enqData_10_isControlFlow | matches_1_11 & io_enqData_11_isControlFlow
          | matches_1_12 & io_enqData_12_isControlFlow | matches_1_13
          & io_enqData_13_isControlFlow | matches_1_14 & io_enqData_14_isControlFlow
          | matches_1_15 & io_enqData_15_isControlFlow;
        buffer_1_isBranch <=
          matches_1_0 & io_enqData_0_isBranch | matches_1_1 & io_enqData_1_isBranch
          | matches_1_2 & io_enqData_2_isBranch | matches_1_3 & io_enqData_3_isBranch
          | matches_1_4 & io_enqData_4_isBranch | matches_1_5 & io_enqData_5_isBranch
          | matches_1_6 & io_enqData_6_isBranch | matches_1_7 & io_enqData_7_isBranch
          | matches_1_8 & io_enqData_8_isBranch | matches_1_9 & io_enqData_9_isBranch
          | matches_1_10 & io_enqData_10_isBranch | matches_1_11 & io_enqData_11_isBranch
          | matches_1_12 & io_enqData_12_isBranch | matches_1_13 & io_enqData_13_isBranch
          | matches_1_14 & io_enqData_14_isBranch | matches_1_15 & io_enqData_15_isBranch;
        buffer_1_isVector <=
          matches_1_0 & io_enqData_0_isVector | matches_1_1 & io_enqData_1_isVector
          | matches_1_2 & io_enqData_2_isVector | matches_1_3 & io_enqData_3_isVector
          | matches_1_4 & io_enqData_4_isVector | matches_1_5 & io_enqData_5_isVector
          | matches_1_6 & io_enqData_6_isVector | matches_1_7 & io_enqData_7_isVector
          | matches_1_8 & io_enqData_8_isVector | matches_1_9 & io_enqData_9_isVector
          | matches_1_10 & io_enqData_10_isVector | matches_1_11 & io_enqData_11_isVector
          | matches_1_12 & io_enqData_12_isVector | matches_1_13 & io_enqData_13_isVector
          | matches_1_14 & io_enqData_14_isVector | matches_1_15 & io_enqData_15_isVector;
        buffer_1_resetsVstart <=
          matches_1_0 & io_enqData_0_resetsVstart | matches_1_1
          & io_enqData_1_resetsVstart | matches_1_2 & io_enqData_2_resetsVstart
          | matches_1_3 & io_enqData_3_resetsVstart | matches_1_4
          & io_enqData_4_resetsVstart | matches_1_5 & io_enqData_5_resetsVstart
          | matches_1_6 & io_enqData_6_resetsVstart | matches_1_7
          & io_enqData_7_resetsVstart | matches_1_8 & io_enqData_8_resetsVstart
          | matches_1_9 & io_enqData_9_resetsVstart | matches_1_10
          & io_enqData_10_resetsVstart | matches_1_11 & io_enqData_11_resetsVstart
          | matches_1_12 & io_enqData_12_resetsVstart | matches_1_13
          & io_enqData_13_resetsVstart | matches_1_14 & io_enqData_14_resetsVstart
          | matches_1_15 & io_enqData_15_resetsVstart;
        buffer_1_linkOk <=
          matches_1_0 & io_enqData_0_linkOk | matches_1_1 & io_enqData_1_linkOk
          | matches_1_2 & io_enqData_2_linkOk | matches_1_3 & io_enqData_3_linkOk
          | matches_1_4 & io_enqData_4_linkOk | matches_1_5 & io_enqData_5_linkOk
          | matches_1_6 & io_enqData_6_linkOk | matches_1_7 & io_enqData_7_linkOk
          | matches_1_8 & io_enqData_8_linkOk | matches_1_9 & io_enqData_9_linkOk
          | matches_1_10 & io_enqData_10_linkOk | matches_1_11 & io_enqData_11_linkOk
          | matches_1_12 & io_enqData_12_linkOk | matches_1_13 & io_enqData_13_linkOk
          | matches_1_14 & io_enqData_14_linkOk | matches_1_15 & io_enqData_15_linkOk;
        buffer_1_isEcall <=
          matches_1_0 & io_enqData_0_isEcall | matches_1_1 & io_enqData_1_isEcall
          | matches_1_2 & io_enqData_2_isEcall | matches_1_3 & io_enqData_3_isEcall
          | matches_1_4 & io_enqData_4_isEcall | matches_1_5 & io_enqData_5_isEcall
          | matches_1_6 & io_enqData_6_isEcall | matches_1_7 & io_enqData_7_isEcall
          | matches_1_8 & io_enqData_8_isEcall | matches_1_9 & io_enqData_9_isEcall
          | matches_1_10 & io_enqData_10_isEcall | matches_1_11 & io_enqData_11_isEcall
          | matches_1_12 & io_enqData_12_isEcall | matches_1_13 & io_enqData_13_isEcall
          | matches_1_14 & io_enqData_14_isEcall | matches_1_15 & io_enqData_15_isEcall;
        buffer_1_isMpause <=
          matches_1_0 & io_enqData_0_isMpause | matches_1_1 & io_enqData_1_isMpause
          | matches_1_2 & io_enqData_2_isMpause | matches_1_3 & io_enqData_3_isMpause
          | matches_1_4 & io_enqData_4_isMpause | matches_1_5 & io_enqData_5_isMpause
          | matches_1_6 & io_enqData_6_isMpause | matches_1_7 & io_enqData_7_isMpause
          | matches_1_8 & io_enqData_8_isMpause | matches_1_9 & io_enqData_9_isMpause
          | matches_1_10 & io_enqData_10_isMpause | matches_1_11 & io_enqData_11_isMpause
          | matches_1_12 & io_enqData_12_isMpause | matches_1_13 & io_enqData_13_isMpause
          | matches_1_14 & io_enqData_14_isMpause | matches_1_15 & io_enqData_15_isMpause;
        buffer_1_isTile <=
          matches_1_0 & io_enqData_0_isTile | matches_1_1 & io_enqData_1_isTile
          | matches_1_2 & io_enqData_2_isTile | matches_1_3 & io_enqData_3_isTile
          | matches_1_4 & io_enqData_4_isTile | matches_1_5 & io_enqData_5_isTile
          | matches_1_6 & io_enqData_6_isTile | matches_1_7 & io_enqData_7_isTile
          | matches_1_8 & io_enqData_8_isTile | matches_1_9 & io_enqData_9_isTile
          | matches_1_10 & io_enqData_10_isTile | matches_1_11 & io_enqData_11_isTile
          | matches_1_12 & io_enqData_12_isTile | matches_1_13 & io_enqData_13_isTile
          | matches_1_14 & io_enqData_14_isTile | matches_1_15 & io_enqData_15_isTile;
        buffer_1_isMtypeWrite <=
          matches_1_0 & io_enqData_0_isMtypeWrite | matches_1_1
          & io_enqData_1_isMtypeWrite | matches_1_2 & io_enqData_2_isMtypeWrite
          | matches_1_3 & io_enqData_3_isMtypeWrite | matches_1_4
          & io_enqData_4_isMtypeWrite | matches_1_5 & io_enqData_5_isMtypeWrite
          | matches_1_6 & io_enqData_6_isMtypeWrite | matches_1_7
          & io_enqData_7_isMtypeWrite | matches_1_8 & io_enqData_8_isMtypeWrite
          | matches_1_9 & io_enqData_9_isMtypeWrite | matches_1_10
          & io_enqData_10_isMtypeWrite | matches_1_11 & io_enqData_11_isMtypeWrite
          | matches_1_12 & io_enqData_12_isMtypeWrite | matches_1_13
          & io_enqData_13_isMtypeWrite | matches_1_14 & io_enqData_14_isMtypeWrite
          | matches_1_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_2_15,
            matches_2_14,
            matches_2_13,
            matches_2_12,
            matches_2_11,
            matches_2_10,
            matches_2_9,
            matches_2_8,
            matches_2_7,
            matches_2_6,
            matches_2_5,
            matches_2_4,
            matches_2_3,
            matches_2_2,
            matches_2_1,
            matches_2_0}) begin
        buffer_2_addr <=
          (matches_2_0 ? io_enqData_0_addr : 32'h0)
          | (matches_2_1 ? io_enqData_1_addr : 32'h0)
          | (matches_2_2 ? io_enqData_2_addr : 32'h0)
          | (matches_2_3 ? io_enqData_3_addr : 32'h0)
          | (matches_2_4 ? io_enqData_4_addr : 32'h0)
          | (matches_2_5 ? io_enqData_5_addr : 32'h0)
          | (matches_2_6 ? io_enqData_6_addr : 32'h0)
          | (matches_2_7 ? io_enqData_7_addr : 32'h0)
          | (matches_2_8 ? io_enqData_8_addr : 32'h0)
          | (matches_2_9 ? io_enqData_9_addr : 32'h0)
          | (matches_2_10 ? io_enqData_10_addr : 32'h0)
          | (matches_2_11 ? io_enqData_11_addr : 32'h0)
          | (matches_2_12 ? io_enqData_12_addr : 32'h0)
          | (matches_2_13 ? io_enqData_13_addr : 32'h0)
          | (matches_2_14 ? io_enqData_14_addr : 32'h0)
          | (matches_2_15 ? io_enqData_15_addr : 32'h0);
        buffer_2_inst <=
          (matches_2_0 ? io_enqData_0_inst : 32'h0)
          | (matches_2_1 ? io_enqData_1_inst : 32'h0)
          | (matches_2_2 ? io_enqData_2_inst : 32'h0)
          | (matches_2_3 ? io_enqData_3_inst : 32'h0)
          | (matches_2_4 ? io_enqData_4_inst : 32'h0)
          | (matches_2_5 ? io_enqData_5_inst : 32'h0)
          | (matches_2_6 ? io_enqData_6_inst : 32'h0)
          | (matches_2_7 ? io_enqData_7_inst : 32'h0)
          | (matches_2_8 ? io_enqData_8_inst : 32'h0)
          | (matches_2_9 ? io_enqData_9_inst : 32'h0)
          | (matches_2_10 ? io_enqData_10_inst : 32'h0)
          | (matches_2_11 ? io_enqData_11_inst : 32'h0)
          | (matches_2_12 ? io_enqData_12_inst : 32'h0)
          | (matches_2_13 ? io_enqData_13_inst : 32'h0)
          | (matches_2_14 ? io_enqData_14_inst : 32'h0)
          | (matches_2_15 ? io_enqData_15_inst : 32'h0);
        buffer_2_idx <=
          (matches_2_0 ? io_enqData_0_idx : 7'h0)
          | (matches_2_1 ? io_enqData_1_idx : 7'h0)
          | (matches_2_2 ? io_enqData_2_idx : 7'h0)
          | (matches_2_3 ? io_enqData_3_idx : 7'h0)
          | (matches_2_4 ? io_enqData_4_idx : 7'h0)
          | (matches_2_5 ? io_enqData_5_idx : 7'h0)
          | (matches_2_6 ? io_enqData_6_idx : 7'h0)
          | (matches_2_7 ? io_enqData_7_idx : 7'h0)
          | (matches_2_8 ? io_enqData_8_idx : 7'h0)
          | (matches_2_9 ? io_enqData_9_idx : 7'h0)
          | (matches_2_10 ? io_enqData_10_idx : 7'h0)
          | (matches_2_11 ? io_enqData_11_idx : 7'h0)
          | (matches_2_12 ? io_enqData_12_idx : 7'h0)
          | (matches_2_13 ? io_enqData_13_idx : 7'h0)
          | (matches_2_14 ? io_enqData_14_idx : 7'h0)
          | (matches_2_15 ? io_enqData_15_idx : 7'h0);
        buffer_2_trap <=
          matches_2_0 & io_enqData_0_trap | matches_2_1 & io_enqData_1_trap | matches_2_2
          & io_enqData_2_trap | matches_2_3 & io_enqData_3_trap | matches_2_4
          & io_enqData_4_trap | matches_2_5 & io_enqData_5_trap | matches_2_6
          & io_enqData_6_trap | matches_2_7 & io_enqData_7_trap | matches_2_8
          & io_enqData_8_trap | matches_2_9 & io_enqData_9_trap | matches_2_10
          & io_enqData_10_trap | matches_2_11 & io_enqData_11_trap | matches_2_12
          & io_enqData_12_trap | matches_2_13 & io_enqData_13_trap | matches_2_14
          & io_enqData_14_trap | matches_2_15 & io_enqData_15_trap;
        buffer_2_isControlFlow <=
          matches_2_0 & io_enqData_0_isControlFlow | matches_2_1
          & io_enqData_1_isControlFlow | matches_2_2 & io_enqData_2_isControlFlow
          | matches_2_3 & io_enqData_3_isControlFlow | matches_2_4
          & io_enqData_4_isControlFlow | matches_2_5 & io_enqData_5_isControlFlow
          | matches_2_6 & io_enqData_6_isControlFlow | matches_2_7
          & io_enqData_7_isControlFlow | matches_2_8 & io_enqData_8_isControlFlow
          | matches_2_9 & io_enqData_9_isControlFlow | matches_2_10
          & io_enqData_10_isControlFlow | matches_2_11 & io_enqData_11_isControlFlow
          | matches_2_12 & io_enqData_12_isControlFlow | matches_2_13
          & io_enqData_13_isControlFlow | matches_2_14 & io_enqData_14_isControlFlow
          | matches_2_15 & io_enqData_15_isControlFlow;
        buffer_2_isBranch <=
          matches_2_0 & io_enqData_0_isBranch | matches_2_1 & io_enqData_1_isBranch
          | matches_2_2 & io_enqData_2_isBranch | matches_2_3 & io_enqData_3_isBranch
          | matches_2_4 & io_enqData_4_isBranch | matches_2_5 & io_enqData_5_isBranch
          | matches_2_6 & io_enqData_6_isBranch | matches_2_7 & io_enqData_7_isBranch
          | matches_2_8 & io_enqData_8_isBranch | matches_2_9 & io_enqData_9_isBranch
          | matches_2_10 & io_enqData_10_isBranch | matches_2_11 & io_enqData_11_isBranch
          | matches_2_12 & io_enqData_12_isBranch | matches_2_13 & io_enqData_13_isBranch
          | matches_2_14 & io_enqData_14_isBranch | matches_2_15 & io_enqData_15_isBranch;
        buffer_2_isVector <=
          matches_2_0 & io_enqData_0_isVector | matches_2_1 & io_enqData_1_isVector
          | matches_2_2 & io_enqData_2_isVector | matches_2_3 & io_enqData_3_isVector
          | matches_2_4 & io_enqData_4_isVector | matches_2_5 & io_enqData_5_isVector
          | matches_2_6 & io_enqData_6_isVector | matches_2_7 & io_enqData_7_isVector
          | matches_2_8 & io_enqData_8_isVector | matches_2_9 & io_enqData_9_isVector
          | matches_2_10 & io_enqData_10_isVector | matches_2_11 & io_enqData_11_isVector
          | matches_2_12 & io_enqData_12_isVector | matches_2_13 & io_enqData_13_isVector
          | matches_2_14 & io_enqData_14_isVector | matches_2_15 & io_enqData_15_isVector;
        buffer_2_resetsVstart <=
          matches_2_0 & io_enqData_0_resetsVstart | matches_2_1
          & io_enqData_1_resetsVstart | matches_2_2 & io_enqData_2_resetsVstart
          | matches_2_3 & io_enqData_3_resetsVstart | matches_2_4
          & io_enqData_4_resetsVstart | matches_2_5 & io_enqData_5_resetsVstart
          | matches_2_6 & io_enqData_6_resetsVstart | matches_2_7
          & io_enqData_7_resetsVstart | matches_2_8 & io_enqData_8_resetsVstart
          | matches_2_9 & io_enqData_9_resetsVstart | matches_2_10
          & io_enqData_10_resetsVstart | matches_2_11 & io_enqData_11_resetsVstart
          | matches_2_12 & io_enqData_12_resetsVstart | matches_2_13
          & io_enqData_13_resetsVstart | matches_2_14 & io_enqData_14_resetsVstart
          | matches_2_15 & io_enqData_15_resetsVstart;
        buffer_2_linkOk <=
          matches_2_0 & io_enqData_0_linkOk | matches_2_1 & io_enqData_1_linkOk
          | matches_2_2 & io_enqData_2_linkOk | matches_2_3 & io_enqData_3_linkOk
          | matches_2_4 & io_enqData_4_linkOk | matches_2_5 & io_enqData_5_linkOk
          | matches_2_6 & io_enqData_6_linkOk | matches_2_7 & io_enqData_7_linkOk
          | matches_2_8 & io_enqData_8_linkOk | matches_2_9 & io_enqData_9_linkOk
          | matches_2_10 & io_enqData_10_linkOk | matches_2_11 & io_enqData_11_linkOk
          | matches_2_12 & io_enqData_12_linkOk | matches_2_13 & io_enqData_13_linkOk
          | matches_2_14 & io_enqData_14_linkOk | matches_2_15 & io_enqData_15_linkOk;
        buffer_2_isEcall <=
          matches_2_0 & io_enqData_0_isEcall | matches_2_1 & io_enqData_1_isEcall
          | matches_2_2 & io_enqData_2_isEcall | matches_2_3 & io_enqData_3_isEcall
          | matches_2_4 & io_enqData_4_isEcall | matches_2_5 & io_enqData_5_isEcall
          | matches_2_6 & io_enqData_6_isEcall | matches_2_7 & io_enqData_7_isEcall
          | matches_2_8 & io_enqData_8_isEcall | matches_2_9 & io_enqData_9_isEcall
          | matches_2_10 & io_enqData_10_isEcall | matches_2_11 & io_enqData_11_isEcall
          | matches_2_12 & io_enqData_12_isEcall | matches_2_13 & io_enqData_13_isEcall
          | matches_2_14 & io_enqData_14_isEcall | matches_2_15 & io_enqData_15_isEcall;
        buffer_2_isMpause <=
          matches_2_0 & io_enqData_0_isMpause | matches_2_1 & io_enqData_1_isMpause
          | matches_2_2 & io_enqData_2_isMpause | matches_2_3 & io_enqData_3_isMpause
          | matches_2_4 & io_enqData_4_isMpause | matches_2_5 & io_enqData_5_isMpause
          | matches_2_6 & io_enqData_6_isMpause | matches_2_7 & io_enqData_7_isMpause
          | matches_2_8 & io_enqData_8_isMpause | matches_2_9 & io_enqData_9_isMpause
          | matches_2_10 & io_enqData_10_isMpause | matches_2_11 & io_enqData_11_isMpause
          | matches_2_12 & io_enqData_12_isMpause | matches_2_13 & io_enqData_13_isMpause
          | matches_2_14 & io_enqData_14_isMpause | matches_2_15 & io_enqData_15_isMpause;
        buffer_2_isTile <=
          matches_2_0 & io_enqData_0_isTile | matches_2_1 & io_enqData_1_isTile
          | matches_2_2 & io_enqData_2_isTile | matches_2_3 & io_enqData_3_isTile
          | matches_2_4 & io_enqData_4_isTile | matches_2_5 & io_enqData_5_isTile
          | matches_2_6 & io_enqData_6_isTile | matches_2_7 & io_enqData_7_isTile
          | matches_2_8 & io_enqData_8_isTile | matches_2_9 & io_enqData_9_isTile
          | matches_2_10 & io_enqData_10_isTile | matches_2_11 & io_enqData_11_isTile
          | matches_2_12 & io_enqData_12_isTile | matches_2_13 & io_enqData_13_isTile
          | matches_2_14 & io_enqData_14_isTile | matches_2_15 & io_enqData_15_isTile;
        buffer_2_isMtypeWrite <=
          matches_2_0 & io_enqData_0_isMtypeWrite | matches_2_1
          & io_enqData_1_isMtypeWrite | matches_2_2 & io_enqData_2_isMtypeWrite
          | matches_2_3 & io_enqData_3_isMtypeWrite | matches_2_4
          & io_enqData_4_isMtypeWrite | matches_2_5 & io_enqData_5_isMtypeWrite
          | matches_2_6 & io_enqData_6_isMtypeWrite | matches_2_7
          & io_enqData_7_isMtypeWrite | matches_2_8 & io_enqData_8_isMtypeWrite
          | matches_2_9 & io_enqData_9_isMtypeWrite | matches_2_10
          & io_enqData_10_isMtypeWrite | matches_2_11 & io_enqData_11_isMtypeWrite
          | matches_2_12 & io_enqData_12_isMtypeWrite | matches_2_13
          & io_enqData_13_isMtypeWrite | matches_2_14 & io_enqData_14_isMtypeWrite
          | matches_2_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_3_15,
            matches_3_14,
            matches_3_13,
            matches_3_12,
            matches_3_11,
            matches_3_10,
            matches_3_9,
            matches_3_8,
            matches_3_7,
            matches_3_6,
            matches_3_5,
            matches_3_4,
            matches_3_3,
            matches_3_2,
            matches_3_1,
            matches_3_0}) begin
        buffer_3_addr <=
          (matches_3_0 ? io_enqData_0_addr : 32'h0)
          | (matches_3_1 ? io_enqData_1_addr : 32'h0)
          | (matches_3_2 ? io_enqData_2_addr : 32'h0)
          | (matches_3_3 ? io_enqData_3_addr : 32'h0)
          | (matches_3_4 ? io_enqData_4_addr : 32'h0)
          | (matches_3_5 ? io_enqData_5_addr : 32'h0)
          | (matches_3_6 ? io_enqData_6_addr : 32'h0)
          | (matches_3_7 ? io_enqData_7_addr : 32'h0)
          | (matches_3_8 ? io_enqData_8_addr : 32'h0)
          | (matches_3_9 ? io_enqData_9_addr : 32'h0)
          | (matches_3_10 ? io_enqData_10_addr : 32'h0)
          | (matches_3_11 ? io_enqData_11_addr : 32'h0)
          | (matches_3_12 ? io_enqData_12_addr : 32'h0)
          | (matches_3_13 ? io_enqData_13_addr : 32'h0)
          | (matches_3_14 ? io_enqData_14_addr : 32'h0)
          | (matches_3_15 ? io_enqData_15_addr : 32'h0);
        buffer_3_inst <=
          (matches_3_0 ? io_enqData_0_inst : 32'h0)
          | (matches_3_1 ? io_enqData_1_inst : 32'h0)
          | (matches_3_2 ? io_enqData_2_inst : 32'h0)
          | (matches_3_3 ? io_enqData_3_inst : 32'h0)
          | (matches_3_4 ? io_enqData_4_inst : 32'h0)
          | (matches_3_5 ? io_enqData_5_inst : 32'h0)
          | (matches_3_6 ? io_enqData_6_inst : 32'h0)
          | (matches_3_7 ? io_enqData_7_inst : 32'h0)
          | (matches_3_8 ? io_enqData_8_inst : 32'h0)
          | (matches_3_9 ? io_enqData_9_inst : 32'h0)
          | (matches_3_10 ? io_enqData_10_inst : 32'h0)
          | (matches_3_11 ? io_enqData_11_inst : 32'h0)
          | (matches_3_12 ? io_enqData_12_inst : 32'h0)
          | (matches_3_13 ? io_enqData_13_inst : 32'h0)
          | (matches_3_14 ? io_enqData_14_inst : 32'h0)
          | (matches_3_15 ? io_enqData_15_inst : 32'h0);
        buffer_3_idx <=
          (matches_3_0 ? io_enqData_0_idx : 7'h0)
          | (matches_3_1 ? io_enqData_1_idx : 7'h0)
          | (matches_3_2 ? io_enqData_2_idx : 7'h0)
          | (matches_3_3 ? io_enqData_3_idx : 7'h0)
          | (matches_3_4 ? io_enqData_4_idx : 7'h0)
          | (matches_3_5 ? io_enqData_5_idx : 7'h0)
          | (matches_3_6 ? io_enqData_6_idx : 7'h0)
          | (matches_3_7 ? io_enqData_7_idx : 7'h0)
          | (matches_3_8 ? io_enqData_8_idx : 7'h0)
          | (matches_3_9 ? io_enqData_9_idx : 7'h0)
          | (matches_3_10 ? io_enqData_10_idx : 7'h0)
          | (matches_3_11 ? io_enqData_11_idx : 7'h0)
          | (matches_3_12 ? io_enqData_12_idx : 7'h0)
          | (matches_3_13 ? io_enqData_13_idx : 7'h0)
          | (matches_3_14 ? io_enqData_14_idx : 7'h0)
          | (matches_3_15 ? io_enqData_15_idx : 7'h0);
        buffer_3_trap <=
          matches_3_0 & io_enqData_0_trap | matches_3_1 & io_enqData_1_trap | matches_3_2
          & io_enqData_2_trap | matches_3_3 & io_enqData_3_trap | matches_3_4
          & io_enqData_4_trap | matches_3_5 & io_enqData_5_trap | matches_3_6
          & io_enqData_6_trap | matches_3_7 & io_enqData_7_trap | matches_3_8
          & io_enqData_8_trap | matches_3_9 & io_enqData_9_trap | matches_3_10
          & io_enqData_10_trap | matches_3_11 & io_enqData_11_trap | matches_3_12
          & io_enqData_12_trap | matches_3_13 & io_enqData_13_trap | matches_3_14
          & io_enqData_14_trap | matches_3_15 & io_enqData_15_trap;
        buffer_3_isControlFlow <=
          matches_3_0 & io_enqData_0_isControlFlow | matches_3_1
          & io_enqData_1_isControlFlow | matches_3_2 & io_enqData_2_isControlFlow
          | matches_3_3 & io_enqData_3_isControlFlow | matches_3_4
          & io_enqData_4_isControlFlow | matches_3_5 & io_enqData_5_isControlFlow
          | matches_3_6 & io_enqData_6_isControlFlow | matches_3_7
          & io_enqData_7_isControlFlow | matches_3_8 & io_enqData_8_isControlFlow
          | matches_3_9 & io_enqData_9_isControlFlow | matches_3_10
          & io_enqData_10_isControlFlow | matches_3_11 & io_enqData_11_isControlFlow
          | matches_3_12 & io_enqData_12_isControlFlow | matches_3_13
          & io_enqData_13_isControlFlow | matches_3_14 & io_enqData_14_isControlFlow
          | matches_3_15 & io_enqData_15_isControlFlow;
        buffer_3_isBranch <=
          matches_3_0 & io_enqData_0_isBranch | matches_3_1 & io_enqData_1_isBranch
          | matches_3_2 & io_enqData_2_isBranch | matches_3_3 & io_enqData_3_isBranch
          | matches_3_4 & io_enqData_4_isBranch | matches_3_5 & io_enqData_5_isBranch
          | matches_3_6 & io_enqData_6_isBranch | matches_3_7 & io_enqData_7_isBranch
          | matches_3_8 & io_enqData_8_isBranch | matches_3_9 & io_enqData_9_isBranch
          | matches_3_10 & io_enqData_10_isBranch | matches_3_11 & io_enqData_11_isBranch
          | matches_3_12 & io_enqData_12_isBranch | matches_3_13 & io_enqData_13_isBranch
          | matches_3_14 & io_enqData_14_isBranch | matches_3_15 & io_enqData_15_isBranch;
        buffer_3_isVector <=
          matches_3_0 & io_enqData_0_isVector | matches_3_1 & io_enqData_1_isVector
          | matches_3_2 & io_enqData_2_isVector | matches_3_3 & io_enqData_3_isVector
          | matches_3_4 & io_enqData_4_isVector | matches_3_5 & io_enqData_5_isVector
          | matches_3_6 & io_enqData_6_isVector | matches_3_7 & io_enqData_7_isVector
          | matches_3_8 & io_enqData_8_isVector | matches_3_9 & io_enqData_9_isVector
          | matches_3_10 & io_enqData_10_isVector | matches_3_11 & io_enqData_11_isVector
          | matches_3_12 & io_enqData_12_isVector | matches_3_13 & io_enqData_13_isVector
          | matches_3_14 & io_enqData_14_isVector | matches_3_15 & io_enqData_15_isVector;
        buffer_3_resetsVstart <=
          matches_3_0 & io_enqData_0_resetsVstart | matches_3_1
          & io_enqData_1_resetsVstart | matches_3_2 & io_enqData_2_resetsVstart
          | matches_3_3 & io_enqData_3_resetsVstart | matches_3_4
          & io_enqData_4_resetsVstart | matches_3_5 & io_enqData_5_resetsVstart
          | matches_3_6 & io_enqData_6_resetsVstart | matches_3_7
          & io_enqData_7_resetsVstart | matches_3_8 & io_enqData_8_resetsVstart
          | matches_3_9 & io_enqData_9_resetsVstart | matches_3_10
          & io_enqData_10_resetsVstart | matches_3_11 & io_enqData_11_resetsVstart
          | matches_3_12 & io_enqData_12_resetsVstart | matches_3_13
          & io_enqData_13_resetsVstart | matches_3_14 & io_enqData_14_resetsVstart
          | matches_3_15 & io_enqData_15_resetsVstart;
        buffer_3_linkOk <=
          matches_3_0 & io_enqData_0_linkOk | matches_3_1 & io_enqData_1_linkOk
          | matches_3_2 & io_enqData_2_linkOk | matches_3_3 & io_enqData_3_linkOk
          | matches_3_4 & io_enqData_4_linkOk | matches_3_5 & io_enqData_5_linkOk
          | matches_3_6 & io_enqData_6_linkOk | matches_3_7 & io_enqData_7_linkOk
          | matches_3_8 & io_enqData_8_linkOk | matches_3_9 & io_enqData_9_linkOk
          | matches_3_10 & io_enqData_10_linkOk | matches_3_11 & io_enqData_11_linkOk
          | matches_3_12 & io_enqData_12_linkOk | matches_3_13 & io_enqData_13_linkOk
          | matches_3_14 & io_enqData_14_linkOk | matches_3_15 & io_enqData_15_linkOk;
        buffer_3_isEcall <=
          matches_3_0 & io_enqData_0_isEcall | matches_3_1 & io_enqData_1_isEcall
          | matches_3_2 & io_enqData_2_isEcall | matches_3_3 & io_enqData_3_isEcall
          | matches_3_4 & io_enqData_4_isEcall | matches_3_5 & io_enqData_5_isEcall
          | matches_3_6 & io_enqData_6_isEcall | matches_3_7 & io_enqData_7_isEcall
          | matches_3_8 & io_enqData_8_isEcall | matches_3_9 & io_enqData_9_isEcall
          | matches_3_10 & io_enqData_10_isEcall | matches_3_11 & io_enqData_11_isEcall
          | matches_3_12 & io_enqData_12_isEcall | matches_3_13 & io_enqData_13_isEcall
          | matches_3_14 & io_enqData_14_isEcall | matches_3_15 & io_enqData_15_isEcall;
        buffer_3_isMpause <=
          matches_3_0 & io_enqData_0_isMpause | matches_3_1 & io_enqData_1_isMpause
          | matches_3_2 & io_enqData_2_isMpause | matches_3_3 & io_enqData_3_isMpause
          | matches_3_4 & io_enqData_4_isMpause | matches_3_5 & io_enqData_5_isMpause
          | matches_3_6 & io_enqData_6_isMpause | matches_3_7 & io_enqData_7_isMpause
          | matches_3_8 & io_enqData_8_isMpause | matches_3_9 & io_enqData_9_isMpause
          | matches_3_10 & io_enqData_10_isMpause | matches_3_11 & io_enqData_11_isMpause
          | matches_3_12 & io_enqData_12_isMpause | matches_3_13 & io_enqData_13_isMpause
          | matches_3_14 & io_enqData_14_isMpause | matches_3_15 & io_enqData_15_isMpause;
        buffer_3_isTile <=
          matches_3_0 & io_enqData_0_isTile | matches_3_1 & io_enqData_1_isTile
          | matches_3_2 & io_enqData_2_isTile | matches_3_3 & io_enqData_3_isTile
          | matches_3_4 & io_enqData_4_isTile | matches_3_5 & io_enqData_5_isTile
          | matches_3_6 & io_enqData_6_isTile | matches_3_7 & io_enqData_7_isTile
          | matches_3_8 & io_enqData_8_isTile | matches_3_9 & io_enqData_9_isTile
          | matches_3_10 & io_enqData_10_isTile | matches_3_11 & io_enqData_11_isTile
          | matches_3_12 & io_enqData_12_isTile | matches_3_13 & io_enqData_13_isTile
          | matches_3_14 & io_enqData_14_isTile | matches_3_15 & io_enqData_15_isTile;
        buffer_3_isMtypeWrite <=
          matches_3_0 & io_enqData_0_isMtypeWrite | matches_3_1
          & io_enqData_1_isMtypeWrite | matches_3_2 & io_enqData_2_isMtypeWrite
          | matches_3_3 & io_enqData_3_isMtypeWrite | matches_3_4
          & io_enqData_4_isMtypeWrite | matches_3_5 & io_enqData_5_isMtypeWrite
          | matches_3_6 & io_enqData_6_isMtypeWrite | matches_3_7
          & io_enqData_7_isMtypeWrite | matches_3_8 & io_enqData_8_isMtypeWrite
          | matches_3_9 & io_enqData_9_isMtypeWrite | matches_3_10
          & io_enqData_10_isMtypeWrite | matches_3_11 & io_enqData_11_isMtypeWrite
          | matches_3_12 & io_enqData_12_isMtypeWrite | matches_3_13
          & io_enqData_13_isMtypeWrite | matches_3_14 & io_enqData_14_isMtypeWrite
          | matches_3_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_4_15,
            matches_4_14,
            matches_4_13,
            matches_4_12,
            matches_4_11,
            matches_4_10,
            matches_4_9,
            matches_4_8,
            matches_4_7,
            matches_4_6,
            matches_4_5,
            matches_4_4,
            matches_4_3,
            matches_4_2,
            matches_4_1,
            matches_4_0}) begin
        buffer_4_addr <=
          (matches_4_0 ? io_enqData_0_addr : 32'h0)
          | (matches_4_1 ? io_enqData_1_addr : 32'h0)
          | (matches_4_2 ? io_enqData_2_addr : 32'h0)
          | (matches_4_3 ? io_enqData_3_addr : 32'h0)
          | (matches_4_4 ? io_enqData_4_addr : 32'h0)
          | (matches_4_5 ? io_enqData_5_addr : 32'h0)
          | (matches_4_6 ? io_enqData_6_addr : 32'h0)
          | (matches_4_7 ? io_enqData_7_addr : 32'h0)
          | (matches_4_8 ? io_enqData_8_addr : 32'h0)
          | (matches_4_9 ? io_enqData_9_addr : 32'h0)
          | (matches_4_10 ? io_enqData_10_addr : 32'h0)
          | (matches_4_11 ? io_enqData_11_addr : 32'h0)
          | (matches_4_12 ? io_enqData_12_addr : 32'h0)
          | (matches_4_13 ? io_enqData_13_addr : 32'h0)
          | (matches_4_14 ? io_enqData_14_addr : 32'h0)
          | (matches_4_15 ? io_enqData_15_addr : 32'h0);
        buffer_4_inst <=
          (matches_4_0 ? io_enqData_0_inst : 32'h0)
          | (matches_4_1 ? io_enqData_1_inst : 32'h0)
          | (matches_4_2 ? io_enqData_2_inst : 32'h0)
          | (matches_4_3 ? io_enqData_3_inst : 32'h0)
          | (matches_4_4 ? io_enqData_4_inst : 32'h0)
          | (matches_4_5 ? io_enqData_5_inst : 32'h0)
          | (matches_4_6 ? io_enqData_6_inst : 32'h0)
          | (matches_4_7 ? io_enqData_7_inst : 32'h0)
          | (matches_4_8 ? io_enqData_8_inst : 32'h0)
          | (matches_4_9 ? io_enqData_9_inst : 32'h0)
          | (matches_4_10 ? io_enqData_10_inst : 32'h0)
          | (matches_4_11 ? io_enqData_11_inst : 32'h0)
          | (matches_4_12 ? io_enqData_12_inst : 32'h0)
          | (matches_4_13 ? io_enqData_13_inst : 32'h0)
          | (matches_4_14 ? io_enqData_14_inst : 32'h0)
          | (matches_4_15 ? io_enqData_15_inst : 32'h0);
        buffer_4_idx <=
          (matches_4_0 ? io_enqData_0_idx : 7'h0)
          | (matches_4_1 ? io_enqData_1_idx : 7'h0)
          | (matches_4_2 ? io_enqData_2_idx : 7'h0)
          | (matches_4_3 ? io_enqData_3_idx : 7'h0)
          | (matches_4_4 ? io_enqData_4_idx : 7'h0)
          | (matches_4_5 ? io_enqData_5_idx : 7'h0)
          | (matches_4_6 ? io_enqData_6_idx : 7'h0)
          | (matches_4_7 ? io_enqData_7_idx : 7'h0)
          | (matches_4_8 ? io_enqData_8_idx : 7'h0)
          | (matches_4_9 ? io_enqData_9_idx : 7'h0)
          | (matches_4_10 ? io_enqData_10_idx : 7'h0)
          | (matches_4_11 ? io_enqData_11_idx : 7'h0)
          | (matches_4_12 ? io_enqData_12_idx : 7'h0)
          | (matches_4_13 ? io_enqData_13_idx : 7'h0)
          | (matches_4_14 ? io_enqData_14_idx : 7'h0)
          | (matches_4_15 ? io_enqData_15_idx : 7'h0);
        buffer_4_trap <=
          matches_4_0 & io_enqData_0_trap | matches_4_1 & io_enqData_1_trap | matches_4_2
          & io_enqData_2_trap | matches_4_3 & io_enqData_3_trap | matches_4_4
          & io_enqData_4_trap | matches_4_5 & io_enqData_5_trap | matches_4_6
          & io_enqData_6_trap | matches_4_7 & io_enqData_7_trap | matches_4_8
          & io_enqData_8_trap | matches_4_9 & io_enqData_9_trap | matches_4_10
          & io_enqData_10_trap | matches_4_11 & io_enqData_11_trap | matches_4_12
          & io_enqData_12_trap | matches_4_13 & io_enqData_13_trap | matches_4_14
          & io_enqData_14_trap | matches_4_15 & io_enqData_15_trap;
        buffer_4_isControlFlow <=
          matches_4_0 & io_enqData_0_isControlFlow | matches_4_1
          & io_enqData_1_isControlFlow | matches_4_2 & io_enqData_2_isControlFlow
          | matches_4_3 & io_enqData_3_isControlFlow | matches_4_4
          & io_enqData_4_isControlFlow | matches_4_5 & io_enqData_5_isControlFlow
          | matches_4_6 & io_enqData_6_isControlFlow | matches_4_7
          & io_enqData_7_isControlFlow | matches_4_8 & io_enqData_8_isControlFlow
          | matches_4_9 & io_enqData_9_isControlFlow | matches_4_10
          & io_enqData_10_isControlFlow | matches_4_11 & io_enqData_11_isControlFlow
          | matches_4_12 & io_enqData_12_isControlFlow | matches_4_13
          & io_enqData_13_isControlFlow | matches_4_14 & io_enqData_14_isControlFlow
          | matches_4_15 & io_enqData_15_isControlFlow;
        buffer_4_isBranch <=
          matches_4_0 & io_enqData_0_isBranch | matches_4_1 & io_enqData_1_isBranch
          | matches_4_2 & io_enqData_2_isBranch | matches_4_3 & io_enqData_3_isBranch
          | matches_4_4 & io_enqData_4_isBranch | matches_4_5 & io_enqData_5_isBranch
          | matches_4_6 & io_enqData_6_isBranch | matches_4_7 & io_enqData_7_isBranch
          | matches_4_8 & io_enqData_8_isBranch | matches_4_9 & io_enqData_9_isBranch
          | matches_4_10 & io_enqData_10_isBranch | matches_4_11 & io_enqData_11_isBranch
          | matches_4_12 & io_enqData_12_isBranch | matches_4_13 & io_enqData_13_isBranch
          | matches_4_14 & io_enqData_14_isBranch | matches_4_15 & io_enqData_15_isBranch;
        buffer_4_isVector <=
          matches_4_0 & io_enqData_0_isVector | matches_4_1 & io_enqData_1_isVector
          | matches_4_2 & io_enqData_2_isVector | matches_4_3 & io_enqData_3_isVector
          | matches_4_4 & io_enqData_4_isVector | matches_4_5 & io_enqData_5_isVector
          | matches_4_6 & io_enqData_6_isVector | matches_4_7 & io_enqData_7_isVector
          | matches_4_8 & io_enqData_8_isVector | matches_4_9 & io_enqData_9_isVector
          | matches_4_10 & io_enqData_10_isVector | matches_4_11 & io_enqData_11_isVector
          | matches_4_12 & io_enqData_12_isVector | matches_4_13 & io_enqData_13_isVector
          | matches_4_14 & io_enqData_14_isVector | matches_4_15 & io_enqData_15_isVector;
        buffer_4_resetsVstart <=
          matches_4_0 & io_enqData_0_resetsVstart | matches_4_1
          & io_enqData_1_resetsVstart | matches_4_2 & io_enqData_2_resetsVstart
          | matches_4_3 & io_enqData_3_resetsVstart | matches_4_4
          & io_enqData_4_resetsVstart | matches_4_5 & io_enqData_5_resetsVstart
          | matches_4_6 & io_enqData_6_resetsVstart | matches_4_7
          & io_enqData_7_resetsVstart | matches_4_8 & io_enqData_8_resetsVstart
          | matches_4_9 & io_enqData_9_resetsVstart | matches_4_10
          & io_enqData_10_resetsVstart | matches_4_11 & io_enqData_11_resetsVstart
          | matches_4_12 & io_enqData_12_resetsVstart | matches_4_13
          & io_enqData_13_resetsVstart | matches_4_14 & io_enqData_14_resetsVstart
          | matches_4_15 & io_enqData_15_resetsVstart;
        buffer_4_linkOk <=
          matches_4_0 & io_enqData_0_linkOk | matches_4_1 & io_enqData_1_linkOk
          | matches_4_2 & io_enqData_2_linkOk | matches_4_3 & io_enqData_3_linkOk
          | matches_4_4 & io_enqData_4_linkOk | matches_4_5 & io_enqData_5_linkOk
          | matches_4_6 & io_enqData_6_linkOk | matches_4_7 & io_enqData_7_linkOk
          | matches_4_8 & io_enqData_8_linkOk | matches_4_9 & io_enqData_9_linkOk
          | matches_4_10 & io_enqData_10_linkOk | matches_4_11 & io_enqData_11_linkOk
          | matches_4_12 & io_enqData_12_linkOk | matches_4_13 & io_enqData_13_linkOk
          | matches_4_14 & io_enqData_14_linkOk | matches_4_15 & io_enqData_15_linkOk;
        buffer_4_isEcall <=
          matches_4_0 & io_enqData_0_isEcall | matches_4_1 & io_enqData_1_isEcall
          | matches_4_2 & io_enqData_2_isEcall | matches_4_3 & io_enqData_3_isEcall
          | matches_4_4 & io_enqData_4_isEcall | matches_4_5 & io_enqData_5_isEcall
          | matches_4_6 & io_enqData_6_isEcall | matches_4_7 & io_enqData_7_isEcall
          | matches_4_8 & io_enqData_8_isEcall | matches_4_9 & io_enqData_9_isEcall
          | matches_4_10 & io_enqData_10_isEcall | matches_4_11 & io_enqData_11_isEcall
          | matches_4_12 & io_enqData_12_isEcall | matches_4_13 & io_enqData_13_isEcall
          | matches_4_14 & io_enqData_14_isEcall | matches_4_15 & io_enqData_15_isEcall;
        buffer_4_isMpause <=
          matches_4_0 & io_enqData_0_isMpause | matches_4_1 & io_enqData_1_isMpause
          | matches_4_2 & io_enqData_2_isMpause | matches_4_3 & io_enqData_3_isMpause
          | matches_4_4 & io_enqData_4_isMpause | matches_4_5 & io_enqData_5_isMpause
          | matches_4_6 & io_enqData_6_isMpause | matches_4_7 & io_enqData_7_isMpause
          | matches_4_8 & io_enqData_8_isMpause | matches_4_9 & io_enqData_9_isMpause
          | matches_4_10 & io_enqData_10_isMpause | matches_4_11 & io_enqData_11_isMpause
          | matches_4_12 & io_enqData_12_isMpause | matches_4_13 & io_enqData_13_isMpause
          | matches_4_14 & io_enqData_14_isMpause | matches_4_15 & io_enqData_15_isMpause;
        buffer_4_isTile <=
          matches_4_0 & io_enqData_0_isTile | matches_4_1 & io_enqData_1_isTile
          | matches_4_2 & io_enqData_2_isTile | matches_4_3 & io_enqData_3_isTile
          | matches_4_4 & io_enqData_4_isTile | matches_4_5 & io_enqData_5_isTile
          | matches_4_6 & io_enqData_6_isTile | matches_4_7 & io_enqData_7_isTile
          | matches_4_8 & io_enqData_8_isTile | matches_4_9 & io_enqData_9_isTile
          | matches_4_10 & io_enqData_10_isTile | matches_4_11 & io_enqData_11_isTile
          | matches_4_12 & io_enqData_12_isTile | matches_4_13 & io_enqData_13_isTile
          | matches_4_14 & io_enqData_14_isTile | matches_4_15 & io_enqData_15_isTile;
        buffer_4_isMtypeWrite <=
          matches_4_0 & io_enqData_0_isMtypeWrite | matches_4_1
          & io_enqData_1_isMtypeWrite | matches_4_2 & io_enqData_2_isMtypeWrite
          | matches_4_3 & io_enqData_3_isMtypeWrite | matches_4_4
          & io_enqData_4_isMtypeWrite | matches_4_5 & io_enqData_5_isMtypeWrite
          | matches_4_6 & io_enqData_6_isMtypeWrite | matches_4_7
          & io_enqData_7_isMtypeWrite | matches_4_8 & io_enqData_8_isMtypeWrite
          | matches_4_9 & io_enqData_9_isMtypeWrite | matches_4_10
          & io_enqData_10_isMtypeWrite | matches_4_11 & io_enqData_11_isMtypeWrite
          | matches_4_12 & io_enqData_12_isMtypeWrite | matches_4_13
          & io_enqData_13_isMtypeWrite | matches_4_14 & io_enqData_14_isMtypeWrite
          | matches_4_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_5_15,
            matches_5_14,
            matches_5_13,
            matches_5_12,
            matches_5_11,
            matches_5_10,
            matches_5_9,
            matches_5_8,
            matches_5_7,
            matches_5_6,
            matches_5_5,
            matches_5_4,
            matches_5_3,
            matches_5_2,
            matches_5_1,
            matches_5_0}) begin
        buffer_5_addr <=
          (matches_5_0 ? io_enqData_0_addr : 32'h0)
          | (matches_5_1 ? io_enqData_1_addr : 32'h0)
          | (matches_5_2 ? io_enqData_2_addr : 32'h0)
          | (matches_5_3 ? io_enqData_3_addr : 32'h0)
          | (matches_5_4 ? io_enqData_4_addr : 32'h0)
          | (matches_5_5 ? io_enqData_5_addr : 32'h0)
          | (matches_5_6 ? io_enqData_6_addr : 32'h0)
          | (matches_5_7 ? io_enqData_7_addr : 32'h0)
          | (matches_5_8 ? io_enqData_8_addr : 32'h0)
          | (matches_5_9 ? io_enqData_9_addr : 32'h0)
          | (matches_5_10 ? io_enqData_10_addr : 32'h0)
          | (matches_5_11 ? io_enqData_11_addr : 32'h0)
          | (matches_5_12 ? io_enqData_12_addr : 32'h0)
          | (matches_5_13 ? io_enqData_13_addr : 32'h0)
          | (matches_5_14 ? io_enqData_14_addr : 32'h0)
          | (matches_5_15 ? io_enqData_15_addr : 32'h0);
        buffer_5_inst <=
          (matches_5_0 ? io_enqData_0_inst : 32'h0)
          | (matches_5_1 ? io_enqData_1_inst : 32'h0)
          | (matches_5_2 ? io_enqData_2_inst : 32'h0)
          | (matches_5_3 ? io_enqData_3_inst : 32'h0)
          | (matches_5_4 ? io_enqData_4_inst : 32'h0)
          | (matches_5_5 ? io_enqData_5_inst : 32'h0)
          | (matches_5_6 ? io_enqData_6_inst : 32'h0)
          | (matches_5_7 ? io_enqData_7_inst : 32'h0)
          | (matches_5_8 ? io_enqData_8_inst : 32'h0)
          | (matches_5_9 ? io_enqData_9_inst : 32'h0)
          | (matches_5_10 ? io_enqData_10_inst : 32'h0)
          | (matches_5_11 ? io_enqData_11_inst : 32'h0)
          | (matches_5_12 ? io_enqData_12_inst : 32'h0)
          | (matches_5_13 ? io_enqData_13_inst : 32'h0)
          | (matches_5_14 ? io_enqData_14_inst : 32'h0)
          | (matches_5_15 ? io_enqData_15_inst : 32'h0);
        buffer_5_idx <=
          (matches_5_0 ? io_enqData_0_idx : 7'h0)
          | (matches_5_1 ? io_enqData_1_idx : 7'h0)
          | (matches_5_2 ? io_enqData_2_idx : 7'h0)
          | (matches_5_3 ? io_enqData_3_idx : 7'h0)
          | (matches_5_4 ? io_enqData_4_idx : 7'h0)
          | (matches_5_5 ? io_enqData_5_idx : 7'h0)
          | (matches_5_6 ? io_enqData_6_idx : 7'h0)
          | (matches_5_7 ? io_enqData_7_idx : 7'h0)
          | (matches_5_8 ? io_enqData_8_idx : 7'h0)
          | (matches_5_9 ? io_enqData_9_idx : 7'h0)
          | (matches_5_10 ? io_enqData_10_idx : 7'h0)
          | (matches_5_11 ? io_enqData_11_idx : 7'h0)
          | (matches_5_12 ? io_enqData_12_idx : 7'h0)
          | (matches_5_13 ? io_enqData_13_idx : 7'h0)
          | (matches_5_14 ? io_enqData_14_idx : 7'h0)
          | (matches_5_15 ? io_enqData_15_idx : 7'h0);
        buffer_5_trap <=
          matches_5_0 & io_enqData_0_trap | matches_5_1 & io_enqData_1_trap | matches_5_2
          & io_enqData_2_trap | matches_5_3 & io_enqData_3_trap | matches_5_4
          & io_enqData_4_trap | matches_5_5 & io_enqData_5_trap | matches_5_6
          & io_enqData_6_trap | matches_5_7 & io_enqData_7_trap | matches_5_8
          & io_enqData_8_trap | matches_5_9 & io_enqData_9_trap | matches_5_10
          & io_enqData_10_trap | matches_5_11 & io_enqData_11_trap | matches_5_12
          & io_enqData_12_trap | matches_5_13 & io_enqData_13_trap | matches_5_14
          & io_enqData_14_trap | matches_5_15 & io_enqData_15_trap;
        buffer_5_isControlFlow <=
          matches_5_0 & io_enqData_0_isControlFlow | matches_5_1
          & io_enqData_1_isControlFlow | matches_5_2 & io_enqData_2_isControlFlow
          | matches_5_3 & io_enqData_3_isControlFlow | matches_5_4
          & io_enqData_4_isControlFlow | matches_5_5 & io_enqData_5_isControlFlow
          | matches_5_6 & io_enqData_6_isControlFlow | matches_5_7
          & io_enqData_7_isControlFlow | matches_5_8 & io_enqData_8_isControlFlow
          | matches_5_9 & io_enqData_9_isControlFlow | matches_5_10
          & io_enqData_10_isControlFlow | matches_5_11 & io_enqData_11_isControlFlow
          | matches_5_12 & io_enqData_12_isControlFlow | matches_5_13
          & io_enqData_13_isControlFlow | matches_5_14 & io_enqData_14_isControlFlow
          | matches_5_15 & io_enqData_15_isControlFlow;
        buffer_5_isBranch <=
          matches_5_0 & io_enqData_0_isBranch | matches_5_1 & io_enqData_1_isBranch
          | matches_5_2 & io_enqData_2_isBranch | matches_5_3 & io_enqData_3_isBranch
          | matches_5_4 & io_enqData_4_isBranch | matches_5_5 & io_enqData_5_isBranch
          | matches_5_6 & io_enqData_6_isBranch | matches_5_7 & io_enqData_7_isBranch
          | matches_5_8 & io_enqData_8_isBranch | matches_5_9 & io_enqData_9_isBranch
          | matches_5_10 & io_enqData_10_isBranch | matches_5_11 & io_enqData_11_isBranch
          | matches_5_12 & io_enqData_12_isBranch | matches_5_13 & io_enqData_13_isBranch
          | matches_5_14 & io_enqData_14_isBranch | matches_5_15 & io_enqData_15_isBranch;
        buffer_5_isVector <=
          matches_5_0 & io_enqData_0_isVector | matches_5_1 & io_enqData_1_isVector
          | matches_5_2 & io_enqData_2_isVector | matches_5_3 & io_enqData_3_isVector
          | matches_5_4 & io_enqData_4_isVector | matches_5_5 & io_enqData_5_isVector
          | matches_5_6 & io_enqData_6_isVector | matches_5_7 & io_enqData_7_isVector
          | matches_5_8 & io_enqData_8_isVector | matches_5_9 & io_enqData_9_isVector
          | matches_5_10 & io_enqData_10_isVector | matches_5_11 & io_enqData_11_isVector
          | matches_5_12 & io_enqData_12_isVector | matches_5_13 & io_enqData_13_isVector
          | matches_5_14 & io_enqData_14_isVector | matches_5_15 & io_enqData_15_isVector;
        buffer_5_resetsVstart <=
          matches_5_0 & io_enqData_0_resetsVstart | matches_5_1
          & io_enqData_1_resetsVstart | matches_5_2 & io_enqData_2_resetsVstart
          | matches_5_3 & io_enqData_3_resetsVstart | matches_5_4
          & io_enqData_4_resetsVstart | matches_5_5 & io_enqData_5_resetsVstart
          | matches_5_6 & io_enqData_6_resetsVstart | matches_5_7
          & io_enqData_7_resetsVstart | matches_5_8 & io_enqData_8_resetsVstart
          | matches_5_9 & io_enqData_9_resetsVstart | matches_5_10
          & io_enqData_10_resetsVstart | matches_5_11 & io_enqData_11_resetsVstart
          | matches_5_12 & io_enqData_12_resetsVstart | matches_5_13
          & io_enqData_13_resetsVstart | matches_5_14 & io_enqData_14_resetsVstart
          | matches_5_15 & io_enqData_15_resetsVstart;
        buffer_5_linkOk <=
          matches_5_0 & io_enqData_0_linkOk | matches_5_1 & io_enqData_1_linkOk
          | matches_5_2 & io_enqData_2_linkOk | matches_5_3 & io_enqData_3_linkOk
          | matches_5_4 & io_enqData_4_linkOk | matches_5_5 & io_enqData_5_linkOk
          | matches_5_6 & io_enqData_6_linkOk | matches_5_7 & io_enqData_7_linkOk
          | matches_5_8 & io_enqData_8_linkOk | matches_5_9 & io_enqData_9_linkOk
          | matches_5_10 & io_enqData_10_linkOk | matches_5_11 & io_enqData_11_linkOk
          | matches_5_12 & io_enqData_12_linkOk | matches_5_13 & io_enqData_13_linkOk
          | matches_5_14 & io_enqData_14_linkOk | matches_5_15 & io_enqData_15_linkOk;
        buffer_5_isEcall <=
          matches_5_0 & io_enqData_0_isEcall | matches_5_1 & io_enqData_1_isEcall
          | matches_5_2 & io_enqData_2_isEcall | matches_5_3 & io_enqData_3_isEcall
          | matches_5_4 & io_enqData_4_isEcall | matches_5_5 & io_enqData_5_isEcall
          | matches_5_6 & io_enqData_6_isEcall | matches_5_7 & io_enqData_7_isEcall
          | matches_5_8 & io_enqData_8_isEcall | matches_5_9 & io_enqData_9_isEcall
          | matches_5_10 & io_enqData_10_isEcall | matches_5_11 & io_enqData_11_isEcall
          | matches_5_12 & io_enqData_12_isEcall | matches_5_13 & io_enqData_13_isEcall
          | matches_5_14 & io_enqData_14_isEcall | matches_5_15 & io_enqData_15_isEcall;
        buffer_5_isMpause <=
          matches_5_0 & io_enqData_0_isMpause | matches_5_1 & io_enqData_1_isMpause
          | matches_5_2 & io_enqData_2_isMpause | matches_5_3 & io_enqData_3_isMpause
          | matches_5_4 & io_enqData_4_isMpause | matches_5_5 & io_enqData_5_isMpause
          | matches_5_6 & io_enqData_6_isMpause | matches_5_7 & io_enqData_7_isMpause
          | matches_5_8 & io_enqData_8_isMpause | matches_5_9 & io_enqData_9_isMpause
          | matches_5_10 & io_enqData_10_isMpause | matches_5_11 & io_enqData_11_isMpause
          | matches_5_12 & io_enqData_12_isMpause | matches_5_13 & io_enqData_13_isMpause
          | matches_5_14 & io_enqData_14_isMpause | matches_5_15 & io_enqData_15_isMpause;
        buffer_5_isTile <=
          matches_5_0 & io_enqData_0_isTile | matches_5_1 & io_enqData_1_isTile
          | matches_5_2 & io_enqData_2_isTile | matches_5_3 & io_enqData_3_isTile
          | matches_5_4 & io_enqData_4_isTile | matches_5_5 & io_enqData_5_isTile
          | matches_5_6 & io_enqData_6_isTile | matches_5_7 & io_enqData_7_isTile
          | matches_5_8 & io_enqData_8_isTile | matches_5_9 & io_enqData_9_isTile
          | matches_5_10 & io_enqData_10_isTile | matches_5_11 & io_enqData_11_isTile
          | matches_5_12 & io_enqData_12_isTile | matches_5_13 & io_enqData_13_isTile
          | matches_5_14 & io_enqData_14_isTile | matches_5_15 & io_enqData_15_isTile;
        buffer_5_isMtypeWrite <=
          matches_5_0 & io_enqData_0_isMtypeWrite | matches_5_1
          & io_enqData_1_isMtypeWrite | matches_5_2 & io_enqData_2_isMtypeWrite
          | matches_5_3 & io_enqData_3_isMtypeWrite | matches_5_4
          & io_enqData_4_isMtypeWrite | matches_5_5 & io_enqData_5_isMtypeWrite
          | matches_5_6 & io_enqData_6_isMtypeWrite | matches_5_7
          & io_enqData_7_isMtypeWrite | matches_5_8 & io_enqData_8_isMtypeWrite
          | matches_5_9 & io_enqData_9_isMtypeWrite | matches_5_10
          & io_enqData_10_isMtypeWrite | matches_5_11 & io_enqData_11_isMtypeWrite
          | matches_5_12 & io_enqData_12_isMtypeWrite | matches_5_13
          & io_enqData_13_isMtypeWrite | matches_5_14 & io_enqData_14_isMtypeWrite
          | matches_5_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_6_15,
            matches_6_14,
            matches_6_13,
            matches_6_12,
            matches_6_11,
            matches_6_10,
            matches_6_9,
            matches_6_8,
            matches_6_7,
            matches_6_6,
            matches_6_5,
            matches_6_4,
            matches_6_3,
            matches_6_2,
            matches_6_1,
            matches_6_0}) begin
        buffer_6_addr <=
          (matches_6_0 ? io_enqData_0_addr : 32'h0)
          | (matches_6_1 ? io_enqData_1_addr : 32'h0)
          | (matches_6_2 ? io_enqData_2_addr : 32'h0)
          | (matches_6_3 ? io_enqData_3_addr : 32'h0)
          | (matches_6_4 ? io_enqData_4_addr : 32'h0)
          | (matches_6_5 ? io_enqData_5_addr : 32'h0)
          | (matches_6_6 ? io_enqData_6_addr : 32'h0)
          | (matches_6_7 ? io_enqData_7_addr : 32'h0)
          | (matches_6_8 ? io_enqData_8_addr : 32'h0)
          | (matches_6_9 ? io_enqData_9_addr : 32'h0)
          | (matches_6_10 ? io_enqData_10_addr : 32'h0)
          | (matches_6_11 ? io_enqData_11_addr : 32'h0)
          | (matches_6_12 ? io_enqData_12_addr : 32'h0)
          | (matches_6_13 ? io_enqData_13_addr : 32'h0)
          | (matches_6_14 ? io_enqData_14_addr : 32'h0)
          | (matches_6_15 ? io_enqData_15_addr : 32'h0);
        buffer_6_inst <=
          (matches_6_0 ? io_enqData_0_inst : 32'h0)
          | (matches_6_1 ? io_enqData_1_inst : 32'h0)
          | (matches_6_2 ? io_enqData_2_inst : 32'h0)
          | (matches_6_3 ? io_enqData_3_inst : 32'h0)
          | (matches_6_4 ? io_enqData_4_inst : 32'h0)
          | (matches_6_5 ? io_enqData_5_inst : 32'h0)
          | (matches_6_6 ? io_enqData_6_inst : 32'h0)
          | (matches_6_7 ? io_enqData_7_inst : 32'h0)
          | (matches_6_8 ? io_enqData_8_inst : 32'h0)
          | (matches_6_9 ? io_enqData_9_inst : 32'h0)
          | (matches_6_10 ? io_enqData_10_inst : 32'h0)
          | (matches_6_11 ? io_enqData_11_inst : 32'h0)
          | (matches_6_12 ? io_enqData_12_inst : 32'h0)
          | (matches_6_13 ? io_enqData_13_inst : 32'h0)
          | (matches_6_14 ? io_enqData_14_inst : 32'h0)
          | (matches_6_15 ? io_enqData_15_inst : 32'h0);
        buffer_6_idx <=
          (matches_6_0 ? io_enqData_0_idx : 7'h0)
          | (matches_6_1 ? io_enqData_1_idx : 7'h0)
          | (matches_6_2 ? io_enqData_2_idx : 7'h0)
          | (matches_6_3 ? io_enqData_3_idx : 7'h0)
          | (matches_6_4 ? io_enqData_4_idx : 7'h0)
          | (matches_6_5 ? io_enqData_5_idx : 7'h0)
          | (matches_6_6 ? io_enqData_6_idx : 7'h0)
          | (matches_6_7 ? io_enqData_7_idx : 7'h0)
          | (matches_6_8 ? io_enqData_8_idx : 7'h0)
          | (matches_6_9 ? io_enqData_9_idx : 7'h0)
          | (matches_6_10 ? io_enqData_10_idx : 7'h0)
          | (matches_6_11 ? io_enqData_11_idx : 7'h0)
          | (matches_6_12 ? io_enqData_12_idx : 7'h0)
          | (matches_6_13 ? io_enqData_13_idx : 7'h0)
          | (matches_6_14 ? io_enqData_14_idx : 7'h0)
          | (matches_6_15 ? io_enqData_15_idx : 7'h0);
        buffer_6_trap <=
          matches_6_0 & io_enqData_0_trap | matches_6_1 & io_enqData_1_trap | matches_6_2
          & io_enqData_2_trap | matches_6_3 & io_enqData_3_trap | matches_6_4
          & io_enqData_4_trap | matches_6_5 & io_enqData_5_trap | matches_6_6
          & io_enqData_6_trap | matches_6_7 & io_enqData_7_trap | matches_6_8
          & io_enqData_8_trap | matches_6_9 & io_enqData_9_trap | matches_6_10
          & io_enqData_10_trap | matches_6_11 & io_enqData_11_trap | matches_6_12
          & io_enqData_12_trap | matches_6_13 & io_enqData_13_trap | matches_6_14
          & io_enqData_14_trap | matches_6_15 & io_enqData_15_trap;
        buffer_6_isControlFlow <=
          matches_6_0 & io_enqData_0_isControlFlow | matches_6_1
          & io_enqData_1_isControlFlow | matches_6_2 & io_enqData_2_isControlFlow
          | matches_6_3 & io_enqData_3_isControlFlow | matches_6_4
          & io_enqData_4_isControlFlow | matches_6_5 & io_enqData_5_isControlFlow
          | matches_6_6 & io_enqData_6_isControlFlow | matches_6_7
          & io_enqData_7_isControlFlow | matches_6_8 & io_enqData_8_isControlFlow
          | matches_6_9 & io_enqData_9_isControlFlow | matches_6_10
          & io_enqData_10_isControlFlow | matches_6_11 & io_enqData_11_isControlFlow
          | matches_6_12 & io_enqData_12_isControlFlow | matches_6_13
          & io_enqData_13_isControlFlow | matches_6_14 & io_enqData_14_isControlFlow
          | matches_6_15 & io_enqData_15_isControlFlow;
        buffer_6_isBranch <=
          matches_6_0 & io_enqData_0_isBranch | matches_6_1 & io_enqData_1_isBranch
          | matches_6_2 & io_enqData_2_isBranch | matches_6_3 & io_enqData_3_isBranch
          | matches_6_4 & io_enqData_4_isBranch | matches_6_5 & io_enqData_5_isBranch
          | matches_6_6 & io_enqData_6_isBranch | matches_6_7 & io_enqData_7_isBranch
          | matches_6_8 & io_enqData_8_isBranch | matches_6_9 & io_enqData_9_isBranch
          | matches_6_10 & io_enqData_10_isBranch | matches_6_11 & io_enqData_11_isBranch
          | matches_6_12 & io_enqData_12_isBranch | matches_6_13 & io_enqData_13_isBranch
          | matches_6_14 & io_enqData_14_isBranch | matches_6_15 & io_enqData_15_isBranch;
        buffer_6_isVector <=
          matches_6_0 & io_enqData_0_isVector | matches_6_1 & io_enqData_1_isVector
          | matches_6_2 & io_enqData_2_isVector | matches_6_3 & io_enqData_3_isVector
          | matches_6_4 & io_enqData_4_isVector | matches_6_5 & io_enqData_5_isVector
          | matches_6_6 & io_enqData_6_isVector | matches_6_7 & io_enqData_7_isVector
          | matches_6_8 & io_enqData_8_isVector | matches_6_9 & io_enqData_9_isVector
          | matches_6_10 & io_enqData_10_isVector | matches_6_11 & io_enqData_11_isVector
          | matches_6_12 & io_enqData_12_isVector | matches_6_13 & io_enqData_13_isVector
          | matches_6_14 & io_enqData_14_isVector | matches_6_15 & io_enqData_15_isVector;
        buffer_6_resetsVstart <=
          matches_6_0 & io_enqData_0_resetsVstart | matches_6_1
          & io_enqData_1_resetsVstart | matches_6_2 & io_enqData_2_resetsVstart
          | matches_6_3 & io_enqData_3_resetsVstart | matches_6_4
          & io_enqData_4_resetsVstart | matches_6_5 & io_enqData_5_resetsVstart
          | matches_6_6 & io_enqData_6_resetsVstart | matches_6_7
          & io_enqData_7_resetsVstart | matches_6_8 & io_enqData_8_resetsVstart
          | matches_6_9 & io_enqData_9_resetsVstart | matches_6_10
          & io_enqData_10_resetsVstart | matches_6_11 & io_enqData_11_resetsVstart
          | matches_6_12 & io_enqData_12_resetsVstart | matches_6_13
          & io_enqData_13_resetsVstart | matches_6_14 & io_enqData_14_resetsVstart
          | matches_6_15 & io_enqData_15_resetsVstart;
        buffer_6_linkOk <=
          matches_6_0 & io_enqData_0_linkOk | matches_6_1 & io_enqData_1_linkOk
          | matches_6_2 & io_enqData_2_linkOk | matches_6_3 & io_enqData_3_linkOk
          | matches_6_4 & io_enqData_4_linkOk | matches_6_5 & io_enqData_5_linkOk
          | matches_6_6 & io_enqData_6_linkOk | matches_6_7 & io_enqData_7_linkOk
          | matches_6_8 & io_enqData_8_linkOk | matches_6_9 & io_enqData_9_linkOk
          | matches_6_10 & io_enqData_10_linkOk | matches_6_11 & io_enqData_11_linkOk
          | matches_6_12 & io_enqData_12_linkOk | matches_6_13 & io_enqData_13_linkOk
          | matches_6_14 & io_enqData_14_linkOk | matches_6_15 & io_enqData_15_linkOk;
        buffer_6_isEcall <=
          matches_6_0 & io_enqData_0_isEcall | matches_6_1 & io_enqData_1_isEcall
          | matches_6_2 & io_enqData_2_isEcall | matches_6_3 & io_enqData_3_isEcall
          | matches_6_4 & io_enqData_4_isEcall | matches_6_5 & io_enqData_5_isEcall
          | matches_6_6 & io_enqData_6_isEcall | matches_6_7 & io_enqData_7_isEcall
          | matches_6_8 & io_enqData_8_isEcall | matches_6_9 & io_enqData_9_isEcall
          | matches_6_10 & io_enqData_10_isEcall | matches_6_11 & io_enqData_11_isEcall
          | matches_6_12 & io_enqData_12_isEcall | matches_6_13 & io_enqData_13_isEcall
          | matches_6_14 & io_enqData_14_isEcall | matches_6_15 & io_enqData_15_isEcall;
        buffer_6_isMpause <=
          matches_6_0 & io_enqData_0_isMpause | matches_6_1 & io_enqData_1_isMpause
          | matches_6_2 & io_enqData_2_isMpause | matches_6_3 & io_enqData_3_isMpause
          | matches_6_4 & io_enqData_4_isMpause | matches_6_5 & io_enqData_5_isMpause
          | matches_6_6 & io_enqData_6_isMpause | matches_6_7 & io_enqData_7_isMpause
          | matches_6_8 & io_enqData_8_isMpause | matches_6_9 & io_enqData_9_isMpause
          | matches_6_10 & io_enqData_10_isMpause | matches_6_11 & io_enqData_11_isMpause
          | matches_6_12 & io_enqData_12_isMpause | matches_6_13 & io_enqData_13_isMpause
          | matches_6_14 & io_enqData_14_isMpause | matches_6_15 & io_enqData_15_isMpause;
        buffer_6_isTile <=
          matches_6_0 & io_enqData_0_isTile | matches_6_1 & io_enqData_1_isTile
          | matches_6_2 & io_enqData_2_isTile | matches_6_3 & io_enqData_3_isTile
          | matches_6_4 & io_enqData_4_isTile | matches_6_5 & io_enqData_5_isTile
          | matches_6_6 & io_enqData_6_isTile | matches_6_7 & io_enqData_7_isTile
          | matches_6_8 & io_enqData_8_isTile | matches_6_9 & io_enqData_9_isTile
          | matches_6_10 & io_enqData_10_isTile | matches_6_11 & io_enqData_11_isTile
          | matches_6_12 & io_enqData_12_isTile | matches_6_13 & io_enqData_13_isTile
          | matches_6_14 & io_enqData_14_isTile | matches_6_15 & io_enqData_15_isTile;
        buffer_6_isMtypeWrite <=
          matches_6_0 & io_enqData_0_isMtypeWrite | matches_6_1
          & io_enqData_1_isMtypeWrite | matches_6_2 & io_enqData_2_isMtypeWrite
          | matches_6_3 & io_enqData_3_isMtypeWrite | matches_6_4
          & io_enqData_4_isMtypeWrite | matches_6_5 & io_enqData_5_isMtypeWrite
          | matches_6_6 & io_enqData_6_isMtypeWrite | matches_6_7
          & io_enqData_7_isMtypeWrite | matches_6_8 & io_enqData_8_isMtypeWrite
          | matches_6_9 & io_enqData_9_isMtypeWrite | matches_6_10
          & io_enqData_10_isMtypeWrite | matches_6_11 & io_enqData_11_isMtypeWrite
          | matches_6_12 & io_enqData_12_isMtypeWrite | matches_6_13
          & io_enqData_13_isMtypeWrite | matches_6_14 & io_enqData_14_isMtypeWrite
          | matches_6_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_7_15,
            matches_7_14,
            matches_7_13,
            matches_7_12,
            matches_7_11,
            matches_7_10,
            matches_7_9,
            matches_7_8,
            matches_7_7,
            matches_7_6,
            matches_7_5,
            matches_7_4,
            matches_7_3,
            matches_7_2,
            matches_7_1,
            matches_7_0}) begin
        buffer_7_addr <=
          (matches_7_0 ? io_enqData_0_addr : 32'h0)
          | (matches_7_1 ? io_enqData_1_addr : 32'h0)
          | (matches_7_2 ? io_enqData_2_addr : 32'h0)
          | (matches_7_3 ? io_enqData_3_addr : 32'h0)
          | (matches_7_4 ? io_enqData_4_addr : 32'h0)
          | (matches_7_5 ? io_enqData_5_addr : 32'h0)
          | (matches_7_6 ? io_enqData_6_addr : 32'h0)
          | (matches_7_7 ? io_enqData_7_addr : 32'h0)
          | (matches_7_8 ? io_enqData_8_addr : 32'h0)
          | (matches_7_9 ? io_enqData_9_addr : 32'h0)
          | (matches_7_10 ? io_enqData_10_addr : 32'h0)
          | (matches_7_11 ? io_enqData_11_addr : 32'h0)
          | (matches_7_12 ? io_enqData_12_addr : 32'h0)
          | (matches_7_13 ? io_enqData_13_addr : 32'h0)
          | (matches_7_14 ? io_enqData_14_addr : 32'h0)
          | (matches_7_15 ? io_enqData_15_addr : 32'h0);
        buffer_7_inst <=
          (matches_7_0 ? io_enqData_0_inst : 32'h0)
          | (matches_7_1 ? io_enqData_1_inst : 32'h0)
          | (matches_7_2 ? io_enqData_2_inst : 32'h0)
          | (matches_7_3 ? io_enqData_3_inst : 32'h0)
          | (matches_7_4 ? io_enqData_4_inst : 32'h0)
          | (matches_7_5 ? io_enqData_5_inst : 32'h0)
          | (matches_7_6 ? io_enqData_6_inst : 32'h0)
          | (matches_7_7 ? io_enqData_7_inst : 32'h0)
          | (matches_7_8 ? io_enqData_8_inst : 32'h0)
          | (matches_7_9 ? io_enqData_9_inst : 32'h0)
          | (matches_7_10 ? io_enqData_10_inst : 32'h0)
          | (matches_7_11 ? io_enqData_11_inst : 32'h0)
          | (matches_7_12 ? io_enqData_12_inst : 32'h0)
          | (matches_7_13 ? io_enqData_13_inst : 32'h0)
          | (matches_7_14 ? io_enqData_14_inst : 32'h0)
          | (matches_7_15 ? io_enqData_15_inst : 32'h0);
        buffer_7_idx <=
          (matches_7_0 ? io_enqData_0_idx : 7'h0)
          | (matches_7_1 ? io_enqData_1_idx : 7'h0)
          | (matches_7_2 ? io_enqData_2_idx : 7'h0)
          | (matches_7_3 ? io_enqData_3_idx : 7'h0)
          | (matches_7_4 ? io_enqData_4_idx : 7'h0)
          | (matches_7_5 ? io_enqData_5_idx : 7'h0)
          | (matches_7_6 ? io_enqData_6_idx : 7'h0)
          | (matches_7_7 ? io_enqData_7_idx : 7'h0)
          | (matches_7_8 ? io_enqData_8_idx : 7'h0)
          | (matches_7_9 ? io_enqData_9_idx : 7'h0)
          | (matches_7_10 ? io_enqData_10_idx : 7'h0)
          | (matches_7_11 ? io_enqData_11_idx : 7'h0)
          | (matches_7_12 ? io_enqData_12_idx : 7'h0)
          | (matches_7_13 ? io_enqData_13_idx : 7'h0)
          | (matches_7_14 ? io_enqData_14_idx : 7'h0)
          | (matches_7_15 ? io_enqData_15_idx : 7'h0);
        buffer_7_trap <=
          matches_7_0 & io_enqData_0_trap | matches_7_1 & io_enqData_1_trap | matches_7_2
          & io_enqData_2_trap | matches_7_3 & io_enqData_3_trap | matches_7_4
          & io_enqData_4_trap | matches_7_5 & io_enqData_5_trap | matches_7_6
          & io_enqData_6_trap | matches_7_7 & io_enqData_7_trap | matches_7_8
          & io_enqData_8_trap | matches_7_9 & io_enqData_9_trap | matches_7_10
          & io_enqData_10_trap | matches_7_11 & io_enqData_11_trap | matches_7_12
          & io_enqData_12_trap | matches_7_13 & io_enqData_13_trap | matches_7_14
          & io_enqData_14_trap | matches_7_15 & io_enqData_15_trap;
        buffer_7_isControlFlow <=
          matches_7_0 & io_enqData_0_isControlFlow | matches_7_1
          & io_enqData_1_isControlFlow | matches_7_2 & io_enqData_2_isControlFlow
          | matches_7_3 & io_enqData_3_isControlFlow | matches_7_4
          & io_enqData_4_isControlFlow | matches_7_5 & io_enqData_5_isControlFlow
          | matches_7_6 & io_enqData_6_isControlFlow | matches_7_7
          & io_enqData_7_isControlFlow | matches_7_8 & io_enqData_8_isControlFlow
          | matches_7_9 & io_enqData_9_isControlFlow | matches_7_10
          & io_enqData_10_isControlFlow | matches_7_11 & io_enqData_11_isControlFlow
          | matches_7_12 & io_enqData_12_isControlFlow | matches_7_13
          & io_enqData_13_isControlFlow | matches_7_14 & io_enqData_14_isControlFlow
          | matches_7_15 & io_enqData_15_isControlFlow;
        buffer_7_isBranch <=
          matches_7_0 & io_enqData_0_isBranch | matches_7_1 & io_enqData_1_isBranch
          | matches_7_2 & io_enqData_2_isBranch | matches_7_3 & io_enqData_3_isBranch
          | matches_7_4 & io_enqData_4_isBranch | matches_7_5 & io_enqData_5_isBranch
          | matches_7_6 & io_enqData_6_isBranch | matches_7_7 & io_enqData_7_isBranch
          | matches_7_8 & io_enqData_8_isBranch | matches_7_9 & io_enqData_9_isBranch
          | matches_7_10 & io_enqData_10_isBranch | matches_7_11 & io_enqData_11_isBranch
          | matches_7_12 & io_enqData_12_isBranch | matches_7_13 & io_enqData_13_isBranch
          | matches_7_14 & io_enqData_14_isBranch | matches_7_15 & io_enqData_15_isBranch;
        buffer_7_isVector <=
          matches_7_0 & io_enqData_0_isVector | matches_7_1 & io_enqData_1_isVector
          | matches_7_2 & io_enqData_2_isVector | matches_7_3 & io_enqData_3_isVector
          | matches_7_4 & io_enqData_4_isVector | matches_7_5 & io_enqData_5_isVector
          | matches_7_6 & io_enqData_6_isVector | matches_7_7 & io_enqData_7_isVector
          | matches_7_8 & io_enqData_8_isVector | matches_7_9 & io_enqData_9_isVector
          | matches_7_10 & io_enqData_10_isVector | matches_7_11 & io_enqData_11_isVector
          | matches_7_12 & io_enqData_12_isVector | matches_7_13 & io_enqData_13_isVector
          | matches_7_14 & io_enqData_14_isVector | matches_7_15 & io_enqData_15_isVector;
        buffer_7_resetsVstart <=
          matches_7_0 & io_enqData_0_resetsVstart | matches_7_1
          & io_enqData_1_resetsVstart | matches_7_2 & io_enqData_2_resetsVstart
          | matches_7_3 & io_enqData_3_resetsVstart | matches_7_4
          & io_enqData_4_resetsVstart | matches_7_5 & io_enqData_5_resetsVstart
          | matches_7_6 & io_enqData_6_resetsVstart | matches_7_7
          & io_enqData_7_resetsVstart | matches_7_8 & io_enqData_8_resetsVstart
          | matches_7_9 & io_enqData_9_resetsVstart | matches_7_10
          & io_enqData_10_resetsVstart | matches_7_11 & io_enqData_11_resetsVstart
          | matches_7_12 & io_enqData_12_resetsVstart | matches_7_13
          & io_enqData_13_resetsVstart | matches_7_14 & io_enqData_14_resetsVstart
          | matches_7_15 & io_enqData_15_resetsVstart;
        buffer_7_linkOk <=
          matches_7_0 & io_enqData_0_linkOk | matches_7_1 & io_enqData_1_linkOk
          | matches_7_2 & io_enqData_2_linkOk | matches_7_3 & io_enqData_3_linkOk
          | matches_7_4 & io_enqData_4_linkOk | matches_7_5 & io_enqData_5_linkOk
          | matches_7_6 & io_enqData_6_linkOk | matches_7_7 & io_enqData_7_linkOk
          | matches_7_8 & io_enqData_8_linkOk | matches_7_9 & io_enqData_9_linkOk
          | matches_7_10 & io_enqData_10_linkOk | matches_7_11 & io_enqData_11_linkOk
          | matches_7_12 & io_enqData_12_linkOk | matches_7_13 & io_enqData_13_linkOk
          | matches_7_14 & io_enqData_14_linkOk | matches_7_15 & io_enqData_15_linkOk;
        buffer_7_isEcall <=
          matches_7_0 & io_enqData_0_isEcall | matches_7_1 & io_enqData_1_isEcall
          | matches_7_2 & io_enqData_2_isEcall | matches_7_3 & io_enqData_3_isEcall
          | matches_7_4 & io_enqData_4_isEcall | matches_7_5 & io_enqData_5_isEcall
          | matches_7_6 & io_enqData_6_isEcall | matches_7_7 & io_enqData_7_isEcall
          | matches_7_8 & io_enqData_8_isEcall | matches_7_9 & io_enqData_9_isEcall
          | matches_7_10 & io_enqData_10_isEcall | matches_7_11 & io_enqData_11_isEcall
          | matches_7_12 & io_enqData_12_isEcall | matches_7_13 & io_enqData_13_isEcall
          | matches_7_14 & io_enqData_14_isEcall | matches_7_15 & io_enqData_15_isEcall;
        buffer_7_isMpause <=
          matches_7_0 & io_enqData_0_isMpause | matches_7_1 & io_enqData_1_isMpause
          | matches_7_2 & io_enqData_2_isMpause | matches_7_3 & io_enqData_3_isMpause
          | matches_7_4 & io_enqData_4_isMpause | matches_7_5 & io_enqData_5_isMpause
          | matches_7_6 & io_enqData_6_isMpause | matches_7_7 & io_enqData_7_isMpause
          | matches_7_8 & io_enqData_8_isMpause | matches_7_9 & io_enqData_9_isMpause
          | matches_7_10 & io_enqData_10_isMpause | matches_7_11 & io_enqData_11_isMpause
          | matches_7_12 & io_enqData_12_isMpause | matches_7_13 & io_enqData_13_isMpause
          | matches_7_14 & io_enqData_14_isMpause | matches_7_15 & io_enqData_15_isMpause;
        buffer_7_isTile <=
          matches_7_0 & io_enqData_0_isTile | matches_7_1 & io_enqData_1_isTile
          | matches_7_2 & io_enqData_2_isTile | matches_7_3 & io_enqData_3_isTile
          | matches_7_4 & io_enqData_4_isTile | matches_7_5 & io_enqData_5_isTile
          | matches_7_6 & io_enqData_6_isTile | matches_7_7 & io_enqData_7_isTile
          | matches_7_8 & io_enqData_8_isTile | matches_7_9 & io_enqData_9_isTile
          | matches_7_10 & io_enqData_10_isTile | matches_7_11 & io_enqData_11_isTile
          | matches_7_12 & io_enqData_12_isTile | matches_7_13 & io_enqData_13_isTile
          | matches_7_14 & io_enqData_14_isTile | matches_7_15 & io_enqData_15_isTile;
        buffer_7_isMtypeWrite <=
          matches_7_0 & io_enqData_0_isMtypeWrite | matches_7_1
          & io_enqData_1_isMtypeWrite | matches_7_2 & io_enqData_2_isMtypeWrite
          | matches_7_3 & io_enqData_3_isMtypeWrite | matches_7_4
          & io_enqData_4_isMtypeWrite | matches_7_5 & io_enqData_5_isMtypeWrite
          | matches_7_6 & io_enqData_6_isMtypeWrite | matches_7_7
          & io_enqData_7_isMtypeWrite | matches_7_8 & io_enqData_8_isMtypeWrite
          | matches_7_9 & io_enqData_9_isMtypeWrite | matches_7_10
          & io_enqData_10_isMtypeWrite | matches_7_11 & io_enqData_11_isMtypeWrite
          | matches_7_12 & io_enqData_12_isMtypeWrite | matches_7_13
          & io_enqData_13_isMtypeWrite | matches_7_14 & io_enqData_14_isMtypeWrite
          | matches_7_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_8_15,
            matches_8_14,
            matches_8_13,
            matches_8_12,
            matches_8_11,
            matches_8_10,
            matches_8_9,
            matches_8_8,
            matches_8_7,
            matches_8_6,
            matches_8_5,
            matches_8_4,
            matches_8_3,
            matches_8_2,
            matches_8_1,
            matches_8_0}) begin
        buffer_8_addr <=
          (matches_8_0 ? io_enqData_0_addr : 32'h0)
          | (matches_8_1 ? io_enqData_1_addr : 32'h0)
          | (matches_8_2 ? io_enqData_2_addr : 32'h0)
          | (matches_8_3 ? io_enqData_3_addr : 32'h0)
          | (matches_8_4 ? io_enqData_4_addr : 32'h0)
          | (matches_8_5 ? io_enqData_5_addr : 32'h0)
          | (matches_8_6 ? io_enqData_6_addr : 32'h0)
          | (matches_8_7 ? io_enqData_7_addr : 32'h0)
          | (matches_8_8 ? io_enqData_8_addr : 32'h0)
          | (matches_8_9 ? io_enqData_9_addr : 32'h0)
          | (matches_8_10 ? io_enqData_10_addr : 32'h0)
          | (matches_8_11 ? io_enqData_11_addr : 32'h0)
          | (matches_8_12 ? io_enqData_12_addr : 32'h0)
          | (matches_8_13 ? io_enqData_13_addr : 32'h0)
          | (matches_8_14 ? io_enqData_14_addr : 32'h0)
          | (matches_8_15 ? io_enqData_15_addr : 32'h0);
        buffer_8_inst <=
          (matches_8_0 ? io_enqData_0_inst : 32'h0)
          | (matches_8_1 ? io_enqData_1_inst : 32'h0)
          | (matches_8_2 ? io_enqData_2_inst : 32'h0)
          | (matches_8_3 ? io_enqData_3_inst : 32'h0)
          | (matches_8_4 ? io_enqData_4_inst : 32'h0)
          | (matches_8_5 ? io_enqData_5_inst : 32'h0)
          | (matches_8_6 ? io_enqData_6_inst : 32'h0)
          | (matches_8_7 ? io_enqData_7_inst : 32'h0)
          | (matches_8_8 ? io_enqData_8_inst : 32'h0)
          | (matches_8_9 ? io_enqData_9_inst : 32'h0)
          | (matches_8_10 ? io_enqData_10_inst : 32'h0)
          | (matches_8_11 ? io_enqData_11_inst : 32'h0)
          | (matches_8_12 ? io_enqData_12_inst : 32'h0)
          | (matches_8_13 ? io_enqData_13_inst : 32'h0)
          | (matches_8_14 ? io_enqData_14_inst : 32'h0)
          | (matches_8_15 ? io_enqData_15_inst : 32'h0);
        buffer_8_idx <=
          (matches_8_0 ? io_enqData_0_idx : 7'h0)
          | (matches_8_1 ? io_enqData_1_idx : 7'h0)
          | (matches_8_2 ? io_enqData_2_idx : 7'h0)
          | (matches_8_3 ? io_enqData_3_idx : 7'h0)
          | (matches_8_4 ? io_enqData_4_idx : 7'h0)
          | (matches_8_5 ? io_enqData_5_idx : 7'h0)
          | (matches_8_6 ? io_enqData_6_idx : 7'h0)
          | (matches_8_7 ? io_enqData_7_idx : 7'h0)
          | (matches_8_8 ? io_enqData_8_idx : 7'h0)
          | (matches_8_9 ? io_enqData_9_idx : 7'h0)
          | (matches_8_10 ? io_enqData_10_idx : 7'h0)
          | (matches_8_11 ? io_enqData_11_idx : 7'h0)
          | (matches_8_12 ? io_enqData_12_idx : 7'h0)
          | (matches_8_13 ? io_enqData_13_idx : 7'h0)
          | (matches_8_14 ? io_enqData_14_idx : 7'h0)
          | (matches_8_15 ? io_enqData_15_idx : 7'h0);
        buffer_8_trap <=
          matches_8_0 & io_enqData_0_trap | matches_8_1 & io_enqData_1_trap | matches_8_2
          & io_enqData_2_trap | matches_8_3 & io_enqData_3_trap | matches_8_4
          & io_enqData_4_trap | matches_8_5 & io_enqData_5_trap | matches_8_6
          & io_enqData_6_trap | matches_8_7 & io_enqData_7_trap | matches_8_8
          & io_enqData_8_trap | matches_8_9 & io_enqData_9_trap | matches_8_10
          & io_enqData_10_trap | matches_8_11 & io_enqData_11_trap | matches_8_12
          & io_enqData_12_trap | matches_8_13 & io_enqData_13_trap | matches_8_14
          & io_enqData_14_trap | matches_8_15 & io_enqData_15_trap;
        buffer_8_isControlFlow <=
          matches_8_0 & io_enqData_0_isControlFlow | matches_8_1
          & io_enqData_1_isControlFlow | matches_8_2 & io_enqData_2_isControlFlow
          | matches_8_3 & io_enqData_3_isControlFlow | matches_8_4
          & io_enqData_4_isControlFlow | matches_8_5 & io_enqData_5_isControlFlow
          | matches_8_6 & io_enqData_6_isControlFlow | matches_8_7
          & io_enqData_7_isControlFlow | matches_8_8 & io_enqData_8_isControlFlow
          | matches_8_9 & io_enqData_9_isControlFlow | matches_8_10
          & io_enqData_10_isControlFlow | matches_8_11 & io_enqData_11_isControlFlow
          | matches_8_12 & io_enqData_12_isControlFlow | matches_8_13
          & io_enqData_13_isControlFlow | matches_8_14 & io_enqData_14_isControlFlow
          | matches_8_15 & io_enqData_15_isControlFlow;
        buffer_8_isBranch <=
          matches_8_0 & io_enqData_0_isBranch | matches_8_1 & io_enqData_1_isBranch
          | matches_8_2 & io_enqData_2_isBranch | matches_8_3 & io_enqData_3_isBranch
          | matches_8_4 & io_enqData_4_isBranch | matches_8_5 & io_enqData_5_isBranch
          | matches_8_6 & io_enqData_6_isBranch | matches_8_7 & io_enqData_7_isBranch
          | matches_8_8 & io_enqData_8_isBranch | matches_8_9 & io_enqData_9_isBranch
          | matches_8_10 & io_enqData_10_isBranch | matches_8_11 & io_enqData_11_isBranch
          | matches_8_12 & io_enqData_12_isBranch | matches_8_13 & io_enqData_13_isBranch
          | matches_8_14 & io_enqData_14_isBranch | matches_8_15 & io_enqData_15_isBranch;
        buffer_8_isVector <=
          matches_8_0 & io_enqData_0_isVector | matches_8_1 & io_enqData_1_isVector
          | matches_8_2 & io_enqData_2_isVector | matches_8_3 & io_enqData_3_isVector
          | matches_8_4 & io_enqData_4_isVector | matches_8_5 & io_enqData_5_isVector
          | matches_8_6 & io_enqData_6_isVector | matches_8_7 & io_enqData_7_isVector
          | matches_8_8 & io_enqData_8_isVector | matches_8_9 & io_enqData_9_isVector
          | matches_8_10 & io_enqData_10_isVector | matches_8_11 & io_enqData_11_isVector
          | matches_8_12 & io_enqData_12_isVector | matches_8_13 & io_enqData_13_isVector
          | matches_8_14 & io_enqData_14_isVector | matches_8_15 & io_enqData_15_isVector;
        buffer_8_resetsVstart <=
          matches_8_0 & io_enqData_0_resetsVstart | matches_8_1
          & io_enqData_1_resetsVstart | matches_8_2 & io_enqData_2_resetsVstart
          | matches_8_3 & io_enqData_3_resetsVstart | matches_8_4
          & io_enqData_4_resetsVstart | matches_8_5 & io_enqData_5_resetsVstart
          | matches_8_6 & io_enqData_6_resetsVstart | matches_8_7
          & io_enqData_7_resetsVstart | matches_8_8 & io_enqData_8_resetsVstart
          | matches_8_9 & io_enqData_9_resetsVstart | matches_8_10
          & io_enqData_10_resetsVstart | matches_8_11 & io_enqData_11_resetsVstart
          | matches_8_12 & io_enqData_12_resetsVstart | matches_8_13
          & io_enqData_13_resetsVstart | matches_8_14 & io_enqData_14_resetsVstart
          | matches_8_15 & io_enqData_15_resetsVstart;
        buffer_8_linkOk <=
          matches_8_0 & io_enqData_0_linkOk | matches_8_1 & io_enqData_1_linkOk
          | matches_8_2 & io_enqData_2_linkOk | matches_8_3 & io_enqData_3_linkOk
          | matches_8_4 & io_enqData_4_linkOk | matches_8_5 & io_enqData_5_linkOk
          | matches_8_6 & io_enqData_6_linkOk | matches_8_7 & io_enqData_7_linkOk
          | matches_8_8 & io_enqData_8_linkOk | matches_8_9 & io_enqData_9_linkOk
          | matches_8_10 & io_enqData_10_linkOk | matches_8_11 & io_enqData_11_linkOk
          | matches_8_12 & io_enqData_12_linkOk | matches_8_13 & io_enqData_13_linkOk
          | matches_8_14 & io_enqData_14_linkOk | matches_8_15 & io_enqData_15_linkOk;
        buffer_8_isEcall <=
          matches_8_0 & io_enqData_0_isEcall | matches_8_1 & io_enqData_1_isEcall
          | matches_8_2 & io_enqData_2_isEcall | matches_8_3 & io_enqData_3_isEcall
          | matches_8_4 & io_enqData_4_isEcall | matches_8_5 & io_enqData_5_isEcall
          | matches_8_6 & io_enqData_6_isEcall | matches_8_7 & io_enqData_7_isEcall
          | matches_8_8 & io_enqData_8_isEcall | matches_8_9 & io_enqData_9_isEcall
          | matches_8_10 & io_enqData_10_isEcall | matches_8_11 & io_enqData_11_isEcall
          | matches_8_12 & io_enqData_12_isEcall | matches_8_13 & io_enqData_13_isEcall
          | matches_8_14 & io_enqData_14_isEcall | matches_8_15 & io_enqData_15_isEcall;
        buffer_8_isMpause <=
          matches_8_0 & io_enqData_0_isMpause | matches_8_1 & io_enqData_1_isMpause
          | matches_8_2 & io_enqData_2_isMpause | matches_8_3 & io_enqData_3_isMpause
          | matches_8_4 & io_enqData_4_isMpause | matches_8_5 & io_enqData_5_isMpause
          | matches_8_6 & io_enqData_6_isMpause | matches_8_7 & io_enqData_7_isMpause
          | matches_8_8 & io_enqData_8_isMpause | matches_8_9 & io_enqData_9_isMpause
          | matches_8_10 & io_enqData_10_isMpause | matches_8_11 & io_enqData_11_isMpause
          | matches_8_12 & io_enqData_12_isMpause | matches_8_13 & io_enqData_13_isMpause
          | matches_8_14 & io_enqData_14_isMpause | matches_8_15 & io_enqData_15_isMpause;
        buffer_8_isTile <=
          matches_8_0 & io_enqData_0_isTile | matches_8_1 & io_enqData_1_isTile
          | matches_8_2 & io_enqData_2_isTile | matches_8_3 & io_enqData_3_isTile
          | matches_8_4 & io_enqData_4_isTile | matches_8_5 & io_enqData_5_isTile
          | matches_8_6 & io_enqData_6_isTile | matches_8_7 & io_enqData_7_isTile
          | matches_8_8 & io_enqData_8_isTile | matches_8_9 & io_enqData_9_isTile
          | matches_8_10 & io_enqData_10_isTile | matches_8_11 & io_enqData_11_isTile
          | matches_8_12 & io_enqData_12_isTile | matches_8_13 & io_enqData_13_isTile
          | matches_8_14 & io_enqData_14_isTile | matches_8_15 & io_enqData_15_isTile;
        buffer_8_isMtypeWrite <=
          matches_8_0 & io_enqData_0_isMtypeWrite | matches_8_1
          & io_enqData_1_isMtypeWrite | matches_8_2 & io_enqData_2_isMtypeWrite
          | matches_8_3 & io_enqData_3_isMtypeWrite | matches_8_4
          & io_enqData_4_isMtypeWrite | matches_8_5 & io_enqData_5_isMtypeWrite
          | matches_8_6 & io_enqData_6_isMtypeWrite | matches_8_7
          & io_enqData_7_isMtypeWrite | matches_8_8 & io_enqData_8_isMtypeWrite
          | matches_8_9 & io_enqData_9_isMtypeWrite | matches_8_10
          & io_enqData_10_isMtypeWrite | matches_8_11 & io_enqData_11_isMtypeWrite
          | matches_8_12 & io_enqData_12_isMtypeWrite | matches_8_13
          & io_enqData_13_isMtypeWrite | matches_8_14 & io_enqData_14_isMtypeWrite
          | matches_8_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_9_15,
            matches_9_14,
            matches_9_13,
            matches_9_12,
            matches_9_11,
            matches_9_10,
            matches_9_9,
            matches_9_8,
            matches_9_7,
            matches_9_6,
            matches_9_5,
            matches_9_4,
            matches_9_3,
            matches_9_2,
            matches_9_1,
            matches_9_0}) begin
        buffer_9_addr <=
          (matches_9_0 ? io_enqData_0_addr : 32'h0)
          | (matches_9_1 ? io_enqData_1_addr : 32'h0)
          | (matches_9_2 ? io_enqData_2_addr : 32'h0)
          | (matches_9_3 ? io_enqData_3_addr : 32'h0)
          | (matches_9_4 ? io_enqData_4_addr : 32'h0)
          | (matches_9_5 ? io_enqData_5_addr : 32'h0)
          | (matches_9_6 ? io_enqData_6_addr : 32'h0)
          | (matches_9_7 ? io_enqData_7_addr : 32'h0)
          | (matches_9_8 ? io_enqData_8_addr : 32'h0)
          | (matches_9_9 ? io_enqData_9_addr : 32'h0)
          | (matches_9_10 ? io_enqData_10_addr : 32'h0)
          | (matches_9_11 ? io_enqData_11_addr : 32'h0)
          | (matches_9_12 ? io_enqData_12_addr : 32'h0)
          | (matches_9_13 ? io_enqData_13_addr : 32'h0)
          | (matches_9_14 ? io_enqData_14_addr : 32'h0)
          | (matches_9_15 ? io_enqData_15_addr : 32'h0);
        buffer_9_inst <=
          (matches_9_0 ? io_enqData_0_inst : 32'h0)
          | (matches_9_1 ? io_enqData_1_inst : 32'h0)
          | (matches_9_2 ? io_enqData_2_inst : 32'h0)
          | (matches_9_3 ? io_enqData_3_inst : 32'h0)
          | (matches_9_4 ? io_enqData_4_inst : 32'h0)
          | (matches_9_5 ? io_enqData_5_inst : 32'h0)
          | (matches_9_6 ? io_enqData_6_inst : 32'h0)
          | (matches_9_7 ? io_enqData_7_inst : 32'h0)
          | (matches_9_8 ? io_enqData_8_inst : 32'h0)
          | (matches_9_9 ? io_enqData_9_inst : 32'h0)
          | (matches_9_10 ? io_enqData_10_inst : 32'h0)
          | (matches_9_11 ? io_enqData_11_inst : 32'h0)
          | (matches_9_12 ? io_enqData_12_inst : 32'h0)
          | (matches_9_13 ? io_enqData_13_inst : 32'h0)
          | (matches_9_14 ? io_enqData_14_inst : 32'h0)
          | (matches_9_15 ? io_enqData_15_inst : 32'h0);
        buffer_9_idx <=
          (matches_9_0 ? io_enqData_0_idx : 7'h0)
          | (matches_9_1 ? io_enqData_1_idx : 7'h0)
          | (matches_9_2 ? io_enqData_2_idx : 7'h0)
          | (matches_9_3 ? io_enqData_3_idx : 7'h0)
          | (matches_9_4 ? io_enqData_4_idx : 7'h0)
          | (matches_9_5 ? io_enqData_5_idx : 7'h0)
          | (matches_9_6 ? io_enqData_6_idx : 7'h0)
          | (matches_9_7 ? io_enqData_7_idx : 7'h0)
          | (matches_9_8 ? io_enqData_8_idx : 7'h0)
          | (matches_9_9 ? io_enqData_9_idx : 7'h0)
          | (matches_9_10 ? io_enqData_10_idx : 7'h0)
          | (matches_9_11 ? io_enqData_11_idx : 7'h0)
          | (matches_9_12 ? io_enqData_12_idx : 7'h0)
          | (matches_9_13 ? io_enqData_13_idx : 7'h0)
          | (matches_9_14 ? io_enqData_14_idx : 7'h0)
          | (matches_9_15 ? io_enqData_15_idx : 7'h0);
        buffer_9_trap <=
          matches_9_0 & io_enqData_0_trap | matches_9_1 & io_enqData_1_trap | matches_9_2
          & io_enqData_2_trap | matches_9_3 & io_enqData_3_trap | matches_9_4
          & io_enqData_4_trap | matches_9_5 & io_enqData_5_trap | matches_9_6
          & io_enqData_6_trap | matches_9_7 & io_enqData_7_trap | matches_9_8
          & io_enqData_8_trap | matches_9_9 & io_enqData_9_trap | matches_9_10
          & io_enqData_10_trap | matches_9_11 & io_enqData_11_trap | matches_9_12
          & io_enqData_12_trap | matches_9_13 & io_enqData_13_trap | matches_9_14
          & io_enqData_14_trap | matches_9_15 & io_enqData_15_trap;
        buffer_9_isControlFlow <=
          matches_9_0 & io_enqData_0_isControlFlow | matches_9_1
          & io_enqData_1_isControlFlow | matches_9_2 & io_enqData_2_isControlFlow
          | matches_9_3 & io_enqData_3_isControlFlow | matches_9_4
          & io_enqData_4_isControlFlow | matches_9_5 & io_enqData_5_isControlFlow
          | matches_9_6 & io_enqData_6_isControlFlow | matches_9_7
          & io_enqData_7_isControlFlow | matches_9_8 & io_enqData_8_isControlFlow
          | matches_9_9 & io_enqData_9_isControlFlow | matches_9_10
          & io_enqData_10_isControlFlow | matches_9_11 & io_enqData_11_isControlFlow
          | matches_9_12 & io_enqData_12_isControlFlow | matches_9_13
          & io_enqData_13_isControlFlow | matches_9_14 & io_enqData_14_isControlFlow
          | matches_9_15 & io_enqData_15_isControlFlow;
        buffer_9_isBranch <=
          matches_9_0 & io_enqData_0_isBranch | matches_9_1 & io_enqData_1_isBranch
          | matches_9_2 & io_enqData_2_isBranch | matches_9_3 & io_enqData_3_isBranch
          | matches_9_4 & io_enqData_4_isBranch | matches_9_5 & io_enqData_5_isBranch
          | matches_9_6 & io_enqData_6_isBranch | matches_9_7 & io_enqData_7_isBranch
          | matches_9_8 & io_enqData_8_isBranch | matches_9_9 & io_enqData_9_isBranch
          | matches_9_10 & io_enqData_10_isBranch | matches_9_11 & io_enqData_11_isBranch
          | matches_9_12 & io_enqData_12_isBranch | matches_9_13 & io_enqData_13_isBranch
          | matches_9_14 & io_enqData_14_isBranch | matches_9_15 & io_enqData_15_isBranch;
        buffer_9_isVector <=
          matches_9_0 & io_enqData_0_isVector | matches_9_1 & io_enqData_1_isVector
          | matches_9_2 & io_enqData_2_isVector | matches_9_3 & io_enqData_3_isVector
          | matches_9_4 & io_enqData_4_isVector | matches_9_5 & io_enqData_5_isVector
          | matches_9_6 & io_enqData_6_isVector | matches_9_7 & io_enqData_7_isVector
          | matches_9_8 & io_enqData_8_isVector | matches_9_9 & io_enqData_9_isVector
          | matches_9_10 & io_enqData_10_isVector | matches_9_11 & io_enqData_11_isVector
          | matches_9_12 & io_enqData_12_isVector | matches_9_13 & io_enqData_13_isVector
          | matches_9_14 & io_enqData_14_isVector | matches_9_15 & io_enqData_15_isVector;
        buffer_9_resetsVstart <=
          matches_9_0 & io_enqData_0_resetsVstart | matches_9_1
          & io_enqData_1_resetsVstart | matches_9_2 & io_enqData_2_resetsVstart
          | matches_9_3 & io_enqData_3_resetsVstart | matches_9_4
          & io_enqData_4_resetsVstart | matches_9_5 & io_enqData_5_resetsVstart
          | matches_9_6 & io_enqData_6_resetsVstart | matches_9_7
          & io_enqData_7_resetsVstart | matches_9_8 & io_enqData_8_resetsVstart
          | matches_9_9 & io_enqData_9_resetsVstart | matches_9_10
          & io_enqData_10_resetsVstart | matches_9_11 & io_enqData_11_resetsVstart
          | matches_9_12 & io_enqData_12_resetsVstart | matches_9_13
          & io_enqData_13_resetsVstart | matches_9_14 & io_enqData_14_resetsVstart
          | matches_9_15 & io_enqData_15_resetsVstart;
        buffer_9_linkOk <=
          matches_9_0 & io_enqData_0_linkOk | matches_9_1 & io_enqData_1_linkOk
          | matches_9_2 & io_enqData_2_linkOk | matches_9_3 & io_enqData_3_linkOk
          | matches_9_4 & io_enqData_4_linkOk | matches_9_5 & io_enqData_5_linkOk
          | matches_9_6 & io_enqData_6_linkOk | matches_9_7 & io_enqData_7_linkOk
          | matches_9_8 & io_enqData_8_linkOk | matches_9_9 & io_enqData_9_linkOk
          | matches_9_10 & io_enqData_10_linkOk | matches_9_11 & io_enqData_11_linkOk
          | matches_9_12 & io_enqData_12_linkOk | matches_9_13 & io_enqData_13_linkOk
          | matches_9_14 & io_enqData_14_linkOk | matches_9_15 & io_enqData_15_linkOk;
        buffer_9_isEcall <=
          matches_9_0 & io_enqData_0_isEcall | matches_9_1 & io_enqData_1_isEcall
          | matches_9_2 & io_enqData_2_isEcall | matches_9_3 & io_enqData_3_isEcall
          | matches_9_4 & io_enqData_4_isEcall | matches_9_5 & io_enqData_5_isEcall
          | matches_9_6 & io_enqData_6_isEcall | matches_9_7 & io_enqData_7_isEcall
          | matches_9_8 & io_enqData_8_isEcall | matches_9_9 & io_enqData_9_isEcall
          | matches_9_10 & io_enqData_10_isEcall | matches_9_11 & io_enqData_11_isEcall
          | matches_9_12 & io_enqData_12_isEcall | matches_9_13 & io_enqData_13_isEcall
          | matches_9_14 & io_enqData_14_isEcall | matches_9_15 & io_enqData_15_isEcall;
        buffer_9_isMpause <=
          matches_9_0 & io_enqData_0_isMpause | matches_9_1 & io_enqData_1_isMpause
          | matches_9_2 & io_enqData_2_isMpause | matches_9_3 & io_enqData_3_isMpause
          | matches_9_4 & io_enqData_4_isMpause | matches_9_5 & io_enqData_5_isMpause
          | matches_9_6 & io_enqData_6_isMpause | matches_9_7 & io_enqData_7_isMpause
          | matches_9_8 & io_enqData_8_isMpause | matches_9_9 & io_enqData_9_isMpause
          | matches_9_10 & io_enqData_10_isMpause | matches_9_11 & io_enqData_11_isMpause
          | matches_9_12 & io_enqData_12_isMpause | matches_9_13 & io_enqData_13_isMpause
          | matches_9_14 & io_enqData_14_isMpause | matches_9_15 & io_enqData_15_isMpause;
        buffer_9_isTile <=
          matches_9_0 & io_enqData_0_isTile | matches_9_1 & io_enqData_1_isTile
          | matches_9_2 & io_enqData_2_isTile | matches_9_3 & io_enqData_3_isTile
          | matches_9_4 & io_enqData_4_isTile | matches_9_5 & io_enqData_5_isTile
          | matches_9_6 & io_enqData_6_isTile | matches_9_7 & io_enqData_7_isTile
          | matches_9_8 & io_enqData_8_isTile | matches_9_9 & io_enqData_9_isTile
          | matches_9_10 & io_enqData_10_isTile | matches_9_11 & io_enqData_11_isTile
          | matches_9_12 & io_enqData_12_isTile | matches_9_13 & io_enqData_13_isTile
          | matches_9_14 & io_enqData_14_isTile | matches_9_15 & io_enqData_15_isTile;
        buffer_9_isMtypeWrite <=
          matches_9_0 & io_enqData_0_isMtypeWrite | matches_9_1
          & io_enqData_1_isMtypeWrite | matches_9_2 & io_enqData_2_isMtypeWrite
          | matches_9_3 & io_enqData_3_isMtypeWrite | matches_9_4
          & io_enqData_4_isMtypeWrite | matches_9_5 & io_enqData_5_isMtypeWrite
          | matches_9_6 & io_enqData_6_isMtypeWrite | matches_9_7
          & io_enqData_7_isMtypeWrite | matches_9_8 & io_enqData_8_isMtypeWrite
          | matches_9_9 & io_enqData_9_isMtypeWrite | matches_9_10
          & io_enqData_10_isMtypeWrite | matches_9_11 & io_enqData_11_isMtypeWrite
          | matches_9_12 & io_enqData_12_isMtypeWrite | matches_9_13
          & io_enqData_13_isMtypeWrite | matches_9_14 & io_enqData_14_isMtypeWrite
          | matches_9_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_10_15,
            matches_10_14,
            matches_10_13,
            matches_10_12,
            matches_10_11,
            matches_10_10,
            matches_10_9,
            matches_10_8,
            matches_10_7,
            matches_10_6,
            matches_10_5,
            matches_10_4,
            matches_10_3,
            matches_10_2,
            matches_10_1,
            matches_10_0}) begin
        buffer_10_addr <=
          (matches_10_0 ? io_enqData_0_addr : 32'h0)
          | (matches_10_1 ? io_enqData_1_addr : 32'h0)
          | (matches_10_2 ? io_enqData_2_addr : 32'h0)
          | (matches_10_3 ? io_enqData_3_addr : 32'h0)
          | (matches_10_4 ? io_enqData_4_addr : 32'h0)
          | (matches_10_5 ? io_enqData_5_addr : 32'h0)
          | (matches_10_6 ? io_enqData_6_addr : 32'h0)
          | (matches_10_7 ? io_enqData_7_addr : 32'h0)
          | (matches_10_8 ? io_enqData_8_addr : 32'h0)
          | (matches_10_9 ? io_enqData_9_addr : 32'h0)
          | (matches_10_10 ? io_enqData_10_addr : 32'h0)
          | (matches_10_11 ? io_enqData_11_addr : 32'h0)
          | (matches_10_12 ? io_enqData_12_addr : 32'h0)
          | (matches_10_13 ? io_enqData_13_addr : 32'h0)
          | (matches_10_14 ? io_enqData_14_addr : 32'h0)
          | (matches_10_15 ? io_enqData_15_addr : 32'h0);
        buffer_10_inst <=
          (matches_10_0 ? io_enqData_0_inst : 32'h0)
          | (matches_10_1 ? io_enqData_1_inst : 32'h0)
          | (matches_10_2 ? io_enqData_2_inst : 32'h0)
          | (matches_10_3 ? io_enqData_3_inst : 32'h0)
          | (matches_10_4 ? io_enqData_4_inst : 32'h0)
          | (matches_10_5 ? io_enqData_5_inst : 32'h0)
          | (matches_10_6 ? io_enqData_6_inst : 32'h0)
          | (matches_10_7 ? io_enqData_7_inst : 32'h0)
          | (matches_10_8 ? io_enqData_8_inst : 32'h0)
          | (matches_10_9 ? io_enqData_9_inst : 32'h0)
          | (matches_10_10 ? io_enqData_10_inst : 32'h0)
          | (matches_10_11 ? io_enqData_11_inst : 32'h0)
          | (matches_10_12 ? io_enqData_12_inst : 32'h0)
          | (matches_10_13 ? io_enqData_13_inst : 32'h0)
          | (matches_10_14 ? io_enqData_14_inst : 32'h0)
          | (matches_10_15 ? io_enqData_15_inst : 32'h0);
        buffer_10_idx <=
          (matches_10_0 ? io_enqData_0_idx : 7'h0)
          | (matches_10_1 ? io_enqData_1_idx : 7'h0)
          | (matches_10_2 ? io_enqData_2_idx : 7'h0)
          | (matches_10_3 ? io_enqData_3_idx : 7'h0)
          | (matches_10_4 ? io_enqData_4_idx : 7'h0)
          | (matches_10_5 ? io_enqData_5_idx : 7'h0)
          | (matches_10_6 ? io_enqData_6_idx : 7'h0)
          | (matches_10_7 ? io_enqData_7_idx : 7'h0)
          | (matches_10_8 ? io_enqData_8_idx : 7'h0)
          | (matches_10_9 ? io_enqData_9_idx : 7'h0)
          | (matches_10_10 ? io_enqData_10_idx : 7'h0)
          | (matches_10_11 ? io_enqData_11_idx : 7'h0)
          | (matches_10_12 ? io_enqData_12_idx : 7'h0)
          | (matches_10_13 ? io_enqData_13_idx : 7'h0)
          | (matches_10_14 ? io_enqData_14_idx : 7'h0)
          | (matches_10_15 ? io_enqData_15_idx : 7'h0);
        buffer_10_trap <=
          matches_10_0 & io_enqData_0_trap | matches_10_1 & io_enqData_1_trap
          | matches_10_2 & io_enqData_2_trap | matches_10_3 & io_enqData_3_trap
          | matches_10_4 & io_enqData_4_trap | matches_10_5 & io_enqData_5_trap
          | matches_10_6 & io_enqData_6_trap | matches_10_7 & io_enqData_7_trap
          | matches_10_8 & io_enqData_8_trap | matches_10_9 & io_enqData_9_trap
          | matches_10_10 & io_enqData_10_trap | matches_10_11 & io_enqData_11_trap
          | matches_10_12 & io_enqData_12_trap | matches_10_13 & io_enqData_13_trap
          | matches_10_14 & io_enqData_14_trap | matches_10_15 & io_enqData_15_trap;
        buffer_10_isControlFlow <=
          matches_10_0 & io_enqData_0_isControlFlow | matches_10_1
          & io_enqData_1_isControlFlow | matches_10_2 & io_enqData_2_isControlFlow
          | matches_10_3 & io_enqData_3_isControlFlow | matches_10_4
          & io_enqData_4_isControlFlow | matches_10_5 & io_enqData_5_isControlFlow
          | matches_10_6 & io_enqData_6_isControlFlow | matches_10_7
          & io_enqData_7_isControlFlow | matches_10_8 & io_enqData_8_isControlFlow
          | matches_10_9 & io_enqData_9_isControlFlow | matches_10_10
          & io_enqData_10_isControlFlow | matches_10_11 & io_enqData_11_isControlFlow
          | matches_10_12 & io_enqData_12_isControlFlow | matches_10_13
          & io_enqData_13_isControlFlow | matches_10_14 & io_enqData_14_isControlFlow
          | matches_10_15 & io_enqData_15_isControlFlow;
        buffer_10_isBranch <=
          matches_10_0 & io_enqData_0_isBranch | matches_10_1 & io_enqData_1_isBranch
          | matches_10_2 & io_enqData_2_isBranch | matches_10_3 & io_enqData_3_isBranch
          | matches_10_4 & io_enqData_4_isBranch | matches_10_5 & io_enqData_5_isBranch
          | matches_10_6 & io_enqData_6_isBranch | matches_10_7 & io_enqData_7_isBranch
          | matches_10_8 & io_enqData_8_isBranch | matches_10_9 & io_enqData_9_isBranch
          | matches_10_10 & io_enqData_10_isBranch | matches_10_11
          & io_enqData_11_isBranch | matches_10_12 & io_enqData_12_isBranch
          | matches_10_13 & io_enqData_13_isBranch | matches_10_14
          & io_enqData_14_isBranch | matches_10_15 & io_enqData_15_isBranch;
        buffer_10_isVector <=
          matches_10_0 & io_enqData_0_isVector | matches_10_1 & io_enqData_1_isVector
          | matches_10_2 & io_enqData_2_isVector | matches_10_3 & io_enqData_3_isVector
          | matches_10_4 & io_enqData_4_isVector | matches_10_5 & io_enqData_5_isVector
          | matches_10_6 & io_enqData_6_isVector | matches_10_7 & io_enqData_7_isVector
          | matches_10_8 & io_enqData_8_isVector | matches_10_9 & io_enqData_9_isVector
          | matches_10_10 & io_enqData_10_isVector | matches_10_11
          & io_enqData_11_isVector | matches_10_12 & io_enqData_12_isVector
          | matches_10_13 & io_enqData_13_isVector | matches_10_14
          & io_enqData_14_isVector | matches_10_15 & io_enqData_15_isVector;
        buffer_10_resetsVstart <=
          matches_10_0 & io_enqData_0_resetsVstart | matches_10_1
          & io_enqData_1_resetsVstart | matches_10_2 & io_enqData_2_resetsVstart
          | matches_10_3 & io_enqData_3_resetsVstart | matches_10_4
          & io_enqData_4_resetsVstart | matches_10_5 & io_enqData_5_resetsVstart
          | matches_10_6 & io_enqData_6_resetsVstart | matches_10_7
          & io_enqData_7_resetsVstart | matches_10_8 & io_enqData_8_resetsVstart
          | matches_10_9 & io_enqData_9_resetsVstart | matches_10_10
          & io_enqData_10_resetsVstart | matches_10_11 & io_enqData_11_resetsVstart
          | matches_10_12 & io_enqData_12_resetsVstart | matches_10_13
          & io_enqData_13_resetsVstart | matches_10_14 & io_enqData_14_resetsVstart
          | matches_10_15 & io_enqData_15_resetsVstart;
        buffer_10_linkOk <=
          matches_10_0 & io_enqData_0_linkOk | matches_10_1 & io_enqData_1_linkOk
          | matches_10_2 & io_enqData_2_linkOk | matches_10_3 & io_enqData_3_linkOk
          | matches_10_4 & io_enqData_4_linkOk | matches_10_5 & io_enqData_5_linkOk
          | matches_10_6 & io_enqData_6_linkOk | matches_10_7 & io_enqData_7_linkOk
          | matches_10_8 & io_enqData_8_linkOk | matches_10_9 & io_enqData_9_linkOk
          | matches_10_10 & io_enqData_10_linkOk | matches_10_11 & io_enqData_11_linkOk
          | matches_10_12 & io_enqData_12_linkOk | matches_10_13 & io_enqData_13_linkOk
          | matches_10_14 & io_enqData_14_linkOk | matches_10_15 & io_enqData_15_linkOk;
        buffer_10_isEcall <=
          matches_10_0 & io_enqData_0_isEcall | matches_10_1 & io_enqData_1_isEcall
          | matches_10_2 & io_enqData_2_isEcall | matches_10_3 & io_enqData_3_isEcall
          | matches_10_4 & io_enqData_4_isEcall | matches_10_5 & io_enqData_5_isEcall
          | matches_10_6 & io_enqData_6_isEcall | matches_10_7 & io_enqData_7_isEcall
          | matches_10_8 & io_enqData_8_isEcall | matches_10_9 & io_enqData_9_isEcall
          | matches_10_10 & io_enqData_10_isEcall | matches_10_11 & io_enqData_11_isEcall
          | matches_10_12 & io_enqData_12_isEcall | matches_10_13 & io_enqData_13_isEcall
          | matches_10_14 & io_enqData_14_isEcall | matches_10_15 & io_enqData_15_isEcall;
        buffer_10_isMpause <=
          matches_10_0 & io_enqData_0_isMpause | matches_10_1 & io_enqData_1_isMpause
          | matches_10_2 & io_enqData_2_isMpause | matches_10_3 & io_enqData_3_isMpause
          | matches_10_4 & io_enqData_4_isMpause | matches_10_5 & io_enqData_5_isMpause
          | matches_10_6 & io_enqData_6_isMpause | matches_10_7 & io_enqData_7_isMpause
          | matches_10_8 & io_enqData_8_isMpause | matches_10_9 & io_enqData_9_isMpause
          | matches_10_10 & io_enqData_10_isMpause | matches_10_11
          & io_enqData_11_isMpause | matches_10_12 & io_enqData_12_isMpause
          | matches_10_13 & io_enqData_13_isMpause | matches_10_14
          & io_enqData_14_isMpause | matches_10_15 & io_enqData_15_isMpause;
        buffer_10_isTile <=
          matches_10_0 & io_enqData_0_isTile | matches_10_1 & io_enqData_1_isTile
          | matches_10_2 & io_enqData_2_isTile | matches_10_3 & io_enqData_3_isTile
          | matches_10_4 & io_enqData_4_isTile | matches_10_5 & io_enqData_5_isTile
          | matches_10_6 & io_enqData_6_isTile | matches_10_7 & io_enqData_7_isTile
          | matches_10_8 & io_enqData_8_isTile | matches_10_9 & io_enqData_9_isTile
          | matches_10_10 & io_enqData_10_isTile | matches_10_11 & io_enqData_11_isTile
          | matches_10_12 & io_enqData_12_isTile | matches_10_13 & io_enqData_13_isTile
          | matches_10_14 & io_enqData_14_isTile | matches_10_15 & io_enqData_15_isTile;
        buffer_10_isMtypeWrite <=
          matches_10_0 & io_enqData_0_isMtypeWrite | matches_10_1
          & io_enqData_1_isMtypeWrite | matches_10_2 & io_enqData_2_isMtypeWrite
          | matches_10_3 & io_enqData_3_isMtypeWrite | matches_10_4
          & io_enqData_4_isMtypeWrite | matches_10_5 & io_enqData_5_isMtypeWrite
          | matches_10_6 & io_enqData_6_isMtypeWrite | matches_10_7
          & io_enqData_7_isMtypeWrite | matches_10_8 & io_enqData_8_isMtypeWrite
          | matches_10_9 & io_enqData_9_isMtypeWrite | matches_10_10
          & io_enqData_10_isMtypeWrite | matches_10_11 & io_enqData_11_isMtypeWrite
          | matches_10_12 & io_enqData_12_isMtypeWrite | matches_10_13
          & io_enqData_13_isMtypeWrite | matches_10_14 & io_enqData_14_isMtypeWrite
          | matches_10_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_11_15,
            matches_11_14,
            matches_11_13,
            matches_11_12,
            matches_11_11,
            matches_11_10,
            matches_11_9,
            matches_11_8,
            matches_11_7,
            matches_11_6,
            matches_11_5,
            matches_11_4,
            matches_11_3,
            matches_11_2,
            matches_11_1,
            matches_11_0}) begin
        buffer_11_addr <=
          (matches_11_0 ? io_enqData_0_addr : 32'h0)
          | (matches_11_1 ? io_enqData_1_addr : 32'h0)
          | (matches_11_2 ? io_enqData_2_addr : 32'h0)
          | (matches_11_3 ? io_enqData_3_addr : 32'h0)
          | (matches_11_4 ? io_enqData_4_addr : 32'h0)
          | (matches_11_5 ? io_enqData_5_addr : 32'h0)
          | (matches_11_6 ? io_enqData_6_addr : 32'h0)
          | (matches_11_7 ? io_enqData_7_addr : 32'h0)
          | (matches_11_8 ? io_enqData_8_addr : 32'h0)
          | (matches_11_9 ? io_enqData_9_addr : 32'h0)
          | (matches_11_10 ? io_enqData_10_addr : 32'h0)
          | (matches_11_11 ? io_enqData_11_addr : 32'h0)
          | (matches_11_12 ? io_enqData_12_addr : 32'h0)
          | (matches_11_13 ? io_enqData_13_addr : 32'h0)
          | (matches_11_14 ? io_enqData_14_addr : 32'h0)
          | (matches_11_15 ? io_enqData_15_addr : 32'h0);
        buffer_11_inst <=
          (matches_11_0 ? io_enqData_0_inst : 32'h0)
          | (matches_11_1 ? io_enqData_1_inst : 32'h0)
          | (matches_11_2 ? io_enqData_2_inst : 32'h0)
          | (matches_11_3 ? io_enqData_3_inst : 32'h0)
          | (matches_11_4 ? io_enqData_4_inst : 32'h0)
          | (matches_11_5 ? io_enqData_5_inst : 32'h0)
          | (matches_11_6 ? io_enqData_6_inst : 32'h0)
          | (matches_11_7 ? io_enqData_7_inst : 32'h0)
          | (matches_11_8 ? io_enqData_8_inst : 32'h0)
          | (matches_11_9 ? io_enqData_9_inst : 32'h0)
          | (matches_11_10 ? io_enqData_10_inst : 32'h0)
          | (matches_11_11 ? io_enqData_11_inst : 32'h0)
          | (matches_11_12 ? io_enqData_12_inst : 32'h0)
          | (matches_11_13 ? io_enqData_13_inst : 32'h0)
          | (matches_11_14 ? io_enqData_14_inst : 32'h0)
          | (matches_11_15 ? io_enqData_15_inst : 32'h0);
        buffer_11_idx <=
          (matches_11_0 ? io_enqData_0_idx : 7'h0)
          | (matches_11_1 ? io_enqData_1_idx : 7'h0)
          | (matches_11_2 ? io_enqData_2_idx : 7'h0)
          | (matches_11_3 ? io_enqData_3_idx : 7'h0)
          | (matches_11_4 ? io_enqData_4_idx : 7'h0)
          | (matches_11_5 ? io_enqData_5_idx : 7'h0)
          | (matches_11_6 ? io_enqData_6_idx : 7'h0)
          | (matches_11_7 ? io_enqData_7_idx : 7'h0)
          | (matches_11_8 ? io_enqData_8_idx : 7'h0)
          | (matches_11_9 ? io_enqData_9_idx : 7'h0)
          | (matches_11_10 ? io_enqData_10_idx : 7'h0)
          | (matches_11_11 ? io_enqData_11_idx : 7'h0)
          | (matches_11_12 ? io_enqData_12_idx : 7'h0)
          | (matches_11_13 ? io_enqData_13_idx : 7'h0)
          | (matches_11_14 ? io_enqData_14_idx : 7'h0)
          | (matches_11_15 ? io_enqData_15_idx : 7'h0);
        buffer_11_trap <=
          matches_11_0 & io_enqData_0_trap | matches_11_1 & io_enqData_1_trap
          | matches_11_2 & io_enqData_2_trap | matches_11_3 & io_enqData_3_trap
          | matches_11_4 & io_enqData_4_trap | matches_11_5 & io_enqData_5_trap
          | matches_11_6 & io_enqData_6_trap | matches_11_7 & io_enqData_7_trap
          | matches_11_8 & io_enqData_8_trap | matches_11_9 & io_enqData_9_trap
          | matches_11_10 & io_enqData_10_trap | matches_11_11 & io_enqData_11_trap
          | matches_11_12 & io_enqData_12_trap | matches_11_13 & io_enqData_13_trap
          | matches_11_14 & io_enqData_14_trap | matches_11_15 & io_enqData_15_trap;
        buffer_11_isControlFlow <=
          matches_11_0 & io_enqData_0_isControlFlow | matches_11_1
          & io_enqData_1_isControlFlow | matches_11_2 & io_enqData_2_isControlFlow
          | matches_11_3 & io_enqData_3_isControlFlow | matches_11_4
          & io_enqData_4_isControlFlow | matches_11_5 & io_enqData_5_isControlFlow
          | matches_11_6 & io_enqData_6_isControlFlow | matches_11_7
          & io_enqData_7_isControlFlow | matches_11_8 & io_enqData_8_isControlFlow
          | matches_11_9 & io_enqData_9_isControlFlow | matches_11_10
          & io_enqData_10_isControlFlow | matches_11_11 & io_enqData_11_isControlFlow
          | matches_11_12 & io_enqData_12_isControlFlow | matches_11_13
          & io_enqData_13_isControlFlow | matches_11_14 & io_enqData_14_isControlFlow
          | matches_11_15 & io_enqData_15_isControlFlow;
        buffer_11_isBranch <=
          matches_11_0 & io_enqData_0_isBranch | matches_11_1 & io_enqData_1_isBranch
          | matches_11_2 & io_enqData_2_isBranch | matches_11_3 & io_enqData_3_isBranch
          | matches_11_4 & io_enqData_4_isBranch | matches_11_5 & io_enqData_5_isBranch
          | matches_11_6 & io_enqData_6_isBranch | matches_11_7 & io_enqData_7_isBranch
          | matches_11_8 & io_enqData_8_isBranch | matches_11_9 & io_enqData_9_isBranch
          | matches_11_10 & io_enqData_10_isBranch | matches_11_11
          & io_enqData_11_isBranch | matches_11_12 & io_enqData_12_isBranch
          | matches_11_13 & io_enqData_13_isBranch | matches_11_14
          & io_enqData_14_isBranch | matches_11_15 & io_enqData_15_isBranch;
        buffer_11_isVector <=
          matches_11_0 & io_enqData_0_isVector | matches_11_1 & io_enqData_1_isVector
          | matches_11_2 & io_enqData_2_isVector | matches_11_3 & io_enqData_3_isVector
          | matches_11_4 & io_enqData_4_isVector | matches_11_5 & io_enqData_5_isVector
          | matches_11_6 & io_enqData_6_isVector | matches_11_7 & io_enqData_7_isVector
          | matches_11_8 & io_enqData_8_isVector | matches_11_9 & io_enqData_9_isVector
          | matches_11_10 & io_enqData_10_isVector | matches_11_11
          & io_enqData_11_isVector | matches_11_12 & io_enqData_12_isVector
          | matches_11_13 & io_enqData_13_isVector | matches_11_14
          & io_enqData_14_isVector | matches_11_15 & io_enqData_15_isVector;
        buffer_11_resetsVstart <=
          matches_11_0 & io_enqData_0_resetsVstart | matches_11_1
          & io_enqData_1_resetsVstart | matches_11_2 & io_enqData_2_resetsVstart
          | matches_11_3 & io_enqData_3_resetsVstart | matches_11_4
          & io_enqData_4_resetsVstart | matches_11_5 & io_enqData_5_resetsVstart
          | matches_11_6 & io_enqData_6_resetsVstart | matches_11_7
          & io_enqData_7_resetsVstart | matches_11_8 & io_enqData_8_resetsVstart
          | matches_11_9 & io_enqData_9_resetsVstart | matches_11_10
          & io_enqData_10_resetsVstart | matches_11_11 & io_enqData_11_resetsVstart
          | matches_11_12 & io_enqData_12_resetsVstart | matches_11_13
          & io_enqData_13_resetsVstart | matches_11_14 & io_enqData_14_resetsVstart
          | matches_11_15 & io_enqData_15_resetsVstart;
        buffer_11_linkOk <=
          matches_11_0 & io_enqData_0_linkOk | matches_11_1 & io_enqData_1_linkOk
          | matches_11_2 & io_enqData_2_linkOk | matches_11_3 & io_enqData_3_linkOk
          | matches_11_4 & io_enqData_4_linkOk | matches_11_5 & io_enqData_5_linkOk
          | matches_11_6 & io_enqData_6_linkOk | matches_11_7 & io_enqData_7_linkOk
          | matches_11_8 & io_enqData_8_linkOk | matches_11_9 & io_enqData_9_linkOk
          | matches_11_10 & io_enqData_10_linkOk | matches_11_11 & io_enqData_11_linkOk
          | matches_11_12 & io_enqData_12_linkOk | matches_11_13 & io_enqData_13_linkOk
          | matches_11_14 & io_enqData_14_linkOk | matches_11_15 & io_enqData_15_linkOk;
        buffer_11_isEcall <=
          matches_11_0 & io_enqData_0_isEcall | matches_11_1 & io_enqData_1_isEcall
          | matches_11_2 & io_enqData_2_isEcall | matches_11_3 & io_enqData_3_isEcall
          | matches_11_4 & io_enqData_4_isEcall | matches_11_5 & io_enqData_5_isEcall
          | matches_11_6 & io_enqData_6_isEcall | matches_11_7 & io_enqData_7_isEcall
          | matches_11_8 & io_enqData_8_isEcall | matches_11_9 & io_enqData_9_isEcall
          | matches_11_10 & io_enqData_10_isEcall | matches_11_11 & io_enqData_11_isEcall
          | matches_11_12 & io_enqData_12_isEcall | matches_11_13 & io_enqData_13_isEcall
          | matches_11_14 & io_enqData_14_isEcall | matches_11_15 & io_enqData_15_isEcall;
        buffer_11_isMpause <=
          matches_11_0 & io_enqData_0_isMpause | matches_11_1 & io_enqData_1_isMpause
          | matches_11_2 & io_enqData_2_isMpause | matches_11_3 & io_enqData_3_isMpause
          | matches_11_4 & io_enqData_4_isMpause | matches_11_5 & io_enqData_5_isMpause
          | matches_11_6 & io_enqData_6_isMpause | matches_11_7 & io_enqData_7_isMpause
          | matches_11_8 & io_enqData_8_isMpause | matches_11_9 & io_enqData_9_isMpause
          | matches_11_10 & io_enqData_10_isMpause | matches_11_11
          & io_enqData_11_isMpause | matches_11_12 & io_enqData_12_isMpause
          | matches_11_13 & io_enqData_13_isMpause | matches_11_14
          & io_enqData_14_isMpause | matches_11_15 & io_enqData_15_isMpause;
        buffer_11_isTile <=
          matches_11_0 & io_enqData_0_isTile | matches_11_1 & io_enqData_1_isTile
          | matches_11_2 & io_enqData_2_isTile | matches_11_3 & io_enqData_3_isTile
          | matches_11_4 & io_enqData_4_isTile | matches_11_5 & io_enqData_5_isTile
          | matches_11_6 & io_enqData_6_isTile | matches_11_7 & io_enqData_7_isTile
          | matches_11_8 & io_enqData_8_isTile | matches_11_9 & io_enqData_9_isTile
          | matches_11_10 & io_enqData_10_isTile | matches_11_11 & io_enqData_11_isTile
          | matches_11_12 & io_enqData_12_isTile | matches_11_13 & io_enqData_13_isTile
          | matches_11_14 & io_enqData_14_isTile | matches_11_15 & io_enqData_15_isTile;
        buffer_11_isMtypeWrite <=
          matches_11_0 & io_enqData_0_isMtypeWrite | matches_11_1
          & io_enqData_1_isMtypeWrite | matches_11_2 & io_enqData_2_isMtypeWrite
          | matches_11_3 & io_enqData_3_isMtypeWrite | matches_11_4
          & io_enqData_4_isMtypeWrite | matches_11_5 & io_enqData_5_isMtypeWrite
          | matches_11_6 & io_enqData_6_isMtypeWrite | matches_11_7
          & io_enqData_7_isMtypeWrite | matches_11_8 & io_enqData_8_isMtypeWrite
          | matches_11_9 & io_enqData_9_isMtypeWrite | matches_11_10
          & io_enqData_10_isMtypeWrite | matches_11_11 & io_enqData_11_isMtypeWrite
          | matches_11_12 & io_enqData_12_isMtypeWrite | matches_11_13
          & io_enqData_13_isMtypeWrite | matches_11_14 & io_enqData_14_isMtypeWrite
          | matches_11_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_12_15,
            matches_12_14,
            matches_12_13,
            matches_12_12,
            matches_12_11,
            matches_12_10,
            matches_12_9,
            matches_12_8,
            matches_12_7,
            matches_12_6,
            matches_12_5,
            matches_12_4,
            matches_12_3,
            matches_12_2,
            matches_12_1,
            matches_12_0}) begin
        buffer_12_addr <=
          (matches_12_0 ? io_enqData_0_addr : 32'h0)
          | (matches_12_1 ? io_enqData_1_addr : 32'h0)
          | (matches_12_2 ? io_enqData_2_addr : 32'h0)
          | (matches_12_3 ? io_enqData_3_addr : 32'h0)
          | (matches_12_4 ? io_enqData_4_addr : 32'h0)
          | (matches_12_5 ? io_enqData_5_addr : 32'h0)
          | (matches_12_6 ? io_enqData_6_addr : 32'h0)
          | (matches_12_7 ? io_enqData_7_addr : 32'h0)
          | (matches_12_8 ? io_enqData_8_addr : 32'h0)
          | (matches_12_9 ? io_enqData_9_addr : 32'h0)
          | (matches_12_10 ? io_enqData_10_addr : 32'h0)
          | (matches_12_11 ? io_enqData_11_addr : 32'h0)
          | (matches_12_12 ? io_enqData_12_addr : 32'h0)
          | (matches_12_13 ? io_enqData_13_addr : 32'h0)
          | (matches_12_14 ? io_enqData_14_addr : 32'h0)
          | (matches_12_15 ? io_enqData_15_addr : 32'h0);
        buffer_12_inst <=
          (matches_12_0 ? io_enqData_0_inst : 32'h0)
          | (matches_12_1 ? io_enqData_1_inst : 32'h0)
          | (matches_12_2 ? io_enqData_2_inst : 32'h0)
          | (matches_12_3 ? io_enqData_3_inst : 32'h0)
          | (matches_12_4 ? io_enqData_4_inst : 32'h0)
          | (matches_12_5 ? io_enqData_5_inst : 32'h0)
          | (matches_12_6 ? io_enqData_6_inst : 32'h0)
          | (matches_12_7 ? io_enqData_7_inst : 32'h0)
          | (matches_12_8 ? io_enqData_8_inst : 32'h0)
          | (matches_12_9 ? io_enqData_9_inst : 32'h0)
          | (matches_12_10 ? io_enqData_10_inst : 32'h0)
          | (matches_12_11 ? io_enqData_11_inst : 32'h0)
          | (matches_12_12 ? io_enqData_12_inst : 32'h0)
          | (matches_12_13 ? io_enqData_13_inst : 32'h0)
          | (matches_12_14 ? io_enqData_14_inst : 32'h0)
          | (matches_12_15 ? io_enqData_15_inst : 32'h0);
        buffer_12_idx <=
          (matches_12_0 ? io_enqData_0_idx : 7'h0)
          | (matches_12_1 ? io_enqData_1_idx : 7'h0)
          | (matches_12_2 ? io_enqData_2_idx : 7'h0)
          | (matches_12_3 ? io_enqData_3_idx : 7'h0)
          | (matches_12_4 ? io_enqData_4_idx : 7'h0)
          | (matches_12_5 ? io_enqData_5_idx : 7'h0)
          | (matches_12_6 ? io_enqData_6_idx : 7'h0)
          | (matches_12_7 ? io_enqData_7_idx : 7'h0)
          | (matches_12_8 ? io_enqData_8_idx : 7'h0)
          | (matches_12_9 ? io_enqData_9_idx : 7'h0)
          | (matches_12_10 ? io_enqData_10_idx : 7'h0)
          | (matches_12_11 ? io_enqData_11_idx : 7'h0)
          | (matches_12_12 ? io_enqData_12_idx : 7'h0)
          | (matches_12_13 ? io_enqData_13_idx : 7'h0)
          | (matches_12_14 ? io_enqData_14_idx : 7'h0)
          | (matches_12_15 ? io_enqData_15_idx : 7'h0);
        buffer_12_trap <=
          matches_12_0 & io_enqData_0_trap | matches_12_1 & io_enqData_1_trap
          | matches_12_2 & io_enqData_2_trap | matches_12_3 & io_enqData_3_trap
          | matches_12_4 & io_enqData_4_trap | matches_12_5 & io_enqData_5_trap
          | matches_12_6 & io_enqData_6_trap | matches_12_7 & io_enqData_7_trap
          | matches_12_8 & io_enqData_8_trap | matches_12_9 & io_enqData_9_trap
          | matches_12_10 & io_enqData_10_trap | matches_12_11 & io_enqData_11_trap
          | matches_12_12 & io_enqData_12_trap | matches_12_13 & io_enqData_13_trap
          | matches_12_14 & io_enqData_14_trap | matches_12_15 & io_enqData_15_trap;
        buffer_12_isControlFlow <=
          matches_12_0 & io_enqData_0_isControlFlow | matches_12_1
          & io_enqData_1_isControlFlow | matches_12_2 & io_enqData_2_isControlFlow
          | matches_12_3 & io_enqData_3_isControlFlow | matches_12_4
          & io_enqData_4_isControlFlow | matches_12_5 & io_enqData_5_isControlFlow
          | matches_12_6 & io_enqData_6_isControlFlow | matches_12_7
          & io_enqData_7_isControlFlow | matches_12_8 & io_enqData_8_isControlFlow
          | matches_12_9 & io_enqData_9_isControlFlow | matches_12_10
          & io_enqData_10_isControlFlow | matches_12_11 & io_enqData_11_isControlFlow
          | matches_12_12 & io_enqData_12_isControlFlow | matches_12_13
          & io_enqData_13_isControlFlow | matches_12_14 & io_enqData_14_isControlFlow
          | matches_12_15 & io_enqData_15_isControlFlow;
        buffer_12_isBranch <=
          matches_12_0 & io_enqData_0_isBranch | matches_12_1 & io_enqData_1_isBranch
          | matches_12_2 & io_enqData_2_isBranch | matches_12_3 & io_enqData_3_isBranch
          | matches_12_4 & io_enqData_4_isBranch | matches_12_5 & io_enqData_5_isBranch
          | matches_12_6 & io_enqData_6_isBranch | matches_12_7 & io_enqData_7_isBranch
          | matches_12_8 & io_enqData_8_isBranch | matches_12_9 & io_enqData_9_isBranch
          | matches_12_10 & io_enqData_10_isBranch | matches_12_11
          & io_enqData_11_isBranch | matches_12_12 & io_enqData_12_isBranch
          | matches_12_13 & io_enqData_13_isBranch | matches_12_14
          & io_enqData_14_isBranch | matches_12_15 & io_enqData_15_isBranch;
        buffer_12_isVector <=
          matches_12_0 & io_enqData_0_isVector | matches_12_1 & io_enqData_1_isVector
          | matches_12_2 & io_enqData_2_isVector | matches_12_3 & io_enqData_3_isVector
          | matches_12_4 & io_enqData_4_isVector | matches_12_5 & io_enqData_5_isVector
          | matches_12_6 & io_enqData_6_isVector | matches_12_7 & io_enqData_7_isVector
          | matches_12_8 & io_enqData_8_isVector | matches_12_9 & io_enqData_9_isVector
          | matches_12_10 & io_enqData_10_isVector | matches_12_11
          & io_enqData_11_isVector | matches_12_12 & io_enqData_12_isVector
          | matches_12_13 & io_enqData_13_isVector | matches_12_14
          & io_enqData_14_isVector | matches_12_15 & io_enqData_15_isVector;
        buffer_12_resetsVstart <=
          matches_12_0 & io_enqData_0_resetsVstart | matches_12_1
          & io_enqData_1_resetsVstart | matches_12_2 & io_enqData_2_resetsVstart
          | matches_12_3 & io_enqData_3_resetsVstart | matches_12_4
          & io_enqData_4_resetsVstart | matches_12_5 & io_enqData_5_resetsVstart
          | matches_12_6 & io_enqData_6_resetsVstart | matches_12_7
          & io_enqData_7_resetsVstart | matches_12_8 & io_enqData_8_resetsVstart
          | matches_12_9 & io_enqData_9_resetsVstart | matches_12_10
          & io_enqData_10_resetsVstart | matches_12_11 & io_enqData_11_resetsVstart
          | matches_12_12 & io_enqData_12_resetsVstart | matches_12_13
          & io_enqData_13_resetsVstart | matches_12_14 & io_enqData_14_resetsVstart
          | matches_12_15 & io_enqData_15_resetsVstart;
        buffer_12_linkOk <=
          matches_12_0 & io_enqData_0_linkOk | matches_12_1 & io_enqData_1_linkOk
          | matches_12_2 & io_enqData_2_linkOk | matches_12_3 & io_enqData_3_linkOk
          | matches_12_4 & io_enqData_4_linkOk | matches_12_5 & io_enqData_5_linkOk
          | matches_12_6 & io_enqData_6_linkOk | matches_12_7 & io_enqData_7_linkOk
          | matches_12_8 & io_enqData_8_linkOk | matches_12_9 & io_enqData_9_linkOk
          | matches_12_10 & io_enqData_10_linkOk | matches_12_11 & io_enqData_11_linkOk
          | matches_12_12 & io_enqData_12_linkOk | matches_12_13 & io_enqData_13_linkOk
          | matches_12_14 & io_enqData_14_linkOk | matches_12_15 & io_enqData_15_linkOk;
        buffer_12_isEcall <=
          matches_12_0 & io_enqData_0_isEcall | matches_12_1 & io_enqData_1_isEcall
          | matches_12_2 & io_enqData_2_isEcall | matches_12_3 & io_enqData_3_isEcall
          | matches_12_4 & io_enqData_4_isEcall | matches_12_5 & io_enqData_5_isEcall
          | matches_12_6 & io_enqData_6_isEcall | matches_12_7 & io_enqData_7_isEcall
          | matches_12_8 & io_enqData_8_isEcall | matches_12_9 & io_enqData_9_isEcall
          | matches_12_10 & io_enqData_10_isEcall | matches_12_11 & io_enqData_11_isEcall
          | matches_12_12 & io_enqData_12_isEcall | matches_12_13 & io_enqData_13_isEcall
          | matches_12_14 & io_enqData_14_isEcall | matches_12_15 & io_enqData_15_isEcall;
        buffer_12_isMpause <=
          matches_12_0 & io_enqData_0_isMpause | matches_12_1 & io_enqData_1_isMpause
          | matches_12_2 & io_enqData_2_isMpause | matches_12_3 & io_enqData_3_isMpause
          | matches_12_4 & io_enqData_4_isMpause | matches_12_5 & io_enqData_5_isMpause
          | matches_12_6 & io_enqData_6_isMpause | matches_12_7 & io_enqData_7_isMpause
          | matches_12_8 & io_enqData_8_isMpause | matches_12_9 & io_enqData_9_isMpause
          | matches_12_10 & io_enqData_10_isMpause | matches_12_11
          & io_enqData_11_isMpause | matches_12_12 & io_enqData_12_isMpause
          | matches_12_13 & io_enqData_13_isMpause | matches_12_14
          & io_enqData_14_isMpause | matches_12_15 & io_enqData_15_isMpause;
        buffer_12_isTile <=
          matches_12_0 & io_enqData_0_isTile | matches_12_1 & io_enqData_1_isTile
          | matches_12_2 & io_enqData_2_isTile | matches_12_3 & io_enqData_3_isTile
          | matches_12_4 & io_enqData_4_isTile | matches_12_5 & io_enqData_5_isTile
          | matches_12_6 & io_enqData_6_isTile | matches_12_7 & io_enqData_7_isTile
          | matches_12_8 & io_enqData_8_isTile | matches_12_9 & io_enqData_9_isTile
          | matches_12_10 & io_enqData_10_isTile | matches_12_11 & io_enqData_11_isTile
          | matches_12_12 & io_enqData_12_isTile | matches_12_13 & io_enqData_13_isTile
          | matches_12_14 & io_enqData_14_isTile | matches_12_15 & io_enqData_15_isTile;
        buffer_12_isMtypeWrite <=
          matches_12_0 & io_enqData_0_isMtypeWrite | matches_12_1
          & io_enqData_1_isMtypeWrite | matches_12_2 & io_enqData_2_isMtypeWrite
          | matches_12_3 & io_enqData_3_isMtypeWrite | matches_12_4
          & io_enqData_4_isMtypeWrite | matches_12_5 & io_enqData_5_isMtypeWrite
          | matches_12_6 & io_enqData_6_isMtypeWrite | matches_12_7
          & io_enqData_7_isMtypeWrite | matches_12_8 & io_enqData_8_isMtypeWrite
          | matches_12_9 & io_enqData_9_isMtypeWrite | matches_12_10
          & io_enqData_10_isMtypeWrite | matches_12_11 & io_enqData_11_isMtypeWrite
          | matches_12_12 & io_enqData_12_isMtypeWrite | matches_12_13
          & io_enqData_13_isMtypeWrite | matches_12_14 & io_enqData_14_isMtypeWrite
          | matches_12_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_13_15,
            matches_13_14,
            matches_13_13,
            matches_13_12,
            matches_13_11,
            matches_13_10,
            matches_13_9,
            matches_13_8,
            matches_13_7,
            matches_13_6,
            matches_13_5,
            matches_13_4,
            matches_13_3,
            matches_13_2,
            matches_13_1,
            matches_13_0}) begin
        buffer_13_addr <=
          (matches_13_0 ? io_enqData_0_addr : 32'h0)
          | (matches_13_1 ? io_enqData_1_addr : 32'h0)
          | (matches_13_2 ? io_enqData_2_addr : 32'h0)
          | (matches_13_3 ? io_enqData_3_addr : 32'h0)
          | (matches_13_4 ? io_enqData_4_addr : 32'h0)
          | (matches_13_5 ? io_enqData_5_addr : 32'h0)
          | (matches_13_6 ? io_enqData_6_addr : 32'h0)
          | (matches_13_7 ? io_enqData_7_addr : 32'h0)
          | (matches_13_8 ? io_enqData_8_addr : 32'h0)
          | (matches_13_9 ? io_enqData_9_addr : 32'h0)
          | (matches_13_10 ? io_enqData_10_addr : 32'h0)
          | (matches_13_11 ? io_enqData_11_addr : 32'h0)
          | (matches_13_12 ? io_enqData_12_addr : 32'h0)
          | (matches_13_13 ? io_enqData_13_addr : 32'h0)
          | (matches_13_14 ? io_enqData_14_addr : 32'h0)
          | (matches_13_15 ? io_enqData_15_addr : 32'h0);
        buffer_13_inst <=
          (matches_13_0 ? io_enqData_0_inst : 32'h0)
          | (matches_13_1 ? io_enqData_1_inst : 32'h0)
          | (matches_13_2 ? io_enqData_2_inst : 32'h0)
          | (matches_13_3 ? io_enqData_3_inst : 32'h0)
          | (matches_13_4 ? io_enqData_4_inst : 32'h0)
          | (matches_13_5 ? io_enqData_5_inst : 32'h0)
          | (matches_13_6 ? io_enqData_6_inst : 32'h0)
          | (matches_13_7 ? io_enqData_7_inst : 32'h0)
          | (matches_13_8 ? io_enqData_8_inst : 32'h0)
          | (matches_13_9 ? io_enqData_9_inst : 32'h0)
          | (matches_13_10 ? io_enqData_10_inst : 32'h0)
          | (matches_13_11 ? io_enqData_11_inst : 32'h0)
          | (matches_13_12 ? io_enqData_12_inst : 32'h0)
          | (matches_13_13 ? io_enqData_13_inst : 32'h0)
          | (matches_13_14 ? io_enqData_14_inst : 32'h0)
          | (matches_13_15 ? io_enqData_15_inst : 32'h0);
        buffer_13_idx <=
          (matches_13_0 ? io_enqData_0_idx : 7'h0)
          | (matches_13_1 ? io_enqData_1_idx : 7'h0)
          | (matches_13_2 ? io_enqData_2_idx : 7'h0)
          | (matches_13_3 ? io_enqData_3_idx : 7'h0)
          | (matches_13_4 ? io_enqData_4_idx : 7'h0)
          | (matches_13_5 ? io_enqData_5_idx : 7'h0)
          | (matches_13_6 ? io_enqData_6_idx : 7'h0)
          | (matches_13_7 ? io_enqData_7_idx : 7'h0)
          | (matches_13_8 ? io_enqData_8_idx : 7'h0)
          | (matches_13_9 ? io_enqData_9_idx : 7'h0)
          | (matches_13_10 ? io_enqData_10_idx : 7'h0)
          | (matches_13_11 ? io_enqData_11_idx : 7'h0)
          | (matches_13_12 ? io_enqData_12_idx : 7'h0)
          | (matches_13_13 ? io_enqData_13_idx : 7'h0)
          | (matches_13_14 ? io_enqData_14_idx : 7'h0)
          | (matches_13_15 ? io_enqData_15_idx : 7'h0);
        buffer_13_trap <=
          matches_13_0 & io_enqData_0_trap | matches_13_1 & io_enqData_1_trap
          | matches_13_2 & io_enqData_2_trap | matches_13_3 & io_enqData_3_trap
          | matches_13_4 & io_enqData_4_trap | matches_13_5 & io_enqData_5_trap
          | matches_13_6 & io_enqData_6_trap | matches_13_7 & io_enqData_7_trap
          | matches_13_8 & io_enqData_8_trap | matches_13_9 & io_enqData_9_trap
          | matches_13_10 & io_enqData_10_trap | matches_13_11 & io_enqData_11_trap
          | matches_13_12 & io_enqData_12_trap | matches_13_13 & io_enqData_13_trap
          | matches_13_14 & io_enqData_14_trap | matches_13_15 & io_enqData_15_trap;
        buffer_13_isControlFlow <=
          matches_13_0 & io_enqData_0_isControlFlow | matches_13_1
          & io_enqData_1_isControlFlow | matches_13_2 & io_enqData_2_isControlFlow
          | matches_13_3 & io_enqData_3_isControlFlow | matches_13_4
          & io_enqData_4_isControlFlow | matches_13_5 & io_enqData_5_isControlFlow
          | matches_13_6 & io_enqData_6_isControlFlow | matches_13_7
          & io_enqData_7_isControlFlow | matches_13_8 & io_enqData_8_isControlFlow
          | matches_13_9 & io_enqData_9_isControlFlow | matches_13_10
          & io_enqData_10_isControlFlow | matches_13_11 & io_enqData_11_isControlFlow
          | matches_13_12 & io_enqData_12_isControlFlow | matches_13_13
          & io_enqData_13_isControlFlow | matches_13_14 & io_enqData_14_isControlFlow
          | matches_13_15 & io_enqData_15_isControlFlow;
        buffer_13_isBranch <=
          matches_13_0 & io_enqData_0_isBranch | matches_13_1 & io_enqData_1_isBranch
          | matches_13_2 & io_enqData_2_isBranch | matches_13_3 & io_enqData_3_isBranch
          | matches_13_4 & io_enqData_4_isBranch | matches_13_5 & io_enqData_5_isBranch
          | matches_13_6 & io_enqData_6_isBranch | matches_13_7 & io_enqData_7_isBranch
          | matches_13_8 & io_enqData_8_isBranch | matches_13_9 & io_enqData_9_isBranch
          | matches_13_10 & io_enqData_10_isBranch | matches_13_11
          & io_enqData_11_isBranch | matches_13_12 & io_enqData_12_isBranch
          | matches_13_13 & io_enqData_13_isBranch | matches_13_14
          & io_enqData_14_isBranch | matches_13_15 & io_enqData_15_isBranch;
        buffer_13_isVector <=
          matches_13_0 & io_enqData_0_isVector | matches_13_1 & io_enqData_1_isVector
          | matches_13_2 & io_enqData_2_isVector | matches_13_3 & io_enqData_3_isVector
          | matches_13_4 & io_enqData_4_isVector | matches_13_5 & io_enqData_5_isVector
          | matches_13_6 & io_enqData_6_isVector | matches_13_7 & io_enqData_7_isVector
          | matches_13_8 & io_enqData_8_isVector | matches_13_9 & io_enqData_9_isVector
          | matches_13_10 & io_enqData_10_isVector | matches_13_11
          & io_enqData_11_isVector | matches_13_12 & io_enqData_12_isVector
          | matches_13_13 & io_enqData_13_isVector | matches_13_14
          & io_enqData_14_isVector | matches_13_15 & io_enqData_15_isVector;
        buffer_13_resetsVstart <=
          matches_13_0 & io_enqData_0_resetsVstart | matches_13_1
          & io_enqData_1_resetsVstart | matches_13_2 & io_enqData_2_resetsVstart
          | matches_13_3 & io_enqData_3_resetsVstart | matches_13_4
          & io_enqData_4_resetsVstart | matches_13_5 & io_enqData_5_resetsVstart
          | matches_13_6 & io_enqData_6_resetsVstart | matches_13_7
          & io_enqData_7_resetsVstart | matches_13_8 & io_enqData_8_resetsVstart
          | matches_13_9 & io_enqData_9_resetsVstart | matches_13_10
          & io_enqData_10_resetsVstart | matches_13_11 & io_enqData_11_resetsVstart
          | matches_13_12 & io_enqData_12_resetsVstart | matches_13_13
          & io_enqData_13_resetsVstart | matches_13_14 & io_enqData_14_resetsVstart
          | matches_13_15 & io_enqData_15_resetsVstart;
        buffer_13_linkOk <=
          matches_13_0 & io_enqData_0_linkOk | matches_13_1 & io_enqData_1_linkOk
          | matches_13_2 & io_enqData_2_linkOk | matches_13_3 & io_enqData_3_linkOk
          | matches_13_4 & io_enqData_4_linkOk | matches_13_5 & io_enqData_5_linkOk
          | matches_13_6 & io_enqData_6_linkOk | matches_13_7 & io_enqData_7_linkOk
          | matches_13_8 & io_enqData_8_linkOk | matches_13_9 & io_enqData_9_linkOk
          | matches_13_10 & io_enqData_10_linkOk | matches_13_11 & io_enqData_11_linkOk
          | matches_13_12 & io_enqData_12_linkOk | matches_13_13 & io_enqData_13_linkOk
          | matches_13_14 & io_enqData_14_linkOk | matches_13_15 & io_enqData_15_linkOk;
        buffer_13_isEcall <=
          matches_13_0 & io_enqData_0_isEcall | matches_13_1 & io_enqData_1_isEcall
          | matches_13_2 & io_enqData_2_isEcall | matches_13_3 & io_enqData_3_isEcall
          | matches_13_4 & io_enqData_4_isEcall | matches_13_5 & io_enqData_5_isEcall
          | matches_13_6 & io_enqData_6_isEcall | matches_13_7 & io_enqData_7_isEcall
          | matches_13_8 & io_enqData_8_isEcall | matches_13_9 & io_enqData_9_isEcall
          | matches_13_10 & io_enqData_10_isEcall | matches_13_11 & io_enqData_11_isEcall
          | matches_13_12 & io_enqData_12_isEcall | matches_13_13 & io_enqData_13_isEcall
          | matches_13_14 & io_enqData_14_isEcall | matches_13_15 & io_enqData_15_isEcall;
        buffer_13_isMpause <=
          matches_13_0 & io_enqData_0_isMpause | matches_13_1 & io_enqData_1_isMpause
          | matches_13_2 & io_enqData_2_isMpause | matches_13_3 & io_enqData_3_isMpause
          | matches_13_4 & io_enqData_4_isMpause | matches_13_5 & io_enqData_5_isMpause
          | matches_13_6 & io_enqData_6_isMpause | matches_13_7 & io_enqData_7_isMpause
          | matches_13_8 & io_enqData_8_isMpause | matches_13_9 & io_enqData_9_isMpause
          | matches_13_10 & io_enqData_10_isMpause | matches_13_11
          & io_enqData_11_isMpause | matches_13_12 & io_enqData_12_isMpause
          | matches_13_13 & io_enqData_13_isMpause | matches_13_14
          & io_enqData_14_isMpause | matches_13_15 & io_enqData_15_isMpause;
        buffer_13_isTile <=
          matches_13_0 & io_enqData_0_isTile | matches_13_1 & io_enqData_1_isTile
          | matches_13_2 & io_enqData_2_isTile | matches_13_3 & io_enqData_3_isTile
          | matches_13_4 & io_enqData_4_isTile | matches_13_5 & io_enqData_5_isTile
          | matches_13_6 & io_enqData_6_isTile | matches_13_7 & io_enqData_7_isTile
          | matches_13_8 & io_enqData_8_isTile | matches_13_9 & io_enqData_9_isTile
          | matches_13_10 & io_enqData_10_isTile | matches_13_11 & io_enqData_11_isTile
          | matches_13_12 & io_enqData_12_isTile | matches_13_13 & io_enqData_13_isTile
          | matches_13_14 & io_enqData_14_isTile | matches_13_15 & io_enqData_15_isTile;
        buffer_13_isMtypeWrite <=
          matches_13_0 & io_enqData_0_isMtypeWrite | matches_13_1
          & io_enqData_1_isMtypeWrite | matches_13_2 & io_enqData_2_isMtypeWrite
          | matches_13_3 & io_enqData_3_isMtypeWrite | matches_13_4
          & io_enqData_4_isMtypeWrite | matches_13_5 & io_enqData_5_isMtypeWrite
          | matches_13_6 & io_enqData_6_isMtypeWrite | matches_13_7
          & io_enqData_7_isMtypeWrite | matches_13_8 & io_enqData_8_isMtypeWrite
          | matches_13_9 & io_enqData_9_isMtypeWrite | matches_13_10
          & io_enqData_10_isMtypeWrite | matches_13_11 & io_enqData_11_isMtypeWrite
          | matches_13_12 & io_enqData_12_isMtypeWrite | matches_13_13
          & io_enqData_13_isMtypeWrite | matches_13_14 & io_enqData_14_isMtypeWrite
          | matches_13_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_14_15,
            matches_14_14,
            matches_14_13,
            matches_14_12,
            matches_14_11,
            matches_14_10,
            matches_14_9,
            matches_14_8,
            matches_14_7,
            matches_14_6,
            matches_14_5,
            matches_14_4,
            matches_14_3,
            matches_14_2,
            matches_14_1,
            matches_14_0}) begin
        buffer_14_addr <=
          (matches_14_0 ? io_enqData_0_addr : 32'h0)
          | (matches_14_1 ? io_enqData_1_addr : 32'h0)
          | (matches_14_2 ? io_enqData_2_addr : 32'h0)
          | (matches_14_3 ? io_enqData_3_addr : 32'h0)
          | (matches_14_4 ? io_enqData_4_addr : 32'h0)
          | (matches_14_5 ? io_enqData_5_addr : 32'h0)
          | (matches_14_6 ? io_enqData_6_addr : 32'h0)
          | (matches_14_7 ? io_enqData_7_addr : 32'h0)
          | (matches_14_8 ? io_enqData_8_addr : 32'h0)
          | (matches_14_9 ? io_enqData_9_addr : 32'h0)
          | (matches_14_10 ? io_enqData_10_addr : 32'h0)
          | (matches_14_11 ? io_enqData_11_addr : 32'h0)
          | (matches_14_12 ? io_enqData_12_addr : 32'h0)
          | (matches_14_13 ? io_enqData_13_addr : 32'h0)
          | (matches_14_14 ? io_enqData_14_addr : 32'h0)
          | (matches_14_15 ? io_enqData_15_addr : 32'h0);
        buffer_14_inst <=
          (matches_14_0 ? io_enqData_0_inst : 32'h0)
          | (matches_14_1 ? io_enqData_1_inst : 32'h0)
          | (matches_14_2 ? io_enqData_2_inst : 32'h0)
          | (matches_14_3 ? io_enqData_3_inst : 32'h0)
          | (matches_14_4 ? io_enqData_4_inst : 32'h0)
          | (matches_14_5 ? io_enqData_5_inst : 32'h0)
          | (matches_14_6 ? io_enqData_6_inst : 32'h0)
          | (matches_14_7 ? io_enqData_7_inst : 32'h0)
          | (matches_14_8 ? io_enqData_8_inst : 32'h0)
          | (matches_14_9 ? io_enqData_9_inst : 32'h0)
          | (matches_14_10 ? io_enqData_10_inst : 32'h0)
          | (matches_14_11 ? io_enqData_11_inst : 32'h0)
          | (matches_14_12 ? io_enqData_12_inst : 32'h0)
          | (matches_14_13 ? io_enqData_13_inst : 32'h0)
          | (matches_14_14 ? io_enqData_14_inst : 32'h0)
          | (matches_14_15 ? io_enqData_15_inst : 32'h0);
        buffer_14_idx <=
          (matches_14_0 ? io_enqData_0_idx : 7'h0)
          | (matches_14_1 ? io_enqData_1_idx : 7'h0)
          | (matches_14_2 ? io_enqData_2_idx : 7'h0)
          | (matches_14_3 ? io_enqData_3_idx : 7'h0)
          | (matches_14_4 ? io_enqData_4_idx : 7'h0)
          | (matches_14_5 ? io_enqData_5_idx : 7'h0)
          | (matches_14_6 ? io_enqData_6_idx : 7'h0)
          | (matches_14_7 ? io_enqData_7_idx : 7'h0)
          | (matches_14_8 ? io_enqData_8_idx : 7'h0)
          | (matches_14_9 ? io_enqData_9_idx : 7'h0)
          | (matches_14_10 ? io_enqData_10_idx : 7'h0)
          | (matches_14_11 ? io_enqData_11_idx : 7'h0)
          | (matches_14_12 ? io_enqData_12_idx : 7'h0)
          | (matches_14_13 ? io_enqData_13_idx : 7'h0)
          | (matches_14_14 ? io_enqData_14_idx : 7'h0)
          | (matches_14_15 ? io_enqData_15_idx : 7'h0);
        buffer_14_trap <=
          matches_14_0 & io_enqData_0_trap | matches_14_1 & io_enqData_1_trap
          | matches_14_2 & io_enqData_2_trap | matches_14_3 & io_enqData_3_trap
          | matches_14_4 & io_enqData_4_trap | matches_14_5 & io_enqData_5_trap
          | matches_14_6 & io_enqData_6_trap | matches_14_7 & io_enqData_7_trap
          | matches_14_8 & io_enqData_8_trap | matches_14_9 & io_enqData_9_trap
          | matches_14_10 & io_enqData_10_trap | matches_14_11 & io_enqData_11_trap
          | matches_14_12 & io_enqData_12_trap | matches_14_13 & io_enqData_13_trap
          | matches_14_14 & io_enqData_14_trap | matches_14_15 & io_enqData_15_trap;
        buffer_14_isControlFlow <=
          matches_14_0 & io_enqData_0_isControlFlow | matches_14_1
          & io_enqData_1_isControlFlow | matches_14_2 & io_enqData_2_isControlFlow
          | matches_14_3 & io_enqData_3_isControlFlow | matches_14_4
          & io_enqData_4_isControlFlow | matches_14_5 & io_enqData_5_isControlFlow
          | matches_14_6 & io_enqData_6_isControlFlow | matches_14_7
          & io_enqData_7_isControlFlow | matches_14_8 & io_enqData_8_isControlFlow
          | matches_14_9 & io_enqData_9_isControlFlow | matches_14_10
          & io_enqData_10_isControlFlow | matches_14_11 & io_enqData_11_isControlFlow
          | matches_14_12 & io_enqData_12_isControlFlow | matches_14_13
          & io_enqData_13_isControlFlow | matches_14_14 & io_enqData_14_isControlFlow
          | matches_14_15 & io_enqData_15_isControlFlow;
        buffer_14_isBranch <=
          matches_14_0 & io_enqData_0_isBranch | matches_14_1 & io_enqData_1_isBranch
          | matches_14_2 & io_enqData_2_isBranch | matches_14_3 & io_enqData_3_isBranch
          | matches_14_4 & io_enqData_4_isBranch | matches_14_5 & io_enqData_5_isBranch
          | matches_14_6 & io_enqData_6_isBranch | matches_14_7 & io_enqData_7_isBranch
          | matches_14_8 & io_enqData_8_isBranch | matches_14_9 & io_enqData_9_isBranch
          | matches_14_10 & io_enqData_10_isBranch | matches_14_11
          & io_enqData_11_isBranch | matches_14_12 & io_enqData_12_isBranch
          | matches_14_13 & io_enqData_13_isBranch | matches_14_14
          & io_enqData_14_isBranch | matches_14_15 & io_enqData_15_isBranch;
        buffer_14_isVector <=
          matches_14_0 & io_enqData_0_isVector | matches_14_1 & io_enqData_1_isVector
          | matches_14_2 & io_enqData_2_isVector | matches_14_3 & io_enqData_3_isVector
          | matches_14_4 & io_enqData_4_isVector | matches_14_5 & io_enqData_5_isVector
          | matches_14_6 & io_enqData_6_isVector | matches_14_7 & io_enqData_7_isVector
          | matches_14_8 & io_enqData_8_isVector | matches_14_9 & io_enqData_9_isVector
          | matches_14_10 & io_enqData_10_isVector | matches_14_11
          & io_enqData_11_isVector | matches_14_12 & io_enqData_12_isVector
          | matches_14_13 & io_enqData_13_isVector | matches_14_14
          & io_enqData_14_isVector | matches_14_15 & io_enqData_15_isVector;
        buffer_14_resetsVstart <=
          matches_14_0 & io_enqData_0_resetsVstart | matches_14_1
          & io_enqData_1_resetsVstart | matches_14_2 & io_enqData_2_resetsVstart
          | matches_14_3 & io_enqData_3_resetsVstart | matches_14_4
          & io_enqData_4_resetsVstart | matches_14_5 & io_enqData_5_resetsVstart
          | matches_14_6 & io_enqData_6_resetsVstart | matches_14_7
          & io_enqData_7_resetsVstart | matches_14_8 & io_enqData_8_resetsVstart
          | matches_14_9 & io_enqData_9_resetsVstart | matches_14_10
          & io_enqData_10_resetsVstart | matches_14_11 & io_enqData_11_resetsVstart
          | matches_14_12 & io_enqData_12_resetsVstart | matches_14_13
          & io_enqData_13_resetsVstart | matches_14_14 & io_enqData_14_resetsVstart
          | matches_14_15 & io_enqData_15_resetsVstart;
        buffer_14_linkOk <=
          matches_14_0 & io_enqData_0_linkOk | matches_14_1 & io_enqData_1_linkOk
          | matches_14_2 & io_enqData_2_linkOk | matches_14_3 & io_enqData_3_linkOk
          | matches_14_4 & io_enqData_4_linkOk | matches_14_5 & io_enqData_5_linkOk
          | matches_14_6 & io_enqData_6_linkOk | matches_14_7 & io_enqData_7_linkOk
          | matches_14_8 & io_enqData_8_linkOk | matches_14_9 & io_enqData_9_linkOk
          | matches_14_10 & io_enqData_10_linkOk | matches_14_11 & io_enqData_11_linkOk
          | matches_14_12 & io_enqData_12_linkOk | matches_14_13 & io_enqData_13_linkOk
          | matches_14_14 & io_enqData_14_linkOk | matches_14_15 & io_enqData_15_linkOk;
        buffer_14_isEcall <=
          matches_14_0 & io_enqData_0_isEcall | matches_14_1 & io_enqData_1_isEcall
          | matches_14_2 & io_enqData_2_isEcall | matches_14_3 & io_enqData_3_isEcall
          | matches_14_4 & io_enqData_4_isEcall | matches_14_5 & io_enqData_5_isEcall
          | matches_14_6 & io_enqData_6_isEcall | matches_14_7 & io_enqData_7_isEcall
          | matches_14_8 & io_enqData_8_isEcall | matches_14_9 & io_enqData_9_isEcall
          | matches_14_10 & io_enqData_10_isEcall | matches_14_11 & io_enqData_11_isEcall
          | matches_14_12 & io_enqData_12_isEcall | matches_14_13 & io_enqData_13_isEcall
          | matches_14_14 & io_enqData_14_isEcall | matches_14_15 & io_enqData_15_isEcall;
        buffer_14_isMpause <=
          matches_14_0 & io_enqData_0_isMpause | matches_14_1 & io_enqData_1_isMpause
          | matches_14_2 & io_enqData_2_isMpause | matches_14_3 & io_enqData_3_isMpause
          | matches_14_4 & io_enqData_4_isMpause | matches_14_5 & io_enqData_5_isMpause
          | matches_14_6 & io_enqData_6_isMpause | matches_14_7 & io_enqData_7_isMpause
          | matches_14_8 & io_enqData_8_isMpause | matches_14_9 & io_enqData_9_isMpause
          | matches_14_10 & io_enqData_10_isMpause | matches_14_11
          & io_enqData_11_isMpause | matches_14_12 & io_enqData_12_isMpause
          | matches_14_13 & io_enqData_13_isMpause | matches_14_14
          & io_enqData_14_isMpause | matches_14_15 & io_enqData_15_isMpause;
        buffer_14_isTile <=
          matches_14_0 & io_enqData_0_isTile | matches_14_1 & io_enqData_1_isTile
          | matches_14_2 & io_enqData_2_isTile | matches_14_3 & io_enqData_3_isTile
          | matches_14_4 & io_enqData_4_isTile | matches_14_5 & io_enqData_5_isTile
          | matches_14_6 & io_enqData_6_isTile | matches_14_7 & io_enqData_7_isTile
          | matches_14_8 & io_enqData_8_isTile | matches_14_9 & io_enqData_9_isTile
          | matches_14_10 & io_enqData_10_isTile | matches_14_11 & io_enqData_11_isTile
          | matches_14_12 & io_enqData_12_isTile | matches_14_13 & io_enqData_13_isTile
          | matches_14_14 & io_enqData_14_isTile | matches_14_15 & io_enqData_15_isTile;
        buffer_14_isMtypeWrite <=
          matches_14_0 & io_enqData_0_isMtypeWrite | matches_14_1
          & io_enqData_1_isMtypeWrite | matches_14_2 & io_enqData_2_isMtypeWrite
          | matches_14_3 & io_enqData_3_isMtypeWrite | matches_14_4
          & io_enqData_4_isMtypeWrite | matches_14_5 & io_enqData_5_isMtypeWrite
          | matches_14_6 & io_enqData_6_isMtypeWrite | matches_14_7
          & io_enqData_7_isMtypeWrite | matches_14_8 & io_enqData_8_isMtypeWrite
          | matches_14_9 & io_enqData_9_isMtypeWrite | matches_14_10
          & io_enqData_10_isMtypeWrite | matches_14_11 & io_enqData_11_isMtypeWrite
          | matches_14_12 & io_enqData_12_isMtypeWrite | matches_14_13
          & io_enqData_13_isMtypeWrite | matches_14_14 & io_enqData_14_isMtypeWrite
          | matches_14_15 & io_enqData_15_isMtypeWrite;
      end
      if (|{matches_15_15,
            matches_15_14,
            matches_15_13,
            matches_15_12,
            matches_15_11,
            matches_15_10,
            matches_15_9,
            matches_15_8,
            matches_15_7,
            matches_15_6,
            matches_15_5,
            matches_15_4,
            matches_15_3,
            matches_15_2,
            matches_15_1,
            matches_15_0}) begin
        buffer_15_addr <=
          (matches_15_0 ? io_enqData_0_addr : 32'h0)
          | (matches_15_1 ? io_enqData_1_addr : 32'h0)
          | (matches_15_2 ? io_enqData_2_addr : 32'h0)
          | (matches_15_3 ? io_enqData_3_addr : 32'h0)
          | (matches_15_4 ? io_enqData_4_addr : 32'h0)
          | (matches_15_5 ? io_enqData_5_addr : 32'h0)
          | (matches_15_6 ? io_enqData_6_addr : 32'h0)
          | (matches_15_7 ? io_enqData_7_addr : 32'h0)
          | (matches_15_8 ? io_enqData_8_addr : 32'h0)
          | (matches_15_9 ? io_enqData_9_addr : 32'h0)
          | (matches_15_10 ? io_enqData_10_addr : 32'h0)
          | (matches_15_11 ? io_enqData_11_addr : 32'h0)
          | (matches_15_12 ? io_enqData_12_addr : 32'h0)
          | (matches_15_13 ? io_enqData_13_addr : 32'h0)
          | (matches_15_14 ? io_enqData_14_addr : 32'h0)
          | (matches_15_15 ? io_enqData_15_addr : 32'h0);
        buffer_15_inst <=
          (matches_15_0 ? io_enqData_0_inst : 32'h0)
          | (matches_15_1 ? io_enqData_1_inst : 32'h0)
          | (matches_15_2 ? io_enqData_2_inst : 32'h0)
          | (matches_15_3 ? io_enqData_3_inst : 32'h0)
          | (matches_15_4 ? io_enqData_4_inst : 32'h0)
          | (matches_15_5 ? io_enqData_5_inst : 32'h0)
          | (matches_15_6 ? io_enqData_6_inst : 32'h0)
          | (matches_15_7 ? io_enqData_7_inst : 32'h0)
          | (matches_15_8 ? io_enqData_8_inst : 32'h0)
          | (matches_15_9 ? io_enqData_9_inst : 32'h0)
          | (matches_15_10 ? io_enqData_10_inst : 32'h0)
          | (matches_15_11 ? io_enqData_11_inst : 32'h0)
          | (matches_15_12 ? io_enqData_12_inst : 32'h0)
          | (matches_15_13 ? io_enqData_13_inst : 32'h0)
          | (matches_15_14 ? io_enqData_14_inst : 32'h0)
          | (matches_15_15 ? io_enqData_15_inst : 32'h0);
        buffer_15_idx <=
          (matches_15_0 ? io_enqData_0_idx : 7'h0)
          | (matches_15_1 ? io_enqData_1_idx : 7'h0)
          | (matches_15_2 ? io_enqData_2_idx : 7'h0)
          | (matches_15_3 ? io_enqData_3_idx : 7'h0)
          | (matches_15_4 ? io_enqData_4_idx : 7'h0)
          | (matches_15_5 ? io_enqData_5_idx : 7'h0)
          | (matches_15_6 ? io_enqData_6_idx : 7'h0)
          | (matches_15_7 ? io_enqData_7_idx : 7'h0)
          | (matches_15_8 ? io_enqData_8_idx : 7'h0)
          | (matches_15_9 ? io_enqData_9_idx : 7'h0)
          | (matches_15_10 ? io_enqData_10_idx : 7'h0)
          | (matches_15_11 ? io_enqData_11_idx : 7'h0)
          | (matches_15_12 ? io_enqData_12_idx : 7'h0)
          | (matches_15_13 ? io_enqData_13_idx : 7'h0)
          | (matches_15_14 ? io_enqData_14_idx : 7'h0)
          | (matches_15_15 ? io_enqData_15_idx : 7'h0);
        buffer_15_trap <=
          matches_15_0 & io_enqData_0_trap | matches_15_1 & io_enqData_1_trap
          | matches_15_2 & io_enqData_2_trap | matches_15_3 & io_enqData_3_trap
          | matches_15_4 & io_enqData_4_trap | matches_15_5 & io_enqData_5_trap
          | matches_15_6 & io_enqData_6_trap | matches_15_7 & io_enqData_7_trap
          | matches_15_8 & io_enqData_8_trap | matches_15_9 & io_enqData_9_trap
          | matches_15_10 & io_enqData_10_trap | matches_15_11 & io_enqData_11_trap
          | matches_15_12 & io_enqData_12_trap | matches_15_13 & io_enqData_13_trap
          | matches_15_14 & io_enqData_14_trap | matches_15_15 & io_enqData_15_trap;
        buffer_15_isControlFlow <=
          matches_15_0 & io_enqData_0_isControlFlow | matches_15_1
          & io_enqData_1_isControlFlow | matches_15_2 & io_enqData_2_isControlFlow
          | matches_15_3 & io_enqData_3_isControlFlow | matches_15_4
          & io_enqData_4_isControlFlow | matches_15_5 & io_enqData_5_isControlFlow
          | matches_15_6 & io_enqData_6_isControlFlow | matches_15_7
          & io_enqData_7_isControlFlow | matches_15_8 & io_enqData_8_isControlFlow
          | matches_15_9 & io_enqData_9_isControlFlow | matches_15_10
          & io_enqData_10_isControlFlow | matches_15_11 & io_enqData_11_isControlFlow
          | matches_15_12 & io_enqData_12_isControlFlow | matches_15_13
          & io_enqData_13_isControlFlow | matches_15_14 & io_enqData_14_isControlFlow
          | matches_15_15 & io_enqData_15_isControlFlow;
        buffer_15_isBranch <=
          matches_15_0 & io_enqData_0_isBranch | matches_15_1 & io_enqData_1_isBranch
          | matches_15_2 & io_enqData_2_isBranch | matches_15_3 & io_enqData_3_isBranch
          | matches_15_4 & io_enqData_4_isBranch | matches_15_5 & io_enqData_5_isBranch
          | matches_15_6 & io_enqData_6_isBranch | matches_15_7 & io_enqData_7_isBranch
          | matches_15_8 & io_enqData_8_isBranch | matches_15_9 & io_enqData_9_isBranch
          | matches_15_10 & io_enqData_10_isBranch | matches_15_11
          & io_enqData_11_isBranch | matches_15_12 & io_enqData_12_isBranch
          | matches_15_13 & io_enqData_13_isBranch | matches_15_14
          & io_enqData_14_isBranch | matches_15_15 & io_enqData_15_isBranch;
        buffer_15_isVector <=
          matches_15_0 & io_enqData_0_isVector | matches_15_1 & io_enqData_1_isVector
          | matches_15_2 & io_enqData_2_isVector | matches_15_3 & io_enqData_3_isVector
          | matches_15_4 & io_enqData_4_isVector | matches_15_5 & io_enqData_5_isVector
          | matches_15_6 & io_enqData_6_isVector | matches_15_7 & io_enqData_7_isVector
          | matches_15_8 & io_enqData_8_isVector | matches_15_9 & io_enqData_9_isVector
          | matches_15_10 & io_enqData_10_isVector | matches_15_11
          & io_enqData_11_isVector | matches_15_12 & io_enqData_12_isVector
          | matches_15_13 & io_enqData_13_isVector | matches_15_14
          & io_enqData_14_isVector | matches_15_15 & io_enqData_15_isVector;
        buffer_15_resetsVstart <=
          matches_15_0 & io_enqData_0_resetsVstart | matches_15_1
          & io_enqData_1_resetsVstart | matches_15_2 & io_enqData_2_resetsVstart
          | matches_15_3 & io_enqData_3_resetsVstart | matches_15_4
          & io_enqData_4_resetsVstart | matches_15_5 & io_enqData_5_resetsVstart
          | matches_15_6 & io_enqData_6_resetsVstart | matches_15_7
          & io_enqData_7_resetsVstart | matches_15_8 & io_enqData_8_resetsVstart
          | matches_15_9 & io_enqData_9_resetsVstart | matches_15_10
          & io_enqData_10_resetsVstart | matches_15_11 & io_enqData_11_resetsVstart
          | matches_15_12 & io_enqData_12_resetsVstart | matches_15_13
          & io_enqData_13_resetsVstart | matches_15_14 & io_enqData_14_resetsVstart
          | matches_15_15 & io_enqData_15_resetsVstart;
        buffer_15_linkOk <=
          matches_15_0 & io_enqData_0_linkOk | matches_15_1 & io_enqData_1_linkOk
          | matches_15_2 & io_enqData_2_linkOk | matches_15_3 & io_enqData_3_linkOk
          | matches_15_4 & io_enqData_4_linkOk | matches_15_5 & io_enqData_5_linkOk
          | matches_15_6 & io_enqData_6_linkOk | matches_15_7 & io_enqData_7_linkOk
          | matches_15_8 & io_enqData_8_linkOk | matches_15_9 & io_enqData_9_linkOk
          | matches_15_10 & io_enqData_10_linkOk | matches_15_11 & io_enqData_11_linkOk
          | matches_15_12 & io_enqData_12_linkOk | matches_15_13 & io_enqData_13_linkOk
          | matches_15_14 & io_enqData_14_linkOk | matches_15_15 & io_enqData_15_linkOk;
        buffer_15_isEcall <=
          matches_15_0 & io_enqData_0_isEcall | matches_15_1 & io_enqData_1_isEcall
          | matches_15_2 & io_enqData_2_isEcall | matches_15_3 & io_enqData_3_isEcall
          | matches_15_4 & io_enqData_4_isEcall | matches_15_5 & io_enqData_5_isEcall
          | matches_15_6 & io_enqData_6_isEcall | matches_15_7 & io_enqData_7_isEcall
          | matches_15_8 & io_enqData_8_isEcall | matches_15_9 & io_enqData_9_isEcall
          | matches_15_10 & io_enqData_10_isEcall | matches_15_11 & io_enqData_11_isEcall
          | matches_15_12 & io_enqData_12_isEcall | matches_15_13 & io_enqData_13_isEcall
          | matches_15_14 & io_enqData_14_isEcall | matches_15_15 & io_enqData_15_isEcall;
        buffer_15_isMpause <=
          matches_15_0 & io_enqData_0_isMpause | matches_15_1 & io_enqData_1_isMpause
          | matches_15_2 & io_enqData_2_isMpause | matches_15_3 & io_enqData_3_isMpause
          | matches_15_4 & io_enqData_4_isMpause | matches_15_5 & io_enqData_5_isMpause
          | matches_15_6 & io_enqData_6_isMpause | matches_15_7 & io_enqData_7_isMpause
          | matches_15_8 & io_enqData_8_isMpause | matches_15_9 & io_enqData_9_isMpause
          | matches_15_10 & io_enqData_10_isMpause | matches_15_11
          & io_enqData_11_isMpause | matches_15_12 & io_enqData_12_isMpause
          | matches_15_13 & io_enqData_13_isMpause | matches_15_14
          & io_enqData_14_isMpause | matches_15_15 & io_enqData_15_isMpause;
        buffer_15_isTile <=
          matches_15_0 & io_enqData_0_isTile | matches_15_1 & io_enqData_1_isTile
          | matches_15_2 & io_enqData_2_isTile | matches_15_3 & io_enqData_3_isTile
          | matches_15_4 & io_enqData_4_isTile | matches_15_5 & io_enqData_5_isTile
          | matches_15_6 & io_enqData_6_isTile | matches_15_7 & io_enqData_7_isTile
          | matches_15_8 & io_enqData_8_isTile | matches_15_9 & io_enqData_9_isTile
          | matches_15_10 & io_enqData_10_isTile | matches_15_11 & io_enqData_11_isTile
          | matches_15_12 & io_enqData_12_isTile | matches_15_13 & io_enqData_13_isTile
          | matches_15_14 & io_enqData_14_isTile | matches_15_15 & io_enqData_15_isTile;
        buffer_15_isMtypeWrite <=
          matches_15_0 & io_enqData_0_isMtypeWrite | matches_15_1
          & io_enqData_1_isMtypeWrite | matches_15_2 & io_enqData_2_isMtypeWrite
          | matches_15_3 & io_enqData_3_isMtypeWrite | matches_15_4
          & io_enqData_4_isMtypeWrite | matches_15_5 & io_enqData_5_isMtypeWrite
          | matches_15_6 & io_enqData_6_isMtypeWrite | matches_15_7
          & io_enqData_7_isMtypeWrite | matches_15_8 & io_enqData_8_isMtypeWrite
          | matches_15_9 & io_enqData_9_isMtypeWrite | matches_15_10
          & io_enqData_10_isMtypeWrite | matches_15_11 & io_enqData_11_isMtypeWrite
          | matches_15_12 & io_enqData_12_isMtypeWrite | matches_15_13
          & io_enqData_13_isMtypeWrite | matches_15_14 & io_enqData_14_isMtypeWrite
          | matches_15_15 & io_enqData_15_isMtypeWrite;
      end
      enqPtr <= io_flush ? 4'h0 : enqPtr + io_enqValid[3:0];
      deqPtr <= io_flush ? 4'h0 : deqPtr + io_deqReady[3:0];
      nEnqueued <= io_flush ? 5'h0 : nEnqueued + io_enqValid - io_deqReady;
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  assign io_nEnqueued = nEnqueued;
  assign io_nSpace = 5'h10 - nEnqueued;
  assign io_dataOut_0_addr =
    deqPtr[0]
      ? _shifted_T_61_addr
      : deqPtr[1]
          ? _shifted_T_8_addr
          : deqPtr[2] ? _shifted_T_13_addr : deqPtr[3] ? buffer_8_addr : buffer_0_addr;
  assign io_dataOut_0_inst =
    deqPtr[0]
      ? _shifted_T_61_inst
      : deqPtr[1]
          ? _shifted_T_8_inst
          : deqPtr[2] ? _shifted_T_13_inst : deqPtr[3] ? buffer_8_inst : buffer_0_inst;
  assign io_dataOut_0_idx =
    deqPtr[0]
      ? _shifted_T_61_idx
      : deqPtr[1]
          ? _shifted_T_8_idx
          : deqPtr[2] ? _shifted_T_13_idx : deqPtr[3] ? buffer_8_idx : buffer_0_idx;
  assign io_dataOut_0_trap =
    deqPtr[0]
      ? _shifted_T_61_trap
      : deqPtr[1]
          ? _shifted_T_8_trap
          : deqPtr[2] ? _shifted_T_13_trap : deqPtr[3] ? buffer_8_trap : buffer_0_trap;
  assign io_dataOut_0_isControlFlow =
    deqPtr[0]
      ? _shifted_T_61_isControlFlow
      : deqPtr[1]
          ? _shifted_T_8_isControlFlow
          : deqPtr[2]
              ? _shifted_T_13_isControlFlow
              : deqPtr[3] ? buffer_8_isControlFlow : buffer_0_isControlFlow;
  assign io_dataOut_0_isBranch =
    deqPtr[0]
      ? _shifted_T_61_isBranch
      : deqPtr[1]
          ? _shifted_T_8_isBranch
          : deqPtr[2]
              ? _shifted_T_13_isBranch
              : deqPtr[3] ? buffer_8_isBranch : buffer_0_isBranch;
  assign io_dataOut_0_isVector =
    deqPtr[0]
      ? _shifted_T_61_isVector
      : deqPtr[1]
          ? _shifted_T_8_isVector
          : deqPtr[2]
              ? _shifted_T_13_isVector
              : deqPtr[3] ? buffer_8_isVector : buffer_0_isVector;
  assign io_dataOut_0_resetsVstart =
    deqPtr[0]
      ? _shifted_T_61_resetsVstart
      : deqPtr[1]
          ? _shifted_T_8_resetsVstart
          : deqPtr[2]
              ? _shifted_T_13_resetsVstart
              : deqPtr[3] ? buffer_8_resetsVstart : buffer_0_resetsVstart;
  assign io_dataOut_0_linkOk =
    deqPtr[0]
      ? _shifted_T_61_linkOk
      : deqPtr[1]
          ? _shifted_T_8_linkOk
          : deqPtr[2]
              ? _shifted_T_13_linkOk
              : deqPtr[3] ? buffer_8_linkOk : buffer_0_linkOk;
  assign io_dataOut_0_isEcall =
    deqPtr[0]
      ? _shifted_T_61_isEcall
      : deqPtr[1]
          ? _shifted_T_8_isEcall
          : deqPtr[2]
              ? _shifted_T_13_isEcall
              : deqPtr[3] ? buffer_8_isEcall : buffer_0_isEcall;
  assign io_dataOut_0_isMpause =
    deqPtr[0]
      ? _shifted_T_61_isMpause
      : deqPtr[1]
          ? _shifted_T_8_isMpause
          : deqPtr[2]
              ? _shifted_T_13_isMpause
              : deqPtr[3] ? buffer_8_isMpause : buffer_0_isMpause;
  assign io_dataOut_0_isTile =
    deqPtr[0]
      ? _shifted_T_61_isTile
      : deqPtr[1]
          ? _shifted_T_8_isTile
          : deqPtr[2]
              ? _shifted_T_13_isTile
              : deqPtr[3] ? buffer_8_isTile : buffer_0_isTile;
  assign io_dataOut_0_isMtypeWrite =
    deqPtr[0]
      ? _shifted_T_61_isMtypeWrite
      : deqPtr[1]
          ? _shifted_T_8_isMtypeWrite
          : deqPtr[2]
              ? _shifted_T_13_isMtypeWrite
              : deqPtr[3] ? buffer_8_isMtypeWrite : buffer_0_isMtypeWrite;
  assign io_dataOut_1_addr = deqPtr[0] ? _shifted_T_64_addr : _shifted_T_61_addr;
  assign io_dataOut_1_inst = deqPtr[0] ? _shifted_T_64_inst : _shifted_T_61_inst;
  assign io_dataOut_1_idx = deqPtr[0] ? _shifted_T_64_idx : _shifted_T_61_idx;
  assign io_dataOut_1_trap = deqPtr[0] ? _shifted_T_64_trap : _shifted_T_61_trap;
  assign io_dataOut_1_isControlFlow =
    deqPtr[0] ? _shifted_T_64_isControlFlow : _shifted_T_61_isControlFlow;
  assign io_dataOut_1_isBranch =
    deqPtr[0] ? _shifted_T_64_isBranch : _shifted_T_61_isBranch;
  assign io_dataOut_1_isVector =
    deqPtr[0] ? _shifted_T_64_isVector : _shifted_T_61_isVector;
  assign io_dataOut_1_resetsVstart =
    deqPtr[0] ? _shifted_T_64_resetsVstart : _shifted_T_61_resetsVstart;
  assign io_dataOut_1_linkOk = deqPtr[0] ? _shifted_T_64_linkOk : _shifted_T_61_linkOk;
  assign io_dataOut_1_isEcall = deqPtr[0] ? _shifted_T_64_isEcall : _shifted_T_61_isEcall;
  assign io_dataOut_1_isMpause =
    deqPtr[0] ? _shifted_T_64_isMpause : _shifted_T_61_isMpause;
  assign io_dataOut_1_isTile = deqPtr[0] ? _shifted_T_64_isTile : _shifted_T_61_isTile;
  assign io_dataOut_1_isMtypeWrite =
    deqPtr[0] ? _shifted_T_64_isMtypeWrite : _shifted_T_61_isMtypeWrite;
  assign io_dataOut_2_addr = deqPtr[0] ? _shifted_T_67_addr : _shifted_T_64_addr;
  assign io_dataOut_2_inst = deqPtr[0] ? _shifted_T_67_inst : _shifted_T_64_inst;
  assign io_dataOut_2_idx = deqPtr[0] ? _shifted_T_67_idx : _shifted_T_64_idx;
  assign io_dataOut_2_trap = deqPtr[0] ? _shifted_T_67_trap : _shifted_T_64_trap;
  assign io_dataOut_2_isControlFlow =
    deqPtr[0] ? _shifted_T_67_isControlFlow : _shifted_T_64_isControlFlow;
  assign io_dataOut_2_isBranch =
    deqPtr[0] ? _shifted_T_67_isBranch : _shifted_T_64_isBranch;
  assign io_dataOut_2_isVector =
    deqPtr[0] ? _shifted_T_67_isVector : _shifted_T_64_isVector;
  assign io_dataOut_2_resetsVstart =
    deqPtr[0] ? _shifted_T_67_resetsVstart : _shifted_T_64_resetsVstart;
  assign io_dataOut_2_linkOk = deqPtr[0] ? _shifted_T_67_linkOk : _shifted_T_64_linkOk;
  assign io_dataOut_2_isEcall = deqPtr[0] ? _shifted_T_67_isEcall : _shifted_T_64_isEcall;
  assign io_dataOut_2_isMpause =
    deqPtr[0] ? _shifted_T_67_isMpause : _shifted_T_64_isMpause;
  assign io_dataOut_2_isTile = deqPtr[0] ? _shifted_T_67_isTile : _shifted_T_64_isTile;
  assign io_dataOut_2_isMtypeWrite =
    deqPtr[0] ? _shifted_T_67_isMtypeWrite : _shifted_T_64_isMtypeWrite;
  assign io_dataOut_3_addr = deqPtr[0] ? _shifted_T_70_addr : _shifted_T_67_addr;
  assign io_dataOut_3_inst = deqPtr[0] ? _shifted_T_70_inst : _shifted_T_67_inst;
  assign io_dataOut_3_idx = deqPtr[0] ? _shifted_T_70_idx : _shifted_T_67_idx;
  assign io_dataOut_3_trap = deqPtr[0] ? _shifted_T_70_trap : _shifted_T_67_trap;
  assign io_dataOut_3_isControlFlow =
    deqPtr[0] ? _shifted_T_70_isControlFlow : _shifted_T_67_isControlFlow;
  assign io_dataOut_3_isBranch =
    deqPtr[0] ? _shifted_T_70_isBranch : _shifted_T_67_isBranch;
  assign io_dataOut_3_isVector =
    deqPtr[0] ? _shifted_T_70_isVector : _shifted_T_67_isVector;
  assign io_dataOut_3_resetsVstart =
    deqPtr[0] ? _shifted_T_70_resetsVstart : _shifted_T_67_resetsVstart;
  assign io_dataOut_3_linkOk = deqPtr[0] ? _shifted_T_70_linkOk : _shifted_T_67_linkOk;
  assign io_dataOut_3_isEcall = deqPtr[0] ? _shifted_T_70_isEcall : _shifted_T_67_isEcall;
  assign io_dataOut_3_isMpause =
    deqPtr[0] ? _shifted_T_70_isMpause : _shifted_T_67_isMpause;
  assign io_dataOut_3_isTile = deqPtr[0] ? _shifted_T_70_isTile : _shifted_T_67_isTile;
  assign io_dataOut_3_isMtypeWrite =
    deqPtr[0] ? _shifted_T_70_isMtypeWrite : _shifted_T_67_isMtypeWrite;
  assign io_dataOut_4_addr = deqPtr[0] ? _shifted_T_73_addr : _shifted_T_70_addr;
  assign io_dataOut_4_inst = deqPtr[0] ? _shifted_T_73_inst : _shifted_T_70_inst;
  assign io_dataOut_4_idx = deqPtr[0] ? _shifted_T_73_idx : _shifted_T_70_idx;
  assign io_dataOut_4_trap = deqPtr[0] ? _shifted_T_73_trap : _shifted_T_70_trap;
  assign io_dataOut_4_isControlFlow =
    deqPtr[0] ? _shifted_T_73_isControlFlow : _shifted_T_70_isControlFlow;
  assign io_dataOut_4_isBranch =
    deqPtr[0] ? _shifted_T_73_isBranch : _shifted_T_70_isBranch;
  assign io_dataOut_4_isVector =
    deqPtr[0] ? _shifted_T_73_isVector : _shifted_T_70_isVector;
  assign io_dataOut_4_resetsVstart =
    deqPtr[0] ? _shifted_T_73_resetsVstart : _shifted_T_70_resetsVstart;
  assign io_dataOut_4_linkOk = deqPtr[0] ? _shifted_T_73_linkOk : _shifted_T_70_linkOk;
  assign io_dataOut_4_isEcall = deqPtr[0] ? _shifted_T_73_isEcall : _shifted_T_70_isEcall;
  assign io_dataOut_4_isMpause =
    deqPtr[0] ? _shifted_T_73_isMpause : _shifted_T_70_isMpause;
  assign io_dataOut_4_isTile = deqPtr[0] ? _shifted_T_73_isTile : _shifted_T_70_isTile;
  assign io_dataOut_4_isMtypeWrite =
    deqPtr[0] ? _shifted_T_73_isMtypeWrite : _shifted_T_70_isMtypeWrite;
  assign io_dataOut_5_addr = deqPtr[0] ? _shifted_T_76_addr : _shifted_T_73_addr;
  assign io_dataOut_5_inst = deqPtr[0] ? _shifted_T_76_inst : _shifted_T_73_inst;
  assign io_dataOut_5_idx = deqPtr[0] ? _shifted_T_76_idx : _shifted_T_73_idx;
  assign io_dataOut_5_trap = deqPtr[0] ? _shifted_T_76_trap : _shifted_T_73_trap;
  assign io_dataOut_5_isControlFlow =
    deqPtr[0] ? _shifted_T_76_isControlFlow : _shifted_T_73_isControlFlow;
  assign io_dataOut_5_isBranch =
    deqPtr[0] ? _shifted_T_76_isBranch : _shifted_T_73_isBranch;
  assign io_dataOut_5_isVector =
    deqPtr[0] ? _shifted_T_76_isVector : _shifted_T_73_isVector;
  assign io_dataOut_5_resetsVstart =
    deqPtr[0] ? _shifted_T_76_resetsVstart : _shifted_T_73_resetsVstart;
  assign io_dataOut_5_linkOk = deqPtr[0] ? _shifted_T_76_linkOk : _shifted_T_73_linkOk;
  assign io_dataOut_5_isEcall = deqPtr[0] ? _shifted_T_76_isEcall : _shifted_T_73_isEcall;
  assign io_dataOut_5_isMpause =
    deqPtr[0] ? _shifted_T_76_isMpause : _shifted_T_73_isMpause;
  assign io_dataOut_5_isTile = deqPtr[0] ? _shifted_T_76_isTile : _shifted_T_73_isTile;
  assign io_dataOut_5_isMtypeWrite =
    deqPtr[0] ? _shifted_T_76_isMtypeWrite : _shifted_T_73_isMtypeWrite;
  assign io_dataOut_6_addr = deqPtr[0] ? _shifted_T_79_addr : _shifted_T_76_addr;
  assign io_dataOut_6_inst = deqPtr[0] ? _shifted_T_79_inst : _shifted_T_76_inst;
  assign io_dataOut_6_idx = deqPtr[0] ? _shifted_T_79_idx : _shifted_T_76_idx;
  assign io_dataOut_6_trap = deqPtr[0] ? _shifted_T_79_trap : _shifted_T_76_trap;
  assign io_dataOut_6_isControlFlow =
    deqPtr[0] ? _shifted_T_79_isControlFlow : _shifted_T_76_isControlFlow;
  assign io_dataOut_6_isBranch =
    deqPtr[0] ? _shifted_T_79_isBranch : _shifted_T_76_isBranch;
  assign io_dataOut_6_isVector =
    deqPtr[0] ? _shifted_T_79_isVector : _shifted_T_76_isVector;
  assign io_dataOut_6_resetsVstart =
    deqPtr[0] ? _shifted_T_79_resetsVstart : _shifted_T_76_resetsVstart;
  assign io_dataOut_6_linkOk = deqPtr[0] ? _shifted_T_79_linkOk : _shifted_T_76_linkOk;
  assign io_dataOut_6_isEcall = deqPtr[0] ? _shifted_T_79_isEcall : _shifted_T_76_isEcall;
  assign io_dataOut_6_isMpause =
    deqPtr[0] ? _shifted_T_79_isMpause : _shifted_T_76_isMpause;
  assign io_dataOut_6_isTile = deqPtr[0] ? _shifted_T_79_isTile : _shifted_T_76_isTile;
  assign io_dataOut_6_isMtypeWrite =
    deqPtr[0] ? _shifted_T_79_isMtypeWrite : _shifted_T_76_isMtypeWrite;
  assign io_dataOut_7_addr = deqPtr[0] ? _shifted_T_82_addr : _shifted_T_79_addr;
  assign io_dataOut_7_inst = deqPtr[0] ? _shifted_T_82_inst : _shifted_T_79_inst;
  assign io_dataOut_7_idx = deqPtr[0] ? _shifted_T_82_idx : _shifted_T_79_idx;
  assign io_dataOut_7_trap = deqPtr[0] ? _shifted_T_82_trap : _shifted_T_79_trap;
  assign io_dataOut_7_isControlFlow =
    deqPtr[0] ? _shifted_T_82_isControlFlow : _shifted_T_79_isControlFlow;
  assign io_dataOut_7_isBranch =
    deqPtr[0] ? _shifted_T_82_isBranch : _shifted_T_79_isBranch;
  assign io_dataOut_7_isVector =
    deqPtr[0] ? _shifted_T_82_isVector : _shifted_T_79_isVector;
  assign io_dataOut_7_resetsVstart =
    deqPtr[0] ? _shifted_T_82_resetsVstart : _shifted_T_79_resetsVstart;
  assign io_dataOut_7_linkOk = deqPtr[0] ? _shifted_T_82_linkOk : _shifted_T_79_linkOk;
  assign io_dataOut_7_isEcall = deqPtr[0] ? _shifted_T_82_isEcall : _shifted_T_79_isEcall;
  assign io_dataOut_7_isMpause =
    deqPtr[0] ? _shifted_T_82_isMpause : _shifted_T_79_isMpause;
  assign io_dataOut_7_isTile = deqPtr[0] ? _shifted_T_82_isTile : _shifted_T_79_isTile;
  assign io_dataOut_7_isMtypeWrite =
    deqPtr[0] ? _shifted_T_82_isMtypeWrite : _shifted_T_79_isMtypeWrite;
  assign io_dataOut_8_addr = deqPtr[0] ? _shifted_T_85_addr : _shifted_T_82_addr;
  assign io_dataOut_8_inst = deqPtr[0] ? _shifted_T_85_inst : _shifted_T_82_inst;
  assign io_dataOut_8_idx = deqPtr[0] ? _shifted_T_85_idx : _shifted_T_82_idx;
  assign io_dataOut_8_trap = deqPtr[0] ? _shifted_T_85_trap : _shifted_T_82_trap;
  assign io_dataOut_8_isControlFlow =
    deqPtr[0] ? _shifted_T_85_isControlFlow : _shifted_T_82_isControlFlow;
  assign io_dataOut_8_isBranch =
    deqPtr[0] ? _shifted_T_85_isBranch : _shifted_T_82_isBranch;
  assign io_dataOut_8_isVector =
    deqPtr[0] ? _shifted_T_85_isVector : _shifted_T_82_isVector;
  assign io_dataOut_8_resetsVstart =
    deqPtr[0] ? _shifted_T_85_resetsVstart : _shifted_T_82_resetsVstart;
  assign io_dataOut_8_linkOk = deqPtr[0] ? _shifted_T_85_linkOk : _shifted_T_82_linkOk;
  assign io_dataOut_8_isEcall = deqPtr[0] ? _shifted_T_85_isEcall : _shifted_T_82_isEcall;
  assign io_dataOut_8_isMpause =
    deqPtr[0] ? _shifted_T_85_isMpause : _shifted_T_82_isMpause;
  assign io_dataOut_8_isTile = deqPtr[0] ? _shifted_T_85_isTile : _shifted_T_82_isTile;
  assign io_dataOut_8_isMtypeWrite =
    deqPtr[0] ? _shifted_T_85_isMtypeWrite : _shifted_T_82_isMtypeWrite;
  assign io_dataOut_9_addr = deqPtr[0] ? _shifted_T_88_addr : _shifted_T_85_addr;
  assign io_dataOut_9_inst = deqPtr[0] ? _shifted_T_88_inst : _shifted_T_85_inst;
  assign io_dataOut_9_idx = deqPtr[0] ? _shifted_T_88_idx : _shifted_T_85_idx;
  assign io_dataOut_9_trap = deqPtr[0] ? _shifted_T_88_trap : _shifted_T_85_trap;
  assign io_dataOut_9_isControlFlow =
    deqPtr[0] ? _shifted_T_88_isControlFlow : _shifted_T_85_isControlFlow;
  assign io_dataOut_9_isBranch =
    deqPtr[0] ? _shifted_T_88_isBranch : _shifted_T_85_isBranch;
  assign io_dataOut_9_isVector =
    deqPtr[0] ? _shifted_T_88_isVector : _shifted_T_85_isVector;
  assign io_dataOut_9_resetsVstart =
    deqPtr[0] ? _shifted_T_88_resetsVstart : _shifted_T_85_resetsVstart;
  assign io_dataOut_9_linkOk = deqPtr[0] ? _shifted_T_88_linkOk : _shifted_T_85_linkOk;
  assign io_dataOut_9_isEcall = deqPtr[0] ? _shifted_T_88_isEcall : _shifted_T_85_isEcall;
  assign io_dataOut_9_isMpause =
    deqPtr[0] ? _shifted_T_88_isMpause : _shifted_T_85_isMpause;
  assign io_dataOut_9_isTile = deqPtr[0] ? _shifted_T_88_isTile : _shifted_T_85_isTile;
  assign io_dataOut_9_isMtypeWrite =
    deqPtr[0] ? _shifted_T_88_isMtypeWrite : _shifted_T_85_isMtypeWrite;
  assign io_dataOut_10_addr = deqPtr[0] ? _shifted_T_91_addr : _shifted_T_88_addr;
  assign io_dataOut_10_inst = deqPtr[0] ? _shifted_T_91_inst : _shifted_T_88_inst;
  assign io_dataOut_10_idx = deqPtr[0] ? _shifted_T_91_idx : _shifted_T_88_idx;
  assign io_dataOut_10_trap = deqPtr[0] ? _shifted_T_91_trap : _shifted_T_88_trap;
  assign io_dataOut_10_isControlFlow =
    deqPtr[0] ? _shifted_T_91_isControlFlow : _shifted_T_88_isControlFlow;
  assign io_dataOut_10_isBranch =
    deqPtr[0] ? _shifted_T_91_isBranch : _shifted_T_88_isBranch;
  assign io_dataOut_10_isVector =
    deqPtr[0] ? _shifted_T_91_isVector : _shifted_T_88_isVector;
  assign io_dataOut_10_resetsVstart =
    deqPtr[0] ? _shifted_T_91_resetsVstart : _shifted_T_88_resetsVstart;
  assign io_dataOut_10_linkOk = deqPtr[0] ? _shifted_T_91_linkOk : _shifted_T_88_linkOk;
  assign io_dataOut_10_isEcall =
    deqPtr[0] ? _shifted_T_91_isEcall : _shifted_T_88_isEcall;
  assign io_dataOut_10_isMpause =
    deqPtr[0] ? _shifted_T_91_isMpause : _shifted_T_88_isMpause;
  assign io_dataOut_10_isTile = deqPtr[0] ? _shifted_T_91_isTile : _shifted_T_88_isTile;
  assign io_dataOut_10_isMtypeWrite =
    deqPtr[0] ? _shifted_T_91_isMtypeWrite : _shifted_T_88_isMtypeWrite;
  assign io_dataOut_11_addr = deqPtr[0] ? _shifted_T_94_addr : _shifted_T_91_addr;
  assign io_dataOut_11_inst = deqPtr[0] ? _shifted_T_94_inst : _shifted_T_91_inst;
  assign io_dataOut_11_idx = deqPtr[0] ? _shifted_T_94_idx : _shifted_T_91_idx;
  assign io_dataOut_11_trap = deqPtr[0] ? _shifted_T_94_trap : _shifted_T_91_trap;
  assign io_dataOut_11_isControlFlow =
    deqPtr[0] ? _shifted_T_94_isControlFlow : _shifted_T_91_isControlFlow;
  assign io_dataOut_11_isBranch =
    deqPtr[0] ? _shifted_T_94_isBranch : _shifted_T_91_isBranch;
  assign io_dataOut_11_isVector =
    deqPtr[0] ? _shifted_T_94_isVector : _shifted_T_91_isVector;
  assign io_dataOut_11_resetsVstart =
    deqPtr[0] ? _shifted_T_94_resetsVstart : _shifted_T_91_resetsVstart;
  assign io_dataOut_11_linkOk = deqPtr[0] ? _shifted_T_94_linkOk : _shifted_T_91_linkOk;
  assign io_dataOut_11_isEcall =
    deqPtr[0] ? _shifted_T_94_isEcall : _shifted_T_91_isEcall;
  assign io_dataOut_11_isMpause =
    deqPtr[0] ? _shifted_T_94_isMpause : _shifted_T_91_isMpause;
  assign io_dataOut_11_isTile = deqPtr[0] ? _shifted_T_94_isTile : _shifted_T_91_isTile;
  assign io_dataOut_11_isMtypeWrite =
    deqPtr[0] ? _shifted_T_94_isMtypeWrite : _shifted_T_91_isMtypeWrite;
  assign io_dataOut_12_addr = deqPtr[0] ? _shifted_T_97_addr : _shifted_T_94_addr;
  assign io_dataOut_12_inst = deqPtr[0] ? _shifted_T_97_inst : _shifted_T_94_inst;
  assign io_dataOut_12_idx = deqPtr[0] ? _shifted_T_97_idx : _shifted_T_94_idx;
  assign io_dataOut_12_trap = deqPtr[0] ? _shifted_T_97_trap : _shifted_T_94_trap;
  assign io_dataOut_12_isControlFlow =
    deqPtr[0] ? _shifted_T_97_isControlFlow : _shifted_T_94_isControlFlow;
  assign io_dataOut_12_isBranch =
    deqPtr[0] ? _shifted_T_97_isBranch : _shifted_T_94_isBranch;
  assign io_dataOut_12_isVector =
    deqPtr[0] ? _shifted_T_97_isVector : _shifted_T_94_isVector;
  assign io_dataOut_12_resetsVstart =
    deqPtr[0] ? _shifted_T_97_resetsVstart : _shifted_T_94_resetsVstart;
  assign io_dataOut_12_linkOk = deqPtr[0] ? _shifted_T_97_linkOk : _shifted_T_94_linkOk;
  assign io_dataOut_12_isEcall =
    deqPtr[0] ? _shifted_T_97_isEcall : _shifted_T_94_isEcall;
  assign io_dataOut_12_isMpause =
    deqPtr[0] ? _shifted_T_97_isMpause : _shifted_T_94_isMpause;
  assign io_dataOut_12_isTile = deqPtr[0] ? _shifted_T_97_isTile : _shifted_T_94_isTile;
  assign io_dataOut_12_isMtypeWrite =
    deqPtr[0] ? _shifted_T_97_isMtypeWrite : _shifted_T_94_isMtypeWrite;
  assign io_dataOut_13_addr = deqPtr[0] ? _shifted_T_100_addr : _shifted_T_97_addr;
  assign io_dataOut_13_inst = deqPtr[0] ? _shifted_T_100_inst : _shifted_T_97_inst;
  assign io_dataOut_13_idx = deqPtr[0] ? _shifted_T_100_idx : _shifted_T_97_idx;
  assign io_dataOut_13_trap = deqPtr[0] ? _shifted_T_100_trap : _shifted_T_97_trap;
  assign io_dataOut_13_isControlFlow =
    deqPtr[0] ? _shifted_T_100_isControlFlow : _shifted_T_97_isControlFlow;
  assign io_dataOut_13_isBranch =
    deqPtr[0] ? _shifted_T_100_isBranch : _shifted_T_97_isBranch;
  assign io_dataOut_13_isVector =
    deqPtr[0] ? _shifted_T_100_isVector : _shifted_T_97_isVector;
  assign io_dataOut_13_resetsVstart =
    deqPtr[0] ? _shifted_T_100_resetsVstart : _shifted_T_97_resetsVstart;
  assign io_dataOut_13_linkOk = deqPtr[0] ? _shifted_T_100_linkOk : _shifted_T_97_linkOk;
  assign io_dataOut_13_isEcall =
    deqPtr[0] ? _shifted_T_100_isEcall : _shifted_T_97_isEcall;
  assign io_dataOut_13_isMpause =
    deqPtr[0] ? _shifted_T_100_isMpause : _shifted_T_97_isMpause;
  assign io_dataOut_13_isTile = deqPtr[0] ? _shifted_T_100_isTile : _shifted_T_97_isTile;
  assign io_dataOut_13_isMtypeWrite =
    deqPtr[0] ? _shifted_T_100_isMtypeWrite : _shifted_T_97_isMtypeWrite;
  assign io_dataOut_14_addr = deqPtr[0] ? _shifted_T_103_addr : _shifted_T_100_addr;
  assign io_dataOut_14_inst = deqPtr[0] ? _shifted_T_103_inst : _shifted_T_100_inst;
  assign io_dataOut_14_idx = deqPtr[0] ? _shifted_T_103_idx : _shifted_T_100_idx;
  assign io_dataOut_14_trap = deqPtr[0] ? _shifted_T_103_trap : _shifted_T_100_trap;
  assign io_dataOut_14_isControlFlow =
    deqPtr[0] ? _shifted_T_103_isControlFlow : _shifted_T_100_isControlFlow;
  assign io_dataOut_14_isBranch =
    deqPtr[0] ? _shifted_T_103_isBranch : _shifted_T_100_isBranch;
  assign io_dataOut_14_isVector =
    deqPtr[0] ? _shifted_T_103_isVector : _shifted_T_100_isVector;
  assign io_dataOut_14_resetsVstart =
    deqPtr[0] ? _shifted_T_103_resetsVstart : _shifted_T_100_resetsVstart;
  assign io_dataOut_14_linkOk = deqPtr[0] ? _shifted_T_103_linkOk : _shifted_T_100_linkOk;
  assign io_dataOut_14_isEcall =
    deqPtr[0] ? _shifted_T_103_isEcall : _shifted_T_100_isEcall;
  assign io_dataOut_14_isMpause =
    deqPtr[0] ? _shifted_T_103_isMpause : _shifted_T_100_isMpause;
  assign io_dataOut_14_isTile = deqPtr[0] ? _shifted_T_103_isTile : _shifted_T_100_isTile;
  assign io_dataOut_14_isMtypeWrite =
    deqPtr[0] ? _shifted_T_103_isMtypeWrite : _shifted_T_100_isMtypeWrite;
  assign io_dataOut_15_addr =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_addr : buffer_6_addr)
                : _shifted_T_55_addr)
           : _shifted_T_50_addr)
      : _shifted_T_103_addr;
  assign io_dataOut_15_inst =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_inst : buffer_6_inst)
                : _shifted_T_55_inst)
           : _shifted_T_50_inst)
      : _shifted_T_103_inst;
  assign io_dataOut_15_idx =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2] ? (deqPtr[3] ? buffer_14_idx : buffer_6_idx) : _shifted_T_55_idx)
           : _shifted_T_50_idx)
      : _shifted_T_103_idx;
  assign io_dataOut_15_trap =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_trap : buffer_6_trap)
                : _shifted_T_55_trap)
           : _shifted_T_50_trap)
      : _shifted_T_103_trap;
  assign io_dataOut_15_isControlFlow =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_isControlFlow : buffer_6_isControlFlow)
                : _shifted_T_55_isControlFlow)
           : _shifted_T_50_isControlFlow)
      : _shifted_T_103_isControlFlow;
  assign io_dataOut_15_isBranch =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_isBranch : buffer_6_isBranch)
                : _shifted_T_55_isBranch)
           : _shifted_T_50_isBranch)
      : _shifted_T_103_isBranch;
  assign io_dataOut_15_isVector =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_isVector : buffer_6_isVector)
                : _shifted_T_55_isVector)
           : _shifted_T_50_isVector)
      : _shifted_T_103_isVector;
  assign io_dataOut_15_resetsVstart =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_resetsVstart : buffer_6_resetsVstart)
                : _shifted_T_55_resetsVstart)
           : _shifted_T_50_resetsVstart)
      : _shifted_T_103_resetsVstart;
  assign io_dataOut_15_linkOk =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_linkOk : buffer_6_linkOk)
                : _shifted_T_55_linkOk)
           : _shifted_T_50_linkOk)
      : _shifted_T_103_linkOk;
  assign io_dataOut_15_isEcall =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_isEcall : buffer_6_isEcall)
                : _shifted_T_55_isEcall)
           : _shifted_T_50_isEcall)
      : _shifted_T_103_isEcall;
  assign io_dataOut_15_isMpause =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_isMpause : buffer_6_isMpause)
                : _shifted_T_55_isMpause)
           : _shifted_T_50_isMpause)
      : _shifted_T_103_isMpause;
  assign io_dataOut_15_isTile =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_isTile : buffer_6_isTile)
                : _shifted_T_55_isTile)
           : _shifted_T_50_isTile)
      : _shifted_T_103_isTile;
  assign io_dataOut_15_isMtypeWrite =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2]
                ? (deqPtr[3] ? buffer_14_isMtypeWrite : buffer_6_isMtypeWrite)
                : _shifted_T_55_isMtypeWrite)
           : _shifted_T_50_isMtypeWrite)
      : _shifted_T_103_isMtypeWrite;
endmodule
