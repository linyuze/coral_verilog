// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_B0664_2D17D | SV → Verilog
module edff_B0664_2D17D (
	q_o,
	e_i,
	d_i,
	clk_i,
	rst_n_i
);
	parameter [31:0] T_fpnew_pkg_INT_FORMAT_BITS = 0;
	function automatic [T_fpnew_pkg_INT_FORMAT_BITS - 1:0] sv2v_cast_61ACF;
		input reg [T_fpnew_pkg_INT_FORMAT_BITS - 1:0] inp;  // 输入 inp
		sv2v_cast_61ACF = inp;
	endfunction
	parameter [T_fpnew_pkg_INT_FORMAT_BITS - 1:0] INIT = sv2v_cast_61ACF(0);
	output reg [T_fpnew_pkg_INT_FORMAT_BITS - 1:0] q_o;  // 输出 q
	input wire e_i;  // 输入 e
	input wire [T_fpnew_pkg_INT_FORMAT_BITS - 1:0] d_i;  // 输入 d
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			q_o <= INIT;
		else if (e_i)
			q_o <= d_i;
endmodule
