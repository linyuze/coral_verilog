// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_mt_reg.sv
// 直接子实例  edff_24E3B ×1
// CoralNPU M4 | zvt_mt_reg | SV → Verilog
module zvt_mt_reg (
	clk_i,
	rst_n_i,
	wen_i,
	wdata_i,
	mt_o
);
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [4095:0] wen_i;  // 输入 wen
	input wire [32767:0] wdata_i;  // 输入 wdata
	output wire [32767:0] mt_o;  // 输出 mt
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
						.q_o(mt_o[(((i * 16) + j) * 128) + (h * 8)+:8]),
						.e_i(wen_i[(((i * 16) + j) * 16) + h]),
						.d_i(wdata_i[(((i * 16) + j) * 128) + (h * 8)+:8]),
						.clk_i(clk_i),
						.rst_n_i(rst_n_i)
					);
				end
			end
		end
	endgenerate
endmodule
