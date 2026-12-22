// 原始实现  hdl/verilog/rvv/common/handshake_ff.sv
// 直接子实例  edff_308E3_04E8E ×1   cdffr_62329 ×1
// CoralNPU M4 | handshake_ff_7FB7A_FA603 | SV → Verilog
module handshake_ff_7FB7A_FA603 (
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
	parameter [31:0] T_fpnew_pkg_FP_FORMAT_BITS = 0;
	parameter [31:0] T_fpnew_pkg_INT_FORMAT_BITS = 0;
	function automatic [(581 + ((((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] sv2v_cast_3C47E;
		input reg [(581 + ((((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] inp;
		sv2v_cast_3C47E = inp;
	endfunction
	parameter [(581 + ((((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] INIT = sv2v_cast_3C47E(1'sb0);
	output wire [(581 + ((((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] outdata;
	output wire outvalid;
	input wire outready;
	input wire [(581 + ((((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] indata;
	input wire invalid;
	output wire inready;
	input wire c;
	input wire clk;
	input wire rst_n;
	wire data_en;
	wire valid_en;
	assign data_en = invalid & inready;
	edff_308E3_04E8E #(
		.T_T_fpnew_pkg_FP_FORMAT_BITS(T_fpnew_pkg_FP_FORMAT_BITS),
		.T_T_fpnew_pkg_INT_FORMAT_BITS(T_fpnew_pkg_INT_FORMAT_BITS)
	) data_reg(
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
