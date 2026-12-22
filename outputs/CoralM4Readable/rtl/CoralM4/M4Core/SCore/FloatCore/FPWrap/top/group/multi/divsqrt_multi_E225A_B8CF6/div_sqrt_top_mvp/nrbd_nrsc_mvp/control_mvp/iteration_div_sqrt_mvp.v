// CoralNPU M4 | iteration_div_sqrt_mvp | SV → Verilog
module iteration_div_sqrt_mvp (
	A_DI_i,
	B_DI_i,
	Div_enable_SI_i,
	Div_start_dly_SI_i,
	Sqrt_enable_SI_i,
	D_DI_i,
	D_DO_o,
	Sum_DO_o,
	Carry_out_DO_o
);
	parameter WIDTH = 25;
	input wire [WIDTH - 1:0] A_DI_i;  // 输入 A DI
	input wire [WIDTH - 1:0] B_DI_i;  // 输入 B DI
	input wire Div_enable_SI_i;  // 输入 除法 使能 SI
	input wire Div_start_dly_SI_i;  // 输入 除法 起始 dly SI
	input wire Sqrt_enable_SI_i;  // 输入 开方 使能 SI
	input wire [1:0] D_DI_i;  // 输入 D DI
	output wire [1:0] D_DO_o;  // 输出 D DO
	output wire [WIDTH - 1:0] Sum_DO_o;  // 输出 Sum DO
	output wire Carry_out_DO_o;  // 输出 Carry out DO
	wire D_carry_D;
	wire Sqrt_cin_D;
	wire Cin_D;
	assign D_DO_o[0] = ~D_DI_i[0];
	assign D_DO_o[1] = ~(D_DI_i[1] ^ D_DI_i[0]);
	assign D_carry_D = D_DI_i[1] | D_DI_i[0];
	assign Sqrt_cin_D = Sqrt_enable_SI_i && D_carry_D;
	assign Cin_D = (Div_enable_SI_i ? 1'b0 : Sqrt_cin_D);
	assign {Carry_out_DO_o, Sum_DO_o} = (A_DI_i + B_DI_i) + Cin_D;
endmodule
