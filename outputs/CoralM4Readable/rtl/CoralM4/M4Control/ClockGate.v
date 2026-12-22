// 时钟低电平时锁存使能，高电平时保持，避免产生窄脉冲。测试使能可强制开钟。
// 原始实现  hdl/verilog/ClockGate.sv
// CoralNPU M4 | ClockGate | SV → Verilog
module ClockGate (
	clk_i,
	enable_i,
	te_i,
	clk_o
);
	reg _sv2v_0;
	input clk_i;  // 输入 时钟
	input enable_i;  // 输入 使能
	input te_i;  // 输入 测试使能
	output wire clk_o;  // 输出 时钟
	reg en_latch;
	always @(*) begin
		if (_sv2v_0)
			;
		if (!clk_i)
			en_latch = enable_i | te_i;
	end
	assign clk_o = en_latch & clk_i;
	initial _sv2v_0 = 0;
endmodule
