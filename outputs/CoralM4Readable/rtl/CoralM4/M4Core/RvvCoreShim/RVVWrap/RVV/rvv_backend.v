// decode → decode_de2 → dispatch → 并行执行单元 → 写回仲裁 → ROB → retire。矩阵指令沿 vme 实例进入 zvt。
// 原始实现  hdl/verilog/rvv/design/rvv_backend.sv
// 直接子实例  27 个，按下方实例名查找
// CoralNPU M4 | rvv_backend | SV → Verilog
module rvv_backend (
	clk_i,
	rst_n_i,
	insts_valid_rvs2cq_i,
	insts_rvs2cq_i,
	insts_ready_cq2rvs_o,
	remaining_count_cq2rvs_o,
	uop_lsu_valid_rvv2lsu_o,
	uop_lsu_rvv2lsu_o,
	uop_lsu_ready_lsu2rvv_i,
	uop_lsu_valid_lsu2rvv_i,
	uop_lsu_lsu2rvv_i,
	uop_lsu_ready_rvv2lsu_o,
	uop_vme2lsu_vld_o,
	uop_vme2lsu_o,
	uop_vme2lsu_rdy_i,
	uop_lsu2vme_vld_i,
	uop_lsu2vme_i,
	uop_lsu2vme_rdy_o,
	vme_lsuflush_vld_i,
	vme_lsuflush_rdy_o,
	vmeRtVld_o,
	vmeRt_o,
	vmeRtRdy_i,
	rt_xrf_valid_rvv2rvs_o,
	rt_rvs_rvv2rvs_o,
	rt_rvs_ready_rvs2rvv_i,
	async_frd_valid_o,
	async_frd_pc_o,
	async_frd_rob_tag_o,
	async_frd_addr_o,
	async_frd_data_o,
	async_frd_ready_i,
	wr_vxsat_valid_o,
	wr_vxsat_o,
	wr_vxsat_ready_i,
	rt2fcsr_write_valid_o,
	rt2fcsr_write_data_o,
	fcsr2rt_write_ready_i,
	trap_valid_rvs2rvv_i,
	trap_ready_rvv2rvs_o,
	vcsr_valid_o,
	vector_csr_o,
	vcsr_ready_i,
	rd_valid_rob2rt_o,
	rd_rob2rt_o,
	rvv_idle_o
);
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [3:0] insts_valid_rvs2cq_i;  // 输入 insts 有效 rvs cq
	input wire [591:0] insts_rvs2cq_i;  // 输入 insts rvs cq
	output wire [3:0] insts_ready_cq2rvs_o;  // 输出 insts 就绪 cq rvs
	output wire [3:0] remaining_count_cq2rvs_o;  // 输出 计数 cq rvs
	output wire [1:0] uop_lsu_valid_rvv2lsu_o;  // 输出 uop 访存单元 有效 rvv 访存单元
	output wire [633:0] uop_lsu_rvv2lsu_o;  // 输出 uop 访存单元 rvv 访存单元
	input wire [1:0] uop_lsu_ready_lsu2rvv_i;  // 输入 uop 访存单元 就绪 访存单元 rvv
	input wire [1:0] uop_lsu_valid_lsu2rvv_i;  // 输入 uop 访存单元 有效 访存单元 rvv
	input wire [353:0] uop_lsu_lsu2rvv_i;  // 输入 uop 访存单元 访存单元 rvv
	output wire [1:0] uop_lsu_ready_rvv2lsu_o;  // 输出 uop 访存单元 就绪 rvv 访存单元
	output wire uop_vme2lsu_vld_o;  // 输出 uop 矩阵单元 访存单元 vld
	output wire [162:0] uop_vme2lsu_o;  // 输出 uop 矩阵单元 访存单元
	input wire uop_vme2lsu_rdy_i;  // 输入 uop 矩阵单元 访存单元 rdy
	input wire uop_lsu2vme_vld_i;  // 输入 uop 访存单元 矩阵单元 vld
	input wire [162:0] uop_lsu2vme_i;  // 输入 uop 访存单元 矩阵单元
	output wire uop_lsu2vme_rdy_o;  // 输出 uop 访存单元 矩阵单元 rdy
	input wire vme_lsuflush_vld_i;  // 输入 矩阵单元 vld
	output wire vme_lsuflush_rdy_o;  // 输出 矩阵单元 rdy
	output wire vmeRtVld_o;  // 输出 vmeRtVld
	output wire [8241:0] vmeRt_o;  // 输出 vmeRt
	input wire vmeRtRdy_i;  // 输入 vmeRtRdy
	output wire [3:0] rt_xrf_valid_rvv2rvs_o;  // 输出 rt xrf 有效 rvv rvs
	output wire [291:0] rt_rvs_rvv2rvs_o;  // 输出 rt rvs rvv rvs
	input wire [3:0] rt_rvs_ready_rvs2rvv_i;  // 输入 rt rvs 就绪 rvs rvv
	output wire [3:0] async_frd_valid_o;  // 输出 async frd 有效
	output wire [127:0] async_frd_pc_o;  // 输出 async frd 程序计数
	output wire [15:0] async_frd_rob_tag_o;  // 输出 async frd rob 标签
	output wire [19:0] async_frd_addr_o;  // 输出 async frd 地址
	output wire [127:0] async_frd_data_o;  // 输出 async frd 数据
	input wire [3:0] async_frd_ready_i;  // 输入 async frd 就绪
	output wire wr_vxsat_valid_o;  // 输出 写 vxsat 有效
	output wire [0:0] wr_vxsat_o;  // 输出 写 vxsat
	input wire wr_vxsat_ready_i;  // 输入 写 vxsat 就绪
	output wire rt2fcsr_write_valid_o;  // 输出 rt fcsr 写 有效
	output wire [4:0] rt2fcsr_write_data_o;  // 输出 rt fcsr 写 数据
	input wire fcsr2rt_write_ready_i;  // 输入 fcsr rt 写 就绪
	input wire trap_valid_rvs2rvv_i;  // 输入 陷阱 有效 rvs rvv
	output wire trap_ready_rvv2rvs_o;  // 输出 陷阱 就绪 rvv rvs
	output wire vcsr_valid_o;  // 输出 vcsr 有效
	output wire [52:0] vector_csr_o;  // 输出 向量 控制状态寄存器
	input wire vcsr_ready_i;  // 输入 vcsr 就绪
	output wire [(4 + 3'd2) - 1:0] rd_valid_rob2rt_o;  // 输出 读 有效 rob rt
	output wire [((4 + 3'd2) * 356) - 1:0] rd_rob2rt_o;  // 输出 读 rob rt
	output wire rvv_idle_o;  // 输出 rvv idle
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
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(insts_valid_rvs2cq_i & insts_ready_cq2rvs_o),
		.pushRdy_o(insts_ready),
		.datain_i(insts_rvs2cq_i),
		.pop_i(pop_de2cq),
		.dataout_o(inst_cq2de),
		.full_o(),
		.almost_full_o(),
		.empty_o(fifo_empty_cq2de),
		.almost_empty_o(fifo_almost_empty_cq2de),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o(used_count_cq)
	);
	assign insts_ready_cq2rvs_o = (trap_flush_rvv ? 'b0 : insts_ready);
	assign remaining_count_cq2rvs_o = (trap_flush_rvv ? 'b0 : 8 - used_count_cq);
	assign inst_valid_cq2de = ~(fifo_almost_empty_cq2de | fifo_almost_full_lcq2de);
	assign pop_de2cq = inst_valid_cq2de;
	rvv_backend_decode u_decode_de1(
		.inst_valid_i(inst_valid_cq2de),
		.inst_i(inst_cq2de),
		.lcmd_valid_o(lcmd_valid_de2lcq),
		.lcmd_o(lcmd_de2lcq),
		.de2rt_valid_o(de2rt_valid),
		.de2rt_data_o(de2rt_data)
	);
	multi_fifo_C7E7C #(
		.M(3'd2),
		.N(3'd2),
		.ASYNC_RSTN(1'b1),
		.DEPTH(8),
		.CHAOS_PUSH(1'b1)
	) u_legal_command_queue(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(lcmd_valid_de2lcq),
		.pushRdy_o(),
		.datain_i(lcmd_de2lcq),
		.pop_i(pop_de2lcq),
		.dataout_o(lcmd_lcq2de),
		.full_o(),
		.almost_full_o(fifo_almost_full_lcq2de),
		.empty_o(fifo_empty_lcq2de),
		.almost_empty_o(fifo_almost_empty_lcq2de),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	assign lcmd_valid_lcq2de = ~fifo_almost_empty_lcq2de;
	rvv_backend_decode_de2 u_decode_de2(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.lcmd_valid_i(lcmd_valid_lcq2de),
		.lcmd_i(lcmd_lcq2de),
		.pop_o(pop_de2lcq),
		.push_o(push_de2uq),
		.uop_o(uop_de2uq),
		.uq_ready_i(uq_ready),
		.trap_flush_rvv_i(trap_flush_rvv)
	);
	multi_fifo_FBDE4 #(
		.M(6),
		.N(3),
		.ASYNC_RSTN(1'b1),
		.DEPTH(16)
	) u_uop_queue(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(push_de2uq),
		.pushRdy_o(uq_ready),
		.datain_i(uop_de2uq),
		.pop_i(uop_valid_uop2dp & uop_ready_dp2uop),
		.dataout_o(uop_uop2dp),
		.full_o(),
		.almost_full_o(),
		.empty_o(uq_empty),
		.almost_empty_o(uq_almost_empty),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	assign uop_valid_uop2dp = ~uq_almost_empty;

  // u_dispatch  |  检查操作数相关性和资源占用，选择可发射的微操作及源数据
	rvv_backend_dispatch u_dispatch(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.uop_valid_uop2dp_i(uop_valid_uop2dp),
		.uop_uop2dp_i(uop_uop2dp),
		.uop_ready_dp2uop_o(uop_ready_dp2uop),
		.rs_valid_dp2alu_o(rs_valid_dp2alu),
		.rs_dp2alu_o(rs_dp2alu),
		.rs_ready_alu2dp_i(rs_ready_alu2dp),
		.rs_valid_dp2pmtrdt_o(rs_valid_dp2pmtrdt),
		.rs_dp2pmtrdt_o(rs_dp2pmtrdt),
		.rs_ready_pmtrdt2dp_i(rs_ready_pmtrdt2dp),
		.rs_valid_dp2mul_o(rs_valid_dp2mul),
		.rs_dp2mul_o(rs_dp2mul),
		.rs_ready_mul2dp_i(rs_ready_mul2dp),
		.rs_valid_dp2div_o(rs_valid_dp2div),
		.rs_dp2div_o(rs_dp2div),
		.rs_ready_div2dp_i(rs_ready_div2dp),
		.rs_valid_dp2falu_o(rs_valid_dp2falu),
		.rs_dp2falu_o(rs_dp2falu),
		.rs_ready_falu2dp_i(rs_ready_falu2dp),
		.rs_valid_dp2zvt_o(rs_valid_dp2zvt),
		.rs_dp2zvt_o(rs_dp2zvt),
		.rs_ready_zvt2dp_i(rs_ready_zvt2dp),
		.rs_valid_dp2lsu_o(rs_valid_dp2lsu),
		.rs_dp2lsu_o(rs_dp2lsu),
		.rs_ready_lsu2dp_i(rs_ready_lsu2dp),
		.mapinfo_valid_dp2lsu_o(mapinfo_valid_dp2lsu),
		.mapinfo_dp2lsu_o(mapinfo_dp2lsu),
		.mapinfo_ready_lsu2dp_i(mapinfo_ready_lsu2dp),
		.uop_valid_dp2rob_o(uop_valid_dp2rob),
		.uop_dp2rob_o(uop_dp2rob),
		.uop_ready_rob2dp_i(uop_ready_rob2dp),
		.rob_entry_rob2dp_i(rob_entry_rob2dp),
		.rd_index_dp2vrf_o(rd_index_dp2vrf),
		.rd_data_vrf2dp_i(rd_data_vrf2dp),
		.v0_mask_vrf2dp_i(v0_mask_vrf2dp),
		.rob_entry_i(uop_rob2dp)
	);
	multi_fifo_04A72 #(
		.M(3),
		.N(2),
		.DEPTH(8),
		.ASYNC_RSTN(1'b1),
		.CHAOS_PUSH(1'b1)
	) u_alu_rs(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(rs_valid_dp2alu),
		.pushRdy_o(rs_ready_alu2dp),
		.datain_i(rs_dp2alu),
		.pop_i(pop_alu2rs),
		.dataout_o(uop_rs2alu),
		.full_o(),
		.almost_full_o(),
		.empty_o(),
		.almost_empty_o(fifo_almost_empty_rs2alu),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	multi_fifo_98AD6 #(
		.M(3),
		.N(1),
		.ASYNC_RSTN(1'b1),
		.DEPTH(4),
		.CHAOS_PUSH(1'b1)
	) u_pmtrdt_rs(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(rs_valid_dp2pmtrdt),
		.pushRdy_o(rs_ready_pmtrdt2dp),
		.datain_i(rs_dp2pmtrdt),
		.pop_i(pop_pmtrdt2rs),
		.dataout_o(uop_rs2pmtrdt),
		.full_o(),
		.almost_full_o(),
		.empty_o(),
		.almost_empty_o(fifo_almost_empty_rs2pmtrdt),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	multi_fifo_A05F0 #(
		.M(3),
		.N(2),
		.DEPTH(8),
		.ASYNC_RSTN(1'b1),
		.CHAOS_PUSH(1'b1)
	) u_mul_rs(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(rs_valid_dp2mul),
		.pushRdy_o(rs_ready_mul2dp),
		.datain_i(rs_dp2mul),
		.pop_i(pop_mul2rs),
		.dataout_o(uop_rs2mul),
		.full_o(),
		.almost_full_o(),
		.empty_o(fifo_empty_rs2mul),
		.almost_empty_o(fifo_almost_empty_rs2mul),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	multi_fifo_057D7 #(
		.M(3),
		.N(1),
		.DEPTH(4),
		.ASYNC_RSTN(1'b1),
		.CHAOS_PUSH(1'b1)
	) u_div_rs(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(rs_valid_dp2div),
		.pushRdy_o(rs_ready_div2dp),
		.datain_i(rs_dp2div),
		.pop_i(pop_div2rs),
		.dataout_o(uop_rs2div),
		.full_o(),
		.almost_full_o(),
		.empty_o(),
		.almost_empty_o(fifo_almost_empty_rs2div),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	multi_fifo_F5294 #(
		.M(3),
		.N(2),
		.ASYNC_RSTN(1'b1),
		.DEPTH(8),
		.CHAOS_PUSH(1'b1)
	) u_falu_rs(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(rs_valid_dp2falu),
		.pushRdy_o(rs_ready_falu2dp),
		.datain_i(rs_dp2falu),
		.pop_i(pop_falu2rs),
		.dataout_o(uop_rs2falu),
		.full_o(),
		.almost_full_o(),
		.empty_o(),
		.almost_empty_o(fifo_almost_empty_rs2falu),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	multi_fifo_FE462 #(
		.M(3),
		.N(4),
		.ASYNC_RSTN(1'b1),
		.DEPTH(8),
		.CHAOS_PUSH(1'b1)
	) u_zvt_rs(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(rs_valid_dp2zvt),
		.datain_i(rs_dp2zvt),
		.pushRdy_o(),
		.pop_i(pop_zvt2rs),
		.dataout_o(uop_rs2zvt),
		.full_o(),
		.almost_full_o(zvt_rs_almost_full),
		.empty_o(),
		.almost_empty_o(fifo_almost_empty_rs2zvt),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	assign rs_ready_zvt2dp = ~zvt_rs_almost_full;
	wire [1:0] lsu_rs_pop;
	genvar _gv_i_59;
	generate
		for (_gv_i_59 = 0; _gv_i_59 < 2; _gv_i_59 = _gv_i_59 + 1) begin : gen_lsu_rs_pop
			localparam i = _gv_i_59;
			if (i == 0) begin : gen_first
				assign lsu_rs_pop[i] = uop_lsu_valid_rvv2lsu_o[i] & uop_lsu_ready_lsu2rvv_i[i];
			end
			else begin : gen_i
				assign lsu_rs_pop[i] = (lsu_rs_pop[i - 1] & uop_lsu_valid_rvv2lsu_o[i]) & uop_lsu_ready_lsu2rvv_i[i];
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
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(rs_valid_dp2lsu),
		.pushRdy_o(rs_ready_lsu2dp),
		.datain_i(rs_dp2lsu),
		.pop_i(lsu_rs_pop),
		.dataout_o(uop_lsu_rvv2lsu_o),
		.full_o(),
		.almost_full_o(),
		.empty_o(lsu_rs_empty),
		.almost_empty_o(lsu_rs_almost_empty),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	wire [1:0] lsu_rs_valid_pre;
	assign lsu_rs_valid_pre = ~lsu_rs_almost_empty;
	genvar _gv_i_60;
	generate
		for (_gv_i_60 = 0; _gv_i_60 < 2; _gv_i_60 = _gv_i_60 + 1) begin : gen_lsu_valid
			localparam i = _gv_i_60;
			if (i == 0) begin : gen_first
				assign uop_lsu_valid_rvv2lsu_o[i] = lsu_rs_valid_pre[i];
			end
			else begin : gen_i
				assign uop_lsu_valid_rvv2lsu_o[i] = lsu_rs_valid_pre[i] & (uop_lsu_valid_rvv2lsu_o[i - 1] & uop_lsu_ready_lsu2rvv_i[i - 1]);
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
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(mapinfo_valid_dp2lsu),
		.pushRdy_o(mapinfo_ready_lsu2dp),
		.datain_i(mapinfo_dp2lsu),
		.pop_i(pop_mapinfo),
		.dataout_o(mapinfo),
		.full_o(),
		.almost_full_o(),
		.empty_o(),
		.almost_empty_o(mapinfo_almost_empty),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	assign uop_lsu_valid = uop_lsu_valid_lsu2rvv_i;
	genvar _gv_i_61;
	generate
		for (_gv_i_61 = 0; _gv_i_61 < 2; _gv_i_61 = _gv_i_61 + 1) begin : get_uop_lsu
			localparam i = _gv_i_61;
			assign uop_lsu[i * 178] = 'b0;
			assign uop_lsu[(i * 178) + 177-:177] = uop_lsu_lsu2rvv_i[i * 177+:177];
		end
	endgenerate
	assign uop_lsu_ready_rvv2lsu_o = (trap_flush_rvv ? 'b0 : uop_lsu_ready);
	multi_fifo_36B06 #(
		.M(2),
		.N(2),
		.DEPTH(4),
		.ASYNC_RSTN(1'b1)
	) u_lsu_res(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(uop_lsu_valid & uop_lsu_ready_rvv2lsu_o),
		.pushRdy_o(uop_lsu_ready),
		.datain_i(uop_lsu),
		.pop_i(pop_lsu_res),
		.dataout_o(lsu_res),
		.full_o(),
		.almost_full_o(lsu_res_almost_full),
		.empty_o(),
		.almost_empty_o(lsu_res_almost_empty),
		.clear_i(trap_flush_rvv),
		.fifo_data_o(),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	assign uop_valid_rs2alu = ~fifo_almost_empty_rs2alu;
	rvv_backend_alu u_alu(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.pop_o(pop_alu2rs),
		.uop_valid_i(uop_valid_rs2alu),
		.uop_i(uop_rs2alu),
		.result_valid_o(res_valid_alu),
		.result_o(res_alu),
		.result_ready_i(res_ready_alu),
		.trap_flush_rvv_i(trap_flush_rvv)
	);
	rvv_backend_pmtrdt u_pmtrdt(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.pop_ex2rs_o(pop_pmtrdt2rs),
		.pmtrdt_uop_rs2ex_i(uop_rs2pmtrdt),
		.fifo_almost_empty_rs2ex_i(fifo_almost_empty_rs2pmtrdt),
		.rd_index_pmt2vrf_o(rd_index_pmt2vrf),
		.rd_data_vrf2pmt_i(rd_data_vrf2pmt),
		.result_valid_ex2rob_o(res_valid_pmtrdt),
		.result_ex2rob_o(res_pmtrdt),
		.result_ready_rob2ex_i(res_ready_pmtrdt),
		.rob_entry_rob2rt_i(rob_entry_rob2rt),
		.trap_flush_rvv_i(trap_flush_rvv)
	);
	rvv_backend_mulmac u_mulmac(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.trap_flush_rvv_i(trap_flush_rvv),
		.uop_valid_rs2ex_i(~fifo_almost_empty_rs2mul),
		.mac_uop_rs2ex_i(uop_rs2mul),
		.pop_o(pop_mul2rs),
		.res_valid_ex2rob_o(res_valid_mul),
		.res_ex2rob_o(res_mul),
		.res_ready_rob2ex_i(res_ready_mul)
	);
	assign uop_valid_rs2div = ~fifo_almost_empty_rs2div;
	rvv_backend_div u_div(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.pop_o(pop_div2rs),
		.uop_valid_i(uop_valid_rs2div),
		.uop_i(uop_rs2div),
		.result_valid_o(res_valid_div),
		.result_o(res_div),
		.result_ready_i(res_ready_div),
		.trap_flush_rvv_i(trap_flush_rvv)
	);
	assign uop_valid_rs2falu = ~fifo_almost_empty_rs2falu;
	rvv_backend_falu u_falu(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.pop_o(pop_falu2rs),
		.uop_valid_i(uop_valid_rs2falu),
		.uop_i(uop_rs2falu),
		.result_valid_o(res_valid_falu),
		.result_o(res_falu),
		.result_ready_i(res_ready_falu),
		.trap_flush_rvv_i(trap_flush_rvv)
	);
	assign uop_valid_rs2zvt = ~fifo_almost_empty_rs2zvt;

  // vme  |  入口 uopVld / uopRdy → zvtCtrl → zvtPeArray ↔ zvtMt → retire_rows
	zvt vme(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.uopVld_i(uop_valid_rs2zvt),
		.uop_i(uop_rs2zvt),
		.uopRdy_o(pop_zvt2rs),
		.res_vme2rvv_vld_o(res_vme2rvv_vld),
		.res_vme2rvv_o(res_vme2rvv),
		.res_vme2rvv_rdy_i(res_vme2rvv_rdy),
		.uop_vme2lsu_vld_o(uop_vme2lsu_vld_o),
		.uop_vme2lsu_o(uop_vme2lsu_o),
		.uop_vme2lsu_rdy_i(uop_vme2lsu_rdy_i),
		.uop_lsu2vme_vld_i(uop_lsu2vme_vld_i),
		.uop_lsu2vme_i(uop_lsu2vme_i),
		.uop_lsu2vme_rdy_o(uop_lsu2vme_rdy_o),
		.vmeRtVld_o(vmeRtVld_o),
		.vmeRt_o(vmeRt_o),
		.vmeRtRdy_i(vmeRtRdy_i),
		.fpexpVld_o(zvtFpexpVld),
		.fpexp_o(zvtFpexp),
		.fpexpRdy_i(zvtFpexpRdy),
		.flush_i(trap_flush_rvv),
		.zvtBusy_o(zvtBusy)
	);
	assign mapinfo_valid = ~mapinfo_almost_empty;
	assign lsu_res_valid = ~lsu_res_almost_empty;
	rvv_backend_lsu_remap u_lsu_remap(
		.mapinfo_valid_i(mapinfo_valid),
		.mapinfo_i(mapinfo),
		.pop_mapinfo_o(pop_mapinfo),
		.lsu_res_valid_i(lsu_res_valid),
		.lsu_res_i(lsu_res),
		.pop_lsu_res_o(pop_lsu_res),
		.result_valid_o(res_valid_lsu),
		.result_o(res_lsu),
		.ff_tail_index_o(ff_tail_index),
		.result_ready_i(res_ready_lsu),
		.trap_valid_rmp2rob_o(trap_valid_rmp2rob),
		.trap_rob_entry_rmp2rob_o(trap_rob_entry_rmp2rob),
		.trap_ready_rob2rmp_i(trap_ready_rob2rmp)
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
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.push_i(res_valid_pu2arb[i] & res_ready_arb2pu[i]),
				.pushRdy_o(res_ready_arb2pu[i]),
				.datain_i(res_pu2arb[i * 261+:261]),
				.pop_i(grant_arb[i]),
				.dataout_o(item_ari[i * 261+:261]),
				.full_o(),
				.almost_full_o(),
				.empty_o(res_ff_empty[i]),
				.almost_empty_o(),
				.clear_i(trap_flush_rvv),
				.fifo_data_o(),
				.wptr_o(),
				.rptr_o(),
				.entry_count_o()
			);
			assign req_ari[i] = !res_ff_empty[i];
		end
	endgenerate
	assign res_ready_arb2pu[2:0] = grant_arb[2:0] | ~{res_vme2rvv_vld, res_valid_lsu};
	assign req_arb = {req_ari, res_valid_pu2arb[2:0]};
	assign item_arb = {item_ari, res_pu2arb[0+:783]};
	rvv_backend_arb u_arb(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.req_i(req_arb),
		.item_i(item_arb),
		.ff_tail_index_i(ff_tail_index),
		.grant_o(grant_arb),
		.result_valid_o(res_valid_arb2rob),
		.result_o(res_arb2rob),
		.res_ff_tail_index_o(res_ff_tail_index)
	);

  // u_rob  |  按序分配指令位置，收集各执行单元返回的结果，再交给提交端
	rvv_backend_rob u_rob(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.uop_valid_dp2rob_i(uop_valid_dp2rob),
		.uop_dp2rob_i(uop_dp2rob),
		.uop_ready_rob2dp_o(uop_ready_rob2dp),
		.rob_empty_o(rob_empty),
		.rob_entry_rob2dp_o(rob_entry_rob2dp),
		.wr_valid_pu2rob_i(res_valid_arb2rob),
		.wr_pu2rob_i(res_arb2rob),
		.ff_tail_index_i(res_ff_tail_index),
		.rd_valid_rob2rt_o(rd_valid_rob2rt),
		.rd_rob2rt_o(rd_rob2rt),
		.rd_ready_rt2rob_i(rd_ready_rt2rob),
		.rob_entry_rob2rt_o(rob_entry_rob2rt),
		.uop_rob2dp_o(uop_rob2dp),
		.vme_lsuflush_vld_i(vme_lsuflush_vld_i),
		.vme_lsuflush_rdy_o(vme_lsuflush_rdy_o),
		.trap_valid_rmp2rob_i(trap_valid_rmp2rob),
		.trap_rob_entry_rmp2rob_i(trap_rob_entry_rmp2rob),
		.trap_ready_rob2rmp_o(trap_ready_rob2rmp),
		.trap_valid_rvs2rvv_i(trap_valid_rvs2rvv_i),
		.trap_ready_rvv2rvs_o(trap_ready_rvv2rvs_o),
		.trap_flush_rvv_o(trap_flush_rvv)
	);

  // u_retire  |  把已经完成且允许提交的结果送到寄存器和标量侧
	rvv_backend_retire u_retire(
		.rob2rt_write_valid_i(rd_valid_rob2rt),
		.rob2rt_write_data_i(rd_rob2rt),
		.rt2rob_write_ready_o(rd_ready_rt2rob),
		.rt2xrf_write_valid_o(rt_xrf_valid_rvv2rvs_o),
		.rt2rvs_write_data_o(rt_rvs_rvv2rvs_o),
		.rvs2rt_write_ready_i(rt_rvs_ready_rvs2rvv_i),
		.rt2frf_write_valid_o(async_frd_valid_o),
		.frf2rt_write_ready_i(async_frd_ready_i),
		.rt2vrf_write_valid_o(wr_valid_rt2vrf),
		.rt2vrf_write_data_o(wr_data_rt2vrf),
		.rt2vxsat_write_valid_o(wr_vxsat_valid_o),
		.rt2vxsat_write_data_o(wr_vxsat_o),
		.vxsat2rt_write_ready_i(wr_vxsat_ready_i),
		.zvtFpexpVld_i(zvtFpexpVld),
		.zvtFpexp_i(zvtFpexp),
		.zvtFpexpRdy_o(zvtFpexpRdy),
		.rt2fcsr_write_valid_o(rt2fcsr_write_valid_o),
		.rt2fcsr_write_data_o(rt2fcsr_write_data_o),
		.fcsr2rt_write_ready_i(fcsr2rt_write_ready_i),
		.rt2vcsr_write_valid_o(vcsr_valid_o),
		.rt2vcsr_write_data_o(vector_csr_o),
		.vcsr2rt_write_ready_i(vcsr_ready_i),
		.rvvrob2rt_valid_o(rvvrob2rt_valid),
		.rvvrob2rt_data_o(rvvrob2rt_data),
		.vrf_data_i(vrf_data)
	);
	genvar _gv_i_63;
	generate
		for (_gv_i_63 = 0; _gv_i_63 < 4; _gv_i_63 = _gv_i_63 + 1) begin : gen_rt_frf
			localparam i = _gv_i_63;
			assign async_frd_pc_o[i * 32+:32] = rt_rvs_rvv2rvs_o[(i * 73) + 72-:32];
			assign async_frd_rob_tag_o[i * 4+:4] = rt_rvs_rvv2rvs_o[(i * 73) + 40-:4];
			assign async_frd_addr_o[i * 5+:5] = rt_rvs_rvv2rvs_o[(i * 73) + 36-:5];
			assign async_frd_data_o[i * 32+:32] = rt_rvs_rvv2rvs_o[(i * 73) + 31-:32];
		end
	endgenerate

  // u_vrf  |  向量寄存器堆
	rvv_backend_vrf u_vrf(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.dp2vrf_rd_index_i(rd_index_dp2vrf),
		.vrf2dp_rd_data_o(rd_data_vrf2dp),
		.vrf2dp_v0_data_o(v0_mask_vrf2dp),
		.pmt2vrf_rd_index_i(rd_index_pmt2vrf),
		.vrf2pmt_rd_data_o(rd_data_vrf2pmt),
		.vrf_data_o(vrf_data),
		.rt2vrf_wr_valid_i(wr_valid_rt2vrf),
		.rt2vrf_wr_data_i(wr_data_rt2vrf)
	);
	assign rd_valid_rob2rt_o = {de2rt_valid, rvvrob2rt_valid};
	assign rd_rob2rt_o = {de2rt_data, rvvrob2rt_data};
	assign rvv_idle_o = ((((fifo_empty_cq2de & fifo_empty_lcq2de) & uq_empty) & rob_empty) & fifo_almost_empty_rs2zvt[0]) & !zvtBusy;
endmodule
