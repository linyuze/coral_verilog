// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_3770F | SV → Verilog
module edff_3770F (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [31:0] INIT = 32'd0;
	output reg [31:0] q;
	input wire e;
	input wire [31:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
