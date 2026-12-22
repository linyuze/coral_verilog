// 低有效复位异步拉低。移位链先释放复位，再允许总线时钟通过。
// 原始实现  hdl/verilog/RstSync.sv
// 直接子实例  ClockGate ×1
// CoralNPU M4 | RstSync | SV → Verilog
module RstSync (
	clk_i,
	rstn_i,
	clk_en_i,
	te_i,
	clk_o,
	rstn_o
);
	input clk_i;  // 输入 时钟
	input rstn_i;  // 输入 复位
	input clk_en_i;  // 输入 时钟 使能
	input te_i;  // 输入 测试使能
	output wire clk_o;  // 输出 时钟
	output wire rstn_o;  // 输出 复位
	localparam RST_DELAY = 2;
	localparam CLK_DELAY = 2;
	reg [3:0] rst_delay_reg;
	always @(posedge clk_i or negedge rstn_i)
		if (~rstn_i)
			rst_delay_reg <= 1'sb0;
		else
			rst_delay_reg <= {rst_delay_reg[2:0], 1'b1};
	assign rstn_o = rst_delay_reg[1];
	wire clk_en_int;
	assign clk_en_int = clk_en_i & rst_delay_reg[3];

  // icg  |  时钟低电平时锁存使能，高电平时保持，避免产生窄脉冲
	ClockGate icg(
		.clk_i(clk_i),
		.enable_i(clk_en_int),
		.te_i(te_i),
		.clk_o(clk_o)
	);
endmodule
