// 原始实现  hdl/verilog/rvv/design/Zvt/fp_mulfront.sv
// 直接子实例  fp_classifier ×1   lzc ×2   fp_align ×1
// CoralNPU M4 | fp_mulfront | SV → Verilog
module fp_mulfront (
	a_sign,
	a_exponent,
	a_mantissa,
	b_sign,
	b_exponent,
	b_mantissa,
	prod_exponent_raw,
	prod_exponent_norm,
	align_minimum_exponent,
	align_trimmed_exponent,
	prod_sign,
	prod_exponent,
	prod_significand,
	prod_round_bit,
	prod_sticky_bit,
	prod_sticky_msb,
	special_nan,
	special_inf,
	special_invalid,
	align_overflow
);
	reg _sv2v_0;
	parameter [31:0] IN_EXP_BITS = 32'd8;
	parameter [31:0] IN_MANT_BITS = 32'd23;
	parameter [31:0] OUT_EXP_BITS = 32'd9;
	parameter [31:0] OUT_SIG_BITS = 32'd24;
	parameter signed [31:0] BIAS = (32'sd2 ** (IN_EXP_BITS - 32'sd1)) - 32'sd1;
	localparam [31:0] IN_SIG_BITS = IN_MANT_BITS + 1;
	input wire a_sign;
	input wire [IN_EXP_BITS - 1:0] a_exponent;
	input wire [IN_MANT_BITS - 1:0] a_mantissa;
	input wire b_sign;
	input wire [IN_EXP_BITS - 1:0] b_exponent;
	input wire [IN_MANT_BITS - 1:0] b_mantissa;
	output wire signed [IN_EXP_BITS + 1:0] prod_exponent_raw;
	output wire signed [IN_EXP_BITS + 1:0] prod_exponent_norm;
	input wire signed [OUT_EXP_BITS - 1:0] align_minimum_exponent;
	input wire signed [OUT_EXP_BITS - 1:0] align_trimmed_exponent;
	output wire prod_sign;
	output wire [OUT_EXP_BITS - 1:0] prod_exponent;
	output wire [OUT_SIG_BITS - 1:0] prod_significand;
	output wire prod_round_bit;
	output wire prod_sticky_bit;
	output wire prod_sticky_msb;
	output reg special_nan;
	output reg special_inf;
	output reg special_invalid;
	output wire align_overflow;
	assign prod_sign = a_sign ^ b_sign;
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
		.NUM_OP(32'd2),
		.EXP_BITS(IN_EXP_BITS),
		.MAN_BITS(IN_MANT_BITS)
	) u_classifier(
		.exponent({b_exponent, a_exponent}),
		.mantissa({b_mantissa, a_mantissa}),
		.is_nan({b_is_nan, a_is_nan}),
		.is_signal_nan({b_is_signal_nan, a_is_signal_nan}),
		.is_inf({b_is_inf, a_is_inf}),
		.is_subnormal({b_is_subnormal, a_is_subnormal}),
		.is_zero({b_is_zero, a_is_zero}),
		.implicit_bit({b_implicit_bit, a_implicit_bit})
	);
	always @(*) begin
		if (_sv2v_0)
			;
		special_inf = 1'b0;
		special_nan = 1'b0;
		special_invalid = 1'b0;
		if ((a_is_inf && b_is_zero) || (b_is_inf && a_is_zero)) begin
			special_nan = 1'b1;
			special_invalid = 1'b1;
		end
		else if (a_is_nan || b_is_nan) begin
			special_nan = 1'b1;
			special_invalid = a_is_signal_nan | b_is_signal_nan;
		end
		else if (a_is_inf || b_is_inf)
			special_inf = 1'b1;
	end
	wire [IN_SIG_BITS - 1:0] a_significand = {a_implicit_bit, a_mantissa};
	wire [IN_SIG_BITS - 1:0] b_significand = {b_implicit_bit, b_mantissa};
	wire [$clog2(IN_SIG_BITS) - 1:0] lzc_a_cnt;
	wire [$clog2(IN_SIG_BITS) - 1:0] lzc_b_cnt;
	wire a_zero;
	wire b_zero;
	lzc #(
		.WIDTH(IN_SIG_BITS),
		.MODE(1)
	) u_lzc_a(
		.in_i(a_significand),
		.cnt_o(lzc_a_cnt),
		.empty_o(a_zero)
	);
	lzc #(
		.WIDTH(IN_SIG_BITS),
		.MODE(1)
	) u_lzc_b(
		.in_i(b_significand),
		.cnt_o(lzc_b_cnt),
		.empty_o(b_zero)
	);
	function automatic [IN_SIG_BITS - 1:0] sv2v_cast_79E38;
		input reg [IN_SIG_BITS - 1:0] inp;
		sv2v_cast_79E38 = inp;
	endfunction
	wire [(IN_SIG_BITS * 2) - 1:0] prod_significand_raw = {sv2v_cast_79E38('b0), a_significand} * {sv2v_cast_79E38('b0), b_significand};
	assign prod_exponent_raw = (a_zero | b_zero ? {2'b11, {IN_EXP_BITS {1'b0}}} : (({2'b00, a_exponent + a_is_subnormal} + {2'b00, b_exponent + b_is_subnormal}) - BIAS) + 1);
	localparam [31:0] RAW_LZC_WIDTH = $clog2(IN_SIG_BITS * 2);
	wire [RAW_LZC_WIDTH - 1:0] lza_scnt = ({1'b0, lzc_a_cnt} + {1'b0, lzc_b_cnt}) + 1'b1;
	function automatic signed [((IN_EXP_BITS + 1) >= 0 ? IN_EXP_BITS + 2 : 1 - (IN_EXP_BITS + 1)) - 1:0] sv2v_cast_D2AD3_signed;
		input reg signed [((IN_EXP_BITS + 1) >= 0 ? IN_EXP_BITS + 2 : 1 - (IN_EXP_BITS + 1)) - 1:0] inp;
		sv2v_cast_D2AD3_signed = inp;
	endfunction
	assign prod_exponent_norm = (prod_exponent_raw - sv2v_cast_D2AD3_signed($signed({1'b0, lza_scnt}))) + 1'b1;
	fp_align #(
		.IN_EXP_BITS(IN_EXP_BITS + 2),
		.IN_SIG_BITS(IN_SIG_BITS * 2),
		.OUT_EXP_BITS(OUT_EXP_BITS),
		.OUT_SIG_BITS(OUT_SIG_BITS),
		.USE_EXT_LZC(1'b1),
		.USE_LZA_POSTFIX(1'b1)
	) u_align(
		.in_exponent(prod_exponent_raw),
		.in_significand(prod_significand_raw),
		.ext_lzc_cnt(lza_scnt),
		.ext_in_zero(a_zero | b_zero),
		.align_minimum_exponent(align_minimum_exponent),
		.align_trimmed_exponent(align_trimmed_exponent),
		.out_exponent(prod_exponent),
		.out_significand(prod_significand),
		.out_round_bit(prod_round_bit),
		.out_sticky_bit(prod_sticky_bit),
		.out_sticky_msb(prod_sticky_msb),
		.overflow(align_overflow)
	);
	initial _sv2v_0 = 0;
endmodule
