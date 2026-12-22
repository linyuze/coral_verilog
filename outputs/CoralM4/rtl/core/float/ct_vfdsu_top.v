// 直接子实例  ct_vfdsu_ctrl ×1   ct_vfdsu_double ×1   ct_vfdsu_scalar_dp ×1
// CoralNPU M4 | ct_vfdsu_top | SV → Verilog
module ct_vfdsu_top (
	cp0_vfpu_icg_en,
	cp0_yy_clk_en,
	cpurst_b,
	dp_vfdsu_ex1_pipex_dst_ereg,
	dp_vfdsu_ex1_pipex_dst_vreg,
	dp_vfdsu_ex1_pipex_iid,
	dp_vfdsu_ex1_pipex_imm0,
	dp_vfdsu_ex1_pipex_sel,
	dp_vfdsu_ex1_pipex_srcf0,
	dp_vfdsu_ex1_pipex_srcf1,
	dp_vfdsu_fdiv_gateclk_issue,
	dp_vfdsu_idu_fdiv_issue,
	forever_cpuclk,
	idu_vfpu_rf_pipex_func,
	idu_vfpu_rf_pipex_gateclk_sel,
	pad_yy_icg_scan_en,
	pipex_dp_vfdsu_ereg,
	pipex_dp_vfdsu_ereg_data,
	pipex_dp_vfdsu_freg_data,
	pipex_dp_vfdsu_inst_vld,
	pipex_dp_vfdsu_vreg,
	rtu_yy_xx_flush,
	vfdsu_dp_fdiv_busy,
	vfdsu_dp_inst_wb_req,
	vfdsu_ifu_debug_ex2_wait,
	vfdsu_ifu_debug_idle,
	vfdsu_ifu_debug_pipe_busy,
	vfpu_yy_xx_dqnan,
	vfpu_yy_xx_rm
);
	input wire cp0_vfpu_icg_en;
	input wire cp0_yy_clk_en;
	input wire cpurst_b;
	input wire [4:0] dp_vfdsu_ex1_pipex_dst_ereg;
	input wire [6:0] dp_vfdsu_ex1_pipex_dst_vreg;
	input wire [6:0] dp_vfdsu_ex1_pipex_iid;
	input wire [2:0] dp_vfdsu_ex1_pipex_imm0;
	input wire dp_vfdsu_ex1_pipex_sel;
	input wire [63:0] dp_vfdsu_ex1_pipex_srcf0;
	input wire [63:0] dp_vfdsu_ex1_pipex_srcf1;
	input wire dp_vfdsu_fdiv_gateclk_issue;
	input wire dp_vfdsu_idu_fdiv_issue;
	input wire forever_cpuclk;
	input wire [19:0] idu_vfpu_rf_pipex_func;
	input wire idu_vfpu_rf_pipex_gateclk_sel;
	input wire pad_yy_icg_scan_en;
	input wire rtu_yy_xx_flush;
	input wire vfpu_yy_xx_dqnan;
	input wire [2:0] vfpu_yy_xx_rm;
	output wire [4:0] pipex_dp_vfdsu_ereg;
	output wire [4:0] pipex_dp_vfdsu_ereg_data;
	output wire [63:0] pipex_dp_vfdsu_freg_data;
	output wire pipex_dp_vfdsu_inst_vld;
	output wire [6:0] pipex_dp_vfdsu_vreg;
	output wire vfdsu_dp_fdiv_busy;
	output wire vfdsu_dp_inst_wb_req;
	output wire vfdsu_ifu_debug_ex2_wait;
	output wire vfdsu_ifu_debug_idle;
	output wire vfdsu_ifu_debug_pipe_busy;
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
		.cp0_vfpu_icg_en(cp0_vfpu_icg_en),
		.cp0_yy_clk_en(cp0_yy_clk_en),
		.cpurst_b(cpurst_b),
		.dp_vfdsu_ex1_pipex_sel(dp_vfdsu_ex1_pipex_sel),
		.dp_vfdsu_fdiv_gateclk_issue(dp_vfdsu_fdiv_gateclk_issue),
		.dp_vfdsu_idu_fdiv_issue(dp_vfdsu_idu_fdiv_issue),
		.ex1_data_clk(ex1_data_clk),
		.ex1_double(ex1_double),
		.ex1_pipedown(ex1_pipedown),
		.ex1_single(ex1_single),
		.ex1_half(ex1_half),
		.ex1_bfloat(ex1_bfloat),
		.ex2_data_clk(ex2_data_clk),
		.ex2_pipedown(ex2_pipedown),
		.ex2_srt_first_round(ex2_srt_first_round),
		.ex3_data_clk(ex3_data_clk),
		.ex3_pipedown(ex3_pipedown),
		.forever_cpuclk(forever_cpuclk),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en),
		.pipex_dp_vfdsu_inst_vld(pipex_dp_vfdsu_inst_vld),
		.rtu_yy_xx_flush(rtu_yy_xx_flush),
		.srt_ctrl_rem_zero(srt_ctrl_rem_zero),
		.srt_ctrl_skip_srt(srt_ctrl_skip_srt),
		.srt_secd_round(srt_secd_round),
		.srt_sm_on(srt_sm_on),
		.vfdsu_dp_fdiv_busy(vfdsu_dp_fdiv_busy),
		.vfdsu_dp_inst_wb_req(vfdsu_dp_inst_wb_req),
		.vfdsu_ex2_double(vfdsu_ex2_double),
		.vfdsu_ex2_single(vfdsu_ex2_single),
		.vfdsu_ex2_half(vfdsu_ex2_half),
		.vfdsu_ex2_bfloat(vfdsu_ex2_bfloat),
		.vfdsu_ifu_debug_ex2_wait(vfdsu_ifu_debug_ex2_wait),
		.vfdsu_ifu_debug_idle(vfdsu_ifu_debug_idle),
		.vfdsu_ifu_debug_pipe_busy(vfdsu_ifu_debug_pipe_busy)
	);
	ct_vfdsu_double x_ct_vfdsu_double(
		.cp0_vfpu_icg_en(cp0_vfpu_icg_en),
		.cp0_yy_clk_en(cp0_yy_clk_en),
		.cpurst_b(cpurst_b),
		.ex1_div(ex1_div),
		.ex1_double(ex1_double),
		.ex1_pipedown(ex1_pipedown),
		.ex1_scalar(ex1_scalar),
		.ex1_single(ex1_single),
		.ex1_half(ex1_half),
		.ex1_bfloat(ex1_bfloat),
		.ex1_sqrt(ex1_sqrt),
		.ex1_src0(ex1_src0),
		.ex1_src1(ex1_src1),
		.ex1_static_rm(ex1_static_rm),
		.ex2_pipedown(ex2_pipedown),
		.ex2_srt_first_round(ex2_srt_first_round),
		.ex3_pipedown(ex3_pipedown),
		.ex4_out_expt(ex4_out_expt),
		.ex4_out_result(ex4_out_result),
		.forever_cpuclk(forever_cpuclk),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en),
		.srt_ctrl_rem_zero(srt_ctrl_rem_zero),
		.srt_ctrl_skip_srt(srt_ctrl_skip_srt),
		.srt_secd_round(srt_secd_round),
		.srt_sm_on(srt_sm_on),
		.vfpu_yy_xx_dqnan(vfpu_yy_xx_dqnan),
		.vfpu_yy_xx_rm(vfpu_yy_xx_rm)
	);
	ct_vfdsu_scalar_dp x_ct_vfdsu_scalar_dp(
		.cp0_vfpu_icg_en(cp0_vfpu_icg_en),
		.cp0_yy_clk_en(cp0_yy_clk_en),
		.cpurst_b(cpurst_b),
		.dp_vfdsu_ex1_pipex_dst_ereg(dp_vfdsu_ex1_pipex_dst_ereg),
		.dp_vfdsu_ex1_pipex_dst_vreg(dp_vfdsu_ex1_pipex_dst_vreg),
		.dp_vfdsu_ex1_pipex_iid(dp_vfdsu_ex1_pipex_iid),
		.dp_vfdsu_ex1_pipex_imm0(dp_vfdsu_ex1_pipex_imm0),
		.dp_vfdsu_ex1_pipex_srcf0(dp_vfdsu_ex1_pipex_srcf0),
		.dp_vfdsu_ex1_pipex_srcf1(dp_vfdsu_ex1_pipex_srcf1),
		.ex1_data_clk(ex1_data_clk),
		.ex1_div(ex1_div),
		.ex1_double(ex1_double),
		.ex1_pipedown(ex1_pipedown),
		.ex1_scalar(ex1_scalar),
		.ex1_single(ex1_single),
		.ex1_half(ex1_half),
		.ex1_bfloat(ex1_bfloat),
		.ex1_sqrt(ex1_sqrt),
		.ex1_src0(ex1_src0),
		.ex1_src1(ex1_src1),
		.ex1_static_rm(ex1_static_rm),
		.ex2_data_clk(ex2_data_clk),
		.ex2_pipedown(ex2_pipedown),
		.ex3_data_clk(ex3_data_clk),
		.ex3_pipedown(ex3_pipedown),
		.ex4_out_expt(ex4_out_expt),
		.ex4_out_result(ex4_out_result),
		.forever_cpuclk(forever_cpuclk),
		.idu_vfpu_rf_pipex_func(idu_vfpu_rf_pipex_func),
		.idu_vfpu_rf_pipex_gateclk_sel(idu_vfpu_rf_pipex_gateclk_sel),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en),
		.pipex_dp_vfdsu_ereg(pipex_dp_vfdsu_ereg),
		.pipex_dp_vfdsu_ereg_data(pipex_dp_vfdsu_ereg_data),
		.pipex_dp_vfdsu_freg_data(pipex_dp_vfdsu_freg_data),
		.pipex_dp_vfdsu_vreg(pipex_dp_vfdsu_vreg),
		.vfdsu_ex2_double(vfdsu_ex2_double),
		.vfdsu_ex2_single(vfdsu_ex2_single),
		.vfdsu_ex2_half(vfdsu_ex2_half),
		.vfdsu_ex2_bfloat(vfdsu_ex2_bfloat)
	);
endmodule
