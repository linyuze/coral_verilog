// Coral M4 · CoreDomainTlulBridge_1
// 原始实现  hdl/chisel/src/coralnpu/CoreDomainTlulBridge.scala
// 内核 A → 发射门控 → 设备。设备 D → 两项队列 → 内核。
// 注意区分全局 reset_i 与单独的 io_coreReset_i。
module CoreDomainTlulBridge_1 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // tl_h_a
  output wire            io_tl_h_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [3:0]      io_tl_h_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_a_bits_source_i,  // 输入 tl h a 位域 源
  input  wire [31:0]     io_tl_h_a_bits_address_i,  // 输入 tl h a 位域 地址
  input  wire [15:0]     io_tl_h_a_bits_mask_i,  // 输入 tl h a 位域 掩码
  input  wire [127:0]    io_tl_h_a_bits_data_i,  // 输入 tl h a 位域 数据

  // tl_h_d
  output wire            io_tl_h_d_valid_o,  // 输出 tl h d 有效
  output wire [5:0]      io_tl_h_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire [127:0]    io_tl_h_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_d_a
  input  wire            io_tl_d_a_ready_i,  // 输入 tl d a 就绪
  output wire            io_tl_d_a_valid_o,  // 输出 tl d a 有效
  output wire [2:0]      io_tl_d_a_bits_opcode_o,  // 输出 tl d a 位域 操作码
  output wire [3:0]      io_tl_d_a_bits_size_o,  // 输出 tl d a 位域 长度
  output wire [5:0]      io_tl_d_a_bits_source_o,  // 输出 tl d a 位域 源
  output wire [31:0]     io_tl_d_a_bits_address_o,  // 输出 tl d a 位域 地址
  output wire [15:0]     io_tl_d_a_bits_mask_o,  // 输出 tl d a 位域 掩码
  output wire [127:0]    io_tl_d_a_bits_data_o,  // 输出 tl d a 位域 数据

  // tl_d_d
  output wire            io_tl_d_d_ready_o,  // 输出 tl d d 就绪
  input  wire            io_tl_d_d_valid_i,  // 输入 tl d d 有效
  input  wire [2:0]      io_tl_d_d_bits_opcode_i,  // 输入 tl d d 位域 操作码
  input  wire [2:0]      io_tl_d_d_bits_param_i,  // 输入 tl d d 位域 param
  input  wire [3:0]      io_tl_d_d_bits_size_i,  // 输入 tl d d 位域 长度
  input  wire [5:0]      io_tl_d_d_bits_source_i,  // 输入 tl d d 位域 源
  input  wire            io_tl_d_d_bits_sink_i,  // 输入 tl d d 位域 sink
  input  wire [127:0]    io_tl_d_d_bits_data_i,  // 输入 tl d d 位域 数据
  input  wire            io_tl_d_d_bits_error_i,  // 输入 tl d d 位域 错误
  input  wire            io_coreClkEn_i,  // 输入 coreClkEn
  input  wire            io_coreReset_i  // 输入 coreReset
);

  // ① 复位时将尚未返回的请求记为旧事务，全部排空后才能恢复发射。
  // 此端口使用 4 位事务计数，取指桥使用 2 位。
  reg [3:0] outstanding, stale;
  wire awake = io_coreClkEn_i && !io_coreReset_i;
  wire allow_request = awake && stale == 0;
  wire discard = io_coreReset_i || stale != 0;
  wire space, response_valid;

  assign io_tl_h_a_ready_o = allow_request && io_tl_d_a_ready_i;
  assign io_tl_d_a_valid_o = allow_request && io_tl_h_a_valid_i;
  assign io_tl_d_a_bits_opcode_o = io_tl_h_a_bits_opcode_i;
  assign io_tl_d_a_bits_size_o = io_tl_h_a_bits_size_i;
  assign io_tl_d_a_bits_source_o = io_tl_h_a_bits_source_i;
  assign io_tl_d_a_bits_address_o = io_tl_h_a_bits_address_i;
  assign io_tl_d_a_bits_mask_o = io_tl_h_a_bits_mask_i;
  assign io_tl_d_a_bits_data_o = io_tl_h_a_bits_data_i;

  // ② 正常应答排队，旧应答直接消费。请求与应答同拍时净计数不变。
  assign io_tl_d_d_ready_o = discard || space;
  assign io_tl_h_d_valid_o = awake && response_valid;
  wire issue = io_tl_d_a_valid_o && io_tl_d_a_ready_i;
  wire reply = io_tl_d_d_ready_o && io_tl_d_d_valid_i;
  wire [3:0] next_count = outstanding + issue - reply;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) outstanding <= 0;
    else outstanding <= next_count;
  end


  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) stale <= 0;
    else if (io_coreReset_i) stale <= next_count;
    else if (reply && stale != 0) stale <= stale - 1'b1;
  end

  // ③ 时钟暂停时缓冲返回数据，内核复位时丢弃队内旧数据。
  Queue2_TileLink_D_Channel d_q (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_flush_i                   (io_coreReset_i),
    .io_enq_ready_o               (space),
    .io_enq_valid_i               (io_tl_d_d_valid_i && !discard),
    .io_deq_ready_i               (awake),
    .io_deq_valid_o               (response_valid),
    .io_enq_bits_opcode_i         (io_tl_d_d_bits_opcode_i),
    .io_enq_bits_param_i          (io_tl_d_d_bits_param_i),
    .io_enq_bits_size_i           (io_tl_d_d_bits_size_i),
    .io_enq_bits_source_i         (io_tl_d_d_bits_source_i),
    .io_enq_bits_sink_i           (io_tl_d_d_bits_sink_i),
    .io_enq_bits_data_i           (io_tl_d_d_bits_data_i),
    .io_enq_bits_error_i          (io_tl_d_d_bits_error_i),
    .io_deq_bits_source_o         (io_tl_h_d_bits_source_o),
    .io_deq_bits_data_o           (io_tl_h_d_bits_data_o),
    .io_deq_bits_error_o          (io_tl_h_d_bits_error_o)
  );
endmodule
