// frontend 跟踪向量配置并接收指令，backend 完成译码、派发、执行和提交。
// 原始实现  hdl/verilog/rvv/design/RvvCore.sv
// 直接子实例  RvvFrontEnd_B8E96 ×1   rvv_backend ×1
// CoralNPU M4 | RvvCore_AE56B | SV → Verilog
module RvvCore_AE56B (
	clk_i,
	rstn_i,
	vstart_i,
	vstart_valid_i,
	vxrm_i,
	vxsat_i,
	frm_i,
	flush_i,
	lsu_vl_update_valid_i,
	lsu_vl_update_data_i,
	inst_valid_i,
	inst_data_i,
	inst_ready_o,
	reg_read_valid_i,
	reg_read_data_i,
	freg_read_data_i,
	reg_write_valid_o,
	reg_write_addr_o,
	reg_write_data_o,
	async_rd_valid_o,
	async_rd_addr_o,
	async_rd_data_o,
	async_rd_ready_i,
	async_frd_valid_o,
	async_frd_addr_o,
	async_frd_data_o,
	async_frd_ready_i,
	uop_lsu_valid_rvv2lsu_o,
	uop_lsu_idx_valid_rvv2lsu_o,
	uop_lsu_idx_addr_rvv2lsu_o,
	uop_lsu_idx_data_rvv2lsu_o,
	uop_lsu_vregfile_valid_rvv2lsu_o,
	uop_lsu_vregfile_addr_rvv2lsu_o,
	uop_lsu_vregfile_data_rvv2lsu_o,
	uop_lsu_v0_valid_rvv2lsu_o,
	uop_lsu_v0_data_rvv2lsu_o,
	uop_lsu_ready_lsu2rvv_i,
	uop_lsu_valid_lsu2rvv_i,
	uop_lsu_addr_lsu2rvv_i,
	uop_lsu_wdata_lsu2rvv_i,
	uop_lsu_last_lsu2rvv_i,
	uop_lsu_ff_tail_index_lsu2rvv_i,
	uop_lsu_ready_rvv2lsu_o,
	vcsr_valid_o,
	vector_csr_o,
	vcsr_ready_i,
	config_state_valid_o,
	config_state_o,
	vme_mtype_valid_o,
	vme_mtype_data_o,
	vme_mtype_tag_o,
	rvv_idle_o,
	queue_capacity_o,
	rd_rob2rt_o,
	rd_valid_rob2rt_o,
	trap_valid_o,
	trap_data_o,
	wr_vxsat_valid_o,
	wr_vxsat_o,
	wr_fflags_valid_o,
	wr_fflags_o,
	uop_vme2lsu_valid_o,
	uop_vme2lsu_data_o,
	uop_vme2lsu_ready_i,
	uop_lsu2vme_valid_i,
	uop_lsu2vme_data_i,
	uop_lsu2vme_ready_o,
	vmeRtVld_o,
	vmeRt_o,
	vmeRtRdy_i
);
	reg _sv2v_0;
	parameter N = 4;
	parameter CMD_BUFFER_MAX_CAPACITY = 16;
	input clk_i;  // 输入 时钟
	input rstn_i;  // 输入 复位
	input wire [6:0] vstart_i;  // 输入 vstart
	input wire vstart_valid_i;  // 输入 有效
	input wire [1:0] vxrm_i;  // 输入 vxrm
	input wire vxsat_i;  // 输入 vxsat
	input wire [2:0] frm_i;  // 输入 frm
	input wire flush_i;  // 输入 冲刷
	input wire lsu_vl_update_valid_i;  // 输入 访存单元 vl 有效
	input wire [7:0] lsu_vl_update_data_i;  // 输入 访存单元 vl 数据
	input wire [N - 1:0] inst_valid_i;  // 输入 指令 有效
	input wire [(N * 63) - 1:0] inst_data_i;  // 输入 指令 数据
	output wire [N - 1:0] inst_ready_o;  // 输出 指令 就绪
	input wire [(2 * N) - 1:0] reg_read_valid_i;  // 输入 reg 读 有效
	input wire [((2 * N) * 32) - 1:0] reg_read_data_i;  // 输入 reg 读 数据
	input wire [(N * 32) - 1:0] freg_read_data_i;  // 输入 浮点寄存器堆 读 数据
	output wire [N - 1:0] reg_write_valid_o;  // 输出 reg 写 有效
	output wire [(N * 5) - 1:0] reg_write_addr_o;  // 输出 reg 写 地址
	output wire [(N * 32) - 1:0] reg_write_data_o;  // 输出 reg 写 数据
	output reg async_rd_valid_o;  // 输出 async 读 有效
	output reg [4:0] async_rd_addr_o;  // 输出 async 读 地址
	output reg [31:0] async_rd_data_o;  // 输出 async 读 数据
	input wire async_rd_ready_i;  // 输入 async 读 就绪
	output wire async_frd_valid_o;  // 输出 async frd 有效
	output wire [4:0] async_frd_addr_o;  // 输出 async frd 地址
	output wire [31:0] async_frd_data_o;  // 输出 async frd 数据
	input wire async_frd_ready_i;  // 输入 async frd 就绪
	output wire [1:0] uop_lsu_valid_rvv2lsu_o;  // 输出 uop 访存单元 有效 rvv 访存单元
	output reg [1:0] uop_lsu_idx_valid_rvv2lsu_o;  // 输出 uop 访存单元 索引 有效 rvv 访存单元
	output reg [9:0] uop_lsu_idx_addr_rvv2lsu_o;  // 输出 uop 访存单元 索引 地址 rvv 访存单元
	output reg [255:0] uop_lsu_idx_data_rvv2lsu_o;  // 输出 uop 访存单元 索引 数据 rvv 访存单元
	output reg [1:0] uop_lsu_vregfile_valid_rvv2lsu_o;  // 输出 uop 访存单元 有效 rvv 访存单元
	output reg [9:0] uop_lsu_vregfile_addr_rvv2lsu_o;  // 输出 uop 访存单元 地址 rvv 访存单元
	output reg [255:0] uop_lsu_vregfile_data_rvv2lsu_o;  // 输出 uop 访存单元 数据 rvv 访存单元
	output reg [1:0] uop_lsu_v0_valid_rvv2lsu_o;  // 输出 uop 访存单元 v 有效 rvv 访存单元
	output reg [31:0] uop_lsu_v0_data_rvv2lsu_o;  // 输出 uop 访存单元 v 数据 rvv 访存单元
	input wire [1:0] uop_lsu_ready_lsu2rvv_i;  // 输入 uop 访存单元 就绪 访存单元 rvv
	input wire [1:0] uop_lsu_valid_lsu2rvv_i;  // 输入 uop 访存单元 有效 访存单元 rvv
	input wire [9:0] uop_lsu_addr_lsu2rvv_i;  // 输入 uop 访存单元 地址 访存单元 rvv
	input wire [255:0] uop_lsu_wdata_lsu2rvv_i;  // 输入 uop 访存单元 wdata 访存单元 rvv
	input wire [1:0] uop_lsu_last_lsu2rvv_i;  // 输入 uop 访存单元 末拍 访存单元 rvv
	input wire [9:0] uop_lsu_ff_tail_index_lsu2rvv_i;  // 输入 uop 访存单元 ff tail 索引 访存单元 rvv
	output wire [1:0] uop_lsu_ready_rvv2lsu_o;  // 输出 uop 访存单元 就绪 rvv 访存单元
	output wire vcsr_valid_o;  // 输出 vcsr 有效
	output wire [52:0] vector_csr_o;  // 输出 向量 控制状态寄存器
	input vcsr_ready_i;  // 输入 vcsr 就绪
	output wire config_state_valid_o;  // 输出 配置 state 有效
	output wire [52:0] config_state_o;  // 输出 配置 state
	output wire [N - 1:0] vme_mtype_valid_o;  // 输出 矩阵单元 mtype 有效
	output wire [(N * 32) - 1:0] vme_mtype_data_o;  // 输出 矩阵单元 mtype 数据
	output wire [(N * 4) - 1:0] vme_mtype_tag_o;  // 输出 矩阵单元 mtype 标签
	output wire rvv_idle_o;  // 输出 rvv idle
	output wire [$clog2((2 * N) + 1) - 1:0] queue_capacity_o;  // 输出 队列
	output wire [((4 + 3'd2) * 356) - 1:0] rd_rob2rt_o;  // 输出 读 rob rt
	output wire [(4 + 3'd2) - 1:0] rd_valid_rob2rt_o;  // 输出 读 有效 rob rt
	output wire trap_valid_o;  // 输出 陷阱 有效
	output wire [62:0] trap_data_o;  // 输出 陷阱 数据
	output wire wr_vxsat_valid_o;  // 输出 写 vxsat 有效
	output wire [0:0] wr_vxsat_o;  // 输出 写 vxsat
	output wire wr_fflags_valid_o;  // 输出 写 有效
	output wire [4:0] wr_fflags_o;  // 输出 写
	output wire uop_vme2lsu_valid_o;  // 输出 uop 矩阵单元 访存单元 有效
	output wire [127:0] uop_vme2lsu_data_o;  // 输出 uop 矩阵单元 访存单元 数据
	input wire uop_vme2lsu_ready_i;  // 输入 uop 矩阵单元 访存单元 就绪
	input wire uop_lsu2vme_valid_i;  // 输入 uop 访存单元 矩阵单元 有效
	input wire [127:0] uop_lsu2vme_data_i;  // 输入 uop 访存单元 矩阵单元 数据
	output wire uop_lsu2vme_ready_o;  // 输出 uop 访存单元 矩阵单元 就绪
	output wire vmeRtVld_o;  // 输出 vmeRtVld
	output wire [8241:0] vmeRt_o;  // 输出 vmeRt
	input wire vmeRtRdy_i;  // 输入 vmeRtRdy
	wire [N - 1:0] frontend_cmd_valid;
	wire [(N * 148) - 1:0] frontend_cmd_data;
	reg [$clog2((2 * N) + 1) - 1:0] queue_capacity_internal;

  // frontend  |  跟踪 vtype、vl 和指令接收状态，将配置与对应向量指令一同送出
	RvvFrontEnd_B8E96 #(.N(N)) frontend(
		.clk_i(clk_i),
		.rstn_i(rstn_i),
		.vstart_i(vstart_i),
		.vstart_valid_i(vstart_valid_i),
		.vxrm_i(vxrm_i),
		.vxsat_i(vxsat_i),
		.frm_i(frm_i),
		.flush_i(flush_i),
		.lsu_vl_update_valid_i(lsu_vl_update_valid_i),
		.lsu_vl_update_data_i(lsu_vl_update_data_i),
		.inst_valid_i(inst_valid_i),
		.inst_data_i(inst_data_i),
		.inst_ready_o(inst_ready_o),
		.reg_read_valid_i(reg_read_valid_i),
		.reg_read_data_i(reg_read_data_i),
		.freg_read_data_i(freg_read_data_i),
		.reg_write_valid_o(reg_write_valid_o),
		.reg_write_addr_o(reg_write_addr_o),
		.reg_write_data_o(reg_write_data_o),
		.cmd_valid_o(frontend_cmd_valid),
		.cmd_data_o(frontend_cmd_data),
		.queue_capacity_i(queue_capacity_internal),
		.queue_capacity_o(queue_capacity_o),
		.trap_valid_o(trap_valid_o),
		.trap_data_o(trap_data_o),
		.config_state_valid_o(config_state_valid_o),
		.config_state_o(config_state_o),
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
					uop_lsu_idx_valid_rvv2lsu_o[i] = uop_lsu_rvv2lsu[(i * 317) + 284];
					uop_lsu_idx_addr_rvv2lsu_o[i * 5+:5] = uop_lsu_rvv2lsu[(i * 317) + 283-:5];
					uop_lsu_idx_data_rvv2lsu_o[i * 128+:128] = uop_lsu_rvv2lsu[(i * 317) + 278-:128];
					uop_lsu_vregfile_valid_rvv2lsu_o[i] = uop_lsu_rvv2lsu[(i * 317) + 150];
					uop_lsu_vregfile_addr_rvv2lsu_o[i * 5+:5] = uop_lsu_rvv2lsu[(i * 317) + 149-:5];
					uop_lsu_vregfile_data_rvv2lsu_o[i * 128+:128] = uop_lsu_rvv2lsu[(i * 317) + 144-:128];
					uop_lsu_v0_valid_rvv2lsu_o[i] = uop_lsu_rvv2lsu[(i * 317) + 16];
					uop_lsu_v0_data_rvv2lsu_o[i * 16+:16] = uop_lsu_rvv2lsu[(i * 317) + 15-:16];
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
					uop_lsu_lsu2rvv[(i * 177) + 139] = uop_lsu_valid_lsu2rvv_i[i] && !uop_lsu_last_lsu2rvv_i[i];
					uop_lsu_lsu2rvv[(i * 177) + 138-:5] = uop_lsu_addr_lsu2rvv_i[i * 5+:5];
					uop_lsu_lsu2rvv[(i * 177) + 133-:128] = uop_lsu_wdata_lsu2rvv_i[i * 128+:128];
					uop_lsu_lsu2rvv[(i * 177) + 5-:5] = uop_lsu_ff_tail_index_lsu2rvv_i[i * 5+:5];
					uop_lsu_lsu2rvv[i * 177] = uop_lsu_valid_lsu2rvv_i[i] && uop_lsu_last_lsu2rvv_i[i];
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
		rt_rvs_ready_rvs2rvv[0] = async_rd_ready_i;
		async_rd_valid_o = rt_xrf_valid_rvv2rvs[0];
		async_rd_addr_o = rt_rvs_rvv2rvs[36-:5];
		async_rd_data_o = rt_rvs_rvv2rvs[31-:32];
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
		rvv2rvs_frd_ready[0] = async_frd_ready_i;
		begin : sv2v_autoblock_4
			reg signed [31:0] i;
			for (i = 1; i < 4; i = i + 1)
				rvv2rvs_frd_ready[i] = 0;
		end
	end
	assign async_frd_valid_o = rvv2rvs_frd_valid[0];
	assign async_frd_addr_o = rvv2rvs_frd_addr[0+:5];
	assign async_frd_data_o = rvv2rvs_frd_data[0+:32];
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
	assign trap_valid_rvs2rvv = flush_i;
	wire uop_vme2lsu_vld;
	wire [162:0] uop_vme2lsu;
	wire uop_vme2lsu_rdy;
	wire uop_lsu2vme_vld;
	wire [162:0] uop_lsu2vme;
	wire uop_lsu2vme_rdy;
	assign uop_vme2lsu_valid_o = uop_vme2lsu_vld;
	assign uop_vme2lsu_data_o = uop_vme2lsu[127-:128];
	assign uop_vme2lsu_rdy = uop_vme2lsu_ready_i;
	assign uop_lsu2vme_vld = uop_lsu2vme_valid_i;
	assign uop_lsu2vme[127-:128] = uop_lsu2vme_data_i;
	assign uop_lsu2vme[162-:32] = 0;
	assign uop_lsu2vme[130-:3] = 0;
	assign uop_lsu2vme_ready_o = uop_lsu2vme_rdy;
	wire [3:0] insts_ready_cq2rvs;
	wire rvv_backend_idle;
	assign rvv_idle_o = rvv_backend_idle && (frontend_cmd_valid == 0);

  // backend  |  decode → decode_de2 → dispatch → 并行执行单元 → 写回仲裁 → ROB → retire
	rvv_backend backend(
		.clk_i(clk_i),
		.rst_n_i(rstn_i),
		.insts_valid_rvs2cq_i(frontend_cmd_valid),
		.insts_rvs2cq_i(frontend_cmd_data),
		.insts_ready_cq2rvs_o(insts_ready_cq2rvs),
		.remaining_count_cq2rvs_o(remaining_count_cq2rvs),
		.uop_lsu_valid_rvv2lsu_o(uop_lsu_valid_rvv2lsu_o),
		.uop_lsu_rvv2lsu_o(uop_lsu_rvv2lsu),
		.uop_lsu_ready_lsu2rvv_i(uop_lsu_ready_lsu2rvv_i),
		.uop_lsu_valid_lsu2rvv_i(uop_lsu_valid_lsu2rvv_i),
		.uop_lsu_lsu2rvv_i(uop_lsu_lsu2rvv),
		.uop_lsu_ready_rvv2lsu_o(uop_lsu_ready_rvv2lsu_o),
		.rt_rvs_rvv2rvs_o(rt_rvs_rvv2rvs),
		.rt_xrf_valid_rvv2rvs_o(rt_xrf_valid_rvv2rvs),
		.rt_rvs_ready_rvs2rvv_i(rt_rvs_ready_rvs2rvv),
		.async_frd_valid_o(rvv2rvs_frd_valid),
		.async_frd_pc_o(rvv2rvs_frd_pc),
		.async_frd_rob_tag_o(rvv2rvs_frd_rob_tag),
		.async_frd_addr_o(rvv2rvs_frd_addr),
		.async_frd_data_o(rvv2rvs_frd_data),
		.async_frd_ready_i(rvv2rvs_frd_ready),
		.wr_vxsat_valid_o(wr_vxsat_valid),
		.wr_vxsat_o(wr_vxsat),
		.wr_vxsat_ready_i(wr_vxsat_ready),
		.rt2fcsr_write_valid_o(rt2fcsr_write_valid),
		.rt2fcsr_write_data_o(rt2fcsr_write_data),
		.fcsr2rt_write_ready_i(fcsr2rt_write_ready),
		.trap_valid_rvs2rvv_i(trap_valid_rvs2rvv),
		.trap_ready_rvv2rvs_o(trap_ready_rvv2rvs),
		.vcsr_valid_o(vcsr_valid_o),
		.vector_csr_o(vector_csr_o),
		.vcsr_ready_i(vcsr_ready_i),
		.rd_valid_rob2rt_o(rd_valid_rob2rt_o),
		.rvv_idle_o(rvv_backend_idle),
		.rd_rob2rt_o(rd_rob2rt_o),
		.uop_vme2lsu_vld_o(uop_vme2lsu_vld),
		.uop_vme2lsu_o(uop_vme2lsu),
		.uop_vme2lsu_rdy_i(uop_vme2lsu_rdy),
		.uop_lsu2vme_vld_i(uop_lsu2vme_vld),
		.uop_lsu2vme_i(uop_lsu2vme),
		.uop_lsu2vme_rdy_o(uop_lsu2vme_rdy),
		.vme_lsuflush_vld_i(1'b0),
		.vme_lsuflush_rdy_o(),
		.vmeRtVld_o(vmeRtVld_o),
		.vmeRt_o(vmeRt_o),
		.vmeRtRdy_i(vmeRtRdy_i)
	);
	assign wr_vxsat_valid_o = wr_vxsat_valid;
	assign wr_vxsat_o = wr_vxsat;
	assign wr_fflags_valid_o = rt2fcsr_write_valid;
	assign wr_fflags_o = rt2fcsr_write_data;
	initial _sv2v_0 = 0;
endmodule
