// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_81961 | SV → Verilog
module edff_81961 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [287:0] INIT = 288'd0;
	output reg [287:0] q;
	input wire e;
	input wire [287:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
