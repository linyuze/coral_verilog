// 原始实现  hdl/verilog/rvv/common/dff.sv
// CoralNPU M4 | dff | SV → Verilog
module dff (
	q_o,
	clk_i,
	rst_n_i,
	d_i
);
	parameter WIDTH = 1;
	input clk_i;  // 输入 时钟
	input rst_n_i;  // 输入 复位 n
	input [WIDTH - 1:0] d_i;  // 输入 d
	output reg [WIDTH - 1:0] q_o;  // 输出 q
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			q_o <= {WIDTH {1'b0}};
		else
			q_o <= d_i;
endmodule
