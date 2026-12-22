// Coral M4 · RawTlulToSram_2
// 原始实现  hdl/chisel/src/bus/RawTlulToSram.scala
// TL-UL 请求 A → SRAM 单拍访问 → 标签与数据汇合 → 应答 D。
module RawTlulToSram_2 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // tl_a
  output wire            io_tl_a_ready_o,  // 输出 tl a 就绪
  input  wire            io_tl_a_valid_i,  // 输入 tl a 有效
  input  wire [2:0]      io_tl_a_bits_opcode_i,  // 输入 tl a 位域 操作码
  input  wire [3:0]      io_tl_a_bits_size_i,  // 输入 tl a 位域 长度
  input  wire [8:0]      io_tl_a_bits_source_i,  // 输入 tl a 位域 源
  input  wire [31:0]     io_tl_a_bits_address_i,  // 输入 tl a 位域 地址
  input  wire [15:0]     io_tl_a_bits_mask_i,  // 输入 tl a 位域 掩码
  input  wire [127:0]    io_tl_a_bits_data_i,  // 输入 tl a 位域 数据

  // tl_d
  input  wire            io_tl_d_ready_i,  // 输入 tl d 就绪
  output wire            io_tl_d_valid_o,  // 输出 tl d 有效
  output wire [2:0]      io_tl_d_bits_opcode_o,  // 输出 tl d 位域 操作码
  output wire [2:0]      io_tl_d_bits_param_o,  // 输出 tl d 位域 param
  output wire [3:0]      io_tl_d_bits_size_o,  // 输出 tl d 位域 长度
  output wire [8:0]      io_tl_d_bits_source_o,  // 输出 tl d 位域 源
  output wire            io_tl_d_bits_sink_o,  // 输出 tl d 位域 sink
  output wire [127:0]    io_tl_d_bits_data_o,  // 输出 tl d 位域 数据
  output wire            io_tl_d_bits_error_o,  // 输出 tl d 位域 错误
  output wire            io_sram_enable_o,  // 输出 sram 使能
  output wire            io_sram_write_o,  // 输出 sram 写

  // sram
  output wire [8:0]      io_sram_addr_o,  // 输出 sram 地址
  output wire [127:0]    io_sram_wdata_o,  // 输出 sram wdata
  output wire [15:0]     io_sram_wmask_o,  // 输出 sram wmask
  input  wire [127:0]    io_sram_rdata_i,  // 输入 sram rdata
  input  wire            io_sram_rvalid_i  // 输入 sram
);

  // ① 队列或流水级已有应答时，仅在旧应答被取走的同拍才能再次启动。
  reg pending;
  wire buffered;
  wire consumed = io_tl_d_ready_i && io_tl_d_valid_o;
  assign io_tl_a_ready_o = consumed || (!pending && !buffered);
  wire accepted = io_tl_a_ready_o && io_tl_a_valid_i;

  assign io_sram_enable_o = accepted;
  assign io_sram_write_o  = io_tl_a_bits_opcode_i <= 3'd1;
  assign io_sram_addr_o   = io_tl_a_bits_address_i[12:4];
  assign io_sram_wdata_o  = io_tl_a_bits_data_i;
  assign io_sram_wmask_o  = io_tl_a_bits_mask_i;

  // ② 请求标签与 SRAM 同步返回。只有 pending 有效时才使用标签。
  reg [8:0] source;
  reg [3:0] size;
  reg is_read;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) pending <= 0;
    else pending <= accepted;
  end

  always @(posedge clock_i) begin
    if (accepted) source <= io_tl_a_bits_source_i;
  end

  always @(posedge clock_i) begin
    if (accepted) size <= io_tl_a_bits_size_i;
  end

  always @(posedge clock_i) begin
    if (accepted) is_read <= io_tl_a_bits_opcode_i == 3'd4;
  end

  // ③ D 被阻塞时，队列替 SRAM 保留返回数据。
  Queue1_TileLink_D_ChannelBase_2 d_q (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_enq_ready_o               (),
    .io_enq_valid_i               (pending && io_sram_rvalid_i),
    .io_enq_bits_opcode_i         ({2'b0, is_read}),
    .io_enq_bits_size_i           (size),
    .io_enq_bits_source_i         (source),
    .io_enq_bits_data_i           (io_sram_rdata_i),
    .io_count_o                   (buffered),
    .io_deq_ready_i               (io_tl_d_ready_i),
    .io_deq_valid_o               (io_tl_d_valid_o),
    .io_deq_bits_opcode_o         (io_tl_d_bits_opcode_o),
    .io_deq_bits_param_o          (io_tl_d_bits_param_o),
    .io_deq_bits_size_o           (io_tl_d_bits_size_o),
    .io_deq_bits_source_o         (io_tl_d_bits_source_o),
    .io_deq_bits_sink_o           (io_tl_d_bits_sink_o),
    .io_deq_bits_data_o           (io_tl_d_bits_data_o),
    .io_deq_bits_error_o          (io_tl_d_bits_error_o)
  );
endmodule
