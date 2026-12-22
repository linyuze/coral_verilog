// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_pe_adder_fp_lane.sv
// 直接子实例  fp_addfront ×1   edff_D401E ×1   edff_766F5 ×1   fp_rounding ×1
// CoralNPU M4 | zvt_pe_adder_fp_lane | SV → Verilog
module zvt_pe_adder_fp_lane (
	clk_i,
	rst_n_i,
	reg_enable_i,
	up_valid_i,
	operands_i,
	do_subtract_i,
	rnd_mode_i,
	result_o,
	status_o,
	down_valid_o
);
	reg _sv2v_0;
	parameter [31:0] NUM_MID_REGS = 32'd1;
	localparam [31:0] WIDTH = 32'd32;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [NUM_MID_REGS - 1:0] reg_enable_i;  // 输入 reg 使能
	input wire up_valid_i;  // 输入 up 有效
	input wire [63:0] operands_i;  // 输入 operands
	input wire do_subtract_i;  // 输入 do
	input wire [2:0] rnd_mode_i;  // 输入 rnd 模式
	output reg [31:0] result_o;  // 输出 result
	output reg [4:0] status_o;  // 输出 状态
	output wire down_valid_o;  // 输出 down 有效
	wire in_valid = up_valid_i && reg_enable_i[0];
	wire [63:0] iso_operands = (in_valid ? operands_i : {64 {1'sb0}});
	wire iso_do_subtract = (in_valid ? do_subtract_i : 1'b0);
	wire [2:0] iso_rnd_mode = (in_valid ? rnd_mode_i : 3'd0);
	wire sum_sign;
	wire [8:0] sum_exponent;
	wire [23:0] sum_significand;
	wire sum_round_bit;
	wire sum_sticky_bit;
	wire sum_sticky_msb;
	wire special_nan;
	wire special_inf;
	wire special_inf_sign;
	wire special_invalid;
	wire align_overflow;
	fp_addfront #(
		.IN_EXP_BITS(32'd8),
		.IN_MANT_BITS(32'd23),
		.OUT_EXP_BITS(32'd9),
		.OUT_SIG_BITS(32'd24)
	) u_addfront(
		.a_sign_i(iso_operands[31]),
		.a_exponent_i(iso_operands[30-:8]),
		.a_mantissa_i(iso_operands[22-:23]),
		.b_sign_i(iso_operands[63]),
		.b_exponent_i(iso_operands[62-:8]),
		.b_mantissa_i(iso_operands[54-:23]),
		.do_subtract_i(iso_do_subtract),
		.rnd_mode_i(iso_rnd_mode),
		.result_sign_o(sum_sign),
		.result_exponent_o(sum_exponent),
		.result_significand_o(sum_significand),
		.result_round_bit_o(sum_round_bit),
		.result_sticky_bit_o(sum_sticky_bit),
		.result_sticky_msb_o(sum_sticky_msb),
		.special_nan_o(special_nan),
		.special_inf_o(special_inf),
		.special_inf_sign_o(special_inf_sign),
		.special_invalid_o(special_invalid),
		.align_overflow_o(align_overflow)
	);
	wire [0:NUM_MID_REGS] mid_valid;
	wire [(0 >= NUM_MID_REGS ? ((1 - NUM_MID_REGS) * 44) + ((NUM_MID_REGS * 44) - 1) : ((NUM_MID_REGS + 1) * 44) - 1):(0 >= NUM_MID_REGS ? NUM_MID_REGS * 44 : 0)] mid_pipe;
	assign mid_valid[0] = up_valid_i;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 43] = sum_sign;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 42-:9] = sum_exponent;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 33-:23] = sum_significand[22:0];
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 10] = sum_round_bit;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 9] = sum_sticky_bit;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 8] = sum_sticky_msb;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 7] = special_nan;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 6] = special_inf;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 5] = special_inf_sign;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 4] = special_invalid;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 3] = align_overflow;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 44) + 2-:3] = rnd_mode_i;
	genvar _gv_i_76;
	generate
		for (_gv_i_76 = 0; _gv_i_76 < NUM_MID_REGS; _gv_i_76 = _gv_i_76 + 1) begin : gen_mid_pipeline
			localparam i = _gv_i_76;
			edff_D401E mid_valid_reg(
				.q_o(mid_valid[i + 1]),
				.d_i(mid_valid[i]),
				.e_i(reg_enable_i[i]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
			edff_766F5 mid_reg(
				.q_o(mid_pipe[(0 >= NUM_MID_REGS ? i + 1 : NUM_MID_REGS - (i + 1)) * 44+:44]),
				.d_i(mid_pipe[(0 >= NUM_MID_REGS ? i : NUM_MID_REGS - i) * 44+:44]),
				.e_i(reg_enable_i[i] & mid_valid[i]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
		end
	endgenerate
	wire [2:0] rnd_mode_q = mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 2-:3];
	assign down_valid_o = mid_valid[NUM_MID_REGS];
	wire [31:0] round_normal_result;
	wire round_of_to_max_norm;
	wire [4:0] round_status;
	localparam [31:0] fpnew_pkg_NUM_FP_FORMATS = 5;
	localparam [31:0] fpnew_pkg_FP_FORMAT_BITS = 3;
	function automatic [2:0] sv2v_cast_5D882;
		input reg [2:0] inp;  // 输入 inp
		sv2v_cast_5D882 = inp;
	endfunction
	fp_rounding #(.FP_FMT_CONFIG(5'b10001)) u_rounding(
		.dst_fmt_i(sv2v_cast_5D882('d0)),
		.rnd_mode_i(rnd_mode_q),
		.preround_sign_i(mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 43]),
		.preround_exponent_i(mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 42-:9]),
		.preround_mantissa_i(mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 33-:23]),
		.round_bit_i(mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 10]),
		.sticky_bit_i(mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 9]),
		.sticky_msb_i(mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 8]),
		.round_normal_result_o(round_normal_result),
		.round_of_to_max_norm_o(round_of_to_max_norm),
		.status_o(round_status)
	);
	reg inf_sign;
	wire [31:0] fp32_inf = {inf_sign, 31'h7f800000};
	wire [31:0] overflow_result;
	assign overflow_result = (round_of_to_max_norm ? {mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 43], 31'h7f7fffff} : fp32_inf);
	always @(*) begin
		if (_sv2v_0)
			;
		inf_sign = mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 43];
		if (mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 7]) begin
			result_o = 32'h7fc00000;
			status_o = {mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 4], 4'b0000};
		end
		else if (mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 6]) begin
			inf_sign = mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 44) + 5];
			result_o = fp32_inf;
			status_o = 1'sb0;
		end
		else begin
			result_o = (round_status[2] ? overflow_result : round_normal_result);
			status_o = round_status;
		end
	end
	initial _sv2v_0 = 0;
endmodule
