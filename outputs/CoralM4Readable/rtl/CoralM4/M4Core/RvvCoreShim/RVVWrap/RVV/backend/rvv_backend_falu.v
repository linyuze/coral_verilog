// 原始实现  hdl/verilog/rvv/design/rvv_backend_falu.sv
// 直接子实例  rvv_backend_falu_unit ×1
// CoralNPU M4 | rvv_backend_falu | SV → Verilog
module rvv_backend_falu (
	clk_i,
	rst_n_i,
	pop_o,
	uop_valid_i,
	uop_i,
	result_valid_o,
	result_o,
	result_ready_i,
	trap_flush_rvv_i
);
	reg _sv2v_0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	output reg [1:0] pop_o;  // 输出 pop
	input wire [1:0] uop_valid_i;  // 输入 uop 有效
	input wire [1067:0] uop_i;  // 输入 uop
	output wire [1:0] result_valid_o;  // 输出 有效
	output wire [521:0] result_o;  // 输出 result
	input wire [1:0] result_ready_i;  // 输入 就绪
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	wire [1:0] uop_addmul;
	wire [1:0] uop_cmp;
	wire [1:0] uop_cvt;
	wire [1:0] uop_tbl;
	wire [7:0] uop_type;
	reg [7:0] falu_uop_type;
	reg [1:0] falu_uop_vld;
	wire [7:0] falu_uop_rdy;
	reg [1067:0] falu_uop;
	wire [1:0] falu_result_vld;
	wire [1:0] falu_result_rdy;
	wire [521:0] falu_result;
	genvar _gv_i_58;
	assign uop_addmul[0] = uop_i[488-:5] == 5'd8;
	assign uop_cmp[0] = (uop_i[488-:5] == 5'd11) || ((uop_i[488-:5] == 5'd12) & falu_uop_rdy[1]);
	assign uop_cvt[0] = uop_i[488-:5] == 5'd9;
	assign uop_tbl[0] = uop_i[488-:5] == 5'd14;
	assign uop_type[0+:4] = {uop_tbl[0], uop_cvt[0], uop_cmp[0], uop_addmul[0]};
	generate
		for (_gv_i_58 = 1; _gv_i_58 < 2; _gv_i_58 = _gv_i_58 + 1) begin : genblk1
			localparam i = _gv_i_58;
			assign uop_addmul[i] = uop_i[(i * 534) + 488-:5] == 5'd8;
			assign uop_cmp[i] = uop_i[(i * 534) + 488-:5] == 5'd11;
			assign uop_cvt[i] = uop_i[(i * 534) + 488-:5] == 5'd9;
			assign uop_tbl[i] = uop_i[(i * 534) + 488-:5] == 5'd14;
			assign uop_type[i * 4+:4] = {uop_tbl[i], uop_cvt[i], uop_cmp[i], uop_addmul[i]};
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		falu_uop = 1'sb0;
		falu_uop_vld = 1'sb0;
		falu_uop_type = 1'sb0;
		pop_o = 1'sb0;
		if (|(uop_type[0+:4] & falu_uop_rdy[0+:4])) begin
			falu_uop[0+:534] = uop_i[0+:534];
			falu_uop_vld[0] = uop_valid_i[0];
			falu_uop_type[0+:4] = uop_type[0+:4];
			pop_o[0] = uop_valid_i[0];
			if (|(uop_type[4+:4] & falu_uop_rdy[4+:4])) begin
				falu_uop[534+:534] = uop_i[534+:534];
				falu_uop_vld[1] = uop_valid_i[1];
				falu_uop_type[4+:4] = uop_type[4+:4];
				pop_o[1] = uop_valid_i[1];
			end
		end
		else if (|(uop_type[0+:4] & falu_uop_rdy[4+:4])) begin
			falu_uop[534+:534] = uop_i[0+:534];
			falu_uop_vld[1] = uop_valid_i[0];
			falu_uop_type[4+:4] = uop_type[0+:4];
			pop_o[0] = uop_valid_i[0];
			if (|(uop_type[4+:4] & falu_uop_rdy[0+:4])) begin
				falu_uop[0+:534] = uop_i[534+:534];
				falu_uop_vld[0] = uop_valid_i[1];
				falu_uop_type[0+:4] = uop_type[4+:4];
				pop_o[1] = uop_valid_i[1];
			end
		end
	end
	assign result_valid_o = falu_result_vld;
	assign result_o = falu_result;
	assign falu_result_rdy = result_ready_i;
	generate
		for (_gv_i_58 = 0; _gv_i_58 < 2; _gv_i_58 = _gv_i_58 + 1) begin : uop_unit
			localparam i = _gv_i_58;
			rvv_backend_falu_unit falu_uop_unit(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.falu_uop_vld_i(falu_uop_vld[i]),
				.falu_uop_i(falu_uop[i * 534+:534]),
				.falu_type_i(falu_uop_type[i * 4+:4]),
				.falu_uop_addmul_rdy_o(falu_uop_rdy[i * 4]),
				.falu_uop_cmp_rdy_o(falu_uop_rdy[(i * 4) + 1]),
				.falu_uop_cvt_rdy_o(falu_uop_rdy[(i * 4) + 2]),
				.falu_uop_tbl_rdy_o(falu_uop_rdy[(i * 4) + 3]),
				.trap_flush_rvv_i(trap_flush_rvv_i),
				.falu_result_vld_o(falu_result_vld[i]),
				.falu_result_o(falu_result[i * 261+:261]),
				.falu_result_rdy_i(falu_result_rdy[i])
			);
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
