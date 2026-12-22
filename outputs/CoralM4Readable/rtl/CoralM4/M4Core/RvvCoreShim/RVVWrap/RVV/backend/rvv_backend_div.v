// 原始实现  hdl/verilog/rvv/design/rvv_backend_div.sv
// 直接子实例  rvv_backend_div_unit ×1   rvv_backend_fdiv_unit ×1   arb_round_robin_88DA4 ×1
// CoralNPU M4 | rvv_backend_div | SV → Verilog
module rvv_backend_div (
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
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [0:0] uop_valid_i;  // 输入 uop 有效
	input wire [315:0] uop_i;  // 输入 uop
	output wire [0:0] pop_o;  // 输出 pop
	output wire [0:0] result_valid_o;  // 输出 有效
	output wire [260:0] result_o;  // 输出 result
	input wire [0:0] result_ready_i;  // 输入 就绪
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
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
			assign x_uop_vld[i] = uop_valid_i[i] & uop_i[(i * 316) + 270];
			rvv_backend_div_unit u_div_unit(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.div_uop_valid_i(x_uop_vld[i]),
				.div_uop_i(uop_i[i * 316+:316]),
				.div_uop_ready_o(x_uop_rdy[i]),
				.result_valid_o(x_result_vld[i]),
				.result_o(x_result[i * 261+:261]),
				.result_ready_i(x_result_rdy[i]),
				.trap_flush_rvv_i(trap_flush_rvv_i)
			);
			assign fp_uop_vld[i] = uop_valid_i[i] & !uop_i[(i * 316) + 270];
			rvv_backend_fdiv_unit u_fdiv_unit(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.fdiv_uop_valid_i(fp_uop_vld[i]),
				.fdiv_uop_i(uop_i[i * 316+:316]),
				.fdiv_uop_ready_o(fp_uop_rdy[i]),
				.result_valid_o(fp_result_vld[i]),
				.result_o(fp_result[i * 261+:261]),
				.result_ready_i(fp_result_rdy[i]),
				.trap_flush_rvv_i(trap_flush_rvv_i)
			);
		end
	endgenerate
	assign pop_o[0] = (x_uop_vld[0] & x_uop_rdy[0]) || (fp_uop_vld[0] & fp_uop_rdy[0]);
	assign arb_req = {fp_result_vld[0], x_result_vld[0]};
	arb_round_robin_88DA4 #(.REQ_NUM(2)) arb2rob(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.req_i(arb_req),
		.reqData_i({fp_result[0+:261], x_result[0+:261]}),
		.grant_o(arb_grt),
		.grantData_o(result_o[0+:261])
	);
	assign result_valid_o[0] = |arb_req;
	assign x_result_rdy[0] = arb_grt[0] & result_ready_i[0];
	assign fp_result_rdy[0] = arb_grt[1] & result_ready_i[0];
endmodule
