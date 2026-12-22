// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_86348 | SV → Verilog
module cdffr_86348 (
	q,
	clk,
	rst_n,
	c,
	e,
	d
);
	parameter [7:0] INIT = 8'b00000000;
	input clk;
	input rst_n;
	input e;
	input c;
	input wire [7:0] d;
	output reg [7:0] q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (c)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
