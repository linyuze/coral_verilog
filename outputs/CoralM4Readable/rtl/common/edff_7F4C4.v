// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_7F4C4 | SV → Verilog
module edff_7F4C4 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [52:0] INIT = 53'd0;
	output reg [52:0] q;
	input wire e;
	input wire [52:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
