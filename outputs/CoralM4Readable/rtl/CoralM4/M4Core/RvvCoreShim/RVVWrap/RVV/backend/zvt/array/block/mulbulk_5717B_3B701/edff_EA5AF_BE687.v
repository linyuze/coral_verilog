// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_EA5AF_BE687 | SV → Verilog
module edff_EA5AF_BE687 (
	q_o,
	e_i,
	d_i,
	clk_i,
	rst_n_i
);
	parameter [31:0] T_TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS = 0;
	parameter [31:0] T_TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS = 0;
	function automatic [((((37 + T_TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + T_TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + T_TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + T_TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6)) - 1:0] sv2v_cast_B2D39;
		input reg [((((37 + T_TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + T_TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + T_TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + T_TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6)) - 1:0] inp;  // 输入 inp
		sv2v_cast_B2D39 = inp;
	endfunction
	parameter [((37 + T_TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + T_TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6:0] INIT = sv2v_cast_B2D39(0);
	output reg [((37 + T_TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + T_TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6:0] q_o;  // 输出 q
	input wire e_i;  // 输入 e
	input wire [((37 + T_TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + T_TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6:0] d_i;  // 输入 d
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			q_o <= INIT;
		else if (e_i)
			q_o <= d_i;
endmodule
