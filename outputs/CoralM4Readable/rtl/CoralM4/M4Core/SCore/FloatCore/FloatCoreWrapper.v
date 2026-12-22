// 原始实现  hdl/chisel/src/coralnpu/float/FloatCore.scala
// 直接子实例  fpnew_top ×1
// CoralNPU M4 | FloatCoreWrapper | SV → Verilog
module FloatCoreWrapper (
	clk_i,
	rst_ni_i,
	in_valid_i,
	in_ready_o,
	operands_i_0_i,
	operands_i_1_i,
	operands_i_2_i,
	op_i,
	op_mod_i,
	rnd_mode_i,
	src_fmt_i,
	dst_fmt_i,
	int_fmt_i,
	flush_i,
	out_valid_o,
	out_ready_i,
	result_o,
	status_o_0_o,
	status_o_1_o,
	status_o_2_o,
	status_o_3_o,
	status_o_4_o,
	busy_o,
	early_valid_o
);
	input wire clk_i;  // 输入 时钟
	input wire rst_ni_i;  // 输入 复位 ni
	input wire in_valid_i;  // 输入 in 有效
	output wire in_ready_o;  // 输出 in 就绪
	input wire [31:0] operands_i_0_i;  // 输入 i
	input wire [31:0] operands_i_1_i;  // 输入 i
	input wire [31:0] operands_i_2_i;  // 输入 i
	input wire [3:0] op_i;  // 输入 操作码
	input wire op_mod_i;  // 输入 操作码 mod
	input wire [2:0] rnd_mode_i;  // 输入 rnd 模式
	input wire [2:0] src_fmt_i;  // 输入 源 fmt
	input wire [2:0] dst_fmt_i;  // 输入 目的 fmt
	input wire [1:0] int_fmt_i;  // 输入 整数 fmt
	input wire flush_i;  // 输入 冲刷
	output wire out_valid_o;  // 输出 out 有效
	input wire out_ready_i;  // 输入 out 就绪
	output wire [31:0] result_o;  // 输出 result
	output wire status_o_0_o;  // 输出 状态 o
	output wire status_o_1_o;  // 输出 状态 o
	output wire status_o_2_o;  // 输出 状态 o
	output wire status_o_3_o;  // 输出 状态 o
	output wire status_o_4_o;  // 输出 状态 o
	output wire busy_o;  // 输出 忙
	output wire early_valid_o;  // 输出 early 有效
	wire [95:0] operands_i;
	assign operands_i[0+:32] = operands_i_0_i;
	assign operands_i[32+:32] = operands_i_1_i;
	assign operands_i[64+:32] = operands_i_2_i;
	wire [4:0] status_o_pkg;
	assign status_o_0_o = status_o_pkg[0];
	assign status_o_1_o = status_o_pkg[1];
	assign status_o_2_o = status_o_pkg[2];
	assign status_o_3_o = status_o_pkg[3];
	assign status_o_4_o = status_o_pkg[4];
	localparam [31:0] FPU_PIPE_REGS = 4;
	localparam [31:0] fpnew_pkg_NUM_OPGROUPS = 4;
	localparam [31:0] fpnew_pkg_NUM_FP_FORMATS = 5;
	function automatic [159:0] sv2v_cast_C3475;
		input reg [159:0] inp;  // 输入 inp
		sv2v_cast_C3475 = inp;
	endfunction
	function automatic [((32'd4 * 32'd5) * 32) - 1:0] sv2v_cast_52F10;
		input reg [((32'd4 * 32'd5) * 32) - 1:0] inp;  // 输入 inp
		sv2v_cast_52F10 = inp;
	endfunction
	function automatic [((32'd4 * 32'd5) * 2) - 1:0] sv2v_cast_18D94;
		input reg [((32'd4 * 32'd5) * 2) - 1:0] inp;  // 输入 inp
		sv2v_cast_18D94 = inp;
	endfunction
	localparam [(((fpnew_pkg_NUM_OPGROUPS * fpnew_pkg_NUM_FP_FORMATS) * 32) + ((fpnew_pkg_NUM_OPGROUPS * fpnew_pkg_NUM_FP_FORMATS) * 2)) + 1:0] impl = {sv2v_cast_52F10({fpnew_pkg_NUM_OPGROUPS {sv2v_cast_C3475(FPU_PIPE_REGS)}}), sv2v_cast_18D94({{fpnew_pkg_NUM_FP_FORMATS {2'd1}}, {fpnew_pkg_NUM_FP_FORMATS {2'd2}}, {fpnew_pkg_NUM_FP_FORMATS {2'd1}}, {fpnew_pkg_NUM_FP_FORMATS {2'd2}}}), 2'd3};
	localparam [31:0] fpnew_pkg_FP_FORMAT_BITS = 3;
	localparam [31:0] fpnew_pkg_NUM_INT_FORMATS = 4;
	localparam [31:0] fpnew_pkg_INT_FORMAT_BITS = 2;
	localparam [31:0] fpnew_pkg_OP_BITS = 4;
	function automatic [3:0] sv2v_cast_4CD2E;
		input reg [3:0] inp;  // 输入 inp
		sv2v_cast_4CD2E = inp;
	endfunction
	function automatic [2:0] sv2v_cast_5D882;
		input reg [2:0] inp;  // 输入 inp
		sv2v_cast_5D882 = inp;
	endfunction
	function automatic [1:0] sv2v_cast_CDB06;
		input reg [1:0] inp;  // 输入 inp
		sv2v_cast_CDB06 = inp;
	endfunction
	fpnew_top #(
		.Features(43'h00000010312),
		.Implementation(impl),
		.DivSqrtSel(2'd2)
	) core(
		.clk_i(clk_i),
		.rst_ni_i(rst_ni_i),
		.operands_i(operands_i),
		.rnd_mode_i(rnd_mode_i),
		.op_i(sv2v_cast_4CD2E(op_i)),
		.op_mod_i(op_mod_i),
		.src_fmt_i(sv2v_cast_5D882(src_fmt_i)),
		.dst_fmt_i(sv2v_cast_5D882(dst_fmt_i)),
		.int_fmt_i(sv2v_cast_CDB06(int_fmt_i)),
		.vectorial_op_i(1'b0),
		.tag_i(1'b0),
		.simd_mask_i(1'b0),
		.in_valid_i(in_valid_i),
		.flush_i(flush_i),
		.out_ready_i(out_ready_i),
		.in_ready_o(in_ready_o),
		.result_o(result_o),
		.status_o(status_o_pkg),
		.tag_o(),
		.out_valid_o(out_valid_o),
		.busy_o(busy_o),
		.early_valid_o(early_valid_o)
	);
endmodule
