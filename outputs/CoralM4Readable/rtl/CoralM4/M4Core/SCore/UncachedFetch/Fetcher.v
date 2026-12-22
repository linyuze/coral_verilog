// Coral M4 · Fetcher
// 原始实现  hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala
// 请求 PC → 分配编号 → 读对齐的 16 字节 → 按原 PC 顺序提交。
module Fetcher (
  input  wire            clock,
  input  wire            reset,

  // ctrl
  output wire            io_ctrl_ready,
  input  wire            io_ctrl_valid,
  input  wire [31:0]     io_ctrl_bits,
  input  wire            io_flushTx,

  // fetch
  input  wire            io_fetch_ready,
  output wire            io_fetch_valid,
  output wire [31:0]     io_fetch_bits_addr,
  output wire [31:0]     io_fetch_bits_inst_0,
  output wire [31:0]     io_fetch_bits_inst_1,
  output wire [31:0]     io_fetch_bits_inst_2,
  output wire [31:0]     io_fetch_bits_inst_3,
  output wire            io_fetch_bits_fault,

  // tlul_a
  input  wire            io_tlul_a_ready,
  output wire            io_tlul_a_valid,
  output wire [5:0]      io_tlul_a_bits_source,
  output wire [31:0]     io_tlul_a_bits_address,

  // tlul_d
  input  wire            io_tlul_d_valid,
  input  wire [5:0]      io_tlul_d_bits_source,
  input  wire [127:0]    io_tlul_d_bits_data,
  input  wire            io_tlul_d_bits_error
);

  wire id_available, txid, recycle, recycled_id;
  wire has_space;
  wire [127:0] line;

  // ① 三个参与者必须同拍成交。总线阻塞时不消耗编号和队列空间。
  assign io_tlul_a_valid = io_ctrl_valid && id_available && has_space;
  assign io_tlul_a_bits_address = {io_ctrl_bits[31:4], 4'b0};
  assign io_tlul_a_bits_source = {5'b0, txid};
  wire launch = io_tlul_a_valid && io_tlul_a_ready;
  assign io_ctrl_ready = launch;

  IndexAllocatorShifting txidAllocator (
    .clock(clock), .reset(reset),
    .io_alloc_ready(launch), .io_alloc_valid(id_available), .io_alloc_bits(txid),
    .io_free_valid(recycle), .io_free_bits(recycled_id)
  );

  // ② 总线返回可乱序。重排队列保留未对齐的原始 PC，取消时也要回收编号。
  FetchReorderBuffer reorderBuffer (
    .clock(clock), .reset(reset), .io_flush(io_flushTx),
    .io_newTx_ready(has_space), .io_newTx_valid(launch),
    .io_newTx_bits_txid(txid), .io_newTx_bits_addr(io_ctrl_bits),

    .io_busResp_valid(io_tlul_d_valid),
    .io_busResp_bits_txid(io_tlul_d_bits_source[0]),
    .io_busResp_bits_resp_data(io_tlul_d_bits_data),
    .io_busResp_bits_resp_fault(io_tlul_d_bits_error),

    .io_commit_ready(io_fetch_ready), .io_commit_valid(io_fetch_valid),
    .io_commit_bits_addr(io_fetch_bits_addr),
    .io_commit_bits_resp_data(line), .io_commit_bits_resp_fault(io_fetch_bits_fault),
    .io_freeTxid_valid(recycle), .io_freeTxid_bits(recycled_id)
  );

  // ③ 低地址对应低 32 位。
  assign io_fetch_bits_inst_0 = line[31:0];
  assign io_fetch_bits_inst_1 = line[63:32];
  assign io_fetch_bits_inst_2 = line[95:64];
  assign io_fetch_bits_inst_3 = line[127:96];
endmodule
