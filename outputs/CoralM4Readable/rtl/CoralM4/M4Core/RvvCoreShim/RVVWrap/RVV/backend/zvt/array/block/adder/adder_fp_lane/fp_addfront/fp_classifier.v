// 原始实现  hdl/verilog/rvv/design/Zvt/fp_classifier.sv
// CoralNPU M4 | fp_classifier | SV → Verilog
module fp_classifier (
	exponent,
	mantissa,
	is_nan,
	is_signal_nan,
	is_inf,
	is_subnormal,
	is_zero,
	implicit_bit
);
	parameter [31:0] NUM_OP = 32'd1;
	parameter [31:0] EXP_BITS = 32'd8;
	parameter [31:0] MAN_BITS = 32'd23;
	input wire [(NUM_OP * EXP_BITS) - 1:0] exponent;
	input wire [(NUM_OP * MAN_BITS) - 1:0] mantissa;
	output wire [NUM_OP - 1:0] is_nan;
	output wire [NUM_OP - 1:0] is_signal_nan;
	output wire [NUM_OP - 1:0] is_inf;
	output wire [NUM_OP - 1:0] is_subnormal;
	output wire [NUM_OP - 1:0] is_zero;
	output wire [NUM_OP - 1:0] implicit_bit;
	genvar _gv_op_4;
	generate
		for (_gv_op_4 = 0; _gv_op_4 < NUM_OP; _gv_op_4 = _gv_op_4 + 1) begin : gen
			localparam op = _gv_op_4;
			wire exp_zero = exponent[op * EXP_BITS+:EXP_BITS] == {EXP_BITS * 1 {1'sb0}};
			wire exp_all_1 = exponent[op * EXP_BITS+:EXP_BITS] == {EXP_BITS * 1 {1'sb1}};
			wire man_zero = mantissa[op * MAN_BITS+:MAN_BITS] == {MAN_BITS * 1 {1'sb0}};
			assign is_nan[op] = exp_all_1 && ~man_zero;
			assign is_signal_nan[op] = is_nan[op] && ~mantissa[(op * MAN_BITS) + (MAN_BITS - 1)];
			assign is_inf[op] = exp_all_1 && man_zero;
			assign is_subnormal[op] = exp_zero && ~man_zero;
			assign is_zero[op] = exp_zero && man_zero;
			assign implicit_bit[op] = ~exp_zero;
		end
	endgenerate
endmodule
