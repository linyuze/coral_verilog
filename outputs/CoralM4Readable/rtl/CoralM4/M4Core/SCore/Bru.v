// Coral M4 · Bru
// 原始实现  hdl/chisel/src/coralnpu/scalar/Bru.scala
// 分支执行 · 请求与预测 → 锁存目标 → 比较 → 纠正取指，同时返回链接地址。主通道还处理陷阱和中断。
module Bru (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // req
  input  wire            io_req_valid_i,  // 输入 请求 有效
  input  wire            io_req_bits_fwd_i,  // 输入 请求 位域 fwd
  input  wire [3:0]      io_req_bits_op_i,  // 输入 请求 位域 操作码
  input  wire [31:0]     io_req_bits_pc_i,  // 输入 请求 位域 程序计数
  input  wire [31:0]     io_req_bits_target_i,  // 输入 请求 位域
  input  wire [4:0]      io_req_bits_link_i,  // 输入 请求 位域 link
  output wire            io_csr_in_mode_valid_o,  // 输出 控制状态寄存器 in 模式 有效
  output wire            io_csr_in_mcause_valid_o,  // 输出 控制状态寄存器 in 有效
  output wire [31:0]     io_csr_in_mcause_bits_o,  // 输出 控制状态寄存器 in 位域
  output wire            io_csr_in_mepc_valid_o,  // 输出 控制状态寄存器 in mepc 有效
  output wire [31:0]     io_csr_in_mepc_bits_o,  // 输出 控制状态寄存器 in mepc 位域
  output wire            io_csr_in_mtval_valid_o,  // 输出 控制状态寄存器 in mtval 有效
  output wire [31:0]     io_csr_in_mtval_bits_o,  // 输出 控制状态寄存器 in mtval 位域
  output wire            io_csr_in_halt_o,  // 输出 控制状态寄存器 in halt
  output wire            io_csr_in_fault_o,  // 输出 控制状态寄存器 in fault
  output wire            io_csr_in_wfi_o,  // 输出 控制状态寄存器 in wfi
  input  wire [31:0]     io_csr_out_mepc_i,  // 输入 控制状态寄存器 out mepc
  input  wire [31:0]     io_csr_out_mtvec_i,  // 输入 控制状态寄存器 out mtvec
  input  wire            io_csr_out_interrupt_i,  // 输入 控制状态寄存器 out 中断
  input  wire [31:0]     io_csr_out_interrupt_cause_i,  // 输入 控制状态寄存器 out 中断 cause
  input  wire            io_rs1_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs1_data_i,  // 输入 rs 数据
  input  wire            io_rs2_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs2_data_i,  // 输入 rs 数据

  // rd
  output wire            io_rd_valid_o,  // 输出 读 有效
  output wire [4:0]      io_rd_bits_addr_o,  // 输出 读 位域 地址
  output wire [31:0]     io_rd_bits_data_o,  // 输出 读 位域 数据
  output wire            io_taken_valid_o,  // 输出 taken 有效
  output wire [31:0]     io_taken_bits_o,  // 输出 taken 位域
  output wire            io_actually_taken_o,  // 输出 taken
  output wire [31:0]     io_real_target_o,  // 输出 real
  input  wire [31:0]     io_target_data_i,  // 输入 数据
  output wire            io_interlock_o,  // 输出 interlock

  // bxx_fault
  output wire            io_bxx_fault_valid_o,  // 输出 bxx fault 有效
  output wire [31:0]     io_bxx_fault_bits_mepc_o,  // 输出 bxx fault 位域 mepc
  output wire [31:0]     io_bxx_fault_bits_mtval_o,  // 输出 bxx fault 位域 mtval

  // fault_manager
  input  wire            io_fault_manager_valid_i,  // 输入 fault 有效
  input  wire [31:0]     io_fault_manager_bits_mepc_i,  // 输入 fault 位域 mepc
  input  wire [31:0]     io_fault_manager_bits_mtval_i,  // 输入 fault 位域 mtval
  input  wire [31:0]     io_fault_manager_bits_mcause_i  // 输入 fault 位域
);

  localparam [3:0] JAL     = 4'd0;
  localparam [3:0] JALR    = 4'd1;
  localparam [3:0] BEQ     = 4'd2;
  localparam [3:0] BNE     = 4'd3;
  localparam [3:0] BLT     = 4'd4;
  localparam [3:0] BGE     = 4'd5;
  localparam [3:0] BLTU    = 4'd6;
  localparam [3:0] BGEU    = 4'd7;
  localparam [3:0] EBREAK  = 4'd8;
  localparam [3:0] ECALL   = 4'd9;
  localparam [3:0] MPAUSE  = 4'd10;
  localparam [3:0] MRET    = 4'd11;
  localparam [3:0] WFI     = 4'd12;
  localparam [3:0] FAULT   = 4'd13;

  // ① 预测已经跳转时，纠错地址应回到顺序 PC。JALR 的最低位强制清零。
  wire [31:0] fallthrough = io_req_bits_pc_i + 4;
  wire [31:0] indirect = {io_target_data_i[31:1], 1'b0};

  wire [31:0] trap_vector = {io_csr_out_mtvec_i[31:2], 2'b0};
  wire issue = io_req_valid_i || io_fault_manager_valid_i;
  wire [31:0] next_target =
      io_fault_manager_valid_i   ? trap_vector :
      io_req_bits_fwd_i          ? fallthrough :
      io_req_bits_op_i == JALR   ? indirect :
      io_req_bits_op_i == ECALL  ? trap_vector :
      io_req_bits_op_i == MRET   ? io_csr_out_mepc_i :
      io_req_bits_op_i == WFI    ? fallthrough : io_req_bits_target_i;
  reg [31:0] pc, original_target;

  // ② 保存控制信息。仅 JAL/JALR 且目的寄存器非 x0 时写回链接地址。
  reg valid, predicted, link;
  reg [3:0] op;
  reg [4:0] rd;
  reg [31:0] target, link_pc;
  wire jump = io_req_bits_op_i == JAL || io_req_bits_op_i == JALR;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) valid <= 0;
    else valid <= issue;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) predicted <= 0;
    else if (issue) predicted <= io_req_valid_i && io_req_bits_fwd_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) op <= 0;
    else if (issue) op <= io_fault_manager_valid_i ? FAULT : io_req_bits_op_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) target <= 0;
    else if (issue) target <= next_target;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) link <= 0;
    else if (issue) link <= io_req_valid_i && jump && io_req_bits_link_i != 0;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) rd <= 0;
    else if (issue) rd <= io_req_bits_link_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) link_pc <= 0;
    else if (issue) link_pc <= fallthrough;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) pc <= 0;
    else if (issue) pc <= io_req_bits_pc_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) original_target <= 0;
    else if (issue) original_target <= io_req_bits_target_i;
  end


  // ③ 比较操作数。预测正确时无需通知取指端，即便分支实际发生。
  reg taken;
  always @* begin
    case (op)
      JAL, JALR: taken = 1'b1;
      BEQ:  taken = io_rs1_data_i == io_rs2_data_i;
      BNE:  taken = io_rs1_data_i != io_rs2_data_i;
      BLT:  taken = $signed(io_rs1_data_i) <  $signed(io_rs2_data_i);
      BGE:  taken = $signed(io_rs1_data_i) >= $signed(io_rs2_data_i);
      BLTU: taken = io_rs1_data_i <  io_rs2_data_i;
      BGEU: taken = io_rs1_data_i >= io_rs2_data_i;
      default: taken = 1'b0;
    endcase
  end
  wire correction = op <= BGEU && taken != predicted;
  assign io_rd_valid_o = valid && link;
  assign io_rd_bits_addr_o = rd;
  assign io_rd_bits_data_o = link_pc;

  // ④ 主通道独有的异常和系统指令。中断优先于条件分支对齐检查。
  wire irq = valid && io_csr_out_interrupt_i && op != FAULT &&
             op != EBREAK && op != MRET && op != ECALL;
  wire misaligned = valid && !io_csr_out_interrupt_i && op >= BEQ &&
                    op <= BGEU && taken && |original_target[1:0];
  wire system_jump = op == ECALL || op == MRET || op == WFI || op == FAULT;
  wire usage = valid && op == EBREAK;
  wire trap = irq || misaligned;
  assign io_taken_valid_o = valid && (correction || trap || system_jump);
  assign io_taken_bits_o = trap ? trap_vector : target;
  assign io_actually_taken_o = valid && (taken || system_jump || (op > BGEU && irq));
  assign io_real_target_o = predicted ? (op == JALR ? indirect : original_target) : target;
  assign io_interlock_o = valid && (misaligned || op == FAULT || (op >= EBREAK && op <= MRET));
  assign io_bxx_fault_valid_o = misaligned;
  assign io_bxx_fault_bits_mepc_o = pc;
  assign io_bxx_fault_bits_mtval_o = original_target;

  // ⑤ 异常管理器可在本拍直接写 CSR，优先级高于流水中的指令。
  assign io_csr_in_mode_valid_o = valid && op == MRET;
  assign io_csr_in_mepc_valid_o = io_fault_manager_valid_i || trap || (valid && op == ECALL);
  assign io_csr_in_mepc_bits_o = io_fault_manager_valid_i ? io_fault_manager_bits_mepc_i : pc;
  assign io_csr_in_mcause_valid_o = io_csr_in_mepc_valid_o || usage;
  assign io_csr_in_mcause_bits_o =
      io_fault_manager_valid_i ? io_fault_manager_bits_mcause_i :
      op == ECALL ? 32'd11 :
      misaligned ? 0 :
      usage ? 32'd25 :
      irq ? io_csr_out_interrupt_cause_i : 0;
  assign io_csr_in_mtval_valid_o = io_csr_in_mcause_valid_o;
  assign io_csr_in_mtval_bits_o = io_fault_manager_valid_i ? io_fault_manager_bits_mtval_i :
                                misaligned ? original_target : 0;
  assign io_csr_in_halt_o = (valid && op == MPAUSE) || usage;
  assign io_csr_in_fault_o = usage;
  assign io_csr_in_wfi_o = valid && op == WFI;
endmodule
