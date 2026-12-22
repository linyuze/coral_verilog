// 原始实现  hdl/verilog/rvv/common/arb_round_robin.sv
// 直接子实例  edff_24540_C29FE ×1
// CoralNPU M4 | arb_round_robin_88DA4 | SV → Verilog
module arb_round_robin_88DA4 (
	grant_o,
	grantData_o,
	req_i,
	reqData_i,
	clk_i,
	rst_n_i
);
	reg _sv2v_0;
	parameter REQ_NUM = 2;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [REQ_NUM - 1:0] req_i;  // 输入 请求
	input wire [(REQ_NUM * 261) - 1:0] reqData_i;  // 输入 reqData
	output wire [REQ_NUM - 1:0] grant_o;  // 输出 授权
	output reg [260:0] grantData_o;  // 输出 grantData
	wire [REQ_NUM - 1:0] prio;
	wire [REQ_NUM - 1:0] prio_new;
	wire prio_en;
	wire [(2 * REQ_NUM) - 1:0] grant_tmp;
	function automatic [(2 * REQ_NUM) - 1:0] sv2v_cast_55A39;
		input reg [(2 * REQ_NUM) - 1:0] inp;  // 输入 inp
		sv2v_cast_55A39 = inp;
	endfunction
	assign grant_tmp = {req_i, req_i} & ~({req_i, req_i} - sv2v_cast_55A39(prio));
	assign grant_o = grant_tmp[(2 * REQ_NUM) - 1:REQ_NUM] | grant_tmp[REQ_NUM - 1:0];
	always @(*) begin
		if (_sv2v_0)
			;
		grantData_o = 'b0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < REQ_NUM; i = i + 1)
				if (grant_o[i])
					grantData_o = reqData_i[i * 261+:261];
		end
	end
	assign prio_en = |req_i;
	assign prio_new = {grant_o[REQ_NUM - 2:0], grant_o[REQ_NUM - 1]};
	function automatic [REQ_NUM - 1:0] sv2v_cast_A314D;
		input reg [REQ_NUM - 1:0] inp;  // 输入 inp
		sv2v_cast_A314D = inp;
	endfunction
	edff_24540_C29FE #(
		.T_REQ_NUM(REQ_NUM),
		.INIT(sv2v_cast_A314D('b1))
	) priority_reg(
		.q_o(prio),
		.e_i(prio_en),
		.d_i(prio_new),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	initial _sv2v_0 = 0;
endmodule
