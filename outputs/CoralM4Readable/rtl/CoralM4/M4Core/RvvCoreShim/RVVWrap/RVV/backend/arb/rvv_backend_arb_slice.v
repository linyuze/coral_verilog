// 原始实现  hdl/verilog/rvv/design/rvv_backend_arb.sv
// CoralNPU M4 | rvv_backend_arb_slice | SV → Verilog
module rvv_backend_arb_slice (
	clk_i,
	rst_n_i,
	req_hp0_i,
	item_hp0_i,
	req_hp1_i,
	item_hp1_i,
	req_np_i,
	item_np_i,
	grant_hp0_o,
	grant_hp1_o,
	grant_np_o,
	result_valid0_o,
	result0_o,
	result_valid1_o,
	result1_o
);
	reg _sv2v_0;
	parameter signed [31:0] NP_NUM = 2;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire req_hp0_i;  // 输入 请求 hp
	input wire [260:0] item_hp0_i;  // 输入 item hp
	input wire req_hp1_i;  // 输入 请求 hp
	input wire [260:0] item_hp1_i;  // 输入 item hp
	input wire [NP_NUM - 1:0] req_np_i;  // 输入 请求 np
	input wire [(NP_NUM * 261) - 1:0] item_np_i;  // 输入 item np
	output wire grant_hp0_o;  // 输出 授权 hp
	output wire grant_hp1_o;  // 输出 授权 hp
	output wire [NP_NUM - 1:0] grant_np_o;  // 输出 授权 np
	output wire result_valid0_o;  // 输出 有效
	output wire [260:0] result0_o;  // 输出 result0
	output wire result_valid1_o;  // 输出 有效
	output wire [260:0] result1_o;  // 输出 result1
	wire port0_avail;
	wire port1_avail;
	assign port0_avail = !req_hp0_i;
	assign port1_avail = !req_hp1_i;
	reg [NP_NUM - 1:0] ptr_reg;
	wire [NP_NUM - 1:0] next_ptr;
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			ptr_reg <= {{NP_NUM - 1 {1'b0}}, 1'b1};
		else
			ptr_reg <= next_ptr;
	wire [(2 * NP_NUM) - 1:0] double_req;
	wire [(2 * NP_NUM) - 1:0] double_ptr;
	wire [(2 * NP_NUM) - 1:0] double_sub;
	wire [(2 * NP_NUM) - 1:0] double_g0;
	wire [NP_NUM - 1:0] grant0_onehot;
	assign double_req = {req_np_i, req_np_i};
	assign double_ptr = {{NP_NUM {1'b0}}, ptr_reg};
	assign double_sub = double_req - double_ptr;
	assign double_g0 = double_req & ~double_sub;
	assign grant0_onehot = (port0_avail || port1_avail ? double_g0[NP_NUM - 1:0] | double_g0[(2 * NP_NUM) - 1:NP_NUM] : {NP_NUM {1'sb0}});
	wire [NP_NUM - 1:0] req_remain;
	wire [(2 * NP_NUM) - 1:0] double_req_remain;
	wire [(2 * NP_NUM) - 1:0] double_ptr1;
	wire [(2 * NP_NUM) - 1:0] double_sub1;
	wire [(2 * NP_NUM) - 1:0] double_g1;
	wire [NP_NUM - 1:0] grant1_onehot;
	assign req_remain = req_np_i & ~grant0_onehot;
	assign double_req_remain = {req_remain, req_remain};
	assign double_ptr1 = {{NP_NUM {1'b0}}, grant0_onehot};
	assign double_sub1 = double_req_remain - double_ptr1;
	assign double_g1 = double_req_remain & ~double_sub1;
	assign grant1_onehot = (port0_avail && port1_avail ? double_g1[NP_NUM - 1:0] | double_g1[(2 * NP_NUM) - 1:NP_NUM] : {NP_NUM {1'sb0}});
	wire [NP_NUM - 1:0] last_grant;
	assign last_grant = (|grant1_onehot ? grant1_onehot : (|grant0_onehot ? grant0_onehot : ptr_reg));
	assign next_ptr = (|grant_np_o ? {last_grant[NP_NUM - 2:0], last_grant[NP_NUM - 1]} : ptr_reg);
	assign grant_hp0_o = req_hp0_i;
	assign grant_hp1_o = req_hp1_i;
	assign grant_np_o = grant0_onehot | grant1_onehot;
	wire np_grant0_vld;
	assign np_grant0_vld = |grant0_onehot;
	reg [260:0] np_item0;
	always @(*) begin
		if (_sv2v_0)
			;
		np_item0 = 1'sb0;
		begin : sv2v_autoblock_1
			reg signed [31:0] j;
			for (j = 0; j < NP_NUM; j = j + 1)
				if (grant0_onehot[j])
					np_item0 = item_np_i[j * 261+:261];
		end
	end
	assign result_valid0_o = req_hp0_i || (port0_avail && np_grant0_vld);
	assign result0_o = (req_hp0_i ? item_hp0_i : np_item0);
	wire np_grant1_vld;
	assign np_grant1_vld = |grant1_onehot;
	reg [260:0] np_item1;
	always @(*) begin
		if (_sv2v_0)
			;
		np_item1 = 1'sb0;
		begin : sv2v_autoblock_2
			reg signed [31:0] j;
			for (j = 0; j < NP_NUM; j = j + 1)
				if (grant1_onehot[j])
					np_item1 = item_np_i[j * 261+:261];
		end
	end
	assign result_valid1_o = req_hp1_i || (port1_avail && (port0_avail ? np_grant1_vld : np_grant0_vld));
	assign result1_o = (req_hp1_i ? item_hp1_i : (port0_avail ? np_item1 : np_item0));
	initial _sv2v_0 = 0;
endmodule
