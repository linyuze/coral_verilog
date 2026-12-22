// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_619B1_5049D | SV → Verilog
module cdffr_619B1_5049D (
	q,
	clk,
	rst_n,
	c,
	e,
	d
);
	parameter [7:0] T_DIV_WIDTH = 0;
	function automatic [T_DIV_WIDTH - 1:0] sv2v_cast_941D7;
		input reg [T_DIV_WIDTH - 1:0] inp;
		sv2v_cast_941D7 = inp;
	endfunction
	parameter [T_DIV_WIDTH - 1:0] INIT = sv2v_cast_941D7(1'sb0);
	input clk;
	input rst_n;
	input e;
	input c;
	input wire [T_DIV_WIDTH - 1:0] d;
	output reg [T_DIV_WIDTH - 1:0] q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (c)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
