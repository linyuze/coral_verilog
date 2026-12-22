// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_E977D | SV → Verilog
module edff_E977D (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [1:0] INIT = 2'd0;
	output reg [1:0] q;
	input wire e;
	input wire [1:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
