// 原始实现  hdl/verilog/rvv/design/Zvt/fp_classifier.sv
// CoralNPU M4 | fp_classifier | SV → Verilog
module fp_classifier (
	exponent_i,
	mantissa_i,
	is_nan_o,
	is_signal_nan_o,
	is_inf_o,
	is_subnormal_o,
	is_zero_o,
	implicit_bit_o
);
	parameter [31:0] NUM_OP = 32'd1;
	parameter [31:0] EXP_BITS = 32'd8;
	parameter [31:0] MAN_BITS = 32'd23;
	input wire [(NUM_OP * EXP_BITS) - 1:0] exponent_i;  // 输入 exponent
	input wire [(NUM_OP * MAN_BITS) - 1:0] mantissa_i;  // 输入 尾数
	output wire [NUM_OP - 1:0] is_nan_o;  // 输出 is nan
	output wire [NUM_OP - 1:0] is_signal_nan_o;  // 输出 is nan
	output wire [NUM_OP - 1:0] is_inf_o;  // 输出 is inf
	output wire [NUM_OP - 1:0] is_subnormal_o;  // 输出 is
	output wire [NUM_OP - 1:0] is_zero_o;  // 输出 is 零
	output wire [NUM_OP - 1:0] implicit_bit_o;  // 输出 位
	genvar _gv_op_4;
	generate
		for (_gv_op_4 = 0; _gv_op_4 < NUM_OP; _gv_op_4 = _gv_op_4 + 1) begin : gen
			localparam op = _gv_op_4;
			wire exp_zero = exponent_i[op * EXP_BITS+:EXP_BITS] == {EXP_BITS * 1 {1'sb0}};
			wire exp_all_1 = exponent_i[op * EXP_BITS+:EXP_BITS] == {EXP_BITS * 1 {1'sb1}};
			wire man_zero = mantissa_i[op * MAN_BITS+:MAN_BITS] == {MAN_BITS * 1 {1'sb0}};
			assign is_nan_o[op] = exp_all_1 && ~man_zero;
			assign is_signal_nan_o[op] = is_nan_o[op] && ~mantissa_i[(op * MAN_BITS) + (MAN_BITS - 1)];
			assign is_inf_o[op] = exp_all_1 && man_zero;
			assign is_subnormal_o[op] = exp_zero && ~man_zero;
			assign is_zero_o[op] = exp_zero && man_zero;
			assign implicit_bit_o[op] = ~exp_zero;
		end
	endgenerate
endmodule
