// 原始实现  hdl/verilog/rvv/common/adder.sv
// CoralNPU M4 | adder | SV → Verilog
module adder (
	sum,
	cout,
	a,
	b,
	cin
);
	parameter ADD_NUM = 1;
	parameter ADD_WIDTH = 1;
	output wire [ADD_NUM - 1:0] cout;
	output wire [(ADD_NUM * ADD_WIDTH) - 1:0] sum;
	input wire [ADD_NUM - 1:0] cin;
	input wire [(ADD_NUM * ADD_WIDTH) - 1:0] a;
	input wire [(ADD_NUM * ADD_WIDTH) - 1:0] b;
	genvar _gv_i_18;
	generate
		for (_gv_i_18 = 0; _gv_i_18 < ADD_NUM; _gv_i_18 = _gv_i_18 + 1) begin : genblk1
			localparam i = _gv_i_18;
			assign {cout[i], sum[i * ADD_WIDTH+:ADD_WIDTH]} = ({1'b0, a[i * ADD_WIDTH+:ADD_WIDTH]} + {1'b0, b[i * ADD_WIDTH+:ADD_WIDTH]}) + cin[i];
		end
	endgenerate
endmodule
