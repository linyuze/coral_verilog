// 原始实现  hdl/verilog/rvv/design/Zvt/fp_lza.sv
// 直接子实例  lzc ×1
// CoralNPU M4 | fp_lza | SV → Verilog
module fp_lza (
	a,
	b,
	cin,
	sub,
	scnt
);
	parameter [31:0] WIDTH = 32;
	input wire [WIDTH - 1:0] a;
	input wire [WIDTH - 1:0] b;
	input wire cin;
	input wire sub;
	output wire [$clog2(WIDTH + 1) - 1:0] scnt;
	wire [WIDTH:0] f;
	wire [WIDTH - 1:0] p;
	wire [WIDTH - 1:0] g;
	wire [WIDTH - 1:0] k;
	wire [WIDTH - 1:0] pp1;
	wire [WIDTH - 1:0] gm1;
	wire [WIDTH - 1:0] km1;
	assign p = a ^ b;
	assign g = a & b;
	assign k = ~a & ~b;
	assign pp1 = {sub, p[WIDTH - 1:1]};
	assign gm1 = {g[WIDTH - 2:0], cin};
	assign km1 = {k[WIDTH - 2:0], ~cin};
	assign f[WIDTH] = ~sub & p[WIDTH - 1];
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
		input reg [$clog2(WIDTH + 1) - 1:0] inp;
		sv2v_cast_342E8 = inp;
	endfunction
	assign scnt = (f_empty ? sv2v_cast_342E8(WIDTH - 1) : scnt_raw);
endmodule
