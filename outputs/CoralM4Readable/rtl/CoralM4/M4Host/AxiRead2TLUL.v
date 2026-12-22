// Coral M4 · AxiRead2TLUL
// 原始实现  hdl/chisel/src/bus/AxiRead2TLUL.scala
// AR → 地址生成器 → TL A 请求。TL D 应答 → 按 ID 标记最后一拍 → R。
module AxiRead2TLUL (
  input  wire            clock,
  input  wire            reset,

  // axiRead
  output wire            io_axiRead_addr_ready,
  input  wire            io_axiRead_addr_valid,
  input  wire [31:0]     io_axiRead_addr_bits_addr,
  input  wire [2:0]      io_axiRead_addr_bits_prot,
  input  wire [5:0]      io_axiRead_addr_bits_id,
  input  wire [7:0]      io_axiRead_addr_bits_len,
  input  wire [2:0]      io_axiRead_addr_bits_size,
  input  wire [1:0]      io_axiRead_addr_bits_burst,
  input  wire            io_axiRead_addr_bits_lock,
  input  wire [3:0]      io_axiRead_addr_bits_cache,
  input  wire [3:0]      io_axiRead_addr_bits_qos,
  input  wire [3:0]      io_axiRead_addr_bits_region,
  input  wire            io_axiRead_data_ready,
  output wire            io_axiRead_data_valid,
  output wire [127:0]    io_axiRead_data_bits_data,
  output wire [5:0]      io_axiRead_data_bits_id,
  output wire [1:0]      io_axiRead_data_bits_resp,
  output wire            io_axiRead_data_bits_last,

  // tl_a
  input  wire            io_tl_a_ready,
  output wire            io_tl_a_valid,
  output wire [3:0]      io_tl_a_bits_size,
  output wire [5:0]      io_tl_a_bits_source,
  output wire [31:0]     io_tl_a_bits_address,

  // tl_d
  output wire            io_tl_d_ready,
  input  wire            io_tl_d_valid,
  input  wire [5:0]      io_tl_d_bits_source,
  input  wire [127:0]    io_tl_d_bits_data,
  input  wire            io_tl_d_bits_error
);

  // ① 每个 AXI ID 只能有一笔在途突发。不同 ID 可以同时在途。
  // LEN 编码的是拍数减一，因而 left 为 0 时还有最后一拍待返回。
  wire [5:0] request_id = io_axiRead_addr_bits_id;
  wire [5:0] reply_id = io_tl_d_bits_source;
  wire [63:0] busy;
  wire [7:0] left [0:63];
  wire last = left[reply_id] == 0;

  wire generator_ready, beat_valid, beat_ready;
  wire [2:0] beat_size;
  wire start_valid = io_axiRead_addr_valid && !busy[request_id];
  assign io_axiRead_addr_ready = generator_ready && !busy[request_id];
  wire start = start_valid && generator_ready;
  wire reply = io_tl_d_ready && io_tl_d_valid;

  // ② 地址生成器先送首拍，随后自行推进突发地址。
  AxiAddressGenerator addrGen (
    .clock                       (clock),
    .reset                       (reset),
    .io_in_ready                 (generator_ready),
    .io_in_valid                 (start_valid),
    .io_in_bits_addr             (io_axiRead_addr_bits_addr),
    .io_in_bits_prot             (io_axiRead_addr_bits_prot),
    .io_in_bits_id               (io_axiRead_addr_bits_id),
    .io_in_bits_len              (io_axiRead_addr_bits_len),
    .io_in_bits_size             (io_axiRead_addr_bits_size),
    .io_in_bits_burst            (io_axiRead_addr_bits_burst),
    .io_in_bits_lock             (io_axiRead_addr_bits_lock),
    .io_in_bits_cache            (io_axiRead_addr_bits_cache),
    .io_in_bits_qos              (io_axiRead_addr_bits_qos),
    .io_in_bits_region           (io_axiRead_addr_bits_region),
    .io_out_ready                (beat_ready),
    .io_out_valid                (beat_valid),
    .io_out_bits_addr            (io_tl_a_bits_address),
    .io_out_bits_id              (io_tl_a_bits_source),
    .io_out_bits_size            (beat_size)
  );

  assign io_tl_a_bits_size = {1'b0, beat_size};

  // ③ 地址每成交一次即发送一次 Get。读数据逐拍直通，反压沿相反方向传递。
  assign beat_ready = io_tl_a_ready;
  assign io_tl_a_valid = beat_valid;
  assign io_tl_d_ready = io_axiRead_data_ready;
  assign io_axiRead_data_valid = io_tl_d_valid;
  assign io_axiRead_data_bits_id = reply_id;
  assign io_axiRead_data_bits_data = io_tl_d_bits_data;
  assign io_axiRead_data_bits_last = last;
  assign io_axiRead_data_bits_resp = {io_tl_d_bits_error, 1'b0};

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

      always @(posedge clock or posedge reset) begin
        if (reset) active <= 0;
        else if (allocate) active <= 1;
        else if (consume) active <= remaining != 0;
      end

      always @(posedge clock or posedge reset) begin
        if (reset) remaining <= 0;
        else if (allocate) remaining <= io_axiRead_addr_bits_len;
        else if (consume) remaining <= remaining - 1'b1;
      end
    end
  endgenerate
endmodule
