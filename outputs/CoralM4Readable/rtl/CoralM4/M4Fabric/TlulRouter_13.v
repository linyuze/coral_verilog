// Coral M4 · TlulRouter_13
// 原始实现  hdl/chisel/src/bus/TlulRouter.scala
// 主机 A → Router_17 → 3 个设备或错误端。
// 主机 D ← Arbiter4_TileLink_D_Channel ← 设备应答或错误应答。
module TlulRouter_13 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // tl_h_a
  output wire            io_tl_h_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [2:0]      io_tl_h_a_bits_param_i,  // 输入 tl h a 位域 param
  input  wire [3:0]      io_tl_h_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_a_bits_source_i,  // 输入 tl h a 位域 源
  input  wire [31:0]     io_tl_h_a_bits_address_i,  // 输入 tl h a 位域 地址
  input  wire [15:0]     io_tl_h_a_bits_mask_i,  // 输入 tl h a 位域 掩码
  input  wire [127:0]    io_tl_h_a_bits_data_i,  // 输入 tl h a 位域 数据

  // tl_h_d
  input  wire            io_tl_h_d_ready_i,  // 输入 tl h d 就绪
  output wire            io_tl_h_d_valid_o,  // 输出 tl h d 有效
  output wire [2:0]      io_tl_h_d_bits_opcode_o,  // 输出 tl h d 位域 操作码
  output wire [2:0]      io_tl_h_d_bits_param_o,  // 输出 tl h d 位域 param
  output wire [3:0]      io_tl_h_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire            io_tl_h_d_bits_sink_o,  // 输出 tl h d 位域 sink
  output wire [127:0]    io_tl_h_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_d_0_a
  input  wire            io_tl_d_0_a_ready_i,  // 输入 tl d a 就绪
  output wire            io_tl_d_0_a_valid_o,  // 输出 tl d a 有效
  output wire [2:0]      io_tl_d_0_a_bits_opcode_o,  // 输出 tl d a 位域 操作码
  output wire [3:0]      io_tl_d_0_a_bits_size_o,  // 输出 tl d a 位域 长度
  output wire [5:0]      io_tl_d_0_a_bits_source_o,  // 输出 tl d a 位域 源
  output wire [31:0]     io_tl_d_0_a_bits_address_o,  // 输出 tl d a 位域 地址
  output wire [15:0]     io_tl_d_0_a_bits_mask_o,  // 输出 tl d a 位域 掩码
  output wire [127:0]    io_tl_d_0_a_bits_data_o,  // 输出 tl d a 位域 数据

  // tl_d_0_d
  output wire            io_tl_d_0_d_ready_o,  // 输出 tl d d 就绪
  input  wire            io_tl_d_0_d_valid_i,  // 输入 tl d d 有效
  input  wire [2:0]      io_tl_d_0_d_bits_opcode_i,  // 输入 tl d d 位域 操作码
  input  wire [2:0]      io_tl_d_0_d_bits_param_i,  // 输入 tl d d 位域 param
  input  wire [3:0]      io_tl_d_0_d_bits_size_i,  // 输入 tl d d 位域 长度
  input  wire [5:0]      io_tl_d_0_d_bits_source_i,  // 输入 tl d d 位域 源
  input  wire            io_tl_d_0_d_bits_sink_i,  // 输入 tl d d 位域 sink
  input  wire [127:0]    io_tl_d_0_d_bits_data_i,  // 输入 tl d d 位域 数据
  input  wire            io_tl_d_0_d_bits_error_i,  // 输入 tl d d 位域 错误

  // tl_d_1_a
  input  wire            io_tl_d_1_a_ready_i,  // 输入 tl d a 就绪
  output wire            io_tl_d_1_a_valid_o,  // 输出 tl d a 有效
  output wire [2:0]      io_tl_d_1_a_bits_opcode_o,  // 输出 tl d a 位域 操作码
  output wire [3:0]      io_tl_d_1_a_bits_size_o,  // 输出 tl d a 位域 长度
  output wire [5:0]      io_tl_d_1_a_bits_source_o,  // 输出 tl d a 位域 源
  output wire [31:0]     io_tl_d_1_a_bits_address_o,  // 输出 tl d a 位域 地址
  output wire [15:0]     io_tl_d_1_a_bits_mask_o,  // 输出 tl d a 位域 掩码
  output wire [127:0]    io_tl_d_1_a_bits_data_o,  // 输出 tl d a 位域 数据

  // tl_d_1_d
  output wire            io_tl_d_1_d_ready_o,  // 输出 tl d d 就绪
  input  wire            io_tl_d_1_d_valid_i,  // 输入 tl d d 有效
  input  wire [2:0]      io_tl_d_1_d_bits_opcode_i,  // 输入 tl d d 位域 操作码
  input  wire [2:0]      io_tl_d_1_d_bits_param_i,  // 输入 tl d d 位域 param
  input  wire [3:0]      io_tl_d_1_d_bits_size_i,  // 输入 tl d d 位域 长度
  input  wire [5:0]      io_tl_d_1_d_bits_source_i,  // 输入 tl d d 位域 源
  input  wire            io_tl_d_1_d_bits_sink_i,  // 输入 tl d d 位域 sink
  input  wire [127:0]    io_tl_d_1_d_bits_data_i,  // 输入 tl d d 位域 数据
  input  wire            io_tl_d_1_d_bits_error_i,  // 输入 tl d d 位域 错误

  // tl_d_2_a
  input  wire            io_tl_d_2_a_ready_i,  // 输入 tl d a 就绪
  output wire            io_tl_d_2_a_valid_o,  // 输出 tl d a 有效
  output wire [2:0]      io_tl_d_2_a_bits_opcode_o,  // 输出 tl d a 位域 操作码
  output wire [2:0]      io_tl_d_2_a_bits_param_o,  // 输出 tl d a 位域 param
  output wire [3:0]      io_tl_d_2_a_bits_size_o,  // 输出 tl d a 位域 长度
  output wire [5:0]      io_tl_d_2_a_bits_source_o,  // 输出 tl d a 位域 源
  output wire [31:0]     io_tl_d_2_a_bits_address_o,  // 输出 tl d a 位域 地址
  output wire [15:0]     io_tl_d_2_a_bits_mask_o,  // 输出 tl d a 位域 掩码
  output wire [127:0]    io_tl_d_2_a_bits_data_o,  // 输出 tl d a 位域 数据

  // tl_d_2_d
  output wire            io_tl_d_2_d_ready_o,  // 输出 tl d d 就绪
  input  wire            io_tl_d_2_d_valid_i,  // 输入 tl d d 有效
  input  wire [2:0]      io_tl_d_2_d_bits_opcode_i,  // 输入 tl d d 位域 操作码
  input  wire [2:0]      io_tl_d_2_d_bits_param_i,  // 输入 tl d d 位域 param
  input  wire [3:0]      io_tl_d_2_d_bits_size_i,  // 输入 tl d d 位域 长度
  input  wire [5:0]      io_tl_d_2_d_bits_source_i,  // 输入 tl d d 位域 源
  input  wire            io_tl_d_2_d_bits_sink_i,  // 输入 tl d d 位域 sink
  input  wire [127:0]    io_tl_d_2_d_bits_data_i,  // 输入 tl d d 位域 数据
  input  wire            io_tl_d_2_d_bits_error_i  // 输入 tl d d 位域 错误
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
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_in_ready_o                (io_tl_h_a_ready_o),
    .io_in_valid_i                (io_tl_h_a_valid_i),
    .io_in_bits_opcode_i          (io_tl_h_a_bits_opcode_i),
    .io_in_bits_param_i           (io_tl_h_a_bits_param_i),
    .io_in_bits_size_i            (io_tl_h_a_bits_size_i),
    .io_in_bits_source_i          (io_tl_h_a_bits_source_i),
    .io_in_bits_address_i         (io_tl_h_a_bits_address_i),
    .io_in_bits_mask_i            (io_tl_h_a_bits_mask_i),
    .io_in_bits_data_i            (io_tl_h_a_bits_data_i),
    .io_out_0_ready_i             (io_tl_d_0_a_ready_i),
    .io_out_0_valid_o             (io_tl_d_0_a_valid_o),
    .io_out_0_bits_opcode_o       (io_tl_d_0_a_bits_opcode_o),
    .io_out_0_bits_size_o         (io_tl_d_0_a_bits_size_o),
    .io_out_0_bits_source_o       (io_tl_d_0_a_bits_source_o),
    .io_out_0_bits_address_o      (io_tl_d_0_a_bits_address_o),
    .io_out_0_bits_mask_o         (io_tl_d_0_a_bits_mask_o),
    .io_out_0_bits_data_o         (io_tl_d_0_a_bits_data_o),
    .io_out_1_ready_i             (io_tl_d_1_a_ready_i),
    .io_out_1_valid_o             (io_tl_d_1_a_valid_o),
    .io_out_1_bits_opcode_o       (io_tl_d_1_a_bits_opcode_o),
    .io_out_1_bits_size_o         (io_tl_d_1_a_bits_size_o),
    .io_out_1_bits_source_o       (io_tl_d_1_a_bits_source_o),
    .io_out_1_bits_address_o      (io_tl_d_1_a_bits_address_o),
    .io_out_1_bits_mask_o         (io_tl_d_1_a_bits_mask_o),
    .io_out_1_bits_data_o         (io_tl_d_1_a_bits_data_o),
    .io_out_2_ready_i             (io_tl_d_2_a_ready_i),
    .io_out_2_valid_o             (io_tl_d_2_a_valid_o),
    .io_out_2_bits_opcode_o       (io_tl_d_2_a_bits_opcode_o),
    .io_out_2_bits_param_o        (io_tl_d_2_a_bits_param_o),
    .io_out_2_bits_size_o         (io_tl_d_2_a_bits_size_o),
    .io_out_2_bits_source_o       (io_tl_d_2_a_bits_source_o),
    .io_out_2_bits_address_o      (io_tl_d_2_a_bits_address_o),
    .io_out_2_bits_mask_o         (io_tl_d_2_a_bits_mask_o),
    .io_out_2_bits_data_o         (io_tl_d_2_a_bits_data_o),
    .io_out_3_ready_i             (miss_a_ready),
    .io_out_3_valid_o             (miss_a_valid),
    .io_out_3_bits_opcode_o       (miss_a_bits_opcode),
    .io_out_3_bits_size_o         (miss_a_bits_size),
    .io_out_3_bits_source_o       (miss_a_bits_source)
  );

  // ② 未命中也要回送原 source，避免上游永远等待。
  RawTlulErrorResponder err_resp (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_tl_h_a_ready_o            (miss_a_ready),
    .io_tl_h_a_valid_i            (miss_a_valid),
    .io_tl_h_a_bits_opcode_i      (miss_a_bits_opcode),
    .io_tl_h_a_bits_size_i        (miss_a_bits_size),
    .io_tl_h_a_bits_source_i      (miss_a_bits_source),
    .io_tl_h_d_ready_i            (miss_d_ready),
    .io_tl_h_d_valid_o            (miss_d_valid),
    .io_tl_h_d_bits_opcode_o      (miss_d_bits_opcode),
    .io_tl_h_d_bits_size_o        (miss_d_bits_size),
    .io_tl_h_d_bits_source_o      (miss_d_bits_source),
    .io_tl_h_d_bits_error_o       (miss_d_bits_error)
  );

  // ③ D 应答统一仲裁，反压只送给选中的返回端。
  Arbiter4_TileLink_D_Channel d_arb (
    .io_in_0_ready_o              (io_tl_d_0_d_ready_o),
    .io_in_0_valid_i              (io_tl_d_0_d_valid_i),
    .io_in_0_bits_opcode_i        (io_tl_d_0_d_bits_opcode_i),
    .io_in_0_bits_param_i         (io_tl_d_0_d_bits_param_i),
    .io_in_0_bits_size_i          (io_tl_d_0_d_bits_size_i),
    .io_in_0_bits_source_i        (io_tl_d_0_d_bits_source_i),
    .io_in_0_bits_sink_i          (io_tl_d_0_d_bits_sink_i),
    .io_in_0_bits_data_i          (io_tl_d_0_d_bits_data_i),
    .io_in_0_bits_error_i         (io_tl_d_0_d_bits_error_i),
    .io_in_1_ready_o              (io_tl_d_1_d_ready_o),
    .io_in_1_valid_i              (io_tl_d_1_d_valid_i),
    .io_in_1_bits_opcode_i        (io_tl_d_1_d_bits_opcode_i),
    .io_in_1_bits_param_i         (io_tl_d_1_d_bits_param_i),
    .io_in_1_bits_size_i          (io_tl_d_1_d_bits_size_i),
    .io_in_1_bits_source_i        (io_tl_d_1_d_bits_source_i),
    .io_in_1_bits_sink_i          (io_tl_d_1_d_bits_sink_i),
    .io_in_1_bits_data_i          (io_tl_d_1_d_bits_data_i),
    .io_in_1_bits_error_i         (io_tl_d_1_d_bits_error_i),
    .io_in_2_ready_o              (io_tl_d_2_d_ready_o),
    .io_in_2_valid_i              (io_tl_d_2_d_valid_i),
    .io_in_2_bits_opcode_i        (io_tl_d_2_d_bits_opcode_i),
    .io_in_2_bits_param_i         (io_tl_d_2_d_bits_param_i),
    .io_in_2_bits_size_i          (io_tl_d_2_d_bits_size_i),
    .io_in_2_bits_source_i        (io_tl_d_2_d_bits_source_i),
    .io_in_2_bits_sink_i          (io_tl_d_2_d_bits_sink_i),
    .io_in_2_bits_data_i          (io_tl_d_2_d_bits_data_i),
    .io_in_2_bits_error_i         (io_tl_d_2_d_bits_error_i),
    .io_in_3_ready_o              (miss_d_ready),
    .io_in_3_valid_i              (miss_d_valid),
    .io_in_3_bits_opcode_i        (miss_d_bits_opcode),
    .io_in_3_bits_size_i          (miss_d_bits_size),
    .io_in_3_bits_source_i        (miss_d_bits_source),
    .io_in_3_bits_error_i         (miss_d_bits_error),
    .io_out_ready_i               (io_tl_h_d_ready_i),
    .io_out_valid_o               (io_tl_h_d_valid_o),
    .io_out_bits_opcode_o         (io_tl_h_d_bits_opcode_o),
    .io_out_bits_param_o          (io_tl_h_d_bits_param_o),
    .io_out_bits_size_o           (io_tl_h_d_bits_size_o),
    .io_out_bits_source_o         (io_tl_h_d_bits_source_o),
    .io_out_bits_sink_o           (io_tl_h_d_bits_sink_o),
    .io_out_bits_data_o           (io_tl_h_d_bits_data_o),
    .io_out_bits_error_o          (io_tl_h_d_bits_error_o)
  );
endmodule
