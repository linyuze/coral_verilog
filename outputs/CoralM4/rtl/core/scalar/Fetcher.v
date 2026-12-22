// 原始实现  hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala
// 直接子实例  IndexAllocatorShifting ×1   FetchReorderBuffer ×1
// CoralNPU M4 | Fetcher | Chisel
module Fetcher(
  input          clock,
                 reset,
  output         io_ctrl_ready,
  input          io_ctrl_valid,
  input  [31:0]  io_ctrl_bits,
  input          io_flushTx,
                 io_fetch_ready,
  output         io_fetch_valid,
  output [31:0]  io_fetch_bits_addr,
                 io_fetch_bits_inst_0,
                 io_fetch_bits_inst_1,
                 io_fetch_bits_inst_2,
                 io_fetch_bits_inst_3,
  output         io_fetch_bits_fault,
  input          io_tlul_a_ready,
  output         io_tlul_a_valid,
  output [5:0]   io_tlul_a_bits_source,
  output [31:0]  io_tlul_a_bits_address,
  input          io_tlul_d_valid,
  input  [5:0]   io_tlul_d_bits_source,
  input  [127:0] io_tlul_d_bits_data,
  input          io_tlul_d_bits_error
);

  wire         _reorderBuffer_io_newTx_ready;
  wire [127:0] _reorderBuffer_io_commit_bits_resp_data;
  wire         _reorderBuffer_io_freeTxid_valid;
  wire         _reorderBuffer_io_freeTxid_bits;
  wire         _txidAllocator_io_alloc_valid;
  wire         _txidAllocator_io_alloc_bits;
  wire         canStartFetch =
    io_ctrl_valid & _reorderBuffer_io_newTx_ready & _txidAllocator_io_alloc_valid;
  wire         ibusAddrFire = io_tlul_a_ready & canStartFetch;
  IndexAllocatorShifting txidAllocator (
    .clock          (clock),
    .reset          (reset),
    .io_alloc_ready (ibusAddrFire),
    .io_alloc_valid (_txidAllocator_io_alloc_valid),
    .io_alloc_bits  (_txidAllocator_io_alloc_bits),
    .io_free_valid  (_reorderBuffer_io_freeTxid_valid),
    .io_free_bits   (_reorderBuffer_io_freeTxid_bits)
  );

  // reorderBuffer  |  按请求次序交付取指响应，防止较晚请求越过先前请求
  FetchReorderBuffer reorderBuffer (
    .clock                      (clock),
    .reset                      (reset),
    .io_newTx_ready             (_reorderBuffer_io_newTx_ready),
    .io_newTx_valid             (ibusAddrFire),
    .io_newTx_bits_txid         (_txidAllocator_io_alloc_bits),
    .io_newTx_bits_addr         (io_ctrl_bits),
    .io_busResp_valid           (io_tlul_d_valid),
    .io_busResp_bits_txid       (io_tlul_d_bits_source[0]),
    .io_busResp_bits_resp_data  (io_tlul_d_bits_data),
    .io_busResp_bits_resp_fault (io_tlul_d_bits_error),
    .io_commit_ready            (io_fetch_ready),
    .io_commit_valid            (io_fetch_valid),
    .io_commit_bits_addr        (io_fetch_bits_addr),
    .io_commit_bits_resp_data   (_reorderBuffer_io_commit_bits_resp_data),
    .io_commit_bits_resp_fault  (io_fetch_bits_fault),
    .io_freeTxid_valid          (_reorderBuffer_io_freeTxid_valid),
    .io_freeTxid_bits           (_reorderBuffer_io_freeTxid_bits),
    .io_flush                   (io_flushTx)
  );
  assign io_ctrl_ready = ibusAddrFire;
  assign io_fetch_bits_inst_0 = _reorderBuffer_io_commit_bits_resp_data[31:0];
  assign io_fetch_bits_inst_1 = _reorderBuffer_io_commit_bits_resp_data[63:32];
  assign io_fetch_bits_inst_2 = _reorderBuffer_io_commit_bits_resp_data[95:64];
  assign io_fetch_bits_inst_3 = _reorderBuffer_io_commit_bits_resp_data[127:96];
  assign io_tlul_a_valid = canStartFetch;
  assign io_tlul_a_bits_source = {5'h0, _txidAllocator_io_alloc_bits};
  assign io_tlul_a_bits_address = {io_ctrl_bits[31:4], 4'h0};
endmodule
