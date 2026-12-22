// CoralNPU M4 | Queue1_TileLink_D_ChannelBase_2 | Chisel
module Queue1_TileLink_D_ChannelBase_2(
  input          clock,
                 reset,
  output         io_enq_ready,
  input          io_enq_valid,
  input  [2:0]   io_enq_bits_opcode,
  input  [3:0]   io_enq_bits_size,
  input  [8:0]   io_enq_bits_source,
  input  [127:0] io_enq_bits_data,
  input          io_deq_ready,
  output         io_deq_valid,
  output [2:0]   io_deq_bits_opcode,
                 io_deq_bits_param,
  output [3:0]   io_deq_bits_size,
  output [8:0]   io_deq_bits_source,
  output         io_deq_bits_sink,
  output [127:0] io_deq_bits_data,
  output         io_deq_bits_error,
                 io_count
);

  reg  [148:0] ram;
  wire         io_enq_ready_0;
  reg          full;
  wire         io_deq_valid_0 = io_enq_valid | full;
  wire         do_enq = ~(~full & io_deq_ready) & io_enq_ready_0 & io_enq_valid;
  assign io_enq_ready_0 = io_deq_ready | ~full;
  always @(posedge clock or posedge reset) begin
    if (reset)
      full <= 1'h0;
    else if (~(do_enq == (full & io_deq_ready & io_deq_valid_0)))
      full <= do_enq;
  end // always @(posedge, posedge)
  always @(posedge clock) begin
    if (do_enq)
      ram <=
        {io_enq_bits_opcode,
         3'h0,
         io_enq_bits_size,
         io_enq_bits_source,
         1'h0,
         io_enq_bits_data,
         1'h0};
  end // always @(posedge)

 // ENABLE_INITIAL_REG_
  assign io_enq_ready = io_enq_ready_0;
  assign io_deq_valid = io_deq_valid_0;
  assign io_deq_bits_opcode = full ? ram[148:146] : io_enq_bits_opcode;
  assign io_deq_bits_param = full ? ram[145:143] : 3'h0;
  assign io_deq_bits_size = full ? ram[142:139] : io_enq_bits_size;
  assign io_deq_bits_source = full ? ram[138:130] : io_enq_bits_source;
  assign io_deq_bits_sink = full & ram[129];
  assign io_deq_bits_data = full ? ram[128:1] : io_enq_bits_data;
  assign io_deq_bits_error = full & ram[0];
  assign io_count = full;
endmodule
