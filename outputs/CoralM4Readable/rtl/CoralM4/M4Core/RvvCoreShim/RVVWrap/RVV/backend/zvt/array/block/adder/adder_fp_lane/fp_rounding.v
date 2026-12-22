// 原始实现  hdl/verilog/rvv/design/Zvt/fp_rounding.sv
// CoralNPU M4 | fp_rounding | SV → Verilog
module fp_rounding (
	dst_fmt_i,
	rnd_mode_i,
	preround_sign_i,
	preround_exponent_i,
	preround_mantissa_i,
	round_bit_i,
	sticky_bit_i,
	sticky_msb_i,
	round_normal_result_o,
	round_of_to_max_norm_o,
	status_o
);
	reg _sv2v_0;
	localparam [31:0] fpnew_pkg_NUM_FP_FORMATS = 5;
	parameter [0:4] FP_FMT_CONFIG = 5'b10001;
	localparam [31:0] fpnew_pkg_FP_FORMAT_BITS = 3;
	localparam [319:0] fpnew_pkg_FP_ENCODINGS = 320'h8000000170000000b00000034000000050000000a00000005000000020000000800000007;
	function automatic [31:0] fpnew_pkg_fp_width;
		input reg [2:0] fmt;  // 输入 fmt
		fpnew_pkg_fp_width = (fpnew_pkg_FP_ENCODINGS[((4 - fmt) * 64) + 63-:32] + fpnew_pkg_FP_ENCODINGS[((4 - fmt) * 64) + 31-:32]) + 1;
	endfunction
	function automatic signed [31:0] fpnew_pkg_maximum;
		input reg signed [31:0] a;  // 输入 a
		input reg signed [31:0] b;  // 输入 b
		fpnew_pkg_maximum = (a > b ? a : b);
	endfunction
	function automatic [2:0] sv2v_cast_5D882;
		input reg [2:0] inp;  // 输入 inp
		sv2v_cast_5D882 = inp;
	endfunction
	function automatic [31:0] fpnew_pkg_max_fp_width;
		input reg [0:4] cfg;  // 输入 cfg
				reg [31:0] i;

		reg [31:0] res;
		begin
			res = 0;
			begin				for (i = 0; i < fpnew_pkg_NUM_FP_FORMATS; i = i + 1)
					if (cfg[i])
						res = $unsigned(fpnew_pkg_maximum(res, fpnew_pkg_fp_width(sv2v_cast_5D882(i))));
			end
			fpnew_pkg_max_fp_width = res;
		end
	endfunction
	localparam [31:0] WIDTH = fpnew_pkg_max_fp_width(FP_FMT_CONFIG);
	function automatic [31:0] fpnew_pkg_exp_bits;
		input reg [2:0] fmt;  // 输入 fmt
		fpnew_pkg_exp_bits = fpnew_pkg_FP_ENCODINGS[((4 - fmt) * 64) + 63-:32];
	endfunction
	function automatic [31:0] fpnew_pkg_man_bits;
		input reg [2:0] fmt;  // 输入 fmt
		fpnew_pkg_man_bits = fpnew_pkg_FP_ENCODINGS[((4 - fmt) * 64) + 31-:32];
	endfunction
	function automatic [63:0] fpnew_pkg_super_format;
		input reg [0:4] cfg;  // 输入 cfg
				reg [31:0] fmt;

		reg [63:0] res;
		begin
			res = 1'sb0;
			begin				for (fmt = 0; fmt < fpnew_pkg_NUM_FP_FORMATS; fmt = fmt + 1)
					if (cfg[fmt]) begin
						res[63-:32] = $unsigned(fpnew_pkg_maximum(res[63-:32], fpnew_pkg_exp_bits(sv2v_cast_5D882(fmt))));
						res[31-:32] = $unsigned(fpnew_pkg_maximum(res[31-:32], fpnew_pkg_man_bits(sv2v_cast_5D882(fmt))));
					end
			end
			fpnew_pkg_super_format = res;
		end
	endfunction
	localparam [63:0] SUPER_FORMAT = fpnew_pkg_super_format(FP_FMT_CONFIG);
	localparam [31:0] SUPER_EXP_BITS = SUPER_FORMAT[63-:32];
	localparam [31:0] SUPER_MAN_BITS = SUPER_FORMAT[31-:32];
	localparam [31:0] NUM_FORMATS = fpnew_pkg_NUM_FP_FORMATS;
	input wire [2:0] dst_fmt_i;  // 输入 目的 fmt
	input wire [2:0] rnd_mode_i;  // 输入 rnd 模式
	input wire preround_sign_i;  // 输入 符号
	input wire [SUPER_EXP_BITS:0] preround_exponent_i;  // 输入 preround_exponent
	input wire [SUPER_MAN_BITS - 1:0] preround_mantissa_i;  // 输入 尾数
	input wire round_bit_i;  // 输入 round 位
	input wire sticky_bit_i;  // 输入 位
	input wire sticky_msb_i;  // 输入 msb
	output wire [WIDTH - 1:0] round_normal_result_o;  // 输出 round
	output reg round_of_to_max_norm_o;  // 输出 round of to max norm
	output wire [4:0] status_o;  // 输出 状态
	wire preround_overflow = preround_exponent_i[SUPER_EXP_BITS] || &preround_exponent_i[SUPER_EXP_BITS - 1:0];
	wire preround_underflow = preround_exponent_i == 0;
	wire input_is_zero = preround_underflow && !(|{preround_mantissa_i, round_bit_i, sticky_bit_i});
	wire [SUPER_MAN_BITS + 1:0] preround_visible_bits = (preround_overflow ? {(0 + SUPER_MAN_BITS) + 2 {1'sb0}} : {preround_mantissa_i, round_bit_i, sticky_msb_i});
	wire [4:0] fmt_guard_bit;
	wire [4:0] fmt_round_bit;
	wire [4:0] fmt_sticky_bit;
	wire [4:0] fmt_sticky_msb;
	genvar _gv_i_65;
	generate
		for (_gv_i_65 = 0; _gv_i_65 < NUM_FORMATS; _gv_i_65 = _gv_i_65 + 1) begin : fmt_rounding
			localparam i = _gv_i_65;
			localparam EXP_WIDTH = fpnew_pkg_FP_ENCODINGS[((4 - i) * 64) + 63-:32];
			localparam MAN_WIDTH = fpnew_pkg_FP_ENCODINGS[((4 - i) * 64) + 31-:32];
			if (!FP_FMT_CONFIG[i]) begin : genblk1
				assign fmt_guard_bit[i] = 1'b0;
				assign fmt_round_bit[i] = 1'b0;
				assign fmt_sticky_bit[i] = 1'b0;
				assign fmt_sticky_msb[i] = 1'b0;
			end
			else begin : genblk1
				assign fmt_guard_bit[i] = preround_visible_bits[((SUPER_MAN_BITS + 1) - MAN_WIDTH) + 1];
				assign fmt_round_bit[i] = preround_visible_bits[(SUPER_MAN_BITS + 1) - MAN_WIDTH];
				assign fmt_sticky_msb[i] = preround_visible_bits[((SUPER_MAN_BITS + 1) - MAN_WIDTH) - 1];
				assign fmt_sticky_bit[i] = |{preround_visible_bits[((SUPER_MAN_BITS + 1) - MAN_WIDTH) - 1:0], sticky_bit_i};
			end
		end
	endgenerate
	wire result_guard_bit = fmt_guard_bit[dst_fmt_i];
	wire result_round_bit = fmt_round_bit[dst_fmt_i];
	wire result_sticky_bit = fmt_sticky_bit[dst_fmt_i];
	wire result_sticky_msb = fmt_sticky_msb[dst_fmt_i];
	reg round_up;
	localparam [0:0] fpnew_pkg_DONT_CARE = 1'b1;
	always @(*) begin : rounding_decision
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (rnd_mode_i)
			3'b000:
				(* full_case, parallel_case *)
				case ({result_round_bit, result_sticky_bit})
					2'b00, 2'b01: round_up = 1'b0;
					2'b10: round_up = result_guard_bit;
					2'b11: round_up = 1'b1;
					default: round_up = fpnew_pkg_DONT_CARE;
				endcase
			3'b001: round_up = 1'b0;
			3'b010: round_up = (result_round_bit | result_sticky_bit ? preround_sign_i : 1'b0);
			3'b011: round_up = (result_round_bit | result_sticky_bit ? ~preround_sign_i : 1'b0);
			3'b100: round_up = result_round_bit;
			3'b101: round_up = ~result_guard_bit & (result_round_bit | result_sticky_bit);
			default: round_up = fpnew_pkg_DONT_CARE;
		endcase
	end
	always @(*) begin : of_saturate_decision
		if (_sv2v_0)
			;
		(* full_case, parallel_case *)
		case (rnd_mode_i)
			3'b000, 3'b100: round_of_to_max_norm_o = 1'b0;
			3'b001, 3'b101: round_of_to_max_norm_o = 1'b1;
			3'b010: round_of_to_max_norm_o = ~preround_sign_i;
			3'b011: round_of_to_max_norm_o = preround_sign_i;
			default: round_of_to_max_norm_o = fpnew_pkg_DONT_CARE;
		endcase
	end
	wire [(NUM_FORMATS * SUPER_MAN_BITS) - 1:0] fmt_carry_in_bits;
	genvar _gv_i_66;
	function automatic [SUPER_MAN_BITS - 1:0] sv2v_cast_3FC64;
		input reg [SUPER_MAN_BITS - 1:0] inp;  // 输入 inp
		sv2v_cast_3FC64 = inp;
	endfunction
	generate
		for (_gv_i_66 = 0; _gv_i_66 < NUM_FORMATS; _gv_i_66 = _gv_i_66 + 1) begin : genblk2
			localparam i = _gv_i_66;
			assign fmt_carry_in_bits[i * SUPER_MAN_BITS+:SUPER_MAN_BITS] = sv2v_cast_3FC64(FP_FMT_CONFIG[i]) << (SUPER_MAN_BITS - fpnew_pkg_FP_ENCODINGS[((4 - i) * 64) + 31-:32]);
		end
	endgenerate
	wire [SUPER_MAN_BITS - 1:0] carry_in_bits = (round_up ? fmt_carry_in_bits[dst_fmt_i * SUPER_MAN_BITS+:SUPER_MAN_BITS] : {SUPER_MAN_BITS * 1 {1'sb0}});
	wire [SUPER_MAN_BITS - 1:0] round_mantissa;
	wire [SUPER_EXP_BITS - 1:0] round_exponent;
	assign {round_exponent, round_mantissa} = {preround_exponent_i, preround_mantissa_i} + carry_in_bits;
	wire postround_overflow;
	wire postround_underflow;
	wire [4:0] fmt_postround_overflow;
	wire [4:0] fmt_postround_underflow;
	genvar _gv_i_67;
	generate
		for (_gv_i_67 = 0; _gv_i_67 < NUM_FORMATS; _gv_i_67 = _gv_i_67 + 1) begin : postround_check
			localparam i = _gv_i_67;
			localparam EXP_BITS = fpnew_pkg_FP_ENCODINGS[((4 - i) * 64) + 63-:32];
			if (FP_FMT_CONFIG[i]) begin : genblk1
				assign fmt_postround_overflow[i] = round_exponent[EXP_BITS - 1:0] == {EXP_BITS * 1 {1'sb1}};
			end
			else begin : genblk1
				assign fmt_postround_overflow[i] = 1'b1;
			end
		end
	endgenerate
	assign postround_overflow = fmt_postround_overflow[dst_fmt_i];
	assign postround_underflow = (round_exponent == 0) || (((preround_exponent_i == 0) && (round_exponent == 1)) && (!(result_round_bit & result_sticky_bit) || (!result_sticky_msb && ((rnd_mode_i == 3'b000) || (rnd_mode_i == 3'b100)))));
	assign round_normal_result_o = {preround_sign_i, round_exponent, round_mantissa};
	assign status_o[4] = 1'b0;
	assign status_o[3] = 1'b0;
	assign status_o[2] = preround_overflow | postround_overflow;
	assign status_o[1] = postround_underflow & status_o[0];
	assign status_o[0] = ((result_round_bit | result_sticky_bit) | preround_overflow) | postround_overflow;
	initial _sv2v_0 = 0;
endmodule
