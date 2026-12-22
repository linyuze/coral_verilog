// 原始实现  hdl/chisel/src/coralnpu/CoreTlulCSR.scala
// 直接子实例  Queue1_DebugModuleRspIO ×1
// CoralNPU M4 | CoreTlulCSR | Chisel
module CoreTlulCSR(
  input          clock,
                 reset,
  output         io_tl_a_ready,
  input          io_tl_a_valid,
  input  [2:0]   io_tl_a_bits_opcode,
  input  [3:0]   io_tl_a_bits_size,
  input  [6:0]   io_tl_a_bits_source,
  input  [11:0]  io_tl_a_bits_address,
  input  [15:0]  io_tl_a_bits_mask,
  input  [127:0] io_tl_a_bits_data,
  input          io_tl_d_ready,
  output         io_tl_d_valid,
  output [2:0]   io_tl_d_bits_opcode,
  output [3:0]   io_tl_d_bits_size,
  output [6:0]   io_tl_d_bits_source,
  output [127:0] io_tl_d_bits_data,
  output         io_tl_d_bits_error,
                 io_reset,
                 io_cg,
  output [31:0]  io_pcStart,
  input  [31:0]  io_bootAddr,
  input          io_halted,
                 io_fault,
  input  [31:0]  io_coralnpu_csr_value_0,
                 io_coralnpu_csr_value_1,
                 io_coralnpu_csr_value_2,
                 io_coralnpu_csr_value_3,
                 io_coralnpu_csr_value_4,
                 io_coralnpu_csr_value_5,
                 io_coralnpu_csr_value_6,
                 io_coralnpu_csr_value_7,
                 io_coralnpu_csr_value_8,
  input          io_debug_req_ready,
  output         io_debug_req_valid,
  output [31:0]  io_debug_req_bits_address,
                 io_debug_req_bits_data,
  output [1:0]   io_debug_req_bits_op,
  output         io_debug_rsp_ready,
  input          io_debug_rsp_valid,
  input  [31:0]  io_debug_rsp_bits_data,
  input  [1:0]   io_debug_rsp_bits_op
);

  wire         io_tl_a_ready_0;
  wire         _rsp_queue_io_deq_valid;
  wire [31:0]  _rsp_queue_io_deq_bits_data;
  wire [1:0]   _rsp_queue_io_deq_bits_op;
  reg  [31:0]  resetReg;
  reg  [31:0]  pcStartReg;
  reg          bootAddrCapture;
  reg  [31:0]  statusReg;
  reg  [31:0]  debugReqAddrReg;
  reg  [31:0]  debugReqDataReg;
  reg  [1:0]   debugReqOpReg;
  wire         a_fire = io_tl_a_ready_0 & io_tl_a_valid;
  wire         _writeEn_T =
    a_fire & (io_tl_a_bits_opcode == 3'h0 | io_tl_a_bits_opcode == 3'h1);
  wire         isMultiReg = io_tl_a_bits_size > 4'h2;
  wire         subLineValid =
    io_tl_a_bits_address[1:0] == 2'h0
    & (io_tl_a_bits_mask & (16'h1 << io_tl_a_bits_address[3:0]) - 16'h1) == 16'h0;
  reg          req_valid_pulse;
  wire         _writeLineValid_T_4 = io_tl_a_bits_address[11:4] == 8'h81;
  wire         _writeWordValid_T_10 = io_tl_a_bits_address == 12'h814;
  reg          d_valid_reg;
  reg  [2:0]   d_opcode_reg;
  reg  [3:0]   d_size_reg;
  reg  [6:0]   d_source_reg;
  reg  [127:0] d_data_reg;
  reg          d_error_reg;
  wire         hold = d_valid_reg & ~io_tl_d_ready;
  assign io_tl_a_ready_0 = ~d_valid_reg | io_tl_d_ready;
  wire         isGet = io_tl_a_bits_opcode == 3'h4;
  wire         _writeLineValid_T_2 = io_tl_a_bits_address[11:4] == 8'h80;
  wire         _writeWordValid_T_8 = io_tl_a_bits_address == 12'h808;
  wire         _debugReqOpReg_T =
    _writeEn_T
    & (isMultiReg
         ? _writeLineValid_T_2 & subLineValid & (|(io_tl_a_bits_mask[11:8]))
         : _writeWordValid_T_8)
    & (|{~(isMultiReg & (|{io_tl_a_bits_mask[15:12], io_tl_a_bits_mask[7:0]})),
         io_tl_a_bits_data[95:64]}) & io_debug_req_ready;
  wire         _writeWordValid_T_1 = io_tl_a_bits_address == 12'h0;
  wire         _writeWordValid_T_2 = io_tl_a_bits_address == 12'h4;
  wire         _writeWordValid_T_4 = io_tl_a_bits_address == 12'h800;
  wire         _writeWordValid_T_6 = io_tl_a_bits_address == 12'h804;
  wire         _writeLineValid_T = io_tl_a_bits_address[11:4] == 8'h0;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      resetReg <= 32'h3;
      pcStartReg <= 32'h0;
      bootAddrCapture <= 1'h1;
      statusReg <= 32'h0;
      debugReqAddrReg <= 32'h0;
      debugReqDataReg <= 32'h0;
      debugReqOpReg <= 2'h0;
      req_valid_pulse <= 1'h0;
      d_valid_reg <= 1'h0;
      d_opcode_reg <= 3'h0;
      d_size_reg <= 4'h0;
      d_source_reg <= 7'h0;
      d_error_reg <= 1'h0;
    end
    else begin
      if (_writeEn_T
          & (isMultiReg
               ? _writeLineValid_T & subLineValid & (|(io_tl_a_bits_mask[3:0]))
               : _writeWordValid_T_1))
        resetReg <= io_tl_a_bits_data[31:0];
      if (bootAddrCapture)
        pcStartReg <= io_bootAddr;
      else if (_writeEn_T
               & (isMultiReg
                    ? _writeLineValid_T & subLineValid & (|(io_tl_a_bits_mask[7:4]))
                    : _writeWordValid_T_2))
        pcStartReg <= io_tl_a_bits_data[63:32];
      bootAddrCapture <= 1'h0;
      statusReg <= {30'h0, io_fault, io_halted};
      if (_writeEn_T
          & (isMultiReg
               ? _writeLineValid_T_2 & subLineValid & (|(io_tl_a_bits_mask[3:0]))
               : _writeWordValid_T_4))
        debugReqAddrReg <= io_tl_a_bits_data[31:0];
      if (_writeEn_T
          & (isMultiReg
               ? _writeLineValid_T_2 & subLineValid & (|(io_tl_a_bits_mask[7:4]))
               : _writeWordValid_T_6))
        debugReqDataReg <= io_tl_a_bits_data[63:32];
      debugReqOpReg <= _debugReqOpReg_T ? io_tl_a_bits_data[65:64] : 2'h0;
      req_valid_pulse <= _debugReqOpReg_T;
      d_valid_reg <= hold | a_fire;
      if (~hold) begin
        d_opcode_reg <= {2'h0, isGet};
        d_size_reg <= io_tl_a_bits_size;
        d_source_reg <= io_tl_a_bits_source;
        d_error_reg <=
          isGet
            ? ~(_writeWordValid_T_10 | io_tl_a_bits_address == 12'h810
                | io_tl_a_bits_address == 12'h80c | _writeWordValid_T_8
                | _writeWordValid_T_6 | _writeWordValid_T_4
                | io_tl_a_bits_address == 12'h120 | io_tl_a_bits_address == 12'h11c
                | io_tl_a_bits_address == 12'h118 | io_tl_a_bits_address == 12'h114
                | io_tl_a_bits_address == 12'h110 | io_tl_a_bits_address == 12'h10c
                | io_tl_a_bits_address == 12'h108 | io_tl_a_bits_address == 12'h104
                | io_tl_a_bits_address == 12'h100 | io_tl_a_bits_address == 12'h8
                | _writeWordValid_T_2 | _writeWordValid_T_1)
            : ~(isMultiReg
                  ? subLineValid
                    & (_writeLineValid_T_4
                         ? (|(io_tl_a_bits_mask[7:4]))
                         : _writeLineValid_T_2
                             ? (|{io_tl_a_bits_mask[3:0],
                                  io_tl_a_bits_mask[7:4],
                                  io_tl_a_bits_mask[11:8]})
                             : _writeLineValid_T
                               & (|{io_tl_a_bits_mask[3:0], io_tl_a_bits_mask[7:4]}))
                  : _writeWordValid_T_10 | _writeWordValid_T_8 | _writeWordValid_T_6
                    | _writeWordValid_T_4 | _writeWordValid_T_2 | _writeWordValid_T_1);
      end
    end
  end // always @(posedge, posedge)
  wire         _GEN = io_tl_a_bits_address[11:4] == 8'h0;
  wire         _GEN_0 = io_tl_a_bits_address[11:4] == 8'h10;
  wire         _GEN_1 = io_tl_a_bits_address[11:4] == 8'h11;
  wire         _GEN_2 = io_tl_a_bits_address[11:4] == 8'h80;
  wire         _GEN_3 = io_tl_a_bits_address[11:4] == 8'h81;
  always @(posedge clock) begin
    if (~hold)
      d_data_reg <=
        {_GEN_2
           ? _rsp_queue_io_deq_bits_data
           : _GEN_1 ? io_coralnpu_csr_value_7 : _GEN_0 ? io_coralnpu_csr_value_3 : 32'h0,
         _GEN_2
           ? {30'h0, debugReqOpReg}
           : _GEN_1
               ? io_coralnpu_csr_value_6
               : _GEN_0 ? io_coralnpu_csr_value_2 : _GEN ? statusReg : 32'h0,
         _GEN_3
           ? {30'h0, _rsp_queue_io_deq_valid, io_debug_req_ready}
           : _GEN_2
               ? debugReqDataReg
               : _GEN_1
                   ? io_coralnpu_csr_value_5
                   : _GEN_0 ? io_coralnpu_csr_value_1 : _GEN ? pcStartReg : 32'h0,
         _GEN_3
           ? {30'h0, _rsp_queue_io_deq_bits_op}
           : _GEN_2
               ? debugReqAddrReg
               : io_tl_a_bits_address[11:4] == (8'h12)
                   ? io_coralnpu_csr_value_8
                   : _GEN_1
                       ? io_coralnpu_csr_value_4
                       : _GEN_0 ? io_coralnpu_csr_value_0 : _GEN ? resetReg : 32'h0};
  end // always @(posedge)

 // ENABLE_INITIAL_REG_
  Queue1_DebugModuleRspIO rsp_queue (
    .clock            (clock),
    .reset            (reset),
    .io_enq_ready     (io_debug_rsp_ready),
    .io_enq_valid     (io_debug_rsp_valid),
    .io_enq_bits_data (io_debug_rsp_bits_data),
    .io_enq_bits_op   (io_debug_rsp_bits_op),
    .io_deq_ready
      (_writeEn_T
       & (isMultiReg
            ? _writeLineValid_T_4 & subLineValid & (|(io_tl_a_bits_mask[7:4]))
            : _writeWordValid_T_10)
       & (~(isMultiReg & (|{io_tl_a_bits_mask[15:8], io_tl_a_bits_mask[3:0]}))
          | io_tl_a_bits_data[63:32] == 32'h0)),
    .io_deq_valid     (_rsp_queue_io_deq_valid),
    .io_deq_bits_data (_rsp_queue_io_deq_bits_data),
    .io_deq_bits_op   (_rsp_queue_io_deq_bits_op)
  );
  assign io_tl_a_ready = io_tl_a_ready_0;
  assign io_tl_d_valid = d_valid_reg;
  assign io_tl_d_bits_opcode = d_opcode_reg;
  assign io_tl_d_bits_size = d_size_reg;
  assign io_tl_d_bits_source = d_source_reg;
  assign io_tl_d_bits_data = d_data_reg;
  assign io_tl_d_bits_error = d_error_reg;
  assign io_reset = resetReg[0];
  assign io_cg = resetReg[1];
  assign io_pcStart = bootAddrCapture ? io_bootAddr : pcStartReg;
  assign io_debug_req_valid = req_valid_pulse;
  assign io_debug_req_bits_address = debugReqAddrReg;
  assign io_debug_req_bits_data = debugReqDataReg;
  assign io_debug_req_bits_op =
    debugReqOpReg == 2'h0 | debugReqOpReg == 2'h1 | debugReqOpReg == (2'h2)
      ? debugReqOpReg
      : 2'h0;
endmodule
