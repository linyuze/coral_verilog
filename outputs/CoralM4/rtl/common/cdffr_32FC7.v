// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_32FC7 | SV → Verilog
module cdffr_32FC7 (
	q,
	clk,
	rst_n,
	c,
	e,
	d
);
	parameter [16:0] INIT = 17'b00000000000000000;
	input clk;
	input rst_n;
	input e;
	input c;
	input wire [16:0] d;
	output reg [16:0] q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (c)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
