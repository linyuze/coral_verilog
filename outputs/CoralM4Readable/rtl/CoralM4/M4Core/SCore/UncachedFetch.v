// Coral M4 · UncachedFetch
// 原始实现  hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala
// 分支 / 调试 → ctrl ──request──→ fetcher ⇄ TL-UL
//                ↑────returned────┘
//                └──feed──→ instructionBuffer → 四路发射
module UncachedFetch (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位
  input  wire [31:0]     io_csr_value_0_i,  // 输入 控制状态寄存器 value
  input  wire            io_debug_pc_valid_i,  // 输入 调试 程序计数 有效
  input  wire [31:0]     io_debug_pc_bits_i,  // 输入 调试 程序计数 位域

  // tlul_a
  input  wire            io_tlul_a_ready_i,  // 输入 TL-UL 总线 a 就绪
  output wire            io_tlul_a_valid_o,  // 输出 TL-UL 总线 a 有效
  output wire [5:0]      io_tlul_a_bits_source_o,  // 输出 TL-UL 总线 a 位域 源
  output wire [31:0]     io_tlul_a_bits_address_o,  // 输出 TL-UL 总线 a 位域 地址

  // tlul_d
  input  wire            io_tlul_d_valid_i,  // 输入 TL-UL 总线 d 有效
  input  wire [5:0]      io_tlul_d_bits_source_i,  // 输入 TL-UL 总线 d 位域 源
  input  wire [127:0]    io_tlul_d_bits_data_i,  // 输入 TL-UL 总线 d 位域 数据
  input  wire            io_tlul_d_bits_error_i,  // 输入 TL-UL 总线 d 位域 错误

  // inst_lanes_0
  input  wire            io_inst_lanes_0_ready_i,  // 输入 指令 lanes 就绪
  output wire            io_inst_lanes_0_valid_o,  // 输出 指令 lanes 有效
  output wire [31:0]     io_inst_lanes_0_bits_addr_o,  // 输出 指令 lanes 位域 地址
  output wire [31:0]     io_inst_lanes_0_bits_inst_o,  // 输出 指令 lanes 位域 指令
  output wire            io_inst_lanes_0_bits_brchFwd_o,  // 输出 指令 lanes 位域

  // inst_lanes_1
  input  wire            io_inst_lanes_1_ready_i,  // 输入 指令 lanes 就绪
  output wire            io_inst_lanes_1_valid_o,  // 输出 指令 lanes 有效
  output wire [31:0]     io_inst_lanes_1_bits_addr_o,  // 输出 指令 lanes 位域 地址
  output wire [31:0]     io_inst_lanes_1_bits_inst_o,  // 输出 指令 lanes 位域 指令
  output wire            io_inst_lanes_1_bits_brchFwd_o,  // 输出 指令 lanes 位域

  // inst_lanes_2
  input  wire            io_inst_lanes_2_ready_i,  // 输入 指令 lanes 就绪
  output wire            io_inst_lanes_2_valid_o,  // 输出 指令 lanes 有效
  output wire [31:0]     io_inst_lanes_2_bits_addr_o,  // 输出 指令 lanes 位域 地址
  output wire [31:0]     io_inst_lanes_2_bits_inst_o,  // 输出 指令 lanes 位域 指令
  output wire            io_inst_lanes_2_bits_brchFwd_o,  // 输出 指令 lanes 位域

  // inst_lanes_3
  input  wire            io_inst_lanes_3_ready_i,  // 输入 指令 lanes 就绪
  output wire            io_inst_lanes_3_valid_o,  // 输出 指令 lanes 有效
  output wire [31:0]     io_inst_lanes_3_bits_addr_o,  // 输出 指令 lanes 位域 地址
  output wire [31:0]     io_inst_lanes_3_bits_inst_o,  // 输出 指令 lanes 位域 指令
  output wire            io_inst_lanes_3_bits_brchFwd_o,  // 输出 指令 lanes 位域
  input  wire            io_branch_0_valid_i,  // 输入 有效
  input  wire [31:0]     io_branch_0_bits_i,  // 输入 位域
  input  wire            io_branch_1_valid_i,  // 输入 有效
  input  wire [31:0]     io_branch_1_bits_i,  // 输入 位域
  input  wire            io_branch_2_valid_i,  // 输入 有效
  input  wire [31:0]     io_branch_2_bits_i,  // 输入 位域
  input  wire            io_branch_3_valid_i,  // 输入 有效
  input  wire [31:0]     io_branch_3_bits_i,  // 输入 位域
  input  wire            io_iflush_valid_i,  // 输入 有效
  input  wire [31:0]     io_iflush_pcNext_i,  // 输入 iflush_pcNext
  output wire [31:0]     io_pc_o,  // 输出 程序计数
  output wire            io_fault_valid_o,  // 输出 fault 有效
  output wire [31:0]     io_fault_bits_o  // 输出 fault 位域
);

  // ① 外部重定向。指令刷新优先于调试 PC，多条分支同时有效时选择最老的一条。
  wire restart = io_iflush_valid_i || io_debug_pc_valid_i;
  wire [31:0] restart_pc = io_iflush_valid_i ? io_iflush_pcNext_i :
                           io_debug_pc_valid_i ? io_debug_pc_bits_i : 0;
  wire branch = io_branch_0_valid_i || io_branch_1_valid_i ||
                io_branch_2_valid_i || io_branch_3_valid_i;
  wire [31:0] branch_pc = io_branch_0_valid_i ? io_branch_0_bits_i :
                          io_branch_1_valid_i ? io_branch_1_bits_i :
                          io_branch_2_valid_i ? io_branch_2_bits_i :
                          io_branch_3_valid_i ? io_branch_3_bits_i : 0;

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
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_fetchFault_valid_o        (io_fault_valid_o),
    .io_fetchFault_bits_o         (io_fault_bits_o),
    .io_csr_value_0_i             (io_csr_value_0_i),
    .io_iflush_valid_i            (restart),
    .io_iflush_bits_i             (restart_pc),
    .io_branch_valid_i            (branch),
    .io_branch_bits_i             (branch_pc),
    .io_fetchData_ready_o         (returned_ready),
    .io_fetchData_valid_i         (returned_valid),
    .io_fetchData_bits_addr_i     (returned_bits_addr),
    .io_fetchData_bits_inst_0_i   (returned_bits_inst_0),
    .io_fetchData_bits_inst_1_i   (returned_bits_inst_1),
    .io_fetchData_bits_inst_2_i   (returned_bits_inst_2),
    .io_fetchData_bits_inst_3_i   (returned_bits_inst_3),
    .io_fetchData_bits_fault_i    (returned_bits_fault),
    .io_fetchAddr_ready_i         (request_ready),
    .io_fetchAddr_valid_o         (request_valid),
    .io_fetchAddr_bits_o          (request_bits),
    .io_flushTx_o                 (cancel),
    .io_bufferRequest_nReady_i    (feed_nReady),
    .io_bufferRequest_nValid_o    (feed_nValid),
    .io_bufferRequest_bits_0_addr_o (feed_bits_0_addr),
    .io_bufferRequest_bits_0_inst_o (feed_bits_0_inst),
    .io_bufferRequest_bits_0_brchFwd_o (feed_bits_0_brchFwd),
    .io_bufferRequest_bits_1_addr_o (feed_bits_1_addr),
    .io_bufferRequest_bits_1_inst_o (feed_bits_1_inst),
    .io_bufferRequest_bits_1_brchFwd_o (feed_bits_1_brchFwd),
    .io_bufferRequest_bits_2_addr_o (feed_bits_2_addr),
    .io_bufferRequest_bits_2_inst_o (feed_bits_2_inst),
    .io_bufferRequest_bits_2_brchFwd_o (feed_bits_2_brchFwd),
    .io_bufferRequest_bits_3_addr_o (feed_bits_3_addr),
    .io_bufferRequest_bits_3_inst_o (feed_bits_3_inst),
    .io_bufferRequest_bits_3_brchFwd_o (feed_bits_3_brchFwd)
  );

  // ④ 访问总线并把乱序响应排回原顺序。
  Fetcher fetcher (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_ctrl_ready_o              (request_ready),
    .io_ctrl_valid_i              (request_valid),
    .io_ctrl_bits_i               (request_bits),
    .io_flushTx_i                 (cancel),
    .io_fetch_ready_i             (returned_ready),
    .io_fetch_valid_o             (returned_valid),
    .io_fetch_bits_addr_o         (returned_bits_addr),
    .io_fetch_bits_inst_0_o       (returned_bits_inst_0),
    .io_fetch_bits_inst_1_o       (returned_bits_inst_1),
    .io_fetch_bits_inst_2_o       (returned_bits_inst_2),
    .io_fetch_bits_inst_3_o       (returned_bits_inst_3),
    .io_fetch_bits_fault_o        (returned_bits_fault),
    .io_tlul_a_ready_i            (io_tlul_a_ready_i),
    .io_tlul_a_valid_o            (io_tlul_a_valid_o),
    .io_tlul_a_bits_source_o      (io_tlul_a_bits_source_o),
    .io_tlul_a_bits_address_o     (io_tlul_a_bits_address_o),
    .io_tlul_d_valid_i            (io_tlul_d_valid_i),
    .io_tlul_d_bits_source_i      (io_tlul_d_bits_source_i),
    .io_tlul_d_bits_data_i        (io_tlul_d_bits_data_i),
    .io_tlul_d_bits_error_i       (io_tlul_d_bits_error_i)
  );

  // ⑤ 只在外部重定向时清窗口，预测跳转保留已入队指令。
  InstructionBuffer instructionBuffer (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_feedIn_nReady_o           (feed_nReady),
    .io_feedIn_nValid_i           (feed_nValid),
    .io_feedIn_bits_0_addr_i      (feed_bits_0_addr),
    .io_feedIn_bits_0_inst_i      (feed_bits_0_inst),
    .io_feedIn_bits_0_brchFwd_i   (feed_bits_0_brchFwd),
    .io_feedIn_bits_1_addr_i      (feed_bits_1_addr),
    .io_feedIn_bits_1_inst_i      (feed_bits_1_inst),
    .io_feedIn_bits_1_brchFwd_i   (feed_bits_1_brchFwd),
    .io_feedIn_bits_2_addr_i      (feed_bits_2_addr),
    .io_feedIn_bits_2_inst_i      (feed_bits_2_inst),
    .io_feedIn_bits_2_brchFwd_i   (feed_bits_2_brchFwd),
    .io_feedIn_bits_3_addr_i      (feed_bits_3_addr),
    .io_feedIn_bits_3_inst_i      (feed_bits_3_inst),
    .io_feedIn_bits_3_brchFwd_i   (feed_bits_3_brchFwd),
    .io_out_0_ready_i             (io_inst_lanes_0_ready_i),
    .io_out_0_valid_o             (io_inst_lanes_0_valid_o),
    .io_out_0_bits_addr_o         (io_inst_lanes_0_bits_addr_o),
    .io_out_0_bits_inst_o         (io_inst_lanes_0_bits_inst_o),
    .io_out_0_bits_brchFwd_o      (io_inst_lanes_0_bits_brchFwd_o),
    .io_out_1_ready_i             (io_inst_lanes_1_ready_i),
    .io_out_1_valid_o             (io_inst_lanes_1_valid_o),
    .io_out_1_bits_addr_o         (io_inst_lanes_1_bits_addr_o),
    .io_out_1_bits_inst_o         (io_inst_lanes_1_bits_inst_o),
    .io_out_1_bits_brchFwd_o      (io_inst_lanes_1_bits_brchFwd_o),
    .io_out_2_ready_i             (io_inst_lanes_2_ready_i),
    .io_out_2_valid_o             (io_inst_lanes_2_valid_o),
    .io_out_2_bits_addr_o         (io_inst_lanes_2_bits_addr_o),
    .io_out_2_bits_inst_o         (io_inst_lanes_2_bits_inst_o),
    .io_out_2_bits_brchFwd_o      (io_inst_lanes_2_bits_brchFwd_o),
    .io_out_3_ready_i             (io_inst_lanes_3_ready_i),
    .io_out_3_valid_o             (io_inst_lanes_3_valid_o),
    .io_out_3_bits_addr_o         (io_inst_lanes_3_bits_addr_o),
    .io_out_3_bits_inst_o         (io_inst_lanes_3_bits_inst_o),
    .io_out_3_bits_brchFwd_o      (io_inst_lanes_3_bits_brchFwd_o),
    .io_flush_i                   (restart || branch),
    .io_nEnqueued_o               (),
    .io_nSpace_o                  ()
  );

  // 记录最老可见指令的 PC，空窗口保持上一次值。
  reg [31:0] pc;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) pc <= 0;
    else if (io_inst_lanes_0_valid_o) pc <= io_inst_lanes_0_bits_addr_o;
  end

  assign io_pc_o = pc;
endmodule
