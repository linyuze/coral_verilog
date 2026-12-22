// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_841C7 | SV → Verilog
module edff_841C7 (
	q_o,
	e_i,
	d_i,
	clk_i,
	rst_n_i
);
	parameter [505:0] INIT = 506'd0;
	output reg [505:0] q_o;  // 输出 q
	input wire e_i;  // 输入 e
	input wire [505:0] d_i;  // 输入 d
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			q_o <= INIT;
		else if (e_i)
			q_o <= d_i;
endmodule
