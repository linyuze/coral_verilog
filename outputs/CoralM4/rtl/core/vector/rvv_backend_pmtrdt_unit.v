// 原始实现  hdl/verilog/rvv/design/rvv_backend_pmtrdt_unit.sv
// 直接子实例  rvv_backend_pmtrdt_unit_reduction ×1   rvv_backend_freduction ×1   rvv_backend_pmtrdt_unit_permutation ×1   arb_round_robin_88DA4 ×1
// CoralNPU M4 | rvv_backend_pmtrdt_unit | SV → Verilog
module rvv_backend_pmtrdt_unit (
	clk,
	rst_n,
	pmtrdt_uop_valid,
	pmtrdt_uop,
	pmtrdt_uop_ready,
	pmtrdt_res_valid,
	pmtrdt_res,
	pmtrdt_res_ready,
	rd_index_pmt2vrf,
	rd_data_vrf2pmt,
	rob_rptr,
	trap_flush_rvv
);
	reg _sv2v_0;
	parameter GEN_RDT = 1'b0;
	parameter GEN_PMT = 1'b0;
	parameter GEN_FRDT = 1'b0;
	input wire clk;
	input wire rst_n;
	input pmtrdt_uop_valid;
	input wire [542:0] pmtrdt_uop;
	output wire pmtrdt_uop_ready;
	output wire pmtrdt_res_valid;
	output wire [260:0] pmtrdt_res;
	input pmtrdt_res_ready;
	output wire [4:0] rd_index_pmt2vrf;
	input wire [127:0] rd_data_vrf2pmt;
	input wire [3:0] rob_rptr;
	input trap_flush_rvv;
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
	assign rdt_uop = pmtrdt_uop;
	assign pmt_uop = pmtrdt_uop;
	assign pmt_uop_valid = pmtrdt_uop_valid && (pmtrdt_uop[506-:5] == 5'd3);
	assign frdt_uop = pmtrdt_uop;
	localparam OPFVV = 3'b001;
	assign rdt_uop_valid = (pmtrdt_uop_valid && (pmtrdt_uop[506-:5] != 5'd3)) && (pmtrdt_uop[495-:3] != OPFVV);
	assign frdt_uop_valid = (pmtrdt_uop_valid && (pmtrdt_uop[506-:5] != 5'd3)) && (pmtrdt_uop[495-:3] == OPFVV);
	assign pmtrdt_uop_ready = (pmtrdt_uop[506-:5] == 5'd3 ? pmt_uop_ready : (pmtrdt_uop[495-:3] == OPFVV ? frdt_uop_ready : rdt_uop_ready));
	generate
		if (GEN_RDT == 1'b1) begin : genblk1
			rvv_backend_pmtrdt_unit_reduction u_rdt(
				.clk(clk),
				.rst_n(rst_n),
				.rdt_uop_valid(rdt_uop_valid),
				.rdt_uop(rdt_uop),
				.rdt_uop_ready(rdt_uop_ready),
				.rdt_res_valid(rdt_res_valid),
				.rdt_res(rdt_res),
				.rdt_res_ready(rdt_res_ready),
				.trap_flush_rvv(trap_flush_rvv)
			);
		end
		else begin : genblk1
			assign rdt_uop_ready = 1'b0;
			assign rdt_res_valid = 1'b0;
			assign rdt_res = 1'sb0;
		end
		if (GEN_FRDT == 1'b1) begin : genblk2
			rvv_backend_freduction u_frdt(
				.clk(clk),
				.rst_n(rst_n),
				.uop_valid(frdt_uop_valid),
				.uop(frdt_uop),
				.uop_ready(frdt_uop_ready),
				.result_valid(frdt_res_valid),
				.result(frdt_res),
				.result_ready(frdt_res_ready),
				.trap_flush_rvv(trap_flush_rvv)
			);
		end
		else begin : genblk2
			assign frdt_uop_ready = 1'b0;
			assign frdt_res_valid = 1'b0;
			assign frdt_res = 1'sb0;
		end
		if (GEN_PMT == 1'b1) begin : genblk3
			rvv_backend_pmtrdt_unit_permutation u_pmt(
				.clk(clk),
				.rst_n(rst_n),
				.pmt_uop_valid(pmt_uop_valid),
				.pmt_uop(pmt_uop),
				.pmt_uop_ready(pmt_uop_ready),
				.pmt_res_valid(pmt_res_valid),
				.pmt_res(pmt_res),
				.pmt_res_ready(pmt_res_ready),
				.rd_index_pmt2vrf(rd_index_pmt2vrf),
				.rd_data_vrf2pmt(rd_data_vrf2pmt),
				.rob_rptr(rob_rptr),
				.trap_flush_rvv(trap_flush_rvv)
			);
		end
		else begin : genblk3
			assign pmt_uop_ready = 1'b0;
			assign pmt_res_valid = 1'b0;
			assign pmt_res = 1'sb0;
			assign rd_index_pmt2vrf = 1'sb0;
		end
	endgenerate
	assign pmtrdt_req = {frdt_res_valid, pmt_res_valid, rdt_res_valid};
	assign pmtrdt_reqData = {frdt_res, pmt_res, rdt_res};
	arb_round_robin_88DA4 #(.REQ_NUM(3)) arb_pmtrdt(
		.clk(clk),
		.rst_n(rst_n),
		.req(pmtrdt_req),
		.reqData(pmtrdt_reqData),
		.grant(pmtrdt_grant),
		.grantData(pmtrdt_res)
	);
	assign pmtrdt_res_valid = |pmtrdt_req;
	always @(*) begin
		if (_sv2v_0)
			;
		rdt_res_ready = 1'b0;
		pmt_res_ready = 1'b0;
		frdt_res_ready = 1'b0;
		case (1'b1)
			pmtrdt_grant[1]: pmt_res_ready = pmtrdt_res_ready;
			pmtrdt_grant[2]: frdt_res_ready = pmtrdt_res_ready;
			default: rdt_res_ready = pmtrdt_res_ready;
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
