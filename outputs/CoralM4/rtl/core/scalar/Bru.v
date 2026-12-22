// 分支比较和目标地址运算。观察 taken 后回到取指单元查看 PC 重定向。
// 原始实现  hdl/chisel/src/coralnpu/scalar/Bru.scala
// CoralNPU M4 | Bru | Chisel
module Bru(
  input         clock,
                reset,
                io_req_valid,
                io_req_bits_fwd,
  input  [3:0]  io_req_bits_op,
  input  [31:0] io_req_bits_pc,
                io_req_bits_target,
  input  [4:0]  io_req_bits_link,
  output        io_csr_in_mode_valid,
                io_csr_in_mcause_valid,
  output [31:0] io_csr_in_mcause_bits,
  output        io_csr_in_mepc_valid,
  output [31:0] io_csr_in_mepc_bits,
  output        io_csr_in_mtval_valid,
  output [31:0] io_csr_in_mtval_bits,
  output        io_csr_in_halt,
                io_csr_in_fault,
                io_csr_in_wfi,
  input  [31:0] io_csr_out_mepc,
                io_csr_out_mtvec,
  input         io_csr_out_interrupt,
  input  [31:0] io_csr_out_interrupt_cause,
  input         io_rs1_valid,
  input  [31:0] io_rs1_data,
  input         io_rs2_valid,
  input  [31:0] io_rs2_data,
  output        io_rd_valid,
  output [4:0]  io_rd_bits_addr,
  output [31:0] io_rd_bits_data,
  output        io_taken_valid,
  output [31:0] io_taken_bits,
  output        io_actually_taken,
  output [31:0] io_real_target,
  input  [31:0] io_target_data,
  output        io_interlock,
                io_bxx_fault_valid,
  output [31:0] io_bxx_fault_bits_mepc,
                io_bxx_fault_bits_mtval,
  input         io_fault_manager_valid,
  input  [31:0] io_fault_manager_bits_mepc,
                io_fault_manager_bits_mtval,
                io_fault_manager_bits_mcause
);

  reg         stateReg_valid;
  reg         stateReg_bits_fwd;
  reg  [3:0]  stateReg_bits_op;
  reg  [31:0] stateReg_bits_target;
  reg  [31:0] stateReg_bits_originalTarget;
  reg         stateReg_bits_linkValid;
  reg  [4:0]  stateReg_bits_linkAddr;
  reg  [31:0] stateReg_bits_linkData;
  reg  [31:0] stateReg_bits_pcEx;
  wire [31:0] mtvec = {io_csr_out_mtvec[31:2], 2'h0};
  wire        eq = io_rs1_data == io_rs2_data;
  wire        neq = io_rs1_data != io_rs2_data;
  wire        lt = $signed(io_rs1_data) < $signed(io_rs2_data);
  wire        ge = $signed(io_rs1_data) >= $signed(io_rs2_data);
  wire        ltu = io_rs1_data < io_rs2_data;
  wire        geu = io_rs1_data >= io_rs2_data;
  wire        _ignore_T_3 = stateReg_bits_op == 4'h9;
  wire        _ignore_T_5 = stateReg_bits_op == 4'hb;
  wire        _ignore_T_2 = stateReg_bits_op == 4'h8;
  wire        _ignore_T_7 = stateReg_bits_op == 4'hd;
  wire        interrupt_taken =
    stateReg_valid & io_csr_out_interrupt
    & {_ignore_T_7, _ignore_T_2, _ignore_T_5, _ignore_T_3} == 4'h0;
  wire        pipeline0Taken =
    stateReg_bits_op == 4'hc | stateReg_bits_op == 4'hb | stateReg_bits_op != 4'ha
    & stateReg_bits_op == 4'h9 | interrupt_taken;
  wire        isTaken =
    stateReg_bits_op == 4'hd
    | (stateReg_bits_op == (4'h7)
         ? geu
         : stateReg_bits_op == (4'h6)
             ? ltu
             : stateReg_bits_op == (4'h5)
                 ? ge
                 : stateReg_bits_op == (4'h4)
                     ? lt
                     : stateReg_bits_op == (4'h3)
                         ? neq
                         : stateReg_bits_op == (4'h2)
                             ? eq
                             : stateReg_bits_op == 4'h1 | ~(|stateReg_bits_op)
                               | pipeline0Taken);
  wire        bxxAlignFault =
    stateReg_valid & ~io_csr_out_interrupt
    & (|{stateReg_bits_op == 4'h7,
         stateReg_bits_op == 4'h6,
         stateReg_bits_op == 4'h5,
         stateReg_bits_op == 4'h4,
         stateReg_bits_op == 4'h3,
         stateReg_bits_op == 4'h2}) & isTaken & (|(stateReg_bits_originalTarget[1:0]));
  wire        _io_taken_bits_T = interrupt_taken | bxxAlignFault;
  wire        _ignore_T_1 = stateReg_bits_op == 4'h1;
  wire        _ignore_T_4 = stateReg_bits_op == 4'ha;
  wire        usageFault = stateReg_valid & _ignore_T_2;
  wire        _ignore_T_6 = stateReg_bits_op == 4'hc;
  wire [31:0] nextState_linkData = io_req_bits_pc + 32'h4;
  wire        _nextState_target_T = io_req_bits_op == 4'h1;
  wire        stateRegValid = io_req_valid | io_fault_manager_valid;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      stateReg_valid <= 1'h0;
      stateReg_bits_fwd <= 1'h0;
      stateReg_bits_op <= 4'h0;
      stateReg_bits_target <= 32'h0;
      stateReg_bits_originalTarget <= 32'h0;
      stateReg_bits_linkValid <= 1'h0;
      stateReg_bits_linkAddr <= 5'h0;
      stateReg_bits_linkData <= 32'h0;
      stateReg_bits_pcEx <= 32'h0;
    end
    else begin
      stateReg_valid <= stateRegValid;
      if (stateRegValid) begin
        stateReg_bits_fwd <= io_req_valid & io_req_bits_fwd;
        stateReg_bits_op <= io_fault_manager_valid ? 4'hd : io_req_bits_op;
        stateReg_bits_target <=
          io_fault_manager_valid
            ? mtvec
            : io_req_bits_fwd
                ? nextState_linkData
                : _nextState_target_T
                    ? io_target_data & 32'hfffffffe
                    : io_req_bits_op == (4'h9)
                        ? mtvec
                        : io_req_bits_op == (4'hb)
                            ? io_csr_out_mepc
                            : io_req_bits_op == (4'hc)
                                ? nextState_linkData
                                : io_req_bits_target;
        stateReg_bits_originalTarget <= io_req_bits_target;
        stateReg_bits_linkValid <=
          io_req_valid & (|io_req_bits_link)
          & (|{_nextState_target_T, io_req_bits_op == 4'h0});
        stateReg_bits_linkAddr <= io_req_bits_link;
        stateReg_bits_linkData <= nextState_linkData;
        stateReg_bits_pcEx <= io_req_bits_pc;
      end
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  assign io_csr_in_mode_valid = stateReg_valid & _ignore_T_5;
  assign io_csr_in_mcause_valid =
    stateReg_valid & (usageFault | _ignore_T_3 | bxxAlignFault) | interrupt_taken
    | io_fault_manager_valid;
  assign io_csr_in_mcause_bits =
    io_fault_manager_valid
      ? io_fault_manager_bits_mcause
      : _ignore_T_3
          ? 32'hb
          : bxxAlignFault
              ? 32'h0
              : usageFault
                  ? 32'h19
                  : interrupt_taken ? io_csr_out_interrupt_cause : 32'h0;
  assign io_csr_in_mepc_valid =
    stateReg_valid & (_ignore_T_3 | bxxAlignFault) | interrupt_taken
    | io_fault_manager_valid;
  assign io_csr_in_mepc_bits =
    io_fault_manager_valid ? io_fault_manager_bits_mepc : stateReg_bits_pcEx;
  assign io_csr_in_mtval_valid =
    stateReg_valid & (usageFault | _ignore_T_3 | bxxAlignFault) | interrupt_taken
    | io_fault_manager_valid;
  assign io_csr_in_mtval_bits =
    io_fault_manager_valid
      ? io_fault_manager_bits_mtval
      : bxxAlignFault ? stateReg_bits_originalTarget : 32'h0;
  assign io_csr_in_halt = stateReg_valid & _ignore_T_4 | usageFault;
  assign io_csr_in_fault = usageFault;
  assign io_csr_in_wfi = stateReg_valid & _ignore_T_6;
  assign io_rd_valid = stateReg_valid & stateReg_bits_linkValid;
  assign io_rd_bits_addr = stateReg_bits_linkAddr;
  assign io_rd_bits_data = stateReg_bits_linkData;
  assign io_taken_valid =
    stateReg_valid
    & (_io_taken_bits_T | stateReg_bits_op == 4'hd
       | (stateReg_bits_op == (4'h7)
            ? geu != stateReg_bits_fwd
            : stateReg_bits_op == (4'h6)
                ? ltu != stateReg_bits_fwd
                : stateReg_bits_op == (4'h5)
                    ? ge != stateReg_bits_fwd
                    : stateReg_bits_op == (4'h4)
                        ? lt != stateReg_bits_fwd
                        : stateReg_bits_op == (4'h3)
                            ? neq != stateReg_bits_fwd
                            : stateReg_bits_op == (4'h2)
                                ? eq != stateReg_bits_fwd
                                : stateReg_bits_op == 4'h1 | ~(|stateReg_bits_op)
                                    ? ~stateReg_bits_fwd
                                    : pipeline0Taken));
  assign io_taken_bits = _io_taken_bits_T ? mtvec : stateReg_bits_target;
  assign io_actually_taken = stateReg_valid & isTaken;
  assign io_real_target =
    stateReg_bits_fwd
      ? (_ignore_T_1 ? io_target_data & 32'hfffffffe : stateReg_bits_originalTarget)
      : stateReg_bits_target;
  assign io_interlock =
    stateReg_valid
    & (|{bxxAlignFault, _ignore_T_7, _ignore_T_5, _ignore_T_4, _ignore_T_3, _ignore_T_2});
  assign io_bxx_fault_valid = bxxAlignFault;
  assign io_bxx_fault_bits_mepc = stateReg_bits_pcEx;
  assign io_bxx_fault_bits_mtval = stateReg_bits_originalTarget;
endmodule
