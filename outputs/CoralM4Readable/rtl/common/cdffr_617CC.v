// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_617CC | SV → Verilog
module cdffr_617CC (
	q,
	clk,
	rst_n,
	c,
	e,
	d
);
	parameter [3:0] INIT = 4'b0000;
	input clk;
	input rst_n;
	input e;
	input c;
	input wire [3:0] d;
	output reg [3:0] q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (c)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
