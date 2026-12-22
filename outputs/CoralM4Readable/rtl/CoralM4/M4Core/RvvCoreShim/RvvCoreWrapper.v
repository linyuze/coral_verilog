// 在独立信号与 RVV 内部打包结构之间转换。按通道编号查看同一条指令。
// 原始实现  hdl/chisel/src/coralnpu/rvv/RvvCore.scala
// 直接子实例  RvvCore_AE56B ×1
// CoralNPU M4 | RvvCoreWrapper | SV → Verilog
module RvvCoreWrapper (
	clk_i,
	rstn_i,
	vstart_i,
	vstart_valid_i,
	vxrm_i,
	vxsat_i,
	frm_i,
	flush_i,
	lsu_vl_update_valid_i,
	lsu_vl_update_data_i,
	inst_0_valid_i,
	inst_0_bits_pc_i,
	inst_0_bits_opcode_i,
	inst_0_bits_bits_i,
	inst_0_bits_rob_tag_i,
	inst_1_valid_i,
	inst_1_bits_pc_i,
	inst_1_bits_opcode_i,
	inst_1_bits_bits_i,
	inst_1_bits_rob_tag_i,
	inst_2_valid_i,
	inst_2_bits_pc_i,
	inst_2_bits_opcode_i,
	inst_2_bits_bits_i,
	inst_2_bits_rob_tag_i,
	inst_3_valid_i,
	inst_3_bits_pc_i,
	inst_3_bits_opcode_i,
	inst_3_bits_bits_i,
	inst_3_bits_rob_tag_i,
	rs_0_valid_i,
	rs_0_data_i,
	rs_1_valid_i,
	rs_1_data_i,
	rs_2_valid_i,
	rs_2_data_i,
	rs_3_valid_i,
	rs_3_data_i,
	rs_4_valid_i,
	rs_4_data_i,
	rs_5_valid_i,
	rs_5_data_i,
	rs_6_valid_i,
	rs_6_data_i,
	rs_7_valid_i,
	rs_7_data_i,
	frs_0_i,
	frs_1_i,
	frs_2_i,
	frs_3_i,
	inst_0_ready_o,
	inst_1_ready_o,
	inst_2_ready_o,
	inst_3_ready_o,
	rd_0_valid_o,
	rd_0_bits_addr_o,
	rd_0_bits_data_o,
	rd_1_valid_o,
	rd_1_bits_addr_o,
	rd_1_bits_data_o,
	rd_2_valid_o,
	rd_2_bits_addr_o,
	rd_2_bits_data_o,
	rd_3_valid_o,
	rd_3_bits_addr_o,
	rd_3_bits_data_o,
	async_rd_valid_o,
	async_rd_bits_addr_o,
	async_rd_bits_data_o,
	async_rd_ready_i,
	async_frd_valid_o,
	async_frd_bits_addr_o,
	async_frd_bits_data_o,
	async_frd_ready_i,
	rvv2lsu_0_valid_o,
	rvv2lsu_0_bits_idx_valid_o,
	rvv2lsu_0_bits_idx_bits_addr_o,
	rvv2lsu_0_bits_idx_bits_data_o,
	rvv2lsu_0_bits_vregfile_valid_o,
	rvv2lsu_0_bits_vregfile_bits_addr_o,
	rvv2lsu_0_bits_vregfile_bits_data_o,
	rvv2lsu_0_bits_mask_valid_o,
	rvv2lsu_0_bits_mask_bits_o,
	rvv2lsu_0_ready_i,
	rvv2lsu_1_valid_o,
	rvv2lsu_1_bits_idx_valid_o,
	rvv2lsu_1_bits_idx_bits_addr_o,
	rvv2lsu_1_bits_idx_bits_data_o,
	rvv2lsu_1_bits_vregfile_valid_o,
	rvv2lsu_1_bits_vregfile_bits_addr_o,
	rvv2lsu_1_bits_vregfile_bits_data_o,
	rvv2lsu_1_bits_mask_valid_o,
	rvv2lsu_1_bits_mask_bits_o,
	rvv2lsu_1_ready_i,
	lsu2rvv_0_valid_i,
	lsu2rvv_0_bits_addr_i,
	lsu2rvv_0_bits_data_i,
	lsu2rvv_0_bits_last_i,
	lsu2rvv_0_bits_ff_tail_index_i,
	lsu2rvv_0_ready_o,
	lsu2rvv_1_valid_i,
	lsu2rvv_1_bits_addr_i,
	lsu2rvv_1_bits_data_i,
	lsu2rvv_1_bits_last_i,
	lsu2rvv_1_bits_ff_tail_index_i,
	lsu2rvv_1_ready_o,
	vme2lsu_valid_o,
	vme2lsu_bits_data_o,
	vme2lsu_ready_i,
	lsu2vme_valid_i,
	lsu2vme_bits_data_i,
	lsu2vme_ready_o,
	vcsr_valid_o,
	vcsr_vstart_o,
	vcsr_xrm_o,
	vcsr_vxsat_o,
	vcsr_ready_i,
	configStateValid_o,
	configVl_o,
	configVstart_o,
	configMa_o,
	configTa_o,
	configXrm_o,
	configSew_o,
	configLmul_o,
	configLmulOrig_o,
	configVill_o,
	configAltfmt_o,
	configMtype_o,
	rvv_idle_o,
	queue_capacity_o,
	vmeMtypeWb_0_valid_o,
	vmeMtypeWb_0_bits_data_o,
	vmeMtypeWb_0_bits_rob_tag_o,
	vmeMtypeWb_1_valid_o,
	vmeMtypeWb_1_bits_data_o,
	vmeMtypeWb_1_bits_rob_tag_o,
	vmeMtypeWb_2_valid_o,
	vmeMtypeWb_2_bits_data_o,
	vmeMtypeWb_2_bits_rob_tag_o,
	vmeMtypeWb_3_valid_o,
	vmeMtypeWb_3_bits_data_o,
	vmeMtypeWb_3_bits_rob_tag_o,
	rd_rob2rt_o_0_valid_o,
	rd_rob2rt_o_0_w_valid_o,
	rd_rob2rt_o_0_w_index_o,
	rd_rob2rt_o_0_w_data_o,
	rd_rob2rt_o_0_w_type_o,
	rd_rob2rt_o_0_vd_type_o,
	rd_rob2rt_o_0_trap_flag_o,
	rd_rob2rt_o_0_vector_csr_vl_o,
	rd_rob2rt_o_0_vector_csr_vstart_o,
	rd_rob2rt_o_0_vector_csr_ma_o,
	rd_rob2rt_o_0_vector_csr_ta_o,
	rd_rob2rt_o_0_vector_csr_xrm_o,
	rd_rob2rt_o_0_vector_csr_sew_o,
	rd_rob2rt_o_0_vector_csr_lmul_o,
	rd_rob2rt_o_0_vector_csr_lmul_orig_o,
	rd_rob2rt_o_0_vector_csr_vill_o,
	rd_rob2rt_o_0_vector_csr_mtype_o,
	rd_rob2rt_o_0_vector_csr_mtwiden_o,
	rd_rob2rt_o_0_vector_csr_tm_o,
	rd_rob2rt_o_0_vector_csr_tk_o,
	rd_rob2rt_o_0_vector_csr_altfmt_o,
	rd_rob2rt_o_0_vxsaturate_o,
	rd_rob2rt_o_0_uop_pc_o,
	rd_rob2rt_o_0_last_uop_valid_o,
	rd_rob2rt_o_0_rob_tag_o,
	rd_rob2rt_o_1_valid_o,
	rd_rob2rt_o_1_w_valid_o,
	rd_rob2rt_o_1_w_index_o,
	rd_rob2rt_o_1_w_data_o,
	rd_rob2rt_o_1_w_type_o,
	rd_rob2rt_o_1_vd_type_o,
	rd_rob2rt_o_1_trap_flag_o,
	rd_rob2rt_o_1_vector_csr_vl_o,
	rd_rob2rt_o_1_vector_csr_vstart_o,
	rd_rob2rt_o_1_vector_csr_ma_o,
	rd_rob2rt_o_1_vector_csr_ta_o,
	rd_rob2rt_o_1_vector_csr_xrm_o,
	rd_rob2rt_o_1_vector_csr_sew_o,
	rd_rob2rt_o_1_vector_csr_lmul_o,
	rd_rob2rt_o_1_vector_csr_lmul_orig_o,
	rd_rob2rt_o_1_vector_csr_vill_o,
	rd_rob2rt_o_1_vector_csr_mtype_o,
	rd_rob2rt_o_1_vector_csr_mtwiden_o,
	rd_rob2rt_o_1_vector_csr_tm_o,
	rd_rob2rt_o_1_vector_csr_tk_o,
	rd_rob2rt_o_1_vector_csr_altfmt_o,
	rd_rob2rt_o_1_vxsaturate_o,
	rd_rob2rt_o_1_uop_pc_o,
	rd_rob2rt_o_1_last_uop_valid_o,
	rd_rob2rt_o_1_rob_tag_o,
	rd_rob2rt_o_2_valid_o,
	rd_rob2rt_o_2_w_valid_o,
	rd_rob2rt_o_2_w_index_o,
	rd_rob2rt_o_2_w_data_o,
	rd_rob2rt_o_2_w_type_o,
	rd_rob2rt_o_2_vd_type_o,
	rd_rob2rt_o_2_trap_flag_o,
	rd_rob2rt_o_2_vector_csr_vl_o,
	rd_rob2rt_o_2_vector_csr_vstart_o,
	rd_rob2rt_o_2_vector_csr_ma_o,
	rd_rob2rt_o_2_vector_csr_ta_o,
	rd_rob2rt_o_2_vector_csr_xrm_o,
	rd_rob2rt_o_2_vector_csr_sew_o,
	rd_rob2rt_o_2_vector_csr_lmul_o,
	rd_rob2rt_o_2_vector_csr_lmul_orig_o,
	rd_rob2rt_o_2_vector_csr_vill_o,
	rd_rob2rt_o_2_vector_csr_mtype_o,
	rd_rob2rt_o_2_vector_csr_mtwiden_o,
	rd_rob2rt_o_2_vector_csr_tm_o,
	rd_rob2rt_o_2_vector_csr_tk_o,
	rd_rob2rt_o_2_vector_csr_altfmt_o,
	rd_rob2rt_o_2_vxsaturate_o,
	rd_rob2rt_o_2_uop_pc_o,
	rd_rob2rt_o_2_last_uop_valid_o,
	rd_rob2rt_o_2_rob_tag_o,
	rd_rob2rt_o_3_valid_o,
	rd_rob2rt_o_3_w_valid_o,
	rd_rob2rt_o_3_w_index_o,
	rd_rob2rt_o_3_w_data_o,
	rd_rob2rt_o_3_w_type_o,
	rd_rob2rt_o_3_vd_type_o,
	rd_rob2rt_o_3_trap_flag_o,
	rd_rob2rt_o_3_vector_csr_vl_o,
	rd_rob2rt_o_3_vector_csr_vstart_o,
	rd_rob2rt_o_3_vector_csr_ma_o,
	rd_rob2rt_o_3_vector_csr_ta_o,
	rd_rob2rt_o_3_vector_csr_xrm_o,
	rd_rob2rt_o_3_vector_csr_sew_o,
	rd_rob2rt_o_3_vector_csr_lmul_o,
	rd_rob2rt_o_3_vector_csr_lmul_orig_o,
	rd_rob2rt_o_3_vector_csr_vill_o,
	rd_rob2rt_o_3_vector_csr_mtype_o,
	rd_rob2rt_o_3_vector_csr_mtwiden_o,
	rd_rob2rt_o_3_vector_csr_tm_o,
	rd_rob2rt_o_3_vector_csr_tk_o,
	rd_rob2rt_o_3_vector_csr_altfmt_o,
	rd_rob2rt_o_3_vxsaturate_o,
	rd_rob2rt_o_3_uop_pc_o,
	rd_rob2rt_o_3_last_uop_valid_o,
	rd_rob2rt_o_3_rob_tag_o,
	rd_rob2rt_o_4_valid_o,
	rd_rob2rt_o_4_w_valid_o,
	rd_rob2rt_o_4_w_index_o,
	rd_rob2rt_o_4_w_data_o,
	rd_rob2rt_o_4_w_type_o,
	rd_rob2rt_o_4_vd_type_o,
	rd_rob2rt_o_4_trap_flag_o,
	rd_rob2rt_o_4_vector_csr_vl_o,
	rd_rob2rt_o_4_vector_csr_vstart_o,
	rd_rob2rt_o_4_vector_csr_ma_o,
	rd_rob2rt_o_4_vector_csr_ta_o,
	rd_rob2rt_o_4_vector_csr_xrm_o,
	rd_rob2rt_o_4_vector_csr_sew_o,
	rd_rob2rt_o_4_vector_csr_lmul_o,
	rd_rob2rt_o_4_vector_csr_lmul_orig_o,
	rd_rob2rt_o_4_vector_csr_vill_o,
	rd_rob2rt_o_4_vector_csr_mtype_o,
	rd_rob2rt_o_4_vector_csr_mtwiden_o,
	rd_rob2rt_o_4_vector_csr_tm_o,
	rd_rob2rt_o_4_vector_csr_tk_o,
	rd_rob2rt_o_4_vector_csr_altfmt_o,
	rd_rob2rt_o_4_vxsaturate_o,
	rd_rob2rt_o_4_uop_pc_o,
	rd_rob2rt_o_4_last_uop_valid_o,
	rd_rob2rt_o_4_rob_tag_o,
	rd_rob2rt_o_5_valid_o,
	rd_rob2rt_o_5_w_valid_o,
	rd_rob2rt_o_5_w_index_o,
	rd_rob2rt_o_5_w_data_o,
	rd_rob2rt_o_5_w_type_o,
	rd_rob2rt_o_5_vd_type_o,
	rd_rob2rt_o_5_trap_flag_o,
	rd_rob2rt_o_5_vector_csr_vl_o,
	rd_rob2rt_o_5_vector_csr_vstart_o,
	rd_rob2rt_o_5_vector_csr_ma_o,
	rd_rob2rt_o_5_vector_csr_ta_o,
	rd_rob2rt_o_5_vector_csr_xrm_o,
	rd_rob2rt_o_5_vector_csr_sew_o,
	rd_rob2rt_o_5_vector_csr_lmul_o,
	rd_rob2rt_o_5_vector_csr_lmul_orig_o,
	rd_rob2rt_o_5_vector_csr_vill_o,
	rd_rob2rt_o_5_vector_csr_mtype_o,
	rd_rob2rt_o_5_vector_csr_mtwiden_o,
	rd_rob2rt_o_5_vector_csr_tm_o,
	rd_rob2rt_o_5_vector_csr_tk_o,
	rd_rob2rt_o_5_vector_csr_altfmt_o,
	rd_rob2rt_o_5_vxsaturate_o,
	rd_rob2rt_o_5_uop_pc_o,
	rd_rob2rt_o_5_last_uop_valid_o,
	rd_rob2rt_o_5_rob_tag_o,
	trap_valid_o,
	trap_bits_pc_o,
	trap_bits_opcode_o,
	trap_bits_bits_o,
	trap_bits_rob_tag_o,
	wr_vxsat_valid_o,
	wr_vxsat_o,
	wr_fflags_valid_o,
	wr_fflags_o,
	vmeRt_valid_o,
	vmeRt_rob_tag_o,
	vmeRt_is_store_o,
	vmeRt_mask_o,
	vmeRt_idx_o,
	vmeRt_data_0_o,
	vmeRt_data_1_o,
	vmeRt_data_2_o,
	vmeRt_data_3_o,
	vmeRt_pc_o
);
	input clk_i;  // 输入 时钟
	input rstn_i;  // 输入 复位
	input wire [6:0] vstart_i;  // 输入 vstart
	input wire vstart_valid_i;  // 输入 有效
	input wire [1:0] vxrm_i;  // 输入 vxrm
	input wire vxsat_i;  // 输入 vxsat
	input wire [2:0] frm_i;  // 输入 frm
	input wire flush_i;  // 输入 冲刷
	input wire lsu_vl_update_valid_i;  // 输入 访存单元 vl 有效
	input wire [7:0] lsu_vl_update_data_i;  // 输入 访存单元 vl 数据
	input inst_0_valid_i;  // 输入 指令 有效
	input [31:0] inst_0_bits_pc_i;  // 输入 指令 位域 程序计数
	input [1:0] inst_0_bits_opcode_i;  // 输入 指令 位域 操作码
	input [24:0] inst_0_bits_bits_i;  // 输入 指令 位域 位域
	input [3:0] inst_0_bits_rob_tag_i;  // 输入 指令 位域 rob 标签
	input inst_1_valid_i;  // 输入 指令 有效
	input [31:0] inst_1_bits_pc_i;  // 输入 指令 位域 程序计数
	input [1:0] inst_1_bits_opcode_i;  // 输入 指令 位域 操作码
	input [24:0] inst_1_bits_bits_i;  // 输入 指令 位域 位域
	input [3:0] inst_1_bits_rob_tag_i;  // 输入 指令 位域 rob 标签
	input inst_2_valid_i;  // 输入 指令 有效
	input [31:0] inst_2_bits_pc_i;  // 输入 指令 位域 程序计数
	input [1:0] inst_2_bits_opcode_i;  // 输入 指令 位域 操作码
	input [24:0] inst_2_bits_bits_i;  // 输入 指令 位域 位域
	input [3:0] inst_2_bits_rob_tag_i;  // 输入 指令 位域 rob 标签
	input inst_3_valid_i;  // 输入 指令 有效
	input [31:0] inst_3_bits_pc_i;  // 输入 指令 位域 程序计数
	input [1:0] inst_3_bits_opcode_i;  // 输入 指令 位域 操作码
	input [24:0] inst_3_bits_bits_i;  // 输入 指令 位域 位域
	input [3:0] inst_3_bits_rob_tag_i;  // 输入 指令 位域 rob 标签
	input rs_0_valid_i;  // 输入 rs 有效
	input [31:0] rs_0_data_i;  // 输入 rs 数据
	input rs_1_valid_i;  // 输入 rs 有效
	input [31:0] rs_1_data_i;  // 输入 rs 数据
	input rs_2_valid_i;  // 输入 rs 有效
	input [31:0] rs_2_data_i;  // 输入 rs 数据
	input rs_3_valid_i;  // 输入 rs 有效
	input [31:0] rs_3_data_i;  // 输入 rs 数据
	input rs_4_valid_i;  // 输入 rs 有效
	input [31:0] rs_4_data_i;  // 输入 rs 数据
	input rs_5_valid_i;  // 输入 rs 有效
	input [31:0] rs_5_data_i;  // 输入 rs 数据
	input rs_6_valid_i;  // 输入 rs 有效
	input [31:0] rs_6_data_i;  // 输入 rs 数据
	input rs_7_valid_i;  // 输入 rs 有效
	input [31:0] rs_7_data_i;  // 输入 rs 数据
	input [31:0] frs_0_i;  // 输入 frs
	input [31:0] frs_1_i;  // 输入 frs
	input [31:0] frs_2_i;  // 输入 frs
	input [31:0] frs_3_i;  // 输入 frs
	output wire inst_0_ready_o;  // 输出 指令 就绪
	output wire inst_1_ready_o;  // 输出 指令 就绪
	output wire inst_2_ready_o;  // 输出 指令 就绪
	output wire inst_3_ready_o;  // 输出 指令 就绪
	output wire rd_0_valid_o;  // 输出 读 有效
	output wire [4:0] rd_0_bits_addr_o;  // 输出 读 位域 地址
	output wire [31:0] rd_0_bits_data_o;  // 输出 读 位域 数据
	output wire rd_1_valid_o;  // 输出 读 有效
	output wire [4:0] rd_1_bits_addr_o;  // 输出 读 位域 地址
	output wire [31:0] rd_1_bits_data_o;  // 输出 读 位域 数据
	output wire rd_2_valid_o;  // 输出 读 有效
	output wire [4:0] rd_2_bits_addr_o;  // 输出 读 位域 地址
	output wire [31:0] rd_2_bits_data_o;  // 输出 读 位域 数据
	output wire rd_3_valid_o;  // 输出 读 有效
	output wire [4:0] rd_3_bits_addr_o;  // 输出 读 位域 地址
	output wire [31:0] rd_3_bits_data_o;  // 输出 读 位域 数据
	output wire async_rd_valid_o;  // 输出 async 读 有效
	output wire [4:0] async_rd_bits_addr_o;  // 输出 async 读 位域 地址
	output wire [31:0] async_rd_bits_data_o;  // 输出 async 读 位域 数据
	input async_rd_ready_i;  // 输入 async 读 就绪
	output wire async_frd_valid_o;  // 输出 async frd 有效
	output wire [4:0] async_frd_bits_addr_o;  // 输出 async frd 位域 地址
	output wire [31:0] async_frd_bits_data_o;  // 输出 async frd 位域 数据
	input async_frd_ready_i;  // 输入 async frd 就绪
	output wire rvv2lsu_0_valid_o;  // 输出 rvv 访存单元 有效
	output wire rvv2lsu_0_bits_idx_valid_o;  // 输出 rvv 访存单元 位域 索引 有效
	output wire [4:0] rvv2lsu_0_bits_idx_bits_addr_o;  // 输出 rvv 访存单元 位域 索引 位域 地址
	output wire [127:0] rvv2lsu_0_bits_idx_bits_data_o;  // 输出 rvv 访存单元 位域 索引 位域 数据
	output wire rvv2lsu_0_bits_vregfile_valid_o;  // 输出 rvv 访存单元 位域 有效
	output wire [4:0] rvv2lsu_0_bits_vregfile_bits_addr_o;  // 输出 rvv 访存单元 位域 位域 地址
	output wire [127:0] rvv2lsu_0_bits_vregfile_bits_data_o;  // 输出 rvv 访存单元 位域 位域 数据
	output wire rvv2lsu_0_bits_mask_valid_o;  // 输出 rvv 访存单元 位域 掩码 有效
	output wire [15:0] rvv2lsu_0_bits_mask_bits_o;  // 输出 rvv 访存单元 位域 掩码 位域
	input rvv2lsu_0_ready_i;  // 输入 rvv 访存单元 就绪
	output wire rvv2lsu_1_valid_o;  // 输出 rvv 访存单元 有效
	output wire rvv2lsu_1_bits_idx_valid_o;  // 输出 rvv 访存单元 位域 索引 有效
	output wire [4:0] rvv2lsu_1_bits_idx_bits_addr_o;  // 输出 rvv 访存单元 位域 索引 位域 地址
	output wire [127:0] rvv2lsu_1_bits_idx_bits_data_o;  // 输出 rvv 访存单元 位域 索引 位域 数据
	output wire rvv2lsu_1_bits_vregfile_valid_o;  // 输出 rvv 访存单元 位域 有效
	output wire [4:0] rvv2lsu_1_bits_vregfile_bits_addr_o;  // 输出 rvv 访存单元 位域 位域 地址
	output wire [127:0] rvv2lsu_1_bits_vregfile_bits_data_o;  // 输出 rvv 访存单元 位域 位域 数据
	output wire rvv2lsu_1_bits_mask_valid_o;  // 输出 rvv 访存单元 位域 掩码 有效
	output wire [15:0] rvv2lsu_1_bits_mask_bits_o;  // 输出 rvv 访存单元 位域 掩码 位域
	input rvv2lsu_1_ready_i;  // 输入 rvv 访存单元 就绪
	input lsu2rvv_0_valid_i;  // 输入 访存单元 rvv 有效
	input [4:0] lsu2rvv_0_bits_addr_i;  // 输入 访存单元 rvv 位域 地址
	input [127:0] lsu2rvv_0_bits_data_i;  // 输入 访存单元 rvv 位域 数据
	input lsu2rvv_0_bits_last_i;  // 输入 访存单元 rvv 位域 末拍
	input [4:0] lsu2rvv_0_bits_ff_tail_index_i;  // 输入 访存单元 rvv 位域 ff tail 索引
	output wire lsu2rvv_0_ready_o;  // 输出 访存单元 rvv 就绪
	input lsu2rvv_1_valid_i;  // 输入 访存单元 rvv 有效
	input [4:0] lsu2rvv_1_bits_addr_i;  // 输入 访存单元 rvv 位域 地址
	input [127:0] lsu2rvv_1_bits_data_i;  // 输入 访存单元 rvv 位域 数据
	input lsu2rvv_1_bits_last_i;  // 输入 访存单元 rvv 位域 末拍
	input [4:0] lsu2rvv_1_bits_ff_tail_index_i;  // 输入 访存单元 rvv 位域 ff tail 索引
	output wire lsu2rvv_1_ready_o;  // 输出 访存单元 rvv 就绪
	output wire vme2lsu_valid_o;  // 输出 矩阵单元 访存单元 有效
	output wire [127:0] vme2lsu_bits_data_o;  // 输出 矩阵单元 访存单元 位域 数据
	input vme2lsu_ready_i;  // 输入 矩阵单元 访存单元 就绪
	input lsu2vme_valid_i;  // 输入 访存单元 矩阵单元 有效
	input [127:0] lsu2vme_bits_data_i;  // 输入 访存单元 矩阵单元 位域 数据
	output wire lsu2vme_ready_o;  // 输出 访存单元 矩阵单元 就绪
	output wire vcsr_valid_o;  // 输出 vcsr 有效
	output wire [6:0] vcsr_vstart_o;  // 输出 vcsr
	output wire [1:0] vcsr_xrm_o;  // 输出 vcsr xrm
	output wire vcsr_vxsat_o;  // 输出 vcsr vxsat
	input vcsr_ready_i;  // 输入 vcsr 就绪
	output wire configStateValid_o;  // 输出 configStateValid
	output wire [7:0] configVl_o;  // 输出 configVl
	output wire [6:0] configVstart_o;  // 输出 configVstart
	output wire configMa_o;  // 输出 configMa
	output wire configTa_o;  // 输出 configTa
	output wire [1:0] configXrm_o;  // 输出 configXrm
	output wire [2:0] configSew_o;  // 输出 configSew
	output wire [2:0] configLmul_o;  // 输出 configLmul
	output wire [2:0] configLmulOrig_o;  // 输出 configLmulOrig
	output wire configVill_o;  // 输出 configVill
	output wire configAltfmt_o;  // 输出 configAltfmt
	output wire [31:0] configMtype_o;  // 输出 configMtype
	output wire rvv_idle_o;  // 输出 rvv idle
	output wire [3:0] queue_capacity_o;  // 输出 队列
	output wire vmeMtypeWb_0_valid_o;  // 输出 有效
	output wire [31:0] vmeMtypeWb_0_bits_data_o;  // 输出 位域 数据
	output wire [3:0] vmeMtypeWb_0_bits_rob_tag_o;  // 输出 位域 rob 标签
	output wire vmeMtypeWb_1_valid_o;  // 输出 有效
	output wire [31:0] vmeMtypeWb_1_bits_data_o;  // 输出 位域 数据
	output wire [3:0] vmeMtypeWb_1_bits_rob_tag_o;  // 输出 位域 rob 标签
	output wire vmeMtypeWb_2_valid_o;  // 输出 有效
	output wire [31:0] vmeMtypeWb_2_bits_data_o;  // 输出 位域 数据
	output wire [3:0] vmeMtypeWb_2_bits_rob_tag_o;  // 输出 位域 rob 标签
	output wire vmeMtypeWb_3_valid_o;  // 输出 有效
	output wire [31:0] vmeMtypeWb_3_bits_data_o;  // 输出 位域 数据
	output wire [3:0] vmeMtypeWb_3_bits_rob_tag_o;  // 输出 位域 rob 标签
	output wire rd_rob2rt_o_0_valid_o;  // 输出 读 rob rt o 有效
	output wire rd_rob2rt_o_0_w_valid_o;  // 输出 读 rob rt o w 有效
	output wire [4:0] rd_rob2rt_o_0_w_index_o;  // 输出 读 rob rt o w 索引
	output wire [127:0] rd_rob2rt_o_0_w_data_o;  // 输出 读 rob rt o w 数据
	output wire [1:0] rd_rob2rt_o_0_w_type_o;  // 输出 读 rob rt o w type
	output wire [31:0] rd_rob2rt_o_0_vd_type_o;  // 输出 读 rob rt o vd type
	output wire rd_rob2rt_o_0_trap_flag_o;  // 输出 读 rob rt o 陷阱 flag
	output wire [7:0] rd_rob2rt_o_0_vector_csr_vl_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vl
	output wire [6:0] rd_rob2rt_o_0_vector_csr_vstart_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire rd_rob2rt_o_0_vector_csr_ma_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ma
	output wire rd_rob2rt_o_0_vector_csr_ta_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ta
	output wire [1:0] rd_rob2rt_o_0_vector_csr_xrm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 xrm
	output wire [2:0] rd_rob2rt_o_0_vector_csr_sew_o;  // 输出 读 rob rt o 向量 控制状态寄存器 sew
	output wire [2:0] rd_rob2rt_o_0_vector_csr_lmul_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul
	output wire [2:0] rd_rob2rt_o_0_vector_csr_lmul_orig_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul orig
	output wire rd_rob2rt_o_0_vector_csr_vill_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vill
	output wire [31:0] rd_rob2rt_o_0_vector_csr_mtype_o;  // 输出 读 rob rt o 向量 控制状态寄存器 mtype
	output wire [1:0] rd_rob2rt_o_0_vector_csr_mtwiden_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [13:0] rd_rob2rt_o_0_vector_csr_tm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tm
	output wire [2:0] rd_rob2rt_o_0_vector_csr_tk_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tk
	output wire rd_rob2rt_o_0_vector_csr_altfmt_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [15:0] rd_rob2rt_o_0_vxsaturate_o;  // 输出 读 rob rt o
	output wire [31:0] rd_rob2rt_o_0_uop_pc_o;  // 输出 读 rob rt o uop 程序计数
	output wire rd_rob2rt_o_0_last_uop_valid_o;  // 输出 读 rob rt o 末拍 uop 有效
	output wire [3:0] rd_rob2rt_o_0_rob_tag_o;  // 输出 读 rob rt o rob 标签
	output wire rd_rob2rt_o_1_valid_o;  // 输出 读 rob rt o 有效
	output wire rd_rob2rt_o_1_w_valid_o;  // 输出 读 rob rt o w 有效
	output wire [4:0] rd_rob2rt_o_1_w_index_o;  // 输出 读 rob rt o w 索引
	output wire [127:0] rd_rob2rt_o_1_w_data_o;  // 输出 读 rob rt o w 数据
	output wire [1:0] rd_rob2rt_o_1_w_type_o;  // 输出 读 rob rt o w type
	output wire [31:0] rd_rob2rt_o_1_vd_type_o;  // 输出 读 rob rt o vd type
	output wire rd_rob2rt_o_1_trap_flag_o;  // 输出 读 rob rt o 陷阱 flag
	output wire [7:0] rd_rob2rt_o_1_vector_csr_vl_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vl
	output wire [6:0] rd_rob2rt_o_1_vector_csr_vstart_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire rd_rob2rt_o_1_vector_csr_ma_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ma
	output wire rd_rob2rt_o_1_vector_csr_ta_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ta
	output wire [1:0] rd_rob2rt_o_1_vector_csr_xrm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 xrm
	output wire [2:0] rd_rob2rt_o_1_vector_csr_sew_o;  // 输出 读 rob rt o 向量 控制状态寄存器 sew
	output wire [2:0] rd_rob2rt_o_1_vector_csr_lmul_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul
	output wire [2:0] rd_rob2rt_o_1_vector_csr_lmul_orig_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul orig
	output wire rd_rob2rt_o_1_vector_csr_vill_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vill
	output wire [31:0] rd_rob2rt_o_1_vector_csr_mtype_o;  // 输出 读 rob rt o 向量 控制状态寄存器 mtype
	output wire [1:0] rd_rob2rt_o_1_vector_csr_mtwiden_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [13:0] rd_rob2rt_o_1_vector_csr_tm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tm
	output wire [2:0] rd_rob2rt_o_1_vector_csr_tk_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tk
	output wire rd_rob2rt_o_1_vector_csr_altfmt_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [15:0] rd_rob2rt_o_1_vxsaturate_o;  // 输出 读 rob rt o
	output wire [31:0] rd_rob2rt_o_1_uop_pc_o;  // 输出 读 rob rt o uop 程序计数
	output wire rd_rob2rt_o_1_last_uop_valid_o;  // 输出 读 rob rt o 末拍 uop 有效
	output wire [3:0] rd_rob2rt_o_1_rob_tag_o;  // 输出 读 rob rt o rob 标签
	output wire rd_rob2rt_o_2_valid_o;  // 输出 读 rob rt o 有效
	output wire rd_rob2rt_o_2_w_valid_o;  // 输出 读 rob rt o w 有效
	output wire [4:0] rd_rob2rt_o_2_w_index_o;  // 输出 读 rob rt o w 索引
	output wire [127:0] rd_rob2rt_o_2_w_data_o;  // 输出 读 rob rt o w 数据
	output wire [1:0] rd_rob2rt_o_2_w_type_o;  // 输出 读 rob rt o w type
	output wire [31:0] rd_rob2rt_o_2_vd_type_o;  // 输出 读 rob rt o vd type
	output wire rd_rob2rt_o_2_trap_flag_o;  // 输出 读 rob rt o 陷阱 flag
	output wire [7:0] rd_rob2rt_o_2_vector_csr_vl_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vl
	output wire [6:0] rd_rob2rt_o_2_vector_csr_vstart_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire rd_rob2rt_o_2_vector_csr_ma_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ma
	output wire rd_rob2rt_o_2_vector_csr_ta_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ta
	output wire [1:0] rd_rob2rt_o_2_vector_csr_xrm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 xrm
	output wire [2:0] rd_rob2rt_o_2_vector_csr_sew_o;  // 输出 读 rob rt o 向量 控制状态寄存器 sew
	output wire [2:0] rd_rob2rt_o_2_vector_csr_lmul_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul
	output wire [2:0] rd_rob2rt_o_2_vector_csr_lmul_orig_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul orig
	output wire rd_rob2rt_o_2_vector_csr_vill_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vill
	output wire [31:0] rd_rob2rt_o_2_vector_csr_mtype_o;  // 输出 读 rob rt o 向量 控制状态寄存器 mtype
	output wire [1:0] rd_rob2rt_o_2_vector_csr_mtwiden_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [13:0] rd_rob2rt_o_2_vector_csr_tm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tm
	output wire [2:0] rd_rob2rt_o_2_vector_csr_tk_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tk
	output wire rd_rob2rt_o_2_vector_csr_altfmt_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [15:0] rd_rob2rt_o_2_vxsaturate_o;  // 输出 读 rob rt o
	output wire [31:0] rd_rob2rt_o_2_uop_pc_o;  // 输出 读 rob rt o uop 程序计数
	output wire rd_rob2rt_o_2_last_uop_valid_o;  // 输出 读 rob rt o 末拍 uop 有效
	output wire [3:0] rd_rob2rt_o_2_rob_tag_o;  // 输出 读 rob rt o rob 标签
	output wire rd_rob2rt_o_3_valid_o;  // 输出 读 rob rt o 有效
	output wire rd_rob2rt_o_3_w_valid_o;  // 输出 读 rob rt o w 有效
	output wire [4:0] rd_rob2rt_o_3_w_index_o;  // 输出 读 rob rt o w 索引
	output wire [127:0] rd_rob2rt_o_3_w_data_o;  // 输出 读 rob rt o w 数据
	output wire [1:0] rd_rob2rt_o_3_w_type_o;  // 输出 读 rob rt o w type
	output wire [31:0] rd_rob2rt_o_3_vd_type_o;  // 输出 读 rob rt o vd type
	output wire rd_rob2rt_o_3_trap_flag_o;  // 输出 读 rob rt o 陷阱 flag
	output wire [7:0] rd_rob2rt_o_3_vector_csr_vl_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vl
	output wire [6:0] rd_rob2rt_o_3_vector_csr_vstart_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire rd_rob2rt_o_3_vector_csr_ma_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ma
	output wire rd_rob2rt_o_3_vector_csr_ta_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ta
	output wire [1:0] rd_rob2rt_o_3_vector_csr_xrm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 xrm
	output wire [2:0] rd_rob2rt_o_3_vector_csr_sew_o;  // 输出 读 rob rt o 向量 控制状态寄存器 sew
	output wire [2:0] rd_rob2rt_o_3_vector_csr_lmul_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul
	output wire [2:0] rd_rob2rt_o_3_vector_csr_lmul_orig_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul orig
	output wire rd_rob2rt_o_3_vector_csr_vill_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vill
	output wire [31:0] rd_rob2rt_o_3_vector_csr_mtype_o;  // 输出 读 rob rt o 向量 控制状态寄存器 mtype
	output wire [1:0] rd_rob2rt_o_3_vector_csr_mtwiden_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [13:0] rd_rob2rt_o_3_vector_csr_tm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tm
	output wire [2:0] rd_rob2rt_o_3_vector_csr_tk_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tk
	output wire rd_rob2rt_o_3_vector_csr_altfmt_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [15:0] rd_rob2rt_o_3_vxsaturate_o;  // 输出 读 rob rt o
	output wire [31:0] rd_rob2rt_o_3_uop_pc_o;  // 输出 读 rob rt o uop 程序计数
	output wire rd_rob2rt_o_3_last_uop_valid_o;  // 输出 读 rob rt o 末拍 uop 有效
	output wire [3:0] rd_rob2rt_o_3_rob_tag_o;  // 输出 读 rob rt o rob 标签
	output wire rd_rob2rt_o_4_valid_o;  // 输出 读 rob rt o 有效
	output wire rd_rob2rt_o_4_w_valid_o;  // 输出 读 rob rt o w 有效
	output wire [4:0] rd_rob2rt_o_4_w_index_o;  // 输出 读 rob rt o w 索引
	output wire [127:0] rd_rob2rt_o_4_w_data_o;  // 输出 读 rob rt o w 数据
	output wire [1:0] rd_rob2rt_o_4_w_type_o;  // 输出 读 rob rt o w type
	output wire [31:0] rd_rob2rt_o_4_vd_type_o;  // 输出 读 rob rt o vd type
	output wire rd_rob2rt_o_4_trap_flag_o;  // 输出 读 rob rt o 陷阱 flag
	output wire [7:0] rd_rob2rt_o_4_vector_csr_vl_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vl
	output wire [6:0] rd_rob2rt_o_4_vector_csr_vstart_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire rd_rob2rt_o_4_vector_csr_ma_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ma
	output wire rd_rob2rt_o_4_vector_csr_ta_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ta
	output wire [1:0] rd_rob2rt_o_4_vector_csr_xrm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 xrm
	output wire [2:0] rd_rob2rt_o_4_vector_csr_sew_o;  // 输出 读 rob rt o 向量 控制状态寄存器 sew
	output wire [2:0] rd_rob2rt_o_4_vector_csr_lmul_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul
	output wire [2:0] rd_rob2rt_o_4_vector_csr_lmul_orig_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul orig
	output wire rd_rob2rt_o_4_vector_csr_vill_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vill
	output wire [31:0] rd_rob2rt_o_4_vector_csr_mtype_o;  // 输出 读 rob rt o 向量 控制状态寄存器 mtype
	output wire [1:0] rd_rob2rt_o_4_vector_csr_mtwiden_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [13:0] rd_rob2rt_o_4_vector_csr_tm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tm
	output wire [2:0] rd_rob2rt_o_4_vector_csr_tk_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tk
	output wire rd_rob2rt_o_4_vector_csr_altfmt_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [15:0] rd_rob2rt_o_4_vxsaturate_o;  // 输出 读 rob rt o
	output wire [31:0] rd_rob2rt_o_4_uop_pc_o;  // 输出 读 rob rt o uop 程序计数
	output wire rd_rob2rt_o_4_last_uop_valid_o;  // 输出 读 rob rt o 末拍 uop 有效
	output wire [3:0] rd_rob2rt_o_4_rob_tag_o;  // 输出 读 rob rt o rob 标签
	output wire rd_rob2rt_o_5_valid_o;  // 输出 读 rob rt o 有效
	output wire rd_rob2rt_o_5_w_valid_o;  // 输出 读 rob rt o w 有效
	output wire [4:0] rd_rob2rt_o_5_w_index_o;  // 输出 读 rob rt o w 索引
	output wire [127:0] rd_rob2rt_o_5_w_data_o;  // 输出 读 rob rt o w 数据
	output wire [1:0] rd_rob2rt_o_5_w_type_o;  // 输出 读 rob rt o w type
	output wire [31:0] rd_rob2rt_o_5_vd_type_o;  // 输出 读 rob rt o vd type
	output wire rd_rob2rt_o_5_trap_flag_o;  // 输出 读 rob rt o 陷阱 flag
	output wire [7:0] rd_rob2rt_o_5_vector_csr_vl_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vl
	output wire [6:0] rd_rob2rt_o_5_vector_csr_vstart_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire rd_rob2rt_o_5_vector_csr_ma_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ma
	output wire rd_rob2rt_o_5_vector_csr_ta_o;  // 输出 读 rob rt o 向量 控制状态寄存器 ta
	output wire [1:0] rd_rob2rt_o_5_vector_csr_xrm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 xrm
	output wire [2:0] rd_rob2rt_o_5_vector_csr_sew_o;  // 输出 读 rob rt o 向量 控制状态寄存器 sew
	output wire [2:0] rd_rob2rt_o_5_vector_csr_lmul_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul
	output wire [2:0] rd_rob2rt_o_5_vector_csr_lmul_orig_o;  // 输出 读 rob rt o 向量 控制状态寄存器 lmul orig
	output wire rd_rob2rt_o_5_vector_csr_vill_o;  // 输出 读 rob rt o 向量 控制状态寄存器 vill
	output wire [31:0] rd_rob2rt_o_5_vector_csr_mtype_o;  // 输出 读 rob rt o 向量 控制状态寄存器 mtype
	output wire [1:0] rd_rob2rt_o_5_vector_csr_mtwiden_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [13:0] rd_rob2rt_o_5_vector_csr_tm_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tm
	output wire [2:0] rd_rob2rt_o_5_vector_csr_tk_o;  // 输出 读 rob rt o 向量 控制状态寄存器 tk
	output wire rd_rob2rt_o_5_vector_csr_altfmt_o;  // 输出 读 rob rt o 向量 控制状态寄存器
	output wire [15:0] rd_rob2rt_o_5_vxsaturate_o;  // 输出 读 rob rt o
	output wire [31:0] rd_rob2rt_o_5_uop_pc_o;  // 输出 读 rob rt o uop 程序计数
	output wire rd_rob2rt_o_5_last_uop_valid_o;  // 输出 读 rob rt o 末拍 uop 有效
	output wire [3:0] rd_rob2rt_o_5_rob_tag_o;  // 输出 读 rob rt o rob 标签
	output wire trap_valid_o;  // 输出 陷阱 有效
	output wire [31:0] trap_bits_pc_o;  // 输出 陷阱 位域 程序计数
	output wire [1:0] trap_bits_opcode_o;  // 输出 陷阱 位域 操作码
	output wire [24:0] trap_bits_bits_o;  // 输出 陷阱 位域 位域
	output wire [3:0] trap_bits_rob_tag_o;  // 输出 陷阱 位域 rob 标签
	output wire wr_vxsat_valid_o;  // 输出 写 vxsat 有效
	output wire wr_vxsat_o;  // 输出 写 vxsat
	output wire wr_fflags_valid_o;  // 输出 写 有效
	output wire [4:0] wr_fflags_o;  // 输出 写
	output wire vmeRt_valid_o;  // 输出 vmeRt 有效
	output wire [3:0] vmeRt_rob_tag_o;  // 输出 vmeRt rob 标签
	output wire vmeRt_is_store_o;  // 输出 vmeRt is store
	output wire [3:0] vmeRt_mask_o;  // 输出 vmeRt 掩码
	output wire [3:0] vmeRt_idx_o;  // 输出 vmeRt 索引
	output wire [2047:0] vmeRt_data_0_o;  // 输出 vmeRt 数据
	output wire [2047:0] vmeRt_data_1_o;  // 输出 vmeRt 数据
	output wire [2047:0] vmeRt_data_2_o;  // 输出 vmeRt 数据
	output wire [2047:0] vmeRt_data_3_o;  // 输出 vmeRt 数据
	output wire [31:0] vmeRt_pc_o;  // 输出 vmeRt 程序计数
	wire [3:0] inst_valid;
	assign inst_valid[0] = inst_0_valid_i;
	assign inst_valid[1] = inst_1_valid_i;
	assign inst_valid[2] = inst_2_valid_i;
	assign inst_valid[3] = inst_3_valid_i;
	wire [251:0] inst_data;
	assign inst_data[62-:4] = inst_0_bits_rob_tag_i;
	assign inst_data[58-:32] = inst_0_bits_pc_i;
	assign inst_data[26-:2] = inst_0_bits_opcode_i;
	assign inst_data[24-:25] = inst_0_bits_bits_i;
	assign inst_data[125-:4] = inst_1_bits_rob_tag_i;
	assign inst_data[121-:32] = inst_1_bits_pc_i;
	assign inst_data[89-:2] = inst_1_bits_opcode_i;
	assign inst_data[87-:25] = inst_1_bits_bits_i;
	assign inst_data[188-:4] = inst_2_bits_rob_tag_i;
	assign inst_data[184-:32] = inst_2_bits_pc_i;
	assign inst_data[152-:2] = inst_2_bits_opcode_i;
	assign inst_data[150-:25] = inst_2_bits_bits_i;
	assign inst_data[251-:4] = inst_3_bits_rob_tag_i;
	assign inst_data[247-:32] = inst_3_bits_pc_i;
	assign inst_data[215-:2] = inst_3_bits_opcode_i;
	assign inst_data[213-:25] = inst_3_bits_bits_i;
	wire [3:0] inst_ready;
	wire [7:0] reg_read_valid;
	assign reg_read_valid[0] = rs_0_valid_i;
	assign reg_read_valid[1] = rs_1_valid_i;
	assign reg_read_valid[2] = rs_2_valid_i;
	assign reg_read_valid[3] = rs_3_valid_i;
	assign reg_read_valid[4] = rs_4_valid_i;
	assign reg_read_valid[5] = rs_5_valid_i;
	assign reg_read_valid[6] = rs_6_valid_i;
	assign reg_read_valid[7] = rs_7_valid_i;
	wire [255:0] reg_read_data;
	assign reg_read_data[0+:32] = rs_0_data_i;
	assign reg_read_data[32+:32] = rs_1_data_i;
	assign reg_read_data[64+:32] = rs_2_data_i;
	assign reg_read_data[96+:32] = rs_3_data_i;
	assign reg_read_data[128+:32] = rs_4_data_i;
	assign reg_read_data[160+:32] = rs_5_data_i;
	assign reg_read_data[192+:32] = rs_6_data_i;
	assign reg_read_data[224+:32] = rs_7_data_i;
	wire [127:0] freg_read_data;
	assign freg_read_data[0+:32] = frs_0_i;
	assign freg_read_data[32+:32] = frs_1_i;
	assign freg_read_data[64+:32] = frs_2_i;
	assign freg_read_data[96+:32] = frs_3_i;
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
	assign rvv2lsu_0_valid_o = uop_lsu_valid_rvv2lsu[0];
	assign rvv2lsu_0_bits_idx_valid_o = uop_lsu_idx_valid_rvv2lsu[0];
	assign rvv2lsu_0_bits_idx_bits_addr_o = uop_lsu_idx_addr_rvv2lsu[0+:5];
	assign rvv2lsu_0_bits_idx_bits_data_o = uop_lsu_idx_data_rvv2lsu[0+:128];
	assign rvv2lsu_0_bits_vregfile_valid_o = uop_lsu_vregfile_valid_rvv2lsu[0];
	assign rvv2lsu_0_bits_vregfile_bits_addr_o = uop_lsu_vregfile_addr_rvv2lsu[0+:5];
	assign rvv2lsu_0_bits_vregfile_bits_data_o = uop_lsu_vregfile_data_rvv2lsu[0+:128];
	assign rvv2lsu_0_bits_mask_valid_o = uop_lsu_v0_valid_rvv2lsu[0];
	assign rvv2lsu_0_bits_mask_bits_o = uop_lsu_v0_data_rvv2lsu[0+:16];
	assign uop_lsu_ready_lsu2rvv[0] = rvv2lsu_0_ready_i;
	assign rvv2lsu_1_valid_o = uop_lsu_valid_rvv2lsu[1];
	assign rvv2lsu_1_bits_idx_valid_o = uop_lsu_idx_valid_rvv2lsu[1];
	assign rvv2lsu_1_bits_idx_bits_addr_o = uop_lsu_idx_addr_rvv2lsu[5+:5];
	assign rvv2lsu_1_bits_idx_bits_data_o = uop_lsu_idx_data_rvv2lsu[128+:128];
	assign rvv2lsu_1_bits_vregfile_valid_o = uop_lsu_vregfile_valid_rvv2lsu[1];
	assign rvv2lsu_1_bits_vregfile_bits_addr_o = uop_lsu_vregfile_addr_rvv2lsu[5+:5];
	assign rvv2lsu_1_bits_vregfile_bits_data_o = uop_lsu_vregfile_data_rvv2lsu[128+:128];
	assign rvv2lsu_1_bits_mask_valid_o = uop_lsu_v0_valid_rvv2lsu[1];
	assign rvv2lsu_1_bits_mask_bits_o = uop_lsu_v0_data_rvv2lsu[16+:16];
	assign uop_lsu_ready_lsu2rvv[1] = rvv2lsu_1_ready_i;
	wire [1:0] uop_lsu_valid_lsu2rvv;
	wire [9:0] uop_lsu_addr_lsu2rvv;
	wire [255:0] uop_lsu_wdata_lsu2rvv;
	wire [1:0] uop_lsu_last_lsu2rvv;
	wire [9:0] uop_lsu_ff_tail_index_lsu2rvv;
	wire [1:0] uop_lsu_ready_rvv2lsu;
	assign uop_lsu_valid_lsu2rvv[0] = lsu2rvv_0_valid_i;
	assign uop_lsu_addr_lsu2rvv[0+:5] = lsu2rvv_0_bits_addr_i;
	assign uop_lsu_wdata_lsu2rvv[0+:128] = lsu2rvv_0_bits_data_i;
	assign uop_lsu_last_lsu2rvv[0] = lsu2rvv_0_bits_last_i;
	assign uop_lsu_ff_tail_index_lsu2rvv[0+:5] = lsu2rvv_0_bits_ff_tail_index_i;
	assign lsu2rvv_0_ready_o = uop_lsu_ready_rvv2lsu[0];
	assign uop_lsu_valid_lsu2rvv[1] = lsu2rvv_1_valid_i;
	assign uop_lsu_addr_lsu2rvv[5+:5] = lsu2rvv_1_bits_addr_i;
	assign uop_lsu_wdata_lsu2rvv[128+:128] = lsu2rvv_1_bits_data_i;
	assign uop_lsu_last_lsu2rvv[1] = lsu2rvv_1_bits_last_i;
	assign uop_lsu_ff_tail_index_lsu2rvv[5+:5] = lsu2rvv_1_bits_ff_tail_index_i;
	assign lsu2rvv_1_ready_o = uop_lsu_ready_rvv2lsu[1];
	wire [3:0] reg_write_valid;
	wire [19:0] reg_write_addr;
	wire [127:0] reg_write_data;
	wire [52:0] vector_csr;
	assign vcsr_vstart_o = vector_csr[43-:7];
	assign vcsr_xrm_o = vector_csr[34-:2];
	assign vcsr_vxsat_o = vector_csr[32];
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
		.clk_i(clk_i),
		.rstn_i(rstn_i),
		.vstart_i(vstart_i),
		.vstart_valid_i(vstart_valid_i),
		.vxrm_i(vxrm_i),
		.vxsat_i(vxsat_i),
		.frm_i(frm_i),
		.flush_i(flush_i),
		.lsu_vl_update_valid_i(lsu_vl_update_valid_i),
		.lsu_vl_update_data_i(lsu_vl_update_data_i),
		.inst_valid_i(inst_valid),
		.inst_data_i(inst_data),
		.inst_ready_o(inst_ready),
		.reg_read_valid_i(reg_read_valid),
		.reg_read_data_i(reg_read_data),
		.freg_read_data_i(freg_read_data),
		.reg_write_valid_o(reg_write_valid),
		.reg_write_addr_o(reg_write_addr),
		.reg_write_data_o(reg_write_data),
		.async_rd_valid_o(async_rd_valid_o),
		.async_rd_addr_o(async_rd_bits_addr_o),
		.async_rd_data_o(async_rd_bits_data_o),
		.async_rd_ready_i(async_rd_ready_i),
		.async_frd_valid_o(async_frd_valid_o),
		.async_frd_addr_o(async_frd_bits_addr_o),
		.async_frd_data_o(async_frd_bits_data_o),
		.async_frd_ready_i(async_frd_ready_i),
		.uop_lsu_valid_rvv2lsu_o(uop_lsu_valid_rvv2lsu),
		.uop_lsu_idx_valid_rvv2lsu_o(uop_lsu_idx_valid_rvv2lsu),
		.uop_lsu_idx_addr_rvv2lsu_o(uop_lsu_idx_addr_rvv2lsu),
		.uop_lsu_idx_data_rvv2lsu_o(uop_lsu_idx_data_rvv2lsu),
		.uop_lsu_vregfile_valid_rvv2lsu_o(uop_lsu_vregfile_valid_rvv2lsu),
		.uop_lsu_vregfile_addr_rvv2lsu_o(uop_lsu_vregfile_addr_rvv2lsu),
		.uop_lsu_vregfile_data_rvv2lsu_o(uop_lsu_vregfile_data_rvv2lsu),
		.uop_lsu_v0_valid_rvv2lsu_o(uop_lsu_v0_valid_rvv2lsu),
		.uop_lsu_v0_data_rvv2lsu_o(uop_lsu_v0_data_rvv2lsu),
		.uop_lsu_ready_lsu2rvv_i(uop_lsu_ready_lsu2rvv),
		.uop_lsu_valid_lsu2rvv_i(uop_lsu_valid_lsu2rvv),
		.uop_lsu_addr_lsu2rvv_i(uop_lsu_addr_lsu2rvv),
		.uop_lsu_wdata_lsu2rvv_i(uop_lsu_wdata_lsu2rvv),
		.uop_lsu_last_lsu2rvv_i(uop_lsu_last_lsu2rvv),
		.uop_lsu_ff_tail_index_lsu2rvv_i(uop_lsu_ff_tail_index_lsu2rvv),
		.uop_lsu_ready_rvv2lsu_o(uop_lsu_ready_rvv2lsu),
		.vcsr_valid_o(vcsr_valid_o),
		.vector_csr_o(vector_csr),
		.vcsr_ready_i(vcsr_ready_i),
		.config_state_valid_o(configStateValid_o),
		.config_state_o(config_state),
		.vme_mtype_valid_o(vme_mtype_valid_o),
		.vme_mtype_data_o(vme_mtype_data_o),
		.vme_mtype_tag_o(vme_mtype_tag_o),
		.rvv_idle_o(rvv_idle_o),
		.queue_capacity_o(queue_capacity_o),
		.rd_valid_rob2rt_o(rd_valid_rob2rt_o),
		.rd_rob2rt_o(rd_rob2rt_o),
		.trap_valid_o(trap_valid_o),
		.trap_data_o(trap_data),
		.wr_vxsat_valid_o(wr_vxsat_valid_o),
		.wr_vxsat_o(wr_vxsat_o),
		.wr_fflags_valid_o(wr_fflags_valid_o),
		.wr_fflags_o(wr_fflags_o),
		.uop_vme2lsu_valid_o(vme2lsu_valid_o),
		.uop_vme2lsu_data_o(vme2lsu_bits_data_o),
		.uop_vme2lsu_ready_i(vme2lsu_ready_i),
		.uop_lsu2vme_valid_i(lsu2vme_valid_i),
		.uop_lsu2vme_data_i(lsu2vme_bits_data_i),
		.uop_lsu2vme_ready_o(lsu2vme_ready_o),
		.vmeRtVld_o(vmeRtVld_o),
		.vmeRt_o(vmeRt_o),
		.vmeRtRdy_i(1'b1)
	);
	assign vmeRt_valid_o = vmeRtVld_o;
	assign vmeRt_rob_tag_o = vmeRt_o[8209-:4];
	assign vmeRt_is_store_o = vmeRt_o[8205];
	assign vmeRt_mask_o = vmeRt_o[8204-:4];
	assign vmeRt_idx_o = vmeRt_o[8200-:4];
	assign vmeRt_data_0_o = vmeRt_o[0+:2048];
	assign vmeRt_data_1_o = vmeRt_o[2048+:2048];
	assign vmeRt_data_2_o = vmeRt_o[4096+:2048];
	assign vmeRt_data_3_o = vmeRt_o[6144+:2048];
	assign vmeRt_pc_o = vmeRt_o[8241-:32];
	assign rd_rob2rt_o_0_valid_o = rd_valid_rob2rt_o[0];
	assign rd_rob2rt_o_0_w_valid_o = rd_rob2rt_o[317];
	assign rd_rob2rt_o_0_w_index_o = rd_rob2rt_o[316-:5];
	assign rd_rob2rt_o_0_w_data_o = rd_rob2rt_o[311-:128];
	assign rd_rob2rt_o_0_w_type_o = rd_rob2rt_o[183-:2];
	assign rd_rob2rt_o_0_vd_type_o = rd_rob2rt_o[181-:32];
	assign rd_rob2rt_o_0_trap_flag_o = rd_rob2rt_o[149];
	assign rd_rob2rt_o_0_vector_csr_vl_o = rd_rob2rt_o[147-:8];
	assign rd_rob2rt_o_0_vector_csr_vstart_o = rd_rob2rt_o[139-:7];
	assign rd_rob2rt_o_0_vector_csr_ma_o = rd_rob2rt_o[132];
	assign rd_rob2rt_o_0_vector_csr_ta_o = rd_rob2rt_o[131];
	assign rd_rob2rt_o_0_vector_csr_xrm_o = rd_rob2rt_o[130-:2];
	assign rd_rob2rt_o_0_vector_csr_sew_o = rd_rob2rt_o[124-:3];
	assign rd_rob2rt_o_0_vector_csr_lmul_o = rd_rob2rt_o[121-:3];
	assign rd_rob2rt_o_0_vector_csr_lmul_orig_o = rd_rob2rt_o[118-:3];
	assign rd_rob2rt_o_0_vector_csr_vill_o = rd_rob2rt_o[148];
	assign rd_rob2rt_o_0_vxsaturate_o = rd_rob2rt_o[95-:16];
	assign rd_rob2rt_o_0_rob_tag_o = rd_rob2rt_o[323-:4];
	assign rd_rob2rt_o_0_last_uop_valid_o = rd_rob2rt_o[318];
	assign rd_rob2rt_o_0_uop_pc_o = rd_rob2rt_o[355-:32];
	assign rd_rob2rt_o_0_vector_csr_mtype_o = {8'd0, rd_rob2rt_o[112-:14], 2'd0, rd_rob2rt_o[98-:3], 3'd0, rd_rob2rt_o[114-:2]};
	assign rd_rob2rt_o_0_vector_csr_mtwiden_o = rd_rob2rt_o[114-:2];
	assign rd_rob2rt_o_0_vector_csr_tm_o = rd_rob2rt_o[112-:14];
	assign rd_rob2rt_o_0_vector_csr_tk_o = rd_rob2rt_o[98-:3];
	assign rd_rob2rt_o_0_vector_csr_altfmt_o = rd_rob2rt_o[115];
	assign rd_rob2rt_o_1_valid_o = rd_valid_rob2rt_o[1];
	assign rd_rob2rt_o_1_w_valid_o = rd_rob2rt_o[673];
	assign rd_rob2rt_o_1_w_index_o = rd_rob2rt_o[672-:5];
	assign rd_rob2rt_o_1_w_data_o = rd_rob2rt_o[667-:128];
	assign rd_rob2rt_o_1_w_type_o = rd_rob2rt_o[539-:2];
	assign rd_rob2rt_o_1_vd_type_o = rd_rob2rt_o[537-:32];
	assign rd_rob2rt_o_1_trap_flag_o = rd_rob2rt_o[505];
	assign rd_rob2rt_o_1_vector_csr_vl_o = rd_rob2rt_o[503-:8];
	assign rd_rob2rt_o_1_vector_csr_vstart_o = rd_rob2rt_o[495-:7];
	assign rd_rob2rt_o_1_vector_csr_ma_o = rd_rob2rt_o[488];
	assign rd_rob2rt_o_1_vector_csr_ta_o = rd_rob2rt_o[487];
	assign rd_rob2rt_o_1_vector_csr_xrm_o = rd_rob2rt_o[486-:2];
	assign rd_rob2rt_o_1_vector_csr_sew_o = rd_rob2rt_o[480-:3];
	assign rd_rob2rt_o_1_vector_csr_lmul_o = rd_rob2rt_o[477-:3];
	assign rd_rob2rt_o_1_vector_csr_lmul_orig_o = rd_rob2rt_o[474-:3];
	assign rd_rob2rt_o_1_vector_csr_vill_o = rd_rob2rt_o[504];
	assign rd_rob2rt_o_1_vxsaturate_o = rd_rob2rt_o[451-:16];
	assign rd_rob2rt_o_1_rob_tag_o = rd_rob2rt_o[679-:4];
	assign rd_rob2rt_o_1_last_uop_valid_o = rd_rob2rt_o[674];
	assign rd_rob2rt_o_1_uop_pc_o = rd_rob2rt_o[711-:32];
	assign rd_rob2rt_o_1_vector_csr_mtype_o = {8'd0, rd_rob2rt_o[468-:14], 2'd0, rd_rob2rt_o[454-:3], 3'd0, rd_rob2rt_o[470-:2]};
	assign rd_rob2rt_o_1_vector_csr_mtwiden_o = rd_rob2rt_o[470-:2];
	assign rd_rob2rt_o_1_vector_csr_tm_o = rd_rob2rt_o[468-:14];
	assign rd_rob2rt_o_1_vector_csr_tk_o = rd_rob2rt_o[454-:3];
	assign rd_rob2rt_o_1_vector_csr_altfmt_o = rd_rob2rt_o[471];
	assign rd_rob2rt_o_2_valid_o = rd_valid_rob2rt_o[2];
	assign rd_rob2rt_o_2_w_valid_o = rd_rob2rt_o[1029];
	assign rd_rob2rt_o_2_w_index_o = rd_rob2rt_o[1028-:5];
	assign rd_rob2rt_o_2_w_data_o = rd_rob2rt_o[1023-:128];
	assign rd_rob2rt_o_2_w_type_o = rd_rob2rt_o[895-:2];
	assign rd_rob2rt_o_2_vd_type_o = rd_rob2rt_o[893-:32];
	assign rd_rob2rt_o_2_trap_flag_o = rd_rob2rt_o[861];
	assign rd_rob2rt_o_2_vector_csr_vl_o = rd_rob2rt_o[859-:8];
	assign rd_rob2rt_o_2_vector_csr_vstart_o = rd_rob2rt_o[851-:7];
	assign rd_rob2rt_o_2_vector_csr_ma_o = rd_rob2rt_o[844];
	assign rd_rob2rt_o_2_vector_csr_ta_o = rd_rob2rt_o[843];
	assign rd_rob2rt_o_2_vector_csr_xrm_o = rd_rob2rt_o[842-:2];
	assign rd_rob2rt_o_2_vector_csr_sew_o = rd_rob2rt_o[836-:3];
	assign rd_rob2rt_o_2_vector_csr_lmul_o = rd_rob2rt_o[833-:3];
	assign rd_rob2rt_o_2_vector_csr_lmul_orig_o = rd_rob2rt_o[830-:3];
	assign rd_rob2rt_o_2_vector_csr_vill_o = rd_rob2rt_o[860];
	assign rd_rob2rt_o_2_vxsaturate_o = rd_rob2rt_o[807-:16];
	assign rd_rob2rt_o_2_rob_tag_o = rd_rob2rt_o[1035-:4];
	assign rd_rob2rt_o_2_last_uop_valid_o = rd_rob2rt_o[1030];
	assign rd_rob2rt_o_2_uop_pc_o = rd_rob2rt_o[1067-:32];
	assign rd_rob2rt_o_2_vector_csr_mtype_o = {8'd0, rd_rob2rt_o[824-:14], 2'd0, rd_rob2rt_o[810-:3], 3'd0, rd_rob2rt_o[826-:2]};
	assign rd_rob2rt_o_2_vector_csr_mtwiden_o = rd_rob2rt_o[826-:2];
	assign rd_rob2rt_o_2_vector_csr_tm_o = rd_rob2rt_o[824-:14];
	assign rd_rob2rt_o_2_vector_csr_tk_o = rd_rob2rt_o[810-:3];
	assign rd_rob2rt_o_2_vector_csr_altfmt_o = rd_rob2rt_o[827];
	assign rd_rob2rt_o_3_valid_o = rd_valid_rob2rt_o[3];
	assign rd_rob2rt_o_3_w_valid_o = rd_rob2rt_o[1385];
	assign rd_rob2rt_o_3_w_index_o = rd_rob2rt_o[1384-:5];
	assign rd_rob2rt_o_3_w_data_o = rd_rob2rt_o[1379-:128];
	assign rd_rob2rt_o_3_w_type_o = rd_rob2rt_o[1251-:2];
	assign rd_rob2rt_o_3_vd_type_o = rd_rob2rt_o[1249-:32];
	assign rd_rob2rt_o_3_trap_flag_o = rd_rob2rt_o[1217];
	assign rd_rob2rt_o_3_vector_csr_vl_o = rd_rob2rt_o[1215-:8];
	assign rd_rob2rt_o_3_vector_csr_vstart_o = rd_rob2rt_o[1207-:7];
	assign rd_rob2rt_o_3_vector_csr_ma_o = rd_rob2rt_o[1200];
	assign rd_rob2rt_o_3_vector_csr_ta_o = rd_rob2rt_o[1199];
	assign rd_rob2rt_o_3_vector_csr_xrm_o = rd_rob2rt_o[1198-:2];
	assign rd_rob2rt_o_3_vector_csr_sew_o = rd_rob2rt_o[1192-:3];
	assign rd_rob2rt_o_3_vector_csr_lmul_o = rd_rob2rt_o[1189-:3];
	assign rd_rob2rt_o_3_vector_csr_lmul_orig_o = rd_rob2rt_o[1186-:3];
	assign rd_rob2rt_o_3_vector_csr_vill_o = rd_rob2rt_o[1216];
	assign rd_rob2rt_o_3_vxsaturate_o = rd_rob2rt_o[1163-:16];
	assign rd_rob2rt_o_3_rob_tag_o = rd_rob2rt_o[1391-:4];
	assign rd_rob2rt_o_3_last_uop_valid_o = rd_rob2rt_o[1386];
	assign rd_rob2rt_o_3_uop_pc_o = rd_rob2rt_o[1423-:32];
	assign rd_rob2rt_o_3_vector_csr_mtype_o = {8'd0, rd_rob2rt_o[1180-:14], 2'd0, rd_rob2rt_o[1166-:3], 3'd0, rd_rob2rt_o[1182-:2]};
	assign rd_rob2rt_o_3_vector_csr_mtwiden_o = rd_rob2rt_o[1182-:2];
	assign rd_rob2rt_o_3_vector_csr_tm_o = rd_rob2rt_o[1180-:14];
	assign rd_rob2rt_o_3_vector_csr_tk_o = rd_rob2rt_o[1166-:3];
	assign rd_rob2rt_o_3_vector_csr_altfmt_o = rd_rob2rt_o[1183];
	assign rd_rob2rt_o_4_valid_o = rd_valid_rob2rt_o[4];
	assign rd_rob2rt_o_4_w_valid_o = rd_rob2rt_o[1741];
	assign rd_rob2rt_o_4_w_index_o = rd_rob2rt_o[1740-:5];
	assign rd_rob2rt_o_4_w_data_o = rd_rob2rt_o[1735-:128];
	assign rd_rob2rt_o_4_w_type_o = rd_rob2rt_o[1607-:2];
	assign rd_rob2rt_o_4_vd_type_o = rd_rob2rt_o[1605-:32];
	assign rd_rob2rt_o_4_trap_flag_o = rd_rob2rt_o[1573];
	assign rd_rob2rt_o_4_vector_csr_vl_o = rd_rob2rt_o[1571-:8];
	assign rd_rob2rt_o_4_vector_csr_vstart_o = rd_rob2rt_o[1563-:7];
	assign rd_rob2rt_o_4_vector_csr_ma_o = rd_rob2rt_o[1556];
	assign rd_rob2rt_o_4_vector_csr_ta_o = rd_rob2rt_o[1555];
	assign rd_rob2rt_o_4_vector_csr_xrm_o = rd_rob2rt_o[1554-:2];
	assign rd_rob2rt_o_4_vector_csr_sew_o = rd_rob2rt_o[1548-:3];
	assign rd_rob2rt_o_4_vector_csr_lmul_o = rd_rob2rt_o[1545-:3];
	assign rd_rob2rt_o_4_vector_csr_lmul_orig_o = rd_rob2rt_o[1542-:3];
	assign rd_rob2rt_o_4_vector_csr_vill_o = rd_rob2rt_o[1572];
	assign rd_rob2rt_o_4_vxsaturate_o = rd_rob2rt_o[1519-:16];
	assign rd_rob2rt_o_4_rob_tag_o = rd_rob2rt_o[1747-:4];
	assign rd_rob2rt_o_4_last_uop_valid_o = rd_rob2rt_o[1742];
	assign rd_rob2rt_o_4_uop_pc_o = rd_rob2rt_o[1779-:32];
	assign rd_rob2rt_o_4_vector_csr_mtype_o = {8'd0, rd_rob2rt_o[1536-:14], 2'd0, rd_rob2rt_o[1522-:3], 3'd0, rd_rob2rt_o[1538-:2]};
	assign rd_rob2rt_o_4_vector_csr_mtwiden_o = rd_rob2rt_o[1538-:2];
	assign rd_rob2rt_o_4_vector_csr_tm_o = rd_rob2rt_o[1536-:14];
	assign rd_rob2rt_o_4_vector_csr_tk_o = rd_rob2rt_o[1522-:3];
	assign rd_rob2rt_o_4_vector_csr_altfmt_o = rd_rob2rt_o[1539];
	assign rd_rob2rt_o_5_valid_o = rd_valid_rob2rt_o[5];
	assign rd_rob2rt_o_5_w_valid_o = rd_rob2rt_o[2097];
	assign rd_rob2rt_o_5_w_index_o = rd_rob2rt_o[2096-:5];
	assign rd_rob2rt_o_5_w_data_o = rd_rob2rt_o[2091-:128];
	assign rd_rob2rt_o_5_w_type_o = rd_rob2rt_o[1963-:2];
	assign rd_rob2rt_o_5_vd_type_o = rd_rob2rt_o[1961-:32];
	assign rd_rob2rt_o_5_trap_flag_o = rd_rob2rt_o[1929];
	assign rd_rob2rt_o_5_vector_csr_vl_o = rd_rob2rt_o[1927-:8];
	assign rd_rob2rt_o_5_vector_csr_vstart_o = rd_rob2rt_o[1919-:7];
	assign rd_rob2rt_o_5_vector_csr_ma_o = rd_rob2rt_o[1912];
	assign rd_rob2rt_o_5_vector_csr_ta_o = rd_rob2rt_o[1911];
	assign rd_rob2rt_o_5_vector_csr_xrm_o = rd_rob2rt_o[1910-:2];
	assign rd_rob2rt_o_5_vector_csr_sew_o = rd_rob2rt_o[1904-:3];
	assign rd_rob2rt_o_5_vector_csr_lmul_o = rd_rob2rt_o[1901-:3];
	assign rd_rob2rt_o_5_vector_csr_lmul_orig_o = rd_rob2rt_o[1898-:3];
	assign rd_rob2rt_o_5_vector_csr_vill_o = rd_rob2rt_o[1928];
	assign rd_rob2rt_o_5_vxsaturate_o = rd_rob2rt_o[1875-:16];
	assign rd_rob2rt_o_5_rob_tag_o = rd_rob2rt_o[2103-:4];
	assign rd_rob2rt_o_5_last_uop_valid_o = rd_rob2rt_o[2098];
	assign rd_rob2rt_o_5_uop_pc_o = rd_rob2rt_o[2135-:32];
	assign rd_rob2rt_o_5_vector_csr_mtype_o = {8'd0, rd_rob2rt_o[1892-:14], 2'd0, rd_rob2rt_o[1878-:3], 3'd0, rd_rob2rt_o[1894-:2]};
	assign rd_rob2rt_o_5_vector_csr_mtwiden_o = rd_rob2rt_o[1894-:2];
	assign rd_rob2rt_o_5_vector_csr_tm_o = rd_rob2rt_o[1892-:14];
	assign rd_rob2rt_o_5_vector_csr_tk_o = rd_rob2rt_o[1878-:3];
	assign rd_rob2rt_o_5_vector_csr_altfmt_o = rd_rob2rt_o[1895];
	assign trap_bits_rob_tag_o = trap_data[62-:4];
	assign trap_bits_pc_o = trap_data[58-:32];
	assign trap_bits_opcode_o = trap_data[26-:2];
	assign trap_bits_bits_o = trap_data[24-:25];
	assign inst_0_ready_o = inst_ready[0];
	assign inst_1_ready_o = inst_ready[1];
	assign inst_2_ready_o = inst_ready[2];
	assign inst_3_ready_o = inst_ready[3];
	assign rd_0_valid_o = reg_write_valid[0];
	assign rd_0_bits_addr_o = reg_write_addr[0+:5];
	assign rd_0_bits_data_o = reg_write_data[0+:32];
	assign rd_1_valid_o = reg_write_valid[1];
	assign rd_1_bits_addr_o = reg_write_addr[5+:5];
	assign rd_1_bits_data_o = reg_write_data[32+:32];
	assign rd_2_valid_o = reg_write_valid[2];
	assign rd_2_bits_addr_o = reg_write_addr[10+:5];
	assign rd_2_bits_data_o = reg_write_data[64+:32];
	assign rd_3_valid_o = reg_write_valid[3];
	assign rd_3_bits_addr_o = reg_write_addr[15+:5];
	assign rd_3_bits_data_o = reg_write_data[96+:32];
	assign vmeMtypeWb_0_valid_o = vme_mtype_valid_o[0];
	assign vmeMtypeWb_0_bits_data_o = vme_mtype_data_o[0+:32];
	assign vmeMtypeWb_0_bits_rob_tag_o = vme_mtype_tag_o[0+:4];
	assign vmeMtypeWb_1_valid_o = vme_mtype_valid_o[1];
	assign vmeMtypeWb_1_bits_data_o = vme_mtype_data_o[32+:32];
	assign vmeMtypeWb_1_bits_rob_tag_o = vme_mtype_tag_o[4+:4];
	assign vmeMtypeWb_2_valid_o = vme_mtype_valid_o[2];
	assign vmeMtypeWb_2_bits_data_o = vme_mtype_data_o[64+:32];
	assign vmeMtypeWb_2_bits_rob_tag_o = vme_mtype_tag_o[8+:4];
	assign vmeMtypeWb_3_valid_o = vme_mtype_valid_o[3];
	assign vmeMtypeWb_3_bits_data_o = vme_mtype_data_o[96+:32];
	assign vmeMtypeWb_3_bits_rob_tag_o = vme_mtype_tag_o[12+:4];
	assign configVl_o = config_state[51-:8];
	assign configVstart_o = config_state[43-:7];
	assign configMa_o = config_state[36];
	assign configTa_o = config_state[35];
	assign configXrm_o = config_state[34-:2];
	assign configSew_o = config_state[28-:3];
	assign configLmul_o = config_state[25-:3];
	assign configLmulOrig_o = config_state[22-:3];
	assign configVill_o = config_state[52];
	assign configAltfmt_o = config_state[19];
	assign configMtype_o = {8'd0, config_state[16-:14], 2'd0, config_state[2-:3], 3'd0, config_state[18-:2]};
endmodule
