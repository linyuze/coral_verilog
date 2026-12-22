// 原始实现  hdl/chisel/src/common/CoralNPUArbiter.scala
// CoralNPU M4 | CoralNPURRArbiter | Chisel
module CoralNPURRArbiter(
  input         clock,
                reset,
  output        io_in_0_ready,
  input         io_in_0_valid,
  input  [31:0] io_in_0_bits_address,
                io_in_0_bits_data,
  input  [1:0]  io_in_0_bits_op,
  output        io_in_1_ready,
  input         io_in_1_valid,
  input  [31:0] io_in_1_bits_address,
                io_in_1_bits_data,
  input  [1:0]  io_in_1_bits_op,
  input         io_out_ready,
  output        io_out_valid,
  output [31:0] io_out_bits_address,
                io_out_bits_data,
  output [1:0]  io_out_bits_op,
  output        io_chosen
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
  assign io_out_bits_address =
    io_chosen_choice ? io_in_1_bits_address : io_in_0_bits_address;
  assign io_out_bits_data = io_chosen_choice ? io_in_1_bits_data : io_in_0_bits_data;
  assign io_out_bits_op = io_chosen_choice ? io_in_1_bits_op : io_in_0_bits_op;
  assign io_chosen = io_chosen_choice;
endmodule
