// 原始实现  hdl/verilog/rvv/design/rvv_backend_falu.sv
// 直接子实例  rvv_backend_falu_unit ×1
// CoralNPU M4 | rvv_backend_falu | SV → Verilog
module rvv_backend_falu (
	clk,
	rst_n,
	pop,
	uop_valid,
	uop,
	result_valid,
	result,
	result_ready,
	trap_flush_rvv
);
	reg _sv2v_0;
	input wire clk;
	input wire rst_n;
	output reg [1:0] pop;
	input wire [1:0] uop_valid;
	input wire [1067:0] uop;
	output wire [1:0] result_valid;
	output wire [521:0] result;
	input wire [1:0] result_ready;
	input wire trap_flush_rvv;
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
	assign uop_addmul[0] = uop[488-:5] == 5'd8;
	assign uop_cmp[0] = (uop[488-:5] == 5'd11) || ((uop[488-:5] == 5'd12) & falu_uop_rdy[1]);
	assign uop_cvt[0] = uop[488-:5] == 5'd9;
	assign uop_tbl[0] = uop[488-:5] == 5'd14;
	assign uop_type[0+:4] = {uop_tbl[0], uop_cvt[0], uop_cmp[0], uop_addmul[0]};
	generate
		for (_gv_i_58 = 1; _gv_i_58 < 2; _gv_i_58 = _gv_i_58 + 1) begin : genblk1
			localparam i = _gv_i_58;
			assign uop_addmul[i] = uop[(i * 534) + 488-:5] == 5'd8;
			assign uop_cmp[i] = uop[(i * 534) + 488-:5] == 5'd11;
			assign uop_cvt[i] = uop[(i * 534) + 488-:5] == 5'd9;
			assign uop_tbl[i] = uop[(i * 534) + 488-:5] == 5'd14;
			assign uop_type[i * 4+:4] = {uop_tbl[i], uop_cvt[i], uop_cmp[i], uop_addmul[i]};
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		falu_uop = 1'sb0;
		falu_uop_vld = 1'sb0;
		falu_uop_type = 1'sb0;
		pop = 1'sb0;
		if (|(uop_type[0+:4] & falu_uop_rdy[0+:4])) begin
			falu_uop[0+:534] = uop[0+:534];
			falu_uop_vld[0] = uop_valid[0];
			falu_uop_type[0+:4] = uop_type[0+:4];
			pop[0] = uop_valid[0];
			if (|(uop_type[4+:4] & falu_uop_rdy[4+:4])) begin
				falu_uop[534+:534] = uop[534+:534];
				falu_uop_vld[1] = uop_valid[1];
				falu_uop_type[4+:4] = uop_type[4+:4];
				pop[1] = uop_valid[1];
			end
		end
		else if (|(uop_type[0+:4] & falu_uop_rdy[4+:4])) begin
			falu_uop[534+:534] = uop[0+:534];
			falu_uop_vld[1] = uop_valid[0];
			falu_uop_type[4+:4] = uop_type[0+:4];
			pop[0] = uop_valid[0];
			if (|(uop_type[4+:4] & falu_uop_rdy[0+:4])) begin
				falu_uop[0+:534] = uop[534+:534];
				falu_uop_vld[0] = uop_valid[1];
				falu_uop_type[0+:4] = uop_type[4+:4];
				pop[1] = uop_valid[1];
			end
		end
	end
	assign result_valid = falu_result_vld;
	assign result = falu_result;
	assign falu_result_rdy = result_ready;
	generate
		for (_gv_i_58 = 0; _gv_i_58 < 2; _gv_i_58 = _gv_i_58 + 1) begin : uop_unit
			localparam i = _gv_i_58;
			rvv_backend_falu_unit falu_uop_unit(
				.clk(clk),
				.rst_n(rst_n),
				.falu_uop_vld(falu_uop_vld[i]),
				.falu_uop(falu_uop[i * 534+:534]),
				.falu_type(falu_uop_type[i * 4+:4]),
				.falu_uop_addmul_rdy(falu_uop_rdy[i * 4]),
				.falu_uop_cmp_rdy(falu_uop_rdy[(i * 4) + 1]),
				.falu_uop_cvt_rdy(falu_uop_rdy[(i * 4) + 2]),
				.falu_uop_tbl_rdy(falu_uop_rdy[(i * 4) + 3]),
				.trap_flush_rvv(trap_flush_rvv),
				.falu_result_vld(falu_result_vld[i]),
				.falu_result(falu_result[i * 261+:261]),
				.falu_result_rdy(falu_result_rdy[i])
			);
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
