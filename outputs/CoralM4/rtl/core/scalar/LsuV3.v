// 汇集标量、向量及矩阵访存。按请求标识关联响应，回写或报告访存异常。
// 原始实现  hdl/chisel/src/coralnpu/scalar/Lsu.scala
// 直接子实例  CircularBufferMulti_1 ×1   Aligner_171_4 ×1   LsuSuperSlot ×1
// CoralNPU M4 | LsuV3 | Chisel
module LsuV3(
  input          clock,
                 reset,
  output         io_req_0_ready,
  input          io_req_0_valid,
                 io_req_0_bits_store,
  input  [4:0]   io_req_0_bits_addr,
                 io_req_0_bits_op,
  input  [31:0]  io_req_0_bits_pc,
  input  [2:0]   io_req_0_bits_elemWidth,
                 io_req_0_bits_nfields,
  input  [4:0]   io_req_0_bits_bit24To20,
  input          io_req_0_bits_vm,
  output         io_req_1_ready,
  input          io_req_1_valid,
                 io_req_1_bits_store,
  input  [4:0]   io_req_1_bits_addr,
                 io_req_1_bits_op,
  input  [31:0]  io_req_1_bits_pc,
  input  [2:0]   io_req_1_bits_elemWidth,
                 io_req_1_bits_nfields,
  input  [4:0]   io_req_1_bits_bit24To20,
  input          io_req_1_bits_vm,
                 io_req_1_bits_vstartCleared,
  output         io_req_2_ready,
  input          io_req_2_valid,
                 io_req_2_bits_store,
  input  [4:0]   io_req_2_bits_addr,
                 io_req_2_bits_op,
  input  [31:0]  io_req_2_bits_pc,
  input  [2:0]   io_req_2_bits_elemWidth,
                 io_req_2_bits_nfields,
  input  [4:0]   io_req_2_bits_bit24To20,
  input          io_req_2_bits_vm,
                 io_req_2_bits_vstartCleared,
  output         io_req_3_ready,
  input          io_req_3_valid,
                 io_req_3_bits_store,
  input  [4:0]   io_req_3_bits_addr,
                 io_req_3_bits_op,
  input  [31:0]  io_req_3_bits_pc,
  input  [2:0]   io_req_3_bits_elemWidth,
                 io_req_3_bits_nfields,
  input  [4:0]   io_req_3_bits_bit24To20,
  input          io_req_3_bits_vm,
                 io_req_3_bits_vstartCleared,
  input  [31:0]  io_busPort_addr_0,
                 io_busPort_addr_1,
                 io_busPort_addr_2,
                 io_busPort_addr_3,
                 io_busPort_data_0,
                 io_busPort_data_1,
                 io_busPort_data_2,
                 io_busPort_data_3,
                 io_busPort_flt_data_0,
  output         io_rd_valid,
  output [4:0]   io_rd_bits_addr,
  output [31:0]  io_rd_bits_data,
  output         io_rd_flt_valid,
  output [4:0]   io_rd_flt_bits_addr,
  output [31:0]  io_rd_flt_bits_data,
  input          io_tlul_a_ready,
  output         io_tlul_a_valid,
  output [2:0]   io_tlul_a_bits_opcode,
  output [3:0]   io_tlul_a_bits_size,
  output [5:0]   io_tlul_a_bits_source,
  output [31:0]  io_tlul_a_bits_address,
  output [15:0]  io_tlul_a_bits_mask,
  output [127:0] io_tlul_a_bits_data,
  input          io_tlul_d_valid,
  input  [5:0]   io_tlul_d_bits_source,
  input  [127:0] io_tlul_d_bits_data,
  input          io_tlul_d_bits_error,
  output         io_rvv2lsu_0_ready,
  input          io_rvv2lsu_0_valid,
                 io_rvv2lsu_0_bits_idx_valid,
  input  [127:0] io_rvv2lsu_0_bits_idx_bits_data,
  input          io_rvv2lsu_0_bits_vregfile_valid,
  input  [127:0] io_rvv2lsu_0_bits_vregfile_bits_data,
  input          io_rvv2lsu_0_bits_mask_valid,
  input  [15:0]  io_rvv2lsu_0_bits_mask_bits,
  input          io_lsu2rvv_0_ready,
  output         io_lsu2rvv_0_valid,
  output [4:0]   io_lsu2rvv_0_bits_addr,
  output [127:0] io_lsu2rvv_0_bits_data,
  output         io_lsu2rvv_0_bits_last,
  output [4:0]   io_lsu2rvv_0_bits_ff_tail_index,
  input  [7:0]   io_rvvState_bits_vl,
  input  [6:0]   io_rvvState_bits_vstart,
  input  [2:0]   io_rvvState_bits_sew,
                 io_rvvState_bits_lmul,
                 io_rvvState_bits_lmul_orig,
  output         io_vme2lsu_ready,
  input          io_vme2lsu_valid,
  input  [127:0] io_vme2lsu_bits_data,
  input          io_lsu2vme_ready,
  output         io_lsu2vme_valid,
  output [127:0] io_lsu2vme_bits_data,
  output         io_flush_valid,
  output [31:0]  io_flush_pcNext,
  input          io_flush_ready,
  output         io_fault_valid,
                 io_fault_bits_write,
  output [31:0]  io_fault_bits_addr,
                 io_fault_bits_epc,
  output         io_fault_bits_vstart_valid,
  output [6:0]   io_fault_bits_vstart_bits,
  output         io_vlUpdate_valid,
  output [7:0]   io_vlUpdate_bits,
  output         io_ffLoadActive,
  output [2:0]   io_queueCapacity,
  output         io_active,
                 io_storeComplete_valid,
  output [31:0]  io_storeComplete_bits,
  input          io_pipelineFlush
);

  wire         slot_io_uop_valid;
  wire         _slot_io_uop_ready;
  wire [2:0]   _slot_io_busReq_bits_txid;
  wire [27:0]  _slot_io_busReq_bits_req_rowAddr;
  wire [3:0]   _slot_io_busReq_bits_req_offset;
  wire [4:0]   _slot_io_busReq_bits_req_size;
  wire         _slot_io_busReq_bits_req_write;
  wire         _slot_io_active;
  wire         _slot_io_fault_valid;
  wire         _slot_io_vlUpdate_valid;
  wire [7:0]   _slot_io_vlUpdate_bits;
  wire         _slot_io_ffActive;
  wire         _alignedOps_aligner_out_0_valid;
  wire [170:0] _alignedOps_aligner_out_0_bits;
  wire         _alignedOps_aligner_out_1_valid;
  wire [170:0] _alignedOps_aligner_out_1_bits;
  wire         _alignedOps_aligner_out_2_valid;
  wire [170:0] _alignedOps_aligner_out_2_bits;
  wire         _alignedOps_aligner_out_3_valid;
  wire [170:0] _alignedOps_aligner_out_3_bits;
  wire [2:0]   _rs_io_nEnqueued;
  wire [2:0]   _rs_io_nSpace;
  wire         _rs_io_dataOut_0_store;
  wire [4:0]   _rs_io_dataOut_0_rd;
  wire [4:0]   _rs_io_dataOut_0_op;
  wire [31:0]  _rs_io_dataOut_0_pc;
  wire [31:0]  _rs_io_dataOut_0_addr;
  wire [31:0]  _rs_io_dataOut_0_data;
  wire [2:0]   _rs_io_dataOut_0_elemWidth;
  wire [2:0]   _rs_io_dataOut_0_sew;
  wire [2:0]   _rs_io_dataOut_0_emul_data;
  wire [2:0]   _rs_io_dataOut_0_emul_data_orig;
  wire [2:0]   _rs_io_dataOut_0_nfields;
  wire         _rs_io_dataOut_0_strict;
  wire         _rs_io_dataOut_0_masked;
  wire         _rs_io_dataOut_0_faultOnlyFirst;
  wire [7:0]   _rs_io_dataOut_0_startCell;
  wire [7:0]   _rs_io_dataOut_0_endCell;
  wire [7:0]   _rs_io_dataOut_0_unreachableCell;
  wire         _rs_io_dataOut_0_initAsConstStride;
  wire [5:0]   _rs_io_dataOut_0_bytesPerSegment;
  reg          flushCmd_valid;
  reg  [31:0]  flushCmd_bits_pcNext;
  wire [2:0]   _validSums_T_1 = {2'h0, io_req_0_valid} + {2'h0, io_req_1_valid};
  wire         io_req_0_ready_0 = (|_rs_io_nSpace) & ~flushCmd_valid;
  wire         io_req_1_ready_0 =
    {2'h0, io_req_0_valid} < _rs_io_nSpace & ~flushCmd_valid;
  wire         io_req_2_ready_0 = _validSums_T_1 < _rs_io_nSpace & ~flushCmd_valid;
  wire         io_req_3_ready_0 =
    _validSums_T_1 + {2'h0, io_req_2_valid} < _rs_io_nSpace & ~flushCmd_valid;
  wire         _ops_uop_isScalar2B_T_3 = io_req_0_bits_op == 5'hd;
  wire [2:0]   _ops_uop_isScalar1B_T_3 =
    {io_req_0_bits_op == 5'h5, io_req_0_bits_op == 5'h3, io_req_0_bits_op == 5'h0};
  wire [3:0]   _ops_uop_isScalar2B_T_4 =
    {_ops_uop_isScalar2B_T_3,
     io_req_0_bits_op == 5'h6,
     io_req_0_bits_op == 5'h4,
     io_req_0_bits_op == 5'h1};
  wire [7:0]   ops_uop_scalarBytes =
    {5'h0,
     ~(|_ops_uop_isScalar1B_T_3) & ~(|_ops_uop_isScalar2B_T_4),
     |_ops_uop_isScalar2B_T_4,
     |_ops_uop_isScalar1B_T_3};
  wire         _ops_isTileNoop_T = io_req_0_bits_op == 5'h16;
  wire         _ops_isTileNoop_T_1 = io_req_0_bits_op == 5'h17;
  wire [1:0]   _ops_uop_isTile_T_2 = {_ops_isTileNoop_T_1, _ops_isTileNoop_T};
  wire         _ops_uop_result_faultOnlyFirst_T_1 = io_req_0_bits_op == 5'he;
  wire         _ops_uop_result_emul_data_orig_T_23 = io_req_0_bits_op == 5'hf;
  wire         _ops_uop_isIndexed_T = io_req_0_bits_op == 5'h10;
  wire         _ops_uop_isIndexed_T_1 = io_req_0_bits_op == 5'h11;
  wire         _ops_uop_result_emul_data_orig_T_24 = io_req_0_bits_op == 5'h12;
  wire         _ops_uop_result_emul_data_orig_T_25 = io_req_0_bits_op == 5'h13;
  wire         _ops_uop_isIndexed_T_2 = io_req_0_bits_op == 5'h14;
  wire         _ops_uop_isIndexed_T_3 = io_req_0_bits_op == 5'h15;
  wire [9:0]   _GEN =
    {_ops_uop_isIndexed_T_3,
     _ops_uop_isIndexed_T_2,
     _ops_uop_result_emul_data_orig_T_25,
     _ops_uop_result_emul_data_orig_T_24,
     _ops_uop_isIndexed_T_1,
     _ops_uop_isIndexed_T,
     _ops_uop_result_emul_data_orig_T_23,
     _ops_uop_result_faultOnlyFirst_T_1,
     _ops_isTileNoop_T_1,
     _ops_isTileNoop_T};
  wire [3:0]   _ops_uop_isIndexed_T_4 =
    {_ops_uop_isIndexed_T_3,
     _ops_uop_isIndexed_T_2,
     _ops_uop_isIndexed_T_1,
     _ops_uop_isIndexed_T};
  wire         ops_uop_isMask =
    io_req_0_bits_bit24To20 == 5'hb
    & (|{_ops_uop_result_emul_data_orig_T_24, _ops_uop_result_faultOnlyFirst_T_1});
  wire         ops_uop_isWholeReg =
    io_req_0_bits_bit24To20 == 5'h8
    & (|{_ops_uop_result_emul_data_orig_T_24, _ops_uop_result_faultOnlyFirst_T_1});
  wire         ops_uop_isRvvStore = io_req_0_bits_store & ~(|_ops_uop_isTile_T_2);
  wire         _ops_uop_result_emul_data_orig_T = io_req_0_bits_nfields == 3'h0;
  wire         _ops_uop_result_emul_data_orig_T_18 = io_req_0_bits_nfields == 3'h1;
  wire [2:0]   ops_uop_tileEew =
    io_req_0_bits_nfields == (3'h2)
      ? 3'h6
      : _ops_uop_result_emul_data_orig_T_18 ? 3'h5 : 3'h0;
  wire [2:0]   ops_uop_eew =
    (|_ops_uop_isTile_T_2) ? ops_uop_tileEew : io_req_0_bits_elemWidth;
  wire [1:0]   ops_uop_shift_eew =
    io_req_0_bits_elemWidth == (3'h6)
      ? 2'h2
      : io_req_0_bits_elemWidth == (3'h5)
          ? 2'h1
          : io_req_0_bits_elemWidth == (3'h2)
              ? 2'h2
              : {1'h0, io_req_0_bits_elemWidth == 3'h1};
  wire         _ops_uop_result_emul_data_orig_emul_data_T_159 =
    io_rvvState_bits_sew == 3'h0;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_153 =
    io_rvvState_bits_sew == 3'h1;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_144 =
    io_rvvState_bits_sew == 3'h2;
  wire         _ops_uop_shift_sew_T_33 = io_rvvState_bits_sew == 3'h5;
  wire         _ops_uop_shift_sew_T_35 = io_rvvState_bits_sew == 3'h6;
  wire         _ops_uop_result_emul_data_orig_emul_tile_T_2 = ops_uop_tileEew == 3'h5;
  wire         _ops_uop_result_emul_data_orig_emul_tile_T_4 = ops_uop_tileEew == 3'h6;
  wire [1:0]   ops_uop_shift_tile =
    _ops_uop_result_emul_data_orig_emul_tile_T_4
      ? 2'h2
      : _ops_uop_result_emul_data_orig_emul_tile_T_2
          ? 2'h1
          : ops_uop_tileEew == (3'h2) ? 2'h2 : {1'h0, ops_uop_tileEew == 3'h1};
  wire [4:0]   _ops_uop_vl_mask_T_3 =
    io_rvvState_bits_vl[7:3] + {4'h0, |(io_rvvState_bits_vl[2:0])};
  wire         _ops_uop_vl_tile_T_3 = io_rvvState_bits_vl < 8'h10;
  wire [7:0]   ops_uop_vl_tile = _ops_uop_vl_tile_T_3 ? io_rvvState_bits_vl : 8'h10;
  wire         _ops_uop_result_emul_data_orig_T_2 = io_req_0_bits_nfields == 3'h3;
  wire [7:0]   ops_uop_wholeBytes =
    {1'h0,
     {1'h0,
      {1'h0, _ops_uop_result_emul_data_orig_T, 4'h0}
        | {_ops_uop_result_emul_data_orig_T_18, 5'h0}}
       | {_ops_uop_result_emul_data_orig_T_2, 6'h0}} | {&io_req_0_bits_nfields, 7'h0};
  wire         _ops_uop_result_emul_data_orig_emul_data_T_5 = ops_uop_eew == 3'h0;
  wire         _ops_uop_result_emul_data_emul_data_T_2 =
    _ops_uop_result_emul_data_orig_emul_data_T_5
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire [2:0]   _ops_uop_result_emul_data_emul_data_T_138 = io_rvvState_bits_lmul - 3'h2;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_14 = ops_uop_eew == 3'h5;
  wire         _ops_uop_result_emul_data_emul_data_T_11 =
    _ops_uop_result_emul_data_orig_emul_data_T_5
    & _ops_uop_result_emul_data_orig_emul_data_T_153
    | _ops_uop_result_emul_data_orig_emul_data_T_14
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire [2:0]   _ops_uop_result_emul_data_emul_data_T_147 = io_rvvState_bits_lmul - 3'h1;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_23 = ops_uop_eew == 3'h6;
  wire         _ops_uop_result_emul_data_emul_data_T_20 =
    _ops_uop_result_emul_data_orig_emul_data_T_14
    & _ops_uop_result_emul_data_orig_emul_data_T_159
    | _ops_uop_result_emul_data_orig_emul_data_T_23
    & _ops_uop_result_emul_data_orig_emul_data_T_153;
  wire [2:0]   _ops_uop_result_emul_data_emul_data_T_156 = io_rvvState_bits_lmul + 3'h1;
  wire         _ops_uop_result_emul_data_emul_data_T_25 =
    _ops_uop_result_emul_data_orig_emul_data_T_23
    & _ops_uop_result_emul_data_orig_emul_data_T_159;
  wire [2:0]   _ops_uop_result_emul_data_emul_data_T_161 = io_rvvState_bits_lmul + 3'h2;
  wire [1:0]   _GEN_0 = {1'h0, _ops_uop_result_emul_data_orig_T_18};
  wire [2:0]   ops_uop_emul_data =
    ops_uop_isMask
      ? 3'h0
      : ops_uop_isWholeReg
          ? {1'h0,
             _GEN_0 | {_ops_uop_result_emul_data_orig_T_2, 1'h0}
               | {2{&io_req_0_bits_nfields}}}
          : (|_ops_uop_isTile_T_2)
              ? (_ops_uop_result_emul_data_orig_emul_tile_T_4
                   ? 3'h2
                   : {2'h0, _ops_uop_result_emul_data_orig_emul_tile_T_2})
              : (|{_ops_uop_result_emul_data_orig_T_25,
                   _ops_uop_result_emul_data_orig_T_24,
                   _ops_uop_result_emul_data_orig_T_23,
                   _ops_uop_result_faultOnlyFirst_T_1})
                  ? (_ops_uop_result_emul_data_emul_data_T_2
                       ? _ops_uop_result_emul_data_emul_data_T_138
                       : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_11
                         ? _ops_uop_result_emul_data_emul_data_T_147
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_20
                         ? _ops_uop_result_emul_data_emul_data_T_156
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_25
                         ? _ops_uop_result_emul_data_emul_data_T_161
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_2
                       | _ops_uop_result_emul_data_emul_data_T_11
                       | _ops_uop_result_emul_data_emul_data_T_20
                       | _ops_uop_result_emul_data_emul_data_T_25
                         ? 3'h0
                         : io_rvvState_bits_lmul)
                  : io_rvvState_bits_lmul;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_2 =
    _ops_uop_result_emul_data_orig_emul_data_T_5
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire [2:0]   _ops_uop_result_emul_data_orig_emul_data_T_138 =
    io_rvvState_bits_lmul_orig - 3'h2;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_11 =
    _ops_uop_result_emul_data_orig_emul_data_T_5
    & _ops_uop_result_emul_data_orig_emul_data_T_153
    | _ops_uop_result_emul_data_orig_emul_data_T_14
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire [2:0]   _ops_uop_result_emul_data_orig_emul_data_T_147 =
    io_rvvState_bits_lmul_orig - 3'h1;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_20 =
    _ops_uop_result_emul_data_orig_emul_data_T_14
    & _ops_uop_result_emul_data_orig_emul_data_T_159
    | _ops_uop_result_emul_data_orig_emul_data_T_23
    & _ops_uop_result_emul_data_orig_emul_data_T_153;
  wire [2:0]   _ops_uop_result_emul_data_orig_emul_data_T_156 =
    io_rvvState_bits_lmul_orig + 3'h1;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_25 =
    _ops_uop_result_emul_data_orig_emul_data_T_23
    & _ops_uop_result_emul_data_orig_emul_data_T_159;
  wire [2:0]   _ops_uop_result_emul_data_orig_emul_data_T_161 =
    io_rvvState_bits_lmul_orig + 3'h2;
  wire         _ops_uop_vecStartCell_T = ops_uop_isMask | ops_uop_isWholeReg;
  wire [2:0]   _GEN_1 = {_ops_uop_vecStartCell_T, _ops_isTileNoop_T_1, _ops_isTileNoop_T};
  wire [7:0]   ops_uop_vl =
    {3'h0, ops_uop_isMask ? _ops_uop_vl_mask_T_3 : 5'h0}
    | (ops_uop_isWholeReg ? ops_uop_wholeBytes >> ops_uop_shift_eew : 8'h0)
    | ((|_ops_uop_isTile_T_2) ? ops_uop_vl_tile : 8'h0)
    | (_GEN_1 == (3'h0) ? io_rvvState_bits_vl : 8'h0);
  wire         ops_uop_faultOnlyFirst =
    io_req_0_bits_bit24To20 == 5'h10 & _ops_uop_result_faultOnlyFirst_T_1;
  wire [3:0]   ops_uop_rawSegMult = {1'h0, io_req_0_bits_nfields} + 4'h1;
  wire [3:0]   ops_uop_segMultiplier = (|_GEN_1) ? 4'h1 : ops_uop_rawSegMult;
  wire [6:0]   _ops_uop_result_bytesPerSegment_T =
    {3'h0, ops_uop_segMultiplier}
    << ((|_ops_uop_isIndexed_T_4)
          ? (_ops_uop_shift_sew_T_35
               ? 2'h2
               : _ops_uop_shift_sew_T_33
                   ? 2'h1
                   : _ops_uop_result_emul_data_orig_emul_data_T_144
                       ? 2'h2
                       : {1'h0, _ops_uop_result_emul_data_orig_emul_data_T_153})
          : (|_ops_uop_isTile_T_2) ? ops_uop_shift_tile : ops_uop_shift_eew);
  wire [18:0]  _ops_uop_vecUnreachableCell_T =
    {15'h0, ops_uop_segMultiplier}
    << {2'h0, ops_uop_emul_data[2] ? 2'h0 : ops_uop_emul_data[1:0]} + 4'h4;
  wire [4:0]   _GEN_2 = {{2{io_rvvState_bits_lmul[2]}}, io_rvvState_bits_lmul};
  wire [34:0]  _ops_uop_activeCellCount_T = {31'h0, ops_uop_rawSegMult} << _GEN_2 + 5'h4;
  wire [13:0]  _ops_uop_normalStartCell_T_1 =
    {3'h0, {4'h0, io_rvvState_bits_vstart} * {7'h0, ops_uop_rawSegMult}}
    << ops_uop_shift_eew;
  wire [11:0]  _GEN_3 = {4'h0, io_rvvState_bits_vl};
  wire [14:0]  _ops_uop_normalEndCell_T_1 =
    {3'h0, _GEN_3 * {8'h0, ops_uop_rawSegMult}} << ops_uop_shift_eew;
  wire [9:0]   _GEN_4 = {3'h0, io_rvvState_bits_vstart};
  wire [9:0]   _ops_uop_vecStartCell_T_1 = _GEN_4 << ops_uop_shift_eew;
  wire [9:0]   _ops_uop_vecStartCell_T_3 = _GEN_4 << ops_uop_shift_tile;
  wire [10:0]  _ops_uop_vecEndCell_T_1 = {3'h0, ops_uop_vl_tile} << ops_uop_shift_tile;
  wire         _ops_uop_result_endCell_T_2 =
    (|_GEN) & ~(|_ops_uop_isIndexed_T_4) & ops_uop_isRvvStore;
  wire         _ops_uop_result_endCell_T_6 =
    (|_GEN) & ~(|_ops_uop_isIndexed_T_4) & ~ops_uop_isRvvStore;
  wire [7:0]   _ops_uop_result_unreachableCell_T_7 =
    (|_ops_uop_isIndexed_T_4) ? _ops_uop_activeCellCount_T[7:0] : 8'h0;
  wire         _ops_uop_result_unreachableCell_T_1 = (|_GEN) & ~(|_ops_uop_isIndexed_T_4);
  wire         _flushCmd_T_2 = io_req_0_ready_0 & io_req_0_valid;
  wire         ops_0_valid =
    _flushCmd_T_2 & io_req_0_bits_op != 5'hb
    & ~((|{_ops_isTileNoop_T_1, _ops_isTileNoop_T})
        & {1'h0, io_rvvState_bits_vstart} >= ops_uop_vl);
  wire         _ops_uop_isScalar2B_T_8 = io_req_1_bits_op == 5'hd;
  wire [2:0]   _ops_uop_isScalar1B_T_7 =
    {io_req_1_bits_op == 5'h5, io_req_1_bits_op == 5'h3, io_req_1_bits_op == 5'h0};
  wire [3:0]   _ops_uop_isScalar2B_T_9 =
    {_ops_uop_isScalar2B_T_8,
     io_req_1_bits_op == 5'h6,
     io_req_1_bits_op == 5'h4,
     io_req_1_bits_op == 5'h1};
  wire [7:0]   ops_uop_scalarBytes_1 =
    {5'h0,
     ~(|_ops_uop_isScalar1B_T_7) & ~(|_ops_uop_isScalar2B_T_9),
     |_ops_uop_isScalar2B_T_9,
     |_ops_uop_isScalar1B_T_7};
  wire         _ops_isTileNoop_T_5 = io_req_1_bits_op == 5'h16;
  wire         _ops_isTileNoop_T_6 = io_req_1_bits_op == 5'h17;
  wire [1:0]   _ops_uop_isTile_T_5 = {_ops_isTileNoop_T_6, _ops_isTileNoop_T_5};
  wire         _ops_uop_result_faultOnlyFirst_T_4 = io_req_1_bits_op == 5'he;
  wire         _ops_uop_result_emul_data_orig_T_55 = io_req_1_bits_op == 5'hf;
  wire         _ops_uop_isIndexed_T_5 = io_req_1_bits_op == 5'h10;
  wire         _ops_uop_isIndexed_T_6 = io_req_1_bits_op == 5'h11;
  wire         _ops_uop_result_emul_data_orig_T_56 = io_req_1_bits_op == 5'h12;
  wire         _ops_uop_result_emul_data_orig_T_57 = io_req_1_bits_op == 5'h13;
  wire         _ops_uop_isIndexed_T_7 = io_req_1_bits_op == 5'h14;
  wire         _ops_uop_isIndexed_T_8 = io_req_1_bits_op == 5'h15;
  wire [9:0]   _GEN_5 =
    {_ops_uop_isIndexed_T_8,
     _ops_uop_isIndexed_T_7,
     _ops_uop_result_emul_data_orig_T_57,
     _ops_uop_result_emul_data_orig_T_56,
     _ops_uop_isIndexed_T_6,
     _ops_uop_isIndexed_T_5,
     _ops_uop_result_emul_data_orig_T_55,
     _ops_uop_result_faultOnlyFirst_T_4,
     _ops_isTileNoop_T_6,
     _ops_isTileNoop_T_5};
  wire [3:0]   _ops_uop_isIndexed_T_9 =
    {_ops_uop_isIndexed_T_8,
     _ops_uop_isIndexed_T_7,
     _ops_uop_isIndexed_T_6,
     _ops_uop_isIndexed_T_5};
  wire         ops_uop_isMask_1 =
    io_req_1_bits_bit24To20 == 5'hb
    & (|{_ops_uop_result_emul_data_orig_T_56, _ops_uop_result_faultOnlyFirst_T_4});
  wire         ops_uop_isWholeReg_1 =
    io_req_1_bits_bit24To20 == 5'h8
    & (|{_ops_uop_result_emul_data_orig_T_56, _ops_uop_result_faultOnlyFirst_T_4});
  wire         ops_uop_isRvvStore_1 = io_req_1_bits_store & ~(|_ops_uop_isTile_T_5);
  wire [6:0]   ops_uop_1_vstart =
    io_req_1_bits_vstartCleared ? 7'h0 : io_rvvState_bits_vstart;
  wire         _ops_uop_result_emul_data_orig_T_32 = io_req_1_bits_nfields == 3'h0;
  wire         _ops_uop_result_emul_data_orig_T_50 = io_req_1_bits_nfields == 3'h1;
  wire [2:0]   ops_uop_tileEew_1 =
    io_req_1_bits_nfields == (3'h2)
      ? 3'h6
      : _ops_uop_result_emul_data_orig_T_50 ? 3'h5 : 3'h0;
  wire [2:0]   ops_uop_eew_1 =
    (|_ops_uop_isTile_T_5) ? ops_uop_tileEew_1 : io_req_1_bits_elemWidth;
  wire [1:0]   ops_uop_shift_eew_1 =
    io_req_1_bits_elemWidth == (3'h6)
      ? 2'h2
      : io_req_1_bits_elemWidth == (3'h5)
          ? 2'h1
          : io_req_1_bits_elemWidth == (3'h2)
              ? 2'h2
              : {1'h0, io_req_1_bits_elemWidth == 3'h1};
  wire         _ops_uop_result_emul_data_orig_emul_tile_T_7 = ops_uop_tileEew_1 == 3'h5;
  wire         _ops_uop_result_emul_data_orig_emul_tile_T_9 = ops_uop_tileEew_1 == 3'h6;
  wire [1:0]   ops_uop_shift_tile_1 =
    _ops_uop_result_emul_data_orig_emul_tile_T_9
      ? 2'h2
      : _ops_uop_result_emul_data_orig_emul_tile_T_7
          ? 2'h1
          : ops_uop_tileEew_1 == (3'h2) ? 2'h2 : {1'h0, ops_uop_tileEew_1 == 3'h1};
  wire [4:0]   _ops_uop_vl_mask_T_7 =
    io_rvvState_bits_vl[7:3] + {4'h0, |(io_rvvState_bits_vl[2:0])};
  wire [7:0]   ops_uop_vl_tile_1 = _ops_uop_vl_tile_T_3 ? io_rvvState_bits_vl : 8'h10;
  wire         _ops_uop_result_emul_data_orig_T_34 = io_req_1_bits_nfields == 3'h3;
  wire [7:0]   ops_uop_wholeBytes_1 =
    {1'h0,
     {1'h0,
      {1'h0, _ops_uop_result_emul_data_orig_T_32, 4'h0}
        | {_ops_uop_result_emul_data_orig_T_50, 5'h0}}
       | {_ops_uop_result_emul_data_orig_T_34, 6'h0}} | {&io_req_1_bits_nfields, 7'h0};
  wire         _ops_uop_result_emul_data_orig_emul_data_T_50 = ops_uop_eew_1 == 3'h0;
  wire         _ops_uop_result_emul_data_emul_data_T_47 =
    _ops_uop_result_emul_data_orig_emul_data_T_50
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_59 = ops_uop_eew_1 == 3'h5;
  wire         _ops_uop_result_emul_data_emul_data_T_56 =
    _ops_uop_result_emul_data_orig_emul_data_T_50
    & _ops_uop_result_emul_data_orig_emul_data_T_153
    | _ops_uop_result_emul_data_orig_emul_data_T_59
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_68 = ops_uop_eew_1 == 3'h6;
  wire         _ops_uop_result_emul_data_emul_data_T_65 =
    _ops_uop_result_emul_data_orig_emul_data_T_59
    & _ops_uop_result_emul_data_orig_emul_data_T_159
    | _ops_uop_result_emul_data_orig_emul_data_T_68
    & _ops_uop_result_emul_data_orig_emul_data_T_153;
  wire         _ops_uop_result_emul_data_emul_data_T_70 =
    _ops_uop_result_emul_data_orig_emul_data_T_68
    & _ops_uop_result_emul_data_orig_emul_data_T_159;
  wire [1:0]   _GEN_6 = {1'h0, _ops_uop_result_emul_data_orig_T_50};
  wire [2:0]   ops_uop_1_emul_data =
    ops_uop_isMask_1
      ? 3'h0
      : ops_uop_isWholeReg_1
          ? {1'h0,
             _GEN_6 | {_ops_uop_result_emul_data_orig_T_34, 1'h0}
               | {2{&io_req_1_bits_nfields}}}
          : (|_ops_uop_isTile_T_5)
              ? (_ops_uop_result_emul_data_orig_emul_tile_T_9
                   ? 3'h2
                   : {2'h0, _ops_uop_result_emul_data_orig_emul_tile_T_7})
              : (|{_ops_uop_result_emul_data_orig_T_57,
                   _ops_uop_result_emul_data_orig_T_56,
                   _ops_uop_result_emul_data_orig_T_55,
                   _ops_uop_result_faultOnlyFirst_T_4})
                  ? (_ops_uop_result_emul_data_emul_data_T_47
                       ? _ops_uop_result_emul_data_emul_data_T_138
                       : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_56
                         ? _ops_uop_result_emul_data_emul_data_T_147
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_65
                         ? _ops_uop_result_emul_data_emul_data_T_156
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_70
                         ? _ops_uop_result_emul_data_emul_data_T_161
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_47
                       | _ops_uop_result_emul_data_emul_data_T_56
                       | _ops_uop_result_emul_data_emul_data_T_65
                       | _ops_uop_result_emul_data_emul_data_T_70
                         ? 3'h0
                         : io_rvvState_bits_lmul)
                  : io_rvvState_bits_lmul;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_47 =
    _ops_uop_result_emul_data_orig_emul_data_T_50
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_56 =
    _ops_uop_result_emul_data_orig_emul_data_T_50
    & _ops_uop_result_emul_data_orig_emul_data_T_153
    | _ops_uop_result_emul_data_orig_emul_data_T_59
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_65 =
    _ops_uop_result_emul_data_orig_emul_data_T_59
    & _ops_uop_result_emul_data_orig_emul_data_T_159
    | _ops_uop_result_emul_data_orig_emul_data_T_68
    & _ops_uop_result_emul_data_orig_emul_data_T_153;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_70 =
    _ops_uop_result_emul_data_orig_emul_data_T_68
    & _ops_uop_result_emul_data_orig_emul_data_T_159;
  wire         _ops_uop_vecStartCell_T_6 = ops_uop_isMask_1 | ops_uop_isWholeReg_1;
  wire [2:0]   _GEN_7 =
    {_ops_uop_vecStartCell_T_6, _ops_isTileNoop_T_6, _ops_isTileNoop_T_5};
  wire [7:0]   ops_uop_1_vl =
    {3'h0, ops_uop_isMask_1 ? _ops_uop_vl_mask_T_7 : 5'h0}
    | (ops_uop_isWholeReg_1 ? ops_uop_wholeBytes_1 >> ops_uop_shift_eew_1 : 8'h0)
    | ((|_ops_uop_isTile_T_5) ? ops_uop_vl_tile_1 : 8'h0)
    | (_GEN_7 == (3'h0) ? io_rvvState_bits_vl : 8'h0);
  wire         ops_uop_1_faultOnlyFirst =
    io_req_1_bits_bit24To20 == 5'h10 & _ops_uop_result_faultOnlyFirst_T_4;
  wire [3:0]   ops_uop_rawSegMult_1 = {1'h0, io_req_1_bits_nfields} + 4'h1;
  wire [3:0]   ops_uop_segMultiplier_1 = (|_GEN_7) ? 4'h1 : ops_uop_rawSegMult_1;
  wire [6:0]   _ops_uop_result_bytesPerSegment_T_1 =
    {3'h0, ops_uop_segMultiplier_1}
    << ((|_ops_uop_isIndexed_T_9)
          ? (_ops_uop_shift_sew_T_35
               ? 2'h2
               : _ops_uop_shift_sew_T_33
                   ? 2'h1
                   : _ops_uop_result_emul_data_orig_emul_data_T_144
                       ? 2'h2
                       : {1'h0, _ops_uop_result_emul_data_orig_emul_data_T_153})
          : (|_ops_uop_isTile_T_5) ? ops_uop_shift_tile_1 : ops_uop_shift_eew_1);
  wire [18:0]  _ops_uop_vecUnreachableCell_T_1 =
    {15'h0, ops_uop_segMultiplier_1}
    << {2'h0, ops_uop_1_emul_data[2] ? 2'h0 : ops_uop_1_emul_data[1:0]} + 4'h4;
  wire [34:0]  _ops_uop_activeCellCount_T_1 =
    {31'h0, ops_uop_rawSegMult_1} << _GEN_2 + 5'h4;
  wire [13:0]  _ops_uop_normalStartCell_T_3 =
    {3'h0, {4'h0, ops_uop_1_vstart} * {7'h0, ops_uop_rawSegMult_1}}
    << ops_uop_shift_eew_1;
  wire [14:0]  _ops_uop_normalEndCell_T_3 =
    {3'h0, _GEN_3 * {8'h0, ops_uop_rawSegMult_1}} << ops_uop_shift_eew_1;
  wire [9:0]   _GEN_8 = {3'h0, ops_uop_1_vstart};
  wire [9:0]   _ops_uop_vecStartCell_T_7 = _GEN_8 << ops_uop_shift_eew_1;
  wire [9:0]   _ops_uop_vecStartCell_T_9 = _GEN_8 << ops_uop_shift_tile_1;
  wire [10:0]  _ops_uop_vecEndCell_T_6 =
    {3'h0, ops_uop_vl_tile_1} << ops_uop_shift_tile_1;
  wire         _ops_uop_result_endCell_T_23 =
    (|_GEN_5) & ~(|_ops_uop_isIndexed_T_9) & ops_uop_isRvvStore_1;
  wire         _ops_uop_result_endCell_T_27 =
    (|_GEN_5) & ~(|_ops_uop_isIndexed_T_9) & ~ops_uop_isRvvStore_1;
  wire [7:0]   _ops_uop_result_unreachableCell_T_19 =
    (|_ops_uop_isIndexed_T_9) ? _ops_uop_activeCellCount_T_1[7:0] : 8'h0;
  wire         _ops_uop_result_unreachableCell_T_13 =
    (|_GEN_5) & ~(|_ops_uop_isIndexed_T_9);
  wire         ops_1_valid =
    io_req_1_ready_0 & io_req_1_valid & io_req_1_bits_op != 5'hb
    & ~((|{_ops_isTileNoop_T_6, _ops_isTileNoop_T_5})
        & {1'h0, ops_uop_1_vstart} >= ops_uop_1_vl);
  wire         _ops_uop_isScalar2B_T_13 = io_req_2_bits_op == 5'hd;
  wire [2:0]   _ops_uop_isScalar1B_T_11 =
    {io_req_2_bits_op == 5'h5, io_req_2_bits_op == 5'h3, io_req_2_bits_op == 5'h0};
  wire [3:0]   _ops_uop_isScalar2B_T_14 =
    {_ops_uop_isScalar2B_T_13,
     io_req_2_bits_op == 5'h6,
     io_req_2_bits_op == 5'h4,
     io_req_2_bits_op == 5'h1};
  wire [7:0]   ops_uop_scalarBytes_2 =
    {5'h0,
     ~(|_ops_uop_isScalar1B_T_11) & ~(|_ops_uop_isScalar2B_T_14),
     |_ops_uop_isScalar2B_T_14,
     |_ops_uop_isScalar1B_T_11};
  wire         _ops_isTileNoop_T_10 = io_req_2_bits_op == 5'h16;
  wire         _ops_isTileNoop_T_11 = io_req_2_bits_op == 5'h17;
  wire [1:0]   _ops_uop_isTile_T_8 = {_ops_isTileNoop_T_11, _ops_isTileNoop_T_10};
  wire         _ops_uop_result_faultOnlyFirst_T_7 = io_req_2_bits_op == 5'he;
  wire         _ops_uop_result_emul_data_orig_T_87 = io_req_2_bits_op == 5'hf;
  wire         _ops_uop_isIndexed_T_10 = io_req_2_bits_op == 5'h10;
  wire         _ops_uop_isIndexed_T_11 = io_req_2_bits_op == 5'h11;
  wire         _ops_uop_result_emul_data_orig_T_88 = io_req_2_bits_op == 5'h12;
  wire         _ops_uop_result_emul_data_orig_T_89 = io_req_2_bits_op == 5'h13;
  wire         _ops_uop_isIndexed_T_12 = io_req_2_bits_op == 5'h14;
  wire         _ops_uop_isIndexed_T_13 = io_req_2_bits_op == 5'h15;
  wire [9:0]   _GEN_9 =
    {_ops_uop_isIndexed_T_13,
     _ops_uop_isIndexed_T_12,
     _ops_uop_result_emul_data_orig_T_89,
     _ops_uop_result_emul_data_orig_T_88,
     _ops_uop_isIndexed_T_11,
     _ops_uop_isIndexed_T_10,
     _ops_uop_result_emul_data_orig_T_87,
     _ops_uop_result_faultOnlyFirst_T_7,
     _ops_isTileNoop_T_11,
     _ops_isTileNoop_T_10};
  wire [3:0]   _ops_uop_isIndexed_T_14 =
    {_ops_uop_isIndexed_T_13,
     _ops_uop_isIndexed_T_12,
     _ops_uop_isIndexed_T_11,
     _ops_uop_isIndexed_T_10};
  wire         ops_uop_isMask_2 =
    io_req_2_bits_bit24To20 == 5'hb
    & (|{_ops_uop_result_emul_data_orig_T_88, _ops_uop_result_faultOnlyFirst_T_7});
  wire         ops_uop_isWholeReg_2 =
    io_req_2_bits_bit24To20 == 5'h8
    & (|{_ops_uop_result_emul_data_orig_T_88, _ops_uop_result_faultOnlyFirst_T_7});
  wire         ops_uop_isRvvStore_2 = io_req_2_bits_store & ~(|_ops_uop_isTile_T_8);
  wire [6:0]   ops_uop_2_vstart =
    io_req_2_bits_vstartCleared ? 7'h0 : io_rvvState_bits_vstart;
  wire         _ops_uop_result_emul_data_orig_T_64 = io_req_2_bits_nfields == 3'h0;
  wire         _ops_uop_result_emul_data_orig_T_82 = io_req_2_bits_nfields == 3'h1;
  wire [2:0]   ops_uop_tileEew_2 =
    io_req_2_bits_nfields == (3'h2)
      ? 3'h6
      : _ops_uop_result_emul_data_orig_T_82 ? 3'h5 : 3'h0;
  wire [2:0]   ops_uop_eew_2 =
    (|_ops_uop_isTile_T_8) ? ops_uop_tileEew_2 : io_req_2_bits_elemWidth;
  wire [1:0]   ops_uop_shift_eew_2 =
    io_req_2_bits_elemWidth == (3'h6)
      ? 2'h2
      : io_req_2_bits_elemWidth == (3'h5)
          ? 2'h1
          : io_req_2_bits_elemWidth == (3'h2)
              ? 2'h2
              : {1'h0, io_req_2_bits_elemWidth == 3'h1};
  wire         _ops_uop_result_emul_data_orig_emul_tile_T_12 = ops_uop_tileEew_2 == 3'h5;
  wire         _ops_uop_result_emul_data_orig_emul_tile_T_14 = ops_uop_tileEew_2 == 3'h6;
  wire [1:0]   ops_uop_shift_tile_2 =
    _ops_uop_result_emul_data_orig_emul_tile_T_14
      ? 2'h2
      : _ops_uop_result_emul_data_orig_emul_tile_T_12
          ? 2'h1
          : ops_uop_tileEew_2 == (3'h2) ? 2'h2 : {1'h0, ops_uop_tileEew_2 == 3'h1};
  wire [4:0]   _ops_uop_vl_mask_T_11 =
    io_rvvState_bits_vl[7:3] + {4'h0, |(io_rvvState_bits_vl[2:0])};
  wire [7:0]   ops_uop_vl_tile_2 = _ops_uop_vl_tile_T_3 ? io_rvvState_bits_vl : 8'h10;
  wire         _ops_uop_result_emul_data_orig_T_66 = io_req_2_bits_nfields == 3'h3;
  wire [7:0]   ops_uop_wholeBytes_2 =
    {1'h0,
     {1'h0,
      {1'h0, _ops_uop_result_emul_data_orig_T_64, 4'h0}
        | {_ops_uop_result_emul_data_orig_T_82, 5'h0}}
       | {_ops_uop_result_emul_data_orig_T_66, 6'h0}} | {&io_req_2_bits_nfields, 7'h0};
  wire         _ops_uop_result_emul_data_orig_emul_data_T_95 = ops_uop_eew_2 == 3'h0;
  wire         _ops_uop_result_emul_data_emul_data_T_92 =
    _ops_uop_result_emul_data_orig_emul_data_T_95
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_104 = ops_uop_eew_2 == 3'h5;
  wire         _ops_uop_result_emul_data_emul_data_T_101 =
    _ops_uop_result_emul_data_orig_emul_data_T_95
    & _ops_uop_result_emul_data_orig_emul_data_T_153
    | _ops_uop_result_emul_data_orig_emul_data_T_104
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_113 = ops_uop_eew_2 == 3'h6;
  wire         _ops_uop_result_emul_data_emul_data_T_110 =
    _ops_uop_result_emul_data_orig_emul_data_T_104
    & _ops_uop_result_emul_data_orig_emul_data_T_159
    | _ops_uop_result_emul_data_orig_emul_data_T_113
    & _ops_uop_result_emul_data_orig_emul_data_T_153;
  wire         _ops_uop_result_emul_data_emul_data_T_115 =
    _ops_uop_result_emul_data_orig_emul_data_T_113
    & _ops_uop_result_emul_data_orig_emul_data_T_159;
  wire [1:0]   _GEN_10 = {1'h0, _ops_uop_result_emul_data_orig_T_82};
  wire [2:0]   ops_uop_2_emul_data =
    ops_uop_isMask_2
      ? 3'h0
      : ops_uop_isWholeReg_2
          ? {1'h0,
             _GEN_10 | {_ops_uop_result_emul_data_orig_T_66, 1'h0}
               | {2{&io_req_2_bits_nfields}}}
          : (|_ops_uop_isTile_T_8)
              ? (_ops_uop_result_emul_data_orig_emul_tile_T_14
                   ? 3'h2
                   : {2'h0, _ops_uop_result_emul_data_orig_emul_tile_T_12})
              : (|{_ops_uop_result_emul_data_orig_T_89,
                   _ops_uop_result_emul_data_orig_T_88,
                   _ops_uop_result_emul_data_orig_T_87,
                   _ops_uop_result_faultOnlyFirst_T_7})
                  ? (_ops_uop_result_emul_data_emul_data_T_92
                       ? _ops_uop_result_emul_data_emul_data_T_138
                       : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_101
                         ? _ops_uop_result_emul_data_emul_data_T_147
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_110
                         ? _ops_uop_result_emul_data_emul_data_T_156
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_115
                         ? _ops_uop_result_emul_data_emul_data_T_161
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_92
                       | _ops_uop_result_emul_data_emul_data_T_101
                       | _ops_uop_result_emul_data_emul_data_T_110
                       | _ops_uop_result_emul_data_emul_data_T_115
                         ? 3'h0
                         : io_rvvState_bits_lmul)
                  : io_rvvState_bits_lmul;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_92 =
    _ops_uop_result_emul_data_orig_emul_data_T_95
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_101 =
    _ops_uop_result_emul_data_orig_emul_data_T_95
    & _ops_uop_result_emul_data_orig_emul_data_T_153
    | _ops_uop_result_emul_data_orig_emul_data_T_104
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_110 =
    _ops_uop_result_emul_data_orig_emul_data_T_104
    & _ops_uop_result_emul_data_orig_emul_data_T_159
    | _ops_uop_result_emul_data_orig_emul_data_T_113
    & _ops_uop_result_emul_data_orig_emul_data_T_153;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_115 =
    _ops_uop_result_emul_data_orig_emul_data_T_113
    & _ops_uop_result_emul_data_orig_emul_data_T_159;
  wire         _ops_uop_vecStartCell_T_12 = ops_uop_isMask_2 | ops_uop_isWholeReg_2;
  wire [2:0]   _GEN_11 =
    {_ops_uop_vecStartCell_T_12, _ops_isTileNoop_T_11, _ops_isTileNoop_T_10};
  wire [7:0]   ops_uop_2_vl =
    {3'h0, ops_uop_isMask_2 ? _ops_uop_vl_mask_T_11 : 5'h0}
    | (ops_uop_isWholeReg_2 ? ops_uop_wholeBytes_2 >> ops_uop_shift_eew_2 : 8'h0)
    | ((|_ops_uop_isTile_T_8) ? ops_uop_vl_tile_2 : 8'h0)
    | (_GEN_11 == (3'h0) ? io_rvvState_bits_vl : 8'h0);
  wire         ops_uop_2_faultOnlyFirst =
    io_req_2_bits_bit24To20 == 5'h10 & _ops_uop_result_faultOnlyFirst_T_7;
  wire [3:0]   ops_uop_rawSegMult_2 = {1'h0, io_req_2_bits_nfields} + 4'h1;
  wire [3:0]   ops_uop_segMultiplier_2 = (|_GEN_11) ? 4'h1 : ops_uop_rawSegMult_2;
  wire [6:0]   _ops_uop_result_bytesPerSegment_T_2 =
    {3'h0, ops_uop_segMultiplier_2}
    << ((|_ops_uop_isIndexed_T_14)
          ? (_ops_uop_shift_sew_T_35
               ? 2'h2
               : _ops_uop_shift_sew_T_33
                   ? 2'h1
                   : _ops_uop_result_emul_data_orig_emul_data_T_144
                       ? 2'h2
                       : {1'h0, _ops_uop_result_emul_data_orig_emul_data_T_153})
          : (|_ops_uop_isTile_T_8) ? ops_uop_shift_tile_2 : ops_uop_shift_eew_2);
  wire [18:0]  _ops_uop_vecUnreachableCell_T_2 =
    {15'h0, ops_uop_segMultiplier_2}
    << {2'h0, ops_uop_2_emul_data[2] ? 2'h0 : ops_uop_2_emul_data[1:0]} + 4'h4;
  wire [34:0]  _ops_uop_activeCellCount_T_2 =
    {31'h0, ops_uop_rawSegMult_2} << _GEN_2 + 5'h4;
  wire [13:0]  _ops_uop_normalStartCell_T_5 =
    {3'h0, {4'h0, ops_uop_2_vstart} * {7'h0, ops_uop_rawSegMult_2}}
    << ops_uop_shift_eew_2;
  wire [14:0]  _ops_uop_normalEndCell_T_5 =
    {3'h0, _GEN_3 * {8'h0, ops_uop_rawSegMult_2}} << ops_uop_shift_eew_2;
  wire [9:0]   _GEN_12 = {3'h0, ops_uop_2_vstart};
  wire [9:0]   _ops_uop_vecStartCell_T_13 = _GEN_12 << ops_uop_shift_eew_2;
  wire [9:0]   _ops_uop_vecStartCell_T_15 = _GEN_12 << ops_uop_shift_tile_2;
  wire [10:0]  _ops_uop_vecEndCell_T_11 =
    {3'h0, ops_uop_vl_tile_2} << ops_uop_shift_tile_2;
  wire         _ops_uop_result_endCell_T_44 =
    (|_GEN_9) & ~(|_ops_uop_isIndexed_T_14) & ops_uop_isRvvStore_2;
  wire         _ops_uop_result_endCell_T_48 =
    (|_GEN_9) & ~(|_ops_uop_isIndexed_T_14) & ~ops_uop_isRvvStore_2;
  wire [7:0]   _ops_uop_result_unreachableCell_T_31 =
    (|_ops_uop_isIndexed_T_14) ? _ops_uop_activeCellCount_T_2[7:0] : 8'h0;
  wire         _ops_uop_result_unreachableCell_T_25 =
    (|_GEN_9) & ~(|_ops_uop_isIndexed_T_14);
  wire         ops_2_valid =
    io_req_2_ready_0 & io_req_2_valid & io_req_2_bits_op != 5'hb
    & ~((|{_ops_isTileNoop_T_11, _ops_isTileNoop_T_10})
        & {1'h0, ops_uop_2_vstart} >= ops_uop_2_vl);
  wire         _ops_uop_isScalar2B_T_18 = io_req_3_bits_op == 5'hd;
  wire [2:0]   _ops_uop_isScalar1B_T_15 =
    {io_req_3_bits_op == 5'h5, io_req_3_bits_op == 5'h3, io_req_3_bits_op == 5'h0};
  wire [3:0]   _ops_uop_isScalar2B_T_19 =
    {_ops_uop_isScalar2B_T_18,
     io_req_3_bits_op == 5'h6,
     io_req_3_bits_op == 5'h4,
     io_req_3_bits_op == 5'h1};
  wire [7:0]   ops_uop_scalarBytes_3 =
    {5'h0,
     ~(|_ops_uop_isScalar1B_T_15) & ~(|_ops_uop_isScalar2B_T_19),
     |_ops_uop_isScalar2B_T_19,
     |_ops_uop_isScalar1B_T_15};
  wire         _ops_isTileNoop_T_15 = io_req_3_bits_op == 5'h16;
  wire         _ops_isTileNoop_T_16 = io_req_3_bits_op == 5'h17;
  wire [1:0]   _ops_uop_isTile_T_11 = {_ops_isTileNoop_T_16, _ops_isTileNoop_T_15};
  wire         _ops_uop_result_faultOnlyFirst_T_10 = io_req_3_bits_op == 5'he;
  wire         _ops_uop_result_emul_data_orig_T_119 = io_req_3_bits_op == 5'hf;
  wire         _ops_uop_isIndexed_T_15 = io_req_3_bits_op == 5'h10;
  wire         _ops_uop_isIndexed_T_16 = io_req_3_bits_op == 5'h11;
  wire         _ops_uop_result_emul_data_orig_T_120 = io_req_3_bits_op == 5'h12;
  wire         _ops_uop_result_emul_data_orig_T_121 = io_req_3_bits_op == 5'h13;
  wire         _ops_uop_isIndexed_T_17 = io_req_3_bits_op == 5'h14;
  wire         _ops_uop_isIndexed_T_18 = io_req_3_bits_op == 5'h15;
  wire [9:0]   _GEN_13 =
    {_ops_uop_isIndexed_T_18,
     _ops_uop_isIndexed_T_17,
     _ops_uop_result_emul_data_orig_T_121,
     _ops_uop_result_emul_data_orig_T_120,
     _ops_uop_isIndexed_T_16,
     _ops_uop_isIndexed_T_15,
     _ops_uop_result_emul_data_orig_T_119,
     _ops_uop_result_faultOnlyFirst_T_10,
     _ops_isTileNoop_T_16,
     _ops_isTileNoop_T_15};
  wire [3:0]   _ops_uop_isIndexed_T_19 =
    {_ops_uop_isIndexed_T_18,
     _ops_uop_isIndexed_T_17,
     _ops_uop_isIndexed_T_16,
     _ops_uop_isIndexed_T_15};
  wire         ops_uop_isMask_3 =
    io_req_3_bits_bit24To20 == 5'hb
    & (|{_ops_uop_result_emul_data_orig_T_120, _ops_uop_result_faultOnlyFirst_T_10});
  wire         ops_uop_isWholeReg_3 =
    io_req_3_bits_bit24To20 == 5'h8
    & (|{_ops_uop_result_emul_data_orig_T_120, _ops_uop_result_faultOnlyFirst_T_10});
  wire         ops_uop_isRvvStore_3 = io_req_3_bits_store & ~(|_ops_uop_isTile_T_11);
  wire [6:0]   ops_uop_3_vstart =
    io_req_3_bits_vstartCleared ? 7'h0 : io_rvvState_bits_vstart;
  wire         _ops_uop_result_emul_data_orig_T_96 = io_req_3_bits_nfields == 3'h0;
  wire         _ops_uop_result_emul_data_orig_T_114 = io_req_3_bits_nfields == 3'h1;
  wire [2:0]   ops_uop_tileEew_3 =
    io_req_3_bits_nfields == (3'h2)
      ? 3'h6
      : _ops_uop_result_emul_data_orig_T_114 ? 3'h5 : 3'h0;
  wire [2:0]   ops_uop_eew_3 =
    (|_ops_uop_isTile_T_11) ? ops_uop_tileEew_3 : io_req_3_bits_elemWidth;
  wire [1:0]   ops_uop_shift_eew_3 =
    io_req_3_bits_elemWidth == (3'h6)
      ? 2'h2
      : io_req_3_bits_elemWidth == (3'h5)
          ? 2'h1
          : io_req_3_bits_elemWidth == (3'h2)
              ? 2'h2
              : {1'h0, io_req_3_bits_elemWidth == 3'h1};
  wire         _ops_uop_result_emul_data_orig_emul_tile_T_17 = ops_uop_tileEew_3 == 3'h5;
  wire         _ops_uop_result_emul_data_orig_emul_tile_T_19 = ops_uop_tileEew_3 == 3'h6;
  wire [1:0]   ops_uop_shift_tile_3 =
    _ops_uop_result_emul_data_orig_emul_tile_T_19
      ? 2'h2
      : _ops_uop_result_emul_data_orig_emul_tile_T_17
          ? 2'h1
          : ops_uop_tileEew_3 == (3'h2) ? 2'h2 : {1'h0, ops_uop_tileEew_3 == 3'h1};
  wire [4:0]   _ops_uop_vl_mask_T_15 =
    io_rvvState_bits_vl[7:3] + {4'h0, |(io_rvvState_bits_vl[2:0])};
  wire [7:0]   ops_uop_vl_tile_3 = _ops_uop_vl_tile_T_3 ? io_rvvState_bits_vl : 8'h10;
  wire         _ops_uop_result_emul_data_orig_T_98 = io_req_3_bits_nfields == 3'h3;
  wire [7:0]   ops_uop_wholeBytes_3 =
    {1'h0,
     {1'h0,
      {1'h0, _ops_uop_result_emul_data_orig_T_96, 4'h0}
        | {_ops_uop_result_emul_data_orig_T_114, 5'h0}}
       | {_ops_uop_result_emul_data_orig_T_98, 6'h0}} | {&io_req_3_bits_nfields, 7'h0};
  wire         _ops_uop_result_emul_data_orig_emul_data_T_140 = ops_uop_eew_3 == 3'h0;
  wire         _ops_uop_result_emul_data_emul_data_T_137 =
    _ops_uop_result_emul_data_orig_emul_data_T_140
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_149 = ops_uop_eew_3 == 3'h5;
  wire         _ops_uop_result_emul_data_emul_data_T_146 =
    _ops_uop_result_emul_data_orig_emul_data_T_140
    & _ops_uop_result_emul_data_orig_emul_data_T_153
    | _ops_uop_result_emul_data_orig_emul_data_T_149
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_158 = ops_uop_eew_3 == 3'h6;
  wire         _ops_uop_result_emul_data_emul_data_T_155 =
    _ops_uop_result_emul_data_orig_emul_data_T_149
    & _ops_uop_result_emul_data_orig_emul_data_T_159
    | _ops_uop_result_emul_data_orig_emul_data_T_158
    & _ops_uop_result_emul_data_orig_emul_data_T_153;
  wire         _ops_uop_result_emul_data_emul_data_T_160 =
    _ops_uop_result_emul_data_orig_emul_data_T_158
    & _ops_uop_result_emul_data_orig_emul_data_T_159;
  wire [1:0]   _GEN_14 = {1'h0, _ops_uop_result_emul_data_orig_T_114};
  wire [2:0]   ops_uop_3_emul_data =
    ops_uop_isMask_3
      ? 3'h0
      : ops_uop_isWholeReg_3
          ? {1'h0,
             _GEN_14 | {_ops_uop_result_emul_data_orig_T_98, 1'h0}
               | {2{&io_req_3_bits_nfields}}}
          : (|_ops_uop_isTile_T_11)
              ? (_ops_uop_result_emul_data_orig_emul_tile_T_19
                   ? 3'h2
                   : {2'h0, _ops_uop_result_emul_data_orig_emul_tile_T_17})
              : (|{_ops_uop_result_emul_data_orig_T_121,
                   _ops_uop_result_emul_data_orig_T_120,
                   _ops_uop_result_emul_data_orig_T_119,
                   _ops_uop_result_faultOnlyFirst_T_10})
                  ? (_ops_uop_result_emul_data_emul_data_T_137
                       ? _ops_uop_result_emul_data_emul_data_T_138
                       : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_146
                         ? _ops_uop_result_emul_data_emul_data_T_147
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_155
                         ? _ops_uop_result_emul_data_emul_data_T_156
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_160
                         ? _ops_uop_result_emul_data_emul_data_T_161
                         : 3'h0)
                    | (_ops_uop_result_emul_data_emul_data_T_137
                       | _ops_uop_result_emul_data_emul_data_T_146
                       | _ops_uop_result_emul_data_emul_data_T_155
                       | _ops_uop_result_emul_data_emul_data_T_160
                         ? 3'h0
                         : io_rvvState_bits_lmul)
                  : io_rvvState_bits_lmul;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_137 =
    _ops_uop_result_emul_data_orig_emul_data_T_140
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_146 =
    _ops_uop_result_emul_data_orig_emul_data_T_140
    & _ops_uop_result_emul_data_orig_emul_data_T_153
    | _ops_uop_result_emul_data_orig_emul_data_T_149
    & _ops_uop_result_emul_data_orig_emul_data_T_144;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_155 =
    _ops_uop_result_emul_data_orig_emul_data_T_149
    & _ops_uop_result_emul_data_orig_emul_data_T_159
    | _ops_uop_result_emul_data_orig_emul_data_T_158
    & _ops_uop_result_emul_data_orig_emul_data_T_153;
  wire         _ops_uop_result_emul_data_orig_emul_data_T_160 =
    _ops_uop_result_emul_data_orig_emul_data_T_158
    & _ops_uop_result_emul_data_orig_emul_data_T_159;
  wire         _ops_uop_vecStartCell_T_18 = ops_uop_isMask_3 | ops_uop_isWholeReg_3;
  wire [2:0]   _GEN_15 =
    {_ops_uop_vecStartCell_T_18, _ops_isTileNoop_T_16, _ops_isTileNoop_T_15};
  wire [7:0]   ops_uop_3_vl =
    {3'h0, ops_uop_isMask_3 ? _ops_uop_vl_mask_T_15 : 5'h0}
    | (ops_uop_isWholeReg_3 ? ops_uop_wholeBytes_3 >> ops_uop_shift_eew_3 : 8'h0)
    | ((|_ops_uop_isTile_T_11) ? ops_uop_vl_tile_3 : 8'h0)
    | (_GEN_15 == (3'h0) ? io_rvvState_bits_vl : 8'h0);
  wire         ops_uop_3_faultOnlyFirst =
    io_req_3_bits_bit24To20 == 5'h10 & _ops_uop_result_faultOnlyFirst_T_10;
  wire [3:0]   ops_uop_rawSegMult_3 = {1'h0, io_req_3_bits_nfields} + 4'h1;
  wire [3:0]   ops_uop_segMultiplier_3 = (|_GEN_15) ? 4'h1 : ops_uop_rawSegMult_3;
  wire [6:0]   _ops_uop_result_bytesPerSegment_T_3 =
    {3'h0, ops_uop_segMultiplier_3}
    << ((|_ops_uop_isIndexed_T_19)
          ? (_ops_uop_shift_sew_T_35
               ? 2'h2
               : _ops_uop_shift_sew_T_33
                   ? 2'h1
                   : _ops_uop_result_emul_data_orig_emul_data_T_144
                       ? 2'h2
                       : {1'h0, _ops_uop_result_emul_data_orig_emul_data_T_153})
          : (|_ops_uop_isTile_T_11) ? ops_uop_shift_tile_3 : ops_uop_shift_eew_3);
  wire [18:0]  _ops_uop_vecUnreachableCell_T_3 =
    {15'h0, ops_uop_segMultiplier_3}
    << {2'h0, ops_uop_3_emul_data[2] ? 2'h0 : ops_uop_3_emul_data[1:0]} + 4'h4;
  wire [34:0]  _ops_uop_activeCellCount_T_3 =
    {31'h0, ops_uop_rawSegMult_3} << _GEN_2 + 5'h4;
  wire [13:0]  _ops_uop_normalStartCell_T_7 =
    {3'h0, {4'h0, ops_uop_3_vstart} * {7'h0, ops_uop_rawSegMult_3}}
    << ops_uop_shift_eew_3;
  wire [14:0]  _ops_uop_normalEndCell_T_7 =
    {3'h0, _GEN_3 * {8'h0, ops_uop_rawSegMult_3}} << ops_uop_shift_eew_3;
  wire [9:0]   _GEN_16 = {3'h0, ops_uop_3_vstart};
  wire [9:0]   _ops_uop_vecStartCell_T_19 = _GEN_16 << ops_uop_shift_eew_3;
  wire [9:0]   _ops_uop_vecStartCell_T_21 = _GEN_16 << ops_uop_shift_tile_3;
  wire [10:0]  _ops_uop_vecEndCell_T_16 =
    {3'h0, ops_uop_vl_tile_3} << ops_uop_shift_tile_3;
  wire         _ops_uop_result_endCell_T_65 =
    (|_GEN_13) & ~(|_ops_uop_isIndexed_T_19) & ops_uop_isRvvStore_3;
  wire         _ops_uop_result_endCell_T_69 =
    (|_GEN_13) & ~(|_ops_uop_isIndexed_T_19) & ~ops_uop_isRvvStore_3;
  wire [7:0]   _ops_uop_result_unreachableCell_T_43 =
    (|_ops_uop_isIndexed_T_19) ? _ops_uop_activeCellCount_T_3[7:0] : 8'h0;
  wire         _ops_uop_result_unreachableCell_T_37 =
    (|_GEN_13) & ~(|_ops_uop_isIndexed_T_19);
  wire         ops_3_valid =
    io_req_3_ready_0 & io_req_3_valid & io_req_3_bits_op != 5'hb
    & ~((|{_ops_isTileNoop_T_16, _ops_isTileNoop_T_15})
        & {1'h0, ops_uop_3_vstart} >= ops_uop_3_vl);
  wire         _rsFfDeq_T = _slot_io_uop_ready & slot_io_uop_valid;
  reg          isFaulted;
  reg          isFlushing;
  wire         fireNewFault =
    _slot_io_fault_valid & ~isFaulted & ~isFlushing & ~io_pipelineFlush;
  wire         rs_io_flush = io_pipelineFlush | fireNewFault;
  reg  [2:0]   rsFfCount;
  wire         rawVlUpdateValid =
    _slot_io_vlUpdate_valid & ~isFaulted & ~isFlushing & ~io_pipelineFlush;
  reg          vlUpdateReg_pipe_v;
  reg  [7:0]   vlUpdateReg_pipe_b;
  assign slot_io_uop_valid =
    (|_rs_io_nEnqueued) & ~rs_io_flush & ~isFaulted & ~isFlushing & ~io_pipelineFlush;
  wire         _isFlushing_T_1 = isFlushing | io_pipelineFlush;
  wire         clearFaultState = ~_slot_io_active & _isFlushing_T_1;
  wire         _flushCmd_T_4 = _flushCmd_T_2 & io_req_0_bits_op == 5'hb;
  wire         _GEN_17 = rs_io_flush | flushCmd_valid & io_flush_ready;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      flushCmd_valid <= 1'h0;
      flushCmd_bits_pcNext <= 32'h0;
      isFaulted <= 1'h0;
      isFlushing <= 1'h0;
      rsFfCount <= 3'h0;
      vlUpdateReg_pipe_v <= 1'h0;
    end
    else begin
      flushCmd_valid <= ~_GEN_17 & (_flushCmd_T_4 | flushCmd_valid);
      if (_GEN_17)
        flushCmd_bits_pcNext <= 32'h0;
      else if (_flushCmd_T_4)
        flushCmd_bits_pcNext <= io_req_0_bits_pc + 32'h4;
      isFaulted <= ~clearFaultState & (isFaulted | fireNewFault);
      isFlushing <= ~clearFaultState & _isFlushing_T_1;
      rsFfCount <=
        rs_io_flush
          ? 3'h0
          : rsFfCount
            + {1'h0,
               {1'h0, ops_0_valid & ops_uop_faultOnlyFirst}
                 + {1'h0, ops_1_valid & ops_uop_1_faultOnlyFirst}}
            + {1'h0,
               {1'h0, ops_2_valid & ops_uop_2_faultOnlyFirst}
                 + {1'h0, ops_3_valid & ops_uop_3_faultOnlyFirst}}
            - {2'h0, _rsFfDeq_T & _rs_io_dataOut_0_faultOnlyFirst};
      vlUpdateReg_pipe_v <= rawVlUpdateValid;
    end
  end // always @(posedge, posedge)
  always @(posedge clock) begin
    if (rawVlUpdateValid)
      vlUpdateReg_pipe_b <= _slot_io_vlUpdate_bits;
  end // always @(posedge)

 // ENABLE_INITIAL_REG_
  CircularBufferMulti_1 rs (
    .clock                          (clock),
    .reset                          (reset),
    .io_enqValid
      ({1'h0,
        {1'h0, _alignedOps_aligner_out_0_valid} + {1'h0, _alignedOps_aligner_out_1_valid}}
       + {1'h0,
          {1'h0, _alignedOps_aligner_out_2_valid}
            + {1'h0, _alignedOps_aligner_out_3_valid}}),
    .io_enqData_0_store             (_alignedOps_aligner_out_0_bits[170]),
    .io_enqData_0_rd                (_alignedOps_aligner_out_0_bits[169:165]),
    .io_enqData_0_op                (_alignedOps_aligner_out_0_bits[164:160]),
    .io_enqData_0_pc                (_alignedOps_aligner_out_0_bits[159:128]),
    .io_enqData_0_addr              (_alignedOps_aligner_out_0_bits[127:96]),
    .io_enqData_0_data              (_alignedOps_aligner_out_0_bits[95:64]),
    .io_enqData_0_elemWidth         (_alignedOps_aligner_out_0_bits[63:61]),
    .io_enqData_0_sew               (_alignedOps_aligner_out_0_bits[60:58]),
    .io_enqData_0_emul_data         (_alignedOps_aligner_out_0_bits[57:55]),
    .io_enqData_0_emul_data_orig    (_alignedOps_aligner_out_0_bits[54:52]),
    .io_enqData_0_nfields           (_alignedOps_aligner_out_0_bits[51:49]),
    .io_enqData_0_strict            (_alignedOps_aligner_out_0_bits[48]),
    .io_enqData_0_vl                (_alignedOps_aligner_out_0_bits[47:40]),
    .io_enqData_0_vstart            (_alignedOps_aligner_out_0_bits[39:33]),
    .io_enqData_0_masked            (_alignedOps_aligner_out_0_bits[32]),
    .io_enqData_0_faultOnlyFirst    (_alignedOps_aligner_out_0_bits[31]),
    .io_enqData_0_startCell         (_alignedOps_aligner_out_0_bits[30:23]),
    .io_enqData_0_endCell           (_alignedOps_aligner_out_0_bits[22:15]),
    .io_enqData_0_unreachableCell   (_alignedOps_aligner_out_0_bits[14:7]),
    .io_enqData_0_initAsConstStride (_alignedOps_aligner_out_0_bits[6]),
    .io_enqData_0_bytesPerSegment   (_alignedOps_aligner_out_0_bits[5:0]),
    .io_enqData_1_store             (_alignedOps_aligner_out_1_bits[170]),
    .io_enqData_1_rd                (_alignedOps_aligner_out_1_bits[169:165]),
    .io_enqData_1_op                (_alignedOps_aligner_out_1_bits[164:160]),
    .io_enqData_1_pc                (_alignedOps_aligner_out_1_bits[159:128]),
    .io_enqData_1_addr              (_alignedOps_aligner_out_1_bits[127:96]),
    .io_enqData_1_data              (_alignedOps_aligner_out_1_bits[95:64]),
    .io_enqData_1_elemWidth         (_alignedOps_aligner_out_1_bits[63:61]),
    .io_enqData_1_sew               (_alignedOps_aligner_out_1_bits[60:58]),
    .io_enqData_1_emul_data         (_alignedOps_aligner_out_1_bits[57:55]),
    .io_enqData_1_emul_data_orig    (_alignedOps_aligner_out_1_bits[54:52]),
    .io_enqData_1_nfields           (_alignedOps_aligner_out_1_bits[51:49]),
    .io_enqData_1_strict            (_alignedOps_aligner_out_1_bits[48]),
    .io_enqData_1_vl                (_alignedOps_aligner_out_1_bits[47:40]),
    .io_enqData_1_vstart            (_alignedOps_aligner_out_1_bits[39:33]),
    .io_enqData_1_masked            (_alignedOps_aligner_out_1_bits[32]),
    .io_enqData_1_faultOnlyFirst    (_alignedOps_aligner_out_1_bits[31]),
    .io_enqData_1_startCell         (_alignedOps_aligner_out_1_bits[30:23]),
    .io_enqData_1_endCell           (_alignedOps_aligner_out_1_bits[22:15]),
    .io_enqData_1_unreachableCell   (_alignedOps_aligner_out_1_bits[14:7]),
    .io_enqData_1_initAsConstStride (_alignedOps_aligner_out_1_bits[6]),
    .io_enqData_1_bytesPerSegment   (_alignedOps_aligner_out_1_bits[5:0]),
    .io_enqData_2_store             (_alignedOps_aligner_out_2_bits[170]),
    .io_enqData_2_rd                (_alignedOps_aligner_out_2_bits[169:165]),
    .io_enqData_2_op                (_alignedOps_aligner_out_2_bits[164:160]),
    .io_enqData_2_pc                (_alignedOps_aligner_out_2_bits[159:128]),
    .io_enqData_2_addr              (_alignedOps_aligner_out_2_bits[127:96]),
    .io_enqData_2_data              (_alignedOps_aligner_out_2_bits[95:64]),
    .io_enqData_2_elemWidth         (_alignedOps_aligner_out_2_bits[63:61]),
    .io_enqData_2_sew               (_alignedOps_aligner_out_2_bits[60:58]),
    .io_enqData_2_emul_data         (_alignedOps_aligner_out_2_bits[57:55]),
    .io_enqData_2_emul_data_orig    (_alignedOps_aligner_out_2_bits[54:52]),
    .io_enqData_2_nfields           (_alignedOps_aligner_out_2_bits[51:49]),
    .io_enqData_2_strict            (_alignedOps_aligner_out_2_bits[48]),
    .io_enqData_2_vl                (_alignedOps_aligner_out_2_bits[47:40]),
    .io_enqData_2_vstart            (_alignedOps_aligner_out_2_bits[39:33]),
    .io_enqData_2_masked            (_alignedOps_aligner_out_2_bits[32]),
    .io_enqData_2_faultOnlyFirst    (_alignedOps_aligner_out_2_bits[31]),
    .io_enqData_2_startCell         (_alignedOps_aligner_out_2_bits[30:23]),
    .io_enqData_2_endCell           (_alignedOps_aligner_out_2_bits[22:15]),
    .io_enqData_2_unreachableCell   (_alignedOps_aligner_out_2_bits[14:7]),
    .io_enqData_2_initAsConstStride (_alignedOps_aligner_out_2_bits[6]),
    .io_enqData_2_bytesPerSegment   (_alignedOps_aligner_out_2_bits[5:0]),
    .io_enqData_3_store             (_alignedOps_aligner_out_3_bits[170]),
    .io_enqData_3_rd                (_alignedOps_aligner_out_3_bits[169:165]),
    .io_enqData_3_op                (_alignedOps_aligner_out_3_bits[164:160]),
    .io_enqData_3_pc                (_alignedOps_aligner_out_3_bits[159:128]),
    .io_enqData_3_addr              (_alignedOps_aligner_out_3_bits[127:96]),
    .io_enqData_3_data              (_alignedOps_aligner_out_3_bits[95:64]),
    .io_enqData_3_elemWidth         (_alignedOps_aligner_out_3_bits[63:61]),
    .io_enqData_3_sew               (_alignedOps_aligner_out_3_bits[60:58]),
    .io_enqData_3_emul_data         (_alignedOps_aligner_out_3_bits[57:55]),
    .io_enqData_3_emul_data_orig    (_alignedOps_aligner_out_3_bits[54:52]),
    .io_enqData_3_nfields           (_alignedOps_aligner_out_3_bits[51:49]),
    .io_enqData_3_strict            (_alignedOps_aligner_out_3_bits[48]),
    .io_enqData_3_vl                (_alignedOps_aligner_out_3_bits[47:40]),
    .io_enqData_3_vstart            (_alignedOps_aligner_out_3_bits[39:33]),
    .io_enqData_3_masked            (_alignedOps_aligner_out_3_bits[32]),
    .io_enqData_3_faultOnlyFirst    (_alignedOps_aligner_out_3_bits[31]),
    .io_enqData_3_startCell         (_alignedOps_aligner_out_3_bits[30:23]),
    .io_enqData_3_endCell           (_alignedOps_aligner_out_3_bits[22:15]),
    .io_enqData_3_unreachableCell   (_alignedOps_aligner_out_3_bits[14:7]),
    .io_enqData_3_initAsConstStride (_alignedOps_aligner_out_3_bits[6]),
    .io_enqData_3_bytesPerSegment   (_alignedOps_aligner_out_3_bits[5:0]),
    .io_nEnqueued                   (_rs_io_nEnqueued),
    .io_nSpace                      (_rs_io_nSpace),
    .io_dataOut_0_store             (_rs_io_dataOut_0_store),
    .io_dataOut_0_rd                (_rs_io_dataOut_0_rd),
    .io_dataOut_0_op                (_rs_io_dataOut_0_op),
    .io_dataOut_0_pc                (_rs_io_dataOut_0_pc),
    .io_dataOut_0_addr              (_rs_io_dataOut_0_addr),
    .io_dataOut_0_data              (_rs_io_dataOut_0_data),
    .io_dataOut_0_elemWidth         (_rs_io_dataOut_0_elemWidth),
    .io_dataOut_0_sew               (_rs_io_dataOut_0_sew),
    .io_dataOut_0_emul_data         (_rs_io_dataOut_0_emul_data),
    .io_dataOut_0_emul_data_orig    (_rs_io_dataOut_0_emul_data_orig),
    .io_dataOut_0_nfields           (_rs_io_dataOut_0_nfields),
    .io_dataOut_0_strict            (_rs_io_dataOut_0_strict),
    .io_dataOut_0_vl                (/* unused */),
    .io_dataOut_0_vstart            (/* unused */),
    .io_dataOut_0_masked            (_rs_io_dataOut_0_masked),
    .io_dataOut_0_faultOnlyFirst    (_rs_io_dataOut_0_faultOnlyFirst),
    .io_dataOut_0_startCell         (_rs_io_dataOut_0_startCell),
    .io_dataOut_0_endCell           (_rs_io_dataOut_0_endCell),
    .io_dataOut_0_unreachableCell   (_rs_io_dataOut_0_unreachableCell),
    .io_dataOut_0_initAsConstStride (_rs_io_dataOut_0_initAsConstStride),
    .io_dataOut_0_bytesPerSegment   (_rs_io_dataOut_0_bytesPerSegment),
    .io_dataOut_1_store             (/* unused */),
    .io_dataOut_1_rd                (/* unused */),
    .io_dataOut_1_op                (/* unused */),
    .io_dataOut_1_pc                (/* unused */),
    .io_dataOut_1_addr              (/* unused */),
    .io_dataOut_1_data              (/* unused */),
    .io_dataOut_1_elemWidth         (/* unused */),
    .io_dataOut_1_sew               (/* unused */),
    .io_dataOut_1_emul_data         (/* unused */),
    .io_dataOut_1_emul_data_orig    (/* unused */),
    .io_dataOut_1_nfields           (/* unused */),
    .io_dataOut_1_strict            (/* unused */),
    .io_dataOut_1_vl                (/* unused */),
    .io_dataOut_1_vstart            (/* unused */),
    .io_dataOut_1_masked            (/* unused */),
    .io_dataOut_1_faultOnlyFirst    (/* unused */),
    .io_dataOut_1_startCell         (/* unused */),
    .io_dataOut_1_endCell           (/* unused */),
    .io_dataOut_1_unreachableCell   (/* unused */),
    .io_dataOut_1_initAsConstStride (/* unused */),
    .io_dataOut_1_bytesPerSegment   (/* unused */),
    .io_dataOut_2_store             (/* unused */),
    .io_dataOut_2_rd                (/* unused */),
    .io_dataOut_2_op                (/* unused */),
    .io_dataOut_2_pc                (/* unused */),
    .io_dataOut_2_addr              (/* unused */),
    .io_dataOut_2_data              (/* unused */),
    .io_dataOut_2_elemWidth         (/* unused */),
    .io_dataOut_2_sew               (/* unused */),
    .io_dataOut_2_emul_data         (/* unused */),
    .io_dataOut_2_emul_data_orig    (/* unused */),
    .io_dataOut_2_nfields           (/* unused */),
    .io_dataOut_2_strict            (/* unused */),
    .io_dataOut_2_vl                (/* unused */),
    .io_dataOut_2_vstart            (/* unused */),
    .io_dataOut_2_masked            (/* unused */),
    .io_dataOut_2_faultOnlyFirst    (/* unused */),
    .io_dataOut_2_startCell         (/* unused */),
    .io_dataOut_2_endCell           (/* unused */),
    .io_dataOut_2_unreachableCell   (/* unused */),
    .io_dataOut_2_initAsConstStride (/* unused */),
    .io_dataOut_2_bytesPerSegment   (/* unused */),
    .io_dataOut_3_store             (/* unused */),
    .io_dataOut_3_rd                (/* unused */),
    .io_dataOut_3_op                (/* unused */),
    .io_dataOut_3_pc                (/* unused */),
    .io_dataOut_3_addr              (/* unused */),
    .io_dataOut_3_data              (/* unused */),
    .io_dataOut_3_elemWidth         (/* unused */),
    .io_dataOut_3_sew               (/* unused */),
    .io_dataOut_3_emul_data         (/* unused */),
    .io_dataOut_3_emul_data_orig    (/* unused */),
    .io_dataOut_3_nfields           (/* unused */),
    .io_dataOut_3_strict            (/* unused */),
    .io_dataOut_3_vl                (/* unused */),
    .io_dataOut_3_vstart            (/* unused */),
    .io_dataOut_3_masked            (/* unused */),
    .io_dataOut_3_faultOnlyFirst    (/* unused */),
    .io_dataOut_3_startCell         (/* unused */),
    .io_dataOut_3_endCell           (/* unused */),
    .io_dataOut_3_unreachableCell   (/* unused */),
    .io_dataOut_3_initAsConstStride (/* unused */),
    .io_dataOut_3_bytesPerSegment   (/* unused */),
    .io_deqReady                    ({2'h0, _rsFfDeq_T}),
    .io_flush                       (rs_io_flush)
  );
  Aligner_171_4 alignedOps_aligner (
    .in_0_valid  (ops_0_valid),
    .in_0_bits
      ({io_req_0_bits_store,
        io_req_0_bits_addr,
        io_req_0_bits_op,
        io_req_0_bits_pc,
        io_busPort_addr_0,
        (|{_ops_uop_isScalar2B_T_3, io_req_0_bits_op == 5'hc})
          ? io_busPort_flt_data_0
          : io_busPort_data_0,
        ops_uop_eew,
        io_rvvState_bits_sew,
        ops_uop_emul_data,
        ops_uop_isMask
          ? 3'h0
          : ops_uop_isWholeReg
              ? {1'h0,
                 _GEN_0 | {_ops_uop_result_emul_data_orig_T_2, 1'h0}
                   | {2{&io_req_0_bits_nfields}}}
              : (|_ops_uop_isTile_T_2)
                  ? (_ops_uop_result_emul_data_orig_emul_tile_T_4
                       ? 3'h2
                       : {2'h0, _ops_uop_result_emul_data_orig_emul_tile_T_2})
                  : (|{_ops_uop_result_emul_data_orig_T_25,
                       _ops_uop_result_emul_data_orig_T_24,
                       _ops_uop_result_emul_data_orig_T_23,
                       _ops_uop_result_faultOnlyFirst_T_1})
                      ? (_ops_uop_result_emul_data_orig_emul_data_T_2
                           ? _ops_uop_result_emul_data_orig_emul_data_T_138
                           : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_11
                             ? _ops_uop_result_emul_data_orig_emul_data_T_147
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_20
                             ? _ops_uop_result_emul_data_orig_emul_data_T_156
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_25
                             ? _ops_uop_result_emul_data_orig_emul_data_T_161
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_2
                           | _ops_uop_result_emul_data_orig_emul_data_T_11
                           | _ops_uop_result_emul_data_orig_emul_data_T_20
                           | _ops_uop_result_emul_data_orig_emul_data_T_25
                             ? 3'h0
                             : io_rvvState_bits_lmul_orig)
                      : io_rvvState_bits_lmul_orig,
        (|_GEN_1) ? 3'h0 : io_req_0_bits_nfields,
        (|{_ops_uop_result_emul_data_orig_T_25, _ops_uop_result_emul_data_orig_T_23})
          & (|io_req_0_bits_bit24To20) & io_busPort_data_0 == 32'h0,
        ops_uop_vl,
        io_rvvState_bits_vstart,
        (|_GEN) & ~io_req_0_bits_vm & ~(|_ops_uop_isTile_T_2),
        ops_uop_faultOnlyFirst,
        (|_GEN) & ~(|_ops_uop_isIndexed_T_4) & ~ops_uop_isRvvStore
          ? (_ops_uop_vecStartCell_T
               ? _ops_uop_vecStartCell_T_1[7:0]
               : (|_ops_uop_isTile_T_2)
                   ? _ops_uop_vecStartCell_T_3[7:0]
                   : _ops_uop_normalStartCell_T_1[7:0])
          : 8'h0,
        _ops_uop_result_unreachableCell_T_7
          | (_ops_uop_result_endCell_T_2 ? _ops_uop_vecUnreachableCell_T[7:0] : 8'h0)
          | (_ops_uop_result_endCell_T_6
               ? (ops_uop_isMask
                    ? {3'h0, _ops_uop_vl_mask_T_3}
                    : ops_uop_isWholeReg
                        ? ops_uop_wholeBytes
                        : (|_ops_uop_isTile_T_2)
                            ? _ops_uop_vecEndCell_T_1[7:0]
                            : _ops_uop_normalEndCell_T_1[7:0])
               : 8'h0)
          | ((|_ops_uop_isIndexed_T_4) | _ops_uop_result_endCell_T_2
             | _ops_uop_result_endCell_T_6
               ? 8'h0
               : ops_uop_scalarBytes),
        _ops_uop_result_unreachableCell_T_7
          | (_ops_uop_result_unreachableCell_T_1
               ? _ops_uop_vecUnreachableCell_T[7:0]
               : 8'h0)
          | ((|_ops_uop_isIndexed_T_4) | _ops_uop_result_unreachableCell_T_1
               ? 8'h0
               : ops_uop_scalarBytes),
        |{_ops_uop_result_emul_data_orig_T_25,
          _ops_uop_result_emul_data_orig_T_23,
          _ops_uop_isIndexed_T_3,
          _ops_uop_isIndexed_T_2,
          _ops_uop_isIndexed_T_1,
          _ops_uop_isIndexed_T},
        _ops_uop_result_bytesPerSegment_T[5:0]}),
    .in_1_valid  (ops_1_valid),
    .in_1_bits
      ({io_req_1_bits_store,
        io_req_1_bits_addr,
        io_req_1_bits_op,
        io_req_1_bits_pc,
        io_busPort_addr_1,
        (|{_ops_uop_isScalar2B_T_8, io_req_1_bits_op == 5'hc})
          ? 32'h0
          : io_busPort_data_1,
        ops_uop_eew_1,
        io_rvvState_bits_sew,
        ops_uop_1_emul_data,
        ops_uop_isMask_1
          ? 3'h0
          : ops_uop_isWholeReg_1
              ? {1'h0,
                 _GEN_6 | {_ops_uop_result_emul_data_orig_T_34, 1'h0}
                   | {2{&io_req_1_bits_nfields}}}
              : (|_ops_uop_isTile_T_5)
                  ? (_ops_uop_result_emul_data_orig_emul_tile_T_9
                       ? 3'h2
                       : {2'h0, _ops_uop_result_emul_data_orig_emul_tile_T_7})
                  : (|{_ops_uop_result_emul_data_orig_T_57,
                       _ops_uop_result_emul_data_orig_T_56,
                       _ops_uop_result_emul_data_orig_T_55,
                       _ops_uop_result_faultOnlyFirst_T_4})
                      ? (_ops_uop_result_emul_data_orig_emul_data_T_47
                           ? _ops_uop_result_emul_data_orig_emul_data_T_138
                           : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_56
                             ? _ops_uop_result_emul_data_orig_emul_data_T_147
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_65
                             ? _ops_uop_result_emul_data_orig_emul_data_T_156
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_70
                             ? _ops_uop_result_emul_data_orig_emul_data_T_161
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_47
                           | _ops_uop_result_emul_data_orig_emul_data_T_56
                           | _ops_uop_result_emul_data_orig_emul_data_T_65
                           | _ops_uop_result_emul_data_orig_emul_data_T_70
                             ? 3'h0
                             : io_rvvState_bits_lmul_orig)
                      : io_rvvState_bits_lmul_orig,
        (|_GEN_7) ? 3'h0 : io_req_1_bits_nfields,
        (|{_ops_uop_result_emul_data_orig_T_57, _ops_uop_result_emul_data_orig_T_55})
          & (|io_req_1_bits_bit24To20) & io_busPort_data_1 == 32'h0,
        ops_uop_1_vl,
        ops_uop_1_vstart,
        (|_GEN_5) & ~io_req_1_bits_vm & ~(|_ops_uop_isTile_T_5),
        ops_uop_1_faultOnlyFirst,
        (|_GEN_5) & ~(|_ops_uop_isIndexed_T_9) & ~ops_uop_isRvvStore_1
          ? (_ops_uop_vecStartCell_T_6
               ? _ops_uop_vecStartCell_T_7[7:0]
               : (|_ops_uop_isTile_T_5)
                   ? _ops_uop_vecStartCell_T_9[7:0]
                   : _ops_uop_normalStartCell_T_3[7:0])
          : 8'h0,
        _ops_uop_result_unreachableCell_T_19
          | (_ops_uop_result_endCell_T_23 ? _ops_uop_vecUnreachableCell_T_1[7:0] : 8'h0)
          | (_ops_uop_result_endCell_T_27
               ? (ops_uop_isMask_1
                    ? {3'h0, _ops_uop_vl_mask_T_7}
                    : ops_uop_isWholeReg_1
                        ? ops_uop_wholeBytes_1
                        : (|_ops_uop_isTile_T_5)
                            ? _ops_uop_vecEndCell_T_6[7:0]
                            : _ops_uop_normalEndCell_T_3[7:0])
               : 8'h0)
          | ((|_ops_uop_isIndexed_T_9) | _ops_uop_result_endCell_T_23
             | _ops_uop_result_endCell_T_27
               ? 8'h0
               : ops_uop_scalarBytes_1),
        _ops_uop_result_unreachableCell_T_19
          | (_ops_uop_result_unreachableCell_T_13
               ? _ops_uop_vecUnreachableCell_T_1[7:0]
               : 8'h0)
          | ((|_ops_uop_isIndexed_T_9) | _ops_uop_result_unreachableCell_T_13
               ? 8'h0
               : ops_uop_scalarBytes_1),
        |{_ops_uop_result_emul_data_orig_T_57,
          _ops_uop_result_emul_data_orig_T_55,
          _ops_uop_isIndexed_T_8,
          _ops_uop_isIndexed_T_7,
          _ops_uop_isIndexed_T_6,
          _ops_uop_isIndexed_T_5},
        _ops_uop_result_bytesPerSegment_T_1[5:0]}),
    .in_2_valid  (ops_2_valid),
    .in_2_bits
      ({io_req_2_bits_store,
        io_req_2_bits_addr,
        io_req_2_bits_op,
        io_req_2_bits_pc,
        io_busPort_addr_2,
        (|{_ops_uop_isScalar2B_T_13, io_req_2_bits_op == 5'hc})
          ? 32'h0
          : io_busPort_data_2,
        ops_uop_eew_2,
        io_rvvState_bits_sew,
        ops_uop_2_emul_data,
        ops_uop_isMask_2
          ? 3'h0
          : ops_uop_isWholeReg_2
              ? {1'h0,
                 _GEN_10 | {_ops_uop_result_emul_data_orig_T_66, 1'h0}
                   | {2{&io_req_2_bits_nfields}}}
              : (|_ops_uop_isTile_T_8)
                  ? (_ops_uop_result_emul_data_orig_emul_tile_T_14
                       ? 3'h2
                       : {2'h0, _ops_uop_result_emul_data_orig_emul_tile_T_12})
                  : (|{_ops_uop_result_emul_data_orig_T_89,
                       _ops_uop_result_emul_data_orig_T_88,
                       _ops_uop_result_emul_data_orig_T_87,
                       _ops_uop_result_faultOnlyFirst_T_7})
                      ? (_ops_uop_result_emul_data_orig_emul_data_T_92
                           ? _ops_uop_result_emul_data_orig_emul_data_T_138
                           : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_101
                             ? _ops_uop_result_emul_data_orig_emul_data_T_147
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_110
                             ? _ops_uop_result_emul_data_orig_emul_data_T_156
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_115
                             ? _ops_uop_result_emul_data_orig_emul_data_T_161
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_92
                           | _ops_uop_result_emul_data_orig_emul_data_T_101
                           | _ops_uop_result_emul_data_orig_emul_data_T_110
                           | _ops_uop_result_emul_data_orig_emul_data_T_115
                             ? 3'h0
                             : io_rvvState_bits_lmul_orig)
                      : io_rvvState_bits_lmul_orig,
        (|_GEN_11) ? 3'h0 : io_req_2_bits_nfields,
        (|{_ops_uop_result_emul_data_orig_T_89, _ops_uop_result_emul_data_orig_T_87})
          & (|io_req_2_bits_bit24To20) & io_busPort_data_2 == 32'h0,
        ops_uop_2_vl,
        ops_uop_2_vstart,
        (|_GEN_9) & ~io_req_2_bits_vm & ~(|_ops_uop_isTile_T_8),
        ops_uop_2_faultOnlyFirst,
        (|_GEN_9) & ~(|_ops_uop_isIndexed_T_14) & ~ops_uop_isRvvStore_2
          ? (_ops_uop_vecStartCell_T_12
               ? _ops_uop_vecStartCell_T_13[7:0]
               : (|_ops_uop_isTile_T_8)
                   ? _ops_uop_vecStartCell_T_15[7:0]
                   : _ops_uop_normalStartCell_T_5[7:0])
          : 8'h0,
        _ops_uop_result_unreachableCell_T_31
          | (_ops_uop_result_endCell_T_44 ? _ops_uop_vecUnreachableCell_T_2[7:0] : 8'h0)
          | (_ops_uop_result_endCell_T_48
               ? (ops_uop_isMask_2
                    ? {3'h0, _ops_uop_vl_mask_T_11}
                    : ops_uop_isWholeReg_2
                        ? ops_uop_wholeBytes_2
                        : (|_ops_uop_isTile_T_8)
                            ? _ops_uop_vecEndCell_T_11[7:0]
                            : _ops_uop_normalEndCell_T_5[7:0])
               : 8'h0)
          | ((|_ops_uop_isIndexed_T_14) | _ops_uop_result_endCell_T_44
             | _ops_uop_result_endCell_T_48
               ? 8'h0
               : ops_uop_scalarBytes_2),
        _ops_uop_result_unreachableCell_T_31
          | (_ops_uop_result_unreachableCell_T_25
               ? _ops_uop_vecUnreachableCell_T_2[7:0]
               : 8'h0)
          | ((|_ops_uop_isIndexed_T_14) | _ops_uop_result_unreachableCell_T_25
               ? 8'h0
               : ops_uop_scalarBytes_2),
        |{_ops_uop_result_emul_data_orig_T_89,
          _ops_uop_result_emul_data_orig_T_87,
          _ops_uop_isIndexed_T_13,
          _ops_uop_isIndexed_T_12,
          _ops_uop_isIndexed_T_11,
          _ops_uop_isIndexed_T_10},
        _ops_uop_result_bytesPerSegment_T_2[5:0]}),
    .in_3_valid  (ops_3_valid),
    .in_3_bits
      ({io_req_3_bits_store,
        io_req_3_bits_addr,
        io_req_3_bits_op,
        io_req_3_bits_pc,
        io_busPort_addr_3,
        (|{_ops_uop_isScalar2B_T_18, io_req_3_bits_op == 5'hc})
          ? 32'h0
          : io_busPort_data_3,
        ops_uop_eew_3,
        io_rvvState_bits_sew,
        ops_uop_3_emul_data,
        ops_uop_isMask_3
          ? 3'h0
          : ops_uop_isWholeReg_3
              ? {1'h0,
                 _GEN_14 | {_ops_uop_result_emul_data_orig_T_98, 1'h0}
                   | {2{&io_req_3_bits_nfields}}}
              : (|_ops_uop_isTile_T_11)
                  ? (_ops_uop_result_emul_data_orig_emul_tile_T_19
                       ? 3'h2
                       : {2'h0, _ops_uop_result_emul_data_orig_emul_tile_T_17})
                  : (|{_ops_uop_result_emul_data_orig_T_121,
                       _ops_uop_result_emul_data_orig_T_120,
                       _ops_uop_result_emul_data_orig_T_119,
                       _ops_uop_result_faultOnlyFirst_T_10})
                      ? (_ops_uop_result_emul_data_orig_emul_data_T_137
                           ? _ops_uop_result_emul_data_orig_emul_data_T_138
                           : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_146
                             ? _ops_uop_result_emul_data_orig_emul_data_T_147
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_155
                             ? _ops_uop_result_emul_data_orig_emul_data_T_156
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_160
                             ? _ops_uop_result_emul_data_orig_emul_data_T_161
                             : 3'h0)
                        | (_ops_uop_result_emul_data_orig_emul_data_T_137
                           | _ops_uop_result_emul_data_orig_emul_data_T_146
                           | _ops_uop_result_emul_data_orig_emul_data_T_155
                           | _ops_uop_result_emul_data_orig_emul_data_T_160
                             ? 3'h0
                             : io_rvvState_bits_lmul_orig)
                      : io_rvvState_bits_lmul_orig,
        (|_GEN_15) ? 3'h0 : io_req_3_bits_nfields,
        (|{_ops_uop_result_emul_data_orig_T_121, _ops_uop_result_emul_data_orig_T_119})
          & (|io_req_3_bits_bit24To20) & io_busPort_data_3 == 32'h0,
        ops_uop_3_vl,
        ops_uop_3_vstart,
        (|_GEN_13) & ~io_req_3_bits_vm & ~(|_ops_uop_isTile_T_11),
        ops_uop_3_faultOnlyFirst,
        (|_GEN_13) & ~(|_ops_uop_isIndexed_T_19) & ~ops_uop_isRvvStore_3
          ? (_ops_uop_vecStartCell_T_18
               ? _ops_uop_vecStartCell_T_19[7:0]
               : (|_ops_uop_isTile_T_11)
                   ? _ops_uop_vecStartCell_T_21[7:0]
                   : _ops_uop_normalStartCell_T_7[7:0])
          : 8'h0,
        _ops_uop_result_unreachableCell_T_43
          | (_ops_uop_result_endCell_T_65 ? _ops_uop_vecUnreachableCell_T_3[7:0] : 8'h0)
          | (_ops_uop_result_endCell_T_69
               ? (ops_uop_isMask_3
                    ? {3'h0, _ops_uop_vl_mask_T_15}
                    : ops_uop_isWholeReg_3
                        ? ops_uop_wholeBytes_3
                        : (|_ops_uop_isTile_T_11)
                            ? _ops_uop_vecEndCell_T_16[7:0]
                            : _ops_uop_normalEndCell_T_7[7:0])
               : 8'h0)
          | ((|_ops_uop_isIndexed_T_19) | _ops_uop_result_endCell_T_65
             | _ops_uop_result_endCell_T_69
               ? 8'h0
               : ops_uop_scalarBytes_3),
        _ops_uop_result_unreachableCell_T_43
          | (_ops_uop_result_unreachableCell_T_37
               ? _ops_uop_vecUnreachableCell_T_3[7:0]
               : 8'h0)
          | ((|_ops_uop_isIndexed_T_19) | _ops_uop_result_unreachableCell_T_37
               ? 8'h0
               : ops_uop_scalarBytes_3),
        |{_ops_uop_result_emul_data_orig_T_121,
          _ops_uop_result_emul_data_orig_T_119,
          _ops_uop_isIndexed_T_18,
          _ops_uop_isIndexed_T_17,
          _ops_uop_isIndexed_T_16,
          _ops_uop_isIndexed_T_15},
        _ops_uop_result_bytesPerSegment_T_3[5:0]}),
    .out_0_valid (_alignedOps_aligner_out_0_valid),
    .out_0_bits  (_alignedOps_aligner_out_0_bits),
    .out_1_valid (_alignedOps_aligner_out_1_valid),
    .out_1_bits  (_alignedOps_aligner_out_1_bits),
    .out_2_valid (_alignedOps_aligner_out_2_valid),
    .out_2_bits  (_alignedOps_aligner_out_2_bits),
    .out_3_valid (_alignedOps_aligner_out_3_valid),
    .out_3_bits  (_alignedOps_aligner_out_3_bits)
  );

  // slot  |  跟踪一组访存操作的地址、字节掩码和返回数据
  LsuSuperSlot slot (
    .clock                                 (clock),
    .reset                                 (reset),
    .io_uop_ready                          (_slot_io_uop_ready),
    .io_uop_valid                          (slot_io_uop_valid),
    .io_uop_bits_store                     (_rs_io_dataOut_0_store),
    .io_uop_bits_rd                        (_rs_io_dataOut_0_rd),
    .io_uop_bits_op                        (_rs_io_dataOut_0_op),
    .io_uop_bits_pc                        (_rs_io_dataOut_0_pc),
    .io_uop_bits_addr                      (_rs_io_dataOut_0_addr),
    .io_uop_bits_data                      (_rs_io_dataOut_0_data),
    .io_uop_bits_elemWidth                 (_rs_io_dataOut_0_elemWidth),
    .io_uop_bits_sew                       (_rs_io_dataOut_0_sew),
    .io_uop_bits_emul_data                 (_rs_io_dataOut_0_emul_data),
    .io_uop_bits_emul_data_orig            (_rs_io_dataOut_0_emul_data_orig),
    .io_uop_bits_nfields                   (_rs_io_dataOut_0_nfields),
    .io_uop_bits_strict                    (_rs_io_dataOut_0_strict),
    .io_uop_bits_masked                    (_rs_io_dataOut_0_masked),
    .io_uop_bits_faultOnlyFirst            (_rs_io_dataOut_0_faultOnlyFirst),
    .io_uop_bits_startCell                 (_rs_io_dataOut_0_startCell),
    .io_uop_bits_endCell                   (_rs_io_dataOut_0_endCell),
    .io_uop_bits_unreachableCell           (_rs_io_dataOut_0_unreachableCell),
    .io_uop_bits_initAsConstStride         (_rs_io_dataOut_0_initAsConstStride),
    .io_uop_bits_bytesPerSegment           (_rs_io_dataOut_0_bytesPerSegment),
    .io_vectorData_ready                   (io_rvv2lsu_0_ready),
    .io_vectorData_valid                   (io_rvv2lsu_0_valid),
    .io_vectorData_bits_idx_valid          (io_rvv2lsu_0_bits_idx_valid),
    .io_vectorData_bits_idx_bits_data      (io_rvv2lsu_0_bits_idx_bits_data),
    .io_vectorData_bits_vregfile_valid     (io_rvv2lsu_0_bits_vregfile_valid),
    .io_vectorData_bits_vregfile_bits_data (io_rvv2lsu_0_bits_vregfile_bits_data),
    .io_vectorData_bits_mask_valid         (io_rvv2lsu_0_bits_mask_valid),
    .io_vectorData_bits_mask_bits          (io_rvv2lsu_0_bits_mask_bits),
    .io_busReq_ready                       (io_tlul_a_ready),
    .io_busReq_valid                       (io_tlul_a_valid),
    .io_busReq_bits_txid                   (_slot_io_busReq_bits_txid),
    .io_busReq_bits_req_rowAddr            (_slot_io_busReq_bits_req_rowAddr),
    .io_busReq_bits_req_offset             (_slot_io_busReq_bits_req_offset),
    .io_busReq_bits_req_size               (_slot_io_busReq_bits_req_size),
    .io_busReq_bits_req_write              (_slot_io_busReq_bits_req_write),
    .io_busReq_bits_req_wdata              (io_tlul_a_bits_data),
    .io_busReq_bits_req_wmask              (io_tlul_a_bits_mask),
    .io_busResp_valid
      (io_tlul_d_valid & ~(io_tlul_d_bits_source[3])),
    .io_busResp_bits_txid                  (io_tlul_d_bits_source[2:0]),
    .io_busResp_bits_rdata                 (io_tlul_d_bits_data),
    .io_busResp_bits_fault                 (io_tlul_d_bits_error),
    .io_intWriteback_valid                 (io_rd_valid),
    .io_intWriteback_bits_addr             (io_rd_bits_addr),
    .io_intWriteback_bits_data             (io_rd_bits_data),
    .io_floatWriteback_valid               (io_rd_flt_valid),
    .io_floatWriteback_bits_addr           (io_rd_flt_bits_addr),
    .io_floatWriteback_bits_data           (io_rd_flt_bits_data),
    .io_vectorWriteback_ready              (io_lsu2rvv_0_ready),
    .io_vectorWriteback_valid              (io_lsu2rvv_0_valid),
    .io_vectorWriteback_bits_addr          (io_lsu2rvv_0_bits_addr),
    .io_vectorWriteback_bits_data          (io_lsu2rvv_0_bits_data),
    .io_vectorWriteback_bits_last          (io_lsu2rvv_0_bits_last),
    .io_vectorWriteback_bits_ff_tail_index (io_lsu2rvv_0_bits_ff_tail_index),
    .io_vmeData_ready                      (io_vme2lsu_ready),
    .io_vmeData_valid                      (io_vme2lsu_valid),
    .io_vmeData_bits_data                  (io_vme2lsu_bits_data),
    .io_vmeWriteback_ready                 (io_lsu2vme_ready),
    .io_vmeWriteback_valid                 (io_lsu2vme_valid),
    .io_vmeWriteback_bits_data             (io_lsu2vme_bits_data),
    .io_pc                                 (io_storeComplete_bits),
    .io_active                             (_slot_io_active),
    .io_storeComplete                      (io_storeComplete_valid),
    .io_fault_valid                        (_slot_io_fault_valid),
    .io_fault_bits_write                   (io_fault_bits_write),
    .io_fault_bits_addr                    (io_fault_bits_addr),
    .io_fault_bits_epc                     (io_fault_bits_epc),
    .io_fault_bits_vstart_valid            (io_fault_bits_vstart_valid),
    .io_fault_bits_vstart_bits             (io_fault_bits_vstart_bits),
    .io_vlUpdate_valid                     (_slot_io_vlUpdate_valid),
    .io_vlUpdate_bits                      (_slot_io_vlUpdate_bits),
    .io_ffActive                           (_slot_io_ffActive)
  );
  assign io_req_0_ready = io_req_0_ready_0;
  assign io_req_1_ready = io_req_1_ready_0;
  assign io_req_2_ready = io_req_2_ready_0;
  assign io_req_3_ready = io_req_3_ready_0;
  assign io_tlul_a_bits_opcode = _slot_io_busReq_bits_req_write ? 3'h1 : 3'h4;
  assign io_tlul_a_bits_size =
    {1'h0,
     _slot_io_busReq_bits_req_size[0]
       ? 3'h0
       : _slot_io_busReq_bits_req_size[1]
           ? 3'h1
           : _slot_io_busReq_bits_req_size[2]
               ? 3'h2
               : _slot_io_busReq_bits_req_size[3]
                   ? 3'h3
                   : {2'h2, ~(_slot_io_busReq_bits_req_size[4])}};
  assign io_tlul_a_bits_source = {3'h0, _slot_io_busReq_bits_txid};
  assign io_tlul_a_bits_address =
    {_slot_io_busReq_bits_req_rowAddr, _slot_io_busReq_bits_req_offset};
  assign io_flush_valid = flushCmd_valid;
  assign io_flush_pcNext = flushCmd_bits_pcNext;
  assign io_fault_valid = fireNewFault;
  assign io_vlUpdate_valid = vlUpdateReg_pipe_v & ~isFlushing & ~io_pipelineFlush;
  assign io_vlUpdate_bits = vlUpdateReg_pipe_b;
  assign io_ffLoadActive = (|rsFfCount) | _slot_io_ffActive | vlUpdateReg_pipe_v;
  assign io_queueCapacity = _rs_io_nSpace;
  assign io_active =
    (|_rs_io_nEnqueued) | _slot_io_active | flushCmd_valid | isFaulted | isFlushing;
endmodule
