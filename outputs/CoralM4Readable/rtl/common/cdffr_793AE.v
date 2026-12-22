// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_793AE | SV → Verilog
module cdffr_793AE (
	q,
	clk,
	rst_n,
	c,
	e,
	d
);
	parameter [19:0] INIT = 20'b00000000000000000000;
	input clk;
	input rst_n;
	input e;
	input c;
	input wire [19:0] d;
	output reg [19:0] q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (c)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
