// 原始实现  hdl/chisel/src/common/CoralNPUArbiter.scala
// CoralNPU M4 | CoralNPURRArbiter_1 | Chisel
module CoralNPURRArbiter_1(
  input          clock,
                 reset,
  output         io_in_0_ready,
  input          io_in_0_valid,
  input  [3:0]   io_in_0_bits_size,
  input  [5:0]   io_in_0_bits_source,
  input  [127:0] io_in_0_bits_data,
  input          io_in_0_bits_error,
  output         io_in_1_ready,
  input          io_in_1_valid,
  input  [3:0]   io_in_1_bits_size,
  input  [5:0]   io_in_1_bits_source,
  input          io_in_1_bits_error,
                 io_out_ready,
  output         io_out_valid,
  output [2:0]   io_out_bits_opcode,
  output [3:0]   io_out_bits_size,
  output [5:0]   io_out_bits_source,
  output [127:0] io_out_bits_data,
  output         io_out_bits_error
);

  wire io_chosen_choice;
  wire io_out_valid_0 = io_chosen_choice ? io_in_1_valid : io_in_0_valid;
  reg  ctrl_validMask_grantMask_lastGrant;
  wire ctrl_validMask_1 = io_in_1_valid & ~ctrl_validMask_grantMask_lastGrant;
  assign io_chosen_choice = ctrl_validMask_1 | ~io_in_0_valid;
  always @(posedge clock or posedge reset) begin
    if (reset)
      ctrl_validMask_grantMask_lastGrant <= 1'h0;
    else if (io_out_ready & io_out_valid_0)
      ctrl_validMask_grantMask_lastGrant <= io_chosen_choice;
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  assign io_in_0_ready = ~ctrl_validMask_1 & io_out_ready;
  assign io_in_1_ready =
    (~ctrl_validMask_grantMask_lastGrant | ~(ctrl_validMask_1 | io_in_0_valid))
    & io_out_ready;
  assign io_out_valid = io_out_valid_0;
  assign io_out_bits_opcode = {2'h0, ~io_chosen_choice};
  assign io_out_bits_size = io_chosen_choice ? io_in_1_bits_size : io_in_0_bits_size;
  assign io_out_bits_source =
    io_chosen_choice ? io_in_1_bits_source : io_in_0_bits_source;
  assign io_out_bits_data = io_chosen_choice ? 128'h0 : io_in_0_bits_data;
  assign io_out_bits_error = io_chosen_choice ? io_in_1_bits_error : io_in_0_bits_error;
endmodule
