// 原始实现  hdl/chisel/src/bus/RawTlulErrorResponder.scala
// CoralNPU M4 | RawTlulErrorResponder | Chisel
module RawTlulErrorResponder(
  input        clock,
               reset,
  output       io_tl_h_a_ready,
  input        io_tl_h_a_valid,
  input  [2:0] io_tl_h_a_bits_opcode,
  input  [3:0] io_tl_h_a_bits_size,
  input  [5:0] io_tl_h_a_bits_source,
  input        io_tl_h_d_ready,
  output       io_tl_h_d_valid,
  output [2:0] io_tl_h_d_bits_opcode,
  output [3:0] io_tl_h_d_bits_size,
  output [5:0] io_tl_h_d_bits_source,
  output       io_tl_h_d_bits_error
);

  reg        d_valid;
  reg  [2:0] d_bits_opcode;
  reg  [3:0] d_bits_size;
  reg  [5:0] d_bits_source;
  reg        d_bits_error;
  wire       _d_bits_opcode_T = ~d_valid & io_tl_h_a_valid;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      d_valid <= 1'h0;
      d_bits_opcode <= 3'h0;
      d_bits_size <= 4'h0;
      d_bits_source <= 6'h0;
      d_bits_error <= 1'h0;
    end
    else begin
      d_valid <= (d_valid | _d_bits_opcode_T) & ~(io_tl_h_d_ready & d_valid);
      if (_d_bits_opcode_T) begin
        d_bits_opcode <= {2'h0, io_tl_h_a_bits_opcode == 3'h4};
        d_bits_size <= io_tl_h_a_bits_size;
        d_bits_source <= io_tl_h_a_bits_source;
      end
      d_bits_error <= 1'h1;
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  assign io_tl_h_a_ready = ~d_valid;
  assign io_tl_h_d_valid = d_valid;
  assign io_tl_h_d_bits_opcode = d_bits_opcode;
  assign io_tl_h_d_bits_size = d_bits_size;
  assign io_tl_h_d_bits_source = d_bits_source;
  assign io_tl_h_d_bits_error = d_bits_error;
endmodule
