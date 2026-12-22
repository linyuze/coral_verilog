// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_8D3DA | SV → Verilog
module edff_8D3DA (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [35:0] INIT = 36'd0;
	output reg [35:0] q;
	input wire e;
	input wire [35:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
