// 四个入口按编号对应主机读、主机写、LSU、调试。内部有两个数据存储分区。
// 原始实现  hdl/chisel/src/coralnpu/BankedDtcm.scala
// 直接子实例  RawTlulSram ×1   RawTlulSram_1 ×1   TlulLocalXbar ×1
// CoralNPU M4 | BankedDtcm | Chisel
module BankedDtcm(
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
  output         io_tl_h_3_d_bits_error
);

  wire         _xbar_io_tl_d_0_a_valid;
  wire [2:0]   _xbar_io_tl_d_0_a_bits_opcode;
  wire [3:0]   _xbar_io_tl_d_0_a_bits_size;
  wire [7:0]   _xbar_io_tl_d_0_a_bits_source;
  wire [31:0]  _xbar_io_tl_d_0_a_bits_address;
  wire [15:0]  _xbar_io_tl_d_0_a_bits_mask;
  wire [127:0] _xbar_io_tl_d_0_a_bits_data;
  wire         _xbar_io_tl_d_0_d_ready;
  wire         _xbar_io_tl_d_1_a_valid;
  wire [2:0]   _xbar_io_tl_d_1_a_bits_opcode;
  wire [3:0]   _xbar_io_tl_d_1_a_bits_size;
  wire [7:0]   _xbar_io_tl_d_1_a_bits_source;
  wire [31:0]  _xbar_io_tl_d_1_a_bits_address;
  wire [15:0]  _xbar_io_tl_d_1_a_bits_mask;
  wire [127:0] _xbar_io_tl_d_1_a_bits_data;
  wire         _xbar_io_tl_d_1_d_ready;
  wire         _banks_1_io_tl_a_ready;
  wire         _banks_1_io_tl_d_valid;
  wire [2:0]   _banks_1_io_tl_d_bits_opcode;
  wire [2:0]   _banks_1_io_tl_d_bits_param;
  wire [3:0]   _banks_1_io_tl_d_bits_size;
  wire [7:0]   _banks_1_io_tl_d_bits_source;
  wire         _banks_1_io_tl_d_bits_sink;
  wire [127:0] _banks_1_io_tl_d_bits_data;
  wire         _banks_1_io_tl_d_bits_error;
  wire         _banks_0_io_tl_a_ready;
  wire         _banks_0_io_tl_d_valid;
  wire [2:0]   _banks_0_io_tl_d_bits_opcode;
  wire [2:0]   _banks_0_io_tl_d_bits_param;
  wire [3:0]   _banks_0_io_tl_d_bits_size;
  wire [7:0]   _banks_0_io_tl_d_bits_source;
  wire         _banks_0_io_tl_d_bits_sink;
  wire [127:0] _banks_0_io_tl_d_bits_data;
  wire         _banks_0_io_tl_d_bits_error;
  RawTlulSram banks_0 (
    .clock                (clock),
    .reset                (reset),
    .io_tl_a_ready        (_banks_0_io_tl_a_ready),
    .io_tl_a_valid        (_xbar_io_tl_d_0_a_valid),
    .io_tl_a_bits_opcode  (_xbar_io_tl_d_0_a_bits_opcode),
    .io_tl_a_bits_size    (_xbar_io_tl_d_0_a_bits_size),
    .io_tl_a_bits_source  (_xbar_io_tl_d_0_a_bits_source),
    .io_tl_a_bits_address (_xbar_io_tl_d_0_a_bits_address),
    .io_tl_a_bits_mask    (_xbar_io_tl_d_0_a_bits_mask),
    .io_tl_a_bits_data    (_xbar_io_tl_d_0_a_bits_data),
    .io_tl_d_ready        (_xbar_io_tl_d_0_d_ready),
    .io_tl_d_valid        (_banks_0_io_tl_d_valid),
    .io_tl_d_bits_opcode  (_banks_0_io_tl_d_bits_opcode),
    .io_tl_d_bits_param   (_banks_0_io_tl_d_bits_param),
    .io_tl_d_bits_size    (_banks_0_io_tl_d_bits_size),
    .io_tl_d_bits_source  (_banks_0_io_tl_d_bits_source),
    .io_tl_d_bits_sink    (_banks_0_io_tl_d_bits_sink),
    .io_tl_d_bits_data    (_banks_0_io_tl_d_bits_data),
    .io_tl_d_bits_error   (_banks_0_io_tl_d_bits_error)
  );
  RawTlulSram_1 banks_1 (
    .clock                (clock),
    .reset                (reset),
    .io_tl_a_ready        (_banks_1_io_tl_a_ready),
    .io_tl_a_valid        (_xbar_io_tl_d_1_a_valid),
    .io_tl_a_bits_opcode  (_xbar_io_tl_d_1_a_bits_opcode),
    .io_tl_a_bits_size    (_xbar_io_tl_d_1_a_bits_size),
    .io_tl_a_bits_source  (_xbar_io_tl_d_1_a_bits_source),
    .io_tl_a_bits_address (_xbar_io_tl_d_1_a_bits_address),
    .io_tl_a_bits_mask    (_xbar_io_tl_d_1_a_bits_mask),
    .io_tl_a_bits_data    (_xbar_io_tl_d_1_a_bits_data),
    .io_tl_d_ready        (_xbar_io_tl_d_1_d_ready),
    .io_tl_d_valid        (_banks_1_io_tl_d_valid),
    .io_tl_d_bits_opcode  (_banks_1_io_tl_d_bits_opcode),
    .io_tl_d_bits_param   (_banks_1_io_tl_d_bits_param),
    .io_tl_d_bits_size    (_banks_1_io_tl_d_bits_size),
    .io_tl_d_bits_source  (_banks_1_io_tl_d_bits_source),
    .io_tl_d_bits_sink    (_banks_1_io_tl_d_bits_sink),
    .io_tl_d_bits_data    (_banks_1_io_tl_d_bits_data),
    .io_tl_d_bits_error   (_banks_1_io_tl_d_bits_error)
  );
  TlulLocalXbar xbar (
    .clock                    (clock),
    .reset                    (reset),
    .io_tl_h_0_a_ready        (io_tl_h_0_a_ready),
    .io_tl_h_0_a_valid        (io_tl_h_0_a_valid),
    .io_tl_h_0_a_bits_opcode  (io_tl_h_0_a_bits_opcode),
    .io_tl_h_0_a_bits_size    (io_tl_h_0_a_bits_size),
    .io_tl_h_0_a_bits_source  (io_tl_h_0_a_bits_source),
    .io_tl_h_0_a_bits_address (io_tl_h_0_a_bits_address),
    .io_tl_h_0_a_bits_mask    (io_tl_h_0_a_bits_mask),
    .io_tl_h_0_a_bits_data    (io_tl_h_0_a_bits_data),
    .io_tl_h_0_d_ready        (io_tl_h_0_d_ready),
    .io_tl_h_0_d_valid        (io_tl_h_0_d_valid),
    .io_tl_h_0_d_bits_opcode  (io_tl_h_0_d_bits_opcode),
    .io_tl_h_0_d_bits_param   (io_tl_h_0_d_bits_param),
    .io_tl_h_0_d_bits_size    (io_tl_h_0_d_bits_size),
    .io_tl_h_0_d_bits_source  (io_tl_h_0_d_bits_source),
    .io_tl_h_0_d_bits_sink    (io_tl_h_0_d_bits_sink),
    .io_tl_h_0_d_bits_data    (io_tl_h_0_d_bits_data),
    .io_tl_h_0_d_bits_error   (io_tl_h_0_d_bits_error),
    .io_tl_h_1_a_ready        (io_tl_h_1_a_ready),
    .io_tl_h_1_a_valid        (io_tl_h_1_a_valid),
    .io_tl_h_1_a_bits_opcode  (io_tl_h_1_a_bits_opcode),
    .io_tl_h_1_a_bits_size    (io_tl_h_1_a_bits_size),
    .io_tl_h_1_a_bits_source  (io_tl_h_1_a_bits_source),
    .io_tl_h_1_a_bits_address (io_tl_h_1_a_bits_address),
    .io_tl_h_1_a_bits_mask    (io_tl_h_1_a_bits_mask),
    .io_tl_h_1_a_bits_data    (io_tl_h_1_a_bits_data),
    .io_tl_h_1_d_ready        (io_tl_h_1_d_ready),
    .io_tl_h_1_d_valid        (io_tl_h_1_d_valid),
    .io_tl_h_1_d_bits_opcode  (io_tl_h_1_d_bits_opcode),
    .io_tl_h_1_d_bits_param   (io_tl_h_1_d_bits_param),
    .io_tl_h_1_d_bits_size    (io_tl_h_1_d_bits_size),
    .io_tl_h_1_d_bits_source  (io_tl_h_1_d_bits_source),
    .io_tl_h_1_d_bits_sink    (io_tl_h_1_d_bits_sink),
    .io_tl_h_1_d_bits_data    (io_tl_h_1_d_bits_data),
    .io_tl_h_1_d_bits_error   (io_tl_h_1_d_bits_error),
    .io_tl_h_2_a_ready        (io_tl_h_2_a_ready),
    .io_tl_h_2_a_valid        (io_tl_h_2_a_valid),
    .io_tl_h_2_a_bits_opcode  (io_tl_h_2_a_bits_opcode),
    .io_tl_h_2_a_bits_size    (io_tl_h_2_a_bits_size),
    .io_tl_h_2_a_bits_source  (io_tl_h_2_a_bits_source),
    .io_tl_h_2_a_bits_address (io_tl_h_2_a_bits_address),
    .io_tl_h_2_a_bits_mask    (io_tl_h_2_a_bits_mask),
    .io_tl_h_2_a_bits_data    (io_tl_h_2_a_bits_data),
    .io_tl_h_2_d_ready        (io_tl_h_2_d_ready),
    .io_tl_h_2_d_valid        (io_tl_h_2_d_valid),
    .io_tl_h_2_d_bits_opcode  (io_tl_h_2_d_bits_opcode),
    .io_tl_h_2_d_bits_param   (io_tl_h_2_d_bits_param),
    .io_tl_h_2_d_bits_size    (io_tl_h_2_d_bits_size),
    .io_tl_h_2_d_bits_source  (io_tl_h_2_d_bits_source),
    .io_tl_h_2_d_bits_sink    (io_tl_h_2_d_bits_sink),
    .io_tl_h_2_d_bits_data    (io_tl_h_2_d_bits_data),
    .io_tl_h_2_d_bits_error   (io_tl_h_2_d_bits_error),
    .io_tl_h_3_a_ready        (io_tl_h_3_a_ready),
    .io_tl_h_3_a_valid        (io_tl_h_3_a_valid),
    .io_tl_h_3_a_bits_opcode  (io_tl_h_3_a_bits_opcode),
    .io_tl_h_3_a_bits_size    (io_tl_h_3_a_bits_size),
    .io_tl_h_3_a_bits_source  (io_tl_h_3_a_bits_source),
    .io_tl_h_3_a_bits_address (io_tl_h_3_a_bits_address),
    .io_tl_h_3_a_bits_mask    (io_tl_h_3_a_bits_mask),
    .io_tl_h_3_a_bits_data    (io_tl_h_3_a_bits_data),
    .io_tl_h_3_d_ready        (io_tl_h_3_d_ready),
    .io_tl_h_3_d_valid        (io_tl_h_3_d_valid),
    .io_tl_h_3_d_bits_opcode  (io_tl_h_3_d_bits_opcode),
    .io_tl_h_3_d_bits_param   (io_tl_h_3_d_bits_param),
    .io_tl_h_3_d_bits_size    (io_tl_h_3_d_bits_size),
    .io_tl_h_3_d_bits_source  (io_tl_h_3_d_bits_source),
    .io_tl_h_3_d_bits_sink    (io_tl_h_3_d_bits_sink),
    .io_tl_h_3_d_bits_data    (io_tl_h_3_d_bits_data),
    .io_tl_h_3_d_bits_error   (io_tl_h_3_d_bits_error),
    .io_tl_d_0_a_ready        (_banks_0_io_tl_a_ready),
    .io_tl_d_0_a_valid        (_xbar_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_opcode  (_xbar_io_tl_d_0_a_bits_opcode),
    .io_tl_d_0_a_bits_size    (_xbar_io_tl_d_0_a_bits_size),
    .io_tl_d_0_a_bits_source  (_xbar_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address (_xbar_io_tl_d_0_a_bits_address),
    .io_tl_d_0_a_bits_mask    (_xbar_io_tl_d_0_a_bits_mask),
    .io_tl_d_0_a_bits_data    (_xbar_io_tl_d_0_a_bits_data),
    .io_tl_d_0_d_ready        (_xbar_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid        (_banks_0_io_tl_d_valid),
    .io_tl_d_0_d_bits_opcode  (_banks_0_io_tl_d_bits_opcode),
    .io_tl_d_0_d_bits_param   (_banks_0_io_tl_d_bits_param),
    .io_tl_d_0_d_bits_size    (_banks_0_io_tl_d_bits_size),
    .io_tl_d_0_d_bits_source  (_banks_0_io_tl_d_bits_source),
    .io_tl_d_0_d_bits_sink    (_banks_0_io_tl_d_bits_sink),
    .io_tl_d_0_d_bits_data    (_banks_0_io_tl_d_bits_data),
    .io_tl_d_0_d_bits_error   (_banks_0_io_tl_d_bits_error),
    .io_tl_d_1_a_ready        (_banks_1_io_tl_a_ready),
    .io_tl_d_1_a_valid        (_xbar_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_opcode  (_xbar_io_tl_d_1_a_bits_opcode),
    .io_tl_d_1_a_bits_size    (_xbar_io_tl_d_1_a_bits_size),
    .io_tl_d_1_a_bits_source  (_xbar_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address (_xbar_io_tl_d_1_a_bits_address),
    .io_tl_d_1_a_bits_mask    (_xbar_io_tl_d_1_a_bits_mask),
    .io_tl_d_1_a_bits_data    (_xbar_io_tl_d_1_a_bits_data),
    .io_tl_d_1_d_ready        (_xbar_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid        (_banks_1_io_tl_d_valid),
    .io_tl_d_1_d_bits_opcode  (_banks_1_io_tl_d_bits_opcode),
    .io_tl_d_1_d_bits_param   (_banks_1_io_tl_d_bits_param),
    .io_tl_d_1_d_bits_size    (_banks_1_io_tl_d_bits_size),
    .io_tl_d_1_d_bits_source  (_banks_1_io_tl_d_bits_source),
    .io_tl_d_1_d_bits_sink    (_banks_1_io_tl_d_bits_sink),
    .io_tl_d_1_d_bits_data    (_banks_1_io_tl_d_bits_data),
    .io_tl_d_1_d_bits_error   (_banks_1_io_tl_d_bits_error)
  );
endmodule
