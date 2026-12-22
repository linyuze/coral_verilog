// 直接子实例  ram_2x135 ×1
// CoralNPU M4 | Queue2_TileLink_D_Channel | Chisel
module Queue2_TileLink_D_Channel(
  input          clock,
                 reset,
  output         io_enq_ready,
  input          io_enq_valid,
  input  [2:0]   io_enq_bits_opcode,
                 io_enq_bits_param,
  input  [3:0]   io_enq_bits_size,
  input  [5:0]   io_enq_bits_source,
  input          io_enq_bits_sink,
  input  [127:0] io_enq_bits_data,
  input          io_enq_bits_error,
                 io_deq_ready,
  output         io_deq_valid,
  output [5:0]   io_deq_bits_source,
  output [127:0] io_deq_bits_data,
  output         io_deq_bits_error,
  input          io_flush
);

  wire [134:0] _ram_ext_R0_data;
  reg          wrap;
  reg          wrap_1;
  reg          maybe_full;
  wire         ptr_match = wrap == wrap_1;
  wire         empty = ptr_match & ~maybe_full;
  wire         full = ptr_match & maybe_full;
  wire         io_deq_valid_0 = io_enq_valid | ~empty;
  wire         do_deq = ~empty & io_deq_ready & io_deq_valid_0;
  wire         do_enq = ~(empty & io_deq_ready) & ~full & io_enq_valid;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      wrap <= 1'h0;
      wrap_1 <= 1'h0;
      maybe_full <= 1'h0;
    end
    else begin
      wrap <= ~io_flush & (do_enq ? wrap - 1'h1 : wrap);
      wrap_1 <= ~io_flush & (do_deq ? wrap_1 - 1'h1 : wrap_1);
      maybe_full <= ~io_flush & (do_enq == do_deq ? maybe_full : do_enq);
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  ram_2x135 ram_ext (
    .R0_addr (wrap_1),
    .R0_en   (1'h1),
    .R0_clk  (clock),
    .R0_data (_ram_ext_R0_data),
    .W0_addr (wrap),
    .W0_en   (do_enq),
    .W0_clk  (clock),
    .W0_data ({io_enq_bits_source, io_enq_bits_data, io_enq_bits_error})
  );
  assign io_enq_ready = ~full;
  assign io_deq_valid = io_deq_valid_0;
  assign io_deq_bits_source = empty ? io_enq_bits_source : _ram_ext_R0_data[134:129];
  assign io_deq_bits_data = empty ? io_enq_bits_data : _ram_ext_R0_data[128:1];
  assign io_deq_bits_error = empty ? io_enq_bits_error : _ram_ext_R0_data[0];
endmodule
