// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_24E3B | SV → Verilog
module edff_24E3B (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [7:0] INIT = 8'd0;
	output reg [7:0] q;
	input wire e;
	input wire [7:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
