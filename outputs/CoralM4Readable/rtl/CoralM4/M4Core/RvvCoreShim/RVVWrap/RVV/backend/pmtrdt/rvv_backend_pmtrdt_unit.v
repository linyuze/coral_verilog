// 原始实现  hdl/verilog/rvv/design/rvv_backend_pmtrdt_unit.sv
// 直接子实例  rvv_backend_pmtrdt_unit_reduction ×1   rvv_backend_freduction ×1   rvv_backend_pmtrdt_unit_permutation ×1   arb_round_robin_88DA4 ×1
// CoralNPU M4 | rvv_backend_pmtrdt_unit | SV → Verilog
module rvv_backend_pmtrdt_unit (
	clk_i,
	rst_n_i,
	pmtrdt_uop_valid_i,
	pmtrdt_uop_i,
	pmtrdt_uop_ready_o,
	pmtrdt_res_valid_o,
	pmtrdt_res_o,
	pmtrdt_res_ready_i,
	rd_index_pmt2vrf_o,
	rd_data_vrf2pmt_i,
	rob_rptr_i,
	trap_flush_rvv_i
);
	reg _sv2v_0;
	parameter GEN_RDT = 1'b0;
	parameter GEN_PMT = 1'b0;
	parameter GEN_FRDT = 1'b0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input pmtrdt_uop_valid_i;  // 输入 uop 有效
	input wire [542:0] pmtrdt_uop_i;  // 输入 uop
	output wire pmtrdt_uop_ready_o;  // 输出 uop 就绪
	output wire pmtrdt_res_valid_o;  // 输出 res 有效
	output wire [260:0] pmtrdt_res_o;  // 输出 res
	input pmtrdt_res_ready_i;  // 输入 res 就绪
	output wire [4:0] rd_index_pmt2vrf_o;  // 输出 读 索引 pmt vrf
	input wire [127:0] rd_data_vrf2pmt_i;  // 输入 读 数据 vrf pmt
	input wire [3:0] rob_rptr_i;  // 输入 rob rptr
	input trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	wire rdt_uop_valid;
	wire [542:0] rdt_uop;
	wire rdt_uop_ready;
	wire rdt_res_valid;
	wire [260:0] rdt_res;
	reg rdt_res_ready;
	wire pmt_uop_valid;
	wire [542:0] pmt_uop;
	wire pmt_uop_ready;
	wire pmt_res_valid;
	wire [260:0] pmt_res;
	reg pmt_res_ready;
	wire frdt_uop_valid;
	wire [542:0] frdt_uop;
	wire frdt_uop_ready;
	wire frdt_res_valid;
	wire [260:0] frdt_res;
	reg frdt_res_ready;
	wire [2:0] pmtrdt_req;
	wire [782:0] pmtrdt_reqData;
	wire [2:0] pmtrdt_grant;
	genvar _gv_i_49;
	assign rdt_uop = pmtrdt_uop_i;
	assign pmt_uop = pmtrdt_uop_i;
	assign pmt_uop_valid = pmtrdt_uop_valid_i && (pmtrdt_uop_i[506-:5] == 5'd3);
	assign frdt_uop = pmtrdt_uop_i;
	localparam OPFVV = 3'b001;
	assign rdt_uop_valid = (pmtrdt_uop_valid_i && (pmtrdt_uop_i[506-:5] != 5'd3)) && (pmtrdt_uop_i[495-:3] != OPFVV);
	assign frdt_uop_valid = (pmtrdt_uop_valid_i && (pmtrdt_uop_i[506-:5] != 5'd3)) && (pmtrdt_uop_i[495-:3] == OPFVV);
	assign pmtrdt_uop_ready_o = (pmtrdt_uop_i[506-:5] == 5'd3 ? pmt_uop_ready : (pmtrdt_uop_i[495-:3] == OPFVV ? frdt_uop_ready : rdt_uop_ready));
	generate
		if (GEN_RDT == 1'b1) begin : genblk1
			rvv_backend_pmtrdt_unit_reduction u_rdt(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.rdt_uop_valid_i(rdt_uop_valid),
				.rdt_uop_i(rdt_uop),
				.rdt_uop_ready_o(rdt_uop_ready),
				.rdt_res_valid_o(rdt_res_valid),
				.rdt_res_o(rdt_res),
				.rdt_res_ready_i(rdt_res_ready),
				.trap_flush_rvv_i(trap_flush_rvv_i)
			);
		end
		else begin : genblk1
			assign rdt_uop_ready = 1'b0;
			assign rdt_res_valid = 1'b0;
			assign rdt_res = 1'sb0;
		end
		if (GEN_FRDT == 1'b1) begin : genblk2
			rvv_backend_freduction u_frdt(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.uop_valid_i(frdt_uop_valid),
				.uop_i(frdt_uop),
				.uop_ready_o(frdt_uop_ready),
				.result_valid_o(frdt_res_valid),
				.result_o(frdt_res),
				.result_ready_i(frdt_res_ready),
				.trap_flush_rvv_i(trap_flush_rvv_i)
			);
		end
		else begin : genblk2
			assign frdt_uop_ready = 1'b0;
			assign frdt_res_valid = 1'b0;
			assign frdt_res = 1'sb0;
		end
		if (GEN_PMT == 1'b1) begin : genblk3
			rvv_backend_pmtrdt_unit_permutation u_pmt(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.pmt_uop_valid_i(pmt_uop_valid),
				.pmt_uop_i(pmt_uop),
				.pmt_uop_ready_o(pmt_uop_ready),
				.pmt_res_valid_o(pmt_res_valid),
				.pmt_res_o(pmt_res),
				.pmt_res_ready_i(pmt_res_ready),
				.rd_index_pmt2vrf_o(rd_index_pmt2vrf_o),
				.rd_data_vrf2pmt_i(rd_data_vrf2pmt_i),
				.rob_rptr_i(rob_rptr_i),
				.trap_flush_rvv_i(trap_flush_rvv_i)
			);
		end
		else begin : genblk3
			assign pmt_uop_ready = 1'b0;
			assign pmt_res_valid = 1'b0;
			assign pmt_res = 1'sb0;
			assign rd_index_pmt2vrf_o = 1'sb0;
		end
	endgenerate
	assign pmtrdt_req = {frdt_res_valid, pmt_res_valid, rdt_res_valid};
	assign pmtrdt_reqData = {frdt_res, pmt_res, rdt_res};
	arb_round_robin_88DA4 #(.REQ_NUM(3)) arb_pmtrdt(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.req_i(pmtrdt_req),
		.reqData_i(pmtrdt_reqData),
		.grant_o(pmtrdt_grant),
		.grantData_o(pmtrdt_res_o)
	);
	assign pmtrdt_res_valid_o = |pmtrdt_req;
	always @(*) begin
		if (_sv2v_0)
			;
		rdt_res_ready = 1'b0;
		pmt_res_ready = 1'b0;
		frdt_res_ready = 1'b0;
		case (1'b1)
			pmtrdt_grant[1]: pmt_res_ready = pmtrdt_res_ready_i;
			pmtrdt_grant[2]: frdt_res_ready = pmtrdt_res_ready_i;
			default: rdt_res_ready = pmtrdt_res_ready_i;
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
