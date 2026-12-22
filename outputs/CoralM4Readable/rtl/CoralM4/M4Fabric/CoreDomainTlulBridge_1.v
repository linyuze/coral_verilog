// Coral M4 · CoreDomainTlulBridge_1
// 原始实现  hdl/chisel/src/coralnpu/CoreDomainTlulBridge.scala
// 内核 A → 发射门控 → 设备。设备 D → 两项队列 → 内核。
// 注意区分全局 reset 与单独的 io_coreReset。
module CoreDomainTlulBridge_1 (
  input  wire            clock,
  input  wire            reset,

  // tl_h_a
  output wire            io_tl_h_a_ready,
  input  wire            io_tl_h_a_valid,
  input  wire [2:0]      io_tl_h_a_bits_opcode,
  input  wire [3:0]      io_tl_h_a_bits_size,
  input  wire [5:0]      io_tl_h_a_bits_source,
  input  wire [31:0]     io_tl_h_a_bits_address,
  input  wire [15:0]     io_tl_h_a_bits_mask,
  input  wire [127:0]    io_tl_h_a_bits_data,

  // tl_h_d
  output wire            io_tl_h_d_valid,
  output wire [5:0]      io_tl_h_d_bits_source,
  output wire [127:0]    io_tl_h_d_bits_data,
  output wire            io_tl_h_d_bits_error,

  // tl_d_a
  input  wire            io_tl_d_a_ready,
  output wire            io_tl_d_a_valid,
  output wire [2:0]      io_tl_d_a_bits_opcode,
  output wire [3:0]      io_tl_d_a_bits_size,
  output wire [5:0]      io_tl_d_a_bits_source,
  output wire [31:0]     io_tl_d_a_bits_address,
  output wire [15:0]     io_tl_d_a_bits_mask,
  output wire [127:0]    io_tl_d_a_bits_data,

  // tl_d_d
  output wire            io_tl_d_d_ready,
  input  wire            io_tl_d_d_valid,
  input  wire [2:0]      io_tl_d_d_bits_opcode,
  input  wire [2:0]      io_tl_d_d_bits_param,
  input  wire [3:0]      io_tl_d_d_bits_size,
  input  wire [5:0]      io_tl_d_d_bits_source,
  input  wire            io_tl_d_d_bits_sink,
  input  wire [127:0]    io_tl_d_d_bits_data,
  input  wire            io_tl_d_d_bits_error,
  input  wire            io_coreClkEn,
  input  wire            io_coreReset
);

  // ① 复位时将尚未返回的请求记为旧事务，全部排空后才能恢复发射。
  // 此端口使用 4 位事务计数，取指桥使用 2 位。
  reg [3:0] outstanding, stale;
  wire awake = io_coreClkEn && !io_coreReset;
  wire allow_request = awake && stale == 0;
  wire discard = io_coreReset || stale != 0;
  wire space, response_valid;

  assign io_tl_h_a_ready = allow_request && io_tl_d_a_ready;
  assign io_tl_d_a_valid = allow_request && io_tl_h_a_valid;
  assign io_tl_d_a_bits_opcode = io_tl_h_a_bits_opcode;
  assign io_tl_d_a_bits_size = io_tl_h_a_bits_size;
  assign io_tl_d_a_bits_source = io_tl_h_a_bits_source;
  assign io_tl_d_a_bits_address = io_tl_h_a_bits_address;
  assign io_tl_d_a_bits_mask = io_tl_h_a_bits_mask;
  assign io_tl_d_a_bits_data = io_tl_h_a_bits_data;

  // ② 正常应答排队，旧应答直接消费。请求与应答同拍时净计数不变。
  assign io_tl_d_d_ready = discard || space;
  assign io_tl_h_d_valid = awake && response_valid;
  wire issue = io_tl_d_a_valid && io_tl_d_a_ready;
  wire reply = io_tl_d_d_ready && io_tl_d_d_valid;
  wire [3:0] next_count = outstanding + issue - reply;

  always @(posedge clock or posedge reset) begin
    if (reset) outstanding <= 0;
    else outstanding <= next_count;
  end


  always @(posedge clock or posedge reset) begin
    if (reset) stale <= 0;
    else if (io_coreReset) stale <= next_count;
    else if (reply && stale != 0) stale <= stale - 1'b1;
  end

  // ③ 时钟暂停时缓冲返回数据，内核复位时丢弃队内旧数据。
  Queue2_TileLink_D_Channel d_q (
    .clock                      (clock),
    .reset                      (reset),
    .io_flush                   (io_coreReset),
    .io_enq_ready               (space),
    .io_enq_valid               (io_tl_d_d_valid && !discard),
    .io_deq_ready               (awake),
    .io_deq_valid               (response_valid),
    .io_enq_bits_opcode         (io_tl_d_d_bits_opcode),
    .io_enq_bits_param          (io_tl_d_d_bits_param),
    .io_enq_bits_size           (io_tl_d_d_bits_size),
    .io_enq_bits_source         (io_tl_d_d_bits_source),
    .io_enq_bits_sink           (io_tl_d_d_bits_sink),
    .io_enq_bits_data           (io_tl_d_d_bits_data),
    .io_enq_bits_error          (io_tl_d_d_bits_error),
    .io_deq_bits_source         (io_tl_h_d_bits_source),
    .io_deq_bits_data           (io_tl_h_d_bits_data),
    .io_deq_bits_error          (io_tl_h_d_bits_error)
  );
endmodule
