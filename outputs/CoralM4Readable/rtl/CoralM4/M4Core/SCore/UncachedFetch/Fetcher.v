// Coral M4 · Fetcher
// 原始实现  hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala
// 请求 PC → 分配编号 → 读对齐的 16 字节 → 按原 PC 顺序提交。
module Fetcher (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // ctrl
  output wire            io_ctrl_ready_o,  // 输出 控制 就绪
  input  wire            io_ctrl_valid_i,  // 输入 控制 有效
  input  wire [31:0]     io_ctrl_bits_i,  // 输入 控制 位域
  input  wire            io_flushTx_i,  // 输入 flushTx

  // fetch
  input  wire            io_fetch_ready_i,  // 输入 取指 就绪
  output wire            io_fetch_valid_o,  // 输出 取指 有效
  output wire [31:0]     io_fetch_bits_addr_o,  // 输出 取指 位域 地址
  output wire [31:0]     io_fetch_bits_inst_0_o,  // 输出 取指 位域 指令
  output wire [31:0]     io_fetch_bits_inst_1_o,  // 输出 取指 位域 指令
  output wire [31:0]     io_fetch_bits_inst_2_o,  // 输出 取指 位域 指令
  output wire [31:0]     io_fetch_bits_inst_3_o,  // 输出 取指 位域 指令
  output wire            io_fetch_bits_fault_o,  // 输出 取指 位域 fault

  // tlul_a
  input  wire            io_tlul_a_ready_i,  // 输入 TL-UL 总线 a 就绪
  output wire            io_tlul_a_valid_o,  // 输出 TL-UL 总线 a 有效
  output wire [5:0]      io_tlul_a_bits_source_o,  // 输出 TL-UL 总线 a 位域 源
  output wire [31:0]     io_tlul_a_bits_address_o,  // 输出 TL-UL 总线 a 位域 地址

  // tlul_d
  input  wire            io_tlul_d_valid_i,  // 输入 TL-UL 总线 d 有效
  input  wire [5:0]      io_tlul_d_bits_source_i,  // 输入 TL-UL 总线 d 位域 源
  input  wire [127:0]    io_tlul_d_bits_data_i,  // 输入 TL-UL 总线 d 位域 数据
  input  wire            io_tlul_d_bits_error_i  // 输入 TL-UL 总线 d 位域 错误
);

  wire id_available, txid, recycle, recycled_id;
  wire has_space;
  wire [127:0] line;

  // ① 三个参与者必须同拍成交。总线阻塞时不消耗编号和队列空间。
  assign io_tlul_a_valid_o = io_ctrl_valid_i && id_available && has_space;
  assign io_tlul_a_bits_address_o = {io_ctrl_bits_i[31:4], 4'b0};
  assign io_tlul_a_bits_source_o = {5'b0, txid};
  wire launch = io_tlul_a_valid_o && io_tlul_a_ready_i;
  assign io_ctrl_ready_o = launch;

  IndexAllocatorShifting txidAllocator (
    .clock_i(clock_i), .reset_i(reset_i),
    .io_alloc_ready_i(launch), .io_alloc_valid_o(id_available), .io_alloc_bits_o(txid),
    .io_free_valid_i(recycle), .io_free_bits_i(recycled_id)
  );

  // ② 总线返回可乱序。重排队列保留未对齐的原始 PC，取消时也要回收编号。
  FetchReorderBuffer reorderBuffer (
    .clock_i(clock_i), .reset_i(reset_i), .io_flush_i(io_flushTx_i),
    .io_newTx_ready_o(has_space), .io_newTx_valid_i(launch),
    .io_newTx_bits_txid_i(txid), .io_newTx_bits_addr_i(io_ctrl_bits_i),

    .io_busResp_valid_i(io_tlul_d_valid_i),
    .io_busResp_bits_txid_i(io_tlul_d_bits_source_i[0]),
    .io_busResp_bits_resp_data_i(io_tlul_d_bits_data_i),
    .io_busResp_bits_resp_fault_i(io_tlul_d_bits_error_i),

    .io_commit_ready_i(io_fetch_ready_i), .io_commit_valid_o(io_fetch_valid_o),
    .io_commit_bits_addr_o(io_fetch_bits_addr_o),
    .io_commit_bits_resp_data_o(line), .io_commit_bits_resp_fault_o(io_fetch_bits_fault_o),
    .io_freeTxid_valid_o(recycle), .io_freeTxid_bits_o(recycled_id)
  );

  // ③ 低地址对应低 32 位。
  assign io_fetch_bits_inst_0_o = line[31:0];
  assign io_fetch_bits_inst_1_o = line[63:32];
  assign io_fetch_bits_inst_2_o = line[95:64];
  assign io_fetch_bits_inst_3_o = line[127:96];
endmodule
