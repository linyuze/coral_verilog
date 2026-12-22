// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_3A5D8 | SV → Verilog
module edff_3A5D8 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [70:0] INIT = 71'd0;
	output reg [70:0] q;
	input wire e;
	input wire [70:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
