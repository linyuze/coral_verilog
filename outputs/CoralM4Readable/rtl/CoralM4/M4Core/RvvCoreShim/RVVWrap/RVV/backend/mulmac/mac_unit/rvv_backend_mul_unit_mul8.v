// 原始实现  hdl/verilog/rvv/design/rvv_backend_mul_unit_mul8.sv
// CoralNPU M4 | rvv_backend_mul_unit_mul8 | SV → Verilog
module rvv_backend_mul_unit_mul8 (
	res,
	src0,
	src0_is_signed,
	src1,
	src1_is_signed
);
	parameter MUL_WIDTH = 8;
	input [MUL_WIDTH - 1:0] src0;
	input src0_is_signed;
	input [MUL_WIDTH - 1:0] src1;
	input src1_is_signed;
	output wire [(2 * MUL_WIDTH) - 1:0] res;
	wire src0_sgn;
	wire src1_sgn;
	assign src0_sgn = src0_is_signed & src0[MUL_WIDTH - 1];
	assign src1_sgn = src1_is_signed & src1[MUL_WIDTH - 1];
	assign res = {{MUL_WIDTH {src0_sgn}}, src0} * {{MUL_WIDTH {src1_sgn}}, src1};
endmodule
