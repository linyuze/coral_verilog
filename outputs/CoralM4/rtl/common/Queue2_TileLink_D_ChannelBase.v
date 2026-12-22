// 直接子实例  ram_2x146 ×1
// CoralNPU M4 | Queue2_TileLink_D_ChannelBase | Chisel
module Queue2_TileLink_D_ChannelBase(
  input          clock,
                 reset,
  output         io_enq_ready,
  input          io_enq_valid,
  input  [2:0]   io_enq_bits_opcode,
  input  [3:0]   io_enq_bits_size,
  input  [5:0]   io_enq_bits_source,
  input  [127:0] io_enq_bits_data,
  input          io_enq_bits_error,
                 io_deq_ready,
  output         io_deq_valid,
  output [2:0]   io_deq_bits_opcode,
                 io_deq_bits_param,
  output [3:0]   io_deq_bits_size,
  output [5:0]   io_deq_bits_source,
  output         io_deq_bits_sink,
  output [127:0] io_deq_bits_data,
  output         io_deq_bits_error
);

  wire [145:0] _ram_ext_R0_data;
  reg          wrap;
  reg          wrap_1;
  reg          maybe_full;
  wire         ptr_match = wrap == wrap_1;
  wire         empty = ptr_match & ~maybe_full;
  wire         full = ptr_match & maybe_full;
  wire         do_enq = ~full & io_enq_valid;
  wire         do_deq = io_deq_ready & ~empty;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      wrap <= 1'h0;
      wrap_1 <= 1'h0;
      maybe_full <= 1'h0;
    end
    else begin
      if (do_enq)
        wrap <= wrap - 1'h1;
      if (do_deq)
        wrap_1 <= wrap_1 - 1'h1;
      if (~(do_enq == do_deq))
        maybe_full <= do_enq;
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  ram_2x146 ram_ext (
    .R0_addr (wrap_1),
    .R0_en   (1'h1),
    .R0_clk  (clock),
    .R0_data (_ram_ext_R0_data),
    .W0_addr (wrap),
    .W0_en   (do_enq),
    .W0_clk  (clock),
    .W0_data
      ({io_enq_bits_opcode,
        3'h0,
        io_enq_bits_size,
        io_enq_bits_source,
        1'h0,
        io_enq_bits_data,
        io_enq_bits_error})
  );
  assign io_enq_ready = ~full;
  assign io_deq_valid = ~empty;
  assign io_deq_bits_opcode = _ram_ext_R0_data[145:143];
  assign io_deq_bits_param = _ram_ext_R0_data[142:140];
  assign io_deq_bits_size = _ram_ext_R0_data[139:136];
  assign io_deq_bits_source = _ram_ext_R0_data[135:130];
  assign io_deq_bits_sink = _ram_ext_R0_data[129];
  assign io_deq_bits_data = _ram_ext_R0_data[128:1];
  assign io_deq_bits_error = _ram_ext_R0_data[0];
endmodule
