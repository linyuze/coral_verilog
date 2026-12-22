// 原始实现  hdl/chisel/src/common/IndexAllocator.scala
// CoralNPU M4 | IndexAllocatorShifting_1 | Chisel
module IndexAllocatorShifting_1(
  input        clock,
               reset,
               io_alloc_ready,
  output       io_alloc_valid,
  output [2:0] io_alloc_bits,
  input        io_free_valid,
  input  [2:0] io_free_bits
);

  reg  [2:0] state_regs_0;
  reg  [2:0] state_regs_1;
  reg  [2:0] state_regs_2;
  reg  [2:0] state_regs_3;
  reg  [2:0] state_regs_4;
  reg  [2:0] state_regs_5;
  reg  [2:0] state_regs_6;
  reg  [2:0] state_regs_7;
  reg  [3:0] state_nAvail;
  reg        state_isNonEmpty;
  wire       _state_precondition_T_11 = state_nAvail > 4'h2;
  wire       _state_precondition_T_13 = state_nAvail > 4'h4;
  wire       _state_precondition_T_14 = state_nAvail > 4'h5;
  wire       _state_precondition_T_15 = state_nAvail > 4'h6;
  wire       io_alloc_valid_0 = state_isNonEmpty | io_free_valid;
  wire       _state_T_74 = io_alloc_ready & io_alloc_valid_0;
  wire       _state_T_75 = ~(state_nAvail[3]) & io_free_valid;
  wire       _state_T_3 = _state_T_74 & ~_state_T_75;
  wire       _state_T_72 = ~_state_T_74 & _state_T_75;
  wire       _state_T_77 = _state_T_74 & _state_T_75 & state_isNonEmpty;
  wire       _state_T_80 = state_nAvail[3] & io_free_valid;
  wire       _state_defaultSel_T_2 = _state_T_3 | _state_T_72 | _state_T_77 | _state_T_80;
  wire       _GEN = _state_T_3 & state_isNonEmpty & state_nAvail < 4'h9;
  wire       _GEN_0 = _state_T_77 & ~(state_nAvail[3]);
  wire       _GEN_1 = _state_T_72 & ~(state_nAvail[3]);
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      state_regs_0 <= 3'h0;
      state_regs_1 <= 3'h1;
      state_regs_2 <= 3'h2;
      state_regs_3 <= 3'h3;
      state_regs_4 <= 3'h4;
      state_regs_5 <= 3'h5;
      state_regs_6 <= 3'h6;
      state_regs_7 <= 3'h7;
      state_nAvail <= 4'h8;
      state_isNonEmpty <= 1'h1;
    end
    else begin
      state_regs_0 <=
        (_GEN ? ((|(state_nAvail[3:1])) ? state_regs_1 : state_regs_0) : 3'h0)
        | (_GEN_1 ? (state_nAvail[2:0] == (3'h0) ? io_free_bits : state_regs_0) : 3'h0)
        | (_GEN_0 ? io_free_bits : 3'h0) | (_state_defaultSel_T_2 ? 3'h0 : state_regs_0);
      state_regs_1 <=
        (_GEN ? (_state_precondition_T_11 ? state_regs_2 : state_regs_1) : 3'h0)
        | (_GEN_1 ? (state_nAvail[2:0] == (3'h1) ? io_free_bits : state_regs_1) : 3'h0)
        | (_GEN_0 ? state_regs_1 : 3'h0) | (_state_defaultSel_T_2 ? 3'h0 : state_regs_1);
      state_regs_2 <=
        (_GEN ? ((|(state_nAvail[3:2])) ? state_regs_3 : state_regs_2) : 3'h0)
        | (_GEN_1 ? (state_nAvail[2:0] == (3'h2) ? io_free_bits : state_regs_2) : 3'h0)
        | (_GEN_0 ? state_regs_2 : 3'h0) | (_state_defaultSel_T_2 ? 3'h0 : state_regs_2);
      state_regs_3 <=
        (_GEN ? (_state_precondition_T_13 ? state_regs_4 : state_regs_3) : 3'h0)
        | (_GEN_1 ? (state_nAvail[2:0] == (3'h3) ? io_free_bits : state_regs_3) : 3'h0)
        | (_GEN_0 ? state_regs_3 : 3'h0) | (_state_defaultSel_T_2 ? 3'h0 : state_regs_3);
      state_regs_4 <=
        (_GEN ? (_state_precondition_T_14 ? state_regs_5 : state_regs_4) : 3'h0)
        | (_GEN_1 ? (state_nAvail[2:0] == (3'h4) ? io_free_bits : state_regs_4) : 3'h0)
        | (_GEN_0 ? state_regs_4 : 3'h0) | (_state_defaultSel_T_2 ? 3'h0 : state_regs_4);
      state_regs_5 <=
        (_GEN ? (_state_precondition_T_15 ? state_regs_6 : state_regs_5) : 3'h0)
        | (_GEN_1 ? (state_nAvail[2:0] == (3'h5) ? io_free_bits : state_regs_5) : 3'h0)
        | (_GEN_0 ? state_regs_5 : 3'h0) | (_state_defaultSel_T_2 ? 3'h0 : state_regs_5);
      state_regs_6 <=
        (_GEN ? (state_nAvail[3] ? state_regs_7 : state_regs_6) : 3'h0)
        | (_GEN_1 ? (state_nAvail[2:0] == (3'h6) ? io_free_bits : state_regs_6) : 3'h0)
        | (_GEN_0 ? state_regs_6 : 3'h0) | (_state_defaultSel_T_2 ? 3'h0 : state_regs_6);
      state_regs_7 <=
        (_GEN ? state_regs_7 : 3'h0)
        | (_GEN_1 ? ((&(state_nAvail[2:0])) ? io_free_bits : state_regs_7) : 3'h0)
        | (_GEN_0 ? state_regs_7 : 3'h0) | (_state_defaultSel_T_2 ? 3'h0 : state_regs_7);
      state_nAvail <=
        (_GEN ? state_nAvail - 4'h1 : 4'h0) | (_GEN_1 ? state_nAvail + 4'h1 : 4'h0)
        | (_GEN_0 ? state_nAvail : 4'h0) | (_state_defaultSel_T_2 ? 4'h0 : state_nAvail);
      state_isNonEmpty <=
        _GEN & (|(state_nAvail[3:1])) | _state_T_72 & ~(state_nAvail[3]) | _GEN_0
        & state_isNonEmpty | ~_state_defaultSel_T_2 & state_isNonEmpty;
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  assign io_alloc_valid = io_alloc_valid_0;
  assign io_alloc_bits = state_isNonEmpty ? state_regs_0 : io_free_bits;
endmodule
