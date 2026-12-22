// Coral M4 · FetchReorderBuffer
// 原始实现  hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala
// 两个取指槽按请求顺序排列，按 txid 接收返回。每拍最多回收一个编号。
// 下列五个步骤都是同一拍的组合计算，只有末尾写寄存器。
module FetchReorderBuffer (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // newTx
  output wire            io_newTx_ready_o,  // 输出 newTx 就绪
  input  wire            io_newTx_valid_i,  // 输入 newTx 有效
  input  wire            io_newTx_bits_txid_i,  // 输入 newTx 位域 txid
  input  wire [31:0]     io_newTx_bits_addr_i,  // 输入 newTx 位域 地址

  // busResp
  input  wire            io_busResp_valid_i,  // 输入 有效
  input  wire            io_busResp_bits_txid_i,  // 输入 位域 txid
  input  wire [127:0]    io_busResp_bits_resp_data_i,  // 输入 位域 响应 数据
  input  wire            io_busResp_bits_resp_fault_i,  // 输入 位域 响应 fault

  // commit
  input  wire            io_commit_ready_i,  // 输入 提交 就绪
  output wire            io_commit_valid_o,  // 输出 提交 有效
  output wire [31:0]     io_commit_bits_addr_o,  // 输出 提交 位域 地址
  output wire [127:0]    io_commit_bits_resp_data_o,  // 输出 提交 位域 响应 数据
  output wire            io_commit_bits_resp_fault_o,  // 输出 提交 位域 响应 fault
  output wire            io_freeTxid_valid_o,  // 输出 有效
  output wire            io_freeTxid_bits_o,  // 输出 位域
  input  wire            io_flush_i  // 输入 冲刷
);

  // 每项从高到低为编号、原始 PC、返回有效、错误位和指令行。
  localparam ID = 162, READY = 129, ERROR = 128;
  reg [162:0] first, second;
  reg [1:0] used, cancelled;

  // ① 按编号保存响应。刷新已移除的请求还可能返回，此时直接回收编号。
  wire hit0 = used != 0 && first[ID] == io_busResp_bits_txid_i;
  wire hit1 = used == 2 && second[ID] == io_busResp_bits_txid_i;
  wire duplicate = used == 2 && first[ID] == second[ID];
  wire repeated = io_busResp_valid_i && ((hit0 && first[READY]) || (hit1 && second[READY]));
  wire invalid = duplicate || repeated;
  wire reject = io_busResp_valid_i && (invalid || !(hit0 || hit1));
  wire [129:0] response = {1'b1, io_busResp_bits_resp_fault_i, io_busResp_bits_resp_data_i};
  wire [162:0] saved0 = invalid ? 0 :
      io_busResp_valid_i && hit0 ? {first[162:130], response} : first;
  wire [162:0] saved1 = invalid ? 0 :
      io_busResp_valid_i && hit1 ? {second[162:130], response} : second;

  // ② 只提交本拍开始时已有的结果。新返回的行不能直接穿透。
  assign io_commit_valid_o = !reject && used != 0 && cancelled == 0 && first[READY];
  assign io_commit_bits_addr_o = first[161:130];
  assign io_commit_bits_resp_data_o = first[127:0];
  assign io_commit_bits_resp_fault_o = first[ERROR];
  wire commit = io_commit_valid_o && io_commit_ready_i;
  wire [1:0] left = invalid ? 0 : used - commit;
  wire [162:0] head = commit && used == 2 ? saved1 : saved0;

  // ③ 刷新时把尚未提交的前缀标为取消。无返回数据的取消项无需占槽，
  // 其编号等迟到的总线响应到达时再由 reject 归还。
  wire [1:0] marked = io_flush_i ? left : invalid ? 0 : cancelled;
  wire [1:0] skip = marked == 0 || head[READY] ? 0 :
                    marked == 2 && !saved1[READY] ? 2 : 1;
  wire [162:0] oldest = skip == 1 && left == 2 ? saved1 : head;
  wire [1:0] occupied = left - skip;
  wire [1:0] stale = marked - skip;

  // ④ 回收口的优先级为迟到响应、正常提交、取消项。丢弃后再检查第二项。
  wire discard = !reject && !commit && stale != 0;
  wire drop_both = discard && stale == 2 && !saved1[READY];
  wire [1:0] removed = drop_both ? 2 : discard ? 1 : 0;
  wire [1:0] remaining = occupied - removed;
  wire [162:0] front = discard && occupied == 2 ? saved1 : oldest;
  assign io_freeTxid_valid_o = reject || commit || discard;
  assign io_freeTxid_bits_o = (reject && io_busResp_bits_txid_i) ||
                            (commit && first[ID]) || (discard && oldest[ID]);

  // ⑤ 本拍腾出的槽可直接接收新请求。保留旧载荷直到新响应将它覆盖。
  assign io_newTx_ready_o = remaining < 2;
  wire push = !duplicate && io_newTx_ready_o && io_newTx_valid_i;
  wire [33:0] request = {io_newTx_bits_txid_i, io_newTx_bits_addr_i, 1'b0};
  wire [162:0] next_first = push && remaining == 0 ? {request, front[128:0]} : front;
  wire [162:0] next_second = push && remaining == 1 ? {request, saved1[128:0]} : saved1;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) first <= 0;
    else first <= next_first;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) second <= 0;
    else second <= next_second;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) used <= 0;
    else used <= remaining + push;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) cancelled <= 0;
    else cancelled <= stale - removed;
  end
endmodule
