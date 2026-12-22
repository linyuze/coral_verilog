// Coral M4 · FetchControl
// 原始实现  hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala
// 取指返回 → 按 PC 对齐 → 四路预译码 → 截至第一次预测跳转 → 指令缓冲。
// 另一条路径维护请求地址。分支纠错优先于预测，已送出的请求必须保持到握手。
module FetchControl (
  input  wire            clock,
  input  wire            reset,
  output wire            io_fetchFault_valid,
  output wire [31:0]     io_fetchFault_bits,
  input  wire [31:0]     io_csr_value_0,
  input  wire            io_iflush_valid,
  input  wire [31:0]     io_iflush_bits,
  input  wire            io_branch_valid,
  input  wire [31:0]     io_branch_bits,

  // fetchData
  output wire            io_fetchData_ready,
  input  wire            io_fetchData_valid,
  input  wire [31:0]     io_fetchData_bits_addr,
  input  wire [31:0]     io_fetchData_bits_inst_0,
  input  wire [31:0]     io_fetchData_bits_inst_1,
  input  wire [31:0]     io_fetchData_bits_inst_2,
  input  wire [31:0]     io_fetchData_bits_inst_3,
  input  wire            io_fetchData_bits_fault,

  // fetchAddr
  input  wire            io_fetchAddr_ready,
  output wire            io_fetchAddr_valid,
  output wire [31:0]     io_fetchAddr_bits,
  output wire            io_flushTx,
  input  wire [2:0]      io_bufferRequest_nReady,
  output wire [2:0]      io_bufferRequest_nValid,

  // bufferRequest
  output wire [31:0]     io_bufferRequest_bits_0_addr,
  output wire [31:0]     io_bufferRequest_bits_0_inst,
  output wire            io_bufferRequest_bits_0_brchFwd,
  output wire [31:0]     io_bufferRequest_bits_1_addr,
  output wire [31:0]     io_bufferRequest_bits_1_inst,
  output wire            io_bufferRequest_bits_1_brchFwd,
  output wire [31:0]     io_bufferRequest_bits_2_addr,
  output wire [31:0]     io_bufferRequest_bits_2_inst,
  output wire            io_bufferRequest_bits_2_brchFwd,
  output wire [31:0]     io_bufferRequest_bits_3_addr,
  output wire [31:0]     io_bufferRequest_bits_3_inst,
  output wire            io_bufferRequest_bits_3_brchFwd
);

  // ① 将目标字移到最低位，跨出这一行的位置补零。
  wire [1:0] offset = io_fetchData_bits_addr[3:2];
  wire [127:0] line = {io_fetchData_bits_inst_3, io_fetchData_bits_inst_2,
                       io_fetchData_bits_inst_1, io_fetchData_bits_inst_0};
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
      assign address[i] = io_fetchData_bits_addr + i*4;
      assign target[i] = address[i] + (jal ? j_imm : b_imm);
    end
  endgenerate

  // 跳转指令本身保留，位于它之后的指令不入队。
  wire [2:0] count = jump[0] ? 1 : jump[1] ? 2 : jump[2] ? 3 : available;
  wire [31:0] predicted_pc = jump[0] ? target[0] : jump[1] ? target[1] :
                             jump[2] ? target[2] : target[3];

  assign io_bufferRequest_bits_0_inst = aligned[31:0];
  assign io_bufferRequest_bits_0_addr = address[0];
  assign io_bufferRequest_bits_0_brchFwd = jump[0];

  assign io_bufferRequest_bits_1_inst = aligned[63:32];
  assign io_bufferRequest_bits_1_addr = address[1];
  assign io_bufferRequest_bits_1_brchFwd = jump[1];

  assign io_bufferRequest_bits_2_inst = aligned[95:64];
  assign io_bufferRequest_bits_2_addr = address[2];
  assign io_bufferRequest_bits_2_brchFwd = jump[2];

  assign io_bufferRequest_bits_3_inst = aligned[127:96];
  assign io_bufferRequest_bits_3_addr = address[3];
  assign io_bufferRequest_bits_3_brchFwd = jump[3];

  // ③ 异常持续到分支重定向。故障返回可以立即消费，但不能入队。
  reg faulted, redirect_pending, jump_pending;
  wire redirect = io_iflush_valid || io_branch_valid;
  wire cancel = redirect || redirect_pending;
  assign io_fetchFault_valid = !io_branch_valid &&
      (faulted || (io_fetchData_valid && io_fetchData_bits_fault));
  assign io_fetchFault_bits = io_fetchData_bits_addr;
  assign io_fetchData_ready = io_bufferRequest_nReady >= count || io_fetchFault_valid;
  wire push = io_fetchData_ready && io_fetchData_valid && !io_fetchFault_valid && !cancel;
  wire predict_jump = push && |jump;
  assign io_bufferRequest_nValid = push ? count : 0;
  assign io_flushTx = cancel || jump_pending || predict_jump;

  // ④ 首拍从 CSR 取启动地址。当前 PC 已经发过才推进到下一行。
  reg initialized, sent, stalled;
  reg [31:0] pc, held_address;
  wire launch = initialized && !redirect && !stalled && !io_fetchFault_valid;
  wire [31:0] next_line = {pc[31:4] + 28'd1, 4'b0};
  wire [31:0] next_pc =
      !initialized ? {io_csr_value_0[31:2], 2'b0} :
      io_iflush_valid ? io_iflush_bits :
      io_branch_valid ? io_branch_bits :
      predict_jump ? predicted_pc :
      launch && sent ? next_line : pc;

  always @(posedge clock or posedge reset) begin
    if (reset) initialized <= 0;
    else initialized <= 1'b1;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) pc <= 0;
    else pc <= next_pc;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) sent <= 0;
    else sent <= launch || (sent && !redirect && !predict_jump);
  end


  // ⑤ 已经发起但未握手时锁住地址。重定向期间由 flushTx 作废旧应答。
  assign io_fetchAddr_valid = stalled || launch;
  assign io_fetchAddr_bits = stalled ? held_address : launch ? next_pc : 0;
  always @(posedge clock or posedge reset) begin
    if (reset) stalled <= 0;
    else stalled <= io_fetchAddr_valid && !io_fetchAddr_ready;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) held_address <= 0;
    else held_address <= io_fetchAddr_ready ? 0 : io_fetchAddr_bits;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) faulted <= 0;
    else faulted <= io_fetchFault_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) redirect_pending <= 0;
    else redirect_pending <= cancel && !launch;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) jump_pending <= 0;
    else jump_pending <= (jump_pending || predict_jump) && !launch;
  end
endmodule
