// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_516E9_3CA87 | SV → Verilog
module cdffr_516E9_3CA87 (
	q,
	clk,
	rst_n,
	c,
	e,
	d
);
	parameter [31:0] T_NUM_PIPE_REGS = 0;
	function automatic [T_NUM_PIPE_REGS - 1:0] sv2v_cast_B1958;
		input reg [T_NUM_PIPE_REGS - 1:0] inp;
		sv2v_cast_B1958 = inp;
	endfunction
	parameter [T_NUM_PIPE_REGS - 1:0] INIT = sv2v_cast_B1958(1'sb0);
	input clk;
	input rst_n;
	input e;
	input c;
	input wire [T_NUM_PIPE_REGS - 1:0] d;
	output reg [T_NUM_PIPE_REGS - 1:0] q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (c)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
