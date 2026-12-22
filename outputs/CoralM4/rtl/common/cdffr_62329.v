// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_62329 | SV → Verilog
module cdffr_62329 (
	q,
	clk,
	rst_n,
	c,
	e,
	d
);
	parameter [0:0] INIT = 1'b0;
	input clk;
	input rst_n;
	input e;
	input c;
	input wire d;
	output reg q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (c)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
