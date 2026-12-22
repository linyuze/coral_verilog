// CoralNPU M4 | fmalza | SV → Verilog
module fmalza (
	A,
	Pm,
	Cin,
	sub,
	F
);
	parameter WIDTH = 0;
	parameter NF = 0;
	input wire [WIDTH - 1:0] A;
	input wire [(2 * NF) + 1:0] Pm;
	input wire Cin;
	input wire sub;
	output wire [WIDTH:0] F;
	wire [WIDTH - 1:0] B;
	wire [WIDTH - 1:0] P;
	wire [WIDTH - 1:0] G;
	wire [WIDTH - 1:0] K;
	wire [WIDTH - 1:0] Pp1;
	wire [WIDTH - 1:0] Gm1;
	wire [WIDTH - 1:0] Km1;
	assign B = {{NF + 2 {1'b0}}, Pm, 2'b00};
	assign P = A ^ B;
	assign G = A & B;
	assign K = ~A & ~B;
	assign Pp1 = {sub, P[WIDTH - 1:1]};
	assign Gm1 = {G[WIDTH - 2:0], Cin};
	assign Km1 = {K[WIDTH - 2:0], ~Cin};
	assign F[WIDTH] = ~sub & P[WIDTH - 1];
	assign F[WIDTH - 1:0] = (Pp1 & ((G & ~Km1) | (K & ~Gm1))) | (~Pp1 & ((K & ~Km1) | (G & ~Gm1)));
endmodule
