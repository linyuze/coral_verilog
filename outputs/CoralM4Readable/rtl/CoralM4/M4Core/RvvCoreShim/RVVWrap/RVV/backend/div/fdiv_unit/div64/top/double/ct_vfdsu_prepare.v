// 直接子实例  ct_vfdsu_ff1 ×2   gated_clk_cell ×1
// CoralNPU M4 | ct_vfdsu_prepare | SV → Verilog
module ct_vfdsu_prepare (
	cp0_vfpu_icg_en_i,
	cp0_yy_clk_en_i,
	cpurst_b_i,
	ex1_div_i,
	ex1_divisor_o,
	ex1_double_i,
	ex1_pipedown_i,
	ex1_remainder_o,
	ex1_scalar_i,
	ex1_single_i,
	ex1_half_i,
	ex1_bfloat_i,
	ex1_sqrt_i,
	ex1_src0_i,
	ex1_src1_i,
	ex1_static_rm_i,
	forever_cpuclk_i,
	pad_yy_icg_scan_en_i,
	vfdsu_ex2_div_o,
	vfdsu_ex2_double_o,
	vfdsu_ex2_dz_o,
	vfdsu_ex2_expnt_add0_o,
	vfdsu_ex2_expnt_add1_o,
	vfdsu_ex2_nv_o,
	vfdsu_ex2_of_rm_lfn_o,
	vfdsu_ex2_op0_norm_o,
	vfdsu_ex2_op1_norm_o,
	vfdsu_ex2_qnan_f_o,
	vfdsu_ex2_qnan_sign_o,
	vfdsu_ex2_result_inf_o,
	vfdsu_ex2_result_qnan_o,
	vfdsu_ex2_result_sign_o,
	vfdsu_ex2_result_zero_o,
	vfdsu_ex2_rm_o,
	vfdsu_ex2_single_o,
	vfdsu_ex2_half_o,
	vfdsu_ex2_bfloat_o,
	vfdsu_ex2_sqrt_o,
	vfdsu_ex2_srt_skip_o,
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
	input wire forever_cpuclk_i;  // 输入 forever_cpuclk
	input wire pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	input wire vfpu_yy_xx_dqnan_i;  // 输入 vfpu yy xx dqnan
	input wire [2:0] vfpu_yy_xx_rm_i;  // 输入 vfpu yy xx rm
	output wire [52:0] ex1_divisor_o;  // 输出 ex
	output wire [59:0] ex1_remainder_o;  // 输出 ex
	output reg vfdsu_ex2_div_o;  // 输出 vfdsu ex 除法
	output reg vfdsu_ex2_double_o;  // 输出 vfdsu ex
	output reg vfdsu_ex2_dz_o;  // 输出 vfdsu ex dz
	output reg [12:0] vfdsu_ex2_expnt_add0_o;  // 输出 vfdsu ex expnt 加法
	output reg [12:0] vfdsu_ex2_expnt_add1_o;  // 输出 vfdsu ex expnt 加法
	output reg vfdsu_ex2_nv_o;  // 输出 vfdsu ex nv
	output reg vfdsu_ex2_of_rm_lfn_o;  // 输出 vfdsu ex of rm lfn
	output reg vfdsu_ex2_op0_norm_o;  // 输出 vfdsu ex 操作码 norm
	output reg vfdsu_ex2_op1_norm_o;  // 输出 vfdsu ex 操作码 norm
	output reg [51:0] vfdsu_ex2_qnan_f_o;  // 输出 vfdsu ex qnan f
	output reg vfdsu_ex2_qnan_sign_o;  // 输出 vfdsu ex qnan 符号
	output reg vfdsu_ex2_result_inf_o;  // 输出 vfdsu ex inf
	output reg vfdsu_ex2_result_qnan_o;  // 输出 vfdsu ex qnan
	output reg vfdsu_ex2_result_sign_o;  // 输出 vfdsu ex 符号
	output reg vfdsu_ex2_result_zero_o;  // 输出 vfdsu ex 零
	output reg [2:0] vfdsu_ex2_rm_o;  // 输出 vfdsu ex rm
	output reg vfdsu_ex2_single_o;  // 输出 vfdsu ex
	output reg vfdsu_ex2_half_o;  // 输出 vfdsu ex half
	output reg vfdsu_ex2_bfloat_o;  // 输出 vfdsu ex
	output reg vfdsu_ex2_sqrt_o;  // 输出 vfdsu ex 开方
	output reg vfdsu_ex2_srt_skip_o;  // 输出 vfdsu ex srt skip
	reg [12:0] ex1_expnt_adder_op1;
	reg ex1_of_result_lfn;
	reg [51:0] ex1_qnan_f;
	reg ex1_qnan_sign;
	wire div_sign;
	wire ex1_div_dz;
	wire [52:0] ex1_div_noid_nor_srt_op0;
	wire [52:0] ex1_div_noid_nor_srt_op1;
	wire [52:0] ex1_div_nor_srt_op0;
	wire [52:0] ex1_div_nor_srt_op1;
	wire ex1_div_nv;
	wire [12:0] ex1_div_op0_expnt;
	wire [12:0] ex1_div_op1_expnt;
	wire ex1_div_rst_inf;
	wire ex1_div_rst_qnan;
	wire ex1_div_rst_zero;
	wire [52:0] ex1_div_srt_op0;
	wire [52:0] ex1_div_srt_op1;
	wire ex1_doub_expnt0_max;
	wire ex1_doub_expnt0_zero;
	wire ex1_doub_expnt1_max;
	wire ex1_doub_expnt1_zero;
	wire ex1_doub_frac0_all0;
	wire ex1_doub_frac1_all0;
	wire ex1_dz;
	wire ex1_expnt0_max;
	wire ex1_expnt0_zero;
	wire ex1_expnt1_max;
	wire ex1_expnt1_zero;
	wire [12:0] ex1_expnt_adder_op0;
	wire ex1_frac0_all0;
	wire ex1_frac0_msb;
	wire ex1_frac1_all0;
	wire ex1_frac1_msb;
	wire ex1_half_expnt0_max;
	wire ex1_half_expnt0_zero;
	wire ex1_half_expnt1_max;
	wire ex1_half_expnt1_zero;
	wire ex1_half_frac0_all0;
	wire ex1_half_frac1_all0;
	wire ex1_bfloat_expnt0_max;
	wire ex1_bfloat_expnt1_max;
	wire ex1_bfloat_expnt0_zero;
	wire ex1_bfloat_expnt1_zero;
	wire ex1_bfloat_frac0_all0;
	wire ex1_bfloat_frac1_all0;
	wire ex1_nv;
	wire ex1_op0_cnan;
	wire [51:0] ex1_op0_f;
	wire ex1_op0_id;
	wire ex1_op0_id_nor;
	wire ex1_op0_inf;
	wire ex1_op0_is_qnan;
	wire ex1_op0_is_snan;
	wire ex1_op0_norm;
	wire ex1_op0_qnan;
	wire ex1_op0_sign;
	wire ex1_op0_snan;
	wire ex1_op0_tt_zero;
	wire ex1_op0_zero;
	wire ex1_op1_cnan;
	wire [51:0] ex1_op1_f;
	wire ex1_op1_id;
	wire ex1_op1_id_nor;
	wire ex1_op1_inf;
	wire ex1_op1_is_qnan;
	wire ex1_op1_is_snan;
	wire ex1_op1_norm;
	wire ex1_op1_qnan;
	wire ex1_op1_sign;
	wire ex1_op1_snan;
	wire ex1_op1_tt_zero;
	wire ex1_op1_zero;
	wire [63:0] ex1_oper0;
	wire [51:0] ex1_oper0_frac;
	wire ex1_oper0_high_all1;
	wire [12:0] ex1_oper0_id_expnt;
	wire [51:0] ex1_oper0_id_frac;
	wire [63:0] ex1_oper1;
	wire [51:0] ex1_oper1_frac;
	wire ex1_oper1_high_all1;
	wire [12:0] ex1_oper1_id_expnt;
	wire [51:0] ex1_oper1_id_frac;
	wire ex1_pipe_clk;
	wire ex1_pipe_clk_en;
	wire ex1_result_inf;
	wire ex1_result_qnan;
	wire ex1_result_sign;
	wire ex1_result_zero;
	wire [2:0] ex1_rm;
	wire ex1_rst_default_qnan;
	wire ex1_sing_expnt0_max;
	wire ex1_sing_expnt0_zero;
	wire ex1_sing_expnt1_max;
	wire ex1_sing_expnt1_zero;
	wire ex1_sing_frac0_all0;
	wire ex1_sing_frac1_all0;
	wire ex1_sqrt_expnt_odd;
	wire ex1_sqrt_expnt_result_odd;
	wire ex1_sqrt_nv;
	wire [12:0] ex1_sqrt_op1_expnt;
	wire ex1_sqrt_rst_inf;
	wire ex1_sqrt_rst_qnan;
	wire ex1_sqrt_rst_zero;
	wire [52:0] ex1_sqrt_srt_op0;
	wire ex1_srt_skip;
	wire [59:0] sqrt_remainder;
	wire sqrt_sign;
	assign ex1_oper0[63:0] = ex1_src0_i[63:0];
	assign ex1_oper1[63:0] = ex1_src1_i[63:0];
	assign ex1_op0_sign = (ex1_double_i ? ex1_oper0[63] : (ex1_single_i ? ex1_oper0[31] : (ex1_half_i ? ex1_oper0[15] : ex1_oper0[15])));
	assign ex1_op1_sign = (ex1_double_i ? ex1_oper1[63] : (ex1_single_i ? ex1_oper1[31] : (ex1_half_i ? ex1_oper1[15] : ex1_oper1[15])));
	assign div_sign = ex1_op0_sign ^ ex1_op1_sign;
	assign sqrt_sign = ex1_op0_sign;
	assign ex1_result_sign = (ex1_div_i ? div_sign : sqrt_sign);
	assign ex1_doub_expnt0_max = &ex1_oper0[62:52];
	assign ex1_sing_expnt0_max = &ex1_oper0[30:23];
	assign ex1_doub_expnt1_max = &ex1_oper1[62:52];
	assign ex1_sing_expnt1_max = &ex1_oper1[30:23];
	assign ex1_half_expnt0_max = &ex1_oper0[14:10];
	assign ex1_half_expnt1_max = &ex1_oper1[14:10];
	assign ex1_bfloat_expnt0_max = &ex1_oper0[14:7];
	assign ex1_bfloat_expnt1_max = &ex1_oper1[14:7];
	assign ex1_expnt0_max = (ex1_double_i ? ex1_doub_expnt0_max : (ex1_single_i ? ex1_sing_expnt0_max : (ex1_half_i ? ex1_half_expnt0_max : ex1_bfloat_expnt0_max)));
	assign ex1_expnt1_max = (ex1_double_i ? ex1_doub_expnt1_max : (ex1_single_i ? ex1_sing_expnt1_max : (ex1_half_i ? ex1_half_expnt1_max : ex1_bfloat_expnt1_max)));
	assign ex1_doub_expnt0_zero = ~|ex1_oper0[62:52];
	assign ex1_sing_expnt0_zero = ~|ex1_oper0[30:23];
	assign ex1_doub_expnt1_zero = ~|ex1_oper1[62:52];
	assign ex1_sing_expnt1_zero = ~|ex1_oper1[30:23];
	assign ex1_half_expnt0_zero = ~|ex1_oper0[14:10];
	assign ex1_half_expnt1_zero = ~|ex1_oper1[14:10];
	assign ex1_bfloat_expnt0_zero = ~|ex1_oper0[14:7];
	assign ex1_bfloat_expnt1_zero = ~|ex1_oper1[14:7];
	assign ex1_expnt0_zero = (ex1_double_i ? ex1_doub_expnt0_zero : (ex1_single_i ? ex1_sing_expnt0_zero : (ex1_half_i ? ex1_half_expnt0_zero : ex1_bfloat_expnt0_zero)));
	assign ex1_expnt1_zero = (ex1_double_i ? ex1_doub_expnt1_zero : (ex1_single_i ? ex1_sing_expnt1_zero : (ex1_half_i ? ex1_half_expnt1_zero : ex1_bfloat_expnt1_zero)));
	assign ex1_doub_frac0_all0 = ~|ex1_oper0[51:0];
	assign ex1_sing_frac0_all0 = ~|ex1_oper0[22:0];
	assign ex1_doub_frac1_all0 = ~|ex1_oper1[51:0];
	assign ex1_sing_frac1_all0 = ~|ex1_oper1[22:0];
	assign ex1_half_frac0_all0 = ~|ex1_oper0[9:0];
	assign ex1_half_frac1_all0 = ~|ex1_oper1[9:0];
	assign ex1_bfloat_frac0_all0 = ~|ex1_oper0[6:0];
	assign ex1_bfloat_frac1_all0 = ~|ex1_oper1[6:0];
	assign ex1_frac0_all0 = (ex1_double_i ? ex1_doub_frac0_all0 : (ex1_single_i ? ex1_sing_frac0_all0 : (ex1_half_i ? ex1_half_frac0_all0 : ex1_bfloat_frac0_all0)));
	assign ex1_frac1_all0 = (ex1_double_i ? ex1_doub_frac1_all0 : (ex1_single_i ? ex1_sing_frac1_all0 : (ex1_half_i ? ex1_half_frac1_all0 : ex1_bfloat_frac1_all0)));
	assign ex1_frac0_msb = (ex1_double_i ? ex1_oper0[51] : (ex1_single_i ? ex1_oper0[22] : (ex1_half_i ? ex1_oper0[9] : ex1_oper0[6])));
	assign ex1_frac1_msb = (ex1_double_i ? ex1_oper1[51] : (ex1_single_i ? ex1_oper1[22] : (ex1_half_i ? ex1_oper1[9] : ex1_oper1[6])));
	assign ex1_oper0_high_all1 = (ex1_single_i ? &ex1_oper0[63:32] : &ex1_oper0[63:16]);
	assign ex1_oper1_high_all1 = (ex1_single_i ? &ex1_oper1[63:32] : &ex1_oper1[63:16]);
	assign ex1_op0_inf = (ex1_expnt0_max && ex1_frac0_all0) && ~ex1_op0_cnan;
	assign ex1_op1_inf = (ex1_expnt1_max && ex1_frac1_all0) && ~ex1_op1_cnan;
	assign ex1_op0_zero = (ex1_expnt0_zero && ex1_frac0_all0) && ~ex1_op0_cnan;
	assign ex1_op1_zero = (ex1_expnt1_zero && ex1_frac1_all0) && ~ex1_op1_cnan;
	assign ex1_op0_id = (ex1_expnt0_zero && ~ex1_frac0_all0) && ~ex1_op0_cnan;
	assign ex1_op1_id = (ex1_expnt1_zero && ~ex1_frac1_all0) && ~ex1_op1_cnan;
	assign ex1_op0_id_nor = ex1_op0_id;
	assign ex1_op1_id_nor = ex1_op1_id;
	assign ex1_op0_cnan = (ex1_scalar_i && !ex1_double_i) && !ex1_oper0_high_all1;
	assign ex1_op1_cnan = (ex1_scalar_i && !ex1_double_i) && !ex1_oper1_high_all1;
	assign ex1_op0_snan = ((ex1_expnt0_max && ~ex1_frac0_all0) && ~ex1_frac0_msb) && ~ex1_op0_cnan;
	assign ex1_op1_snan = ((ex1_expnt1_max && ~ex1_frac1_all0) && ~ex1_frac1_msb) && ~ex1_op1_cnan;
	assign ex1_op0_qnan = (ex1_expnt0_max && ex1_frac0_msb) || ex1_op0_cnan;
	assign ex1_op1_qnan = (ex1_expnt1_max && ex1_frac1_msb) || ex1_op1_cnan;
	ct_vfdsu_ff1 x_frac0_expnt(
		.fanc_shift_num_o(ex1_oper0_id_frac[51:0]),
		.frac_bin_val_o(ex1_oper0_id_expnt[12:0]),
		.frac_num_i(ex1_oper0_frac[51:0])
	);
	ct_vfdsu_ff1 x_frac1_expnt(
		.fanc_shift_num_o(ex1_oper1_id_frac[51:0]),
		.frac_bin_val_o(ex1_oper1_id_expnt[12:0]),
		.frac_num_i(ex1_oper1_frac[51:0])
	);
	assign ex1_oper0_frac[51:0] = (ex1_double_i ? ex1_oper0[51:0] : (ex1_single_i ? {ex1_oper0[22:0], 29'b00000000000000000000000000000} : (ex1_half_i ? {ex1_oper0[9:0], 42'b000000000000000000000000000000000000000000} : {ex1_oper0[6:0], 45'b000000000000000000000000000000000000000000000})));
	assign ex1_oper1_frac[51:0] = (ex1_double_i ? ex1_oper1[51:0] : (ex1_single_i ? {ex1_oper1[22:0], 29'b00000000000000000000000000000} : (ex1_half_i ? {ex1_oper1[9:0], 42'b000000000000000000000000000000000000000000} : {ex1_oper1[6:0], 45'b000000000000000000000000000000000000000000000})));
	assign ex1_div_op0_expnt[12:0] = (ex1_double_i ? {2'b00, ex1_oper0[62:52]} : (ex1_single_i ? {5'b00000, ex1_oper0[30:23]} : (ex1_half_i ? {8'b00000000, ex1_oper0[14:10]} : {5'b00000, ex1_oper0[14:7]})));
	assign ex1_expnt_adder_op0[12:0] = (ex1_op0_id_nor ? ex1_oper0_id_expnt[12:0] : ex1_div_op0_expnt[12:0]);
	assign ex1_div_op1_expnt[12:0] = (ex1_double_i ? {2'b00, ex1_oper1[62:52]} : (ex1_single_i ? {5'b00000, ex1_oper1[30:23]} : (ex1_half_i ? {8'b00000000, ex1_oper1[14:10]} : {5'b00000, ex1_oper1[14:7]})));
	assign ex1_sqrt_op1_expnt[12:0] = (ex1_double_i ? {3'b000, {10 {1'b1}}} : (ex1_single_i ? {6'b000000, {7 {1'b1}}} : (ex1_half_i ? {9'b000000000, {4 {1'b1}}} : {6'b000000, {7 {1'b1}}})));
	always @(ex1_oper1_id_expnt[12:0] or ex1_div_i or ex1_op1_id_nor or ex1_sqrt_op1_expnt[12:0] or ex1_sqrt_i or ex1_div_op1_expnt[12:0])
		case ({ex1_div_i, ex1_sqrt_i})
			2'b10: ex1_expnt_adder_op1[12:0] = (ex1_op1_id_nor ? ex1_oper1_id_expnt[12:0] : ex1_div_op1_expnt[12:0]);
			2'b01: ex1_expnt_adder_op1[12:0] = ex1_sqrt_op1_expnt[12:0];
			default: ex1_expnt_adder_op1[12:0] = 13'b0000000000000;
		endcase
	assign ex1_sqrt_expnt_result_odd = ex1_expnt_adder_op0[0] ^ ex1_expnt_adder_op1[0];
	assign ex1_nv = (ex1_div_i && ex1_div_nv) || (ex1_sqrt_i && ex1_sqrt_nv);
	assign ex1_div_nv = ((ex1_op0_snan || ex1_op1_snan) || (ex1_op0_tt_zero && ex1_op1_tt_zero)) || (ex1_op0_inf && ex1_op1_inf);
	assign ex1_op0_tt_zero = ex1_op0_zero;
	assign ex1_op1_tt_zero = ex1_op1_zero;
	assign ex1_sqrt_nv = ex1_op0_snan || (ex1_op0_sign && (ex1_op0_norm || ex1_op0_inf));
	assign ex1_op0_norm = ((!ex1_expnt0_zero && !ex1_expnt0_max) && !ex1_op0_cnan) || ex1_op0_id_nor;
	assign ex1_op1_norm = ((!ex1_expnt1_zero && !ex1_expnt1_max) && !ex1_op1_cnan) || ex1_op1_id_nor;
	assign ex1_dz = ex1_div_i && ex1_div_dz;
	assign ex1_div_dz = ex1_op1_tt_zero && ex1_op0_norm;
	assign ex1_sqrt_expnt_odd = ex1_sqrt_expnt_result_odd;
	assign ex1_result_zero = (ex1_div_rst_zero && ex1_div_i) || (ex1_sqrt_rst_zero && ex1_sqrt_i);
	assign ex1_div_rst_zero = (ex1_op0_tt_zero && ex1_op1_norm) || ((!ex1_expnt0_max && !ex1_op0_cnan) && ex1_op1_inf);
	assign ex1_sqrt_rst_zero = ex1_op0_tt_zero;
	assign ex1_result_qnan = ((ex1_div_rst_qnan && ex1_div_i) || (ex1_sqrt_rst_qnan && ex1_sqrt_i)) || ex1_nv;
	assign ex1_div_rst_qnan = ex1_op0_qnan || ex1_op1_qnan;
	assign ex1_sqrt_rst_qnan = ex1_op0_qnan;
	assign ex1_rst_default_qnan = (((ex1_div_i && ex1_op0_zero) && ex1_op1_zero) || ((ex1_div_i && ex1_op0_inf) && ex1_op1_inf)) || ((ex1_sqrt_i && ex1_op0_sign) && (ex1_op0_norm || ex1_op0_inf));
	assign ex1_result_inf = ((ex1_div_rst_inf && ex1_div_i) || (ex1_sqrt_rst_inf && ex1_sqrt_i)) || ex1_dz;
	assign ex1_div_rst_inf = (ex1_op0_inf && !ex1_expnt1_max) && !ex1_op1_cnan;
	assign ex1_sqrt_rst_inf = ex1_op0_inf && !ex1_op0_sign;
	assign ex1_rm[2:0] = ((ex1_static_rm_i[2:0] == 3'b111) || !ex1_scalar_i ? vfpu_yy_xx_rm_i[2:0] : ex1_static_rm_i[2:0]);
	always @(ex1_rm[2:0] or ex1_result_sign)
		case (ex1_rm[2:0])
			3'b000: ex1_of_result_lfn = 1'b0;
			3'b001: ex1_of_result_lfn = 1'b1;
			3'b010: ex1_of_result_lfn = !ex1_result_sign;
			3'b011: ex1_of_result_lfn = ex1_result_sign;
			3'b100: ex1_of_result_lfn = 1'b0;
			default: ex1_of_result_lfn = 1'b0;
		endcase
	assign ex1_remainder_o[59:0] = ({60 {ex1_div_i}} & {5'b00000, ex1_div_srt_op0[52:0], 2'b00}) | ({60 {ex1_sqrt_i}} & sqrt_remainder[59:0]);
	assign ex1_divisor_o[52:0] = ex1_div_srt_op1[52:0];
	assign ex1_div_srt_op0[52:0] = ex1_div_nor_srt_op0[52:0];
	assign ex1_div_srt_op1[52:0] = ex1_div_nor_srt_op1[52:0];
	assign ex1_div_noid_nor_srt_op0[52:0] = (ex1_double_i ? {1'b1, ex1_oper0[51:0]} : (ex1_single_i ? {1'b1, ex1_oper0[22:0], 29'b00000000000000000000000000000} : (ex1_half_i ? {1'b1, ex1_oper0[9:0], 42'b000000000000000000000000000000000000000000} : {1'b1, ex1_oper0[6:0], 45'b000000000000000000000000000000000000000000000})));
	assign ex1_div_noid_nor_srt_op1[52:0] = (ex1_double_i ? {1'b1, ex1_oper1[51:0]} : (ex1_single_i ? {1'b1, ex1_oper1[22:0], 29'b00000000000000000000000000000} : (ex1_half_i ? {1'b1, ex1_oper1[9:0], 42'b000000000000000000000000000000000000000000} : {1'b1, ex1_oper1[6:0], 45'b000000000000000000000000000000000000000000000})));
	assign ex1_div_nor_srt_op0[52:0] = (ex1_op0_id_nor ? {ex1_oper0_id_frac[51:0], 1'b0} : ex1_div_noid_nor_srt_op0[52:0]);
	assign ex1_div_nor_srt_op1[52:0] = (ex1_op1_id_nor ? {ex1_oper1_id_frac[51:0], 1'b0} : ex1_div_noid_nor_srt_op1[52:0]);
	assign sqrt_remainder[59:0] = (ex1_sqrt_expnt_odd ? {5'b00000, ex1_sqrt_srt_op0[52:0], 2'b00} : {6'b000000, ex1_sqrt_srt_op0[52:0], 1'b0});
	assign ex1_sqrt_srt_op0[52:0] = ex1_div_srt_op0[52:0];
	assign ex1_op0_is_snan = ex1_op0_snan;
	assign ex1_op1_is_snan = ex1_op1_snan && ex1_div_i;
	assign ex1_op0_is_qnan = ex1_op0_qnan;
	assign ex1_op1_is_qnan = ex1_op1_qnan && ex1_div_i;
	assign ex1_op0_f[51:0] = (ex1_op0_cnan ? 52'b0000000000000000000000000000000000000000000000000000 : ex1_oper0[51:0]);
	assign ex1_op1_f[51:0] = (ex1_op1_cnan ? 52'b0000000000000000000000000000000000000000000000000000 : ex1_oper1[51:0]);
	always @(ex1_op0_is_snan or ex1_op0_is_qnan or ex1_op0_f[51:0] or ex1_rst_default_qnan or ex1_op1_f[51:0] or vfpu_yy_xx_dqnan_i or ex1_op1_is_snan or ex1_op1_is_qnan)
		if (ex1_rst_default_qnan)
			ex1_qnan_f[51:0] = 52'b1000000000000000000000000000000000000000000000000000;
		else if (ex1_op0_is_snan && vfpu_yy_xx_dqnan_i)
			ex1_qnan_f[51:0] = ex1_op0_f[51:0];
		else if (ex1_op1_is_snan && vfpu_yy_xx_dqnan_i)
			ex1_qnan_f[51:0] = ex1_op1_f[51:0];
		else if (ex1_op0_is_qnan && vfpu_yy_xx_dqnan_i)
			ex1_qnan_f[51:0] = ex1_op0_f[51:0];
		else if (ex1_op1_is_qnan && vfpu_yy_xx_dqnan_i)
			ex1_qnan_f[51:0] = ex1_op1_f[51:0];
		else
			ex1_qnan_f[51:0] = 52'b1000000000000000000000000000000000000000000000000000;
	always @(ex1_op0_is_snan or ex1_op0_cnan or ex1_op0_is_qnan or ex1_op1_sign or ex1_op0_sign or ex1_rst_default_qnan or vfpu_yy_xx_dqnan_i or ex1_op1_cnan or ex1_op1_is_snan or ex1_op1_is_qnan)
		if (ex1_rst_default_qnan)
			ex1_qnan_sign = 1'b0;
		else if (ex1_op0_is_snan && vfpu_yy_xx_dqnan_i)
			ex1_qnan_sign = ex1_op0_sign;
		else if (ex1_op1_is_snan && vfpu_yy_xx_dqnan_i)
			ex1_qnan_sign = ex1_op1_sign;
		else if (ex1_op0_is_qnan && vfpu_yy_xx_dqnan_i)
			ex1_qnan_sign = ex1_op0_sign && !ex1_op0_cnan;
		else if (ex1_op1_is_qnan && vfpu_yy_xx_dqnan_i)
			ex1_qnan_sign = ex1_op1_sign && !ex1_op1_cnan;
		else
			ex1_qnan_sign = 1'b0;
	assign ex1_srt_skip = (ex1_result_zero || ex1_result_qnan) || ex1_result_inf;
	gated_clk_cell x_ex1_pipe_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(ex1_pipe_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(ex1_pipe_clk_en),
		.module_en_i(cp0_vfpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign ex1_pipe_clk_en = ex1_pipedown_i;
	always @(posedge ex1_pipe_clk or negedge cpurst_b_i)
		if (!cpurst_b_i) begin
			vfdsu_ex2_result_zero_o <= 1'b0;
			vfdsu_ex2_result_qnan_o <= 1'b0;
			vfdsu_ex2_result_inf_o <= 1'b0;
			vfdsu_ex2_result_sign_o <= 1'b0;
			vfdsu_ex2_op0_norm_o <= 1'b0;
			vfdsu_ex2_op1_norm_o <= 1'b0;
			vfdsu_ex2_expnt_add0_o[12:0] <= 13'b0000000000000;
			vfdsu_ex2_expnt_add1_o[12:0] <= 13'b0000000000000;
			vfdsu_ex2_nv_o <= 1'b0;
			vfdsu_ex2_dz_o <= 1'b0;
			vfdsu_ex2_srt_skip_o <= 1'b0;
			vfdsu_ex2_of_rm_lfn_o <= 1'b0;
			vfdsu_ex2_qnan_sign_o <= 1'b0;
			vfdsu_ex2_qnan_f_o[51:0] <= 52'b0000000000000000000000000000000000000000000000000000;
			vfdsu_ex2_rm_o[2:0] <= 3'b000;
			vfdsu_ex2_div_o <= 1'b0;
			vfdsu_ex2_sqrt_o <= 1'b0;
			vfdsu_ex2_double_o <= 1'b0;
			vfdsu_ex2_single_o <= 1'b0;
			vfdsu_ex2_half_o <= 1'b0;
			vfdsu_ex2_bfloat_o <= 1'b0;
		end
		else if (ex1_pipedown_i) begin
			vfdsu_ex2_result_zero_o <= ex1_result_zero;
			vfdsu_ex2_result_qnan_o <= ex1_result_qnan;
			vfdsu_ex2_result_inf_o <= ex1_result_inf;
			vfdsu_ex2_result_sign_o <= ex1_result_sign;
			vfdsu_ex2_op0_norm_o <= ex1_op0_norm;
			vfdsu_ex2_op1_norm_o <= ex1_op1_norm;
			vfdsu_ex2_expnt_add0_o[12:0] <= ex1_expnt_adder_op0[12:0];
			vfdsu_ex2_expnt_add1_o[12:0] <= ex1_expnt_adder_op1[12:0];
			vfdsu_ex2_nv_o <= ex1_nv;
			vfdsu_ex2_dz_o <= ex1_dz;
			vfdsu_ex2_srt_skip_o <= ex1_srt_skip;
			vfdsu_ex2_of_rm_lfn_o <= ex1_of_result_lfn;
			vfdsu_ex2_qnan_sign_o <= ex1_qnan_sign;
			vfdsu_ex2_qnan_f_o[51:0] <= ex1_qnan_f[51:0];
			vfdsu_ex2_rm_o[2:0] <= ex1_rm[2:0];
			vfdsu_ex2_div_o <= ex1_div_i;
			vfdsu_ex2_sqrt_o <= ex1_sqrt_i;
			vfdsu_ex2_double_o <= ex1_double_i;
			vfdsu_ex2_single_o <= ex1_single_i;
			vfdsu_ex2_half_o <= ex1_half_i;
			vfdsu_ex2_bfloat_o <= ex1_bfloat_i;
		end
		else begin
			vfdsu_ex2_result_zero_o <= vfdsu_ex2_result_zero_o;
			vfdsu_ex2_result_qnan_o <= vfdsu_ex2_result_qnan_o;
			vfdsu_ex2_result_inf_o <= vfdsu_ex2_result_inf_o;
			vfdsu_ex2_result_sign_o <= vfdsu_ex2_result_sign_o;
			vfdsu_ex2_op0_norm_o <= vfdsu_ex2_op0_norm_o;
			vfdsu_ex2_op1_norm_o <= vfdsu_ex2_op1_norm_o;
			vfdsu_ex2_expnt_add0_o[12:0] <= vfdsu_ex2_expnt_add0_o[12:0];
			vfdsu_ex2_expnt_add1_o[12:0] <= vfdsu_ex2_expnt_add1_o[12:0];
			vfdsu_ex2_nv_o <= vfdsu_ex2_nv_o;
			vfdsu_ex2_dz_o <= vfdsu_ex2_dz_o;
			vfdsu_ex2_srt_skip_o <= vfdsu_ex2_srt_skip_o;
			vfdsu_ex2_of_rm_lfn_o <= vfdsu_ex2_of_rm_lfn_o;
			vfdsu_ex2_qnan_sign_o <= vfdsu_ex2_qnan_sign_o;
			vfdsu_ex2_qnan_f_o[51:0] <= vfdsu_ex2_qnan_f_o[51:0];
			vfdsu_ex2_rm_o[2:0] <= vfdsu_ex2_rm_o[2:0];
			vfdsu_ex2_div_o <= vfdsu_ex2_div_o;
			vfdsu_ex2_sqrt_o <= vfdsu_ex2_sqrt_o;
			vfdsu_ex2_double_o <= vfdsu_ex2_double_o;
			vfdsu_ex2_single_o <= vfdsu_ex2_single_o;
			vfdsu_ex2_half_o <= vfdsu_ex2_half_o;
			vfdsu_ex2_bfloat_o <= vfdsu_ex2_bfloat_o;
		end
endmodule
