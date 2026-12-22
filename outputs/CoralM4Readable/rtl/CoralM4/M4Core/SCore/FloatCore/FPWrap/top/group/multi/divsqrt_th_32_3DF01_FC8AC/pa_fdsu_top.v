// 直接子实例  6 个，按下方实例名查找
// CoralNPU M4 | pa_fdsu_top | SV → Verilog
module pa_fdsu_top (
	cp0_fpu_icg_en_i,
	cp0_fpu_xx_dqnan_i,
	cp0_yy_clk_en_i,
	cpurst_b_i,
	ctrl_fdsu_ex1_sel_i,
	ctrl_xx_ex1_cmplt_dp_i,
	ctrl_xx_ex1_inst_vld_i,
	ctrl_xx_ex1_stall_i,
	ctrl_xx_ex1_warm_up_i,
	ctrl_xx_ex2_warm_up_i,
	ctrl_xx_ex3_warm_up_i,
	dp_xx_ex1_cnan_i,
	dp_xx_ex1_id_i,
	dp_xx_ex1_inf_i,
	dp_xx_ex1_qnan_i,
	dp_xx_ex1_rm_i,
	dp_xx_ex1_snan_i,
	dp_xx_ex1_zero_i,
	fdsu_fpu_debug_info_o,
	fdsu_fpu_ex1_cmplt_o,
	fdsu_fpu_ex1_cmplt_dp_o,
	fdsu_fpu_ex1_fflags_o,
	fdsu_fpu_ex1_special_sel_o,
	fdsu_fpu_ex1_special_sign_o,
	fdsu_fpu_ex1_stall_o,
	fdsu_fpu_no_op_o,
	fdsu_frbus_data_o,
	fdsu_frbus_fflags_o,
	fdsu_frbus_freg_o,
	fdsu_frbus_wb_vld_o,
	forever_cpuclk_i,
	frbus_fdsu_wb_grant_i,
	idu_fpu_ex1_dst_freg_i,
	idu_fpu_ex1_eu_sel_i,
	idu_fpu_ex1_func_i,
	idu_fpu_ex1_srcf0_i,
	idu_fpu_ex1_srcf1_i,
	pad_yy_icg_scan_en_i,
	rtu_xx_ex1_cancel_i,
	rtu_xx_ex2_cancel_i,
	rtu_yy_xx_async_flush_i,
	rtu_yy_xx_flush_i
);
	input wire cp0_fpu_icg_en_i;  // 输入 cp fpu 时钟门控 使能
	input wire cp0_fpu_xx_dqnan_i;  // 输入 cp fpu xx dqnan
	input wire cp0_yy_clk_en_i;  // 输入 cp yy 时钟 使能
	input wire cpurst_b_i;  // 输入 b
	input wire ctrl_fdsu_ex1_sel_i;  // 输入 控制 fdsu ex 选择
	input wire ctrl_xx_ex1_cmplt_dp_i;  // 输入 控制 xx ex cmplt dp
	input wire ctrl_xx_ex1_inst_vld_i;  // 输入 控制 xx ex 指令 vld
	input wire ctrl_xx_ex1_stall_i;  // 输入 控制 xx ex 停顿
	input wire ctrl_xx_ex1_warm_up_i;  // 输入 控制 xx ex warm up
	input wire ctrl_xx_ex2_warm_up_i;  // 输入 控制 xx ex warm up
	input wire ctrl_xx_ex3_warm_up_i;  // 输入 控制 xx ex warm up
	input wire [2:0] dp_xx_ex1_cnan_i;  // 输入 dp xx ex cnan
	input wire [2:0] dp_xx_ex1_id_i;  // 输入 dp xx ex 编号
	input wire [2:0] dp_xx_ex1_inf_i;  // 输入 dp xx ex inf
	input wire [2:0] dp_xx_ex1_qnan_i;  // 输入 dp xx ex qnan
	input wire [2:0] dp_xx_ex1_rm_i;  // 输入 dp xx ex rm
	input wire [2:0] dp_xx_ex1_snan_i;  // 输入 dp xx ex snan
	input wire [2:0] dp_xx_ex1_zero_i;  // 输入 dp xx ex 零
	input wire forever_cpuclk_i;  // 输入 forever_cpuclk
	input wire frbus_fdsu_wb_grant_i;  // 输入 frbus fdsu wb 授权
	input wire [4:0] idu_fpu_ex1_dst_freg_i;  // 输入 idu fpu ex 目的 浮点寄存器堆
	input wire [2:0] idu_fpu_ex1_eu_sel_i;  // 输入 idu fpu ex eu 选择
	input wire [9:0] idu_fpu_ex1_func_i;  // 输入 idu fpu ex func
	input wire [31:0] idu_fpu_ex1_srcf0_i;  // 输入 idu fpu ex srcf
	input wire [31:0] idu_fpu_ex1_srcf1_i;  // 输入 idu fpu ex srcf
	input wire pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	input wire rtu_xx_ex1_cancel_i;  // 输入 rtu xx ex
	input wire rtu_xx_ex2_cancel_i;  // 输入 rtu xx ex
	input wire rtu_yy_xx_async_flush_i;  // 输入 rtu yy xx async 冲刷
	input wire rtu_yy_xx_flush_i;  // 输入 rtu yy xx 冲刷
	output wire [4:0] fdsu_fpu_debug_info_o;  // 输出 fdsu fpu 调试 info
	output wire fdsu_fpu_ex1_cmplt_o;  // 输出 fdsu fpu ex cmplt
	output wire fdsu_fpu_ex1_cmplt_dp_o;  // 输出 fdsu fpu ex cmplt dp
	output wire [4:0] fdsu_fpu_ex1_fflags_o;  // 输出 fdsu fpu ex
	output wire [7:0] fdsu_fpu_ex1_special_sel_o;  // 输出 fdsu fpu ex 选择
	output wire [3:0] fdsu_fpu_ex1_special_sign_o;  // 输出 fdsu fpu ex 符号
	output wire fdsu_fpu_ex1_stall_o;  // 输出 fdsu fpu ex 停顿
	output wire fdsu_fpu_no_op_o;  // 输出 fdsu fpu no 操作码
	output wire [31:0] fdsu_frbus_data_o;  // 输出 fdsu frbus 数据
	output wire [4:0] fdsu_frbus_fflags_o;  // 输出 fdsu frbus
	output wire [4:0] fdsu_frbus_freg_o;  // 输出 fdsu frbus 浮点寄存器堆
	output wire fdsu_frbus_wb_vld_o;  // 输出 fdsu frbus wb vld
	wire ex1_div;
	wire [23:0] ex1_divisor;
	wire [12:0] ex1_expnt_adder_op0;
	wire [12:0] ex1_expnt_adder_op1;
	wire ex1_of_result_lfn;
	wire ex1_op0_id;
	wire ex1_op0_norm;
	wire ex1_op0_sign;
	wire ex1_op1_id;
	wire ex1_op1_id_vld;
	wire ex1_op1_norm;
	wire ex1_op1_sel;
	wire [12:0] ex1_oper_id_expnt;
	wire [12:0] ex1_oper_id_expnt_f;
	wire [51:0] ex1_oper_id_frac;
	wire [51:0] ex1_oper_id_frac_f;
	wire ex1_pipedown;
	wire ex1_pipedown_gate;
	wire [31:0] ex1_remainder;
	wire ex1_result_sign;
	wire [2:0] ex1_rm;
	wire ex1_save_op0;
	wire ex1_save_op0_gate;
	wire ex1_sqrt;
	wire ex1_srt_skip;
	wire [9:0] ex2_expnt_adder_op0;
	wire ex2_of;
	wire ex2_pipe_clk;
	wire ex2_pipedown;
	wire ex2_potnt_of;
	wire ex2_potnt_uf;
	wire ex2_result_inf;
	wire ex2_result_lfn;
	wire ex2_rslt_denorm;
	wire [9:0] ex2_srt_expnt_rst;
	wire ex2_srt_first_round;
	wire ex2_uf;
	wire ex2_uf_srt_skip;
	wire [9:0] ex3_expnt_adjust_result;
	wire [25:0] ex3_frac_final_rst;
	wire ex3_pipedown;
	wire ex3_rslt_denorm;
	wire fdsu_ex1_sel;
	wire fdsu_ex3_id_srt_skip;
	wire fdsu_ex3_rem_sign;
	wire fdsu_ex3_rem_zero;
	wire [23:0] fdsu_ex3_result_denorm_round_add_num;
	wire fdsu_ex4_denorm_to_tiny_frac;
	wire [25:0] fdsu_ex4_frac;
	wire fdsu_ex4_nx;
	wire [1:0] fdsu_ex4_potnt_norm;
	wire fdsu_ex4_result_nor;
	wire fdsu_yy_div;
	wire [9:0] fdsu_yy_expnt_rst;
	wire fdsu_yy_of;
	wire fdsu_yy_of_rm_lfn;
	wire fdsu_yy_op0_norm;
	wire fdsu_yy_op1_norm;
	wire fdsu_yy_potnt_of;
	wire fdsu_yy_potnt_uf;
	wire fdsu_yy_result_inf;
	wire fdsu_yy_result_lfn;
	wire fdsu_yy_result_sign;
	wire [2:0] fdsu_yy_rm;
	wire fdsu_yy_rslt_denorm;
	wire fdsu_yy_sqrt;
	wire fdsu_yy_uf;
	wire [4:0] fdsu_yy_wb_freg;
	wire srt_remainder_zero;
	wire srt_sm_on;
	wire [29:0] total_qt_rt_30;
	pa_fdsu_special x_pa_fdsu_special(
		.cp0_fpu_xx_dqnan_i(cp0_fpu_xx_dqnan_i),
		.dp_xx_ex1_cnan_i(dp_xx_ex1_cnan_i),
		.dp_xx_ex1_id_i(dp_xx_ex1_id_i),
		.dp_xx_ex1_inf_i(dp_xx_ex1_inf_i),
		.dp_xx_ex1_qnan_i(dp_xx_ex1_qnan_i),
		.dp_xx_ex1_snan_i(dp_xx_ex1_snan_i),
		.dp_xx_ex1_zero_i(dp_xx_ex1_zero_i),
		.ex1_div_i(ex1_div),
		.ex1_op0_id_o(ex1_op0_id),
		.ex1_op0_norm_o(ex1_op0_norm),
		.ex1_op0_sign_i(ex1_op0_sign),
		.ex1_op1_id_o(ex1_op1_id),
		.ex1_op1_norm_o(ex1_op1_norm),
		.ex1_result_sign_i(ex1_result_sign),
		.ex1_sqrt_i(ex1_sqrt),
		.ex1_srt_skip_o(ex1_srt_skip),
		.fdsu_fpu_ex1_fflags_o(fdsu_fpu_ex1_fflags_o),
		.fdsu_fpu_ex1_special_sel_o(fdsu_fpu_ex1_special_sel_o),
		.fdsu_fpu_ex1_special_sign_o(fdsu_fpu_ex1_special_sign_o)
	);
	pa_fdsu_prepare x_pa_fdsu_prepare(
		.dp_xx_ex1_rm_i(dp_xx_ex1_rm_i),
		.ex1_div_o(ex1_div),
		.ex1_divisor_o(ex1_divisor),
		.ex1_expnt_adder_op0_o(ex1_expnt_adder_op0),
		.ex1_expnt_adder_op1_o(ex1_expnt_adder_op1),
		.ex1_of_result_lfn_o(ex1_of_result_lfn),
		.ex1_op0_id_i(ex1_op0_id),
		.ex1_op0_sign_o(ex1_op0_sign),
		.ex1_op1_id_i(ex1_op1_id),
		.ex1_op1_id_vld_o(ex1_op1_id_vld),
		.ex1_op1_sel_i(ex1_op1_sel),
		.ex1_oper_id_expnt_o(ex1_oper_id_expnt),
		.ex1_oper_id_expnt_f_i(ex1_oper_id_expnt_f),
		.ex1_oper_id_frac_o(ex1_oper_id_frac),
		.ex1_oper_id_frac_f_i(ex1_oper_id_frac_f),
		.ex1_remainder_o(ex1_remainder),
		.ex1_result_sign_o(ex1_result_sign),
		.ex1_rm_o(ex1_rm),
		.ex1_sqrt_o(ex1_sqrt),
		.fdsu_ex1_sel_i(fdsu_ex1_sel),
		.idu_fpu_ex1_func_i(idu_fpu_ex1_func_i),
		.idu_fpu_ex1_srcf0_i(idu_fpu_ex1_srcf0_i),
		.idu_fpu_ex1_srcf1_i(idu_fpu_ex1_srcf1_i)
	);
	pa_fdsu_srt_single x_pa_fdsu_srt(
		.cp0_fpu_icg_en_i(cp0_fpu_icg_en_i),
		.cp0_yy_clk_en_i(cp0_yy_clk_en_i),
		.ex1_divisor_i(ex1_divisor),
		.ex1_expnt_adder_op1_i(ex1_expnt_adder_op1),
		.ex1_oper_id_frac_i(ex1_oper_id_frac),
		.ex1_oper_id_frac_f_o(ex1_oper_id_frac_f),
		.ex1_pipedown_i(ex1_pipedown),
		.ex1_pipedown_gate_i(ex1_pipedown_gate),
		.ex1_remainder_i(ex1_remainder),
		.ex1_save_op0_i(ex1_save_op0),
		.ex1_save_op0_gate_i(ex1_save_op0_gate),
		.ex2_expnt_adder_op0_i(ex2_expnt_adder_op0),
		.ex2_of_o(ex2_of),
		.ex2_pipe_clk_i(ex2_pipe_clk),
		.ex2_pipedown_i(ex2_pipedown),
		.ex2_potnt_of_o(ex2_potnt_of),
		.ex2_potnt_uf_o(ex2_potnt_uf),
		.ex2_result_inf_o(ex2_result_inf),
		.ex2_result_lfn_o(ex2_result_lfn),
		.ex2_rslt_denorm_o(ex2_rslt_denorm),
		.ex2_srt_expnt_rst_o(ex2_srt_expnt_rst),
		.ex2_srt_first_round_i(ex2_srt_first_round),
		.ex2_uf_o(ex2_uf),
		.ex2_uf_srt_skip_o(ex2_uf_srt_skip),
		.ex3_frac_final_rst_i(ex3_frac_final_rst),
		.ex3_pipedown_i(ex3_pipedown),
		.fdsu_ex3_id_srt_skip_o(fdsu_ex3_id_srt_skip),
		.fdsu_ex3_rem_sign_o(fdsu_ex3_rem_sign),
		.fdsu_ex3_rem_zero_o(fdsu_ex3_rem_zero),
		.fdsu_ex3_result_denorm_round_add_num_o(fdsu_ex3_result_denorm_round_add_num),
		.fdsu_ex4_frac_o(fdsu_ex4_frac),
		.fdsu_yy_div_i(fdsu_yy_div),
		.fdsu_yy_of_rm_lfn_i(fdsu_yy_of_rm_lfn),
		.fdsu_yy_op0_norm_i(fdsu_yy_op0_norm),
		.fdsu_yy_op1_norm_i(fdsu_yy_op1_norm),
		.fdsu_yy_sqrt_i(fdsu_yy_sqrt),
		.forever_cpuclk_i(forever_cpuclk_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i),
		.srt_remainder_zero_o(srt_remainder_zero),
		.srt_sm_on_i(srt_sm_on),
		.total_qt_rt_30_o(total_qt_rt_30)
	);
	pa_fdsu_round_single x_pa_fdsu_round(
		.cp0_fpu_icg_en_i(cp0_fpu_icg_en_i),
		.cp0_yy_clk_en_i(cp0_yy_clk_en_i),
		.ex3_expnt_adjust_result_o(ex3_expnt_adjust_result),
		.ex3_frac_final_rst_o(ex3_frac_final_rst),
		.ex3_pipedown_i(ex3_pipedown),
		.ex3_rslt_denorm_o(ex3_rslt_denorm),
		.fdsu_ex3_id_srt_skip_i(fdsu_ex3_id_srt_skip),
		.fdsu_ex3_rem_sign_i(fdsu_ex3_rem_sign),
		.fdsu_ex3_rem_zero_i(fdsu_ex3_rem_zero),
		.fdsu_ex3_result_denorm_round_add_num_i(fdsu_ex3_result_denorm_round_add_num),
		.fdsu_ex4_denorm_to_tiny_frac_o(fdsu_ex4_denorm_to_tiny_frac),
		.fdsu_ex4_nx_o(fdsu_ex4_nx),
		.fdsu_ex4_potnt_norm_o(fdsu_ex4_potnt_norm),
		.fdsu_ex4_result_nor_o(fdsu_ex4_result_nor),
		.fdsu_yy_expnt_rst_i(fdsu_yy_expnt_rst),
		.fdsu_yy_result_inf_i(fdsu_yy_result_inf),
		.fdsu_yy_result_lfn_i(fdsu_yy_result_lfn),
		.fdsu_yy_result_sign_i(fdsu_yy_result_sign),
		.fdsu_yy_rm_i(fdsu_yy_rm),
		.fdsu_yy_rslt_denorm_i(fdsu_yy_rslt_denorm),
		.forever_cpuclk_i(forever_cpuclk_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i),
		.total_qt_rt_30_i(total_qt_rt_30)
	);
	pa_fdsu_pack_single x_pa_fdsu_pack(
		.fdsu_ex4_denorm_to_tiny_frac_i(fdsu_ex4_denorm_to_tiny_frac),
		.fdsu_ex4_frac_i(fdsu_ex4_frac),
		.fdsu_ex4_nx_i(fdsu_ex4_nx),
		.fdsu_ex4_potnt_norm_i(fdsu_ex4_potnt_norm),
		.fdsu_ex4_result_nor_i(fdsu_ex4_result_nor),
		.fdsu_frbus_data_o(fdsu_frbus_data_o),
		.fdsu_frbus_fflags_o(fdsu_frbus_fflags_o),
		.fdsu_frbus_freg_o(fdsu_frbus_freg_o),
		.fdsu_yy_expnt_rst_i(fdsu_yy_expnt_rst),
		.fdsu_yy_of_i(fdsu_yy_of),
		.fdsu_yy_of_rm_lfn_i(fdsu_yy_of_rm_lfn),
		.fdsu_yy_potnt_of_i(fdsu_yy_potnt_of),
		.fdsu_yy_potnt_uf_i(fdsu_yy_potnt_uf),
		.fdsu_yy_result_inf_i(fdsu_yy_result_inf),
		.fdsu_yy_result_lfn_i(fdsu_yy_result_lfn),
		.fdsu_yy_result_sign_i(fdsu_yy_result_sign),
		.fdsu_yy_rslt_denorm_i(fdsu_yy_rslt_denorm),
		.fdsu_yy_uf_i(fdsu_yy_uf),
		.fdsu_yy_wb_freg_i(fdsu_yy_wb_freg)
	);
	pa_fdsu_ctrl x_pa_fdsu_ctrl(
		.cp0_fpu_icg_en_i(cp0_fpu_icg_en_i),
		.cp0_yy_clk_en_i(cp0_yy_clk_en_i),
		.cpurst_b_i(cpurst_b_i),
		.ctrl_fdsu_ex1_sel_i(ctrl_fdsu_ex1_sel_i),
		.ctrl_xx_ex1_cmplt_dp_i(ctrl_xx_ex1_cmplt_dp_i),
		.ctrl_xx_ex1_inst_vld_i(ctrl_xx_ex1_inst_vld_i),
		.ctrl_xx_ex1_stall_i(ctrl_xx_ex1_stall_i),
		.ctrl_xx_ex1_warm_up_i(ctrl_xx_ex1_warm_up_i),
		.ctrl_xx_ex2_warm_up_i(ctrl_xx_ex2_warm_up_i),
		.ctrl_xx_ex3_warm_up_i(ctrl_xx_ex3_warm_up_i),
		.ex1_div_i(ex1_div),
		.ex1_expnt_adder_op0_i(ex1_expnt_adder_op0),
		.ex1_of_result_lfn_i(ex1_of_result_lfn),
		.ex1_op0_id_i(ex1_op0_id),
		.ex1_op0_norm_i(ex1_op0_norm),
		.ex1_op1_id_vld_i(ex1_op1_id_vld),
		.ex1_op1_norm_i(ex1_op1_norm),
		.ex1_op1_sel_o(ex1_op1_sel),
		.ex1_oper_id_expnt_i(ex1_oper_id_expnt),
		.ex1_oper_id_expnt_f_o(ex1_oper_id_expnt_f),
		.ex1_pipedown_o(ex1_pipedown),
		.ex1_pipedown_gate_o(ex1_pipedown_gate),
		.ex1_result_sign_i(ex1_result_sign),
		.ex1_rm_i(ex1_rm),
		.ex1_save_op0_o(ex1_save_op0),
		.ex1_save_op0_gate_o(ex1_save_op0_gate),
		.ex1_sqrt_i(ex1_sqrt),
		.ex1_srt_skip_i(ex1_srt_skip),
		.ex2_expnt_adder_op0_o(ex2_expnt_adder_op0),
		.ex2_of_i(ex2_of),
		.ex2_pipe_clk_o(ex2_pipe_clk),
		.ex2_pipedown_o(ex2_pipedown),
		.ex2_potnt_of_i(ex2_potnt_of),
		.ex2_potnt_uf_i(ex2_potnt_uf),
		.ex2_result_inf_i(ex2_result_inf),
		.ex2_result_lfn_i(ex2_result_lfn),
		.ex2_rslt_denorm_i(ex2_rslt_denorm),
		.ex2_srt_expnt_rst_i(ex2_srt_expnt_rst),
		.ex2_srt_first_round_o(ex2_srt_first_round),
		.ex2_uf_i(ex2_uf),
		.ex2_uf_srt_skip_i(ex2_uf_srt_skip),
		.ex3_expnt_adjust_result_i(ex3_expnt_adjust_result),
		.ex3_pipedown_o(ex3_pipedown),
		.ex3_rslt_denorm_i(ex3_rslt_denorm),
		.fdsu_ex1_sel_o(fdsu_ex1_sel),
		.fdsu_fpu_debug_info_o(fdsu_fpu_debug_info_o),
		.fdsu_fpu_ex1_cmplt_o(fdsu_fpu_ex1_cmplt_o),
		.fdsu_fpu_ex1_cmplt_dp_o(fdsu_fpu_ex1_cmplt_dp_o),
		.fdsu_fpu_ex1_stall_o(fdsu_fpu_ex1_stall_o),
		.fdsu_fpu_no_op_o(fdsu_fpu_no_op_o),
		.fdsu_frbus_wb_vld_o(fdsu_frbus_wb_vld_o),
		.fdsu_yy_div_o(fdsu_yy_div),
		.fdsu_yy_expnt_rst_o(fdsu_yy_expnt_rst),
		.fdsu_yy_of_o(fdsu_yy_of),
		.fdsu_yy_of_rm_lfn_o(fdsu_yy_of_rm_lfn),
		.fdsu_yy_op0_norm_o(fdsu_yy_op0_norm),
		.fdsu_yy_op1_norm_o(fdsu_yy_op1_norm),
		.fdsu_yy_potnt_of_o(fdsu_yy_potnt_of),
		.fdsu_yy_potnt_uf_o(fdsu_yy_potnt_uf),
		.fdsu_yy_result_inf_o(fdsu_yy_result_inf),
		.fdsu_yy_result_lfn_o(fdsu_yy_result_lfn),
		.fdsu_yy_result_sign_o(fdsu_yy_result_sign),
		.fdsu_yy_rm_o(fdsu_yy_rm),
		.fdsu_yy_rslt_denorm_o(fdsu_yy_rslt_denorm),
		.fdsu_yy_sqrt_o(fdsu_yy_sqrt),
		.fdsu_yy_uf_o(fdsu_yy_uf),
		.fdsu_yy_wb_freg_o(fdsu_yy_wb_freg),
		.forever_cpuclk_i(forever_cpuclk_i),
		.frbus_fdsu_wb_grant_i(frbus_fdsu_wb_grant_i),
		.idu_fpu_ex1_dst_freg_i(idu_fpu_ex1_dst_freg_i),
		.idu_fpu_ex1_eu_sel_i(idu_fpu_ex1_eu_sel_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i),
		.rtu_xx_ex1_cancel_i(rtu_xx_ex1_cancel_i),
		.rtu_xx_ex2_cancel_i(rtu_xx_ex2_cancel_i),
		.rtu_yy_xx_async_flush_i(rtu_yy_xx_async_flush_i),
		.rtu_yy_xx_flush_i(rtu_yy_xx_flush_i),
		.srt_remainder_zero_i(srt_remainder_zero),
		.srt_sm_on_o(srt_sm_on)
	);
endmodule
