// 原始实现  hdl/verilog/rvv/common/handshake_ff.sv
// 直接子实例  edff_56AC8 ×1   cdffr_62329 ×1
// CoralNPU M4 | handshake_ff_5F6B9 | SV → Verilog
module handshake_ff_5F6B9 (
	indata_i,
	invalid_i,
	inready_o,
	outdata_o,
	outvalid_o,
	outready_i,
	c_i,
	clk_i,
	rst_n_i
);
	parameter [50:0] INIT = 51'b000000000000000000000000000000000000000000000000000;
	output wire [50:0] outdata_o;  // 输出 outdata
	output wire outvalid_o;  // 输出 outvalid
	input wire outready_i;  // 输入 outready
	input wire [50:0] indata_i;  // 输入 indata
	input wire invalid_i;  // 输入 invalid
	output wire inready_o;  // 输出 inready
	input wire c_i;  // 输入 c
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	wire data_en;
	wire valid_en;
	assign data_en = invalid_i & inready_o;
	edff_56AC8 data_reg(
		.q_o(outdata_o),
		.d_i(indata_i),
		.e_i(data_en),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	assign valid_en = (invalid_i & inready_o) | (outvalid_o & outready_i);
	cdffr_62329 valid_reg(
		.q_o(outvalid_o),
		.d_i(invalid_i),
		.c_i(c_i),
		.e_i(valid_en),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	assign inready_o = ~outvalid_o | outready_i;
endmodule
