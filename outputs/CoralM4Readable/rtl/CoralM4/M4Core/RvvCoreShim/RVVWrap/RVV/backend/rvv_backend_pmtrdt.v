// 原始实现  hdl/verilog/rvv/design/rvv_backend_pmtrdt.sv
// 直接子实例  rvv_backend_pmtrdt_unit ×1
// CoralNPU M4 | rvv_backend_pmtrdt | SV → Verilog
module rvv_backend_pmtrdt (
	clk_i,
	rst_n_i,
	pop_ex2rs_o,
	pmtrdt_uop_rs2ex_i,
	fifo_almost_empty_rs2ex_i,
	rd_index_pmt2vrf_o,
	rd_data_vrf2pmt_i,
	result_valid_ex2rob_o,
	result_ex2rob_o,
	result_ready_rob2ex_i,
	rob_entry_rob2rt_i,
	trap_flush_rvv_i
);
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	output wire [0:0] pop_ex2rs_o;  // 输出 pop ex rs
	input wire [542:0] pmtrdt_uop_rs2ex_i;  // 输入 uop rs ex
	input wire [0:0] fifo_almost_empty_rs2ex_i;  // 输入 队列 空 rs ex
	output wire [4:0] rd_index_pmt2vrf_o;  // 输出 读 索引 pmt vrf
	input wire [127:0] rd_data_vrf2pmt_i;  // 输入 读 数据 vrf pmt
	output wire [0:0] result_valid_ex2rob_o;  // 输出 有效 ex rob
	output wire [260:0] result_ex2rob_o;  // 输出 ex rob
	input wire [0:0] result_ready_rob2ex_i;  // 输入 就绪 rob ex
	input wire [3:0] rob_entry_rob2rt_i;  // 输入 rob 表项 rob rt
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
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
			assign pmtrdt_uop[i * 543+:543] = pmtrdt_uop_rs2ex_i[i * 543+:543];
			assign pmtrdt_uop_valid[i] = ~fifo_almost_empty_rs2ex_i[i];
			assign pop_ex2rs_o[i] = pmtrdt_uop_valid[i] & pmtrdt_uop_ready[i];
			assign result_valid_ex2rob_o[i] = pmtrdt_res_valid[i];
			assign result_ex2rob_o[i * 261+:261] = pmtrdt_res[i * 261+:261];
			assign pmtrdt_res_ready[i] = result_ready_rob2ex_i[i];
		end
		for (_gv_i_50 = 0; _gv_i_50 < 1; _gv_i_50 = _gv_i_50 + 1) begin : gen_pmtrdt_unit
			localparam i = _gv_i_50;
			rvv_backend_pmtrdt_unit #(
				.GEN_RDT(1'b1),
				.GEN_FRDT(1'b1),
				.GEN_PMT(1'b1)
			) u_pmtrdt_unit0(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.pmtrdt_uop_valid_i(pmtrdt_uop_valid[i]),
				.pmtrdt_uop_i(pmtrdt_uop[i * 543+:543]),
				.pmtrdt_uop_ready_o(pmtrdt_uop_ready[i]),
				.pmtrdt_res_valid_o(pmtrdt_res_valid[i]),
				.pmtrdt_res_o(pmtrdt_res[i * 261+:261]),
				.pmtrdt_res_ready_i(pmtrdt_res_ready[i]),
				.rd_index_pmt2vrf_o(rd_index_pmt2vrf_o),
				.rd_data_vrf2pmt_i(rd_data_vrf2pmt_i),
				.rob_rptr_i(rob_entry_rob2rt_i),
				.trap_flush_rvv_i(trap_flush_rvv_i)
			);
		end
	endgenerate
endmodule
