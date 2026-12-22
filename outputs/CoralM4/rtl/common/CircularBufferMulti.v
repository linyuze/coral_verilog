// 原始实现  hdl/chisel/src/common/CircularBufferMulti.scala
// CoralNPU M4 | CircularBufferMulti | Chisel
module CircularBufferMulti(
  input         clock,
                reset,
  input  [2:0]  io_enqValid,
  input  [31:0] io_enqData_0_addr,
                io_enqData_0_inst,
  input         io_enqData_0_brchFwd,
  input  [31:0] io_enqData_1_addr,
                io_enqData_1_inst,
  input         io_enqData_1_brchFwd,
  input  [31:0] io_enqData_2_addr,
                io_enqData_2_inst,
  input         io_enqData_2_brchFwd,
  input  [31:0] io_enqData_3_addr,
                io_enqData_3_inst,
  input         io_enqData_3_brchFwd,
  output [3:0]  io_nEnqueued,
                io_nSpace,
  output [31:0] io_dataOut_0_addr,
                io_dataOut_0_inst,
  output        io_dataOut_0_brchFwd,
  output [31:0] io_dataOut_1_addr,
                io_dataOut_1_inst,
  output        io_dataOut_1_brchFwd,
  output [31:0] io_dataOut_2_addr,
                io_dataOut_2_inst,
  output        io_dataOut_2_brchFwd,
  output [31:0] io_dataOut_3_addr,
                io_dataOut_3_inst,
  output        io_dataOut_3_brchFwd,
  input  [2:0]  io_deqReady,
  input         io_flush
);

  reg  [31:0] buffer_0_addr;
  reg  [31:0] buffer_0_inst;
  reg         buffer_0_brchFwd;
  reg  [31:0] buffer_1_addr;
  reg  [31:0] buffer_1_inst;
  reg         buffer_1_brchFwd;
  reg  [31:0] buffer_2_addr;
  reg  [31:0] buffer_2_inst;
  reg         buffer_2_brchFwd;
  reg  [31:0] buffer_3_addr;
  reg  [31:0] buffer_3_inst;
  reg         buffer_3_brchFwd;
  reg  [31:0] buffer_4_addr;
  reg  [31:0] buffer_4_inst;
  reg         buffer_4_brchFwd;
  reg  [31:0] buffer_5_addr;
  reg  [31:0] buffer_5_inst;
  reg         buffer_5_brchFwd;
  reg  [31:0] buffer_6_addr;
  reg  [31:0] buffer_6_inst;
  reg         buffer_6_brchFwd;
  reg  [31:0] buffer_7_addr;
  reg  [31:0] buffer_7_inst;
  reg         buffer_7_brchFwd;
  reg  [2:0]  enqPtr;
  reg  [2:0]  deqPtr;
  reg  [3:0]  nEnqueued;
  wire [31:0] _shifted_T_7_addr = deqPtr[2] ? buffer_6_addr : buffer_2_addr;
  wire [31:0] _shifted_T_7_inst = deqPtr[2] ? buffer_6_inst : buffer_2_inst;
  wire        _shifted_T_7_brchFwd = deqPtr[2] ? buffer_6_brchFwd : buffer_2_brchFwd;
  wire [31:0] _shifted_T_10_addr = deqPtr[2] ? buffer_7_addr : buffer_3_addr;
  wire [31:0] _shifted_T_10_inst = deqPtr[2] ? buffer_7_inst : buffer_3_inst;
  wire        _shifted_T_10_brchFwd = deqPtr[2] ? buffer_7_brchFwd : buffer_3_brchFwd;
  wire [31:0] _shifted_T_5_addr =
    deqPtr[1] ? _shifted_T_10_addr : deqPtr[2] ? buffer_5_addr : buffer_1_addr;
  wire [31:0] _shifted_T_5_inst =
    deqPtr[1] ? _shifted_T_10_inst : deqPtr[2] ? buffer_5_inst : buffer_1_inst;
  wire        _shifted_T_5_brchFwd =
    deqPtr[1] ? _shifted_T_10_brchFwd : deqPtr[2] ? buffer_5_brchFwd : buffer_1_brchFwd;
  wire [31:0] _shifted_T_13_addr = deqPtr[2] ? buffer_0_addr : buffer_4_addr;
  wire [31:0] _shifted_T_13_inst = deqPtr[2] ? buffer_0_inst : buffer_4_inst;
  wire        _shifted_T_13_brchFwd = deqPtr[2] ? buffer_0_brchFwd : buffer_4_brchFwd;
  wire [31:0] _shifted_T_8_addr = deqPtr[1] ? _shifted_T_13_addr : _shifted_T_7_addr;
  wire [31:0] _shifted_T_8_inst = deqPtr[1] ? _shifted_T_13_inst : _shifted_T_7_inst;
  wire        _shifted_T_8_brchFwd =
    deqPtr[1] ? _shifted_T_13_brchFwd : _shifted_T_7_brchFwd;
  wire [31:0] _shifted_T_11_addr =
    deqPtr[1] ? (deqPtr[2] ? buffer_1_addr : buffer_5_addr) : _shifted_T_10_addr;
  wire [31:0] _shifted_T_11_inst =
    deqPtr[1] ? (deqPtr[2] ? buffer_1_inst : buffer_5_inst) : _shifted_T_10_inst;
  wire        _shifted_T_11_brchFwd =
    deqPtr[1] ? (deqPtr[2] ? buffer_1_brchFwd : buffer_5_brchFwd) : _shifted_T_10_brchFwd;
  wire        matches_isTargetSlot = enqPtr == 3'h0;
  wire        matches_0 = (|io_enqValid) & matches_isTargetSlot;
  wire        matches_1 = (|(io_enqValid[2:1])) & (&enqPtr);
  wire        matches_isTargetSlot_2 = enqPtr == 3'h6;
  wire        _matches_T_60 = io_enqValid > 3'h2;
  wire        matches_2 = _matches_T_60 & matches_isTargetSlot_2;
  wire        matches_isTargetSlot_3 = enqPtr == 3'h5;
  wire        matches_3 = io_enqValid[2] & matches_isTargetSlot_3;
  wire        matches_isTargetSlot_4 = enqPtr == 3'h1;
  wire        matches_1_0 = (|io_enqValid) & matches_isTargetSlot_4;
  wire        matches_1_1 = (|(io_enqValid[2:1])) & matches_isTargetSlot;
  wire        matches_1_2 = _matches_T_60 & (&enqPtr);
  wire        matches_1_3 = io_enqValid[2] & matches_isTargetSlot_2;
  wire        matches_isTargetSlot_8 = enqPtr == 3'h2;
  wire        matches_2_0 = (|io_enqValid) & matches_isTargetSlot_8;
  wire        matches_2_1 = (|(io_enqValid[2:1])) & matches_isTargetSlot_4;
  wire        matches_2_2 = _matches_T_60 & matches_isTargetSlot;
  wire        matches_2_3 = io_enqValid[2] & (&enqPtr);
  wire        matches_isTargetSlot_12 = enqPtr == 3'h3;
  wire        matches_3_0 = (|io_enqValid) & matches_isTargetSlot_12;
  wire        matches_3_1 = (|(io_enqValid[2:1])) & matches_isTargetSlot_8;
  wire        matches_3_2 = _matches_T_60 & matches_isTargetSlot_4;
  wire        matches_3_3 = io_enqValid[2] & matches_isTargetSlot;
  wire        matches_isTargetSlot_16 = enqPtr == 3'h4;
  wire        matches_4_0 = (|io_enqValid) & matches_isTargetSlot_16;
  wire        matches_4_1 = (|(io_enqValid[2:1])) & matches_isTargetSlot_12;
  wire        matches_4_2 = _matches_T_60 & matches_isTargetSlot_8;
  wire        matches_4_3 = io_enqValid[2] & matches_isTargetSlot_4;
  wire        matches_5_0 = (|io_enqValid) & matches_isTargetSlot_3;
  wire        matches_5_1 = (|(io_enqValid[2:1])) & matches_isTargetSlot_16;
  wire        matches_5_2 = _matches_T_60 & matches_isTargetSlot_12;
  wire        matches_5_3 = io_enqValid[2] & matches_isTargetSlot_8;
  wire        matches_6_0 = (|io_enqValid) & matches_isTargetSlot_2;
  wire        matches_6_1 = (|(io_enqValid[2:1])) & matches_isTargetSlot_3;
  wire        matches_6_2 = _matches_T_60 & matches_isTargetSlot_16;
  wire        matches_6_3 = io_enqValid[2] & matches_isTargetSlot_12;
  wire        matches_7_0 = (|io_enqValid) & (&enqPtr);
  wire        matches_7_1 = (|(io_enqValid[2:1])) & matches_isTargetSlot_2;
  wire        matches_7_2 = _matches_T_60 & matches_isTargetSlot_3;
  wire        matches_7_3 = io_enqValid[2] & matches_isTargetSlot_16;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      buffer_0_addr <= 32'h0;
      buffer_0_inst <= 32'h0;
      buffer_0_brchFwd <= 1'h0;
      buffer_1_addr <= 32'h0;
      buffer_1_inst <= 32'h0;
      buffer_1_brchFwd <= 1'h0;
      buffer_2_addr <= 32'h0;
      buffer_2_inst <= 32'h0;
      buffer_2_brchFwd <= 1'h0;
      buffer_3_addr <= 32'h0;
      buffer_3_inst <= 32'h0;
      buffer_3_brchFwd <= 1'h0;
      buffer_4_addr <= 32'h0;
      buffer_4_inst <= 32'h0;
      buffer_4_brchFwd <= 1'h0;
      buffer_5_addr <= 32'h0;
      buffer_5_inst <= 32'h0;
      buffer_5_brchFwd <= 1'h0;
      buffer_6_addr <= 32'h0;
      buffer_6_inst <= 32'h0;
      buffer_6_brchFwd <= 1'h0;
      buffer_7_addr <= 32'h0;
      buffer_7_inst <= 32'h0;
      buffer_7_brchFwd <= 1'h0;
      enqPtr <= 3'h0;
      deqPtr <= 3'h0;
      nEnqueued <= 4'h0;
    end
    else begin
      if (|{matches_3, matches_2, matches_1, matches_0}) begin
        buffer_0_addr <=
          (matches_0 ? io_enqData_0_addr : 32'h0)
          | (matches_1 ? io_enqData_1_addr : 32'h0)
          | (matches_2 ? io_enqData_2_addr : 32'h0)
          | (matches_3 ? io_enqData_3_addr : 32'h0);
        buffer_0_inst <=
          (matches_0 ? io_enqData_0_inst : 32'h0)
          | (matches_1 ? io_enqData_1_inst : 32'h0)
          | (matches_2 ? io_enqData_2_inst : 32'h0)
          | (matches_3 ? io_enqData_3_inst : 32'h0);
        buffer_0_brchFwd <=
          matches_0 & io_enqData_0_brchFwd | matches_1 & io_enqData_1_brchFwd | matches_2
          & io_enqData_2_brchFwd | matches_3 & io_enqData_3_brchFwd;
      end
      if (|{matches_1_3, matches_1_2, matches_1_1, matches_1_0}) begin
        buffer_1_addr <=
          (matches_1_0 ? io_enqData_0_addr : 32'h0)
          | (matches_1_1 ? io_enqData_1_addr : 32'h0)
          | (matches_1_2 ? io_enqData_2_addr : 32'h0)
          | (matches_1_3 ? io_enqData_3_addr : 32'h0);
        buffer_1_inst <=
          (matches_1_0 ? io_enqData_0_inst : 32'h0)
          | (matches_1_1 ? io_enqData_1_inst : 32'h0)
          | (matches_1_2 ? io_enqData_2_inst : 32'h0)
          | (matches_1_3 ? io_enqData_3_inst : 32'h0);
        buffer_1_brchFwd <=
          matches_1_0 & io_enqData_0_brchFwd | matches_1_1 & io_enqData_1_brchFwd
          | matches_1_2 & io_enqData_2_brchFwd | matches_1_3 & io_enqData_3_brchFwd;
      end
      if (|{matches_2_3, matches_2_2, matches_2_1, matches_2_0}) begin
        buffer_2_addr <=
          (matches_2_0 ? io_enqData_0_addr : 32'h0)
          | (matches_2_1 ? io_enqData_1_addr : 32'h0)
          | (matches_2_2 ? io_enqData_2_addr : 32'h0)
          | (matches_2_3 ? io_enqData_3_addr : 32'h0);
        buffer_2_inst <=
          (matches_2_0 ? io_enqData_0_inst : 32'h0)
          | (matches_2_1 ? io_enqData_1_inst : 32'h0)
          | (matches_2_2 ? io_enqData_2_inst : 32'h0)
          | (matches_2_3 ? io_enqData_3_inst : 32'h0);
        buffer_2_brchFwd <=
          matches_2_0 & io_enqData_0_brchFwd | matches_2_1 & io_enqData_1_brchFwd
          | matches_2_2 & io_enqData_2_brchFwd | matches_2_3 & io_enqData_3_brchFwd;
      end
      if (|{matches_3_3, matches_3_2, matches_3_1, matches_3_0}) begin
        buffer_3_addr <=
          (matches_3_0 ? io_enqData_0_addr : 32'h0)
          | (matches_3_1 ? io_enqData_1_addr : 32'h0)
          | (matches_3_2 ? io_enqData_2_addr : 32'h0)
          | (matches_3_3 ? io_enqData_3_addr : 32'h0);
        buffer_3_inst <=
          (matches_3_0 ? io_enqData_0_inst : 32'h0)
          | (matches_3_1 ? io_enqData_1_inst : 32'h0)
          | (matches_3_2 ? io_enqData_2_inst : 32'h0)
          | (matches_3_3 ? io_enqData_3_inst : 32'h0);
        buffer_3_brchFwd <=
          matches_3_0 & io_enqData_0_brchFwd | matches_3_1 & io_enqData_1_brchFwd
          | matches_3_2 & io_enqData_2_brchFwd | matches_3_3 & io_enqData_3_brchFwd;
      end
      if (|{matches_4_3, matches_4_2, matches_4_1, matches_4_0}) begin
        buffer_4_addr <=
          (matches_4_0 ? io_enqData_0_addr : 32'h0)
          | (matches_4_1 ? io_enqData_1_addr : 32'h0)
          | (matches_4_2 ? io_enqData_2_addr : 32'h0)
          | (matches_4_3 ? io_enqData_3_addr : 32'h0);
        buffer_4_inst <=
          (matches_4_0 ? io_enqData_0_inst : 32'h0)
          | (matches_4_1 ? io_enqData_1_inst : 32'h0)
          | (matches_4_2 ? io_enqData_2_inst : 32'h0)
          | (matches_4_3 ? io_enqData_3_inst : 32'h0);
        buffer_4_brchFwd <=
          matches_4_0 & io_enqData_0_brchFwd | matches_4_1 & io_enqData_1_brchFwd
          | matches_4_2 & io_enqData_2_brchFwd | matches_4_3 & io_enqData_3_brchFwd;
      end
      if (|{matches_5_3, matches_5_2, matches_5_1, matches_5_0}) begin
        buffer_5_addr <=
          (matches_5_0 ? io_enqData_0_addr : 32'h0)
          | (matches_5_1 ? io_enqData_1_addr : 32'h0)
          | (matches_5_2 ? io_enqData_2_addr : 32'h0)
          | (matches_5_3 ? io_enqData_3_addr : 32'h0);
        buffer_5_inst <=
          (matches_5_0 ? io_enqData_0_inst : 32'h0)
          | (matches_5_1 ? io_enqData_1_inst : 32'h0)
          | (matches_5_2 ? io_enqData_2_inst : 32'h0)
          | (matches_5_3 ? io_enqData_3_inst : 32'h0);
        buffer_5_brchFwd <=
          matches_5_0 & io_enqData_0_brchFwd | matches_5_1 & io_enqData_1_brchFwd
          | matches_5_2 & io_enqData_2_brchFwd | matches_5_3 & io_enqData_3_brchFwd;
      end
      if (|{matches_6_3, matches_6_2, matches_6_1, matches_6_0}) begin
        buffer_6_addr <=
          (matches_6_0 ? io_enqData_0_addr : 32'h0)
          | (matches_6_1 ? io_enqData_1_addr : 32'h0)
          | (matches_6_2 ? io_enqData_2_addr : 32'h0)
          | (matches_6_3 ? io_enqData_3_addr : 32'h0);
        buffer_6_inst <=
          (matches_6_0 ? io_enqData_0_inst : 32'h0)
          | (matches_6_1 ? io_enqData_1_inst : 32'h0)
          | (matches_6_2 ? io_enqData_2_inst : 32'h0)
          | (matches_6_3 ? io_enqData_3_inst : 32'h0);
        buffer_6_brchFwd <=
          matches_6_0 & io_enqData_0_brchFwd | matches_6_1 & io_enqData_1_brchFwd
          | matches_6_2 & io_enqData_2_brchFwd | matches_6_3 & io_enqData_3_brchFwd;
      end
      if (|{matches_7_3, matches_7_2, matches_7_1, matches_7_0}) begin
        buffer_7_addr <=
          (matches_7_0 ? io_enqData_0_addr : 32'h0)
          | (matches_7_1 ? io_enqData_1_addr : 32'h0)
          | (matches_7_2 ? io_enqData_2_addr : 32'h0)
          | (matches_7_3 ? io_enqData_3_addr : 32'h0);
        buffer_7_inst <=
          (matches_7_0 ? io_enqData_0_inst : 32'h0)
          | (matches_7_1 ? io_enqData_1_inst : 32'h0)
          | (matches_7_2 ? io_enqData_2_inst : 32'h0)
          | (matches_7_3 ? io_enqData_3_inst : 32'h0);
        buffer_7_brchFwd <=
          matches_7_0 & io_enqData_0_brchFwd | matches_7_1 & io_enqData_1_brchFwd
          | matches_7_2 & io_enqData_2_brchFwd | matches_7_3 & io_enqData_3_brchFwd;
      end
      enqPtr <= io_flush ? 3'h0 : enqPtr + io_enqValid;
      deqPtr <= io_flush ? 3'h0 : deqPtr + io_deqReady;
      nEnqueued <=
        io_flush ? 4'h0 : nEnqueued + {1'h0, io_enqValid} - {1'h0, io_deqReady};
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  assign io_nEnqueued = nEnqueued;
  assign io_nSpace = 4'h8 - nEnqueued;
  assign io_dataOut_0_addr =
    deqPtr[0]
      ? _shifted_T_5_addr
      : deqPtr[1] ? _shifted_T_7_addr : deqPtr[2] ? buffer_4_addr : buffer_0_addr;
  assign io_dataOut_0_inst =
    deqPtr[0]
      ? _shifted_T_5_inst
      : deqPtr[1] ? _shifted_T_7_inst : deqPtr[2] ? buffer_4_inst : buffer_0_inst;
  assign io_dataOut_0_brchFwd =
    deqPtr[0]
      ? _shifted_T_5_brchFwd
      : deqPtr[1]
          ? _shifted_T_7_brchFwd
          : deqPtr[2] ? buffer_4_brchFwd : buffer_0_brchFwd;
  assign io_dataOut_1_addr = deqPtr[0] ? _shifted_T_8_addr : _shifted_T_5_addr;
  assign io_dataOut_1_inst = deqPtr[0] ? _shifted_T_8_inst : _shifted_T_5_inst;
  assign io_dataOut_1_brchFwd = deqPtr[0] ? _shifted_T_8_brchFwd : _shifted_T_5_brchFwd;
  assign io_dataOut_2_addr = deqPtr[0] ? _shifted_T_11_addr : _shifted_T_8_addr;
  assign io_dataOut_2_inst = deqPtr[0] ? _shifted_T_11_inst : _shifted_T_8_inst;
  assign io_dataOut_2_brchFwd = deqPtr[0] ? _shifted_T_11_brchFwd : _shifted_T_8_brchFwd;
  assign io_dataOut_3_addr =
    deqPtr[0]
      ? (deqPtr[1] ? (deqPtr[2] ? buffer_2_addr : buffer_6_addr) : _shifted_T_13_addr)
      : _shifted_T_11_addr;
  assign io_dataOut_3_inst =
    deqPtr[0]
      ? (deqPtr[1] ? (deqPtr[2] ? buffer_2_inst : buffer_6_inst) : _shifted_T_13_inst)
      : _shifted_T_11_inst;
  assign io_dataOut_3_brchFwd =
    deqPtr[0]
      ? (deqPtr[1]
           ? (deqPtr[2] ? buffer_2_brchFwd : buffer_6_brchFwd)
           : _shifted_T_13_brchFwd)
      : _shifted_T_11_brchFwd;
endmodule
