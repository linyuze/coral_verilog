// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_mt_reg.sv
// 直接子实例  edff_24E3B ×1
// CoralNPU M4 | zvt_mt_reg | SV → Verilog
module zvt_mt_reg (
	clk,
	rst_n,
	wen,
	wdata,
	mt
);
	input wire clk;
	input wire rst_n;
	input wire [4095:0] wen;
	input wire [32767:0] wdata;
	output wire [32767:0] mt;
	genvar _gv_i_72;
	genvar _gv_j_26;
	genvar _gv_h_2;
	generate
		for (_gv_i_72 = 0; _gv_i_72 < 16; _gv_i_72 = _gv_i_72 + 1) begin : mt_addr
			localparam i = _gv_i_72;
			for (_gv_j_26 = 0; _gv_j_26 < 16; _gv_j_26 = _gv_j_26 + 1) begin : subtile_addr
				localparam j = _gv_j_26;
				for (_gv_h_2 = 0; _gv_h_2 < 16; _gv_h_2 = _gv_h_2 + 1) begin : byte_addr
					localparam h = _gv_h_2;
					edff_24E3B mtRetByte(
						.q(mt[(((i * 16) + j) * 128) + (h * 8)+:8]),
						.e(wen[(((i * 16) + j) * 16) + h]),
						.d(wdata[(((i * 16) + j) * 128) + (h * 8)+:8]),
						.clk(clk),
						.rst_n(rst_n)
					);
				end
			end
		end
	endgenerate
endmodule
