// 原始实现  hdl/verilog/rvv/design/rvv_backend_div.sv
// 直接子实例  rvv_backend_div_unit ×1   rvv_backend_fdiv_unit ×1   arb_round_robin_88DA4 ×1
// CoralNPU M4 | rvv_backend_div | SV → Verilog
module rvv_backend_div (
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
	input wire clk;
	input wire rst_n;
	input wire [0:0] uop_valid;
	input wire [315:0] uop;
	output wire [0:0] pop;
	output wire [0:0] result_valid;
	output wire [260:0] result;
	input wire [0:0] result_ready;
	input wire trap_flush_rvv;
	wire [0:0] x_uop_vld;
	wire [0:0] x_uop_rdy;
	wire [0:0] x_result_vld;
	wire [260:0] x_result;
	wire [0:0] x_result_rdy;
	wire [0:0] fp_uop_vld;
	wire [0:0] fp_uop_rdy;
	wire [0:0] fp_result_vld;
	wire [260:0] fp_result;
	wire [0:0] fp_result_rdy;
	wire [1:0] arb_req;
	wire [1:0] arb_grt;
	genvar _gv_i_43;
	generate
		for (_gv_i_43 = 0; _gv_i_43 < 1; _gv_i_43 = _gv_i_43 + 1) begin : DIV_UNIT
			localparam i = _gv_i_43;
			assign x_uop_vld[i] = uop_valid[i] & uop[(i * 316) + 270];
			rvv_backend_div_unit u_div_unit(
				.clk(clk),
				.rst_n(rst_n),
				.div_uop_valid(x_uop_vld[i]),
				.div_uop(uop[i * 316+:316]),
				.div_uop_ready(x_uop_rdy[i]),
				.result_valid(x_result_vld[i]),
				.result(x_result[i * 261+:261]),
				.result_ready(x_result_rdy[i]),
				.trap_flush_rvv(trap_flush_rvv)
			);
			assign fp_uop_vld[i] = uop_valid[i] & !uop[(i * 316) + 270];
			rvv_backend_fdiv_unit u_fdiv_unit(
				.clk(clk),
				.rst_n(rst_n),
				.fdiv_uop_valid(fp_uop_vld[i]),
				.fdiv_uop(uop[i * 316+:316]),
				.fdiv_uop_ready(fp_uop_rdy[i]),
				.result_valid(fp_result_vld[i]),
				.result(fp_result[i * 261+:261]),
				.result_ready(fp_result_rdy[i]),
				.trap_flush_rvv(trap_flush_rvv)
			);
		end
	endgenerate
	assign pop[0] = (x_uop_vld[0] & x_uop_rdy[0]) || (fp_uop_vld[0] & fp_uop_rdy[0]);
	assign arb_req = {fp_result_vld[0], x_result_vld[0]};
	arb_round_robin_88DA4 #(.REQ_NUM(2)) arb2rob(
		.clk(clk),
		.rst_n(rst_n),
		.req(arb_req),
		.reqData({fp_result[0+:261], x_result[0+:261]}),
		.grant(arb_grt),
		.grantData(result[0+:261])
	);
	assign result_valid[0] = |arb_req;
	assign x_result_rdy[0] = arb_grt[0] & result_ready[0];
	assign fp_result_rdy[0] = arb_grt[1] & result_ready[0];
endmodule
