// 原始实现  hdl/verilog/rvv/common/handshake_ff.sv
// 直接子实例  edff_CA154 ×1   cdffr_62329 ×1
// CoralNPU M4 | handshake_ff_E3ED5 | SV → Verilog
module handshake_ff_E3ED5 (
	indata,
	invalid,
	inready,
	outdata,
	outvalid,
	outready,
	c,
	clk,
	rst_n
);
	parameter [11:0] INIT = 12'b000000000000;
	output wire [11:0] outdata;
	output wire outvalid;
	input wire outready;
	input wire [11:0] indata;
	input wire invalid;
	output wire inready;
	input wire c;
	input wire clk;
	input wire rst_n;
	wire data_en;
	wire valid_en;
	assign data_en = invalid & inready;
	edff_CA154 data_reg(
		.q(outdata),
		.d(indata),
		.e(data_en),
		.clk(clk),
		.rst_n(rst_n)
	);
	assign valid_en = (invalid & inready) | (outvalid & outready);
	cdffr_62329 valid_reg(
		.q(outvalid),
		.d(invalid),
		.c(c),
		.e(valid_en),
		.clk(clk),
		.rst_n(rst_n)
	);
	assign inready = ~outvalid | outready;
endmodule
