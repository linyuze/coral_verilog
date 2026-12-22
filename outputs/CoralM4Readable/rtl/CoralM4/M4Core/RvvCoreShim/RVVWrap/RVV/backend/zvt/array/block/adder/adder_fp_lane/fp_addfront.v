// 原始实现  hdl/verilog/rvv/design/Zvt/fp_addfront.sv
// 直接子实例  fp_classifier ×1   fp_align ×2   fp_absaddsub ×1
// CoralNPU M4 | fp_addfront | SV → Verilog
module fp_addfront (
	a_sign_i,
	a_exponent_i,
	a_mantissa_i,
	b_sign_i,
	b_exponent_i,
	b_mantissa_i,
	do_subtract_i,
	rnd_mode_i,
	result_sign_o,
	result_exponent_o,
	result_significand_o,
	result_round_bit_o,
	result_sticky_bit_o,
	result_sticky_msb_o,
	special_nan_o,
	special_inf_o,
	special_inf_sign_o,
	special_invalid_o,
	align_overflow_o
);
	reg _sv2v_0;
	parameter [31:0] IN_EXP_BITS = 32'd8;
	parameter [31:0] IN_MANT_BITS = 32'd23;
	parameter [31:0] OUT_EXP_BITS = 32'd9;
	parameter [31:0] OUT_SIG_BITS = 32'd24;
	localparam [31:0] IN_SIG_BITS = IN_MANT_BITS + 1;
	input wire a_sign_i;  // 输入 a 符号
	input wire [IN_EXP_BITS - 1:0] a_exponent_i;  // 输入 a
	input wire [IN_MANT_BITS - 1:0] a_mantissa_i;  // 输入 a 尾数
	input wire b_sign_i;  // 输入 b 符号
	input wire [IN_EXP_BITS - 1:0] b_exponent_i;  // 输入 b
	input wire [IN_MANT_BITS - 1:0] b_mantissa_i;  // 输入 b 尾数
	input wire do_subtract_i;  // 输入 do
	input wire [2:0] rnd_mode_i;  // 输入 rnd 模式
	output wire result_sign_o;  // 输出 符号
	output wire [OUT_EXP_BITS - 1:0] result_exponent_o;  // 输出 result_exponent
	output wire [OUT_SIG_BITS - 1:0] result_significand_o;  // 输出 result_significand
	output wire result_round_bit_o;  // 输出 round 位
	output wire result_sticky_bit_o;  // 输出 位
	output wire result_sticky_msb_o;  // 输出 msb
	output reg special_nan_o;  // 输出 nan
	output reg special_inf_o;  // 输出 inf
	output reg special_inf_sign_o;  // 输出 inf 符号
	output reg special_invalid_o;  // 输出 special_invalid
	output wire align_overflow_o;  // 输出 align
	wire b_is_nan;
	wire a_is_nan;
	wire b_is_signal_nan;
	wire a_is_signal_nan;
	wire b_is_inf;
	wire a_is_inf;
	wire b_is_subnormal;
	wire a_is_subnormal;
	wire b_is_zero;
	wire a_is_zero;
	wire b_implicit_bit;
	wire a_implicit_bit;
	fp_classifier #(
		.NUM_OP(2),
		.EXP_BITS(IN_EXP_BITS),
		.MAN_BITS(IN_MANT_BITS)
	) u_classifier(
		.exponent_i({b_exponent_i, a_exponent_i}),
		.mantissa_i({b_mantissa_i, a_mantissa_i}),
		.is_nan_o({b_is_nan, a_is_nan}),
		.is_signal_nan_o({b_is_signal_nan, a_is_signal_nan}),
		.is_inf_o({b_is_inf, a_is_inf}),
		.is_subnormal_o({b_is_subnormal, a_is_subnormal}),
		.is_zero_o({b_is_zero, a_is_zero}),
		.implicit_bit_o({b_implicit_bit, a_implicit_bit})
	);
	always @(*) begin
		if (_sv2v_0)
			;
		special_nan_o = 1'b0;
		special_invalid_o = 1'b0;
		special_inf_o = 1'b0;
		special_inf_sign_o = 1'b0;
		if ((a_is_inf && b_is_inf) && ((a_sign_i ^ b_sign_i) ^ do_subtract_i)) begin
			special_nan_o = 1'b1;
			special_invalid_o = 1'b1;
		end
		else if (a_is_nan || b_is_nan) begin
			special_nan_o = 1'b1;
			special_invalid_o = a_is_signal_nan || b_is_signal_nan;
		end
		else if (a_is_inf || b_is_inf) begin
			special_inf_o = 1'b1;
			special_inf_sign_o = (a_is_inf ? a_sign_i : b_sign_i ^ do_subtract_i);
		end
	end
	wire [IN_EXP_BITS - 1:0] max_exponent = (a_exponent_i > b_exponent_i ? a_exponent_i : b_exponent_i);
	function automatic [IN_EXP_BITS - 1:0] sv2v_cast_71678;
		input reg [IN_EXP_BITS - 1:0] inp;  // 输入 inp
		sv2v_cast_71678 = inp;
	endfunction
	wire [IN_EXP_BITS - 1:0] subnormal_fix_align_exp = (max_exponent > 1 ? max_exponent : sv2v_cast_71678(1'd1));
	wire signed [(IN_EXP_BITS >= 0 ? (2 * (IN_EXP_BITS + 1)) - 1 : (2 * (1 - IN_EXP_BITS)) + (IN_EXP_BITS - 1)):(IN_EXP_BITS >= 0 ? 0 : IN_EXP_BITS + 0)] in_exponents;
	assign in_exponents[(IN_EXP_BITS >= 0 ? 0 : IN_EXP_BITS) + 0+:(IN_EXP_BITS >= 0 ? IN_EXP_BITS + 1 : 1 - IN_EXP_BITS)] = {1'b0, a_exponent_i[IN_EXP_BITS - 1:1], a_exponent_i[0] | ~a_implicit_bit};
	assign in_exponents[(IN_EXP_BITS >= 0 ? 0 : IN_EXP_BITS) + (IN_EXP_BITS >= 0 ? IN_EXP_BITS + 1 : 1 - IN_EXP_BITS)+:(IN_EXP_BITS >= 0 ? IN_EXP_BITS + 1 : 1 - IN_EXP_BITS)] = {1'b0, b_exponent_i[IN_EXP_BITS - 1:1], b_exponent_i[0] | ~b_implicit_bit};
	wire [(2 * IN_SIG_BITS) - 1:0] in_significands;
	assign in_significands[0+:IN_SIG_BITS] = {a_implicit_bit, a_mantissa_i};
	assign in_significands[IN_SIG_BITS+:IN_SIG_BITS] = {b_implicit_bit, b_mantissa_i};
	wire [(IN_EXP_BITS >= 0 ? (2 * (IN_EXP_BITS + 1)) - 1 : (2 * (1 - IN_EXP_BITS)) + (IN_EXP_BITS - 1)):(IN_EXP_BITS >= 0 ? 0 : IN_EXP_BITS + 0)] aligned_exponents;
	wire [((OUT_SIG_BITS + 1) >= 0 ? (2 * (OUT_SIG_BITS + 2)) - 1 : (2 * (1 - (OUT_SIG_BITS + 1))) + (OUT_SIG_BITS + 0)):((OUT_SIG_BITS + 1) >= 0 ? 0 : OUT_SIG_BITS + 1)] aligned_significands;
	wire [1:0] aligned_round_bits;
	wire [1:0] aligned_sticky_bits;
	wire [1:0] aligned_sticky_msbs;
	wire [1:0] overflow;
	genvar _gv_i_64;
	generate
		for (_gv_i_64 = 0; _gv_i_64 < 2; _gv_i_64 = _gv_i_64 + 1) begin : gen_in_align
			localparam i = _gv_i_64;
			localparam [31:0] sv2v_uu_u_in_align_IN_SIG_BITS = IN_SIG_BITS;
			localparam [$clog2(IN_SIG_BITS) - 1:0] sv2v_uu_u_in_align_ext_ext_lzc_cnt_1 = 1'sb1;
			localparam [0:0] sv2v_uu_u_in_align_ext_ext_in_zero_1 = 1'sb1;
			fp_align #(
				.IN_EXP_BITS(IN_EXP_BITS + 1),
				.IN_SIG_BITS(IN_SIG_BITS),
				.OUT_EXP_BITS(IN_EXP_BITS + 1),
				.OUT_SIG_BITS(OUT_SIG_BITS + 2)
			) u_in_align(
				.in_exponent_i(in_exponents[(IN_EXP_BITS >= 0 ? 0 : IN_EXP_BITS) + (i * (IN_EXP_BITS >= 0 ? IN_EXP_BITS + 1 : 1 - IN_EXP_BITS))+:(IN_EXP_BITS >= 0 ? IN_EXP_BITS + 1 : 1 - IN_EXP_BITS)]),
				.in_significand_i(in_significands[i * IN_SIG_BITS+:IN_SIG_BITS]),
				.ext_lzc_cnt_i(sv2v_uu_u_in_align_ext_ext_lzc_cnt_1),
				.ext_in_zero_i(sv2v_uu_u_in_align_ext_ext_in_zero_1),
				.align_minimum_exponent_i({1'b0, subnormal_fix_align_exp}),
				.align_trimmed_exponent_i({1'b0, max_exponent}),
				.out_exponent_o(aligned_exponents[(IN_EXP_BITS >= 0 ? 0 : IN_EXP_BITS) + (i * (IN_EXP_BITS >= 0 ? IN_EXP_BITS + 1 : 1 - IN_EXP_BITS))+:(IN_EXP_BITS >= 0 ? IN_EXP_BITS + 1 : 1 - IN_EXP_BITS)]),
				.out_significand_o(aligned_significands[((OUT_SIG_BITS + 1) >= 0 ? 0 : OUT_SIG_BITS + 1) + (i * ((OUT_SIG_BITS + 1) >= 0 ? OUT_SIG_BITS + 2 : 1 - (OUT_SIG_BITS + 1)))+:((OUT_SIG_BITS + 1) >= 0 ? OUT_SIG_BITS + 2 : 1 - (OUT_SIG_BITS + 1))]),
				.out_round_bit_o(aligned_round_bits[i]),
				.out_sticky_bit_o(aligned_sticky_bits[i]),
				.out_sticky_msb_o(aligned_sticky_msbs[i]),
				.overflow_o(overflow[i])
			);
		end
	endgenerate
	wire [OUT_SIG_BITS + 2:0] sum_significand;
	wire [IN_EXP_BITS - 1:0] sum_exponent = subnormal_fix_align_exp;
	wire sum_round_bit;
	wire sum_sticky_bit;
	wire sum_negative;
	localparam [31:0] SUM_LZA_WIDTH = OUT_SIG_BITS + 4;
	localparam [31:0] SUM_TOTAL_WIDTH = OUT_SIG_BITS + 5;
	wire [$clog2(SUM_LZA_WIDTH + 1) - 1:0] lza_scnt;
	fp_absaddsub #(
		.IN_WIDTH(SUM_LZA_WIDTH),
		.ENABLE_LZA(1'b1)
	) u_addsub(
		.a_i({aligned_significands[((OUT_SIG_BITS + 1) >= 0 ? 0 : OUT_SIG_BITS + 1) + 0+:((OUT_SIG_BITS + 1) >= 0 ? OUT_SIG_BITS + 2 : 1 - (OUT_SIG_BITS + 1))], aligned_round_bits[0], aligned_sticky_bits[0]}),
		.b_i({aligned_significands[((OUT_SIG_BITS + 1) >= 0 ? 0 : OUT_SIG_BITS + 1) + ((OUT_SIG_BITS + 1) >= 0 ? OUT_SIG_BITS + 2 : 1 - (OUT_SIG_BITS + 1))+:((OUT_SIG_BITS + 1) >= 0 ? OUT_SIG_BITS + 2 : 1 - (OUT_SIG_BITS + 1))], aligned_round_bits[1], aligned_sticky_bits[1]}),
		.do_subtract_i((a_sign_i ^ b_sign_i) ^ do_subtract_i),
		.sum_o({sum_significand, sum_round_bit, sum_sticky_bit}),
		.sum_negative_o(sum_negative),
		.lza_scnt_o(lza_scnt)
	);
	wire [SUM_TOTAL_WIDTH - 1:0] sum_concat = {sum_significand, sum_round_bit, sum_sticky_bit};
	wire sum_is_zero = ~|sum_concat;
	localparam [31:0] sv2v_uu_u_sum_align_OUT_EXP_BITS = OUT_EXP_BITS;
	localparam signed [sv2v_uu_u_sum_align_OUT_EXP_BITS - 1:0] sv2v_uu_u_sum_align_ext_align_trimmed_exponent_0 = 1'sb0;
	fp_align #(
		.IN_EXP_BITS(IN_EXP_BITS + 2),
		.IN_SIG_BITS(SUM_TOTAL_WIDTH),
		.OUT_EXP_BITS(OUT_EXP_BITS),
		.OUT_SIG_BITS(OUT_SIG_BITS),
		.USE_EXT_LZC(1'b0),
		.USE_LZA_POSTFIX(1'b0)
	) u_sum_align(
		.in_exponent_i($signed({2'b00, sum_exponent}) + 1'b1),
		.in_significand_i(sum_concat),
		.ext_lzc_cnt_i(lza_scnt),
		.ext_in_zero_i(sum_is_zero),
		.align_minimum_exponent_i({{OUT_EXP_BITS - 1 {1'b0}}, 1'b1}),
		.align_trimmed_exponent_i(sv2v_uu_u_sum_align_ext_align_trimmed_exponent_0),
		.out_exponent_o(result_exponent_o),
		.out_significand_o(result_significand_o),
		.out_round_bit_o(result_round_bit_o),
		.out_sticky_bit_o(result_sticky_bit_o),
		.out_sticky_msb_o(result_sticky_msb_o),
		.overflow_o(align_overflow_o)
	);
	wire effective_subtraction = (a_sign_i ^ b_sign_i) ^ do_subtract_i;
	assign result_sign_o = (sum_is_zero ? (effective_subtraction ? rnd_mode_i == 3'b010 : a_sign_i) : a_sign_i ^ sum_negative);
	initial _sv2v_0 = 0;
endmodule
