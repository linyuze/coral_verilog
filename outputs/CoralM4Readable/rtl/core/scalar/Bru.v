// Coral M4 · Bru
// 原始实现  hdl/chisel/src/coralnpu/scalar/Bru.scala
// 分支执行 · 请求与预测 → 锁存目标 → 比较 → 纠正取指，同时返回链接地址。主通道还处理陷阱和中断。
module Bru (
  input  wire            clock,
  input  wire            reset,

  // req
  input  wire            io_req_valid,
  input  wire            io_req_bits_fwd,
  input  wire [3:0]      io_req_bits_op,
  input  wire [31:0]     io_req_bits_pc,
  input  wire [31:0]     io_req_bits_target,
  input  wire [4:0]      io_req_bits_link,
  output wire            io_csr_in_mode_valid,
  output wire            io_csr_in_mcause_valid,
  output wire [31:0]     io_csr_in_mcause_bits,
  output wire            io_csr_in_mepc_valid,
  output wire [31:0]     io_csr_in_mepc_bits,
  output wire            io_csr_in_mtval_valid,
  output wire [31:0]     io_csr_in_mtval_bits,
  output wire            io_csr_in_halt,
  output wire            io_csr_in_fault,
  output wire            io_csr_in_wfi,
  input  wire [31:0]     io_csr_out_mepc,
  input  wire [31:0]     io_csr_out_mtvec,
  input  wire            io_csr_out_interrupt,
  input  wire [31:0]     io_csr_out_interrupt_cause,
  input  wire            io_rs1_valid,
  input  wire [31:0]     io_rs1_data,
  input  wire            io_rs2_valid,
  input  wire [31:0]     io_rs2_data,

  // rd
  output wire            io_rd_valid,
  output wire [4:0]      io_rd_bits_addr,
  output wire [31:0]     io_rd_bits_data,
  output wire            io_taken_valid,
  output wire [31:0]     io_taken_bits,
  output wire            io_actually_taken,
  output wire [31:0]     io_real_target,
  input  wire [31:0]     io_target_data,
  output wire            io_interlock,

  // bxx_fault
  output wire            io_bxx_fault_valid,
  output wire [31:0]     io_bxx_fault_bits_mepc,
  output wire [31:0]     io_bxx_fault_bits_mtval,

  // fault_manager
  input  wire            io_fault_manager_valid,
  input  wire [31:0]     io_fault_manager_bits_mepc,
  input  wire [31:0]     io_fault_manager_bits_mtval,
  input  wire [31:0]     io_fault_manager_bits_mcause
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
  wire [31:0] fallthrough = io_req_bits_pc + 4;
  wire [31:0] indirect = {io_target_data[31:1], 1'b0};

  wire [31:0] trap_vector = {io_csr_out_mtvec[31:2], 2'b0};
  wire issue = io_req_valid || io_fault_manager_valid;
  wire [31:0] next_target =
      io_fault_manager_valid   ? trap_vector :
      io_req_bits_fwd          ? fallthrough :
      io_req_bits_op == JALR   ? indirect :
      io_req_bits_op == ECALL  ? trap_vector :
      io_req_bits_op == MRET   ? io_csr_out_mepc :
      io_req_bits_op == WFI    ? fallthrough : io_req_bits_target;
  reg [31:0] pc, original_target;

  // ② 保存控制信息。仅 JAL/JALR 且目的寄存器非 x0 时写回链接地址。
  reg valid, predicted, link;
  reg [3:0] op;
  reg [4:0] rd;
  reg [31:0] target, link_pc;
  wire jump = io_req_bits_op == JAL || io_req_bits_op == JALR;

  always @(posedge clock or posedge reset) begin
    if (reset) valid <= 0;
    else valid <= issue;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) predicted <= 0;
    else if (issue) predicted <= io_req_valid && io_req_bits_fwd;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) op <= 0;
    else if (issue) op <= io_fault_manager_valid ? FAULT : io_req_bits_op;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) target <= 0;
    else if (issue) target <= next_target;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) link <= 0;
    else if (issue) link <= io_req_valid && jump && io_req_bits_link != 0;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) rd <= 0;
    else if (issue) rd <= io_req_bits_link;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) link_pc <= 0;
    else if (issue) link_pc <= fallthrough;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) pc <= 0;
    else if (issue) pc <= io_req_bits_pc;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) original_target <= 0;
    else if (issue) original_target <= io_req_bits_target;
  end


  // ③ 比较操作数。预测正确时无需通知取指端，即便分支实际发生。
  reg taken;
  always @* begin
    case (op)
      JAL, JALR: taken = 1'b1;
      BEQ:  taken = io_rs1_data == io_rs2_data;
      BNE:  taken = io_rs1_data != io_rs2_data;
      BLT:  taken = $signed(io_rs1_data) <  $signed(io_rs2_data);
      BGE:  taken = $signed(io_rs1_data) >= $signed(io_rs2_data);
      BLTU: taken = io_rs1_data <  io_rs2_data;
      BGEU: taken = io_rs1_data >= io_rs2_data;
      default: taken = 1'b0;
    endcase
  end
  wire correction = op <= BGEU && taken != predicted;
  assign io_rd_valid = valid && link;
  assign io_rd_bits_addr = rd;
  assign io_rd_bits_data = link_pc;

  // ④ 主通道独有的异常和系统指令。中断优先于条件分支对齐检查。
  wire irq = valid && io_csr_out_interrupt && op != FAULT &&
             op != EBREAK && op != MRET && op != ECALL;
  wire misaligned = valid && !io_csr_out_interrupt && op >= BEQ &&
                    op <= BGEU && taken && |original_target[1:0];
  wire system_jump = op == ECALL || op == MRET || op == WFI || op == FAULT;
  wire usage = valid && op == EBREAK;
  wire trap = irq || misaligned;
  assign io_taken_valid = valid && (correction || trap || system_jump);
  assign io_taken_bits = trap ? trap_vector : target;
  assign io_actually_taken = valid && (taken || system_jump || (op > BGEU && irq));
  assign io_real_target = predicted ? (op == JALR ? indirect : original_target) : target;
  assign io_interlock = valid && (misaligned || op == FAULT || (op >= EBREAK && op <= MRET));
  assign io_bxx_fault_valid = misaligned;
  assign io_bxx_fault_bits_mepc = pc;
  assign io_bxx_fault_bits_mtval = original_target;

  // ⑤ 异常管理器可在本拍直接写 CSR，优先级高于流水中的指令。
  assign io_csr_in_mode_valid = valid && op == MRET;
  assign io_csr_in_mepc_valid = io_fault_manager_valid || trap || (valid && op == ECALL);
  assign io_csr_in_mepc_bits = io_fault_manager_valid ? io_fault_manager_bits_mepc : pc;
  assign io_csr_in_mcause_valid = io_csr_in_mepc_valid || usage;
  assign io_csr_in_mcause_bits =
      io_fault_manager_valid ? io_fault_manager_bits_mcause :
      op == ECALL ? 32'd11 :
      misaligned ? 0 :
      usage ? 32'd25 :
      irq ? io_csr_out_interrupt_cause : 0;
  assign io_csr_in_mtval_valid = io_csr_in_mcause_valid;
  assign io_csr_in_mtval_bits = io_fault_manager_valid ? io_fault_manager_bits_mtval :
                                misaligned ? original_target : 0;
  assign io_csr_in_halt = (valid && op == MPAUSE) || usage;
  assign io_csr_in_fault = usage;
  assign io_csr_in_wfi = valid && op == WFI;
endmodule
