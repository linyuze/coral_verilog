// 原始实现  hdl/verilog/rvv/common/adder.sv
// CoralNPU M4 | adder | SV → Verilog
module adder (
	sum_o,
	cout_o,
	a_i,
	b_i,
	cin_i
);
	parameter ADD_NUM = 1;
	parameter ADD_WIDTH = 1;
	output wire [ADD_NUM - 1:0] cout_o;  // 输出 cout
	output wire [(ADD_NUM * ADD_WIDTH) - 1:0] sum_o;  // 输出 sum
	input wire [ADD_NUM - 1:0] cin_i;  // 输入 cin
	input wire [(ADD_NUM * ADD_WIDTH) - 1:0] a_i;  // 输入 a
	input wire [(ADD_NUM * ADD_WIDTH) - 1:0] b_i;  // 输入 b
	genvar _gv_i_18;
	generate
		for (_gv_i_18 = 0; _gv_i_18 < ADD_NUM; _gv_i_18 = _gv_i_18 + 1) begin : genblk1
			localparam i = _gv_i_18;
			assign {cout_o[i], sum_o[i * ADD_WIDTH+:ADD_WIDTH]} = ({1'b0, a_i[i * ADD_WIDTH+:ADD_WIDTH]} + {1'b0, b_i[i * ADD_WIDTH+:ADD_WIDTH]}) + cin_i[i];
		end
	endgenerate
endmodule
