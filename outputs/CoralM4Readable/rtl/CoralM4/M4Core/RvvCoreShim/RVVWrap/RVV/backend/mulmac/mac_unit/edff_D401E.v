// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_D401E | SV → Verilog
module edff_D401E (
	q_o,
	e_i,
	d_i,
	clk_i,
	rst_n_i
);
	parameter [0:0] INIT = 1'd0;
	output reg q_o;  // 输出 q
	input wire e_i;  // 输入 e
	input wire d_i;  // 输入 d
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			q_o <= INIT;
		else if (e_i)
			q_o <= d_i;
endmodule
