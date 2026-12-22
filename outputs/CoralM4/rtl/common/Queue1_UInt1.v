// CoralNPU M4 | Queue1_UInt1 | Chisel
module Queue1_UInt1(
  input  clock,
         reset,
  output io_enq_ready,
  input  io_enq_valid,
         io_enq_bits,
         io_deq_ready,
  output io_deq_valid,
         io_deq_bits
);

  reg  full;
  wire do_enq = ~full & io_enq_valid;
  reg  ram;
  always @(posedge clock or posedge reset) begin
    if (reset)
      full <= 1'h0;
    else if (~(do_enq == (io_deq_ready & full)))
      full <= do_enq;
  end // always @(posedge, posedge)
  always @(posedge clock) begin
    if (do_enq)
      ram <= io_enq_bits;
  end // always @(posedge)

 // ENABLE_INITIAL_REG_
  assign io_enq_ready = ~full;
  assign io_deq_valid = full;
  assign io_deq_bits = ram;
endmodule
