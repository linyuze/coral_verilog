// 原始实现  hdl/verilog/rvv/common/edff_2d.sv
// CoralNPU M4 | edff_2d | SV → Verilog
module edff_2d (
	q,
	clk,
	rst_n,
	en,
	d
);
	parameter REGISTER_WIDTH = 32;
	parameter NUM_OF_REGISTERS = 8;
	parameter RESET_STATE = 0;
	input clk;
	input rst_n;
	input [NUM_OF_REGISTERS - 1:0] en;
	input [(NUM_OF_REGISTERS * REGISTER_WIDTH) - 1:0] d;
	output reg [(NUM_OF_REGISTERS * REGISTER_WIDTH) - 1:0] q;
	integer i;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			for (i = 0; i <= (NUM_OF_REGISTERS - 1); i = i + 1)
				q[(REGISTER_WIDTH * (i + 1)) - 1-:REGISTER_WIDTH] <= RESET_STATE;
		else
			for (i = 0; i <= (NUM_OF_REGISTERS - 1); i = i + 1)
				if (en[i])
					q[(REGISTER_WIDTH * (i + 1)) - 1-:REGISTER_WIDTH] <= d[(REGISTER_WIDTH * (i + 1)) - 1-:REGISTER_WIDTH];
endmodule
