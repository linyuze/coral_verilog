// 原始实现  hdl/verilog/rvv/common/dff.sv
// CoralNPU M4 | dff | SV → Verilog
module dff (
	q,
	clk,
	rst_n,
	d
);
	parameter WIDTH = 1;
	input clk;
	input rst_n;
	input [WIDTH - 1:0] d;
	output reg [WIDTH - 1:0] q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= {WIDTH {1'b0}};
		else
			q <= d;
endmodule
