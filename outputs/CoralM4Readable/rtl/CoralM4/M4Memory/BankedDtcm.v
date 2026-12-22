// Coral M4 · BankedDtcm
// 原始实现  hdl/chisel/src/coralnpu/BankedDtcm.scala
// 4 路主机 ⇄ 本地交叉开关 ⇄ 2 个 SRAM 存储体。
module BankedDtcm (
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
  input  wire [2:0]      io_tl_h_2_a_bits_opcode,
  input  wire [3:0]      io_tl_h_2_a_bits_size,
  input  wire [5:0]      io_tl_h_2_a_bits_source,
  input  wire [31:0]     io_tl_h_2_a_bits_address,
  input  wire [15:0]     io_tl_h_2_a_bits_mask,
  input  wire [127:0]    io_tl_h_2_a_bits_data,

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
  output wire            io_tl_h_3_d_bits_error
);

  wire           bank0_a_ready;
  wire           bank0_a_valid;
  wire [2:0]     bank0_a_bits_opcode;
  wire [3:0]     bank0_a_bits_size;
  wire [7:0]     bank0_a_bits_source;
  wire [31:0]    bank0_a_bits_address;
  wire [15:0]    bank0_a_bits_mask;
  wire [127:0]   bank0_a_bits_data;
  wire           bank0_d_ready;
  wire           bank0_d_valid;
  wire [2:0]     bank0_d_bits_opcode;
  wire [2:0]     bank0_d_bits_param;
  wire [3:0]     bank0_d_bits_size;
  wire [7:0]     bank0_d_bits_source;
  wire           bank0_d_bits_sink;
  wire [127:0]   bank0_d_bits_data;
  wire           bank0_d_bits_error;
  wire           bank1_a_ready;
  wire           bank1_a_valid;
  wire [2:0]     bank1_a_bits_opcode;
  wire [3:0]     bank1_a_bits_size;
  wire [7:0]     bank1_a_bits_source;
  wire [31:0]    bank1_a_bits_address;
  wire [15:0]    bank1_a_bits_mask;
  wire [127:0]   bank1_a_bits_data;
  wire           bank1_d_ready;
  wire           bank1_d_valid;
  wire [2:0]     bank1_d_bits_opcode;
  wire [2:0]     bank1_d_bits_param;
  wire [3:0]     bank1_d_bits_size;
  wire [7:0]     bank1_d_bits_source;
  wire           bank1_d_bits_sink;
  wire [127:0]   bank1_d_bits_data;
  wire           bank1_d_bits_error;

  // ① 主机侧选择目标存储体。
  TlulLocalXbar xbar (
    .clock                      (clock),
    .reset                      (reset),
    .io_tl_h_0_a_ready          (io_tl_h_0_a_ready),
    .io_tl_h_0_a_valid          (io_tl_h_0_a_valid),
    .io_tl_h_0_a_bits_opcode    (io_tl_h_0_a_bits_opcode),
    .io_tl_h_0_a_bits_size      (io_tl_h_0_a_bits_size),
    .io_tl_h_0_a_bits_source    (io_tl_h_0_a_bits_source),
    .io_tl_h_0_a_bits_address   (io_tl_h_0_a_bits_address),
    .io_tl_h_0_a_bits_mask      (io_tl_h_0_a_bits_mask),
    .io_tl_h_0_a_bits_data      (io_tl_h_0_a_bits_data),
    .io_tl_h_0_d_ready          (io_tl_h_0_d_ready),
    .io_tl_h_0_d_valid          (io_tl_h_0_d_valid),
    .io_tl_h_0_d_bits_opcode    (io_tl_h_0_d_bits_opcode),
    .io_tl_h_0_d_bits_param     (io_tl_h_0_d_bits_param),
    .io_tl_h_0_d_bits_size      (io_tl_h_0_d_bits_size),
    .io_tl_h_0_d_bits_source    (io_tl_h_0_d_bits_source),
    .io_tl_h_0_d_bits_sink      (io_tl_h_0_d_bits_sink),
    .io_tl_h_0_d_bits_data      (io_tl_h_0_d_bits_data),
    .io_tl_h_0_d_bits_error     (io_tl_h_0_d_bits_error),
    .io_tl_h_1_a_ready          (io_tl_h_1_a_ready),
    .io_tl_h_1_a_valid          (io_tl_h_1_a_valid),
    .io_tl_h_1_a_bits_opcode    (io_tl_h_1_a_bits_opcode),
    .io_tl_h_1_a_bits_size      (io_tl_h_1_a_bits_size),
    .io_tl_h_1_a_bits_source    (io_tl_h_1_a_bits_source),
    .io_tl_h_1_a_bits_address   (io_tl_h_1_a_bits_address),
    .io_tl_h_1_a_bits_mask      (io_tl_h_1_a_bits_mask),
    .io_tl_h_1_a_bits_data      (io_tl_h_1_a_bits_data),
    .io_tl_h_1_d_ready          (io_tl_h_1_d_ready),
    .io_tl_h_1_d_valid          (io_tl_h_1_d_valid),
    .io_tl_h_1_d_bits_opcode    (io_tl_h_1_d_bits_opcode),
    .io_tl_h_1_d_bits_param     (io_tl_h_1_d_bits_param),
    .io_tl_h_1_d_bits_size      (io_tl_h_1_d_bits_size),
    .io_tl_h_1_d_bits_source    (io_tl_h_1_d_bits_source),
    .io_tl_h_1_d_bits_sink      (io_tl_h_1_d_bits_sink),
    .io_tl_h_1_d_bits_data      (io_tl_h_1_d_bits_data),
    .io_tl_h_1_d_bits_error     (io_tl_h_1_d_bits_error),
    .io_tl_h_2_a_ready          (io_tl_h_2_a_ready),
    .io_tl_h_2_a_valid          (io_tl_h_2_a_valid),
    .io_tl_h_2_a_bits_opcode    (io_tl_h_2_a_bits_opcode),
    .io_tl_h_2_a_bits_size      (io_tl_h_2_a_bits_size),
    .io_tl_h_2_a_bits_source    (io_tl_h_2_a_bits_source),
    .io_tl_h_2_a_bits_address   (io_tl_h_2_a_bits_address),
    .io_tl_h_2_a_bits_mask      (io_tl_h_2_a_bits_mask),
    .io_tl_h_2_a_bits_data      (io_tl_h_2_a_bits_data),
    .io_tl_h_2_d_ready          (io_tl_h_2_d_ready),
    .io_tl_h_2_d_valid          (io_tl_h_2_d_valid),
    .io_tl_h_2_d_bits_opcode    (io_tl_h_2_d_bits_opcode),
    .io_tl_h_2_d_bits_param     (io_tl_h_2_d_bits_param),
    .io_tl_h_2_d_bits_size      (io_tl_h_2_d_bits_size),
    .io_tl_h_2_d_bits_source    (io_tl_h_2_d_bits_source),
    .io_tl_h_2_d_bits_sink      (io_tl_h_2_d_bits_sink),
    .io_tl_h_2_d_bits_data      (io_tl_h_2_d_bits_data),
    .io_tl_h_2_d_bits_error     (io_tl_h_2_d_bits_error),
    .io_tl_h_3_a_ready          (io_tl_h_3_a_ready),
    .io_tl_h_3_a_valid          (io_tl_h_3_a_valid),
    .io_tl_h_3_a_bits_opcode    (io_tl_h_3_a_bits_opcode),
    .io_tl_h_3_a_bits_size      (io_tl_h_3_a_bits_size),
    .io_tl_h_3_a_bits_source    (io_tl_h_3_a_bits_source),
    .io_tl_h_3_a_bits_address   (io_tl_h_3_a_bits_address),
    .io_tl_h_3_a_bits_mask      (io_tl_h_3_a_bits_mask),
    .io_tl_h_3_a_bits_data      (io_tl_h_3_a_bits_data),
    .io_tl_h_3_d_ready          (io_tl_h_3_d_ready),
    .io_tl_h_3_d_valid          (io_tl_h_3_d_valid),
    .io_tl_h_3_d_bits_opcode    (io_tl_h_3_d_bits_opcode),
    .io_tl_h_3_d_bits_param     (io_tl_h_3_d_bits_param),
    .io_tl_h_3_d_bits_size      (io_tl_h_3_d_bits_size),
    .io_tl_h_3_d_bits_source    (io_tl_h_3_d_bits_source),
    .io_tl_h_3_d_bits_sink      (io_tl_h_3_d_bits_sink),
    .io_tl_h_3_d_bits_data      (io_tl_h_3_d_bits_data),
    .io_tl_h_3_d_bits_error     (io_tl_h_3_d_bits_error),
    .io_tl_d_0_a_ready          (bank0_a_ready),
    .io_tl_d_0_a_valid          (bank0_a_valid),
    .io_tl_d_0_a_bits_opcode    (bank0_a_bits_opcode),
    .io_tl_d_0_a_bits_size      (bank0_a_bits_size),
    .io_tl_d_0_a_bits_source    (bank0_a_bits_source),
    .io_tl_d_0_a_bits_address   (bank0_a_bits_address),
    .io_tl_d_0_a_bits_mask      (bank0_a_bits_mask),
    .io_tl_d_0_a_bits_data      (bank0_a_bits_data),
    .io_tl_d_0_d_ready          (bank0_d_ready),
    .io_tl_d_0_d_valid          (bank0_d_valid),
    .io_tl_d_0_d_bits_opcode    (bank0_d_bits_opcode),
    .io_tl_d_0_d_bits_param     (bank0_d_bits_param),
    .io_tl_d_0_d_bits_size      (bank0_d_bits_size),
    .io_tl_d_0_d_bits_source    (bank0_d_bits_source),
    .io_tl_d_0_d_bits_sink      (bank0_d_bits_sink),
    .io_tl_d_0_d_bits_data      (bank0_d_bits_data),
    .io_tl_d_0_d_bits_error     (bank0_d_bits_error),
    .io_tl_d_1_a_ready          (bank1_a_ready),
    .io_tl_d_1_a_valid          (bank1_a_valid),
    .io_tl_d_1_a_bits_opcode    (bank1_a_bits_opcode),
    .io_tl_d_1_a_bits_size      (bank1_a_bits_size),
    .io_tl_d_1_a_bits_source    (bank1_a_bits_source),
    .io_tl_d_1_a_bits_address   (bank1_a_bits_address),
    .io_tl_d_1_a_bits_mask      (bank1_a_bits_mask),
    .io_tl_d_1_a_bits_data      (bank1_a_bits_data),
    .io_tl_d_1_d_ready          (bank1_d_ready),
    .io_tl_d_1_d_valid          (bank1_d_valid),
    .io_tl_d_1_d_bits_opcode    (bank1_d_bits_opcode),
    .io_tl_d_1_d_bits_param     (bank1_d_bits_param),
    .io_tl_d_1_d_bits_size      (bank1_d_bits_size),
    .io_tl_d_1_d_bits_source    (bank1_d_bits_source),
    .io_tl_d_1_d_bits_sink      (bank1_d_bits_sink),
    .io_tl_d_1_d_bits_data      (bank1_d_bits_data),
    .io_tl_d_1_d_bits_error     (bank1_d_bits_error)
  );

  // 存储体 0 · 读写及应答
  RawTlulSram banks_0 (
    .clock                      (clock),
    .reset                      (reset),
    .io_tl_a_ready              (bank0_a_ready),
    .io_tl_a_valid              (bank0_a_valid),
    .io_tl_a_bits_opcode        (bank0_a_bits_opcode),
    .io_tl_a_bits_size          (bank0_a_bits_size),
    .io_tl_a_bits_source        (bank0_a_bits_source),
    .io_tl_a_bits_address       (bank0_a_bits_address),
    .io_tl_a_bits_mask          (bank0_a_bits_mask),
    .io_tl_a_bits_data          (bank0_a_bits_data),
    .io_tl_d_ready              (bank0_d_ready),
    .io_tl_d_valid              (bank0_d_valid),
    .io_tl_d_bits_opcode        (bank0_d_bits_opcode),
    .io_tl_d_bits_param         (bank0_d_bits_param),
    .io_tl_d_bits_size          (bank0_d_bits_size),
    .io_tl_d_bits_source        (bank0_d_bits_source),
    .io_tl_d_bits_sink          (bank0_d_bits_sink),
    .io_tl_d_bits_data          (bank0_d_bits_data),
    .io_tl_d_bits_error         (bank0_d_bits_error)
  );

  // 存储体 1 · 读写及应答
  RawTlulSram_1 banks_1 (
    .clock                      (clock),
    .reset                      (reset),
    .io_tl_a_ready              (bank1_a_ready),
    .io_tl_a_valid              (bank1_a_valid),
    .io_tl_a_bits_opcode        (bank1_a_bits_opcode),
    .io_tl_a_bits_size          (bank1_a_bits_size),
    .io_tl_a_bits_source        (bank1_a_bits_source),
    .io_tl_a_bits_address       (bank1_a_bits_address),
    .io_tl_a_bits_mask          (bank1_a_bits_mask),
    .io_tl_a_bits_data          (bank1_a_bits_data),
    .io_tl_d_ready              (bank1_d_ready),
    .io_tl_d_valid              (bank1_d_valid),
    .io_tl_d_bits_opcode        (bank1_d_bits_opcode),
    .io_tl_d_bits_param         (bank1_d_bits_param),
    .io_tl_d_bits_size          (bank1_d_bits_size),
    .io_tl_d_bits_source        (bank1_d_bits_source),
    .io_tl_d_bits_sink          (bank1_d_bits_sink),
    .io_tl_d_bits_data          (bank1_d_bits_data),
    .io_tl_d_bits_error         (bank1_d_bits_error)
  );
endmodule
