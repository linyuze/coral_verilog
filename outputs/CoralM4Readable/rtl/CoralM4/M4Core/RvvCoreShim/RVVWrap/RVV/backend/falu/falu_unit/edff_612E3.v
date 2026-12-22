// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_612E3 | SV → Verilog
module edff_612E3 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [175:0] INIT = 176'd0;
	output reg [175:0] q;
	input wire e;
	input wire [175:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
