// 原始实现  hdl/chisel/src/bus/TlulLocalXbar.scala
// 直接子实例  TlulRouter ×4   TlulArbiter ×2
// CoralNPU M4 | TlulLocalXbar | Chisel
module TlulLocalXbar(
  input          clock,
                 reset,
  output         io_tl_h_0_a_ready,
  input          io_tl_h_0_a_valid,
  input  [2:0]   io_tl_h_0_a_bits_opcode,
  input  [3:0]   io_tl_h_0_a_bits_size,
  input  [5:0]   io_tl_h_0_a_bits_source,
  input  [31:0]  io_tl_h_0_a_bits_address,
  input  [15:0]  io_tl_h_0_a_bits_mask,
  input  [127:0] io_tl_h_0_a_bits_data,
  input          io_tl_h_0_d_ready,
  output         io_tl_h_0_d_valid,
  output [2:0]   io_tl_h_0_d_bits_opcode,
                 io_tl_h_0_d_bits_param,
  output [3:0]   io_tl_h_0_d_bits_size,
  output [5:0]   io_tl_h_0_d_bits_source,
  output         io_tl_h_0_d_bits_sink,
  output [127:0] io_tl_h_0_d_bits_data,
  output         io_tl_h_0_d_bits_error,
                 io_tl_h_1_a_ready,
  input          io_tl_h_1_a_valid,
  input  [2:0]   io_tl_h_1_a_bits_opcode,
  input  [3:0]   io_tl_h_1_a_bits_size,
  input  [5:0]   io_tl_h_1_a_bits_source,
  input  [31:0]  io_tl_h_1_a_bits_address,
  input  [15:0]  io_tl_h_1_a_bits_mask,
  input  [127:0] io_tl_h_1_a_bits_data,
  input          io_tl_h_1_d_ready,
  output         io_tl_h_1_d_valid,
  output [2:0]   io_tl_h_1_d_bits_opcode,
                 io_tl_h_1_d_bits_param,
  output [3:0]   io_tl_h_1_d_bits_size,
  output [5:0]   io_tl_h_1_d_bits_source,
  output         io_tl_h_1_d_bits_sink,
  output [127:0] io_tl_h_1_d_bits_data,
  output         io_tl_h_1_d_bits_error,
                 io_tl_h_2_a_ready,
  input          io_tl_h_2_a_valid,
  input  [2:0]   io_tl_h_2_a_bits_opcode,
  input  [3:0]   io_tl_h_2_a_bits_size,
  input  [5:0]   io_tl_h_2_a_bits_source,
  input  [31:0]  io_tl_h_2_a_bits_address,
  input  [15:0]  io_tl_h_2_a_bits_mask,
  input  [127:0] io_tl_h_2_a_bits_data,
  input          io_tl_h_2_d_ready,
  output         io_tl_h_2_d_valid,
  output [2:0]   io_tl_h_2_d_bits_opcode,
                 io_tl_h_2_d_bits_param,
  output [3:0]   io_tl_h_2_d_bits_size,
  output [5:0]   io_tl_h_2_d_bits_source,
  output         io_tl_h_2_d_bits_sink,
  output [127:0] io_tl_h_2_d_bits_data,
  output         io_tl_h_2_d_bits_error,
                 io_tl_h_3_a_ready,
  input          io_tl_h_3_a_valid,
  input  [2:0]   io_tl_h_3_a_bits_opcode,
  input  [3:0]   io_tl_h_3_a_bits_size,
  input  [5:0]   io_tl_h_3_a_bits_source,
  input  [31:0]  io_tl_h_3_a_bits_address,
  input  [15:0]  io_tl_h_3_a_bits_mask,
  input  [127:0] io_tl_h_3_a_bits_data,
  input          io_tl_h_3_d_ready,
  output         io_tl_h_3_d_valid,
  output [2:0]   io_tl_h_3_d_bits_opcode,
                 io_tl_h_3_d_bits_param,
  output [3:0]   io_tl_h_3_d_bits_size,
  output [5:0]   io_tl_h_3_d_bits_source,
  output         io_tl_h_3_d_bits_sink,
  output [127:0] io_tl_h_3_d_bits_data,
  output         io_tl_h_3_d_bits_error,
  input          io_tl_d_0_a_ready,
  output         io_tl_d_0_a_valid,
  output [2:0]   io_tl_d_0_a_bits_opcode,
  output [3:0]   io_tl_d_0_a_bits_size,
  output [7:0]   io_tl_d_0_a_bits_source,
  output [31:0]  io_tl_d_0_a_bits_address,
  output [15:0]  io_tl_d_0_a_bits_mask,
  output [127:0] io_tl_d_0_a_bits_data,
  output         io_tl_d_0_d_ready,
  input          io_tl_d_0_d_valid,
  input  [2:0]   io_tl_d_0_d_bits_opcode,
                 io_tl_d_0_d_bits_param,
  input  [3:0]   io_tl_d_0_d_bits_size,
  input  [7:0]   io_tl_d_0_d_bits_source,
  input          io_tl_d_0_d_bits_sink,
  input  [127:0] io_tl_d_0_d_bits_data,
  input          io_tl_d_0_d_bits_error,
                 io_tl_d_1_a_ready,
  output         io_tl_d_1_a_valid,
  output [2:0]   io_tl_d_1_a_bits_opcode,
  output [3:0]   io_tl_d_1_a_bits_size,
  output [7:0]   io_tl_d_1_a_bits_source,
  output [31:0]  io_tl_d_1_a_bits_address,
  output [15:0]  io_tl_d_1_a_bits_mask,
  output [127:0] io_tl_d_1_a_bits_data,
  output         io_tl_d_1_d_ready,
  input          io_tl_d_1_d_valid,
  input  [2:0]   io_tl_d_1_d_bits_opcode,
                 io_tl_d_1_d_bits_param,
  input  [3:0]   io_tl_d_1_d_bits_size,
  input  [7:0]   io_tl_d_1_d_bits_source,
  input          io_tl_d_1_d_bits_sink,
  input  [127:0] io_tl_d_1_d_bits_data,
  input          io_tl_d_1_d_bits_error
);

  wire         _arbiters_1_io_tl_h_0_a_ready;
  wire         _arbiters_1_io_tl_h_0_d_valid;
  wire [2:0]   _arbiters_1_io_tl_h_0_d_bits_opcode;
  wire [2:0]   _arbiters_1_io_tl_h_0_d_bits_param;
  wire [3:0]   _arbiters_1_io_tl_h_0_d_bits_size;
  wire [5:0]   _arbiters_1_io_tl_h_0_d_bits_source;
  wire         _arbiters_1_io_tl_h_0_d_bits_sink;
  wire [127:0] _arbiters_1_io_tl_h_0_d_bits_data;
  wire         _arbiters_1_io_tl_h_0_d_bits_error;
  wire         _arbiters_1_io_tl_h_1_a_ready;
  wire         _arbiters_1_io_tl_h_1_d_valid;
  wire [2:0]   _arbiters_1_io_tl_h_1_d_bits_opcode;
  wire [2:0]   _arbiters_1_io_tl_h_1_d_bits_param;
  wire [3:0]   _arbiters_1_io_tl_h_1_d_bits_size;
  wire [5:0]   _arbiters_1_io_tl_h_1_d_bits_source;
  wire         _arbiters_1_io_tl_h_1_d_bits_sink;
  wire [127:0] _arbiters_1_io_tl_h_1_d_bits_data;
  wire         _arbiters_1_io_tl_h_1_d_bits_error;
  wire         _arbiters_1_io_tl_h_2_a_ready;
  wire         _arbiters_1_io_tl_h_2_d_valid;
  wire [2:0]   _arbiters_1_io_tl_h_2_d_bits_opcode;
  wire [2:0]   _arbiters_1_io_tl_h_2_d_bits_param;
  wire [3:0]   _arbiters_1_io_tl_h_2_d_bits_size;
  wire [5:0]   _arbiters_1_io_tl_h_2_d_bits_source;
  wire         _arbiters_1_io_tl_h_2_d_bits_sink;
  wire [127:0] _arbiters_1_io_tl_h_2_d_bits_data;
  wire         _arbiters_1_io_tl_h_2_d_bits_error;
  wire         _arbiters_1_io_tl_h_3_a_ready;
  wire         _arbiters_1_io_tl_h_3_d_valid;
  wire [2:0]   _arbiters_1_io_tl_h_3_d_bits_opcode;
  wire [2:0]   _arbiters_1_io_tl_h_3_d_bits_param;
  wire [3:0]   _arbiters_1_io_tl_h_3_d_bits_size;
  wire [5:0]   _arbiters_1_io_tl_h_3_d_bits_source;
  wire         _arbiters_1_io_tl_h_3_d_bits_sink;
  wire [127:0] _arbiters_1_io_tl_h_3_d_bits_data;
  wire         _arbiters_1_io_tl_h_3_d_bits_error;
  wire         _arbiters_0_io_tl_h_0_a_ready;
  wire         _arbiters_0_io_tl_h_0_d_valid;
  wire [2:0]   _arbiters_0_io_tl_h_0_d_bits_opcode;
  wire [2:0]   _arbiters_0_io_tl_h_0_d_bits_param;
  wire [3:0]   _arbiters_0_io_tl_h_0_d_bits_size;
  wire [5:0]   _arbiters_0_io_tl_h_0_d_bits_source;
  wire         _arbiters_0_io_tl_h_0_d_bits_sink;
  wire [127:0] _arbiters_0_io_tl_h_0_d_bits_data;
  wire         _arbiters_0_io_tl_h_0_d_bits_error;
  wire         _arbiters_0_io_tl_h_1_a_ready;
  wire         _arbiters_0_io_tl_h_1_d_valid;
  wire [2:0]   _arbiters_0_io_tl_h_1_d_bits_opcode;
  wire [2:0]   _arbiters_0_io_tl_h_1_d_bits_param;
  wire [3:0]   _arbiters_0_io_tl_h_1_d_bits_size;
  wire [5:0]   _arbiters_0_io_tl_h_1_d_bits_source;
  wire         _arbiters_0_io_tl_h_1_d_bits_sink;
  wire [127:0] _arbiters_0_io_tl_h_1_d_bits_data;
  wire         _arbiters_0_io_tl_h_1_d_bits_error;
  wire         _arbiters_0_io_tl_h_2_a_ready;
  wire         _arbiters_0_io_tl_h_2_d_valid;
  wire [2:0]   _arbiters_0_io_tl_h_2_d_bits_opcode;
  wire [2:0]   _arbiters_0_io_tl_h_2_d_bits_param;
  wire [3:0]   _arbiters_0_io_tl_h_2_d_bits_size;
  wire [5:0]   _arbiters_0_io_tl_h_2_d_bits_source;
  wire         _arbiters_0_io_tl_h_2_d_bits_sink;
  wire [127:0] _arbiters_0_io_tl_h_2_d_bits_data;
  wire         _arbiters_0_io_tl_h_2_d_bits_error;
  wire         _arbiters_0_io_tl_h_3_a_ready;
  wire         _arbiters_0_io_tl_h_3_d_valid;
  wire [2:0]   _arbiters_0_io_tl_h_3_d_bits_opcode;
  wire [2:0]   _arbiters_0_io_tl_h_3_d_bits_param;
  wire [3:0]   _arbiters_0_io_tl_h_3_d_bits_size;
  wire [5:0]   _arbiters_0_io_tl_h_3_d_bits_source;
  wire         _arbiters_0_io_tl_h_3_d_bits_sink;
  wire [127:0] _arbiters_0_io_tl_h_3_d_bits_data;
  wire         _arbiters_0_io_tl_h_3_d_bits_error;
  wire         _routers_3_io_tl_d_0_a_valid;
  wire [2:0]   _routers_3_io_tl_d_0_a_bits_opcode;
  wire [3:0]   _routers_3_io_tl_d_0_a_bits_size;
  wire [5:0]   _routers_3_io_tl_d_0_a_bits_source;
  wire [31:0]  _routers_3_io_tl_d_0_a_bits_address;
  wire [15:0]  _routers_3_io_tl_d_0_a_bits_mask;
  wire [127:0] _routers_3_io_tl_d_0_a_bits_data;
  wire         _routers_3_io_tl_d_0_d_ready;
  wire         _routers_3_io_tl_d_1_a_valid;
  wire [2:0]   _routers_3_io_tl_d_1_a_bits_opcode;
  wire [3:0]   _routers_3_io_tl_d_1_a_bits_size;
  wire [5:0]   _routers_3_io_tl_d_1_a_bits_source;
  wire [31:0]  _routers_3_io_tl_d_1_a_bits_address;
  wire [15:0]  _routers_3_io_tl_d_1_a_bits_mask;
  wire [127:0] _routers_3_io_tl_d_1_a_bits_data;
  wire         _routers_3_io_tl_d_1_d_ready;
  wire         _routers_2_io_tl_d_0_a_valid;
  wire [2:0]   _routers_2_io_tl_d_0_a_bits_opcode;
  wire [3:0]   _routers_2_io_tl_d_0_a_bits_size;
  wire [5:0]   _routers_2_io_tl_d_0_a_bits_source;
  wire [31:0]  _routers_2_io_tl_d_0_a_bits_address;
  wire [15:0]  _routers_2_io_tl_d_0_a_bits_mask;
  wire [127:0] _routers_2_io_tl_d_0_a_bits_data;
  wire         _routers_2_io_tl_d_0_d_ready;
  wire         _routers_2_io_tl_d_1_a_valid;
  wire [2:0]   _routers_2_io_tl_d_1_a_bits_opcode;
  wire [3:0]   _routers_2_io_tl_d_1_a_bits_size;
  wire [5:0]   _routers_2_io_tl_d_1_a_bits_source;
  wire [31:0]  _routers_2_io_tl_d_1_a_bits_address;
  wire [15:0]  _routers_2_io_tl_d_1_a_bits_mask;
  wire [127:0] _routers_2_io_tl_d_1_a_bits_data;
  wire         _routers_2_io_tl_d_1_d_ready;
  wire         _routers_1_io_tl_d_0_a_valid;
  wire [2:0]   _routers_1_io_tl_d_0_a_bits_opcode;
  wire [3:0]   _routers_1_io_tl_d_0_a_bits_size;
  wire [5:0]   _routers_1_io_tl_d_0_a_bits_source;
  wire [31:0]  _routers_1_io_tl_d_0_a_bits_address;
  wire [15:0]  _routers_1_io_tl_d_0_a_bits_mask;
  wire [127:0] _routers_1_io_tl_d_0_a_bits_data;
  wire         _routers_1_io_tl_d_0_d_ready;
  wire         _routers_1_io_tl_d_1_a_valid;
  wire [2:0]   _routers_1_io_tl_d_1_a_bits_opcode;
  wire [3:0]   _routers_1_io_tl_d_1_a_bits_size;
  wire [5:0]   _routers_1_io_tl_d_1_a_bits_source;
  wire [31:0]  _routers_1_io_tl_d_1_a_bits_address;
  wire [15:0]  _routers_1_io_tl_d_1_a_bits_mask;
  wire [127:0] _routers_1_io_tl_d_1_a_bits_data;
  wire         _routers_1_io_tl_d_1_d_ready;
  wire         _routers_0_io_tl_d_0_a_valid;
  wire [2:0]   _routers_0_io_tl_d_0_a_bits_opcode;
  wire [3:0]   _routers_0_io_tl_d_0_a_bits_size;
  wire [5:0]   _routers_0_io_tl_d_0_a_bits_source;
  wire [31:0]  _routers_0_io_tl_d_0_a_bits_address;
  wire [15:0]  _routers_0_io_tl_d_0_a_bits_mask;
  wire [127:0] _routers_0_io_tl_d_0_a_bits_data;
  wire         _routers_0_io_tl_d_0_d_ready;
  wire         _routers_0_io_tl_d_1_a_valid;
  wire [2:0]   _routers_0_io_tl_d_1_a_bits_opcode;
  wire [3:0]   _routers_0_io_tl_d_1_a_bits_size;
  wire [5:0]   _routers_0_io_tl_d_1_a_bits_source;
  wire [31:0]  _routers_0_io_tl_d_1_a_bits_address;
  wire [15:0]  _routers_0_io_tl_d_1_a_bits_mask;
  wire [127:0] _routers_0_io_tl_d_1_a_bits_data;
  wire         _routers_0_io_tl_d_1_d_ready;
  TlulRouter routers_0 (
    .clock                    (clock),
    .reset                    (reset),
    .io_tl_h_a_ready          (io_tl_h_0_a_ready),
    .io_tl_h_a_valid          (io_tl_h_0_a_valid),
    .io_tl_h_a_bits_opcode    (io_tl_h_0_a_bits_opcode),
    .io_tl_h_a_bits_size      (io_tl_h_0_a_bits_size),
    .io_tl_h_a_bits_source    (io_tl_h_0_a_bits_source),
    .io_tl_h_a_bits_address   (io_tl_h_0_a_bits_address),
    .io_tl_h_a_bits_mask      (io_tl_h_0_a_bits_mask),
    .io_tl_h_a_bits_data      (io_tl_h_0_a_bits_data),
    .io_tl_h_d_ready          (io_tl_h_0_d_ready),
    .io_tl_h_d_valid          (io_tl_h_0_d_valid),
    .io_tl_h_d_bits_opcode    (io_tl_h_0_d_bits_opcode),
    .io_tl_h_d_bits_param     (io_tl_h_0_d_bits_param),
    .io_tl_h_d_bits_size      (io_tl_h_0_d_bits_size),
    .io_tl_h_d_bits_source    (io_tl_h_0_d_bits_source),
    .io_tl_h_d_bits_sink      (io_tl_h_0_d_bits_sink),
    .io_tl_h_d_bits_data      (io_tl_h_0_d_bits_data),
    .io_tl_h_d_bits_error     (io_tl_h_0_d_bits_error),
    .io_tl_d_0_a_ready        (_arbiters_0_io_tl_h_0_a_ready),
    .io_tl_d_0_a_valid        (_routers_0_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_opcode  (_routers_0_io_tl_d_0_a_bits_opcode),
    .io_tl_d_0_a_bits_size    (_routers_0_io_tl_d_0_a_bits_size),
    .io_tl_d_0_a_bits_source  (_routers_0_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address (_routers_0_io_tl_d_0_a_bits_address),
    .io_tl_d_0_a_bits_mask    (_routers_0_io_tl_d_0_a_bits_mask),
    .io_tl_d_0_a_bits_data    (_routers_0_io_tl_d_0_a_bits_data),
    .io_tl_d_0_d_ready        (_routers_0_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid        (_arbiters_0_io_tl_h_0_d_valid),
    .io_tl_d_0_d_bits_opcode  (_arbiters_0_io_tl_h_0_d_bits_opcode),
    .io_tl_d_0_d_bits_param   (_arbiters_0_io_tl_h_0_d_bits_param),
    .io_tl_d_0_d_bits_size    (_arbiters_0_io_tl_h_0_d_bits_size),
    .io_tl_d_0_d_bits_source  (_arbiters_0_io_tl_h_0_d_bits_source),
    .io_tl_d_0_d_bits_sink    (_arbiters_0_io_tl_h_0_d_bits_sink),
    .io_tl_d_0_d_bits_data    (_arbiters_0_io_tl_h_0_d_bits_data),
    .io_tl_d_0_d_bits_error   (_arbiters_0_io_tl_h_0_d_bits_error),
    .io_tl_d_1_a_ready        (_arbiters_1_io_tl_h_0_a_ready),
    .io_tl_d_1_a_valid        (_routers_0_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_opcode  (_routers_0_io_tl_d_1_a_bits_opcode),
    .io_tl_d_1_a_bits_size    (_routers_0_io_tl_d_1_a_bits_size),
    .io_tl_d_1_a_bits_source  (_routers_0_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address (_routers_0_io_tl_d_1_a_bits_address),
    .io_tl_d_1_a_bits_mask    (_routers_0_io_tl_d_1_a_bits_mask),
    .io_tl_d_1_a_bits_data    (_routers_0_io_tl_d_1_a_bits_data),
    .io_tl_d_1_d_ready        (_routers_0_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid        (_arbiters_1_io_tl_h_0_d_valid),
    .io_tl_d_1_d_bits_opcode  (_arbiters_1_io_tl_h_0_d_bits_opcode),
    .io_tl_d_1_d_bits_param   (_arbiters_1_io_tl_h_0_d_bits_param),
    .io_tl_d_1_d_bits_size    (_arbiters_1_io_tl_h_0_d_bits_size),
    .io_tl_d_1_d_bits_source  (_arbiters_1_io_tl_h_0_d_bits_source),
    .io_tl_d_1_d_bits_sink    (_arbiters_1_io_tl_h_0_d_bits_sink),
    .io_tl_d_1_d_bits_data    (_arbiters_1_io_tl_h_0_d_bits_data),
    .io_tl_d_1_d_bits_error   (_arbiters_1_io_tl_h_0_d_bits_error)
  );
  TlulRouter routers_1 (
    .clock                    (clock),
    .reset                    (reset),
    .io_tl_h_a_ready          (io_tl_h_1_a_ready),
    .io_tl_h_a_valid          (io_tl_h_1_a_valid),
    .io_tl_h_a_bits_opcode    (io_tl_h_1_a_bits_opcode),
    .io_tl_h_a_bits_size      (io_tl_h_1_a_bits_size),
    .io_tl_h_a_bits_source    (io_tl_h_1_a_bits_source),
    .io_tl_h_a_bits_address   (io_tl_h_1_a_bits_address),
    .io_tl_h_a_bits_mask      (io_tl_h_1_a_bits_mask),
    .io_tl_h_a_bits_data      (io_tl_h_1_a_bits_data),
    .io_tl_h_d_ready          (io_tl_h_1_d_ready),
    .io_tl_h_d_valid          (io_tl_h_1_d_valid),
    .io_tl_h_d_bits_opcode    (io_tl_h_1_d_bits_opcode),
    .io_tl_h_d_bits_param     (io_tl_h_1_d_bits_param),
    .io_tl_h_d_bits_size      (io_tl_h_1_d_bits_size),
    .io_tl_h_d_bits_source    (io_tl_h_1_d_bits_source),
    .io_tl_h_d_bits_sink      (io_tl_h_1_d_bits_sink),
    .io_tl_h_d_bits_data      (io_tl_h_1_d_bits_data),
    .io_tl_h_d_bits_error     (io_tl_h_1_d_bits_error),
    .io_tl_d_0_a_ready        (_arbiters_0_io_tl_h_1_a_ready),
    .io_tl_d_0_a_valid        (_routers_1_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_opcode  (_routers_1_io_tl_d_0_a_bits_opcode),
    .io_tl_d_0_a_bits_size    (_routers_1_io_tl_d_0_a_bits_size),
    .io_tl_d_0_a_bits_source  (_routers_1_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address (_routers_1_io_tl_d_0_a_bits_address),
    .io_tl_d_0_a_bits_mask    (_routers_1_io_tl_d_0_a_bits_mask),
    .io_tl_d_0_a_bits_data    (_routers_1_io_tl_d_0_a_bits_data),
    .io_tl_d_0_d_ready        (_routers_1_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid        (_arbiters_0_io_tl_h_1_d_valid),
    .io_tl_d_0_d_bits_opcode  (_arbiters_0_io_tl_h_1_d_bits_opcode),
    .io_tl_d_0_d_bits_param   (_arbiters_0_io_tl_h_1_d_bits_param),
    .io_tl_d_0_d_bits_size    (_arbiters_0_io_tl_h_1_d_bits_size),
    .io_tl_d_0_d_bits_source  (_arbiters_0_io_tl_h_1_d_bits_source),
    .io_tl_d_0_d_bits_sink    (_arbiters_0_io_tl_h_1_d_bits_sink),
    .io_tl_d_0_d_bits_data    (_arbiters_0_io_tl_h_1_d_bits_data),
    .io_tl_d_0_d_bits_error   (_arbiters_0_io_tl_h_1_d_bits_error),
    .io_tl_d_1_a_ready        (_arbiters_1_io_tl_h_1_a_ready),
    .io_tl_d_1_a_valid        (_routers_1_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_opcode  (_routers_1_io_tl_d_1_a_bits_opcode),
    .io_tl_d_1_a_bits_size    (_routers_1_io_tl_d_1_a_bits_size),
    .io_tl_d_1_a_bits_source  (_routers_1_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address (_routers_1_io_tl_d_1_a_bits_address),
    .io_tl_d_1_a_bits_mask    (_routers_1_io_tl_d_1_a_bits_mask),
    .io_tl_d_1_a_bits_data    (_routers_1_io_tl_d_1_a_bits_data),
    .io_tl_d_1_d_ready        (_routers_1_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid        (_arbiters_1_io_tl_h_1_d_valid),
    .io_tl_d_1_d_bits_opcode  (_arbiters_1_io_tl_h_1_d_bits_opcode),
    .io_tl_d_1_d_bits_param   (_arbiters_1_io_tl_h_1_d_bits_param),
    .io_tl_d_1_d_bits_size    (_arbiters_1_io_tl_h_1_d_bits_size),
    .io_tl_d_1_d_bits_source  (_arbiters_1_io_tl_h_1_d_bits_source),
    .io_tl_d_1_d_bits_sink    (_arbiters_1_io_tl_h_1_d_bits_sink),
    .io_tl_d_1_d_bits_data    (_arbiters_1_io_tl_h_1_d_bits_data),
    .io_tl_d_1_d_bits_error   (_arbiters_1_io_tl_h_1_d_bits_error)
  );
  TlulRouter routers_2 (
    .clock                    (clock),
    .reset                    (reset),
    .io_tl_h_a_ready          (io_tl_h_2_a_ready),
    .io_tl_h_a_valid          (io_tl_h_2_a_valid),
    .io_tl_h_a_bits_opcode    (io_tl_h_2_a_bits_opcode),
    .io_tl_h_a_bits_size      (io_tl_h_2_a_bits_size),
    .io_tl_h_a_bits_source    (io_tl_h_2_a_bits_source),
    .io_tl_h_a_bits_address   (io_tl_h_2_a_bits_address),
    .io_tl_h_a_bits_mask      (io_tl_h_2_a_bits_mask),
    .io_tl_h_a_bits_data      (io_tl_h_2_a_bits_data),
    .io_tl_h_d_ready          (io_tl_h_2_d_ready),
    .io_tl_h_d_valid          (io_tl_h_2_d_valid),
    .io_tl_h_d_bits_opcode    (io_tl_h_2_d_bits_opcode),
    .io_tl_h_d_bits_param     (io_tl_h_2_d_bits_param),
    .io_tl_h_d_bits_size      (io_tl_h_2_d_bits_size),
    .io_tl_h_d_bits_source    (io_tl_h_2_d_bits_source),
    .io_tl_h_d_bits_sink      (io_tl_h_2_d_bits_sink),
    .io_tl_h_d_bits_data      (io_tl_h_2_d_bits_data),
    .io_tl_h_d_bits_error     (io_tl_h_2_d_bits_error),
    .io_tl_d_0_a_ready        (_arbiters_0_io_tl_h_2_a_ready),
    .io_tl_d_0_a_valid        (_routers_2_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_opcode  (_routers_2_io_tl_d_0_a_bits_opcode),
    .io_tl_d_0_a_bits_size    (_routers_2_io_tl_d_0_a_bits_size),
    .io_tl_d_0_a_bits_source  (_routers_2_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address (_routers_2_io_tl_d_0_a_bits_address),
    .io_tl_d_0_a_bits_mask    (_routers_2_io_tl_d_0_a_bits_mask),
    .io_tl_d_0_a_bits_data    (_routers_2_io_tl_d_0_a_bits_data),
    .io_tl_d_0_d_ready        (_routers_2_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid        (_arbiters_0_io_tl_h_2_d_valid),
    .io_tl_d_0_d_bits_opcode  (_arbiters_0_io_tl_h_2_d_bits_opcode),
    .io_tl_d_0_d_bits_param   (_arbiters_0_io_tl_h_2_d_bits_param),
    .io_tl_d_0_d_bits_size    (_arbiters_0_io_tl_h_2_d_bits_size),
    .io_tl_d_0_d_bits_source  (_arbiters_0_io_tl_h_2_d_bits_source),
    .io_tl_d_0_d_bits_sink    (_arbiters_0_io_tl_h_2_d_bits_sink),
    .io_tl_d_0_d_bits_data    (_arbiters_0_io_tl_h_2_d_bits_data),
    .io_tl_d_0_d_bits_error   (_arbiters_0_io_tl_h_2_d_bits_error),
    .io_tl_d_1_a_ready        (_arbiters_1_io_tl_h_2_a_ready),
    .io_tl_d_1_a_valid        (_routers_2_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_opcode  (_routers_2_io_tl_d_1_a_bits_opcode),
    .io_tl_d_1_a_bits_size    (_routers_2_io_tl_d_1_a_bits_size),
    .io_tl_d_1_a_bits_source  (_routers_2_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address (_routers_2_io_tl_d_1_a_bits_address),
    .io_tl_d_1_a_bits_mask    (_routers_2_io_tl_d_1_a_bits_mask),
    .io_tl_d_1_a_bits_data    (_routers_2_io_tl_d_1_a_bits_data),
    .io_tl_d_1_d_ready        (_routers_2_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid        (_arbiters_1_io_tl_h_2_d_valid),
    .io_tl_d_1_d_bits_opcode  (_arbiters_1_io_tl_h_2_d_bits_opcode),
    .io_tl_d_1_d_bits_param   (_arbiters_1_io_tl_h_2_d_bits_param),
    .io_tl_d_1_d_bits_size    (_arbiters_1_io_tl_h_2_d_bits_size),
    .io_tl_d_1_d_bits_source  (_arbiters_1_io_tl_h_2_d_bits_source),
    .io_tl_d_1_d_bits_sink    (_arbiters_1_io_tl_h_2_d_bits_sink),
    .io_tl_d_1_d_bits_data    (_arbiters_1_io_tl_h_2_d_bits_data),
    .io_tl_d_1_d_bits_error   (_arbiters_1_io_tl_h_2_d_bits_error)
  );
  TlulRouter routers_3 (
    .clock                    (clock),
    .reset                    (reset),
    .io_tl_h_a_ready          (io_tl_h_3_a_ready),
    .io_tl_h_a_valid          (io_tl_h_3_a_valid),
    .io_tl_h_a_bits_opcode    (io_tl_h_3_a_bits_opcode),
    .io_tl_h_a_bits_size      (io_tl_h_3_a_bits_size),
    .io_tl_h_a_bits_source    (io_tl_h_3_a_bits_source),
    .io_tl_h_a_bits_address   (io_tl_h_3_a_bits_address),
    .io_tl_h_a_bits_mask      (io_tl_h_3_a_bits_mask),
    .io_tl_h_a_bits_data      (io_tl_h_3_a_bits_data),
    .io_tl_h_d_ready          (io_tl_h_3_d_ready),
    .io_tl_h_d_valid          (io_tl_h_3_d_valid),
    .io_tl_h_d_bits_opcode    (io_tl_h_3_d_bits_opcode),
    .io_tl_h_d_bits_param     (io_tl_h_3_d_bits_param),
    .io_tl_h_d_bits_size      (io_tl_h_3_d_bits_size),
    .io_tl_h_d_bits_source    (io_tl_h_3_d_bits_source),
    .io_tl_h_d_bits_sink      (io_tl_h_3_d_bits_sink),
    .io_tl_h_d_bits_data      (io_tl_h_3_d_bits_data),
    .io_tl_h_d_bits_error     (io_tl_h_3_d_bits_error),
    .io_tl_d_0_a_ready        (_arbiters_0_io_tl_h_3_a_ready),
    .io_tl_d_0_a_valid        (_routers_3_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_opcode  (_routers_3_io_tl_d_0_a_bits_opcode),
    .io_tl_d_0_a_bits_size    (_routers_3_io_tl_d_0_a_bits_size),
    .io_tl_d_0_a_bits_source  (_routers_3_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address (_routers_3_io_tl_d_0_a_bits_address),
    .io_tl_d_0_a_bits_mask    (_routers_3_io_tl_d_0_a_bits_mask),
    .io_tl_d_0_a_bits_data    (_routers_3_io_tl_d_0_a_bits_data),
    .io_tl_d_0_d_ready        (_routers_3_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid        (_arbiters_0_io_tl_h_3_d_valid),
    .io_tl_d_0_d_bits_opcode  (_arbiters_0_io_tl_h_3_d_bits_opcode),
    .io_tl_d_0_d_bits_param   (_arbiters_0_io_tl_h_3_d_bits_param),
    .io_tl_d_0_d_bits_size    (_arbiters_0_io_tl_h_3_d_bits_size),
    .io_tl_d_0_d_bits_source  (_arbiters_0_io_tl_h_3_d_bits_source),
    .io_tl_d_0_d_bits_sink    (_arbiters_0_io_tl_h_3_d_bits_sink),
    .io_tl_d_0_d_bits_data    (_arbiters_0_io_tl_h_3_d_bits_data),
    .io_tl_d_0_d_bits_error   (_arbiters_0_io_tl_h_3_d_bits_error),
    .io_tl_d_1_a_ready        (_arbiters_1_io_tl_h_3_a_ready),
    .io_tl_d_1_a_valid        (_routers_3_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_opcode  (_routers_3_io_tl_d_1_a_bits_opcode),
    .io_tl_d_1_a_bits_size    (_routers_3_io_tl_d_1_a_bits_size),
    .io_tl_d_1_a_bits_source  (_routers_3_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address (_routers_3_io_tl_d_1_a_bits_address),
    .io_tl_d_1_a_bits_mask    (_routers_3_io_tl_d_1_a_bits_mask),
    .io_tl_d_1_a_bits_data    (_routers_3_io_tl_d_1_a_bits_data),
    .io_tl_d_1_d_ready        (_routers_3_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid        (_arbiters_1_io_tl_h_3_d_valid),
    .io_tl_d_1_d_bits_opcode  (_arbiters_1_io_tl_h_3_d_bits_opcode),
    .io_tl_d_1_d_bits_param   (_arbiters_1_io_tl_h_3_d_bits_param),
    .io_tl_d_1_d_bits_size    (_arbiters_1_io_tl_h_3_d_bits_size),
    .io_tl_d_1_d_bits_source  (_arbiters_1_io_tl_h_3_d_bits_source),
    .io_tl_d_1_d_bits_sink    (_arbiters_1_io_tl_h_3_d_bits_sink),
    .io_tl_d_1_d_bits_data    (_arbiters_1_io_tl_h_3_d_bits_data),
    .io_tl_d_1_d_bits_error   (_arbiters_1_io_tl_h_3_d_bits_error)
  );
  TlulArbiter arbiters_0 (
    .clock                    (clock),
    .reset                    (reset),
    .io_tl_h_0_a_ready        (_arbiters_0_io_tl_h_0_a_ready),
    .io_tl_h_0_a_valid        (_routers_0_io_tl_d_0_a_valid),
    .io_tl_h_0_a_bits_opcode  (_routers_0_io_tl_d_0_a_bits_opcode),
    .io_tl_h_0_a_bits_size    (_routers_0_io_tl_d_0_a_bits_size),
    .io_tl_h_0_a_bits_source  (_routers_0_io_tl_d_0_a_bits_source),
    .io_tl_h_0_a_bits_address (_routers_0_io_tl_d_0_a_bits_address),
    .io_tl_h_0_a_bits_mask    (_routers_0_io_tl_d_0_a_bits_mask),
    .io_tl_h_0_a_bits_data    (_routers_0_io_tl_d_0_a_bits_data),
    .io_tl_h_0_d_ready        (_routers_0_io_tl_d_0_d_ready),
    .io_tl_h_0_d_valid        (_arbiters_0_io_tl_h_0_d_valid),
    .io_tl_h_0_d_bits_opcode  (_arbiters_0_io_tl_h_0_d_bits_opcode),
    .io_tl_h_0_d_bits_param   (_arbiters_0_io_tl_h_0_d_bits_param),
    .io_tl_h_0_d_bits_size    (_arbiters_0_io_tl_h_0_d_bits_size),
    .io_tl_h_0_d_bits_source  (_arbiters_0_io_tl_h_0_d_bits_source),
    .io_tl_h_0_d_bits_sink    (_arbiters_0_io_tl_h_0_d_bits_sink),
    .io_tl_h_0_d_bits_data    (_arbiters_0_io_tl_h_0_d_bits_data),
    .io_tl_h_0_d_bits_error   (_arbiters_0_io_tl_h_0_d_bits_error),
    .io_tl_h_1_a_ready        (_arbiters_0_io_tl_h_1_a_ready),
    .io_tl_h_1_a_valid        (_routers_1_io_tl_d_0_a_valid),
    .io_tl_h_1_a_bits_opcode  (_routers_1_io_tl_d_0_a_bits_opcode),
    .io_tl_h_1_a_bits_size    (_routers_1_io_tl_d_0_a_bits_size),
    .io_tl_h_1_a_bits_source  (_routers_1_io_tl_d_0_a_bits_source),
    .io_tl_h_1_a_bits_address (_routers_1_io_tl_d_0_a_bits_address),
    .io_tl_h_1_a_bits_mask    (_routers_1_io_tl_d_0_a_bits_mask),
    .io_tl_h_1_a_bits_data    (_routers_1_io_tl_d_0_a_bits_data),
    .io_tl_h_1_d_ready        (_routers_1_io_tl_d_0_d_ready),
    .io_tl_h_1_d_valid        (_arbiters_0_io_tl_h_1_d_valid),
    .io_tl_h_1_d_bits_opcode  (_arbiters_0_io_tl_h_1_d_bits_opcode),
    .io_tl_h_1_d_bits_param   (_arbiters_0_io_tl_h_1_d_bits_param),
    .io_tl_h_1_d_bits_size    (_arbiters_0_io_tl_h_1_d_bits_size),
    .io_tl_h_1_d_bits_source  (_arbiters_0_io_tl_h_1_d_bits_source),
    .io_tl_h_1_d_bits_sink    (_arbiters_0_io_tl_h_1_d_bits_sink),
    .io_tl_h_1_d_bits_data    (_arbiters_0_io_tl_h_1_d_bits_data),
    .io_tl_h_1_d_bits_error   (_arbiters_0_io_tl_h_1_d_bits_error),
    .io_tl_h_2_a_ready        (_arbiters_0_io_tl_h_2_a_ready),
    .io_tl_h_2_a_valid        (_routers_2_io_tl_d_0_a_valid),
    .io_tl_h_2_a_bits_opcode  (_routers_2_io_tl_d_0_a_bits_opcode),
    .io_tl_h_2_a_bits_size    (_routers_2_io_tl_d_0_a_bits_size),
    .io_tl_h_2_a_bits_source  (_routers_2_io_tl_d_0_a_bits_source),
    .io_tl_h_2_a_bits_address (_routers_2_io_tl_d_0_a_bits_address),
    .io_tl_h_2_a_bits_mask    (_routers_2_io_tl_d_0_a_bits_mask),
    .io_tl_h_2_a_bits_data    (_routers_2_io_tl_d_0_a_bits_data),
    .io_tl_h_2_d_ready        (_routers_2_io_tl_d_0_d_ready),
    .io_tl_h_2_d_valid        (_arbiters_0_io_tl_h_2_d_valid),
    .io_tl_h_2_d_bits_opcode  (_arbiters_0_io_tl_h_2_d_bits_opcode),
    .io_tl_h_2_d_bits_param   (_arbiters_0_io_tl_h_2_d_bits_param),
    .io_tl_h_2_d_bits_size    (_arbiters_0_io_tl_h_2_d_bits_size),
    .io_tl_h_2_d_bits_source  (_arbiters_0_io_tl_h_2_d_bits_source),
    .io_tl_h_2_d_bits_sink    (_arbiters_0_io_tl_h_2_d_bits_sink),
    .io_tl_h_2_d_bits_data    (_arbiters_0_io_tl_h_2_d_bits_data),
    .io_tl_h_2_d_bits_error   (_arbiters_0_io_tl_h_2_d_bits_error),
    .io_tl_h_3_a_ready        (_arbiters_0_io_tl_h_3_a_ready),
    .io_tl_h_3_a_valid        (_routers_3_io_tl_d_0_a_valid),
    .io_tl_h_3_a_bits_opcode  (_routers_3_io_tl_d_0_a_bits_opcode),
    .io_tl_h_3_a_bits_size    (_routers_3_io_tl_d_0_a_bits_size),
    .io_tl_h_3_a_bits_source  (_routers_3_io_tl_d_0_a_bits_source),
    .io_tl_h_3_a_bits_address (_routers_3_io_tl_d_0_a_bits_address),
    .io_tl_h_3_a_bits_mask    (_routers_3_io_tl_d_0_a_bits_mask),
    .io_tl_h_3_a_bits_data    (_routers_3_io_tl_d_0_a_bits_data),
    .io_tl_h_3_d_ready        (_routers_3_io_tl_d_0_d_ready),
    .io_tl_h_3_d_valid        (_arbiters_0_io_tl_h_3_d_valid),
    .io_tl_h_3_d_bits_opcode  (_arbiters_0_io_tl_h_3_d_bits_opcode),
    .io_tl_h_3_d_bits_param   (_arbiters_0_io_tl_h_3_d_bits_param),
    .io_tl_h_3_d_bits_size    (_arbiters_0_io_tl_h_3_d_bits_size),
    .io_tl_h_3_d_bits_source  (_arbiters_0_io_tl_h_3_d_bits_source),
    .io_tl_h_3_d_bits_sink    (_arbiters_0_io_tl_h_3_d_bits_sink),
    .io_tl_h_3_d_bits_data    (_arbiters_0_io_tl_h_3_d_bits_data),
    .io_tl_h_3_d_bits_error   (_arbiters_0_io_tl_h_3_d_bits_error),
    .io_tl_d_a_ready          (io_tl_d_0_a_ready),
    .io_tl_d_a_valid          (io_tl_d_0_a_valid),
    .io_tl_d_a_bits_opcode    (io_tl_d_0_a_bits_opcode),
    .io_tl_d_a_bits_size      (io_tl_d_0_a_bits_size),
    .io_tl_d_a_bits_source    (io_tl_d_0_a_bits_source),
    .io_tl_d_a_bits_address   (io_tl_d_0_a_bits_address),
    .io_tl_d_a_bits_mask      (io_tl_d_0_a_bits_mask),
    .io_tl_d_a_bits_data      (io_tl_d_0_a_bits_data),
    .io_tl_d_d_ready          (io_tl_d_0_d_ready),
    .io_tl_d_d_valid          (io_tl_d_0_d_valid),
    .io_tl_d_d_bits_opcode    (io_tl_d_0_d_bits_opcode),
    .io_tl_d_d_bits_param     (io_tl_d_0_d_bits_param),
    .io_tl_d_d_bits_size      (io_tl_d_0_d_bits_size),
    .io_tl_d_d_bits_source    (io_tl_d_0_d_bits_source),
    .io_tl_d_d_bits_sink      (io_tl_d_0_d_bits_sink),
    .io_tl_d_d_bits_data      (io_tl_d_0_d_bits_data),
    .io_tl_d_d_bits_error     (io_tl_d_0_d_bits_error)
  );
  TlulArbiter arbiters_1 (
    .clock                    (clock),
    .reset                    (reset),
    .io_tl_h_0_a_ready        (_arbiters_1_io_tl_h_0_a_ready),
    .io_tl_h_0_a_valid        (_routers_0_io_tl_d_1_a_valid),
    .io_tl_h_0_a_bits_opcode  (_routers_0_io_tl_d_1_a_bits_opcode),
    .io_tl_h_0_a_bits_size    (_routers_0_io_tl_d_1_a_bits_size),
    .io_tl_h_0_a_bits_source  (_routers_0_io_tl_d_1_a_bits_source),
    .io_tl_h_0_a_bits_address (_routers_0_io_tl_d_1_a_bits_address),
    .io_tl_h_0_a_bits_mask    (_routers_0_io_tl_d_1_a_bits_mask),
    .io_tl_h_0_a_bits_data    (_routers_0_io_tl_d_1_a_bits_data),
    .io_tl_h_0_d_ready        (_routers_0_io_tl_d_1_d_ready),
    .io_tl_h_0_d_valid        (_arbiters_1_io_tl_h_0_d_valid),
    .io_tl_h_0_d_bits_opcode  (_arbiters_1_io_tl_h_0_d_bits_opcode),
    .io_tl_h_0_d_bits_param   (_arbiters_1_io_tl_h_0_d_bits_param),
    .io_tl_h_0_d_bits_size    (_arbiters_1_io_tl_h_0_d_bits_size),
    .io_tl_h_0_d_bits_source  (_arbiters_1_io_tl_h_0_d_bits_source),
    .io_tl_h_0_d_bits_sink    (_arbiters_1_io_tl_h_0_d_bits_sink),
    .io_tl_h_0_d_bits_data    (_arbiters_1_io_tl_h_0_d_bits_data),
    .io_tl_h_0_d_bits_error   (_arbiters_1_io_tl_h_0_d_bits_error),
    .io_tl_h_1_a_ready        (_arbiters_1_io_tl_h_1_a_ready),
    .io_tl_h_1_a_valid        (_routers_1_io_tl_d_1_a_valid),
    .io_tl_h_1_a_bits_opcode  (_routers_1_io_tl_d_1_a_bits_opcode),
    .io_tl_h_1_a_bits_size    (_routers_1_io_tl_d_1_a_bits_size),
    .io_tl_h_1_a_bits_source  (_routers_1_io_tl_d_1_a_bits_source),
    .io_tl_h_1_a_bits_address (_routers_1_io_tl_d_1_a_bits_address),
    .io_tl_h_1_a_bits_mask    (_routers_1_io_tl_d_1_a_bits_mask),
    .io_tl_h_1_a_bits_data    (_routers_1_io_tl_d_1_a_bits_data),
    .io_tl_h_1_d_ready        (_routers_1_io_tl_d_1_d_ready),
    .io_tl_h_1_d_valid        (_arbiters_1_io_tl_h_1_d_valid),
    .io_tl_h_1_d_bits_opcode  (_arbiters_1_io_tl_h_1_d_bits_opcode),
    .io_tl_h_1_d_bits_param   (_arbiters_1_io_tl_h_1_d_bits_param),
    .io_tl_h_1_d_bits_size    (_arbiters_1_io_tl_h_1_d_bits_size),
    .io_tl_h_1_d_bits_source  (_arbiters_1_io_tl_h_1_d_bits_source),
    .io_tl_h_1_d_bits_sink    (_arbiters_1_io_tl_h_1_d_bits_sink),
    .io_tl_h_1_d_bits_data    (_arbiters_1_io_tl_h_1_d_bits_data),
    .io_tl_h_1_d_bits_error   (_arbiters_1_io_tl_h_1_d_bits_error),
    .io_tl_h_2_a_ready        (_arbiters_1_io_tl_h_2_a_ready),
    .io_tl_h_2_a_valid        (_routers_2_io_tl_d_1_a_valid),
    .io_tl_h_2_a_bits_opcode  (_routers_2_io_tl_d_1_a_bits_opcode),
    .io_tl_h_2_a_bits_size    (_routers_2_io_tl_d_1_a_bits_size),
    .io_tl_h_2_a_bits_source  (_routers_2_io_tl_d_1_a_bits_source),
    .io_tl_h_2_a_bits_address (_routers_2_io_tl_d_1_a_bits_address),
    .io_tl_h_2_a_bits_mask    (_routers_2_io_tl_d_1_a_bits_mask),
    .io_tl_h_2_a_bits_data    (_routers_2_io_tl_d_1_a_bits_data),
    .io_tl_h_2_d_ready        (_routers_2_io_tl_d_1_d_ready),
    .io_tl_h_2_d_valid        (_arbiters_1_io_tl_h_2_d_valid),
    .io_tl_h_2_d_bits_opcode  (_arbiters_1_io_tl_h_2_d_bits_opcode),
    .io_tl_h_2_d_bits_param   (_arbiters_1_io_tl_h_2_d_bits_param),
    .io_tl_h_2_d_bits_size    (_arbiters_1_io_tl_h_2_d_bits_size),
    .io_tl_h_2_d_bits_source  (_arbiters_1_io_tl_h_2_d_bits_source),
    .io_tl_h_2_d_bits_sink    (_arbiters_1_io_tl_h_2_d_bits_sink),
    .io_tl_h_2_d_bits_data    (_arbiters_1_io_tl_h_2_d_bits_data),
    .io_tl_h_2_d_bits_error   (_arbiters_1_io_tl_h_2_d_bits_error),
    .io_tl_h_3_a_ready        (_arbiters_1_io_tl_h_3_a_ready),
    .io_tl_h_3_a_valid        (_routers_3_io_tl_d_1_a_valid),
    .io_tl_h_3_a_bits_opcode  (_routers_3_io_tl_d_1_a_bits_opcode),
    .io_tl_h_3_a_bits_size    (_routers_3_io_tl_d_1_a_bits_size),
    .io_tl_h_3_a_bits_source  (_routers_3_io_tl_d_1_a_bits_source),
    .io_tl_h_3_a_bits_address (_routers_3_io_tl_d_1_a_bits_address),
    .io_tl_h_3_a_bits_mask    (_routers_3_io_tl_d_1_a_bits_mask),
    .io_tl_h_3_a_bits_data    (_routers_3_io_tl_d_1_a_bits_data),
    .io_tl_h_3_d_ready        (_routers_3_io_tl_d_1_d_ready),
    .io_tl_h_3_d_valid        (_arbiters_1_io_tl_h_3_d_valid),
    .io_tl_h_3_d_bits_opcode  (_arbiters_1_io_tl_h_3_d_bits_opcode),
    .io_tl_h_3_d_bits_param   (_arbiters_1_io_tl_h_3_d_bits_param),
    .io_tl_h_3_d_bits_size    (_arbiters_1_io_tl_h_3_d_bits_size),
    .io_tl_h_3_d_bits_source  (_arbiters_1_io_tl_h_3_d_bits_source),
    .io_tl_h_3_d_bits_sink    (_arbiters_1_io_tl_h_3_d_bits_sink),
    .io_tl_h_3_d_bits_data    (_arbiters_1_io_tl_h_3_d_bits_data),
    .io_tl_h_3_d_bits_error   (_arbiters_1_io_tl_h_3_d_bits_error),
    .io_tl_d_a_ready          (io_tl_d_1_a_ready),
    .io_tl_d_a_valid          (io_tl_d_1_a_valid),
    .io_tl_d_a_bits_opcode    (io_tl_d_1_a_bits_opcode),
    .io_tl_d_a_bits_size      (io_tl_d_1_a_bits_size),
    .io_tl_d_a_bits_source    (io_tl_d_1_a_bits_source),
    .io_tl_d_a_bits_address   (io_tl_d_1_a_bits_address),
    .io_tl_d_a_bits_mask      (io_tl_d_1_a_bits_mask),
    .io_tl_d_a_bits_data      (io_tl_d_1_a_bits_data),
    .io_tl_d_d_ready          (io_tl_d_1_d_ready),
    .io_tl_d_d_valid          (io_tl_d_1_d_valid),
    .io_tl_d_d_bits_opcode    (io_tl_d_1_d_bits_opcode),
    .io_tl_d_d_bits_param     (io_tl_d_1_d_bits_param),
    .io_tl_d_d_bits_size      (io_tl_d_1_d_bits_size),
    .io_tl_d_d_bits_source    (io_tl_d_1_d_bits_source),
    .io_tl_d_d_bits_sink      (io_tl_d_1_d_bits_sink),
    .io_tl_d_d_bits_data      (io_tl_d_1_d_bits_data),
    .io_tl_d_d_bits_error     (io_tl_d_1_d_bits_error)
  );
endmodule
