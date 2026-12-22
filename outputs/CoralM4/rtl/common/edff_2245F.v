// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_2245F | SV → Verilog
module edff_2245F (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [15:0] INIT = 16'd0;
	output reg [15:0] q;
	input wire e;
	input wire [15:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
