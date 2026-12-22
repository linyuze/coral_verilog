// 原始实现  hdl/verilog/rvv/design/rvv_backend_vrf_reg.sv
// 直接子实例  edff_24E3B ×1
// CoralNPU M4 | rvv_backend_vrf_reg | SV → Verilog
module rvv_backend_vrf_reg (
	vreg,
	wen,
	wdata,
	clk,
	rst_n
);
	output wire [4095:0] vreg;
	input wire [511:0] wen;
	input wire [4095:0] wdata;
	input wire clk;
	input wire rst_n;
	genvar _gv_i_56;
	genvar _gv_j_23;
	generate
		for (_gv_i_56 = 0; _gv_i_56 < 32; _gv_i_56 = _gv_i_56 + 1) begin : genblk1
			localparam i = _gv_i_56;
			for (_gv_j_23 = 0; _gv_j_23 < 16; _gv_j_23 = _gv_j_23 + 1) begin : genblk1
				localparam j = _gv_j_23;
				edff_24E3B vrf_unit1_reg(
					.q(vreg[(i * 128) + (j * 8)+:8]),
					.e(wen[(i * 16) + j]),
					.d(wdata[(i * 128) + (j * 8)+:8]),
					.clk(clk),
					.rst_n(rst_n)
				);
			end
		end
	endgenerate
endmodule
