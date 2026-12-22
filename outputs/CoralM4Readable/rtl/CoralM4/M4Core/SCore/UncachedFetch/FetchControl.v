// Coral M4 · FetchControl
// 原始实现  hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala
// 取指返回 → 按 PC 对齐 → 四路预译码 → 截至第一次预测跳转 → 指令缓冲。
// 另一条路径维护请求地址。分支纠错优先于预测，已送出的请求必须保持到握手。
module FetchControl (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位
  output wire            io_fetchFault_valid_o,  // 输出 有效
  output wire [31:0]     io_fetchFault_bits_o,  // 输出 位域
  input  wire [31:0]     io_csr_value_0_i,  // 输入 控制状态寄存器 value
  input  wire            io_iflush_valid_i,  // 输入 有效
  input  wire [31:0]     io_iflush_bits_i,  // 输入 位域
  input  wire            io_branch_valid_i,  // 输入 有效
  input  wire [31:0]     io_branch_bits_i,  // 输入 位域

  // fetchData
  output wire            io_fetchData_ready_o,  // 输出 就绪
  input  wire            io_fetchData_valid_i,  // 输入 有效
  input  wire [31:0]     io_fetchData_bits_addr_i,  // 输入 位域 地址
  input  wire [31:0]     io_fetchData_bits_inst_0_i,  // 输入 位域 指令
  input  wire [31:0]     io_fetchData_bits_inst_1_i,  // 输入 位域 指令
  input  wire [31:0]     io_fetchData_bits_inst_2_i,  // 输入 位域 指令
  input  wire [31:0]     io_fetchData_bits_inst_3_i,  // 输入 位域 指令
  input  wire            io_fetchData_bits_fault_i,  // 输入 位域 fault

  // fetchAddr
  input  wire            io_fetchAddr_ready_i,  // 输入 就绪
  output wire            io_fetchAddr_valid_o,  // 输出 有效
  output wire [31:0]     io_fetchAddr_bits_o,  // 输出 位域
  output wire            io_flushTx_o,  // 输出 flushTx
  input  wire [2:0]      io_bufferRequest_nReady_i,  // 输入 bufferRequest_nReady
  output wire [2:0]      io_bufferRequest_nValid_o,  // 输出 bufferRequest_nValid

  // bufferRequest
  output wire [31:0]     io_bufferRequest_bits_0_addr_o,  // 输出 位域 地址
  output wire [31:0]     io_bufferRequest_bits_0_inst_o,  // 输出 位域 指令
  output wire            io_bufferRequest_bits_0_brchFwd_o,  // 输出 位域
  output wire [31:0]     io_bufferRequest_bits_1_addr_o,  // 输出 位域 地址
  output wire [31:0]     io_bufferRequest_bits_1_inst_o,  // 输出 位域 指令
  output wire            io_bufferRequest_bits_1_brchFwd_o,  // 输出 位域
  output wire [31:0]     io_bufferRequest_bits_2_addr_o,  // 输出 位域 地址
  output wire [31:0]     io_bufferRequest_bits_2_inst_o,  // 输出 位域 指令
  output wire            io_bufferRequest_bits_2_brchFwd_o,  // 输出 位域
  output wire [31:0]     io_bufferRequest_bits_3_addr_o,  // 输出 位域 地址
  output wire [31:0]     io_bufferRequest_bits_3_inst_o,  // 输出 位域 指令
  output wire            io_bufferRequest_bits_3_brchFwd_o  // 输出 位域
);

  // ① 将目标字移到最低位，跨出这一行的位置补零。
  wire [1:0] offset = io_fetchData_bits_addr_i[3:2];
  wire [127:0] line = {io_fetchData_bits_inst_3_i, io_fetchData_bits_inst_2_i,
                       io_fetchData_bits_inst_1_i, io_fetchData_bits_inst_0_i};
  wire [127:0] aligned = line >> {offset, 5'b0};
  wire [2:0] available = 3'd4 - offset;

  // ② 静态预测 JAL 和向后条件分支。B 型保留的 funct3 不参与预测。
  wire [3:0] jump;
  wire [31:0] address [0:3];
  wire [31:0] target [0:3];
  genvar i;
  generate
    for (i=0; i<4; i=i+1) begin : predict
      wire [31:0] inst = aligned[i*32 +: 32];
      wire jal = inst[6:0] == 7'b1101111;
      wire backward = inst[6:0] == 7'b1100011 && inst[31] && inst[14:13] != 1;
      wire [31:0] j_imm = {{12{inst[31]}}, inst[19:12], inst[20], inst[30:21], 1'b0};
      wire [31:0] b_imm = {{20{inst[31]}}, inst[7], inst[30:25], inst[11:8], 1'b0};
      assign jump[i] = i < available && (jal || backward);
      assign address[i] = io_fetchData_bits_addr_i + i*4;
      assign target[i] = address[i] + (jal ? j_imm : b_imm);
    end
  endgenerate

  // 跳转指令本身保留，位于它之后的指令不入队。
  wire [2:0] count = jump[0] ? 1 : jump[1] ? 2 : jump[2] ? 3 : available;
  wire [31:0] predicted_pc = jump[0] ? target[0] : jump[1] ? target[1] :
                             jump[2] ? target[2] : target[3];

  assign io_bufferRequest_bits_0_inst_o = aligned[31:0];
  assign io_bufferRequest_bits_0_addr_o = address[0];
  assign io_bufferRequest_bits_0_brchFwd_o = jump[0];

  assign io_bufferRequest_bits_1_inst_o = aligned[63:32];
  assign io_bufferRequest_bits_1_addr_o = address[1];
  assign io_bufferRequest_bits_1_brchFwd_o = jump[1];

  assign io_bufferRequest_bits_2_inst_o = aligned[95:64];
  assign io_bufferRequest_bits_2_addr_o = address[2];
  assign io_bufferRequest_bits_2_brchFwd_o = jump[2];

  assign io_bufferRequest_bits_3_inst_o = aligned[127:96];
  assign io_bufferRequest_bits_3_addr_o = address[3];
  assign io_bufferRequest_bits_3_brchFwd_o = jump[3];

  // ③ 异常持续到分支重定向。故障返回可以立即消费，但不能入队。
  reg faulted, redirect_pending, jump_pending;
  wire redirect = io_iflush_valid_i || io_branch_valid_i;
  wire cancel = redirect || redirect_pending;
  assign io_fetchFault_valid_o = !io_branch_valid_i &&
      (faulted || (io_fetchData_valid_i && io_fetchData_bits_fault_i));
  assign io_fetchFault_bits_o = io_fetchData_bits_addr_i;
  assign io_fetchData_ready_o = io_bufferRequest_nReady_i >= count || io_fetchFault_valid_o;
  wire push = io_fetchData_ready_o && io_fetchData_valid_i && !io_fetchFault_valid_o && !cancel;
  wire predict_jump = push && |jump;
  assign io_bufferRequest_nValid_o = push ? count : 0;
  assign io_flushTx_o = cancel || jump_pending || predict_jump;

  // ④ 首拍从 CSR 取启动地址。当前 PC 已经发过才推进到下一行。
  reg initialized, sent, stalled;
  reg [31:0] pc, held_address;
  wire launch = initialized && !redirect && !stalled && !io_fetchFault_valid_o;
  wire [31:0] next_line = {pc[31:4] + 28'd1, 4'b0};
  wire [31:0] next_pc =
      !initialized ? {io_csr_value_0_i[31:2], 2'b0} :
      io_iflush_valid_i ? io_iflush_bits_i :
      io_branch_valid_i ? io_branch_bits_i :
      predict_jump ? predicted_pc :
      launch && sent ? next_line : pc;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) initialized <= 0;
    else initialized <= 1'b1;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) pc <= 0;
    else pc <= next_pc;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) sent <= 0;
    else sent <= launch || (sent && !redirect && !predict_jump);
  end


  // ⑤ 已经发起但未握手时锁住地址。重定向期间由 flushTx 作废旧应答。
  assign io_fetchAddr_valid_o = stalled || launch;
  assign io_fetchAddr_bits_o = stalled ? held_address : launch ? next_pc : 0;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) stalled <= 0;
    else stalled <= io_fetchAddr_valid_o && !io_fetchAddr_ready_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) held_address <= 0;
    else held_address <= io_fetchAddr_ready_i ? 0 : io_fetchAddr_bits_o;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) faulted <= 0;
    else faulted <= io_fetchFault_valid_o;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) redirect_pending <= 0;
    else redirect_pending <= cancel && !launch;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) jump_pending <= 0;
    else jump_pending <= (jump_pending || predict_jump) && !launch;
  end
endmodule
