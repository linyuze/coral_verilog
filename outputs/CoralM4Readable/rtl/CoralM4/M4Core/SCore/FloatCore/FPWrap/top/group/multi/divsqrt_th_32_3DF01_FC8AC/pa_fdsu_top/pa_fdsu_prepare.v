// 直接子实例  pa_fdsu_ff1 ×1
// CoralNPU M4 | pa_fdsu_prepare | SV → Verilog
module pa_fdsu_prepare (
	dp_xx_ex1_rm_i,
	ex1_div_o,
	ex1_divisor_o,
	ex1_expnt_adder_op0_o,
	ex1_expnt_adder_op1_o,
	ex1_of_result_lfn_o,
	ex1_op0_id_i,
	ex1_op0_sign_o,
	ex1_op1_id_i,
	ex1_op1_id_vld_o,
	ex1_op1_sel_i,
	ex1_oper_id_expnt_o,
	ex1_oper_id_expnt_f_i,
	ex1_oper_id_frac_o,
	ex1_oper_id_frac_f_i,
	ex1_remainder_o,
	ex1_result_sign_o,
	ex1_rm_o,
	ex1_sqrt_o,
	fdsu_ex1_sel_i,
	idu_fpu_ex1_func_i,
	idu_fpu_ex1_srcf0_i,
	idu_fpu_ex1_srcf1_i
);
	input wire [2:0] dp_xx_ex1_rm_i;  // 输入 dp xx ex rm
	input wire ex1_op0_id_i;  // 输入 ex 操作码 编号
	input wire ex1_op1_id_i;  // 输入 ex 操作码 编号
	input wire ex1_op1_sel_i;  // 输入 ex 操作码 选择
	input wire [12:0] ex1_oper_id_expnt_f_i;  // 输入 ex oper 编号 expnt f
	input wire [51:0] ex1_oper_id_frac_f_i;  // 输入 ex oper 编号 frac f
	input wire fdsu_ex1_sel_i;  // 输入 fdsu ex 选择
	input wire [9:0] idu_fpu_ex1_func_i;  // 输入 idu fpu ex func
	input wire [31:0] idu_fpu_ex1_srcf0_i;  // 输入 idu fpu ex srcf
	input wire [31:0] idu_fpu_ex1_srcf1_i;  // 输入 idu fpu ex srcf
	output wire ex1_div_o;  // 输出 ex 除法
	output wire [23:0] ex1_divisor_o;  // 输出 ex
	output wire [12:0] ex1_expnt_adder_op0_o;  // 输出 ex expnt adder 操作码
	output reg [12:0] ex1_expnt_adder_op1_o;  // 输出 ex expnt adder 操作码
	output reg ex1_of_result_lfn_o;  // 输出 ex of lfn
	output wire ex1_op0_sign_o;  // 输出 ex 操作码 符号
	output wire ex1_op1_id_vld_o;  // 输出 ex 操作码 编号 vld
	output wire [12:0] ex1_oper_id_expnt_o;  // 输出 ex oper 编号 expnt
	output wire [51:0] ex1_oper_id_frac_o;  // 输出 ex oper 编号 frac
	output wire [31:0] ex1_remainder_o;  // 输出 ex
	output wire ex1_result_sign_o;  // 输出 ex 符号
	output wire [2:0] ex1_rm_o;  // 输出 ex rm
	output wire ex1_sqrt_o;  // 输出 ex 开方
	wire div_sign;
	wire [52:0] ex1_div_noid_nor_srt_op0;
	wire [52:0] ex1_div_noid_nor_srt_op1;
	wire [52:0] ex1_div_nor_srt_op0;
	wire [52:0] ex1_div_nor_srt_op1;
	wire [12:0] ex1_div_op0_expnt;
	wire [12:0] ex1_div_op1_expnt;
	wire [52:0] ex1_div_srt_op0;
	wire [52:0] ex1_div_srt_op1;
	wire ex1_double;
	wire ex1_op0_id_nor;
	wire ex1_op1_id_nor;
	wire ex1_op1_sign;
	wire [63:0] ex1_oper0;
	wire [51:0] ex1_oper0_frac;
	wire [12:0] ex1_oper0_id_expnt;
	wire [51:0] ex1_oper0_id_frac;
	wire [63:0] ex1_oper1;
	wire [51:0] ex1_oper1_frac;
	wire [12:0] ex1_oper1_id_expnt;
	wire [51:0] ex1_oper1_id_frac;
	wire [51:0] ex1_oper_frac;
	wire ex1_single;
	wire ex1_sqrt_expnt_odd;
	wire ex1_sqrt_op0_expnt_0;
	wire [12:0] ex1_sqrt_op1_expnt;
	wire [52:0] ex1_sqrt_srt_op0;
	wire [59:0] sqrt_remainder;
	wire sqrt_sign;
	assign ex1_sqrt_o = idu_fpu_ex1_func_i[0];
	assign ex1_div_o = idu_fpu_ex1_func_i[1];
	assign ex1_oper0[63:0] = {32'b00000000000000000000000000000000, idu_fpu_ex1_srcf0_i[31:0] & {32 {fdsu_ex1_sel_i}}};
	assign ex1_oper1[63:0] = {32'b00000000000000000000000000000000, idu_fpu_ex1_srcf1_i[31:0] & {32 {fdsu_ex1_sel_i}}};
	assign ex1_double = 1'b0;
	assign ex1_single = 1'b1;
	assign ex1_op0_id_nor = ex1_op0_id_i;
	assign ex1_op1_id_nor = ex1_op1_id_i;
	assign ex1_op0_sign_o = (ex1_double && ex1_oper0[63]) || (ex1_single && ex1_oper0[31]);
	assign ex1_op1_sign = (ex1_double && ex1_oper1[63]) || (ex1_single && ex1_oper1[31]);
	assign div_sign = ex1_op0_sign_o ^ ex1_op1_sign;
	assign sqrt_sign = ex1_op0_sign_o;
	assign ex1_result_sign_o = (ex1_div_o ? div_sign : sqrt_sign);
	assign ex1_oper_frac[51:0] = (ex1_op1_sel_i ? ex1_oper1_frac[51:0] : ex1_oper0_frac[51:0]);
	pa_fdsu_ff1 x_frac_expnt(
		.fanc_shift_num_o(ex1_oper_id_frac_o[51:0]),
		.frac_bin_val_o(ex1_oper_id_expnt_o[12:0]),
		.frac_num_i(ex1_oper_frac[51:0])
	);
	assign ex1_oper0_id_expnt[12:0] = (ex1_op1_sel_i ? ex1_oper_id_expnt_f_i[12:0] : ex1_oper_id_expnt_o[12:0]);
	assign ex1_oper0_id_frac[51:0] = (ex1_op1_sel_i ? ex1_oper_id_frac_f_i[51:0] : ex1_oper_id_frac_o[51:0]);
	assign ex1_oper1_id_expnt[12:0] = ex1_oper_id_expnt_o[12:0];
	assign ex1_oper1_id_frac[51:0] = ex1_oper_id_frac_o[51:0];
	assign ex1_oper0_frac[51:0] = ({52 {ex1_double}} & ex1_oper0[51:0]) | ({52 {ex1_single}} & {ex1_oper0[22:0], 29'b00000000000000000000000000000});
	assign ex1_oper1_frac[51:0] = ({52 {ex1_double}} & ex1_oper1[51:0]) | ({52 {ex1_single}} & {ex1_oper1[22:0], 29'b00000000000000000000000000000});
	assign ex1_div_op0_expnt[12:0] = ({13 {ex1_double}} & {2'b00, ex1_oper0[62:52]}) | ({13 {ex1_single}} & {5'b00000, ex1_oper0[30:23]});
	assign ex1_expnt_adder_op0_o[12:0] = (ex1_op0_id_nor ? ex1_oper0_id_expnt[12:0] : ex1_div_op0_expnt[12:0]);
	assign ex1_div_op1_expnt[12:0] = ({13 {ex1_double}} & {2'b00, ex1_oper1[62:52]}) | ({13 {ex1_single}} & {5'b00000, ex1_oper1[30:23]});
	assign ex1_sqrt_op1_expnt[12:0] = ({13 {ex1_double}} & {3'b000, {10 {1'b1}}}) | ({13 {ex1_single}} & {6'b000000, {7 {1'b1}}});
	always @(ex1_oper1_id_expnt[12:0] or ex1_div_o or ex1_op1_id_nor or ex1_sqrt_op1_expnt[12:0] or ex1_sqrt_o or ex1_div_op1_expnt[12:0])
		case ({ex1_div_o, ex1_sqrt_o})
			2'b10: ex1_expnt_adder_op1_o[12:0] = (ex1_op1_id_nor ? ex1_oper1_id_expnt[12:0] : ex1_div_op1_expnt[12:0]);
			2'b01: ex1_expnt_adder_op1_o[12:0] = ex1_sqrt_op1_expnt[12:0];
			default: ex1_expnt_adder_op1_o[12:0] = 13'b0000000000000;
		endcase
	assign ex1_sqrt_op0_expnt_0 = (ex1_op0_id_nor ? ex1_oper_id_expnt_o[0] : ex1_div_op0_expnt[0]);
	assign ex1_sqrt_expnt_odd = !ex1_sqrt_op0_expnt_0;
	assign ex1_rm_o[2:0] = dp_xx_ex1_rm_i[2:0];
	always @(ex1_rm_o[2:0] or ex1_result_sign_o)
		case (ex1_rm_o[2:0])
			3'b000: ex1_of_result_lfn_o = 1'b0;
			3'b001: ex1_of_result_lfn_o = 1'b1;
			3'b010: ex1_of_result_lfn_o = !ex1_result_sign_o;
			3'b011: ex1_of_result_lfn_o = ex1_result_sign_o;
			3'b100: ex1_of_result_lfn_o = 1'b0;
			default: ex1_of_result_lfn_o = 1'b0;
		endcase
	assign ex1_remainder_o[31:0] = ({32 {ex1_div_o}} & {5'b00000, ex1_div_srt_op0[52:28], 2'b00}) | ({32 {ex1_sqrt_o}} & sqrt_remainder[59:28]);
	assign ex1_divisor_o[23:0] = ex1_div_srt_op1[52:29];
	assign ex1_div_srt_op0[52:0] = ex1_div_nor_srt_op0[52:0];
	assign ex1_div_srt_op1[52:0] = ex1_div_nor_srt_op1[52:0];
	assign ex1_div_noid_nor_srt_op0[52:0] = ({53 {ex1_double}} & {1'b1, ex1_oper0[51:0]}) | ({53 {ex1_single}} & {1'b1, ex1_oper0[22:0], 29'b00000000000000000000000000000});
	assign ex1_div_nor_srt_op0[52:0] = (ex1_op0_id_nor ? {ex1_oper0_id_frac[51:0], 1'b0} : ex1_div_noid_nor_srt_op0[52:0]);
	assign ex1_div_noid_nor_srt_op1[52:0] = ({53 {ex1_double}} & {1'b1, ex1_oper1[51:0]}) | ({53 {ex1_single}} & {1'b1, ex1_oper1[22:0], 29'b00000000000000000000000000000});
	assign ex1_div_nor_srt_op1[52:0] = (ex1_op1_id_nor ? {ex1_oper1_id_frac[51:0], 1'b0} : ex1_div_noid_nor_srt_op1[52:0]);
	assign sqrt_remainder[59:0] = (ex1_sqrt_expnt_odd ? {5'b00000, ex1_sqrt_srt_op0[52:0], 2'b00} : {6'b000000, ex1_sqrt_srt_op0[52:0], 1'b0});
	assign ex1_sqrt_srt_op0[52:0] = ex1_div_srt_op0[52:0];
	assign ex1_op1_id_vld_o = ex1_op1_id_nor && ex1_div_o;
endmodule
