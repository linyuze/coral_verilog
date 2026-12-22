// 原始实现  hdl/chisel/src/common/IndexAllocator.scala
// CoralNPU M4 | IndexAllocatorShifting | Chisel
module IndexAllocatorShifting(
  input  clock,
         reset,
         io_alloc_ready,
  output io_alloc_valid,
         io_alloc_bits,
  input  io_free_valid,
         io_free_bits
);

  reg        state_regs_0;
  reg        state_regs_1;
  reg  [1:0] state_nAvail;
  reg        state_isNonEmpty;
  wire       io_alloc_valid_0 = state_isNonEmpty | io_free_valid;
  wire       _state_T_14 = io_alloc_ready & io_alloc_valid_0;
  wire       _state_T_15 = ~(state_nAvail[1]) & io_free_valid;
  wire       _state_T_3 = _state_T_14 & ~_state_T_15;
  wire       _state_T_12 = ~_state_T_14 & _state_T_15;
  wire       _state_T_17 = _state_T_14 & _state_T_15 & state_isNonEmpty;
  wire       _state_T_20 = state_nAvail[1] & io_free_valid;
  wire       _state_defaultSel_T_2 = _state_T_3 | _state_T_12 | _state_T_17 | _state_T_20;
  wire       _GEN = _state_T_3 & state_isNonEmpty & state_nAvail != 2'h3;
  wire       _GEN_0 = _state_T_17 & ~(state_nAvail[1]);
  wire       _GEN_1 = _state_T_12 & ~(state_nAvail[1]);
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      state_regs_0 <= 1'h0;
      state_regs_1 <= 1'h1;
      state_nAvail <= 2'h2;
      state_isNonEmpty <= 1'h1;
    end
    else begin
      state_regs_0 <=
        _GEN & (state_nAvail[1] ? state_regs_1 : state_regs_0) | _GEN_1
        & (state_nAvail[0] ? state_regs_0 : io_free_bits) | _GEN_0 & io_free_bits
        | ~_state_defaultSel_T_2 & state_regs_0;
      state_regs_1 <=
        _GEN & state_regs_1 | _GEN_1 & (state_nAvail[0] ? io_free_bits : state_regs_1)
        | _GEN_0 & state_regs_1 | ~_state_defaultSel_T_2 & state_regs_1;
      state_nAvail <=
        (_GEN ? state_nAvail - 2'h1 : 2'h0) | (_GEN_1 ? state_nAvail + 2'h1 : 2'h0)
        | (_GEN_0 ? state_nAvail : 2'h0) | (_state_defaultSel_T_2 ? 2'h0 : state_nAvail);
      state_isNonEmpty <=
        _GEN & state_nAvail[1] | _state_T_12 & ~(state_nAvail[1]) | _GEN_0
        & state_isNonEmpty | ~_state_defaultSel_T_2 & state_isNonEmpty;
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  assign io_alloc_valid = io_alloc_valid_0;
  assign io_alloc_bits = state_isNonEmpty ? state_regs_0 : io_free_bits;
endmodule
