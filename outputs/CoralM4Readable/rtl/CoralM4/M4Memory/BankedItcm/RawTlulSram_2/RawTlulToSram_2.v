// Coral M4 · RawTlulToSram_2
// 原始实现  hdl/chisel/src/bus/RawTlulToSram.scala
// TL-UL 请求 A → SRAM 单拍访问 → 标签与数据汇合 → 应答 D。
module RawTlulToSram_2 (
  input  wire            clock,
  input  wire            reset,

  // tl_a
  output wire            io_tl_a_ready,
  input  wire            io_tl_a_valid,
  input  wire [2:0]      io_tl_a_bits_opcode,
  input  wire [3:0]      io_tl_a_bits_size,
  input  wire [8:0]      io_tl_a_bits_source,
  input  wire [31:0]     io_tl_a_bits_address,
  input  wire [15:0]     io_tl_a_bits_mask,
  input  wire [127:0]    io_tl_a_bits_data,

  // tl_d
  input  wire            io_tl_d_ready,
  output wire            io_tl_d_valid,
  output wire [2:0]      io_tl_d_bits_opcode,
  output wire [2:0]      io_tl_d_bits_param,
  output wire [3:0]      io_tl_d_bits_size,
  output wire [8:0]      io_tl_d_bits_source,
  output wire            io_tl_d_bits_sink,
  output wire [127:0]    io_tl_d_bits_data,
  output wire            io_tl_d_bits_error,
  output wire            io_sram_enable,
  output wire            io_sram_write,

  // sram
  output wire [8:0]      io_sram_addr,
  output wire [127:0]    io_sram_wdata,
  output wire [15:0]     io_sram_wmask,
  input  wire [127:0]    io_sram_rdata,
  input  wire            io_sram_rvalid
);

  // ① 队列或流水级已有应答时，仅在旧应答被取走的同拍才能再次启动。
  reg pending;
  wire buffered;
  wire consumed = io_tl_d_ready && io_tl_d_valid;
  assign io_tl_a_ready = consumed || (!pending && !buffered);
  wire accepted = io_tl_a_ready && io_tl_a_valid;

  assign io_sram_enable = accepted;
  assign io_sram_write  = io_tl_a_bits_opcode <= 3'd1;
  assign io_sram_addr   = io_tl_a_bits_address[12:4];
  assign io_sram_wdata  = io_tl_a_bits_data;
  assign io_sram_wmask  = io_tl_a_bits_mask;

  // ② 请求标签与 SRAM 同步返回。只有 pending 有效时才使用标签。
  reg [8:0] source;
  reg [3:0] size;
  reg is_read;
  always @(posedge clock or posedge reset) begin
    if (reset) pending <= 0;
    else pending <= accepted;
  end

  always @(posedge clock) begin
    if (accepted) source <= io_tl_a_bits_source;
  end

  always @(posedge clock) begin
    if (accepted) size <= io_tl_a_bits_size;
  end

  always @(posedge clock) begin
    if (accepted) is_read <= io_tl_a_bits_opcode == 3'd4;
  end

  // ③ D 被阻塞时，队列替 SRAM 保留返回数据。
  Queue1_TileLink_D_ChannelBase_2 d_q (
    .clock                      (clock),
    .reset                      (reset),
    .io_enq_ready               (),
    .io_enq_valid               (pending && io_sram_rvalid),
    .io_enq_bits_opcode         ({2'b0, is_read}),
    .io_enq_bits_size           (size),
    .io_enq_bits_source         (source),
    .io_enq_bits_data           (io_sram_rdata),
    .io_count                   (buffered),
    .io_deq_ready               (io_tl_d_ready),
    .io_deq_valid               (io_tl_d_valid),
    .io_deq_bits_opcode         (io_tl_d_bits_opcode),
    .io_deq_bits_param          (io_tl_d_bits_param),
    .io_deq_bits_size           (io_tl_d_bits_size),
    .io_deq_bits_source         (io_tl_d_bits_source),
    .io_deq_bits_sink           (io_tl_d_bits_sink),
    .io_deq_bits_data           (io_tl_d_bits_data),
    .io_deq_bits_error          (io_tl_d_bits_error)
  );
endmodule
