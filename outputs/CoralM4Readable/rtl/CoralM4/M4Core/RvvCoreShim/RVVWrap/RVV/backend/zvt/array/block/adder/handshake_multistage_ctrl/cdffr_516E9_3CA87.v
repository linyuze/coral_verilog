// 原始实现  hdl/verilog/rvv/common/cdffr.sv
// CoralNPU M4 | cdffr_516E9_3CA87 | SV → Verilog
module cdffr_516E9_3CA87 (
	q_o,
	clk_i,
	rst_n_i,
	c_i,
	e_i,
	d_i
);
	parameter [31:0] T_NUM_PIPE_REGS = 0;
	function automatic [T_NUM_PIPE_REGS - 1:0] sv2v_cast_B1958;
		input reg [T_NUM_PIPE_REGS - 1:0] inp;  // 输入 inp
		sv2v_cast_B1958 = inp;
	endfunction
	parameter [T_NUM_PIPE_REGS - 1:0] INIT = sv2v_cast_B1958(1'sb0);
	input clk_i;  // 输入 时钟
	input rst_n_i;  // 输入 复位 n
	input e_i;  // 输入 e
	input c_i;  // 输入 c
	input wire [T_NUM_PIPE_REGS - 1:0] d_i;  // 输入 d
	output reg [T_NUM_PIPE_REGS - 1:0] q_o;  // 输出 q
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			q_o <= INIT;
		else if (c_i)
			q_o <= INIT;
		else if (e_i)
			q_o <= d_i;
endmodule
