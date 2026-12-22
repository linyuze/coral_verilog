// frontend 跟踪向量配置并接收指令，backend 完成译码、派发、执行和提交。
// 原始实现  hdl/verilog/rvv/design/RvvCore.sv
// 直接子实例  RvvFrontEnd_B8E96 ×1   rvv_backend ×1
// CoralNPU M4 | RvvCore_AE56B | SV → Verilog
module RvvCore_AE56B (
	clk,
	rstn,
	vstart,
	vstart_valid,
	vxrm,
	vxsat,
	frm,
	flush,
	lsu_vl_update_valid,
	lsu_vl_update_data,
	inst_valid,
	inst_data,
	inst_ready,
	reg_read_valid,
	reg_read_data,
	freg_read_data,
	reg_write_valid,
	reg_write_addr,
	reg_write_data,
	async_rd_valid,
	async_rd_addr,
	async_rd_data,
	async_rd_ready,
	async_frd_valid,
	async_frd_addr,
	async_frd_data,
	async_frd_ready,
	uop_lsu_valid_rvv2lsu,
	uop_lsu_idx_valid_rvv2lsu,
	uop_lsu_idx_addr_rvv2lsu,
	uop_lsu_idx_data_rvv2lsu,
	uop_lsu_vregfile_valid_rvv2lsu,
	uop_lsu_vregfile_addr_rvv2lsu,
	uop_lsu_vregfile_data_rvv2lsu,
	uop_lsu_v0_valid_rvv2lsu,
	uop_lsu_v0_data_rvv2lsu,
	uop_lsu_ready_lsu2rvv,
	uop_lsu_valid_lsu2rvv,
	uop_lsu_addr_lsu2rvv,
	uop_lsu_wdata_lsu2rvv,
	uop_lsu_last_lsu2rvv,
	uop_lsu_ff_tail_index_lsu2rvv,
	uop_lsu_ready_rvv2lsu,
	vcsr_valid,
	vector_csr,
	vcsr_ready,
	config_state_valid,
	config_state,
	vme_mtype_valid_o,
	vme_mtype_data_o,
	vme_mtype_tag_o,
	rvv_idle,
	queue_capacity,
	rd_rob2rt_o,
	rd_valid_rob2rt_o,
	trap_valid_o,
	trap_data_o,
	wr_vxsat_valid_o,
	wr_vxsat_o,
	wr_fflags_valid_o,
	wr_fflags_o,
	uop_vme2lsu_valid,
	uop_vme2lsu_data,
	uop_vme2lsu_ready,
	uop_lsu2vme_valid,
	uop_lsu2vme_data,
	uop_lsu2vme_ready,
	vmeRtVld_o,
	vmeRt_o,
	vmeRtRdy_i
);
	reg _sv2v_0;
	parameter N = 4;
	parameter CMD_BUFFER_MAX_CAPACITY = 16;
	input clk;
	input rstn;
	input wire [6:0] vstart;
	input wire vstart_valid;
	input wire [1:0] vxrm;
	input wire vxsat;
	input wire [2:0] frm;
	input wire flush;
	input wire lsu_vl_update_valid;
	input wire [7:0] lsu_vl_update_data;
	input wire [N - 1:0] inst_valid;
	input wire [(N * 63) - 1:0] inst_data;
	output wire [N - 1:0] inst_ready;
	input wire [(2 * N) - 1:0] reg_read_valid;
	input wire [((2 * N) * 32) - 1:0] reg_read_data;
	input wire [(N * 32) - 1:0] freg_read_data;
	output wire [N - 1:0] reg_write_valid;
	output wire [(N * 5) - 1:0] reg_write_addr;
	output wire [(N * 32) - 1:0] reg_write_data;
	output reg async_rd_valid;
	output reg [4:0] async_rd_addr;
	output reg [31:0] async_rd_data;
	input wire async_rd_ready;
	output wire async_frd_valid;
	output wire [4:0] async_frd_addr;
	output wire [31:0] async_frd_data;
	input wire async_frd_ready;
	output wire [1:0] uop_lsu_valid_rvv2lsu;
	output reg [1:0] uop_lsu_idx_valid_rvv2lsu;
	output reg [9:0] uop_lsu_idx_addr_rvv2lsu;
	output reg [255:0] uop_lsu_idx_data_rvv2lsu;
	output reg [1:0] uop_lsu_vregfile_valid_rvv2lsu;
	output reg [9:0] uop_lsu_vregfile_addr_rvv2lsu;
	output reg [255:0] uop_lsu_vregfile_data_rvv2lsu;
	output reg [1:0] uop_lsu_v0_valid_rvv2lsu;
	output reg [31:0] uop_lsu_v0_data_rvv2lsu;
	input wire [1:0] uop_lsu_ready_lsu2rvv;
	input wire [1:0] uop_lsu_valid_lsu2rvv;
	input wire [9:0] uop_lsu_addr_lsu2rvv;
	input wire [255:0] uop_lsu_wdata_lsu2rvv;
	input wire [1:0] uop_lsu_last_lsu2rvv;
	input wire [9:0] uop_lsu_ff_tail_index_lsu2rvv;
	output wire [1:0] uop_lsu_ready_rvv2lsu;
	output wire vcsr_valid;
	output wire [52:0] vector_csr;
	input vcsr_ready;
	output wire config_state_valid;
	output wire [52:0] config_state;
	output wire [N - 1:0] vme_mtype_valid_o;
	output wire [(N * 32) - 1:0] vme_mtype_data_o;
	output wire [(N * 4) - 1:0] vme_mtype_tag_o;
	output wire rvv_idle;
	output wire [$clog2((2 * N) + 1) - 1:0] queue_capacity;
	output wire [((4 + 3'd2) * 356) - 1:0] rd_rob2rt_o;
	output wire [(4 + 3'd2) - 1:0] rd_valid_rob2rt_o;
	output wire trap_valid_o;
	output wire [62:0] trap_data_o;
	output wire wr_vxsat_valid_o;
	output wire [0:0] wr_vxsat_o;
	output wire wr_fflags_valid_o;
	output wire [4:0] wr_fflags_o;
	output wire uop_vme2lsu_valid;
	output wire [127:0] uop_vme2lsu_data;
	input wire uop_vme2lsu_ready;
	input wire uop_lsu2vme_valid;
	input wire [127:0] uop_lsu2vme_data;
	output wire uop_lsu2vme_ready;
	output wire vmeRtVld_o;
	output wire [8241:0] vmeRt_o;
	input wire vmeRtRdy_i;
	wire [N - 1:0] frontend_cmd_valid;
	wire [(N * 148) - 1:0] frontend_cmd_data;
	reg [$clog2((2 * N) + 1) - 1:0] queue_capacity_internal;

  // frontend  |  跟踪 vtype、vl 和指令接收状态，将配置与对应向量指令一同送出
	RvvFrontEnd_B8E96 #(.N(N)) frontend(
		.clk(clk),
		.rstn(rstn),
		.vstart_i(vstart),
		.vstart_valid_i(vstart_valid),
		.vxrm_i(vxrm),
		.vxsat_i(vxsat),
		.frm_i(frm),
		.flush_i(flush),
		.lsu_vl_update_valid_i(lsu_vl_update_valid),
		.lsu_vl_update_data_i(lsu_vl_update_data),
		.inst_valid_i(inst_valid),
		.inst_data_i(inst_data),
		.inst_ready_o(inst_ready),
		.reg_read_valid_i(reg_read_valid),
		.reg_read_data_i(reg_read_data),
		.freg_read_data_i(freg_read_data),
		.reg_write_valid_o(reg_write_valid),
		.reg_write_addr_o(reg_write_addr),
		.reg_write_data_o(reg_write_data),
		.cmd_valid_o(frontend_cmd_valid),
		.cmd_data_o(frontend_cmd_data),
		.queue_capacity_i(queue_capacity_internal),
		.queue_capacity_o(queue_capacity),
		.trap_valid_o(trap_valid_o),
		.trap_data_o(trap_data_o),
		.config_state_valid(config_state_valid),
		.config_state(config_state),
		.vme_mtype_valid_o(vme_mtype_valid_o),
		.vme_mtype_data_o(vme_mtype_data_o),
		.vme_mtype_tag_o(vme_mtype_tag_o)
	);
	wire [3:0] remaining_count_cq2rvs;
	always @(*) begin
		if (_sv2v_0)
			;
		if (remaining_count_cq2rvs > (2 * N))
			queue_capacity_internal = 2 * N;
		else
			queue_capacity_internal = remaining_count_cq2rvs;
	end
	wire [633:0] uop_lsu_rvv2lsu;
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 2; i = i + 1)
				begin
					uop_lsu_idx_valid_rvv2lsu[i] = uop_lsu_rvv2lsu[(i * 317) + 284];
					uop_lsu_idx_addr_rvv2lsu[i * 5+:5] = uop_lsu_rvv2lsu[(i * 317) + 283-:5];
					uop_lsu_idx_data_rvv2lsu[i * 128+:128] = uop_lsu_rvv2lsu[(i * 317) + 278-:128];
					uop_lsu_vregfile_valid_rvv2lsu[i] = uop_lsu_rvv2lsu[(i * 317) + 150];
					uop_lsu_vregfile_addr_rvv2lsu[i * 5+:5] = uop_lsu_rvv2lsu[(i * 317) + 149-:5];
					uop_lsu_vregfile_data_rvv2lsu[i * 128+:128] = uop_lsu_rvv2lsu[(i * 317) + 144-:128];
					uop_lsu_v0_valid_rvv2lsu[i] = uop_lsu_rvv2lsu[(i * 317) + 16];
					uop_lsu_v0_data_rvv2lsu[i * 16+:16] = uop_lsu_rvv2lsu[(i * 317) + 15-:16];
				end
		end
	end
	reg [353:0] uop_lsu_lsu2rvv;
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_2
			reg signed [31:0] i;
			for (i = 0; i < 2; i = i + 1)
				begin
					uop_lsu_lsu2rvv[(i * 177) + 139] = uop_lsu_valid_lsu2rvv[i] && !uop_lsu_last_lsu2rvv[i];
					uop_lsu_lsu2rvv[(i * 177) + 138-:5] = uop_lsu_addr_lsu2rvv[i * 5+:5];
					uop_lsu_lsu2rvv[(i * 177) + 133-:128] = uop_lsu_wdata_lsu2rvv[i * 128+:128];
					uop_lsu_lsu2rvv[(i * 177) + 5-:5] = uop_lsu_ff_tail_index_lsu2rvv[i * 5+:5];
					uop_lsu_lsu2rvv[i * 177] = uop_lsu_valid_lsu2rvv[i] && uop_lsu_last_lsu2rvv[i];
					uop_lsu_lsu2rvv[(i * 177) + 176-:32] = 0;
					uop_lsu_lsu2rvv[(i * 177) + 144-:5] = 0;
				end
		end
	end
	wire [3:0] rt_xrf_valid_rvv2rvs;
	wire [291:0] rt_rvs_rvv2rvs;
	reg [3:0] rt_rvs_ready_rvs2rvv;
	always @(*) begin
		if (_sv2v_0)
			;
		rt_rvs_ready_rvs2rvv[0] = async_rd_ready;
		async_rd_valid = rt_xrf_valid_rvv2rvs[0];
		async_rd_addr = rt_rvs_rvv2rvs[36-:5];
		async_rd_data = rt_rvs_rvv2rvs[31-:32];
		begin : sv2v_autoblock_3
			reg signed [31:0] i;
			for (i = 1; i < 4; i = i + 1)
				rt_rvs_ready_rvs2rvv[i] = 0;
		end
	end
	wire [3:0] rvv2rvs_frd_valid;
	wire [127:0] rvv2rvs_frd_pc;
	wire [15:0] rvv2rvs_frd_rob_tag;
	wire [19:0] rvv2rvs_frd_addr;
	wire [127:0] rvv2rvs_frd_data;
	reg [3:0] rvv2rvs_frd_ready;
	always @(*) begin
		if (_sv2v_0)
			;
		rvv2rvs_frd_ready[0] = async_frd_ready;
		begin : sv2v_autoblock_4
			reg signed [31:0] i;
			for (i = 1; i < 4; i = i + 1)
				rvv2rvs_frd_ready[i] = 0;
		end
	end
	assign async_frd_valid = rvv2rvs_frd_valid[0];
	assign async_frd_addr = rvv2rvs_frd_addr[0+:5];
	assign async_frd_data = rvv2rvs_frd_data[0+:32];
	reg wr_vxsat_ready;
	always @(*) begin
		if (_sv2v_0)
			;
		wr_vxsat_ready = 1;
	end
	wire wr_vxsat_valid;
	wire [0:0] wr_vxsat;
	wire rt2fcsr_write_valid;
	wire [4:0] rt2fcsr_write_data;
	reg fcsr2rt_write_ready;
	always @(*) begin
		if (_sv2v_0)
			;
		fcsr2rt_write_ready = 1;
	end
	wire trap_valid_rvs2rvv;
	wire trap_ready_rvv2rvs;
	assign trap_valid_rvs2rvv = flush;
	wire uop_vme2lsu_vld;
	wire [162:0] uop_vme2lsu;
	wire uop_vme2lsu_rdy;
	wire uop_lsu2vme_vld;
	wire [162:0] uop_lsu2vme;
	wire uop_lsu2vme_rdy;
	assign uop_vme2lsu_valid = uop_vme2lsu_vld;
	assign uop_vme2lsu_data = uop_vme2lsu[127-:128];
	assign uop_vme2lsu_rdy = uop_vme2lsu_ready;
	assign uop_lsu2vme_vld = uop_lsu2vme_valid;
	assign uop_lsu2vme[127-:128] = uop_lsu2vme_data;
	assign uop_lsu2vme[162-:32] = 0;
	assign uop_lsu2vme[130-:3] = 0;
	assign uop_lsu2vme_ready = uop_lsu2vme_rdy;
	wire [3:0] insts_ready_cq2rvs;
	wire rvv_backend_idle;
	assign rvv_idle = rvv_backend_idle && (frontend_cmd_valid == 0);

  // backend  |  decode → decode_de2 → dispatch → 并行执行单元 → 写回仲裁 → ROB → retire
	rvv_backend backend(
		.clk(clk),
		.rst_n(rstn),
		.insts_valid_rvs2cq(frontend_cmd_valid),
		.insts_rvs2cq(frontend_cmd_data),
		.insts_ready_cq2rvs(insts_ready_cq2rvs),
		.remaining_count_cq2rvs(remaining_count_cq2rvs),
		.uop_lsu_valid_rvv2lsu(uop_lsu_valid_rvv2lsu),
		.uop_lsu_rvv2lsu(uop_lsu_rvv2lsu),
		.uop_lsu_ready_lsu2rvv(uop_lsu_ready_lsu2rvv),
		.uop_lsu_valid_lsu2rvv(uop_lsu_valid_lsu2rvv),
		.uop_lsu_lsu2rvv(uop_lsu_lsu2rvv),
		.uop_lsu_ready_rvv2lsu(uop_lsu_ready_rvv2lsu),
		.rt_rvs_rvv2rvs(rt_rvs_rvv2rvs),
		.rt_xrf_valid_rvv2rvs(rt_xrf_valid_rvv2rvs),
		.rt_rvs_ready_rvs2rvv(rt_rvs_ready_rvs2rvv),
		.async_frd_valid(rvv2rvs_frd_valid),
		.async_frd_pc(rvv2rvs_frd_pc),
		.async_frd_rob_tag(rvv2rvs_frd_rob_tag),
		.async_frd_addr(rvv2rvs_frd_addr),
		.async_frd_data(rvv2rvs_frd_data),
		.async_frd_ready(rvv2rvs_frd_ready),
		.wr_vxsat_valid(wr_vxsat_valid),
		.wr_vxsat(wr_vxsat),
		.wr_vxsat_ready(wr_vxsat_ready),
		.rt2fcsr_write_valid(rt2fcsr_write_valid),
		.rt2fcsr_write_data(rt2fcsr_write_data),
		.fcsr2rt_write_ready(fcsr2rt_write_ready),
		.trap_valid_rvs2rvv(trap_valid_rvs2rvv),
		.trap_ready_rvv2rvs(trap_ready_rvv2rvs),
		.vcsr_valid(vcsr_valid),
		.vector_csr(vector_csr),
		.vcsr_ready(vcsr_ready),
		.rd_valid_rob2rt_o(rd_valid_rob2rt_o),
		.rvv_idle(rvv_backend_idle),
		.rd_rob2rt_o(rd_rob2rt_o),
		.uop_vme2lsu_vld(uop_vme2lsu_vld),
		.uop_vme2lsu(uop_vme2lsu),
		.uop_vme2lsu_rdy(uop_vme2lsu_rdy),
		.uop_lsu2vme_vld(uop_lsu2vme_vld),
		.uop_lsu2vme(uop_lsu2vme),
		.uop_lsu2vme_rdy(uop_lsu2vme_rdy),
		.vme_lsuflush_vld(1'b0),
		.vme_lsuflush_rdy(),
		.vmeRtVld(vmeRtVld_o),
		.vmeRt(vmeRt_o),
		.vmeRtRdy(vmeRtRdy_i)
	);
	assign wr_vxsat_valid_o = wr_vxsat_valid;
	assign wr_vxsat_o = wr_vxsat;
	assign wr_fflags_valid_o = rt2fcsr_write_valid;
	assign wr_fflags_o = rt2fcsr_write_data;
	initial _sv2v_0 = 0;
endmodule
