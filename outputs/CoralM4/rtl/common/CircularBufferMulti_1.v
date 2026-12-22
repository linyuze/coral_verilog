// 原始实现  hdl/chisel/src/common/CircularBufferMulti.scala
// CoralNPU M4 | CircularBufferMulti_1 | Chisel
module CircularBufferMulti_1(
  input         clock,
                reset,
  input  [2:0]  io_enqValid,
  input         io_enqData_0_store,
  input  [4:0]  io_enqData_0_rd,
                io_enqData_0_op,
  input  [31:0] io_enqData_0_pc,
                io_enqData_0_addr,
                io_enqData_0_data,
  input  [2:0]  io_enqData_0_elemWidth,
                io_enqData_0_sew,
                io_enqData_0_emul_data,
                io_enqData_0_emul_data_orig,
                io_enqData_0_nfields,
  input         io_enqData_0_strict,
  input  [7:0]  io_enqData_0_vl,
  input  [6:0]  io_enqData_0_vstart,
  input         io_enqData_0_masked,
                io_enqData_0_faultOnlyFirst,
  input  [7:0]  io_enqData_0_startCell,
                io_enqData_0_endCell,
                io_enqData_0_unreachableCell,
  input         io_enqData_0_initAsConstStride,
  input  [5:0]  io_enqData_0_bytesPerSegment,
  input         io_enqData_1_store,
  input  [4:0]  io_enqData_1_rd,
                io_enqData_1_op,
  input  [31:0] io_enqData_1_pc,
                io_enqData_1_addr,
                io_enqData_1_data,
  input  [2:0]  io_enqData_1_elemWidth,
                io_enqData_1_sew,
                io_enqData_1_emul_data,
                io_enqData_1_emul_data_orig,
                io_enqData_1_nfields,
  input         io_enqData_1_strict,
  input  [7:0]  io_enqData_1_vl,
  input  [6:0]  io_enqData_1_vstart,
  input         io_enqData_1_masked,
                io_enqData_1_faultOnlyFirst,
  input  [7:0]  io_enqData_1_startCell,
                io_enqData_1_endCell,
                io_enqData_1_unreachableCell,
  input         io_enqData_1_initAsConstStride,
  input  [5:0]  io_enqData_1_bytesPerSegment,
  input         io_enqData_2_store,
  input  [4:0]  io_enqData_2_rd,
                io_enqData_2_op,
  input  [31:0] io_enqData_2_pc,
                io_enqData_2_addr,
                io_enqData_2_data,
  input  [2:0]  io_enqData_2_elemWidth,
                io_enqData_2_sew,
                io_enqData_2_emul_data,
                io_enqData_2_emul_data_orig,
                io_enqData_2_nfields,
  input         io_enqData_2_strict,
  input  [7:0]  io_enqData_2_vl,
  input  [6:0]  io_enqData_2_vstart,
  input         io_enqData_2_masked,
                io_enqData_2_faultOnlyFirst,
  input  [7:0]  io_enqData_2_startCell,
                io_enqData_2_endCell,
                io_enqData_2_unreachableCell,
  input         io_enqData_2_initAsConstStride,
  input  [5:0]  io_enqData_2_bytesPerSegment,
  input         io_enqData_3_store,
  input  [4:0]  io_enqData_3_rd,
                io_enqData_3_op,
  input  [31:0] io_enqData_3_pc,
                io_enqData_3_addr,
                io_enqData_3_data,
  input  [2:0]  io_enqData_3_elemWidth,
                io_enqData_3_sew,
                io_enqData_3_emul_data,
                io_enqData_3_emul_data_orig,
                io_enqData_3_nfields,
  input         io_enqData_3_strict,
  input  [7:0]  io_enqData_3_vl,
  input  [6:0]  io_enqData_3_vstart,
  input         io_enqData_3_masked,
                io_enqData_3_faultOnlyFirst,
  input  [7:0]  io_enqData_3_startCell,
                io_enqData_3_endCell,
                io_enqData_3_unreachableCell,
  input         io_enqData_3_initAsConstStride,
  input  [5:0]  io_enqData_3_bytesPerSegment,
  output [2:0]  io_nEnqueued,
                io_nSpace,
  output        io_dataOut_0_store,
  output [4:0]  io_dataOut_0_rd,
                io_dataOut_0_op,
  output [31:0] io_dataOut_0_pc,
                io_dataOut_0_addr,
                io_dataOut_0_data,
  output [2:0]  io_dataOut_0_elemWidth,
                io_dataOut_0_sew,
                io_dataOut_0_emul_data,
                io_dataOut_0_emul_data_orig,
                io_dataOut_0_nfields,
  output        io_dataOut_0_strict,
  output [7:0]  io_dataOut_0_vl,
  output [6:0]  io_dataOut_0_vstart,
  output        io_dataOut_0_masked,
                io_dataOut_0_faultOnlyFirst,
  output [7:0]  io_dataOut_0_startCell,
                io_dataOut_0_endCell,
                io_dataOut_0_unreachableCell,
  output        io_dataOut_0_initAsConstStride,
  output [5:0]  io_dataOut_0_bytesPerSegment,
  output        io_dataOut_1_store,
  output [4:0]  io_dataOut_1_rd,
                io_dataOut_1_op,
  output [31:0] io_dataOut_1_pc,
                io_dataOut_1_addr,
                io_dataOut_1_data,
  output [2:0]  io_dataOut_1_elemWidth,
                io_dataOut_1_sew,
                io_dataOut_1_emul_data,
                io_dataOut_1_emul_data_orig,
                io_dataOut_1_nfields,
  output        io_dataOut_1_strict,
  output [7:0]  io_dataOut_1_vl,
  output [6:0]  io_dataOut_1_vstart,
  output        io_dataOut_1_masked,
                io_dataOut_1_faultOnlyFirst,
  output [7:0]  io_dataOut_1_startCell,
                io_dataOut_1_endCell,
                io_dataOut_1_unreachableCell,
  output        io_dataOut_1_initAsConstStride,
  output [5:0]  io_dataOut_1_bytesPerSegment,
  output        io_dataOut_2_store,
  output [4:0]  io_dataOut_2_rd,
                io_dataOut_2_op,
  output [31:0] io_dataOut_2_pc,
                io_dataOut_2_addr,
                io_dataOut_2_data,
  output [2:0]  io_dataOut_2_elemWidth,
                io_dataOut_2_sew,
                io_dataOut_2_emul_data,
                io_dataOut_2_emul_data_orig,
                io_dataOut_2_nfields,
  output        io_dataOut_2_strict,
  output [7:0]  io_dataOut_2_vl,
  output [6:0]  io_dataOut_2_vstart,
  output        io_dataOut_2_masked,
                io_dataOut_2_faultOnlyFirst,
  output [7:0]  io_dataOut_2_startCell,
                io_dataOut_2_endCell,
                io_dataOut_2_unreachableCell,
  output        io_dataOut_2_initAsConstStride,
  output [5:0]  io_dataOut_2_bytesPerSegment,
  output        io_dataOut_3_store,
  output [4:0]  io_dataOut_3_rd,
                io_dataOut_3_op,
  output [31:0] io_dataOut_3_pc,
                io_dataOut_3_addr,
                io_dataOut_3_data,
  output [2:0]  io_dataOut_3_elemWidth,
                io_dataOut_3_sew,
                io_dataOut_3_emul_data,
                io_dataOut_3_emul_data_orig,
                io_dataOut_3_nfields,
  output        io_dataOut_3_strict,
  output [7:0]  io_dataOut_3_vl,
  output [6:0]  io_dataOut_3_vstart,
  output        io_dataOut_3_masked,
                io_dataOut_3_faultOnlyFirst,
  output [7:0]  io_dataOut_3_startCell,
                io_dataOut_3_endCell,
                io_dataOut_3_unreachableCell,
  output        io_dataOut_3_initAsConstStride,
  output [5:0]  io_dataOut_3_bytesPerSegment,
  input  [2:0]  io_deqReady,
  input         io_flush
);

  reg         buffer_0_store;
  reg  [4:0]  buffer_0_rd;
  reg  [4:0]  buffer_0_op;
  reg  [31:0] buffer_0_pc;
  reg  [31:0] buffer_0_addr;
  reg  [31:0] buffer_0_data;
  reg  [2:0]  buffer_0_elemWidth;
  reg  [2:0]  buffer_0_sew;
  reg  [2:0]  buffer_0_emul_data;
  reg  [2:0]  buffer_0_emul_data_orig;
  reg  [2:0]  buffer_0_nfields;
  reg         buffer_0_strict;
  reg  [7:0]  buffer_0_vl;
  reg  [6:0]  buffer_0_vstart;
  reg         buffer_0_masked;
  reg         buffer_0_faultOnlyFirst;
  reg  [7:0]  buffer_0_startCell;
  reg  [7:0]  buffer_0_endCell;
  reg  [7:0]  buffer_0_unreachableCell;
  reg         buffer_0_initAsConstStride;
  reg  [5:0]  buffer_0_bytesPerSegment;
  reg         buffer_1_store;
  reg  [4:0]  buffer_1_rd;
  reg  [4:0]  buffer_1_op;
  reg  [31:0] buffer_1_pc;
  reg  [31:0] buffer_1_addr;
  reg  [31:0] buffer_1_data;
  reg  [2:0]  buffer_1_elemWidth;
  reg  [2:0]  buffer_1_sew;
  reg  [2:0]  buffer_1_emul_data;
  reg  [2:0]  buffer_1_emul_data_orig;
  reg  [2:0]  buffer_1_nfields;
  reg         buffer_1_strict;
  reg  [7:0]  buffer_1_vl;
  reg  [6:0]  buffer_1_vstart;
  reg         buffer_1_masked;
  reg         buffer_1_faultOnlyFirst;
  reg  [7:0]  buffer_1_startCell;
  reg  [7:0]  buffer_1_endCell;
  reg  [7:0]  buffer_1_unreachableCell;
  reg         buffer_1_initAsConstStride;
  reg  [5:0]  buffer_1_bytesPerSegment;
  reg         buffer_2_store;
  reg  [4:0]  buffer_2_rd;
  reg  [4:0]  buffer_2_op;
  reg  [31:0] buffer_2_pc;
  reg  [31:0] buffer_2_addr;
  reg  [31:0] buffer_2_data;
  reg  [2:0]  buffer_2_elemWidth;
  reg  [2:0]  buffer_2_sew;
  reg  [2:0]  buffer_2_emul_data;
  reg  [2:0]  buffer_2_emul_data_orig;
  reg  [2:0]  buffer_2_nfields;
  reg         buffer_2_strict;
  reg  [7:0]  buffer_2_vl;
  reg  [6:0]  buffer_2_vstart;
  reg         buffer_2_masked;
  reg         buffer_2_faultOnlyFirst;
  reg  [7:0]  buffer_2_startCell;
  reg  [7:0]  buffer_2_endCell;
  reg  [7:0]  buffer_2_unreachableCell;
  reg         buffer_2_initAsConstStride;
  reg  [5:0]  buffer_2_bytesPerSegment;
  reg         buffer_3_store;
  reg  [4:0]  buffer_3_rd;
  reg  [4:0]  buffer_3_op;
  reg  [31:0] buffer_3_pc;
  reg  [31:0] buffer_3_addr;
  reg  [31:0] buffer_3_data;
  reg  [2:0]  buffer_3_elemWidth;
  reg  [2:0]  buffer_3_sew;
  reg  [2:0]  buffer_3_emul_data;
  reg  [2:0]  buffer_3_emul_data_orig;
  reg  [2:0]  buffer_3_nfields;
  reg         buffer_3_strict;
  reg  [7:0]  buffer_3_vl;
  reg  [6:0]  buffer_3_vstart;
  reg         buffer_3_masked;
  reg         buffer_3_faultOnlyFirst;
  reg  [7:0]  buffer_3_startCell;
  reg  [7:0]  buffer_3_endCell;
  reg  [7:0]  buffer_3_unreachableCell;
  reg         buffer_3_initAsConstStride;
  reg  [5:0]  buffer_3_bytesPerSegment;
  reg  [1:0]  enqPtr;
  reg  [1:0]  deqPtr;
  reg  [2:0]  nEnqueued;
  wire        _shifted_T_4_store = deqPtr[1] ? buffer_3_store : buffer_1_store;
  wire [4:0]  _shifted_T_4_rd = deqPtr[1] ? buffer_3_rd : buffer_1_rd;
  wire [4:0]  _shifted_T_4_op = deqPtr[1] ? buffer_3_op : buffer_1_op;
  wire [31:0] _shifted_T_4_pc = deqPtr[1] ? buffer_3_pc : buffer_1_pc;
  wire [31:0] _shifted_T_4_addr = deqPtr[1] ? buffer_3_addr : buffer_1_addr;
  wire [31:0] _shifted_T_4_data = deqPtr[1] ? buffer_3_data : buffer_1_data;
  wire [2:0]  _shifted_T_4_elemWidth =
    deqPtr[1] ? buffer_3_elemWidth : buffer_1_elemWidth;
  wire [2:0]  _shifted_T_4_sew = deqPtr[1] ? buffer_3_sew : buffer_1_sew;
  wire [2:0]  _shifted_T_4_emul_data =
    deqPtr[1] ? buffer_3_emul_data : buffer_1_emul_data;
  wire [2:0]  _shifted_T_4_emul_data_orig =
    deqPtr[1] ? buffer_3_emul_data_orig : buffer_1_emul_data_orig;
  wire [2:0]  _shifted_T_4_nfields = deqPtr[1] ? buffer_3_nfields : buffer_1_nfields;
  wire        _shifted_T_4_strict = deqPtr[1] ? buffer_3_strict : buffer_1_strict;
  wire [7:0]  _shifted_T_4_vl = deqPtr[1] ? buffer_3_vl : buffer_1_vl;
  wire [6:0]  _shifted_T_4_vstart = deqPtr[1] ? buffer_3_vstart : buffer_1_vstart;
  wire        _shifted_T_4_masked = deqPtr[1] ? buffer_3_masked : buffer_1_masked;
  wire        _shifted_T_4_faultOnlyFirst =
    deqPtr[1] ? buffer_3_faultOnlyFirst : buffer_1_faultOnlyFirst;
  wire [7:0]  _shifted_T_4_startCell =
    deqPtr[1] ? buffer_3_startCell : buffer_1_startCell;
  wire [7:0]  _shifted_T_4_endCell = deqPtr[1] ? buffer_3_endCell : buffer_1_endCell;
  wire [7:0]  _shifted_T_4_unreachableCell =
    deqPtr[1] ? buffer_3_unreachableCell : buffer_1_unreachableCell;
  wire        _shifted_T_4_initAsConstStride =
    deqPtr[1] ? buffer_3_initAsConstStride : buffer_1_initAsConstStride;
  wire [5:0]  _shifted_T_4_bytesPerSegment =
    deqPtr[1] ? buffer_3_bytesPerSegment : buffer_1_bytesPerSegment;
  wire        _shifted_T_7_store = deqPtr[1] ? buffer_0_store : buffer_2_store;
  wire [4:0]  _shifted_T_7_rd = deqPtr[1] ? buffer_0_rd : buffer_2_rd;
  wire [4:0]  _shifted_T_7_op = deqPtr[1] ? buffer_0_op : buffer_2_op;
  wire [31:0] _shifted_T_7_pc = deqPtr[1] ? buffer_0_pc : buffer_2_pc;
  wire [31:0] _shifted_T_7_addr = deqPtr[1] ? buffer_0_addr : buffer_2_addr;
  wire [31:0] _shifted_T_7_data = deqPtr[1] ? buffer_0_data : buffer_2_data;
  wire [2:0]  _shifted_T_7_elemWidth =
    deqPtr[1] ? buffer_0_elemWidth : buffer_2_elemWidth;
  wire [2:0]  _shifted_T_7_sew = deqPtr[1] ? buffer_0_sew : buffer_2_sew;
  wire [2:0]  _shifted_T_7_emul_data =
    deqPtr[1] ? buffer_0_emul_data : buffer_2_emul_data;
  wire [2:0]  _shifted_T_7_emul_data_orig =
    deqPtr[1] ? buffer_0_emul_data_orig : buffer_2_emul_data_orig;
  wire [2:0]  _shifted_T_7_nfields = deqPtr[1] ? buffer_0_nfields : buffer_2_nfields;
  wire        _shifted_T_7_strict = deqPtr[1] ? buffer_0_strict : buffer_2_strict;
  wire [7:0]  _shifted_T_7_vl = deqPtr[1] ? buffer_0_vl : buffer_2_vl;
  wire [6:0]  _shifted_T_7_vstart = deqPtr[1] ? buffer_0_vstart : buffer_2_vstart;
  wire        _shifted_T_7_masked = deqPtr[1] ? buffer_0_masked : buffer_2_masked;
  wire        _shifted_T_7_faultOnlyFirst =
    deqPtr[1] ? buffer_0_faultOnlyFirst : buffer_2_faultOnlyFirst;
  wire [7:0]  _shifted_T_7_startCell =
    deqPtr[1] ? buffer_0_startCell : buffer_2_startCell;
  wire [7:0]  _shifted_T_7_endCell = deqPtr[1] ? buffer_0_endCell : buffer_2_endCell;
  wire [7:0]  _shifted_T_7_unreachableCell =
    deqPtr[1] ? buffer_0_unreachableCell : buffer_2_unreachableCell;
  wire        _shifted_T_7_initAsConstStride =
    deqPtr[1] ? buffer_0_initAsConstStride : buffer_2_initAsConstStride;
  wire [5:0]  _shifted_T_7_bytesPerSegment =
    deqPtr[1] ? buffer_0_bytesPerSegment : buffer_2_bytesPerSegment;
  wire        _shifted_T_10_store = deqPtr[1] ? buffer_1_store : buffer_3_store;
  wire [4:0]  _shifted_T_10_rd = deqPtr[1] ? buffer_1_rd : buffer_3_rd;
  wire [4:0]  _shifted_T_10_op = deqPtr[1] ? buffer_1_op : buffer_3_op;
  wire [31:0] _shifted_T_10_pc = deqPtr[1] ? buffer_1_pc : buffer_3_pc;
  wire [31:0] _shifted_T_10_addr = deqPtr[1] ? buffer_1_addr : buffer_3_addr;
  wire [31:0] _shifted_T_10_data = deqPtr[1] ? buffer_1_data : buffer_3_data;
  wire [2:0]  _shifted_T_10_elemWidth =
    deqPtr[1] ? buffer_1_elemWidth : buffer_3_elemWidth;
  wire [2:0]  _shifted_T_10_sew = deqPtr[1] ? buffer_1_sew : buffer_3_sew;
  wire [2:0]  _shifted_T_10_emul_data =
    deqPtr[1] ? buffer_1_emul_data : buffer_3_emul_data;
  wire [2:0]  _shifted_T_10_emul_data_orig =
    deqPtr[1] ? buffer_1_emul_data_orig : buffer_3_emul_data_orig;
  wire [2:0]  _shifted_T_10_nfields = deqPtr[1] ? buffer_1_nfields : buffer_3_nfields;
  wire        _shifted_T_10_strict = deqPtr[1] ? buffer_1_strict : buffer_3_strict;
  wire [7:0]  _shifted_T_10_vl = deqPtr[1] ? buffer_1_vl : buffer_3_vl;
  wire [6:0]  _shifted_T_10_vstart = deqPtr[1] ? buffer_1_vstart : buffer_3_vstart;
  wire        _shifted_T_10_masked = deqPtr[1] ? buffer_1_masked : buffer_3_masked;
  wire        _shifted_T_10_faultOnlyFirst =
    deqPtr[1] ? buffer_1_faultOnlyFirst : buffer_3_faultOnlyFirst;
  wire [7:0]  _shifted_T_10_startCell =
    deqPtr[1] ? buffer_1_startCell : buffer_3_startCell;
  wire [7:0]  _shifted_T_10_endCell = deqPtr[1] ? buffer_1_endCell : buffer_3_endCell;
  wire [7:0]  _shifted_T_10_unreachableCell =
    deqPtr[1] ? buffer_1_unreachableCell : buffer_3_unreachableCell;
  wire        _shifted_T_10_initAsConstStride =
    deqPtr[1] ? buffer_1_initAsConstStride : buffer_3_initAsConstStride;
  wire [5:0]  _shifted_T_10_bytesPerSegment =
    deqPtr[1] ? buffer_1_bytesPerSegment : buffer_3_bytesPerSegment;
  wire        matches_isTargetSlot = enqPtr == 2'h0;
  wire        matches_0 = (|io_enqValid) & matches_isTargetSlot;
  wire        matches_1 = (|(io_enqValid[2:1])) & (&enqPtr);
  wire        matches_isTargetSlot_2 = enqPtr == 2'h2;
  wire        _matches_T_28 = io_enqValid > 3'h2;
  wire        matches_2 = _matches_T_28 & matches_isTargetSlot_2;
  wire        matches_isTargetSlot_3 = enqPtr == 2'h1;
  wire        matches_3 = io_enqValid[2] & matches_isTargetSlot_3;
  wire        matches_1_0 = (|io_enqValid) & matches_isTargetSlot_3;
  wire        matches_1_1 = (|(io_enqValid[2:1])) & matches_isTargetSlot;
  wire        matches_1_2 = _matches_T_28 & (&enqPtr);
  wire        matches_1_3 = io_enqValid[2] & matches_isTargetSlot_2;
  wire        matches_2_0 = (|io_enqValid) & matches_isTargetSlot_2;
  wire        matches_2_1 = (|(io_enqValid[2:1])) & matches_isTargetSlot_3;
  wire        matches_2_2 = _matches_T_28 & matches_isTargetSlot;
  wire        matches_2_3 = io_enqValid[2] & (&enqPtr);
  wire        matches_3_0 = (|io_enqValid) & (&enqPtr);
  wire        matches_3_1 = (|(io_enqValid[2:1])) & matches_isTargetSlot_2;
  wire        matches_3_2 = _matches_T_28 & matches_isTargetSlot_3;
  wire        matches_3_3 = io_enqValid[2] & matches_isTargetSlot;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      buffer_0_store <= 1'h0;
      buffer_0_rd <= 5'h0;
      buffer_0_op <= 5'h0;
      buffer_0_pc <= 32'h0;
      buffer_0_addr <= 32'h0;
      buffer_0_data <= 32'h0;
      buffer_0_elemWidth <= 3'h0;
      buffer_0_sew <= 3'h0;
      buffer_0_emul_data <= 3'h0;
      buffer_0_emul_data_orig <= 3'h0;
      buffer_0_nfields <= 3'h0;
      buffer_0_strict <= 1'h0;
      buffer_0_vl <= 8'h0;
      buffer_0_vstart <= 7'h0;
      buffer_0_masked <= 1'h0;
      buffer_0_faultOnlyFirst <= 1'h0;
      buffer_0_startCell <= 8'h0;
      buffer_0_endCell <= 8'h0;
      buffer_0_unreachableCell <= 8'h0;
      buffer_0_initAsConstStride <= 1'h0;
      buffer_0_bytesPerSegment <= 6'h0;
      buffer_1_store <= 1'h0;
      buffer_1_rd <= 5'h0;
      buffer_1_op <= 5'h0;
      buffer_1_pc <= 32'h0;
      buffer_1_addr <= 32'h0;
      buffer_1_data <= 32'h0;
      buffer_1_elemWidth <= 3'h0;
      buffer_1_sew <= 3'h0;
      buffer_1_emul_data <= 3'h0;
      buffer_1_emul_data_orig <= 3'h0;
      buffer_1_nfields <= 3'h0;
      buffer_1_strict <= 1'h0;
      buffer_1_vl <= 8'h0;
      buffer_1_vstart <= 7'h0;
      buffer_1_masked <= 1'h0;
      buffer_1_faultOnlyFirst <= 1'h0;
      buffer_1_startCell <= 8'h0;
      buffer_1_endCell <= 8'h0;
      buffer_1_unreachableCell <= 8'h0;
      buffer_1_initAsConstStride <= 1'h0;
      buffer_1_bytesPerSegment <= 6'h0;
      buffer_2_store <= 1'h0;
      buffer_2_rd <= 5'h0;
      buffer_2_op <= 5'h0;
      buffer_2_pc <= 32'h0;
      buffer_2_addr <= 32'h0;
      buffer_2_data <= 32'h0;
      buffer_2_elemWidth <= 3'h0;
      buffer_2_sew <= 3'h0;
      buffer_2_emul_data <= 3'h0;
      buffer_2_emul_data_orig <= 3'h0;
      buffer_2_nfields <= 3'h0;
      buffer_2_strict <= 1'h0;
      buffer_2_vl <= 8'h0;
      buffer_2_vstart <= 7'h0;
      buffer_2_masked <= 1'h0;
      buffer_2_faultOnlyFirst <= 1'h0;
      buffer_2_startCell <= 8'h0;
      buffer_2_endCell <= 8'h0;
      buffer_2_unreachableCell <= 8'h0;
      buffer_2_initAsConstStride <= 1'h0;
      buffer_2_bytesPerSegment <= 6'h0;
      buffer_3_store <= 1'h0;
      buffer_3_rd <= 5'h0;
      buffer_3_op <= 5'h0;
      buffer_3_pc <= 32'h0;
      buffer_3_addr <= 32'h0;
      buffer_3_data <= 32'h0;
      buffer_3_elemWidth <= 3'h0;
      buffer_3_sew <= 3'h0;
      buffer_3_emul_data <= 3'h0;
      buffer_3_emul_data_orig <= 3'h0;
      buffer_3_nfields <= 3'h0;
      buffer_3_strict <= 1'h0;
      buffer_3_vl <= 8'h0;
      buffer_3_vstart <= 7'h0;
      buffer_3_masked <= 1'h0;
      buffer_3_faultOnlyFirst <= 1'h0;
      buffer_3_startCell <= 8'h0;
      buffer_3_endCell <= 8'h0;
      buffer_3_unreachableCell <= 8'h0;
      buffer_3_initAsConstStride <= 1'h0;
      buffer_3_bytesPerSegment <= 6'h0;
      enqPtr <= 2'h0;
      deqPtr <= 2'h0;
      nEnqueued <= 3'h0;
    end
    else begin
      if (|{matches_3, matches_2, matches_1, matches_0}) begin
        buffer_0_store <=
          matches_0 & io_enqData_0_store | matches_1 & io_enqData_1_store | matches_2
          & io_enqData_2_store | matches_3 & io_enqData_3_store;
        buffer_0_rd <=
          (matches_0 ? io_enqData_0_rd : 5'h0) | (matches_1 ? io_enqData_1_rd : 5'h0)
          | (matches_2 ? io_enqData_2_rd : 5'h0) | (matches_3 ? io_enqData_3_rd : 5'h0);
        buffer_0_op <=
          (matches_0 ? io_enqData_0_op : 5'h0) | (matches_1 ? io_enqData_1_op : 5'h0)
          | (matches_2 ? io_enqData_2_op : 5'h0) | (matches_3 ? io_enqData_3_op : 5'h0);
        buffer_0_pc <=
          (matches_0 ? io_enqData_0_pc : 32'h0) | (matches_1 ? io_enqData_1_pc : 32'h0)
          | (matches_2 ? io_enqData_2_pc : 32'h0) | (matches_3 ? io_enqData_3_pc : 32'h0);
        buffer_0_addr <=
          (matches_0 ? io_enqData_0_addr : 32'h0)
          | (matches_1 ? io_enqData_1_addr : 32'h0)
          | (matches_2 ? io_enqData_2_addr : 32'h0)
          | (matches_3 ? io_enqData_3_addr : 32'h0);
        buffer_0_data <=
          (matches_0 ? io_enqData_0_data : 32'h0)
          | (matches_1 ? io_enqData_1_data : 32'h0)
          | (matches_2 ? io_enqData_2_data : 32'h0)
          | (matches_3 ? io_enqData_3_data : 32'h0);
        buffer_0_elemWidth <=
          (matches_0 ? io_enqData_0_elemWidth : 3'h0)
          | (matches_1 ? io_enqData_1_elemWidth : 3'h0)
          | (matches_2 ? io_enqData_2_elemWidth : 3'h0)
          | (matches_3 ? io_enqData_3_elemWidth : 3'h0);
        buffer_0_sew <=
          (matches_0 ? io_enqData_0_sew : 3'h0) | (matches_1 ? io_enqData_1_sew : 3'h0)
          | (matches_2 ? io_enqData_2_sew : 3'h0) | (matches_3 ? io_enqData_3_sew : 3'h0);
        buffer_0_emul_data <=
          (matches_0 ? io_enqData_0_emul_data : 3'h0)
          | (matches_1 ? io_enqData_1_emul_data : 3'h0)
          | (matches_2 ? io_enqData_2_emul_data : 3'h0)
          | (matches_3 ? io_enqData_3_emul_data : 3'h0);
        buffer_0_emul_data_orig <=
          (matches_0 ? io_enqData_0_emul_data_orig : 3'h0)
          | (matches_1 ? io_enqData_1_emul_data_orig : 3'h0)
          | (matches_2 ? io_enqData_2_emul_data_orig : 3'h0)
          | (matches_3 ? io_enqData_3_emul_data_orig : 3'h0);
        buffer_0_nfields <=
          (matches_0 ? io_enqData_0_nfields : 3'h0)
          | (matches_1 ? io_enqData_1_nfields : 3'h0)
          | (matches_2 ? io_enqData_2_nfields : 3'h0)
          | (matches_3 ? io_enqData_3_nfields : 3'h0);
        buffer_0_strict <=
          matches_0 & io_enqData_0_strict | matches_1 & io_enqData_1_strict | matches_2
          & io_enqData_2_strict | matches_3 & io_enqData_3_strict;
        buffer_0_vl <=
          (matches_0 ? io_enqData_0_vl : 8'h0) | (matches_1 ? io_enqData_1_vl : 8'h0)
          | (matches_2 ? io_enqData_2_vl : 8'h0) | (matches_3 ? io_enqData_3_vl : 8'h0);
        buffer_0_vstart <=
          (matches_0 ? io_enqData_0_vstart : 7'h0)
          | (matches_1 ? io_enqData_1_vstart : 7'h0)
          | (matches_2 ? io_enqData_2_vstart : 7'h0)
          | (matches_3 ? io_enqData_3_vstart : 7'h0);
        buffer_0_masked <=
          matches_0 & io_enqData_0_masked | matches_1 & io_enqData_1_masked | matches_2
          & io_enqData_2_masked | matches_3 & io_enqData_3_masked;
        buffer_0_faultOnlyFirst <=
          matches_0 & io_enqData_0_faultOnlyFirst | matches_1
          & io_enqData_1_faultOnlyFirst | matches_2 & io_enqData_2_faultOnlyFirst
          | matches_3 & io_enqData_3_faultOnlyFirst;
        buffer_0_startCell <=
          (matches_0 ? io_enqData_0_startCell : 8'h0)
          | (matches_1 ? io_enqData_1_startCell : 8'h0)
          | (matches_2 ? io_enqData_2_startCell : 8'h0)
          | (matches_3 ? io_enqData_3_startCell : 8'h0);
        buffer_0_endCell <=
          (matches_0 ? io_enqData_0_endCell : 8'h0)
          | (matches_1 ? io_enqData_1_endCell : 8'h0)
          | (matches_2 ? io_enqData_2_endCell : 8'h0)
          | (matches_3 ? io_enqData_3_endCell : 8'h0);
        buffer_0_unreachableCell <=
          (matches_0 ? io_enqData_0_unreachableCell : 8'h0)
          | (matches_1 ? io_enqData_1_unreachableCell : 8'h0)
          | (matches_2 ? io_enqData_2_unreachableCell : 8'h0)
          | (matches_3 ? io_enqData_3_unreachableCell : 8'h0);
        buffer_0_initAsConstStride <=
          matches_0 & io_enqData_0_initAsConstStride | matches_1
          & io_enqData_1_initAsConstStride | matches_2 & io_enqData_2_initAsConstStride
          | matches_3 & io_enqData_3_initAsConstStride;
        buffer_0_bytesPerSegment <=
          (matches_0 ? io_enqData_0_bytesPerSegment : 6'h0)
          | (matches_1 ? io_enqData_1_bytesPerSegment : 6'h0)
          | (matches_2 ? io_enqData_2_bytesPerSegment : 6'h0)
          | (matches_3 ? io_enqData_3_bytesPerSegment : 6'h0);
      end
      if (|{matches_1_3, matches_1_2, matches_1_1, matches_1_0}) begin
        buffer_1_store <=
          matches_1_0 & io_enqData_0_store | matches_1_1 & io_enqData_1_store
          | matches_1_2 & io_enqData_2_store | matches_1_3 & io_enqData_3_store;
        buffer_1_rd <=
          (matches_1_0 ? io_enqData_0_rd : 5'h0) | (matches_1_1 ? io_enqData_1_rd : 5'h0)
          | (matches_1_2 ? io_enqData_2_rd : 5'h0)
          | (matches_1_3 ? io_enqData_3_rd : 5'h0);
        buffer_1_op <=
          (matches_1_0 ? io_enqData_0_op : 5'h0) | (matches_1_1 ? io_enqData_1_op : 5'h0)
          | (matches_1_2 ? io_enqData_2_op : 5'h0)
          | (matches_1_3 ? io_enqData_3_op : 5'h0);
        buffer_1_pc <=
          (matches_1_0 ? io_enqData_0_pc : 32'h0)
          | (matches_1_1 ? io_enqData_1_pc : 32'h0)
          | (matches_1_2 ? io_enqData_2_pc : 32'h0)
          | (matches_1_3 ? io_enqData_3_pc : 32'h0);
        buffer_1_addr <=
          (matches_1_0 ? io_enqData_0_addr : 32'h0)
          | (matches_1_1 ? io_enqData_1_addr : 32'h0)
          | (matches_1_2 ? io_enqData_2_addr : 32'h0)
          | (matches_1_3 ? io_enqData_3_addr : 32'h0);
        buffer_1_data <=
          (matches_1_0 ? io_enqData_0_data : 32'h0)
          | (matches_1_1 ? io_enqData_1_data : 32'h0)
          | (matches_1_2 ? io_enqData_2_data : 32'h0)
          | (matches_1_3 ? io_enqData_3_data : 32'h0);
        buffer_1_elemWidth <=
          (matches_1_0 ? io_enqData_0_elemWidth : 3'h0)
          | (matches_1_1 ? io_enqData_1_elemWidth : 3'h0)
          | (matches_1_2 ? io_enqData_2_elemWidth : 3'h0)
          | (matches_1_3 ? io_enqData_3_elemWidth : 3'h0);
        buffer_1_sew <=
          (matches_1_0 ? io_enqData_0_sew : 3'h0)
          | (matches_1_1 ? io_enqData_1_sew : 3'h0)
          | (matches_1_2 ? io_enqData_2_sew : 3'h0)
          | (matches_1_3 ? io_enqData_3_sew : 3'h0);
        buffer_1_emul_data <=
          (matches_1_0 ? io_enqData_0_emul_data : 3'h0)
          | (matches_1_1 ? io_enqData_1_emul_data : 3'h0)
          | (matches_1_2 ? io_enqData_2_emul_data : 3'h0)
          | (matches_1_3 ? io_enqData_3_emul_data : 3'h0);
        buffer_1_emul_data_orig <=
          (matches_1_0 ? io_enqData_0_emul_data_orig : 3'h0)
          | (matches_1_1 ? io_enqData_1_emul_data_orig : 3'h0)
          | (matches_1_2 ? io_enqData_2_emul_data_orig : 3'h0)
          | (matches_1_3 ? io_enqData_3_emul_data_orig : 3'h0);
        buffer_1_nfields <=
          (matches_1_0 ? io_enqData_0_nfields : 3'h0)
          | (matches_1_1 ? io_enqData_1_nfields : 3'h0)
          | (matches_1_2 ? io_enqData_2_nfields : 3'h0)
          | (matches_1_3 ? io_enqData_3_nfields : 3'h0);
        buffer_1_strict <=
          matches_1_0 & io_enqData_0_strict | matches_1_1 & io_enqData_1_strict
          | matches_1_2 & io_enqData_2_strict | matches_1_3 & io_enqData_3_strict;
        buffer_1_vl <=
          (matches_1_0 ? io_enqData_0_vl : 8'h0) | (matches_1_1 ? io_enqData_1_vl : 8'h0)
          | (matches_1_2 ? io_enqData_2_vl : 8'h0)
          | (matches_1_3 ? io_enqData_3_vl : 8'h0);
        buffer_1_vstart <=
          (matches_1_0 ? io_enqData_0_vstart : 7'h0)
          | (matches_1_1 ? io_enqData_1_vstart : 7'h0)
          | (matches_1_2 ? io_enqData_2_vstart : 7'h0)
          | (matches_1_3 ? io_enqData_3_vstart : 7'h0);
        buffer_1_masked <=
          matches_1_0 & io_enqData_0_masked | matches_1_1 & io_enqData_1_masked
          | matches_1_2 & io_enqData_2_masked | matches_1_3 & io_enqData_3_masked;
        buffer_1_faultOnlyFirst <=
          matches_1_0 & io_enqData_0_faultOnlyFirst | matches_1_1
          & io_enqData_1_faultOnlyFirst | matches_1_2 & io_enqData_2_faultOnlyFirst
          | matches_1_3 & io_enqData_3_faultOnlyFirst;
        buffer_1_startCell <=
          (matches_1_0 ? io_enqData_0_startCell : 8'h0)
          | (matches_1_1 ? io_enqData_1_startCell : 8'h0)
          | (matches_1_2 ? io_enqData_2_startCell : 8'h0)
          | (matches_1_3 ? io_enqData_3_startCell : 8'h0);
        buffer_1_endCell <=
          (matches_1_0 ? io_enqData_0_endCell : 8'h0)
          | (matches_1_1 ? io_enqData_1_endCell : 8'h0)
          | (matches_1_2 ? io_enqData_2_endCell : 8'h0)
          | (matches_1_3 ? io_enqData_3_endCell : 8'h0);
        buffer_1_unreachableCell <=
          (matches_1_0 ? io_enqData_0_unreachableCell : 8'h0)
          | (matches_1_1 ? io_enqData_1_unreachableCell : 8'h0)
          | (matches_1_2 ? io_enqData_2_unreachableCell : 8'h0)
          | (matches_1_3 ? io_enqData_3_unreachableCell : 8'h0);
        buffer_1_initAsConstStride <=
          matches_1_0 & io_enqData_0_initAsConstStride | matches_1_1
          & io_enqData_1_initAsConstStride | matches_1_2 & io_enqData_2_initAsConstStride
          | matches_1_3 & io_enqData_3_initAsConstStride;
        buffer_1_bytesPerSegment <=
          (matches_1_0 ? io_enqData_0_bytesPerSegment : 6'h0)
          | (matches_1_1 ? io_enqData_1_bytesPerSegment : 6'h0)
          | (matches_1_2 ? io_enqData_2_bytesPerSegment : 6'h0)
          | (matches_1_3 ? io_enqData_3_bytesPerSegment : 6'h0);
      end
      if (|{matches_2_3, matches_2_2, matches_2_1, matches_2_0}) begin
        buffer_2_store <=
          matches_2_0 & io_enqData_0_store | matches_2_1 & io_enqData_1_store
          | matches_2_2 & io_enqData_2_store | matches_2_3 & io_enqData_3_store;
        buffer_2_rd <=
          (matches_2_0 ? io_enqData_0_rd : 5'h0) | (matches_2_1 ? io_enqData_1_rd : 5'h0)
          | (matches_2_2 ? io_enqData_2_rd : 5'h0)
          | (matches_2_3 ? io_enqData_3_rd : 5'h0);
        buffer_2_op <=
          (matches_2_0 ? io_enqData_0_op : 5'h0) | (matches_2_1 ? io_enqData_1_op : 5'h0)
          | (matches_2_2 ? io_enqData_2_op : 5'h0)
          | (matches_2_3 ? io_enqData_3_op : 5'h0);
        buffer_2_pc <=
          (matches_2_0 ? io_enqData_0_pc : 32'h0)
          | (matches_2_1 ? io_enqData_1_pc : 32'h0)
          | (matches_2_2 ? io_enqData_2_pc : 32'h0)
          | (matches_2_3 ? io_enqData_3_pc : 32'h0);
        buffer_2_addr <=
          (matches_2_0 ? io_enqData_0_addr : 32'h0)
          | (matches_2_1 ? io_enqData_1_addr : 32'h0)
          | (matches_2_2 ? io_enqData_2_addr : 32'h0)
          | (matches_2_3 ? io_enqData_3_addr : 32'h0);
        buffer_2_data <=
          (matches_2_0 ? io_enqData_0_data : 32'h0)
          | (matches_2_1 ? io_enqData_1_data : 32'h0)
          | (matches_2_2 ? io_enqData_2_data : 32'h0)
          | (matches_2_3 ? io_enqData_3_data : 32'h0);
        buffer_2_elemWidth <=
          (matches_2_0 ? io_enqData_0_elemWidth : 3'h0)
          | (matches_2_1 ? io_enqData_1_elemWidth : 3'h0)
          | (matches_2_2 ? io_enqData_2_elemWidth : 3'h0)
          | (matches_2_3 ? io_enqData_3_elemWidth : 3'h0);
        buffer_2_sew <=
          (matches_2_0 ? io_enqData_0_sew : 3'h0)
          | (matches_2_1 ? io_enqData_1_sew : 3'h0)
          | (matches_2_2 ? io_enqData_2_sew : 3'h0)
          | (matches_2_3 ? io_enqData_3_sew : 3'h0);
        buffer_2_emul_data <=
          (matches_2_0 ? io_enqData_0_emul_data : 3'h0)
          | (matches_2_1 ? io_enqData_1_emul_data : 3'h0)
          | (matches_2_2 ? io_enqData_2_emul_data : 3'h0)
          | (matches_2_3 ? io_enqData_3_emul_data : 3'h0);
        buffer_2_emul_data_orig <=
          (matches_2_0 ? io_enqData_0_emul_data_orig : 3'h0)
          | (matches_2_1 ? io_enqData_1_emul_data_orig : 3'h0)
          | (matches_2_2 ? io_enqData_2_emul_data_orig : 3'h0)
          | (matches_2_3 ? io_enqData_3_emul_data_orig : 3'h0);
        buffer_2_nfields <=
          (matches_2_0 ? io_enqData_0_nfields : 3'h0)
          | (matches_2_1 ? io_enqData_1_nfields : 3'h0)
          | (matches_2_2 ? io_enqData_2_nfields : 3'h0)
          | (matches_2_3 ? io_enqData_3_nfields : 3'h0);
        buffer_2_strict <=
          matches_2_0 & io_enqData_0_strict | matches_2_1 & io_enqData_1_strict
          | matches_2_2 & io_enqData_2_strict | matches_2_3 & io_enqData_3_strict;
        buffer_2_vl <=
          (matches_2_0 ? io_enqData_0_vl : 8'h0) | (matches_2_1 ? io_enqData_1_vl : 8'h0)
          | (matches_2_2 ? io_enqData_2_vl : 8'h0)
          | (matches_2_3 ? io_enqData_3_vl : 8'h0);
        buffer_2_vstart <=
          (matches_2_0 ? io_enqData_0_vstart : 7'h0)
          | (matches_2_1 ? io_enqData_1_vstart : 7'h0)
          | (matches_2_2 ? io_enqData_2_vstart : 7'h0)
          | (matches_2_3 ? io_enqData_3_vstart : 7'h0);
        buffer_2_masked <=
          matches_2_0 & io_enqData_0_masked | matches_2_1 & io_enqData_1_masked
          | matches_2_2 & io_enqData_2_masked | matches_2_3 & io_enqData_3_masked;
        buffer_2_faultOnlyFirst <=
          matches_2_0 & io_enqData_0_faultOnlyFirst | matches_2_1
          & io_enqData_1_faultOnlyFirst | matches_2_2 & io_enqData_2_faultOnlyFirst
          | matches_2_3 & io_enqData_3_faultOnlyFirst;
        buffer_2_startCell <=
          (matches_2_0 ? io_enqData_0_startCell : 8'h0)
          | (matches_2_1 ? io_enqData_1_startCell : 8'h0)
          | (matches_2_2 ? io_enqData_2_startCell : 8'h0)
          | (matches_2_3 ? io_enqData_3_startCell : 8'h0);
        buffer_2_endCell <=
          (matches_2_0 ? io_enqData_0_endCell : 8'h0)
          | (matches_2_1 ? io_enqData_1_endCell : 8'h0)
          | (matches_2_2 ? io_enqData_2_endCell : 8'h0)
          | (matches_2_3 ? io_enqData_3_endCell : 8'h0);
        buffer_2_unreachableCell <=
          (matches_2_0 ? io_enqData_0_unreachableCell : 8'h0)
          | (matches_2_1 ? io_enqData_1_unreachableCell : 8'h0)
          | (matches_2_2 ? io_enqData_2_unreachableCell : 8'h0)
          | (matches_2_3 ? io_enqData_3_unreachableCell : 8'h0);
        buffer_2_initAsConstStride <=
          matches_2_0 & io_enqData_0_initAsConstStride | matches_2_1
          & io_enqData_1_initAsConstStride | matches_2_2 & io_enqData_2_initAsConstStride
          | matches_2_3 & io_enqData_3_initAsConstStride;
        buffer_2_bytesPerSegment <=
          (matches_2_0 ? io_enqData_0_bytesPerSegment : 6'h0)
          | (matches_2_1 ? io_enqData_1_bytesPerSegment : 6'h0)
          | (matches_2_2 ? io_enqData_2_bytesPerSegment : 6'h0)
          | (matches_2_3 ? io_enqData_3_bytesPerSegment : 6'h0);
      end
      if (|{matches_3_3, matches_3_2, matches_3_1, matches_3_0}) begin
        buffer_3_store <=
          matches_3_0 & io_enqData_0_store | matches_3_1 & io_enqData_1_store
          | matches_3_2 & io_enqData_2_store | matches_3_3 & io_enqData_3_store;
        buffer_3_rd <=
          (matches_3_0 ? io_enqData_0_rd : 5'h0) | (matches_3_1 ? io_enqData_1_rd : 5'h0)
          | (matches_3_2 ? io_enqData_2_rd : 5'h0)
          | (matches_3_3 ? io_enqData_3_rd : 5'h0);
        buffer_3_op <=
          (matches_3_0 ? io_enqData_0_op : 5'h0) | (matches_3_1 ? io_enqData_1_op : 5'h0)
          | (matches_3_2 ? io_enqData_2_op : 5'h0)
          | (matches_3_3 ? io_enqData_3_op : 5'h0);
        buffer_3_pc <=
          (matches_3_0 ? io_enqData_0_pc : 32'h0)
          | (matches_3_1 ? io_enqData_1_pc : 32'h0)
          | (matches_3_2 ? io_enqData_2_pc : 32'h0)
          | (matches_3_3 ? io_enqData_3_pc : 32'h0);
        buffer_3_addr <=
          (matches_3_0 ? io_enqData_0_addr : 32'h0)
          | (matches_3_1 ? io_enqData_1_addr : 32'h0)
          | (matches_3_2 ? io_enqData_2_addr : 32'h0)
          | (matches_3_3 ? io_enqData_3_addr : 32'h0);
        buffer_3_data <=
          (matches_3_0 ? io_enqData_0_data : 32'h0)
          | (matches_3_1 ? io_enqData_1_data : 32'h0)
          | (matches_3_2 ? io_enqData_2_data : 32'h0)
          | (matches_3_3 ? io_enqData_3_data : 32'h0);
        buffer_3_elemWidth <=
          (matches_3_0 ? io_enqData_0_elemWidth : 3'h0)
          | (matches_3_1 ? io_enqData_1_elemWidth : 3'h0)
          | (matches_3_2 ? io_enqData_2_elemWidth : 3'h0)
          | (matches_3_3 ? io_enqData_3_elemWidth : 3'h0);
        buffer_3_sew <=
          (matches_3_0 ? io_enqData_0_sew : 3'h0)
          | (matches_3_1 ? io_enqData_1_sew : 3'h0)
          | (matches_3_2 ? io_enqData_2_sew : 3'h0)
          | (matches_3_3 ? io_enqData_3_sew : 3'h0);
        buffer_3_emul_data <=
          (matches_3_0 ? io_enqData_0_emul_data : 3'h0)
          | (matches_3_1 ? io_enqData_1_emul_data : 3'h0)
          | (matches_3_2 ? io_enqData_2_emul_data : 3'h0)
          | (matches_3_3 ? io_enqData_3_emul_data : 3'h0);
        buffer_3_emul_data_orig <=
          (matches_3_0 ? io_enqData_0_emul_data_orig : 3'h0)
          | (matches_3_1 ? io_enqData_1_emul_data_orig : 3'h0)
          | (matches_3_2 ? io_enqData_2_emul_data_orig : 3'h0)
          | (matches_3_3 ? io_enqData_3_emul_data_orig : 3'h0);
        buffer_3_nfields <=
          (matches_3_0 ? io_enqData_0_nfields : 3'h0)
          | (matches_3_1 ? io_enqData_1_nfields : 3'h0)
          | (matches_3_2 ? io_enqData_2_nfields : 3'h0)
          | (matches_3_3 ? io_enqData_3_nfields : 3'h0);
        buffer_3_strict <=
          matches_3_0 & io_enqData_0_strict | matches_3_1 & io_enqData_1_strict
          | matches_3_2 & io_enqData_2_strict | matches_3_3 & io_enqData_3_strict;
        buffer_3_vl <=
          (matches_3_0 ? io_enqData_0_vl : 8'h0) | (matches_3_1 ? io_enqData_1_vl : 8'h0)
          | (matches_3_2 ? io_enqData_2_vl : 8'h0)
          | (matches_3_3 ? io_enqData_3_vl : 8'h0);
        buffer_3_vstart <=
          (matches_3_0 ? io_enqData_0_vstart : 7'h0)
          | (matches_3_1 ? io_enqData_1_vstart : 7'h0)
          | (matches_3_2 ? io_enqData_2_vstart : 7'h0)
          | (matches_3_3 ? io_enqData_3_vstart : 7'h0);
        buffer_3_masked <=
          matches_3_0 & io_enqData_0_masked | matches_3_1 & io_enqData_1_masked
          | matches_3_2 & io_enqData_2_masked | matches_3_3 & io_enqData_3_masked;
        buffer_3_faultOnlyFirst <=
          matches_3_0 & io_enqData_0_faultOnlyFirst | matches_3_1
          & io_enqData_1_faultOnlyFirst | matches_3_2 & io_enqData_2_faultOnlyFirst
          | matches_3_3 & io_enqData_3_faultOnlyFirst;
        buffer_3_startCell <=
          (matches_3_0 ? io_enqData_0_startCell : 8'h0)
          | (matches_3_1 ? io_enqData_1_startCell : 8'h0)
          | (matches_3_2 ? io_enqData_2_startCell : 8'h0)
          | (matches_3_3 ? io_enqData_3_startCell : 8'h0);
        buffer_3_endCell <=
          (matches_3_0 ? io_enqData_0_endCell : 8'h0)
          | (matches_3_1 ? io_enqData_1_endCell : 8'h0)
          | (matches_3_2 ? io_enqData_2_endCell : 8'h0)
          | (matches_3_3 ? io_enqData_3_endCell : 8'h0);
        buffer_3_unreachableCell <=
          (matches_3_0 ? io_enqData_0_unreachableCell : 8'h0)
          | (matches_3_1 ? io_enqData_1_unreachableCell : 8'h0)
          | (matches_3_2 ? io_enqData_2_unreachableCell : 8'h0)
          | (matches_3_3 ? io_enqData_3_unreachableCell : 8'h0);
        buffer_3_initAsConstStride <=
          matches_3_0 & io_enqData_0_initAsConstStride | matches_3_1
          & io_enqData_1_initAsConstStride | matches_3_2 & io_enqData_2_initAsConstStride
          | matches_3_3 & io_enqData_3_initAsConstStride;
        buffer_3_bytesPerSegment <=
          (matches_3_0 ? io_enqData_0_bytesPerSegment : 6'h0)
          | (matches_3_1 ? io_enqData_1_bytesPerSegment : 6'h0)
          | (matches_3_2 ? io_enqData_2_bytesPerSegment : 6'h0)
          | (matches_3_3 ? io_enqData_3_bytesPerSegment : 6'h0);
      end
      enqPtr <= io_flush ? 2'h0 : enqPtr + io_enqValid[1:0];
      deqPtr <= io_flush ? 2'h0 : deqPtr + io_deqReady[1:0];
      nEnqueued <= io_flush ? 3'h0 : nEnqueued + io_enqValid - io_deqReady;
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  assign io_nEnqueued = nEnqueued;
  assign io_nSpace = 3'h4 - nEnqueued;
  assign io_dataOut_0_store =
    deqPtr[0] ? _shifted_T_4_store : deqPtr[1] ? buffer_2_store : buffer_0_store;
  assign io_dataOut_0_rd =
    deqPtr[0] ? _shifted_T_4_rd : deqPtr[1] ? buffer_2_rd : buffer_0_rd;
  assign io_dataOut_0_op =
    deqPtr[0] ? _shifted_T_4_op : deqPtr[1] ? buffer_2_op : buffer_0_op;
  assign io_dataOut_0_pc =
    deqPtr[0] ? _shifted_T_4_pc : deqPtr[1] ? buffer_2_pc : buffer_0_pc;
  assign io_dataOut_0_addr =
    deqPtr[0] ? _shifted_T_4_addr : deqPtr[1] ? buffer_2_addr : buffer_0_addr;
  assign io_dataOut_0_data =
    deqPtr[0] ? _shifted_T_4_data : deqPtr[1] ? buffer_2_data : buffer_0_data;
  assign io_dataOut_0_elemWidth =
    deqPtr[0]
      ? _shifted_T_4_elemWidth
      : deqPtr[1] ? buffer_2_elemWidth : buffer_0_elemWidth;
  assign io_dataOut_0_sew =
    deqPtr[0] ? _shifted_T_4_sew : deqPtr[1] ? buffer_2_sew : buffer_0_sew;
  assign io_dataOut_0_emul_data =
    deqPtr[0]
      ? _shifted_T_4_emul_data
      : deqPtr[1] ? buffer_2_emul_data : buffer_0_emul_data;
  assign io_dataOut_0_emul_data_orig =
    deqPtr[0]
      ? _shifted_T_4_emul_data_orig
      : deqPtr[1] ? buffer_2_emul_data_orig : buffer_0_emul_data_orig;
  assign io_dataOut_0_nfields =
    deqPtr[0] ? _shifted_T_4_nfields : deqPtr[1] ? buffer_2_nfields : buffer_0_nfields;
  assign io_dataOut_0_strict =
    deqPtr[0] ? _shifted_T_4_strict : deqPtr[1] ? buffer_2_strict : buffer_0_strict;
  assign io_dataOut_0_vl =
    deqPtr[0] ? _shifted_T_4_vl : deqPtr[1] ? buffer_2_vl : buffer_0_vl;
  assign io_dataOut_0_vstart =
    deqPtr[0] ? _shifted_T_4_vstart : deqPtr[1] ? buffer_2_vstart : buffer_0_vstart;
  assign io_dataOut_0_masked =
    deqPtr[0] ? _shifted_T_4_masked : deqPtr[1] ? buffer_2_masked : buffer_0_masked;
  assign io_dataOut_0_faultOnlyFirst =
    deqPtr[0]
      ? _shifted_T_4_faultOnlyFirst
      : deqPtr[1] ? buffer_2_faultOnlyFirst : buffer_0_faultOnlyFirst;
  assign io_dataOut_0_startCell =
    deqPtr[0]
      ? _shifted_T_4_startCell
      : deqPtr[1] ? buffer_2_startCell : buffer_0_startCell;
  assign io_dataOut_0_endCell =
    deqPtr[0] ? _shifted_T_4_endCell : deqPtr[1] ? buffer_2_endCell : buffer_0_endCell;
  assign io_dataOut_0_unreachableCell =
    deqPtr[0]
      ? _shifted_T_4_unreachableCell
      : deqPtr[1] ? buffer_2_unreachableCell : buffer_0_unreachableCell;
  assign io_dataOut_0_initAsConstStride =
    deqPtr[0]
      ? _shifted_T_4_initAsConstStride
      : deqPtr[1] ? buffer_2_initAsConstStride : buffer_0_initAsConstStride;
  assign io_dataOut_0_bytesPerSegment =
    deqPtr[0]
      ? _shifted_T_4_bytesPerSegment
      : deqPtr[1] ? buffer_2_bytesPerSegment : buffer_0_bytesPerSegment;
  assign io_dataOut_1_store = deqPtr[0] ? _shifted_T_7_store : _shifted_T_4_store;
  assign io_dataOut_1_rd = deqPtr[0] ? _shifted_T_7_rd : _shifted_T_4_rd;
  assign io_dataOut_1_op = deqPtr[0] ? _shifted_T_7_op : _shifted_T_4_op;
  assign io_dataOut_1_pc = deqPtr[0] ? _shifted_T_7_pc : _shifted_T_4_pc;
  assign io_dataOut_1_addr = deqPtr[0] ? _shifted_T_7_addr : _shifted_T_4_addr;
  assign io_dataOut_1_data = deqPtr[0] ? _shifted_T_7_data : _shifted_T_4_data;
  assign io_dataOut_1_elemWidth =
    deqPtr[0] ? _shifted_T_7_elemWidth : _shifted_T_4_elemWidth;
  assign io_dataOut_1_sew = deqPtr[0] ? _shifted_T_7_sew : _shifted_T_4_sew;
  assign io_dataOut_1_emul_data =
    deqPtr[0] ? _shifted_T_7_emul_data : _shifted_T_4_emul_data;
  assign io_dataOut_1_emul_data_orig =
    deqPtr[0] ? _shifted_T_7_emul_data_orig : _shifted_T_4_emul_data_orig;
  assign io_dataOut_1_nfields = deqPtr[0] ? _shifted_T_7_nfields : _shifted_T_4_nfields;
  assign io_dataOut_1_strict = deqPtr[0] ? _shifted_T_7_strict : _shifted_T_4_strict;
  assign io_dataOut_1_vl = deqPtr[0] ? _shifted_T_7_vl : _shifted_T_4_vl;
  assign io_dataOut_1_vstart = deqPtr[0] ? _shifted_T_7_vstart : _shifted_T_4_vstart;
  assign io_dataOut_1_masked = deqPtr[0] ? _shifted_T_7_masked : _shifted_T_4_masked;
  assign io_dataOut_1_faultOnlyFirst =
    deqPtr[0] ? _shifted_T_7_faultOnlyFirst : _shifted_T_4_faultOnlyFirst;
  assign io_dataOut_1_startCell =
    deqPtr[0] ? _shifted_T_7_startCell : _shifted_T_4_startCell;
  assign io_dataOut_1_endCell = deqPtr[0] ? _shifted_T_7_endCell : _shifted_T_4_endCell;
  assign io_dataOut_1_unreachableCell =
    deqPtr[0] ? _shifted_T_7_unreachableCell : _shifted_T_4_unreachableCell;
  assign io_dataOut_1_initAsConstStride =
    deqPtr[0] ? _shifted_T_7_initAsConstStride : _shifted_T_4_initAsConstStride;
  assign io_dataOut_1_bytesPerSegment =
    deqPtr[0] ? _shifted_T_7_bytesPerSegment : _shifted_T_4_bytesPerSegment;
  assign io_dataOut_2_store = deqPtr[0] ? _shifted_T_10_store : _shifted_T_7_store;
  assign io_dataOut_2_rd = deqPtr[0] ? _shifted_T_10_rd : _shifted_T_7_rd;
  assign io_dataOut_2_op = deqPtr[0] ? _shifted_T_10_op : _shifted_T_7_op;
  assign io_dataOut_2_pc = deqPtr[0] ? _shifted_T_10_pc : _shifted_T_7_pc;
  assign io_dataOut_2_addr = deqPtr[0] ? _shifted_T_10_addr : _shifted_T_7_addr;
  assign io_dataOut_2_data = deqPtr[0] ? _shifted_T_10_data : _shifted_T_7_data;
  assign io_dataOut_2_elemWidth =
    deqPtr[0] ? _shifted_T_10_elemWidth : _shifted_T_7_elemWidth;
  assign io_dataOut_2_sew = deqPtr[0] ? _shifted_T_10_sew : _shifted_T_7_sew;
  assign io_dataOut_2_emul_data =
    deqPtr[0] ? _shifted_T_10_emul_data : _shifted_T_7_emul_data;
  assign io_dataOut_2_emul_data_orig =
    deqPtr[0] ? _shifted_T_10_emul_data_orig : _shifted_T_7_emul_data_orig;
  assign io_dataOut_2_nfields = deqPtr[0] ? _shifted_T_10_nfields : _shifted_T_7_nfields;
  assign io_dataOut_2_strict = deqPtr[0] ? _shifted_T_10_strict : _shifted_T_7_strict;
  assign io_dataOut_2_vl = deqPtr[0] ? _shifted_T_10_vl : _shifted_T_7_vl;
  assign io_dataOut_2_vstart = deqPtr[0] ? _shifted_T_10_vstart : _shifted_T_7_vstart;
  assign io_dataOut_2_masked = deqPtr[0] ? _shifted_T_10_masked : _shifted_T_7_masked;
  assign io_dataOut_2_faultOnlyFirst =
    deqPtr[0] ? _shifted_T_10_faultOnlyFirst : _shifted_T_7_faultOnlyFirst;
  assign io_dataOut_2_startCell =
    deqPtr[0] ? _shifted_T_10_startCell : _shifted_T_7_startCell;
  assign io_dataOut_2_endCell = deqPtr[0] ? _shifted_T_10_endCell : _shifted_T_7_endCell;
  assign io_dataOut_2_unreachableCell =
    deqPtr[0] ? _shifted_T_10_unreachableCell : _shifted_T_7_unreachableCell;
  assign io_dataOut_2_initAsConstStride =
    deqPtr[0] ? _shifted_T_10_initAsConstStride : _shifted_T_7_initAsConstStride;
  assign io_dataOut_2_bytesPerSegment =
    deqPtr[0] ? _shifted_T_10_bytesPerSegment : _shifted_T_7_bytesPerSegment;
  assign io_dataOut_3_store =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_store : buffer_0_store) : _shifted_T_10_store;
  assign io_dataOut_3_rd =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_rd : buffer_0_rd) : _shifted_T_10_rd;
  assign io_dataOut_3_op =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_op : buffer_0_op) : _shifted_T_10_op;
  assign io_dataOut_3_pc =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_pc : buffer_0_pc) : _shifted_T_10_pc;
  assign io_dataOut_3_addr =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_addr : buffer_0_addr) : _shifted_T_10_addr;
  assign io_dataOut_3_data =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_data : buffer_0_data) : _shifted_T_10_data;
  assign io_dataOut_3_elemWidth =
    deqPtr[0]
      ? (deqPtr[1] ? buffer_2_elemWidth : buffer_0_elemWidth)
      : _shifted_T_10_elemWidth;
  assign io_dataOut_3_sew =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_sew : buffer_0_sew) : _shifted_T_10_sew;
  assign io_dataOut_3_emul_data =
    deqPtr[0]
      ? (deqPtr[1] ? buffer_2_emul_data : buffer_0_emul_data)
      : _shifted_T_10_emul_data;
  assign io_dataOut_3_emul_data_orig =
    deqPtr[0]
      ? (deqPtr[1] ? buffer_2_emul_data_orig : buffer_0_emul_data_orig)
      : _shifted_T_10_emul_data_orig;
  assign io_dataOut_3_nfields =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_nfields : buffer_0_nfields) : _shifted_T_10_nfields;
  assign io_dataOut_3_strict =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_strict : buffer_0_strict) : _shifted_T_10_strict;
  assign io_dataOut_3_vl =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_vl : buffer_0_vl) : _shifted_T_10_vl;
  assign io_dataOut_3_vstart =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_vstart : buffer_0_vstart) : _shifted_T_10_vstart;
  assign io_dataOut_3_masked =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_masked : buffer_0_masked) : _shifted_T_10_masked;
  assign io_dataOut_3_faultOnlyFirst =
    deqPtr[0]
      ? (deqPtr[1] ? buffer_2_faultOnlyFirst : buffer_0_faultOnlyFirst)
      : _shifted_T_10_faultOnlyFirst;
  assign io_dataOut_3_startCell =
    deqPtr[0]
      ? (deqPtr[1] ? buffer_2_startCell : buffer_0_startCell)
      : _shifted_T_10_startCell;
  assign io_dataOut_3_endCell =
    deqPtr[0] ? (deqPtr[1] ? buffer_2_endCell : buffer_0_endCell) : _shifted_T_10_endCell;
  assign io_dataOut_3_unreachableCell =
    deqPtr[0]
      ? (deqPtr[1] ? buffer_2_unreachableCell : buffer_0_unreachableCell)
      : _shifted_T_10_unreachableCell;
  assign io_dataOut_3_initAsConstStride =
    deqPtr[0]
      ? (deqPtr[1] ? buffer_2_initAsConstStride : buffer_0_initAsConstStride)
      : _shifted_T_10_initAsConstStride;
  assign io_dataOut_3_bytesPerSegment =
    deqPtr[0]
      ? (deqPtr[1] ? buffer_2_bytesPerSegment : buffer_0_bytesPerSegment)
      : _shifted_T_10_bytesPerSegment;
endmodule
