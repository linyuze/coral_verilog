// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_6995A_D2FD9 | SV → Verilog
module edff_6995A_D2FD9 (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter [31:0] T_WIDTH = 0;
	function automatic [((T_WIDTH / 8) * (T_WIDTH / 8)) - 1:0] sv2v_cast_F8072;
		input reg [((T_WIDTH / 8) * (T_WIDTH / 8)) - 1:0] inp;
		sv2v_cast_F8072 = inp;
	endfunction
	parameter [((T_WIDTH / 8) * (T_WIDTH / 8)) - 1:0] INIT = sv2v_cast_F8072(0);
	output reg [((T_WIDTH / 8) * (T_WIDTH / 8)) - 1:0] q;
	input wire e;
	input wire [((T_WIDTH / 8) * (T_WIDTH / 8)) - 1:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
