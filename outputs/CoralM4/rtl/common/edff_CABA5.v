// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_CABA5 | SV → Verilog
module edff_CABA5 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [47:0] INIT = 48'd0;
	output reg [47:0] q;
	input wire e;
	input wire [47:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
