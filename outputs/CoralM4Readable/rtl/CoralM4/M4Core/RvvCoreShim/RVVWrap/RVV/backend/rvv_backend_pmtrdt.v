// 原始实现  hdl/verilog/rvv/design/rvv_backend_pmtrdt.sv
// 直接子实例  rvv_backend_pmtrdt_unit ×1
// CoralNPU M4 | rvv_backend_pmtrdt | SV → Verilog
module rvv_backend_pmtrdt (
	clk,
	rst_n,
	pop_ex2rs,
	pmtrdt_uop_rs2ex,
	fifo_almost_empty_rs2ex,
	rd_index_pmt2vrf,
	rd_data_vrf2pmt,
	result_valid_ex2rob,
	result_ex2rob,
	result_ready_rob2ex,
	rob_entry_rob2rt,
	trap_flush_rvv
);
	input wire clk;
	input wire rst_n;
	output wire [0:0] pop_ex2rs;
	input wire [542:0] pmtrdt_uop_rs2ex;
	input wire [0:0] fifo_almost_empty_rs2ex;
	output wire [4:0] rd_index_pmt2vrf;
	input wire [127:0] rd_data_vrf2pmt;
	output wire [0:0] result_valid_ex2rob;
	output wire [260:0] result_ex2rob;
	input wire [0:0] result_ready_rob2ex;
	input wire [3:0] rob_entry_rob2rt;
	input wire trap_flush_rvv;
	wire [0:0] pmtrdt_uop_valid;
	wire [542:0] pmtrdt_uop;
	wire [0:0] pmtrdt_uop_ready;
	wire [0:0] pmtrdt_res_valid;
	wire [260:0] pmtrdt_res;
	wire [0:0] pmtrdt_res_ready;
	genvar _gv_i_50;
	generate
		for (_gv_i_50 = 0; _gv_i_50 < 1; _gv_i_50 = _gv_i_50 + 1) begin : gen_pmtrdt_uop
			localparam i = _gv_i_50;
			assign pmtrdt_uop[i * 543+:543] = pmtrdt_uop_rs2ex[i * 543+:543];
			assign pmtrdt_uop_valid[i] = ~fifo_almost_empty_rs2ex[i];
			assign pop_ex2rs[i] = pmtrdt_uop_valid[i] & pmtrdt_uop_ready[i];
			assign result_valid_ex2rob[i] = pmtrdt_res_valid[i];
			assign result_ex2rob[i * 261+:261] = pmtrdt_res[i * 261+:261];
			assign pmtrdt_res_ready[i] = result_ready_rob2ex[i];
		end
		for (_gv_i_50 = 0; _gv_i_50 < 1; _gv_i_50 = _gv_i_50 + 1) begin : gen_pmtrdt_unit
			localparam i = _gv_i_50;
			rvv_backend_pmtrdt_unit #(
				.GEN_RDT(1'b1),
				.GEN_FRDT(1'b1),
				.GEN_PMT(1'b1)
			) u_pmtrdt_unit0(
				.clk(clk),
				.rst_n(rst_n),
				.pmtrdt_uop_valid(pmtrdt_uop_valid[i]),
				.pmtrdt_uop(pmtrdt_uop[i * 543+:543]),
				.pmtrdt_uop_ready(pmtrdt_uop_ready[i]),
				.pmtrdt_res_valid(pmtrdt_res_valid[i]),
				.pmtrdt_res(pmtrdt_res[i * 261+:261]),
				.pmtrdt_res_ready(pmtrdt_res_ready[i]),
				.rd_index_pmt2vrf(rd_index_pmt2vrf),
				.rd_data_vrf2pmt(rd_data_vrf2pmt),
				.rob_rptr(rob_entry_rob2rt),
				.trap_flush_rvv(trap_flush_rvv)
			);
		end
	endgenerate
endmodule
