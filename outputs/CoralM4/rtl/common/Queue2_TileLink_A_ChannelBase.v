// 直接子实例  ram_2x193 ×1
// CoralNPU M4 | Queue2_TileLink_A_ChannelBase | Chisel
module Queue2_TileLink_A_ChannelBase(
  input          clock,
                 reset,
  output         io_enq_ready,
  input          io_enq_valid,
  input  [2:0]   io_enq_bits_opcode,
                 io_enq_bits_param,
  input  [3:0]   io_enq_bits_size,
  input  [5:0]   io_enq_bits_source,
  input  [31:0]  io_enq_bits_address,
  input  [15:0]  io_enq_bits_mask,
  input  [127:0] io_enq_bits_data,
  input  [3:0]   io_enq_bits_user_instr_type,
  input          io_deq_ready,
  output         io_deq_valid,
  output [2:0]   io_deq_bits_opcode,
  output [3:0]   io_deq_bits_size,
  output [5:0]   io_deq_bits_source,
  output [31:0]  io_deq_bits_address,
  output [15:0]  io_deq_bits_mask,
  output [127:0] io_deq_bits_data,
  output [3:0]   io_deq_bits_user_instr_type
);

  wire [192:0] _ram_ext_R0_data;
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
  ram_2x193 ram_ext (
    .R0_addr (wrap_1),
    .R0_en   (1'h1),
    .R0_clk  (clock),
    .R0_data (_ram_ext_R0_data),
    .W0_addr (wrap),
    .W0_en   (do_enq),
    .W0_clk  (clock),
    .W0_data
      ({io_enq_bits_opcode,
        io_enq_bits_size,
        io_enq_bits_source,
        io_enq_bits_address,
        io_enq_bits_mask,
        io_enq_bits_data,
        io_enq_bits_user_instr_type})
  );
  assign io_enq_ready = ~full;
  assign io_deq_valid = ~empty;
  assign io_deq_bits_opcode = _ram_ext_R0_data[192:190];
  assign io_deq_bits_size = _ram_ext_R0_data[189:186];
  assign io_deq_bits_source = _ram_ext_R0_data[185:180];
  assign io_deq_bits_address = _ram_ext_R0_data[179:148];
  assign io_deq_bits_mask = _ram_ext_R0_data[147:132];
  assign io_deq_bits_data = _ram_ext_R0_data[131:4];
  assign io_deq_bits_user_instr_type = _ram_ext_R0_data[3:0];
endmodule
