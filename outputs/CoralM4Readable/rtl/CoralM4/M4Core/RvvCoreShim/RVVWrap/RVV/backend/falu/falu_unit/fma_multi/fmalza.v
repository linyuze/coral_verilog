// CoralNPU M4 | fmalza | SV → Verilog
module fmalza (
	A_i,
	Pm_i,
	Cin_i,
	sub_i,
	F_o
);
	parameter WIDTH = 0;
	parameter NF = 0;
	input wire [WIDTH - 1:0] A_i;  // 输入 A
	input wire [(2 * NF) + 1:0] Pm_i;  // 输入 Pm
	input wire Cin_i;  // 输入 Cin
	input wire sub_i;  // 输入 减法
	output wire [WIDTH:0] F_o;  // 输出 F
	wire [WIDTH - 1:0] B;
	wire [WIDTH - 1:0] P;
	wire [WIDTH - 1:0] G;
	wire [WIDTH - 1:0] K;
	wire [WIDTH - 1:0] Pp1;
	wire [WIDTH - 1:0] Gm1;
	wire [WIDTH - 1:0] Km1;
	assign B = {{NF + 2 {1'b0}}, Pm_i, 2'b00};
	assign P = A_i ^ B;
	assign G = A_i & B;
	assign K = ~A_i & ~B;
	assign Pp1 = {sub_i, P[WIDTH - 1:1]};
	assign Gm1 = {G[WIDTH - 2:0], Cin_i};
	assign Km1 = {K[WIDTH - 2:0], ~Cin_i};
	assign F_o[WIDTH] = ~sub_i & P[WIDTH - 1];
	assign F_o[WIDTH - 1:0] = (Pp1 & ((G & ~Km1) | (K & ~Gm1))) | (~Pp1 & ((K & ~Km1) | (G & ~Gm1)));
endmodule
