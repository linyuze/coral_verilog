// 四路译码和发射。先确定操作数及目标单元，再检查数据依赖、结构冲突和单元就绪。按通道号跟踪发射。
// 原始实现  hdl/chisel/src/coralnpu/scalar/Decode.scala
// CoralNPU M4 | DispatchV2 | Chisel
module DispatchV2(
  input         clock,
                reset,
                io_halted,
                io_lsuActive,
  input  [31:0] io_scoreboard_regd,
                io_scoreboard_comb,
                io_fscoreboard,
  input         io_branchTaken,
  output        io_csrFault_0,
                io_jalFault_0,
                io_jalFault_1,
                io_jalFault_2,
                io_jalFault_3,
                io_jalrFault_0,
                io_jalrFault_1,
                io_jalrFault_2,
                io_jalrFault_3,
                io_undefFault_0,
                io_rvvFault_0,
  output [31:0] io_bruTarget_0,
                io_bruTarget_1,
                io_bruTarget_2,
                io_bruTarget_3,
  input  [31:0] io_jalrTarget_0_data,
                io_jalrTarget_1_data,
                io_jalrTarget_2_data,
                io_jalrTarget_3_data,
  input         io_interlock,
  output        io_inst_0_ready,
  input         io_inst_0_valid,
  input  [31:0] io_inst_0_bits_addr,
                io_inst_0_bits_inst,
  input         io_inst_0_bits_brchFwd,
  output        io_inst_1_ready,
  input         io_inst_1_valid,
  input  [31:0] io_inst_1_bits_addr,
                io_inst_1_bits_inst,
  input         io_inst_1_bits_brchFwd,
  output        io_inst_2_ready,
  input         io_inst_2_valid,
  input  [31:0] io_inst_2_bits_addr,
                io_inst_2_bits_inst,
  input         io_inst_2_bits_brchFwd,
  output        io_inst_3_ready,
  input         io_inst_3_valid,
  input  [31:0] io_inst_3_bits_addr,
                io_inst_3_bits_inst,
  input         io_inst_3_bits_brchFwd,
  output        io_rs1Read_0_valid,
  output [4:0]  io_rs1Read_0_addr,
  output        io_rs1Read_1_valid,
  output [4:0]  io_rs1Read_1_addr,
  output        io_rs1Read_2_valid,
  output [4:0]  io_rs1Read_2_addr,
  output        io_rs1Read_3_valid,
  output [4:0]  io_rs1Read_3_addr,
  output        io_rs1Set_0_valid,
  output [31:0] io_rs1Set_0_value,
  output        io_rs1Set_1_valid,
  output [31:0] io_rs1Set_1_value,
  output        io_rs1Set_2_valid,
  output [31:0] io_rs1Set_2_value,
  output        io_rs1Set_3_valid,
  output [31:0] io_rs1Set_3_value,
  output        io_rs2Read_0_valid,
  output [4:0]  io_rs2Read_0_addr,
  output        io_rs2Read_1_valid,
  output [4:0]  io_rs2Read_1_addr,
  output        io_rs2Read_2_valid,
  output [4:0]  io_rs2Read_2_addr,
  output        io_rs2Read_3_valid,
  output [4:0]  io_rs2Read_3_addr,
  output        io_rs2Set_0_valid,
  output [31:0] io_rs2Set_0_value,
  output        io_rs2Set_1_valid,
  output [31:0] io_rs2Set_1_value,
  output        io_rs2Set_2_valid,
  output [31:0] io_rs2Set_2_value,
  output        io_rs2Set_3_valid,
  output [31:0] io_rs2Set_3_value,
  output        io_rdMark_0_valid,
  output [4:0]  io_rdMark_0_addr,
  output        io_rdMark_1_valid,
  output [4:0]  io_rdMark_1_addr,
  output        io_rdMark_2_valid,
  output [4:0]  io_rdMark_2_addr,
  output        io_rdMark_3_valid,
  output [4:0]  io_rdMark_3_addr,
  output [31:0] io_busRead_0_immed,
                io_busRead_1_immed,
                io_busRead_2_immed,
                io_busRead_3_immed,
  output        io_rdMark_flt_valid,
  output [4:0]  io_rdMark_flt_addr,
  output        io_rvvRdMark_0_valid,
  output [4:0]  io_rvvRdMark_0_addr,
  output        io_rvvRdMark_1_valid,
  output [4:0]  io_rvvRdMark_1_addr,
  output        io_rvvRdMark_2_valid,
  output [4:0]  io_rvvRdMark_2_addr,
  output        io_rvvRdMark_3_valid,
  output [4:0]  io_rvvRdMark_3_addr,
  output        io_isVector_0,
                io_isVector_1,
                io_isVector_2,
                io_isVector_3,
                io_isTile_0,
                io_isTile_1,
                io_isTile_2,
                io_isTile_3,
                io_frs1Read_0_valid,
  output [4:0]  io_frs1Read_0_addr,
  output        io_frs1Read_1_valid,
                io_frs1Read_2_valid,
                io_frs1Read_3_valid,
                io_alu_0_valid,
  output [4:0]  io_alu_0_bits_addr,
  output [5:0]  io_alu_0_bits_op,
  output        io_alu_1_valid,
  output [4:0]  io_alu_1_bits_addr,
  output [5:0]  io_alu_1_bits_op,
  output        io_alu_2_valid,
  output [4:0]  io_alu_2_bits_addr,
  output [5:0]  io_alu_2_bits_op,
  output        io_alu_3_valid,
  output [4:0]  io_alu_3_bits_addr,
  output [5:0]  io_alu_3_bits_op,
  output        io_bru_0_valid,
                io_bru_0_bits_fwd,
  output [3:0]  io_bru_0_bits_op,
  output [31:0] io_bru_0_bits_pc,
                io_bru_0_bits_target,
  output [4:0]  io_bru_0_bits_link,
  output        io_bru_1_valid,
                io_bru_1_bits_fwd,
  output [3:0]  io_bru_1_bits_op,
  output [31:0] io_bru_1_bits_pc,
                io_bru_1_bits_target,
  output [4:0]  io_bru_1_bits_link,
  output        io_bru_2_valid,
                io_bru_2_bits_fwd,
  output [3:0]  io_bru_2_bits_op,
  output [31:0] io_bru_2_bits_pc,
                io_bru_2_bits_target,
  output [4:0]  io_bru_2_bits_link,
  output        io_bru_3_valid,
                io_bru_3_bits_fwd,
  output [3:0]  io_bru_3_bits_op,
  output [31:0] io_bru_3_bits_pc,
                io_bru_3_bits_target,
  output [4:0]  io_bru_3_bits_link,
  output        io_csr_valid,
  output [4:0]  io_csr_bits_addr,
  output [11:0] io_csr_bits_index,
  output [4:0]  io_csr_bits_rs1,
  output [1:0]  io_csr_bits_op,
  input         io_lsu_0_ready,
  output        io_lsu_0_valid,
                io_lsu_0_bits_store,
  output [4:0]  io_lsu_0_bits_addr,
                io_lsu_0_bits_op,
  output [31:0] io_lsu_0_bits_pc,
  output [2:0]  io_lsu_0_bits_elemWidth,
                io_lsu_0_bits_nfields,
  output [4:0]  io_lsu_0_bits_bit24To20,
  output        io_lsu_0_bits_vm,
  input         io_lsu_1_ready,
  output        io_lsu_1_valid,
                io_lsu_1_bits_store,
  output [4:0]  io_lsu_1_bits_addr,
                io_lsu_1_bits_op,
  output [31:0] io_lsu_1_bits_pc,
  output [2:0]  io_lsu_1_bits_elemWidth,
                io_lsu_1_bits_nfields,
  output [4:0]  io_lsu_1_bits_bit24To20,
  output        io_lsu_1_bits_vm,
                io_lsu_1_bits_vstartCleared,
  input         io_lsu_2_ready,
  output        io_lsu_2_valid,
                io_lsu_2_bits_store,
  output [4:0]  io_lsu_2_bits_addr,
                io_lsu_2_bits_op,
  output [31:0] io_lsu_2_bits_pc,
  output [2:0]  io_lsu_2_bits_elemWidth,
                io_lsu_2_bits_nfields,
  output [4:0]  io_lsu_2_bits_bit24To20,
  output        io_lsu_2_bits_vm,
                io_lsu_2_bits_vstartCleared,
  input         io_lsu_3_ready,
  output        io_lsu_3_valid,
                io_lsu_3_bits_store,
  output [4:0]  io_lsu_3_bits_addr,
                io_lsu_3_bits_op,
  output [31:0] io_lsu_3_bits_pc,
  output [2:0]  io_lsu_3_bits_elemWidth,
                io_lsu_3_bits_nfields,
  output [4:0]  io_lsu_3_bits_bit24To20,
  output        io_lsu_3_bits_vm,
                io_lsu_3_bits_vstartCleared,
  input  [2:0]  io_lsuQueueCapacity,
  output        io_mlu_0_valid,
  output [4:0]  io_mlu_0_bits_addr,
  output [2:0]  io_mlu_0_bits_op,
  input         io_mlu_1_ready,
  output        io_mlu_1_valid,
  output [4:0]  io_mlu_1_bits_addr,
  output [2:0]  io_mlu_1_bits_op,
  input         io_mlu_2_ready,
  output        io_mlu_2_valid,
  output [4:0]  io_mlu_2_bits_addr,
  output [2:0]  io_mlu_2_bits_op,
  input         io_mlu_3_ready,
  output        io_mlu_3_valid,
  output [4:0]  io_mlu_3_bits_addr,
  output [2:0]  io_mlu_3_bits_op,
  input         io_dvu_0_ready,
  output        io_dvu_0_valid,
  output [4:0]  io_dvu_0_bits_addr,
  output [2:0]  io_dvu_0_bits_op,
  input         io_rvv_0_ready,
  output        io_rvv_0_valid,
  output [31:0] io_rvv_0_bits_pc,
  output [1:0]  io_rvv_0_bits_opcode,
  output [24:0] io_rvv_0_bits_bits,
  input         io_rvv_1_ready,
  output        io_rvv_1_valid,
  output [31:0] io_rvv_1_bits_pc,
  output [1:0]  io_rvv_1_bits_opcode,
  output [24:0] io_rvv_1_bits_bits,
  input         io_rvv_2_ready,
  output        io_rvv_2_valid,
  output [31:0] io_rvv_2_bits_pc,
  output [1:0]  io_rvv_2_bits_opcode,
  output [24:0] io_rvv_2_bits_bits,
  input         io_rvv_3_ready,
  output        io_rvv_3_valid,
  output [31:0] io_rvv_3_bits_pc,
  output [1:0]  io_rvv_3_bits_opcode,
  output [24:0] io_rvv_3_bits_bits,
  input         io_rvvState_valid,
  input  [6:0]  io_rvvState_bits_vstart,
  input  [2:0]  io_rvvState_bits_sew,
                io_rvvState_bits_lmul_orig,
  input         io_rvvState_bits_vill,
                io_rvvState_bits_altfmt,
  input  [1:0]  io_rvvState_bits_mtwiden,
  input         io_rvvIdle,
  input  [3:0]  io_rvvQueueCapacity,
  input         io_lsuFfLoadActive,
  input  [1:0]  io_mstatusMs,
  output        io_vmeDiscard,
                io_vmeMsDirty,
                io_vmeVsDirty,
                io_vmeFpDirty,
  input         io_float_ready,
  output        io_float_valid,
  output [2:0]  io_float_bits_opcode,
  output [4:0]  io_float_bits_funct5,
  output [2:0]  io_float_bits_src_fmt,
                io_float_bits_dst_fmt,
  output [4:0]  io_float_bits_rs3,
                io_float_bits_rs2,
                io_float_bits_rs1,
  output [2:0]  io_float_bits_rm,
  output [31:0] io_float_bits_inst,
                io_float_bits_pc,
  output        io_float_bits_scalar_rd,
                io_float_bits_scalar_rs1,
                io_float_bits_float_rs1,
  output [4:0]  io_float_bits_rd,
  output        io_float_bits_uses_rs3,
                io_float_bits_uses_rs2,
  input  [2:0]  io_csrFrm,
  output [4:0]  io_fbusPortAddr,
  input  [4:0]  io_retirement_buffer_nSpace,
  input         io_retirement_buffer_empty,
                io_retirement_buffer_trap_pending,
                io_single_step,
  output        io_branch_0,
                io_branch_1,
                io_branch_2,
                io_branch_3,
                io_jump_0,
                io_jump_1,
                io_jump_2,
                io_jump_3
);

  wire        io_rvv_3_valid_0;
  wire        io_rvv_2_valid_0;
  wire        io_rvv_1_valid_0;
  wire        io_rvv_0_valid_0;
  wire [19:0] _decodedInsts_d_imm12_T_1 = {20{io_inst_0_bits_inst[31]}};
  wire        decodedInsts_0_fencetso = io_inst_0_bits_inst == 32'h8330000f;
  wire        decodedInsts_0_fencei = io_inst_0_bits_inst == 32'h100f;
  wire        decodedInsts_0_wfi = io_inst_0_bits_inst == 32'h10500073;
  wire        decodedInsts_0_mret = io_inst_0_bits_inst == 32'h30200073;
  wire        decodedInsts_0_mpause = io_inst_0_bits_inst == 32'h8000073;
  wire        decodedInsts_0_ecall = io_inst_0_bits_inst == 32'h73;
  wire        decodedInsts_0_ebreak = io_inst_0_bits_inst == 32'h100073;
  wire [16:0] _GEN =
    {io_inst_0_bits_inst[31:25], io_inst_0_bits_inst[14:12], io_inst_0_bits_inst[6:0]};
  wire        decodedInsts_0_rori = _GEN == 17'hc293;
  wire [21:0] _GEN_0 =
    {io_inst_0_bits_inst[31:20], io_inst_0_bits_inst[14:12], io_inst_0_bits_inst[6:0]};
  wire        decodedInsts_0_zexth = _GEN_0 == 22'h20233;
  wire        decodedInsts_0_rev8 = _GEN_0 == 22'h1a6293;
  wire        decodedInsts_0_orcb = _GEN_0 == 22'ha1e93;
  wire        decodedInsts_0_ror = _GEN == 17'hc2b3;
  wire        decodedInsts_0_rol = _GEN == 17'hc0b3;
  wire        decodedInsts_0_sexth = _GEN_0 == 22'h181493;
  wire        decodedInsts_0_sextb = _GEN_0 == 22'h181093;
  wire        decodedInsts_0_minu = _GEN == 17'h16b3;
  wire        decodedInsts_0_min = _GEN == 17'h1633;
  wire        decodedInsts_0_maxu = _GEN == 17'h17b3;
  wire        decodedInsts_0_max = _GEN == 17'h1733;
  wire        decodedInsts_0_cpop = _GEN_0 == 22'h180893;
  wire        decodedInsts_0_ctz = _GEN_0 == 22'h180493;
  wire        decodedInsts_0_clz = _GEN_0 == 22'h180093;
  wire        decodedInsts_0_xnor = _GEN == 17'h8233;
  wire        decodedInsts_0_orn = _GEN == 17'h8333;
  wire        decodedInsts_0_andn = _GEN == 17'h83b3;
  wire        decodedInsts_0_remu = _GEN == 17'h7b3;
  wire        decodedInsts_0_rem = _GEN == 17'h733;
  wire        decodedInsts_0_divu = _GEN == 17'h6b3;
  wire        decodedInsts_0_div = _GEN == 17'h633;
  wire        decodedInsts_0_mulhu = _GEN == 17'h5b3;
  wire        decodedInsts_0_mulhsu = _GEN == 17'h533;
  wire        decodedInsts_0_mulh = _GEN == 17'h4b3;
  wire        decodedInsts_0_mul = _GEN == 17'h433;
  wire        decodedInsts_0_sra = _GEN == 17'h82b3;
  wire        decodedInsts_0_srl = _GEN == 17'h2b3;
  wire        decodedInsts_0_sll = _GEN == 17'hb3;
  wire        decodedInsts_0_and = _GEN == 17'h3b3;
  wire        decodedInsts_0_or = _GEN == 17'h333;
  wire        decodedInsts_0_xor = _GEN == 17'h233;
  wire        decodedInsts_0_sltu = _GEN == 17'h1b3;
  wire        decodedInsts_0_slt = _GEN == 17'h133;
  wire        decodedInsts_0_sub = _GEN == 17'h8033;
  wire        decodedInsts_0_add = _GEN == 17'h33;
  wire        decodedInsts_0_srai = _GEN == 17'h8293;
  wire        decodedInsts_0_srli = _GEN == 17'h293;
  wire        decodedInsts_0_slli = _GEN == 17'h93;
  wire [9:0]  _GEN_1 = {io_inst_0_bits_inst[14:12], io_inst_0_bits_inst[6:0]};
  wire        decodedInsts_0_andi = _GEN_1 == 10'h393;
  wire        decodedInsts_0_ori = _GEN_1 == 10'h313;
  wire        decodedInsts_0_xori = _GEN_1 == 10'h213;
  wire        decodedInsts_0_sltiu = _GEN_1 == 10'h193;
  wire        decodedInsts_0_slti = _GEN_1 == 10'h113;
  wire        decodedInsts_0_addi = _GEN_1 == 10'h13;
  wire        decodedInsts_0_fence =
    {io_inst_0_bits_inst[31:28], io_inst_0_bits_inst[19:0]} == 24'hf;
  wire        decodedInsts_0_sw = _GEN_1 == 10'h123;
  wire        decodedInsts_0_sh = _GEN_1 == 10'ha3;
  wire        decodedInsts_0_sb = _GEN_1 == 10'h23;
  wire        decodedInsts_0_lhu = _GEN_1 == 10'h283;
  wire        decodedInsts_0_lbu = _GEN_1 == 10'h203;
  wire        decodedInsts_0_lw = _GEN_1 == 10'h103;
  wire        decodedInsts_0_lh = _GEN_1 == 10'h83;
  wire        decodedInsts_0_lb = _GEN_1 == 10'h3;
  wire [8:0]  _GEN_2 = {io_inst_0_bits_inst[13:12], io_inst_0_bits_inst[6:0]};
  wire        decodedInsts_0_csrrc = _GEN_2 == 9'h1f3;
  wire        decodedInsts_0_csrrs = _GEN_2 == 9'h173;
  wire        decodedInsts_0_csrrw = _GEN_2 == 9'hf3;
  wire        decodedInsts_0_bgeu = _GEN_1 == 10'h3e3;
  wire        decodedInsts_0_bltu = _GEN_1 == 10'h363;
  wire        decodedInsts_0_bge = _GEN_1 == 10'h2e3;
  wire        decodedInsts_0_blt = _GEN_1 == 10'h263;
  wire        decodedInsts_0_bne = _GEN_1 == 10'he3;
  wire        decodedInsts_0_beq = _GEN_1 == 10'h63;
  wire        decodedInsts_0_jalr = _GEN_1 == 10'h67;
  wire        decodedInsts_0_jal = io_inst_0_bits_inst[6:0] == 7'h6f;
  wire        decodedInsts_0_auipc = io_inst_0_bits_inst[6:0] == 7'h17;
  wire        decodedInsts_0_lui = io_inst_0_bits_inst[6:0] == 7'h37;
  wire        decodedInsts_float_load_store_rm_valid =
    io_inst_0_bits_inst[14:12] == 3'h2 | io_inst_0_bits_inst[14:12] == 3'h1;
  wire        _decodedInsts_float_raw_opcode_T_4 = io_inst_0_bits_inst[6:2] == 5'h9;
  wire        _decodedInsts_float_raw_opcode_T_6 = io_inst_0_bits_inst[6:2] == 5'h14;
  wire        _decodedInsts_float_raw_opcode_T_8 = io_inst_0_bits_inst[6:2] == 5'h10;
  wire        _decodedInsts_float_raw_opcode_T_10 = io_inst_0_bits_inst[6:2] == 5'h11;
  wire        _decodedInsts_float_raw_opcode_T_12 = io_inst_0_bits_inst[6:2] == 5'h12;
  wire        _decodedInsts_float_raw_opcode_T_14 = io_inst_0_bits_inst[6:2] == 5'h13;
  wire [2:0]  decodedInsts_float_bits_opcode =
    _decodedInsts_float_raw_opcode_T_14
      ? 3'h5
      : _decodedInsts_float_raw_opcode_T_12
          ? 3'h6
          : _decodedInsts_float_raw_opcode_T_10
              ? 3'h4
              : _decodedInsts_float_raw_opcode_T_8
                  ? 3'h3
                  : _decodedInsts_float_raw_opcode_T_6
                      ? 3'h2
                      : {2'h0,
                         _decodedInsts_float_raw_opcode_T_4
                           & decodedInsts_float_load_store_rm_valid};
  wire        decodedInsts_float_opcode_valid =
    (&(io_inst_0_bits_inst[1:0]))
    & (_decodedInsts_float_raw_opcode_T_14 | _decodedInsts_float_raw_opcode_T_12
       | _decodedInsts_float_raw_opcode_T_10 | _decodedInsts_float_raw_opcode_T_8
       | _decodedInsts_float_raw_opcode_T_6
       | (_decodedInsts_float_raw_opcode_T_4 | io_inst_0_bits_inst[6:2] == 5'h1)
       & decodedInsts_float_load_store_rm_valid);
  wire        decodedInsts_float_is_opfp =
    decodedInsts_float_opcode_valid & decodedInsts_float_bits_opcode == 3'h2;
  wire        _decodedInsts_float_uses_rs2_T_19 = io_inst_0_bits_inst[31:27] == 5'h8;
  wire        decodedInsts_float_fcvt_s_bf16 =
    decodedInsts_float_is_opfp & _decodedInsts_float_uses_rs2_T_19
    & io_inst_0_bits_inst[24:20] == 5'h6 & ~(|(io_inst_0_bits_inst[26:25]));
  wire        _decodedInsts_float_fmv_h_T_6 = io_inst_0_bits_inst[26:25] == 2'h2;
  wire        decodedInsts_float_fcvt_bf16_s =
    decodedInsts_float_is_opfp & _decodedInsts_float_uses_rs2_T_19
    & io_inst_0_bits_inst[24:20] == 5'h8 & _decodedInsts_float_fmv_h_T_6;
  wire        _decodedInsts_float_uses_rs2_T_13 = io_inst_0_bits_inst[31:27] == 5'h1e;
  wire        _decodedInsts_float_uses_rs2_T_9 = io_inst_0_bits_inst[31:27] == 5'h1c;
  wire        decodedInsts_float_fcvt_int_rs2_valid = io_inst_0_bits_inst[24:21] == 4'h0;
  wire        _decodedInsts_float_opfp_fp32_valid_T_8 = io_inst_0_bits_inst[14:12] < 3'h3;
  wire        _decodedInsts_float_opfp_fp32_valid_T_6 = io_inst_0_bits_inst[14:12] < 3'h2;
  wire        _decodedInsts_float_uses_rs2_T_17 = io_inst_0_bits_inst[31:27] == 5'hb;
  wire        _decodedInsts_float_uses_rs2_T_11 = io_inst_0_bits_inst[31:27] == 5'h18;
  wire        _decodedInsts_float_scalar_rd_T_2 = io_inst_0_bits_inst[31:27] == 5'h14;
  wire        _decodedInsts_float_uses_rs2_T_15 = io_inst_0_bits_inst[31:27] == 5'h1a;
  wire        _decodedInsts_float_uses_rs2_T_1 = decodedInsts_float_bits_opcode == 3'h3;
  wire        _decodedInsts_float_uses_rs2_T_2 = decodedInsts_float_bits_opcode == 3'h4;
  wire        _decodedInsts_float_uses_rs2_T_4 = decodedInsts_float_bits_opcode == 3'h6;
  wire        _decodedInsts_float_uses_rs2_T_3 = decodedInsts_float_bits_opcode == 3'h5;
  wire        decodedInsts_float_scalar_rd =
    (_decodedInsts_float_uses_rs2_T_11 | _decodedInsts_float_uses_rs2_T_9
     | _decodedInsts_float_scalar_rd_T_2) & decodedInsts_float_is_opfp;
  wire        decodedInsts_float_scalar_rs1 =
    (_decodedInsts_float_uses_rs2_T_15 | _decodedInsts_float_uses_rs2_T_13)
    & decodedInsts_float_is_opfp;
  wire [3:0]  _decodedInsts_float_uses_rs3_T_4 =
    {_decodedInsts_float_uses_rs2_T_4,
     _decodedInsts_float_uses_rs2_T_3,
     _decodedInsts_float_uses_rs2_T_2,
     _decodedInsts_float_uses_rs2_T_1};
  wire        _decodedInsts_float_T_1 = decodedInsts_float_bits_opcode == 3'h1;
  wire        decodedInsts_float_uses_rs2 =
    (|{_decodedInsts_float_uses_rs2_T_4,
       _decodedInsts_float_uses_rs2_T_3,
       _decodedInsts_float_uses_rs2_T_2,
       _decodedInsts_float_uses_rs2_T_1,
       _decodedInsts_float_T_1}) | decodedInsts_float_is_opfp
    & ~(_decodedInsts_float_uses_rs2_T_19 | _decodedInsts_float_uses_rs2_T_17
        | _decodedInsts_float_uses_rs2_T_15 | _decodedInsts_float_uses_rs2_T_13
        | _decodedInsts_float_uses_rs2_T_11 | _decodedInsts_float_uses_rs2_T_9)
    & io_inst_0_bits_inst[31:27] != 5'h1c;
  wire        _decodedInsts_float_T = decodedInsts_float_bits_opcode == 3'h0;
  wire        decodedInsts_float_float_rs1 =
    {_decodedInsts_float_T, _decodedInsts_float_T_1} == 2'h0
    & ~decodedInsts_float_scalar_rs1;
  wire        decodedInsts_floatValid =
    decodedInsts_float_opcode_valid
    & ((|{_decodedInsts_float_T_1, _decodedInsts_float_T})
       | decodedInsts_float_opcode_valid
       & (|{_decodedInsts_float_uses_rs2_T_3,
            _decodedInsts_float_uses_rs2_T_4,
            _decodedInsts_float_uses_rs2_T_2,
            _decodedInsts_float_uses_rs2_T_1}) & ~(|(io_inst_0_bits_inst[26:25]))
       | decodedInsts_float_is_opfp & ~(|(io_inst_0_bits_inst[26:25]))
       & (_decodedInsts_float_uses_rs2_T_13
            ? ~(|(io_inst_0_bits_inst[24:20])) & ~(|(io_inst_0_bits_inst[14:12]))
            : _decodedInsts_float_uses_rs2_T_15
                ? decodedInsts_float_fcvt_int_rs2_valid
                : _decodedInsts_float_scalar_rd_T_2
                    ? _decodedInsts_float_opfp_fp32_valid_T_8
                    : _decodedInsts_float_uses_rs2_T_9
                        ? ~(|(io_inst_0_bits_inst[24:20]))
                          & _decodedInsts_float_opfp_fp32_valid_T_6
                        : _decodedInsts_float_uses_rs2_T_11
                            ? decodedInsts_float_fcvt_int_rs2_valid
                            : io_inst_0_bits_inst[31:27] == (5'h5)
                                ? _decodedInsts_float_opfp_fp32_valid_T_6
                                : io_inst_0_bits_inst[31:27] == (5'h4)
                                    ? _decodedInsts_float_opfp_fp32_valid_T_8
                                    : _decodedInsts_float_uses_rs2_T_17
                                        ? ~(|(io_inst_0_bits_inst[24:20]))
                                        : io_inst_0_bits_inst[31:27] == 5'h3
                                          | io_inst_0_bits_inst[31:27] == 5'h2
                                          | io_inst_0_bits_inst[31:27] == 5'h1
                                          | io_inst_0_bits_inst[31:27] == 5'h0)
       | decodedInsts_float_fcvt_s_bf16 | decodedInsts_float_fcvt_bf16_s
       | decodedInsts_float_is_opfp
       & (_decodedInsts_float_uses_rs2_T_13 | _decodedInsts_float_uses_rs2_T_9)
       & ~(|(io_inst_0_bits_inst[24:20])) & _decodedInsts_float_fmv_h_T_6
       & ~(|(io_inst_0_bits_inst[14:12])))
    & (~((|{decodedInsts_float_bits_opcode == 3'h5,
            decodedInsts_float_bits_opcode == 3'h6,
            decodedInsts_float_bits_opcode == 3'h4,
            decodedInsts_float_bits_opcode == 3'h3})
         | decodedInsts_float_bits_opcode == 3'h2
         & (io_inst_0_bits_inst[31:27] == 5'h0 | io_inst_0_bits_inst[31:27] == 5'h1
            | io_inst_0_bits_inst[31:27] == 5'h2 | io_inst_0_bits_inst[31:27] == 5'h3
            | io_inst_0_bits_inst[31:27] == 5'hb | io_inst_0_bits_inst[31:27] == 5'h8
            | io_inst_0_bits_inst[31:27] == 5'h18 | io_inst_0_bits_inst[31:27] == 5'h1a))
       | io_inst_0_bits_inst[14:12] < 3'h5 | (&(io_inst_0_bits_inst[14:12]))
       & io_csrFrm < 3'h5);
  wire        decodedInsts_d_rvv_isLoad = io_inst_0_bits_inst[6:0] == 7'h7;
  wire        decodedInsts_d_rvv_isStore = io_inst_0_bits_inst[6:0] == 7'h27;
  wire [5:0]  _GEN_3 = {io_inst_0_bits_inst[25], io_inst_0_bits_inst[11:7]};
  wire        _decodedInsts_d_rvv_unitStrideLegal_T_23 =
    io_inst_0_bits_inst[31:29] == 3'h0;
  wire [5:0]  _GEN_4 = {io_inst_0_bits_inst[25], io_inst_0_bits_inst[19:15]};
  wire        decodedInsts_d_rvv_staticAluOk_vvxMaskOk =
    (|_GEN_3) & (|(io_inst_0_bits_inst[25:20]));
  wire        decodedInsts_d_rvv_staticAluOk_vvvMaskOk =
    decodedInsts_d_rvv_staticAluOk_vvxMaskOk & (|_GEN_4);
  wire        decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk =
    (|(io_inst_0_bits_inst[25:20])) & (|_GEN_4);
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_47 =
    io_inst_0_bits_inst[11:7] != io_inst_0_bits_inst[24:20];
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_76 =
    io_inst_0_bits_inst[11:7] != io_inst_0_bits_inst[19:15];
  wire        decodedInsts_d_rvv_staticAluOk_widenNoEqVv =
    _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_47
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_76
    & decodedInsts_d_rvv_staticAluOk_vvvMaskOk;
  wire        decodedInsts_d_rvv_staticAluOk_widenNoEqVx =
    _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_47
    & decodedInsts_d_rvv_staticAluOk_vvxMaskOk;
  wire        _GEN_5 = (|(io_inst_0_bits_inst[14:12])) | (|_GEN_4);
  wire        decodedInsts_d_rvv_staticAluOk_opiMaskOk =
    _GEN_5 & decodedInsts_d_rvv_staticAluOk_vvxMaskOk;
  wire        decodedInsts_d_rvv_staticAluOk_opiSrcMask =
    _GEN_5 & (|(io_inst_0_bits_inst[25:20]));
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_78 =
    io_inst_0_bits_inst[19:15] != io_inst_0_bits_inst[24:20];
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_27 =
    io_inst_0_bits_inst[31:26] == 6'h10;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_49 =
    io_inst_0_bits_inst[31:26] == 6'h12;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_32 =
    io_inst_0_bits_inst[31:26] == 6'h17;
  wire        decodedInsts_d_rvv_staticAluOk_opiValid =
    (io_inst_0_bits_inst[31:26] == 6'h0 | io_inst_0_bits_inst[31:26] == 6'h9
     | io_inst_0_bits_inst[31:27] == 5'h5 | io_inst_0_bits_inst[31:27] == 5'h10
     | io_inst_0_bits_inst[31:26] == 6'h25 | io_inst_0_bits_inst[31:28] == 4'ha)
    & decodedInsts_d_rvv_staticAluOk_opiMaskOk | ~(io_inst_0_bits_inst[12])
    & (io_inst_0_bits_inst[31:26] == 6'h2 | io_inst_0_bits_inst[31:28] == 4'h1
       | io_inst_0_bits_inst[31:27] == 5'h11 | io_inst_0_bits_inst[31:26] == 6'h27)
    & decodedInsts_d_rvv_staticAluOk_opiMaskOk | (|(io_inst_0_bits_inst[14:12]))
    & (io_inst_0_bits_inst[31:26] == 6'h3 | io_inst_0_bits_inst[31:26] == 6'hf
       | io_inst_0_bits_inst[31:28] == 4'hb) & decodedInsts_d_rvv_staticAluOk_vvxMaskOk
    | ~(|(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:28] == 4'hb
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_78
    & decodedInsts_d_rvv_staticAluOk_vvvMaskOk
    | (io_inst_0_bits_inst[31:26] == 6'hc | io_inst_0_bits_inst[31:26] == 6'he)
    & ((|(io_inst_0_bits_inst[14:12]))
         ? decodedInsts_d_rvv_staticAluOk_widenNoEqVx
         : decodedInsts_d_rvv_staticAluOk_widenNoEqVv)
    | (_decodedInsts_d_rvv_staticAluOk_opfvfValid_T_27 | ~(io_inst_0_bits_inst[12])
       & _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_49) & ~(io_inst_0_bits_inst[25])
    & (|(io_inst_0_bits_inst[11:7])) & decodedInsts_d_rvv_staticAluOk_opiSrcMask
    | (io_inst_0_bits_inst[31:26] == 6'h11 | io_inst_0_bits_inst[31:27] == 5'hc
       | io_inst_0_bits_inst[31:27] == 5'he) & decodedInsts_d_rvv_staticAluOk_opiSrcMask
    | (~(io_inst_0_bits_inst[12])
       & (io_inst_0_bits_inst[31:26] == 6'h13 | io_inst_0_bits_inst[31:27] == 5'hd)
       | (|(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:27] == 5'hf)
    & decodedInsts_d_rvv_staticAluOk_opiSrcMask
    | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_32
    & (~(io_inst_0_bits_inst[25]) & (|(io_inst_0_bits_inst[11:7]))
       & decodedInsts_d_rvv_staticAluOk_opiSrcMask | io_inst_0_bits_inst[25]
       & ~(|(io_inst_0_bits_inst[24:20]))) | ~(|(io_inst_0_bits_inst[14:12]))
    & io_inst_0_bits_inst[31:27] == 5'h18
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_78
    & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk | io_inst_0_bits_inst[12]
    & io_inst_0_bits_inst[31:26] == 6'h27 & io_inst_0_bits_inst[25]
    & (~(|(io_inst_0_bits_inst[19:15])) | io_inst_0_bits_inst[19:15] == 5'h1
       | io_inst_0_bits_inst[19:15] == 5'h3 | io_inst_0_bits_inst[19:15] == 5'h7)
    & ((io_inst_0_bits_inst[11:7] | io_inst_0_bits_inst[24:20])
       & io_inst_0_bits_inst[19:15]) == 5'h0;
  wire [3:0]  _GEN_6 = {io_inst_0_bits_inst[31:29], io_inst_0_bits_inst[26]};
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_24 =
    io_inst_0_bits_inst[31:26] == 6'he;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_50 =
    io_inst_0_bits_inst[31:26] == 6'h3b;
  wire [7:0]  _GEN_7 =
    {{~(io_inst_0_bits_inst[31]) | (&(io_inst_0_bits_inst[31:30]))
        | io_inst_0_bits_inst[31:25] == 7'h40 | io_inst_0_bits_inst[31:25] == 7'h42
        & ~(|(io_inst_0_bits_inst[11:7])) | io_inst_0_bits_inst[31:25] == 7'h44
        & (io_inst_0_bits_inst[24:21] == 4'h0 | io_inst_0_bits_inst[24:20] == 5'h2)
        | io_inst_0_bits_inst[31:29] == 3'h4 & io_inst_0_bits_inst[27:25] == 3'h4
        & io_inst_0_bits_inst[22:20] == 3'h4 & io_inst_0_bits_inst[19:17] == 3'h0
        & ~(|(io_inst_0_bits_inst[11:7]))},
     {(io_inst_0_bits_inst[31:28] == 4'h2 | io_inst_0_bits_inst[31:26] == 6'hf
       | io_inst_0_bits_inst[31:29] == 3'h4 | _GEN_6 == 4'hb
       | io_inst_0_bits_inst[31:28] == 4'hd) & decodedInsts_d_rvv_staticAluOk_vvxMaskOk
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_24
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_27 & io_inst_0_bits_inst[25]
        & (~(|(io_inst_0_bits_inst[24:20])) | io_inst_0_bits_inst[24:20] == 5'h1c
           & ~(|(io_inst_0_bits_inst[19:15])) & ~(|(io_inst_0_bits_inst[11:7]))
           | io_inst_0_bits_inst[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst[19:15]))
           & ~(io_inst_0_bits_inst[7]) | (&(io_inst_0_bits_inst[24:20])))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_32 & io_inst_0_bits_inst[25]
        & ~(|(io_inst_0_bits_inst[11:7]))
        | (io_inst_0_bits_inst[31:28] == 4'hc | io_inst_0_bits_inst[31:26] == 6'h38
           | io_inst_0_bits_inst[31:27] == 5'h1d | (&(io_inst_0_bits_inst[31:28])))
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx},
     {(~(|_GEN_6) | io_inst_0_bits_inst[31:27] == 5'h4
       | io_inst_0_bits_inst[31:26] == 6'ha | io_inst_0_bits_inst[31:26] == 6'hf
       | io_inst_0_bits_inst[31:27] == 5'h10 | io_inst_0_bits_inst[31:26] == 6'h24
       | io_inst_0_bits_inst[31:26] == 6'h27 | io_inst_0_bits_inst[31:29] == 3'h5)
        & decodedInsts_d_rvv_staticAluOk_vvxMaskOk
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_24
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_27 & io_inst_0_bits_inst[25]
        & ~(|(io_inst_0_bits_inst[24:20]))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_32
        & (~(io_inst_0_bits_inst[25]) & (|(io_inst_0_bits_inst[11:7]))
           & (|(io_inst_0_bits_inst[25:20])) | io_inst_0_bits_inst[25]
           & ~(|(io_inst_0_bits_inst[24:20])))
        | (io_inst_0_bits_inst[31:27] == 5'hc | io_inst_0_bits_inst[31:26] == 6'h1b
           | io_inst_0_bits_inst[31:27] == 5'he | io_inst_0_bits_inst[31:26] == 6'h1f)
        & (|(io_inst_0_bits_inst[25:20]))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_50
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx},
     {decodedInsts_d_rvv_staticAluOk_opiValid},
     {decodedInsts_d_rvv_staticAluOk_opiValid},
     {io_inst_0_bits_inst[31:29] == 3'h0 & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk
        | (io_inst_0_bits_inst[31:28] == 4'h2 | io_inst_0_bits_inst[31:29] == 3'h4
           | _GEN_6 == 4'hb) & decodedInsts_d_rvv_staticAluOk_vvvMaskOk
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_27
        & (io_inst_0_bits_inst[25] & ~(|(io_inst_0_bits_inst[19:15]))
           | io_inst_0_bits_inst[19:16] == 4'h8)
        | _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_49
        & io_inst_0_bits_inst[19:17] == 3'h1 & decodedInsts_d_rvv_staticAluOk_widenNoEqVx
        | io_inst_0_bits_inst[31:26] == 6'h14 & (|_GEN_3)
        & ((io_inst_0_bits_inst[19:15] == 5'h1 | io_inst_0_bits_inst[19:16] == 4'h1
            | io_inst_0_bits_inst[19:15] == 5'h10)
           & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_47
           | io_inst_0_bits_inst[19:15] == 5'h11 & ~(|(io_inst_0_bits_inst[24:20])))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_32 & io_inst_0_bits_inst[25]
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_47
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_76
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_78
        | io_inst_0_bits_inst[31:29] == 3'h3 & io_inst_0_bits_inst[25]
        | (io_inst_0_bits_inst[31:28] == 4'hc | io_inst_0_bits_inst[31:26] == 6'h38
           | io_inst_0_bits_inst[31:27] == 5'h1d | io_inst_0_bits_inst[31:27] == 5'h1e
           | (&(io_inst_0_bits_inst[31:26]))) & decodedInsts_d_rvv_staticAluOk_widenNoEqVv
        | io_inst_0_bits_inst[31:28] == 4'hd
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_76
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_78
        & decodedInsts_d_rvv_staticAluOk_vvvMaskOk},
     {(~(|_GEN_6) | io_inst_0_bits_inst[31:27] == 5'h4
       | io_inst_0_bits_inst[31:26] == 6'ha | io_inst_0_bits_inst[31:26] == 6'h20
       | io_inst_0_bits_inst[31:26] == 6'h24 | io_inst_0_bits_inst[31:29] == 3'h5)
        & decodedInsts_d_rvv_staticAluOk_vvvMaskOk
        | (_GEN_6 == 4'h1 | io_inst_0_bits_inst[31:27] == 5'hc
           | io_inst_0_bits_inst[31:26] == 6'h1b | io_inst_0_bits_inst[31:26] == 6'h1c)
        & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_27 & io_inst_0_bits_inst[25]
        & ~(|(io_inst_0_bits_inst[19:15])) | io_inst_0_bits_inst[31:26] == 6'h13
        & (~(|(io_inst_0_bits_inst[19:15])) | io_inst_0_bits_inst[19:16] == 4'h2
           | io_inst_0_bits_inst[19:15] == 5'h10)
        & decodedInsts_d_rvv_staticAluOk_vvxMaskOk
        | _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_49
        & ((io_inst_0_bits_inst[19:17] == 3'h0 | io_inst_0_bits_inst[19:16] == 4'h3
            | io_inst_0_bits_inst[19:16] == 4'h8 | io_inst_0_bits_inst[19:16] == 4'hb
            | io_inst_0_bits_inst[19:15] == 5'h1d)
           & decodedInsts_d_rvv_staticAluOk_vvxMaskOk
           | (io_inst_0_bits_inst[19:16] == 4'h5 | io_inst_0_bits_inst[19:15] == 5'hd)
           & decodedInsts_d_rvv_staticAluOk_widenNoEqVx)
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_50
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVv},
     {decodedInsts_d_rvv_staticAluOk_opiValid}};
  wire        _decodedInsts_d_rvv_new_opcode_T_12 = io_inst_0_bits_inst[6:0] == 7'h57;
  wire        _decodedInsts_d_rvv_new_opcode_T_14 = io_inst_0_bits_inst[6:0] == 7'h77;
  wire        decodedInsts_d_rvv_ret_valid =
    _decodedInsts_d_rvv_new_opcode_T_14
      ? io_inst_0_bits_inst[6:0] == 7'h77 & io_inst_0_bits_inst[31:26] == 6'h3c
        & io_inst_0_bits_inst[25] & io_inst_0_bits_inst[9:8] == 2'h0
        & (~(|(io_inst_0_bits_inst[14:12])) & ~(io_inst_0_bits_inst[17])
           & ~(io_inst_0_bits_inst[22]) | io_inst_0_bits_inst[14:12] == 3'h1
           & ~(io_inst_0_bits_inst[15]) & ~(io_inst_0_bits_inst[20]))
      : _decodedInsts_d_rvv_new_opcode_T_12
          ? ~((io_inst_0_bits_inst[14:12] == 3'h1 | io_inst_0_bits_inst[14:12] == 3'h5)
              & (io_inst_0_bits_inst[31:29] == 3'h6 | io_inst_0_bits_inst[31:26] == 6'h38
                 | io_inst_0_bits_inst[31:26] == 6'h3c
                 | io_inst_0_bits_inst[31:26] == 6'h3d
                 | io_inst_0_bits_inst[31:26] == 6'h3e | (&(io_inst_0_bits_inst[31:26]))))
            & _GEN_7[io_inst_0_bits_inst[14:12]]
          : (decodedInsts_d_rvv_isStore | decodedInsts_d_rvv_isLoad)
            & (~(io_inst_0_bits_inst[28])
               & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h5
                  | io_inst_0_bits_inst[14:12] == 3'h6)
               & (io_inst_0_bits_inst[26]
                    ? (|_GEN_3) & (|(io_inst_0_bits_inst[25:20]))
                      & (~(decodedInsts_d_rvv_isLoad & (|(io_inst_0_bits_inst[31:29])))
                         | io_inst_0_bits_inst[11:7] != io_inst_0_bits_inst[24:20])
                    : io_inst_0_bits_inst[27]
                        ? (|_GEN_3)
                        : io_inst_0_bits_inst[24:20] == (5'h10)
                            ? decodedInsts_d_rvv_isLoad & (|_GEN_3)
                            : io_inst_0_bits_inst[24:20] == (5'hb)
                                ? io_inst_0_bits_inst[25]
                                  & ~(|(io_inst_0_bits_inst[14:12]))
                                  & _decodedInsts_d_rvv_unitStrideLegal_T_23
                                : io_inst_0_bits_inst[24:20] == (5'h8)
                                    ? io_inst_0_bits_inst[25]
                                      & (decodedInsts_d_rvv_isLoad
                                         | decodedInsts_d_rvv_isStore
                                         & ~(|(io_inst_0_bits_inst[14:12])))
                                      & (_decodedInsts_d_rvv_unitStrideLegal_T_23
                                         | io_inst_0_bits_inst[31:29] == 3'h1
                                         & ~(io_inst_0_bits_inst[7])
                                         | io_inst_0_bits_inst[31:29] == 3'h3
                                         & io_inst_0_bits_inst[8:7] == 2'h0
                                         | (&(io_inst_0_bits_inst[31:29]))
                                         & io_inst_0_bits_inst[9:7] == 3'h0)
                                    : ~(|(io_inst_0_bits_inst[24:20])) & (|_GEN_3))
               | io_inst_0_bits_inst[28] & (&(io_inst_0_bits_inst[14:12]))
               & ~(|(io_inst_0_bits_inst[11:7])) & io_inst_0_bits_inst[25]
               & io_inst_0_bits_inst[27:26] == 2'h0
               & (io_inst_0_bits_inst[31:30] == 2'h0
                  | io_inst_0_bits_inst[31:29] == 3'h2));
  wire [1:0]  decodedInsts_d_rvv_ret_bits_opcode =
    _decodedInsts_d_rvv_new_opcode_T_14 | _decodedInsts_d_rvv_new_opcode_T_12
      ? 2'h2
      : {1'h0, decodedInsts_d_rvv_isStore};
  wire [19:0] _decodedInsts_d_imm12_T_5 = {20{io_inst_1_bits_inst[31]}};
  wire [16:0] _GEN_8 =
    {io_inst_1_bits_inst[31:25], io_inst_1_bits_inst[14:12], io_inst_1_bits_inst[6:0]};
  wire        decodedInsts_1_rori = _GEN_8 == 17'hc293;
  wire [21:0] _GEN_9 =
    {io_inst_1_bits_inst[31:20], io_inst_1_bits_inst[14:12], io_inst_1_bits_inst[6:0]};
  wire        decodedInsts_1_zexth = _GEN_9 == 22'h20233;
  wire        decodedInsts_1_rev8 = _GEN_9 == 22'h1a6293;
  wire        decodedInsts_1_orcb = _GEN_9 == 22'ha1e93;
  wire        decodedInsts_1_ror = _GEN_8 == 17'hc2b3;
  wire        decodedInsts_1_rol = _GEN_8 == 17'hc0b3;
  wire        decodedInsts_1_sexth = _GEN_9 == 22'h181493;
  wire        decodedInsts_1_sextb = _GEN_9 == 22'h181093;
  wire        decodedInsts_1_minu = _GEN_8 == 17'h16b3;
  wire        decodedInsts_1_min = _GEN_8 == 17'h1633;
  wire        decodedInsts_1_maxu = _GEN_8 == 17'h17b3;
  wire        decodedInsts_1_max = _GEN_8 == 17'h1733;
  wire        decodedInsts_1_cpop = _GEN_9 == 22'h180893;
  wire        decodedInsts_1_ctz = _GEN_9 == 22'h180493;
  wire        decodedInsts_1_clz = _GEN_9 == 22'h180093;
  wire        decodedInsts_1_xnor = _GEN_8 == 17'h8233;
  wire        decodedInsts_1_orn = _GEN_8 == 17'h8333;
  wire        decodedInsts_1_andn = _GEN_8 == 17'h83b3;
  wire        decodedInsts_1_mulhu = _GEN_8 == 17'h5b3;
  wire        decodedInsts_1_mulhsu = _GEN_8 == 17'h533;
  wire        decodedInsts_1_mulh = _GEN_8 == 17'h4b3;
  wire        decodedInsts_1_mul = _GEN_8 == 17'h433;
  wire        decodedInsts_1_sra = _GEN_8 == 17'h82b3;
  wire        decodedInsts_1_srl = _GEN_8 == 17'h2b3;
  wire        decodedInsts_1_sll = _GEN_8 == 17'hb3;
  wire        decodedInsts_1_and = _GEN_8 == 17'h3b3;
  wire        decodedInsts_1_or = _GEN_8 == 17'h333;
  wire        decodedInsts_1_xor = _GEN_8 == 17'h233;
  wire        decodedInsts_1_sltu = _GEN_8 == 17'h1b3;
  wire        decodedInsts_1_slt = _GEN_8 == 17'h133;
  wire        decodedInsts_1_sub = _GEN_8 == 17'h8033;
  wire        decodedInsts_1_add = _GEN_8 == 17'h33;
  wire        decodedInsts_1_srai = _GEN_8 == 17'h8293;
  wire        decodedInsts_1_srli = _GEN_8 == 17'h293;
  wire        decodedInsts_1_slli = _GEN_8 == 17'h93;
  wire [9:0]  _GEN_10 = {io_inst_1_bits_inst[14:12], io_inst_1_bits_inst[6:0]};
  wire        decodedInsts_1_andi = _GEN_10 == 10'h393;
  wire        decodedInsts_1_ori = _GEN_10 == 10'h313;
  wire        decodedInsts_1_xori = _GEN_10 == 10'h213;
  wire        decodedInsts_1_sltiu = _GEN_10 == 10'h193;
  wire        decodedInsts_1_slti = _GEN_10 == 10'h113;
  wire        decodedInsts_1_addi = _GEN_10 == 10'h13;
  wire        decodedInsts_1_sw = _GEN_10 == 10'h123;
  wire        decodedInsts_1_sh = _GEN_10 == 10'ha3;
  wire        decodedInsts_1_sb = _GEN_10 == 10'h23;
  wire        decodedInsts_1_lhu = _GEN_10 == 10'h283;
  wire        decodedInsts_1_lbu = _GEN_10 == 10'h203;
  wire        decodedInsts_1_lw = _GEN_10 == 10'h103;
  wire        decodedInsts_1_lh = _GEN_10 == 10'h83;
  wire        decodedInsts_1_lb = _GEN_10 == 10'h3;
  wire        decodedInsts_1_bgeu = _GEN_10 == 10'h3e3;
  wire        decodedInsts_1_bltu = _GEN_10 == 10'h363;
  wire        decodedInsts_1_bge = _GEN_10 == 10'h2e3;
  wire        decodedInsts_1_blt = _GEN_10 == 10'h263;
  wire        decodedInsts_1_bne = _GEN_10 == 10'he3;
  wire        decodedInsts_1_beq = _GEN_10 == 10'h63;
  wire        decodedInsts_1_jalr = _GEN_10 == 10'h67;
  wire        decodedInsts_1_jal = io_inst_1_bits_inst[6:0] == 7'h6f;
  wire        decodedInsts_1_auipc = io_inst_1_bits_inst[6:0] == 7'h17;
  wire        decodedInsts_1_lui = io_inst_1_bits_inst[6:0] == 7'h37;
  wire        decodedInsts_d_rvv_isLoad_1 = io_inst_1_bits_inst[6:0] == 7'h7;
  wire        decodedInsts_d_rvv_isStore_1 = io_inst_1_bits_inst[6:0] == 7'h27;
  wire [5:0]  _GEN_11 = {io_inst_1_bits_inst[25], io_inst_1_bits_inst[11:7]};
  wire        _decodedInsts_d_rvv_unitStrideLegal_T_56 =
    io_inst_1_bits_inst[31:29] == 3'h0;
  wire [5:0]  _GEN_12 = {io_inst_1_bits_inst[25], io_inst_1_bits_inst[19:15]};
  wire        decodedInsts_d_rvv_staticAluOk_vvxMaskOk_1 =
    (|_GEN_11) & (|(io_inst_1_bits_inst[25:20]));
  wire        decodedInsts_d_rvv_staticAluOk_vvvMaskOk_1 =
    decodedInsts_d_rvv_staticAluOk_vvxMaskOk_1 & (|_GEN_12);
  wire        decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_1 =
    (|(io_inst_1_bits_inst[25:20])) & (|_GEN_12);
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_128 =
    io_inst_1_bits_inst[11:7] != io_inst_1_bits_inst[24:20];
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_157 =
    io_inst_1_bits_inst[11:7] != io_inst_1_bits_inst[19:15];
  wire        decodedInsts_d_rvv_staticAluOk_widenNoEqVv_1 =
    _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_128
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_157
    & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_1;
  wire        decodedInsts_d_rvv_staticAluOk_widenNoEqVx_1 =
    _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_128
    & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_1;
  wire        _GEN_13 = (|(io_inst_1_bits_inst[14:12])) | (|_GEN_12);
  wire        decodedInsts_d_rvv_staticAluOk_opiMaskOk_1 =
    _GEN_13 & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_1;
  wire        decodedInsts_d_rvv_staticAluOk_opiSrcMask_1 =
    _GEN_13 & (|(io_inst_1_bits_inst[25:20]));
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_159 =
    io_inst_1_bits_inst[19:15] != io_inst_1_bits_inst[24:20];
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_79 =
    io_inst_1_bits_inst[31:26] == 6'h10;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_128 =
    io_inst_1_bits_inst[31:26] == 6'h12;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_84 =
    io_inst_1_bits_inst[31:26] == 6'h17;
  wire        decodedInsts_d_rvv_staticAluOk_opiValid_1 =
    (io_inst_1_bits_inst[31:26] == 6'h0 | io_inst_1_bits_inst[31:26] == 6'h9
     | io_inst_1_bits_inst[31:27] == 5'h5 | io_inst_1_bits_inst[31:27] == 5'h10
     | io_inst_1_bits_inst[31:26] == 6'h25 | io_inst_1_bits_inst[31:28] == 4'ha)
    & decodedInsts_d_rvv_staticAluOk_opiMaskOk_1 | ~(io_inst_1_bits_inst[12])
    & (io_inst_1_bits_inst[31:26] == 6'h2 | io_inst_1_bits_inst[31:28] == 4'h1
       | io_inst_1_bits_inst[31:27] == 5'h11 | io_inst_1_bits_inst[31:26] == 6'h27)
    & decodedInsts_d_rvv_staticAluOk_opiMaskOk_1 | (|(io_inst_1_bits_inst[14:12]))
    & (io_inst_1_bits_inst[31:26] == 6'h3 | io_inst_1_bits_inst[31:26] == 6'hf
       | io_inst_1_bits_inst[31:28] == 4'hb) & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_1
    | ~(|(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:28] == 4'hb
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_159
    & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_1
    | (io_inst_1_bits_inst[31:26] == 6'hc | io_inst_1_bits_inst[31:26] == 6'he)
    & ((|(io_inst_1_bits_inst[14:12]))
         ? decodedInsts_d_rvv_staticAluOk_widenNoEqVx_1
         : decodedInsts_d_rvv_staticAluOk_widenNoEqVv_1)
    | (_decodedInsts_d_rvv_staticAluOk_opfvfValid_T_79 | ~(io_inst_1_bits_inst[12])
       & _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_128) & ~(io_inst_1_bits_inst[25])
    & (|(io_inst_1_bits_inst[11:7])) & decodedInsts_d_rvv_staticAluOk_opiSrcMask_1
    | (io_inst_1_bits_inst[31:26] == 6'h11 | io_inst_1_bits_inst[31:27] == 5'hc
       | io_inst_1_bits_inst[31:27] == 5'he) & decodedInsts_d_rvv_staticAluOk_opiSrcMask_1
    | (~(io_inst_1_bits_inst[12])
       & (io_inst_1_bits_inst[31:26] == 6'h13 | io_inst_1_bits_inst[31:27] == 5'hd)
       | (|(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:27] == 5'hf)
    & decodedInsts_d_rvv_staticAluOk_opiSrcMask_1
    | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_84
    & (~(io_inst_1_bits_inst[25]) & (|(io_inst_1_bits_inst[11:7]))
       & decodedInsts_d_rvv_staticAluOk_opiSrcMask_1 | io_inst_1_bits_inst[25]
       & ~(|(io_inst_1_bits_inst[24:20]))) | ~(|(io_inst_1_bits_inst[14:12]))
    & io_inst_1_bits_inst[31:27] == 5'h18
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_159
    & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_1 | io_inst_1_bits_inst[12]
    & io_inst_1_bits_inst[31:26] == 6'h27 & io_inst_1_bits_inst[25]
    & (~(|(io_inst_1_bits_inst[19:15])) | io_inst_1_bits_inst[19:15] == 5'h1
       | io_inst_1_bits_inst[19:15] == 5'h3 | io_inst_1_bits_inst[19:15] == 5'h7)
    & ((io_inst_1_bits_inst[11:7] | io_inst_1_bits_inst[24:20])
       & io_inst_1_bits_inst[19:15]) == 5'h0;
  wire [3:0]  _GEN_14 = {io_inst_1_bits_inst[31:29], io_inst_1_bits_inst[26]};
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_76 =
    io_inst_1_bits_inst[31:26] == 6'he;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_102 =
    io_inst_1_bits_inst[31:26] == 6'h3b;
  wire [7:0]  _GEN_15 =
    {{~(io_inst_1_bits_inst[31]) | (&(io_inst_1_bits_inst[31:30]))
        | io_inst_1_bits_inst[31:25] == 7'h40 | io_inst_1_bits_inst[31:25] == 7'h42
        & ~(|(io_inst_1_bits_inst[11:7])) | io_inst_1_bits_inst[31:25] == 7'h44
        & (io_inst_1_bits_inst[24:21] == 4'h0 | io_inst_1_bits_inst[24:20] == 5'h2)
        | io_inst_1_bits_inst[31:29] == 3'h4 & io_inst_1_bits_inst[27:25] == 3'h4
        & io_inst_1_bits_inst[22:20] == 3'h4 & io_inst_1_bits_inst[19:17] == 3'h0
        & ~(|(io_inst_1_bits_inst[11:7]))},
     {(io_inst_1_bits_inst[31:28] == 4'h2 | io_inst_1_bits_inst[31:26] == 6'hf
       | io_inst_1_bits_inst[31:29] == 3'h4 | _GEN_14 == 4'hb
       | io_inst_1_bits_inst[31:28] == 4'hd) & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_1
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_76
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_1
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_79 & io_inst_1_bits_inst[25]
        & (~(|(io_inst_1_bits_inst[24:20])) | io_inst_1_bits_inst[24:20] == 5'h1c
           & ~(|(io_inst_1_bits_inst[19:15])) & ~(|(io_inst_1_bits_inst[11:7]))
           | io_inst_1_bits_inst[24:20] == 5'h1e & ~(|(io_inst_1_bits_inst[19:15]))
           & ~(io_inst_1_bits_inst[7]) | (&(io_inst_1_bits_inst[24:20])))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_84 & io_inst_1_bits_inst[25]
        & ~(|(io_inst_1_bits_inst[11:7]))
        | (io_inst_1_bits_inst[31:28] == 4'hc | io_inst_1_bits_inst[31:26] == 6'h38
           | io_inst_1_bits_inst[31:27] == 5'h1d | (&(io_inst_1_bits_inst[31:28])))
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_1},
     {(~(|_GEN_14) | io_inst_1_bits_inst[31:27] == 5'h4
       | io_inst_1_bits_inst[31:26] == 6'ha | io_inst_1_bits_inst[31:26] == 6'hf
       | io_inst_1_bits_inst[31:27] == 5'h10 | io_inst_1_bits_inst[31:26] == 6'h24
       | io_inst_1_bits_inst[31:26] == 6'h27 | io_inst_1_bits_inst[31:29] == 3'h5)
        & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_1
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_76
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_1
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_79 & io_inst_1_bits_inst[25]
        & ~(|(io_inst_1_bits_inst[24:20]))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_84
        & (~(io_inst_1_bits_inst[25]) & (|(io_inst_1_bits_inst[11:7]))
           & (|(io_inst_1_bits_inst[25:20])) | io_inst_1_bits_inst[25]
           & ~(|(io_inst_1_bits_inst[24:20])))
        | (io_inst_1_bits_inst[31:27] == 5'hc | io_inst_1_bits_inst[31:26] == 6'h1b
           | io_inst_1_bits_inst[31:27] == 5'he | io_inst_1_bits_inst[31:26] == 6'h1f)
        & (|(io_inst_1_bits_inst[25:20]))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_102
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_1},
     {decodedInsts_d_rvv_staticAluOk_opiValid_1},
     {decodedInsts_d_rvv_staticAluOk_opiValid_1},
     {io_inst_1_bits_inst[31:29] == 3'h0 & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_1
        | (io_inst_1_bits_inst[31:28] == 4'h2 | io_inst_1_bits_inst[31:29] == 3'h4
           | _GEN_14 == 4'hb) & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_1
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_79
        & (io_inst_1_bits_inst[25] & ~(|(io_inst_1_bits_inst[19:15]))
           | io_inst_1_bits_inst[19:16] == 4'h8)
        | _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_128
        & io_inst_1_bits_inst[19:17] == 3'h1
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_1
        | io_inst_1_bits_inst[31:26] == 6'h14 & (|_GEN_11)
        & ((io_inst_1_bits_inst[19:15] == 5'h1 | io_inst_1_bits_inst[19:16] == 4'h1
            | io_inst_1_bits_inst[19:15] == 5'h10)
           & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_128
           | io_inst_1_bits_inst[19:15] == 5'h11 & ~(|(io_inst_1_bits_inst[24:20])))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_84 & io_inst_1_bits_inst[25]
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_128
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_157
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_159
        | io_inst_1_bits_inst[31:29] == 3'h3 & io_inst_1_bits_inst[25]
        | (io_inst_1_bits_inst[31:28] == 4'hc | io_inst_1_bits_inst[31:26] == 6'h38
           | io_inst_1_bits_inst[31:27] == 5'h1d | io_inst_1_bits_inst[31:27] == 5'h1e
           | (&(io_inst_1_bits_inst[31:26])))
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVv_1
        | io_inst_1_bits_inst[31:28] == 4'hd
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_157
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_159
        & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_1},
     {(~(|_GEN_14) | io_inst_1_bits_inst[31:27] == 5'h4
       | io_inst_1_bits_inst[31:26] == 6'ha | io_inst_1_bits_inst[31:26] == 6'h20
       | io_inst_1_bits_inst[31:26] == 6'h24 | io_inst_1_bits_inst[31:29] == 3'h5)
        & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_1
        | (_GEN_14 == 4'h1 | io_inst_1_bits_inst[31:27] == 5'hc
           | io_inst_1_bits_inst[31:26] == 6'h1b | io_inst_1_bits_inst[31:26] == 6'h1c)
        & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_1
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_79 & io_inst_1_bits_inst[25]
        & ~(|(io_inst_1_bits_inst[19:15])) | io_inst_1_bits_inst[31:26] == 6'h13
        & (~(|(io_inst_1_bits_inst[19:15])) | io_inst_1_bits_inst[19:16] == 4'h2
           | io_inst_1_bits_inst[19:15] == 5'h10)
        & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_1
        | _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_128
        & ((io_inst_1_bits_inst[19:17] == 3'h0 | io_inst_1_bits_inst[19:16] == 4'h3
            | io_inst_1_bits_inst[19:16] == 4'h8 | io_inst_1_bits_inst[19:16] == 4'hb
            | io_inst_1_bits_inst[19:15] == 5'h1d)
           & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_1
           | (io_inst_1_bits_inst[19:16] == 4'h5 | io_inst_1_bits_inst[19:15] == 5'hd)
           & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_1)
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_102
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVv_1},
     {decodedInsts_d_rvv_staticAluOk_opiValid_1}};
  wire        _decodedInsts_d_rvv_new_opcode_T_27 = io_inst_1_bits_inst[6:0] == 7'h57;
  wire        _decodedInsts_d_rvv_new_opcode_T_29 = io_inst_1_bits_inst[6:0] == 7'h77;
  wire        decodedInsts_d_rvv_ret_1_valid =
    _decodedInsts_d_rvv_new_opcode_T_29
      ? io_inst_1_bits_inst[6:0] == 7'h77 & io_inst_1_bits_inst[31:26] == 6'h3c
        & io_inst_1_bits_inst[25] & io_inst_1_bits_inst[9:8] == 2'h0
        & (~(|(io_inst_1_bits_inst[14:12])) & ~(io_inst_1_bits_inst[17])
           & ~(io_inst_1_bits_inst[22]) | io_inst_1_bits_inst[14:12] == 3'h1
           & ~(io_inst_1_bits_inst[15]) & ~(io_inst_1_bits_inst[20]))
      : _decodedInsts_d_rvv_new_opcode_T_27
          ? ~((io_inst_1_bits_inst[14:12] == 3'h1 | io_inst_1_bits_inst[14:12] == 3'h5)
              & (io_inst_1_bits_inst[31:29] == 3'h6 | io_inst_1_bits_inst[31:26] == 6'h38
                 | io_inst_1_bits_inst[31:26] == 6'h3c
                 | io_inst_1_bits_inst[31:26] == 6'h3d
                 | io_inst_1_bits_inst[31:26] == 6'h3e | (&(io_inst_1_bits_inst[31:26]))))
            & _GEN_15[io_inst_1_bits_inst[14:12]]
          : (decodedInsts_d_rvv_isStore_1 | decodedInsts_d_rvv_isLoad_1)
            & (~(io_inst_1_bits_inst[28])
               & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h5
                  | io_inst_1_bits_inst[14:12] == 3'h6)
               & (io_inst_1_bits_inst[26]
                    ? (|_GEN_11) & (|(io_inst_1_bits_inst[25:20]))
                      & (~(decodedInsts_d_rvv_isLoad_1 & (|(io_inst_1_bits_inst[31:29])))
                         | io_inst_1_bits_inst[11:7] != io_inst_1_bits_inst[24:20])
                    : io_inst_1_bits_inst[27]
                        ? (|_GEN_11)
                        : io_inst_1_bits_inst[24:20] == (5'h10)
                            ? decodedInsts_d_rvv_isLoad_1 & (|_GEN_11)
                            : io_inst_1_bits_inst[24:20] == (5'hb)
                                ? io_inst_1_bits_inst[25]
                                  & ~(|(io_inst_1_bits_inst[14:12]))
                                  & _decodedInsts_d_rvv_unitStrideLegal_T_56
                                : io_inst_1_bits_inst[24:20] == (5'h8)
                                    ? io_inst_1_bits_inst[25]
                                      & (decodedInsts_d_rvv_isLoad_1
                                         | decodedInsts_d_rvv_isStore_1
                                         & ~(|(io_inst_1_bits_inst[14:12])))
                                      & (_decodedInsts_d_rvv_unitStrideLegal_T_56
                                         | io_inst_1_bits_inst[31:29] == 3'h1
                                         & ~(io_inst_1_bits_inst[7])
                                         | io_inst_1_bits_inst[31:29] == 3'h3
                                         & io_inst_1_bits_inst[8:7] == 2'h0
                                         | (&(io_inst_1_bits_inst[31:29]))
                                         & io_inst_1_bits_inst[9:7] == 3'h0)
                                    : ~(|(io_inst_1_bits_inst[24:20])) & (|_GEN_11))
               | io_inst_1_bits_inst[28] & (&(io_inst_1_bits_inst[14:12]))
               & ~(|(io_inst_1_bits_inst[11:7])) & io_inst_1_bits_inst[25]
               & io_inst_1_bits_inst[27:26] == 2'h0
               & (io_inst_1_bits_inst[31:30] == 2'h0
                  | io_inst_1_bits_inst[31:29] == 3'h2));
  wire [1:0]  decodedInsts_d_rvv_ret_1_bits_opcode =
    _decodedInsts_d_rvv_new_opcode_T_29 | _decodedInsts_d_rvv_new_opcode_T_27
      ? 2'h2
      : {1'h0, decodedInsts_d_rvv_isStore_1};
  wire [19:0] _decodedInsts_d_imm12_T_9 = {20{io_inst_2_bits_inst[31]}};
  wire [16:0] _GEN_16 =
    {io_inst_2_bits_inst[31:25], io_inst_2_bits_inst[14:12], io_inst_2_bits_inst[6:0]};
  wire        decodedInsts_2_rori = _GEN_16 == 17'hc293;
  wire [21:0] _GEN_17 =
    {io_inst_2_bits_inst[31:20], io_inst_2_bits_inst[14:12], io_inst_2_bits_inst[6:0]};
  wire        decodedInsts_2_zexth = _GEN_17 == 22'h20233;
  wire        decodedInsts_2_rev8 = _GEN_17 == 22'h1a6293;
  wire        decodedInsts_2_orcb = _GEN_17 == 22'ha1e93;
  wire        decodedInsts_2_ror = _GEN_16 == 17'hc2b3;
  wire        decodedInsts_2_rol = _GEN_16 == 17'hc0b3;
  wire        decodedInsts_2_sexth = _GEN_17 == 22'h181493;
  wire        decodedInsts_2_sextb = _GEN_17 == 22'h181093;
  wire        decodedInsts_2_minu = _GEN_16 == 17'h16b3;
  wire        decodedInsts_2_min = _GEN_16 == 17'h1633;
  wire        decodedInsts_2_maxu = _GEN_16 == 17'h17b3;
  wire        decodedInsts_2_max = _GEN_16 == 17'h1733;
  wire        decodedInsts_2_cpop = _GEN_17 == 22'h180893;
  wire        decodedInsts_2_ctz = _GEN_17 == 22'h180493;
  wire        decodedInsts_2_clz = _GEN_17 == 22'h180093;
  wire        decodedInsts_2_xnor = _GEN_16 == 17'h8233;
  wire        decodedInsts_2_orn = _GEN_16 == 17'h8333;
  wire        decodedInsts_2_andn = _GEN_16 == 17'h83b3;
  wire        decodedInsts_2_mulhu = _GEN_16 == 17'h5b3;
  wire        decodedInsts_2_mulhsu = _GEN_16 == 17'h533;
  wire        decodedInsts_2_mulh = _GEN_16 == 17'h4b3;
  wire        decodedInsts_2_mul = _GEN_16 == 17'h433;
  wire        decodedInsts_2_sra = _GEN_16 == 17'h82b3;
  wire        decodedInsts_2_srl = _GEN_16 == 17'h2b3;
  wire        decodedInsts_2_sll = _GEN_16 == 17'hb3;
  wire        decodedInsts_2_and = _GEN_16 == 17'h3b3;
  wire        decodedInsts_2_or = _GEN_16 == 17'h333;
  wire        decodedInsts_2_xor = _GEN_16 == 17'h233;
  wire        decodedInsts_2_sltu = _GEN_16 == 17'h1b3;
  wire        decodedInsts_2_slt = _GEN_16 == 17'h133;
  wire        decodedInsts_2_sub = _GEN_16 == 17'h8033;
  wire        decodedInsts_2_add = _GEN_16 == 17'h33;
  wire        decodedInsts_2_srai = _GEN_16 == 17'h8293;
  wire        decodedInsts_2_srli = _GEN_16 == 17'h293;
  wire        decodedInsts_2_slli = _GEN_16 == 17'h93;
  wire [9:0]  _GEN_18 = {io_inst_2_bits_inst[14:12], io_inst_2_bits_inst[6:0]};
  wire        decodedInsts_2_andi = _GEN_18 == 10'h393;
  wire        decodedInsts_2_ori = _GEN_18 == 10'h313;
  wire        decodedInsts_2_xori = _GEN_18 == 10'h213;
  wire        decodedInsts_2_sltiu = _GEN_18 == 10'h193;
  wire        decodedInsts_2_slti = _GEN_18 == 10'h113;
  wire        decodedInsts_2_addi = _GEN_18 == 10'h13;
  wire        decodedInsts_2_sw = _GEN_18 == 10'h123;
  wire        decodedInsts_2_sh = _GEN_18 == 10'ha3;
  wire        decodedInsts_2_sb = _GEN_18 == 10'h23;
  wire        decodedInsts_2_lhu = _GEN_18 == 10'h283;
  wire        decodedInsts_2_lbu = _GEN_18 == 10'h203;
  wire        decodedInsts_2_lw = _GEN_18 == 10'h103;
  wire        decodedInsts_2_lh = _GEN_18 == 10'h83;
  wire        decodedInsts_2_lb = _GEN_18 == 10'h3;
  wire        decodedInsts_2_bgeu = _GEN_18 == 10'h3e3;
  wire        decodedInsts_2_bltu = _GEN_18 == 10'h363;
  wire        decodedInsts_2_bge = _GEN_18 == 10'h2e3;
  wire        decodedInsts_2_blt = _GEN_18 == 10'h263;
  wire        decodedInsts_2_bne = _GEN_18 == 10'he3;
  wire        decodedInsts_2_beq = _GEN_18 == 10'h63;
  wire        decodedInsts_2_jalr = _GEN_18 == 10'h67;
  wire        decodedInsts_2_jal = io_inst_2_bits_inst[6:0] == 7'h6f;
  wire        decodedInsts_2_auipc = io_inst_2_bits_inst[6:0] == 7'h17;
  wire        decodedInsts_2_lui = io_inst_2_bits_inst[6:0] == 7'h37;
  wire        decodedInsts_d_rvv_isLoad_2 = io_inst_2_bits_inst[6:0] == 7'h7;
  wire        decodedInsts_d_rvv_isStore_2 = io_inst_2_bits_inst[6:0] == 7'h27;
  wire [5:0]  _GEN_19 = {io_inst_2_bits_inst[25], io_inst_2_bits_inst[11:7]};
  wire        _decodedInsts_d_rvv_unitStrideLegal_T_89 =
    io_inst_2_bits_inst[31:29] == 3'h0;
  wire [5:0]  _GEN_20 = {io_inst_2_bits_inst[25], io_inst_2_bits_inst[19:15]};
  wire        decodedInsts_d_rvv_staticAluOk_vvxMaskOk_2 =
    (|_GEN_19) & (|(io_inst_2_bits_inst[25:20]));
  wire        decodedInsts_d_rvv_staticAluOk_vvvMaskOk_2 =
    decodedInsts_d_rvv_staticAluOk_vvxMaskOk_2 & (|_GEN_20);
  wire        decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_2 =
    (|(io_inst_2_bits_inst[25:20])) & (|_GEN_20);
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_209 =
    io_inst_2_bits_inst[11:7] != io_inst_2_bits_inst[24:20];
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_238 =
    io_inst_2_bits_inst[11:7] != io_inst_2_bits_inst[19:15];
  wire        decodedInsts_d_rvv_staticAluOk_widenNoEqVv_2 =
    _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_209
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_238
    & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_2;
  wire        decodedInsts_d_rvv_staticAluOk_widenNoEqVx_2 =
    _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_209
    & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_2;
  wire        _GEN_21 = (|(io_inst_2_bits_inst[14:12])) | (|_GEN_20);
  wire        decodedInsts_d_rvv_staticAluOk_opiMaskOk_2 =
    _GEN_21 & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_2;
  wire        decodedInsts_d_rvv_staticAluOk_opiSrcMask_2 =
    _GEN_21 & (|(io_inst_2_bits_inst[25:20]));
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_240 =
    io_inst_2_bits_inst[19:15] != io_inst_2_bits_inst[24:20];
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_131 =
    io_inst_2_bits_inst[31:26] == 6'h10;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_207 =
    io_inst_2_bits_inst[31:26] == 6'h12;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_136 =
    io_inst_2_bits_inst[31:26] == 6'h17;
  wire        decodedInsts_d_rvv_staticAluOk_opiValid_2 =
    (io_inst_2_bits_inst[31:26] == 6'h0 | io_inst_2_bits_inst[31:26] == 6'h9
     | io_inst_2_bits_inst[31:27] == 5'h5 | io_inst_2_bits_inst[31:27] == 5'h10
     | io_inst_2_bits_inst[31:26] == 6'h25 | io_inst_2_bits_inst[31:28] == 4'ha)
    & decodedInsts_d_rvv_staticAluOk_opiMaskOk_2 | ~(io_inst_2_bits_inst[12])
    & (io_inst_2_bits_inst[31:26] == 6'h2 | io_inst_2_bits_inst[31:28] == 4'h1
       | io_inst_2_bits_inst[31:27] == 5'h11 | io_inst_2_bits_inst[31:26] == 6'h27)
    & decodedInsts_d_rvv_staticAluOk_opiMaskOk_2 | (|(io_inst_2_bits_inst[14:12]))
    & (io_inst_2_bits_inst[31:26] == 6'h3 | io_inst_2_bits_inst[31:26] == 6'hf
       | io_inst_2_bits_inst[31:28] == 4'hb) & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_2
    | ~(|(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:28] == 4'hb
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_240
    & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_2
    | (io_inst_2_bits_inst[31:26] == 6'hc | io_inst_2_bits_inst[31:26] == 6'he)
    & ((|(io_inst_2_bits_inst[14:12]))
         ? decodedInsts_d_rvv_staticAluOk_widenNoEqVx_2
         : decodedInsts_d_rvv_staticAluOk_widenNoEqVv_2)
    | (_decodedInsts_d_rvv_staticAluOk_opfvfValid_T_131 | ~(io_inst_2_bits_inst[12])
       & _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_207) & ~(io_inst_2_bits_inst[25])
    & (|(io_inst_2_bits_inst[11:7])) & decodedInsts_d_rvv_staticAluOk_opiSrcMask_2
    | (io_inst_2_bits_inst[31:26] == 6'h11 | io_inst_2_bits_inst[31:27] == 5'hc
       | io_inst_2_bits_inst[31:27] == 5'he) & decodedInsts_d_rvv_staticAluOk_opiSrcMask_2
    | (~(io_inst_2_bits_inst[12])
       & (io_inst_2_bits_inst[31:26] == 6'h13 | io_inst_2_bits_inst[31:27] == 5'hd)
       | (|(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:27] == 5'hf)
    & decodedInsts_d_rvv_staticAluOk_opiSrcMask_2
    | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_136
    & (~(io_inst_2_bits_inst[25]) & (|(io_inst_2_bits_inst[11:7]))
       & decodedInsts_d_rvv_staticAluOk_opiSrcMask_2 | io_inst_2_bits_inst[25]
       & ~(|(io_inst_2_bits_inst[24:20]))) | ~(|(io_inst_2_bits_inst[14:12]))
    & io_inst_2_bits_inst[31:27] == 5'h18
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_240
    & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_2 | io_inst_2_bits_inst[12]
    & io_inst_2_bits_inst[31:26] == 6'h27 & io_inst_2_bits_inst[25]
    & (~(|(io_inst_2_bits_inst[19:15])) | io_inst_2_bits_inst[19:15] == 5'h1
       | io_inst_2_bits_inst[19:15] == 5'h3 | io_inst_2_bits_inst[19:15] == 5'h7)
    & ((io_inst_2_bits_inst[11:7] | io_inst_2_bits_inst[24:20])
       & io_inst_2_bits_inst[19:15]) == 5'h0;
  wire [3:0]  _GEN_22 = {io_inst_2_bits_inst[31:29], io_inst_2_bits_inst[26]};
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_128 =
    io_inst_2_bits_inst[31:26] == 6'he;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_154 =
    io_inst_2_bits_inst[31:26] == 6'h3b;
  wire [7:0]  _GEN_23 =
    {{~(io_inst_2_bits_inst[31]) | (&(io_inst_2_bits_inst[31:30]))
        | io_inst_2_bits_inst[31:25] == 7'h40 | io_inst_2_bits_inst[31:25] == 7'h42
        & ~(|(io_inst_2_bits_inst[11:7])) | io_inst_2_bits_inst[31:25] == 7'h44
        & (io_inst_2_bits_inst[24:21] == 4'h0 | io_inst_2_bits_inst[24:20] == 5'h2)
        | io_inst_2_bits_inst[31:29] == 3'h4 & io_inst_2_bits_inst[27:25] == 3'h4
        & io_inst_2_bits_inst[22:20] == 3'h4 & io_inst_2_bits_inst[19:17] == 3'h0
        & ~(|(io_inst_2_bits_inst[11:7]))},
     {(io_inst_2_bits_inst[31:28] == 4'h2 | io_inst_2_bits_inst[31:26] == 6'hf
       | io_inst_2_bits_inst[31:29] == 3'h4 | _GEN_22 == 4'hb
       | io_inst_2_bits_inst[31:28] == 4'hd) & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_2
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_128
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_2
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_131 & io_inst_2_bits_inst[25]
        & (~(|(io_inst_2_bits_inst[24:20])) | io_inst_2_bits_inst[24:20] == 5'h1c
           & ~(|(io_inst_2_bits_inst[19:15])) & ~(|(io_inst_2_bits_inst[11:7]))
           | io_inst_2_bits_inst[24:20] == 5'h1e & ~(|(io_inst_2_bits_inst[19:15]))
           & ~(io_inst_2_bits_inst[7]) | (&(io_inst_2_bits_inst[24:20])))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_136 & io_inst_2_bits_inst[25]
        & ~(|(io_inst_2_bits_inst[11:7]))
        | (io_inst_2_bits_inst[31:28] == 4'hc | io_inst_2_bits_inst[31:26] == 6'h38
           | io_inst_2_bits_inst[31:27] == 5'h1d | (&(io_inst_2_bits_inst[31:28])))
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_2},
     {(~(|_GEN_22) | io_inst_2_bits_inst[31:27] == 5'h4
       | io_inst_2_bits_inst[31:26] == 6'ha | io_inst_2_bits_inst[31:26] == 6'hf
       | io_inst_2_bits_inst[31:27] == 5'h10 | io_inst_2_bits_inst[31:26] == 6'h24
       | io_inst_2_bits_inst[31:26] == 6'h27 | io_inst_2_bits_inst[31:29] == 3'h5)
        & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_2
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_128
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_2
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_131 & io_inst_2_bits_inst[25]
        & ~(|(io_inst_2_bits_inst[24:20]))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_136
        & (~(io_inst_2_bits_inst[25]) & (|(io_inst_2_bits_inst[11:7]))
           & (|(io_inst_2_bits_inst[25:20])) | io_inst_2_bits_inst[25]
           & ~(|(io_inst_2_bits_inst[24:20])))
        | (io_inst_2_bits_inst[31:27] == 5'hc | io_inst_2_bits_inst[31:26] == 6'h1b
           | io_inst_2_bits_inst[31:27] == 5'he | io_inst_2_bits_inst[31:26] == 6'h1f)
        & (|(io_inst_2_bits_inst[25:20]))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_154
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_2},
     {decodedInsts_d_rvv_staticAluOk_opiValid_2},
     {decodedInsts_d_rvv_staticAluOk_opiValid_2},
     {io_inst_2_bits_inst[31:29] == 3'h0 & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_2
        | (io_inst_2_bits_inst[31:28] == 4'h2 | io_inst_2_bits_inst[31:29] == 3'h4
           | _GEN_22 == 4'hb) & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_2
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_131
        & (io_inst_2_bits_inst[25] & ~(|(io_inst_2_bits_inst[19:15]))
           | io_inst_2_bits_inst[19:16] == 4'h8)
        | _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_207
        & io_inst_2_bits_inst[19:17] == 3'h1
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_2
        | io_inst_2_bits_inst[31:26] == 6'h14 & (|_GEN_19)
        & ((io_inst_2_bits_inst[19:15] == 5'h1 | io_inst_2_bits_inst[19:16] == 4'h1
            | io_inst_2_bits_inst[19:15] == 5'h10)
           & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_209
           | io_inst_2_bits_inst[19:15] == 5'h11 & ~(|(io_inst_2_bits_inst[24:20])))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_136 & io_inst_2_bits_inst[25]
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_209
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_238
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_240
        | io_inst_2_bits_inst[31:29] == 3'h3 & io_inst_2_bits_inst[25]
        | (io_inst_2_bits_inst[31:28] == 4'hc | io_inst_2_bits_inst[31:26] == 6'h38
           | io_inst_2_bits_inst[31:27] == 5'h1d | io_inst_2_bits_inst[31:27] == 5'h1e
           | (&(io_inst_2_bits_inst[31:26])))
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVv_2
        | io_inst_2_bits_inst[31:28] == 4'hd
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_238
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_240
        & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_2},
     {(~(|_GEN_22) | io_inst_2_bits_inst[31:27] == 5'h4
       | io_inst_2_bits_inst[31:26] == 6'ha | io_inst_2_bits_inst[31:26] == 6'h20
       | io_inst_2_bits_inst[31:26] == 6'h24 | io_inst_2_bits_inst[31:29] == 3'h5)
        & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_2
        | (_GEN_22 == 4'h1 | io_inst_2_bits_inst[31:27] == 5'hc
           | io_inst_2_bits_inst[31:26] == 6'h1b | io_inst_2_bits_inst[31:26] == 6'h1c)
        & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_2
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_131 & io_inst_2_bits_inst[25]
        & ~(|(io_inst_2_bits_inst[19:15])) | io_inst_2_bits_inst[31:26] == 6'h13
        & (~(|(io_inst_2_bits_inst[19:15])) | io_inst_2_bits_inst[19:16] == 4'h2
           | io_inst_2_bits_inst[19:15] == 5'h10)
        & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_2
        | _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_207
        & ((io_inst_2_bits_inst[19:17] == 3'h0 | io_inst_2_bits_inst[19:16] == 4'h3
            | io_inst_2_bits_inst[19:16] == 4'h8 | io_inst_2_bits_inst[19:16] == 4'hb
            | io_inst_2_bits_inst[19:15] == 5'h1d)
           & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_2
           | (io_inst_2_bits_inst[19:16] == 4'h5 | io_inst_2_bits_inst[19:15] == 5'hd)
           & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_2)
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_154
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVv_2},
     {decodedInsts_d_rvv_staticAluOk_opiValid_2}};
  wire        _decodedInsts_d_rvv_new_opcode_T_42 = io_inst_2_bits_inst[6:0] == 7'h57;
  wire        _decodedInsts_d_rvv_new_opcode_T_44 = io_inst_2_bits_inst[6:0] == 7'h77;
  wire        decodedInsts_d_rvv_ret_2_valid =
    _decodedInsts_d_rvv_new_opcode_T_44
      ? io_inst_2_bits_inst[6:0] == 7'h77 & io_inst_2_bits_inst[31:26] == 6'h3c
        & io_inst_2_bits_inst[25] & io_inst_2_bits_inst[9:8] == 2'h0
        & (~(|(io_inst_2_bits_inst[14:12])) & ~(io_inst_2_bits_inst[17])
           & ~(io_inst_2_bits_inst[22]) | io_inst_2_bits_inst[14:12] == 3'h1
           & ~(io_inst_2_bits_inst[15]) & ~(io_inst_2_bits_inst[20]))
      : _decodedInsts_d_rvv_new_opcode_T_42
          ? ~((io_inst_2_bits_inst[14:12] == 3'h1 | io_inst_2_bits_inst[14:12] == 3'h5)
              & (io_inst_2_bits_inst[31:29] == 3'h6 | io_inst_2_bits_inst[31:26] == 6'h38
                 | io_inst_2_bits_inst[31:26] == 6'h3c
                 | io_inst_2_bits_inst[31:26] == 6'h3d
                 | io_inst_2_bits_inst[31:26] == 6'h3e | (&(io_inst_2_bits_inst[31:26]))))
            & _GEN_23[io_inst_2_bits_inst[14:12]]
          : (decodedInsts_d_rvv_isStore_2 | decodedInsts_d_rvv_isLoad_2)
            & (~(io_inst_2_bits_inst[28])
               & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h5
                  | io_inst_2_bits_inst[14:12] == 3'h6)
               & (io_inst_2_bits_inst[26]
                    ? (|_GEN_19) & (|(io_inst_2_bits_inst[25:20]))
                      & (~(decodedInsts_d_rvv_isLoad_2 & (|(io_inst_2_bits_inst[31:29])))
                         | io_inst_2_bits_inst[11:7] != io_inst_2_bits_inst[24:20])
                    : io_inst_2_bits_inst[27]
                        ? (|_GEN_19)
                        : io_inst_2_bits_inst[24:20] == (5'h10)
                            ? decodedInsts_d_rvv_isLoad_2 & (|_GEN_19)
                            : io_inst_2_bits_inst[24:20] == (5'hb)
                                ? io_inst_2_bits_inst[25]
                                  & ~(|(io_inst_2_bits_inst[14:12]))
                                  & _decodedInsts_d_rvv_unitStrideLegal_T_89
                                : io_inst_2_bits_inst[24:20] == (5'h8)
                                    ? io_inst_2_bits_inst[25]
                                      & (decodedInsts_d_rvv_isLoad_2
                                         | decodedInsts_d_rvv_isStore_2
                                         & ~(|(io_inst_2_bits_inst[14:12])))
                                      & (_decodedInsts_d_rvv_unitStrideLegal_T_89
                                         | io_inst_2_bits_inst[31:29] == 3'h1
                                         & ~(io_inst_2_bits_inst[7])
                                         | io_inst_2_bits_inst[31:29] == 3'h3
                                         & io_inst_2_bits_inst[8:7] == 2'h0
                                         | (&(io_inst_2_bits_inst[31:29]))
                                         & io_inst_2_bits_inst[9:7] == 3'h0)
                                    : ~(|(io_inst_2_bits_inst[24:20])) & (|_GEN_19))
               | io_inst_2_bits_inst[28] & (&(io_inst_2_bits_inst[14:12]))
               & ~(|(io_inst_2_bits_inst[11:7])) & io_inst_2_bits_inst[25]
               & io_inst_2_bits_inst[27:26] == 2'h0
               & (io_inst_2_bits_inst[31:30] == 2'h0
                  | io_inst_2_bits_inst[31:29] == 3'h2));
  wire [1:0]  decodedInsts_d_rvv_ret_2_bits_opcode =
    _decodedInsts_d_rvv_new_opcode_T_44 | _decodedInsts_d_rvv_new_opcode_T_42
      ? 2'h2
      : {1'h0, decodedInsts_d_rvv_isStore_2};
  wire [19:0] _decodedInsts_d_imm12_T_13 = {20{io_inst_3_bits_inst[31]}};
  wire [16:0] _GEN_24 =
    {io_inst_3_bits_inst[31:25], io_inst_3_bits_inst[14:12], io_inst_3_bits_inst[6:0]};
  wire        decodedInsts_3_rori = _GEN_24 == 17'hc293;
  wire [21:0] _GEN_25 =
    {io_inst_3_bits_inst[31:20], io_inst_3_bits_inst[14:12], io_inst_3_bits_inst[6:0]};
  wire        decodedInsts_3_zexth = _GEN_25 == 22'h20233;
  wire        decodedInsts_3_rev8 = _GEN_25 == 22'h1a6293;
  wire        decodedInsts_3_orcb = _GEN_25 == 22'ha1e93;
  wire        decodedInsts_3_ror = _GEN_24 == 17'hc2b3;
  wire        decodedInsts_3_rol = _GEN_24 == 17'hc0b3;
  wire        decodedInsts_3_sexth = _GEN_25 == 22'h181493;
  wire        decodedInsts_3_sextb = _GEN_25 == 22'h181093;
  wire        decodedInsts_3_minu = _GEN_24 == 17'h16b3;
  wire        decodedInsts_3_min = _GEN_24 == 17'h1633;
  wire        decodedInsts_3_maxu = _GEN_24 == 17'h17b3;
  wire        decodedInsts_3_max = _GEN_24 == 17'h1733;
  wire        decodedInsts_3_cpop = _GEN_25 == 22'h180893;
  wire        decodedInsts_3_ctz = _GEN_25 == 22'h180493;
  wire        decodedInsts_3_clz = _GEN_25 == 22'h180093;
  wire        decodedInsts_3_xnor = _GEN_24 == 17'h8233;
  wire        decodedInsts_3_orn = _GEN_24 == 17'h8333;
  wire        decodedInsts_3_andn = _GEN_24 == 17'h83b3;
  wire        decodedInsts_3_mulhu = _GEN_24 == 17'h5b3;
  wire        decodedInsts_3_mulhsu = _GEN_24 == 17'h533;
  wire        decodedInsts_3_mulh = _GEN_24 == 17'h4b3;
  wire        decodedInsts_3_mul = _GEN_24 == 17'h433;
  wire        decodedInsts_3_sra = _GEN_24 == 17'h82b3;
  wire        decodedInsts_3_srl = _GEN_24 == 17'h2b3;
  wire        decodedInsts_3_sll = _GEN_24 == 17'hb3;
  wire        decodedInsts_3_and = _GEN_24 == 17'h3b3;
  wire        decodedInsts_3_or = _GEN_24 == 17'h333;
  wire        decodedInsts_3_xor = _GEN_24 == 17'h233;
  wire        decodedInsts_3_sltu = _GEN_24 == 17'h1b3;
  wire        decodedInsts_3_slt = _GEN_24 == 17'h133;
  wire        decodedInsts_3_sub = _GEN_24 == 17'h8033;
  wire        decodedInsts_3_add = _GEN_24 == 17'h33;
  wire        decodedInsts_3_srai = _GEN_24 == 17'h8293;
  wire        decodedInsts_3_srli = _GEN_24 == 17'h293;
  wire        decodedInsts_3_slli = _GEN_24 == 17'h93;
  wire [9:0]  _GEN_26 = {io_inst_3_bits_inst[14:12], io_inst_3_bits_inst[6:0]};
  wire        decodedInsts_3_andi = _GEN_26 == 10'h393;
  wire        decodedInsts_3_ori = _GEN_26 == 10'h313;
  wire        decodedInsts_3_xori = _GEN_26 == 10'h213;
  wire        decodedInsts_3_sltiu = _GEN_26 == 10'h193;
  wire        decodedInsts_3_slti = _GEN_26 == 10'h113;
  wire        decodedInsts_3_addi = _GEN_26 == 10'h13;
  wire        decodedInsts_3_sw = _GEN_26 == 10'h123;
  wire        decodedInsts_3_sh = _GEN_26 == 10'ha3;
  wire        decodedInsts_3_sb = _GEN_26 == 10'h23;
  wire        decodedInsts_3_lhu = _GEN_26 == 10'h283;
  wire        decodedInsts_3_lbu = _GEN_26 == 10'h203;
  wire        decodedInsts_3_lw = _GEN_26 == 10'h103;
  wire        decodedInsts_3_lh = _GEN_26 == 10'h83;
  wire        decodedInsts_3_lb = _GEN_26 == 10'h3;
  wire        decodedInsts_3_bgeu = _GEN_26 == 10'h3e3;
  wire        decodedInsts_3_bltu = _GEN_26 == 10'h363;
  wire        decodedInsts_3_bge = _GEN_26 == 10'h2e3;
  wire        decodedInsts_3_blt = _GEN_26 == 10'h263;
  wire        decodedInsts_3_bne = _GEN_26 == 10'he3;
  wire        decodedInsts_3_beq = _GEN_26 == 10'h63;
  wire        decodedInsts_3_jalr = _GEN_26 == 10'h67;
  wire        decodedInsts_3_jal = io_inst_3_bits_inst[6:0] == 7'h6f;
  wire        decodedInsts_3_auipc = io_inst_3_bits_inst[6:0] == 7'h17;
  wire        decodedInsts_3_lui = io_inst_3_bits_inst[6:0] == 7'h37;
  wire        decodedInsts_d_rvv_isLoad_3 = io_inst_3_bits_inst[6:0] == 7'h7;
  wire        decodedInsts_d_rvv_isStore_3 = io_inst_3_bits_inst[6:0] == 7'h27;
  wire [5:0]  _GEN_27 = {io_inst_3_bits_inst[25], io_inst_3_bits_inst[11:7]};
  wire        _decodedInsts_d_rvv_unitStrideLegal_T_122 =
    io_inst_3_bits_inst[31:29] == 3'h0;
  wire [5:0]  _GEN_28 = {io_inst_3_bits_inst[25], io_inst_3_bits_inst[19:15]};
  wire        decodedInsts_d_rvv_staticAluOk_vvxMaskOk_3 =
    (|_GEN_27) & (|(io_inst_3_bits_inst[25:20]));
  wire        decodedInsts_d_rvv_staticAluOk_vvvMaskOk_3 =
    decodedInsts_d_rvv_staticAluOk_vvxMaskOk_3 & (|_GEN_28);
  wire        decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_3 =
    (|(io_inst_3_bits_inst[25:20])) & (|_GEN_28);
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_290 =
    io_inst_3_bits_inst[11:7] != io_inst_3_bits_inst[24:20];
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_319 =
    io_inst_3_bits_inst[11:7] != io_inst_3_bits_inst[19:15];
  wire        decodedInsts_d_rvv_staticAluOk_widenNoEqVv_3 =
    _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_290
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_319
    & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_3;
  wire        decodedInsts_d_rvv_staticAluOk_widenNoEqVx_3 =
    _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_290
    & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_3;
  wire        _GEN_29 = (|(io_inst_3_bits_inst[14:12])) | (|_GEN_28);
  wire        decodedInsts_d_rvv_staticAluOk_opiMaskOk_3 =
    _GEN_29 & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_3;
  wire        decodedInsts_d_rvv_staticAluOk_opiSrcMask_3 =
    _GEN_29 & (|(io_inst_3_bits_inst[25:20]));
  wire        _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_321 =
    io_inst_3_bits_inst[19:15] != io_inst_3_bits_inst[24:20];
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_183 =
    io_inst_3_bits_inst[31:26] == 6'h10;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_286 =
    io_inst_3_bits_inst[31:26] == 6'h12;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_188 =
    io_inst_3_bits_inst[31:26] == 6'h17;
  wire        decodedInsts_d_rvv_staticAluOk_opiValid_3 =
    (io_inst_3_bits_inst[31:26] == 6'h0 | io_inst_3_bits_inst[31:26] == 6'h9
     | io_inst_3_bits_inst[31:27] == 5'h5 | io_inst_3_bits_inst[31:27] == 5'h10
     | io_inst_3_bits_inst[31:26] == 6'h25 | io_inst_3_bits_inst[31:28] == 4'ha)
    & decodedInsts_d_rvv_staticAluOk_opiMaskOk_3 | ~(io_inst_3_bits_inst[12])
    & (io_inst_3_bits_inst[31:26] == 6'h2 | io_inst_3_bits_inst[31:28] == 4'h1
       | io_inst_3_bits_inst[31:27] == 5'h11 | io_inst_3_bits_inst[31:26] == 6'h27)
    & decodedInsts_d_rvv_staticAluOk_opiMaskOk_3 | (|(io_inst_3_bits_inst[14:12]))
    & (io_inst_3_bits_inst[31:26] == 6'h3 | io_inst_3_bits_inst[31:26] == 6'hf
       | io_inst_3_bits_inst[31:28] == 4'hb) & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_3
    | ~(|(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:28] == 4'hb
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_321
    & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_3
    | (io_inst_3_bits_inst[31:26] == 6'hc | io_inst_3_bits_inst[31:26] == 6'he)
    & ((|(io_inst_3_bits_inst[14:12]))
         ? decodedInsts_d_rvv_staticAluOk_widenNoEqVx_3
         : decodedInsts_d_rvv_staticAluOk_widenNoEqVv_3)
    | (_decodedInsts_d_rvv_staticAluOk_opfvfValid_T_183 | ~(io_inst_3_bits_inst[12])
       & _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_286) & ~(io_inst_3_bits_inst[25])
    & (|(io_inst_3_bits_inst[11:7])) & decodedInsts_d_rvv_staticAluOk_opiSrcMask_3
    | (io_inst_3_bits_inst[31:26] == 6'h11 | io_inst_3_bits_inst[31:27] == 5'hc
       | io_inst_3_bits_inst[31:27] == 5'he) & decodedInsts_d_rvv_staticAluOk_opiSrcMask_3
    | (~(io_inst_3_bits_inst[12])
       & (io_inst_3_bits_inst[31:26] == 6'h13 | io_inst_3_bits_inst[31:27] == 5'hd)
       | (|(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:27] == 5'hf)
    & decodedInsts_d_rvv_staticAluOk_opiSrcMask_3
    | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_188
    & (~(io_inst_3_bits_inst[25]) & (|(io_inst_3_bits_inst[11:7]))
       & decodedInsts_d_rvv_staticAluOk_opiSrcMask_3 | io_inst_3_bits_inst[25]
       & ~(|(io_inst_3_bits_inst[24:20]))) | ~(|(io_inst_3_bits_inst[14:12]))
    & io_inst_3_bits_inst[31:27] == 5'h18
    & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_321
    & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_3 | io_inst_3_bits_inst[12]
    & io_inst_3_bits_inst[31:26] == 6'h27 & io_inst_3_bits_inst[25]
    & (~(|(io_inst_3_bits_inst[19:15])) | io_inst_3_bits_inst[19:15] == 5'h1
       | io_inst_3_bits_inst[19:15] == 5'h3 | io_inst_3_bits_inst[19:15] == 5'h7)
    & ((io_inst_3_bits_inst[11:7] | io_inst_3_bits_inst[24:20])
       & io_inst_3_bits_inst[19:15]) == 5'h0;
  wire [3:0]  _GEN_30 = {io_inst_3_bits_inst[31:29], io_inst_3_bits_inst[26]};
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_180 =
    io_inst_3_bits_inst[31:26] == 6'he;
  wire        _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_206 =
    io_inst_3_bits_inst[31:26] == 6'h3b;
  wire [7:0]  _GEN_31 =
    {{~(io_inst_3_bits_inst[31]) | (&(io_inst_3_bits_inst[31:30]))
        | io_inst_3_bits_inst[31:25] == 7'h40 | io_inst_3_bits_inst[31:25] == 7'h42
        & ~(|(io_inst_3_bits_inst[11:7])) | io_inst_3_bits_inst[31:25] == 7'h44
        & (io_inst_3_bits_inst[24:21] == 4'h0 | io_inst_3_bits_inst[24:20] == 5'h2)
        | io_inst_3_bits_inst[31:29] == 3'h4 & io_inst_3_bits_inst[27:25] == 3'h4
        & io_inst_3_bits_inst[22:20] == 3'h4 & io_inst_3_bits_inst[19:17] == 3'h0
        & ~(|(io_inst_3_bits_inst[11:7]))},
     {(io_inst_3_bits_inst[31:28] == 4'h2 | io_inst_3_bits_inst[31:26] == 6'hf
       | io_inst_3_bits_inst[31:29] == 3'h4 | _GEN_30 == 4'hb
       | io_inst_3_bits_inst[31:28] == 4'hd) & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_3
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_180
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_3
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_183 & io_inst_3_bits_inst[25]
        & (~(|(io_inst_3_bits_inst[24:20])) | io_inst_3_bits_inst[24:20] == 5'h1c
           & ~(|(io_inst_3_bits_inst[19:15])) & ~(|(io_inst_3_bits_inst[11:7]))
           | io_inst_3_bits_inst[24:20] == 5'h1e & ~(|(io_inst_3_bits_inst[19:15]))
           & ~(io_inst_3_bits_inst[7]) | (&(io_inst_3_bits_inst[24:20])))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_188 & io_inst_3_bits_inst[25]
        & ~(|(io_inst_3_bits_inst[11:7]))
        | (io_inst_3_bits_inst[31:28] == 4'hc | io_inst_3_bits_inst[31:26] == 6'h38
           | io_inst_3_bits_inst[31:27] == 5'h1d | (&(io_inst_3_bits_inst[31:28])))
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_3},
     {(~(|_GEN_30) | io_inst_3_bits_inst[31:27] == 5'h4
       | io_inst_3_bits_inst[31:26] == 6'ha | io_inst_3_bits_inst[31:26] == 6'hf
       | io_inst_3_bits_inst[31:27] == 5'h10 | io_inst_3_bits_inst[31:26] == 6'h24
       | io_inst_3_bits_inst[31:26] == 6'h27 | io_inst_3_bits_inst[31:29] == 3'h5)
        & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_3
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_180
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_3
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_183 & io_inst_3_bits_inst[25]
        & ~(|(io_inst_3_bits_inst[24:20]))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_188
        & (~(io_inst_3_bits_inst[25]) & (|(io_inst_3_bits_inst[11:7]))
           & (|(io_inst_3_bits_inst[25:20])) | io_inst_3_bits_inst[25]
           & ~(|(io_inst_3_bits_inst[24:20])))
        | (io_inst_3_bits_inst[31:27] == 5'hc | io_inst_3_bits_inst[31:26] == 6'h1b
           | io_inst_3_bits_inst[31:27] == 5'he | io_inst_3_bits_inst[31:26] == 6'h1f)
        & (|(io_inst_3_bits_inst[25:20]))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_206
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_3},
     {decodedInsts_d_rvv_staticAluOk_opiValid_3},
     {decodedInsts_d_rvv_staticAluOk_opiValid_3},
     {io_inst_3_bits_inst[31:29] == 3'h0 & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_3
        | (io_inst_3_bits_inst[31:28] == 4'h2 | io_inst_3_bits_inst[31:29] == 3'h4
           | _GEN_30 == 4'hb) & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_3
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_183
        & (io_inst_3_bits_inst[25] & ~(|(io_inst_3_bits_inst[19:15]))
           | io_inst_3_bits_inst[19:16] == 4'h8)
        | _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_286
        & io_inst_3_bits_inst[19:17] == 3'h1
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_3
        | io_inst_3_bits_inst[31:26] == 6'h14 & (|_GEN_27)
        & ((io_inst_3_bits_inst[19:15] == 5'h1 | io_inst_3_bits_inst[19:16] == 4'h1
            | io_inst_3_bits_inst[19:15] == 5'h10)
           & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_290
           | io_inst_3_bits_inst[19:15] == 5'h11 & ~(|(io_inst_3_bits_inst[24:20])))
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_188 & io_inst_3_bits_inst[25]
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_290
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_319
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_321
        | io_inst_3_bits_inst[31:29] == 3'h3 & io_inst_3_bits_inst[25]
        | (io_inst_3_bits_inst[31:28] == 4'hc | io_inst_3_bits_inst[31:26] == 6'h38
           | io_inst_3_bits_inst[31:27] == 5'h1d | io_inst_3_bits_inst[31:27] == 5'h1e
           | (&(io_inst_3_bits_inst[31:26])))
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVv_3
        | io_inst_3_bits_inst[31:28] == 4'hd
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_319
        & _decodedInsts_d_rvv_staticAluOk_opmvvValid_T_321
        & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_3},
     {(~(|_GEN_30) | io_inst_3_bits_inst[31:27] == 5'h4
       | io_inst_3_bits_inst[31:26] == 6'ha | io_inst_3_bits_inst[31:26] == 6'h20
       | io_inst_3_bits_inst[31:26] == 6'h24 | io_inst_3_bits_inst[31:29] == 3'h5)
        & decodedInsts_d_rvv_staticAluOk_vvvMaskOk_3
        | (_GEN_30 == 4'h1 | io_inst_3_bits_inst[31:27] == 5'hc
           | io_inst_3_bits_inst[31:26] == 6'h1b | io_inst_3_bits_inst[31:26] == 6'h1c)
        & decodedInsts_d_rvv_staticAluOk_vvSrcMaskOk_3
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_183 & io_inst_3_bits_inst[25]
        & ~(|(io_inst_3_bits_inst[19:15])) | io_inst_3_bits_inst[31:26] == 6'h13
        & (~(|(io_inst_3_bits_inst[19:15])) | io_inst_3_bits_inst[19:16] == 4'h2
           | io_inst_3_bits_inst[19:15] == 5'h10)
        & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_3
        | _decodedInsts_d_rvv_staticAluOk_opfvvValid_T_286
        & ((io_inst_3_bits_inst[19:17] == 3'h0 | io_inst_3_bits_inst[19:16] == 4'h3
            | io_inst_3_bits_inst[19:16] == 4'h8 | io_inst_3_bits_inst[19:16] == 4'hb
            | io_inst_3_bits_inst[19:15] == 5'h1d)
           & decodedInsts_d_rvv_staticAluOk_vvxMaskOk_3
           | (io_inst_3_bits_inst[19:16] == 4'h5 | io_inst_3_bits_inst[19:15] == 5'hd)
           & decodedInsts_d_rvv_staticAluOk_widenNoEqVx_3)
        | _decodedInsts_d_rvv_staticAluOk_opfvfValid_T_206
        & decodedInsts_d_rvv_staticAluOk_widenNoEqVv_3},
     {decodedInsts_d_rvv_staticAluOk_opiValid_3}};
  wire        _decodedInsts_d_rvv_new_opcode_T_57 = io_inst_3_bits_inst[6:0] == 7'h57;
  wire        _decodedInsts_d_rvv_new_opcode_T_59 = io_inst_3_bits_inst[6:0] == 7'h77;
  wire        decodedInsts_d_rvv_ret_3_valid =
    _decodedInsts_d_rvv_new_opcode_T_59
      ? io_inst_3_bits_inst[6:0] == 7'h77 & io_inst_3_bits_inst[31:26] == 6'h3c
        & io_inst_3_bits_inst[25] & io_inst_3_bits_inst[9:8] == 2'h0
        & (~(|(io_inst_3_bits_inst[14:12])) & ~(io_inst_3_bits_inst[17])
           & ~(io_inst_3_bits_inst[22]) | io_inst_3_bits_inst[14:12] == 3'h1
           & ~(io_inst_3_bits_inst[15]) & ~(io_inst_3_bits_inst[20]))
      : _decodedInsts_d_rvv_new_opcode_T_57
          ? ~((io_inst_3_bits_inst[14:12] == 3'h1 | io_inst_3_bits_inst[14:12] == 3'h5)
              & (io_inst_3_bits_inst[31:29] == 3'h6 | io_inst_3_bits_inst[31:26] == 6'h38
                 | io_inst_3_bits_inst[31:26] == 6'h3c
                 | io_inst_3_bits_inst[31:26] == 6'h3d
                 | io_inst_3_bits_inst[31:26] == 6'h3e | (&(io_inst_3_bits_inst[31:26]))))
            & _GEN_31[io_inst_3_bits_inst[14:12]]
          : (decodedInsts_d_rvv_isStore_3 | decodedInsts_d_rvv_isLoad_3)
            & (~(io_inst_3_bits_inst[28])
               & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h5
                  | io_inst_3_bits_inst[14:12] == 3'h6)
               & (io_inst_3_bits_inst[26]
                    ? (|_GEN_27) & (|(io_inst_3_bits_inst[25:20]))
                      & (~(decodedInsts_d_rvv_isLoad_3 & (|(io_inst_3_bits_inst[31:29])))
                         | io_inst_3_bits_inst[11:7] != io_inst_3_bits_inst[24:20])
                    : io_inst_3_bits_inst[27]
                        ? (|_GEN_27)
                        : io_inst_3_bits_inst[24:20] == (5'h10)
                            ? decodedInsts_d_rvv_isLoad_3 & (|_GEN_27)
                            : io_inst_3_bits_inst[24:20] == (5'hb)
                                ? io_inst_3_bits_inst[25]
                                  & ~(|(io_inst_3_bits_inst[14:12]))
                                  & _decodedInsts_d_rvv_unitStrideLegal_T_122
                                : io_inst_3_bits_inst[24:20] == (5'h8)
                                    ? io_inst_3_bits_inst[25]
                                      & (decodedInsts_d_rvv_isLoad_3
                                         | decodedInsts_d_rvv_isStore_3
                                         & ~(|(io_inst_3_bits_inst[14:12])))
                                      & (_decodedInsts_d_rvv_unitStrideLegal_T_122
                                         | io_inst_3_bits_inst[31:29] == 3'h1
                                         & ~(io_inst_3_bits_inst[7])
                                         | io_inst_3_bits_inst[31:29] == 3'h3
                                         & io_inst_3_bits_inst[8:7] == 2'h0
                                         | (&(io_inst_3_bits_inst[31:29]))
                                         & io_inst_3_bits_inst[9:7] == 3'h0)
                                    : ~(|(io_inst_3_bits_inst[24:20])) & (|_GEN_27))
               | io_inst_3_bits_inst[28] & (&(io_inst_3_bits_inst[14:12]))
               & ~(|(io_inst_3_bits_inst[11:7])) & io_inst_3_bits_inst[25]
               & io_inst_3_bits_inst[27:26] == 2'h0
               & (io_inst_3_bits_inst[31:30] == 2'h0
                  | io_inst_3_bits_inst[31:29] == 3'h2));
  wire [1:0]  decodedInsts_d_rvv_ret_3_bits_opcode =
    _decodedInsts_d_rvv_new_opcode_T_59 | _decodedInsts_d_rvv_new_opcode_T_57
      ? 2'h2
      : {1'h0, decodedInsts_d_rvv_isStore_3};
  wire        _bru_defaultSel_T = decodedInsts_0_jal | decodedInsts_0_jalr;
  wire        _slot0Interlock_T_208 = decodedInsts_0_fencei | decodedInsts_0_ebreak;
  wire        isJump_0 =
    _bru_defaultSel_T | decodedInsts_0_ecall | decodedInsts_0_mpause | decodedInsts_0_mret
    | _slot0Interlock_T_208 | decodedInsts_0_wfi;
  wire        isJump_1 = decodedInsts_1_jal | decodedInsts_1_jalr;
  wire        isJump_2 = decodedInsts_2_jal | decodedInsts_2_jalr;
  wire        jumped_2 = isJump_0 | isJump_1;
  wire        _io_rs2Read_0_valid_T_1 = decodedInsts_0_beq | decodedInsts_0_bne;
  wire        isBranch_0 =
    _io_rs2Read_0_valid_T_1 | decodedInsts_0_blt | decodedInsts_0_bge
    | decodedInsts_0_bltu | decodedInsts_0_bgeu;
  wire        _io_rs2Read_1_valid_T_1 = decodedInsts_1_beq | decodedInsts_1_bne;
  wire        isBranch_1 =
    _io_rs2Read_1_valid_T_1 | decodedInsts_1_blt | decodedInsts_1_bge
    | decodedInsts_1_bltu | decodedInsts_1_bgeu;
  wire        _io_rs2Read_2_valid_T_1 = decodedInsts_2_beq | decodedInsts_2_bne;
  wire        isBranch_2 =
    _io_rs2Read_2_valid_T_1 | decodedInsts_2_blt | decodedInsts_2_bge
    | decodedInsts_2_bltu | decodedInsts_2_bgeu;
  wire        _io_rs2Read_3_valid_T_1 = decodedInsts_3_beq | decodedInsts_3_bne;
  wire        branched_2 = isBranch_0 | isBranch_1;
  wire        _io_rs2Read_0_valid_T_32 = decodedInsts_0_sb | decodedInsts_0_sh;
  wire        _writesFloatRd_T = decodedInsts_floatValid & decodedInsts_float_scalar_rd;
  wire        _io_vmeFpDirty_T_1 = decodedInsts_d_rvv_ret_bits_opcode == 2'h2;
  wire        _io_rs2Read_1_valid_T_32 = decodedInsts_1_sb | decodedInsts_1_sh;
  wire        _io_vmeFpDirty_T_19 = decodedInsts_d_rvv_ret_1_bits_opcode == 2'h2;
  wire        _io_rs2Read_2_valid_T_32 = decodedInsts_2_sb | decodedInsts_2_sh;
  wire        _io_vmeFpDirty_T_37 = decodedInsts_d_rvv_ret_2_bits_opcode == 2'h2;
  wire        _io_rs2Read_3_valid_T_32 = decodedInsts_3_sb | decodedInsts_3_sh;
  wire        _io_vmeFpDirty_T_55 = decodedInsts_d_rvv_ret_3_bits_opcode == 2'h2;
  wire [31:0] _GEN_32 = {27'h0, io_inst_0_bits_inst[11:7]};
  wire [31:0] _rdScoreboard_rdOneHot_T_1 = 32'h1 << _GEN_32;
  wire [30:0] rdScoreboard_rdOneHot =
    ~decodedInsts_d_rvv_ret_valid & ~(_io_rs2Read_0_valid_T_32 | decodedInsts_0_sw)
    & ~(_io_rs2Read_0_valid_T_1 | decodedInsts_0_blt | decodedInsts_0_bge
        | decodedInsts_0_bltu | decodedInsts_0_bgeu) & ~decodedInsts_floatValid
    | _writesFloatRd_T | decodedInsts_d_rvv_ret_valid
    & (_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
       & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
           & io_inst_0_bits_inst[31:25] == 7'h42 & ~(|(io_inst_0_bits_inst[11:7])))
       & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
           & io_inst_0_bits_inst[31:29] == 3'h4 & io_inst_0_bits_inst[27:25] == 3'h4
           & io_inst_0_bits_inst[22:20] == 3'h4 & ~(|(io_inst_0_bits_inst[19:17]))
           & ~(|(io_inst_0_bits_inst[11:7]))) | _io_vmeFpDirty_T_1
       & io_inst_0_bits_inst[14:12] == 3'h2 & io_inst_0_bits_inst[31:26] == 6'h10)
      ? _rdScoreboard_rdOneHot_T_1[31:1]
      : 31'h0;
  wire [31:0] rdScoreboard_0 = {rdScoreboard_rdOneHot, 1'h0};
  wire [31:0] _GEN_33 = {27'h0, io_inst_1_bits_inst[11:7]};
  wire [31:0] _rdScoreboard_rdOneHot_T_3 = 32'h1 << _GEN_33;
  wire [30:0] rdScoreboard_rdOneHot_1 =
    ~decodedInsts_d_rvv_ret_1_valid & ~(_io_rs2Read_1_valid_T_32 | decodedInsts_1_sw)
    & ~(_io_rs2Read_1_valid_T_1 | decodedInsts_1_blt | decodedInsts_1_bge
        | decodedInsts_1_bltu | decodedInsts_1_bgeu) | decodedInsts_d_rvv_ret_1_valid
    & (_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
       & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
           & io_inst_1_bits_inst[31:25] == 7'h42 & ~(|(io_inst_1_bits_inst[11:7])))
       & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
           & io_inst_1_bits_inst[31:29] == 3'h4 & io_inst_1_bits_inst[27:25] == 3'h4
           & io_inst_1_bits_inst[22:20] == 3'h4 & ~(|(io_inst_1_bits_inst[19:17]))
           & ~(|(io_inst_1_bits_inst[11:7]))) | _io_vmeFpDirty_T_19
       & io_inst_1_bits_inst[14:12] == 3'h2 & io_inst_1_bits_inst[31:26] == 6'h10)
      ? _rdScoreboard_rdOneHot_T_3[31:1]
      : 31'h0;
  wire [31:0] _GEN_34 = {27'h0, io_inst_2_bits_inst[11:7]};
  wire [31:0] _rdScoreboard_rdOneHot_T_5 = 32'h1 << _GEN_34;
  wire [30:0] rdScoreboard_rdOneHot_2 =
    ~decodedInsts_d_rvv_ret_2_valid & ~(_io_rs2Read_2_valid_T_32 | decodedInsts_2_sw)
    & ~(_io_rs2Read_2_valid_T_1 | decodedInsts_2_blt | decodedInsts_2_bge
        | decodedInsts_2_bltu | decodedInsts_2_bgeu) | decodedInsts_d_rvv_ret_2_valid
    & (_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
       & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
           & io_inst_2_bits_inst[31:25] == 7'h42 & ~(|(io_inst_2_bits_inst[11:7])))
       & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
           & io_inst_2_bits_inst[31:29] == 3'h4 & io_inst_2_bits_inst[27:25] == 3'h4
           & io_inst_2_bits_inst[22:20] == 3'h4 & ~(|(io_inst_2_bits_inst[19:17]))
           & ~(|(io_inst_2_bits_inst[11:7]))) | _io_vmeFpDirty_T_37
       & io_inst_2_bits_inst[14:12] == 3'h2 & io_inst_2_bits_inst[31:26] == 6'h10)
      ? _rdScoreboard_rdOneHot_T_5[31:1]
      : 31'h0;
  wire [31:0] _GEN_35 = {27'h0, io_inst_3_bits_inst[11:7]};
  wire [31:0] _rdScoreboard_rdOneHot_T_7 = 32'h1 << _GEN_35;
  wire [31:0] scoreboardScan_2 = rdScoreboard_0 | {rdScoreboard_rdOneHot_1, 1'h0};
  wire [31:0] scoreboardScan_3 = scoreboardScan_2 | {rdScoreboard_rdOneHot_2, 1'h0};
  wire [31:0] comb_1 = rdScoreboard_0 | io_scoreboard_comb;
  wire [31:0] comb_2 = scoreboardScan_2 | io_scoreboard_comb;
  wire [31:0] comb_3 = scoreboardScan_3 | io_scoreboard_comb;
  wire        _rdMark_valid_T_5 = decodedInsts_0_lb | decodedInsts_0_lh;
  wire        _rdMark_flt_valid_T_4 = decodedInsts_float_bits_opcode == 3'h0;
  wire        _io_float_valid_T_3 = decodedInsts_float_bits_opcode == 3'h1;
  wire        _io_vmeVsDirty_T_56 = decodedInsts_d_rvv_ret_bits_opcode == 2'h0;
  wire        _io_vmeVsDirty_T_44 = decodedInsts_d_rvv_ret_bits_opcode == 2'h1;
  wire        _rdMark_valid_T_77 = decodedInsts_1_lb | decodedInsts_1_lh;
  wire        _io_vmeVsDirty_T_246 = decodedInsts_d_rvv_ret_1_bits_opcode == 2'h0;
  wire        _io_vmeVsDirty_T_234 = decodedInsts_d_rvv_ret_1_bits_opcode == 2'h1;
  wire        _rdMark_valid_T_147 = decodedInsts_2_lb | decodedInsts_2_lh;
  wire        _io_vmeVsDirty_T_436 = decodedInsts_d_rvv_ret_2_bits_opcode == 2'h0;
  wire        _io_vmeVsDirty_T_424 = decodedInsts_d_rvv_ret_2_bits_opcode == 2'h1;
  wire        _rdMark_valid_T_217 = decodedInsts_3_lb | decodedInsts_3_lh;
  wire        _io_vmeVsDirty_T_626 = decodedInsts_d_rvv_ret_3_bits_opcode == 2'h0;
  wire        _io_vmeVsDirty_T_614 = decodedInsts_d_rvv_ret_3_bits_opcode == 2'h1;
  wire        _io_rs2Read_0_valid_T_6 = decodedInsts_0_add | decodedInsts_0_sub;
  wire        _io_rs2Read_0_valid_T_24 = decodedInsts_0_min | decodedInsts_0_minu;
  wire        _io_rs2Set_0_valid_T_1 = decodedInsts_0_csrrw | decodedInsts_0_csrrs;
  wire        _io_rs2Read_0_valid_T_42 = decodedInsts_0_mul | decodedInsts_0_mulh;
  wire        _io_rs2Read_0_valid_T_47 = decodedInsts_0_div | decodedInsts_0_divu;
  wire        _io_rs2Read_1_valid_T_6 = decodedInsts_1_add | decodedInsts_1_sub;
  wire        _io_rs2Read_1_valid_T_24 = decodedInsts_1_min | decodedInsts_1_minu;
  wire        _io_rs2Read_1_valid_T_42 = decodedInsts_1_mul | decodedInsts_1_mulh;
  wire        _io_rs2Read_2_valid_T_6 = decodedInsts_2_add | decodedInsts_2_sub;
  wire        _io_rs2Read_2_valid_T_24 = decodedInsts_2_min | decodedInsts_2_minu;
  wire        _io_rs2Read_2_valid_T_42 = decodedInsts_2_mul | decodedInsts_2_mulh;
  wire        _io_rs2Read_3_valid_T_6 = decodedInsts_3_add | decodedInsts_3_sub;
  wire        _io_rs2Read_3_valid_T_24 = decodedInsts_3_min | decodedInsts_3_minu;
  wire        _io_rs2Read_3_valid_T_42 = decodedInsts_3_mul | decodedInsts_3_mulh;
  wire [31:0] _GEN_36 = {27'h0, io_inst_0_bits_inst[19:15]};
  wire [31:0] _GEN_37 = {27'h0, io_inst_0_bits_inst[24:20]};
  wire [31:0] _GEN_38 = {27'h0, io_inst_1_bits_inst[19:15]};
  wire [31:0] _GEN_39 = {27'h0, io_inst_1_bits_inst[24:20]};
  wire [31:0] _GEN_40 = {27'h0, io_inst_2_bits_inst[19:15]};
  wire [31:0] _GEN_41 = {27'h0, io_inst_2_bits_inst[24:20]};
  wire [31:0] _GEN_42 = {27'h0, io_inst_3_bits_inst[19:15]};
  wire [31:0] _GEN_43 = {27'h0, io_inst_3_bits_inst[24:20]};
  wire        _io_rs2Set_0_valid_T_6 = decodedInsts_0_addi | decodedInsts_0_slti;
  wire        _io_rs2Set_0_valid_T_21 = decodedInsts_0_clz | decodedInsts_0_ctz;
  wire        _io_rs1Read_0_valid_T_75 =
    decodedInsts_floatValid & decodedInsts_float_scalar_rs1;
  wire        _io_rs2Set_1_valid_T_6 = decodedInsts_1_addi | decodedInsts_1_slti;
  wire        _io_rs2Set_1_valid_T_21 = decodedInsts_1_clz | decodedInsts_1_ctz;
  wire        _io_rs2Set_2_valid_T_6 = decodedInsts_2_addi | decodedInsts_2_slti;
  wire        _io_rs2Set_2_valid_T_21 = decodedInsts_2_clz | decodedInsts_2_ctz;
  wire        _io_rs2Set_3_valid_T_6 = decodedInsts_3_addi | decodedInsts_3_slti;
  wire        _io_rs2Set_3_valid_T_21 = decodedInsts_3_clz | decodedInsts_3_ctz;
  wire [63:0] _GEN_44 =
    {(((decodedInsts_0_jalr | _rdMark_valid_T_5 | decodedInsts_0_lw | decodedInsts_0_lbu
        | decodedInsts_0_lhu | _io_rs2Read_0_valid_T_32 | decodedInsts_0_sw
        | decodedInsts_floatValid & _rdMark_flt_valid_T_4 | decodedInsts_floatValid
        & _io_float_valid_T_3 | decodedInsts_d_rvv_ret_valid
        & (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})) & (|(io_inst_0_bits_inst[19:15]))
         ? 32'h1 << _GEN_36
         : 32'h0)
      | ((_rdMark_valid_T_5 | decodedInsts_0_lw | decodedInsts_0_lbu | decodedInsts_0_lhu
          | _io_rs2Read_0_valid_T_32 | decodedInsts_0_sw | decodedInsts_floatValid
          & _rdMark_flt_valid_T_4 | decodedInsts_floatValid & _io_float_valid_T_3
          | decodedInsts_d_rvv_ret_valid & (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}))
         & (_io_rs2Read_0_valid_T_1 | decodedInsts_0_blt | decodedInsts_0_bge
            | decodedInsts_0_bltu | decodedInsts_0_bgeu | _io_rs2Read_0_valid_T_6
            | decodedInsts_0_slt | decodedInsts_0_sltu | decodedInsts_0_xor
            | decodedInsts_0_or | decodedInsts_0_and | decodedInsts_0_xnor
            | decodedInsts_0_orn | decodedInsts_0_andn | decodedInsts_0_sll
            | decodedInsts_0_srl | decodedInsts_0_sra | _io_rs2Read_0_valid_T_24
            | decodedInsts_0_max | decodedInsts_0_maxu | decodedInsts_0_rol
            | decodedInsts_0_ror | _io_rs2Read_0_valid_T_32 | decodedInsts_0_sw
            | (_io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc) & ~(io_inst_0_bits_inst[14])
            | _io_rs2Read_0_valid_T_42 | decodedInsts_0_mulhsu | decodedInsts_0_mulhu
            | _io_rs2Read_0_valid_T_47 | decodedInsts_0_rem | decodedInsts_0_remu
            | decodedInsts_d_rvv_ret_valid
            & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
               & io_inst_0_bits_inst[27:26] == 2'h2 | (&(io_inst_0_bits_inst[14:12]))
               & io_inst_0_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_1
               & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h42
               & ~(|(io_inst_0_bits_inst[11:7]))
               | (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
               & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
               & ~(|(io_inst_0_bits_inst[11:7])))) & (|(io_inst_0_bits_inst[24:20]))
           ? 32'h1 << _GEN_37
           : 32'h0)) & io_scoreboard_regd,
     (((_io_rs2Read_0_valid_T_1 | decodedInsts_0_blt | decodedInsts_0_bge
        | decodedInsts_0_bltu | decodedInsts_0_bgeu | _io_rs2Read_0_valid_T_6
        | decodedInsts_0_slt | decodedInsts_0_sltu | decodedInsts_0_xor
        | decodedInsts_0_or | decodedInsts_0_and | decodedInsts_0_xnor
        | decodedInsts_0_orn | decodedInsts_0_andn | decodedInsts_0_sll
        | decodedInsts_0_srl | decodedInsts_0_sra | _io_rs2Set_0_valid_T_6
        | decodedInsts_0_sltiu | decodedInsts_0_xori | decodedInsts_0_ori
        | decodedInsts_0_andi | decodedInsts_0_slli | decodedInsts_0_srli
        | decodedInsts_0_srai | decodedInsts_0_rori | _io_rs2Set_0_valid_T_21
        | decodedInsts_0_cpop | decodedInsts_0_sextb | decodedInsts_0_sexth
        | decodedInsts_0_zexth | decodedInsts_0_orcb | decodedInsts_0_rev8
        | _io_rs2Read_0_valid_T_24 | decodedInsts_0_max | decodedInsts_0_maxu
        | decodedInsts_0_rol | decodedInsts_0_ror | _io_rs2Set_0_valid_T_1
        | decodedInsts_0_csrrc | _io_rs2Read_0_valid_T_42 | decodedInsts_0_mulhsu
        | decodedInsts_0_mulhu | _io_rs2Read_0_valid_T_47 | decodedInsts_0_rem
        | decodedInsts_0_remu | decodedInsts_0_jalr | _io_rs1Read_0_valid_T_75
        | decodedInsts_d_rvv_ret_valid
        & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
           | io_inst_0_bits_inst[14:12] == 3'h4 | io_inst_0_bits_inst[14:12] == 3'h6
           | (&(io_inst_0_bits_inst[14:12])) & ~(&(io_inst_0_bits_inst[31:30]))
           & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
               & io_inst_0_bits_inst[31:29] == 3'h4 & io_inst_0_bits_inst[27:25] == 3'h4
               & io_inst_0_bits_inst[22:20] == 3'h4 & ~(|(io_inst_0_bits_inst[19:17]))
               & ~(|(io_inst_0_bits_inst[11:7]))) | _io_vmeFpDirty_T_1
           & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h42
           & ~(|(io_inst_0_bits_inst[11:7])) | _io_vmeFpDirty_T_1
           & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
           & ~(|(io_inst_0_bits_inst[24:20])) | _io_vmeFpDirty_T_1
           & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
           & io_inst_0_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_1
           & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
           & io_inst_0_bits_inst[24:20] == 5'h2)) & (|(io_inst_0_bits_inst[19:15]))
         ? 32'h1 << _GEN_36
         : 32'h0)
      | ((_io_rs2Read_0_valid_T_1 | decodedInsts_0_blt | decodedInsts_0_bge
          | decodedInsts_0_bltu | decodedInsts_0_bgeu | _io_rs2Read_0_valid_T_6
          | decodedInsts_0_slt | decodedInsts_0_sltu | decodedInsts_0_xor
          | decodedInsts_0_or | decodedInsts_0_and | decodedInsts_0_xnor
          | decodedInsts_0_orn | decodedInsts_0_andn | decodedInsts_0_sll
          | decodedInsts_0_srl | decodedInsts_0_sra | _io_rs2Read_0_valid_T_24
          | decodedInsts_0_max | decodedInsts_0_maxu | decodedInsts_0_rol
          | decodedInsts_0_ror | _io_rs2Read_0_valid_T_32 | decodedInsts_0_sw
          | (_io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc) & ~(io_inst_0_bits_inst[14])
          | _io_rs2Read_0_valid_T_42 | decodedInsts_0_mulhsu | decodedInsts_0_mulhu
          | _io_rs2Read_0_valid_T_47 | decodedInsts_0_rem | decodedInsts_0_remu
          | decodedInsts_d_rvv_ret_valid
          & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
             & io_inst_0_bits_inst[27:26] == 2'h2 | (&(io_inst_0_bits_inst[14:12]))
             & io_inst_0_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_1
             & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h42
             & ~(|(io_inst_0_bits_inst[11:7]))
             | (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
             & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
             & ~(|(io_inst_0_bits_inst[11:7])))) & (|(io_inst_0_bits_inst[24:20]))
           ? 32'h1 << _GEN_37
           : 32'h0)) & io_scoreboard_comb};
  wire [31:0] floatRdScoreboard_0 =
    decodedInsts_floatValid & ~_writesFloatRd_T | decodedInsts_d_rvv_ret_valid
    & _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h1
    & io_inst_0_bits_inst[31:26] == (6'h10)
      ? 32'h1 << _GEN_32
      : 32'h0;
  wire [31:0] floatRdScoreboard_1 =
    decodedInsts_d_rvv_ret_1_valid & _io_vmeFpDirty_T_19
    & io_inst_1_bits_inst[14:12] == 3'h1 & io_inst_1_bits_inst[31:26] == (6'h10)
      ? 32'h1 << _GEN_33
      : 32'h0;
  wire [31:0] floatRdScoreboard_2 =
    decodedInsts_d_rvv_ret_2_valid & _io_vmeFpDirty_T_37
    & io_inst_2_bits_inst[14:12] == 3'h1 & io_inst_2_bits_inst[31:26] == (6'h10)
      ? 32'h1 << _GEN_34
      : 32'h0;
  wire [31:0] floatScoreboardScan_2 = floatRdScoreboard_0 | floatRdScoreboard_1;
  wire [31:0] fcomb_1 = floatRdScoreboard_0 | io_fscoreboard;
  wire [31:0] fcomb_2 = floatScoreboardScan_2 | io_fscoreboard;
  wire [31:0] fcomb_3 = floatScoreboardScan_2 | floatRdScoreboard_2 | io_fscoreboard;
  wire        configInvalid_1 =
    ~io_rvvState_valid | decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
    & (&(io_inst_0_bits_inst[14:12]));
  wire        configInvalid_2 =
    configInvalid_1 | decodedInsts_d_rvv_ret_1_valid & _io_vmeFpDirty_T_19
    & (&(io_inst_1_bits_inst[14:12]));
  wire        configInvalid_3 =
    configInvalid_2 | decodedInsts_d_rvv_ret_2_valid & _io_vmeFpDirty_T_37
    & (&(io_inst_2_bits_inst[14:12]));
  wire        rvvVstartCleared_2 =
    decodedInsts_d_rvv_ret_valid | decodedInsts_d_rvv_ret_1_valid;
  wire        rvvVstartCleared_3 = rvvVstartCleared_2 | decodedInsts_d_rvv_ret_2_valid;
  wire        rvvConfigInterlock_ffPending_1 =
    io_lsuFfLoadActive | decodedInsts_d_rvv_ret_valid & _io_vmeVsDirty_T_56
    & ~(io_inst_0_bits_inst[28]) & ~(|(io_inst_0_bits_inst[27:26]))
    & io_inst_0_bits_inst[24:20] == 5'h10;
  wire        rvvConfigInterlock_ffPending_2 =
    rvvConfigInterlock_ffPending_1 | decodedInsts_d_rvv_ret_1_valid & _io_vmeVsDirty_T_246
    & ~(io_inst_1_bits_inst[28]) & ~(|(io_inst_1_bits_inst[27:26]))
    & io_inst_1_bits_inst[24:20] == 5'h10;
  wire        dispatched_7 = io_rvv_0_ready & io_rvv_0_valid_0;
  wire        dispatched_5 = io_rvv_1_ready & io_rvv_1_valid_0;
  wire        dispatched_5_1 = io_rvv_2_ready & io_rvv_2_valid_0;
  wire        dispatched_5_2 = io_rvv_3_ready & io_rvv_3_valid_0;
  reg         vtypeMtwidenInFlight;
  wire        vtypeMtwidenInvalid_1 =
    vtypeMtwidenInFlight | decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
    & (&(io_inst_0_bits_inst[14:12]))
    & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
        & io_inst_0_bits_inst[31:25] == 7'h44 & ~(|(io_inst_0_bits_inst[24:20])))
    & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
        & io_inst_0_bits_inst[31:25] == 7'h44 & io_inst_0_bits_inst[24:20] == 5'h1)
    & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
        & io_inst_0_bits_inst[31:25] == 7'h44 & io_inst_0_bits_inst[24:20] == 5'h2);
  wire        vtypeMtwidenInvalid_2 =
    vtypeMtwidenInvalid_1 | decodedInsts_d_rvv_ret_1_valid & _io_vmeFpDirty_T_19
    & (&(io_inst_1_bits_inst[14:12]))
    & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
        & io_inst_1_bits_inst[31:25] == 7'h44 & ~(|(io_inst_1_bits_inst[24:20])))
    & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
        & io_inst_1_bits_inst[31:25] == 7'h44 & io_inst_1_bits_inst[24:20] == 5'h1)
    & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
        & io_inst_1_bits_inst[31:25] == 7'h44 & io_inst_1_bits_inst[24:20] == 5'h2);
  wire        vtypeMtwidenInvalid_3 =
    vtypeMtwidenInvalid_2 | decodedInsts_d_rvv_ret_2_valid & _io_vmeFpDirty_T_37
    & (&(io_inst_2_bits_inst[14:12]))
    & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
        & io_inst_2_bits_inst[31:25] == 7'h44 & ~(|(io_inst_2_bits_inst[24:20])))
    & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
        & io_inst_2_bits_inst[31:25] == 7'h44 & io_inst_2_bits_inst[24:20] == 5'h1)
    & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
        & io_inst_2_bits_inst[31:25] == 7'h44 & io_inst_2_bits_inst[24:20] == 5'h2);
  reg         csrInFlight;
  wire        _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_30 =
    io_rvvState_bits_sew == 3'h0;
  wire        _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_31 =
    io_rvvState_bits_lmul_orig == 3'h0;
  wire        _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51 =
    io_rvvState_bits_sew == 3'h1;
  wire        _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52 =
    io_rvvState_bits_lmul_orig == 3'h1;
  wire        _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54 =
    io_rvvState_bits_mtwiden == 2'h2;
  wire        _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_36 =
    io_rvvState_bits_sew == 3'h2;
  wire        _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_37 =
    io_rvvState_bits_lmul_orig == 3'h2;
  wire        _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_39 =
    io_rvvState_bits_mtwiden == 2'h1;
  wire        _rvvDynamicInterlock_isVtxmmLegal_fpAllowed_T_6 = io_csrFrm < 3'h5;
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_sewLog2_T_1 =
    {3'h0, io_rvvState_bits_sew[1:0]};
  wire [4:0]  rvvDynamicInterlock_isLsuLegal_widthEewLog2 =
    io_inst_0_bits_inst[14:12] == (3'h6)
      ? 5'h2
      : {4'h0, io_inst_0_bits_inst[14:12] == 3'h5};
  wire [4:0]  _GEN_45 = {{2{io_rvvState_bits_lmul_orig[2]}}, io_rvvState_bits_lmul_orig};
  wire [4:0]  _GEN_46 = {3'h0, io_rvvState_bits_sew[1:0]};
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3 =
    _GEN_45
    + (io_inst_0_bits_inst[26]
         ? _rvvDynamicInterlock_isLsuLegal_sewLog2_T_1
         : rvvDynamicInterlock_isLsuLegal_widthEewLog2) - _GEN_46;
  wire [1:0]  rvvDynamicInterlock_isLsuLegal_shiftData =
    $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3) < (5'sh1)
      ? 2'h0
      : $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3) > (5'sh2)
          ? 2'h3
          : _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3[1:0];
  wire [6:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56 =
    7'h1 << rvvDynamicInterlock_isLsuLegal_shiftData;
  wire [8:0]  rvvDynamicInterlock_isLsuLegal_totalRegs =
    {4'h0, {2'h0, io_inst_0_bits_inst[31:29]} + 5'h1}
    * {5'h0, _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56[3:0]};
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3 =
    _GEN_45 + rvvDynamicInterlock_isLsuLegal_widthEewLog2 - _GEN_46;
  wire [6:0]  _rvvDynamicInterlock_isLsuLegal_T_5 =
    7'h1
    << ($signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3) < (5'sh1)
          ? 2'h0
          : $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3) > (5'sh2)
              ? 2'h3
              : _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3[1:0]);
  wire        rvvDynamicInterlock_isLsuLegal_segNoOverlap =
    {1'h0, io_inst_0_bits_inst[24:20]}
    + {2'h0,
       _rvvDynamicInterlock_isLsuLegal_T_5[3:0]} <= {1'h0, io_inst_0_bits_inst[11:7]}
    | {1'h0, io_inst_0_bits_inst[24:20]} >= {1'h0, io_inst_0_bits_inst[11:7]}
    + rvvDynamicInterlock_isLsuLegal_totalRegs[5:0];
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_55 =
    io_inst_0_bits_inst[11:7] ^ io_inst_0_bits_inst[24:20];
  wire [5:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_46 =
    6'h1 << rvvDynamicInterlock_isLsuLegal_shiftData - 2'h1;
  wire        _GEN_47 =
    ~(decodedInsts_d_rvv_ret_valid
      & (((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
          & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
          & ~(|(io_inst_0_bits_inst[11:7])) & _io_vmeVsDirty_T_44 | _io_vmeFpDirty_T_1
          & io_inst_0_bits_inst[14:12] == 3'h6 & io_inst_0_bits_inst[31:26] == 6'h10
          & io_inst_0_bits_inst[25] & (&(io_inst_0_bits_inst[24:20])) | _io_vmeFpDirty_T_1
          & io_inst_0_bits_inst[31:26] == 6'h3c & io_inst_0_bits_inst[25]
          & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
          | (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
          & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
          & ~(|(io_inst_0_bits_inst[11:7])) & _io_vmeVsDirty_T_56 | _io_vmeFpDirty_T_1
          & io_inst_0_bits_inst[31:26] == 6'h3c & io_inst_0_bits_inst[25]
          & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
          | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
          & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
          & io_inst_0_bits_inst[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst[19:15]))
          | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
          & io_inst_0_bits_inst[31:26] == 6'h17 & io_inst_0_bits_inst[25]
          & ~(|(io_inst_0_bits_inst[11:7])) | _io_vmeFpDirty_T_1
          & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
          & io_inst_0_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_1
          & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
          & io_inst_0_bits_inst[24:20] == 5'h2)
         & (vtypeMtwidenInFlight | ~(|io_rvvState_bits_mtwiden)) | _io_vmeFpDirty_T_1
         & io_inst_0_bits_inst[31:26] == 6'h3c & io_inst_0_bits_inst[25]
         & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
         & io_inst_0_bits_inst[14:12] == 3'h1 & csrInFlight
         | ~(~(_io_vmeFpDirty_T_1 & io_inst_0_bits_inst[31:26] == 6'h3c
               & io_inst_0_bits_inst[25]
               & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1))
             | io_inst_0_bits_inst[9:8] == 2'h0
             & ((|(io_inst_0_bits_inst[14:12]))
                  ? _rvvDynamicInterlock_isVtxmmLegal_fpAllowed_T_6
                    & (_rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_36
                       & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_37
                       & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_39
                       & ~io_rvvState_bits_altfmt & io_inst_0_bits_inst[16:15] == 2'h0
                       & io_inst_0_bits_inst[21:20] == 2'h0
                       | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51
                       & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52
                       & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54
                       & io_rvvState_bits_altfmt & ~(io_inst_0_bits_inst[17])
                       & ~(io_inst_0_bits_inst[15]) & ~(io_inst_0_bits_inst[22])
                       & ~(io_inst_0_bits_inst[20]))
                  : _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_30
                    & _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_31
                    & (&io_rvvState_bits_mtwiden) & io_inst_0_bits_inst[17:16] == 2'h0
                    & io_inst_0_bits_inst[22:21] == 2'h0
                    | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51
                    & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52
                    & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54
                    & ~(io_inst_0_bits_inst[17]) & ~(io_inst_0_bits_inst[15])
                    & ~(io_inst_0_bits_inst[22]) & ~(io_inst_0_bits_inst[20])))))
    & ~(decodedInsts_d_rvv_ret_valid & (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
        & io_rvvState_valid
        & ~((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & ~(io_inst_0_bits_inst[28])
            & ~(|(io_inst_0_bits_inst[27:26])) & io_inst_0_bits_inst[24:20] == 5'h8
            | ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
               & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
               & ~(|(io_inst_0_bits_inst[11:7]))
                 ? ~io_rvvState_bits_vill & (|io_rvvState_bits_mtwiden)
                 : ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
                    & ~(io_inst_0_bits_inst[28]) & ~(|(io_inst_0_bits_inst[27:26]))
                    & io_inst_0_bits_inst[24:20] == 5'hb
                    | $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3) > -5'sh3
                    & $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3) < 5'sh4
                    & rvvDynamicInterlock_isLsuLegal_totalRegs < 9'h9
                    & {5'h0, io_inst_0_bits_inst[11:7]}
                    + {1'h0, rvvDynamicInterlock_isLsuLegal_totalRegs} < 10'h21
                    & (io_inst_0_bits_inst[9:7]
                       & _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56[2:0]
                       - 3'h1) == 3'h0
                    & (~(io_inst_0_bits_inst[26])
                       | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3) > -5'sh3
                       & $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3) < 5'sh4
                       & (io_inst_0_bits_inst[22:20]
                          & _rvvDynamicInterlock_isLsuLegal_T_5[2:0] - 3'h1) == 3'h0
                       & ((|decodedInsts_d_rvv_ret_bits_opcode)
                            ? rvvDynamicInterlock_isLsuLegal_widthEewLog2 == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_1
                              | rvvDynamicInterlock_isLsuLegal_segNoOverlap
                            : (|(io_inst_0_bits_inst[31:29]))
                                ? rvvDynamicInterlock_isLsuLegal_segNoOverlap
                                : $signed(rvvDynamicInterlock_isLsuLegal_widthEewLog2) > $signed(_rvvDynamicInterlock_isLsuLegal_sewLog2_T_1)
                                    ? (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_55
                                         & {2'h3,
                                            ~(_rvvDynamicInterlock_isLsuLegal_T_5[2:0]
                                              - 3'h1)}))
                                      | (io_inst_0_bits_inst[9:7]
                                         & _rvvDynamicInterlock_isLsuLegal_T_5[2:0]
                                         - 3'h1) == 3'h0
                                    : rvvDynamicInterlock_isLsuLegal_widthEewLog2
                                      + 5'h1 == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_1
                                        ? (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_55
                                             & {2'h3,
                                                ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56[2:0]
                                                  - 3'h1)}))
                                          | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3) > -5'sh1
                                          & (io_inst_0_bits_inst[22:20]
                                             & _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56[2:0]
                                             - 3'h1) == _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_46[2:0]
                                        : rvvDynamicInterlock_isLsuLegal_widthEewLog2
                                          + 5'h2 != _rvvDynamicInterlock_isLsuLegal_sewLog2_T_1
                                          | (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_55
                                               & {2'h3,
                                                  ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56[2:0]
                                                    - 3'h1)}))
                                          | rvvDynamicInterlock_isLsuLegal_shiftData == 2'h2
                                          & (&(io_inst_0_bits_inst[21:20]))
                                          | (&rvvDynamicInterlock_isLsuLegal_shiftData)
                                          & io_inst_0_bits_inst[22:20] == 3'h6)))
                   & ~io_rvvState_bits_vill)));
  wire        rvvDynamicInterlock_0 =
    ~(decodedInsts_d_rvv_ret_valid
      & (_io_vmeFpDirty_T_1
           ? ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12])))
             & ~(_io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h3
                 & io_inst_0_bits_inst[31:26] == 6'h27 & io_inst_0_bits_inst[25]
                 & ~(|(io_inst_0_bits_inst[19:18]))) | _io_vmeFpDirty_T_1
             & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
             & io_inst_0_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_1
             & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
             & io_inst_0_bits_inst[24:20] == 5'h2
           : ~((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & ~(io_inst_0_bits_inst[28])
               & ~(|(io_inst_0_bits_inst[27:26])) & io_inst_0_bits_inst[24:20] == 5'h8))
      & (vtypeMtwidenInFlight | io_rvvState_bits_vill)) & _GEN_47;
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_sewLog2_T_3 =
    {3'h0, io_rvvState_bits_sew[1:0]};
  wire [4:0]  rvvDynamicInterlock_isLsuLegal_widthEewLog2_1 =
    io_inst_1_bits_inst[14:12] == (3'h6)
      ? 5'h2
      : {4'h0, io_inst_1_bits_inst[14:12] == 3'h5};
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8 =
    _GEN_45
    + (io_inst_1_bits_inst[26]
         ? _rvvDynamicInterlock_isLsuLegal_sewLog2_T_3
         : rvvDynamicInterlock_isLsuLegal_widthEewLog2_1) - _GEN_46;
  wire [1:0]  rvvDynamicInterlock_isLsuLegal_shiftData_1 =
    $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8) < (5'sh1)
      ? 2'h0
      : $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8) > (5'sh2)
          ? 2'h3
          : _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8[1:0];
  wire [6:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135 =
    7'h1 << rvvDynamicInterlock_isLsuLegal_shiftData_1;
  wire [8:0]  rvvDynamicInterlock_isLsuLegal_totalRegs_1 =
    {4'h0, {2'h0, io_inst_1_bits_inst[31:29]} + 5'h1}
    * {5'h0, _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135[3:0]};
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8 =
    _GEN_45 + rvvDynamicInterlock_isLsuLegal_widthEewLog2_1 - _GEN_46;
  wire [6:0]  _rvvDynamicInterlock_isLsuLegal_T_65 =
    7'h1
    << ($signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8) < (5'sh1)
          ? 2'h0
          : $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8) > (5'sh2)
              ? 2'h3
              : _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8[1:0]);
  wire        rvvDynamicInterlock_isLsuLegal_segNoOverlap_1 =
    {1'h0, io_inst_1_bits_inst[24:20]}
    + {2'h0,
       _rvvDynamicInterlock_isLsuLegal_T_65[3:0]} <= {1'h0, io_inst_1_bits_inst[11:7]}
    | {1'h0, io_inst_1_bits_inst[24:20]} >= {1'h0, io_inst_1_bits_inst[11:7]}
    + rvvDynamicInterlock_isLsuLegal_totalRegs_1[5:0];
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_134 =
    io_inst_1_bits_inst[11:7] ^ io_inst_1_bits_inst[24:20];
  wire [5:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_125 =
    6'h1 << rvvDynamicInterlock_isLsuLegal_shiftData_1 - 2'h1;
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_sewLog2_T_5 =
    {3'h0, io_rvvState_bits_sew[1:0]};
  wire [4:0]  rvvDynamicInterlock_isLsuLegal_widthEewLog2_2 =
    io_inst_2_bits_inst[14:12] == (3'h6)
      ? 5'h2
      : {4'h0, io_inst_2_bits_inst[14:12] == 3'h5};
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13 =
    _GEN_45
    + (io_inst_2_bits_inst[26]
         ? _rvvDynamicInterlock_isLsuLegal_sewLog2_T_5
         : rvvDynamicInterlock_isLsuLegal_widthEewLog2_2) - _GEN_46;
  wire [1:0]  rvvDynamicInterlock_isLsuLegal_shiftData_2 =
    $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13) < (5'sh1)
      ? 2'h0
      : $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13) > (5'sh2)
          ? 2'h3
          : _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13[1:0];
  wire [6:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214 =
    7'h1 << rvvDynamicInterlock_isLsuLegal_shiftData_2;
  wire [8:0]  rvvDynamicInterlock_isLsuLegal_totalRegs_2 =
    {4'h0, {2'h0, io_inst_2_bits_inst[31:29]} + 5'h1}
    * {5'h0, _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214[3:0]};
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13 =
    _GEN_45 + rvvDynamicInterlock_isLsuLegal_widthEewLog2_2 - _GEN_46;
  wire [6:0]  _rvvDynamicInterlock_isLsuLegal_T_125 =
    7'h1
    << ($signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13) < (5'sh1)
          ? 2'h0
          : $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13) > (5'sh2)
              ? 2'h3
              : _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13[1:0]);
  wire        rvvDynamicInterlock_isLsuLegal_segNoOverlap_2 =
    {1'h0, io_inst_2_bits_inst[24:20]}
    + {2'h0,
       _rvvDynamicInterlock_isLsuLegal_T_125[3:0]} <= {1'h0, io_inst_2_bits_inst[11:7]}
    | {1'h0, io_inst_2_bits_inst[24:20]} >= {1'h0, io_inst_2_bits_inst[11:7]}
    + rvvDynamicInterlock_isLsuLegal_totalRegs_2[5:0];
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_213 =
    io_inst_2_bits_inst[11:7] ^ io_inst_2_bits_inst[24:20];
  wire [5:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_204 =
    6'h1 << rvvDynamicInterlock_isLsuLegal_shiftData_2 - 2'h1;
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_sewLog2_T_7 =
    {3'h0, io_rvvState_bits_sew[1:0]};
  wire [4:0]  rvvDynamicInterlock_isLsuLegal_widthEewLog2_3 =
    io_inst_3_bits_inst[14:12] == (3'h6)
      ? 5'h2
      : {4'h0, io_inst_3_bits_inst[14:12] == 3'h5};
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18 =
    _GEN_45
    + (io_inst_3_bits_inst[26]
         ? _rvvDynamicInterlock_isLsuLegal_sewLog2_T_7
         : rvvDynamicInterlock_isLsuLegal_widthEewLog2_3) - _GEN_46;
  wire [1:0]  rvvDynamicInterlock_isLsuLegal_shiftData_3 =
    $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18) < (5'sh1)
      ? 2'h0
      : $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18) > (5'sh2)
          ? 2'h3
          : _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18[1:0];
  wire [6:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293 =
    7'h1 << rvvDynamicInterlock_isLsuLegal_shiftData_3;
  wire [8:0]  rvvDynamicInterlock_isLsuLegal_totalRegs_3 =
    {4'h0, {2'h0, io_inst_3_bits_inst[31:29]} + 5'h1}
    * {5'h0, _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293[3:0]};
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18 =
    _GEN_45 + rvvDynamicInterlock_isLsuLegal_widthEewLog2_3 - _GEN_46;
  wire [6:0]  _rvvDynamicInterlock_isLsuLegal_T_185 =
    7'h1
    << ($signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18) < (5'sh1)
          ? 2'h0
          : $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18) > (5'sh2)
              ? 2'h3
              : _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18[1:0]);
  wire        rvvDynamicInterlock_isLsuLegal_segNoOverlap_3 =
    {1'h0, io_inst_3_bits_inst[24:20]}
    + {2'h0,
       _rvvDynamicInterlock_isLsuLegal_T_185[3:0]} <= {1'h0, io_inst_3_bits_inst[11:7]}
    | {1'h0, io_inst_3_bits_inst[24:20]} >= {1'h0, io_inst_3_bits_inst[11:7]}
    + rvvDynamicInterlock_isLsuLegal_totalRegs_3[5:0];
  wire [4:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_292 =
    io_inst_3_bits_inst[11:7] ^ io_inst_3_bits_inst[24:20];
  wire [5:0]  _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_283 =
    6'h1 << rvvDynamicInterlock_isLsuLegal_shiftData_3 - 2'h1;
  wire        vmeMsOffInterlock_msOff = io_mstatusMs == 2'h0;
  wire [3:0]  _rvvInterlock_isRvvCount_T_1 =
    {3'h0, decodedInsts_d_rvv_ret_valid} + {3'h0, decodedInsts_d_rvv_ret_1_valid};
  wire [3:0]  _rvvInterlock_isRvvCount_T_2 =
    _rvvInterlock_isRvvCount_T_1 + {3'h0, decodedInsts_d_rvv_ret_2_valid};
  wire        isLsu_0 =
    _rdMark_valid_T_5 | decodedInsts_0_lw | decodedInsts_0_lbu | decodedInsts_0_lhu
    | _io_rs2Read_0_valid_T_32 | decodedInsts_0_sw | decodedInsts_floatValid
    & _rdMark_flt_valid_T_4 | decodedInsts_floatValid & _io_float_valid_T_3
    | decodedInsts_d_rvv_ret_valid & (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56});
  wire [3:0]  _isLsuCount_T_1 =
    {3'h0, isLsu_0}
    + {3'h0,
       _rdMark_valid_T_77 | decodedInsts_1_lw | decodedInsts_1_lbu | decodedInsts_1_lhu
         | _io_rs2Read_1_valid_T_32 | decodedInsts_1_sw | decodedInsts_d_rvv_ret_1_valid
         & (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})};
  wire [3:0]  _isLsuCount_T_2 =
    _isLsuCount_T_1
    + {3'h0,
       _rdMark_valid_T_147 | decodedInsts_2_lw | decodedInsts_2_lbu | decodedInsts_2_lhu
         | _io_rs2Read_2_valid_T_32 | decodedInsts_2_sw | decodedInsts_d_rvv_ret_2_valid
         & (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})};
  wire [3:0]  _GEN_48 = {1'h0, io_lsuQueueCapacity};
  wire        coreIdle =
    io_scoreboard_regd == 32'h0 & io_fscoreboard == 32'h0 & io_rvvIdle & ~io_lsuActive;
  wire        singleStepInterlock_0 = ~io_single_step | coreIdle;
  wire        tryDispatch =
    ~io_halted & ~io_interlock & io_inst_0_valid & _GEN_44 == 64'h0
    & (rdScoreboard_rdOneHot & io_scoreboard_comb[31:1]) == 31'h0
    & (((decodedInsts_floatValid & decodedInsts_float_float_rs1
         | decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
         & io_inst_0_bits_inst[14:12] == (3'h5)
           ? 32'h1 << _GEN_36
           : 32'h0)
        | (decodedInsts_floatValid & decodedInsts_float_uses_rs2
             ? 32'h1 << _GEN_37
             : 32'h0)
        | (decodedInsts_floatValid & (|_decodedInsts_float_uses_rs3_T_4)
             ? 32'h1 << io_inst_0_bits_inst[31:27]
             : 32'h0)) & io_fscoreboard) == 32'h0
    & (floatRdScoreboard_0 & io_fscoreboard) == 32'h0
    & ~((_slot0Interlock_T_208 | decodedInsts_0_wfi | decodedInsts_0_mpause)
        & io_lsuActive)
    & (~decodedInsts_d_rvv_ret_valid | {_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56} == 2'h0
       | io_rvvState_valid
       & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & ~(io_inst_0_bits_inst[28])
          & ~(|(io_inst_0_bits_inst[27:26])) & io_inst_0_bits_inst[24:20] == 5'h8
          | io_rvvState_valid)) & ~(decodedInsts_d_rvv_ret_valid & io_lsuFfLoadActive)
    & ~((_io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc) & io_lsuFfLoadActive)
    & ~(decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
        & (io_inst_0_bits_inst[14:12] == 3'h2
           & (io_inst_0_bits_inst[31:26] == 6'h31 | io_inst_0_bits_inst[31:26] == 6'h30
              | io_inst_0_bits_inst[31:26] == 6'h17
              | (io_inst_0_bits_inst[31:26] == (6'h14)
                   ? io_inst_0_bits_inst[19:15] == 5'h10
                     | io_inst_0_bits_inst[19:15] == 5'h3
                     | io_inst_0_bits_inst[19:15] == 5'h2
                     | io_inst_0_bits_inst[19:15] == 5'h1
                   : io_inst_0_bits_inst[31:26] == (6'h10)
                       ? io_inst_0_bits_inst[19:15] == 5'h11
                         | io_inst_0_bits_inst[19:15] == 5'h10
                       : io_inst_0_bits_inst[31:26] == 6'h7
                         | io_inst_0_bits_inst[31:26] == 6'h6
                         | io_inst_0_bits_inst[31:26] == 6'h5
                         | io_inst_0_bits_inst[31:26] == 6'h4
                         | io_inst_0_bits_inst[31:26] == 6'h3
                         | io_inst_0_bits_inst[31:26] == 6'h2
                         | io_inst_0_bits_inst[31:26] == 6'h1
                         | ~(|(io_inst_0_bits_inst[31:26]))))
           | io_inst_0_bits_inst[14:12] == 3'h1
           & (io_inst_0_bits_inst[31:26] == 6'h7 | io_inst_0_bits_inst[31:26] == 6'h5
              | io_inst_0_bits_inst[31:26] == 6'h3 | io_inst_0_bits_inst[31:26] == 6'h1)
           | ~(|(io_inst_0_bits_inst[14:12]))
           & (io_inst_0_bits_inst[31:26] == 6'h30 | io_inst_0_bits_inst[31:26] == 6'h31)
           | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[31:26] == 6'h3c
           & io_inst_0_bits_inst[25]
           & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1))
        & (|{~io_rvvState_valid, io_rvvState_bits_vstart})) & rvvDynamicInterlock_0
    & ~(decodedInsts_d_rvv_ret_valid
        & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
           & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
           & ~(|(io_inst_0_bits_inst[11:7])) & _io_vmeVsDirty_T_44 | _io_vmeFpDirty_T_1
           & io_inst_0_bits_inst[14:12] == 3'h6 & io_inst_0_bits_inst[31:26] == 6'h10
           & io_inst_0_bits_inst[25] & (&(io_inst_0_bits_inst[24:20]))
           | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[31:26] == 6'h3c
           & io_inst_0_bits_inst[25]
           & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
           | (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
           & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
           & ~(|(io_inst_0_bits_inst[11:7])) & _io_vmeVsDirty_T_56 | _io_vmeFpDirty_T_1
           & io_inst_0_bits_inst[31:26] == 6'h3c & io_inst_0_bits_inst[25]
           & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
           | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
           & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
           & io_inst_0_bits_inst[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst[19:15]))
           | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
           & io_inst_0_bits_inst[31:26] == 6'h17 & io_inst_0_bits_inst[25]
           & ~(|(io_inst_0_bits_inst[11:7])) | _io_vmeFpDirty_T_1
           & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
           & io_inst_0_bits_inst[14:12] == 3'h6 & io_inst_0_bits_inst[24:20] == 5'h1c
           & ~(|(io_inst_0_bits_inst[19:15])) & ~(|(io_inst_0_bits_inst[11:7])))
        & vmeMsOffInterlock_msOff)
    & ~(decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
        & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
        & io_inst_0_bits_inst[14:12] == 3'h6 & io_inst_0_bits_inst[24:20] == 5'h1c
        & ~(|(io_inst_0_bits_inst[19:15])) & ~(|(io_inst_0_bits_inst[11:7]))
        & (~io_rvvState_valid | io_rvvState_bits_vill | ~io_retirement_buffer_empty
           | ~io_rvvIdle | io_lsuActive))
    & (~decodedInsts_d_rvv_ret_valid | ~io_rvvState_bits_vill
       | io_retirement_buffer_empty) & {3'h0, isLsu_0} <= _GEN_48
    & {3'h0, decodedInsts_d_rvv_ret_valid} <= io_rvvQueueCapacity
    & (|io_retirement_buffer_nSpace) & ~io_retirement_buffer_trap_pending
    & (~(_io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc) | io_retirement_buffer_empty)
    & (~((_io_rs2Read_0_valid_T_1 | decodedInsts_0_blt | decodedInsts_0_bge
          | decodedInsts_0_bltu | decodedInsts_0_bgeu) & io_inst_0_bits_inst[8])
       | io_retirement_buffer_empty) & singleStepInterlock_0
    & (~decodedInsts_0_mpause | coreIdle);
  wire        _alu_T_213 =
    decodedInsts_0_auipc | decodedInsts_0_addi | decodedInsts_0_add;
  wire        _alu_T_215 = decodedInsts_0_slti | decodedInsts_0_slt;
  wire        _alu_T_216 = decodedInsts_0_sltiu | decodedInsts_0_sltu;
  wire        _alu_T_217 = decodedInsts_0_xori | decodedInsts_0_xor;
  wire        _alu_T_218 = decodedInsts_0_ori | decodedInsts_0_or;
  wire        _alu_T_219 = decodedInsts_0_andi | decodedInsts_0_and;
  wire        _alu_T_220 = decodedInsts_0_slli | decodedInsts_0_sll;
  wire        _alu_T_221 = decodedInsts_0_srli | decodedInsts_0_srl;
  wire        _alu_T_222 = decodedInsts_0_srai | decodedInsts_0_sra;
  wire        io_alu_0_valid_0 =
    tryDispatch
    & (_alu_T_213 | decodedInsts_0_sub | _alu_T_215 | _alu_T_216 | _alu_T_217 | _alu_T_218
       | _alu_T_219 | _alu_T_220 | _alu_T_221 | _alu_T_222 | decodedInsts_0_lui
       | decodedInsts_0_andn | decodedInsts_0_orn | decodedInsts_0_xnor
       | decodedInsts_0_clz | decodedInsts_0_ctz | decodedInsts_0_cpop
       | decodedInsts_0_max | decodedInsts_0_maxu | decodedInsts_0_min
       | decodedInsts_0_minu | decodedInsts_0_sextb | decodedInsts_0_sexth
       | decodedInsts_0_rol | decodedInsts_0_ror | decodedInsts_0_orcb
       | decodedInsts_0_rev8 | decodedInsts_0_zexth | decodedInsts_0_rori);
  wire [3:0]  _bru_T_67 =
    {3'h0, decodedInsts_0_jalr} | {2'h0, decodedInsts_0_beq, 1'h0}
    | (decodedInsts_0_bne ? 4'h3 : 4'h0) | {1'h0, decodedInsts_0_blt, 2'h0}
    | (decodedInsts_0_bge ? 4'h5 : 4'h0) | (decodedInsts_0_bltu ? 4'h6 : 4'h0)
    | (decodedInsts_0_bgeu ? 4'h7 : 4'h0) | {decodedInsts_0_ebreak, 3'h0}
    | (decodedInsts_0_ecall ? 4'h9 : 4'h0) | (decodedInsts_0_mpause ? 4'ha : 4'h0)
    | (decodedInsts_0_mret ? 4'hb : 4'h0) | (decodedInsts_0_wfi ? 4'hc : 4'h0);
  wire [31:0] _bru_target_T_2 =
    io_inst_0_bits_addr
    + {{12{io_inst_0_bits_inst[31]}},
       io_inst_0_bits_inst[2]
         ? {io_inst_0_bits_inst[19:12],
            io_inst_0_bits_inst[20],
            io_inst_0_bits_inst[30:21]}
         : {{8{io_inst_0_bits_inst[31]}},
            io_inst_0_bits_inst[7],
            io_inst_0_bits_inst[30:25],
            io_inst_0_bits_inst[11:8]},
       1'h0};
  wire        _io_bru_0_valid_T =
    tryDispatch
    & (decodedInsts_0_jal | decodedInsts_0_jalr | decodedInsts_0_beq | decodedInsts_0_bne
       | decodedInsts_0_blt | decodedInsts_0_bge | decodedInsts_0_bltu
       | decodedInsts_0_bgeu | decodedInsts_0_ebreak | decodedInsts_0_ecall
       | decodedInsts_0_mpause | decodedInsts_0_mret | decodedInsts_0_wfi);
  wire        jalFault =
    _io_bru_0_valid_T & _bru_T_67 == 4'h0 & (|(_bru_target_T_2[1:0])) & ~io_branchTaken;
  wire        jalrFault =
    _io_bru_0_valid_T & _bru_T_67 == 4'h1 & io_jalrTarget_0_data[1] & ~io_branchTaken;
  wire        io_bru_0_valid_0 = _io_bru_0_valid_T & ~(jalFault | jalrFault);
  wire        io_mlu_0_valid_0 =
    tryDispatch
    & (decodedInsts_0_mul | decodedInsts_0_mulh | decodedInsts_0_mulhsu
       | decodedInsts_0_mulhu);
  wire        io_dvu_0_valid_0 =
    tryDispatch
    & (decodedInsts_0_div | decodedInsts_0_divu | decodedInsts_0_rem
       | decodedInsts_0_remu);
  wire        _lsu_T_159 =
    decodedInsts_floatValid & _rdMark_flt_valid_T_4 | decodedInsts_floatValid
    & _io_float_valid_T_3;
  wire        lsu_isVme =
    (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & io_inst_0_bits_inst[28:25] == 4'h9
    & (&(io_inst_0_bits_inst[14:12])) & ~(|(io_inst_0_bits_inst[11:7]));
  wire        lsu_isRvvLoad =
    decodedInsts_d_rvv_ret_valid & _io_vmeVsDirty_T_56 & ~lsu_isVme;
  wire        lsu_isRvvStore =
    decodedInsts_d_rvv_ret_valid & _io_vmeVsDirty_T_44 & ~lsu_isVme;
  wire        _lsu_T_15 = io_inst_0_bits_inst[27:26] == 2'h0;
  wire        _lsu_T_160 = lsu_isRvvLoad & _lsu_T_15;
  wire        _lsu_T_17 = io_inst_0_bits_inst[27:26] == 2'h1;
  wire        _lsu_T_161 = lsu_isRvvLoad & _lsu_T_17;
  wire        _lsu_T_19 = io_inst_0_bits_inst[27:26] == 2'h2;
  wire        _lsu_T_162 = lsu_isRvvLoad & _lsu_T_19;
  wire        _lsu_T_163 = lsu_isRvvLoad & (&(io_inst_0_bits_inst[27:26]));
  wire        _lsu_T_164 = lsu_isRvvStore & _lsu_T_15;
  wire        _lsu_T_165 = lsu_isRvvStore & _lsu_T_17;
  wire        _lsu_T_166 = lsu_isRvvStore & _lsu_T_19;
  wire        _lsu_T_167 = lsu_isRvvStore & (&(io_inst_0_bits_inst[27:26]));
  wire        lsu_isVmeLoad =
    decodedInsts_d_rvv_ret_valid & _io_vmeVsDirty_T_56
    & (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & io_inst_0_bits_inst[28:25] == 4'h9
    & (&(io_inst_0_bits_inst[14:12])) & ~(|(io_inst_0_bits_inst[11:7]));
  wire        lsu_isVmeStore =
    decodedInsts_d_rvv_ret_valid & _io_vmeVsDirty_T_44
    & (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & io_inst_0_bits_inst[28:25] == 4'h9
    & (&(io_inst_0_bits_inst[14:12])) & ~(|(io_inst_0_bits_inst[11:7]));
  wire        io_lsu_0_valid_0 =
    tryDispatch
    & (decodedInsts_0_lb | decodedInsts_0_lh | decodedInsts_0_lw | decodedInsts_0_lbu
       | decodedInsts_0_lhu | decodedInsts_0_sb | decodedInsts_0_sh | decodedInsts_0_sw
       | decodedInsts_0_wfi | decodedInsts_0_fencei | _lsu_T_159 | _lsu_T_160 | _lsu_T_161
       | _lsu_T_162 | _lsu_T_163 | _lsu_T_164 | _lsu_T_165 | _lsu_T_166 | _lsu_T_167
       | lsu_isVmeLoad | lsu_isVmeStore);
  wire [1:0]  _csr_T_17 = {1'h0, decodedInsts_0_csrrs} | {decodedInsts_0_csrrc, 1'h0};
  wire        csr_valid =
    decodedInsts_0_csrrw | decodedInsts_0_csrrs | decodedInsts_0_csrrc;
  wire        csr_op_valid =
    (io_inst_0_bits_inst[31:20] == 12'h0 | io_inst_0_bits_inst[31:20] == 12'h1
     | io_inst_0_bits_inst[31:20] == 12'h2 | io_inst_0_bits_inst[31:20] == 12'h3
     | io_inst_0_bits_inst[31:20] == 12'h8 | io_inst_0_bits_inst[31:20] == 12'h9
     | io_inst_0_bits_inst[31:20] == 12'ha | io_inst_0_bits_inst[31:20] == 12'h300
     | io_inst_0_bits_inst[31:20] == 12'h301 | io_inst_0_bits_inst[31:20] == 12'h304
     | io_inst_0_bits_inst[31:20] == 12'h305 | io_inst_0_bits_inst[31:20] == 12'h310
     | io_inst_0_bits_inst[31:20] == 12'h340 | io_inst_0_bits_inst[31:20] == 12'h341
     | io_inst_0_bits_inst[31:20] == 12'h342 | io_inst_0_bits_inst[31:20] == 12'h343
     | io_inst_0_bits_inst[31:20] == 12'h344 | io_inst_0_bits_inst[31:20] == 12'h7a0
     | io_inst_0_bits_inst[31:20] == 12'h7a1 | io_inst_0_bits_inst[31:20] == 12'h7a2
     | io_inst_0_bits_inst[31:20] == 12'h7a4 | io_inst_0_bits_inst[31:20] == 12'h7b0
     | io_inst_0_bits_inst[31:20] == 12'h7b1 | io_inst_0_bits_inst[31:20] == 12'h7b2
     | io_inst_0_bits_inst[31:20] == 12'h7b3 | io_inst_0_bits_inst[31:20] == 12'h7c0
     | io_inst_0_bits_inst[31:20] == 12'h7c1 | io_inst_0_bits_inst[31:20] == 12'h7c2
     | io_inst_0_bits_inst[31:20] == 12'h7c3 | io_inst_0_bits_inst[31:20] == 12'h7c4
     | io_inst_0_bits_inst[31:20] == 12'h7c5 | io_inst_0_bits_inst[31:20] == 12'h7c6
     | io_inst_0_bits_inst[31:20] == 12'h7c7 | io_inst_0_bits_inst[31:20] == 12'h7e0
     | io_inst_0_bits_inst[31:20] == 12'h7e1 | io_inst_0_bits_inst[31:20] == 12'hb00
     | io_inst_0_bits_inst[31:20] == 12'hb02 | io_inst_0_bits_inst[31:20] == 12'hb80
     | io_inst_0_bits_inst[31:20] == 12'hb82 | io_inst_0_bits_inst[31:20] == 12'hc20
     | io_inst_0_bits_inst[31:20] == 12'hc21 | io_inst_0_bits_inst[31:20] == 12'hc22
     | io_inst_0_bits_inst[31:20] == 12'hc23 | io_inst_0_bits_inst[31:20] == 12'hf11
     | io_inst_0_bits_inst[31:20] == 12'hf12 | io_inst_0_bits_inst[31:20] == 12'hf13
     | io_inst_0_bits_inst[31:20] == 12'hf14 | io_inst_0_bits_inst[31:20] == 12'hfc0
     | io_inst_0_bits_inst[31:20] == 12'hfc4 | io_inst_0_bits_inst[31:20] == 12'hfc8
     | io_inst_0_bits_inst[31:20] == 12'hfcc | io_inst_0_bits_inst[31:20] == 12'hfd0
     | io_inst_0_bits_inst[31:20] == 12'hfd4)
    & ~(~((|{_csr_T_17 == 2'h2, _csr_T_17 == 2'h1}) & ~(|(io_inst_0_bits_inst[19:15])))
        & (&(io_inst_0_bits_inst[31:30])));
  wire        io_csr_valid_0 =
    tryDispatch & csr_valid & csr_op_valid & io_float_ready
    & (io_rvvIdle
       | ~(io_inst_0_bits_inst[31:20] == 12'h9 | io_inst_0_bits_inst[31:20] == 12'hf
           | io_inst_0_bits_inst[31:20] == 12'hc23));
  assign io_rvv_0_valid_0 = tryDispatch & decodedInsts_d_rvv_ret_valid;
  wire        io_float_valid_0 =
    tryDispatch & decodedInsts_floatValid
    & ~(decodedInsts_floatValid & _rdMark_flt_valid_T_4 | decodedInsts_floatValid
        & _io_float_valid_T_3);
  wire        dispatched_3 = io_dvu_0_ready & io_dvu_0_valid_0;
  wire        dispatched_4 = io_lsu_0_ready & io_lsu_0_valid_0;
  wire        dispatched_8 = io_float_ready & io_float_valid_0;
  wire        lastReady_1 =
    io_alu_0_valid_0 | io_bru_0_valid_0 | io_mlu_0_valid_0 | dispatched_3 | dispatched_4
    | io_csr_valid_0 | tryDispatch & (decodedInsts_0_fence | decodedInsts_0_fencetso)
    | dispatched_7 | dispatched_8;
  wire        _GEN_49 =
    {(((decodedInsts_1_jalr | _rdMark_valid_T_77 | decodedInsts_1_lw | decodedInsts_1_lbu
        | decodedInsts_1_lhu | _io_rs2Read_1_valid_T_32 | decodedInsts_1_sw
        | decodedInsts_d_rvv_ret_1_valid
        & (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246}))
       & (|(io_inst_1_bits_inst[19:15]))
         ? 32'h1 << _GEN_38
         : 32'h0)
      | ((_rdMark_valid_T_77 | decodedInsts_1_lw | decodedInsts_1_lbu | decodedInsts_1_lhu
          | _io_rs2Read_1_valid_T_32 | decodedInsts_1_sw | decodedInsts_d_rvv_ret_1_valid
          & (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246}))
         & (_io_rs2Read_1_valid_T_1 | decodedInsts_1_blt | decodedInsts_1_bge
            | decodedInsts_1_bltu | decodedInsts_1_bgeu | _io_rs2Read_1_valid_T_6
            | decodedInsts_1_slt | decodedInsts_1_sltu | decodedInsts_1_xor
            | decodedInsts_1_or | decodedInsts_1_and | decodedInsts_1_xnor
            | decodedInsts_1_orn | decodedInsts_1_andn | decodedInsts_1_sll
            | decodedInsts_1_srl | decodedInsts_1_sra | _io_rs2Read_1_valid_T_24
            | decodedInsts_1_max | decodedInsts_1_maxu | decodedInsts_1_rol
            | decodedInsts_1_ror | _io_rs2Read_1_valid_T_32 | decodedInsts_1_sw
            | _io_rs2Read_1_valid_T_42 | decodedInsts_1_mulhsu | decodedInsts_1_mulhu
            | decodedInsts_d_rvv_ret_1_valid
            & ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
               & io_inst_1_bits_inst[27:26] == 2'h2 | (&(io_inst_1_bits_inst[14:12]))
               & io_inst_1_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_19
               & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h42
               & ~(|(io_inst_1_bits_inst[11:7]))
               | (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
               & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
               & ~(|(io_inst_1_bits_inst[11:7])))) & (|(io_inst_1_bits_inst[24:20]))
           ? 32'h1 << _GEN_39
           : 32'h0)) & (rdScoreboard_0 | io_scoreboard_regd),
     (((_io_rs2Read_1_valid_T_1 | decodedInsts_1_blt | decodedInsts_1_bge
        | decodedInsts_1_bltu | decodedInsts_1_bgeu | _io_rs2Read_1_valid_T_6
        | decodedInsts_1_slt | decodedInsts_1_sltu | decodedInsts_1_xor
        | decodedInsts_1_or | decodedInsts_1_and | decodedInsts_1_xnor
        | decodedInsts_1_orn | decodedInsts_1_andn | decodedInsts_1_sll
        | decodedInsts_1_srl | decodedInsts_1_sra | _io_rs2Set_1_valid_T_6
        | decodedInsts_1_sltiu | decodedInsts_1_xori | decodedInsts_1_ori
        | decodedInsts_1_andi | decodedInsts_1_slli | decodedInsts_1_srli
        | decodedInsts_1_srai | decodedInsts_1_rori | _io_rs2Set_1_valid_T_21
        | decodedInsts_1_cpop | decodedInsts_1_sextb | decodedInsts_1_sexth
        | decodedInsts_1_zexth | decodedInsts_1_orcb | decodedInsts_1_rev8
        | _io_rs2Read_1_valid_T_24 | decodedInsts_1_max | decodedInsts_1_maxu
        | decodedInsts_1_rol | decodedInsts_1_ror | _io_rs2Read_1_valid_T_42
        | decodedInsts_1_mulhsu | decodedInsts_1_mulhu | decodedInsts_1_jalr
        | decodedInsts_d_rvv_ret_1_valid
        & ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
           | io_inst_1_bits_inst[14:12] == 3'h4 | io_inst_1_bits_inst[14:12] == 3'h6
           | (&(io_inst_1_bits_inst[14:12])) & ~(&(io_inst_1_bits_inst[31:30]))
           & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
               & io_inst_1_bits_inst[31:29] == 3'h4 & io_inst_1_bits_inst[27:25] == 3'h4
               & io_inst_1_bits_inst[22:20] == 3'h4 & ~(|(io_inst_1_bits_inst[19:17]))
               & ~(|(io_inst_1_bits_inst[11:7]))) | _io_vmeFpDirty_T_19
           & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h42
           & ~(|(io_inst_1_bits_inst[11:7])) | _io_vmeFpDirty_T_19
           & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h44
           & ~(|(io_inst_1_bits_inst[24:20])) | _io_vmeFpDirty_T_19
           & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h44
           & io_inst_1_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_19
           & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h44
           & io_inst_1_bits_inst[24:20] == 5'h2)) & (|(io_inst_1_bits_inst[19:15]))
         ? 32'h1 << _GEN_38
         : 32'h0)
      | ((_io_rs2Read_1_valid_T_1 | decodedInsts_1_blt | decodedInsts_1_bge
          | decodedInsts_1_bltu | decodedInsts_1_bgeu | _io_rs2Read_1_valid_T_6
          | decodedInsts_1_slt | decodedInsts_1_sltu | decodedInsts_1_xor
          | decodedInsts_1_or | decodedInsts_1_and | decodedInsts_1_xnor
          | decodedInsts_1_orn | decodedInsts_1_andn | decodedInsts_1_sll
          | decodedInsts_1_srl | decodedInsts_1_sra | _io_rs2Read_1_valid_T_24
          | decodedInsts_1_max | decodedInsts_1_maxu | decodedInsts_1_rol
          | decodedInsts_1_ror | _io_rs2Read_1_valid_T_32 | decodedInsts_1_sw
          | _io_rs2Read_1_valid_T_42 | decodedInsts_1_mulhsu | decodedInsts_1_mulhu
          | decodedInsts_d_rvv_ret_1_valid
          & ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
             & io_inst_1_bits_inst[27:26] == 2'h2 | (&(io_inst_1_bits_inst[14:12]))
             & io_inst_1_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_19
             & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h42
             & ~(|(io_inst_1_bits_inst[11:7]))
             | (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
             & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
             & ~(|(io_inst_1_bits_inst[11:7])))) & (|(io_inst_1_bits_inst[24:20]))
           ? 32'h1 << _GEN_39
           : 32'h0)) & comb_1} == 64'h0
    & (rdScoreboard_rdOneHot_1 & comb_1[31:1]) == 31'h0;
  wire        _GEN_50 =
    ~(decodedInsts_d_rvv_ret_1_valid & _io_vmeFpDirty_T_19
      & (io_inst_1_bits_inst[14:12] == 3'h2
         & (io_inst_1_bits_inst[31:26] == 6'h31 | io_inst_1_bits_inst[31:26] == 6'h30
            | io_inst_1_bits_inst[31:26] == 6'h17
            | (io_inst_1_bits_inst[31:26] == (6'h14)
                 ? io_inst_1_bits_inst[19:15] == 5'h10
                   | io_inst_1_bits_inst[19:15] == 5'h3
                   | io_inst_1_bits_inst[19:15] == 5'h2
                   | io_inst_1_bits_inst[19:15] == 5'h1
                 : io_inst_1_bits_inst[31:26] == (6'h10)
                     ? io_inst_1_bits_inst[19:15] == 5'h11
                       | io_inst_1_bits_inst[19:15] == 5'h10
                     : io_inst_1_bits_inst[31:26] == 6'h7
                       | io_inst_1_bits_inst[31:26] == 6'h6
                       | io_inst_1_bits_inst[31:26] == 6'h5
                       | io_inst_1_bits_inst[31:26] == 6'h4
                       | io_inst_1_bits_inst[31:26] == 6'h3
                       | io_inst_1_bits_inst[31:26] == 6'h2
                       | io_inst_1_bits_inst[31:26] == 6'h1
                       | io_inst_1_bits_inst[31:26] == 6'h0))
         | io_inst_1_bits_inst[14:12] == 3'h1
         & (io_inst_1_bits_inst[31:26] == 6'h7 | io_inst_1_bits_inst[31:26] == 6'h5
            | io_inst_1_bits_inst[31:26] == 6'h3 | io_inst_1_bits_inst[31:26] == 6'h1)
         | ~(|(io_inst_1_bits_inst[14:12]))
         & (io_inst_1_bits_inst[31:26] == 6'h30 | io_inst_1_bits_inst[31:26] == 6'h31)
         | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[31:26] == 6'h3c
         & io_inst_1_bits_inst[25]
         & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1))
      & (|{configInvalid_1, io_rvvState_bits_vstart}))
    & ~(decodedInsts_d_rvv_ret_1_valid
        & (_io_vmeFpDirty_T_19
             ? ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12])))
               & ~(_io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h3
                   & io_inst_1_bits_inst[31:26] == 6'h27 & io_inst_1_bits_inst[25]
                   & io_inst_1_bits_inst[19:18] == 2'h0) | _io_vmeFpDirty_T_19
               & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h44
               & io_inst_1_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_19
               & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h44
               & io_inst_1_bits_inst[24:20] == 5'h2
             : ~((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
                 & ~(io_inst_1_bits_inst[28]) & ~(|(io_inst_1_bits_inst[27:26]))
                 & io_inst_1_bits_inst[24:20] == 5'h8))
        & (vtypeMtwidenInvalid_1 | io_rvvState_bits_vill))
    & ~(decodedInsts_d_rvv_ret_1_valid
        & (((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
            & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
            & ~(|(io_inst_1_bits_inst[11:7])) & _io_vmeVsDirty_T_234 | _io_vmeFpDirty_T_19
            & io_inst_1_bits_inst[14:12] == 3'h6 & io_inst_1_bits_inst[31:26] == 6'h10
            & io_inst_1_bits_inst[25] & (&(io_inst_1_bits_inst[24:20]))
            | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[31:26] == 6'h3c
            & io_inst_1_bits_inst[25]
            & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1)
            | (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
            & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
            & ~(|(io_inst_1_bits_inst[11:7])) & _io_vmeVsDirty_T_246 | _io_vmeFpDirty_T_19
            & io_inst_1_bits_inst[31:26] == 6'h3c & io_inst_1_bits_inst[25]
            & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1)
            | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
            & io_inst_1_bits_inst[31:26] == 6'h10 & io_inst_1_bits_inst[25]
            & io_inst_1_bits_inst[24:20] == 5'h1e & ~(|(io_inst_1_bits_inst[19:15]))
            | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
            & io_inst_1_bits_inst[31:26] == 6'h17 & io_inst_1_bits_inst[25]
            & ~(|(io_inst_1_bits_inst[11:7])) | _io_vmeFpDirty_T_19
            & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h44
            & io_inst_1_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_19
            & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h44
            & io_inst_1_bits_inst[24:20] == 5'h2)
           & (vtypeMtwidenInvalid_1 | ~(|io_rvvState_bits_mtwiden)) | _io_vmeFpDirty_T_19
           & io_inst_1_bits_inst[31:26] == 6'h3c & io_inst_1_bits_inst[25]
           & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1)
           & io_inst_1_bits_inst[14:12] == 3'h1 & csrInFlight
           | ~(~(_io_vmeFpDirty_T_19 & io_inst_1_bits_inst[31:26] == 6'h3c
                 & io_inst_1_bits_inst[25]
                 & (~(|(io_inst_1_bits_inst[14:12]))
                    | io_inst_1_bits_inst[14:12] == 3'h1))
               | io_inst_1_bits_inst[9:8] == 2'h0
               & ((|(io_inst_1_bits_inst[14:12]))
                    ? _rvvDynamicInterlock_isVtxmmLegal_fpAllowed_T_6
                      & (_rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_36
                         & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_37
                         & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_39
                         & ~io_rvvState_bits_altfmt & io_inst_1_bits_inst[16:15] == 2'h0
                         & io_inst_1_bits_inst[21:20] == 2'h0
                         | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51
                         & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52
                         & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54
                         & io_rvvState_bits_altfmt & ~(io_inst_1_bits_inst[17])
                         & ~(io_inst_1_bits_inst[15]) & ~(io_inst_1_bits_inst[22])
                         & ~(io_inst_1_bits_inst[20]))
                    : _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_30
                      & _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_31
                      & (&io_rvvState_bits_mtwiden) & io_inst_1_bits_inst[17:16] == 2'h0
                      & io_inst_1_bits_inst[22:21] == 2'h0
                      | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51
                      & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52
                      & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54
                      & ~(io_inst_1_bits_inst[17]) & ~(io_inst_1_bits_inst[15])
                      & ~(io_inst_1_bits_inst[22]) & ~(io_inst_1_bits_inst[20])))));
  wire        _GEN_51 =
    _GEN_50
    & ~(decodedInsts_d_rvv_ret_1_valid & (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
        & ~configInvalid_1
        & ~((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246}) & ~(io_inst_1_bits_inst[28])
            & ~(|(io_inst_1_bits_inst[27:26])) & io_inst_1_bits_inst[24:20] == 5'h8
            | ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
               & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
               & ~(|(io_inst_1_bits_inst[11:7]))
                 ? ~io_rvvState_bits_vill & (|io_rvvState_bits_mtwiden)
                 : ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
                    & ~(io_inst_1_bits_inst[28]) & ~(|(io_inst_1_bits_inst[27:26]))
                    & io_inst_1_bits_inst[24:20] == 5'hb
                    | $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8) > -5'sh3
                    & $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8) < 5'sh4
                    & rvvDynamicInterlock_isLsuLegal_totalRegs_1 < 9'h9
                    & {5'h0, io_inst_1_bits_inst[11:7]}
                    + {1'h0, rvvDynamicInterlock_isLsuLegal_totalRegs_1} < 10'h21
                    & (io_inst_1_bits_inst[9:7]
                       & _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135[2:0]
                       - 3'h1) == 3'h0
                    & (~(io_inst_1_bits_inst[26])
                       | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8) > -5'sh3
                       & $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8) < 5'sh4
                       & (io_inst_1_bits_inst[22:20]
                          & _rvvDynamicInterlock_isLsuLegal_T_65[2:0] - 3'h1) == 3'h0
                       & ((|decodedInsts_d_rvv_ret_1_bits_opcode)
                            ? rvvDynamicInterlock_isLsuLegal_widthEewLog2_1 == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_3
                              | rvvDynamicInterlock_isLsuLegal_segNoOverlap_1
                            : (|(io_inst_1_bits_inst[31:29]))
                                ? rvvDynamicInterlock_isLsuLegal_segNoOverlap_1
                                : $signed(rvvDynamicInterlock_isLsuLegal_widthEewLog2_1) > $signed(_rvvDynamicInterlock_isLsuLegal_sewLog2_T_3)
                                    ? (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_134
                                         & {2'h3,
                                            ~(_rvvDynamicInterlock_isLsuLegal_T_65[2:0]
                                              - 3'h1)}))
                                      | (io_inst_1_bits_inst[9:7]
                                         & _rvvDynamicInterlock_isLsuLegal_T_65[2:0]
                                         - 3'h1) == 3'h0
                                    : rvvDynamicInterlock_isLsuLegal_widthEewLog2_1
                                      + 5'h1 == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_3
                                        ? (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_134
                                             & {2'h3,
                                                ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135[2:0]
                                                  - 3'h1)}))
                                          | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8) > -5'sh1
                                          & (io_inst_1_bits_inst[22:20]
                                             & _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135[2:0]
                                             - 3'h1) == _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_125[2:0]
                                        : rvvDynamicInterlock_isLsuLegal_widthEewLog2_1
                                          + 5'h2 != _rvvDynamicInterlock_isLsuLegal_sewLog2_T_3
                                          | (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_134
                                               & {2'h3,
                                                  ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135[2:0]
                                                    - 3'h1)}))
                                          | rvvDynamicInterlock_isLsuLegal_shiftData_1 == 2'h2
                                          & (&(io_inst_1_bits_inst[21:20]))
                                          | (&rvvDynamicInterlock_isLsuLegal_shiftData_1)
                                          & io_inst_1_bits_inst[22:20] == 3'h6)))
                   & ~io_rvvState_bits_vill)))
    & ~(decodedInsts_d_rvv_ret_1_valid
        & ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
           & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
           & ~(|(io_inst_1_bits_inst[11:7])) & _io_vmeVsDirty_T_234 | _io_vmeFpDirty_T_19
           & io_inst_1_bits_inst[14:12] == 3'h6 & io_inst_1_bits_inst[31:26] == 6'h10
           & io_inst_1_bits_inst[25] & (&(io_inst_1_bits_inst[24:20]))
           | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[31:26] == 6'h3c
           & io_inst_1_bits_inst[25]
           & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1)
           | (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
           & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
           & ~(|(io_inst_1_bits_inst[11:7])) & _io_vmeVsDirty_T_246 | _io_vmeFpDirty_T_19
           & io_inst_1_bits_inst[31:26] == 6'h3c & io_inst_1_bits_inst[25]
           & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1)
           | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
           & io_inst_1_bits_inst[31:26] == 6'h10 & io_inst_1_bits_inst[25]
           & io_inst_1_bits_inst[24:20] == 5'h1e & ~(|(io_inst_1_bits_inst[19:15]))
           | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
           & io_inst_1_bits_inst[31:26] == 6'h17 & io_inst_1_bits_inst[25]
           & ~(|(io_inst_1_bits_inst[11:7])) | _io_vmeFpDirty_T_19
           & io_inst_1_bits_inst[31:26] == 6'h10 & io_inst_1_bits_inst[25]
           & io_inst_1_bits_inst[14:12] == 3'h6 & io_inst_1_bits_inst[24:20] == 5'h1c
           & ~(|(io_inst_1_bits_inst[19:15])) & ~(|(io_inst_1_bits_inst[11:7])))
        & vmeMsOffInterlock_msOff)
    & ~(decodedInsts_d_rvv_ret_1_valid & _io_vmeFpDirty_T_19
        & io_inst_1_bits_inst[31:26] == 6'h10 & io_inst_1_bits_inst[25]
        & io_inst_1_bits_inst[14:12] == 3'h6 & io_inst_1_bits_inst[24:20] == 5'h1c
        & ~(|(io_inst_1_bits_inst[19:15])) & ~(|(io_inst_1_bits_inst[11:7]))
        & (configInvalid_1 | io_rvvState_bits_vill | ~io_retirement_buffer_empty
           | ~io_rvvIdle | io_lsuActive))
    & (~decodedInsts_d_rvv_ret_1_valid | ~io_rvvState_bits_vill)
    & _isLsuCount_T_1 <= _GEN_48 & _rvvInterlock_isRvvCount_T_1 <= io_rvvQueueCapacity
    & (|{decodedInsts_1_lui,
         decodedInsts_1_auipc,
         decodedInsts_1_jal,
         decodedInsts_1_jalr,
         decodedInsts_1_beq,
         decodedInsts_1_bne,
         decodedInsts_1_blt,
         decodedInsts_1_bge,
         decodedInsts_1_bltu,
         decodedInsts_1_bgeu,
         decodedInsts_1_lb,
         decodedInsts_1_lh,
         decodedInsts_1_lw,
         decodedInsts_1_lbu,
         decodedInsts_1_lhu,
         decodedInsts_1_sb,
         decodedInsts_1_sh,
         decodedInsts_1_sw,
         decodedInsts_1_addi,
         decodedInsts_1_slti,
         decodedInsts_1_sltiu,
         decodedInsts_1_xori,
         decodedInsts_1_ori,
         decodedInsts_1_andi,
         decodedInsts_1_slli,
         decodedInsts_1_srli,
         decodedInsts_1_srai,
         decodedInsts_1_add,
         decodedInsts_1_sub,
         decodedInsts_1_slt,
         decodedInsts_1_sltu,
         decodedInsts_1_xor,
         decodedInsts_1_or,
         decodedInsts_1_and,
         decodedInsts_1_sll,
         decodedInsts_1_srl,
         decodedInsts_1_sra,
         decodedInsts_1_mul,
         decodedInsts_1_mulh,
         decodedInsts_1_mulhsu,
         decodedInsts_1_mulhu,
         decodedInsts_1_andn,
         decodedInsts_1_orn,
         decodedInsts_1_xnor,
         decodedInsts_1_clz,
         decodedInsts_1_ctz,
         decodedInsts_1_cpop,
         decodedInsts_1_max,
         decodedInsts_1_maxu,
         decodedInsts_1_min,
         decodedInsts_1_minu,
         decodedInsts_1_sextb,
         decodedInsts_1_sexth,
         decodedInsts_1_rol,
         decodedInsts_1_ror,
         decodedInsts_1_orcb,
         decodedInsts_1_rev8,
         decodedInsts_1_zexth,
         decodedInsts_1_rori,
         decodedInsts_d_rvv_ret_1_valid}) & (|(io_retirement_buffer_nSpace[4:1]))
    & ~io_retirement_buffer_trap_pending
    & (~((_io_rs2Read_1_valid_T_1 | decodedInsts_1_blt | decodedInsts_1_bge
          | decodedInsts_1_bltu | decodedInsts_1_bgeu) & io_inst_1_bits_inst[8])
       | io_retirement_buffer_empty) & ~io_single_step;
  wire        tryDispatch_1 =
    lastReady_1 & ~io_halted & ~io_interlock & io_inst_1_valid & ~isJump_0 & _GEN_49
    & ((decodedInsts_d_rvv_ret_1_valid & _io_vmeFpDirty_T_19
        & io_inst_1_bits_inst[14:12] == (3'h5)
          ? 32'h1 << _GEN_38
          : 32'h0) & fcomb_1) == 32'h0 & (floatRdScoreboard_1 & fcomb_1) == 32'h0
    & ~isBranch_0
    & ~(_slot0Interlock_T_208 | decodedInsts_0_wfi | decodedInsts_0_mpause
        | _io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc | decodedInsts_floatValid
        | decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
        & io_inst_0_bits_inst[14:12] == 3'h5 | decodedInsts_d_rvv_ret_valid
        & _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h1
        & io_inst_0_bits_inst[31:26] == 6'h10 | decodedInsts_d_rvv_ret_valid
        & _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[31:26] == 6'h10
        & io_inst_0_bits_inst[25] & io_inst_0_bits_inst[14:12] == 3'h6
        & io_inst_0_bits_inst[24:20] == 5'h1c & ~(|(io_inst_0_bits_inst[19:15]))
        & ~(|(io_inst_0_bits_inst[11:7]))
        | (_io_rs2Read_0_valid_T_1 | decodedInsts_0_blt | decodedInsts_0_bge
           | decodedInsts_0_bltu | decodedInsts_0_bgeu) & io_inst_0_bits_inst[8])
    & ~(decodedInsts_d_rvv_ret_1_valid & _io_vmeFpDirty_T_19
        & io_inst_1_bits_inst[14:12] == 3'h5 | decodedInsts_d_rvv_ret_1_valid
        & _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h1
        & io_inst_1_bits_inst[31:26] == 6'h10 | decodedInsts_d_rvv_ret_1_valid
        & _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[31:26] == 6'h10
        & io_inst_1_bits_inst[25] & io_inst_1_bits_inst[14:12] == 3'h6
        & io_inst_1_bits_inst[24:20] == 5'h1c & ~(|(io_inst_1_bits_inst[19:15]))
        & ~(|(io_inst_1_bits_inst[11:7]))
        | (_io_rs2Read_1_valid_T_1 | decodedInsts_1_blt | decodedInsts_1_bge
           | decodedInsts_1_bltu | decodedInsts_1_bgeu) & io_inst_1_bits_inst[8])
    & (~decodedInsts_d_rvv_ret_1_valid
       | {_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246} == 2'h0
       | ~decodedInsts_d_rvv_ret_valid & io_rvvState_valid
       & ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246}) & ~(io_inst_1_bits_inst[28])
          & ~(|(io_inst_1_bits_inst[27:26])) & io_inst_1_bits_inst[24:20] == 5'h8
          | ~configInvalid_1))
    & ~(decodedInsts_d_rvv_ret_1_valid & rvvConfigInterlock_ffPending_1) & _GEN_51;
  wire        _alu_T_506 =
    decodedInsts_1_auipc | decodedInsts_1_addi | decodedInsts_1_add;
  wire        _alu_T_508 = decodedInsts_1_slti | decodedInsts_1_slt;
  wire        _alu_T_509 = decodedInsts_1_sltiu | decodedInsts_1_sltu;
  wire        _alu_T_510 = decodedInsts_1_xori | decodedInsts_1_xor;
  wire        _alu_T_511 = decodedInsts_1_ori | decodedInsts_1_or;
  wire        _alu_T_512 = decodedInsts_1_andi | decodedInsts_1_and;
  wire        _alu_T_513 = decodedInsts_1_slli | decodedInsts_1_sll;
  wire        _alu_T_514 = decodedInsts_1_srli | decodedInsts_1_srl;
  wire        _alu_T_515 = decodedInsts_1_srai | decodedInsts_1_sra;
  wire        io_alu_1_valid_0 =
    tryDispatch_1
    & (_alu_T_506 | decodedInsts_1_sub | _alu_T_508 | _alu_T_509 | _alu_T_510 | _alu_T_511
       | _alu_T_512 | _alu_T_513 | _alu_T_514 | _alu_T_515 | decodedInsts_1_lui
       | decodedInsts_1_andn | decodedInsts_1_orn | decodedInsts_1_xnor
       | decodedInsts_1_clz | decodedInsts_1_ctz | decodedInsts_1_cpop
       | decodedInsts_1_max | decodedInsts_1_maxu | decodedInsts_1_min
       | decodedInsts_1_minu | decodedInsts_1_sextb | decodedInsts_1_sexth
       | decodedInsts_1_rol | decodedInsts_1_ror | decodedInsts_1_orcb
       | decodedInsts_1_rev8 | decodedInsts_1_zexth | decodedInsts_1_rori);
  wire [3:0]  _bru_T_163 =
    {3'h0, decodedInsts_1_jalr} | {2'h0, decodedInsts_1_beq, 1'h0}
    | (decodedInsts_1_bne ? 4'h3 : 4'h0) | {1'h0, decodedInsts_1_blt, 2'h0}
    | (decodedInsts_1_bge ? 4'h5 : 4'h0) | (decodedInsts_1_bltu ? 4'h6 : 4'h0)
    | (decodedInsts_1_bgeu ? 4'h7 : 4'h0);
  wire [31:0] _bru_target_T_5 =
    io_inst_1_bits_addr
    + {{12{io_inst_1_bits_inst[31]}},
       io_inst_1_bits_inst[2]
         ? {io_inst_1_bits_inst[19:12],
            io_inst_1_bits_inst[20],
            io_inst_1_bits_inst[30:21]}
         : {{8{io_inst_1_bits_inst[31]}},
            io_inst_1_bits_inst[7],
            io_inst_1_bits_inst[30:25],
            io_inst_1_bits_inst[11:8]},
       1'h0};
  wire        _io_bru_1_valid_T =
    tryDispatch_1
    & (decodedInsts_1_jal | decodedInsts_1_jalr | decodedInsts_1_beq | decodedInsts_1_bne
       | decodedInsts_1_blt | decodedInsts_1_bge | decodedInsts_1_bltu
       | decodedInsts_1_bgeu);
  wire        jalFault_1 =
    _io_bru_1_valid_T & _bru_T_163[2:0] == 3'h0 & (|(_bru_target_T_5[1:0]))
    & ~io_branchTaken;
  wire        jalrFault_1 =
    _io_bru_1_valid_T & _bru_T_163[2:0] == 3'h1 & io_jalrTarget_1_data[1]
    & ~io_branchTaken;
  wire        io_bru_1_valid_0 = _io_bru_1_valid_T & ~(jalFault_1 | jalrFault_1);
  wire        io_mlu_1_valid_0 =
    tryDispatch_1
    & (decodedInsts_1_mul | decodedInsts_1_mulh | decodedInsts_1_mulhsu
       | decodedInsts_1_mulhu);
  wire        lsu_isVme_1 =
    (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246}) & io_inst_1_bits_inst[28:25] == 4'h9
    & (&(io_inst_1_bits_inst[14:12])) & ~(|(io_inst_1_bits_inst[11:7]));
  wire        lsu_isRvvLoad_1 =
    decodedInsts_d_rvv_ret_1_valid & _io_vmeVsDirty_T_246 & ~lsu_isVme_1;
  wire        lsu_isRvvStore_1 =
    decodedInsts_d_rvv_ret_1_valid & _io_vmeVsDirty_T_234 & ~lsu_isVme_1;
  wire        _lsu_T_211 = io_inst_1_bits_inst[27:26] == 2'h0;
  wire        _lsu_T_356 = lsu_isRvvLoad_1 & _lsu_T_211;
  wire        _lsu_T_213 = io_inst_1_bits_inst[27:26] == 2'h1;
  wire        _lsu_T_357 = lsu_isRvvLoad_1 & _lsu_T_213;
  wire        _lsu_T_215 = io_inst_1_bits_inst[27:26] == 2'h2;
  wire        _lsu_T_358 = lsu_isRvvLoad_1 & _lsu_T_215;
  wire        _lsu_T_359 = lsu_isRvvLoad_1 & (&(io_inst_1_bits_inst[27:26]));
  wire        _lsu_T_360 = lsu_isRvvStore_1 & _lsu_T_211;
  wire        _lsu_T_361 = lsu_isRvvStore_1 & _lsu_T_213;
  wire        _lsu_T_362 = lsu_isRvvStore_1 & _lsu_T_215;
  wire        _lsu_T_363 = lsu_isRvvStore_1 & (&(io_inst_1_bits_inst[27:26]));
  wire        lsu_isVmeLoad_1 =
    decodedInsts_d_rvv_ret_1_valid & _io_vmeVsDirty_T_246
    & (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246}) & io_inst_1_bits_inst[28:25] == 4'h9
    & (&(io_inst_1_bits_inst[14:12])) & ~(|(io_inst_1_bits_inst[11:7]));
  wire        lsu_isVmeStore_1 =
    decodedInsts_d_rvv_ret_1_valid & _io_vmeVsDirty_T_234
    & (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246}) & io_inst_1_bits_inst[28:25] == 4'h9
    & (&(io_inst_1_bits_inst[14:12])) & ~(|(io_inst_1_bits_inst[11:7]));
  wire        io_lsu_1_valid_0 =
    tryDispatch_1
    & (decodedInsts_1_lb | decodedInsts_1_lh | decodedInsts_1_lw | decodedInsts_1_lbu
       | decodedInsts_1_lhu | decodedInsts_1_sb | decodedInsts_1_sh | decodedInsts_1_sw
       | _lsu_T_356 | _lsu_T_357 | _lsu_T_358 | _lsu_T_359 | _lsu_T_360 | _lsu_T_361
       | _lsu_T_362 | _lsu_T_363 | lsu_isVmeLoad_1 | lsu_isVmeStore_1);
  assign io_rvv_1_valid_0 = tryDispatch_1 & decodedInsts_d_rvv_ret_1_valid;
  wire        dispatched_2_1 = io_mlu_1_ready & io_mlu_1_valid_0;
  wire        dispatched_4_1 = io_lsu_1_ready & io_lsu_1_valid_0;
  wire        lastReady_2 =
    io_alu_1_valid_0 | io_bru_1_valid_0 | dispatched_2_1 | dispatched_4_1 | dispatched_5;
  wire        _GEN_52 =
    {(((decodedInsts_2_jalr | _rdMark_valid_T_147 | decodedInsts_2_lw | decodedInsts_2_lbu
        | decodedInsts_2_lhu | _io_rs2Read_2_valid_T_32 | decodedInsts_2_sw
        | decodedInsts_d_rvv_ret_2_valid
        & (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436}))
       & (|(io_inst_2_bits_inst[19:15]))
         ? 32'h1 << _GEN_40
         : 32'h0)
      | ((_rdMark_valid_T_147 | decodedInsts_2_lw | decodedInsts_2_lbu
          | decodedInsts_2_lhu | _io_rs2Read_2_valid_T_32 | decodedInsts_2_sw
          | decodedInsts_d_rvv_ret_2_valid
          & (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436}))
         & (_io_rs2Read_2_valid_T_1 | decodedInsts_2_blt | decodedInsts_2_bge
            | decodedInsts_2_bltu | decodedInsts_2_bgeu | _io_rs2Read_2_valid_T_6
            | decodedInsts_2_slt | decodedInsts_2_sltu | decodedInsts_2_xor
            | decodedInsts_2_or | decodedInsts_2_and | decodedInsts_2_xnor
            | decodedInsts_2_orn | decodedInsts_2_andn | decodedInsts_2_sll
            | decodedInsts_2_srl | decodedInsts_2_sra | _io_rs2Read_2_valid_T_24
            | decodedInsts_2_max | decodedInsts_2_maxu | decodedInsts_2_rol
            | decodedInsts_2_ror | _io_rs2Read_2_valid_T_32 | decodedInsts_2_sw
            | _io_rs2Read_2_valid_T_42 | decodedInsts_2_mulhsu | decodedInsts_2_mulhu
            | decodedInsts_d_rvv_ret_2_valid
            & ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
               & io_inst_2_bits_inst[27:26] == 2'h2 | (&(io_inst_2_bits_inst[14:12]))
               & io_inst_2_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_37
               & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h42
               & ~(|(io_inst_2_bits_inst[11:7]))
               | (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
               & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
               & ~(|(io_inst_2_bits_inst[11:7])))) & (|(io_inst_2_bits_inst[24:20]))
           ? 32'h1 << _GEN_41
           : 32'h0)) & (scoreboardScan_2 | io_scoreboard_regd),
     (((_io_rs2Read_2_valid_T_1 | decodedInsts_2_blt | decodedInsts_2_bge
        | decodedInsts_2_bltu | decodedInsts_2_bgeu | _io_rs2Read_2_valid_T_6
        | decodedInsts_2_slt | decodedInsts_2_sltu | decodedInsts_2_xor
        | decodedInsts_2_or | decodedInsts_2_and | decodedInsts_2_xnor
        | decodedInsts_2_orn | decodedInsts_2_andn | decodedInsts_2_sll
        | decodedInsts_2_srl | decodedInsts_2_sra | _io_rs2Set_2_valid_T_6
        | decodedInsts_2_sltiu | decodedInsts_2_xori | decodedInsts_2_ori
        | decodedInsts_2_andi | decodedInsts_2_slli | decodedInsts_2_srli
        | decodedInsts_2_srai | decodedInsts_2_rori | _io_rs2Set_2_valid_T_21
        | decodedInsts_2_cpop | decodedInsts_2_sextb | decodedInsts_2_sexth
        | decodedInsts_2_zexth | decodedInsts_2_orcb | decodedInsts_2_rev8
        | _io_rs2Read_2_valid_T_24 | decodedInsts_2_max | decodedInsts_2_maxu
        | decodedInsts_2_rol | decodedInsts_2_ror | _io_rs2Read_2_valid_T_42
        | decodedInsts_2_mulhsu | decodedInsts_2_mulhu | decodedInsts_2_jalr
        | decodedInsts_d_rvv_ret_2_valid
        & ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
           | io_inst_2_bits_inst[14:12] == 3'h4 | io_inst_2_bits_inst[14:12] == 3'h6
           | (&(io_inst_2_bits_inst[14:12])) & ~(&(io_inst_2_bits_inst[31:30]))
           & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
               & io_inst_2_bits_inst[31:29] == 3'h4 & io_inst_2_bits_inst[27:25] == 3'h4
               & io_inst_2_bits_inst[22:20] == 3'h4 & ~(|(io_inst_2_bits_inst[19:17]))
               & ~(|(io_inst_2_bits_inst[11:7]))) | _io_vmeFpDirty_T_37
           & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h42
           & ~(|(io_inst_2_bits_inst[11:7])) | _io_vmeFpDirty_T_37
           & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h44
           & ~(|(io_inst_2_bits_inst[24:20])) | _io_vmeFpDirty_T_37
           & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h44
           & io_inst_2_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_37
           & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h44
           & io_inst_2_bits_inst[24:20] == 5'h2)) & (|(io_inst_2_bits_inst[19:15]))
         ? 32'h1 << _GEN_40
         : 32'h0)
      | ((_io_rs2Read_2_valid_T_1 | decodedInsts_2_blt | decodedInsts_2_bge
          | decodedInsts_2_bltu | decodedInsts_2_bgeu | _io_rs2Read_2_valid_T_6
          | decodedInsts_2_slt | decodedInsts_2_sltu | decodedInsts_2_xor
          | decodedInsts_2_or | decodedInsts_2_and | decodedInsts_2_xnor
          | decodedInsts_2_orn | decodedInsts_2_andn | decodedInsts_2_sll
          | decodedInsts_2_srl | decodedInsts_2_sra | _io_rs2Read_2_valid_T_24
          | decodedInsts_2_max | decodedInsts_2_maxu | decodedInsts_2_rol
          | decodedInsts_2_ror | _io_rs2Read_2_valid_T_32 | decodedInsts_2_sw
          | _io_rs2Read_2_valid_T_42 | decodedInsts_2_mulhsu | decodedInsts_2_mulhu
          | decodedInsts_d_rvv_ret_2_valid
          & ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
             & io_inst_2_bits_inst[27:26] == 2'h2 | (&(io_inst_2_bits_inst[14:12]))
             & io_inst_2_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_37
             & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h42
             & ~(|(io_inst_2_bits_inst[11:7]))
             | (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
             & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
             & ~(|(io_inst_2_bits_inst[11:7])))) & (|(io_inst_2_bits_inst[24:20]))
           ? 32'h1 << _GEN_41
           : 32'h0)) & comb_2} == 64'h0
    & (rdScoreboard_rdOneHot_2 & comb_2[31:1]) == 31'h0;
  wire        _GEN_53 =
    ~(decodedInsts_d_rvv_ret_2_valid & _io_vmeFpDirty_T_37
      & (io_inst_2_bits_inst[14:12] == 3'h2
         & (io_inst_2_bits_inst[31:26] == 6'h31 | io_inst_2_bits_inst[31:26] == 6'h30
            | io_inst_2_bits_inst[31:26] == 6'h17
            | (io_inst_2_bits_inst[31:26] == (6'h14)
                 ? io_inst_2_bits_inst[19:15] == 5'h10
                   | io_inst_2_bits_inst[19:15] == 5'h3
                   | io_inst_2_bits_inst[19:15] == 5'h2
                   | io_inst_2_bits_inst[19:15] == 5'h1
                 : io_inst_2_bits_inst[31:26] == (6'h10)
                     ? io_inst_2_bits_inst[19:15] == 5'h11
                       | io_inst_2_bits_inst[19:15] == 5'h10
                     : io_inst_2_bits_inst[31:26] == 6'h7
                       | io_inst_2_bits_inst[31:26] == 6'h6
                       | io_inst_2_bits_inst[31:26] == 6'h5
                       | io_inst_2_bits_inst[31:26] == 6'h4
                       | io_inst_2_bits_inst[31:26] == 6'h3
                       | io_inst_2_bits_inst[31:26] == 6'h2
                       | io_inst_2_bits_inst[31:26] == 6'h1
                       | io_inst_2_bits_inst[31:26] == 6'h0))
         | io_inst_2_bits_inst[14:12] == 3'h1
         & (io_inst_2_bits_inst[31:26] == 6'h7 | io_inst_2_bits_inst[31:26] == 6'h5
            | io_inst_2_bits_inst[31:26] == 6'h3 | io_inst_2_bits_inst[31:26] == 6'h1)
         | ~(|(io_inst_2_bits_inst[14:12]))
         & (io_inst_2_bits_inst[31:26] == 6'h30 | io_inst_2_bits_inst[31:26] == 6'h31)
         | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[31:26] == 6'h3c
         & io_inst_2_bits_inst[25]
         & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1))
      & (|{configInvalid_2, io_rvvState_bits_vstart}))
    & ~(decodedInsts_d_rvv_ret_2_valid
        & (_io_vmeFpDirty_T_37
             ? ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12])))
               & ~(_io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h3
                   & io_inst_2_bits_inst[31:26] == 6'h27 & io_inst_2_bits_inst[25]
                   & io_inst_2_bits_inst[19:18] == 2'h0) | _io_vmeFpDirty_T_37
               & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h44
               & io_inst_2_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_37
               & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h44
               & io_inst_2_bits_inst[24:20] == 5'h2
             : ~((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
                 & ~(io_inst_2_bits_inst[28]) & ~(|(io_inst_2_bits_inst[27:26]))
                 & io_inst_2_bits_inst[24:20] == 5'h8))
        & (vtypeMtwidenInvalid_2 | io_rvvState_bits_vill))
    & ~(decodedInsts_d_rvv_ret_2_valid
        & (((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
            & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
            & ~(|(io_inst_2_bits_inst[11:7])) & _io_vmeVsDirty_T_424 | _io_vmeFpDirty_T_37
            & io_inst_2_bits_inst[14:12] == 3'h6 & io_inst_2_bits_inst[31:26] == 6'h10
            & io_inst_2_bits_inst[25] & (&(io_inst_2_bits_inst[24:20]))
            | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[31:26] == 6'h3c
            & io_inst_2_bits_inst[25]
            & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1)
            | (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
            & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
            & ~(|(io_inst_2_bits_inst[11:7])) & _io_vmeVsDirty_T_436 | _io_vmeFpDirty_T_37
            & io_inst_2_bits_inst[31:26] == 6'h3c & io_inst_2_bits_inst[25]
            & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1)
            | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
            & io_inst_2_bits_inst[31:26] == 6'h10 & io_inst_2_bits_inst[25]
            & io_inst_2_bits_inst[24:20] == 5'h1e & ~(|(io_inst_2_bits_inst[19:15]))
            | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
            & io_inst_2_bits_inst[31:26] == 6'h17 & io_inst_2_bits_inst[25]
            & ~(|(io_inst_2_bits_inst[11:7])) | _io_vmeFpDirty_T_37
            & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h44
            & io_inst_2_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_37
            & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h44
            & io_inst_2_bits_inst[24:20] == 5'h2)
           & (vtypeMtwidenInvalid_2 | ~(|io_rvvState_bits_mtwiden)) | _io_vmeFpDirty_T_37
           & io_inst_2_bits_inst[31:26] == 6'h3c & io_inst_2_bits_inst[25]
           & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1)
           & io_inst_2_bits_inst[14:12] == 3'h1 & csrInFlight
           | ~(~(_io_vmeFpDirty_T_37 & io_inst_2_bits_inst[31:26] == 6'h3c
                 & io_inst_2_bits_inst[25]
                 & (~(|(io_inst_2_bits_inst[14:12]))
                    | io_inst_2_bits_inst[14:12] == 3'h1))
               | io_inst_2_bits_inst[9:8] == 2'h0
               & ((|(io_inst_2_bits_inst[14:12]))
                    ? _rvvDynamicInterlock_isVtxmmLegal_fpAllowed_T_6
                      & (_rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_36
                         & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_37
                         & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_39
                         & ~io_rvvState_bits_altfmt & io_inst_2_bits_inst[16:15] == 2'h0
                         & io_inst_2_bits_inst[21:20] == 2'h0
                         | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51
                         & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52
                         & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54
                         & io_rvvState_bits_altfmt & ~(io_inst_2_bits_inst[17])
                         & ~(io_inst_2_bits_inst[15]) & ~(io_inst_2_bits_inst[22])
                         & ~(io_inst_2_bits_inst[20]))
                    : _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_30
                      & _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_31
                      & (&io_rvvState_bits_mtwiden) & io_inst_2_bits_inst[17:16] == 2'h0
                      & io_inst_2_bits_inst[22:21] == 2'h0
                      | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51
                      & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52
                      & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54
                      & ~(io_inst_2_bits_inst[17]) & ~(io_inst_2_bits_inst[15])
                      & ~(io_inst_2_bits_inst[22]) & ~(io_inst_2_bits_inst[20])))));
  wire        _GEN_54 =
    _GEN_53
    & ~(decodedInsts_d_rvv_ret_2_valid & (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
        & ~configInvalid_2
        & ~((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436}) & ~(io_inst_2_bits_inst[28])
            & ~(|(io_inst_2_bits_inst[27:26])) & io_inst_2_bits_inst[24:20] == 5'h8
            | ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
               & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
               & ~(|(io_inst_2_bits_inst[11:7]))
                 ? ~io_rvvState_bits_vill & (|io_rvvState_bits_mtwiden)
                 : ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
                    & ~(io_inst_2_bits_inst[28]) & ~(|(io_inst_2_bits_inst[27:26]))
                    & io_inst_2_bits_inst[24:20] == 5'hb
                    | $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13) > -5'sh3
                    & $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13) < 5'sh4
                    & rvvDynamicInterlock_isLsuLegal_totalRegs_2 < 9'h9
                    & {5'h0, io_inst_2_bits_inst[11:7]}
                    + {1'h0, rvvDynamicInterlock_isLsuLegal_totalRegs_2} < 10'h21
                    & (io_inst_2_bits_inst[9:7]
                       & _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214[2:0]
                       - 3'h1) == 3'h0
                    & (~(io_inst_2_bits_inst[26])
                       | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13) > -5'sh3
                       & $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13) < 5'sh4
                       & (io_inst_2_bits_inst[22:20]
                          & _rvvDynamicInterlock_isLsuLegal_T_125[2:0] - 3'h1) == 3'h0
                       & ((|decodedInsts_d_rvv_ret_2_bits_opcode)
                            ? rvvDynamicInterlock_isLsuLegal_widthEewLog2_2 == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_5
                              | rvvDynamicInterlock_isLsuLegal_segNoOverlap_2
                            : (|(io_inst_2_bits_inst[31:29]))
                                ? rvvDynamicInterlock_isLsuLegal_segNoOverlap_2
                                : $signed(rvvDynamicInterlock_isLsuLegal_widthEewLog2_2) > $signed(_rvvDynamicInterlock_isLsuLegal_sewLog2_T_5)
                                    ? (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_213
                                         & {2'h3,
                                            ~(_rvvDynamicInterlock_isLsuLegal_T_125[2:0]
                                              - 3'h1)}))
                                      | (io_inst_2_bits_inst[9:7]
                                         & _rvvDynamicInterlock_isLsuLegal_T_125[2:0]
                                         - 3'h1) == 3'h0
                                    : rvvDynamicInterlock_isLsuLegal_widthEewLog2_2
                                      + 5'h1 == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_5
                                        ? (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_213
                                             & {2'h3,
                                                ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214[2:0]
                                                  - 3'h1)}))
                                          | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13) > -5'sh1
                                          & (io_inst_2_bits_inst[22:20]
                                             & _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214[2:0]
                                             - 3'h1) == _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_204[2:0]
                                        : rvvDynamicInterlock_isLsuLegal_widthEewLog2_2
                                          + 5'h2 != _rvvDynamicInterlock_isLsuLegal_sewLog2_T_5
                                          | (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_213
                                               & {2'h3,
                                                  ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214[2:0]
                                                    - 3'h1)}))
                                          | rvvDynamicInterlock_isLsuLegal_shiftData_2 == 2'h2
                                          & (&(io_inst_2_bits_inst[21:20]))
                                          | (&rvvDynamicInterlock_isLsuLegal_shiftData_2)
                                          & io_inst_2_bits_inst[22:20] == 3'h6)))
                   & ~io_rvvState_bits_vill)))
    & ~(decodedInsts_d_rvv_ret_2_valid
        & ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
           & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
           & ~(|(io_inst_2_bits_inst[11:7])) & _io_vmeVsDirty_T_424 | _io_vmeFpDirty_T_37
           & io_inst_2_bits_inst[14:12] == 3'h6 & io_inst_2_bits_inst[31:26] == 6'h10
           & io_inst_2_bits_inst[25] & (&(io_inst_2_bits_inst[24:20]))
           | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[31:26] == 6'h3c
           & io_inst_2_bits_inst[25]
           & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1)
           | (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
           & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
           & ~(|(io_inst_2_bits_inst[11:7])) & _io_vmeVsDirty_T_436 | _io_vmeFpDirty_T_37
           & io_inst_2_bits_inst[31:26] == 6'h3c & io_inst_2_bits_inst[25]
           & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1)
           | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
           & io_inst_2_bits_inst[31:26] == 6'h10 & io_inst_2_bits_inst[25]
           & io_inst_2_bits_inst[24:20] == 5'h1e & ~(|(io_inst_2_bits_inst[19:15]))
           | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
           & io_inst_2_bits_inst[31:26] == 6'h17 & io_inst_2_bits_inst[25]
           & ~(|(io_inst_2_bits_inst[11:7])) | _io_vmeFpDirty_T_37
           & io_inst_2_bits_inst[31:26] == 6'h10 & io_inst_2_bits_inst[25]
           & io_inst_2_bits_inst[14:12] == 3'h6 & io_inst_2_bits_inst[24:20] == 5'h1c
           & ~(|(io_inst_2_bits_inst[19:15])) & ~(|(io_inst_2_bits_inst[11:7])))
        & vmeMsOffInterlock_msOff)
    & ~(decodedInsts_d_rvv_ret_2_valid & _io_vmeFpDirty_T_37
        & io_inst_2_bits_inst[31:26] == 6'h10 & io_inst_2_bits_inst[25]
        & io_inst_2_bits_inst[14:12] == 3'h6 & io_inst_2_bits_inst[24:20] == 5'h1c
        & ~(|(io_inst_2_bits_inst[19:15])) & ~(|(io_inst_2_bits_inst[11:7]))
        & (configInvalid_2 | io_rvvState_bits_vill | ~io_retirement_buffer_empty
           | ~io_rvvIdle | io_lsuActive))
    & (~decodedInsts_d_rvv_ret_2_valid | ~io_rvvState_bits_vill)
    & _isLsuCount_T_2 <= _GEN_48 & _rvvInterlock_isRvvCount_T_2 <= io_rvvQueueCapacity
    & (|{decodedInsts_2_lui,
         decodedInsts_2_auipc,
         decodedInsts_2_jal,
         decodedInsts_2_jalr,
         decodedInsts_2_beq,
         decodedInsts_2_bne,
         decodedInsts_2_blt,
         decodedInsts_2_bge,
         decodedInsts_2_bltu,
         decodedInsts_2_bgeu,
         decodedInsts_2_lb,
         decodedInsts_2_lh,
         decodedInsts_2_lw,
         decodedInsts_2_lbu,
         decodedInsts_2_lhu,
         decodedInsts_2_sb,
         decodedInsts_2_sh,
         decodedInsts_2_sw,
         decodedInsts_2_addi,
         decodedInsts_2_slti,
         decodedInsts_2_sltiu,
         decodedInsts_2_xori,
         decodedInsts_2_ori,
         decodedInsts_2_andi,
         decodedInsts_2_slli,
         decodedInsts_2_srli,
         decodedInsts_2_srai,
         decodedInsts_2_add,
         decodedInsts_2_sub,
         decodedInsts_2_slt,
         decodedInsts_2_sltu,
         decodedInsts_2_xor,
         decodedInsts_2_or,
         decodedInsts_2_and,
         decodedInsts_2_sll,
         decodedInsts_2_srl,
         decodedInsts_2_sra,
         decodedInsts_2_mul,
         decodedInsts_2_mulh,
         decodedInsts_2_mulhsu,
         decodedInsts_2_mulhu,
         decodedInsts_2_andn,
         decodedInsts_2_orn,
         decodedInsts_2_xnor,
         decodedInsts_2_clz,
         decodedInsts_2_ctz,
         decodedInsts_2_cpop,
         decodedInsts_2_max,
         decodedInsts_2_maxu,
         decodedInsts_2_min,
         decodedInsts_2_minu,
         decodedInsts_2_sextb,
         decodedInsts_2_sexth,
         decodedInsts_2_rol,
         decodedInsts_2_ror,
         decodedInsts_2_orcb,
         decodedInsts_2_rev8,
         decodedInsts_2_zexth,
         decodedInsts_2_rori,
         decodedInsts_d_rvv_ret_2_valid}) & io_retirement_buffer_nSpace > 5'h2
    & ~io_retirement_buffer_trap_pending
    & (~((_io_rs2Read_2_valid_T_1 | decodedInsts_2_blt | decodedInsts_2_bge
          | decodedInsts_2_bltu | decodedInsts_2_bgeu) & io_inst_2_bits_inst[8])
       | io_retirement_buffer_empty) & ~io_single_step;
  wire        tryDispatch_2 =
    lastReady_2 & ~io_halted & ~io_interlock & io_inst_2_valid & ~jumped_2 & _GEN_52
    & ((decodedInsts_d_rvv_ret_2_valid & _io_vmeFpDirty_T_37
        & io_inst_2_bits_inst[14:12] == (3'h5)
          ? 32'h1 << _GEN_40
          : 32'h0) & fcomb_2) == 32'h0 & (floatRdScoreboard_2 & fcomb_2) == 32'h0
    & ~branched_2
    & ~(_slot0Interlock_T_208 | decodedInsts_0_wfi | decodedInsts_0_mpause
        | _io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc | decodedInsts_floatValid
        | decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
        & io_inst_0_bits_inst[14:12] == 3'h5 | decodedInsts_d_rvv_ret_valid
        & _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h1
        & io_inst_0_bits_inst[31:26] == 6'h10 | decodedInsts_d_rvv_ret_valid
        & _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[31:26] == 6'h10
        & io_inst_0_bits_inst[25] & io_inst_0_bits_inst[14:12] == 3'h6
        & io_inst_0_bits_inst[24:20] == 5'h1c & ~(|(io_inst_0_bits_inst[19:15]))
        & ~(|(io_inst_0_bits_inst[11:7]))
        | (_io_rs2Read_0_valid_T_1 | decodedInsts_0_blt | decodedInsts_0_bge
           | decodedInsts_0_bltu | decodedInsts_0_bgeu) & io_inst_0_bits_inst[8])
    & ~(decodedInsts_d_rvv_ret_2_valid & _io_vmeFpDirty_T_37
        & io_inst_2_bits_inst[14:12] == 3'h5 | decodedInsts_d_rvv_ret_2_valid
        & _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h1
        & io_inst_2_bits_inst[31:26] == 6'h10 | decodedInsts_d_rvv_ret_2_valid
        & _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[31:26] == 6'h10
        & io_inst_2_bits_inst[25] & io_inst_2_bits_inst[14:12] == 3'h6
        & io_inst_2_bits_inst[24:20] == 5'h1c & ~(|(io_inst_2_bits_inst[19:15]))
        & ~(|(io_inst_2_bits_inst[11:7]))
        | (_io_rs2Read_2_valid_T_1 | decodedInsts_2_blt | decodedInsts_2_bge
           | decodedInsts_2_bltu | decodedInsts_2_bgeu) & io_inst_2_bits_inst[8])
    & (~decodedInsts_d_rvv_ret_2_valid
       | {_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436} == 2'h0 | ~rvvVstartCleared_2
       & io_rvvState_valid
       & ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436}) & ~(io_inst_2_bits_inst[28])
          & ~(|(io_inst_2_bits_inst[27:26])) & io_inst_2_bits_inst[24:20] == 5'h8
          | ~configInvalid_2))
    & ~(decodedInsts_d_rvv_ret_2_valid & rvvConfigInterlock_ffPending_2) & _GEN_54;
  wire        _alu_T_799 =
    decodedInsts_2_auipc | decodedInsts_2_addi | decodedInsts_2_add;
  wire        _alu_T_801 = decodedInsts_2_slti | decodedInsts_2_slt;
  wire        _alu_T_802 = decodedInsts_2_sltiu | decodedInsts_2_sltu;
  wire        _alu_T_803 = decodedInsts_2_xori | decodedInsts_2_xor;
  wire        _alu_T_804 = decodedInsts_2_ori | decodedInsts_2_or;
  wire        _alu_T_805 = decodedInsts_2_andi | decodedInsts_2_and;
  wire        _alu_T_806 = decodedInsts_2_slli | decodedInsts_2_sll;
  wire        _alu_T_807 = decodedInsts_2_srli | decodedInsts_2_srl;
  wire        _alu_T_808 = decodedInsts_2_srai | decodedInsts_2_sra;
  wire        io_alu_2_valid_0 =
    tryDispatch_2
    & (_alu_T_799 | decodedInsts_2_sub | _alu_T_801 | _alu_T_802 | _alu_T_803 | _alu_T_804
       | _alu_T_805 | _alu_T_806 | _alu_T_807 | _alu_T_808 | decodedInsts_2_lui
       | decodedInsts_2_andn | decodedInsts_2_orn | decodedInsts_2_xnor
       | decodedInsts_2_clz | decodedInsts_2_ctz | decodedInsts_2_cpop
       | decodedInsts_2_max | decodedInsts_2_maxu | decodedInsts_2_min
       | decodedInsts_2_minu | decodedInsts_2_sextb | decodedInsts_2_sexth
       | decodedInsts_2_rol | decodedInsts_2_ror | decodedInsts_2_orcb
       | decodedInsts_2_rev8 | decodedInsts_2_zexth | decodedInsts_2_rori);
  wire [3:0]  _bru_T_259 =
    {3'h0, decodedInsts_2_jalr} | {2'h0, decodedInsts_2_beq, 1'h0}
    | (decodedInsts_2_bne ? 4'h3 : 4'h0) | {1'h0, decodedInsts_2_blt, 2'h0}
    | (decodedInsts_2_bge ? 4'h5 : 4'h0) | (decodedInsts_2_bltu ? 4'h6 : 4'h0)
    | (decodedInsts_2_bgeu ? 4'h7 : 4'h0);
  wire [31:0] _bru_target_T_8 =
    io_inst_2_bits_addr
    + {{12{io_inst_2_bits_inst[31]}},
       io_inst_2_bits_inst[2]
         ? {io_inst_2_bits_inst[19:12],
            io_inst_2_bits_inst[20],
            io_inst_2_bits_inst[30:21]}
         : {{8{io_inst_2_bits_inst[31]}},
            io_inst_2_bits_inst[7],
            io_inst_2_bits_inst[30:25],
            io_inst_2_bits_inst[11:8]},
       1'h0};
  wire        _io_bru_2_valid_T =
    tryDispatch_2
    & (decodedInsts_2_jal | decodedInsts_2_jalr | decodedInsts_2_beq | decodedInsts_2_bne
       | decodedInsts_2_blt | decodedInsts_2_bge | decodedInsts_2_bltu
       | decodedInsts_2_bgeu);
  wire        jalFault_2 =
    _io_bru_2_valid_T & _bru_T_259[2:0] == 3'h0 & (|(_bru_target_T_8[1:0]))
    & ~io_branchTaken;
  wire        jalrFault_2 =
    _io_bru_2_valid_T & _bru_T_259[2:0] == 3'h1 & io_jalrTarget_2_data[1]
    & ~io_branchTaken;
  wire        io_bru_2_valid_0 = _io_bru_2_valid_T & ~(jalFault_2 | jalrFault_2);
  wire        io_mlu_2_valid_0 =
    tryDispatch_2
    & (decodedInsts_2_mul | decodedInsts_2_mulh | decodedInsts_2_mulhsu
       | decodedInsts_2_mulhu);
  wire        lsu_isVme_2 =
    (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436}) & io_inst_2_bits_inst[28:25] == 4'h9
    & (&(io_inst_2_bits_inst[14:12])) & ~(|(io_inst_2_bits_inst[11:7]));
  wire        lsu_isRvvLoad_2 =
    decodedInsts_d_rvv_ret_2_valid & _io_vmeVsDirty_T_436 & ~lsu_isVme_2;
  wire        lsu_isRvvStore_2 =
    decodedInsts_d_rvv_ret_2_valid & _io_vmeVsDirty_T_424 & ~lsu_isVme_2;
  wire        _lsu_T_407 = io_inst_2_bits_inst[27:26] == 2'h0;
  wire        _lsu_T_552 = lsu_isRvvLoad_2 & _lsu_T_407;
  wire        _lsu_T_409 = io_inst_2_bits_inst[27:26] == 2'h1;
  wire        _lsu_T_553 = lsu_isRvvLoad_2 & _lsu_T_409;
  wire        _lsu_T_411 = io_inst_2_bits_inst[27:26] == 2'h2;
  wire        _lsu_T_554 = lsu_isRvvLoad_2 & _lsu_T_411;
  wire        _lsu_T_555 = lsu_isRvvLoad_2 & (&(io_inst_2_bits_inst[27:26]));
  wire        _lsu_T_556 = lsu_isRvvStore_2 & _lsu_T_407;
  wire        _lsu_T_557 = lsu_isRvvStore_2 & _lsu_T_409;
  wire        _lsu_T_558 = lsu_isRvvStore_2 & _lsu_T_411;
  wire        _lsu_T_559 = lsu_isRvvStore_2 & (&(io_inst_2_bits_inst[27:26]));
  wire        lsu_isVmeLoad_2 =
    decodedInsts_d_rvv_ret_2_valid & _io_vmeVsDirty_T_436
    & (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436}) & io_inst_2_bits_inst[28:25] == 4'h9
    & (&(io_inst_2_bits_inst[14:12])) & ~(|(io_inst_2_bits_inst[11:7]));
  wire        lsu_isVmeStore_2 =
    decodedInsts_d_rvv_ret_2_valid & _io_vmeVsDirty_T_424
    & (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436}) & io_inst_2_bits_inst[28:25] == 4'h9
    & (&(io_inst_2_bits_inst[14:12])) & ~(|(io_inst_2_bits_inst[11:7]));
  wire        io_lsu_2_valid_0 =
    tryDispatch_2
    & (decodedInsts_2_lb | decodedInsts_2_lh | decodedInsts_2_lw | decodedInsts_2_lbu
       | decodedInsts_2_lhu | decodedInsts_2_sb | decodedInsts_2_sh | decodedInsts_2_sw
       | _lsu_T_552 | _lsu_T_553 | _lsu_T_554 | _lsu_T_555 | _lsu_T_556 | _lsu_T_557
       | _lsu_T_558 | _lsu_T_559 | lsu_isVmeLoad_2 | lsu_isVmeStore_2);
  assign io_rvv_2_valid_0 = tryDispatch_2 & decodedInsts_d_rvv_ret_2_valid;
  wire        dispatched_2_2 = io_mlu_2_ready & io_mlu_2_valid_0;
  wire        dispatched_4_2 = io_lsu_2_ready & io_lsu_2_valid_0;
  wire        lastReady_3 =
    io_alu_2_valid_0 | io_bru_2_valid_0 | dispatched_2_2 | dispatched_4_2
    | dispatched_5_1;
  wire        _GEN_55 =
    {(((decodedInsts_3_jalr | _rdMark_valid_T_217 | decodedInsts_3_lw | decodedInsts_3_lbu
        | decodedInsts_3_lhu | _io_rs2Read_3_valid_T_32 | decodedInsts_3_sw
        | decodedInsts_d_rvv_ret_3_valid
        & (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626}))
       & (|(io_inst_3_bits_inst[19:15]))
         ? 32'h1 << _GEN_42
         : 32'h0)
      | ((_rdMark_valid_T_217 | decodedInsts_3_lw | decodedInsts_3_lbu
          | decodedInsts_3_lhu | _io_rs2Read_3_valid_T_32 | decodedInsts_3_sw
          | decodedInsts_d_rvv_ret_3_valid
          & (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626}))
         & (_io_rs2Read_3_valid_T_1 | decodedInsts_3_blt | decodedInsts_3_bge
            | decodedInsts_3_bltu | decodedInsts_3_bgeu | _io_rs2Read_3_valid_T_6
            | decodedInsts_3_slt | decodedInsts_3_sltu | decodedInsts_3_xor
            | decodedInsts_3_or | decodedInsts_3_and | decodedInsts_3_xnor
            | decodedInsts_3_orn | decodedInsts_3_andn | decodedInsts_3_sll
            | decodedInsts_3_srl | decodedInsts_3_sra | _io_rs2Read_3_valid_T_24
            | decodedInsts_3_max | decodedInsts_3_maxu | decodedInsts_3_rol
            | decodedInsts_3_ror | _io_rs2Read_3_valid_T_32 | decodedInsts_3_sw
            | _io_rs2Read_3_valid_T_42 | decodedInsts_3_mulhsu | decodedInsts_3_mulhu
            | decodedInsts_d_rvv_ret_3_valid
            & ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
               & io_inst_3_bits_inst[27:26] == 2'h2 | (&(io_inst_3_bits_inst[14:12]))
               & io_inst_3_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_55
               & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h42
               & ~(|(io_inst_3_bits_inst[11:7]))
               | (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
               & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
               & ~(|(io_inst_3_bits_inst[11:7])))) & (|(io_inst_3_bits_inst[24:20]))
           ? 32'h1 << _GEN_43
           : 32'h0)) & (scoreboardScan_3 | io_scoreboard_regd),
     (((_io_rs2Read_3_valid_T_1 | decodedInsts_3_blt | decodedInsts_3_bge
        | decodedInsts_3_bltu | decodedInsts_3_bgeu | _io_rs2Read_3_valid_T_6
        | decodedInsts_3_slt | decodedInsts_3_sltu | decodedInsts_3_xor
        | decodedInsts_3_or | decodedInsts_3_and | decodedInsts_3_xnor
        | decodedInsts_3_orn | decodedInsts_3_andn | decodedInsts_3_sll
        | decodedInsts_3_srl | decodedInsts_3_sra | _io_rs2Set_3_valid_T_6
        | decodedInsts_3_sltiu | decodedInsts_3_xori | decodedInsts_3_ori
        | decodedInsts_3_andi | decodedInsts_3_slli | decodedInsts_3_srli
        | decodedInsts_3_srai | decodedInsts_3_rori | _io_rs2Set_3_valid_T_21
        | decodedInsts_3_cpop | decodedInsts_3_sextb | decodedInsts_3_sexth
        | decodedInsts_3_zexth | decodedInsts_3_orcb | decodedInsts_3_rev8
        | _io_rs2Read_3_valid_T_24 | decodedInsts_3_max | decodedInsts_3_maxu
        | decodedInsts_3_rol | decodedInsts_3_ror | _io_rs2Read_3_valid_T_42
        | decodedInsts_3_mulhsu | decodedInsts_3_mulhu | decodedInsts_3_jalr
        | decodedInsts_d_rvv_ret_3_valid
        & ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
           | io_inst_3_bits_inst[14:12] == 3'h4 | io_inst_3_bits_inst[14:12] == 3'h6
           | (&(io_inst_3_bits_inst[14:12])) & ~(&(io_inst_3_bits_inst[31:30]))
           & ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
               & io_inst_3_bits_inst[31:29] == 3'h4 & io_inst_3_bits_inst[27:25] == 3'h4
               & io_inst_3_bits_inst[22:20] == 3'h4 & ~(|(io_inst_3_bits_inst[19:17]))
               & ~(|(io_inst_3_bits_inst[11:7]))) | _io_vmeFpDirty_T_55
           & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h42
           & ~(|(io_inst_3_bits_inst[11:7])) | _io_vmeFpDirty_T_55
           & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h44
           & ~(|(io_inst_3_bits_inst[24:20])) | _io_vmeFpDirty_T_55
           & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h44
           & io_inst_3_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_55
           & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h44
           & io_inst_3_bits_inst[24:20] == 5'h2)) & (|(io_inst_3_bits_inst[19:15]))
         ? 32'h1 << _GEN_42
         : 32'h0)
      | ((_io_rs2Read_3_valid_T_1 | decodedInsts_3_blt | decodedInsts_3_bge
          | decodedInsts_3_bltu | decodedInsts_3_bgeu | _io_rs2Read_3_valid_T_6
          | decodedInsts_3_slt | decodedInsts_3_sltu | decodedInsts_3_xor
          | decodedInsts_3_or | decodedInsts_3_and | decodedInsts_3_xnor
          | decodedInsts_3_orn | decodedInsts_3_andn | decodedInsts_3_sll
          | decodedInsts_3_srl | decodedInsts_3_sra | _io_rs2Read_3_valid_T_24
          | decodedInsts_3_max | decodedInsts_3_maxu | decodedInsts_3_rol
          | decodedInsts_3_ror | _io_rs2Read_3_valid_T_32 | decodedInsts_3_sw
          | _io_rs2Read_3_valid_T_42 | decodedInsts_3_mulhsu | decodedInsts_3_mulhu
          | decodedInsts_d_rvv_ret_3_valid
          & ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
             & io_inst_3_bits_inst[27:26] == 2'h2 | (&(io_inst_3_bits_inst[14:12]))
             & io_inst_3_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_55
             & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h42
             & ~(|(io_inst_3_bits_inst[11:7]))
             | (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
             & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
             & ~(|(io_inst_3_bits_inst[11:7])))) & (|(io_inst_3_bits_inst[24:20]))
           ? 32'h1 << _GEN_43
           : 32'h0)) & comb_3} == 64'h0
    & ((~decodedInsts_d_rvv_ret_3_valid & ~(_io_rs2Read_3_valid_T_32 | decodedInsts_3_sw)
        & ~(_io_rs2Read_3_valid_T_1 | decodedInsts_3_blt | decodedInsts_3_bge
            | decodedInsts_3_bltu | decodedInsts_3_bgeu) | decodedInsts_d_rvv_ret_3_valid
        & (_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
           & ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
               & io_inst_3_bits_inst[31:25] == 7'h42 & ~(|(io_inst_3_bits_inst[11:7])))
           & ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
               & io_inst_3_bits_inst[31:29] == 3'h4 & io_inst_3_bits_inst[27:25] == 3'h4
               & io_inst_3_bits_inst[22:20] == 3'h4 & ~(|(io_inst_3_bits_inst[19:17]))
               & ~(|(io_inst_3_bits_inst[11:7]))) | _io_vmeFpDirty_T_55
           & io_inst_3_bits_inst[14:12] == 3'h2 & io_inst_3_bits_inst[31:26] == 6'h10)
          ? _rdScoreboard_rdOneHot_T_7[31:1]
          : 31'h0) & comb_3[31:1]) == 31'h0;
  wire        _GEN_56 =
    ~(decodedInsts_d_rvv_ret_3_valid & _io_vmeFpDirty_T_55
      & (io_inst_3_bits_inst[14:12] == 3'h2
         & (io_inst_3_bits_inst[31:26] == 6'h31 | io_inst_3_bits_inst[31:26] == 6'h30
            | io_inst_3_bits_inst[31:26] == 6'h17
            | (io_inst_3_bits_inst[31:26] == (6'h14)
                 ? io_inst_3_bits_inst[19:15] == 5'h10
                   | io_inst_3_bits_inst[19:15] == 5'h3
                   | io_inst_3_bits_inst[19:15] == 5'h2
                   | io_inst_3_bits_inst[19:15] == 5'h1
                 : io_inst_3_bits_inst[31:26] == (6'h10)
                     ? io_inst_3_bits_inst[19:15] == 5'h11
                       | io_inst_3_bits_inst[19:15] == 5'h10
                     : io_inst_3_bits_inst[31:26] == 6'h7
                       | io_inst_3_bits_inst[31:26] == 6'h6
                       | io_inst_3_bits_inst[31:26] == 6'h5
                       | io_inst_3_bits_inst[31:26] == 6'h4
                       | io_inst_3_bits_inst[31:26] == 6'h3
                       | io_inst_3_bits_inst[31:26] == 6'h2
                       | io_inst_3_bits_inst[31:26] == 6'h1
                       | io_inst_3_bits_inst[31:26] == 6'h0))
         | io_inst_3_bits_inst[14:12] == 3'h1
         & (io_inst_3_bits_inst[31:26] == 6'h7 | io_inst_3_bits_inst[31:26] == 6'h5
            | io_inst_3_bits_inst[31:26] == 6'h3 | io_inst_3_bits_inst[31:26] == 6'h1)
         | ~(|(io_inst_3_bits_inst[14:12]))
         & (io_inst_3_bits_inst[31:26] == 6'h30 | io_inst_3_bits_inst[31:26] == 6'h31)
         | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[31:26] == 6'h3c
         & io_inst_3_bits_inst[25]
         & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1))
      & (|{configInvalid_3, io_rvvState_bits_vstart}))
    & ~(decodedInsts_d_rvv_ret_3_valid
        & (_io_vmeFpDirty_T_55
             ? ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12])))
               & ~(_io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h3
                   & io_inst_3_bits_inst[31:26] == 6'h27 & io_inst_3_bits_inst[25]
                   & io_inst_3_bits_inst[19:18] == 2'h0) | _io_vmeFpDirty_T_55
               & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h44
               & io_inst_3_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_55
               & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h44
               & io_inst_3_bits_inst[24:20] == 5'h2
             : ~((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
                 & ~(io_inst_3_bits_inst[28]) & ~(|(io_inst_3_bits_inst[27:26]))
                 & io_inst_3_bits_inst[24:20] == 5'h8))
        & (vtypeMtwidenInvalid_3 | io_rvvState_bits_vill))
    & ~(decodedInsts_d_rvv_ret_3_valid
        & (((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
            & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
            & ~(|(io_inst_3_bits_inst[11:7])) & _io_vmeVsDirty_T_614 | _io_vmeFpDirty_T_55
            & io_inst_3_bits_inst[14:12] == 3'h6 & io_inst_3_bits_inst[31:26] == 6'h10
            & io_inst_3_bits_inst[25] & (&(io_inst_3_bits_inst[24:20]))
            | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[31:26] == 6'h3c
            & io_inst_3_bits_inst[25]
            & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1)
            | (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
            & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
            & ~(|(io_inst_3_bits_inst[11:7])) & _io_vmeVsDirty_T_626 | _io_vmeFpDirty_T_55
            & io_inst_3_bits_inst[31:26] == 6'h3c & io_inst_3_bits_inst[25]
            & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1)
            | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
            & io_inst_3_bits_inst[31:26] == 6'h10 & io_inst_3_bits_inst[25]
            & io_inst_3_bits_inst[24:20] == 5'h1e & ~(|(io_inst_3_bits_inst[19:15]))
            | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
            & io_inst_3_bits_inst[31:26] == 6'h17 & io_inst_3_bits_inst[25]
            & ~(|(io_inst_3_bits_inst[11:7])) | _io_vmeFpDirty_T_55
            & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h44
            & io_inst_3_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_55
            & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h44
            & io_inst_3_bits_inst[24:20] == 5'h2)
           & (vtypeMtwidenInvalid_3 | ~(|io_rvvState_bits_mtwiden)) | _io_vmeFpDirty_T_55
           & io_inst_3_bits_inst[31:26] == 6'h3c & io_inst_3_bits_inst[25]
           & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1)
           & io_inst_3_bits_inst[14:12] == 3'h1 & csrInFlight
           | ~(~(_io_vmeFpDirty_T_55 & io_inst_3_bits_inst[31:26] == 6'h3c
                 & io_inst_3_bits_inst[25]
                 & (~(|(io_inst_3_bits_inst[14:12]))
                    | io_inst_3_bits_inst[14:12] == 3'h1))
               | io_inst_3_bits_inst[9:8] == 2'h0
               & ((|(io_inst_3_bits_inst[14:12]))
                    ? _rvvDynamicInterlock_isVtxmmLegal_fpAllowed_T_6
                      & (_rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_36
                         & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_37
                         & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_39
                         & ~io_rvvState_bits_altfmt & io_inst_3_bits_inst[16:15] == 2'h0
                         & io_inst_3_bits_inst[21:20] == 2'h0
                         | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51
                         & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52
                         & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54
                         & io_rvvState_bits_altfmt & ~(io_inst_3_bits_inst[17])
                         & ~(io_inst_3_bits_inst[15]) & ~(io_inst_3_bits_inst[22])
                         & ~(io_inst_3_bits_inst[20]))
                    : _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_30
                      & _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_31
                      & (&io_rvvState_bits_mtwiden) & io_inst_3_bits_inst[17:16] == 2'h0
                      & io_inst_3_bits_inst[22:21] == 2'h0
                      | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51
                      & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52
                      & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54
                      & ~(io_inst_3_bits_inst[17]) & ~(io_inst_3_bits_inst[15])
                      & ~(io_inst_3_bits_inst[22]) & ~(io_inst_3_bits_inst[20])))));
  wire        _GEN_57 =
    _GEN_56
    & ~(decodedInsts_d_rvv_ret_3_valid & (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
        & ~configInvalid_3
        & ~((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626}) & ~(io_inst_3_bits_inst[28])
            & ~(|(io_inst_3_bits_inst[27:26])) & io_inst_3_bits_inst[24:20] == 5'h8
            | ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
               & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
               & ~(|(io_inst_3_bits_inst[11:7]))
                 ? ~io_rvvState_bits_vill & (|io_rvvState_bits_mtwiden)
                 : ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
                    & ~(io_inst_3_bits_inst[28]) & ~(|(io_inst_3_bits_inst[27:26]))
                    & io_inst_3_bits_inst[24:20] == 5'hb
                    | $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18) > -5'sh3
                    & $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18) < 5'sh4
                    & rvvDynamicInterlock_isLsuLegal_totalRegs_3 < 9'h9
                    & {5'h0, io_inst_3_bits_inst[11:7]}
                    + {1'h0, rvvDynamicInterlock_isLsuLegal_totalRegs_3} < 10'h21
                    & (io_inst_3_bits_inst[9:7]
                       & _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293[2:0]
                       - 3'h1) == 3'h0
                    & (~(io_inst_3_bits_inst[26])
                       | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18) > -5'sh3
                       & $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18) < 5'sh4
                       & (io_inst_3_bits_inst[22:20]
                          & _rvvDynamicInterlock_isLsuLegal_T_185[2:0] - 3'h1) == 3'h0
                       & ((|decodedInsts_d_rvv_ret_3_bits_opcode)
                            ? rvvDynamicInterlock_isLsuLegal_widthEewLog2_3 == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_7
                              | rvvDynamicInterlock_isLsuLegal_segNoOverlap_3
                            : (|(io_inst_3_bits_inst[31:29]))
                                ? rvvDynamicInterlock_isLsuLegal_segNoOverlap_3
                                : $signed(rvvDynamicInterlock_isLsuLegal_widthEewLog2_3) > $signed(_rvvDynamicInterlock_isLsuLegal_sewLog2_T_7)
                                    ? (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_292
                                         & {2'h3,
                                            ~(_rvvDynamicInterlock_isLsuLegal_T_185[2:0]
                                              - 3'h1)}))
                                      | (io_inst_3_bits_inst[9:7]
                                         & _rvvDynamicInterlock_isLsuLegal_T_185[2:0]
                                         - 3'h1) == 3'h0
                                    : rvvDynamicInterlock_isLsuLegal_widthEewLog2_3
                                      + 5'h1 == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_7
                                        ? (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_292
                                             & {2'h3,
                                                ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293[2:0]
                                                  - 3'h1)}))
                                          | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18) > -5'sh1
                                          & (io_inst_3_bits_inst[22:20]
                                             & _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293[2:0]
                                             - 3'h1) == _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_283[2:0]
                                        : rvvDynamicInterlock_isLsuLegal_widthEewLog2_3
                                          + 5'h2 != _rvvDynamicInterlock_isLsuLegal_sewLog2_T_7
                                          | (|(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_292
                                               & {2'h3,
                                                  ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293[2:0]
                                                    - 3'h1)}))
                                          | rvvDynamicInterlock_isLsuLegal_shiftData_3 == 2'h2
                                          & (&(io_inst_3_bits_inst[21:20]))
                                          | (&rvvDynamicInterlock_isLsuLegal_shiftData_3)
                                          & io_inst_3_bits_inst[22:20] == 3'h6)))
                   & ~io_rvvState_bits_vill)))
    & ~(decodedInsts_d_rvv_ret_3_valid
        & ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
           & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
           & ~(|(io_inst_3_bits_inst[11:7])) & _io_vmeVsDirty_T_614 | _io_vmeFpDirty_T_55
           & io_inst_3_bits_inst[14:12] == 3'h6 & io_inst_3_bits_inst[31:26] == 6'h10
           & io_inst_3_bits_inst[25] & (&(io_inst_3_bits_inst[24:20]))
           | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[31:26] == 6'h3c
           & io_inst_3_bits_inst[25]
           & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1)
           | (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
           & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
           & ~(|(io_inst_3_bits_inst[11:7])) & _io_vmeVsDirty_T_626 | _io_vmeFpDirty_T_55
           & io_inst_3_bits_inst[31:26] == 6'h3c & io_inst_3_bits_inst[25]
           & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1)
           | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
           & io_inst_3_bits_inst[31:26] == 6'h10 & io_inst_3_bits_inst[25]
           & io_inst_3_bits_inst[24:20] == 5'h1e & ~(|(io_inst_3_bits_inst[19:15]))
           | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
           & io_inst_3_bits_inst[31:26] == 6'h17 & io_inst_3_bits_inst[25]
           & ~(|(io_inst_3_bits_inst[11:7])) | _io_vmeFpDirty_T_55
           & io_inst_3_bits_inst[31:26] == 6'h10 & io_inst_3_bits_inst[25]
           & io_inst_3_bits_inst[14:12] == 3'h6 & io_inst_3_bits_inst[24:20] == 5'h1c
           & ~(|(io_inst_3_bits_inst[19:15])) & ~(|(io_inst_3_bits_inst[11:7])))
        & vmeMsOffInterlock_msOff)
    & ~(decodedInsts_d_rvv_ret_3_valid & _io_vmeFpDirty_T_55
        & io_inst_3_bits_inst[31:26] == 6'h10 & io_inst_3_bits_inst[25]
        & io_inst_3_bits_inst[14:12] == 3'h6 & io_inst_3_bits_inst[24:20] == 5'h1c
        & ~(|(io_inst_3_bits_inst[19:15])) & ~(|(io_inst_3_bits_inst[11:7]))
        & (configInvalid_3 | io_rvvState_bits_vill | ~io_retirement_buffer_empty
           | ~io_rvvIdle | io_lsuActive))
    & (~decodedInsts_d_rvv_ret_3_valid | ~io_rvvState_bits_vill) & _isLsuCount_T_2
    + {3'h0,
       _rdMark_valid_T_217 | decodedInsts_3_lw | decodedInsts_3_lbu | decodedInsts_3_lhu
         | _io_rs2Read_3_valid_T_32 | decodedInsts_3_sw | decodedInsts_d_rvv_ret_3_valid
         & (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})} <= _GEN_48
    & _rvvInterlock_isRvvCount_T_2
    + {3'h0, decodedInsts_d_rvv_ret_3_valid} <= io_rvvQueueCapacity
    & (|{decodedInsts_3_lui,
         decodedInsts_3_auipc,
         decodedInsts_3_jal,
         decodedInsts_3_jalr,
         decodedInsts_3_beq,
         decodedInsts_3_bne,
         decodedInsts_3_blt,
         decodedInsts_3_bge,
         decodedInsts_3_bltu,
         decodedInsts_3_bgeu,
         decodedInsts_3_lb,
         decodedInsts_3_lh,
         decodedInsts_3_lw,
         decodedInsts_3_lbu,
         decodedInsts_3_lhu,
         decodedInsts_3_sb,
         decodedInsts_3_sh,
         decodedInsts_3_sw,
         decodedInsts_3_addi,
         decodedInsts_3_slti,
         decodedInsts_3_sltiu,
         decodedInsts_3_xori,
         decodedInsts_3_ori,
         decodedInsts_3_andi,
         decodedInsts_3_slli,
         decodedInsts_3_srli,
         decodedInsts_3_srai,
         decodedInsts_3_add,
         decodedInsts_3_sub,
         decodedInsts_3_slt,
         decodedInsts_3_sltu,
         decodedInsts_3_xor,
         decodedInsts_3_or,
         decodedInsts_3_and,
         decodedInsts_3_sll,
         decodedInsts_3_srl,
         decodedInsts_3_sra,
         decodedInsts_3_mul,
         decodedInsts_3_mulh,
         decodedInsts_3_mulhsu,
         decodedInsts_3_mulhu,
         decodedInsts_3_andn,
         decodedInsts_3_orn,
         decodedInsts_3_xnor,
         decodedInsts_3_clz,
         decodedInsts_3_ctz,
         decodedInsts_3_cpop,
         decodedInsts_3_max,
         decodedInsts_3_maxu,
         decodedInsts_3_min,
         decodedInsts_3_minu,
         decodedInsts_3_sextb,
         decodedInsts_3_sexth,
         decodedInsts_3_rol,
         decodedInsts_3_ror,
         decodedInsts_3_orcb,
         decodedInsts_3_rev8,
         decodedInsts_3_zexth,
         decodedInsts_3_rori,
         decodedInsts_d_rvv_ret_3_valid}) & (|(io_retirement_buffer_nSpace[4:2]))
    & ~io_retirement_buffer_trap_pending
    & (~((_io_rs2Read_3_valid_T_1 | decodedInsts_3_blt | decodedInsts_3_bge
          | decodedInsts_3_bltu | decodedInsts_3_bgeu) & io_inst_3_bits_inst[8])
       | io_retirement_buffer_empty) & ~io_single_step;
  wire        tryDispatch_3 =
    lastReady_3 & ~io_halted & ~io_interlock & io_inst_3_valid & ~(jumped_2 | isJump_2)
    & _GEN_55
    & ((decodedInsts_d_rvv_ret_3_valid & _io_vmeFpDirty_T_55
        & io_inst_3_bits_inst[14:12] == (3'h5)
          ? 32'h1 << _GEN_42
          : 32'h0) & fcomb_3) == 32'h0
    & ((decodedInsts_d_rvv_ret_3_valid & _io_vmeFpDirty_T_55
        & io_inst_3_bits_inst[14:12] == 3'h1 & io_inst_3_bits_inst[31:26] == (6'h10)
          ? 32'h1 << _GEN_35
          : 32'h0) & fcomb_3) == 32'h0 & ~(branched_2 | isBranch_2)
    & ~(_slot0Interlock_T_208 | decodedInsts_0_wfi | decodedInsts_0_mpause
        | _io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc | decodedInsts_floatValid
        | decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
        & io_inst_0_bits_inst[14:12] == 3'h5 | decodedInsts_d_rvv_ret_valid
        & _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h1
        & io_inst_0_bits_inst[31:26] == 6'h10 | decodedInsts_d_rvv_ret_valid
        & _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[31:26] == 6'h10
        & io_inst_0_bits_inst[25] & io_inst_0_bits_inst[14:12] == 3'h6
        & io_inst_0_bits_inst[24:20] == 5'h1c & ~(|(io_inst_0_bits_inst[19:15]))
        & ~(|(io_inst_0_bits_inst[11:7]))
        | (_io_rs2Read_0_valid_T_1 | decodedInsts_0_blt | decodedInsts_0_bge
           | decodedInsts_0_bltu | decodedInsts_0_bgeu) & io_inst_0_bits_inst[8])
    & ~(decodedInsts_d_rvv_ret_3_valid & _io_vmeFpDirty_T_55
        & io_inst_3_bits_inst[14:12] == 3'h5 | decodedInsts_d_rvv_ret_3_valid
        & _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h1
        & io_inst_3_bits_inst[31:26] == 6'h10 | decodedInsts_d_rvv_ret_3_valid
        & _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[31:26] == 6'h10
        & io_inst_3_bits_inst[25] & io_inst_3_bits_inst[14:12] == 3'h6
        & io_inst_3_bits_inst[24:20] == 5'h1c & ~(|(io_inst_3_bits_inst[19:15]))
        & ~(|(io_inst_3_bits_inst[11:7]))
        | (_io_rs2Read_3_valid_T_1 | decodedInsts_3_blt | decodedInsts_3_bge
           | decodedInsts_3_bltu | decodedInsts_3_bgeu) & io_inst_3_bits_inst[8])
    & (~decodedInsts_d_rvv_ret_3_valid
       | {_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626} == 2'h0 | ~rvvVstartCleared_3
       & io_rvvState_valid
       & ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626}) & ~(io_inst_3_bits_inst[28])
          & ~(|(io_inst_3_bits_inst[27:26])) & io_inst_3_bits_inst[24:20] == 5'h8
          | ~configInvalid_3))
    & ~(decodedInsts_d_rvv_ret_3_valid
        & (rvvConfigInterlock_ffPending_2 | decodedInsts_d_rvv_ret_2_valid
           & _io_vmeVsDirty_T_436 & ~(io_inst_2_bits_inst[28])
           & ~(|(io_inst_2_bits_inst[27:26])) & io_inst_2_bits_inst[24:20] == 5'h10))
    & _GEN_57;
  wire        _alu_T_1092 =
    decodedInsts_3_auipc | decodedInsts_3_addi | decodedInsts_3_add;
  wire        _alu_T_1094 = decodedInsts_3_slti | decodedInsts_3_slt;
  wire        _alu_T_1095 = decodedInsts_3_sltiu | decodedInsts_3_sltu;
  wire        _alu_T_1096 = decodedInsts_3_xori | decodedInsts_3_xor;
  wire        _alu_T_1097 = decodedInsts_3_ori | decodedInsts_3_or;
  wire        _alu_T_1098 = decodedInsts_3_andi | decodedInsts_3_and;
  wire        _alu_T_1099 = decodedInsts_3_slli | decodedInsts_3_sll;
  wire        _alu_T_1100 = decodedInsts_3_srli | decodedInsts_3_srl;
  wire        _alu_T_1101 = decodedInsts_3_srai | decodedInsts_3_sra;
  wire        io_alu_3_valid_0 =
    tryDispatch_3
    & (_alu_T_1092 | decodedInsts_3_sub | _alu_T_1094 | _alu_T_1095 | _alu_T_1096
       | _alu_T_1097 | _alu_T_1098 | _alu_T_1099 | _alu_T_1100 | _alu_T_1101
       | decodedInsts_3_lui | decodedInsts_3_andn | decodedInsts_3_orn
       | decodedInsts_3_xnor | decodedInsts_3_clz | decodedInsts_3_ctz
       | decodedInsts_3_cpop | decodedInsts_3_max | decodedInsts_3_maxu
       | decodedInsts_3_min | decodedInsts_3_minu | decodedInsts_3_sextb
       | decodedInsts_3_sexth | decodedInsts_3_rol | decodedInsts_3_ror
       | decodedInsts_3_orcb | decodedInsts_3_rev8 | decodedInsts_3_zexth
       | decodedInsts_3_rori);
  wire [3:0]  _bru_T_355 =
    {3'h0, decodedInsts_3_jalr} | {2'h0, decodedInsts_3_beq, 1'h0}
    | (decodedInsts_3_bne ? 4'h3 : 4'h0) | {1'h0, decodedInsts_3_blt, 2'h0}
    | (decodedInsts_3_bge ? 4'h5 : 4'h0) | (decodedInsts_3_bltu ? 4'h6 : 4'h0)
    | (decodedInsts_3_bgeu ? 4'h7 : 4'h0);
  wire [31:0] _bru_target_T_11 =
    io_inst_3_bits_addr
    + {{12{io_inst_3_bits_inst[31]}},
       io_inst_3_bits_inst[2]
         ? {io_inst_3_bits_inst[19:12],
            io_inst_3_bits_inst[20],
            io_inst_3_bits_inst[30:21]}
         : {{8{io_inst_3_bits_inst[31]}},
            io_inst_3_bits_inst[7],
            io_inst_3_bits_inst[30:25],
            io_inst_3_bits_inst[11:8]},
       1'h0};
  wire        _io_bru_3_valid_T =
    tryDispatch_3
    & (decodedInsts_3_jal | decodedInsts_3_jalr | decodedInsts_3_beq | decodedInsts_3_bne
       | decodedInsts_3_blt | decodedInsts_3_bge | decodedInsts_3_bltu
       | decodedInsts_3_bgeu);
  wire        jalFault_3 =
    _io_bru_3_valid_T & _bru_T_355[2:0] == 3'h0 & (|(_bru_target_T_11[1:0]))
    & ~io_branchTaken;
  wire        jalrFault_3 =
    _io_bru_3_valid_T & _bru_T_355[2:0] == 3'h1 & io_jalrTarget_3_data[1]
    & ~io_branchTaken;
  wire        io_bru_3_valid_0 = _io_bru_3_valid_T & ~(jalFault_3 | jalrFault_3);
  wire        io_mlu_3_valid_0 =
    tryDispatch_3
    & (decodedInsts_3_mul | decodedInsts_3_mulh | decodedInsts_3_mulhsu
       | decodedInsts_3_mulhu);
  wire        lsu_isVme_3 =
    (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626}) & io_inst_3_bits_inst[28:25] == 4'h9
    & (&(io_inst_3_bits_inst[14:12])) & ~(|(io_inst_3_bits_inst[11:7]));
  wire        lsu_isRvvLoad_3 =
    decodedInsts_d_rvv_ret_3_valid & _io_vmeVsDirty_T_626 & ~lsu_isVme_3;
  wire        lsu_isRvvStore_3 =
    decodedInsts_d_rvv_ret_3_valid & _io_vmeVsDirty_T_614 & ~lsu_isVme_3;
  wire        _lsu_T_603 = io_inst_3_bits_inst[27:26] == 2'h0;
  wire        _lsu_T_748 = lsu_isRvvLoad_3 & _lsu_T_603;
  wire        _lsu_T_605 = io_inst_3_bits_inst[27:26] == 2'h1;
  wire        _lsu_T_749 = lsu_isRvvLoad_3 & _lsu_T_605;
  wire        _lsu_T_607 = io_inst_3_bits_inst[27:26] == 2'h2;
  wire        _lsu_T_750 = lsu_isRvvLoad_3 & _lsu_T_607;
  wire        _lsu_T_751 = lsu_isRvvLoad_3 & (&(io_inst_3_bits_inst[27:26]));
  wire        _lsu_T_752 = lsu_isRvvStore_3 & _lsu_T_603;
  wire        _lsu_T_753 = lsu_isRvvStore_3 & _lsu_T_605;
  wire        _lsu_T_754 = lsu_isRvvStore_3 & _lsu_T_607;
  wire        _lsu_T_755 = lsu_isRvvStore_3 & (&(io_inst_3_bits_inst[27:26]));
  wire        lsu_isVmeLoad_3 =
    decodedInsts_d_rvv_ret_3_valid & _io_vmeVsDirty_T_626
    & (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626}) & io_inst_3_bits_inst[28:25] == 4'h9
    & (&(io_inst_3_bits_inst[14:12])) & ~(|(io_inst_3_bits_inst[11:7]));
  wire        lsu_isVmeStore_3 =
    decodedInsts_d_rvv_ret_3_valid & _io_vmeVsDirty_T_614
    & (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626}) & io_inst_3_bits_inst[28:25] == 4'h9
    & (&(io_inst_3_bits_inst[14:12])) & ~(|(io_inst_3_bits_inst[11:7]));
  wire        io_lsu_3_valid_0 =
    tryDispatch_3
    & (decodedInsts_3_lb | decodedInsts_3_lh | decodedInsts_3_lw | decodedInsts_3_lbu
       | decodedInsts_3_lhu | decodedInsts_3_sb | decodedInsts_3_sh | decodedInsts_3_sw
       | _lsu_T_748 | _lsu_T_749 | _lsu_T_750 | _lsu_T_751 | _lsu_T_752 | _lsu_T_753
       | _lsu_T_754 | _lsu_T_755 | lsu_isVmeLoad_3 | lsu_isVmeStore_3);
  assign io_rvv_3_valid_0 = tryDispatch_3 & decodedInsts_d_rvv_ret_3_valid;
  wire        dispatched_2_3 = io_mlu_3_ready & io_mlu_3_valid_0;
  wire        dispatched_4_3 = io_lsu_3_ready & io_lsu_3_valid_0;
  wire        lastReady_4 =
    io_alu_3_valid_0 | io_bru_3_valid_0 | dispatched_2_3 | dispatched_4_3
    | dispatched_5_2;
  wire        io_rvvFault_0_villIsSet = io_rvvState_valid & io_rvvState_bits_vill;
  wire        _io_rvvFault_0_T_10 =
    decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
    & (io_inst_0_bits_inst[14:12] == 3'h2
       & (io_inst_0_bits_inst[31:26] == 6'h31 | io_inst_0_bits_inst[31:26] == 6'h30
          | io_inst_0_bits_inst[31:26] == 6'h17
          | (io_inst_0_bits_inst[31:26] == (6'h14)
               ? io_inst_0_bits_inst[19:15] == 5'h10 | io_inst_0_bits_inst[19:15] == 5'h3
                 | io_inst_0_bits_inst[19:15] == 5'h2 | io_inst_0_bits_inst[19:15] == 5'h1
               : io_inst_0_bits_inst[31:26] == (6'h10)
                   ? io_inst_0_bits_inst[19:15] == 5'h11
                     | io_inst_0_bits_inst[19:15] == 5'h10
                   : io_inst_0_bits_inst[31:26] == 6'h7
                     | io_inst_0_bits_inst[31:26] == 6'h6
                     | io_inst_0_bits_inst[31:26] == 6'h5
                     | io_inst_0_bits_inst[31:26] == 6'h4
                     | io_inst_0_bits_inst[31:26] == 6'h3
                     | io_inst_0_bits_inst[31:26] == 6'h2
                     | io_inst_0_bits_inst[31:26] == 6'h1
                     | ~(|(io_inst_0_bits_inst[31:26]))))
       | io_inst_0_bits_inst[14:12] == 3'h1
       & (io_inst_0_bits_inst[31:26] == 6'h7 | io_inst_0_bits_inst[31:26] == 6'h5
          | io_inst_0_bits_inst[31:26] == 6'h3 | io_inst_0_bits_inst[31:26] == 6'h1)
       | ~(|(io_inst_0_bits_inst[14:12]))
       & (io_inst_0_bits_inst[31:26] == 6'h30 | io_inst_0_bits_inst[31:26] == 6'h31)
       | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[31:26] == 6'h3c
       & io_inst_0_bits_inst[25]
       & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1))
    & io_rvvState_valid & (|io_rvvState_bits_vstart)
    | (decodedInsts_d_rvv_ret_valid & (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
       & ~((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & ~(io_inst_0_bits_inst[28])
           & ~(|(io_inst_0_bits_inst[27:26])) & io_inst_0_bits_inst[24:20] == 5'h8)
       | decodedInsts_d_rvv_ret_valid
       & (_io_vmeFpDirty_T_1
            ? ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12])))
              & ~(_io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h3
                  & io_inst_0_bits_inst[31:26] == 6'h27 & io_inst_0_bits_inst[25]
                  & ~(|(io_inst_0_bits_inst[19:18]))) | _io_vmeFpDirty_T_1
              & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
              & io_inst_0_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_1
              & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
              & io_inst_0_bits_inst[24:20] == 5'h2
            : ~((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & ~(io_inst_0_bits_inst[28])
                & ~(|(io_inst_0_bits_inst[27:26])) & io_inst_0_bits_inst[24:20] == 5'h8)))
    & io_rvvFault_0_villIsSet | decodedInsts_d_rvv_ret_valid
    & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & io_inst_0_bits_inst[28:25] == 4'h9
       & (&(io_inst_0_bits_inst[14:12])) & ~(|(io_inst_0_bits_inst[11:7]))
       & _io_vmeVsDirty_T_44 | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
       & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
       & (&(io_inst_0_bits_inst[24:20])) | _io_vmeFpDirty_T_1
       & io_inst_0_bits_inst[31:26] == 6'h3c & io_inst_0_bits_inst[25]
       & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
       | (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
       & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
       & ~(|(io_inst_0_bits_inst[11:7])) & _io_vmeVsDirty_T_56 | _io_vmeFpDirty_T_1
       & io_inst_0_bits_inst[31:26] == 6'h3c & io_inst_0_bits_inst[25]
       & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
       | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
       & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
       & io_inst_0_bits_inst[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst[19:15]))
       | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
       & io_inst_0_bits_inst[31:26] == 6'h17 & io_inst_0_bits_inst[25]
       & ~(|(io_inst_0_bits_inst[11:7])) | _io_vmeFpDirty_T_1
       & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
       & io_inst_0_bits_inst[14:12] == 3'h6 & io_inst_0_bits_inst[24:20] == 5'h1c
       & ~(|(io_inst_0_bits_inst[19:15])) & ~(|(io_inst_0_bits_inst[11:7])))
    & vmeMsOffInterlock_msOff | decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
    & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
    & io_inst_0_bits_inst[14:12] == 3'h6 & io_inst_0_bits_inst[24:20] == 5'h1c
    & ~(|(io_inst_0_bits_inst[19:15])) & ~(|(io_inst_0_bits_inst[11:7]))
    & io_rvvFault_0_villIsSet | decodedInsts_d_rvv_ret_valid
    & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & io_inst_0_bits_inst[28:25] == 4'h9
       & (&(io_inst_0_bits_inst[14:12])) & ~(|(io_inst_0_bits_inst[11:7]))
       & _io_vmeVsDirty_T_44 | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
       & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
       & (&(io_inst_0_bits_inst[24:20])) | _io_vmeFpDirty_T_1
       & io_inst_0_bits_inst[31:26] == 6'h3c & io_inst_0_bits_inst[25]
       & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
       | (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
       & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
       & ~(|(io_inst_0_bits_inst[11:7])) & _io_vmeVsDirty_T_56 | _io_vmeFpDirty_T_1
       & io_inst_0_bits_inst[31:26] == 6'h3c & io_inst_0_bits_inst[25]
       & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
       | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
       & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
       & io_inst_0_bits_inst[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst[19:15]))
       | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
       & io_inst_0_bits_inst[31:26] == 6'h17 & io_inst_0_bits_inst[25]
       & ~(|(io_inst_0_bits_inst[11:7])) | _io_vmeFpDirty_T_1
       & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
       & io_inst_0_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_1
       & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
       & io_inst_0_bits_inst[24:20] == 5'h2) & io_rvvState_valid
    & ~(|io_rvvState_bits_mtwiden) | ~rvvDynamicInterlock_0 & ~vtypeMtwidenInFlight
    & ~csrInFlight & io_rvvState_valid;
  wire        _io_vmeFpDirty_T = lastReady_1 & io_inst_0_valid;
  wire        _rdMark_valid_T_52 = decodedInsts_d_rvv_ret_bits_opcode == 2'h2;
  wire        _rdMark_valid_T_124 = decodedInsts_d_rvv_ret_1_bits_opcode == 2'h2;
  wire        _rdMark_valid_T_194 = decodedInsts_d_rvv_ret_2_bits_opcode == 2'h2;
  wire        _rdMark_valid_T_264 = decodedInsts_d_rvv_ret_3_bits_opcode == 2'h2;
  wire        _io_vmeFpDirty_T_18 = lastReady_2 & io_inst_1_valid;
  wire        _io_vmeFpDirty_T_36 = lastReady_3 & io_inst_2_valid;
  wire        _io_vmeFpDirty_T_54 = lastReady_4 & io_inst_3_valid;
  wire        _GEN_58 =
    _io_vmeFpDirty_T
    & (decodedInsts_d_rvv_ret_valid
       & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
          & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
          & ~(|(io_inst_0_bits_inst[11:7])) & _io_vmeVsDirty_T_44 | _io_vmeFpDirty_T_1
          & io_inst_0_bits_inst[14:12] == 3'h6 & io_inst_0_bits_inst[31:26] == 6'h10
          & io_inst_0_bits_inst[25] & (&(io_inst_0_bits_inst[24:20])) | _io_vmeFpDirty_T_1
          & io_inst_0_bits_inst[31:26] == 6'h3c & io_inst_0_bits_inst[25]
          & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
          | (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
          & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
          & ~(|(io_inst_0_bits_inst[11:7])) & _io_vmeVsDirty_T_56 | _io_vmeFpDirty_T_1
          & io_inst_0_bits_inst[31:26] == 6'h3c & io_inst_0_bits_inst[25]
          & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
          | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
          & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
          & io_inst_0_bits_inst[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst[19:15]))
          | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
          & io_inst_0_bits_inst[31:26] == 6'h17 & io_inst_0_bits_inst[25]
          & ~(|(io_inst_0_bits_inst[11:7])) | _io_vmeFpDirty_T_1
          & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
          & io_inst_0_bits_inst[14:12] == 3'h6 & io_inst_0_bits_inst[24:20] == 5'h1c
          & ~(|(io_inst_0_bits_inst[19:15])) & ~(|(io_inst_0_bits_inst[11:7])))
       | decodedInsts_d_rvv_ret_valid
       & (_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
          & io_inst_0_bits_inst[31:25] == 7'h42 & ~(|(io_inst_0_bits_inst[11:7]))
          | _io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
          & io_inst_0_bits_inst[31:25] == 7'h44 & ~(|(io_inst_0_bits_inst[24:20]))
          | _io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
          & io_inst_0_bits_inst[31:25] == 7'h44 & io_inst_0_bits_inst[24:20] == 5'h1
          | _io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
          & io_inst_0_bits_inst[31:25] == 7'h44 & io_inst_0_bits_inst[24:20] == 5'h2
          | _io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
          & io_inst_0_bits_inst[31:29] == 3'h4 & io_inst_0_bits_inst[27:25] == 3'h4
          & io_inst_0_bits_inst[22:20] == 3'h4 & ~(|(io_inst_0_bits_inst[19:17]))
          & ~(|(io_inst_0_bits_inst[11:7])))) | _io_vmeFpDirty_T_18
    & (decodedInsts_d_rvv_ret_1_valid
       & ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
          & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
          & ~(|(io_inst_1_bits_inst[11:7])) & _io_vmeVsDirty_T_234 | _io_vmeFpDirty_T_19
          & io_inst_1_bits_inst[14:12] == 3'h6 & io_inst_1_bits_inst[31:26] == 6'h10
          & io_inst_1_bits_inst[25] & (&(io_inst_1_bits_inst[24:20]))
          | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[31:26] == 6'h3c
          & io_inst_1_bits_inst[25]
          & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1)
          | (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
          & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
          & ~(|(io_inst_1_bits_inst[11:7])) & _io_vmeVsDirty_T_246 | _io_vmeFpDirty_T_19
          & io_inst_1_bits_inst[31:26] == 6'h3c & io_inst_1_bits_inst[25]
          & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1)
          | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
          & io_inst_1_bits_inst[31:26] == 6'h10 & io_inst_1_bits_inst[25]
          & io_inst_1_bits_inst[24:20] == 5'h1e & ~(|(io_inst_1_bits_inst[19:15]))
          | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
          & io_inst_1_bits_inst[31:26] == 6'h17 & io_inst_1_bits_inst[25]
          & ~(|(io_inst_1_bits_inst[11:7])) | _io_vmeFpDirty_T_19
          & io_inst_1_bits_inst[31:26] == 6'h10 & io_inst_1_bits_inst[25]
          & io_inst_1_bits_inst[14:12] == 3'h6 & io_inst_1_bits_inst[24:20] == 5'h1c
          & ~(|(io_inst_1_bits_inst[19:15])) & ~(|(io_inst_1_bits_inst[11:7])))
       | decodedInsts_d_rvv_ret_1_valid
       & (_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
          & io_inst_1_bits_inst[31:25] == 7'h42 & ~(|(io_inst_1_bits_inst[11:7]))
          | _io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
          & io_inst_1_bits_inst[31:25] == 7'h44 & ~(|(io_inst_1_bits_inst[24:20]))
          | _io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
          & io_inst_1_bits_inst[31:25] == 7'h44 & io_inst_1_bits_inst[24:20] == 5'h1
          | _io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
          & io_inst_1_bits_inst[31:25] == 7'h44 & io_inst_1_bits_inst[24:20] == 5'h2
          | _io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
          & io_inst_1_bits_inst[31:29] == 3'h4 & io_inst_1_bits_inst[27:25] == 3'h4
          & io_inst_1_bits_inst[22:20] == 3'h4 & ~(|(io_inst_1_bits_inst[19:17]))
          & ~(|(io_inst_1_bits_inst[11:7]))));
  wire        _GEN_59 =
    _io_vmeFpDirty_T_36
    & (decodedInsts_d_rvv_ret_2_valid
       & ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
          & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
          & ~(|(io_inst_2_bits_inst[11:7])) & _io_vmeVsDirty_T_424 | _io_vmeFpDirty_T_37
          & io_inst_2_bits_inst[14:12] == 3'h6 & io_inst_2_bits_inst[31:26] == 6'h10
          & io_inst_2_bits_inst[25] & (&(io_inst_2_bits_inst[24:20]))
          | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[31:26] == 6'h3c
          & io_inst_2_bits_inst[25]
          & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1)
          | (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
          & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
          & ~(|(io_inst_2_bits_inst[11:7])) & _io_vmeVsDirty_T_436 | _io_vmeFpDirty_T_37
          & io_inst_2_bits_inst[31:26] == 6'h3c & io_inst_2_bits_inst[25]
          & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1)
          | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
          & io_inst_2_bits_inst[31:26] == 6'h10 & io_inst_2_bits_inst[25]
          & io_inst_2_bits_inst[24:20] == 5'h1e & ~(|(io_inst_2_bits_inst[19:15]))
          | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
          & io_inst_2_bits_inst[31:26] == 6'h17 & io_inst_2_bits_inst[25]
          & ~(|(io_inst_2_bits_inst[11:7])) | _io_vmeFpDirty_T_37
          & io_inst_2_bits_inst[31:26] == 6'h10 & io_inst_2_bits_inst[25]
          & io_inst_2_bits_inst[14:12] == 3'h6 & io_inst_2_bits_inst[24:20] == 5'h1c
          & ~(|(io_inst_2_bits_inst[19:15])) & ~(|(io_inst_2_bits_inst[11:7])))
       | decodedInsts_d_rvv_ret_2_valid
       & (_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
          & io_inst_2_bits_inst[31:25] == 7'h42 & ~(|(io_inst_2_bits_inst[11:7]))
          | _io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
          & io_inst_2_bits_inst[31:25] == 7'h44 & ~(|(io_inst_2_bits_inst[24:20]))
          | _io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
          & io_inst_2_bits_inst[31:25] == 7'h44 & io_inst_2_bits_inst[24:20] == 5'h1
          | _io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
          & io_inst_2_bits_inst[31:25] == 7'h44 & io_inst_2_bits_inst[24:20] == 5'h2
          | _io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
          & io_inst_2_bits_inst[31:29] == 3'h4 & io_inst_2_bits_inst[27:25] == 3'h4
          & io_inst_2_bits_inst[22:20] == 3'h4 & ~(|(io_inst_2_bits_inst[19:17]))
          & ~(|(io_inst_2_bits_inst[11:7])))) | _io_vmeFpDirty_T_54
    & (decodedInsts_d_rvv_ret_3_valid
       & ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
          & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
          & ~(|(io_inst_3_bits_inst[11:7])) & _io_vmeVsDirty_T_614 | _io_vmeFpDirty_T_55
          & io_inst_3_bits_inst[14:12] == 3'h6 & io_inst_3_bits_inst[31:26] == 6'h10
          & io_inst_3_bits_inst[25] & (&(io_inst_3_bits_inst[24:20]))
          | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[31:26] == 6'h3c
          & io_inst_3_bits_inst[25]
          & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1)
          | (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
          & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
          & ~(|(io_inst_3_bits_inst[11:7])) & _io_vmeVsDirty_T_626 | _io_vmeFpDirty_T_55
          & io_inst_3_bits_inst[31:26] == 6'h3c & io_inst_3_bits_inst[25]
          & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1)
          | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
          & io_inst_3_bits_inst[31:26] == 6'h10 & io_inst_3_bits_inst[25]
          & io_inst_3_bits_inst[24:20] == 5'h1e & ~(|(io_inst_3_bits_inst[19:15]))
          | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
          & io_inst_3_bits_inst[31:26] == 6'h17 & io_inst_3_bits_inst[25]
          & ~(|(io_inst_3_bits_inst[11:7])) | _io_vmeFpDirty_T_55
          & io_inst_3_bits_inst[31:26] == 6'h10 & io_inst_3_bits_inst[25]
          & io_inst_3_bits_inst[14:12] == 3'h6 & io_inst_3_bits_inst[24:20] == 5'h1c
          & ~(|(io_inst_3_bits_inst[19:15])) & ~(|(io_inst_3_bits_inst[11:7])))
       | decodedInsts_d_rvv_ret_3_valid
       & (_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
          & io_inst_3_bits_inst[31:25] == 7'h42 & ~(|(io_inst_3_bits_inst[11:7]))
          | _io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
          & io_inst_3_bits_inst[31:25] == 7'h44 & ~(|(io_inst_3_bits_inst[24:20]))
          | _io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
          & io_inst_3_bits_inst[31:25] == 7'h44 & io_inst_3_bits_inst[24:20] == 5'h1
          | _io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
          & io_inst_3_bits_inst[31:25] == 7'h44 & io_inst_3_bits_inst[24:20] == 5'h2
          | _io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
          & io_inst_3_bits_inst[31:29] == 3'h4 & io_inst_3_bits_inst[27:25] == 3'h4
          & io_inst_3_bits_inst[22:20] == 3'h4 & ~(|(io_inst_3_bits_inst[19:17]))
          & ~(|(io_inst_3_bits_inst[11:7]))));
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      vtypeMtwidenInFlight <= 1'h0;
      csrInFlight <= 1'h0;
    end
    else begin
      vtypeMtwidenInFlight <=
        dispatched_7 & _io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
        & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
            & io_inst_0_bits_inst[31:25] == 7'h44 & ~(|(io_inst_0_bits_inst[24:20])))
        & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
            & io_inst_0_bits_inst[31:25] == 7'h44 & io_inst_0_bits_inst[24:20] == 5'h1)
        & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
            & io_inst_0_bits_inst[31:25] == 7'h44 & io_inst_0_bits_inst[24:20] == 5'h2)
        | dispatched_5 & _io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
        & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
            & io_inst_1_bits_inst[31:25] == 7'h44 & ~(|(io_inst_1_bits_inst[24:20])))
        & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
            & io_inst_1_bits_inst[31:25] == 7'h44 & io_inst_1_bits_inst[24:20] == 5'h1)
        & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
            & io_inst_1_bits_inst[31:25] == 7'h44 & io_inst_1_bits_inst[24:20] == 5'h2)
        | dispatched_5_1 & _io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
        & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
            & io_inst_2_bits_inst[31:25] == 7'h44 & ~(|(io_inst_2_bits_inst[24:20])))
        & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
            & io_inst_2_bits_inst[31:25] == 7'h44 & io_inst_2_bits_inst[24:20] == 5'h1)
        & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
            & io_inst_2_bits_inst[31:25] == 7'h44 & io_inst_2_bits_inst[24:20] == 5'h2)
        | dispatched_5_2 & _io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
        & ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
            & io_inst_3_bits_inst[31:25] == 7'h44 & ~(|(io_inst_3_bits_inst[24:20])))
        & ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
            & io_inst_3_bits_inst[31:25] == 7'h44 & io_inst_3_bits_inst[24:20] == 5'h1)
        & ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
            & io_inst_3_bits_inst[31:25] == 7'h44 & io_inst_3_bits_inst[24:20] == 5'h2);
      csrInFlight <= io_csr_valid_0;
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  assign io_csrFault_0 = csr_valid & ~csr_op_valid & tryDispatch;
  assign io_jalFault_0 = jalFault;
  assign io_jalFault_1 = jalFault_1;
  assign io_jalFault_2 = jalFault_2;
  assign io_jalFault_3 = jalFault_3;
  assign io_jalrFault_0 = jalrFault;
  assign io_jalrFault_1 = jalrFault_1;
  assign io_jalrFault_2 = jalrFault_2;
  assign io_jalrFault_3 = jalrFault_3;
  assign io_undefFault_0 =
    tryDispatch
    & {decodedInsts_0_lui,
       decodedInsts_0_auipc,
       decodedInsts_0_jal,
       decodedInsts_0_jalr,
       decodedInsts_0_beq,
       decodedInsts_0_bne,
       decodedInsts_0_blt,
       decodedInsts_0_bge,
       decodedInsts_0_bltu,
       decodedInsts_0_bgeu,
       decodedInsts_0_csrrw,
       decodedInsts_0_csrrs,
       decodedInsts_0_csrrc,
       decodedInsts_0_lb,
       decodedInsts_0_lh,
       decodedInsts_0_lw,
       decodedInsts_0_lbu,
       decodedInsts_0_lhu,
       decodedInsts_0_sb,
       decodedInsts_0_sh,
       decodedInsts_0_sw,
       decodedInsts_0_fence,
       decodedInsts_0_addi,
       decodedInsts_0_slti,
       decodedInsts_0_sltiu,
       decodedInsts_0_xori,
       decodedInsts_0_ori,
       decodedInsts_0_andi,
       decodedInsts_0_slli,
       decodedInsts_0_srli,
       decodedInsts_0_srai,
       decodedInsts_0_add,
       decodedInsts_0_sub,
       decodedInsts_0_slt,
       decodedInsts_0_sltu,
       decodedInsts_0_xor,
       decodedInsts_0_or,
       decodedInsts_0_and,
       decodedInsts_0_sll,
       decodedInsts_0_srl,
       decodedInsts_0_sra,
       decodedInsts_0_mul,
       decodedInsts_0_mulh,
       decodedInsts_0_mulhsu,
       decodedInsts_0_mulhu,
       decodedInsts_0_div,
       decodedInsts_0_divu,
       decodedInsts_0_rem,
       decodedInsts_0_remu,
       decodedInsts_0_andn,
       decodedInsts_0_orn,
       decodedInsts_0_xnor,
       decodedInsts_0_clz,
       decodedInsts_0_ctz,
       decodedInsts_0_cpop,
       decodedInsts_0_max,
       decodedInsts_0_maxu,
       decodedInsts_0_min,
       decodedInsts_0_minu,
       decodedInsts_0_sextb,
       decodedInsts_0_sexth,
       decodedInsts_0_rol,
       decodedInsts_0_ror,
       decodedInsts_0_orcb,
       decodedInsts_0_rev8,
       decodedInsts_0_zexth,
       decodedInsts_0_rori,
       decodedInsts_0_ebreak,
       decodedInsts_0_ecall,
       decodedInsts_0_mpause,
       decodedInsts_0_mret,
       decodedInsts_0_wfi,
       decodedInsts_0_fencei,
       decodedInsts_0_fencetso,
       decodedInsts_d_rvv_ret_valid,
       decodedInsts_floatValid} == 76'h0;
  assign io_rvvFault_0 =
    ~io_halted & ~io_interlock & ~io_branchTaken & io_inst_0_valid & _io_rvvFault_0_T_10
    & io_retirement_buffer_empty & (|io_retirement_buffer_nSpace)
    & ~io_retirement_buffer_trap_pending & singleStepInterlock_0;
  assign io_bruTarget_0 = _bru_target_T_2;
  assign io_bruTarget_1 = _bru_target_T_5;
  assign io_bruTarget_2 = _bru_target_T_8;
  assign io_bruTarget_3 = _bru_target_T_11;
  assign io_inst_0_ready = lastReady_1;
  assign io_inst_1_ready = lastReady_2;
  assign io_inst_2_ready = lastReady_3;
  assign io_inst_3_ready = lastReady_4;
  assign io_rs1Read_0_valid =
    _io_vmeFpDirty_T
    & (_io_rs2Read_0_valid_T_1 | decodedInsts_0_blt | decodedInsts_0_bge
       | decodedInsts_0_bltu | decodedInsts_0_bgeu | _io_rs2Read_0_valid_T_6
       | decodedInsts_0_slt | decodedInsts_0_sltu | decodedInsts_0_xor | decodedInsts_0_or
       | decodedInsts_0_and | decodedInsts_0_xnor | decodedInsts_0_orn
       | decodedInsts_0_andn | decodedInsts_0_sll | decodedInsts_0_srl
       | decodedInsts_0_sra | _io_rs2Set_0_valid_T_6 | decodedInsts_0_sltiu
       | decodedInsts_0_xori | decodedInsts_0_ori | decodedInsts_0_andi
       | decodedInsts_0_slli | decodedInsts_0_srli | decodedInsts_0_srai
       | decodedInsts_0_rori | _io_rs2Set_0_valid_T_21 | decodedInsts_0_cpop
       | decodedInsts_0_sextb | decodedInsts_0_sexth | decodedInsts_0_zexth
       | decodedInsts_0_orcb | decodedInsts_0_rev8 | _io_rs2Read_0_valid_T_24
       | decodedInsts_0_max | decodedInsts_0_maxu | decodedInsts_0_rol
       | decodedInsts_0_ror | _io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc
       | _io_rs2Read_0_valid_T_42 | decodedInsts_0_mulhsu | decodedInsts_0_mulhu
       | _io_rs2Read_0_valid_T_47 | decodedInsts_0_rem | decodedInsts_0_remu
       | decodedInsts_0_jalr | _io_rs1Read_0_valid_T_75 | decodedInsts_d_rvv_ret_valid
       & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
          | io_inst_0_bits_inst[14:12] == 3'h4 | io_inst_0_bits_inst[14:12] == 3'h6
          | (&(io_inst_0_bits_inst[14:12])) & ~(&(io_inst_0_bits_inst[31:30]))
          & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
              & io_inst_0_bits_inst[31:29] == 3'h4 & io_inst_0_bits_inst[27:25] == 3'h4
              & io_inst_0_bits_inst[22:20] == 3'h4 & ~(|(io_inst_0_bits_inst[19:17]))
              & ~(|(io_inst_0_bits_inst[11:7]))) | _io_vmeFpDirty_T_1
          & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h42
          & ~(|(io_inst_0_bits_inst[11:7])) | _io_vmeFpDirty_T_1
          & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
          & ~(|(io_inst_0_bits_inst[24:20])) | _io_vmeFpDirty_T_1
          & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
          & io_inst_0_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_1
          & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h44
          & io_inst_0_bits_inst[24:20] == 5'h2));
  assign io_rs1Read_0_addr =
    io_inst_0_bits_inst[0] ? io_inst_0_bits_inst[19:15] : {4'h0, io_inst_0_bits_inst[27]};
  assign io_rs1Read_1_valid =
    _io_vmeFpDirty_T_18
    & (_io_rs2Read_1_valid_T_1 | decodedInsts_1_blt | decodedInsts_1_bge
       | decodedInsts_1_bltu | decodedInsts_1_bgeu | _io_rs2Read_1_valid_T_6
       | decodedInsts_1_slt | decodedInsts_1_sltu | decodedInsts_1_xor | decodedInsts_1_or
       | decodedInsts_1_and | decodedInsts_1_xnor | decodedInsts_1_orn
       | decodedInsts_1_andn | decodedInsts_1_sll | decodedInsts_1_srl
       | decodedInsts_1_sra | _io_rs2Set_1_valid_T_6 | decodedInsts_1_sltiu
       | decodedInsts_1_xori | decodedInsts_1_ori | decodedInsts_1_andi
       | decodedInsts_1_slli | decodedInsts_1_srli | decodedInsts_1_srai
       | decodedInsts_1_rori | _io_rs2Set_1_valid_T_21 | decodedInsts_1_cpop
       | decodedInsts_1_sextb | decodedInsts_1_sexth | decodedInsts_1_zexth
       | decodedInsts_1_orcb | decodedInsts_1_rev8 | _io_rs2Read_1_valid_T_24
       | decodedInsts_1_max | decodedInsts_1_maxu | decodedInsts_1_rol
       | decodedInsts_1_ror | _io_rs2Read_1_valid_T_42 | decodedInsts_1_mulhsu
       | decodedInsts_1_mulhu | decodedInsts_1_jalr | decodedInsts_d_rvv_ret_1_valid
       & ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
          | io_inst_1_bits_inst[14:12] == 3'h4 | io_inst_1_bits_inst[14:12] == 3'h6
          | (&(io_inst_1_bits_inst[14:12])) & ~(&(io_inst_1_bits_inst[31:30]))
          & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
              & io_inst_1_bits_inst[31:29] == 3'h4 & io_inst_1_bits_inst[27:25] == 3'h4
              & io_inst_1_bits_inst[22:20] == 3'h4 & ~(|(io_inst_1_bits_inst[19:17]))
              & ~(|(io_inst_1_bits_inst[11:7]))) | _io_vmeFpDirty_T_19
          & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h42
          & ~(|(io_inst_1_bits_inst[11:7])) | _io_vmeFpDirty_T_19
          & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h44
          & ~(|(io_inst_1_bits_inst[24:20])) | _io_vmeFpDirty_T_19
          & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h44
          & io_inst_1_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_19
          & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h44
          & io_inst_1_bits_inst[24:20] == 5'h2));
  assign io_rs1Read_1_addr =
    io_inst_1_bits_inst[0] ? io_inst_1_bits_inst[19:15] : {4'h0, io_inst_1_bits_inst[28]};
  assign io_rs1Read_2_valid =
    _io_vmeFpDirty_T_36
    & (_io_rs2Read_2_valid_T_1 | decodedInsts_2_blt | decodedInsts_2_bge
       | decodedInsts_2_bltu | decodedInsts_2_bgeu | _io_rs2Read_2_valid_T_6
       | decodedInsts_2_slt | decodedInsts_2_sltu | decodedInsts_2_xor | decodedInsts_2_or
       | decodedInsts_2_and | decodedInsts_2_xnor | decodedInsts_2_orn
       | decodedInsts_2_andn | decodedInsts_2_sll | decodedInsts_2_srl
       | decodedInsts_2_sra | _io_rs2Set_2_valid_T_6 | decodedInsts_2_sltiu
       | decodedInsts_2_xori | decodedInsts_2_ori | decodedInsts_2_andi
       | decodedInsts_2_slli | decodedInsts_2_srli | decodedInsts_2_srai
       | decodedInsts_2_rori | _io_rs2Set_2_valid_T_21 | decodedInsts_2_cpop
       | decodedInsts_2_sextb | decodedInsts_2_sexth | decodedInsts_2_zexth
       | decodedInsts_2_orcb | decodedInsts_2_rev8 | _io_rs2Read_2_valid_T_24
       | decodedInsts_2_max | decodedInsts_2_maxu | decodedInsts_2_rol
       | decodedInsts_2_ror | _io_rs2Read_2_valid_T_42 | decodedInsts_2_mulhsu
       | decodedInsts_2_mulhu | decodedInsts_2_jalr | decodedInsts_d_rvv_ret_2_valid
       & ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
          | io_inst_2_bits_inst[14:12] == 3'h4 | io_inst_2_bits_inst[14:12] == 3'h6
          | (&(io_inst_2_bits_inst[14:12])) & ~(&(io_inst_2_bits_inst[31:30]))
          & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
              & io_inst_2_bits_inst[31:29] == 3'h4 & io_inst_2_bits_inst[27:25] == 3'h4
              & io_inst_2_bits_inst[22:20] == 3'h4 & ~(|(io_inst_2_bits_inst[19:17]))
              & ~(|(io_inst_2_bits_inst[11:7]))) | _io_vmeFpDirty_T_37
          & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h42
          & ~(|(io_inst_2_bits_inst[11:7])) | _io_vmeFpDirty_T_37
          & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h44
          & ~(|(io_inst_2_bits_inst[24:20])) | _io_vmeFpDirty_T_37
          & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h44
          & io_inst_2_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_37
          & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h44
          & io_inst_2_bits_inst[24:20] == 5'h2));
  assign io_rs1Read_2_addr =
    io_inst_2_bits_inst[0] ? io_inst_2_bits_inst[19:15] : {4'h0, io_inst_2_bits_inst[29]};
  assign io_rs1Read_3_valid =
    _io_vmeFpDirty_T_54
    & (_io_rs2Read_3_valid_T_1 | decodedInsts_3_blt | decodedInsts_3_bge
       | decodedInsts_3_bltu | decodedInsts_3_bgeu | _io_rs2Read_3_valid_T_6
       | decodedInsts_3_slt | decodedInsts_3_sltu | decodedInsts_3_xor | decodedInsts_3_or
       | decodedInsts_3_and | decodedInsts_3_xnor | decodedInsts_3_orn
       | decodedInsts_3_andn | decodedInsts_3_sll | decodedInsts_3_srl
       | decodedInsts_3_sra | _io_rs2Set_3_valid_T_6 | decodedInsts_3_sltiu
       | decodedInsts_3_xori | decodedInsts_3_ori | decodedInsts_3_andi
       | decodedInsts_3_slli | decodedInsts_3_srli | decodedInsts_3_srai
       | decodedInsts_3_rori | _io_rs2Set_3_valid_T_21 | decodedInsts_3_cpop
       | decodedInsts_3_sextb | decodedInsts_3_sexth | decodedInsts_3_zexth
       | decodedInsts_3_orcb | decodedInsts_3_rev8 | _io_rs2Read_3_valid_T_24
       | decodedInsts_3_max | decodedInsts_3_maxu | decodedInsts_3_rol
       | decodedInsts_3_ror | _io_rs2Read_3_valid_T_42 | decodedInsts_3_mulhsu
       | decodedInsts_3_mulhu | decodedInsts_3_jalr | decodedInsts_d_rvv_ret_3_valid
       & ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
          | io_inst_3_bits_inst[14:12] == 3'h4 | io_inst_3_bits_inst[14:12] == 3'h6
          | (&(io_inst_3_bits_inst[14:12])) & ~(&(io_inst_3_bits_inst[31:30]))
          & ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
              & io_inst_3_bits_inst[31:29] == 3'h4 & io_inst_3_bits_inst[27:25] == 3'h4
              & io_inst_3_bits_inst[22:20] == 3'h4 & ~(|(io_inst_3_bits_inst[19:17]))
              & ~(|(io_inst_3_bits_inst[11:7]))) | _io_vmeFpDirty_T_55
          & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h42
          & ~(|(io_inst_3_bits_inst[11:7])) | _io_vmeFpDirty_T_55
          & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h44
          & ~(|(io_inst_3_bits_inst[24:20])) | _io_vmeFpDirty_T_55
          & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h44
          & io_inst_3_bits_inst[24:20] == 5'h1 | _io_vmeFpDirty_T_55
          & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h44
          & io_inst_3_bits_inst[24:20] == 5'h2));
  assign io_rs1Read_3_addr =
    io_inst_3_bits_inst[0] ? io_inst_3_bits_inst[19:15] : {4'h0, io_inst_3_bits_inst[30]};
  assign io_rs1Set_0_valid =
    _io_vmeFpDirty_T
    & (decodedInsts_0_auipc | (_io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc)
       & io_inst_0_bits_inst[14]);
  assign io_rs1Set_0_value =
    _io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc
      ? {27'h0, io_inst_0_bits_inst[19:15]}
      : io_inst_0_bits_addr;
  assign io_rs1Set_1_valid = _io_vmeFpDirty_T_18 & decodedInsts_1_auipc;
  assign io_rs1Set_1_value = io_inst_1_bits_addr;
  assign io_rs1Set_2_valid = _io_vmeFpDirty_T_36 & decodedInsts_2_auipc;
  assign io_rs1Set_2_value = io_inst_2_bits_addr;
  assign io_rs1Set_3_valid = _io_vmeFpDirty_T_54 & decodedInsts_3_auipc;
  assign io_rs1Set_3_value = io_inst_3_bits_addr;
  assign io_rs2Read_0_valid =
    _io_vmeFpDirty_T
    & (_io_rs2Read_0_valid_T_1 | decodedInsts_0_blt | decodedInsts_0_bge
       | decodedInsts_0_bltu | decodedInsts_0_bgeu | _io_rs2Read_0_valid_T_6
       | decodedInsts_0_slt | decodedInsts_0_sltu | decodedInsts_0_xor | decodedInsts_0_or
       | decodedInsts_0_and | decodedInsts_0_xnor | decodedInsts_0_orn
       | decodedInsts_0_andn | decodedInsts_0_sll | decodedInsts_0_srl
       | decodedInsts_0_sra | _io_rs2Read_0_valid_T_24 | decodedInsts_0_max
       | decodedInsts_0_maxu | decodedInsts_0_rol | decodedInsts_0_ror
       | _io_rs2Read_0_valid_T_32 | decodedInsts_0_sw
       | (_io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc) & ~(io_inst_0_bits_inst[14])
       | _io_rs2Read_0_valid_T_42 | decodedInsts_0_mulhsu | decodedInsts_0_mulhu
       | _io_rs2Read_0_valid_T_47 | decodedInsts_0_rem | decodedInsts_0_remu
       | decodedInsts_d_rvv_ret_valid
       & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
          & io_inst_0_bits_inst[27:26] == 2'h2 | (&(io_inst_0_bits_inst[14:12]))
          & io_inst_0_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_1
          & (&(io_inst_0_bits_inst[14:12])) & io_inst_0_bits_inst[31:25] == 7'h42
          & ~(|(io_inst_0_bits_inst[11:7]))
          | (|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56})
          & io_inst_0_bits_inst[28:25] == 4'h9 & (&(io_inst_0_bits_inst[14:12]))
          & ~(|(io_inst_0_bits_inst[11:7]))));
  assign io_rs2Read_0_addr = io_inst_0_bits_inst[24:20];
  assign io_rs2Read_1_valid =
    _io_vmeFpDirty_T_18
    & (_io_rs2Read_1_valid_T_1 | decodedInsts_1_blt | decodedInsts_1_bge
       | decodedInsts_1_bltu | decodedInsts_1_bgeu | _io_rs2Read_1_valid_T_6
       | decodedInsts_1_slt | decodedInsts_1_sltu | decodedInsts_1_xor | decodedInsts_1_or
       | decodedInsts_1_and | decodedInsts_1_xnor | decodedInsts_1_orn
       | decodedInsts_1_andn | decodedInsts_1_sll | decodedInsts_1_srl
       | decodedInsts_1_sra | _io_rs2Read_1_valid_T_24 | decodedInsts_1_max
       | decodedInsts_1_maxu | decodedInsts_1_rol | decodedInsts_1_ror
       | _io_rs2Read_1_valid_T_32 | decodedInsts_1_sw | _io_rs2Read_1_valid_T_42
       | decodedInsts_1_mulhsu | decodedInsts_1_mulhu | decodedInsts_d_rvv_ret_1_valid
       & ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
          & io_inst_1_bits_inst[27:26] == 2'h2 | (&(io_inst_1_bits_inst[14:12]))
          & io_inst_1_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_19
          & (&(io_inst_1_bits_inst[14:12])) & io_inst_1_bits_inst[31:25] == 7'h42
          & ~(|(io_inst_1_bits_inst[11:7]))
          | (|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
          & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
          & ~(|(io_inst_1_bits_inst[11:7]))));
  assign io_rs2Read_1_addr = io_inst_1_bits_inst[24:20];
  assign io_rs2Read_2_valid =
    _io_vmeFpDirty_T_36
    & (_io_rs2Read_2_valid_T_1 | decodedInsts_2_blt | decodedInsts_2_bge
       | decodedInsts_2_bltu | decodedInsts_2_bgeu | _io_rs2Read_2_valid_T_6
       | decodedInsts_2_slt | decodedInsts_2_sltu | decodedInsts_2_xor | decodedInsts_2_or
       | decodedInsts_2_and | decodedInsts_2_xnor | decodedInsts_2_orn
       | decodedInsts_2_andn | decodedInsts_2_sll | decodedInsts_2_srl
       | decodedInsts_2_sra | _io_rs2Read_2_valid_T_24 | decodedInsts_2_max
       | decodedInsts_2_maxu | decodedInsts_2_rol | decodedInsts_2_ror
       | _io_rs2Read_2_valid_T_32 | decodedInsts_2_sw | _io_rs2Read_2_valid_T_42
       | decodedInsts_2_mulhsu | decodedInsts_2_mulhu | decodedInsts_d_rvv_ret_2_valid
       & ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
          & io_inst_2_bits_inst[27:26] == 2'h2 | (&(io_inst_2_bits_inst[14:12]))
          & io_inst_2_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_37
          & (&(io_inst_2_bits_inst[14:12])) & io_inst_2_bits_inst[31:25] == 7'h42
          & ~(|(io_inst_2_bits_inst[11:7]))
          | (|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
          & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
          & ~(|(io_inst_2_bits_inst[11:7]))));
  assign io_rs2Read_2_addr = io_inst_2_bits_inst[24:20];
  assign io_rs2Read_3_valid =
    _io_vmeFpDirty_T_54
    & (_io_rs2Read_3_valid_T_1 | decodedInsts_3_blt | decodedInsts_3_bge
       | decodedInsts_3_bltu | decodedInsts_3_bgeu | _io_rs2Read_3_valid_T_6
       | decodedInsts_3_slt | decodedInsts_3_sltu | decodedInsts_3_xor | decodedInsts_3_or
       | decodedInsts_3_and | decodedInsts_3_xnor | decodedInsts_3_orn
       | decodedInsts_3_andn | decodedInsts_3_sll | decodedInsts_3_srl
       | decodedInsts_3_sra | _io_rs2Read_3_valid_T_24 | decodedInsts_3_max
       | decodedInsts_3_maxu | decodedInsts_3_rol | decodedInsts_3_ror
       | _io_rs2Read_3_valid_T_32 | decodedInsts_3_sw | _io_rs2Read_3_valid_T_42
       | decodedInsts_3_mulhsu | decodedInsts_3_mulhu | decodedInsts_d_rvv_ret_3_valid
       & ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
          & io_inst_3_bits_inst[27:26] == 2'h2 | (&(io_inst_3_bits_inst[14:12]))
          & io_inst_3_bits_inst[31:25] == 7'h40 | _io_vmeFpDirty_T_55
          & (&(io_inst_3_bits_inst[14:12])) & io_inst_3_bits_inst[31:25] == 7'h42
          & ~(|(io_inst_3_bits_inst[11:7]))
          | (|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
          & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
          & ~(|(io_inst_3_bits_inst[11:7]))));
  assign io_rs2Read_3_addr = io_inst_3_bits_inst[24:20];
  assign io_rs2Set_0_valid =
    _io_vmeFpDirty_T
    & (decodedInsts_0_auipc | (_io_rs2Set_0_valid_T_1 | decodedInsts_0_csrrc)
       & io_inst_0_bits_inst[14] | _io_rs2Set_0_valid_T_6 | decodedInsts_0_sltiu
       | decodedInsts_0_xori | decodedInsts_0_ori | decodedInsts_0_andi
       | decodedInsts_0_slli | decodedInsts_0_srli | decodedInsts_0_srai
       | decodedInsts_0_rori | _io_rs2Set_0_valid_T_21 | decodedInsts_0_cpop
       | decodedInsts_0_sextb | decodedInsts_0_sexth | decodedInsts_0_zexth
       | decodedInsts_0_orcb | decodedInsts_0_rev8 | decodedInsts_0_lui);
  assign io_rs2Set_0_value =
    decodedInsts_0_auipc | decodedInsts_0_lui
      ? {io_inst_0_bits_inst[31:12], 12'h0}
      : {_decodedInsts_d_imm12_T_1, io_inst_0_bits_inst[31:20]};
  assign io_rs2Set_1_valid =
    _io_vmeFpDirty_T_18
    & (decodedInsts_1_auipc | _io_rs2Set_1_valid_T_6 | decodedInsts_1_sltiu
       | decodedInsts_1_xori | decodedInsts_1_ori | decodedInsts_1_andi
       | decodedInsts_1_slli | decodedInsts_1_srli | decodedInsts_1_srai
       | decodedInsts_1_rori | _io_rs2Set_1_valid_T_21 | decodedInsts_1_cpop
       | decodedInsts_1_sextb | decodedInsts_1_sexth | decodedInsts_1_zexth
       | decodedInsts_1_orcb | decodedInsts_1_rev8 | decodedInsts_1_lui);
  assign io_rs2Set_1_value =
    decodedInsts_1_auipc | decodedInsts_1_lui
      ? {io_inst_1_bits_inst[31:12], 12'h0}
      : {_decodedInsts_d_imm12_T_5, io_inst_1_bits_inst[31:20]};
  assign io_rs2Set_2_valid =
    _io_vmeFpDirty_T_36
    & (decodedInsts_2_auipc | _io_rs2Set_2_valid_T_6 | decodedInsts_2_sltiu
       | decodedInsts_2_xori | decodedInsts_2_ori | decodedInsts_2_andi
       | decodedInsts_2_slli | decodedInsts_2_srli | decodedInsts_2_srai
       | decodedInsts_2_rori | _io_rs2Set_2_valid_T_21 | decodedInsts_2_cpop
       | decodedInsts_2_sextb | decodedInsts_2_sexth | decodedInsts_2_zexth
       | decodedInsts_2_orcb | decodedInsts_2_rev8 | decodedInsts_2_lui);
  assign io_rs2Set_2_value =
    decodedInsts_2_auipc | decodedInsts_2_lui
      ? {io_inst_2_bits_inst[31:12], 12'h0}
      : {_decodedInsts_d_imm12_T_9, io_inst_2_bits_inst[31:20]};
  assign io_rs2Set_3_valid =
    _io_vmeFpDirty_T_54
    & (decodedInsts_3_auipc | _io_rs2Set_3_valid_T_6 | decodedInsts_3_sltiu
       | decodedInsts_3_xori | decodedInsts_3_ori | decodedInsts_3_andi
       | decodedInsts_3_slli | decodedInsts_3_srli | decodedInsts_3_srai
       | decodedInsts_3_rori | _io_rs2Set_3_valid_T_21 | decodedInsts_3_cpop
       | decodedInsts_3_sextb | decodedInsts_3_sexth | decodedInsts_3_zexth
       | decodedInsts_3_orcb | decodedInsts_3_rev8 | decodedInsts_3_lui);
  assign io_rs2Set_3_value =
    decodedInsts_3_auipc | decodedInsts_3_lui
      ? {io_inst_3_bits_inst[31:12], 12'h0}
      : {_decodedInsts_d_imm12_T_13, io_inst_3_bits_inst[31:20]};
  assign io_rdMark_0_valid =
    io_alu_0_valid_0 | io_mlu_0_valid_0 | dispatched_3 | dispatched_4
    & (_rdMark_valid_T_5 | decodedInsts_0_lw | decodedInsts_0_lbu | decodedInsts_0_lhu)
    | io_csr_valid_0 | dispatched_7
    & (_rdMark_valid_T_52 & (&(io_inst_0_bits_inst[14:12]))
       & ~(_rdMark_valid_T_52 & (&(io_inst_0_bits_inst[14:12]))
           & io_inst_0_bits_inst[31:25] == 7'h42 & ~(|(io_inst_0_bits_inst[11:7])))
       & ~(_rdMark_valid_T_52 & (&(io_inst_0_bits_inst[14:12]))
           & io_inst_0_bits_inst[31:29] == 3'h4 & io_inst_0_bits_inst[27:25] == 3'h4
           & io_inst_0_bits_inst[22:20] == 3'h4 & io_inst_0_bits_inst[19:17] == 3'h0
           & ~(|(io_inst_0_bits_inst[11:7]))) | _rdMark_valid_T_52
       & io_inst_0_bits_inst[14:12] == 3'h2 & io_inst_0_bits_inst[31:26] == 6'h10)
    | dispatched_8 & decodedInsts_float_scalar_rd | io_bru_0_valid_0
    & (|{_bru_T_67 == 4'h1, _bru_T_67 == 4'h0}) & (|(io_inst_0_bits_inst[11:7]));
  assign io_rdMark_0_addr = io_inst_0_bits_inst[11:7];
  assign io_rdMark_1_valid =
    io_alu_1_valid_0 | dispatched_2_1 | dispatched_4_1
    & (_rdMark_valid_T_77 | decodedInsts_1_lw | decodedInsts_1_lbu | decodedInsts_1_lhu)
    | dispatched_5
    & (_rdMark_valid_T_124 & (&(io_inst_1_bits_inst[14:12]))
       & ~(_rdMark_valid_T_124 & (&(io_inst_1_bits_inst[14:12]))
           & io_inst_1_bits_inst[31:25] == 7'h42 & ~(|(io_inst_1_bits_inst[11:7])))
       & ~(_rdMark_valid_T_124 & (&(io_inst_1_bits_inst[14:12]))
           & io_inst_1_bits_inst[31:29] == 3'h4 & io_inst_1_bits_inst[27:25] == 3'h4
           & io_inst_1_bits_inst[22:20] == 3'h4 & io_inst_1_bits_inst[19:17] == 3'h0
           & ~(|(io_inst_1_bits_inst[11:7]))) | _rdMark_valid_T_124
       & io_inst_1_bits_inst[14:12] == 3'h2 & io_inst_1_bits_inst[31:26] == 6'h10)
    | io_bru_1_valid_0 & (|{_bru_T_163[2:0] == 3'h1, _bru_T_163[2:0] == 3'h0})
    & (|(io_inst_1_bits_inst[11:7]));
  assign io_rdMark_1_addr = io_inst_1_bits_inst[11:7];
  assign io_rdMark_2_valid =
    io_alu_2_valid_0 | dispatched_2_2 | dispatched_4_2
    & (_rdMark_valid_T_147 | decodedInsts_2_lw | decodedInsts_2_lbu | decodedInsts_2_lhu)
    | dispatched_5_1
    & (_rdMark_valid_T_194 & (&(io_inst_2_bits_inst[14:12]))
       & ~(_rdMark_valid_T_194 & (&(io_inst_2_bits_inst[14:12]))
           & io_inst_2_bits_inst[31:25] == 7'h42 & ~(|(io_inst_2_bits_inst[11:7])))
       & ~(_rdMark_valid_T_194 & (&(io_inst_2_bits_inst[14:12]))
           & io_inst_2_bits_inst[31:29] == 3'h4 & io_inst_2_bits_inst[27:25] == 3'h4
           & io_inst_2_bits_inst[22:20] == 3'h4 & io_inst_2_bits_inst[19:17] == 3'h0
           & ~(|(io_inst_2_bits_inst[11:7]))) | _rdMark_valid_T_194
       & io_inst_2_bits_inst[14:12] == 3'h2 & io_inst_2_bits_inst[31:26] == 6'h10)
    | io_bru_2_valid_0 & (|{_bru_T_259[2:0] == 3'h1, _bru_T_259[2:0] == 3'h0})
    & (|(io_inst_2_bits_inst[11:7]));
  assign io_rdMark_2_addr = io_inst_2_bits_inst[11:7];
  assign io_rdMark_3_valid =
    io_alu_3_valid_0 | dispatched_2_3 | dispatched_4_3
    & (_rdMark_valid_T_217 | decodedInsts_3_lw | decodedInsts_3_lbu | decodedInsts_3_lhu)
    | dispatched_5_2
    & (_rdMark_valid_T_264 & (&(io_inst_3_bits_inst[14:12]))
       & ~(_rdMark_valid_T_264 & (&(io_inst_3_bits_inst[14:12]))
           & io_inst_3_bits_inst[31:25] == 7'h42 & ~(|(io_inst_3_bits_inst[11:7])))
       & ~(_rdMark_valid_T_264 & (&(io_inst_3_bits_inst[14:12]))
           & io_inst_3_bits_inst[31:29] == 3'h4 & io_inst_3_bits_inst[27:25] == 3'h4
           & io_inst_3_bits_inst[22:20] == 3'h4 & io_inst_3_bits_inst[19:17] == 3'h0
           & ~(|(io_inst_3_bits_inst[11:7]))) | _rdMark_valid_T_264
       & io_inst_3_bits_inst[14:12] == 3'h2 & io_inst_3_bits_inst[31:26] == 6'h10)
    | io_bru_3_valid_0 & (|{_bru_T_355[2:0] == 3'h1, _bru_T_355[2:0] == 3'h0})
    & (|(io_inst_3_bits_inst[11:7]));
  assign io_rdMark_3_addr = io_inst_3_bits_inst[11:7];
  assign io_busRead_0_immed =
    decodedInsts_d_rvv_ret_valid
      ? 32'h0
      : {_decodedInsts_d_imm12_T_1,
         io_inst_0_bits_inst[31:25],
         io_inst_0_bits_inst[6:3] == 4'h4 & (&(io_inst_0_bits_inst[1:0]))
           ? io_inst_0_bits_inst[11:7]
           : io_inst_0_bits_inst[24:20]};
  assign io_busRead_1_immed =
    decodedInsts_d_rvv_ret_1_valid
      ? 32'h0
      : {_decodedInsts_d_imm12_T_5,
         io_inst_1_bits_inst[31:25],
         io_inst_1_bits_inst[6:3] == 4'h4 & (&(io_inst_1_bits_inst[1:0]))
           ? io_inst_1_bits_inst[11:7]
           : io_inst_1_bits_inst[24:20]};
  assign io_busRead_2_immed =
    decodedInsts_d_rvv_ret_2_valid
      ? 32'h0
      : {_decodedInsts_d_imm12_T_9,
         io_inst_2_bits_inst[31:25],
         io_inst_2_bits_inst[6:3] == 4'h4 & (&(io_inst_2_bits_inst[1:0]))
           ? io_inst_2_bits_inst[11:7]
           : io_inst_2_bits_inst[24:20]};
  assign io_busRead_3_immed =
    decodedInsts_d_rvv_ret_3_valid
      ? 32'h0
      : {_decodedInsts_d_imm12_T_13,
         io_inst_3_bits_inst[31:25],
         io_inst_3_bits_inst[6:3] == 4'h4 & (&(io_inst_3_bits_inst[1:0]))
           ? io_inst_3_bits_inst[11:7]
           : io_inst_3_bits_inst[24:20]};
  assign io_rdMark_flt_valid =
    dispatched_8 & ~decodedInsts_float_scalar_rd | dispatched_4 & decodedInsts_floatValid
    & _rdMark_flt_valid_T_4 | dispatched_7 & _io_vmeFpDirty_T_1
    & io_inst_0_bits_inst[14:12] == 3'h1 & io_inst_0_bits_inst[31:26] == 6'h10;
  assign io_rdMark_flt_addr = io_inst_0_bits_inst[11:7];
  assign io_rvvRdMark_0_valid =
    dispatched_7 & (|{_io_vmeFpDirty_T_1, _io_vmeVsDirty_T_56})
    & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12])))
    & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
        & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
            & io_inst_0_bits_inst[31:25] == 7'h42 & ~(|(io_inst_0_bits_inst[11:7])))
        & ~(_io_vmeFpDirty_T_1 & (&(io_inst_0_bits_inst[14:12]))
            & io_inst_0_bits_inst[31:29] == 3'h4 & io_inst_0_bits_inst[27:25] == 3'h4
            & io_inst_0_bits_inst[22:20] == 3'h4 & ~(|(io_inst_0_bits_inst[19:17]))
            & ~(|(io_inst_0_bits_inst[11:7]))) | _io_vmeFpDirty_T_1
        & io_inst_0_bits_inst[14:12] == 3'h2 & io_inst_0_bits_inst[31:26] == 6'h10)
    & ~(_io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h1
        & io_inst_0_bits_inst[31:26] == 6'h10)
    & ~((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & io_inst_0_bits_inst[28:25] == 4'h9
        & (&(io_inst_0_bits_inst[14:12])) & ~(|(io_inst_0_bits_inst[11:7]))
        & _io_vmeVsDirty_T_56 | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[31:26] == 6'h3c
        & io_inst_0_bits_inst[25]
        & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
        | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
        & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
        & io_inst_0_bits_inst[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst[19:15]))
        | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
        & io_inst_0_bits_inst[31:26] == 6'h17 & io_inst_0_bits_inst[25]
        & ~(|(io_inst_0_bits_inst[11:7])))
    & ~(_io_vmeFpDirty_T_1 & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
        & io_inst_0_bits_inst[14:12] == 3'h6 & io_inst_0_bits_inst[24:20] == 5'h1c
        & ~(|(io_inst_0_bits_inst[19:15])) & ~(|(io_inst_0_bits_inst[11:7])));
  assign io_rvvRdMark_0_addr = io_inst_0_bits_inst[11:7];
  assign io_rvvRdMark_1_valid =
    dispatched_5 & (|{_io_vmeFpDirty_T_19, _io_vmeVsDirty_T_246})
    & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12])))
    & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
        & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
            & io_inst_1_bits_inst[31:25] == 7'h42 & ~(|(io_inst_1_bits_inst[11:7])))
        & ~(_io_vmeFpDirty_T_19 & (&(io_inst_1_bits_inst[14:12]))
            & io_inst_1_bits_inst[31:29] == 3'h4 & io_inst_1_bits_inst[27:25] == 3'h4
            & io_inst_1_bits_inst[22:20] == 3'h4 & ~(|(io_inst_1_bits_inst[19:17]))
            & ~(|(io_inst_1_bits_inst[11:7]))) | _io_vmeFpDirty_T_19
        & io_inst_1_bits_inst[14:12] == 3'h2 & io_inst_1_bits_inst[31:26] == 6'h10)
    & ~(_io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h1
        & io_inst_1_bits_inst[31:26] == 6'h10)
    & ~((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
        & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
        & ~(|(io_inst_1_bits_inst[11:7])) & _io_vmeVsDirty_T_246 | _io_vmeFpDirty_T_19
        & io_inst_1_bits_inst[31:26] == 6'h3c & io_inst_1_bits_inst[25]
        & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1)
        | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
        & io_inst_1_bits_inst[31:26] == 6'h10 & io_inst_1_bits_inst[25]
        & io_inst_1_bits_inst[24:20] == 5'h1e & ~(|(io_inst_1_bits_inst[19:15]))
        | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
        & io_inst_1_bits_inst[31:26] == 6'h17 & io_inst_1_bits_inst[25]
        & ~(|(io_inst_1_bits_inst[11:7])))
    & ~(_io_vmeFpDirty_T_19 & io_inst_1_bits_inst[31:26] == 6'h10
        & io_inst_1_bits_inst[25] & io_inst_1_bits_inst[14:12] == 3'h6
        & io_inst_1_bits_inst[24:20] == 5'h1c & ~(|(io_inst_1_bits_inst[19:15]))
        & ~(|(io_inst_1_bits_inst[11:7])));
  assign io_rvvRdMark_1_addr = io_inst_1_bits_inst[11:7];
  assign io_rvvRdMark_2_valid =
    dispatched_5_1 & (|{_io_vmeFpDirty_T_37, _io_vmeVsDirty_T_436})
    & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12])))
    & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
        & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
            & io_inst_2_bits_inst[31:25] == 7'h42 & ~(|(io_inst_2_bits_inst[11:7])))
        & ~(_io_vmeFpDirty_T_37 & (&(io_inst_2_bits_inst[14:12]))
            & io_inst_2_bits_inst[31:29] == 3'h4 & io_inst_2_bits_inst[27:25] == 3'h4
            & io_inst_2_bits_inst[22:20] == 3'h4 & ~(|(io_inst_2_bits_inst[19:17]))
            & ~(|(io_inst_2_bits_inst[11:7]))) | _io_vmeFpDirty_T_37
        & io_inst_2_bits_inst[14:12] == 3'h2 & io_inst_2_bits_inst[31:26] == 6'h10)
    & ~(_io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h1
        & io_inst_2_bits_inst[31:26] == 6'h10)
    & ~((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
        & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
        & ~(|(io_inst_2_bits_inst[11:7])) & _io_vmeVsDirty_T_436 | _io_vmeFpDirty_T_37
        & io_inst_2_bits_inst[31:26] == 6'h3c & io_inst_2_bits_inst[25]
        & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1)
        | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
        & io_inst_2_bits_inst[31:26] == 6'h10 & io_inst_2_bits_inst[25]
        & io_inst_2_bits_inst[24:20] == 5'h1e & ~(|(io_inst_2_bits_inst[19:15]))
        | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
        & io_inst_2_bits_inst[31:26] == 6'h17 & io_inst_2_bits_inst[25]
        & ~(|(io_inst_2_bits_inst[11:7])))
    & ~(_io_vmeFpDirty_T_37 & io_inst_2_bits_inst[31:26] == 6'h10
        & io_inst_2_bits_inst[25] & io_inst_2_bits_inst[14:12] == 3'h6
        & io_inst_2_bits_inst[24:20] == 5'h1c & ~(|(io_inst_2_bits_inst[19:15]))
        & ~(|(io_inst_2_bits_inst[11:7])));
  assign io_rvvRdMark_2_addr = io_inst_2_bits_inst[11:7];
  assign io_rvvRdMark_3_valid =
    dispatched_5_2 & (|{_io_vmeFpDirty_T_55, _io_vmeVsDirty_T_626})
    & ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12])))
    & ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
        & ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
            & io_inst_3_bits_inst[31:25] == 7'h42 & ~(|(io_inst_3_bits_inst[11:7])))
        & ~(_io_vmeFpDirty_T_55 & (&(io_inst_3_bits_inst[14:12]))
            & io_inst_3_bits_inst[31:29] == 3'h4 & io_inst_3_bits_inst[27:25] == 3'h4
            & io_inst_3_bits_inst[22:20] == 3'h4 & ~(|(io_inst_3_bits_inst[19:17]))
            & ~(|(io_inst_3_bits_inst[11:7]))) | _io_vmeFpDirty_T_55
        & io_inst_3_bits_inst[14:12] == 3'h2 & io_inst_3_bits_inst[31:26] == 6'h10)
    & ~(_io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h1
        & io_inst_3_bits_inst[31:26] == 6'h10)
    & ~((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
        & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
        & ~(|(io_inst_3_bits_inst[11:7])) & _io_vmeVsDirty_T_626 | _io_vmeFpDirty_T_55
        & io_inst_3_bits_inst[31:26] == 6'h3c & io_inst_3_bits_inst[25]
        & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1)
        | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
        & io_inst_3_bits_inst[31:26] == 6'h10 & io_inst_3_bits_inst[25]
        & io_inst_3_bits_inst[24:20] == 5'h1e & ~(|(io_inst_3_bits_inst[19:15]))
        | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
        & io_inst_3_bits_inst[31:26] == 6'h17 & io_inst_3_bits_inst[25]
        & ~(|(io_inst_3_bits_inst[11:7])))
    & ~(_io_vmeFpDirty_T_55 & io_inst_3_bits_inst[31:26] == 6'h10
        & io_inst_3_bits_inst[25] & io_inst_3_bits_inst[14:12] == 3'h6
        & io_inst_3_bits_inst[24:20] == 5'h1c & ~(|(io_inst_3_bits_inst[19:15]))
        & ~(|(io_inst_3_bits_inst[11:7])));
  assign io_rvvRdMark_3_addr = io_inst_3_bits_inst[11:7];
  assign io_isVector_0 = decodedInsts_d_rvv_ret_valid;
  assign io_isVector_1 = decodedInsts_d_rvv_ret_1_valid;
  assign io_isVector_2 = decodedInsts_d_rvv_ret_2_valid;
  assign io_isVector_3 = decodedInsts_d_rvv_ret_3_valid;
  assign io_isTile_0 =
    decodedInsts_d_rvv_ret_valid
    & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & io_inst_0_bits_inst[28:25] == 4'h9
       & (&(io_inst_0_bits_inst[14:12])) & ~(|(io_inst_0_bits_inst[11:7]))
       & _io_vmeVsDirty_T_56 | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[31:26] == 6'h3c
       & io_inst_0_bits_inst[25]
       & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
       | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
       & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
       & io_inst_0_bits_inst[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst[19:15]))
       | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
       & io_inst_0_bits_inst[31:26] == 6'h17 & io_inst_0_bits_inst[25]
       & ~(|(io_inst_0_bits_inst[11:7])));
  assign io_isTile_1 =
    decodedInsts_d_rvv_ret_1_valid
    & ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
       & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
       & ~(|(io_inst_1_bits_inst[11:7])) & _io_vmeVsDirty_T_246 | _io_vmeFpDirty_T_19
       & io_inst_1_bits_inst[31:26] == 6'h3c & io_inst_1_bits_inst[25]
       & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1)
       | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
       & io_inst_1_bits_inst[31:26] == 6'h10 & io_inst_1_bits_inst[25]
       & io_inst_1_bits_inst[24:20] == 5'h1e & ~(|(io_inst_1_bits_inst[19:15]))
       | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
       & io_inst_1_bits_inst[31:26] == 6'h17 & io_inst_1_bits_inst[25]
       & ~(|(io_inst_1_bits_inst[11:7])));
  assign io_isTile_2 =
    decodedInsts_d_rvv_ret_2_valid
    & ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
       & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
       & ~(|(io_inst_2_bits_inst[11:7])) & _io_vmeVsDirty_T_436 | _io_vmeFpDirty_T_37
       & io_inst_2_bits_inst[31:26] == 6'h3c & io_inst_2_bits_inst[25]
       & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1)
       | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
       & io_inst_2_bits_inst[31:26] == 6'h10 & io_inst_2_bits_inst[25]
       & io_inst_2_bits_inst[24:20] == 5'h1e & ~(|(io_inst_2_bits_inst[19:15]))
       | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
       & io_inst_2_bits_inst[31:26] == 6'h17 & io_inst_2_bits_inst[25]
       & ~(|(io_inst_2_bits_inst[11:7])));
  assign io_isTile_3 =
    decodedInsts_d_rvv_ret_3_valid
    & ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
       & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
       & ~(|(io_inst_3_bits_inst[11:7])) & _io_vmeVsDirty_T_626 | _io_vmeFpDirty_T_55
       & io_inst_3_bits_inst[31:26] == 6'h3c & io_inst_3_bits_inst[25]
       & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1)
       | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
       & io_inst_3_bits_inst[31:26] == 6'h10 & io_inst_3_bits_inst[25]
       & io_inst_3_bits_inst[24:20] == 5'h1e & ~(|(io_inst_3_bits_inst[19:15]))
       | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
       & io_inst_3_bits_inst[31:26] == 6'h17 & io_inst_3_bits_inst[25]
       & ~(|(io_inst_3_bits_inst[11:7])));
  assign io_frs1Read_0_valid =
    _io_vmeFpDirty_T & decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
    & io_inst_0_bits_inst[14:12] == 3'h5;
  assign io_frs1Read_0_addr = io_inst_0_bits_inst[19:15];
  assign io_frs1Read_1_valid =
    _io_vmeFpDirty_T_18 & decodedInsts_d_rvv_ret_1_valid & _io_vmeFpDirty_T_19
    & io_inst_1_bits_inst[14:12] == 3'h5;
  assign io_frs1Read_2_valid =
    _io_vmeFpDirty_T_36 & decodedInsts_d_rvv_ret_2_valid & _io_vmeFpDirty_T_37
    & io_inst_2_bits_inst[14:12] == 3'h5;
  assign io_frs1Read_3_valid =
    _io_vmeFpDirty_T_54 & decodedInsts_d_rvv_ret_3_valid & _io_vmeFpDirty_T_55
    & io_inst_3_bits_inst[14:12] == 3'h5;
  assign io_alu_0_valid = io_alu_0_valid_0;
  assign io_alu_0_bits_addr = io_inst_0_bits_inst[11:7];
  assign io_alu_0_bits_op =
    {5'h0, decodedInsts_0_sub} | {4'h0, _alu_T_215, 1'h0} | (_alu_T_216 ? 6'h3 : 6'h0)
    | {3'h0, _alu_T_217, 2'h0} | (_alu_T_218 ? 6'h5 : 6'h0) | (_alu_T_219 ? 6'h6 : 6'h0)
    | (_alu_T_220 ? 6'h7 : 6'h0) | {2'h0, _alu_T_221, 3'h0} | (_alu_T_222 ? 6'h9 : 6'h0)
    | (decodedInsts_0_lui ? 6'ha : 6'h0) | {1'h0, decodedInsts_0_andn, 4'h0}
    | (decodedInsts_0_orn ? 6'h11 : 6'h0) | (decodedInsts_0_xnor ? 6'h12 : 6'h0)
    | (decodedInsts_0_clz ? 6'h13 : 6'h0) | (decodedInsts_0_ctz ? 6'h14 : 6'h0)
    | (decodedInsts_0_cpop ? 6'h15 : 6'h0) | (decodedInsts_0_max ? 6'h16 : 6'h0)
    | (decodedInsts_0_maxu ? 6'h17 : 6'h0) | (decodedInsts_0_min ? 6'h18 : 6'h0)
    | (decodedInsts_0_minu ? 6'h19 : 6'h0) | (decodedInsts_0_sextb ? 6'h1a : 6'h0)
    | (decodedInsts_0_sexth ? 6'h1b : 6'h0) | (decodedInsts_0_rol ? 6'h1c : 6'h0)
    | (decodedInsts_0_ror ? 6'h1d : 6'h0) | (decodedInsts_0_orcb ? 6'h1e : 6'h0)
    | (decodedInsts_0_rev8 ? 6'h1f : 6'h0) | {decodedInsts_0_zexth, 5'h0}
    | (decodedInsts_0_rori ? 6'h1d : 6'h0);
  assign io_alu_1_valid = io_alu_1_valid_0;
  assign io_alu_1_bits_addr = io_inst_1_bits_inst[11:7];
  assign io_alu_1_bits_op =
    {5'h0, decodedInsts_1_sub} | {4'h0, _alu_T_508, 1'h0} | (_alu_T_509 ? 6'h3 : 6'h0)
    | {3'h0, _alu_T_510, 2'h0} | (_alu_T_511 ? 6'h5 : 6'h0) | (_alu_T_512 ? 6'h6 : 6'h0)
    | (_alu_T_513 ? 6'h7 : 6'h0) | {2'h0, _alu_T_514, 3'h0} | (_alu_T_515 ? 6'h9 : 6'h0)
    | (decodedInsts_1_lui ? 6'ha : 6'h0) | {1'h0, decodedInsts_1_andn, 4'h0}
    | (decodedInsts_1_orn ? 6'h11 : 6'h0) | (decodedInsts_1_xnor ? 6'h12 : 6'h0)
    | (decodedInsts_1_clz ? 6'h13 : 6'h0) | (decodedInsts_1_ctz ? 6'h14 : 6'h0)
    | (decodedInsts_1_cpop ? 6'h15 : 6'h0) | (decodedInsts_1_max ? 6'h16 : 6'h0)
    | (decodedInsts_1_maxu ? 6'h17 : 6'h0) | (decodedInsts_1_min ? 6'h18 : 6'h0)
    | (decodedInsts_1_minu ? 6'h19 : 6'h0) | (decodedInsts_1_sextb ? 6'h1a : 6'h0)
    | (decodedInsts_1_sexth ? 6'h1b : 6'h0) | (decodedInsts_1_rol ? 6'h1c : 6'h0)
    | (decodedInsts_1_ror ? 6'h1d : 6'h0) | (decodedInsts_1_orcb ? 6'h1e : 6'h0)
    | (decodedInsts_1_rev8 ? 6'h1f : 6'h0) | {decodedInsts_1_zexth, 5'h0}
    | (decodedInsts_1_rori ? 6'h1d : 6'h0);
  assign io_alu_2_valid = io_alu_2_valid_0;
  assign io_alu_2_bits_addr = io_inst_2_bits_inst[11:7];
  assign io_alu_2_bits_op =
    {5'h0, decodedInsts_2_sub} | {4'h0, _alu_T_801, 1'h0} | (_alu_T_802 ? 6'h3 : 6'h0)
    | {3'h0, _alu_T_803, 2'h0} | (_alu_T_804 ? 6'h5 : 6'h0) | (_alu_T_805 ? 6'h6 : 6'h0)
    | (_alu_T_806 ? 6'h7 : 6'h0) | {2'h0, _alu_T_807, 3'h0} | (_alu_T_808 ? 6'h9 : 6'h0)
    | (decodedInsts_2_lui ? 6'ha : 6'h0) | {1'h0, decodedInsts_2_andn, 4'h0}
    | (decodedInsts_2_orn ? 6'h11 : 6'h0) | (decodedInsts_2_xnor ? 6'h12 : 6'h0)
    | (decodedInsts_2_clz ? 6'h13 : 6'h0) | (decodedInsts_2_ctz ? 6'h14 : 6'h0)
    | (decodedInsts_2_cpop ? 6'h15 : 6'h0) | (decodedInsts_2_max ? 6'h16 : 6'h0)
    | (decodedInsts_2_maxu ? 6'h17 : 6'h0) | (decodedInsts_2_min ? 6'h18 : 6'h0)
    | (decodedInsts_2_minu ? 6'h19 : 6'h0) | (decodedInsts_2_sextb ? 6'h1a : 6'h0)
    | (decodedInsts_2_sexth ? 6'h1b : 6'h0) | (decodedInsts_2_rol ? 6'h1c : 6'h0)
    | (decodedInsts_2_ror ? 6'h1d : 6'h0) | (decodedInsts_2_orcb ? 6'h1e : 6'h0)
    | (decodedInsts_2_rev8 ? 6'h1f : 6'h0) | {decodedInsts_2_zexth, 5'h0}
    | (decodedInsts_2_rori ? 6'h1d : 6'h0);
  assign io_alu_3_valid = io_alu_3_valid_0;
  assign io_alu_3_bits_addr = io_inst_3_bits_inst[11:7];
  assign io_alu_3_bits_op =
    {5'h0, decodedInsts_3_sub} | {4'h0, _alu_T_1094, 1'h0} | (_alu_T_1095 ? 6'h3 : 6'h0)
    | {3'h0, _alu_T_1096, 2'h0} | (_alu_T_1097 ? 6'h5 : 6'h0)
    | (_alu_T_1098 ? 6'h6 : 6'h0) | (_alu_T_1099 ? 6'h7 : 6'h0)
    | {2'h0, _alu_T_1100, 3'h0} | (_alu_T_1101 ? 6'h9 : 6'h0)
    | (decodedInsts_3_lui ? 6'ha : 6'h0) | {1'h0, decodedInsts_3_andn, 4'h0}
    | (decodedInsts_3_orn ? 6'h11 : 6'h0) | (decodedInsts_3_xnor ? 6'h12 : 6'h0)
    | (decodedInsts_3_clz ? 6'h13 : 6'h0) | (decodedInsts_3_ctz ? 6'h14 : 6'h0)
    | (decodedInsts_3_cpop ? 6'h15 : 6'h0) | (decodedInsts_3_max ? 6'h16 : 6'h0)
    | (decodedInsts_3_maxu ? 6'h17 : 6'h0) | (decodedInsts_3_min ? 6'h18 : 6'h0)
    | (decodedInsts_3_minu ? 6'h19 : 6'h0) | (decodedInsts_3_sextb ? 6'h1a : 6'h0)
    | (decodedInsts_3_sexth ? 6'h1b : 6'h0) | (decodedInsts_3_rol ? 6'h1c : 6'h0)
    | (decodedInsts_3_ror ? 6'h1d : 6'h0) | (decodedInsts_3_orcb ? 6'h1e : 6'h0)
    | (decodedInsts_3_rev8 ? 6'h1f : 6'h0) | {decodedInsts_3_zexth, 5'h0}
    | (decodedInsts_3_rori ? 6'h1d : 6'h0);
  assign io_bru_0_valid = io_bru_0_valid_0;
  assign io_bru_0_bits_fwd = io_inst_0_bits_brchFwd;
  assign io_bru_0_bits_op = _bru_T_67;
  assign io_bru_0_bits_pc = io_inst_0_bits_addr;
  assign io_bru_0_bits_target = _bru_target_T_2;
  assign io_bru_0_bits_link = io_inst_0_bits_inst[11:7];
  assign io_bru_1_valid = io_bru_1_valid_0;
  assign io_bru_1_bits_fwd = io_inst_1_bits_brchFwd;
  assign io_bru_1_bits_op = _bru_T_163;
  assign io_bru_1_bits_pc = io_inst_1_bits_addr;
  assign io_bru_1_bits_target = _bru_target_T_5;
  assign io_bru_1_bits_link = io_inst_1_bits_inst[11:7];
  assign io_bru_2_valid = io_bru_2_valid_0;
  assign io_bru_2_bits_fwd = io_inst_2_bits_brchFwd;
  assign io_bru_2_bits_op = _bru_T_259;
  assign io_bru_2_bits_pc = io_inst_2_bits_addr;
  assign io_bru_2_bits_target = _bru_target_T_8;
  assign io_bru_2_bits_link = io_inst_2_bits_inst[11:7];
  assign io_bru_3_valid = io_bru_3_valid_0;
  assign io_bru_3_bits_fwd = io_inst_3_bits_brchFwd;
  assign io_bru_3_bits_op = _bru_T_355;
  assign io_bru_3_bits_pc = io_inst_3_bits_addr;
  assign io_bru_3_bits_target = _bru_target_T_11;
  assign io_bru_3_bits_link = io_inst_3_bits_inst[11:7];
  assign io_csr_valid = io_csr_valid_0;
  assign io_csr_bits_addr = io_inst_0_bits_inst[11:7];
  assign io_csr_bits_index = io_inst_0_bits_inst[31:20];
  assign io_csr_bits_rs1 = io_inst_0_bits_inst[19:15];
  assign io_csr_bits_op = _csr_T_17;
  assign io_lsu_0_valid = io_lsu_0_valid_0;
  assign io_lsu_0_bits_store = io_inst_0_bits_inst[5];
  assign io_lsu_0_bits_addr = io_inst_0_bits_inst[11:7];
  assign io_lsu_0_bits_op =
    {4'h0, decodedInsts_0_lh} | {3'h0, decodedInsts_0_lw, 1'h0}
    | (decodedInsts_0_lbu ? 5'h3 : 5'h0) | {2'h0, decodedInsts_0_lhu, 2'h0}
    | (decodedInsts_0_sb ? 5'h5 : 5'h0) | (decodedInsts_0_sh ? 5'h6 : 5'h0)
    | (decodedInsts_0_sw ? 5'h7 : 5'h0) | (decodedInsts_0_wfi ? 5'hb : 5'h0)
    | (decodedInsts_0_fencei ? 5'hb : 5'h0)
    | (_lsu_T_159 ? {4'h6, io_inst_0_bits_inst[14:12] == 3'h1} : 5'h0)
    | (_lsu_T_160 ? 5'he : 5'h0) | (_lsu_T_161 ? 5'h11 : 5'h0)
    | (_lsu_T_162 ? 5'hf : 5'h0) | {_lsu_T_163, 4'h0} | (_lsu_T_164 ? 5'h12 : 5'h0)
    | (_lsu_T_165 ? 5'h15 : 5'h0) | (_lsu_T_166 ? 5'h13 : 5'h0)
    | (_lsu_T_167 ? 5'h14 : 5'h0) | (lsu_isVmeLoad ? 5'h16 : 5'h0)
    | (lsu_isVmeStore ? 5'h17 : 5'h0);
  assign io_lsu_0_bits_pc = io_inst_0_bits_addr;
  assign io_lsu_0_bits_elemWidth = io_inst_0_bits_inst[14:12];
  assign io_lsu_0_bits_nfields = io_inst_0_bits_inst[31:29];
  assign io_lsu_0_bits_bit24To20 = io_inst_0_bits_inst[24:20];
  assign io_lsu_0_bits_vm = io_inst_0_bits_inst[25];
  assign io_lsu_1_valid = io_lsu_1_valid_0;
  assign io_lsu_1_bits_store = io_inst_1_bits_inst[5];
  assign io_lsu_1_bits_addr = io_inst_1_bits_inst[11:7];
  assign io_lsu_1_bits_op =
    {4'h0, decodedInsts_1_lh} | {3'h0, decodedInsts_1_lw, 1'h0}
    | (decodedInsts_1_lbu ? 5'h3 : 5'h0) | {2'h0, decodedInsts_1_lhu, 2'h0}
    | (decodedInsts_1_sb ? 5'h5 : 5'h0) | (decodedInsts_1_sh ? 5'h6 : 5'h0)
    | (decodedInsts_1_sw ? 5'h7 : 5'h0) | (_lsu_T_356 ? 5'he : 5'h0)
    | (_lsu_T_357 ? 5'h11 : 5'h0) | (_lsu_T_358 ? 5'hf : 5'h0) | {_lsu_T_359, 4'h0}
    | (_lsu_T_360 ? 5'h12 : 5'h0) | (_lsu_T_361 ? 5'h15 : 5'h0)
    | (_lsu_T_362 ? 5'h13 : 5'h0) | (_lsu_T_363 ? 5'h14 : 5'h0)
    | (lsu_isVmeLoad_1 ? 5'h16 : 5'h0) | (lsu_isVmeStore_1 ? 5'h17 : 5'h0);
  assign io_lsu_1_bits_pc = io_inst_1_bits_addr;
  assign io_lsu_1_bits_elemWidth = io_inst_1_bits_inst[14:12];
  assign io_lsu_1_bits_nfields = io_inst_1_bits_inst[31:29];
  assign io_lsu_1_bits_bit24To20 = io_inst_1_bits_inst[24:20];
  assign io_lsu_1_bits_vm = io_inst_1_bits_inst[25];
  assign io_lsu_1_bits_vstartCleared = decodedInsts_d_rvv_ret_valid;
  assign io_lsu_2_valid = io_lsu_2_valid_0;
  assign io_lsu_2_bits_store = io_inst_2_bits_inst[5];
  assign io_lsu_2_bits_addr = io_inst_2_bits_inst[11:7];
  assign io_lsu_2_bits_op =
    {4'h0, decodedInsts_2_lh} | {3'h0, decodedInsts_2_lw, 1'h0}
    | (decodedInsts_2_lbu ? 5'h3 : 5'h0) | {2'h0, decodedInsts_2_lhu, 2'h0}
    | (decodedInsts_2_sb ? 5'h5 : 5'h0) | (decodedInsts_2_sh ? 5'h6 : 5'h0)
    | (decodedInsts_2_sw ? 5'h7 : 5'h0) | (_lsu_T_552 ? 5'he : 5'h0)
    | (_lsu_T_553 ? 5'h11 : 5'h0) | (_lsu_T_554 ? 5'hf : 5'h0) | {_lsu_T_555, 4'h0}
    | (_lsu_T_556 ? 5'h12 : 5'h0) | (_lsu_T_557 ? 5'h15 : 5'h0)
    | (_lsu_T_558 ? 5'h13 : 5'h0) | (_lsu_T_559 ? 5'h14 : 5'h0)
    | (lsu_isVmeLoad_2 ? 5'h16 : 5'h0) | (lsu_isVmeStore_2 ? 5'h17 : 5'h0);
  assign io_lsu_2_bits_pc = io_inst_2_bits_addr;
  assign io_lsu_2_bits_elemWidth = io_inst_2_bits_inst[14:12];
  assign io_lsu_2_bits_nfields = io_inst_2_bits_inst[31:29];
  assign io_lsu_2_bits_bit24To20 = io_inst_2_bits_inst[24:20];
  assign io_lsu_2_bits_vm = io_inst_2_bits_inst[25];
  assign io_lsu_2_bits_vstartCleared = rvvVstartCleared_2;
  assign io_lsu_3_valid = io_lsu_3_valid_0;
  assign io_lsu_3_bits_store = io_inst_3_bits_inst[5];
  assign io_lsu_3_bits_addr = io_inst_3_bits_inst[11:7];
  assign io_lsu_3_bits_op =
    {4'h0, decodedInsts_3_lh} | {3'h0, decodedInsts_3_lw, 1'h0}
    | (decodedInsts_3_lbu ? 5'h3 : 5'h0) | {2'h0, decodedInsts_3_lhu, 2'h0}
    | (decodedInsts_3_sb ? 5'h5 : 5'h0) | (decodedInsts_3_sh ? 5'h6 : 5'h0)
    | (decodedInsts_3_sw ? 5'h7 : 5'h0) | (_lsu_T_748 ? 5'he : 5'h0)
    | (_lsu_T_749 ? 5'h11 : 5'h0) | (_lsu_T_750 ? 5'hf : 5'h0) | {_lsu_T_751, 4'h0}
    | (_lsu_T_752 ? 5'h12 : 5'h0) | (_lsu_T_753 ? 5'h15 : 5'h0)
    | (_lsu_T_754 ? 5'h13 : 5'h0) | (_lsu_T_755 ? 5'h14 : 5'h0)
    | (lsu_isVmeLoad_3 ? 5'h16 : 5'h0) | (lsu_isVmeStore_3 ? 5'h17 : 5'h0);
  assign io_lsu_3_bits_pc = io_inst_3_bits_addr;
  assign io_lsu_3_bits_elemWidth = io_inst_3_bits_inst[14:12];
  assign io_lsu_3_bits_nfields = io_inst_3_bits_inst[31:29];
  assign io_lsu_3_bits_bit24To20 = io_inst_3_bits_inst[24:20];
  assign io_lsu_3_bits_vm = io_inst_3_bits_inst[25];
  assign io_lsu_3_bits_vstartCleared = rvvVstartCleared_3;
  assign io_mlu_0_valid = io_mlu_0_valid_0;
  assign io_mlu_0_bits_addr = io_inst_0_bits_inst[11:7];
  assign io_mlu_0_bits_op =
    {2'h0, decodedInsts_0_mulh} | {1'h0, decodedInsts_0_mulhsu, 1'h0}
    | (decodedInsts_0_mulhu ? 3'h3 : 3'h0);
  assign io_mlu_1_valid = io_mlu_1_valid_0;
  assign io_mlu_1_bits_addr = io_inst_1_bits_inst[11:7];
  assign io_mlu_1_bits_op =
    {2'h0, decodedInsts_1_mulh} | {1'h0, decodedInsts_1_mulhsu, 1'h0}
    | (decodedInsts_1_mulhu ? 3'h3 : 3'h0);
  assign io_mlu_2_valid = io_mlu_2_valid_0;
  assign io_mlu_2_bits_addr = io_inst_2_bits_inst[11:7];
  assign io_mlu_2_bits_op =
    {2'h0, decodedInsts_2_mulh} | {1'h0, decodedInsts_2_mulhsu, 1'h0}
    | (decodedInsts_2_mulhu ? 3'h3 : 3'h0);
  assign io_mlu_3_valid = io_mlu_3_valid_0;
  assign io_mlu_3_bits_addr = io_inst_3_bits_inst[11:7];
  assign io_mlu_3_bits_op =
    {2'h0, decodedInsts_3_mulh} | {1'h0, decodedInsts_3_mulhsu, 1'h0}
    | (decodedInsts_3_mulhu ? 3'h3 : 3'h0);
  assign io_dvu_0_valid = io_dvu_0_valid_0;
  assign io_dvu_0_bits_addr = io_inst_0_bits_inst[11:7];
  assign io_dvu_0_bits_op =
    {2'h0, decodedInsts_0_divu} | {1'h0, decodedInsts_0_rem, 1'h0}
    | (decodedInsts_0_remu ? 3'h3 : 3'h0);
  assign io_rvv_0_valid = io_rvv_0_valid_0;
  assign io_rvv_0_bits_pc = io_inst_0_bits_addr;
  assign io_rvv_0_bits_opcode = decodedInsts_d_rvv_ret_bits_opcode;
  assign io_rvv_0_bits_bits = io_inst_0_bits_inst[31:7];
  assign io_rvv_1_valid = io_rvv_1_valid_0;
  assign io_rvv_1_bits_pc = io_inst_1_bits_addr;
  assign io_rvv_1_bits_opcode = decodedInsts_d_rvv_ret_1_bits_opcode;
  assign io_rvv_1_bits_bits = io_inst_1_bits_inst[31:7];
  assign io_rvv_2_valid = io_rvv_2_valid_0;
  assign io_rvv_2_bits_pc = io_inst_2_bits_addr;
  assign io_rvv_2_bits_opcode = decodedInsts_d_rvv_ret_2_bits_opcode;
  assign io_rvv_2_bits_bits = io_inst_2_bits_inst[31:7];
  assign io_rvv_3_valid = io_rvv_3_valid_0;
  assign io_rvv_3_bits_pc = io_inst_3_bits_addr;
  assign io_rvv_3_bits_opcode = decodedInsts_d_rvv_ret_3_bits_opcode;
  assign io_rvv_3_bits_bits = io_inst_3_bits_inst[31:7];
  assign io_vmeDiscard =
    _io_vmeFpDirty_T & decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
    & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
    & io_inst_0_bits_inst[14:12] == 3'h6 & io_inst_0_bits_inst[24:20] == 5'h1c
    & ~(|(io_inst_0_bits_inst[19:15])) & ~(|(io_inst_0_bits_inst[11:7]))
    | _io_vmeFpDirty_T_18 & decodedInsts_d_rvv_ret_1_valid & _io_vmeFpDirty_T_19
    & io_inst_1_bits_inst[31:26] == 6'h10 & io_inst_1_bits_inst[25]
    & io_inst_1_bits_inst[14:12] == 3'h6 & io_inst_1_bits_inst[24:20] == 5'h1c
    & ~(|(io_inst_1_bits_inst[19:15])) & ~(|(io_inst_1_bits_inst[11:7]))
    | _io_vmeFpDirty_T_36 & decodedInsts_d_rvv_ret_2_valid & _io_vmeFpDirty_T_37
    & io_inst_2_bits_inst[31:26] == 6'h10 & io_inst_2_bits_inst[25]
    & io_inst_2_bits_inst[14:12] == 3'h6 & io_inst_2_bits_inst[24:20] == 5'h1c
    & ~(|(io_inst_2_bits_inst[19:15])) & ~(|(io_inst_2_bits_inst[11:7]))
    | _io_vmeFpDirty_T_54 & decodedInsts_d_rvv_ret_3_valid & _io_vmeFpDirty_T_55
    & io_inst_3_bits_inst[31:26] == 6'h10 & io_inst_3_bits_inst[25]
    & io_inst_3_bits_inst[14:12] == 3'h6 & io_inst_3_bits_inst[24:20] == 5'h1c
    & ~(|(io_inst_3_bits_inst[19:15])) & ~(|(io_inst_3_bits_inst[11:7]));
  assign io_vmeMsDirty =
    _io_vmeFpDirty_T & decodedInsts_d_rvv_ret_valid
    & ((|{_io_vmeVsDirty_T_44, _io_vmeVsDirty_T_56}) & io_inst_0_bits_inst[28:25] == 4'h9
       & (&(io_inst_0_bits_inst[14:12])) & ~(|(io_inst_0_bits_inst[11:7]))
       & _io_vmeVsDirty_T_56 | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[31:26] == 6'h3c
       & io_inst_0_bits_inst[25]
       & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
       | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
       & io_inst_0_bits_inst[31:26] == 6'h10 & io_inst_0_bits_inst[25]
       & io_inst_0_bits_inst[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst[19:15]))
       | _io_vmeFpDirty_T_1 & io_inst_0_bits_inst[14:12] == 3'h6
       & io_inst_0_bits_inst[31:26] == 6'h17 & io_inst_0_bits_inst[25]
       & ~(|(io_inst_0_bits_inst[11:7]))) | _io_vmeFpDirty_T_18
    & decodedInsts_d_rvv_ret_1_valid
    & ((|{_io_vmeVsDirty_T_234, _io_vmeVsDirty_T_246})
       & io_inst_1_bits_inst[28:25] == 4'h9 & (&(io_inst_1_bits_inst[14:12]))
       & ~(|(io_inst_1_bits_inst[11:7])) & _io_vmeVsDirty_T_246 | _io_vmeFpDirty_T_19
       & io_inst_1_bits_inst[31:26] == 6'h3c & io_inst_1_bits_inst[25]
       & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1)
       | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
       & io_inst_1_bits_inst[31:26] == 6'h10 & io_inst_1_bits_inst[25]
       & io_inst_1_bits_inst[24:20] == 5'h1e & ~(|(io_inst_1_bits_inst[19:15]))
       | _io_vmeFpDirty_T_19 & io_inst_1_bits_inst[14:12] == 3'h6
       & io_inst_1_bits_inst[31:26] == 6'h17 & io_inst_1_bits_inst[25]
       & ~(|(io_inst_1_bits_inst[11:7]))) | _io_vmeFpDirty_T_36
    & decodedInsts_d_rvv_ret_2_valid
    & ((|{_io_vmeVsDirty_T_424, _io_vmeVsDirty_T_436})
       & io_inst_2_bits_inst[28:25] == 4'h9 & (&(io_inst_2_bits_inst[14:12]))
       & ~(|(io_inst_2_bits_inst[11:7])) & _io_vmeVsDirty_T_436 | _io_vmeFpDirty_T_37
       & io_inst_2_bits_inst[31:26] == 6'h3c & io_inst_2_bits_inst[25]
       & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1)
       | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
       & io_inst_2_bits_inst[31:26] == 6'h10 & io_inst_2_bits_inst[25]
       & io_inst_2_bits_inst[24:20] == 5'h1e & ~(|(io_inst_2_bits_inst[19:15]))
       | _io_vmeFpDirty_T_37 & io_inst_2_bits_inst[14:12] == 3'h6
       & io_inst_2_bits_inst[31:26] == 6'h17 & io_inst_2_bits_inst[25]
       & ~(|(io_inst_2_bits_inst[11:7]))) | _io_vmeFpDirty_T_54
    & decodedInsts_d_rvv_ret_3_valid
    & ((|{_io_vmeVsDirty_T_614, _io_vmeVsDirty_T_626})
       & io_inst_3_bits_inst[28:25] == 4'h9 & (&(io_inst_3_bits_inst[14:12]))
       & ~(|(io_inst_3_bits_inst[11:7])) & _io_vmeVsDirty_T_626 | _io_vmeFpDirty_T_55
       & io_inst_3_bits_inst[31:26] == 6'h3c & io_inst_3_bits_inst[25]
       & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1)
       | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
       & io_inst_3_bits_inst[31:26] == 6'h10 & io_inst_3_bits_inst[25]
       & io_inst_3_bits_inst[24:20] == 5'h1e & ~(|(io_inst_3_bits_inst[19:15]))
       | _io_vmeFpDirty_T_55 & io_inst_3_bits_inst[14:12] == 3'h6
       & io_inst_3_bits_inst[31:26] == 6'h17 & io_inst_3_bits_inst[25]
       & ~(|(io_inst_3_bits_inst[11:7])));
  assign io_vmeVsDirty = _GEN_58 | _GEN_59;
  assign io_vmeFpDirty =
    _io_vmeFpDirty_T & decodedInsts_d_rvv_ret_valid & _io_vmeFpDirty_T_1
    & io_inst_0_bits_inst[31:26] == 6'h3c & io_inst_0_bits_inst[25]
    & (~(|(io_inst_0_bits_inst[14:12])) | io_inst_0_bits_inst[14:12] == 3'h1)
    & io_inst_0_bits_inst[14:12] == 3'h1 | _io_vmeFpDirty_T_18
    & decodedInsts_d_rvv_ret_1_valid & _io_vmeFpDirty_T_19
    & io_inst_1_bits_inst[31:26] == 6'h3c & io_inst_1_bits_inst[25]
    & (~(|(io_inst_1_bits_inst[14:12])) | io_inst_1_bits_inst[14:12] == 3'h1)
    & io_inst_1_bits_inst[14:12] == 3'h1 | _io_vmeFpDirty_T_36
    & decodedInsts_d_rvv_ret_2_valid & _io_vmeFpDirty_T_37
    & io_inst_2_bits_inst[31:26] == 6'h3c & io_inst_2_bits_inst[25]
    & (~(|(io_inst_2_bits_inst[14:12])) | io_inst_2_bits_inst[14:12] == 3'h1)
    & io_inst_2_bits_inst[14:12] == 3'h1 | _io_vmeFpDirty_T_54
    & decodedInsts_d_rvv_ret_3_valid & _io_vmeFpDirty_T_55
    & io_inst_3_bits_inst[31:26] == 6'h3c & io_inst_3_bits_inst[25]
    & (~(|(io_inst_3_bits_inst[14:12])) | io_inst_3_bits_inst[14:12] == 3'h1)
    & io_inst_3_bits_inst[14:12] == 3'h1;
  assign io_float_valid = io_float_valid_0;
  assign io_float_bits_opcode = decodedInsts_float_bits_opcode;
  assign io_float_bits_funct5 = io_inst_0_bits_inst[31:27];
  assign io_float_bits_src_fmt =
    decodedInsts_float_fcvt_bf16_s ? 3'h0 : {decodedInsts_float_fcvt_s_bf16, 2'h0};
  assign io_float_bits_dst_fmt = {decodedInsts_float_fcvt_bf16_s, 2'h0};
  assign io_float_bits_rs3 = io_inst_0_bits_inst[31:27];
  assign io_float_bits_rs2 = io_inst_0_bits_inst[24:20];
  assign io_float_bits_rs1 = io_inst_0_bits_inst[19:15];
  assign io_float_bits_rm = io_inst_0_bits_inst[14:12];
  assign io_float_bits_inst = io_inst_0_bits_inst;
  assign io_float_bits_pc = io_inst_0_bits_addr;
  assign io_float_bits_scalar_rd = decodedInsts_float_scalar_rd;
  assign io_float_bits_scalar_rs1 = decodedInsts_float_scalar_rs1;
  assign io_float_bits_float_rs1 = decodedInsts_float_float_rs1;
  assign io_float_bits_rd = io_inst_0_bits_inst[11:7];
  assign io_float_bits_uses_rs3 = |_decodedInsts_float_uses_rs3_T_4;
  assign io_float_bits_uses_rs2 = decodedInsts_float_uses_rs2;
  assign io_fbusPortAddr = io_inst_0_bits_inst[24:20];
  assign io_branch_0 = isBranch_0;
  assign io_branch_1 = isBranch_1;
  assign io_branch_2 = isBranch_2;
  assign io_branch_3 =
    _io_rs2Read_3_valid_T_1 | decodedInsts_3_blt | decodedInsts_3_bge
    | decodedInsts_3_bltu | decodedInsts_3_bgeu;
  assign io_jump_0 =
    (_bru_defaultSel_T | decodedInsts_0_ebreak | decodedInsts_0_ecall
     | decodedInsts_0_mpause | decodedInsts_0_mret) & ~decodedInsts_0_ecall
    & ~decodedInsts_0_mret;
  assign io_jump_1 = isJump_1;
  assign io_jump_2 = isJump_2;
  assign io_jump_3 = decodedInsts_3_jal | decodedInsts_3_jalr;
endmodule
