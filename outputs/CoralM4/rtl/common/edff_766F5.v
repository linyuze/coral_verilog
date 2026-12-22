// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_766F5 | SV → Verilog
module edff_766F5 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [43:0] INIT = 44'd0;
	output reg [43:0] q;
	input wire e;
	input wire [43:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
