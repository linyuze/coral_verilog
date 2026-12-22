// 原始实现  hdl/verilog/rvv/common/arb_round_robin.sv
// 直接子实例  edff_24540_C29FE ×1
// CoralNPU M4 | arb_round_robin_88DA4 | SV → Verilog
module arb_round_robin_88DA4 (
	grant,
	grantData,
	req,
	reqData,
	clk,
	rst_n
);
	reg _sv2v_0;
	parameter REQ_NUM = 2;
	input wire clk;
	input wire rst_n;
	input wire [REQ_NUM - 1:0] req;
	input wire [(REQ_NUM * 261) - 1:0] reqData;
	output wire [REQ_NUM - 1:0] grant;
	output reg [260:0] grantData;
	wire [REQ_NUM - 1:0] prio;
	wire [REQ_NUM - 1:0] prio_new;
	wire prio_en;
	wire [(2 * REQ_NUM) - 1:0] grant_tmp;
	function automatic [(2 * REQ_NUM) - 1:0] sv2v_cast_55A39;
		input reg [(2 * REQ_NUM) - 1:0] inp;
		sv2v_cast_55A39 = inp;
	endfunction
	assign grant_tmp = {req, req} & ~({req, req} - sv2v_cast_55A39(prio));
	assign grant = grant_tmp[(2 * REQ_NUM) - 1:REQ_NUM] | grant_tmp[REQ_NUM - 1:0];
	always @(*) begin
		if (_sv2v_0)
			;
		grantData = 'b0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < REQ_NUM; i = i + 1)
				if (grant[i])
					grantData = reqData[i * 261+:261];
		end
	end
	assign prio_en = |req;
	assign prio_new = {grant[REQ_NUM - 2:0], grant[REQ_NUM - 1]};
	function automatic [REQ_NUM - 1:0] sv2v_cast_A314D;
		input reg [REQ_NUM - 1:0] inp;
		sv2v_cast_A314D = inp;
	endfunction
	edff_24540_C29FE #(
		.T_REQ_NUM(REQ_NUM),
		.INIT(sv2v_cast_A314D('b1))
	) priority_reg(
		.q(prio),
		.e(prio_en),
		.d(prio_new),
		.clk(clk),
		.rst_n(rst_n)
	);
	initial _sv2v_0 = 0;
endmodule
