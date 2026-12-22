// 原始实现  hdl/verilog/rvv/common/handshake_ff.sv
// 直接子实例  edff_308E3_04E8E ×1   cdffr_62329 ×1
// CoralNPU M4 | handshake_ff_7FB7A_FA603 | SV → Verilog
module handshake_ff_7FB7A_FA603 (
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
	parameter [31:0] T_fpnew_pkg_FP_FORMAT_BITS = 0;
	parameter [31:0] T_fpnew_pkg_INT_FORMAT_BITS = 0;
	function automatic [(581 + ((((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] sv2v_cast_3C47E;
		input reg [(581 + ((((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] inp;  // 输入 inp
		sv2v_cast_3C47E = inp;
	endfunction
	parameter [(581 + ((((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] INIT = sv2v_cast_3C47E(1'sb0);
	output wire [(581 + ((((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] outdata_o;  // 输出 outdata
	output wire outvalid_o;  // 输出 outvalid
	input wire outready_i;  // 输入 outready
	input wire [(581 + ((((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + T_fpnew_pkg_FP_FORMAT_BITS) + T_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1:0] indata_i;  // 输入 indata
	input wire invalid_i;  // 输入 invalid
	output wire inready_o;  // 输出 inready
	input wire c_i;  // 输入 c
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	wire data_en;
	wire valid_en;
	assign data_en = invalid_i & inready_o;
	edff_308E3_04E8E #(
		.T_T_fpnew_pkg_FP_FORMAT_BITS(T_fpnew_pkg_FP_FORMAT_BITS),
		.T_T_fpnew_pkg_INT_FORMAT_BITS(T_fpnew_pkg_INT_FORMAT_BITS)
	) data_reg(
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
