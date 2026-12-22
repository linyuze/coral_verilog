// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_9270B | SV → Verilog
module edff_9270B (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [36:0] INIT = 37'd0;
	output reg [36:0] q;
	input wire e;
	input wire [36:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
