// 直接子实例  ct_vfdsu_ctrl ×1   ct_vfdsu_double ×1   ct_vfdsu_scalar_dp ×1
// CoralNPU M4 | ct_vfdsu_top | SV → Verilog
module ct_vfdsu_top (
	cp0_vfpu_icg_en_i,
	cp0_yy_clk_en_i,
	cpurst_b_i,
	dp_vfdsu_ex1_pipex_dst_ereg_i,
	dp_vfdsu_ex1_pipex_dst_vreg_i,
	dp_vfdsu_ex1_pipex_iid_i,
	dp_vfdsu_ex1_pipex_imm0_i,
	dp_vfdsu_ex1_pipex_sel_i,
	dp_vfdsu_ex1_pipex_srcf0_i,
	dp_vfdsu_ex1_pipex_srcf1_i,
	dp_vfdsu_fdiv_gateclk_issue_i,
	dp_vfdsu_idu_fdiv_issue_i,
	forever_cpuclk_i,
	idu_vfpu_rf_pipex_func_i,
	idu_vfpu_rf_pipex_gateclk_sel_i,
	pad_yy_icg_scan_en_i,
	pipex_dp_vfdsu_ereg_o,
	pipex_dp_vfdsu_ereg_data_o,
	pipex_dp_vfdsu_freg_data_o,
	pipex_dp_vfdsu_inst_vld_o,
	pipex_dp_vfdsu_vreg_o,
	rtu_yy_xx_flush_i,
	vfdsu_dp_fdiv_busy_o,
	vfdsu_dp_inst_wb_req_o,
	vfdsu_ifu_debug_ex2_wait_o,
	vfdsu_ifu_debug_idle_o,
	vfdsu_ifu_debug_pipe_busy_o,
	vfpu_yy_xx_dqnan_i,
	vfpu_yy_xx_rm_i
);
	input wire cp0_vfpu_icg_en_i;  // 输入 cp vfpu 时钟门控 使能
	input wire cp0_yy_clk_en_i;  // 输入 cp yy 时钟 使能
	input wire cpurst_b_i;  // 输入 b
	input wire [4:0] dp_vfdsu_ex1_pipex_dst_ereg_i;  // 输入 dp vfdsu ex pipex 目的 ereg
	input wire [6:0] dp_vfdsu_ex1_pipex_dst_vreg_i;  // 输入 dp vfdsu ex pipex 目的 vreg
	input wire [6:0] dp_vfdsu_ex1_pipex_iid_i;  // 输入 dp vfdsu ex pipex iid
	input wire [2:0] dp_vfdsu_ex1_pipex_imm0_i;  // 输入 dp vfdsu ex pipex imm
	input wire dp_vfdsu_ex1_pipex_sel_i;  // 输入 dp vfdsu ex pipex 选择
	input wire [63:0] dp_vfdsu_ex1_pipex_srcf0_i;  // 输入 dp vfdsu ex pipex srcf
	input wire [63:0] dp_vfdsu_ex1_pipex_srcf1_i;  // 输入 dp vfdsu ex pipex srcf
	input wire dp_vfdsu_fdiv_gateclk_issue_i;  // 输入 dp vfdsu 浮点除法 发射
	input wire dp_vfdsu_idu_fdiv_issue_i;  // 输入 dp vfdsu idu 浮点除法 发射
	input wire forever_cpuclk_i;  // 输入 forever_cpuclk
	input wire [19:0] idu_vfpu_rf_pipex_func_i;  // 输入 idu vfpu 寄存器堆 pipex func
	input wire idu_vfpu_rf_pipex_gateclk_sel_i;  // 输入 idu vfpu 寄存器堆 pipex 选择
	input wire pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	input wire rtu_yy_xx_flush_i;  // 输入 rtu yy xx 冲刷
	input wire vfpu_yy_xx_dqnan_i;  // 输入 vfpu yy xx dqnan
	input wire [2:0] vfpu_yy_xx_rm_i;  // 输入 vfpu yy xx rm
	output wire [4:0] pipex_dp_vfdsu_ereg_o;  // 输出 pipex dp vfdsu ereg
	output wire [4:0] pipex_dp_vfdsu_ereg_data_o;  // 输出 pipex dp vfdsu ereg 数据
	output wire [63:0] pipex_dp_vfdsu_freg_data_o;  // 输出 pipex dp vfdsu 浮点寄存器堆 数据
	output wire pipex_dp_vfdsu_inst_vld_o;  // 输出 pipex dp vfdsu 指令 vld
	output wire [6:0] pipex_dp_vfdsu_vreg_o;  // 输出 pipex dp vfdsu vreg
	output wire vfdsu_dp_fdiv_busy_o;  // 输出 vfdsu dp 浮点除法 忙
	output wire vfdsu_dp_inst_wb_req_o;  // 输出 vfdsu dp 指令 wb 请求
	output wire vfdsu_ifu_debug_ex2_wait_o;  // 输出 vfdsu ifu 调试 ex wait
	output wire vfdsu_ifu_debug_idle_o;  // 输出 vfdsu ifu 调试 idle
	output wire vfdsu_ifu_debug_pipe_busy_o;  // 输出 vfdsu ifu 调试 pipe 忙
	wire ex1_data_clk;
	wire ex1_div;
	wire ex1_double;
	wire ex1_pipedown;
	wire ex1_scalar;
	wire ex1_single;
	wire ex1_half;
	wire ex1_bfloat;
	wire ex1_sqrt;
	wire [63:0] ex1_src0;
	wire [63:0] ex1_src1;
	wire [2:0] ex1_static_rm;
	wire ex2_data_clk;
	wire ex2_pipedown;
	wire ex2_srt_first_round;
	wire ex3_data_clk;
	wire ex3_pipedown;
	wire [4:0] ex4_out_expt;
	wire [63:0] ex4_out_result;
	wire srt_ctrl_rem_zero;
	wire srt_ctrl_skip_srt;
	wire srt_secd_round;
	wire srt_sm_on;
	wire vfdsu_ex2_double;
	wire vfdsu_ex2_single;
	wire vfdsu_ex2_half;
	wire vfdsu_ex2_bfloat;
	ct_vfdsu_ctrl x_ct_vfdsu_ctrl(
		.cp0_vfpu_icg_en_i(cp0_vfpu_icg_en_i),
		.cp0_yy_clk_en_i(cp0_yy_clk_en_i),
		.cpurst_b_i(cpurst_b_i),
		.dp_vfdsu_ex1_pipex_sel_i(dp_vfdsu_ex1_pipex_sel_i),
		.dp_vfdsu_fdiv_gateclk_issue_i(dp_vfdsu_fdiv_gateclk_issue_i),
		.dp_vfdsu_idu_fdiv_issue_i(dp_vfdsu_idu_fdiv_issue_i),
		.ex1_data_clk_o(ex1_data_clk),
		.ex1_double_i(ex1_double),
		.ex1_pipedown_o(ex1_pipedown),
		.ex1_single_i(ex1_single),
		.ex1_half_i(ex1_half),
		.ex1_bfloat_i(ex1_bfloat),
		.ex2_data_clk_o(ex2_data_clk),
		.ex2_pipedown_o(ex2_pipedown),
		.ex2_srt_first_round_o(ex2_srt_first_round),
		.ex3_data_clk_o(ex3_data_clk),
		.ex3_pipedown_o(ex3_pipedown),
		.forever_cpuclk_i(forever_cpuclk_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i),
		.pipex_dp_vfdsu_inst_vld_o(pipex_dp_vfdsu_inst_vld_o),
		.rtu_yy_xx_flush_i(rtu_yy_xx_flush_i),
		.srt_ctrl_rem_zero_i(srt_ctrl_rem_zero),
		.srt_ctrl_skip_srt_i(srt_ctrl_skip_srt),
		.srt_secd_round_o(srt_secd_round),
		.srt_sm_on_o(srt_sm_on),
		.vfdsu_dp_fdiv_busy_o(vfdsu_dp_fdiv_busy_o),
		.vfdsu_dp_inst_wb_req_o(vfdsu_dp_inst_wb_req_o),
		.vfdsu_ex2_double_i(vfdsu_ex2_double),
		.vfdsu_ex2_single_i(vfdsu_ex2_single),
		.vfdsu_ex2_half_i(vfdsu_ex2_half),
		.vfdsu_ex2_bfloat_i(vfdsu_ex2_bfloat),
		.vfdsu_ifu_debug_ex2_wait_o(vfdsu_ifu_debug_ex2_wait_o),
		.vfdsu_ifu_debug_idle_o(vfdsu_ifu_debug_idle_o),
		.vfdsu_ifu_debug_pipe_busy_o(vfdsu_ifu_debug_pipe_busy_o)
	);
	ct_vfdsu_double x_ct_vfdsu_double(
		.cp0_vfpu_icg_en_i(cp0_vfpu_icg_en_i),
		.cp0_yy_clk_en_i(cp0_yy_clk_en_i),
		.cpurst_b_i(cpurst_b_i),
		.ex1_div_i(ex1_div),
		.ex1_double_i(ex1_double),
		.ex1_pipedown_i(ex1_pipedown),
		.ex1_scalar_i(ex1_scalar),
		.ex1_single_i(ex1_single),
		.ex1_half_i(ex1_half),
		.ex1_bfloat_i(ex1_bfloat),
		.ex1_sqrt_i(ex1_sqrt),
		.ex1_src0_i(ex1_src0),
		.ex1_src1_i(ex1_src1),
		.ex1_static_rm_i(ex1_static_rm),
		.ex2_pipedown_i(ex2_pipedown),
		.ex2_srt_first_round_i(ex2_srt_first_round),
		.ex3_pipedown_i(ex3_pipedown),
		.ex4_out_expt_o(ex4_out_expt),
		.ex4_out_result_o(ex4_out_result),
		.forever_cpuclk_i(forever_cpuclk_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i),
		.srt_ctrl_rem_zero_o(srt_ctrl_rem_zero),
		.srt_ctrl_skip_srt_o(srt_ctrl_skip_srt),
		.srt_secd_round_i(srt_secd_round),
		.srt_sm_on_i(srt_sm_on),
		.vfpu_yy_xx_dqnan_i(vfpu_yy_xx_dqnan_i),
		.vfpu_yy_xx_rm_i(vfpu_yy_xx_rm_i)
	);
	ct_vfdsu_scalar_dp x_ct_vfdsu_scalar_dp(
		.cp0_vfpu_icg_en_i(cp0_vfpu_icg_en_i),
		.cp0_yy_clk_en_i(cp0_yy_clk_en_i),
		.cpurst_b_i(cpurst_b_i),
		.dp_vfdsu_ex1_pipex_dst_ereg_i(dp_vfdsu_ex1_pipex_dst_ereg_i),
		.dp_vfdsu_ex1_pipex_dst_vreg_i(dp_vfdsu_ex1_pipex_dst_vreg_i),
		.dp_vfdsu_ex1_pipex_iid_i(dp_vfdsu_ex1_pipex_iid_i),
		.dp_vfdsu_ex1_pipex_imm0_i(dp_vfdsu_ex1_pipex_imm0_i),
		.dp_vfdsu_ex1_pipex_srcf0_i(dp_vfdsu_ex1_pipex_srcf0_i),
		.dp_vfdsu_ex1_pipex_srcf1_i(dp_vfdsu_ex1_pipex_srcf1_i),
		.ex1_data_clk_i(ex1_data_clk),
		.ex1_div_o(ex1_div),
		.ex1_double_o(ex1_double),
		.ex1_pipedown_i(ex1_pipedown),
		.ex1_scalar_o(ex1_scalar),
		.ex1_single_o(ex1_single),
		.ex1_half_o(ex1_half),
		.ex1_bfloat_o(ex1_bfloat),
		.ex1_sqrt_o(ex1_sqrt),
		.ex1_src0_o(ex1_src0),
		.ex1_src1_o(ex1_src1),
		.ex1_static_rm_o(ex1_static_rm),
		.ex2_data_clk_i(ex2_data_clk),
		.ex2_pipedown_i(ex2_pipedown),
		.ex3_data_clk_i(ex3_data_clk),
		.ex3_pipedown_i(ex3_pipedown),
		.ex4_out_expt_i(ex4_out_expt),
		.ex4_out_result_i(ex4_out_result),
		.forever_cpuclk_i(forever_cpuclk_i),
		.idu_vfpu_rf_pipex_func_i(idu_vfpu_rf_pipex_func_i),
		.idu_vfpu_rf_pipex_gateclk_sel_i(idu_vfpu_rf_pipex_gateclk_sel_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i),
		.pipex_dp_vfdsu_ereg_o(pipex_dp_vfdsu_ereg_o),
		.pipex_dp_vfdsu_ereg_data_o(pipex_dp_vfdsu_ereg_data_o),
		.pipex_dp_vfdsu_freg_data_o(pipex_dp_vfdsu_freg_data_o),
		.pipex_dp_vfdsu_vreg_o(pipex_dp_vfdsu_vreg_o),
		.vfdsu_ex2_double_o(vfdsu_ex2_double),
		.vfdsu_ex2_single_o(vfdsu_ex2_single),
		.vfdsu_ex2_half_o(vfdsu_ex2_half),
		.vfdsu_ex2_bfloat_o(vfdsu_ex2_bfloat)
	);
endmodule
