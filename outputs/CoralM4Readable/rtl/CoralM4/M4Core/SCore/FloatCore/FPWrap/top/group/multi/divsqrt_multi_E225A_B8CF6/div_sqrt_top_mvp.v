// 直接子实例  preprocess_mvp ×1   nrbd_nrsc_mvp ×1   norm_div_sqrt_mvp ×1
// CoralNPU M4 | div_sqrt_top_mvp | SV → Verilog
module div_sqrt_top_mvp (
	Clk_CI_i,
	Rst_RBI_i,
	Div_start_SI_i,
	Sqrt_start_SI_i,
	Operand_a_DI_i,
	Operand_b_DI_i,
	RM_SI_i,
	Precision_ctl_SI_i,
	Format_sel_SI_i,
	Kill_SI_i,
	Result_DO_o,
	Fflags_SO_o,
	Ready_SO_o,
	Done_SO_o
);
	input wire Clk_CI_i;  // 输入 时钟 CI
	input wire Rst_RBI_i;  // 输入 复位 RBI
	input wire Div_start_SI_i;  // 输入 除法 起始 SI
	input wire Sqrt_start_SI_i;  // 输入 开方 起始 SI
	localparam defs_div_sqrt_mvp_C_OP_FP64 = 64;
	input wire [63:0] Operand_a_DI_i;  // 输入 a DI
	input wire [63:0] Operand_b_DI_i;  // 输入 b DI
	localparam defs_div_sqrt_mvp_C_RM = 3;
	input wire [2:0] RM_SI_i;  // 输入 RM SI
	localparam defs_div_sqrt_mvp_C_PC = 6;
	input wire [5:0] Precision_ctl_SI_i;  // 输入 ctl SI
	localparam defs_div_sqrt_mvp_C_FS = 2;
	input wire [1:0] Format_sel_SI_i;  // 输入 选择 SI
	input wire Kill_SI_i;  // 输入 Kill SI
	output wire [63:0] Result_DO_o;  // 输出 DO
	output wire [4:0] Fflags_SO_o;  // 输出 SO
	output wire Ready_SO_o;  // 输出 就绪 SO
	output wire Done_SO_o;  // 输出 完成 SO
	localparam defs_div_sqrt_mvp_C_EXP_FP64 = 11;
	wire [defs_div_sqrt_mvp_C_EXP_FP64:0] Exp_a_D;
	wire [defs_div_sqrt_mvp_C_EXP_FP64:0] Exp_b_D;
	localparam defs_div_sqrt_mvp_C_MANT_FP64 = 52;
	wire [defs_div_sqrt_mvp_C_MANT_FP64:0] Mant_a_D;
	wire [defs_div_sqrt_mvp_C_MANT_FP64:0] Mant_b_D;
	wire [12:0] Exp_z_D;
	wire [56:0] Mant_z_D;
	wire Sign_z_D;
	wire Start_S;
	wire [2:0] RM_dly_S;
	wire Div_enable_S;
	wire Sqrt_enable_S;
	wire Inf_a_S;
	wire Inf_b_S;
	wire Zero_a_S;
	wire Zero_b_S;
	wire NaN_a_S;
	wire NaN_b_S;
	wire SNaN_S;
	wire Special_case_SB;
	wire Special_case_dly_SB;
	wire Full_precision_S;
	wire FP32_S;
	wire FP64_S;
	wire FP16_S;
	wire FP16ALT_S;
	preprocess_mvp preprocess_U0(
		.Clk_CI_i(Clk_CI_i),
		.Rst_RBI_i(Rst_RBI_i),
		.Div_start_SI_i(Div_start_SI_i),
		.Sqrt_start_SI_i(Sqrt_start_SI_i),
		.Ready_SI_i(Ready_SO_o),
		.Operand_a_DI_i(Operand_a_DI_i),
		.Operand_b_DI_i(Operand_b_DI_i),
		.RM_SI_i(RM_SI_i),
		.Format_sel_SI_i(Format_sel_SI_i),
		.Start_SO_o(Start_S),
		.Exp_a_DO_norm_o(Exp_a_D),
		.Exp_b_DO_norm_o(Exp_b_D),
		.Mant_a_DO_norm_o(Mant_a_D),
		.Mant_b_DO_norm_o(Mant_b_D),
		.RM_dly_SO_o(RM_dly_S),
		.Sign_z_DO_o(Sign_z_D),
		.Inf_a_SO_o(Inf_a_S),
		.Inf_b_SO_o(Inf_b_S),
		.Zero_a_SO_o(Zero_a_S),
		.Zero_b_SO_o(Zero_b_S),
		.NaN_a_SO_o(NaN_a_S),
		.NaN_b_SO_o(NaN_b_S),
		.SNaN_SO_o(SNaN_S),
		.Special_case_SBO_o(Special_case_SB),
		.Special_case_dly_SBO_o(Special_case_dly_SB)
	);
	nrbd_nrsc_mvp nrbd_nrsc_U0(
		.Clk_CI_i(Clk_CI_i),
		.Rst_RBI_i(Rst_RBI_i),
		.Div_start_SI_i(Div_start_SI_i),
		.Sqrt_start_SI_i(Sqrt_start_SI_i),
		.Start_SI_i(Start_S),
		.Kill_SI_i(Kill_SI_i),
		.Special_case_SBI_i(Special_case_SB),
		.Special_case_dly_SBI_i(Special_case_dly_SB),
		.Div_enable_SO_o(Div_enable_S),
		.Sqrt_enable_SO_o(Sqrt_enable_S),
		.Precision_ctl_SI_i(Precision_ctl_SI_i),
		.Format_sel_SI_i(Format_sel_SI_i),
		.Exp_a_DI_i(Exp_a_D),
		.Exp_b_DI_i(Exp_b_D),
		.Mant_a_DI_i(Mant_a_D),
		.Mant_b_DI_i(Mant_b_D),
		.Full_precision_SO_o(Full_precision_S),
		.FP32_SO_o(FP32_S),
		.FP64_SO_o(FP64_S),
		.FP16_SO_o(FP16_S),
		.FP16ALT_SO_o(FP16ALT_S),
		.Ready_SO_o(Ready_SO_o),
		.Done_SO_o(Done_SO_o),
		.Exp_z_DO_o(Exp_z_D),
		.Mant_z_DO_o(Mant_z_D)
	);
	norm_div_sqrt_mvp fpu_norm_U0(
		.Mant_in_DI_i(Mant_z_D),
		.Exp_in_DI_i(Exp_z_D),
		.Sign_in_DI_i(Sign_z_D),
		.Div_enable_SI_i(Div_enable_S),
		.Sqrt_enable_SI_i(Sqrt_enable_S),
		.Inf_a_SI_i(Inf_a_S),
		.Inf_b_SI_i(Inf_b_S),
		.Zero_a_SI_i(Zero_a_S),
		.Zero_b_SI_i(Zero_b_S),
		.NaN_a_SI_i(NaN_a_S),
		.NaN_b_SI_i(NaN_b_S),
		.SNaN_SI_i(SNaN_S),
		.RM_SI_i(RM_dly_S),
		.Full_precision_SI_i(Full_precision_S),
		.FP32_SI_i(FP32_S),
		.FP64_SI_i(FP64_S),
		.FP16_SI_i(FP16_S),
		.FP16ALT_SI_i(FP16ALT_S),
		.Result_DO_o(Result_DO_o),
		.Fflags_SO_o(Fflags_SO_o)
	);
endmodule
