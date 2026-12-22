// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_56AC8 | SV → Verilog
module edff_56AC8 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [50:0] INIT = 51'd0;
	output reg [50:0] q;
	input wire e;
	input wire [50:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
