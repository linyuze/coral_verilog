// CoralNPU M4 | pa_fpu_src_type | SV → Verilog
module pa_fpu_src_type (
	inst_double_i,
	inst_single_i,
	src_cnan_o,
	src_id_o,
	src_in_i,
	src_inf_o,
	src_norm_o,
	src_qnan_o,
	src_snan_o,
	src_zero_o
);
	input wire inst_double_i;  // 输入 指令
	input wire inst_single_i;  // 输入 指令
	input wire [63:0] src_in_i;  // 输入 源 in
	output wire src_cnan_o;  // 输出 源 cnan
	output wire src_id_o;  // 输出 源 编号
	output wire src_inf_o;  // 输出 源 inf
	output wire src_norm_o;  // 输出 源 norm
	output wire src_qnan_o;  // 输出 源 qnan
	output wire src_snan_o;  // 输出 源 snan
	output wire src_zero_o;  // 输出 源 零
	wire [63:0] src;
	wire src_expn_max;
	wire src_expn_zero;
	wire src_frac_msb;
	wire src_frac_zero;
	assign src[63:0] = src_in_i[63:0];
	assign src_cnan_o = !(&src[63:32]) && inst_single_i;
	assign src_expn_zero = (!(|src[62:52]) && inst_double_i) || (!(|src[30:23]) && inst_single_i);
	assign src_expn_max = (&src[62:52] && inst_double_i) || (&src[30:23] && inst_single_i);
	assign src_frac_zero = (!(|src[51:0]) && inst_double_i) || (!(|src[22:0]) && inst_single_i);
	assign src_frac_msb = (src[51] && inst_double_i) || (src[22] && inst_single_i);
	assign src_snan_o = ((src_expn_max && !src_frac_msb) && !src_frac_zero) && !src_cnan_o;
	assign src_qnan_o = (src_expn_max && src_frac_msb) || src_cnan_o;
	assign src_zero_o = (src_expn_zero && src_frac_zero) && !src_cnan_o;
	assign src_id_o = (src_expn_zero && !src_frac_zero) && !src_cnan_o;
	assign src_inf_o = (src_expn_max && src_frac_zero) && !src_cnan_o;
	assign src_norm_o = (!(src_expn_zero && src_frac_zero) && !src_expn_max) && !src_cnan_o;
endmodule
