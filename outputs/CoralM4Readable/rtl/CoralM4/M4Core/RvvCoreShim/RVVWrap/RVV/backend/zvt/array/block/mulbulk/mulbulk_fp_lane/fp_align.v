// 原始实现  hdl/verilog/rvv/design/Zvt/fp_align.sv
// 直接子实例  lzc ×1
// CoralNPU M4 | fp_align | SV → Verilog
module fp_align (
	in_exponent_i,
	in_significand_i,
	ext_lzc_cnt_i,
	ext_in_zero_i,
	align_minimum_exponent_i,
	align_trimmed_exponent_i,
	out_exponent_o,
	out_significand_o,
	out_round_bit_o,
	out_sticky_bit_o,
	out_sticky_msb_o,
	overflow_o
);
	reg _sv2v_0;
	parameter [31:0] IN_EXP_BITS = 10;
	parameter [31:0] IN_SIG_BITS = 27;
	parameter [31:0] OUT_EXP_BITS = 8;
	parameter [31:0] OUT_SIG_BITS = 24;
	parameter [0:0] USE_EXT_LZC = 1'b0;
	parameter [0:0] USE_LZA_POSTFIX = 1'b0;
	input wire signed [IN_EXP_BITS - 1:0] in_exponent_i;  // 输入 in
	input wire [IN_SIG_BITS - 1:0] in_significand_i;  // 输入 in
	input wire [$clog2(IN_SIG_BITS) - 1:0] ext_lzc_cnt_i;  // 输入 ext lzc 计数
	input wire ext_in_zero_i;  // 输入 ext in 零
	input wire signed [OUT_EXP_BITS - 1:0] align_minimum_exponent_i;  // 输入 align
	input wire signed [OUT_EXP_BITS - 1:0] align_trimmed_exponent_i;  // 输入 align
	output wire [OUT_EXP_BITS - 1:0] out_exponent_o;  // 输出 out
	output reg [OUT_SIG_BITS - 1:0] out_significand_o;  // 输出 out
	output reg out_round_bit_o;  // 输出 out round 位
	output reg out_sticky_bit_o;  // 输出 out 位
	output reg out_sticky_msb_o;  // 输出 out msb
	output wire overflow_o;  // 输出 overflow
	wire [$clog2(IN_SIG_BITS) - 1:0] lzc_cnt;
	wire in_zero;
	generate
		if (USE_EXT_LZC) begin : g_ext_lzc
			assign lzc_cnt = ext_lzc_cnt_i;
			assign in_zero = ext_in_zero_i;
		end
		else begin : g_int_lzc
			lzc #(
				.WIDTH(IN_SIG_BITS),
				.MODE(1)
			) u_sig_lzc(
				.in_i(in_significand_i),
				.cnt_o(lzc_cnt),
				.empty_o(in_zero)
			);
		end
	endgenerate
	function automatic [$clog2(IN_SIG_BITS + 1) - 1:0] sv2v_cast_A6E8E;
		input reg [$clog2(IN_SIG_BITS + 1) - 1:0] inp;  // 输入 inp
		sv2v_cast_A6E8E = inp;
	endfunction
	wire [$clog2(IN_SIG_BITS + 1) - 1:0] lzc_cnt_fix = sv2v_cast_A6E8E((in_zero ? IN_SIG_BITS : lzc_cnt));
	reg [$clog2(((OUT_SIG_BITS + 1) + IN_SIG_BITS) + 1) - 1:0] shamt;
	reg exponent_too_tiny;
	function automatic [31:0] sv2v_cast_32;
		input reg [31:0] inp;  // 输入 inp
		sv2v_cast_32 = inp;
	endfunction
	localparam [31:0] MAX_EXP_BITS = sv2v_cast_32(2 + (IN_EXP_BITS > OUT_EXP_BITS ? IN_EXP_BITS : OUT_EXP_BITS));
	function automatic signed [MAX_EXP_BITS - 1:0] sv2v_cast_6493C_signed;
		input reg signed [MAX_EXP_BITS - 1:0] inp;  // 输入 inp
		sv2v_cast_6493C_signed = inp;
	endfunction
	wire signed [MAX_EXP_BITS - 1:0] align_exponent_distance = sv2v_cast_6493C_signed(in_exponent_i) - sv2v_cast_6493C_signed(align_minimum_exponent_i);
	function automatic [MAX_EXP_BITS - 1:0] sv2v_cast_6493C;
		input reg [MAX_EXP_BITS - 1:0] inp;  // 输入 inp
		sv2v_cast_6493C = inp;
	endfunction
	wire signed [MAX_EXP_BITS - 1:0] tiny_shamt_wide = align_exponent_distance + sv2v_cast_6493C(OUT_SIG_BITS + 1);
	wire tiny_shamt_negative = tiny_shamt_wide[MAX_EXP_BITS - 1];
	wire [$clog2(((OUT_SIG_BITS + 1) + IN_SIG_BITS) + 1) - 1:0] tiny_shamt = tiny_shamt_wide[$clog2(((OUT_SIG_BITS + 1) + IN_SIG_BITS) + 1) - 1:0];
	reg signed [MAX_EXP_BITS - 1:0] out_exponent_raw;
	wire in_case_c = !in_zero && ($signed(align_exponent_distance) >= sv2v_cast_6493C_signed($signed({1'b0, lzc_cnt_fix})));
	function automatic [$clog2(((OUT_SIG_BITS + 1) + IN_SIG_BITS) + 1) - 1:0] sv2v_cast_809A9;
		input reg [$clog2(((OUT_SIG_BITS + 1) + IN_SIG_BITS) + 1) - 1:0] inp;  // 输入 inp
		sv2v_cast_809A9 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		exponent_too_tiny = 1'b0;
		if (in_zero) begin
			shamt = 1'sb0;
			out_exponent_raw = sv2v_cast_6493C_signed(align_trimmed_exponent_i);
		end
		else if (in_case_c) begin
			shamt = ({1'b0, lzc_cnt} + {1'b0, OUT_SIG_BITS}) + 1;
			out_exponent_raw = sv2v_cast_6493C_signed(in_exponent_i) - sv2v_cast_6493C(lzc_cnt);
		end
		else begin
			out_exponent_raw = sv2v_cast_6493C_signed(align_trimmed_exponent_i);
			if (!tiny_shamt_negative && ($unsigned(tiny_shamt) >= sv2v_cast_809A9($unsigned(lzc_cnt_fix))))
				shamt = tiny_shamt;
			else begin
				shamt = 0;
				exponent_too_tiny = 1'b1;
			end
		end
	end
	wire signed [MAX_EXP_BITS - 1:0] out_exponent_fix;
	generate
		if (USE_LZA_POSTFIX) begin : g_lza_postfix
			localparam [31:0] SHIFT_WIDTH = (OUT_SIG_BITS + IN_SIG_BITS) + 2;
			wire [SHIFT_WIDTH - 1:0] shifted_wide;
			assign shifted_wide = {1'b0, {OUT_SIG_BITS {1'b0}}, 1'b0, in_significand_i} << shamt;
			wire shifted_msb = shifted_wide[SHIFT_WIDTH - 2];
			wire lza_overshoot = shifted_wide[SHIFT_WIDTH - 1];
			wire boundary_bump = !in_case_c && shifted_msb;
			always @(*) begin
				if (_sv2v_0)
					;
				if (lza_overshoot) begin
					out_significand_o = shifted_wide[SHIFT_WIDTH - 1:IN_SIG_BITS + 2];
					out_round_bit_o = shifted_wide[IN_SIG_BITS + 1];
					out_sticky_bit_o = |shifted_wide[IN_SIG_BITS:0];
					out_sticky_msb_o = shifted_wide[IN_SIG_BITS] & !exponent_too_tiny;
				end
				else begin
					out_significand_o = shifted_wide[SHIFT_WIDTH - 2:IN_SIG_BITS + 1];
					out_round_bit_o = shifted_wide[IN_SIG_BITS];
					out_sticky_bit_o = |shifted_wide[IN_SIG_BITS - 1:0];
					out_sticky_msb_o = shifted_wide[IN_SIG_BITS - 1] & !exponent_too_tiny;
				end
			end
			assign out_exponent_fix = (lza_overshoot ? out_exponent_raw + 1 : (boundary_bump ? sv2v_cast_6493C_signed(align_minimum_exponent_i) : out_exponent_raw));
		end
		else begin : g_no_postfix
			reg [IN_SIG_BITS - 1:0] sticky_bits;
			wire [((0 + OUT_SIG_BITS) + 1) + IN_SIG_BITS:1] sv2v_tmp_48BB4;
			assign sv2v_tmp_48BB4 = {{OUT_SIG_BITS {1'b0}}, 1'b0, in_significand_i} << shamt;
			always @(*) {out_significand_o, out_round_bit_o, sticky_bits} = sv2v_tmp_48BB4;
			wire [1:1] sv2v_tmp_4F99B;
			assign sv2v_tmp_4F99B = |sticky_bits;
			always @(*) out_sticky_bit_o = sv2v_tmp_4F99B;
			wire [1:1] sv2v_tmp_33FAD;
			assign sv2v_tmp_33FAD = sticky_bits[IN_SIG_BITS - 1] & !exponent_too_tiny;
			always @(*) out_sticky_msb_o = sv2v_tmp_33FAD;
			assign out_exponent_fix = out_exponent_raw;
		end
	endgenerate
	assign overflow_o = ~out_exponent_fix[MAX_EXP_BITS - 1] & |out_exponent_fix[MAX_EXP_BITS - 2:OUT_EXP_BITS];
	assign out_exponent_o = out_exponent_fix[OUT_EXP_BITS - 1:0];
	initial _sv2v_0 = 0;
endmodule
