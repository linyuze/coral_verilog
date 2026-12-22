// 原始实现  hdl/verilog/rvv/design/rvv_backend_mul_unit_mul8.sv
// CoralNPU M4 | rvv_backend_mul_unit_mul8 | SV → Verilog
module rvv_backend_mul_unit_mul8 (
	res_o,
	src0_i,
	src0_is_signed_i,
	src1_i,
	src1_is_signed_i
);
	parameter MUL_WIDTH = 8;
	input [MUL_WIDTH - 1:0] src0_i;  // 输入 源
	input src0_is_signed_i;  // 输入 源 is
	input [MUL_WIDTH - 1:0] src1_i;  // 输入 源
	input src1_is_signed_i;  // 输入 源 is
	output wire [(2 * MUL_WIDTH) - 1:0] res_o;  // 输出 res
	wire src0_sgn;
	wire src1_sgn;
	assign src0_sgn = src0_is_signed_i & src0_i[MUL_WIDTH - 1];
	assign src1_sgn = src1_is_signed_i & src1_i[MUL_WIDTH - 1];
	assign res_o = {{MUL_WIDTH {src0_sgn}}, src0_i} * {{MUL_WIDTH {src1_sgn}}, src1_i};
endmodule
