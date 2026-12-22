// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_21D0E | SV → Verilog
module cdffr_21D0E (
	q,
	clk,
	rst_n,
	c,
	e,
	d
);
	parameter [1:0] INIT = 2'b00;
	input clk;
	input rst_n;
	input e;
	input c;
	input wire [1:0] d;
	output reg [1:0] q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (c)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
