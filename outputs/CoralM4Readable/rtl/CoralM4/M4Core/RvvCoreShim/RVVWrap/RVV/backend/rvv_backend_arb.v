// 原始实现  hdl/verilog/rvv/design/rvv_backend_arb.sv
// 直接子实例  rvv_backend_arb_slice ×2
// CoralNPU M4 | rvv_backend_arb | SV → Verilog
module rvv_backend_arb (
	clk,
	rst_n,
	req,
	item,
	ff_tail_index,
	grant,
	result_valid,
	result,
	res_ff_tail_index
);
	input wire clk;
	input wire rst_n;
	input wire [10:0] req;
	input wire [2870:0] item;
	input wire [9:0] ff_tail_index;
	output wire [10:0] grant;
	output wire [3:0] result_valid;
	output wire [1043:0] result;
	output wire [19:0] res_ff_tail_index;
	localparam EVEN_NP_NUM = 4;
	localparam ODD_NP_NUM = 3;
	wire [3:0] req_even_np;
	wire [1043:0] item_even_np;
	assign req_even_np[0] = req[2];
	assign item_even_np[0+:261] = item[522+:261];
	assign req_even_np[1] = req[4];
	assign item_even_np[261+:261] = item[1044+:261];
	assign req_even_np[2] = req[8];
	assign item_even_np[522+:261] = item[2088+:261];
	assign req_even_np[3] = req[10];
	assign item_even_np[783+:261] = item[2610+:261];
	wire [2:0] req_odd_np;
	wire [782:0] item_odd_np;
	assign req_odd_np[0] = req[3];
	assign item_odd_np[0+:261] = item[783+:261];
	assign req_odd_np[1] = req[5];
	assign item_odd_np[261+:261] = item[1305+:261];
	assign req_odd_np[2] = req[9];
	assign item_odd_np[522+:261] = item[2349+:261];
	wire [3:0] even_np_total_grant;
	rvv_backend_arb_slice #(.NP_NUM(EVEN_NP_NUM)) u_even_slice(
		.clk(clk),
		.rst_n(rst_n),
		.req_hp0(req[0]),
		.item_hp0(item[0+:261]),
		.req_hp1(req[6]),
		.item_hp1(item[1566+:261]),
		.req_np(req_even_np),
		.item_np(item_even_np),
		.grant_hp0(grant[0]),
		.grant_hp1(grant[6]),
		.grant_np(even_np_total_grant),
		.result_valid0(result_valid[0]),
		.result0(result[0+:261]),
		.result_valid1(result_valid[2]),
		.result1(result[522+:261])
	);
	wire [2:0] odd_np_total_grant;
	rvv_backend_arb_slice #(.NP_NUM(ODD_NP_NUM)) u_odd_slice(
		.clk(clk),
		.rst_n(rst_n),
		.req_hp0(req[1]),
		.item_hp0(item[261+:261]),
		.req_hp1(req[7]),
		.item_hp1(item[1827+:261]),
		.req_np(req_odd_np),
		.item_np(item_odd_np),
		.grant_hp0(grant[1]),
		.grant_hp1(grant[7]),
		.grant_np(odd_np_total_grant),
		.result_valid0(result_valid[1]),
		.result0(result[261+:261]),
		.result_valid1(result_valid[3]),
		.result1(result[783+:261])
	);
	assign grant[2] = even_np_total_grant[0];
	assign grant[4] = even_np_total_grant[1];
	assign grant[8] = even_np_total_grant[2];
	assign grant[10] = even_np_total_grant[3];
	assign grant[3] = odd_np_total_grant[0];
	assign grant[5] = odd_np_total_grant[1];
	assign grant[9] = odd_np_total_grant[2];
	assign res_ff_tail_index[0+:5] = ff_tail_index[0+:5];
	assign res_ff_tail_index[5+:5] = ff_tail_index[5+:5];
	assign res_ff_tail_index[10+:5] = 'b0;
	assign res_ff_tail_index[15+:5] = 'b0;
endmodule
