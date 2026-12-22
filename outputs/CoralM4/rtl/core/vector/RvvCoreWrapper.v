// 在独立信号与 RVV 内部打包结构之间转换。按通道编号查看同一条指令。
// 原始实现  hdl/chisel/src/coralnpu/rvv/RvvCore.scala
// 直接子实例  RvvCore_AE56B ×1
// CoralNPU M4 | RvvCoreWrapper | SV → Verilog
module RvvCoreWrapper (
	clk,
	rstn,
	vstart,
	vstart_valid,
	vxrm,
	vxsat,
	frm,
	flush,
	lsu_vl_update_valid,
	lsu_vl_update_data,
	inst_0_valid,
	inst_0_bits_pc,
	inst_0_bits_opcode,
	inst_0_bits_bits,
	inst_0_bits_rob_tag,
	inst_1_valid,
	inst_1_bits_pc,
	inst_1_bits_opcode,
	inst_1_bits_bits,
	inst_1_bits_rob_tag,
	inst_2_valid,
	inst_2_bits_pc,
	inst_2_bits_opcode,
	inst_2_bits_bits,
	inst_2_bits_rob_tag,
	inst_3_valid,
	inst_3_bits_pc,
	inst_3_bits_opcode,
	inst_3_bits_bits,
	inst_3_bits_rob_tag,
	rs_0_valid,
	rs_0_data,
	rs_1_valid,
	rs_1_data,
	rs_2_valid,
	rs_2_data,
	rs_3_valid,
	rs_3_data,
	rs_4_valid,
	rs_4_data,
	rs_5_valid,
	rs_5_data,
	rs_6_valid,
	rs_6_data,
	rs_7_valid,
	rs_7_data,
	frs_0,
	frs_1,
	frs_2,
	frs_3,
	inst_0_ready,
	inst_1_ready,
	inst_2_ready,
	inst_3_ready,
	rd_0_valid,
	rd_0_bits_addr,
	rd_0_bits_data,
	rd_1_valid,
	rd_1_bits_addr,
	rd_1_bits_data,
	rd_2_valid,
	rd_2_bits_addr,
	rd_2_bits_data,
	rd_3_valid,
	rd_3_bits_addr,
	rd_3_bits_data,
	async_rd_valid,
	async_rd_bits_addr,
	async_rd_bits_data,
	async_rd_ready,
	async_frd_valid,
	async_frd_bits_addr,
	async_frd_bits_data,
	async_frd_ready,
	rvv2lsu_0_valid,
	rvv2lsu_0_bits_idx_valid,
	rvv2lsu_0_bits_idx_bits_addr,
	rvv2lsu_0_bits_idx_bits_data,
	rvv2lsu_0_bits_vregfile_valid,
	rvv2lsu_0_bits_vregfile_bits_addr,
	rvv2lsu_0_bits_vregfile_bits_data,
	rvv2lsu_0_bits_mask_valid,
	rvv2lsu_0_bits_mask_bits,
	rvv2lsu_0_ready,
	rvv2lsu_1_valid,
	rvv2lsu_1_bits_idx_valid,
	rvv2lsu_1_bits_idx_bits_addr,
	rvv2lsu_1_bits_idx_bits_data,
	rvv2lsu_1_bits_vregfile_valid,
	rvv2lsu_1_bits_vregfile_bits_addr,
	rvv2lsu_1_bits_vregfile_bits_data,
	rvv2lsu_1_bits_mask_valid,
	rvv2lsu_1_bits_mask_bits,
	rvv2lsu_1_ready,
	lsu2rvv_0_valid,
	lsu2rvv_0_bits_addr,
	lsu2rvv_0_bits_data,
	lsu2rvv_0_bits_last,
	lsu2rvv_0_bits_ff_tail_index,
	lsu2rvv_0_ready,
	lsu2rvv_1_valid,
	lsu2rvv_1_bits_addr,
	lsu2rvv_1_bits_data,
	lsu2rvv_1_bits_last,
	lsu2rvv_1_bits_ff_tail_index,
	lsu2rvv_1_ready,
	vme2lsu_valid,
	vme2lsu_bits_data,
	vme2lsu_ready,
	lsu2vme_valid,
	lsu2vme_bits_data,
	lsu2vme_ready,
	vcsr_valid,
	vcsr_vstart,
	vcsr_xrm,
	vcsr_vxsat,
	vcsr_ready,
	configStateValid,
	configVl,
	configVstart,
	configMa,
	configTa,
	configXrm,
	configSew,
	configLmul,
	configLmulOrig,
	configVill,
	configAltfmt,
	configMtype,
	rvv_idle,
	queue_capacity,
	vmeMtypeWb_0_valid,
	vmeMtypeWb_0_bits_data,
	vmeMtypeWb_0_bits_rob_tag,
	vmeMtypeWb_1_valid,
	vmeMtypeWb_1_bits_data,
	vmeMtypeWb_1_bits_rob_tag,
	vmeMtypeWb_2_valid,
	vmeMtypeWb_2_bits_data,
	vmeMtypeWb_2_bits_rob_tag,
	vmeMtypeWb_3_valid,
	vmeMtypeWb_3_bits_data,
	vmeMtypeWb_3_bits_rob_tag,
	rd_rob2rt_o_0_valid,
	rd_rob2rt_o_0_w_valid,
	rd_rob2rt_o_0_w_index,
	rd_rob2rt_o_0_w_data,
	rd_rob2rt_o_0_w_type,
	rd_rob2rt_o_0_vd_type,
	rd_rob2rt_o_0_trap_flag,
	rd_rob2rt_o_0_vector_csr_vl,
	rd_rob2rt_o_0_vector_csr_vstart,
	rd_rob2rt_o_0_vector_csr_ma,
	rd_rob2rt_o_0_vector_csr_ta,
	rd_rob2rt_o_0_vector_csr_xrm,
	rd_rob2rt_o_0_vector_csr_sew,
	rd_rob2rt_o_0_vector_csr_lmul,
	rd_rob2rt_o_0_vector_csr_lmul_orig,
	rd_rob2rt_o_0_vector_csr_vill,
	rd_rob2rt_o_0_vector_csr_mtype,
	rd_rob2rt_o_0_vector_csr_mtwiden,
	rd_rob2rt_o_0_vector_csr_tm,
	rd_rob2rt_o_0_vector_csr_tk,
	rd_rob2rt_o_0_vector_csr_altfmt,
	rd_rob2rt_o_0_vxsaturate,
	rd_rob2rt_o_0_uop_pc,
	rd_rob2rt_o_0_last_uop_valid,
	rd_rob2rt_o_0_rob_tag,
	rd_rob2rt_o_1_valid,
	rd_rob2rt_o_1_w_valid,
	rd_rob2rt_o_1_w_index,
	rd_rob2rt_o_1_w_data,
	rd_rob2rt_o_1_w_type,
	rd_rob2rt_o_1_vd_type,
	rd_rob2rt_o_1_trap_flag,
	rd_rob2rt_o_1_vector_csr_vl,
	rd_rob2rt_o_1_vector_csr_vstart,
	rd_rob2rt_o_1_vector_csr_ma,
	rd_rob2rt_o_1_vector_csr_ta,
	rd_rob2rt_o_1_vector_csr_xrm,
	rd_rob2rt_o_1_vector_csr_sew,
	rd_rob2rt_o_1_vector_csr_lmul,
	rd_rob2rt_o_1_vector_csr_lmul_orig,
	rd_rob2rt_o_1_vector_csr_vill,
	rd_rob2rt_o_1_vector_csr_mtype,
	rd_rob2rt_o_1_vector_csr_mtwiden,
	rd_rob2rt_o_1_vector_csr_tm,
	rd_rob2rt_o_1_vector_csr_tk,
	rd_rob2rt_o_1_vector_csr_altfmt,
	rd_rob2rt_o_1_vxsaturate,
	rd_rob2rt_o_1_uop_pc,
	rd_rob2rt_o_1_last_uop_valid,
	rd_rob2rt_o_1_rob_tag,
	rd_rob2rt_o_2_valid,
	rd_rob2rt_o_2_w_valid,
	rd_rob2rt_o_2_w_index,
	rd_rob2rt_o_2_w_data,
	rd_rob2rt_o_2_w_type,
	rd_rob2rt_o_2_vd_type,
	rd_rob2rt_o_2_trap_flag,
	rd_rob2rt_o_2_vector_csr_vl,
	rd_rob2rt_o_2_vector_csr_vstart,
	rd_rob2rt_o_2_vector_csr_ma,
	rd_rob2rt_o_2_vector_csr_ta,
	rd_rob2rt_o_2_vector_csr_xrm,
	rd_rob2rt_o_2_vector_csr_sew,
	rd_rob2rt_o_2_vector_csr_lmul,
	rd_rob2rt_o_2_vector_csr_lmul_orig,
	rd_rob2rt_o_2_vector_csr_vill,
	rd_rob2rt_o_2_vector_csr_mtype,
	rd_rob2rt_o_2_vector_csr_mtwiden,
	rd_rob2rt_o_2_vector_csr_tm,
	rd_rob2rt_o_2_vector_csr_tk,
	rd_rob2rt_o_2_vector_csr_altfmt,
	rd_rob2rt_o_2_vxsaturate,
	rd_rob2rt_o_2_uop_pc,
	rd_rob2rt_o_2_last_uop_valid,
	rd_rob2rt_o_2_rob_tag,
	rd_rob2rt_o_3_valid,
	rd_rob2rt_o_3_w_valid,
	rd_rob2rt_o_3_w_index,
	rd_rob2rt_o_3_w_data,
	rd_rob2rt_o_3_w_type,
	rd_rob2rt_o_3_vd_type,
	rd_rob2rt_o_3_trap_flag,
	rd_rob2rt_o_3_vector_csr_vl,
	rd_rob2rt_o_3_vector_csr_vstart,
	rd_rob2rt_o_3_vector_csr_ma,
	rd_rob2rt_o_3_vector_csr_ta,
	rd_rob2rt_o_3_vector_csr_xrm,
	rd_rob2rt_o_3_vector_csr_sew,
	rd_rob2rt_o_3_vector_csr_lmul,
	rd_rob2rt_o_3_vector_csr_lmul_orig,
	rd_rob2rt_o_3_vector_csr_vill,
	rd_rob2rt_o_3_vector_csr_mtype,
	rd_rob2rt_o_3_vector_csr_mtwiden,
	rd_rob2rt_o_3_vector_csr_tm,
	rd_rob2rt_o_3_vector_csr_tk,
	rd_rob2rt_o_3_vector_csr_altfmt,
	rd_rob2rt_o_3_vxsaturate,
	rd_rob2rt_o_3_uop_pc,
	rd_rob2rt_o_3_last_uop_valid,
	rd_rob2rt_o_3_rob_tag,
	rd_rob2rt_o_4_valid,
	rd_rob2rt_o_4_w_valid,
	rd_rob2rt_o_4_w_index,
	rd_rob2rt_o_4_w_data,
	rd_rob2rt_o_4_w_type,
	rd_rob2rt_o_4_vd_type,
	rd_rob2rt_o_4_trap_flag,
	rd_rob2rt_o_4_vector_csr_vl,
	rd_rob2rt_o_4_vector_csr_vstart,
	rd_rob2rt_o_4_vector_csr_ma,
	rd_rob2rt_o_4_vector_csr_ta,
	rd_rob2rt_o_4_vector_csr_xrm,
	rd_rob2rt_o_4_vector_csr_sew,
	rd_rob2rt_o_4_vector_csr_lmul,
	rd_rob2rt_o_4_vector_csr_lmul_orig,
	rd_rob2rt_o_4_vector_csr_vill,
	rd_rob2rt_o_4_vector_csr_mtype,
	rd_rob2rt_o_4_vector_csr_mtwiden,
	rd_rob2rt_o_4_vector_csr_tm,
	rd_rob2rt_o_4_vector_csr_tk,
	rd_rob2rt_o_4_vector_csr_altfmt,
	rd_rob2rt_o_4_vxsaturate,
	rd_rob2rt_o_4_uop_pc,
	rd_rob2rt_o_4_last_uop_valid,
	rd_rob2rt_o_4_rob_tag,
	rd_rob2rt_o_5_valid,
	rd_rob2rt_o_5_w_valid,
	rd_rob2rt_o_5_w_index,
	rd_rob2rt_o_5_w_data,
	rd_rob2rt_o_5_w_type,
	rd_rob2rt_o_5_vd_type,
	rd_rob2rt_o_5_trap_flag,
	rd_rob2rt_o_5_vector_csr_vl,
	rd_rob2rt_o_5_vector_csr_vstart,
	rd_rob2rt_o_5_vector_csr_ma,
	rd_rob2rt_o_5_vector_csr_ta,
	rd_rob2rt_o_5_vector_csr_xrm,
	rd_rob2rt_o_5_vector_csr_sew,
	rd_rob2rt_o_5_vector_csr_lmul,
	rd_rob2rt_o_5_vector_csr_lmul_orig,
	rd_rob2rt_o_5_vector_csr_vill,
	rd_rob2rt_o_5_vector_csr_mtype,
	rd_rob2rt_o_5_vector_csr_mtwiden,
	rd_rob2rt_o_5_vector_csr_tm,
	rd_rob2rt_o_5_vector_csr_tk,
	rd_rob2rt_o_5_vector_csr_altfmt,
	rd_rob2rt_o_5_vxsaturate,
	rd_rob2rt_o_5_uop_pc,
	rd_rob2rt_o_5_last_uop_valid,
	rd_rob2rt_o_5_rob_tag,
	trap_valid,
	trap_bits_pc,
	trap_bits_opcode,
	trap_bits_bits,
	trap_bits_rob_tag,
	wr_vxsat_valid_o,
	wr_vxsat_o,
	wr_fflags_valid_o,
	wr_fflags_o,
	vmeRt_valid,
	vmeRt_rob_tag,
	vmeRt_is_store,
	vmeRt_mask,
	vmeRt_idx,
	vmeRt_data_0,
	vmeRt_data_1,
	vmeRt_data_2,
	vmeRt_data_3,
	vmeRt_pc
);
	input clk;
	input rstn;
	input wire [6:0] vstart;
	input wire vstart_valid;
	input wire [1:0] vxrm;
	input wire vxsat;
	input wire [2:0] frm;
	input wire flush;
	input wire lsu_vl_update_valid;
	input wire [7:0] lsu_vl_update_data;
	input inst_0_valid;
	input [31:0] inst_0_bits_pc;
	input [1:0] inst_0_bits_opcode;
	input [24:0] inst_0_bits_bits;
	input [3:0] inst_0_bits_rob_tag;
	input inst_1_valid;
	input [31:0] inst_1_bits_pc;
	input [1:0] inst_1_bits_opcode;
	input [24:0] inst_1_bits_bits;
	input [3:0] inst_1_bits_rob_tag;
	input inst_2_valid;
	input [31:0] inst_2_bits_pc;
	input [1:0] inst_2_bits_opcode;
	input [24:0] inst_2_bits_bits;
	input [3:0] inst_2_bits_rob_tag;
	input inst_3_valid;
	input [31:0] inst_3_bits_pc;
	input [1:0] inst_3_bits_opcode;
	input [24:0] inst_3_bits_bits;
	input [3:0] inst_3_bits_rob_tag;
	input rs_0_valid;
	input [31:0] rs_0_data;
	input rs_1_valid;
	input [31:0] rs_1_data;
	input rs_2_valid;
	input [31:0] rs_2_data;
	input rs_3_valid;
	input [31:0] rs_3_data;
	input rs_4_valid;
	input [31:0] rs_4_data;
	input rs_5_valid;
	input [31:0] rs_5_data;
	input rs_6_valid;
	input [31:0] rs_6_data;
	input rs_7_valid;
	input [31:0] rs_7_data;
	input [31:0] frs_0;
	input [31:0] frs_1;
	input [31:0] frs_2;
	input [31:0] frs_3;
	output wire inst_0_ready;
	output wire inst_1_ready;
	output wire inst_2_ready;
	output wire inst_3_ready;
	output wire rd_0_valid;
	output wire [4:0] rd_0_bits_addr;
	output wire [31:0] rd_0_bits_data;
	output wire rd_1_valid;
	output wire [4:0] rd_1_bits_addr;
	output wire [31:0] rd_1_bits_data;
	output wire rd_2_valid;
	output wire [4:0] rd_2_bits_addr;
	output wire [31:0] rd_2_bits_data;
	output wire rd_3_valid;
	output wire [4:0] rd_3_bits_addr;
	output wire [31:0] rd_3_bits_data;
	output wire async_rd_valid;
	output wire [4:0] async_rd_bits_addr;
	output wire [31:0] async_rd_bits_data;
	input async_rd_ready;
	output wire async_frd_valid;
	output wire [4:0] async_frd_bits_addr;
	output wire [31:0] async_frd_bits_data;
	input async_frd_ready;
	output wire rvv2lsu_0_valid;
	output wire rvv2lsu_0_bits_idx_valid;
	output wire [4:0] rvv2lsu_0_bits_idx_bits_addr;
	output wire [127:0] rvv2lsu_0_bits_idx_bits_data;
	output wire rvv2lsu_0_bits_vregfile_valid;
	output wire [4:0] rvv2lsu_0_bits_vregfile_bits_addr;
	output wire [127:0] rvv2lsu_0_bits_vregfile_bits_data;
	output wire rvv2lsu_0_bits_mask_valid;
	output wire [15:0] rvv2lsu_0_bits_mask_bits;
	input rvv2lsu_0_ready;
	output wire rvv2lsu_1_valid;
	output wire rvv2lsu_1_bits_idx_valid;
	output wire [4:0] rvv2lsu_1_bits_idx_bits_addr;
	output wire [127:0] rvv2lsu_1_bits_idx_bits_data;
	output wire rvv2lsu_1_bits_vregfile_valid;
	output wire [4:0] rvv2lsu_1_bits_vregfile_bits_addr;
	output wire [127:0] rvv2lsu_1_bits_vregfile_bits_data;
	output wire rvv2lsu_1_bits_mask_valid;
	output wire [15:0] rvv2lsu_1_bits_mask_bits;
	input rvv2lsu_1_ready;
	input lsu2rvv_0_valid;
	input [4:0] lsu2rvv_0_bits_addr;
	input [127:0] lsu2rvv_0_bits_data;
	input lsu2rvv_0_bits_last;
	input [4:0] lsu2rvv_0_bits_ff_tail_index;
	output wire lsu2rvv_0_ready;
	input lsu2rvv_1_valid;
	input [4:0] lsu2rvv_1_bits_addr;
	input [127:0] lsu2rvv_1_bits_data;
	input lsu2rvv_1_bits_last;
	input [4:0] lsu2rvv_1_bits_ff_tail_index;
	output wire lsu2rvv_1_ready;
	output wire vme2lsu_valid;
	output wire [127:0] vme2lsu_bits_data;
	input vme2lsu_ready;
	input lsu2vme_valid;
	input [127:0] lsu2vme_bits_data;
	output wire lsu2vme_ready;
	output wire vcsr_valid;
	output wire [6:0] vcsr_vstart;
	output wire [1:0] vcsr_xrm;
	output wire vcsr_vxsat;
	input vcsr_ready;
	output wire configStateValid;
	output wire [7:0] configVl;
	output wire [6:0] configVstart;
	output wire configMa;
	output wire configTa;
	output wire [1:0] configXrm;
	output wire [2:0] configSew;
	output wire [2:0] configLmul;
	output wire [2:0] configLmulOrig;
	output wire configVill;
	output wire configAltfmt;
	output wire [31:0] configMtype;
	output wire rvv_idle;
	output wire [3:0] queue_capacity;
	output wire vmeMtypeWb_0_valid;
	output wire [31:0] vmeMtypeWb_0_bits_data;
	output wire [3:0] vmeMtypeWb_0_bits_rob_tag;
	output wire vmeMtypeWb_1_valid;
	output wire [31:0] vmeMtypeWb_1_bits_data;
	output wire [3:0] vmeMtypeWb_1_bits_rob_tag;
	output wire vmeMtypeWb_2_valid;
	output wire [31:0] vmeMtypeWb_2_bits_data;
	output wire [3:0] vmeMtypeWb_2_bits_rob_tag;
	output wire vmeMtypeWb_3_valid;
	output wire [31:0] vmeMtypeWb_3_bits_data;
	output wire [3:0] vmeMtypeWb_3_bits_rob_tag;
	output wire rd_rob2rt_o_0_valid;
	output wire rd_rob2rt_o_0_w_valid;
	output wire [4:0] rd_rob2rt_o_0_w_index;
	output wire [127:0] rd_rob2rt_o_0_w_data;
	output wire [1:0] rd_rob2rt_o_0_w_type;
	output wire [31:0] rd_rob2rt_o_0_vd_type;
	output wire rd_rob2rt_o_0_trap_flag;
	output wire [7:0] rd_rob2rt_o_0_vector_csr_vl;
	output wire [6:0] rd_rob2rt_o_0_vector_csr_vstart;
	output wire rd_rob2rt_o_0_vector_csr_ma;
	output wire rd_rob2rt_o_0_vector_csr_ta;
	output wire [1:0] rd_rob2rt_o_0_vector_csr_xrm;
	output wire [2:0] rd_rob2rt_o_0_vector_csr_sew;
	output wire [2:0] rd_rob2rt_o_0_vector_csr_lmul;
	output wire [2:0] rd_rob2rt_o_0_vector_csr_lmul_orig;
	output wire rd_rob2rt_o_0_vector_csr_vill;
	output wire [31:0] rd_rob2rt_o_0_vector_csr_mtype;
	output wire [1:0] rd_rob2rt_o_0_vector_csr_mtwiden;
	output wire [13:0] rd_rob2rt_o_0_vector_csr_tm;
	output wire [2:0] rd_rob2rt_o_0_vector_csr_tk;
	output wire rd_rob2rt_o_0_vector_csr_altfmt;
	output wire [15:0] rd_rob2rt_o_0_vxsaturate;
	output wire [31:0] rd_rob2rt_o_0_uop_pc;
	output wire rd_rob2rt_o_0_last_uop_valid;
	output wire [3:0] rd_rob2rt_o_0_rob_tag;
	output wire rd_rob2rt_o_1_valid;
	output wire rd_rob2rt_o_1_w_valid;
	output wire [4:0] rd_rob2rt_o_1_w_index;
	output wire [127:0] rd_rob2rt_o_1_w_data;
	output wire [1:0] rd_rob2rt_o_1_w_type;
	output wire [31:0] rd_rob2rt_o_1_vd_type;
	output wire rd_rob2rt_o_1_trap_flag;
	output wire [7:0] rd_rob2rt_o_1_vector_csr_vl;
	output wire [6:0] rd_rob2rt_o_1_vector_csr_vstart;
	output wire rd_rob2rt_o_1_vector_csr_ma;
	output wire rd_rob2rt_o_1_vector_csr_ta;
	output wire [1:0] rd_rob2rt_o_1_vector_csr_xrm;
	output wire [2:0] rd_rob2rt_o_1_vector_csr_sew;
	output wire [2:0] rd_rob2rt_o_1_vector_csr_lmul;
	output wire [2:0] rd_rob2rt_o_1_vector_csr_lmul_orig;
	output wire rd_rob2rt_o_1_vector_csr_vill;
	output wire [31:0] rd_rob2rt_o_1_vector_csr_mtype;
	output wire [1:0] rd_rob2rt_o_1_vector_csr_mtwiden;
	output wire [13:0] rd_rob2rt_o_1_vector_csr_tm;
	output wire [2:0] rd_rob2rt_o_1_vector_csr_tk;
	output wire rd_rob2rt_o_1_vector_csr_altfmt;
	output wire [15:0] rd_rob2rt_o_1_vxsaturate;
	output wire [31:0] rd_rob2rt_o_1_uop_pc;
	output wire rd_rob2rt_o_1_last_uop_valid;
	output wire [3:0] rd_rob2rt_o_1_rob_tag;
	output wire rd_rob2rt_o_2_valid;
	output wire rd_rob2rt_o_2_w_valid;
	output wire [4:0] rd_rob2rt_o_2_w_index;
	output wire [127:0] rd_rob2rt_o_2_w_data;
	output wire [1:0] rd_rob2rt_o_2_w_type;
	output wire [31:0] rd_rob2rt_o_2_vd_type;
	output wire rd_rob2rt_o_2_trap_flag;
	output wire [7:0] rd_rob2rt_o_2_vector_csr_vl;
	output wire [6:0] rd_rob2rt_o_2_vector_csr_vstart;
	output wire rd_rob2rt_o_2_vector_csr_ma;
	output wire rd_rob2rt_o_2_vector_csr_ta;
	output wire [1:0] rd_rob2rt_o_2_vector_csr_xrm;
	output wire [2:0] rd_rob2rt_o_2_vector_csr_sew;
	output wire [2:0] rd_rob2rt_o_2_vector_csr_lmul;
	output wire [2:0] rd_rob2rt_o_2_vector_csr_lmul_orig;
	output wire rd_rob2rt_o_2_vector_csr_vill;
	output wire [31:0] rd_rob2rt_o_2_vector_csr_mtype;
	output wire [1:0] rd_rob2rt_o_2_vector_csr_mtwiden;
	output wire [13:0] rd_rob2rt_o_2_vector_csr_tm;
	output wire [2:0] rd_rob2rt_o_2_vector_csr_tk;
	output wire rd_rob2rt_o_2_vector_csr_altfmt;
	output wire [15:0] rd_rob2rt_o_2_vxsaturate;
	output wire [31:0] rd_rob2rt_o_2_uop_pc;
	output wire rd_rob2rt_o_2_last_uop_valid;
	output wire [3:0] rd_rob2rt_o_2_rob_tag;
	output wire rd_rob2rt_o_3_valid;
	output wire rd_rob2rt_o_3_w_valid;
	output wire [4:0] rd_rob2rt_o_3_w_index;
	output wire [127:0] rd_rob2rt_o_3_w_data;
	output wire [1:0] rd_rob2rt_o_3_w_type;
	output wire [31:0] rd_rob2rt_o_3_vd_type;
	output wire rd_rob2rt_o_3_trap_flag;
	output wire [7:0] rd_rob2rt_o_3_vector_csr_vl;
	output wire [6:0] rd_rob2rt_o_3_vector_csr_vstart;
	output wire rd_rob2rt_o_3_vector_csr_ma;
	output wire rd_rob2rt_o_3_vector_csr_ta;
	output wire [1:0] rd_rob2rt_o_3_vector_csr_xrm;
	output wire [2:0] rd_rob2rt_o_3_vector_csr_sew;
	output wire [2:0] rd_rob2rt_o_3_vector_csr_lmul;
	output wire [2:0] rd_rob2rt_o_3_vector_csr_lmul_orig;
	output wire rd_rob2rt_o_3_vector_csr_vill;
	output wire [31:0] rd_rob2rt_o_3_vector_csr_mtype;
	output wire [1:0] rd_rob2rt_o_3_vector_csr_mtwiden;
	output wire [13:0] rd_rob2rt_o_3_vector_csr_tm;
	output wire [2:0] rd_rob2rt_o_3_vector_csr_tk;
	output wire rd_rob2rt_o_3_vector_csr_altfmt;
	output wire [15:0] rd_rob2rt_o_3_vxsaturate;
	output wire [31:0] rd_rob2rt_o_3_uop_pc;
	output wire rd_rob2rt_o_3_last_uop_valid;
	output wire [3:0] rd_rob2rt_o_3_rob_tag;
	output wire rd_rob2rt_o_4_valid;
	output wire rd_rob2rt_o_4_w_valid;
	output wire [4:0] rd_rob2rt_o_4_w_index;
	output wire [127:0] rd_rob2rt_o_4_w_data;
	output wire [1:0] rd_rob2rt_o_4_w_type;
	output wire [31:0] rd_rob2rt_o_4_vd_type;
	output wire rd_rob2rt_o_4_trap_flag;
	output wire [7:0] rd_rob2rt_o_4_vector_csr_vl;
	output wire [6:0] rd_rob2rt_o_4_vector_csr_vstart;
	output wire rd_rob2rt_o_4_vector_csr_ma;
	output wire rd_rob2rt_o_4_vector_csr_ta;
	output wire [1:0] rd_rob2rt_o_4_vector_csr_xrm;
	output wire [2:0] rd_rob2rt_o_4_vector_csr_sew;
	output wire [2:0] rd_rob2rt_o_4_vector_csr_lmul;
	output wire [2:0] rd_rob2rt_o_4_vector_csr_lmul_orig;
	output wire rd_rob2rt_o_4_vector_csr_vill;
	output wire [31:0] rd_rob2rt_o_4_vector_csr_mtype;
	output wire [1:0] rd_rob2rt_o_4_vector_csr_mtwiden;
	output wire [13:0] rd_rob2rt_o_4_vector_csr_tm;
	output wire [2:0] rd_rob2rt_o_4_vector_csr_tk;
	output wire rd_rob2rt_o_4_vector_csr_altfmt;
	output wire [15:0] rd_rob2rt_o_4_vxsaturate;
	output wire [31:0] rd_rob2rt_o_4_uop_pc;
	output wire rd_rob2rt_o_4_last_uop_valid;
	output wire [3:0] rd_rob2rt_o_4_rob_tag;
	output wire rd_rob2rt_o_5_valid;
	output wire rd_rob2rt_o_5_w_valid;
	output wire [4:0] rd_rob2rt_o_5_w_index;
	output wire [127:0] rd_rob2rt_o_5_w_data;
	output wire [1:0] rd_rob2rt_o_5_w_type;
	output wire [31:0] rd_rob2rt_o_5_vd_type;
	output wire rd_rob2rt_o_5_trap_flag;
	output wire [7:0] rd_rob2rt_o_5_vector_csr_vl;
	output wire [6:0] rd_rob2rt_o_5_vector_csr_vstart;
	output wire rd_rob2rt_o_5_vector_csr_ma;
	output wire rd_rob2rt_o_5_vector_csr_ta;
	output wire [1:0] rd_rob2rt_o_5_vector_csr_xrm;
	output wire [2:0] rd_rob2rt_o_5_vector_csr_sew;
	output wire [2:0] rd_rob2rt_o_5_vector_csr_lmul;
	output wire [2:0] rd_rob2rt_o_5_vector_csr_lmul_orig;
	output wire rd_rob2rt_o_5_vector_csr_vill;
	output wire [31:0] rd_rob2rt_o_5_vector_csr_mtype;
	output wire [1:0] rd_rob2rt_o_5_vector_csr_mtwiden;
	output wire [13:0] rd_rob2rt_o_5_vector_csr_tm;
	output wire [2:0] rd_rob2rt_o_5_vector_csr_tk;
	output wire rd_rob2rt_o_5_vector_csr_altfmt;
	output wire [15:0] rd_rob2rt_o_5_vxsaturate;
	output wire [31:0] rd_rob2rt_o_5_uop_pc;
	output wire rd_rob2rt_o_5_last_uop_valid;
	output wire [3:0] rd_rob2rt_o_5_rob_tag;
	output wire trap_valid;
	output wire [31:0] trap_bits_pc;
	output wire [1:0] trap_bits_opcode;
	output wire [24:0] trap_bits_bits;
	output wire [3:0] trap_bits_rob_tag;
	output wire wr_vxsat_valid_o;
	output wire wr_vxsat_o;
	output wire wr_fflags_valid_o;
	output wire [4:0] wr_fflags_o;
	output wire vmeRt_valid;
	output wire [3:0] vmeRt_rob_tag;
	output wire vmeRt_is_store;
	output wire [3:0] vmeRt_mask;
	output wire [3:0] vmeRt_idx;
	output wire [2047:0] vmeRt_data_0;
	output wire [2047:0] vmeRt_data_1;
	output wire [2047:0] vmeRt_data_2;
	output wire [2047:0] vmeRt_data_3;
	output wire [31:0] vmeRt_pc;
	wire [3:0] inst_valid;
	assign inst_valid[0] = inst_0_valid;
	assign inst_valid[1] = inst_1_valid;
	assign inst_valid[2] = inst_2_valid;
	assign inst_valid[3] = inst_3_valid;
	wire [251:0] inst_data;
	assign inst_data[62-:4] = inst_0_bits_rob_tag;
	assign inst_data[58-:32] = inst_0_bits_pc;
	assign inst_data[26-:2] = inst_0_bits_opcode;
	assign inst_data[24-:25] = inst_0_bits_bits;
	assign inst_data[125-:4] = inst_1_bits_rob_tag;
	assign inst_data[121-:32] = inst_1_bits_pc;
	assign inst_data[89-:2] = inst_1_bits_opcode;
	assign inst_data[87-:25] = inst_1_bits_bits;
	assign inst_data[188-:4] = inst_2_bits_rob_tag;
	assign inst_data[184-:32] = inst_2_bits_pc;
	assign inst_data[152-:2] = inst_2_bits_opcode;
	assign inst_data[150-:25] = inst_2_bits_bits;
	assign inst_data[251-:4] = inst_3_bits_rob_tag;
	assign inst_data[247-:32] = inst_3_bits_pc;
	assign inst_data[215-:2] = inst_3_bits_opcode;
	assign inst_data[213-:25] = inst_3_bits_bits;
	wire [3:0] inst_ready;
	wire [7:0] reg_read_valid;
	assign reg_read_valid[0] = rs_0_valid;
	assign reg_read_valid[1] = rs_1_valid;
	assign reg_read_valid[2] = rs_2_valid;
	assign reg_read_valid[3] = rs_3_valid;
	assign reg_read_valid[4] = rs_4_valid;
	assign reg_read_valid[5] = rs_5_valid;
	assign reg_read_valid[6] = rs_6_valid;
	assign reg_read_valid[7] = rs_7_valid;
	wire [255:0] reg_read_data;
	assign reg_read_data[0+:32] = rs_0_data;
	assign reg_read_data[32+:32] = rs_1_data;
	assign reg_read_data[64+:32] = rs_2_data;
	assign reg_read_data[96+:32] = rs_3_data;
	assign reg_read_data[128+:32] = rs_4_data;
	assign reg_read_data[160+:32] = rs_5_data;
	assign reg_read_data[192+:32] = rs_6_data;
	assign reg_read_data[224+:32] = rs_7_data;
	wire [127:0] freg_read_data;
	assign freg_read_data[0+:32] = frs_0;
	assign freg_read_data[32+:32] = frs_1;
	assign freg_read_data[64+:32] = frs_2;
	assign freg_read_data[96+:32] = frs_3;
	wire [1:0] uop_lsu_valid_rvv2lsu;
	wire [1:0] uop_lsu_idx_valid_rvv2lsu;
	wire [9:0] uop_lsu_idx_addr_rvv2lsu;
	wire [255:0] uop_lsu_idx_data_rvv2lsu;
	wire [1:0] uop_lsu_vregfile_valid_rvv2lsu;
	wire [9:0] uop_lsu_vregfile_addr_rvv2lsu;
	wire [255:0] uop_lsu_vregfile_data_rvv2lsu;
	wire [1:0] uop_lsu_v0_valid_rvv2lsu;
	wire [31:0] uop_lsu_v0_data_rvv2lsu;
	wire [1:0] uop_lsu_ready_lsu2rvv;
	assign rvv2lsu_0_valid = uop_lsu_valid_rvv2lsu[0];
	assign rvv2lsu_0_bits_idx_valid = uop_lsu_idx_valid_rvv2lsu[0];
	assign rvv2lsu_0_bits_idx_bits_addr = uop_lsu_idx_addr_rvv2lsu[0+:5];
	assign rvv2lsu_0_bits_idx_bits_data = uop_lsu_idx_data_rvv2lsu[0+:128];
	assign rvv2lsu_0_bits_vregfile_valid = uop_lsu_vregfile_valid_rvv2lsu[0];
	assign rvv2lsu_0_bits_vregfile_bits_addr = uop_lsu_vregfile_addr_rvv2lsu[0+:5];
	assign rvv2lsu_0_bits_vregfile_bits_data = uop_lsu_vregfile_data_rvv2lsu[0+:128];
	assign rvv2lsu_0_bits_mask_valid = uop_lsu_v0_valid_rvv2lsu[0];
	assign rvv2lsu_0_bits_mask_bits = uop_lsu_v0_data_rvv2lsu[0+:16];
	assign uop_lsu_ready_lsu2rvv[0] = rvv2lsu_0_ready;
	assign rvv2lsu_1_valid = uop_lsu_valid_rvv2lsu[1];
	assign rvv2lsu_1_bits_idx_valid = uop_lsu_idx_valid_rvv2lsu[1];
	assign rvv2lsu_1_bits_idx_bits_addr = uop_lsu_idx_addr_rvv2lsu[5+:5];
	assign rvv2lsu_1_bits_idx_bits_data = uop_lsu_idx_data_rvv2lsu[128+:128];
	assign rvv2lsu_1_bits_vregfile_valid = uop_lsu_vregfile_valid_rvv2lsu[1];
	assign rvv2lsu_1_bits_vregfile_bits_addr = uop_lsu_vregfile_addr_rvv2lsu[5+:5];
	assign rvv2lsu_1_bits_vregfile_bits_data = uop_lsu_vregfile_data_rvv2lsu[128+:128];
	assign rvv2lsu_1_bits_mask_valid = uop_lsu_v0_valid_rvv2lsu[1];
	assign rvv2lsu_1_bits_mask_bits = uop_lsu_v0_data_rvv2lsu[16+:16];
	assign uop_lsu_ready_lsu2rvv[1] = rvv2lsu_1_ready;
	wire [1:0] uop_lsu_valid_lsu2rvv;
	wire [9:0] uop_lsu_addr_lsu2rvv;
	wire [255:0] uop_lsu_wdata_lsu2rvv;
	wire [1:0] uop_lsu_last_lsu2rvv;
	wire [9:0] uop_lsu_ff_tail_index_lsu2rvv;
	wire [1:0] uop_lsu_ready_rvv2lsu;
	assign uop_lsu_valid_lsu2rvv[0] = lsu2rvv_0_valid;
	assign uop_lsu_addr_lsu2rvv[0+:5] = lsu2rvv_0_bits_addr;
	assign uop_lsu_wdata_lsu2rvv[0+:128] = lsu2rvv_0_bits_data;
	assign uop_lsu_last_lsu2rvv[0] = lsu2rvv_0_bits_last;
	assign uop_lsu_ff_tail_index_lsu2rvv[0+:5] = lsu2rvv_0_bits_ff_tail_index;
	assign lsu2rvv_0_ready = uop_lsu_ready_rvv2lsu[0];
	assign uop_lsu_valid_lsu2rvv[1] = lsu2rvv_1_valid;
	assign uop_lsu_addr_lsu2rvv[5+:5] = lsu2rvv_1_bits_addr;
	assign uop_lsu_wdata_lsu2rvv[128+:128] = lsu2rvv_1_bits_data;
	assign uop_lsu_last_lsu2rvv[1] = lsu2rvv_1_bits_last;
	assign uop_lsu_ff_tail_index_lsu2rvv[5+:5] = lsu2rvv_1_bits_ff_tail_index;
	assign lsu2rvv_1_ready = uop_lsu_ready_rvv2lsu[1];
	wire [3:0] reg_write_valid;
	wire [19:0] reg_write_addr;
	wire [127:0] reg_write_data;
	wire [52:0] vector_csr;
	assign vcsr_vstart = vector_csr[43-:7];
	assign vcsr_xrm = vector_csr[34-:2];
	assign vcsr_vxsat = vector_csr[32];
	wire [52:0] config_state;
	wire [2135:0] rd_rob2rt_o;
	wire [5:0] rd_valid_rob2rt_o;
	wire [62:0] trap_data;
	wire [3:0] vme_mtype_valid_o;
	wire [127:0] vme_mtype_data_o;
	wire [15:0] vme_mtype_tag_o;
	wire vmeRtVld_o;
	wire [8241:0] vmeRt_o;

  // core  |  frontend 跟踪向量配置并接收指令，backend 完成译码、派发、执行和提交
	RvvCore_AE56B #(.N(4)) core(
		.clk(clk),
		.rstn(rstn),
		.vstart(vstart),
		.vstart_valid(vstart_valid),
		.vxrm(vxrm),
		.vxsat(vxsat),
		.frm(frm),
		.flush(flush),
		.lsu_vl_update_valid(lsu_vl_update_valid),
		.lsu_vl_update_data(lsu_vl_update_data),
		.inst_valid(inst_valid),
		.inst_data(inst_data),
		.inst_ready(inst_ready),
		.reg_read_valid(reg_read_valid),
		.reg_read_data(reg_read_data),
		.freg_read_data(freg_read_data),
		.reg_write_valid(reg_write_valid),
		.reg_write_addr(reg_write_addr),
		.reg_write_data(reg_write_data),
		.async_rd_valid(async_rd_valid),
		.async_rd_addr(async_rd_bits_addr),
		.async_rd_data(async_rd_bits_data),
		.async_rd_ready(async_rd_ready),
		.async_frd_valid(async_frd_valid),
		.async_frd_addr(async_frd_bits_addr),
		.async_frd_data(async_frd_bits_data),
		.async_frd_ready(async_frd_ready),
		.uop_lsu_valid_rvv2lsu(uop_lsu_valid_rvv2lsu),
		.uop_lsu_idx_valid_rvv2lsu(uop_lsu_idx_valid_rvv2lsu),
		.uop_lsu_idx_addr_rvv2lsu(uop_lsu_idx_addr_rvv2lsu),
		.uop_lsu_idx_data_rvv2lsu(uop_lsu_idx_data_rvv2lsu),
		.uop_lsu_vregfile_valid_rvv2lsu(uop_lsu_vregfile_valid_rvv2lsu),
		.uop_lsu_vregfile_addr_rvv2lsu(uop_lsu_vregfile_addr_rvv2lsu),
		.uop_lsu_vregfile_data_rvv2lsu(uop_lsu_vregfile_data_rvv2lsu),
		.uop_lsu_v0_valid_rvv2lsu(uop_lsu_v0_valid_rvv2lsu),
		.uop_lsu_v0_data_rvv2lsu(uop_lsu_v0_data_rvv2lsu),
		.uop_lsu_ready_lsu2rvv(uop_lsu_ready_lsu2rvv),
		.uop_lsu_valid_lsu2rvv(uop_lsu_valid_lsu2rvv),
		.uop_lsu_addr_lsu2rvv(uop_lsu_addr_lsu2rvv),
		.uop_lsu_wdata_lsu2rvv(uop_lsu_wdata_lsu2rvv),
		.uop_lsu_last_lsu2rvv(uop_lsu_last_lsu2rvv),
		.uop_lsu_ff_tail_index_lsu2rvv(uop_lsu_ff_tail_index_lsu2rvv),
		.uop_lsu_ready_rvv2lsu(uop_lsu_ready_rvv2lsu),
		.vcsr_valid(vcsr_valid),
		.vector_csr(vector_csr),
		.vcsr_ready(vcsr_ready),
		.config_state_valid(configStateValid),
		.config_state(config_state),
		.vme_mtype_valid_o(vme_mtype_valid_o),
		.vme_mtype_data_o(vme_mtype_data_o),
		.vme_mtype_tag_o(vme_mtype_tag_o),
		.rvv_idle(rvv_idle),
		.queue_capacity(queue_capacity),
		.rd_valid_rob2rt_o(rd_valid_rob2rt_o),
		.rd_rob2rt_o(rd_rob2rt_o),
		.trap_valid_o(trap_valid),
		.trap_data_o(trap_data),
		.wr_vxsat_valid_o(wr_vxsat_valid_o),
		.wr_vxsat_o(wr_vxsat_o),
		.wr_fflags_valid_o(wr_fflags_valid_o),
		.wr_fflags_o(wr_fflags_o),
		.uop_vme2lsu_valid(vme2lsu_valid),
		.uop_vme2lsu_data(vme2lsu_bits_data),
		.uop_vme2lsu_ready(vme2lsu_ready),
		.uop_lsu2vme_valid(lsu2vme_valid),
		.uop_lsu2vme_data(lsu2vme_bits_data),
		.uop_lsu2vme_ready(lsu2vme_ready),
		.vmeRtVld_o(vmeRtVld_o),
		.vmeRt_o(vmeRt_o),
		.vmeRtRdy_i(1'b1)
	);
	assign vmeRt_valid = vmeRtVld_o;
	assign vmeRt_rob_tag = vmeRt_o[8209-:4];
	assign vmeRt_is_store = vmeRt_o[8205];
	assign vmeRt_mask = vmeRt_o[8204-:4];
	assign vmeRt_idx = vmeRt_o[8200-:4];
	assign vmeRt_data_0 = vmeRt_o[0+:2048];
	assign vmeRt_data_1 = vmeRt_o[2048+:2048];
	assign vmeRt_data_2 = vmeRt_o[4096+:2048];
	assign vmeRt_data_3 = vmeRt_o[6144+:2048];
	assign vmeRt_pc = vmeRt_o[8241-:32];
	assign rd_rob2rt_o_0_valid = rd_valid_rob2rt_o[0];
	assign rd_rob2rt_o_0_w_valid = rd_rob2rt_o[317];
	assign rd_rob2rt_o_0_w_index = rd_rob2rt_o[316-:5];
	assign rd_rob2rt_o_0_w_data = rd_rob2rt_o[311-:128];
	assign rd_rob2rt_o_0_w_type = rd_rob2rt_o[183-:2];
	assign rd_rob2rt_o_0_vd_type = rd_rob2rt_o[181-:32];
	assign rd_rob2rt_o_0_trap_flag = rd_rob2rt_o[149];
	assign rd_rob2rt_o_0_vector_csr_vl = rd_rob2rt_o[147-:8];
	assign rd_rob2rt_o_0_vector_csr_vstart = rd_rob2rt_o[139-:7];
	assign rd_rob2rt_o_0_vector_csr_ma = rd_rob2rt_o[132];
	assign rd_rob2rt_o_0_vector_csr_ta = rd_rob2rt_o[131];
	assign rd_rob2rt_o_0_vector_csr_xrm = rd_rob2rt_o[130-:2];
	assign rd_rob2rt_o_0_vector_csr_sew = rd_rob2rt_o[124-:3];
	assign rd_rob2rt_o_0_vector_csr_lmul = rd_rob2rt_o[121-:3];
	assign rd_rob2rt_o_0_vector_csr_lmul_orig = rd_rob2rt_o[118-:3];
	assign rd_rob2rt_o_0_vector_csr_vill = rd_rob2rt_o[148];
	assign rd_rob2rt_o_0_vxsaturate = rd_rob2rt_o[95-:16];
	assign rd_rob2rt_o_0_rob_tag = rd_rob2rt_o[323-:4];
	assign rd_rob2rt_o_0_last_uop_valid = rd_rob2rt_o[318];
	assign rd_rob2rt_o_0_uop_pc = rd_rob2rt_o[355-:32];
	assign rd_rob2rt_o_0_vector_csr_mtype = {8'd0, rd_rob2rt_o[112-:14], 2'd0, rd_rob2rt_o[98-:3], 3'd0, rd_rob2rt_o[114-:2]};
	assign rd_rob2rt_o_0_vector_csr_mtwiden = rd_rob2rt_o[114-:2];
	assign rd_rob2rt_o_0_vector_csr_tm = rd_rob2rt_o[112-:14];
	assign rd_rob2rt_o_0_vector_csr_tk = rd_rob2rt_o[98-:3];
	assign rd_rob2rt_o_0_vector_csr_altfmt = rd_rob2rt_o[115];
	assign rd_rob2rt_o_1_valid = rd_valid_rob2rt_o[1];
	assign rd_rob2rt_o_1_w_valid = rd_rob2rt_o[673];
	assign rd_rob2rt_o_1_w_index = rd_rob2rt_o[672-:5];
	assign rd_rob2rt_o_1_w_data = rd_rob2rt_o[667-:128];
	assign rd_rob2rt_o_1_w_type = rd_rob2rt_o[539-:2];
	assign rd_rob2rt_o_1_vd_type = rd_rob2rt_o[537-:32];
	assign rd_rob2rt_o_1_trap_flag = rd_rob2rt_o[505];
	assign rd_rob2rt_o_1_vector_csr_vl = rd_rob2rt_o[503-:8];
	assign rd_rob2rt_o_1_vector_csr_vstart = rd_rob2rt_o[495-:7];
	assign rd_rob2rt_o_1_vector_csr_ma = rd_rob2rt_o[488];
	assign rd_rob2rt_o_1_vector_csr_ta = rd_rob2rt_o[487];
	assign rd_rob2rt_o_1_vector_csr_xrm = rd_rob2rt_o[486-:2];
	assign rd_rob2rt_o_1_vector_csr_sew = rd_rob2rt_o[480-:3];
	assign rd_rob2rt_o_1_vector_csr_lmul = rd_rob2rt_o[477-:3];
	assign rd_rob2rt_o_1_vector_csr_lmul_orig = rd_rob2rt_o[474-:3];
	assign rd_rob2rt_o_1_vector_csr_vill = rd_rob2rt_o[504];
	assign rd_rob2rt_o_1_vxsaturate = rd_rob2rt_o[451-:16];
	assign rd_rob2rt_o_1_rob_tag = rd_rob2rt_o[679-:4];
	assign rd_rob2rt_o_1_last_uop_valid = rd_rob2rt_o[674];
	assign rd_rob2rt_o_1_uop_pc = rd_rob2rt_o[711-:32];
	assign rd_rob2rt_o_1_vector_csr_mtype = {8'd0, rd_rob2rt_o[468-:14], 2'd0, rd_rob2rt_o[454-:3], 3'd0, rd_rob2rt_o[470-:2]};
	assign rd_rob2rt_o_1_vector_csr_mtwiden = rd_rob2rt_o[470-:2];
	assign rd_rob2rt_o_1_vector_csr_tm = rd_rob2rt_o[468-:14];
	assign rd_rob2rt_o_1_vector_csr_tk = rd_rob2rt_o[454-:3];
	assign rd_rob2rt_o_1_vector_csr_altfmt = rd_rob2rt_o[471];
	assign rd_rob2rt_o_2_valid = rd_valid_rob2rt_o[2];
	assign rd_rob2rt_o_2_w_valid = rd_rob2rt_o[1029];
	assign rd_rob2rt_o_2_w_index = rd_rob2rt_o[1028-:5];
	assign rd_rob2rt_o_2_w_data = rd_rob2rt_o[1023-:128];
	assign rd_rob2rt_o_2_w_type = rd_rob2rt_o[895-:2];
	assign rd_rob2rt_o_2_vd_type = rd_rob2rt_o[893-:32];
	assign rd_rob2rt_o_2_trap_flag = rd_rob2rt_o[861];
	assign rd_rob2rt_o_2_vector_csr_vl = rd_rob2rt_o[859-:8];
	assign rd_rob2rt_o_2_vector_csr_vstart = rd_rob2rt_o[851-:7];
	assign rd_rob2rt_o_2_vector_csr_ma = rd_rob2rt_o[844];
	assign rd_rob2rt_o_2_vector_csr_ta = rd_rob2rt_o[843];
	assign rd_rob2rt_o_2_vector_csr_xrm = rd_rob2rt_o[842-:2];
	assign rd_rob2rt_o_2_vector_csr_sew = rd_rob2rt_o[836-:3];
	assign rd_rob2rt_o_2_vector_csr_lmul = rd_rob2rt_o[833-:3];
	assign rd_rob2rt_o_2_vector_csr_lmul_orig = rd_rob2rt_o[830-:3];
	assign rd_rob2rt_o_2_vector_csr_vill = rd_rob2rt_o[860];
	assign rd_rob2rt_o_2_vxsaturate = rd_rob2rt_o[807-:16];
	assign rd_rob2rt_o_2_rob_tag = rd_rob2rt_o[1035-:4];
	assign rd_rob2rt_o_2_last_uop_valid = rd_rob2rt_o[1030];
	assign rd_rob2rt_o_2_uop_pc = rd_rob2rt_o[1067-:32];
	assign rd_rob2rt_o_2_vector_csr_mtype = {8'd0, rd_rob2rt_o[824-:14], 2'd0, rd_rob2rt_o[810-:3], 3'd0, rd_rob2rt_o[826-:2]};
	assign rd_rob2rt_o_2_vector_csr_mtwiden = rd_rob2rt_o[826-:2];
	assign rd_rob2rt_o_2_vector_csr_tm = rd_rob2rt_o[824-:14];
	assign rd_rob2rt_o_2_vector_csr_tk = rd_rob2rt_o[810-:3];
	assign rd_rob2rt_o_2_vector_csr_altfmt = rd_rob2rt_o[827];
	assign rd_rob2rt_o_3_valid = rd_valid_rob2rt_o[3];
	assign rd_rob2rt_o_3_w_valid = rd_rob2rt_o[1385];
	assign rd_rob2rt_o_3_w_index = rd_rob2rt_o[1384-:5];
	assign rd_rob2rt_o_3_w_data = rd_rob2rt_o[1379-:128];
	assign rd_rob2rt_o_3_w_type = rd_rob2rt_o[1251-:2];
	assign rd_rob2rt_o_3_vd_type = rd_rob2rt_o[1249-:32];
	assign rd_rob2rt_o_3_trap_flag = rd_rob2rt_o[1217];
	assign rd_rob2rt_o_3_vector_csr_vl = rd_rob2rt_o[1215-:8];
	assign rd_rob2rt_o_3_vector_csr_vstart = rd_rob2rt_o[1207-:7];
	assign rd_rob2rt_o_3_vector_csr_ma = rd_rob2rt_o[1200];
	assign rd_rob2rt_o_3_vector_csr_ta = rd_rob2rt_o[1199];
	assign rd_rob2rt_o_3_vector_csr_xrm = rd_rob2rt_o[1198-:2];
	assign rd_rob2rt_o_3_vector_csr_sew = rd_rob2rt_o[1192-:3];
	assign rd_rob2rt_o_3_vector_csr_lmul = rd_rob2rt_o[1189-:3];
	assign rd_rob2rt_o_3_vector_csr_lmul_orig = rd_rob2rt_o[1186-:3];
	assign rd_rob2rt_o_3_vector_csr_vill = rd_rob2rt_o[1216];
	assign rd_rob2rt_o_3_vxsaturate = rd_rob2rt_o[1163-:16];
	assign rd_rob2rt_o_3_rob_tag = rd_rob2rt_o[1391-:4];
	assign rd_rob2rt_o_3_last_uop_valid = rd_rob2rt_o[1386];
	assign rd_rob2rt_o_3_uop_pc = rd_rob2rt_o[1423-:32];
	assign rd_rob2rt_o_3_vector_csr_mtype = {8'd0, rd_rob2rt_o[1180-:14], 2'd0, rd_rob2rt_o[1166-:3], 3'd0, rd_rob2rt_o[1182-:2]};
	assign rd_rob2rt_o_3_vector_csr_mtwiden = rd_rob2rt_o[1182-:2];
	assign rd_rob2rt_o_3_vector_csr_tm = rd_rob2rt_o[1180-:14];
	assign rd_rob2rt_o_3_vector_csr_tk = rd_rob2rt_o[1166-:3];
	assign rd_rob2rt_o_3_vector_csr_altfmt = rd_rob2rt_o[1183];
	assign rd_rob2rt_o_4_valid = rd_valid_rob2rt_o[4];
	assign rd_rob2rt_o_4_w_valid = rd_rob2rt_o[1741];
	assign rd_rob2rt_o_4_w_index = rd_rob2rt_o[1740-:5];
	assign rd_rob2rt_o_4_w_data = rd_rob2rt_o[1735-:128];
	assign rd_rob2rt_o_4_w_type = rd_rob2rt_o[1607-:2];
	assign rd_rob2rt_o_4_vd_type = rd_rob2rt_o[1605-:32];
	assign rd_rob2rt_o_4_trap_flag = rd_rob2rt_o[1573];
	assign rd_rob2rt_o_4_vector_csr_vl = rd_rob2rt_o[1571-:8];
	assign rd_rob2rt_o_4_vector_csr_vstart = rd_rob2rt_o[1563-:7];
	assign rd_rob2rt_o_4_vector_csr_ma = rd_rob2rt_o[1556];
	assign rd_rob2rt_o_4_vector_csr_ta = rd_rob2rt_o[1555];
	assign rd_rob2rt_o_4_vector_csr_xrm = rd_rob2rt_o[1554-:2];
	assign rd_rob2rt_o_4_vector_csr_sew = rd_rob2rt_o[1548-:3];
	assign rd_rob2rt_o_4_vector_csr_lmul = rd_rob2rt_o[1545-:3];
	assign rd_rob2rt_o_4_vector_csr_lmul_orig = rd_rob2rt_o[1542-:3];
	assign rd_rob2rt_o_4_vector_csr_vill = rd_rob2rt_o[1572];
	assign rd_rob2rt_o_4_vxsaturate = rd_rob2rt_o[1519-:16];
	assign rd_rob2rt_o_4_rob_tag = rd_rob2rt_o[1747-:4];
	assign rd_rob2rt_o_4_last_uop_valid = rd_rob2rt_o[1742];
	assign rd_rob2rt_o_4_uop_pc = rd_rob2rt_o[1779-:32];
	assign rd_rob2rt_o_4_vector_csr_mtype = {8'd0, rd_rob2rt_o[1536-:14], 2'd0, rd_rob2rt_o[1522-:3], 3'd0, rd_rob2rt_o[1538-:2]};
	assign rd_rob2rt_o_4_vector_csr_mtwiden = rd_rob2rt_o[1538-:2];
	assign rd_rob2rt_o_4_vector_csr_tm = rd_rob2rt_o[1536-:14];
	assign rd_rob2rt_o_4_vector_csr_tk = rd_rob2rt_o[1522-:3];
	assign rd_rob2rt_o_4_vector_csr_altfmt = rd_rob2rt_o[1539];
	assign rd_rob2rt_o_5_valid = rd_valid_rob2rt_o[5];
	assign rd_rob2rt_o_5_w_valid = rd_rob2rt_o[2097];
	assign rd_rob2rt_o_5_w_index = rd_rob2rt_o[2096-:5];
	assign rd_rob2rt_o_5_w_data = rd_rob2rt_o[2091-:128];
	assign rd_rob2rt_o_5_w_type = rd_rob2rt_o[1963-:2];
	assign rd_rob2rt_o_5_vd_type = rd_rob2rt_o[1961-:32];
	assign rd_rob2rt_o_5_trap_flag = rd_rob2rt_o[1929];
	assign rd_rob2rt_o_5_vector_csr_vl = rd_rob2rt_o[1927-:8];
	assign rd_rob2rt_o_5_vector_csr_vstart = rd_rob2rt_o[1919-:7];
	assign rd_rob2rt_o_5_vector_csr_ma = rd_rob2rt_o[1912];
	assign rd_rob2rt_o_5_vector_csr_ta = rd_rob2rt_o[1911];
	assign rd_rob2rt_o_5_vector_csr_xrm = rd_rob2rt_o[1910-:2];
	assign rd_rob2rt_o_5_vector_csr_sew = rd_rob2rt_o[1904-:3];
	assign rd_rob2rt_o_5_vector_csr_lmul = rd_rob2rt_o[1901-:3];
	assign rd_rob2rt_o_5_vector_csr_lmul_orig = rd_rob2rt_o[1898-:3];
	assign rd_rob2rt_o_5_vector_csr_vill = rd_rob2rt_o[1928];
	assign rd_rob2rt_o_5_vxsaturate = rd_rob2rt_o[1875-:16];
	assign rd_rob2rt_o_5_rob_tag = rd_rob2rt_o[2103-:4];
	assign rd_rob2rt_o_5_last_uop_valid = rd_rob2rt_o[2098];
	assign rd_rob2rt_o_5_uop_pc = rd_rob2rt_o[2135-:32];
	assign rd_rob2rt_o_5_vector_csr_mtype = {8'd0, rd_rob2rt_o[1892-:14], 2'd0, rd_rob2rt_o[1878-:3], 3'd0, rd_rob2rt_o[1894-:2]};
	assign rd_rob2rt_o_5_vector_csr_mtwiden = rd_rob2rt_o[1894-:2];
	assign rd_rob2rt_o_5_vector_csr_tm = rd_rob2rt_o[1892-:14];
	assign rd_rob2rt_o_5_vector_csr_tk = rd_rob2rt_o[1878-:3];
	assign rd_rob2rt_o_5_vector_csr_altfmt = rd_rob2rt_o[1895];
	assign trap_bits_rob_tag = trap_data[62-:4];
	assign trap_bits_pc = trap_data[58-:32];
	assign trap_bits_opcode = trap_data[26-:2];
	assign trap_bits_bits = trap_data[24-:25];
	assign inst_0_ready = inst_ready[0];
	assign inst_1_ready = inst_ready[1];
	assign inst_2_ready = inst_ready[2];
	assign inst_3_ready = inst_ready[3];
	assign rd_0_valid = reg_write_valid[0];
	assign rd_0_bits_addr = reg_write_addr[0+:5];
	assign rd_0_bits_data = reg_write_data[0+:32];
	assign rd_1_valid = reg_write_valid[1];
	assign rd_1_bits_addr = reg_write_addr[5+:5];
	assign rd_1_bits_data = reg_write_data[32+:32];
	assign rd_2_valid = reg_write_valid[2];
	assign rd_2_bits_addr = reg_write_addr[10+:5];
	assign rd_2_bits_data = reg_write_data[64+:32];
	assign rd_3_valid = reg_write_valid[3];
	assign rd_3_bits_addr = reg_write_addr[15+:5];
	assign rd_3_bits_data = reg_write_data[96+:32];
	assign vmeMtypeWb_0_valid = vme_mtype_valid_o[0];
	assign vmeMtypeWb_0_bits_data = vme_mtype_data_o[0+:32];
	assign vmeMtypeWb_0_bits_rob_tag = vme_mtype_tag_o[0+:4];
	assign vmeMtypeWb_1_valid = vme_mtype_valid_o[1];
	assign vmeMtypeWb_1_bits_data = vme_mtype_data_o[32+:32];
	assign vmeMtypeWb_1_bits_rob_tag = vme_mtype_tag_o[4+:4];
	assign vmeMtypeWb_2_valid = vme_mtype_valid_o[2];
	assign vmeMtypeWb_2_bits_data = vme_mtype_data_o[64+:32];
	assign vmeMtypeWb_2_bits_rob_tag = vme_mtype_tag_o[8+:4];
	assign vmeMtypeWb_3_valid = vme_mtype_valid_o[3];
	assign vmeMtypeWb_3_bits_data = vme_mtype_data_o[96+:32];
	assign vmeMtypeWb_3_bits_rob_tag = vme_mtype_tag_o[12+:4];
	assign configVl = config_state[51-:8];
	assign configVstart = config_state[43-:7];
	assign configMa = config_state[36];
	assign configTa = config_state[35];
	assign configXrm = config_state[34-:2];
	assign configSew = config_state[28-:3];
	assign configLmul = config_state[25-:3];
	assign configLmulOrig = config_state[22-:3];
	assign configVill = config_state[52];
	assign configAltfmt = config_state[19];
	assign configMtype = {8'd0, config_state[16-:14], 2'd0, config_state[2-:3], 3'd0, config_state[18-:2]};
endmodule
