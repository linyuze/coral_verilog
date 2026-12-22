// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_3594E | SV → Verilog
module edff_3594E (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [27:0] INIT = 28'd0;
	output reg [27:0] q;
	input wire e;
	input wire [27:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
