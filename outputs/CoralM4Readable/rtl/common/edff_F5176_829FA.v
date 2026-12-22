// 原始实现  hdl/verilog/rvv/common/edff.sv
// CoralNPU M4 | edff_F5176_829FA | SV → Verilog
module edff_F5176_829FA (
	q,
	e,
	d,
	clk,
	rst_n
);
	parameter integer T_count_sv2v_pfunc_D5DD6 = 0;
	function automatic [(T_count_sv2v_pfunc_D5DD6 >= 0 ? T_count_sv2v_pfunc_D5DD6 + 1 : 1 - T_count_sv2v_pfunc_D5DD6) - 1:0] sv2v_cast_998A6;
		input reg [(T_count_sv2v_pfunc_D5DD6 >= 0 ? T_count_sv2v_pfunc_D5DD6 + 1 : 1 - T_count_sv2v_pfunc_D5DD6) - 1:0] inp;
		sv2v_cast_998A6 = inp;
	endfunction
	parameter [T_count_sv2v_pfunc_D5DD6:0] INIT = sv2v_cast_998A6(0);
	output reg [T_count_sv2v_pfunc_D5DD6:0] q;
	input wire e;
	input wire [T_count_sv2v_pfunc_D5DD6:0] d;
	input wire clk;
	input wire rst_n;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			q <= INIT;
		else if (e)
			q <= d;
endmodule
