// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_0A44B | SV → Verilog
module cdffr_0A44B (
	q,
	clk,
	rst_n,
	c,
	e,
	d
);
	parameter [4:0] INIT = 5'b00000;
	input clk;
	input rst_n;
	input e;
	input c;
	input wire [4:0] d;
	output reg [4:0] q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (c)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
