// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_B6C8D_361DC | SV → Verilog
module edff_B6C8D_361DC (
	q_o,
	e_i,
	d_i,
	clk_i,
	rst_n_i
);
	parameter [31:0] T_fpnew_pkg_FP_FORMAT_BITS = 0;
	parameter [31:0] T_fpnew_pkg_INT_FORMAT_BITS = 0;
	function automatic [((((((110 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((((110 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((((110 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6)) - 1:0] sv2v_cast_FA4C6;
		input reg [((((((110 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((((110 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((((110 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6)) - 1:0] inp;  // 输入 inp
		sv2v_cast_FA4C6 = inp;
	endfunction
	parameter [((((110 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6:0] INIT = sv2v_cast_FA4C6(0);
	output reg [((((110 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6:0] q_o;  // 输出 q
	input wire e_i;  // 输入 e
	input wire [((((110 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6:0] d_i;  // 输入 d
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			q_o <= INIT;
		else if (e_i)
			q_o <= d_i;
endmodule
