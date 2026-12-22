// CoralNPU M4 | Queue1_AxiWriteData | Chisel
module Queue1_AxiWriteData(
  input          clock,
                 reset,
  output         io_enq_ready,
  input          io_enq_valid,
  input  [127:0] io_enq_bits_data,
  input  [15:0]  io_enq_bits_strb,
  input          io_deq_ready,
  output         io_deq_valid,
  output [127:0] io_deq_bits_data,
  output         io_deq_bits_last,
  output [15:0]  io_deq_bits_strb
);

  reg  [144:0] ram;
  wire         io_enq_ready_0;
  reg          full;
  wire         do_enq = io_enq_ready_0 & io_enq_valid;
  assign io_enq_ready_0 = io_deq_ready | ~full;
  always @(posedge clock or posedge reset) begin
    if (reset)
      full <= 1'h0;
    else if (~(do_enq == (io_deq_ready & full)))
      full <= do_enq;
  end // always @(posedge, posedge)
  always @(posedge clock) begin
    if (do_enq)
      ram <= {io_enq_bits_data, 1'h1, io_enq_bits_strb};
  end // always @(posedge)

 // ENABLE_INITIAL_REG_
  assign io_enq_ready = io_enq_ready_0;
  assign io_deq_valid = full;
  assign io_deq_bits_data = ram[144:17];
  assign io_deq_bits_last = ram[16];
  assign io_deq_bits_strb = ram[15:0];
endmodule
