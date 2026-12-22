// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_24540_C29FE | SV → Verilog
module edff_24540_C29FE (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter signed [31:0] T_REQ_NUM = 0;
	function automatic [T_REQ_NUM - 1:0] sv2v_cast_74648;
		input reg [T_REQ_NUM - 1:0] inp;
		sv2v_cast_74648 = inp;
	endfunction
	parameter [T_REQ_NUM - 1:0] INIT = sv2v_cast_74648(0);
	output reg [T_REQ_NUM - 1:0] q;
	input wire e;
	input wire [T_REQ_NUM - 1:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
