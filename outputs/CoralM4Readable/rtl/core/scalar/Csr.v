// Coral M4 · Csr
// 原始实现  hdl/chisel/src/coralnpu/scalar/Csr.scala
// 发射 → 寄存一拍 → 地址选旧值 → 写回 rd，同时算出 updated → 各组独立更新。
// 优先看 ②～④ 的读改写路径，再按需要进入中断、浮点、向量、计数或调试。
module Csr (
  input  wire            clock,
  input  wire            reset,
  input  wire [31:0]     io_csr_in_value_12,
  output wire [31:0]     io_csr_out_value_0,
  output wire [31:0]     io_csr_out_value_1,
  output wire [31:0]     io_csr_out_value_2,
  output wire [31:0]     io_csr_out_value_3,
  output wire [31:0]     io_csr_out_value_4,
  output wire [31:0]     io_csr_out_value_5,
  output wire [31:0]     io_csr_out_value_6,
  output wire [31:0]     io_csr_out_value_7,
  output wire [31:0]     io_csr_out_value_8,

  // req
  input  wire            io_req_valid,
  input  wire [4:0]      io_req_bits_addr,
  input  wire [11:0]     io_req_bits_index,
  input  wire [4:0]      io_req_bits_rs1,
  input  wire [1:0]      io_req_bits_op,
  input  wire            io_rs1_valid,
  input  wire [31:0]     io_rs1_data,

  // rd
  output wire            io_rd_valid,
  output wire [4:0]      io_rd_bits_addr,
  output wire [31:0]     io_rd_bits_data,
  input  wire            io_bru_in_mode_valid,
  input  wire            io_bru_in_mcause_valid,
  input  wire [31:0]     io_bru_in_mcause_bits,
  input  wire            io_bru_in_mepc_valid,
  input  wire [31:0]     io_bru_in_mepc_bits,
  input  wire            io_bru_in_mtval_valid,
  input  wire [31:0]     io_bru_in_mtval_bits,
  input  wire            io_bru_in_halt,
  input  wire            io_bru_in_fault,
  input  wire            io_bru_in_wfi,
  output wire [31:0]     io_bru_out_mepc,
  output wire [31:0]     io_bru_out_mtvec,
  output wire            io_bru_out_interrupt,
  output wire [31:0]     io_bru_out_interrupt_cause,
  input  wire            io_float_in_fflags_valid,
  input  wire [4:0]      io_float_in_fflags_bits,
  output wire [2:0]      io_float_out_frm,
  input  wire [6:0]      io_rvv_vstart,
  input  wire [7:0]      io_rvv_vl,
  input  wire [31:0]     io_rvv_vtype,
  input  wire [1:0]      io_rvv_vxrm,
  input  wire            io_rvv_vxsat,
  input  wire [31:0]     io_rvv_mtype,
  input  wire            io_rvv_fflags_valid,
  input  wire [4:0]      io_rvv_fflags_bits,
  output wire            io_rvv_vstart_write_valid,
  output wire [6:0]      io_rvv_vstart_write_bits,
  output wire            io_rvv_vxrm_write_valid,
  output wire [1:0]      io_rvv_vxrm_write_bits,
  output wire            io_rvv_vxsat_write_valid,
  output wire            io_rvv_vxsat_write_bits,
  output wire [2:0]      io_rvv_frm,
  input  wire            io_float_dirty,
  input  wire            io_rvv_dirty,
  input  wire            io_vme_discard,
  input  wire            io_vme_ms_dirty,
  input  wire            io_vme_vs_dirty,
  input  wire            io_vme_fp_dirty,
  output wire [1:0]      io_mstatus_ms,
  input  wire [3:0]      io_counters_nRetired,
  output wire            io_halted,
  output wire            io_fault,
  output wire            io_wfi,
  input  wire            io_irq,

  // dm_debug
  input  wire            io_dm_debug_req,
  input  wire            io_dm_resume_req,
  output wire            io_dm_debug_mode,
  output wire            io_dm_entering_debug_mode,
  output wire            io_dm_single_step,
  output wire            io_dm_dcsr_step,
  input  wire [31:0]     io_dm_current_pc,
  input  wire [31:0]     io_dm_next_pc,
  output wire            io_dm_debug_pc_valid,
  output wire [31:0]     io_dm_debug_pc_bits,
  input  wire            io_timer_irq,
  input  wire            io_software_irq,

  // trace
  output wire            io_trace_valid,
  output wire [11:0]     io_trace_addr,
  output wire [31:0]     io_trace_data
);

  // ① CSR 地址表。每一项与下方读多路器一一对应。
  localparam [11:0] FFLAGS     = 12'h001;
  localparam [11:0] FRM        = 12'h002;
  localparam [11:0] FCSR       = 12'h003;
  localparam [11:0] VSTART     = 12'h008;
  localparam [11:0] VXSAT      = 12'h009;
  localparam [11:0] VXRM       = 12'h00a;
  localparam [11:0] MSTATUS    = 12'h300;
  localparam [11:0] MISA       = 12'h301;
  localparam [11:0] MIE        = 12'h304;
  localparam [11:0] MTVEC      = 12'h305;
  localparam [11:0] MSTATUSH   = 12'h310;
  localparam [11:0] MSCRATCH   = 12'h340;
  localparam [11:0] MEPC       = 12'h341;
  localparam [11:0] MCAUSE     = 12'h342;
  localparam [11:0] MTVAL      = 12'h343;
  localparam [11:0] MIP        = 12'h344;
  localparam [11:0] TDATA1     = 12'h7a1;
  localparam [11:0] TDATA2     = 12'h7a2;
  localparam [11:0] TINFO      = 12'h7a4;
  localparam [11:0] DCSR       = 12'h7b0;
  localparam [11:0] DPC        = 12'h7b1;
  localparam [11:0] DSCRATCH0  = 12'h7b2;
  localparam [11:0] DSCRATCH1  = 12'h7b3;
  localparam [11:0] MPC        = 12'h7e0;
  localparam [11:0] MSP        = 12'h7e1;
  localparam [11:0] MCYCLE     = 12'hb00;
  localparam [11:0] MINSTRET   = 12'hb02;
  localparam [11:0] MCYCLEH    = 12'hb80;
  localparam [11:0] MINSTRETH  = 12'hb82;
  localparam [11:0] VL         = 12'hc20;
  localparam [11:0] VTYPE      = 12'hc21;
  localparam [11:0] VLENB      = 12'hc22;
  localparam [11:0] MTYPE      = 12'hc23;
  localparam [11:0] MVENDORID  = 12'hf11;

  // ② 发射口锁存控制信息。操作数来自下一拍的寄存器堆。
  reg valid;
  reg [11:0] index_q;
  reg [4:0] dest, rs1;
  reg [1:0] op;
  always @(posedge clock or posedge reset) begin
    if (reset) valid <= 0;
    else valid <= io_req_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) dest <= 0;
    else if (io_req_valid) dest <= io_req_bits_addr;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) rs1 <= 0;
    else if (io_req_valid) rs1 <= io_req_bits_rs1;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) index_q <= 0;
    else if (io_req_valid) index_q <= io_req_bits_index;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) op <= 0;
    else if (io_req_valid) op <= io_req_bits_op;
  end


  // ③ 读旧值。下方分组分别管理中断、扩展状态、调试和计数器。
  reg [31:0] mie, mtvec, mscratch, mepc, mcause, mtval;
  reg [31:0] mpc, msp;
  reg [31:0] saved [0:7];
  reg [31:0] dcsr, dpc, dscratch0, dscratch1, trigger, compare_pc;
  reg [63:0] mcycle, minstret;
  reg inhibit_retire;
  reg [4:0] fflags;
  reg [2:0] frm;
  reg [1:0] fs, vs, ms;
  reg enabled, previous;
  wire [31:0] pending = {20'd0, io_irq, 3'd0, io_timer_irq, 3'd0, io_software_irq, 3'd0};
  wire [63:0] retired_now = minstret + (inhibit_retire ? 64'd0 : {60'd0, io_counters_nRetired});

  function [31:0] pack_status;
    input [1:0] fp_state, vector_state, matrix_state;
    input mpie, global_ie;
    reg dirty;
    begin
      dirty = (&fp_state) || (&vector_state) || (&matrix_state);
      pack_status = {dirty, matrix_state, 14'd0, fp_state, 2'b11, vector_state,
                     1'b0, mpie, 3'd0, global_ie, 3'd0};
    end
  endfunction

  wire [31:0] status = pack_status(fs, vs, ms, previous, enabled);
  reg [31:0] old_value;
  always @* begin
    case (index_q)
      FFLAGS:      old_value = {27'd0, fflags};
      FRM:         old_value = {29'd0, frm};
      FCSR:        old_value = {24'd0, frm, fflags};
      VSTART:      old_value = {25'd0, io_rvv_vstart};
      VXSAT:       old_value = {31'd0, io_rvv_vxsat};
      VXRM:        old_value = {30'd0, io_rvv_vxrm};
      MSTATUS:     old_value = status;
      MISA:        old_value = 32'h4080_1120;
      MIE:         old_value = mie;
      MTVEC:       old_value = mtvec;
      MSTATUSH:    old_value = 0;
      MSCRATCH:    old_value = mscratch;
      MEPC:        old_value = mepc;
      MCAUSE:      old_value = mcause;
      MTVAL:       old_value = mtval;
      MIP:         old_value = pending;
      TDATA1:      old_value = trigger;
      TDATA2:      old_value = compare_pc;
      TINFO:       old_value = 32'h0100_0040;
      DCSR:        old_value = dcsr;
      DPC:         old_value = dpc;
      DSCRATCH0:   old_value = dscratch0;
      DSCRATCH1:   old_value = dscratch1;
      MPC:         old_value = mpc;
      MSP:         old_value = msp;
      MCYCLE:      old_value = mcycle[31:0];
      MINSTRET:    old_value = retired_now[31:0];
      MCYCLEH:     old_value = mcycle[63:32];
      MINSTRETH:   old_value = retired_now[63:32];
      VL:          old_value = {24'd0, io_rvv_vl};
      VTYPE:       old_value = io_rvv_vtype;
      VLENB:       old_value = 32'd16;
      MTYPE:       old_value = io_rvv_mtype;
      MVENDORID:   old_value = 32'h426;

      12'h7c0, 12'h7c1, 12'h7c2, 12'h7c3,
      12'h7c4, 12'h7c5, 12'h7c6, 12'h7c7: old_value = saved[index_q[2:0]];
      12'hfc4, 12'hfc8, 12'hfcc, 12'hfd0, 12'hfd4: old_value = 32'hffff_ffff;
      default: old_value = 0;
    endcase
  end
  assign io_rd_valid = valid;
  assign io_rd_bits_addr = dest;
  assign io_rd_bits_data = old_value;

  // ④ 读改写。CSRRS / CSRRC 使用零号源时，只读指令不产生写追踪和计数器写入。
  reg [31:0] updated;
  always @* begin
    case (op)
      0: updated = io_rs1_data;
      1: updated = old_value | io_rs1_data;
      2: updated = old_value & ~io_rs1_data;
      default: updated = 0;
    endcase
  end
  wire write_csr = valid && !((op == 1 || op == 2) && rs1 == 0);
  wire write_status = write_csr && index_q == MSTATUS;
  wire [31:0] aligned_pc = {updated[31:2], 2'b0};
  wire [31:0] masked_mie = updated & 32'h0000_0888;

  // ⑤ 机器异常。返回时恢复 MIE，进入异常时保存 MIE 并关闭全局中断。
  wire trap = io_bru_in_mcause_valid;
  wire returning = io_bru_in_mode_valid;
  wire external_irq = io_irq && mie[11];
  wire software_irq = io_software_irq && mie[3];
  wire timer_irq = io_timer_irq && mie[7];
  wire wake = external_irq || software_irq || timer_irq;
  reg debug_mode;
  assign io_bru_out_interrupt = wake && enabled && !debug_mode;
  assign io_bru_out_interrupt_cause = external_irq ? 32'h8000_000b :
                                      software_irq ? 32'h8000_0003 :
                                      timer_irq ? 32'h8000_0007 : 0;
  assign io_bru_out_mtvec = valid && index_q == MTVEC ? aligned_pc : mtvec;
  assign io_bru_out_mepc = valid && index_q == MEPC ? aligned_pc : mepc;

  always @(posedge clock or posedge reset) begin
    if (reset) enabled <= 0;
    else if (returning) enabled <= previous;
    else if (trap) enabled <= 0;
    else if (write_status) enabled <= updated[3];
  end

  always @(posedge clock or posedge reset) begin
    if (reset) previous <= 0;
    else if (returning) previous <= 1;
    else if (trap) previous <= enabled;
    else if (write_status) previous <= updated[7];
  end

  always @(posedge clock or posedge reset) begin
    if (reset) mie <= 0;
    else if (valid && index_q == MIE) mie <= masked_mie;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) mtvec <= 0;
    else if (valid && index_q == MTVEC) mtvec <= aligned_pc;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) mepc <= 0;
    else if (io_bru_in_mepc_valid) mepc <= {io_bru_in_mepc_bits[31:2], 2'b0};
    else if (valid && index_q == MEPC) mepc <= aligned_pc;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) mtval <= 0;
    else if (io_bru_in_mtval_valid) mtval <= io_bru_in_mtval_bits;
    else if (valid && index_q == MTVAL) mtval <= updated;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) mcause <= 0;
    else if (io_bru_in_mcause_valid) mcause <= io_bru_in_mcause_bits;
    else if (valid && index_q == MCAUSE) mcause <= updated;
  end


  // 已进入 WFI 时，局部使能的中断或调试请求都能唤醒。halt 和 fault 保持到复位。
  reg halted, fault, sleeping;
  assign io_halted = halted;
  assign io_fault = fault;
  assign io_wfi = sleeping;
  always @(posedge clock or posedge reset) begin
    if (reset) halted <= 0;
    else halted <= halted || io_bru_in_halt;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) fault <= 0;
    else fault <= fault || io_bru_in_fault;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) sleeping <= 0;
    else sleeping <= sleeping ? !(wake || io_dm_debug_req) : io_bru_in_wfi;
  end


  // ⑥ 浮点异常与舍入模式。新浮点异常在软件更新后按位并入，避免同拍丢失。
  wire [4:0] fp_flags = io_float_in_fflags_valid ? io_float_in_fflags_bits : 0;
  wire [4:0] vector_flags = io_rvv_fflags_valid ? io_rvv_fflags_bits : 0;
  wire write_flags = valid && (index_q == FFLAGS || index_q == FCSR);
  wire [4:0] base_flags = write_flags ? updated[4:0] : fflags;
  wire [2:0] next_rm = valid && index_q == FRM ? updated[2:0] :
                       valid && index_q == FCSR ? updated[7:5] : frm;
  assign io_float_out_frm = next_rm;
  assign io_rvv_frm = next_rm;

  always @(posedge clock or posedge reset) begin
    if (reset) fflags <= 0;
    else fflags <= base_flags | fp_flags | vector_flags;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) frm <= 0;
    else frm <= next_rm;
  end


  // 向量 CSR 的实际存储位于 RvvCoreShim。本模块只发写脉冲。
  assign io_rvv_vstart_write_valid = valid && index_q == VSTART;
  assign io_rvv_vstart_write_bits = updated[6:0];
  assign io_rvv_vxrm_write_valid = valid && index_q == VXRM;
  assign io_rvv_vxrm_write_bits = updated[1:0];
  assign io_rvv_vxsat_write_valid = valid && index_q == VXSAT;
  assign io_rvv_vxsat_write_bits = updated[0];

  // 脏状态优先于软件赋值。M4 将 FS 和 VS 的 00 写值映射为 11。
  wire fp_dirty = io_float_in_fflags_valid || io_float_dirty || io_vme_fp_dirty ||
                  (write_csr && (index_q == FRM || index_q == FFLAGS || index_q == FCSR));
  wire vector_dirty = io_rvv_fflags_valid || io_rvv_dirty || io_vme_vs_dirty ||
                      (write_csr && (index_q == VSTART || index_q == VXSAT ||
                       index_q == VXRM || index_q == VL || index_q == VTYPE));
  wire [1:0] written_fs = updated[14:13] == 0 ? 2'd3 : updated[14:13];
  wire [1:0] written_vs = updated[10:9] == 0 ? 2'd3 : updated[10:9];
  assign io_mstatus_ms = write_status ? updated[30:29] : ms;

  always @(posedge clock or posedge reset) begin
    if (reset) fs <= 1;
    else fs <= fp_dirty ? 3 : write_status ? written_fs : fs;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) vs <= 1;
    else vs <= vector_dirty ? 3 : write_status ? written_vs : vs;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) ms <= 1;
    else ms <= io_vme_ms_dirty ? 3 : io_vme_discard ? 1 : io_mstatus_ms;
  end


  // ⑦ 周期计数与退休计数。写半字保留另一半。退休计数软件写入后屏蔽下一拍增量。
  wire write_retired = write_csr && (index_q == MINSTRET || index_q == MINSTRETH);
  always @(posedge clock or posedge reset) begin
    if (reset) mcycle <= 0;
    else if (write_csr && index_q == MCYCLE) mcycle <= {mcycle[63:32], updated};
    else if (write_csr && index_q == MCYCLEH) mcycle <= {updated, mcycle[31:0]};
    else mcycle <= mcycle + 1'b1;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) minstret <= 0;
    else if (!write_retired) minstret <= retired_now;
    else if (index_q == MINSTRET) minstret <= {minstret[63:32], updated};
    else minstret <= {updated, minstret[31:0]};
  end

  always @(posedge clock or posedge reset) begin
    if (reset) inhibit_retire <= 0;
    else inhibit_retire <= write_retired;
  end


  // ⑧ 调试入口。触发器匹配当前 PC，单步停在下一 PC，其余原因停在当前 PC。
  wire trigger_enabled = trigger[31:28] == 6 && trigger[6];
  wire matched = trigger_enabled && compare_pc == io_dm_current_pc;
  wire entering = !debug_mode && (matched || io_dm_debug_req);
  wire [2:0] cause = io_dm_debug_req && !dcsr[2] ? 3 : matched ? 2 : dcsr[2] ? 4 : 7;
  wire [31:0] trigger_write = 32'h6000_0000 | (updated & 32'h0800_1044);
  assign io_dm_debug_mode = debug_mode;
  assign io_dm_entering_debug_mode = entering;
  assign io_dm_single_step = trigger_enabled;
  assign io_dm_dcsr_step = dcsr[2];
  assign io_dm_debug_pc_valid = valid && index_q == DPC && debug_mode;
  assign io_dm_debug_pc_bits = io_dm_debug_pc_valid ? updated : 0;

  always @(posedge clock or posedge reset) begin
    if (reset) debug_mode <= 0;
    else if (entering) debug_mode <= 1;
    else if (io_dm_resume_req || returning) debug_mode <= 0;
  end

  // 保留原 M4 的 DCSR 写字段排列，读取时在保留位补零。
  always @(posedge clock or posedge reset) begin
    if (reset) dcsr <= 0;
    else if (entering)
      dcsr <= {dcsr[31:28], 4'b0, dcsr[23:9], cause, dcsr[5:2], 2'b11};
    else if (valid && index_q == DCSR)
      dcsr <= {updated[25:22], 1'b0, updated[21:19], 4'b0, updated[18:14], 1'b0, updated[13:0]};
  end

  always @(posedge clock or posedge reset) begin
    if (reset) dpc <= 0;
    else if (valid && index_q == DPC) dpc <= updated;
    else if (entering) dpc <= cause == 4 ? io_dm_next_pc : io_dm_current_pc;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) trigger <= 32'h6000_0000;
    else if (valid && index_q == TDATA1) trigger <= trigger_write;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) compare_pc <= 0;
    else if (valid && index_q == TDATA2) compare_pc <= updated;
  end


  // ⑨ 通用暂存与上下文。主机读口取得寄存器快照，计数器不走读改写旁路。
  always @(posedge clock or posedge reset) begin
    if (reset) dscratch0 <= 0;
    else if (valid && index_q == DSCRATCH0) dscratch0 <= updated;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) dscratch1 <= 0;
    else if (valid && index_q == DSCRATCH1) dscratch1 <= updated;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) mscratch <= 0;
    else if (valid && index_q == MSCRATCH) mscratch <= updated;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) mpc <= 0;
    else if (valid && index_q == MPC) mpc <= updated;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) msp <= 0;
    else if (valid && index_q == MSP) msp <= updated;
  end


  genvar slot;
  generate
    for (slot=0; slot<8; slot=slot+1) begin : context_word
      always @(posedge clock or posedge reset) begin
        if (reset) saved[slot] <= 0;
        else if (valid && index_q == 12'h7c0 + slot) saved[slot] <= updated;
      end
    end
  endgenerate
  assign io_csr_out_value_0 = io_csr_in_value_12;
  assign io_csr_out_value_1 = mepc;
  assign io_csr_out_value_2 = mtval;
  assign io_csr_out_value_3 = mcause;
  assign io_csr_out_value_4 = mcycle[31:0];
  assign io_csr_out_value_5 = mcycle[63:32];
  assign io_csr_out_value_6 = minstret[31:0];
  assign io_csr_out_value_7 = minstret[63:32];
  assign io_csr_out_value_8 = saved[0];

  // ⑩ 写追踪按目标寄存器保留可写位。只读空间不产生有效追踪。
  wire [1:0] trace_fs = fp_dirty ? 3 : written_fs;
  wire [1:0] trace_vs = vector_dirty ? 3 : written_vs;
  wire [1:0] trace_ms = io_vme_ms_dirty ? 3 : io_vme_discard ? 1 : updated[30:29];
  reg [31:0] trace_data;
  always @* begin
    case (index_q)
      MSTATUS: trace_data = pack_status(trace_fs, trace_vs, trace_ms, updated[7], updated[3]);
      MSTATUSH: trace_data = 0;
      MIE: trace_data = masked_mie;
      MEPC, MTVEC: trace_data = aligned_pc;
      MISA, MIP, TINFO: trace_data = old_value;
      FFLAGS: trace_data = {27'b0, updated[4:0]};
      FRM: trace_data = {29'b0, updated[2:0]};
      FCSR: trace_data = {24'b0, updated[7:0]};
      TDATA1: trace_data = trigger_write;
      VSTART: trace_data = {25'b0, updated[6:0]};
      VXRM: trace_data = {30'b0, updated[1:0]};
      VXSAT: trace_data = {31'b0, updated[0]};
      default: trace_data = updated;
    endcase
  end
  assign io_trace_valid = write_csr && index_q[11:10] != 3;
  assign io_trace_addr = index_q;
  assign io_trace_data = trace_data;
endmodule
