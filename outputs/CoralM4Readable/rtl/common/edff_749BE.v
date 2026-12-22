// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_749BE | SV → Verilog
module edff_749BE (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [2:0] INIT = 3'd0;
	output reg [2:0] q;
	input wire e;
	input wire [2:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
