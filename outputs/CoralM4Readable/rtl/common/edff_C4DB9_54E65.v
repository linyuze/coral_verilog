// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_C4DB9_54E65 | SV → Verilog
module edff_C4DB9_54E65 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [31:0] T_fpnew_pkg_FP_FORMAT_BITS = 0;
	function automatic [((((T_fpnew_pkg_FP_FORMAT_BITS + 4) + T_fpnew_pkg_FP_FORMAT_BITS) + 2) >= 0 ? ((T_fpnew_pkg_FP_FORMAT_BITS + 4) + T_fpnew_pkg_FP_FORMAT_BITS) + 3 : 1 - (((T_fpnew_pkg_FP_FORMAT_BITS + 4) + T_fpnew_pkg_FP_FORMAT_BITS) + 2)) - 1:0] sv2v_cast_DABCC;
		input reg [((((T_fpnew_pkg_FP_FORMAT_BITS + 4) + T_fpnew_pkg_FP_FORMAT_BITS) + 2) >= 0 ? ((T_fpnew_pkg_FP_FORMAT_BITS + 4) + T_fpnew_pkg_FP_FORMAT_BITS) + 3 : 1 - (((T_fpnew_pkg_FP_FORMAT_BITS + 4) + T_fpnew_pkg_FP_FORMAT_BITS) + 2)) - 1:0] inp;
		sv2v_cast_DABCC = inp;
	endfunction
	parameter [((T_fpnew_pkg_FP_FORMAT_BITS + 4) + T_fpnew_pkg_FP_FORMAT_BITS) + 2:0] INIT = sv2v_cast_DABCC(0);
	output reg [((T_fpnew_pkg_FP_FORMAT_BITS + 4) + T_fpnew_pkg_FP_FORMAT_BITS) + 2:0] q;
	input wire e;
	input wire [((T_fpnew_pkg_FP_FORMAT_BITS + 4) + T_fpnew_pkg_FP_FORMAT_BITS) + 2:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
