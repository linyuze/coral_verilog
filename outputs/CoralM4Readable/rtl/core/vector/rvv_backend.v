// decode → decode_de2 → dispatch → 并行执行单元 → 写回仲裁 → ROB → retire。矩阵指令沿 vme 实例进入 zvt。
// 原始实现  hdl/verilog/rvv/design/rvv_backend.sv
// 直接子实例  27 个，按下方实例名查找
// CoralNPU M4 | rvv_backend | SV → Verilog
module rvv_backend (
	clk,
	rst_n,
	insts_valid_rvs2cq,
	insts_rvs2cq,
	insts_ready_cq2rvs,
	remaining_count_cq2rvs,
	uop_lsu_valid_rvv2lsu,
	uop_lsu_rvv2lsu,
	uop_lsu_ready_lsu2rvv,
	uop_lsu_valid_lsu2rvv,
	uop_lsu_lsu2rvv,
	uop_lsu_ready_rvv2lsu,
	uop_vme2lsu_vld,
	uop_vme2lsu,
	uop_vme2lsu_rdy,
	uop_lsu2vme_vld,
	uop_lsu2vme,
	uop_lsu2vme_rdy,
	vme_lsuflush_vld,
	vme_lsuflush_rdy,
	vmeRtVld,
	vmeRt,
	vmeRtRdy,
	rt_xrf_valid_rvv2rvs,
	rt_rvs_rvv2rvs,
	rt_rvs_ready_rvs2rvv,
	async_frd_valid,
	async_frd_pc,
	async_frd_rob_tag,
	async_frd_addr,
	async_frd_data,
	async_frd_ready,
	wr_vxsat_valid,
	wr_vxsat,
	wr_vxsat_ready,
	rt2fcsr_write_valid,
	rt2fcsr_write_data,
	fcsr2rt_write_ready,
	trap_valid_rvs2rvv,
	trap_ready_rvv2rvs,
	vcsr_valid,
	vector_csr,
	vcsr_ready,
	rd_valid_rob2rt_o,
	rd_rob2rt_o,
	rvv_idle
);
	input wire clk;
	input wire rst_n;
	input wire [3:0] insts_valid_rvs2cq;
	input wire [591:0] insts_rvs2cq;
	output wire [3:0] insts_ready_cq2rvs;
	output wire [3:0] remaining_count_cq2rvs;
	output wire [1:0] uop_lsu_valid_rvv2lsu;
	output wire [633:0] uop_lsu_rvv2lsu;
	input wire [1:0] uop_lsu_ready_lsu2rvv;
	input wire [1:0] uop_lsu_valid_lsu2rvv;
	input wire [353:0] uop_lsu_lsu2rvv;
	output wire [1:0] uop_lsu_ready_rvv2lsu;
	output wire uop_vme2lsu_vld;
	output wire [162:0] uop_vme2lsu;
	input wire uop_vme2lsu_rdy;
	input wire uop_lsu2vme_vld;
	input wire [162:0] uop_lsu2vme;
	output wire uop_lsu2vme_rdy;
	input wire vme_lsuflush_vld;
	output wire vme_lsuflush_rdy;
	output wire vmeRtVld;
	output wire [8241:0] vmeRt;
	input wire vmeRtRdy;
	output wire [3:0] rt_xrf_valid_rvv2rvs;
	output wire [291:0] rt_rvs_rvv2rvs;
	input wire [3:0] rt_rvs_ready_rvs2rvv;
	output wire [3:0] async_frd_valid;
	output wire [127:0] async_frd_pc;
	output wire [15:0] async_frd_rob_tag;
	output wire [19:0] async_frd_addr;
	output wire [127:0] async_frd_data;
	input wire [3:0] async_frd_ready;
	output wire wr_vxsat_valid;
	output wire [0:0] wr_vxsat;
	input wire wr_vxsat_ready;
	output wire rt2fcsr_write_valid;
	output wire [4:0] rt2fcsr_write_data;
	input wire fcsr2rt_write_ready;
	input wire trap_valid_rvs2rvv;
	output wire trap_ready_rvv2rvs;
	output wire vcsr_valid;
	output wire [52:0] vector_csr;
	input wire vcsr_ready;
	output wire [(4 + 3'd2) - 1:0] rd_valid_rob2rt_o;
	output wire [((4 + 3'd2) * 356) - 1:0] rd_rob2rt_o;
	output wire rvv_idle;
	wire [3:0] insts_ready;
	wire [3:0] used_count_cq;
	wire [3'd2 - 1:0] inst_valid_cq2de;
	wire [(3'd2 * 148) - 1:0] inst_cq2de;
	wire fifo_empty_cq2de;
	wire [3'd2 - 1:0] fifo_almost_empty_cq2de;
	wire [3'd2 - 1:0] pop_de2cq;
	wire [3'd2 - 1:0] lcmd_valid_de2lcq;
	wire [(3'd2 * 199) - 1:0] lcmd_de2lcq;
	wire [3'd2 - 1:0] de2rt_valid;
	wire [(3'd2 * 356) - 1:0] de2rt_data;
	wire [3'd2 - 1:0] lcmd_valid_lcq2de;
	wire [(3'd2 * 199) - 1:0] lcmd_lcq2de;
	wire fifo_empty_lcq2de;
	wire [3'd2 - 1:0] fifo_almost_empty_lcq2de;
	wire [3'd2 - 1:0] fifo_almost_full_lcq2de;
	wire [3'd2 - 1:0] pop_de2lcq;
	wire [5:0] push_de2uq;
	wire [1205:0] uop_de2uq;
	wire [5:0] uq_ready;
	wire uq_empty;
	wire [2:0] uq_almost_empty;
	wire [2:0] uop_valid_uop2dp;
	wire [602:0] uop_uop2dp;
	wire [2:0] uop_ready_dp2uop;
	wire [2:0] rs_valid_dp2alu;
	wire [1790:0] rs_dp2alu;
	wire [2:0] rs_ready_alu2dp;
	wire [2:0] rs_valid_dp2pmtrdt;
	wire [1628:0] rs_dp2pmtrdt;
	wire [2:0] rs_ready_pmtrdt2dp;
	wire [2:0] rs_valid_dp2mul;
	wire [1316:0] rs_dp2mul;
	wire [2:0] rs_ready_mul2dp;
	wire [2:0] rs_valid_dp2div;
	wire [947:0] rs_dp2div;
	wire [2:0] rs_ready_div2dp;
	wire [2:0] rs_valid_dp2falu;
	wire [1601:0] rs_dp2falu;
	wire [2:0] rs_ready_falu2dp;
	wire [2:0] zvt_rs_almost_full;
	wire [2:0] rs_valid_dp2zvt;
	wire [1115:0] rs_dp2zvt;
	wire [2:0] rs_ready_zvt2dp;
	wire lsu_rs_empty;
	wire [1:0] lsu_rs_almost_empty;
	wire [2:0] rs_valid_dp2lsu;
	wire [950:0] rs_dp2lsu;
	wire [2:0] rs_ready_lsu2dp;
	wire [2:0] mapinfo_valid_dp2lsu;
	wire [128:0] mapinfo_dp2lsu;
	wire [2:0] mapinfo_ready_lsu2dp;
	wire [2:0] uop_valid_dp2rob;
	wire [392:0] uop_dp2rob;
	wire [2:0] uop_ready_rob2dp;
	wire [3:0] rob_entry_rob2dp;
	wire [1:0] pop_alu2rs;
	wire [1:0] uop_valid_rs2alu;
	wire [1193:0] uop_rs2alu;
	wire [1:0] fifo_almost_empty_rs2alu;
	wire [0:0] pop_pmtrdt2rs;
	wire [542:0] uop_rs2pmtrdt;
	wire [0:0] fifo_almost_empty_rs2pmtrdt;
	wire [1:0] pop_mul2rs;
	wire [877:0] uop_rs2mul;
	wire fifo_empty_rs2mul;
	wire [1:0] fifo_almost_empty_rs2mul;
	wire [0:0] pop_div2rs;
	wire [0:0] uop_valid_rs2div;
	wire [315:0] uop_rs2div;
	wire [0:0] fifo_almost_empty_rs2div;
	wire [1:0] pop_falu2rs;
	wire [1:0] uop_valid_rs2falu;
	wire [1067:0] uop_rs2falu;
	wire [1:0] fifo_almost_empty_rs2falu;
	wire [3:0] pop_zvt2rs;
	wire [3:0] uop_valid_rs2zvt;
	wire [1487:0] uop_rs2zvt;
	wire [3:0] fifo_almost_empty_rs2zvt;
	wire [1:0] mapinfo_valid;
	wire [85:0] mapinfo;
	wire [1:0] pop_mapinfo;
	wire [1:0] mapinfo_almost_empty;
	wire [1:0] lsu_res_valid;
	wire [355:0] lsu_res;
	wire [1:0] pop_lsu_res;
	wire [1:0] lsu_res_almost_full;
	wire [1:0] lsu_res_almost_empty;
	wire [1:0] uop_lsu_valid;
	wire [355:0] uop_lsu;
	wire [1:0] uop_lsu_ready;
	wire trap_valid_rmp2rob;
	wire [3:0] trap_rob_entry_rmp2rob;
	wire [10:0] res_valid_pu2arb;
	wire [2870:0] res_pu2arb;
	wire [10:0] res_ready_arb2pu;
	wire [10:3] req_ari;
	wire [10:0] req_arb;
	wire [10:0] grant_arb;
	wire [2870:783] item_ari;
	wire [2870:0] item_arb;
	wire [10:3] res_ff_empty;
	wire [3:0] res_valid_arb2rob;
	wire [1043:0] res_arb2rob;
	wire [19:0] res_ff_tail_index;
	wire [1:0] res_valid_alu;
	wire [521:0] res_alu;
	wire [1:0] res_ready_alu;
	wire [0:0] res_valid_pmtrdt;
	wire [260:0] res_pmtrdt;
	wire [0:0] res_ready_pmtrdt;
	wire [1:0] res_valid_mul;
	wire [521:0] res_mul;
	wire [1:0] res_ready_mul;
	wire [0:0] res_valid_div;
	wire [260:0] res_div;
	wire [0:0] res_ready_div;
	wire [1:0] res_valid_falu;
	wire [521:0] res_falu;
	wire [1:0] res_ready_falu;
	wire [1:0] res_valid_lsu;
	wire [521:0] res_lsu;
	wire [9:0] ff_tail_index;
	wire [1:0] res_ready_lsu;
	wire res_vme2rvv_vld;
	wire [260:0] res_vme2rvv;
	wire res_vme2rvv_rdy;
	wire zvtFpexpVld;
	wire [4:0] zvtFpexp;
	wire zvtFpexpRdy;
	wire [29:0] rd_index_dp2vrf;
	wire [767:0] rd_data_vrf2dp;
	wire [127:0] v0_mask_vrf2dp;
	wire [4:0] rd_index_pmt2vrf;
	wire [127:0] rd_data_vrf2pmt;
	wire [4063:0] uop_rob2dp;
	wire rob_empty;
	wire [3:0] rd_valid_rob2rt;
	wire [1423:0] rd_rob2rt;
	wire [3:0] rd_ready_rt2rob;
	wire [3:0] rob_entry_rob2rt;
	wire [3:0] rvvrob2rt_valid;
	wire [1423:0] rvvrob2rt_data;
	wire [3:0] wr_valid_rt2vrf;
	wire [723:0] wr_data_rt2vrf;
	wire trap_en;
	wire is_trapping;
	wire trap_ready_rob2rmp;
	wire trap_flush_rvv;
	wire zvtBusy;
	wire [4095:0] vrf_data;
	multi_fifo_89CA6 #(
		.M(4),
		.N(3'd2),
		.ASYNC_RSTN(1'b1),
		.DEPTH(8),
		.CHAOS_PUSH(1'b1)
	) u_command_queue(
		.clk(clk),
		.rst_n(rst_n),
		.push(insts_valid_rvs2cq & insts_ready_cq2rvs),
		.pushRdy(insts_ready),
		.datain(insts_rvs2cq),
		.pop(pop_de2cq),
		.dataout(inst_cq2de),
		.full(),
		.almost_full(),
		.empty(fifo_empty_cq2de),
		.almost_empty(fifo_almost_empty_cq2de),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count(used_count_cq)
	);
	assign insts_ready_cq2rvs = (trap_flush_rvv ? 'b0 : insts_ready);
	assign remaining_count_cq2rvs = (trap_flush_rvv ? 'b0 : 8 - used_count_cq);
	assign inst_valid_cq2de = ~(fifo_almost_empty_cq2de | fifo_almost_full_lcq2de);
	assign pop_de2cq = inst_valid_cq2de;
	rvv_backend_decode u_decode_de1(
		.inst_valid(inst_valid_cq2de),
		.inst(inst_cq2de),
		.lcmd_valid(lcmd_valid_de2lcq),
		.lcmd(lcmd_de2lcq),
		.de2rt_valid(de2rt_valid),
		.de2rt_data(de2rt_data)
	);
	multi_fifo_C7E7C #(
		.M(3'd2),
		.N(3'd2),
		.ASYNC_RSTN(1'b1),
		.DEPTH(8),
		.CHAOS_PUSH(1'b1)
	) u_legal_command_queue(
		.clk(clk),
		.rst_n(rst_n),
		.push(lcmd_valid_de2lcq),
		.pushRdy(),
		.datain(lcmd_de2lcq),
		.pop(pop_de2lcq),
		.dataout(lcmd_lcq2de),
		.full(),
		.almost_full(fifo_almost_full_lcq2de),
		.empty(fifo_empty_lcq2de),
		.almost_empty(fifo_almost_empty_lcq2de),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count()
	);
	assign lcmd_valid_lcq2de = ~fifo_almost_empty_lcq2de;
	rvv_backend_decode_de2 u_decode_de2(
		.clk(clk),
		.rst_n(rst_n),
		.lcmd_valid(lcmd_valid_lcq2de),
		.lcmd(lcmd_lcq2de),
		.pop(pop_de2lcq),
		.push(push_de2uq),
		.uop(uop_de2uq),
		.uq_ready(uq_ready),
		.trap_flush_rvv(trap_flush_rvv)
	);
	multi_fifo_FBDE4 #(
		.M(6),
		.N(3),
		.ASYNC_RSTN(1'b1),
		.DEPTH(16)
	) u_uop_queue(
		.clk(clk),
		.rst_n(rst_n),
		.push(push_de2uq),
		.pushRdy(uq_ready),
		.datain(uop_de2uq),
		.pop(uop_valid_uop2dp & uop_ready_dp2uop),
		.dataout(uop_uop2dp),
		.full(),
		.almost_full(),
		.empty(uq_empty),
		.almost_empty(uq_almost_empty),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count()
	);
	assign uop_valid_uop2dp = ~uq_almost_empty;

  // u_dispatch  |  检查操作数相关性和资源占用，选择可发射的微操作及源数据
	rvv_backend_dispatch u_dispatch(
		.clk(clk),
		.rst_n(rst_n),
		.uop_valid_uop2dp(uop_valid_uop2dp),
		.uop_uop2dp(uop_uop2dp),
		.uop_ready_dp2uop(uop_ready_dp2uop),
		.rs_valid_dp2alu(rs_valid_dp2alu),
		.rs_dp2alu(rs_dp2alu),
		.rs_ready_alu2dp(rs_ready_alu2dp),
		.rs_valid_dp2pmtrdt(rs_valid_dp2pmtrdt),
		.rs_dp2pmtrdt(rs_dp2pmtrdt),
		.rs_ready_pmtrdt2dp(rs_ready_pmtrdt2dp),
		.rs_valid_dp2mul(rs_valid_dp2mul),
		.rs_dp2mul(rs_dp2mul),
		.rs_ready_mul2dp(rs_ready_mul2dp),
		.rs_valid_dp2div(rs_valid_dp2div),
		.rs_dp2div(rs_dp2div),
		.rs_ready_div2dp(rs_ready_div2dp),
		.rs_valid_dp2falu(rs_valid_dp2falu),
		.rs_dp2falu(rs_dp2falu),
		.rs_ready_falu2dp(rs_ready_falu2dp),
		.rs_valid_dp2zvt(rs_valid_dp2zvt),
		.rs_dp2zvt(rs_dp2zvt),
		.rs_ready_zvt2dp(rs_ready_zvt2dp),
		.rs_valid_dp2lsu(rs_valid_dp2lsu),
		.rs_dp2lsu(rs_dp2lsu),
		.rs_ready_lsu2dp(rs_ready_lsu2dp),
		.mapinfo_valid_dp2lsu(mapinfo_valid_dp2lsu),
		.mapinfo_dp2lsu(mapinfo_dp2lsu),
		.mapinfo_ready_lsu2dp(mapinfo_ready_lsu2dp),
		.uop_valid_dp2rob(uop_valid_dp2rob),
		.uop_dp2rob(uop_dp2rob),
		.uop_ready_rob2dp(uop_ready_rob2dp),
		.rob_entry_rob2dp(rob_entry_rob2dp),
		.rd_index_dp2vrf(rd_index_dp2vrf),
		.rd_data_vrf2dp(rd_data_vrf2dp),
		.v0_mask_vrf2dp(v0_mask_vrf2dp),
		.rob_entry(uop_rob2dp)
	);
	multi_fifo_04A72 #(
		.M(3),
		.N(2),
		.DEPTH(8),
		.ASYNC_RSTN(1'b1),
		.CHAOS_PUSH(1'b1)
	) u_alu_rs(
		.clk(clk),
		.rst_n(rst_n),
		.push(rs_valid_dp2alu),
		.pushRdy(rs_ready_alu2dp),
		.datain(rs_dp2alu),
		.pop(pop_alu2rs),
		.dataout(uop_rs2alu),
		.full(),
		.almost_full(),
		.empty(),
		.almost_empty(fifo_almost_empty_rs2alu),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count()
	);
	multi_fifo_98AD6 #(
		.M(3),
		.N(1),
		.ASYNC_RSTN(1'b1),
		.DEPTH(4),
		.CHAOS_PUSH(1'b1)
	) u_pmtrdt_rs(
		.clk(clk),
		.rst_n(rst_n),
		.push(rs_valid_dp2pmtrdt),
		.pushRdy(rs_ready_pmtrdt2dp),
		.datain(rs_dp2pmtrdt),
		.pop(pop_pmtrdt2rs),
		.dataout(uop_rs2pmtrdt),
		.full(),
		.almost_full(),
		.empty(),
		.almost_empty(fifo_almost_empty_rs2pmtrdt),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count()
	);
	multi_fifo_A05F0 #(
		.M(3),
		.N(2),
		.DEPTH(8),
		.ASYNC_RSTN(1'b1),
		.CHAOS_PUSH(1'b1)
	) u_mul_rs(
		.clk(clk),
		.rst_n(rst_n),
		.push(rs_valid_dp2mul),
		.pushRdy(rs_ready_mul2dp),
		.datain(rs_dp2mul),
		.pop(pop_mul2rs),
		.dataout(uop_rs2mul),
		.full(),
		.almost_full(),
		.empty(fifo_empty_rs2mul),
		.almost_empty(fifo_almost_empty_rs2mul),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count()
	);
	multi_fifo_057D7 #(
		.M(3),
		.N(1),
		.DEPTH(4),
		.ASYNC_RSTN(1'b1),
		.CHAOS_PUSH(1'b1)
	) u_div_rs(
		.clk(clk),
		.rst_n(rst_n),
		.push(rs_valid_dp2div),
		.pushRdy(rs_ready_div2dp),
		.datain(rs_dp2div),
		.pop(pop_div2rs),
		.dataout(uop_rs2div),
		.full(),
		.almost_full(),
		.empty(),
		.almost_empty(fifo_almost_empty_rs2div),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count()
	);
	multi_fifo_F5294 #(
		.M(3),
		.N(2),
		.ASYNC_RSTN(1'b1),
		.DEPTH(8),
		.CHAOS_PUSH(1'b1)
	) u_falu_rs(
		.clk(clk),
		.rst_n(rst_n),
		.push(rs_valid_dp2falu),
		.pushRdy(rs_ready_falu2dp),
		.datain(rs_dp2falu),
		.pop(pop_falu2rs),
		.dataout(uop_rs2falu),
		.full(),
		.almost_full(),
		.empty(),
		.almost_empty(fifo_almost_empty_rs2falu),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count()
	);
	multi_fifo_FE462 #(
		.M(3),
		.N(4),
		.ASYNC_RSTN(1'b1),
		.DEPTH(8),
		.CHAOS_PUSH(1'b1)
	) u_zvt_rs(
		.clk(clk),
		.rst_n(rst_n),
		.push(rs_valid_dp2zvt),
		.datain(rs_dp2zvt),
		.pushRdy(),
		.pop(pop_zvt2rs),
		.dataout(uop_rs2zvt),
		.full(),
		.almost_full(zvt_rs_almost_full),
		.empty(),
		.almost_empty(fifo_almost_empty_rs2zvt),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count()
	);
	assign rs_ready_zvt2dp = ~zvt_rs_almost_full;
	wire [1:0] lsu_rs_pop;
	genvar _gv_i_59;
	generate
		for (_gv_i_59 = 0; _gv_i_59 < 2; _gv_i_59 = _gv_i_59 + 1) begin : gen_lsu_rs_pop
			localparam i = _gv_i_59;
			if (i == 0) begin : gen_first
				assign lsu_rs_pop[i] = uop_lsu_valid_rvv2lsu[i] & uop_lsu_ready_lsu2rvv[i];
			end
			else begin : gen_i
				assign lsu_rs_pop[i] = (lsu_rs_pop[i - 1] & uop_lsu_valid_rvv2lsu[i]) & uop_lsu_ready_lsu2rvv[i];
			end
		end
	endgenerate
	multi_fifo_C73F3 #(
		.M(3),
		.N(2),
		.DEPTH(4),
		.ASYNC_RSTN(1'b1),
		.CHAOS_PUSH(1'b1)
	) u_lsu_rs(
		.clk(clk),
		.rst_n(rst_n),
		.push(rs_valid_dp2lsu),
		.pushRdy(rs_ready_lsu2dp),
		.datain(rs_dp2lsu),
		.pop(lsu_rs_pop),
		.dataout(uop_lsu_rvv2lsu),
		.full(),
		.almost_full(),
		.empty(lsu_rs_empty),
		.almost_empty(lsu_rs_almost_empty),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count()
	);
	wire [1:0] lsu_rs_valid_pre;
	assign lsu_rs_valid_pre = ~lsu_rs_almost_empty;
	genvar _gv_i_60;
	generate
		for (_gv_i_60 = 0; _gv_i_60 < 2; _gv_i_60 = _gv_i_60 + 1) begin : gen_lsu_valid
			localparam i = _gv_i_60;
			if (i == 0) begin : gen_first
				assign uop_lsu_valid_rvv2lsu[i] = lsu_rs_valid_pre[i];
			end
			else begin : gen_i
				assign uop_lsu_valid_rvv2lsu[i] = lsu_rs_valid_pre[i] & (uop_lsu_valid_rvv2lsu[i - 1] & uop_lsu_ready_lsu2rvv[i - 1]);
			end
		end
	endgenerate
	multi_fifo_36D77 #(
		.M(3),
		.N(2),
		.DEPTH(8),
		.ASYNC_RSTN(1'b1),
		.CHAOS_PUSH(1'b1)
	) u_lsu_map_info(
		.clk(clk),
		.rst_n(rst_n),
		.push(mapinfo_valid_dp2lsu),
		.pushRdy(mapinfo_ready_lsu2dp),
		.datain(mapinfo_dp2lsu),
		.pop(pop_mapinfo),
		.dataout(mapinfo),
		.full(),
		.almost_full(),
		.empty(),
		.almost_empty(mapinfo_almost_empty),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count()
	);
	assign uop_lsu_valid = uop_lsu_valid_lsu2rvv;
	genvar _gv_i_61;
	generate
		for (_gv_i_61 = 0; _gv_i_61 < 2; _gv_i_61 = _gv_i_61 + 1) begin : get_uop_lsu
			localparam i = _gv_i_61;
			assign uop_lsu[i * 178] = 'b0;
			assign uop_lsu[(i * 178) + 177-:177] = uop_lsu_lsu2rvv[i * 177+:177];
		end
	endgenerate
	assign uop_lsu_ready_rvv2lsu = (trap_flush_rvv ? 'b0 : uop_lsu_ready);
	multi_fifo_36B06 #(
		.M(2),
		.N(2),
		.DEPTH(4),
		.ASYNC_RSTN(1'b1)
	) u_lsu_res(
		.clk(clk),
		.rst_n(rst_n),
		.push(uop_lsu_valid & uop_lsu_ready_rvv2lsu),
		.pushRdy(uop_lsu_ready),
		.datain(uop_lsu),
		.pop(pop_lsu_res),
		.dataout(lsu_res),
		.full(),
		.almost_full(lsu_res_almost_full),
		.empty(),
		.almost_empty(lsu_res_almost_empty),
		.clear(trap_flush_rvv),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count()
	);
	assign uop_valid_rs2alu = ~fifo_almost_empty_rs2alu;
	rvv_backend_alu u_alu(
		.clk(clk),
		.rst_n(rst_n),
		.pop(pop_alu2rs),
		.uop_valid(uop_valid_rs2alu),
		.uop(uop_rs2alu),
		.result_valid(res_valid_alu),
		.result(res_alu),
		.result_ready(res_ready_alu),
		.trap_flush_rvv(trap_flush_rvv)
	);
	rvv_backend_pmtrdt u_pmtrdt(
		.clk(clk),
		.rst_n(rst_n),
		.pop_ex2rs(pop_pmtrdt2rs),
		.pmtrdt_uop_rs2ex(uop_rs2pmtrdt),
		.fifo_almost_empty_rs2ex(fifo_almost_empty_rs2pmtrdt),
		.rd_index_pmt2vrf(rd_index_pmt2vrf),
		.rd_data_vrf2pmt(rd_data_vrf2pmt),
		.result_valid_ex2rob(res_valid_pmtrdt),
		.result_ex2rob(res_pmtrdt),
		.result_ready_rob2ex(res_ready_pmtrdt),
		.rob_entry_rob2rt(rob_entry_rob2rt),
		.trap_flush_rvv(trap_flush_rvv)
	);
	rvv_backend_mulmac u_mulmac(
		.clk(clk),
		.rst_n(rst_n),
		.trap_flush_rvv(trap_flush_rvv),
		.uop_valid_rs2ex(~fifo_almost_empty_rs2mul),
		.mac_uop_rs2ex(uop_rs2mul),
		.pop(pop_mul2rs),
		.res_valid_ex2rob(res_valid_mul),
		.res_ex2rob(res_mul),
		.res_ready_rob2ex(res_ready_mul)
	);
	assign uop_valid_rs2div = ~fifo_almost_empty_rs2div;
	rvv_backend_div u_div(
		.clk(clk),
		.rst_n(rst_n),
		.pop(pop_div2rs),
		.uop_valid(uop_valid_rs2div),
		.uop(uop_rs2div),
		.result_valid(res_valid_div),
		.result(res_div),
		.result_ready(res_ready_div),
		.trap_flush_rvv(trap_flush_rvv)
	);
	assign uop_valid_rs2falu = ~fifo_almost_empty_rs2falu;
	rvv_backend_falu u_falu(
		.clk(clk),
		.rst_n(rst_n),
		.pop(pop_falu2rs),
		.uop_valid(uop_valid_rs2falu),
		.uop(uop_rs2falu),
		.result_valid(res_valid_falu),
		.result(res_falu),
		.result_ready(res_ready_falu),
		.trap_flush_rvv(trap_flush_rvv)
	);
	assign uop_valid_rs2zvt = ~fifo_almost_empty_rs2zvt;

  // vme  |  入口 uopVld / uopRdy → zvtCtrl → zvtPeArray ↔ zvtMt → retire_rows
	zvt vme(
		.clk(clk),
		.rst_n(rst_n),
		.uopVld(uop_valid_rs2zvt),
		.uop(uop_rs2zvt),
		.uopRdy(pop_zvt2rs),
		.res_vme2rvv_vld(res_vme2rvv_vld),
		.res_vme2rvv(res_vme2rvv),
		.res_vme2rvv_rdy(res_vme2rvv_rdy),
		.uop_vme2lsu_vld(uop_vme2lsu_vld),
		.uop_vme2lsu(uop_vme2lsu),
		.uop_vme2lsu_rdy(uop_vme2lsu_rdy),
		.uop_lsu2vme_vld(uop_lsu2vme_vld),
		.uop_lsu2vme(uop_lsu2vme),
		.uop_lsu2vme_rdy(uop_lsu2vme_rdy),
		.vmeRtVld(vmeRtVld),
		.vmeRt(vmeRt),
		.vmeRtRdy(vmeRtRdy),
		.fpexpVld(zvtFpexpVld),
		.fpexp(zvtFpexp),
		.fpexpRdy(zvtFpexpRdy),
		.flush(trap_flush_rvv),
		.zvtBusy(zvtBusy)
	);
	assign mapinfo_valid = ~mapinfo_almost_empty;
	assign lsu_res_valid = ~lsu_res_almost_empty;
	rvv_backend_lsu_remap u_lsu_remap(
		.mapinfo_valid(mapinfo_valid),
		.mapinfo(mapinfo),
		.pop_mapinfo(pop_mapinfo),
		.lsu_res_valid(lsu_res_valid),
		.lsu_res(lsu_res),
		.pop_lsu_res(pop_lsu_res),
		.result_valid(res_valid_lsu),
		.result(res_lsu),
		.ff_tail_index(ff_tail_index),
		.result_ready(res_ready_lsu),
		.trap_valid_rmp2rob(trap_valid_rmp2rob),
		.trap_rob_entry_rmp2rob(trap_rob_entry_rmp2rob),
		.trap_ready_rob2rmp(trap_ready_rob2rmp)
	);
	assign res_valid_pu2arb = {res_valid_falu, res_valid_div, res_valid_pmtrdt, res_valid_mul, res_valid_alu, res_vme2rvv_vld, res_valid_lsu};
	assign res_pu2arb = {res_falu, res_div, res_pmtrdt, res_mul, res_alu, res_vme2rvv, res_lsu};
	assign {res_ready_falu, res_ready_div, res_ready_pmtrdt, res_ready_mul, res_ready_alu, res_vme2rvv_rdy, res_ready_lsu} = res_ready_arb2pu;
	genvar _gv_i_62;
	generate
		for (_gv_i_62 = 3; _gv_i_62 < 11; _gv_i_62 = _gv_i_62 + 1) begin : gen_res_ff
			localparam i = _gv_i_62;
			multi_fifo_F5B84 #(
				.M(1),
				.N(1),
				.ASYNC_RSTN(1'b1),
				.DEPTH(2)
			) u_res_ff(
				.clk(clk),
				.rst_n(rst_n),
				.push(res_valid_pu2arb[i] & res_ready_arb2pu[i]),
				.pushRdy(res_ready_arb2pu[i]),
				.datain(res_pu2arb[i * 261+:261]),
				.pop(grant_arb[i]),
				.dataout(item_ari[i * 261+:261]),
				.full(),
				.almost_full(),
				.empty(res_ff_empty[i]),
				.almost_empty(),
				.clear(trap_flush_rvv),
				.fifo_data(),
				.wptr(),
				.rptr(),
				.entry_count()
			);
			assign req_ari[i] = !res_ff_empty[i];
		end
	endgenerate
	assign res_ready_arb2pu[2:0] = grant_arb[2:0] | ~{res_vme2rvv_vld, res_valid_lsu};
	assign req_arb = {req_ari, res_valid_pu2arb[2:0]};
	assign item_arb = {item_ari, res_pu2arb[0+:783]};
	rvv_backend_arb u_arb(
		.clk(clk),
		.rst_n(rst_n),
		.req(req_arb),
		.item(item_arb),
		.ff_tail_index(ff_tail_index),
		.grant(grant_arb),
		.result_valid(res_valid_arb2rob),
		.result(res_arb2rob),
		.res_ff_tail_index(res_ff_tail_index)
	);

  // u_rob  |  按序分配指令位置，收集各执行单元返回的结果，再交给提交端
	rvv_backend_rob u_rob(
		.clk(clk),
		.rst_n(rst_n),
		.uop_valid_dp2rob(uop_valid_dp2rob),
		.uop_dp2rob(uop_dp2rob),
		.uop_ready_rob2dp(uop_ready_rob2dp),
		.rob_empty(rob_empty),
		.rob_entry_rob2dp(rob_entry_rob2dp),
		.wr_valid_pu2rob(res_valid_arb2rob),
		.wr_pu2rob(res_arb2rob),
		.ff_tail_index(res_ff_tail_index),
		.rd_valid_rob2rt(rd_valid_rob2rt),
		.rd_rob2rt(rd_rob2rt),
		.rd_ready_rt2rob(rd_ready_rt2rob),
		.rob_entry_rob2rt(rob_entry_rob2rt),
		.uop_rob2dp(uop_rob2dp),
		.vme_lsuflush_vld(vme_lsuflush_vld),
		.vme_lsuflush_rdy(vme_lsuflush_rdy),
		.trap_valid_rmp2rob(trap_valid_rmp2rob),
		.trap_rob_entry_rmp2rob(trap_rob_entry_rmp2rob),
		.trap_ready_rob2rmp(trap_ready_rob2rmp),
		.trap_valid_rvs2rvv(trap_valid_rvs2rvv),
		.trap_ready_rvv2rvs(trap_ready_rvv2rvs),
		.trap_flush_rvv(trap_flush_rvv)
	);

  // u_retire  |  把已经完成且允许提交的结果送到寄存器和标量侧
	rvv_backend_retire u_retire(
		.rob2rt_write_valid(rd_valid_rob2rt),
		.rob2rt_write_data(rd_rob2rt),
		.rt2rob_write_ready(rd_ready_rt2rob),
		.rt2xrf_write_valid(rt_xrf_valid_rvv2rvs),
		.rt2rvs_write_data(rt_rvs_rvv2rvs),
		.rvs2rt_write_ready(rt_rvs_ready_rvs2rvv),
		.rt2frf_write_valid(async_frd_valid),
		.frf2rt_write_ready(async_frd_ready),
		.rt2vrf_write_valid(wr_valid_rt2vrf),
		.rt2vrf_write_data(wr_data_rt2vrf),
		.rt2vxsat_write_valid(wr_vxsat_valid),
		.rt2vxsat_write_data(wr_vxsat),
		.vxsat2rt_write_ready(wr_vxsat_ready),
		.zvtFpexpVld(zvtFpexpVld),
		.zvtFpexp(zvtFpexp),
		.zvtFpexpRdy(zvtFpexpRdy),
		.rt2fcsr_write_valid(rt2fcsr_write_valid),
		.rt2fcsr_write_data(rt2fcsr_write_data),
		.fcsr2rt_write_ready(fcsr2rt_write_ready),
		.rt2vcsr_write_valid(vcsr_valid),
		.rt2vcsr_write_data(vector_csr),
		.vcsr2rt_write_ready(vcsr_ready),
		.rvvrob2rt_valid(rvvrob2rt_valid),
		.rvvrob2rt_data(rvvrob2rt_data),
		.vrf_data(vrf_data)
	);
	genvar _gv_i_63;
	generate
		for (_gv_i_63 = 0; _gv_i_63 < 4; _gv_i_63 = _gv_i_63 + 1) begin : gen_rt_frf
			localparam i = _gv_i_63;
			assign async_frd_pc[i * 32+:32] = rt_rvs_rvv2rvs[(i * 73) + 72-:32];
			assign async_frd_rob_tag[i * 4+:4] = rt_rvs_rvv2rvs[(i * 73) + 40-:4];
			assign async_frd_addr[i * 5+:5] = rt_rvs_rvv2rvs[(i * 73) + 36-:5];
			assign async_frd_data[i * 32+:32] = rt_rvs_rvv2rvs[(i * 73) + 31-:32];
		end
	endgenerate

  // u_vrf  |  向量寄存器堆
	rvv_backend_vrf u_vrf(
		.clk(clk),
		.rst_n(rst_n),
		.dp2vrf_rd_index(rd_index_dp2vrf),
		.vrf2dp_rd_data(rd_data_vrf2dp),
		.vrf2dp_v0_data(v0_mask_vrf2dp),
		.pmt2vrf_rd_index(rd_index_pmt2vrf),
		.vrf2pmt_rd_data(rd_data_vrf2pmt),
		.vrf_data(vrf_data),
		.rt2vrf_wr_valid(wr_valid_rt2vrf),
		.rt2vrf_wr_data(wr_data_rt2vrf)
	);
	assign rd_valid_rob2rt_o = {de2rt_valid, rvvrob2rt_valid};
	assign rd_rob2rt_o = {de2rt_data, rvvrob2rt_data};
	assign rvv_idle = ((((fifo_empty_cq2de & fifo_empty_lcq2de) & uq_empty) & rob_empty) & fifo_almost_empty_rs2zvt[0]) & !zvtBusy;
endmodule
