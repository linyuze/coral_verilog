// CoralNPU M4 | Queue1_AxiAddress | Chisel
module Queue1_AxiAddress(
  input         clock,
                reset,
  output        io_enq_ready,
  input         io_enq_valid,
  input  [31:0] io_enq_bits_addr,
  input  [2:0]  io_enq_bits_prot,
  input  [5:0]  io_enq_bits_id,
  input  [2:0]  io_enq_bits_size,
  input         io_deq_ready,
  output        io_deq_valid,
  output [31:0] io_deq_bits_addr,
  output [2:0]  io_deq_bits_prot,
  output [5:0]  io_deq_bits_id,
  output [7:0]  io_deq_bits_len,
  output [2:0]  io_deq_bits_size,
  output [1:0]  io_deq_bits_burst
);

  reg  [66:0] ram;
  wire        io_enq_ready_0;
  reg         full;
  wire        do_enq = io_enq_ready_0 & io_enq_valid;
  assign io_enq_ready_0 = io_deq_ready | ~full;
  always @(posedge clock or posedge reset) begin
    if (reset)
      full <= 1'h0;
    else if (~(do_enq == (io_deq_ready & full)))
      full <= do_enq;
  end // always @(posedge, posedge)
  always @(posedge clock) begin
    if (do_enq)
      ram <=
        {io_enq_bits_addr,
         io_enq_bits_prot,
         io_enq_bits_id,
         8'h0,
         io_enq_bits_size,
         15'h2000};
  end // always @(posedge)

 // ENABLE_INITIAL_REG_
  assign io_enq_ready = io_enq_ready_0;
  assign io_deq_valid = full;
  assign io_deq_bits_addr = ram[66:35];
  assign io_deq_bits_prot = ram[34:32];
  assign io_deq_bits_id = ram[31:26];
  assign io_deq_bits_len = ram[25:18];
  assign io_deq_bits_size = ram[17:15];
  assign io_deq_bits_burst = ram[14:13];
endmodule
