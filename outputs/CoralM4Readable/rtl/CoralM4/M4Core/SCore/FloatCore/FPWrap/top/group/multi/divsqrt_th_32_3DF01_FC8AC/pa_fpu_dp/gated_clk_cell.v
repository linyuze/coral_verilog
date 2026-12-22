// CoralNPU M4 | gated_clk_cell | SV → Verilog
module gated_clk_cell (
	clk_in_i,
	global_en_i,
	module_en_i,
	local_en_i,
	external_en_i,
	pad_yy_icg_scan_en_i,
	clk_out_o
);
	input clk_in_i;  // 输入 时钟 in
	input global_en_i;  // 输入 使能
	input module_en_i;  // 输入 使能
	input local_en_i;  // 输入 local 使能
	input external_en_i;  // 输入 使能
	input pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	output wire clk_out_o;  // 输出 时钟 out
	wire clk_en_bf_latch;
	wire SE;
	assign clk_en_bf_latch = (global_en_i && (module_en_i || local_en_i)) || external_en_i;
	assign SE = pad_yy_icg_scan_en_i;
	assign clk_out_o = clk_in_i;
endmodule
