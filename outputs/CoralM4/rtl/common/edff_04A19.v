// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_04A19 | SV → Verilog
module edff_04A19 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [68:0] INIT = 69'd0;
	output reg [68:0] q;
	input wire e;
	input wire [68:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
