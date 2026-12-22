// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_D401E | SV → Verilog
module edff_D401E (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [0:0] INIT = 1'd0;
	output reg q;
	input wire e;
	input wire d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
