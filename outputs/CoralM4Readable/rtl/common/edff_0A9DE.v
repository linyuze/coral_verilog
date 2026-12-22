// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_0A9DE | SV → Verilog
module edff_0A9DE (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [127:0] INIT = 128'd0;
	output reg [127:0] q;
	input wire e;
	input wire [127:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
