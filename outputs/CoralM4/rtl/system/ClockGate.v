// 时钟低电平时锁存使能，高电平时保持，避免产生窄脉冲。测试使能可强制开钟。
// 原始实现  hdl/verilog/ClockGate.sv
// CoralNPU M4 | ClockGate | SV → Verilog
module ClockGate (
	clk_i,
	enable,
	te,
	clk_o
);
	reg _sv2v_0;
	input clk_i;
	input enable;
	input te;
	output wire clk_o;
	reg en_latch;
	always @(*) begin
		if (_sv2v_0)
			;
		if (!clk_i)
			en_latch = enable | te;
	end
	assign clk_o = en_latch & clk_i;
	initial _sv2v_0 = 0;
endmodule
