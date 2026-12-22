// Coral M4 · TlulRouter_13
// 原始实现  hdl/chisel/src/bus/TlulRouter.scala
// 主机 A → Router_17 → 3 个设备或错误端。
// 主机 D ← Arbiter4_TileLink_D_Channel ← 设备应答或错误应答。
module TlulRouter_13 (
  input  wire            clock,
  input  wire            reset,

  // tl_h_a
  output wire            io_tl_h_a_ready,
  input  wire            io_tl_h_a_valid,
  input  wire [2:0]      io_tl_h_a_bits_opcode,
  input  wire [2:0]      io_tl_h_a_bits_param,
  input  wire [3:0]      io_tl_h_a_bits_size,
  input  wire [5:0]      io_tl_h_a_bits_source,
  input  wire [31:0]     io_tl_h_a_bits_address,
  input  wire [15:0]     io_tl_h_a_bits_mask,
  input  wire [127:0]    io_tl_h_a_bits_data,

  // tl_h_d
  input  wire            io_tl_h_d_ready,
  output wire            io_tl_h_d_valid,
  output wire [2:0]      io_tl_h_d_bits_opcode,
  output wire [2:0]      io_tl_h_d_bits_param,
  output wire [3:0]      io_tl_h_d_bits_size,
  output wire [5:0]      io_tl_h_d_bits_source,
  output wire            io_tl_h_d_bits_sink,
  output wire [127:0]    io_tl_h_d_bits_data,
  output wire            io_tl_h_d_bits_error,

  // tl_d_0_a
  input  wire            io_tl_d_0_a_ready,
  output wire            io_tl_d_0_a_valid,
  output wire [2:0]      io_tl_d_0_a_bits_opcode,
  output wire [3:0]      io_tl_d_0_a_bits_size,
  output wire [5:0]      io_tl_d_0_a_bits_source,
  output wire [31:0]     io_tl_d_0_a_bits_address,
  output wire [15:0]     io_tl_d_0_a_bits_mask,
  output wire [127:0]    io_tl_d_0_a_bits_data,

  // tl_d_0_d
  output wire            io_tl_d_0_d_ready,
  input  wire            io_tl_d_0_d_valid,
  input  wire [2:0]      io_tl_d_0_d_bits_opcode,
  input  wire [2:0]      io_tl_d_0_d_bits_param,
  input  wire [3:0]      io_tl_d_0_d_bits_size,
  input  wire [5:0]      io_tl_d_0_d_bits_source,
  input  wire            io_tl_d_0_d_bits_sink,
  input  wire [127:0]    io_tl_d_0_d_bits_data,
  input  wire            io_tl_d_0_d_bits_error,

  // tl_d_1_a
  input  wire            io_tl_d_1_a_ready,
  output wire            io_tl_d_1_a_valid,
  output wire [2:0]      io_tl_d_1_a_bits_opcode,
  output wire [3:0]      io_tl_d_1_a_bits_size,
  output wire [5:0]      io_tl_d_1_a_bits_source,
  output wire [31:0]     io_tl_d_1_a_bits_address,
  output wire [15:0]     io_tl_d_1_a_bits_mask,
  output wire [127:0]    io_tl_d_1_a_bits_data,

  // tl_d_1_d
  output wire            io_tl_d_1_d_ready,
  input  wire            io_tl_d_1_d_valid,
  input  wire [2:0]      io_tl_d_1_d_bits_opcode,
  input  wire [2:0]      io_tl_d_1_d_bits_param,
  input  wire [3:0]      io_tl_d_1_d_bits_size,
  input  wire [5:0]      io_tl_d_1_d_bits_source,
  input  wire            io_tl_d_1_d_bits_sink,
  input  wire [127:0]    io_tl_d_1_d_bits_data,
  input  wire            io_tl_d_1_d_bits_error,

  // tl_d_2_a
  input  wire            io_tl_d_2_a_ready,
  output wire            io_tl_d_2_a_valid,
  output wire [2:0]      io_tl_d_2_a_bits_opcode,
  output wire [2:0]      io_tl_d_2_a_bits_param,
  output wire [3:0]      io_tl_d_2_a_bits_size,
  output wire [5:0]      io_tl_d_2_a_bits_source,
  output wire [31:0]     io_tl_d_2_a_bits_address,
  output wire [15:0]     io_tl_d_2_a_bits_mask,
  output wire [127:0]    io_tl_d_2_a_bits_data,

  // tl_d_2_d
  output wire            io_tl_d_2_d_ready,
  input  wire            io_tl_d_2_d_valid,
  input  wire [2:0]      io_tl_d_2_d_bits_opcode,
  input  wire [2:0]      io_tl_d_2_d_bits_param,
  input  wire [3:0]      io_tl_d_2_d_bits_size,
  input  wire [5:0]      io_tl_d_2_d_bits_source,
  input  wire            io_tl_d_2_d_bits_sink,
  input  wire [127:0]    io_tl_d_2_d_bits_data,
  input  wire            io_tl_d_2_d_bits_error
);

  wire           miss_a_ready;
  wire           miss_a_valid;
  wire [2:0]     miss_a_bits_opcode;
  wire [3:0]     miss_a_bits_size;
  wire [5:0]     miss_a_bits_source;
  wire           miss_d_ready;
  wire           miss_d_valid;
  wire [2:0]     miss_d_bits_opcode;
  wire [3:0]     miss_d_bits_size;
  wire [5:0]     miss_d_bits_source;
  wire           miss_d_bits_error;

  // ① A 请求按地址选端口，最后一路接未命中处理器。
  Router_17 router (
    .clock                      (clock),
    .reset                      (reset),
    .io_in_ready                (io_tl_h_a_ready),
    .io_in_valid                (io_tl_h_a_valid),
    .io_in_bits_opcode          (io_tl_h_a_bits_opcode),
    .io_in_bits_param           (io_tl_h_a_bits_param),
    .io_in_bits_size            (io_tl_h_a_bits_size),
    .io_in_bits_source          (io_tl_h_a_bits_source),
    .io_in_bits_address         (io_tl_h_a_bits_address),
    .io_in_bits_mask            (io_tl_h_a_bits_mask),
    .io_in_bits_data            (io_tl_h_a_bits_data),
    .io_out_0_ready             (io_tl_d_0_a_ready),
    .io_out_0_valid             (io_tl_d_0_a_valid),
    .io_out_0_bits_opcode       (io_tl_d_0_a_bits_opcode),
    .io_out_0_bits_size         (io_tl_d_0_a_bits_size),
    .io_out_0_bits_source       (io_tl_d_0_a_bits_source),
    .io_out_0_bits_address      (io_tl_d_0_a_bits_address),
    .io_out_0_bits_mask         (io_tl_d_0_a_bits_mask),
    .io_out_0_bits_data         (io_tl_d_0_a_bits_data),
    .io_out_1_ready             (io_tl_d_1_a_ready),
    .io_out_1_valid             (io_tl_d_1_a_valid),
    .io_out_1_bits_opcode       (io_tl_d_1_a_bits_opcode),
    .io_out_1_bits_size         (io_tl_d_1_a_bits_size),
    .io_out_1_bits_source       (io_tl_d_1_a_bits_source),
    .io_out_1_bits_address      (io_tl_d_1_a_bits_address),
    .io_out_1_bits_mask         (io_tl_d_1_a_bits_mask),
    .io_out_1_bits_data         (io_tl_d_1_a_bits_data),
    .io_out_2_ready             (io_tl_d_2_a_ready),
    .io_out_2_valid             (io_tl_d_2_a_valid),
    .io_out_2_bits_opcode       (io_tl_d_2_a_bits_opcode),
    .io_out_2_bits_param        (io_tl_d_2_a_bits_param),
    .io_out_2_bits_size         (io_tl_d_2_a_bits_size),
    .io_out_2_bits_source       (io_tl_d_2_a_bits_source),
    .io_out_2_bits_address      (io_tl_d_2_a_bits_address),
    .io_out_2_bits_mask         (io_tl_d_2_a_bits_mask),
    .io_out_2_bits_data         (io_tl_d_2_a_bits_data),
    .io_out_3_ready             (miss_a_ready),
    .io_out_3_valid             (miss_a_valid),
    .io_out_3_bits_opcode       (miss_a_bits_opcode),
    .io_out_3_bits_size         (miss_a_bits_size),
    .io_out_3_bits_source       (miss_a_bits_source)
  );

  // ② 未命中也要回送原 source，避免上游永远等待。
  RawTlulErrorResponder err_resp (
    .clock                      (clock),
    .reset                      (reset),
    .io_tl_h_a_ready            (miss_a_ready),
    .io_tl_h_a_valid            (miss_a_valid),
    .io_tl_h_a_bits_opcode      (miss_a_bits_opcode),
    .io_tl_h_a_bits_size        (miss_a_bits_size),
    .io_tl_h_a_bits_source      (miss_a_bits_source),
    .io_tl_h_d_ready            (miss_d_ready),
    .io_tl_h_d_valid            (miss_d_valid),
    .io_tl_h_d_bits_opcode      (miss_d_bits_opcode),
    .io_tl_h_d_bits_size        (miss_d_bits_size),
    .io_tl_h_d_bits_source      (miss_d_bits_source),
    .io_tl_h_d_bits_error       (miss_d_bits_error)
  );

  // ③ D 应答统一仲裁，反压只送给选中的返回端。
  Arbiter4_TileLink_D_Channel d_arb (
    .io_in_0_ready              (io_tl_d_0_d_ready),
    .io_in_0_valid              (io_tl_d_0_d_valid),
    .io_in_0_bits_opcode        (io_tl_d_0_d_bits_opcode),
    .io_in_0_bits_param         (io_tl_d_0_d_bits_param),
    .io_in_0_bits_size          (io_tl_d_0_d_bits_size),
    .io_in_0_bits_source        (io_tl_d_0_d_bits_source),
    .io_in_0_bits_sink          (io_tl_d_0_d_bits_sink),
    .io_in_0_bits_data          (io_tl_d_0_d_bits_data),
    .io_in_0_bits_error         (io_tl_d_0_d_bits_error),
    .io_in_1_ready              (io_tl_d_1_d_ready),
    .io_in_1_valid              (io_tl_d_1_d_valid),
    .io_in_1_bits_opcode        (io_tl_d_1_d_bits_opcode),
    .io_in_1_bits_param         (io_tl_d_1_d_bits_param),
    .io_in_1_bits_size          (io_tl_d_1_d_bits_size),
    .io_in_1_bits_source        (io_tl_d_1_d_bits_source),
    .io_in_1_bits_sink          (io_tl_d_1_d_bits_sink),
    .io_in_1_bits_data          (io_tl_d_1_d_bits_data),
    .io_in_1_bits_error         (io_tl_d_1_d_bits_error),
    .io_in_2_ready              (io_tl_d_2_d_ready),
    .io_in_2_valid              (io_tl_d_2_d_valid),
    .io_in_2_bits_opcode        (io_tl_d_2_d_bits_opcode),
    .io_in_2_bits_param         (io_tl_d_2_d_bits_param),
    .io_in_2_bits_size          (io_tl_d_2_d_bits_size),
    .io_in_2_bits_source        (io_tl_d_2_d_bits_source),
    .io_in_2_bits_sink          (io_tl_d_2_d_bits_sink),
    .io_in_2_bits_data          (io_tl_d_2_d_bits_data),
    .io_in_2_bits_error         (io_tl_d_2_d_bits_error),
    .io_in_3_ready              (miss_d_ready),
    .io_in_3_valid              (miss_d_valid),
    .io_in_3_bits_opcode        (miss_d_bits_opcode),
    .io_in_3_bits_size          (miss_d_bits_size),
    .io_in_3_bits_source        (miss_d_bits_source),
    .io_in_3_bits_error         (miss_d_bits_error),
    .io_out_ready               (io_tl_h_d_ready),
    .io_out_valid               (io_tl_h_d_valid),
    .io_out_bits_opcode         (io_tl_h_d_bits_opcode),
    .io_out_bits_param          (io_tl_h_d_bits_param),
    .io_out_bits_size           (io_tl_h_d_bits_size),
    .io_out_bits_source         (io_tl_h_d_bits_source),
    .io_out_bits_sink           (io_tl_h_d_bits_sink),
    .io_out_bits_data           (io_tl_h_d_bits_data),
    .io_out_bits_error          (io_tl_h_d_bits_error)
  );
endmodule
