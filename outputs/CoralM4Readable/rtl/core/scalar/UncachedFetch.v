// Coral M4 · UncachedFetch
// 原始实现  hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala
// 分支 / 调试 → ctrl ──request──→ fetcher ⇄ TL-UL
//                ↑────returned────┘
//                └──feed──→ instructionBuffer → 四路发射
module UncachedFetch (
  input  wire            clock,
  input  wire            reset,
  input  wire [31:0]     io_csr_value_0,
  input  wire            io_debug_pc_valid,
  input  wire [31:0]     io_debug_pc_bits,

  // tlul_a
  input  wire            io_tlul_a_ready,
  output wire            io_tlul_a_valid,
  output wire [5:0]      io_tlul_a_bits_source,
  output wire [31:0]     io_tlul_a_bits_address,

  // tlul_d
  input  wire            io_tlul_d_valid,
  input  wire [5:0]      io_tlul_d_bits_source,
  input  wire [127:0]    io_tlul_d_bits_data,
  input  wire            io_tlul_d_bits_error,

  // inst_lanes_0
  input  wire            io_inst_lanes_0_ready,
  output wire            io_inst_lanes_0_valid,
  output wire [31:0]     io_inst_lanes_0_bits_addr,
  output wire [31:0]     io_inst_lanes_0_bits_inst,
  output wire            io_inst_lanes_0_bits_brchFwd,

  // inst_lanes_1
  input  wire            io_inst_lanes_1_ready,
  output wire            io_inst_lanes_1_valid,
  output wire [31:0]     io_inst_lanes_1_bits_addr,
  output wire [31:0]     io_inst_lanes_1_bits_inst,
  output wire            io_inst_lanes_1_bits_brchFwd,

  // inst_lanes_2
  input  wire            io_inst_lanes_2_ready,
  output wire            io_inst_lanes_2_valid,
  output wire [31:0]     io_inst_lanes_2_bits_addr,
  output wire [31:0]     io_inst_lanes_2_bits_inst,
  output wire            io_inst_lanes_2_bits_brchFwd,

  // inst_lanes_3
  input  wire            io_inst_lanes_3_ready,
  output wire            io_inst_lanes_3_valid,
  output wire [31:0]     io_inst_lanes_3_bits_addr,
  output wire [31:0]     io_inst_lanes_3_bits_inst,
  output wire            io_inst_lanes_3_bits_brchFwd,
  input  wire            io_branch_0_valid,
  input  wire [31:0]     io_branch_0_bits,
  input  wire            io_branch_1_valid,
  input  wire [31:0]     io_branch_1_bits,
  input  wire            io_branch_2_valid,
  input  wire [31:0]     io_branch_2_bits,
  input  wire            io_branch_3_valid,
  input  wire [31:0]     io_branch_3_bits,
  input  wire            io_iflush_valid,
  input  wire [31:0]     io_iflush_pcNext,
  output wire [31:0]     io_pc,
  output wire            io_fault_valid,
  output wire [31:0]     io_fault_bits
);

  // ① 外部重定向。指令刷新优先于调试 PC，多条分支同时有效时选择最老的一条。
  wire restart = io_iflush_valid || io_debug_pc_valid;
  wire [31:0] restart_pc = io_iflush_valid ? io_iflush_pcNext :
                           io_debug_pc_valid ? io_debug_pc_bits : 0;
  wire branch = io_branch_0_valid || io_branch_1_valid ||
                io_branch_2_valid || io_branch_3_valid;
  wire [31:0] branch_pc = io_branch_0_valid ? io_branch_0_bits :
                          io_branch_1_valid ? io_branch_1_bits :
                          io_branch_2_valid ? io_branch_2_bits :
                          io_branch_3_valid ? io_branch_3_bits : 0;

  // ② 请求、返回行和预译码结果分别成组。
  wire           returned_ready;
  wire           returned_valid;
  wire [31:0]    returned_bits_addr;
  wire [31:0]    returned_bits_inst_0;
  wire [31:0]    returned_bits_inst_1;
  wire [31:0]    returned_bits_inst_2;
  wire [31:0]    returned_bits_inst_3;
  wire           returned_bits_fault;
  wire           request_ready;
  wire           request_valid;
  wire [31:0]    request_bits;
  wire           cancel;
  wire [2:0]     feed_nReady;
  wire [2:0]     feed_nValid;
  wire [31:0]    feed_bits_0_addr;
  wire [31:0]    feed_bits_0_inst;
  wire           feed_bits_0_brchFwd;
  wire [31:0]    feed_bits_1_addr;
  wire [31:0]    feed_bits_1_inst;
  wire           feed_bits_1_brchFwd;
  wire [31:0]    feed_bits_2_addr;
  wire [31:0]    feed_bits_2_inst;
  wire           feed_bits_2_brchFwd;
  wire [31:0]    feed_bits_3_addr;
  wire [31:0]    feed_bits_3_inst;
  wire           feed_bits_3_brchFwd;

  // ③ 维护 PC，识别行内预测跳转并决定有效条数。
  FetchControl ctrl (
    .clock                      (clock),
    .reset                      (reset),
    .io_fetchFault_valid        (io_fault_valid),
    .io_fetchFault_bits         (io_fault_bits),
    .io_csr_value_0             (io_csr_value_0),
    .io_iflush_valid            (restart),
    .io_iflush_bits             (restart_pc),
    .io_branch_valid            (branch),
    .io_branch_bits             (branch_pc),
    .io_fetchData_ready         (returned_ready),
    .io_fetchData_valid         (returned_valid),
    .io_fetchData_bits_addr     (returned_bits_addr),
    .io_fetchData_bits_inst_0   (returned_bits_inst_0),
    .io_fetchData_bits_inst_1   (returned_bits_inst_1),
    .io_fetchData_bits_inst_2   (returned_bits_inst_2),
    .io_fetchData_bits_inst_3   (returned_bits_inst_3),
    .io_fetchData_bits_fault    (returned_bits_fault),
    .io_fetchAddr_ready         (request_ready),
    .io_fetchAddr_valid         (request_valid),
    .io_fetchAddr_bits          (request_bits),
    .io_flushTx                 (cancel),
    .io_bufferRequest_nReady    (feed_nReady),
    .io_bufferRequest_nValid    (feed_nValid),
    .io_bufferRequest_bits_0_addr (feed_bits_0_addr),
    .io_bufferRequest_bits_0_inst (feed_bits_0_inst),
    .io_bufferRequest_bits_0_brchFwd (feed_bits_0_brchFwd),
    .io_bufferRequest_bits_1_addr (feed_bits_1_addr),
    .io_bufferRequest_bits_1_inst (feed_bits_1_inst),
    .io_bufferRequest_bits_1_brchFwd (feed_bits_1_brchFwd),
    .io_bufferRequest_bits_2_addr (feed_bits_2_addr),
    .io_bufferRequest_bits_2_inst (feed_bits_2_inst),
    .io_bufferRequest_bits_2_brchFwd (feed_bits_2_brchFwd),
    .io_bufferRequest_bits_3_addr (feed_bits_3_addr),
    .io_bufferRequest_bits_3_inst (feed_bits_3_inst),
    .io_bufferRequest_bits_3_brchFwd (feed_bits_3_brchFwd)
  );

  // ④ 访问总线并把乱序响应排回原顺序。
  Fetcher fetcher (
    .clock                      (clock),
    .reset                      (reset),
    .io_ctrl_ready              (request_ready),
    .io_ctrl_valid              (request_valid),
    .io_ctrl_bits               (request_bits),
    .io_flushTx                 (cancel),
    .io_fetch_ready             (returned_ready),
    .io_fetch_valid             (returned_valid),
    .io_fetch_bits_addr         (returned_bits_addr),
    .io_fetch_bits_inst_0       (returned_bits_inst_0),
    .io_fetch_bits_inst_1       (returned_bits_inst_1),
    .io_fetch_bits_inst_2       (returned_bits_inst_2),
    .io_fetch_bits_inst_3       (returned_bits_inst_3),
    .io_fetch_bits_fault        (returned_bits_fault),
    .io_tlul_a_ready            (io_tlul_a_ready),
    .io_tlul_a_valid            (io_tlul_a_valid),
    .io_tlul_a_bits_source      (io_tlul_a_bits_source),
    .io_tlul_a_bits_address     (io_tlul_a_bits_address),
    .io_tlul_d_valid            (io_tlul_d_valid),
    .io_tlul_d_bits_source      (io_tlul_d_bits_source),
    .io_tlul_d_bits_data        (io_tlul_d_bits_data),
    .io_tlul_d_bits_error       (io_tlul_d_bits_error)
  );

  // ⑤ 只在外部重定向时清窗口，预测跳转保留已入队指令。
  InstructionBuffer instructionBuffer (
    .clock                      (clock),
    .reset                      (reset),
    .io_feedIn_nReady           (feed_nReady),
    .io_feedIn_nValid           (feed_nValid),
    .io_feedIn_bits_0_addr      (feed_bits_0_addr),
    .io_feedIn_bits_0_inst      (feed_bits_0_inst),
    .io_feedIn_bits_0_brchFwd   (feed_bits_0_brchFwd),
    .io_feedIn_bits_1_addr      (feed_bits_1_addr),
    .io_feedIn_bits_1_inst      (feed_bits_1_inst),
    .io_feedIn_bits_1_brchFwd   (feed_bits_1_brchFwd),
    .io_feedIn_bits_2_addr      (feed_bits_2_addr),
    .io_feedIn_bits_2_inst      (feed_bits_2_inst),
    .io_feedIn_bits_2_brchFwd   (feed_bits_2_brchFwd),
    .io_feedIn_bits_3_addr      (feed_bits_3_addr),
    .io_feedIn_bits_3_inst      (feed_bits_3_inst),
    .io_feedIn_bits_3_brchFwd   (feed_bits_3_brchFwd),
    .io_out_0_ready             (io_inst_lanes_0_ready),
    .io_out_0_valid             (io_inst_lanes_0_valid),
    .io_out_0_bits_addr         (io_inst_lanes_0_bits_addr),
    .io_out_0_bits_inst         (io_inst_lanes_0_bits_inst),
    .io_out_0_bits_brchFwd      (io_inst_lanes_0_bits_brchFwd),
    .io_out_1_ready             (io_inst_lanes_1_ready),
    .io_out_1_valid             (io_inst_lanes_1_valid),
    .io_out_1_bits_addr         (io_inst_lanes_1_bits_addr),
    .io_out_1_bits_inst         (io_inst_lanes_1_bits_inst),
    .io_out_1_bits_brchFwd      (io_inst_lanes_1_bits_brchFwd),
    .io_out_2_ready             (io_inst_lanes_2_ready),
    .io_out_2_valid             (io_inst_lanes_2_valid),
    .io_out_2_bits_addr         (io_inst_lanes_2_bits_addr),
    .io_out_2_bits_inst         (io_inst_lanes_2_bits_inst),
    .io_out_2_bits_brchFwd      (io_inst_lanes_2_bits_brchFwd),
    .io_out_3_ready             (io_inst_lanes_3_ready),
    .io_out_3_valid             (io_inst_lanes_3_valid),
    .io_out_3_bits_addr         (io_inst_lanes_3_bits_addr),
    .io_out_3_bits_inst         (io_inst_lanes_3_bits_inst),
    .io_out_3_bits_brchFwd      (io_inst_lanes_3_bits_brchFwd),
    .io_flush                   (restart || branch),
    .io_nEnqueued               (),
    .io_nSpace                  ()
  );

  // 记录最老可见指令的 PC，空窗口保持上一次值。
  reg [31:0] pc;
  always @(posedge clock or posedge reset) begin
    if (reset) pc <= 0;
    else if (io_inst_lanes_0_valid) pc <= io_inst_lanes_0_bits_addr;
  end

  assign io_pc = pc;
endmodule
