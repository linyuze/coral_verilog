// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_9FE4B_7C73C | SV → Verilog
module cdffr_9FE4B_7C73C (
	q,
	clk,
	rst_n,
	c,
	e,
	d
);
	parameter integer T_DEPTH_BITS = 0;
	function automatic [(T_DEPTH_BITS >= 0 ? T_DEPTH_BITS + 1 : 1 - T_DEPTH_BITS) - 1:0] sv2v_cast_F1148;
		input reg [(T_DEPTH_BITS >= 0 ? T_DEPTH_BITS + 1 : 1 - T_DEPTH_BITS) - 1:0] inp;
		sv2v_cast_F1148 = inp;
	endfunction
	parameter [T_DEPTH_BITS:0] INIT = sv2v_cast_F1148(1'sb0);
	input clk;
	input rst_n;
	input e;
	input c;
	input wire [T_DEPTH_BITS:0] d;
	output reg [T_DEPTH_BITS:0] q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (c)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
