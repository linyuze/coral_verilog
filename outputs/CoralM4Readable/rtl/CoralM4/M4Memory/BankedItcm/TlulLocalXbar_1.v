// Coral M4 · TlulLocalXbar_1
// 原始实现  hdl/chisel/src/bus/TlulLocalXbar.scala
// 5 行 × 1 列。每行一个主机路由器，每列一个存储体仲裁器。
// 沿 h0_bank0_a 看请求，沿 h0_bank0_d 反向看应答。
module TlulLocalXbar_1 (
  input  wire            clock,
  input  wire            reset,

  // tl_h_0_a
  output wire            io_tl_h_0_a_ready,
  input  wire            io_tl_h_0_a_valid,
  input  wire [2:0]      io_tl_h_0_a_bits_opcode,
  input  wire [3:0]      io_tl_h_0_a_bits_size,
  input  wire [5:0]      io_tl_h_0_a_bits_source,
  input  wire [31:0]     io_tl_h_0_a_bits_address,
  input  wire [15:0]     io_tl_h_0_a_bits_mask,
  input  wire [127:0]    io_tl_h_0_a_bits_data,

  // tl_h_0_d
  input  wire            io_tl_h_0_d_ready,
  output wire            io_tl_h_0_d_valid,
  output wire [2:0]      io_tl_h_0_d_bits_opcode,
  output wire [2:0]      io_tl_h_0_d_bits_param,
  output wire [3:0]      io_tl_h_0_d_bits_size,
  output wire [5:0]      io_tl_h_0_d_bits_source,
  output wire            io_tl_h_0_d_bits_sink,
  output wire [127:0]    io_tl_h_0_d_bits_data,
  output wire            io_tl_h_0_d_bits_error,

  // tl_h_1_a
  output wire            io_tl_h_1_a_ready,
  input  wire            io_tl_h_1_a_valid,
  input  wire [2:0]      io_tl_h_1_a_bits_opcode,
  input  wire [3:0]      io_tl_h_1_a_bits_size,
  input  wire [5:0]      io_tl_h_1_a_bits_source,
  input  wire [31:0]     io_tl_h_1_a_bits_address,
  input  wire [15:0]     io_tl_h_1_a_bits_mask,
  input  wire [127:0]    io_tl_h_1_a_bits_data,

  // tl_h_1_d
  input  wire            io_tl_h_1_d_ready,
  output wire            io_tl_h_1_d_valid,
  output wire [2:0]      io_tl_h_1_d_bits_opcode,
  output wire [2:0]      io_tl_h_1_d_bits_param,
  output wire [3:0]      io_tl_h_1_d_bits_size,
  output wire [5:0]      io_tl_h_1_d_bits_source,
  output wire            io_tl_h_1_d_bits_sink,
  output wire [127:0]    io_tl_h_1_d_bits_data,
  output wire            io_tl_h_1_d_bits_error,

  // tl_h_2_a
  output wire            io_tl_h_2_a_ready,
  input  wire            io_tl_h_2_a_valid,
  input  wire [5:0]      io_tl_h_2_a_bits_source,
  input  wire [31:0]     io_tl_h_2_a_bits_address,

  // tl_h_2_d
  input  wire            io_tl_h_2_d_ready,
  output wire            io_tl_h_2_d_valid,
  output wire [2:0]      io_tl_h_2_d_bits_opcode,
  output wire [2:0]      io_tl_h_2_d_bits_param,
  output wire [3:0]      io_tl_h_2_d_bits_size,
  output wire [5:0]      io_tl_h_2_d_bits_source,
  output wire            io_tl_h_2_d_bits_sink,
  output wire [127:0]    io_tl_h_2_d_bits_data,
  output wire            io_tl_h_2_d_bits_error,

  // tl_h_3_a
  output wire            io_tl_h_3_a_ready,
  input  wire            io_tl_h_3_a_valid,
  input  wire [2:0]      io_tl_h_3_a_bits_opcode,
  input  wire [3:0]      io_tl_h_3_a_bits_size,
  input  wire [5:0]      io_tl_h_3_a_bits_source,
  input  wire [31:0]     io_tl_h_3_a_bits_address,
  input  wire [15:0]     io_tl_h_3_a_bits_mask,
  input  wire [127:0]    io_tl_h_3_a_bits_data,

  // tl_h_3_d
  input  wire            io_tl_h_3_d_ready,
  output wire            io_tl_h_3_d_valid,
  output wire [2:0]      io_tl_h_3_d_bits_opcode,
  output wire [2:0]      io_tl_h_3_d_bits_param,
  output wire [3:0]      io_tl_h_3_d_bits_size,
  output wire [5:0]      io_tl_h_3_d_bits_source,
  output wire            io_tl_h_3_d_bits_sink,
  output wire [127:0]    io_tl_h_3_d_bits_data,
  output wire            io_tl_h_3_d_bits_error,

  // tl_h_4_a
  output wire            io_tl_h_4_a_ready,
  input  wire            io_tl_h_4_a_valid,
  input  wire [2:0]      io_tl_h_4_a_bits_opcode,
  input  wire [3:0]      io_tl_h_4_a_bits_size,
  input  wire [5:0]      io_tl_h_4_a_bits_source,
  input  wire [31:0]     io_tl_h_4_a_bits_address,
  input  wire [15:0]     io_tl_h_4_a_bits_mask,
  input  wire [127:0]    io_tl_h_4_a_bits_data,

  // tl_h_4_d
  input  wire            io_tl_h_4_d_ready,
  output wire            io_tl_h_4_d_valid,
  output wire [2:0]      io_tl_h_4_d_bits_opcode,
  output wire [2:0]      io_tl_h_4_d_bits_param,
  output wire [3:0]      io_tl_h_4_d_bits_size,
  output wire [5:0]      io_tl_h_4_d_bits_source,
  output wire            io_tl_h_4_d_bits_sink,
  output wire [127:0]    io_tl_h_4_d_bits_data,
  output wire            io_tl_h_4_d_bits_error,

  // tl_d_0_a
  input  wire            io_tl_d_0_a_ready,
  output wire            io_tl_d_0_a_valid,
  output wire [2:0]      io_tl_d_0_a_bits_opcode,
  output wire [3:0]      io_tl_d_0_a_bits_size,
  output wire [8:0]      io_tl_d_0_a_bits_source,
  output wire [31:0]     io_tl_d_0_a_bits_address,
  output wire [15:0]     io_tl_d_0_a_bits_mask,
  output wire [127:0]    io_tl_d_0_a_bits_data,

  // tl_d_0_d
  output wire            io_tl_d_0_d_ready,
  input  wire            io_tl_d_0_d_valid,
  input  wire [2:0]      io_tl_d_0_d_bits_opcode,
  input  wire [2:0]      io_tl_d_0_d_bits_param,
  input  wire [3:0]      io_tl_d_0_d_bits_size,
  input  wire [8:0]      io_tl_d_0_d_bits_source,
  input  wire            io_tl_d_0_d_bits_sink,
  input  wire [127:0]    io_tl_d_0_d_bits_data,
  input  wire            io_tl_d_0_d_bits_error
);

  // 主机 0 对应的一行。a 表示请求，d 表示应答。
  wire           h0_bank0_a_ready;
  wire           h0_bank0_a_valid;
  wire [2:0]     h0_bank0_a_bits_opcode;
  wire [3:0]     h0_bank0_a_bits_size;
  wire [5:0]     h0_bank0_a_bits_source;
  wire [31:0]    h0_bank0_a_bits_address;
  wire [15:0]    h0_bank0_a_bits_mask;
  wire [127:0]   h0_bank0_a_bits_data;
  wire           h0_bank0_d_ready;
  wire           h0_bank0_d_valid;
  wire [2:0]     h0_bank0_d_bits_opcode;
  wire [2:0]     h0_bank0_d_bits_param;
  wire [3:0]     h0_bank0_d_bits_size;
  wire [5:0]     h0_bank0_d_bits_source;
  wire           h0_bank0_d_bits_sink;
  wire [127:0]   h0_bank0_d_bits_data;
  wire           h0_bank0_d_bits_error;
  // 主机 1 对应的一行。a 表示请求，d 表示应答。
  wire           h1_bank0_a_ready;
  wire           h1_bank0_a_valid;
  wire [2:0]     h1_bank0_a_bits_opcode;
  wire [3:0]     h1_bank0_a_bits_size;
  wire [5:0]     h1_bank0_a_bits_source;
  wire [31:0]    h1_bank0_a_bits_address;
  wire [15:0]    h1_bank0_a_bits_mask;
  wire [127:0]   h1_bank0_a_bits_data;
  wire           h1_bank0_d_ready;
  wire           h1_bank0_d_valid;
  wire [2:0]     h1_bank0_d_bits_opcode;
  wire [2:0]     h1_bank0_d_bits_param;
  wire [3:0]     h1_bank0_d_bits_size;
  wire [5:0]     h1_bank0_d_bits_source;
  wire           h1_bank0_d_bits_sink;
  wire [127:0]   h1_bank0_d_bits_data;
  wire           h1_bank0_d_bits_error;
  // 主机 2 对应的一行。a 表示请求，d 表示应答。
  wire           h2_bank0_a_ready;
  wire           h2_bank0_a_valid;
  wire [2:0]     h2_bank0_a_bits_opcode;
  wire [3:0]     h2_bank0_a_bits_size;
  wire [5:0]     h2_bank0_a_bits_source;
  wire [31:0]    h2_bank0_a_bits_address;
  wire [15:0]    h2_bank0_a_bits_mask;
  wire [127:0]   h2_bank0_a_bits_data;
  wire           h2_bank0_d_ready;
  wire           h2_bank0_d_valid;
  wire [2:0]     h2_bank0_d_bits_opcode;
  wire [2:0]     h2_bank0_d_bits_param;
  wire [3:0]     h2_bank0_d_bits_size;
  wire [5:0]     h2_bank0_d_bits_source;
  wire           h2_bank0_d_bits_sink;
  wire [127:0]   h2_bank0_d_bits_data;
  wire           h2_bank0_d_bits_error;
  // 主机 3 对应的一行。a 表示请求，d 表示应答。
  wire           h3_bank0_a_ready;
  wire           h3_bank0_a_valid;
  wire [2:0]     h3_bank0_a_bits_opcode;
  wire [3:0]     h3_bank0_a_bits_size;
  wire [5:0]     h3_bank0_a_bits_source;
  wire [31:0]    h3_bank0_a_bits_address;
  wire [15:0]    h3_bank0_a_bits_mask;
  wire [127:0]   h3_bank0_a_bits_data;
  wire           h3_bank0_d_ready;
  wire           h3_bank0_d_valid;
  wire [2:0]     h3_bank0_d_bits_opcode;
  wire [2:0]     h3_bank0_d_bits_param;
  wire [3:0]     h3_bank0_d_bits_size;
  wire [5:0]     h3_bank0_d_bits_source;
  wire           h3_bank0_d_bits_sink;
  wire [127:0]   h3_bank0_d_bits_data;
  wire           h3_bank0_d_bits_error;
  // 主机 4 对应的一行。a 表示请求，d 表示应答。
  wire           h4_bank0_a_ready;
  wire           h4_bank0_a_valid;
  wire [2:0]     h4_bank0_a_bits_opcode;
  wire [3:0]     h4_bank0_a_bits_size;
  wire [5:0]     h4_bank0_a_bits_source;
  wire [31:0]    h4_bank0_a_bits_address;
  wire [15:0]    h4_bank0_a_bits_mask;
  wire [127:0]   h4_bank0_a_bits_data;
  wire           h4_bank0_d_ready;
  wire           h4_bank0_d_valid;
  wire [2:0]     h4_bank0_d_bits_opcode;
  wire [2:0]     h4_bank0_d_bits_param;
  wire [3:0]     h4_bank0_d_bits_size;
  wire [5:0]     h4_bank0_d_bits_source;
  wire           h4_bank0_d_bits_sink;
  wire [127:0]   h4_bank0_d_bits_data;
  wire           h4_bank0_d_bits_error;

  // 行 0 · 地址译码
  TlulRouter_4 routers_0 (
    .clock                      (clock),
    .reset                      (reset),
    .io_tl_h_a_ready            (io_tl_h_0_a_ready),
    .io_tl_h_a_valid            (io_tl_h_0_a_valid),
    .io_tl_h_a_bits_opcode      (io_tl_h_0_a_bits_opcode),
    .io_tl_h_a_bits_size        (io_tl_h_0_a_bits_size),
    .io_tl_h_a_bits_source      (io_tl_h_0_a_bits_source),
    .io_tl_h_a_bits_address     (io_tl_h_0_a_bits_address),
    .io_tl_h_a_bits_mask        (io_tl_h_0_a_bits_mask),
    .io_tl_h_a_bits_data        (io_tl_h_0_a_bits_data),
    .io_tl_h_d_ready            (io_tl_h_0_d_ready),
    .io_tl_h_d_valid            (io_tl_h_0_d_valid),
    .io_tl_h_d_bits_opcode      (io_tl_h_0_d_bits_opcode),
    .io_tl_h_d_bits_param       (io_tl_h_0_d_bits_param),
    .io_tl_h_d_bits_size        (io_tl_h_0_d_bits_size),
    .io_tl_h_d_bits_source      (io_tl_h_0_d_bits_source),
    .io_tl_h_d_bits_sink        (io_tl_h_0_d_bits_sink),
    .io_tl_h_d_bits_data        (io_tl_h_0_d_bits_data),
    .io_tl_h_d_bits_error       (io_tl_h_0_d_bits_error),
    .io_tl_d_0_a_ready          (h0_bank0_a_ready),
    .io_tl_d_0_a_valid          (h0_bank0_a_valid),
    .io_tl_d_0_a_bits_opcode    (h0_bank0_a_bits_opcode),
    .io_tl_d_0_a_bits_size      (h0_bank0_a_bits_size),
    .io_tl_d_0_a_bits_source    (h0_bank0_a_bits_source),
    .io_tl_d_0_a_bits_address   (h0_bank0_a_bits_address),
    .io_tl_d_0_a_bits_mask      (h0_bank0_a_bits_mask),
    .io_tl_d_0_a_bits_data      (h0_bank0_a_bits_data),
    .io_tl_d_0_d_ready          (h0_bank0_d_ready),
    .io_tl_d_0_d_valid          (h0_bank0_d_valid),
    .io_tl_d_0_d_bits_opcode    (h0_bank0_d_bits_opcode),
    .io_tl_d_0_d_bits_param     (h0_bank0_d_bits_param),
    .io_tl_d_0_d_bits_size      (h0_bank0_d_bits_size),
    .io_tl_d_0_d_bits_source    (h0_bank0_d_bits_source),
    .io_tl_d_0_d_bits_sink      (h0_bank0_d_bits_sink),
    .io_tl_d_0_d_bits_data      (h0_bank0_d_bits_data),
    .io_tl_d_0_d_bits_error     (h0_bank0_d_bits_error)
  );

  // 行 1 · 地址译码
  TlulRouter_4 routers_1 (
    .clock                      (clock),
    .reset                      (reset),
    .io_tl_h_a_ready            (io_tl_h_1_a_ready),
    .io_tl_h_a_valid            (io_tl_h_1_a_valid),
    .io_tl_h_a_bits_opcode      (io_tl_h_1_a_bits_opcode),
    .io_tl_h_a_bits_size        (io_tl_h_1_a_bits_size),
    .io_tl_h_a_bits_source      (io_tl_h_1_a_bits_source),
    .io_tl_h_a_bits_address     (io_tl_h_1_a_bits_address),
    .io_tl_h_a_bits_mask        (io_tl_h_1_a_bits_mask),
    .io_tl_h_a_bits_data        (io_tl_h_1_a_bits_data),
    .io_tl_h_d_ready            (io_tl_h_1_d_ready),
    .io_tl_h_d_valid            (io_tl_h_1_d_valid),
    .io_tl_h_d_bits_opcode      (io_tl_h_1_d_bits_opcode),
    .io_tl_h_d_bits_param       (io_tl_h_1_d_bits_param),
    .io_tl_h_d_bits_size        (io_tl_h_1_d_bits_size),
    .io_tl_h_d_bits_source      (io_tl_h_1_d_bits_source),
    .io_tl_h_d_bits_sink        (io_tl_h_1_d_bits_sink),
    .io_tl_h_d_bits_data        (io_tl_h_1_d_bits_data),
    .io_tl_h_d_bits_error       (io_tl_h_1_d_bits_error),
    .io_tl_d_0_a_ready          (h1_bank0_a_ready),
    .io_tl_d_0_a_valid          (h1_bank0_a_valid),
    .io_tl_d_0_a_bits_opcode    (h1_bank0_a_bits_opcode),
    .io_tl_d_0_a_bits_size      (h1_bank0_a_bits_size),
    .io_tl_d_0_a_bits_source    (h1_bank0_a_bits_source),
    .io_tl_d_0_a_bits_address   (h1_bank0_a_bits_address),
    .io_tl_d_0_a_bits_mask      (h1_bank0_a_bits_mask),
    .io_tl_d_0_a_bits_data      (h1_bank0_a_bits_data),
    .io_tl_d_0_d_ready          (h1_bank0_d_ready),
    .io_tl_d_0_d_valid          (h1_bank0_d_valid),
    .io_tl_d_0_d_bits_opcode    (h1_bank0_d_bits_opcode),
    .io_tl_d_0_d_bits_param     (h1_bank0_d_bits_param),
    .io_tl_d_0_d_bits_size      (h1_bank0_d_bits_size),
    .io_tl_d_0_d_bits_source    (h1_bank0_d_bits_source),
    .io_tl_d_0_d_bits_sink      (h1_bank0_d_bits_sink),
    .io_tl_d_0_d_bits_data      (h1_bank0_d_bits_data),
    .io_tl_d_0_d_bits_error     (h1_bank0_d_bits_error)
  );

  // 行 2 · 取指固定读取整行 16 字节
  TlulRouter_4 routers_2 (
    .clock                      (clock),
    .reset                      (reset),
    .io_tl_h_a_ready            (io_tl_h_2_a_ready),
    .io_tl_h_a_valid            (io_tl_h_2_a_valid),
    .io_tl_h_a_bits_opcode      (3'd4),
    .io_tl_h_a_bits_size        (4'd4),
    .io_tl_h_a_bits_source      (io_tl_h_2_a_bits_source),
    .io_tl_h_a_bits_address     (io_tl_h_2_a_bits_address),
    .io_tl_h_a_bits_mask        (16'hffff),
    .io_tl_h_a_bits_data        (128'd0),
    .io_tl_h_d_ready            (io_tl_h_2_d_ready),
    .io_tl_h_d_valid            (io_tl_h_2_d_valid),
    .io_tl_h_d_bits_opcode      (io_tl_h_2_d_bits_opcode),
    .io_tl_h_d_bits_param       (io_tl_h_2_d_bits_param),
    .io_tl_h_d_bits_size        (io_tl_h_2_d_bits_size),
    .io_tl_h_d_bits_source      (io_tl_h_2_d_bits_source),
    .io_tl_h_d_bits_sink        (io_tl_h_2_d_bits_sink),
    .io_tl_h_d_bits_data        (io_tl_h_2_d_bits_data),
    .io_tl_h_d_bits_error       (io_tl_h_2_d_bits_error),
    .io_tl_d_0_a_ready          (h2_bank0_a_ready),
    .io_tl_d_0_a_valid          (h2_bank0_a_valid),
    .io_tl_d_0_a_bits_opcode    (h2_bank0_a_bits_opcode),
    .io_tl_d_0_a_bits_size      (h2_bank0_a_bits_size),
    .io_tl_d_0_a_bits_source    (h2_bank0_a_bits_source),
    .io_tl_d_0_a_bits_address   (h2_bank0_a_bits_address),
    .io_tl_d_0_a_bits_mask      (h2_bank0_a_bits_mask),
    .io_tl_d_0_a_bits_data      (h2_bank0_a_bits_data),
    .io_tl_d_0_d_ready          (h2_bank0_d_ready),
    .io_tl_d_0_d_valid          (h2_bank0_d_valid),
    .io_tl_d_0_d_bits_opcode    (h2_bank0_d_bits_opcode),
    .io_tl_d_0_d_bits_param     (h2_bank0_d_bits_param),
    .io_tl_d_0_d_bits_size      (h2_bank0_d_bits_size),
    .io_tl_d_0_d_bits_source    (h2_bank0_d_bits_source),
    .io_tl_d_0_d_bits_sink      (h2_bank0_d_bits_sink),
    .io_tl_d_0_d_bits_data      (h2_bank0_d_bits_data),
    .io_tl_d_0_d_bits_error     (h2_bank0_d_bits_error)
  );

  // 行 3 · 地址译码
  TlulRouter_4 routers_3 (
    .clock                      (clock),
    .reset                      (reset),
    .io_tl_h_a_ready            (io_tl_h_3_a_ready),
    .io_tl_h_a_valid            (io_tl_h_3_a_valid),
    .io_tl_h_a_bits_opcode      (io_tl_h_3_a_bits_opcode),
    .io_tl_h_a_bits_size        (io_tl_h_3_a_bits_size),
    .io_tl_h_a_bits_source      (io_tl_h_3_a_bits_source),
    .io_tl_h_a_bits_address     (io_tl_h_3_a_bits_address),
    .io_tl_h_a_bits_mask        (io_tl_h_3_a_bits_mask),
    .io_tl_h_a_bits_data        (io_tl_h_3_a_bits_data),
    .io_tl_h_d_ready            (io_tl_h_3_d_ready),
    .io_tl_h_d_valid            (io_tl_h_3_d_valid),
    .io_tl_h_d_bits_opcode      (io_tl_h_3_d_bits_opcode),
    .io_tl_h_d_bits_param       (io_tl_h_3_d_bits_param),
    .io_tl_h_d_bits_size        (io_tl_h_3_d_bits_size),
    .io_tl_h_d_bits_source      (io_tl_h_3_d_bits_source),
    .io_tl_h_d_bits_sink        (io_tl_h_3_d_bits_sink),
    .io_tl_h_d_bits_data        (io_tl_h_3_d_bits_data),
    .io_tl_h_d_bits_error       (io_tl_h_3_d_bits_error),
    .io_tl_d_0_a_ready          (h3_bank0_a_ready),
    .io_tl_d_0_a_valid          (h3_bank0_a_valid),
    .io_tl_d_0_a_bits_opcode    (h3_bank0_a_bits_opcode),
    .io_tl_d_0_a_bits_size      (h3_bank0_a_bits_size),
    .io_tl_d_0_a_bits_source    (h3_bank0_a_bits_source),
    .io_tl_d_0_a_bits_address   (h3_bank0_a_bits_address),
    .io_tl_d_0_a_bits_mask      (h3_bank0_a_bits_mask),
    .io_tl_d_0_a_bits_data      (h3_bank0_a_bits_data),
    .io_tl_d_0_d_ready          (h3_bank0_d_ready),
    .io_tl_d_0_d_valid          (h3_bank0_d_valid),
    .io_tl_d_0_d_bits_opcode    (h3_bank0_d_bits_opcode),
    .io_tl_d_0_d_bits_param     (h3_bank0_d_bits_param),
    .io_tl_d_0_d_bits_size      (h3_bank0_d_bits_size),
    .io_tl_d_0_d_bits_source    (h3_bank0_d_bits_source),
    .io_tl_d_0_d_bits_sink      (h3_bank0_d_bits_sink),
    .io_tl_d_0_d_bits_data      (h3_bank0_d_bits_data),
    .io_tl_d_0_d_bits_error     (h3_bank0_d_bits_error)
  );

  // 行 4 · 地址译码
  TlulRouter_4 routers_4 (
    .clock                      (clock),
    .reset                      (reset),
    .io_tl_h_a_ready            (io_tl_h_4_a_ready),
    .io_tl_h_a_valid            (io_tl_h_4_a_valid),
    .io_tl_h_a_bits_opcode      (io_tl_h_4_a_bits_opcode),
    .io_tl_h_a_bits_size        (io_tl_h_4_a_bits_size),
    .io_tl_h_a_bits_source      (io_tl_h_4_a_bits_source),
    .io_tl_h_a_bits_address     (io_tl_h_4_a_bits_address),
    .io_tl_h_a_bits_mask        (io_tl_h_4_a_bits_mask),
    .io_tl_h_a_bits_data        (io_tl_h_4_a_bits_data),
    .io_tl_h_d_ready            (io_tl_h_4_d_ready),
    .io_tl_h_d_valid            (io_tl_h_4_d_valid),
    .io_tl_h_d_bits_opcode      (io_tl_h_4_d_bits_opcode),
    .io_tl_h_d_bits_param       (io_tl_h_4_d_bits_param),
    .io_tl_h_d_bits_size        (io_tl_h_4_d_bits_size),
    .io_tl_h_d_bits_source      (io_tl_h_4_d_bits_source),
    .io_tl_h_d_bits_sink        (io_tl_h_4_d_bits_sink),
    .io_tl_h_d_bits_data        (io_tl_h_4_d_bits_data),
    .io_tl_h_d_bits_error       (io_tl_h_4_d_bits_error),
    .io_tl_d_0_a_ready          (h4_bank0_a_ready),
    .io_tl_d_0_a_valid          (h4_bank0_a_valid),
    .io_tl_d_0_a_bits_opcode    (h4_bank0_a_bits_opcode),
    .io_tl_d_0_a_bits_size      (h4_bank0_a_bits_size),
    .io_tl_d_0_a_bits_source    (h4_bank0_a_bits_source),
    .io_tl_d_0_a_bits_address   (h4_bank0_a_bits_address),
    .io_tl_d_0_a_bits_mask      (h4_bank0_a_bits_mask),
    .io_tl_d_0_a_bits_data      (h4_bank0_a_bits_data),
    .io_tl_d_0_d_ready          (h4_bank0_d_ready),
    .io_tl_d_0_d_valid          (h4_bank0_d_valid),
    .io_tl_d_0_d_bits_opcode    (h4_bank0_d_bits_opcode),
    .io_tl_d_0_d_bits_param     (h4_bank0_d_bits_param),
    .io_tl_d_0_d_bits_size      (h4_bank0_d_bits_size),
    .io_tl_d_0_d_bits_source    (h4_bank0_d_bits_source),
    .io_tl_d_0_d_bits_sink      (h4_bank0_d_bits_sink),
    .io_tl_d_0_d_bits_data      (h4_bank0_d_bits_data),
    .io_tl_d_0_d_bits_error     (h4_bank0_d_bits_error)
  );

  // 列 0 · 同一存储体的主机竞争
  TlulArbiter_2 arbiters_0 (
    .clock                      (clock),
    .reset                      (reset),
    .io_tl_h_0_a_ready          (h0_bank0_a_ready),
    .io_tl_h_0_a_valid          (h0_bank0_a_valid),
    .io_tl_h_0_a_bits_opcode    (h0_bank0_a_bits_opcode),
    .io_tl_h_0_a_bits_size      (h0_bank0_a_bits_size),
    .io_tl_h_0_a_bits_source    (h0_bank0_a_bits_source),
    .io_tl_h_0_a_bits_address   (h0_bank0_a_bits_address),
    .io_tl_h_0_a_bits_mask      (h0_bank0_a_bits_mask),
    .io_tl_h_0_a_bits_data      (h0_bank0_a_bits_data),
    .io_tl_h_0_d_ready          (h0_bank0_d_ready),
    .io_tl_h_0_d_valid          (h0_bank0_d_valid),
    .io_tl_h_0_d_bits_opcode    (h0_bank0_d_bits_opcode),
    .io_tl_h_0_d_bits_param     (h0_bank0_d_bits_param),
    .io_tl_h_0_d_bits_size      (h0_bank0_d_bits_size),
    .io_tl_h_0_d_bits_source    (h0_bank0_d_bits_source),
    .io_tl_h_0_d_bits_sink      (h0_bank0_d_bits_sink),
    .io_tl_h_0_d_bits_data      (h0_bank0_d_bits_data),
    .io_tl_h_0_d_bits_error     (h0_bank0_d_bits_error),
    .io_tl_h_1_a_ready          (h1_bank0_a_ready),
    .io_tl_h_1_a_valid          (h1_bank0_a_valid),
    .io_tl_h_1_a_bits_opcode    (h1_bank0_a_bits_opcode),
    .io_tl_h_1_a_bits_size      (h1_bank0_a_bits_size),
    .io_tl_h_1_a_bits_source    (h1_bank0_a_bits_source),
    .io_tl_h_1_a_bits_address   (h1_bank0_a_bits_address),
    .io_tl_h_1_a_bits_mask      (h1_bank0_a_bits_mask),
    .io_tl_h_1_a_bits_data      (h1_bank0_a_bits_data),
    .io_tl_h_1_d_ready          (h1_bank0_d_ready),
    .io_tl_h_1_d_valid          (h1_bank0_d_valid),
    .io_tl_h_1_d_bits_opcode    (h1_bank0_d_bits_opcode),
    .io_tl_h_1_d_bits_param     (h1_bank0_d_bits_param),
    .io_tl_h_1_d_bits_size      (h1_bank0_d_bits_size),
    .io_tl_h_1_d_bits_source    (h1_bank0_d_bits_source),
    .io_tl_h_1_d_bits_sink      (h1_bank0_d_bits_sink),
    .io_tl_h_1_d_bits_data      (h1_bank0_d_bits_data),
    .io_tl_h_1_d_bits_error     (h1_bank0_d_bits_error),
    .io_tl_h_2_a_ready          (h2_bank0_a_ready),
    .io_tl_h_2_a_valid          (h2_bank0_a_valid),
    .io_tl_h_2_a_bits_opcode    (h2_bank0_a_bits_opcode),
    .io_tl_h_2_a_bits_size      (h2_bank0_a_bits_size),
    .io_tl_h_2_a_bits_source    (h2_bank0_a_bits_source),
    .io_tl_h_2_a_bits_address   (h2_bank0_a_bits_address),
    .io_tl_h_2_a_bits_mask      (h2_bank0_a_bits_mask),
    .io_tl_h_2_a_bits_data      (h2_bank0_a_bits_data),
    .io_tl_h_2_d_ready          (h2_bank0_d_ready),
    .io_tl_h_2_d_valid          (h2_bank0_d_valid),
    .io_tl_h_2_d_bits_opcode    (h2_bank0_d_bits_opcode),
    .io_tl_h_2_d_bits_param     (h2_bank0_d_bits_param),
    .io_tl_h_2_d_bits_size      (h2_bank0_d_bits_size),
    .io_tl_h_2_d_bits_source    (h2_bank0_d_bits_source),
    .io_tl_h_2_d_bits_sink      (h2_bank0_d_bits_sink),
    .io_tl_h_2_d_bits_data      (h2_bank0_d_bits_data),
    .io_tl_h_2_d_bits_error     (h2_bank0_d_bits_error),
    .io_tl_h_3_a_ready          (h3_bank0_a_ready),
    .io_tl_h_3_a_valid          (h3_bank0_a_valid),
    .io_tl_h_3_a_bits_opcode    (h3_bank0_a_bits_opcode),
    .io_tl_h_3_a_bits_size      (h3_bank0_a_bits_size),
    .io_tl_h_3_a_bits_source    (h3_bank0_a_bits_source),
    .io_tl_h_3_a_bits_address   (h3_bank0_a_bits_address),
    .io_tl_h_3_a_bits_mask      (h3_bank0_a_bits_mask),
    .io_tl_h_3_a_bits_data      (h3_bank0_a_bits_data),
    .io_tl_h_3_d_ready          (h3_bank0_d_ready),
    .io_tl_h_3_d_valid          (h3_bank0_d_valid),
    .io_tl_h_3_d_bits_opcode    (h3_bank0_d_bits_opcode),
    .io_tl_h_3_d_bits_param     (h3_bank0_d_bits_param),
    .io_tl_h_3_d_bits_size      (h3_bank0_d_bits_size),
    .io_tl_h_3_d_bits_source    (h3_bank0_d_bits_source),
    .io_tl_h_3_d_bits_sink      (h3_bank0_d_bits_sink),
    .io_tl_h_3_d_bits_data      (h3_bank0_d_bits_data),
    .io_tl_h_3_d_bits_error     (h3_bank0_d_bits_error),
    .io_tl_h_4_a_ready          (h4_bank0_a_ready),
    .io_tl_h_4_a_valid          (h4_bank0_a_valid),
    .io_tl_h_4_a_bits_opcode    (h4_bank0_a_bits_opcode),
    .io_tl_h_4_a_bits_size      (h4_bank0_a_bits_size),
    .io_tl_h_4_a_bits_source    (h4_bank0_a_bits_source),
    .io_tl_h_4_a_bits_address   (h4_bank0_a_bits_address),
    .io_tl_h_4_a_bits_mask      (h4_bank0_a_bits_mask),
    .io_tl_h_4_a_bits_data      (h4_bank0_a_bits_data),
    .io_tl_h_4_d_ready          (h4_bank0_d_ready),
    .io_tl_h_4_d_valid          (h4_bank0_d_valid),
    .io_tl_h_4_d_bits_opcode    (h4_bank0_d_bits_opcode),
    .io_tl_h_4_d_bits_param     (h4_bank0_d_bits_param),
    .io_tl_h_4_d_bits_size      (h4_bank0_d_bits_size),
    .io_tl_h_4_d_bits_source    (h4_bank0_d_bits_source),
    .io_tl_h_4_d_bits_sink      (h4_bank0_d_bits_sink),
    .io_tl_h_4_d_bits_data      (h4_bank0_d_bits_data),
    .io_tl_h_4_d_bits_error     (h4_bank0_d_bits_error),
    .io_tl_d_a_ready            (io_tl_d_0_a_ready),
    .io_tl_d_a_valid            (io_tl_d_0_a_valid),
    .io_tl_d_a_bits_opcode      (io_tl_d_0_a_bits_opcode),
    .io_tl_d_a_bits_size        (io_tl_d_0_a_bits_size),
    .io_tl_d_a_bits_source      (io_tl_d_0_a_bits_source),
    .io_tl_d_a_bits_address     (io_tl_d_0_a_bits_address),
    .io_tl_d_a_bits_mask        (io_tl_d_0_a_bits_mask),
    .io_tl_d_a_bits_data        (io_tl_d_0_a_bits_data),
    .io_tl_d_d_ready            (io_tl_d_0_d_ready),
    .io_tl_d_d_valid            (io_tl_d_0_d_valid),
    .io_tl_d_d_bits_opcode      (io_tl_d_0_d_bits_opcode),
    .io_tl_d_d_bits_param       (io_tl_d_0_d_bits_param),
    .io_tl_d_d_bits_size        (io_tl_d_0_d_bits_size),
    .io_tl_d_d_bits_source      (io_tl_d_0_d_bits_source),
    .io_tl_d_d_bits_sink        (io_tl_d_0_d_bits_sink),
    .io_tl_d_d_bits_data        (io_tl_d_0_d_bits_data),
    .io_tl_d_d_bits_error       (io_tl_d_0_d_bits_error)
  );
endmodule
