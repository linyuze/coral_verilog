// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_308E3_04E8E | SV → Verilog
module edff_308E3_04E8E (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [31:0] T_T_fpnew_pkg_FP_FORMAT_BITS = 0;
	parameter [31:0] T_T_fpnew_pkg_INT_FORMAT_BITS = 0;
	function automatic [(581 + ((((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] sv2v_cast_498A2;
		input reg [(581 + ((((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] inp;
		sv2v_cast_498A2 = inp;
	endfunction
	parameter [(581 + ((((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] INIT = sv2v_cast_498A2(0);
	output reg [(581 + ((((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] q;
	input wire e;
	input wire [(581 + ((((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_T_fpnew_pkg_FP_FORMAT_BITS) + T_T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
