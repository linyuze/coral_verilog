// 原始实现  hdl/verilog/rvv/design/rvv_backend_vrf_reg.sv
// 直接子实例  edff_24E3B ×1
// CoralNPU M4 | rvv_backend_vrf_reg | SV → Verilog
module rvv_backend_vrf_reg (
	vreg_o,
	wen_i,
	wdata_i,
	clk_i,
	rst_n_i
);
	output wire [4095:0] vreg_o;  // 输出 vreg
	input wire [511:0] wen_i;  // 输入 wen
	input wire [4095:0] wdata_i;  // 输入 wdata
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	genvar _gv_i_56;
	genvar _gv_j_23;
	generate
		for (_gv_i_56 = 0; _gv_i_56 < 32; _gv_i_56 = _gv_i_56 + 1) begin : genblk1
			localparam i = _gv_i_56;
			for (_gv_j_23 = 0; _gv_j_23 < 16; _gv_j_23 = _gv_j_23 + 1) begin : genblk1
				localparam j = _gv_j_23;
				edff_24E3B vrf_unit1_reg(
					.q_o(vreg_o[(i * 128) + (j * 8)+:8]),
					.e_i(wen_i[(i * 16) + j]),
					.d_i(wdata_i[(i * 128) + (j * 8)+:8]),
					.clk_i(clk_i),
					.rst_n_i(rst_n_i)
				);
			end
		end
	endgenerate
endmodule
