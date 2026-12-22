// CoralNPU M4 | Queue1_AxiAddressGeneratorBeat | Chisel
module Queue1_AxiAddressGeneratorBeat(
  input         clock,
                reset,
                io_enq_valid,
  input  [31:0] io_enq_bits_addr_addr,
  input  [2:0]  io_enq_bits_addr_prot,
  input  [5:0]  io_enq_bits_addr_id,
  input  [7:0]  io_enq_bits_addr_len,
  input  [2:0]  io_enq_bits_addr_size,
  input  [1:0]  io_enq_bits_addr_burst,
  input         io_enq_bits_addr_lock,
  input  [3:0]  io_enq_bits_addr_cache,
                io_enq_bits_addr_qos,
                io_enq_bits_addr_region,
  input  [31:0] io_enq_bits_wrapMask,
  input         io_deq_ready,
  output        io_deq_valid,
  output [31:0] io_deq_bits_addr_addr,
  output [2:0]  io_deq_bits_addr_prot,
  output [5:0]  io_deq_bits_addr_id,
  output [7:0]  io_deq_bits_addr_len,
  output [2:0]  io_deq_bits_addr_size,
  output [1:0]  io_deq_bits_addr_burst,
  output        io_deq_bits_addr_lock,
  output [3:0]  io_deq_bits_addr_cache,
                io_deq_bits_addr_qos,
                io_deq_bits_addr_region,
  output [31:0] io_deq_bits_wrapMask
);

  reg  [98:0] ram;
  wire        io_enq_ready;
  reg         full;
  wire        do_enq = io_enq_ready & io_enq_valid;
  assign io_enq_ready = io_deq_ready | ~full;
  always @(posedge clock or posedge reset) begin
    if (reset)
      full <= 1'h0;
    else if (~(do_enq == (io_deq_ready & full)))
      full <= do_enq;
  end // always @(posedge, posedge)
  always @(posedge clock) begin
    if (do_enq)
      ram <=
        {io_enq_bits_addr_addr,
         io_enq_bits_addr_prot,
         io_enq_bits_addr_id,
         io_enq_bits_addr_len,
         io_enq_bits_addr_size,
         io_enq_bits_addr_burst,
         io_enq_bits_addr_lock,
         io_enq_bits_addr_cache,
         io_enq_bits_addr_qos,
         io_enq_bits_addr_region,
         io_enq_bits_wrapMask};
  end // always @(posedge)

 // ENABLE_INITIAL_REG_
  assign io_deq_valid = full;
  assign io_deq_bits_addr_addr = ram[98:67];
  assign io_deq_bits_addr_prot = ram[66:64];
  assign io_deq_bits_addr_id = ram[63:58];
  assign io_deq_bits_addr_len = ram[57:50];
  assign io_deq_bits_addr_size = ram[49:47];
  assign io_deq_bits_addr_burst = ram[46:45];
  assign io_deq_bits_addr_lock = ram[44];
  assign io_deq_bits_addr_cache = ram[43:40];
  assign io_deq_bits_addr_qos = ram[39:36];
  assign io_deq_bits_addr_region = ram[35:32];
  assign io_deq_bits_wrapMask = ram[31:0];
endmodule
