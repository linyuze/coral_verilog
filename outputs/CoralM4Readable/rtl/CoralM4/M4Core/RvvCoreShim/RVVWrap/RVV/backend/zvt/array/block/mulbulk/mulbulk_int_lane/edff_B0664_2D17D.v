// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_B0664_2D17D | SV → Verilog
module edff_B0664_2D17D (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [31:0] T_fpnew_pkg_INT_FORMAT_BITS = 0;
	function automatic [T_fpnew_pkg_INT_FORMAT_BITS - 1:0] sv2v_cast_61ACF;
		input reg [T_fpnew_pkg_INT_FORMAT_BITS - 1:0] inp;
		sv2v_cast_61ACF = inp;
	endfunction
	parameter [T_fpnew_pkg_INT_FORMAT_BITS - 1:0] INIT = sv2v_cast_61ACF(0);
	output reg [T_fpnew_pkg_INT_FORMAT_BITS - 1:0] q;
	input wire e;
	input wire [T_fpnew_pkg_INT_FORMAT_BITS - 1:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
