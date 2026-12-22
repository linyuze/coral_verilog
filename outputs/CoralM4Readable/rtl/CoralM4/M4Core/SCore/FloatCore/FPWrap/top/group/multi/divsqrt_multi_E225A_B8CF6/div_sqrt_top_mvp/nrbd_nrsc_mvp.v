// 直接子实例  control_mvp ×1
// CoralNPU M4 | nrbd_nrsc_mvp | SV → Verilog
module nrbd_nrsc_mvp (
	Clk_CI_i,
	Rst_RBI_i,
	Div_start_SI_i,
	Sqrt_start_SI_i,
	Start_SI_i,
	Kill_SI_i,
	Special_case_SBI_i,
	Special_case_dly_SBI_i,
	Precision_ctl_SI_i,
	Format_sel_SI_i,
	Mant_a_DI_i,
	Mant_b_DI_i,
	Exp_a_DI_i,
	Exp_b_DI_i,
	Div_enable_SO_o,
	Sqrt_enable_SO_o,
	Full_precision_SO_o,
	FP32_SO_o,
	FP64_SO_o,
	FP16_SO_o,
	FP16ALT_SO_o,
	Ready_SO_o,
	Done_SO_o,
	Mant_z_DO_o,
	Exp_z_DO_o
);
	input wire Clk_CI_i;  // 输入 时钟 CI
	input wire Rst_RBI_i;  // 输入 复位 RBI
	input wire Div_start_SI_i;  // 输入 除法 起始 SI
	input wire Sqrt_start_SI_i;  // 输入 开方 起始 SI
	input wire Start_SI_i;  // 输入 起始 SI
	input wire Kill_SI_i;  // 输入 Kill SI
	input wire Special_case_SBI_i;  // 输入 case SBI
	input wire Special_case_dly_SBI_i;  // 输入 case dly SBI
	localparam defs_div_sqrt_mvp_C_PC = 6;
	input wire [5:0] Precision_ctl_SI_i;  // 输入 ctl SI
	input wire [1:0] Format_sel_SI_i;  // 输入 选择 SI
	localparam defs_div_sqrt_mvp_C_MANT_FP64 = 52;
	input wire [defs_div_sqrt_mvp_C_MANT_FP64:0] Mant_a_DI_i;  // 输入 Mant a DI
	input wire [defs_div_sqrt_mvp_C_MANT_FP64:0] Mant_b_DI_i;  // 输入 Mant b DI
	localparam defs_div_sqrt_mvp_C_EXP_FP64 = 11;
	input wire [defs_div_sqrt_mvp_C_EXP_FP64:0] Exp_a_DI_i;  // 输入 指数 a DI
	input wire [defs_div_sqrt_mvp_C_EXP_FP64:0] Exp_b_DI_i;  // 输入 指数 b DI
	output wire Div_enable_SO_o;  // 输出 除法 使能 SO
	output wire Sqrt_enable_SO_o;  // 输出 开方 使能 SO
	output wire Full_precision_SO_o;  // 输出 满 SO
	output wire FP32_SO_o;  // 输出 FP SO
	output wire FP64_SO_o;  // 输出 FP SO
	output wire FP16_SO_o;  // 输出 FP SO
	output wire FP16ALT_SO_o;  // 输出 FP ALT SO
	output wire Ready_SO_o;  // 输出 就绪 SO
	output wire Done_SO_o;  // 输出 完成 SO
	output wire [56:0] Mant_z_DO_o;  // 输出 Mant z DO
	output wire [12:0] Exp_z_DO_o;  // 输出 指数 z DO
	wire Div_start_dly_S;
	wire Sqrt_start_dly_S;
	control_mvp control_U0(
		.Clk_CI_i(Clk_CI_i),
		.Rst_RBI_i(Rst_RBI_i),
		.Div_start_SI_i(Div_start_SI_i),
		.Sqrt_start_SI_i(Sqrt_start_SI_i),
		.Start_SI_i(Start_SI_i),
		.Kill_SI_i(Kill_SI_i),
		.Special_case_SBI_i(Special_case_SBI_i),
		.Special_case_dly_SBI_i(Special_case_dly_SBI_i),
		.Precision_ctl_SI_i(Precision_ctl_SI_i),
		.Format_sel_SI_i(Format_sel_SI_i),
		.Numerator_DI_i(Mant_a_DI_i),
		.Exp_num_DI_i(Exp_a_DI_i),
		.Denominator_DI_i(Mant_b_DI_i),
		.Exp_den_DI_i(Exp_b_DI_i),
		.Div_start_dly_SO_o(Div_start_dly_S),
		.Sqrt_start_dly_SO_o(Sqrt_start_dly_S),
		.Div_enable_SO_o(Div_enable_SO_o),
		.Sqrt_enable_SO_o(Sqrt_enable_SO_o),
		.Full_precision_SO_o(Full_precision_SO_o),
		.FP32_SO_o(FP32_SO_o),
		.FP64_SO_o(FP64_SO_o),
		.FP16_SO_o(FP16_SO_o),
		.FP16ALT_SO_o(FP16ALT_SO_o),
		.Ready_SO_o(Ready_SO_o),
		.Done_SO_o(Done_SO_o),
		.Mant_result_prenorm_DO_o(Mant_z_DO_o),
		.Exp_result_prenorm_DO_o(Exp_z_DO_o)
	);
endmodule
