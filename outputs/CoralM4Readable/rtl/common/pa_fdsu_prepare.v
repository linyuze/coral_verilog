// 直接子实例  pa_fdsu_ff1 ×1
// CoralNPU M4 | pa_fdsu_prepare | SV → Verilog
module pa_fdsu_prepare (
	dp_xx_ex1_rm,
	ex1_div,
	ex1_divisor,
	ex1_expnt_adder_op0,
	ex1_expnt_adder_op1,
	ex1_of_result_lfn,
	ex1_op0_id,
	ex1_op0_sign,
	ex1_op1_id,
	ex1_op1_id_vld,
	ex1_op1_sel,
	ex1_oper_id_expnt,
	ex1_oper_id_expnt_f,
	ex1_oper_id_frac,
	ex1_oper_id_frac_f,
	ex1_remainder,
	ex1_result_sign,
	ex1_rm,
	ex1_sqrt,
	fdsu_ex1_sel,
	idu_fpu_ex1_func,
	idu_fpu_ex1_srcf0,
	idu_fpu_ex1_srcf1
);
	input wire [2:0] dp_xx_ex1_rm;
	input wire ex1_op0_id;
	input wire ex1_op1_id;
	input wire ex1_op1_sel;
	input wire [12:0] ex1_oper_id_expnt_f;
	input wire [51:0] ex1_oper_id_frac_f;
	input wire fdsu_ex1_sel;
	input wire [9:0] idu_fpu_ex1_func;
	input wire [31:0] idu_fpu_ex1_srcf0;
	input wire [31:0] idu_fpu_ex1_srcf1;
	output wire ex1_div;
	output wire [23:0] ex1_divisor;
	output wire [12:0] ex1_expnt_adder_op0;
	output reg [12:0] ex1_expnt_adder_op1;
	output reg ex1_of_result_lfn;
	output wire ex1_op0_sign;
	output wire ex1_op1_id_vld;
	output wire [12:0] ex1_oper_id_expnt;
	output wire [51:0] ex1_oper_id_frac;
	output wire [31:0] ex1_remainder;
	output wire ex1_result_sign;
	output wire [2:0] ex1_rm;
	output wire ex1_sqrt;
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
	assign ex1_sqrt = idu_fpu_ex1_func[0];
	assign ex1_div = idu_fpu_ex1_func[1];
	assign ex1_oper0[63:0] = {32'b00000000000000000000000000000000, idu_fpu_ex1_srcf0[31:0] & {32 {fdsu_ex1_sel}}};
	assign ex1_oper1[63:0] = {32'b00000000000000000000000000000000, idu_fpu_ex1_srcf1[31:0] & {32 {fdsu_ex1_sel}}};
	assign ex1_double = 1'b0;
	assign ex1_single = 1'b1;
	assign ex1_op0_id_nor = ex1_op0_id;
	assign ex1_op1_id_nor = ex1_op1_id;
	assign ex1_op0_sign = (ex1_double && ex1_oper0[63]) || (ex1_single && ex1_oper0[31]);
	assign ex1_op1_sign = (ex1_double && ex1_oper1[63]) || (ex1_single && ex1_oper1[31]);
	assign div_sign = ex1_op0_sign ^ ex1_op1_sign;
	assign sqrt_sign = ex1_op0_sign;
	assign ex1_result_sign = (ex1_div ? div_sign : sqrt_sign);
	assign ex1_oper_frac[51:0] = (ex1_op1_sel ? ex1_oper1_frac[51:0] : ex1_oper0_frac[51:0]);
	pa_fdsu_ff1 x_frac_expnt(
		.fanc_shift_num(ex1_oper_id_frac[51:0]),
		.frac_bin_val(ex1_oper_id_expnt[12:0]),
		.frac_num(ex1_oper_frac[51:0])
	);
	assign ex1_oper0_id_expnt[12:0] = (ex1_op1_sel ? ex1_oper_id_expnt_f[12:0] : ex1_oper_id_expnt[12:0]);
	assign ex1_oper0_id_frac[51:0] = (ex1_op1_sel ? ex1_oper_id_frac_f[51:0] : ex1_oper_id_frac[51:0]);
	assign ex1_oper1_id_expnt[12:0] = ex1_oper_id_expnt[12:0];
	assign ex1_oper1_id_frac[51:0] = ex1_oper_id_frac[51:0];
	assign ex1_oper0_frac[51:0] = ({52 {ex1_double}} & ex1_oper0[51:0]) | ({52 {ex1_single}} & {ex1_oper0[22:0], 29'b00000000000000000000000000000});
	assign ex1_oper1_frac[51:0] = ({52 {ex1_double}} & ex1_oper1[51:0]) | ({52 {ex1_single}} & {ex1_oper1[22:0], 29'b00000000000000000000000000000});
	assign ex1_div_op0_expnt[12:0] = ({13 {ex1_double}} & {2'b00, ex1_oper0[62:52]}) | ({13 {ex1_single}} & {5'b00000, ex1_oper0[30:23]});
	assign ex1_expnt_adder_op0[12:0] = (ex1_op0_id_nor ? ex1_oper0_id_expnt[12:0] : ex1_div_op0_expnt[12:0]);
	assign ex1_div_op1_expnt[12:0] = ({13 {ex1_double}} & {2'b00, ex1_oper1[62:52]}) | ({13 {ex1_single}} & {5'b00000, ex1_oper1[30:23]});
	assign ex1_sqrt_op1_expnt[12:0] = ({13 {ex1_double}} & {3'b000, {10 {1'b1}}}) | ({13 {ex1_single}} & {6'b000000, {7 {1'b1}}});
	always @(ex1_oper1_id_expnt[12:0] or ex1_div or ex1_op1_id_nor or ex1_sqrt_op1_expnt[12:0] or ex1_sqrt or ex1_div_op1_expnt[12:0])
		case ({ex1_div, ex1_sqrt})
			2'b10: ex1_expnt_adder_op1[12:0] = (ex1_op1_id_nor ? ex1_oper1_id_expnt[12:0] : ex1_div_op1_expnt[12:0]);
			2'b01: ex1_expnt_adder_op1[12:0] = ex1_sqrt_op1_expnt[12:0];
			default: ex1_expnt_adder_op1[12:0] = 13'b0000000000000;
		endcase
	assign ex1_sqrt_op0_expnt_0 = (ex1_op0_id_nor ? ex1_oper_id_expnt[0] : ex1_div_op0_expnt[0]);
	assign ex1_sqrt_expnt_odd = !ex1_sqrt_op0_expnt_0;
	assign ex1_rm[2:0] = dp_xx_ex1_rm[2:0];
	always @(ex1_rm[2:0] or ex1_result_sign)
		case (ex1_rm[2:0])
			3'b000: ex1_of_result_lfn = 1'b0;
			3'b001: ex1_of_result_lfn = 1'b1;
			3'b010: ex1_of_result_lfn = !ex1_result_sign;
			3'b011: ex1_of_result_lfn = ex1_result_sign;
			3'b100: ex1_of_result_lfn = 1'b0;
			default: ex1_of_result_lfn = 1'b0;
		endcase
	assign ex1_remainder[31:0] = ({32 {ex1_div}} & {5'b00000, ex1_div_srt_op0[52:28], 2'b00}) | ({32 {ex1_sqrt}} & sqrt_remainder[59:28]);
	assign ex1_divisor[23:0] = ex1_div_srt_op1[52:29];
	assign ex1_div_srt_op0[52:0] = ex1_div_nor_srt_op0[52:0];
	assign ex1_div_srt_op1[52:0] = ex1_div_nor_srt_op1[52:0];
	assign ex1_div_noid_nor_srt_op0[52:0] = ({53 {ex1_double}} & {1'b1, ex1_oper0[51:0]}) | ({53 {ex1_single}} & {1'b1, ex1_oper0[22:0], 29'b00000000000000000000000000000});
	assign ex1_div_nor_srt_op0[52:0] = (ex1_op0_id_nor ? {ex1_oper0_id_frac[51:0], 1'b0} : ex1_div_noid_nor_srt_op0[52:0]);
	assign ex1_div_noid_nor_srt_op1[52:0] = ({53 {ex1_double}} & {1'b1, ex1_oper1[51:0]}) | ({53 {ex1_single}} & {1'b1, ex1_oper1[22:0], 29'b00000000000000000000000000000});
	assign ex1_div_nor_srt_op1[52:0] = (ex1_op1_id_nor ? {ex1_oper1_id_frac[51:0], 1'b0} : ex1_div_noid_nor_srt_op1[52:0]);
	assign sqrt_remainder[59:0] = (ex1_sqrt_expnt_odd ? {5'b00000, ex1_sqrt_srt_op0[52:0], 2'b00} : {6'b000000, ex1_sqrt_srt_op0[52:0], 1'b0});
	assign ex1_sqrt_srt_op0[52:0] = ex1_div_srt_op0[52:0];
	assign ex1_op1_id_vld = ex1_op1_id_nor && ex1_div;
endmodule
