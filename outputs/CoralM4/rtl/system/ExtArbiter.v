// 三个主机依次为 LSU、调试和取指。请求仲裁后扩展来源标识，响应时按来源分发。
// 原始实现  hdl/chisel/src/coralnpu/CoreAxi.scala
// 直接子实例  Arbiter3_TileLink_A_Channel ×1
// CoralNPU M4 | ExtArbiter | Chisel
module ExtArbiter(
  output         io_hosts_0_a_ready,
  input          io_hosts_0_a_valid,
  input  [2:0]   io_hosts_0_a_bits_opcode,
  input  [3:0]   io_hosts_0_a_bits_size,
  input  [5:0]   io_hosts_0_a_bits_source,
  input  [31:0]  io_hosts_0_a_bits_address,
  input  [15:0]  io_hosts_0_a_bits_mask,
  input  [127:0] io_hosts_0_a_bits_data,
  input          io_hosts_0_d_ready,
  output         io_hosts_0_d_valid,
  output [2:0]   io_hosts_0_d_bits_opcode,
                 io_hosts_0_d_bits_param,
  output [3:0]   io_hosts_0_d_bits_size,
  output [5:0]   io_hosts_0_d_bits_source,
  output         io_hosts_0_d_bits_sink,
  output [127:0] io_hosts_0_d_bits_data,
  output         io_hosts_0_d_bits_error,
                 io_hosts_1_a_ready,
  input          io_hosts_1_a_valid,
  input  [2:0]   io_hosts_1_a_bits_opcode,
                 io_hosts_1_a_bits_param,
  input  [3:0]   io_hosts_1_a_bits_size,
  input  [5:0]   io_hosts_1_a_bits_source,
  input  [31:0]  io_hosts_1_a_bits_address,
  input  [15:0]  io_hosts_1_a_bits_mask,
  input  [127:0] io_hosts_1_a_bits_data,
  input          io_hosts_1_d_ready,
  output         io_hosts_1_d_valid,
  output [2:0]   io_hosts_1_d_bits_opcode,
                 io_hosts_1_d_bits_param,
  output [3:0]   io_hosts_1_d_bits_size,
  output [5:0]   io_hosts_1_d_bits_source,
  output         io_hosts_1_d_bits_sink,
  output [127:0] io_hosts_1_d_bits_data,
  output         io_hosts_1_d_bits_error,
                 io_hosts_2_a_ready,
  input          io_hosts_2_a_valid,
  input  [5:0]   io_hosts_2_a_bits_source,
  input  [31:0]  io_hosts_2_a_bits_address,
  input          io_hosts_2_d_ready,
  output         io_hosts_2_d_valid,
  output [2:0]   io_hosts_2_d_bits_opcode,
                 io_hosts_2_d_bits_param,
  output [3:0]   io_hosts_2_d_bits_size,
  output [5:0]   io_hosts_2_d_bits_source,
  output         io_hosts_2_d_bits_sink,
  output [127:0] io_hosts_2_d_bits_data,
  output         io_hosts_2_d_bits_error,
  input          io_out_a_ready,
  output         io_out_a_valid,
  output [2:0]   io_out_a_bits_opcode,
                 io_out_a_bits_param,
  output [3:0]   io_out_a_bits_size,
  output [5:0]   io_out_a_bits_source,
  output [31:0]  io_out_a_bits_address,
  output [15:0]  io_out_a_bits_mask,
  output [127:0] io_out_a_bits_data,
  output [3:0]   io_out_a_bits_user_instr_type,
  output         io_out_d_ready,
  input          io_out_d_valid,
  input  [2:0]   io_out_d_bits_opcode,
                 io_out_d_bits_param,
  input  [3:0]   io_out_d_bits_size,
  input  [5:0]   io_out_d_bits_source,
  input          io_out_d_bits_sink,
  input  [127:0] io_out_d_bits_data,
  input          io_out_d_bits_error
);

  wire [3:0] _arb_io_out_bits_source;
  wire [1:0] _arb_io_chosen;
  wire [3:0] _GEN = {1'h0, 1'h1, 1'h0, 1'h0};
  wire       _io_out_d_ready_T = io_out_d_bits_source[5:4] == 2'h0;
  wire       _io_out_d_ready_T_2 = io_out_d_bits_source[5:4] == 2'h1;
  wire       _io_out_d_ready_T_4 = io_out_d_bits_source[5:4] == 2'h2;
  Arbiter3_TileLink_A_Channel arb (
    .io_in_0_ready        (io_hosts_0_a_ready),
    .io_in_0_valid        (io_hosts_0_a_valid),
    .io_in_0_bits_opcode  (io_hosts_0_a_bits_opcode),
    .io_in_0_bits_size    (io_hosts_0_a_bits_size),
    .io_in_0_bits_source  (io_hosts_0_a_bits_source[3:0]),
    .io_in_0_bits_address (io_hosts_0_a_bits_address),
    .io_in_0_bits_mask    (io_hosts_0_a_bits_mask),
    .io_in_0_bits_data    (io_hosts_0_a_bits_data),
    .io_in_1_ready        (io_hosts_1_a_ready),
    .io_in_1_valid        (io_hosts_1_a_valid),
    .io_in_1_bits_opcode  (io_hosts_1_a_bits_opcode),
    .io_in_1_bits_param   (io_hosts_1_a_bits_param),
    .io_in_1_bits_size    (io_hosts_1_a_bits_size),
    .io_in_1_bits_source  (io_hosts_1_a_bits_source[3:0]),
    .io_in_1_bits_address (io_hosts_1_a_bits_address),
    .io_in_1_bits_mask    (io_hosts_1_a_bits_mask),
    .io_in_1_bits_data    (io_hosts_1_a_bits_data),
    .io_in_2_ready        (io_hosts_2_a_ready),
    .io_in_2_valid        (io_hosts_2_a_valid),
    .io_in_2_bits_source  (io_hosts_2_a_bits_source[3:0]),
    .io_in_2_bits_address (io_hosts_2_a_bits_address),
    .io_out_ready         (io_out_a_ready),
    .io_out_valid         (io_out_a_valid),
    .io_out_bits_opcode   (io_out_a_bits_opcode),
    .io_out_bits_param    (io_out_a_bits_param),
    .io_out_bits_size     (io_out_a_bits_size),
    .io_out_bits_source   (_arb_io_out_bits_source),
    .io_out_bits_address  (io_out_a_bits_address),
    .io_out_bits_mask     (io_out_a_bits_mask),
    .io_out_bits_data     (io_out_a_bits_data),
    .io_chosen            (_arb_io_chosen)
  );
  assign io_hosts_0_d_valid = io_out_d_valid & _io_out_d_ready_T;
  assign io_hosts_0_d_bits_opcode = io_out_d_bits_opcode;
  assign io_hosts_0_d_bits_param = io_out_d_bits_param;
  assign io_hosts_0_d_bits_size = io_out_d_bits_size;
  assign io_hosts_0_d_bits_source = {2'h0, io_out_d_bits_source[3:0]};
  assign io_hosts_0_d_bits_sink = io_out_d_bits_sink;
  assign io_hosts_0_d_bits_data = io_out_d_bits_data;
  assign io_hosts_0_d_bits_error = io_out_d_bits_error;
  assign io_hosts_1_d_valid = io_out_d_valid & _io_out_d_ready_T_2;
  assign io_hosts_1_d_bits_opcode = io_out_d_bits_opcode;
  assign io_hosts_1_d_bits_param = io_out_d_bits_param;
  assign io_hosts_1_d_bits_size = io_out_d_bits_size;
  assign io_hosts_1_d_bits_source = {2'h0, io_out_d_bits_source[3:0]};
  assign io_hosts_1_d_bits_sink = io_out_d_bits_sink;
  assign io_hosts_1_d_bits_data = io_out_d_bits_data;
  assign io_hosts_1_d_bits_error = io_out_d_bits_error;
  assign io_hosts_2_d_valid = io_out_d_valid & _io_out_d_ready_T_4;
  assign io_hosts_2_d_bits_opcode = io_out_d_bits_opcode;
  assign io_hosts_2_d_bits_param = io_out_d_bits_param;
  assign io_hosts_2_d_bits_size = io_out_d_bits_size;
  assign io_hosts_2_d_bits_source = {2'h0, io_out_d_bits_source[3:0]};
  assign io_hosts_2_d_bits_sink = io_out_d_bits_sink;
  assign io_hosts_2_d_bits_data = io_out_d_bits_data;
  assign io_hosts_2_d_bits_error = io_out_d_bits_error;
  assign io_out_a_bits_source = {_arb_io_chosen, _arb_io_out_bits_source};
  assign io_out_a_bits_user_instr_type = _GEN[_arb_io_chosen] ? 4'h6 : 4'h9;
  assign io_out_d_ready =
    _io_out_d_ready_T_4
      ? io_hosts_2_d_ready
      : _io_out_d_ready_T_2 ? io_hosts_1_d_ready : _io_out_d_ready_T & io_hosts_0_d_ready;
endmodule
