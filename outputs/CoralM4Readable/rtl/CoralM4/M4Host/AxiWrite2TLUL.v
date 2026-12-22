// Coral M4 · AxiWrite2TLUL
// 原始实现  hdl/chisel/src/bus/AxiWrite2TLUL.scala
// AW → 地址生成器 ─┬→ TL A → 各拍应答 D → 累积错误 → B
// W  ─────────────┘
module AxiWrite2TLUL (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // axiWrite
  output wire            io_axiWrite_addr_ready_o,  // 输出 地址 就绪
  input  wire            io_axiWrite_addr_valid_i,  // 输入 地址 有效
  input  wire [31:0]     io_axiWrite_addr_bits_addr_i,  // 输入 地址 位域 地址
  input  wire [2:0]      io_axiWrite_addr_bits_prot_i,  // 输入 地址 位域 保护属性
  input  wire [5:0]      io_axiWrite_addr_bits_id_i,  // 输入 地址 位域 编号
  input  wire [7:0]      io_axiWrite_addr_bits_len_i,  // 输入 地址 位域 长度
  input  wire [2:0]      io_axiWrite_addr_bits_size_i,  // 输入 地址 位域 长度
  input  wire [1:0]      io_axiWrite_addr_bits_burst_i,  // 输入 地址 位域 突发类型
  input  wire            io_axiWrite_addr_bits_lock_i,  // 输入 地址 位域 锁定
  input  wire [3:0]      io_axiWrite_addr_bits_cache_i,  // 输入 地址 位域 缓存属性
  input  wire [3:0]      io_axiWrite_addr_bits_qos_i,  // 输入 地址 位域 服务质量
  input  wire [3:0]      io_axiWrite_addr_bits_region_i,  // 输入 地址 位域 区域
  output wire            io_axiWrite_data_ready_o,  // 输出 数据 就绪
  input  wire            io_axiWrite_data_valid_i,  // 输入 数据 有效
  input  wire [127:0]    io_axiWrite_data_bits_data_i,  // 输入 数据 位域 数据
  input  wire [15:0]     io_axiWrite_data_bits_strb_i,  // 输入 数据 位域 字节选通

  // axiWrite_resp
  input  wire            io_axiWrite_resp_ready_i,  // 输入 响应 就绪
  output wire            io_axiWrite_resp_valid_o,  // 输出 响应 有效
  output wire [5:0]      io_axiWrite_resp_bits_id_o,  // 输出 响应 位域 编号
  output wire [1:0]      io_axiWrite_resp_bits_resp_o,  // 输出 响应 位域 响应

  // tl_a
  input  wire            io_tl_a_ready_i,  // 输入 tl a 就绪
  output wire            io_tl_a_valid_o,  // 输出 tl a 有效
  output wire [2:0]      io_tl_a_bits_opcode_o,  // 输出 tl a 位域 操作码
  output wire [3:0]      io_tl_a_bits_size_o,  // 输出 tl a 位域 长度
  output wire [5:0]      io_tl_a_bits_source_o,  // 输出 tl a 位域 源
  output wire [31:0]     io_tl_a_bits_address_o,  // 输出 tl a 位域 地址
  output wire [15:0]     io_tl_a_bits_mask_o,  // 输出 tl a 位域 掩码
  output wire [127:0]    io_tl_a_bits_data_o,  // 输出 tl a 位域 数据

  // tl_d
  output wire            io_tl_d_ready_o,  // 输出 tl d 就绪
  input  wire            io_tl_d_valid_i,  // 输入 tl d 有效
  input  wire [5:0]      io_tl_d_bits_source_i,  // 输入 tl d 位域 源
  input  wire            io_tl_d_bits_error_i  // 输入 tl d 位域 错误
);

  // ① 每个 AXI ID 只能有一笔在途突发。不同 ID 可以同时在途。
  // LEN 编码的是拍数减一，因而 left 为 0 时还有最后一拍待返回。
  wire [5:0] request_id = io_axiWrite_addr_bits_id_i;
  wire [5:0] reply_id = io_tl_d_bits_source_i;
  wire [63:0] busy;
  wire [7:0] left [0:63];
  wire last = left[reply_id] == 0;
  wire [63:0] failed;

  wire generator_ready, beat_valid, beat_ready;
  wire [2:0] beat_size;
  wire start_valid = io_axiWrite_addr_valid_i && !busy[request_id];
  assign io_axiWrite_addr_ready_o = generator_ready && !busy[request_id];
  wire start = start_valid && generator_ready;
  wire reply = io_tl_d_ready_o && io_tl_d_valid_i;

  // ② 地址生成器先送首拍，随后自行推进突发地址。
  AxiAddressGenerator addrGen (
    .clock_i                       (clock_i),
    .reset_i                       (reset_i),
    .io_in_ready_o                 (generator_ready),
    .io_in_valid_i                 (start_valid),
    .io_in_bits_addr_i             (io_axiWrite_addr_bits_addr_i),
    .io_in_bits_prot_i             (io_axiWrite_addr_bits_prot_i),
    .io_in_bits_id_i               (io_axiWrite_addr_bits_id_i),
    .io_in_bits_len_i              (io_axiWrite_addr_bits_len_i),
    .io_in_bits_size_i             (io_axiWrite_addr_bits_size_i),
    .io_in_bits_burst_i            (io_axiWrite_addr_bits_burst_i),
    .io_in_bits_lock_i             (io_axiWrite_addr_bits_lock_i),
    .io_in_bits_cache_i            (io_axiWrite_addr_bits_cache_i),
    .io_in_bits_qos_i              (io_axiWrite_addr_bits_qos_i),
    .io_in_bits_region_i           (io_axiWrite_addr_bits_region_i),
    .io_out_ready_i                (beat_ready),
    .io_out_valid_o                (beat_valid),
    .io_out_bits_addr_o            (io_tl_a_bits_address_o),
    .io_out_bits_id_o              (io_tl_a_bits_source_o),
    .io_out_bits_size_o            (beat_size)
  );

  assign io_tl_a_bits_size_o = {1'b0, beat_size};

  // ③ 一对地址和数据只消耗一次。任意一端缺失时，另一端必须等待。
  assign beat_ready = io_tl_a_ready_i && io_axiWrite_data_valid_i;
  assign io_axiWrite_data_ready_o = io_tl_a_ready_i && beat_valid;
  assign io_tl_a_valid_o = beat_valid && io_axiWrite_data_valid_i;
  assign io_tl_a_bits_mask_o = io_axiWrite_data_bits_strb_i;
  assign io_tl_a_bits_data_o = io_axiWrite_data_bits_data_i;
  assign io_tl_a_bits_opcode_o = (&io_axiWrite_data_bits_strb_i) ? 3'd0 : 3'd1;

  // ④ 中间应答直接消费。最后一拍才产生 B，并把本拍错误与历史错误合并。
  assign io_tl_d_ready_o = !last || io_axiWrite_resp_ready_i;
  assign io_axiWrite_resp_valid_o = last && io_tl_d_valid_i;
  assign io_axiWrite_resp_bits_id_o = reply_id;
  assign io_axiWrite_resp_bits_resp_o = {failed[reply_id] || io_tl_d_bits_error_i, 1'b0};

  // 按 ID 独立记账。分配优先于扣减，最后一次扣减后计数值无效。
  genvar id;
  generate
    for (id=0; id<64; id=id+1) begin : transaction
      wire allocate = start && request_id == id;
      wire consume = reply && reply_id == id;
      reg active;
      reg [7:0] remaining;
      assign busy[id] = active;
      assign left[id] = remaining;

      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) active <= 0;
        else if (allocate) active <= 1;
        else if (consume) active <= remaining != 0;
      end

      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) remaining <= 0;
        else if (allocate) remaining <= io_axiWrite_addr_bits_len_i;
        else if (consume) remaining <= remaining - 1'b1;
      end

      reg error_seen;
      assign failed[id] = error_seen;
      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) error_seen <= 0;
        else if (allocate) error_seen <= 0;
        else if (consume && io_tl_d_bits_error_i) error_seen <= 1;
      end
    end
  endgenerate
endmodule
