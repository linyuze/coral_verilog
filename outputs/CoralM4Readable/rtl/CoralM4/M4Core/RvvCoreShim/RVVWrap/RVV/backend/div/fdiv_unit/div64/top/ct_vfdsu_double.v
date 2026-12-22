// 直接子实例  ct_vfdsu_prepare ×1   ct_vfdsu_srt ×1   ct_vfdsu_round ×1   ct_vfdsu_pack ×1
// CoralNPU M4 | ct_vfdsu_double | SV → Verilog
module ct_vfdsu_double (
	cp0_vfpu_icg_en_i,
	cp0_yy_clk_en_i,
	cpurst_b_i,
	ex1_div_i,
	ex1_double_i,
	ex1_pipedown_i,
	ex1_scalar_i,
	ex1_single_i,
	ex1_half_i,
	ex1_bfloat_i,
	ex1_sqrt_i,
	ex1_src0_i,
	ex1_src1_i,
	ex1_static_rm_i,
	ex2_pipedown_i,
	ex2_srt_first_round_i,
	ex3_pipedown_i,
	ex4_out_expt_o,
	ex4_out_result_o,
	forever_cpuclk_i,
	pad_yy_icg_scan_en_i,
	srt_ctrl_rem_zero_o,
	srt_ctrl_skip_srt_o,
	srt_secd_round_i,
	srt_sm_on_i,
	vfpu_yy_xx_dqnan_i,
	vfpu_yy_xx_rm_i
);
	input wire cp0_vfpu_icg_en_i;  // 输入 cp vfpu 时钟门控 使能
	input wire cp0_yy_clk_en_i;  // 输入 cp yy 时钟 使能
	input wire cpurst_b_i;  // 输入 b
	input wire ex1_div_i;  // 输入 ex 除法
	input wire ex1_double_i;  // 输入 ex
	input wire ex1_pipedown_i;  // 输入 ex
	input wire ex1_scalar_i;  // 输入 ex 标量
	input wire ex1_single_i;  // 输入 ex
	input wire ex1_half_i;  // 输入 ex half
	input wire ex1_bfloat_i;  // 输入 ex
	input wire ex1_sqrt_i;  // 输入 ex 开方
	input wire [63:0] ex1_src0_i;  // 输入 ex 源
	input wire [63:0] ex1_src1_i;  // 输入 ex 源
	input wire [2:0] ex1_static_rm_i;  // 输入 ex rm
	input wire ex2_pipedown_i;  // 输入 ex
	input wire ex2_srt_first_round_i;  // 输入 ex srt first round
	input wire ex3_pipedown_i;  // 输入 ex
	input wire forever_cpuclk_i;  // 输入 forever_cpuclk
	input wire pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	input wire srt_secd_round_i;  // 输入 srt secd round
	input wire srt_sm_on_i;  // 输入 srt sm on
	input wire vfpu_yy_xx_dqnan_i;  // 输入 vfpu yy xx dqnan
	input wire [2:0] vfpu_yy_xx_rm_i;  // 输入 vfpu yy xx rm
	output wire [4:0] ex4_out_expt_o;  // 输出 ex out expt
	output wire [63:0] ex4_out_result_o;  // 输出 ex out
	output wire srt_ctrl_rem_zero_o;  // 输出 srt 控制 rem 零
	output wire srt_ctrl_skip_srt_o;  // 输出 srt 控制 skip srt
	wire [52:0] ex1_divisor;
	wire [59:0] ex1_remainder;
	wire [57:0] total_qt_rt_58;
	wire vfdsu_ex2_div;
	wire vfdsu_ex2_double;
	wire vfdsu_ex2_dz;
	wire [12:0] vfdsu_ex2_expnt_add0;
	wire [12:0] vfdsu_ex2_expnt_add1;
	wire vfdsu_ex2_nv;
	wire vfdsu_ex2_of_rm_lfn;
	wire vfdsu_ex2_op0_norm;
	wire vfdsu_ex2_op1_norm;
	wire [51:0] vfdsu_ex2_qnan_f;
	wire vfdsu_ex2_qnan_sign;
	wire vfdsu_ex2_result_inf;
	wire vfdsu_ex2_result_qnan;
	wire vfdsu_ex2_result_sign;
	wire vfdsu_ex2_result_zero;
	wire [2:0] vfdsu_ex2_rm;
	wire vfdsu_ex2_single;
	wire vfdsu_ex2_half;
	wire vfdsu_ex2_bfloat;
	wire vfdsu_ex2_sqrt;
	wire vfdsu_ex2_srt_skip;
	wire [12:0] vfdsu_ex3_doub_expnt_rst;
	wire vfdsu_ex3_double;
	wire vfdsu_ex3_dz;
	wire [12:0] vfdsu_ex3_half_expnt_rst;
	wire [12:0] vfdsu_ex3_bfloat_expnt_rst;
	wire vfdsu_ex3_id_srt_skip;
	wire vfdsu_ex3_nv;
	wire vfdsu_ex3_of;
	wire vfdsu_ex3_potnt_of;
	wire vfdsu_ex3_potnt_uf;
	wire [51:0] vfdsu_ex3_qnan_f;
	wire vfdsu_ex3_qnan_sign;
	wire vfdsu_ex3_rem_sign;
	wire vfdsu_ex3_rem_zero;
	wire [52:0] vfdsu_ex3_result_denorm_round_add_num;
	wire vfdsu_ex3_result_inf;
	wire vfdsu_ex3_result_lfn;
	wire vfdsu_ex3_result_qnan;
	wire vfdsu_ex3_result_sign;
	wire vfdsu_ex3_result_zero;
	wire [2:0] vfdsu_ex3_rm;
	wire vfdsu_ex3_rslt_denorm;
	wire [8:0] vfdsu_ex3_sing_expnt_rst;
	wire vfdsu_ex3_single;
	wire vfdsu_ex3_half;
	wire vfdsu_ex3_bfloat;
	wire vfdsu_ex3_uf;
	wire vfdsu_ex4_denorm_to_tiny_frac;
	wire vfdsu_ex4_double;
	wire vfdsu_ex4_dz;
	wire [12:0] vfdsu_ex4_expnt_rst;
	wire [54:0] vfdsu_ex4_frac;
	wire vfdsu_ex4_nv;
	wire vfdsu_ex4_nx;
	wire vfdsu_ex4_of;
	wire vfdsu_ex4_of_rst_lfn;
	wire [1:0] vfdsu_ex4_potnt_norm;
	wire vfdsu_ex4_potnt_of;
	wire vfdsu_ex4_potnt_uf;
	wire [51:0] vfdsu_ex4_qnan_f;
	wire vfdsu_ex4_qnan_sign;
	wire vfdsu_ex4_result_inf;
	wire vfdsu_ex4_result_lfn;
	wire vfdsu_ex4_result_nor;
	wire vfdsu_ex4_result_qnan;
	wire vfdsu_ex4_result_sign;
	wire vfdsu_ex4_result_zero;
	wire vfdsu_ex4_rslt_denorm;
	wire vfdsu_ex4_single;
	wire vfdsu_ex4_half;
	wire vfdsu_ex4_bfloat;
	wire vfdsu_ex4_uf;
	ct_vfdsu_prepare x_ct_vfdsu_prepare(
		.cp0_vfpu_icg_en_i(cp0_vfpu_icg_en_i),
		.cp0_yy_clk_en_i(cp0_yy_clk_en_i),
		.cpurst_b_i(cpurst_b_i),
		.ex1_div_i(ex1_div_i),
		.ex1_divisor_o(ex1_divisor),
		.ex1_double_i(ex1_double_i),
		.ex1_pipedown_i(ex1_pipedown_i),
		.ex1_remainder_o(ex1_remainder),
		.ex1_scalar_i(ex1_scalar_i),
		.ex1_single_i(ex1_single_i),
		.ex1_half_i(ex1_half_i),
		.ex1_bfloat_i(ex1_bfloat_i),
		.ex1_sqrt_i(ex1_sqrt_i),
		.ex1_src0_i(ex1_src0_i),
		.ex1_src1_i(ex1_src1_i),
		.ex1_static_rm_i(ex1_static_rm_i),
		.forever_cpuclk_i(forever_cpuclk_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i),
		.vfdsu_ex2_div_o(vfdsu_ex2_div),
		.vfdsu_ex2_double_o(vfdsu_ex2_double),
		.vfdsu_ex2_dz_o(vfdsu_ex2_dz),
		.vfdsu_ex2_expnt_add0_o(vfdsu_ex2_expnt_add0),
		.vfdsu_ex2_expnt_add1_o(vfdsu_ex2_expnt_add1),
		.vfdsu_ex2_nv_o(vfdsu_ex2_nv),
		.vfdsu_ex2_of_rm_lfn_o(vfdsu_ex2_of_rm_lfn),
		.vfdsu_ex2_op0_norm_o(vfdsu_ex2_op0_norm),
		.vfdsu_ex2_op1_norm_o(vfdsu_ex2_op1_norm),
		.vfdsu_ex2_qnan_f_o(vfdsu_ex2_qnan_f),
		.vfdsu_ex2_qnan_sign_o(vfdsu_ex2_qnan_sign),
		.vfdsu_ex2_result_inf_o(vfdsu_ex2_result_inf),
		.vfdsu_ex2_result_qnan_o(vfdsu_ex2_result_qnan),
		.vfdsu_ex2_result_sign_o(vfdsu_ex2_result_sign),
		.vfdsu_ex2_result_zero_o(vfdsu_ex2_result_zero),
		.vfdsu_ex2_rm_o(vfdsu_ex2_rm),
		.vfdsu_ex2_single_o(vfdsu_ex2_single),
		.vfdsu_ex2_half_o(vfdsu_ex2_half),
		.vfdsu_ex2_bfloat_o(vfdsu_ex2_bfloat),
		.vfdsu_ex2_sqrt_o(vfdsu_ex2_sqrt),
		.vfdsu_ex2_srt_skip_o(vfdsu_ex2_srt_skip),
		.vfpu_yy_xx_dqnan_i(vfpu_yy_xx_dqnan_i),
		.vfpu_yy_xx_rm_i(vfpu_yy_xx_rm_i)
	);
	ct_vfdsu_srt x_ct_vfdsu_srt(
		.cp0_vfpu_icg_en_i(cp0_vfpu_icg_en_i),
		.cp0_yy_clk_en_i(cp0_yy_clk_en_i),
		.cpurst_b_i(cpurst_b_i),
		.ex1_div_i(ex1_div_i),
		.ex1_divisor_i(ex1_divisor),
		.ex1_pipedown_i(ex1_pipedown_i),
		.ex1_remainder_i(ex1_remainder),
		.ex1_sqrt_i(ex1_sqrt_i),
		.ex2_pipedown_i(ex2_pipedown_i),
		.ex2_srt_first_round_i(ex2_srt_first_round_i),
		.forever_cpuclk_i(forever_cpuclk_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i),
		.srt_ctrl_rem_zero_o(srt_ctrl_rem_zero_o),
		.srt_ctrl_skip_srt_o(srt_ctrl_skip_srt_o),
		.srt_secd_round_i(srt_secd_round_i),
		.srt_sm_on_i(srt_sm_on_i),
		.total_qt_rt_58_o(total_qt_rt_58),
		.vfdsu_ex2_div_i(vfdsu_ex2_div),
		.vfdsu_ex2_double_i(vfdsu_ex2_double),
		.vfdsu_ex2_dz_i(vfdsu_ex2_dz),
		.vfdsu_ex2_expnt_add0_i(vfdsu_ex2_expnt_add0),
		.vfdsu_ex2_expnt_add1_i(vfdsu_ex2_expnt_add1),
		.vfdsu_ex2_nv_i(vfdsu_ex2_nv),
		.vfdsu_ex2_of_rm_lfn_i(vfdsu_ex2_of_rm_lfn),
		.vfdsu_ex2_op0_norm_i(vfdsu_ex2_op0_norm),
		.vfdsu_ex2_op1_norm_i(vfdsu_ex2_op1_norm),
		.vfdsu_ex2_qnan_f_i(vfdsu_ex2_qnan_f),
		.vfdsu_ex2_qnan_sign_i(vfdsu_ex2_qnan_sign),
		.vfdsu_ex2_result_inf_i(vfdsu_ex2_result_inf),
		.vfdsu_ex2_result_qnan_i(vfdsu_ex2_result_qnan),
		.vfdsu_ex2_result_sign_i(vfdsu_ex2_result_sign),
		.vfdsu_ex2_result_zero_i(vfdsu_ex2_result_zero),
		.vfdsu_ex2_rm_i(vfdsu_ex2_rm),
		.vfdsu_ex2_single_i(vfdsu_ex2_single),
		.vfdsu_ex2_half_i(vfdsu_ex2_half),
		.vfdsu_ex2_bfloat_i(vfdsu_ex2_bfloat),
		.vfdsu_ex2_sqrt_i(vfdsu_ex2_sqrt),
		.vfdsu_ex2_srt_skip_i(vfdsu_ex2_srt_skip),
		.vfdsu_ex3_doub_expnt_rst_o(vfdsu_ex3_doub_expnt_rst),
		.vfdsu_ex3_double_o(vfdsu_ex3_double),
		.vfdsu_ex3_dz_o(vfdsu_ex3_dz),
		.vfdsu_ex3_half_expnt_rst_o(vfdsu_ex3_half_expnt_rst),
		.vfdsu_ex3_bfloat_expnt_rst_o(vfdsu_ex3_bfloat_expnt_rst),
		.vfdsu_ex3_id_srt_skip_o(vfdsu_ex3_id_srt_skip),
		.vfdsu_ex3_nv_o(vfdsu_ex3_nv),
		.vfdsu_ex3_of_o(vfdsu_ex3_of),
		.vfdsu_ex3_potnt_of_o(vfdsu_ex3_potnt_of),
		.vfdsu_ex3_potnt_uf_o(vfdsu_ex3_potnt_uf),
		.vfdsu_ex3_qnan_f_o(vfdsu_ex3_qnan_f),
		.vfdsu_ex3_qnan_sign_o(vfdsu_ex3_qnan_sign),
		.vfdsu_ex3_rem_sign_o(vfdsu_ex3_rem_sign),
		.vfdsu_ex3_rem_zero_o(vfdsu_ex3_rem_zero),
		.vfdsu_ex3_result_denorm_round_add_num_o(vfdsu_ex3_result_denorm_round_add_num),
		.vfdsu_ex3_result_inf_o(vfdsu_ex3_result_inf),
		.vfdsu_ex3_result_lfn_o(vfdsu_ex3_result_lfn),
		.vfdsu_ex3_result_qnan_o(vfdsu_ex3_result_qnan),
		.vfdsu_ex3_result_sign_o(vfdsu_ex3_result_sign),
		.vfdsu_ex3_result_zero_o(vfdsu_ex3_result_zero),
		.vfdsu_ex3_rm_o(vfdsu_ex3_rm),
		.vfdsu_ex3_rslt_denorm_o(vfdsu_ex3_rslt_denorm),
		.vfdsu_ex3_sing_expnt_rst_o(vfdsu_ex3_sing_expnt_rst),
		.vfdsu_ex3_single_o(vfdsu_ex3_single),
		.vfdsu_ex3_half_o(vfdsu_ex3_half),
		.vfdsu_ex3_bfloat_o(vfdsu_ex3_bfloat),
		.vfdsu_ex3_uf_o(vfdsu_ex3_uf)
	);
	ct_vfdsu_round x_ct_vfdsu_round(
		.cp0_vfpu_icg_en_i(cp0_vfpu_icg_en_i),
		.cp0_yy_clk_en_i(cp0_yy_clk_en_i),
		.cpurst_b_i(cpurst_b_i),
		.ex3_pipedown_i(ex3_pipedown_i),
		.forever_cpuclk_i(forever_cpuclk_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i),
		.total_qt_rt_58_i(total_qt_rt_58),
		.vfdsu_ex2_of_rm_lfn_i(vfdsu_ex2_of_rm_lfn),
		.vfdsu_ex3_doub_expnt_rst_i(vfdsu_ex3_doub_expnt_rst),
		.vfdsu_ex3_double_i(vfdsu_ex3_double),
		.vfdsu_ex3_dz_i(vfdsu_ex3_dz),
		.vfdsu_ex3_half_expnt_rst_i(vfdsu_ex3_half_expnt_rst),
		.vfdsu_ex3_bfloat_expnt_rst_i(vfdsu_ex3_bfloat_expnt_rst),
		.vfdsu_ex3_id_srt_skip_i(vfdsu_ex3_id_srt_skip),
		.vfdsu_ex3_nv_i(vfdsu_ex3_nv),
		.vfdsu_ex3_of_i(vfdsu_ex3_of),
		.vfdsu_ex3_potnt_of_i(vfdsu_ex3_potnt_of),
		.vfdsu_ex3_potnt_uf_i(vfdsu_ex3_potnt_uf),
		.vfdsu_ex3_qnan_f_i(vfdsu_ex3_qnan_f),
		.vfdsu_ex3_qnan_sign_i(vfdsu_ex3_qnan_sign),
		.vfdsu_ex3_rem_sign_i(vfdsu_ex3_rem_sign),
		.vfdsu_ex3_rem_zero_i(vfdsu_ex3_rem_zero),
		.vfdsu_ex3_result_denorm_round_add_num_i(vfdsu_ex3_result_denorm_round_add_num),
		.vfdsu_ex3_result_inf_i(vfdsu_ex3_result_inf),
		.vfdsu_ex3_result_lfn_i(vfdsu_ex3_result_lfn),
		.vfdsu_ex3_result_qnan_i(vfdsu_ex3_result_qnan),
		.vfdsu_ex3_result_sign_i(vfdsu_ex3_result_sign),
		.vfdsu_ex3_result_zero_i(vfdsu_ex3_result_zero),
		.vfdsu_ex3_rm_i(vfdsu_ex3_rm),
		.vfdsu_ex3_rslt_denorm_i(vfdsu_ex3_rslt_denorm),
		.vfdsu_ex3_sing_expnt_rst_i(vfdsu_ex3_sing_expnt_rst),
		.vfdsu_ex3_single_i(vfdsu_ex3_single),
		.vfdsu_ex3_half_i(vfdsu_ex3_half),
		.vfdsu_ex3_bfloat_i(vfdsu_ex3_bfloat),
		.vfdsu_ex3_uf_i(vfdsu_ex3_uf),
		.vfdsu_ex4_denorm_to_tiny_frac_o(vfdsu_ex4_denorm_to_tiny_frac),
		.vfdsu_ex4_double_o(vfdsu_ex4_double),
		.vfdsu_ex4_dz_o(vfdsu_ex4_dz),
		.vfdsu_ex4_expnt_rst_o(vfdsu_ex4_expnt_rst),
		.vfdsu_ex4_frac_o(vfdsu_ex4_frac),
		.vfdsu_ex4_nv_o(vfdsu_ex4_nv),
		.vfdsu_ex4_nx_o(vfdsu_ex4_nx),
		.vfdsu_ex4_of_o(vfdsu_ex4_of),
		.vfdsu_ex4_of_rst_lfn_o(vfdsu_ex4_of_rst_lfn),
		.vfdsu_ex4_potnt_norm_o(vfdsu_ex4_potnt_norm),
		.vfdsu_ex4_potnt_of_o(vfdsu_ex4_potnt_of),
		.vfdsu_ex4_potnt_uf_o(vfdsu_ex4_potnt_uf),
		.vfdsu_ex4_qnan_f_o(vfdsu_ex4_qnan_f),
		.vfdsu_ex4_qnan_sign_o(vfdsu_ex4_qnan_sign),
		.vfdsu_ex4_result_inf_o(vfdsu_ex4_result_inf),
		.vfdsu_ex4_result_lfn_o(vfdsu_ex4_result_lfn),
		.vfdsu_ex4_result_nor_o(vfdsu_ex4_result_nor),
		.vfdsu_ex4_result_qnan_o(vfdsu_ex4_result_qnan),
		.vfdsu_ex4_result_sign_o(vfdsu_ex4_result_sign),
		.vfdsu_ex4_result_zero_o(vfdsu_ex4_result_zero),
		.vfdsu_ex4_rslt_denorm_o(vfdsu_ex4_rslt_denorm),
		.vfdsu_ex4_single_o(vfdsu_ex4_single),
		.vfdsu_ex4_half_o(vfdsu_ex4_half),
		.vfdsu_ex4_bfloat_o(vfdsu_ex4_bfloat),
		.vfdsu_ex4_uf_o(vfdsu_ex4_uf)
	);
	ct_vfdsu_pack x_ct_vfdsu_pack(
		.ex4_out_expt_o(ex4_out_expt_o),
		.ex4_out_result_o(ex4_out_result_o),
		.vfdsu_ex4_denorm_to_tiny_frac_i(vfdsu_ex4_denorm_to_tiny_frac),
		.vfdsu_ex4_double_i(vfdsu_ex4_double),
		.vfdsu_ex4_dz_i(vfdsu_ex4_dz),
		.vfdsu_ex4_expnt_rst_i(vfdsu_ex4_expnt_rst),
		.vfdsu_ex4_frac_i(vfdsu_ex4_frac),
		.vfdsu_ex4_nv_i(vfdsu_ex4_nv),
		.vfdsu_ex4_nx_i(vfdsu_ex4_nx),
		.vfdsu_ex4_of_i(vfdsu_ex4_of),
		.vfdsu_ex4_of_rst_lfn_i(vfdsu_ex4_of_rst_lfn),
		.vfdsu_ex4_potnt_norm_i(vfdsu_ex4_potnt_norm),
		.vfdsu_ex4_potnt_of_i(vfdsu_ex4_potnt_of),
		.vfdsu_ex4_potnt_uf_i(vfdsu_ex4_potnt_uf),
		.vfdsu_ex4_qnan_f_i(vfdsu_ex4_qnan_f),
		.vfdsu_ex4_qnan_sign_i(vfdsu_ex4_qnan_sign),
		.vfdsu_ex4_result_inf_i(vfdsu_ex4_result_inf),
		.vfdsu_ex4_result_lfn_i(vfdsu_ex4_result_lfn),
		.vfdsu_ex4_result_nor_i(vfdsu_ex4_result_nor),
		.vfdsu_ex4_result_qnan_i(vfdsu_ex4_result_qnan),
		.vfdsu_ex4_result_sign_i(vfdsu_ex4_result_sign),
		.vfdsu_ex4_result_zero_i(vfdsu_ex4_result_zero),
		.vfdsu_ex4_rslt_denorm_i(vfdsu_ex4_rslt_denorm),
		.vfdsu_ex4_single_i(vfdsu_ex4_single),
		.vfdsu_ex4_half_i(vfdsu_ex4_half),
		.vfdsu_ex4_bfloat_i(vfdsu_ex4_bfloat),
		.vfdsu_ex4_uf_i(vfdsu_ex4_uf)
	);
endmodule
