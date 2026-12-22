// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_14203_B75AB | SV → Verilog
module edff_14203_B75AB (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [31:0] T_WIDTH = 0;
	parameter [31:0] T_fpnew_pkg_FP_FORMAT_BITS = 0;
	parameter [31:0] T_fpnew_pkg_INT_FORMAT_BITS = 0;
	function automatic [(((((((2 * T_WIDTH) + (T_WIDTH / 8)) + 6) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) - 1:0] sv2v_cast_3805C;
		input reg [(((((((2 * T_WIDTH) + (T_WIDTH / 8)) + 6) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) - 1:0] inp;
		sv2v_cast_3805C = inp;
	endfunction
	parameter [(((((((2 * T_WIDTH) + (T_WIDTH / 8)) + 6) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) - 1:0] INIT = sv2v_cast_3805C(0);
	output reg [(((((((2 * T_WIDTH) + (T_WIDTH / 8)) + 6) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) - 1:0] q;
	input wire e;
	input wire [(((((((2 * T_WIDTH) + (T_WIDTH / 8)) + 6) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) - 1:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
