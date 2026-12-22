// Coral M4 · AxiAddressGenerator
// 原始实现  hdl/chisel/src/bus/AxiAddressGenerator.scala
// 新突发 → 仲裁器 → 当前地址 → 下游
//            ↑          │
//            └ 单项队列 ← 下一拍地址和剩余长度
module AxiAddressGenerator (
  input  wire            clock,
  input  wire            reset,

  // in
  output wire            io_in_ready,
  input  wire            io_in_valid,
  input  wire [31:0]     io_in_bits_addr,
  input  wire [2:0]      io_in_bits_prot,
  input  wire [5:0]      io_in_bits_id,
  input  wire [7:0]      io_in_bits_len,
  input  wire [2:0]      io_in_bits_size,
  input  wire [1:0]      io_in_bits_burst,
  input  wire            io_in_bits_lock,
  input  wire [3:0]      io_in_bits_cache,
  input  wire [3:0]      io_in_bits_qos,
  input  wire [3:0]      io_in_bits_region,

  // out
  input  wire            io_out_ready,
  output wire            io_out_valid,
  output wire [31:0]     io_out_bits_addr,
  output wire [5:0]      io_out_bits_id,
  output wire [2:0]      io_out_bits_size
);

  // ① 新请求提供第一拍。WRAP 的窗口宽度为 (len + 1) × 每拍字节数。
  localparam [1:0] INCR = 1, WRAP = 2;
  wire [31:0] byte_mask = (32'd1 << io_in_bits_size) - 1;
  wire [31:0] wrap_mask = io_in_bits_burst == WRAP ?
                           ({24'b0, io_in_bits_len} << io_in_bits_size) | byte_mask : 0;
  wire resume_ready, resume_valid;
  wire [31:0]    resume_addr;
  wire [2:0]     resume_prot;
  wire [5:0]     resume_id;
  wire [7:0]     resume_len;
  wire [2:0]     resume_size;
  wire [1:0]     resume_burst;
  wire           resume_lock;
  wire [3:0]     resume_cache;
  wire [3:0]     resume_qos;
  wire [3:0]     resume_region;
  wire [31:0]    resume_mask;
  wire [31:0]    beat_addr;
  wire [2:0]     beat_prot;
  wire [5:0]     beat_id;
  wire [7:0]     beat_len;
  wire [2:0]     beat_size;
  wire [1:0]     beat_burst;
  wire           beat_lock;
  wire [3:0]     beat_cache;
  wire [3:0]     beat_qos;
  wire [3:0]     beat_region;
  wire [31:0]    beat_mask;

  // ② 续拍接 0 号高优先级口，当前突发完成后才接受下一笔。
  Arbiter2_AxiAddressGeneratorBeat arb (
    .io_in_0_ready              (resume_ready),
    .io_in_0_valid              (resume_valid),
    .io_in_0_bits_addr_addr     (resume_addr),
    .io_in_0_bits_addr_prot     (resume_prot),
    .io_in_0_bits_addr_id       (resume_id),
    .io_in_0_bits_addr_len      (resume_len),
    .io_in_0_bits_addr_size     (resume_size),
    .io_in_0_bits_addr_burst    (resume_burst),
    .io_in_0_bits_addr_lock     (resume_lock),
    .io_in_0_bits_addr_cache    (resume_cache),
    .io_in_0_bits_addr_qos      (resume_qos),
    .io_in_0_bits_addr_region   (resume_region),
    .io_in_0_bits_wrapMask      (resume_mask),
    .io_in_1_ready              (io_in_ready),
    .io_in_1_valid              (io_in_valid),
    .io_in_1_bits_addr_addr     (io_in_bits_addr),
    .io_in_1_bits_addr_prot     (io_in_bits_prot),
    .io_in_1_bits_addr_id       (io_in_bits_id),
    .io_in_1_bits_addr_len      (io_in_bits_len),
    .io_in_1_bits_addr_size     (io_in_bits_size),
    .io_in_1_bits_addr_burst    (io_in_bits_burst),
    .io_in_1_bits_addr_lock     (io_in_bits_lock),
    .io_in_1_bits_addr_cache    (io_in_bits_cache),
    .io_in_1_bits_addr_qos      (io_in_bits_qos),
    .io_in_1_bits_addr_region   (io_in_bits_region),
    .io_in_1_bits_wrapMask      (wrap_mask),
    .io_out_ready               (io_out_ready),
    .io_out_valid               (io_out_valid),
    .io_out_bits_addr_addr      (beat_addr),
    .io_out_bits_addr_prot      (beat_prot),
    .io_out_bits_addr_id        (beat_id),
    .io_out_bits_addr_len       (beat_len),
    .io_out_bits_addr_size      (beat_size),
    .io_out_bits_addr_burst     (beat_burst),
    .io_out_bits_addr_lock      (beat_lock),
    .io_out_bits_addr_cache     (beat_cache),
    .io_out_bits_addr_qos       (beat_qos),
    .io_out_bits_addr_region    (beat_region),
    .io_out_bits_wrapMask       (beat_mask)
  );

  assign io_out_bits_addr = beat_addr;
  assign io_out_bits_id = beat_id;
  assign io_out_bits_size = beat_size;

  // ③ 只有当前拍成交且还有剩余拍才回送。FIXED 保持地址，WRAP 只更新窗口内低位。
  wire continue_burst = io_out_valid && io_out_ready && beat_len != 0;
  wire [31:0] incremented = beat_addr + (32'd1 << beat_size);
  wire [31:0] wrapped = (beat_addr & ~beat_mask) | (incremented & beat_mask);
  wire [31:0] next_address = beat_burst == WRAP ? wrapped :
                             beat_burst == INCR ? incremented : beat_addr;

  // ④ 队列把下一拍地址和事务属性一起保留。
  Queue1_AxiAddressGeneratorBeat queue (
    .clock                      (clock),
    .reset                      (reset),
    .io_enq_valid               (continue_burst),
    .io_enq_bits_addr_addr      (next_address),
    .io_enq_bits_addr_prot      (beat_prot),
    .io_enq_bits_addr_id        (beat_id),
    .io_enq_bits_addr_len       (beat_len - 8'd1),
    .io_enq_bits_addr_size      (beat_size),
    .io_enq_bits_addr_burst     (beat_burst),
    .io_enq_bits_addr_lock      (beat_lock),
    .io_enq_bits_addr_cache     (beat_cache),
    .io_enq_bits_addr_qos       (beat_qos),
    .io_enq_bits_addr_region    (beat_region),
    .io_enq_bits_wrapMask       (beat_mask),
    .io_deq_ready               (resume_ready),
    .io_deq_valid               (resume_valid),
    .io_deq_bits_addr_addr      (resume_addr),
    .io_deq_bits_addr_prot      (resume_prot),
    .io_deq_bits_addr_id        (resume_id),
    .io_deq_bits_addr_len       (resume_len),
    .io_deq_bits_addr_size      (resume_size),
    .io_deq_bits_addr_burst     (resume_burst),
    .io_deq_bits_addr_lock      (resume_lock),
    .io_deq_bits_addr_cache     (resume_cache),
    .io_deq_bits_addr_qos       (resume_qos),
    .io_deq_bits_addr_region    (resume_region),
    .io_deq_bits_wrapMask       (resume_mask)
  );
endmodule
