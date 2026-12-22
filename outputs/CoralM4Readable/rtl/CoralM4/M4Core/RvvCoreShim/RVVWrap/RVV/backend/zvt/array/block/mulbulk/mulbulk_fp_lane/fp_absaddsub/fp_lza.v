// 原始实现  hdl/verilog/rvv/design/Zvt/fp_lza.sv
// 直接子实例  lzc ×1
// CoralNPU M4 | fp_lza | SV → Verilog
module fp_lza (
	a_i,
	b_i,
	cin_i,
	sub_i,
	scnt_o
);
	parameter [31:0] WIDTH = 32;
	input wire [WIDTH - 1:0] a_i;  // 输入 a
	input wire [WIDTH - 1:0] b_i;  // 输入 b
	input wire cin_i;  // 输入 cin
	input wire sub_i;  // 输入 减法
	output wire [$clog2(WIDTH + 1) - 1:0] scnt_o;  // 输出 scnt
	wire [WIDTH:0] f;
	wire [WIDTH - 1:0] p;
	wire [WIDTH - 1:0] g;
	wire [WIDTH - 1:0] k;
	wire [WIDTH - 1:0] pp1;
	wire [WIDTH - 1:0] gm1;
	wire [WIDTH - 1:0] km1;
	assign p = a_i ^ b_i;
	assign g = a_i & b_i;
	assign k = ~a_i & ~b_i;
	assign pp1 = {sub_i, p[WIDTH - 1:1]};
	assign gm1 = {g[WIDTH - 2:0], cin_i};
	assign km1 = {k[WIDTH - 2:0], ~cin_i};
	assign f[WIDTH] = ~sub_i & p[WIDTH - 1];
	assign f[WIDTH - 1:0] = (pp1 & ((g & ~km1) | (k & ~gm1))) | (~pp1 & ((k & ~km1) | (g & ~gm1)));
	wire f_empty;
	wire [$clog2(WIDTH + 1) - 1:0] scnt_raw;
	lzc #(
		.WIDTH(WIDTH + 1),
		.MODE(1)
	) i_lzc(
		.in_i(f),
		.cnt_o(scnt_raw),
		.empty_o(f_empty)
	);
	function automatic [$clog2(WIDTH + 1) - 1:0] sv2v_cast_342E8;
		input reg [$clog2(WIDTH + 1) - 1:0] inp;  // 输入 inp
		sv2v_cast_342E8 = inp;
	endfunction
	assign scnt_o = (f_empty ? sv2v_cast_342E8(WIDTH - 1) : scnt_raw);
endmodule
