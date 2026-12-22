// 原始实现  hdl/verilog/rvv/design/rvv_backend_arb.sv
// 直接子实例  rvv_backend_arb_slice ×2
// CoralNPU M4 | rvv_backend_arb | SV → Verilog
module rvv_backend_arb (
	clk_i,
	rst_n_i,
	req_i,
	item_i,
	ff_tail_index_i,
	grant_o,
	result_valid_o,
	result_o,
	res_ff_tail_index_o
);
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [10:0] req_i;  // 输入 请求
	input wire [2870:0] item_i;  // 输入 item
	input wire [9:0] ff_tail_index_i;  // 输入 ff tail 索引
	output wire [10:0] grant_o;  // 输出 授权
	output wire [3:0] result_valid_o;  // 输出 有效
	output wire [1043:0] result_o;  // 输出 result
	output wire [19:0] res_ff_tail_index_o;  // 输出 res ff tail 索引
	localparam EVEN_NP_NUM = 4;
	localparam ODD_NP_NUM = 3;
	wire [3:0] req_even_np;
	wire [1043:0] item_even_np;
	assign req_even_np[0] = req_i[2];
	assign item_even_np[0+:261] = item_i[522+:261];
	assign req_even_np[1] = req_i[4];
	assign item_even_np[261+:261] = item_i[1044+:261];
	assign req_even_np[2] = req_i[8];
	assign item_even_np[522+:261] = item_i[2088+:261];
	assign req_even_np[3] = req_i[10];
	assign item_even_np[783+:261] = item_i[2610+:261];
	wire [2:0] req_odd_np;
	wire [782:0] item_odd_np;
	assign req_odd_np[0] = req_i[3];
	assign item_odd_np[0+:261] = item_i[783+:261];
	assign req_odd_np[1] = req_i[5];
	assign item_odd_np[261+:261] = item_i[1305+:261];
	assign req_odd_np[2] = req_i[9];
	assign item_odd_np[522+:261] = item_i[2349+:261];
	wire [3:0] even_np_total_grant;
	rvv_backend_arb_slice #(.NP_NUM(EVEN_NP_NUM)) u_even_slice(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.req_hp0_i(req_i[0]),
		.item_hp0_i(item_i[0+:261]),
		.req_hp1_i(req_i[6]),
		.item_hp1_i(item_i[1566+:261]),
		.req_np_i(req_even_np),
		.item_np_i(item_even_np),
		.grant_hp0_o(grant_o[0]),
		.grant_hp1_o(grant_o[6]),
		.grant_np_o(even_np_total_grant),
		.result_valid0_o(result_valid_o[0]),
		.result0_o(result_o[0+:261]),
		.result_valid1_o(result_valid_o[2]),
		.result1_o(result_o[522+:261])
	);
	wire [2:0] odd_np_total_grant;
	rvv_backend_arb_slice #(.NP_NUM(ODD_NP_NUM)) u_odd_slice(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.req_hp0_i(req_i[1]),
		.item_hp0_i(item_i[261+:261]),
		.req_hp1_i(req_i[7]),
		.item_hp1_i(item_i[1827+:261]),
		.req_np_i(req_odd_np),
		.item_np_i(item_odd_np),
		.grant_hp0_o(grant_o[1]),
		.grant_hp1_o(grant_o[7]),
		.grant_np_o(odd_np_total_grant),
		.result_valid0_o(result_valid_o[1]),
		.result0_o(result_o[261+:261]),
		.result_valid1_o(result_valid_o[3]),
		.result1_o(result_o[783+:261])
	);
	assign grant_o[2] = even_np_total_grant[0];
	assign grant_o[4] = even_np_total_grant[1];
	assign grant_o[8] = even_np_total_grant[2];
	assign grant_o[10] = even_np_total_grant[3];
	assign grant_o[3] = odd_np_total_grant[0];
	assign grant_o[5] = odd_np_total_grant[1];
	assign grant_o[9] = odd_np_total_grant[2];
	assign res_ff_tail_index_o[0+:5] = ff_tail_index_i[0+:5];
	assign res_ff_tail_index_o[5+:5] = ff_tail_index_i[5+:5];
	assign res_ff_tail_index_o[10+:5] = 'b0;
	assign res_ff_tail_index_o[15+:5] = 'b0;
endmodule
