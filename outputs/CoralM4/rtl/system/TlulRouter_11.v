// 原始实现  hdl/chisel/src/bus/TlulRouter.scala
// 直接子实例  Router_15 ×1   RawTlulErrorResponder ×1   Arbiter3_TileLink_D_Channel ×1
// CoralNPU M4 | TlulRouter_11 | Chisel
module TlulRouter_11(
  input          clock,
                 reset,
  output         io_tl_h_a_ready,
  input          io_tl_h_a_valid,
  input  [5:0]   io_tl_h_a_bits_source,
  input  [31:0]  io_tl_h_a_bits_address,
  input          io_tl_h_d_ready,
  output         io_tl_h_d_valid,
  output [2:0]   io_tl_h_d_bits_opcode,
                 io_tl_h_d_bits_param,
  output [3:0]   io_tl_h_d_bits_size,
  output [5:0]   io_tl_h_d_bits_source,
  output         io_tl_h_d_bits_sink,
  output [127:0] io_tl_h_d_bits_data,
  output         io_tl_h_d_bits_error,
  input          io_tl_d_0_a_ready,
  output         io_tl_d_0_a_valid,
  output [5:0]   io_tl_d_0_a_bits_source,
  output [31:0]  io_tl_d_0_a_bits_address,
  output         io_tl_d_0_d_ready,
  input          io_tl_d_0_d_valid,
  input  [2:0]   io_tl_d_0_d_bits_opcode,
                 io_tl_d_0_d_bits_param,
  input  [3:0]   io_tl_d_0_d_bits_size,
  input  [5:0]   io_tl_d_0_d_bits_source,
  input          io_tl_d_0_d_bits_sink,
  input  [127:0] io_tl_d_0_d_bits_data,
  input          io_tl_d_0_d_bits_error,
                 io_tl_d_1_a_ready,
  output         io_tl_d_1_a_valid,
  output [5:0]   io_tl_d_1_a_bits_source,
  output [31:0]  io_tl_d_1_a_bits_address,
  output         io_tl_d_1_d_ready,
  input          io_tl_d_1_d_valid,
  input  [2:0]   io_tl_d_1_d_bits_opcode,
                 io_tl_d_1_d_bits_param,
  input  [3:0]   io_tl_d_1_d_bits_size,
  input  [5:0]   io_tl_d_1_d_bits_source,
  input          io_tl_d_1_d_bits_sink,
  input  [127:0] io_tl_d_1_d_bits_data,
  input          io_tl_d_1_d_bits_error
);

  wire       _d_arb_io_in_2_ready;
  wire       _err_resp_io_tl_h_a_ready;
  wire       _err_resp_io_tl_h_d_valid;
  wire [2:0] _err_resp_io_tl_h_d_bits_opcode;
  wire [3:0] _err_resp_io_tl_h_d_bits_size;
  wire [5:0] _err_resp_io_tl_h_d_bits_source;
  wire       _err_resp_io_tl_h_d_bits_error;
  wire       _router_io_out_2_valid;
  wire [5:0] _router_io_out_2_bits_source;
  Router_15 router (
    .clock                 (clock),
    .reset                 (reset),
    .io_in_ready           (io_tl_h_a_ready),
    .io_in_valid           (io_tl_h_a_valid),
    .io_in_bits_source     (io_tl_h_a_bits_source),
    .io_in_bits_address    (io_tl_h_a_bits_address),
    .io_out_0_ready        (io_tl_d_0_a_ready),
    .io_out_0_valid        (io_tl_d_0_a_valid),
    .io_out_0_bits_source  (io_tl_d_0_a_bits_source),
    .io_out_0_bits_address (io_tl_d_0_a_bits_address),
    .io_out_1_ready        (io_tl_d_1_a_ready),
    .io_out_1_valid        (io_tl_d_1_a_valid),
    .io_out_1_bits_source  (io_tl_d_1_a_bits_source),
    .io_out_1_bits_address (io_tl_d_1_a_bits_address),
    .io_out_2_ready        (_err_resp_io_tl_h_a_ready),
    .io_out_2_valid        (_router_io_out_2_valid),
    .io_out_2_bits_source  (_router_io_out_2_bits_source)
  );
  RawTlulErrorResponder err_resp (
    .clock                 (clock),
    .reset                 (reset),
    .io_tl_h_a_ready       (_err_resp_io_tl_h_a_ready),
    .io_tl_h_a_valid       (_router_io_out_2_valid),
    .io_tl_h_a_bits_opcode (3'h4),
    .io_tl_h_a_bits_size   (4'h4),
    .io_tl_h_a_bits_source (_router_io_out_2_bits_source),
    .io_tl_h_d_ready       (_d_arb_io_in_2_ready),
    .io_tl_h_d_valid       (_err_resp_io_tl_h_d_valid),
    .io_tl_h_d_bits_opcode (_err_resp_io_tl_h_d_bits_opcode),
    .io_tl_h_d_bits_size   (_err_resp_io_tl_h_d_bits_size),
    .io_tl_h_d_bits_source (_err_resp_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_error  (_err_resp_io_tl_h_d_bits_error)
  );
  Arbiter3_TileLink_D_Channel d_arb (
    .io_in_0_ready       (io_tl_d_0_d_ready),
    .io_in_0_valid       (io_tl_d_0_d_valid),
    .io_in_0_bits_opcode (io_tl_d_0_d_bits_opcode),
    .io_in_0_bits_param  (io_tl_d_0_d_bits_param),
    .io_in_0_bits_size   (io_tl_d_0_d_bits_size),
    .io_in_0_bits_source (io_tl_d_0_d_bits_source),
    .io_in_0_bits_sink   (io_tl_d_0_d_bits_sink),
    .io_in_0_bits_data   (io_tl_d_0_d_bits_data),
    .io_in_0_bits_error  (io_tl_d_0_d_bits_error),
    .io_in_1_ready       (io_tl_d_1_d_ready),
    .io_in_1_valid       (io_tl_d_1_d_valid),
    .io_in_1_bits_opcode (io_tl_d_1_d_bits_opcode),
    .io_in_1_bits_param  (io_tl_d_1_d_bits_param),
    .io_in_1_bits_size   (io_tl_d_1_d_bits_size),
    .io_in_1_bits_source (io_tl_d_1_d_bits_source),
    .io_in_1_bits_sink   (io_tl_d_1_d_bits_sink),
    .io_in_1_bits_data   (io_tl_d_1_d_bits_data),
    .io_in_1_bits_error  (io_tl_d_1_d_bits_error),
    .io_in_2_ready       (_d_arb_io_in_2_ready),
    .io_in_2_valid       (_err_resp_io_tl_h_d_valid),
    .io_in_2_bits_opcode (_err_resp_io_tl_h_d_bits_opcode),
    .io_in_2_bits_size   (_err_resp_io_tl_h_d_bits_size),
    .io_in_2_bits_source (_err_resp_io_tl_h_d_bits_source),
    .io_in_2_bits_error  (_err_resp_io_tl_h_d_bits_error),
    .io_out_ready        (io_tl_h_d_ready),
    .io_out_valid        (io_tl_h_d_valid),
    .io_out_bits_opcode  (io_tl_h_d_bits_opcode),
    .io_out_bits_param   (io_tl_h_d_bits_param),
    .io_out_bits_size    (io_tl_h_d_bits_size),
    .io_out_bits_source  (io_tl_h_d_bits_source),
    .io_out_bits_sink    (io_tl_h_d_bits_sink),
    .io_out_bits_data    (io_tl_h_d_bits_data),
    .io_out_bits_error   (io_tl_h_d_bits_error)
  );
endmodule
