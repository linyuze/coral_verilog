// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_841C7 | SV → Verilog
module edff_841C7 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [505:0] INIT = 506'd0;
	output reg [505:0] q;
	input wire e;
	input wire [505:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
