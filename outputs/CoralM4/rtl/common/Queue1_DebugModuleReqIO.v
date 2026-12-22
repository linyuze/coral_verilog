// CoralNPU M4 | Queue1_DebugModuleReqIO | Chisel
module Queue1_DebugModuleReqIO(
  input         clock,
                reset,
  output        io_enq_ready,
  input         io_enq_valid,
  input  [31:0] io_enq_bits_address,
                io_enq_bits_data,
  input  [1:0]  io_enq_bits_op,
  input         io_deq_ready,
  output        io_deq_valid,
  output [31:0] io_deq_bits_address,
                io_deq_bits_data,
  output [1:0]  io_deq_bits_op
);

  reg  [65:0] ram;
  reg         full;
  wire        do_enq = ~full & io_enq_valid;
  always @(posedge clock or posedge reset) begin
    if (reset)
      full <= 1'h0;
    else if (~(do_enq == (io_deq_ready & full)))
      full <= do_enq;
  end // always @(posedge, posedge)
  always @(posedge clock) begin
    if (do_enq)
      ram <= {io_enq_bits_address, io_enq_bits_data, io_enq_bits_op};
  end // always @(posedge)

 // ENABLE_INITIAL_REG_
  assign io_enq_ready = ~full;
  assign io_deq_valid = full;
  assign io_deq_bits_address = ram[65:34];
  assign io_deq_bits_data = ram[33:2];
  assign io_deq_bits_op = ram[1:0];
endmodule
