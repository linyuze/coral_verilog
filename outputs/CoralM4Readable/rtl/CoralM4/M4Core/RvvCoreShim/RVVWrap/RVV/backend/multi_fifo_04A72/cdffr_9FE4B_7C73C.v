// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_9FE4B_7C73C | SV → Verilog
module cdffr_9FE4B_7C73C (
	q_o,
	clk_i,
	rst_n_i,
	c_i,
	e_i,
	d_i
);
	parameter integer T_DEPTH_BITS = 0;
	function automatic [(T_DEPTH_BITS >= 0 ? T_DEPTH_BITS + 1 : 1 - T_DEPTH_BITS) - 1:0] sv2v_cast_F1148;
		input reg [(T_DEPTH_BITS >= 0 ? T_DEPTH_BITS + 1 : 1 - T_DEPTH_BITS) - 1:0] inp;  // 输入 inp
		sv2v_cast_F1148 = inp;
	endfunction
	parameter [T_DEPTH_BITS:0] INIT = sv2v_cast_F1148(1'sb0);
	input clk_i;  // 输入 时钟
	input rst_n_i;  // 输入 复位 n
	input e_i;  // 输入 e
	input c_i;  // 输入 c
	input wire [T_DEPTH_BITS:0] d_i;  // 输入 d
	output reg [T_DEPTH_BITS:0] q_o;  // 输出 q
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			q_o <= INIT;
		else if (c_i)
			q_o <= INIT;
		else if (e_i)
			q_o <= d_i;
endmodule
