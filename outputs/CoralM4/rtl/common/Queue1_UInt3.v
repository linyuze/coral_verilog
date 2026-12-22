// CoralNPU M4 | Queue1_UInt3 | Chisel
module Queue1_UInt3(
  input        clock,
               reset,
               io_enq_valid,
  input  [2:0] io_enq_bits,
  input        io_deq_ready,
  output       io_deq_valid,
  output [2:0] io_deq_bits
);

  wire       io_enq_ready;
  reg        full;
  wire       do_enq = io_enq_ready & io_enq_valid;
  assign io_enq_ready = io_deq_ready | ~full;
  reg  [2:0] ram;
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
  assign io_deq_valid = full;
  assign io_deq_bits = ram;
endmodule
