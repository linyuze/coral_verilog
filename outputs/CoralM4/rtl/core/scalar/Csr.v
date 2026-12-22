// 处理特权状态、异常入口和计数器。区别于片外主机访问的 CoreTlulCSR。
// 原始实现  hdl/chisel/src/coralnpu/scalar/Csr.scala
// CoralNPU M4 | Csr | Chisel
module Csr(
  input         clock,
                reset,
  input  [31:0] io_csr_in_value_12,
  output [31:0] io_csr_out_value_0,
                io_csr_out_value_1,
                io_csr_out_value_2,
                io_csr_out_value_3,
                io_csr_out_value_4,
                io_csr_out_value_5,
                io_csr_out_value_6,
                io_csr_out_value_7,
                io_csr_out_value_8,
  input         io_req_valid,
  input  [4:0]  io_req_bits_addr,
  input  [11:0] io_req_bits_index,
  input  [4:0]  io_req_bits_rs1,
  input  [1:0]  io_req_bits_op,
  input         io_rs1_valid,
  input  [31:0] io_rs1_data,
  output        io_rd_valid,
  output [4:0]  io_rd_bits_addr,
  output [31:0] io_rd_bits_data,
  input         io_bru_in_mode_valid,
                io_bru_in_mcause_valid,
  input  [31:0] io_bru_in_mcause_bits,
  input         io_bru_in_mepc_valid,
  input  [31:0] io_bru_in_mepc_bits,
  input         io_bru_in_mtval_valid,
  input  [31:0] io_bru_in_mtval_bits,
  input         io_bru_in_halt,
                io_bru_in_fault,
                io_bru_in_wfi,
  output [31:0] io_bru_out_mepc,
                io_bru_out_mtvec,
  output        io_bru_out_interrupt,
  output [31:0] io_bru_out_interrupt_cause,
  input         io_float_in_fflags_valid,
  input  [4:0]  io_float_in_fflags_bits,
  output [2:0]  io_float_out_frm,
  input  [6:0]  io_rvv_vstart,
  input  [7:0]  io_rvv_vl,
  input  [31:0] io_rvv_vtype,
  input  [1:0]  io_rvv_vxrm,
  input         io_rvv_vxsat,
  input  [31:0] io_rvv_mtype,
  input         io_rvv_fflags_valid,
  input  [4:0]  io_rvv_fflags_bits,
  output        io_rvv_vstart_write_valid,
  output [6:0]  io_rvv_vstart_write_bits,
  output        io_rvv_vxrm_write_valid,
  output [1:0]  io_rvv_vxrm_write_bits,
  output        io_rvv_vxsat_write_valid,
                io_rvv_vxsat_write_bits,
  output [2:0]  io_rvv_frm,
  input         io_float_dirty,
                io_rvv_dirty,
                io_vme_discard,
                io_vme_ms_dirty,
                io_vme_vs_dirty,
                io_vme_fp_dirty,
  output [1:0]  io_mstatus_ms,
  input  [3:0]  io_counters_nRetired,
  output        io_halted,
                io_fault,
                io_wfi,
  input         io_irq,
                io_dm_debug_req,
                io_dm_resume_req,
  output        io_dm_debug_mode,
                io_dm_entering_debug_mode,
                io_dm_single_step,
                io_dm_dcsr_step,
  input  [31:0] io_dm_current_pc,
                io_dm_next_pc,
  output        io_dm_debug_pc_valid,
  output [31:0] io_dm_debug_pc_bits,
  input         io_timer_irq,
                io_software_irq,
  output        io_trace_valid,
  output [11:0] io_trace_addr,
  output [31:0] io_trace_data
);

  wire [3:0]  _minstretThisCycle_delayed_T;
  reg         req_valid;
  reg  [4:0]  req_bits_addr;
  reg  [11:0] req_bits_index;
  reg  [4:0]  req_bits_rs1;
  reg  [1:0]  req_bits_op;
  reg         halted;
  reg         fault;
  reg         wfi;
  reg  [1:0]  mode;
  reg  [31:0] mpc;
  reg  [31:0] msp;
  reg  [31:0] mcause;
  reg  [31:0] mtval;
  reg  [31:0] mcontext0;
  reg  [31:0] mcontext1;
  reg  [31:0] mcontext2;
  reg  [31:0] mcontext3;
  reg  [31:0] mcontext4;
  reg  [31:0] mcontext5;
  reg  [31:0] mcontext6;
  reg  [31:0] mcontext7;
  reg  [3:0]  dcsr_debugver;
  reg  [2:0]  dcsr_extcause;
  reg         dcsr_cetrig;
  reg         dcsr_pelp;
  reg         dcsr_ebreakvs;
  reg         dcsr_ebreakvu;
  reg         dcsr_ebreakm;
  reg         dcsr_ebreaks;
  reg         dcsr_ebreaku;
  reg         dcsr_stepie;
  reg         dcsr_stopcount;
  reg         dcsr_stoptime;
  reg  [2:0]  dcsr_cause;
  reg         dcsr_v;
  reg         dcsr_mprven;
  reg         dcsr_nmip;
  reg         dcsr_step;
  reg  [1:0]  dcsr_prv;
  reg  [31:0] dpc;
  reg  [31:0] dscratch0;
  reg  [31:0] dscratch1;
  reg  [31:0] tdata1_data;
  reg  [31:0] tdata2;
  reg  [4:0]  fflags;
  reg  [2:0]  frm;
  reg         mstatus_mie;
  reg         mstatus_mpie;
  reg  [31:0] mie;
  reg  [31:0] mtvec;
  reg  [31:0] mscratch;
  reg  [31:0] mepc;
  reg  [63:0] mcycle;
  reg  [63:0] minstret;
  wire [63:0] _minstret_T = minstret + {60'h0, _minstretThisCycle_delayed_T};
  reg  [1:0]  fs;
  reg  [1:0]  vs;
  reg  [1:0]  ms;
  wire        fflagsEn = req_bits_index == 12'h1;
  wire        frmEn = req_bits_index == 12'h2;
  wire        fcsrEn = req_bits_index == 12'h3;
  wire        vstartEn = req_bits_index == 12'h8;
  wire        vxsatEn = req_bits_index == 12'h9;
  wire        vxrmEn = req_bits_index == 12'ha;
  wire        mstatusEn = req_bits_index == 12'h300;
  wire        misaEn = req_bits_index == 12'h301;
  wire        mieEn = req_bits_index == 12'h304;
  wire        mtvecEn = req_bits_index == 12'h305;
  wire        mstatushEn = req_bits_index == 12'h310;
  wire        mscratchEn = req_bits_index == 12'h340;
  wire        mepcEn = req_bits_index == 12'h341;
  wire        mcauseEn = req_bits_index == 12'h342;
  wire        mtvalEn = req_bits_index == 12'h343;
  wire        mipEn = req_bits_index == 12'h344;
  wire        tdata1En = req_bits_index == 12'h7a1;
  wire        tdata2En = req_bits_index == 12'h7a2;
  wire        tinfoEn = req_bits_index == 12'h7a4;
  wire        dcsrEn = req_bits_index == 12'h7b0;
  wire        dpcEn = req_bits_index == 12'h7b1;
  wire        dscratch0En = req_bits_index == 12'h7b2;
  wire        dscratch1En = req_bits_index == 12'h7b3;
  wire        mcontext0En = req_bits_index == 12'h7c0;
  wire        mcontext1En = req_bits_index == 12'h7c1;
  wire        mcontext2En = req_bits_index == 12'h7c2;
  wire        mcontext3En = req_bits_index == 12'h7c3;
  wire        mcontext4En = req_bits_index == 12'h7c4;
  wire        mcontext5En = req_bits_index == 12'h7c5;
  wire        mcontext6En = req_bits_index == 12'h7c6;
  wire        mcontext7En = req_bits_index == 12'h7c7;
  wire        mpcEn = req_bits_index == 12'h7e0;
  wire        mspEn = req_bits_index == 12'h7e1;
  wire        mcycleEn = req_bits_index == 12'hb00;
  wire        minstretEn = req_bits_index == 12'hb02;
  wire        mcyclehEn = req_bits_index == 12'hb80;
  wire        minstrethEn = req_bits_index == 12'hb82;
  wire        vlEn = req_bits_index == 12'hc20;
  wire        vtypeEn = req_bits_index == 12'hc21;
  wire        vlenbEn = req_bits_index == 12'hc22;
  wire        mtypeEn = req_bits_index == 12'hc23;
  wire        mvendoridEn = req_bits_index == 12'hf11;
  wire        kscm0En = req_bits_index == 12'hfc4;
  wire        kscm1En = req_bits_index == 12'hfc8;
  wire        kscm2En = req_bits_index == 12'hfcc;
  wire        kscm3En = req_bits_index == 12'hfd0;
  wire        kscm4En = req_bits_index == 12'hfd4;
  wire        mtip_pending = io_timer_irq & mie[7];
  wire        meip_pending = io_irq & mie[11];
  wire        msip_pending = io_software_irq & mie[3];
  wire        _interrupt_pending_T = mtip_pending | meip_pending;
  wire [31:0] _trace_data_T_73 = misaEn ? 32'h40801120 : 32'h0;
  wire [31:0] _trace_data_T_75 =
    mipEn ? {20'h0, io_irq, 3'h0, io_timer_irq, 3'h0, io_software_irq, 3'h0} : 32'h0;
  wire [31:0] _trace_data_T_80 = tinfoEn ? 32'h1000040 : 32'h0;
  wire [31:0] _rdata_T_218 =
    (fflagsEn ? {27'h0, fflags} : 32'h0) | (frmEn ? {29'h0, frm} : 32'h0)
    | (fcsrEn ? {24'h0, frm, fflags} : 32'h0)
    | (mstatusEn
         ? {(&fs) | (&vs) | (&ms),
            ms,
            14'h0,
            fs,
            2'h3,
            vs,
            1'h0,
            mstatus_mpie,
            3'h0,
            mstatus_mie,
            3'h0}
         : 32'h0) | _trace_data_T_73 | (mieEn ? mie : 32'h0) | _trace_data_T_75
    | (mtvecEn ? mtvec : 32'h0) | (mscratchEn ? mscratch : 32'h0)
    | (mepcEn ? mepc : 32'h0) | (mcauseEn ? mcause : 32'h0) | (mtvalEn ? mtval : 32'h0)
    | (mcontext0En ? mcontext0 : 32'h0) | (mcontext1En ? mcontext1 : 32'h0)
    | (mcontext2En ? mcontext2 : 32'h0) | (mcontext3En ? mcontext3 : 32'h0)
    | (mcontext4En ? mcontext4 : 32'h0) | (mcontext5En ? mcontext5 : 32'h0)
    | (mcontext6En ? mcontext6 : 32'h0) | (mcontext7En ? mcontext7 : 32'h0)
    | (mpcEn ? mpc : 32'h0) | (mspEn ? msp : 32'h0) | (mcycleEn ? mcycle[31:0] : 32'h0)
    | (minstretEn ? _minstret_T[31:0] : 32'h0) | (mvendoridEn ? 32'h426 : 32'h0)
    | {32{kscm0En}} | {32{kscm1En}} | {32{kscm2En}} | {32{kscm3En}} | {32{kscm4En}}
    | (mcyclehEn ? mcycle[63:32] : 32'h0) | (minstrethEn ? _minstret_T[63:32] : 32'h0)
    | (vstartEn ? {25'h0, io_rvv_vstart} : 32'h0);
  wire [31:0] rdata =
    {_rdata_T_218[31:8], _rdata_T_218[7:0] | (vlEn ? io_rvv_vl : 8'h0)}
    | (vtypeEn ? io_rvv_vtype : 32'h0) | (vxrmEn ? {30'h0, io_rvv_vxrm} : 32'h0)
    | (vxsatEn ? {31'h0, io_rvv_vxsat} : 32'h0) | {27'h0, vlenbEn, 4'h0}
    | (mtypeEn ? io_rvv_mtype : 32'h0) | (tdata1En ? tdata1_data : 32'h0)
    | (tdata2En ? tdata2 : 32'h0) | _trace_data_T_80
    | (dcsrEn
         ? {dcsr_debugver,
            1'h0,
            dcsr_extcause,
            4'h0,
            dcsr_cetrig,
            dcsr_pelp,
            dcsr_ebreakvs,
            dcsr_ebreakvu,
            dcsr_ebreakm,
            1'h0,
            dcsr_ebreaks,
            dcsr_ebreaku,
            dcsr_stepie,
            dcsr_stopcount,
            dcsr_stoptime,
            dcsr_cause,
            dcsr_v,
            dcsr_mprven,
            dcsr_nmip,
            dcsr_step,
            dcsr_prv}
         : 32'h0) | (dpcEn ? dpc : 32'h0) | (dscratch0En ? dscratch0 : 32'h0)
    | (dscratch1En ? dscratch1 : 32'h0);
  wire [31:0] _trace_data_T_19 = ~io_rs1_data;
  wire [31:0] wdata =
    req_bits_op == (2'h2)
      ? rdata & _trace_data_T_19
      : req_bits_op == (2'h1) ? rdata | io_rs1_data : (|req_bits_op) ? 32'h0 : io_rs1_data;
  wire [31:0] mtvec_w =
    {req_bits_op == (2'h2)
       ? mtvec[31:2] & _trace_data_T_19[31:2]
       : req_bits_op == (2'h1)
           ? mtvec[31:2] | io_rs1_data[31:2]
           : (|req_bits_op) ? 30'h0 : io_rs1_data[31:2],
     2'h0};
  wire        is_csr_write =
    req_valid & ~((|{req_bits_op == 2'h2, req_bits_op == 2'h1}) & req_bits_rs1 == 5'h0);
  wire        mstatus_write_fs = is_csr_write & mstatusEn;
  wire [1:0]  _next_fs_T_3 =
    {2{is_csr_write & (fflagsEn | frmEn | fcsrEn) | io_float_in_fflags_valid
         | io_float_dirty | io_vme_fp_dirty}};
  wire [1:0]  _next_vs_T_3 =
    {2{is_csr_write & (vstartEn | vxrmEn | vxsatEn | vlEn | vtypeEn) | io_rvv_fflags_valid
         | io_rvv_dirty | io_vme_vs_dirty}};
  wire [1:0]  io_mstatus_ms_0 =
    mstatus_write_fs
      ? (req_bits_op == (2'h2)
           ? ms & ~(io_rs1_data[30:29])
           : req_bits_op == (2'h1)
               ? ms | io_rs1_data[30:29]
               : (|req_bits_op) ? 2'h0 : io_rs1_data[30:29])
      : ms;
  wire [1:0]  _next_ms_T_2 = {2{io_vme_ms_dirty}};
  wire [2:0]  _GEN = _trace_data_T_19[2:0] & frm;
  wire [7:0]  _GEN_0 = {frm, fflags};
  wire [7:0]  _GEN_1 = _trace_data_T_19[7:0] & {frm, fflags};
  wire [31:0] _GEN_2 = {20'h0, wdata[11:3] & 9'h111, 3'h0};
  reg         minstret_written_delayed;
  assign _minstretThisCycle_delayed_T =
    minstret_written_delayed ? 4'h0 : io_counters_nRetired;
  wire        trigger_enabled = tdata1_data[31:28] == 4'h6 & tdata1_data[6];
  wire        trigger_match = trigger_enabled & io_dm_current_pc == tdata2;
  wire        entering_debug_mode = mode != 2'h2 & (io_dm_debug_req | trigger_match);
  wire        in_debug = mode == 2'h2;
  wire        _io_dm_debug_pc_T = req_valid & dpcEn;
  wire        io_dm_debug_pc_valid_0 = _io_dm_debug_pc_T & in_debug;
  wire [29:0] _trace_data_T_4 = mepc[31:2] | io_rs1_data[31:2];
  wire [2:0]  frmBypass =
    frmEn & req_valid
      ? (req_bits_op == (2'h2)
           ? _GEN
           : req_bits_op == (2'h1)
               ? frm | io_rs1_data[2:0]
               : (|req_bits_op) ? 3'h0 : io_rs1_data[2:0])
      : fcsrEn & req_valid
          ? (req_bits_op == (2'h2)
               ? _GEN_1[7:5]
               : req_bits_op == (2'h1)
                   ? frm | io_rs1_data[7:5]
                   : (|req_bits_op) ? 3'h0 : io_rs1_data[7:5])
          : frm;
  wire [1:0]  next_fs = ((|(wdata[14:13])) ? wdata[14:13] : 2'h3) | _next_fs_T_3;
  wire [1:0]  next_vs = ((|(wdata[10:9])) ? wdata[10:9] : 2'h3) | _next_vs_T_3;
  wire [1:0]  next_ms = (io_vme_discard ? 2'h1 : wdata[30:29]) | _next_ms_T_2;
  wire [7:0]  fcsr_w =
    req_bits_op == (2'h2)
      ? _GEN_1
      : req_bits_op == (2'h1)
          ? _GEN_0 | io_rs1_data[7:0]
          : (|req_bits_op) ? 8'h0 : io_rs1_data[7:0];
  wire        minstret_written = is_csr_write & (minstretEn | minstrethEn);
  wire [2:0]  newCause =
    io_dm_debug_req & ~dcsr_step ? 3'h3 : trigger_match ? 3'h2 : dcsr_step ? 3'h4 : 3'h7;
  wire        _dcsr_T = req_valid & dcsrEn;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      req_valid <= 1'h0;
      req_bits_addr <= 5'h0;
      req_bits_index <= 12'h0;
      req_bits_rs1 <= 5'h0;
      req_bits_op <= 2'h0;
      halted <= 1'h0;
      fault <= 1'h0;
      wfi <= 1'h0;
      mode <= 2'h0;
      mpc <= 32'h0;
      msp <= 32'h0;
      mcause <= 32'h0;
      mtval <= 32'h0;
      mcontext0 <= 32'h0;
      mcontext1 <= 32'h0;
      mcontext2 <= 32'h0;
      mcontext3 <= 32'h0;
      mcontext4 <= 32'h0;
      mcontext5 <= 32'h0;
      mcontext6 <= 32'h0;
      mcontext7 <= 32'h0;
      dcsr_debugver <= 4'h0;
      dcsr_extcause <= 3'h0;
      dcsr_cetrig <= 1'h0;
      dcsr_pelp <= 1'h0;
      dcsr_ebreakvs <= 1'h0;
      dcsr_ebreakvu <= 1'h0;
      dcsr_ebreakm <= 1'h0;
      dcsr_ebreaks <= 1'h0;
      dcsr_ebreaku <= 1'h0;
      dcsr_stepie <= 1'h0;
      dcsr_stopcount <= 1'h0;
      dcsr_stoptime <= 1'h0;
      dcsr_cause <= 3'h0;
      dcsr_v <= 1'h0;
      dcsr_mprven <= 1'h0;
      dcsr_nmip <= 1'h0;
      dcsr_step <= 1'h0;
      dcsr_prv <= 2'h0;
      dpc <= 32'h0;
      dscratch0 <= 32'h0;
      dscratch1 <= 32'h0;
      tdata1_data <= 32'h60000000;
      tdata2 <= 32'h0;
      fflags <= 5'h0;
      frm <= 3'h0;
      mstatus_mie <= 1'h0;
      mstatus_mpie <= 1'h0;
      mie <= 32'h0;
      mtvec <= 32'h0;
      mscratch <= 32'h0;
      mepc <= 32'h0;
      mcycle <= 64'h0;
      minstret <= 64'h0;
      fs <= 2'h1;
      vs <= 2'h1;
      ms <= 2'h1;
      minstret_written_delayed <= 1'h0;
    end
    else begin
      req_valid <= io_req_valid;
      if (io_req_valid) begin
        req_bits_addr <= io_req_bits_addr;
        req_bits_index <= io_req_bits_index;
        req_bits_rs1 <= io_req_bits_rs1;
        req_bits_op <= io_req_bits_op;
      end
      halted <= io_bru_in_halt | halted;
      fault <= io_bru_in_fault | fault;
      if (wfi)
        wfi <= ~(_interrupt_pending_T | msip_pending | io_dm_debug_req);
      else
        wfi <= io_bru_in_wfi;
      if (entering_debug_mode) begin
        mode <= 2'h2;
        dcsr_extcause <= 3'h0;
        dcsr_cause <= newCause;
        dcsr_prv <= 2'h3;
      end
      else begin
        if (in_debug & io_dm_resume_req | io_bru_in_mode_valid)
          mode <= 2'h0;
        if (_dcsr_T) begin
          dcsr_extcause <= wdata[21:19];
          dcsr_cause <= wdata[8:6];
          dcsr_prv <= wdata[1:0];
        end
      end
      if (req_valid & mpcEn)
        mpc <= wdata;
      if (req_valid & mspEn)
        msp <= wdata;
      if (io_bru_in_mcause_valid)
        mcause <= io_bru_in_mcause_bits;
      else if (req_valid & mcauseEn)
        mcause <= wdata;
      if (io_bru_in_mtval_valid)
        mtval <= io_bru_in_mtval_bits;
      else if (req_valid & mtvalEn)
        mtval <= wdata;
      if (req_valid & mcontext0En)
        mcontext0 <= wdata;
      if (req_valid & mcontext1En)
        mcontext1 <= wdata;
      if (req_valid & mcontext2En)
        mcontext2 <= wdata;
      if (req_valid & mcontext3En)
        mcontext3 <= wdata;
      if (req_valid & mcontext4En)
        mcontext4 <= wdata;
      if (req_valid & mcontext5En)
        mcontext5 <= wdata;
      if (req_valid & mcontext6En)
        mcontext6 <= wdata;
      if (req_valid & mcontext7En)
        mcontext7 <= wdata;
      if (entering_debug_mode | ~_dcsr_T) begin
      end
      else begin
        dcsr_debugver <= wdata[25:22];
        dcsr_cetrig <= wdata[18];
        dcsr_pelp <= wdata[17];
        dcsr_ebreakvs <= wdata[16];
        dcsr_ebreakvu <= wdata[15];
        dcsr_ebreakm <= wdata[14];
        dcsr_ebreaks <= wdata[13];
        dcsr_ebreaku <= wdata[12];
        dcsr_stepie <= wdata[11];
        dcsr_stopcount <= wdata[10];
        dcsr_stoptime <= wdata[9];
        dcsr_v <= wdata[5];
        dcsr_mprven <= wdata[4];
        dcsr_nmip <= wdata[3];
        dcsr_step <= wdata[2];
      end
      if (_io_dm_debug_pc_T)
        dpc <= wdata;
      else if (entering_debug_mode)
        dpc <= newCause == (3'h4) ? io_dm_next_pc : io_dm_current_pc;
      if (req_valid & dscratch0En)
        dscratch0 <= wdata;
      if (req_valid & dscratch1En)
        dscratch1 <= wdata;
      if (req_valid & tdata1En)
        tdata1_data <=
          {4'h6, wdata[27], 14'h0, wdata[12], 5'h0, wdata[6], 3'h0, wdata[2], 2'h0};
      if (req_valid & tdata2En)
        tdata2 <= wdata;
      fflags <=
        {5{io_float_in_fflags_valid | io_rvv_fflags_valid}}
        & ((io_float_in_fflags_valid ? io_float_in_fflags_bits : 5'h0)
           | (io_rvv_fflags_valid ? io_rvv_fflags_bits : 5'h0))
        | (req_valid ? (fcsrEn ? fcsr_w[4:0] : fflagsEn ? wdata[4:0] : fflags) : fflags);
      if (req_valid) begin
        if (fcsrEn)
          frm <= fcsr_w[7:5];
        else if (frmEn)
          frm <=
            req_bits_op == (2'h2)
              ? _GEN
              : req_bits_op == (2'h1)
                  ? frm | io_rs1_data[2:0]
                  : (|req_bits_op) ? 3'h0 : io_rs1_data[2:0];
      end
      mstatus_mie <=
        io_bru_in_mode_valid
          ? mstatus_mpie
          : ~io_bru_in_mcause_valid & (mstatus_write_fs ? wdata[3] : mstatus_mie);
      mstatus_mpie <=
        io_bru_in_mode_valid
        | (io_bru_in_mcause_valid
             ? mstatus_mie
             : mstatus_write_fs ? wdata[7] : mstatus_mpie);
      if (req_valid & mieEn)
        mie <= _GEN_2;
      if (req_valid & mtvecEn)
        mtvec <= mtvec_w;
      if (req_valid & mscratchEn)
        mscratch <= wdata;
      if (io_bru_in_mepc_valid)
        mepc <= {io_bru_in_mepc_bits[31:2], 2'h0};
      else if (req_valid & mepcEn)
        mepc <=
          {req_bits_op == (2'h2)
             ? mepc[31:2] & _trace_data_T_19[31:2]
             : req_bits_op == (2'h1)
                 ? mepc[31:2] | io_rs1_data[31:2]
                 : (|req_bits_op) ? 30'h0 : io_rs1_data[31:2],
           2'h0};
      mcycle <=
        is_csr_write & (mcycleEn | mcyclehEn)
          ? {mcyclehEn ? wdata : mcycle[63:32], mcycleEn ? wdata : mcycle[31:0]}
          : mcycle + 64'h1;
      minstret <=
        minstret_written
          ? {minstrethEn ? wdata : minstret[63:32], minstretEn ? wdata : minstret[31:0]}
          : _minstret_T;
      fs <=
        (mstatus_write_fs ? ((|(wdata[14:13])) ? wdata[14:13] : 2'h3) : fs)
        | _next_fs_T_3;
      vs <=
        (mstatus_write_fs ? ((|(wdata[10:9])) ? wdata[10:9] : 2'h3) : vs) | _next_vs_T_3;
      ms <= (io_vme_discard ? 2'h1 : io_mstatus_ms_0) | _next_ms_T_2;
      minstret_written_delayed <= minstret_written;
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  assign io_csr_out_value_0 = io_csr_in_value_12;
  assign io_csr_out_value_1 = mepc;
  assign io_csr_out_value_2 = mtval;
  assign io_csr_out_value_3 = mcause;
  assign io_csr_out_value_4 = mcycle[31:0];
  assign io_csr_out_value_5 = mcycle[63:32];
  assign io_csr_out_value_6 = minstret[31:0];
  assign io_csr_out_value_7 = minstret[63:32];
  assign io_csr_out_value_8 = mcontext0;
  assign io_rd_valid = req_valid;
  assign io_rd_bits_addr = req_bits_addr;
  assign io_rd_bits_data = rdata;
  assign io_bru_out_mepc =
    mepcEn & req_valid
      ? {req_bits_op == (2'h2)
           ? mepc[31:2] & _trace_data_T_19[31:2]
           : req_bits_op == (2'h1)
               ? _trace_data_T_4
               : (|req_bits_op) ? 30'h0 : io_rs1_data[31:2],
         2'h0}
      : mepc;
  assign io_bru_out_mtvec = mtvecEn & req_valid ? mtvec_w : mtvec;
  assign io_bru_out_interrupt =
    (_interrupt_pending_T | msip_pending) & mstatus_mie & mode != 2'h2;
  assign io_bru_out_interrupt_cause =
    meip_pending
      ? 32'h8000000b
      : msip_pending ? 32'h80000003 : mtip_pending ? 32'h80000007 : 32'h0;
  assign io_float_out_frm = frmBypass;
  assign io_rvv_vstart_write_valid = req_valid & vstartEn;
  assign io_rvv_vstart_write_bits = wdata[6:0];
  assign io_rvv_vxrm_write_valid = req_valid & vxrmEn;
  assign io_rvv_vxrm_write_bits = wdata[1:0];
  assign io_rvv_vxsat_write_valid = req_valid & vxsatEn;
  assign io_rvv_vxsat_write_bits = wdata[0];
  assign io_rvv_frm = frmBypass;
  assign io_mstatus_ms = io_mstatus_ms_0;
  assign io_halted = halted;
  assign io_fault = fault;
  assign io_wfi = wfi;
  assign io_dm_debug_mode = in_debug;
  assign io_dm_entering_debug_mode = entering_debug_mode;
  assign io_dm_single_step = trigger_enabled;
  assign io_dm_dcsr_step = dcsr_step;
  assign io_dm_debug_pc_valid = io_dm_debug_pc_valid_0;
  assign io_dm_debug_pc_bits = io_dm_debug_pc_valid_0 ? wdata : 32'h0;
  assign io_trace_valid = is_csr_write & req_bits_index[11:10] != 2'h3;
  assign io_trace_addr = req_bits_index;
  assign io_trace_data =
    (mstatusEn
       ? {(&next_fs) | (&next_vs) | (&next_ms),
          next_ms,
          14'h0,
          next_fs,
          2'h3,
          next_vs,
          1'h0,
          wdata[7],
          3'h0,
          wdata[3],
          3'h0}
       : 32'h0) | (mieEn ? _GEN_2 : 32'h0) | (mtvecEn ? mtvec_w : 32'h0)
    | (mepcEn
         ? {req_bits_op == (2'h2)
              ? mepc[31:2] & _trace_data_T_19[31:2]
              : req_bits_op == (2'h1)
                  ? _trace_data_T_4
                  : (|req_bits_op) ? 30'h0 : io_rs1_data[31:2],
            2'h0}
         : 32'h0) | _trace_data_T_73 | _trace_data_T_75
    | (fflagsEn ? {27'h0, wdata[4:0]} : 32'h0)
    | (frmEn
         ? {29'h0,
            req_bits_op == (2'h2)
              ? _GEN
              : req_bits_op == (2'h1)
                  ? frm | io_rs1_data[2:0]
                  : (|req_bits_op) ? 3'h0 : io_rs1_data[2:0]}
         : 32'h0)
    | (fcsrEn
         ? {24'h0,
            req_bits_op == (2'h2)
              ? _GEN_1
              : req_bits_op == (2'h1)
                  ? _GEN_0 | io_rs1_data[7:0]
                  : (|req_bits_op) ? 8'h0 : io_rs1_data[7:0]}
         : 32'h0)
    | (tdata1En
         ? {4'h6, wdata[27], 14'h0, wdata[12], 5'h0, wdata[6], 3'h0, wdata[2], 2'h0}
         : 32'h0) | _trace_data_T_80 | (vstartEn ? {25'h0, wdata[6:0]} : 32'h0)
    | (vxrmEn ? {30'h0, wdata[1:0]} : 32'h0) | (vxsatEn ? {31'h0, wdata[0]} : 32'h0)
    | (mstatusEn | mieEn | mtvecEn | mepcEn | misaEn | mstatushEn | mipEn | fflagsEn
       | frmEn | fcsrEn | tdata1En | tinfoEn | vstartEn | vxrmEn | vxsatEn
         ? 32'h0
         : wdata);
endmodule
