// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_6995A_D2FD9 | SV → Verilog
module edff_6995A_D2FD9 (
	q_o,
	e_i,
	d_i,
	clk_i,
	rst_n_i
);
	parameter [31:0] T_WIDTH = 0;
	function automatic [((T_WIDTH / 8) * (T_WIDTH / 8)) - 1:0] sv2v_cast_F8072;
		input reg [((T_WIDTH / 8) * (T_WIDTH / 8)) - 1:0] inp;  // 输入 inp
		sv2v_cast_F8072 = inp;
	endfunction
	parameter [((T_WIDTH / 8) * (T_WIDTH / 8)) - 1:0] INIT = sv2v_cast_F8072(0);
	output reg [((T_WIDTH / 8) * (T_WIDTH / 8)) - 1:0] q_o;  // 输出 q
	input wire e_i;  // 输入 e
	input wire [((T_WIDTH / 8) * (T_WIDTH / 8)) - 1:0] d_i;  // 输入 d
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			q_o <= INIT;
		else if (e_i)
			q_o <= d_i;
endmodule
