// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_AF91E_FAAC3 | SV → Verilog
module edff_AF91E_FAAC3 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [31:0] T_WIDTH = 0;
	function automatic [((T_WIDTH + 4) >= 0 ? T_WIDTH + 5 : 1 - (T_WIDTH + 4)) - 1:0] sv2v_cast_203DB;
		input reg [((T_WIDTH + 4) >= 0 ? T_WIDTH + 5 : 1 - (T_WIDTH + 4)) - 1:0] inp;
		sv2v_cast_203DB = inp;
	endfunction
	parameter [T_WIDTH + 4:0] INIT = sv2v_cast_203DB(0);
	output reg [T_WIDTH + 4:0] q;
	input wire e;
	input wire [T_WIDTH + 4:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
