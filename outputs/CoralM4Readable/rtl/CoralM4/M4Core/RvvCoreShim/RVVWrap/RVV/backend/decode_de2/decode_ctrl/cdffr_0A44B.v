// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_0A44B | SV → Verilog
module cdffr_0A44B (
	q_o,
	clk_i,
	rst_n_i,
	c_i,
	e_i,
	d_i
);
	parameter [4:0] INIT = 5'b00000;
	input clk_i;  // 输入 时钟
	input rst_n_i;  // 输入 复位 n
	input e_i;  // 输入 e
	input c_i;  // 输入 c
	input wire [4:0] d_i;  // 输入 d
	output reg [4:0] q_o;  // 输出 q
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			q_o <= INIT;
		else if (c_i)
			q_o <= INIT;
		else if (e_i)
			q_o <= d_i;
endmodule
