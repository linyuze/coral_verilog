// Coral M4 · AxiAddressGenerator
// 原始实现  hdl/chisel/src/bus/AxiAddressGenerator.scala
// 新突发 → 仲裁器 → 当前地址 → 下游
//            ↑          │
//            └ 单项队列 ← 下一拍地址和剩余长度
module AxiAddressGenerator (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // in
  output wire            io_in_ready_o,  // 输出 in 就绪
  input  wire            io_in_valid_i,  // 输入 in 有效
  input  wire [31:0]     io_in_bits_addr_i,  // 输入 in 位域 地址
  input  wire [2:0]      io_in_bits_prot_i,  // 输入 in 位域 保护属性
  input  wire [5:0]      io_in_bits_id_i,  // 输入 in 位域 编号
  input  wire [7:0]      io_in_bits_len_i,  // 输入 in 位域 长度
  input  wire [2:0]      io_in_bits_size_i,  // 输入 in 位域 长度
  input  wire [1:0]      io_in_bits_burst_i,  // 输入 in 位域 突发类型
  input  wire            io_in_bits_lock_i,  // 输入 in 位域 锁定
  input  wire [3:0]      io_in_bits_cache_i,  // 输入 in 位域 缓存属性
  input  wire [3:0]      io_in_bits_qos_i,  // 输入 in 位域 服务质量
  input  wire [3:0]      io_in_bits_region_i,  // 输入 in 位域 区域

  // out
  input  wire            io_out_ready_i,  // 输入 out 就绪
  output wire            io_out_valid_o,  // 输出 out 有效
  output wire [31:0]     io_out_bits_addr_o,  // 输出 out 位域 地址
  output wire [5:0]      io_out_bits_id_o,  // 输出 out 位域 编号
  output wire [2:0]      io_out_bits_size_o  // 输出 out 位域 长度
);

  // ① 新请求提供第一拍。WRAP 的窗口宽度为 (len + 1) × 每拍字节数。
  localparam [1:0] INCR = 1, WRAP = 2;
  wire [31:0] byte_mask = (32'd1 << io_in_bits_size_i) - 1;
  wire [31:0] wrap_mask = io_in_bits_burst_i == WRAP ?
                           ({24'b0, io_in_bits_len_i} << io_in_bits_size_i) | byte_mask : 0;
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
    .io_in_0_ready_o              (resume_ready),
    .io_in_0_valid_i              (resume_valid),
    .io_in_0_bits_addr_addr_i     (resume_addr),
    .io_in_0_bits_addr_prot_i     (resume_prot),
    .io_in_0_bits_addr_id_i       (resume_id),
    .io_in_0_bits_addr_len_i      (resume_len),
    .io_in_0_bits_addr_size_i     (resume_size),
    .io_in_0_bits_addr_burst_i    (resume_burst),
    .io_in_0_bits_addr_lock_i     (resume_lock),
    .io_in_0_bits_addr_cache_i    (resume_cache),
    .io_in_0_bits_addr_qos_i      (resume_qos),
    .io_in_0_bits_addr_region_i   (resume_region),
    .io_in_0_bits_wrapMask_i      (resume_mask),
    .io_in_1_ready_o              (io_in_ready_o),
    .io_in_1_valid_i              (io_in_valid_i),
    .io_in_1_bits_addr_addr_i     (io_in_bits_addr_i),
    .io_in_1_bits_addr_prot_i     (io_in_bits_prot_i),
    .io_in_1_bits_addr_id_i       (io_in_bits_id_i),
    .io_in_1_bits_addr_len_i      (io_in_bits_len_i),
    .io_in_1_bits_addr_size_i     (io_in_bits_size_i),
    .io_in_1_bits_addr_burst_i    (io_in_bits_burst_i),
    .io_in_1_bits_addr_lock_i     (io_in_bits_lock_i),
    .io_in_1_bits_addr_cache_i    (io_in_bits_cache_i),
    .io_in_1_bits_addr_qos_i      (io_in_bits_qos_i),
    .io_in_1_bits_addr_region_i   (io_in_bits_region_i),
    .io_in_1_bits_wrapMask_i      (wrap_mask),
    .io_out_ready_i               (io_out_ready_i),
    .io_out_valid_o               (io_out_valid_o),
    .io_out_bits_addr_addr_o      (beat_addr),
    .io_out_bits_addr_prot_o      (beat_prot),
    .io_out_bits_addr_id_o        (beat_id),
    .io_out_bits_addr_len_o       (beat_len),
    .io_out_bits_addr_size_o      (beat_size),
    .io_out_bits_addr_burst_o     (beat_burst),
    .io_out_bits_addr_lock_o      (beat_lock),
    .io_out_bits_addr_cache_o     (beat_cache),
    .io_out_bits_addr_qos_o       (beat_qos),
    .io_out_bits_addr_region_o    (beat_region),
    .io_out_bits_wrapMask_o       (beat_mask)
  );

  assign io_out_bits_addr_o = beat_addr;
  assign io_out_bits_id_o = beat_id;
  assign io_out_bits_size_o = beat_size;

  // ③ 只有当前拍成交且还有剩余拍才回送。FIXED 保持地址，WRAP 只更新窗口内低位。
  wire continue_burst = io_out_valid_o && io_out_ready_i && beat_len != 0;
  wire [31:0] incremented = beat_addr + (32'd1 << beat_size);
  wire [31:0] wrapped = (beat_addr & ~beat_mask) | (incremented & beat_mask);
  wire [31:0] next_address = beat_burst == WRAP ? wrapped :
                             beat_burst == INCR ? incremented : beat_addr;

  // ④ 队列把下一拍地址和事务属性一起保留。
  Queue1_AxiAddressGeneratorBeat queue (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_enq_valid_i               (continue_burst),
    .io_enq_bits_addr_addr_i      (next_address),
    .io_enq_bits_addr_prot_i      (beat_prot),
    .io_enq_bits_addr_id_i        (beat_id),
    .io_enq_bits_addr_len_i       (beat_len - 8'd1),
    .io_enq_bits_addr_size_i      (beat_size),
    .io_enq_bits_addr_burst_i     (beat_burst),
    .io_enq_bits_addr_lock_i      (beat_lock),
    .io_enq_bits_addr_cache_i     (beat_cache),
    .io_enq_bits_addr_qos_i       (beat_qos),
    .io_enq_bits_addr_region_i    (beat_region),
    .io_enq_bits_wrapMask_i       (beat_mask),
    .io_deq_ready_i               (resume_ready),
    .io_deq_valid_o               (resume_valid),
    .io_deq_bits_addr_addr_o      (resume_addr),
    .io_deq_bits_addr_prot_o      (resume_prot),
    .io_deq_bits_addr_id_o        (resume_id),
    .io_deq_bits_addr_len_o       (resume_len),
    .io_deq_bits_addr_size_o      (resume_size),
    .io_deq_bits_addr_burst_o     (resume_burst),
    .io_deq_bits_addr_lock_o      (resume_lock),
    .io_deq_bits_addr_cache_o     (resume_cache),
    .io_deq_bits_addr_qos_o       (resume_qos),
    .io_deq_bits_addr_region_o    (resume_region),
    .io_deq_bits_wrapMask_o       (resume_mask)
  );
endmodule
