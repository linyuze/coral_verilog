// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_CA154 | SV → Verilog
module edff_CA154 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [11:0] INIT = 12'd0;
	output reg [11:0] q;
	input wire e;
	input wire [11:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
