// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_A0ABF | SV → Verilog
module edff_A0ABF (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [3:0] INIT = 4'd0;
	output reg [3:0] q;
	input wire e;
	input wire [3:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
