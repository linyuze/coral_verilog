// 按序分配指令位置，收集各执行单元返回的结果，再交给提交端。
// 原始实现  hdl/verilog/rvv/design/rvv_backend_rob.sv
// 直接子实例  multi_fifo_9C7A4 ×1   multi_fifo_1BD41 ×1   dff ×1
// CoralNPU M4 | rvv_backend_rob | SV → Verilog
module rvv_backend_rob (
	clk_i,
	rst_n_i,
	uop_valid_dp2rob_i,
	uop_dp2rob_i,
	uop_ready_rob2dp_o,
	rob_empty_o,
	rob_entry_rob2dp_o,
	wr_valid_pu2rob_i,
	wr_pu2rob_i,
	ff_tail_index_i,
	rd_valid_rob2rt_o,
	rd_rob2rt_o,
	rd_ready_rt2rob_i,
	rob_entry_rob2rt_o,
	uop_rob2dp_o,
	vme_lsuflush_vld_i,
	vme_lsuflush_rdy_o,
	trap_valid_rmp2rob_i,
	trap_rob_entry_rmp2rob_i,
	trap_ready_rob2rmp_o,
	trap_valid_rvs2rvv_i,
	trap_ready_rvv2rvs_o,
	trap_flush_rvv_o
);
	reg _sv2v_0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [2:0] uop_valid_dp2rob_i;  // 输入 uop 有效 dp rob
	input wire [392:0] uop_dp2rob_i;  // 输入 uop dp rob
	output wire [2:0] uop_ready_rob2dp_o;  // 输出 uop 就绪 rob dp
	output wire rob_empty_o;  // 输出 rob 空
	output wire [3:0] rob_entry_rob2dp_o;  // 输出 rob 表项 rob dp
	input wire [3:0] wr_valid_pu2rob_i;  // 输入 写 有效 pu rob
	input wire [1043:0] wr_pu2rob_i;  // 输入 写 pu rob
	input wire [19:0] ff_tail_index_i;  // 输入 ff tail 索引
	output wire [3:0] rd_valid_rob2rt_o;  // 输出 读 有效 rob rt
	output reg [1423:0] rd_rob2rt_o;  // 输出 读 rob rt
	input wire [3:0] rd_ready_rt2rob_i;  // 输入 读 就绪 rt rob
	output wire [3:0] rob_entry_rob2rt_o;  // 输出 rob 表项 rob rt
	output reg [4063:0] uop_rob2dp_o;  // 输出 uop rob dp
	input wire vme_lsuflush_vld_i;  // 输入 矩阵单元 vld
	output wire vme_lsuflush_rdy_o;  // 输出 矩阵单元 rdy
	input wire trap_valid_rmp2rob_i;  // 输入 陷阱 有效 rmp rob
	input wire [3:0] trap_rob_entry_rmp2rob_i;  // 输入 陷阱 rob 表项 rmp rob
	output wire trap_ready_rob2rmp_o;  // 输出 陷阱 就绪 rob rmp
	input wire trap_valid_rvs2rvv_i;  // 输入 陷阱 有效 rvs rvv
	output wire trap_ready_rvv2rvs_o;  // 输出 陷阱 就绪 rvv rvs
	output wire trap_flush_rvv_o;  // 输出 陷阱 冲刷 rvv
	wire trap_in;
	wire is_trapping;
	wire [523:0] uop_rob2rt;
	wire [3:0] uop_valid_rob2rt;
	wire [2095:0] alluop_info;
	wire [15:0] entry_valid;
	wire [3:0] uop_wptr;
	wire [3:0] uop_rptr;
	reg [4191:0] res_mem;
	reg [15:0] uop_done;
	reg [15:0] trap_flag;
	wire [3:0] wind_uop_wptr [15:0];
	wire [3:0] wind_uop_rptr [15:0];
	multi_fifo_9C7A4 #(
		.M(3),
		.N(4),
		.DEPTH(16),
		.ASYNC_RSTN(1'b1),
		.CHAOS_PUSH(1'b1),
		.FULL_PUSH(1'b1)
	) u_uop_info_fifo(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(uop_valid_dp2rob_i),
		.pushRdy_o(uop_ready_rob2dp_o),
		.datain_i(uop_dp2rob_i),
		.pop_i(rd_valid_rob2rt_o & rd_ready_rt2rob_i),
		.dataout_o(uop_rob2rt),
		.full_o(),
		.almost_full_o(),
		.empty_o(rob_empty_o),
		.almost_empty_o(),
		.clear_i(trap_flush_rvv_o),
		.fifo_data_o(alluop_info),
		.wptr_o(uop_wptr),
		.rptr_o(uop_rptr),
		.entry_count_o()
	);
	assign rob_entry_rob2dp_o = uop_wptr;
	multi_fifo_1BD41 #(
		.M(3),
		.N(4),
		.DEPTH(16),
		.POP_CLEAR(1'b1),
		.ASYNC_RSTN(1'b1),
		.CHAOS_PUSH(1'b1),
		.FULL_PUSH(1'b1)
	) u_uop_valid_fifo(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.push_i(uop_valid_dp2rob_i),
		.pushRdy_o(),
		.datain_i(uop_valid_dp2rob_i),
		.pop_i(rd_valid_rob2rt_o & rd_ready_rt2rob_i),
		.dataout_o(uop_valid_rob2rt),
		.full_o(),
		.almost_full_o(),
		.empty_o(),
		.almost_empty_o(),
		.clear_i(trap_flush_rvv_o),
		.fifo_data_o(entry_valid),
		.wptr_o(),
		.rptr_o(),
		.entry_count_o()
	);
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			res_mem <= 'b0;
		else begin : sv2v_autoblock_1
			reg signed [31:0] k;
			for (k = 0; k < 4; k = k + 1)
				if (wr_valid_pu2rob_i[k]) begin
					res_mem[(wr_pu2rob_i[(k * 261) + 228-:4] * 262) + 261-:32] <= wr_pu2rob_i[(k * 261) + 260-:32];
					res_mem[(wr_pu2rob_i[(k * 261) + 228-:4] * 262) + 229] <= wr_pu2rob_i[(k * 261) + 96];
					res_mem[(wr_pu2rob_i[(k * 261) + 228-:4] * 262) + 228-:128] <= wr_pu2rob_i[(k * 261) + 224-:128];
					res_mem[(wr_pu2rob_i[(k * 261) + 228-:4] * 262) + 100-:5] <= ff_tail_index_i[k * 5+:5];
					res_mem[(wr_pu2rob_i[(k * 261) + 228-:4] * 262) + 95-:16] <= wr_pu2rob_i[(k * 261) + 95-:16];
					res_mem[(wr_pu2rob_i[(k * 261) + 228-:4] * 262) + 79-:80] <= wr_pu2rob_i[(k * 261) + 79-:80];
				end
		end
	genvar _gv_i_52;
	generate
		for (_gv_i_52 = 0; _gv_i_52 < 16; _gv_i_52 = _gv_i_52 + 1) begin : gen_wind_uop_ptr
			localparam i = _gv_i_52;
			assign wind_uop_rptr[i] = uop_rptr + i;
			assign wind_uop_wptr[i] = uop_wptr + i;
		end
	endgenerate
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			uop_done <= 1'sb0;
		else if (trap_flush_rvv_o)
			uop_done <= 1'sb0;
		else begin
			begin : sv2v_autoblock_2
				reg signed [31:0] k;
				for (k = 0; k < 4; k = k + 1)
					if (rd_valid_rob2rt_o[k] && rd_ready_rt2rob_i[k])
						uop_done[wind_uop_rptr[k]] <= 1'b0;
			end
			begin : sv2v_autoblock_3
				reg signed [31:0] k;
				for (k = 0; k < 4; k = k + 1)
					if (wr_valid_pu2rob_i[k])
						uop_done[wr_pu2rob_i[(k * 261) + 228-:4]] <= 1'b1;
			end
		end
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i)
			trap_flag <= 1'sb0;
		else if (trap_flush_rvv_o)
			trap_flag <= 1'sb0;
		else if (trap_valid_rmp2rob_i & trap_ready_rob2rmp_o)
			trap_flag[trap_rob_entry_rmp2rob_i] <= 1'b1;
	assign trap_ready_rob2rmp_o = 1'b1;
	wire [79:0] rt_ff_tail_index;
	wire [255:0] rt_ff_strobe;
	wire [15:0] is_ff;
	genvar _gv_i_53;
	generate
		for (_gv_i_53 = 0; _gv_i_53 < 16; _gv_i_53 = _gv_i_53 + 1) begin : genblk2
			localparam i = _gv_i_53;
			assign rt_ff_tail_index[i * 5+:5] = res_mem[(wind_uop_rptr[i] * 262) + 100-:5];
			assign is_ff[i] = alluop_info[(i * 131) + 54];
			assign rt_ff_strobe[i * 16+:16] = ~(16'b1111111111111111 << rt_ff_tail_index[i * 5+:5]);
		end
	endgenerate
	genvar _gv_i_54;
	generate
		for (_gv_i_54 = 0; _gv_i_54 < 4; _gv_i_54 = _gv_i_54 + 1) begin : gen_rob2rt
			localparam i = _gv_i_54;
			if (i == 0) begin : gen_0
				assign rd_valid_rob2rt_o[0] = uop_valid_rob2rt[0] & (uop_done[wind_uop_rptr[0]] | trap_flag[wind_uop_rptr[i]]);
			end
			else begin : gen_i
				assign rd_valid_rob2rt_o[i] = ((uop_valid_rob2rt[i] & uop_done[wind_uop_rptr[i]]) & rd_valid_rob2rt_o[i - 1]) & ~trap_flag[wind_uop_rptr[i] - 1'b1];
			end
			wire [32:1] sv2v_tmp_27B16;
			assign sv2v_tmp_27B16 = uop_rob2rt[(i * 131) + 130-:32];
			always @(*) rd_rob2rt_o[(i * 356) + 355-:32] = sv2v_tmp_27B16;
			wire [4:1] sv2v_tmp_36789;
			assign sv2v_tmp_36789 = uop_rob2rt[(i * 131) + 98-:4];
			always @(*) rd_rob2rt_o[(i * 356) + 323-:4] = sv2v_tmp_36789;
			wire [1:1] sv2v_tmp_C4566;
			assign sv2v_tmp_C4566 = uop_rob2rt[(i * 131) + 94];
			always @(*) rd_rob2rt_o[(i * 356) + 319] = sv2v_tmp_C4566;
			wire [1:1] sv2v_tmp_5D7B7;
			assign sv2v_tmp_5D7B7 = uop_rob2rt[i * 131];
			always @(*) rd_rob2rt_o[(i * 356) + 318] = sv2v_tmp_5D7B7;
			wire [1:1] sv2v_tmp_38423;
			assign sv2v_tmp_38423 = res_mem[(wind_uop_rptr[i] * 262) + 229] & uop_done[wind_uop_rptr[i]];
			always @(*) rd_rob2rt_o[(i * 356) + 317] = sv2v_tmp_38423;
			wire [5:1] sv2v_tmp_9A114;
			assign sv2v_tmp_9A114 = uop_rob2rt[(i * 131) + 93-:5];
			always @(*) rd_rob2rt_o[(i * 356) + 316-:5] = sv2v_tmp_9A114;
			wire [128:1] sv2v_tmp_2F4BB;
			assign sv2v_tmp_2F4BB = res_mem[(wind_uop_rptr[i] * 262) + 228-:128];
			always @(*) rd_rob2rt_o[(i * 356) + 311-:128] = sv2v_tmp_2F4BB;
			wire [2:1] sv2v_tmp_23FF0;
			assign sv2v_tmp_23FF0 = uop_rob2rt[(i * 131) + 88-:2];
			always @(*) rd_rob2rt_o[(i * 356) + 183-:2] = sv2v_tmp_23FF0;
			wire [1:1] sv2v_tmp_63D36;
			assign sv2v_tmp_63D36 = trap_flag[wind_uop_rptr[i]];
			always @(*) rd_rob2rt_o[(i * 356) + 149] = sv2v_tmp_63D36;
			wire [53:1] sv2v_tmp_05F93;
			assign sv2v_tmp_05F93 = uop_rob2rt[(i * 131) + 53-:53];
			always @(*) rd_rob2rt_o[(i * 356) + 148-:53] = sv2v_tmp_05F93;
			wire [16:1] sv2v_tmp_8B8D4;
			assign sv2v_tmp_8B8D4 = res_mem[(wind_uop_rptr[i] * 262) + 95-:16];
			always @(*) rd_rob2rt_o[(i * 356) + 95-:16] = sv2v_tmp_8B8D4;
			wire [80:1] sv2v_tmp_8E5E4;
			assign sv2v_tmp_8E5E4 = res_mem[(wind_uop_rptr[i] * 262) + 79-:80];
			always @(*) rd_rob2rt_o[(i * 356) + 79-:80] = sv2v_tmp_8E5E4;
			always @(*) begin
				if (_sv2v_0)
					;
				begin : sv2v_autoblock_4
					reg signed [31:0] j;
					for (j = 0; j < 16; j = j + 1)
						rd_rob2rt_o[(i * 356) + (150 + (j * 2))+:2] = (is_ff[i] && !rt_ff_strobe[(i * 16) + j] ? 2'b01 : uop_rob2rt[(i * 131) + (55 + (j * 2))+:2]);
				end
			end
		end
	endgenerate
	assign rob_entry_rob2rt_o = uop_rptr;
	assign trap_in = (((uop_valid_rob2rt[0] & rd_rob2rt_o[149]) & rd_ready_rt2rob_i[0]) || vme_lsuflush_vld_i) || trap_valid_rvs2rvv_i;
	dff regTrapFlush(
		.q_o(is_trapping),
		.d_i(trap_in & !is_trapping),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	assign trap_flush_rvv_o = trap_in || is_trapping;
	assign trap_ready_rvv2rvs_o = is_trapping;
	assign vme_lsuflush_rdy_o = is_trapping;
	genvar _gv_i_55;
	generate
		for (_gv_i_55 = 0; _gv_i_55 < 16; _gv_i_55 = _gv_i_55 + 1) begin : gen_rob2dp
			localparam i = _gv_i_55;
			wire [32:1] sv2v_tmp_6054A;
			assign sv2v_tmp_6054A = alluop_info[(i * 131) + 130-:32];
			always @(*) uop_rob2dp_o[(i * 254) + 253-:32] = sv2v_tmp_6054A;
			wire [1:1] sv2v_tmp_FDDA7;
			assign sv2v_tmp_FDDA7 = entry_valid[i];
			always @(*) uop_rob2dp_o[(i * 254) + 221] = sv2v_tmp_FDDA7;
			wire [1:1] sv2v_tmp_9E4E8;
			assign sv2v_tmp_9E4E8 = res_mem[(wind_uop_rptr[i] * 262) + 229] & uop_done[wind_uop_rptr[i]];
			always @(*) uop_rob2dp_o[(i * 254) + 220] = sv2v_tmp_9E4E8;
			wire [5:1] sv2v_tmp_23D61;
			assign sv2v_tmp_23D61 = alluop_info[(i * 131) + 93-:5];
			always @(*) uop_rob2dp_o[(i * 254) + 219-:5] = sv2v_tmp_23D61;
			wire [2:1] sv2v_tmp_9EA36;
			assign sv2v_tmp_9EA36 = alluop_info[(i * 131) + 88-:2];
			always @(*) uop_rob2dp_o[(i * 254) + 214-:2] = sv2v_tmp_9EA36;
			wire [128:1] sv2v_tmp_86FD5;
			assign sv2v_tmp_86FD5 = res_mem[(wind_uop_rptr[i] * 262) + 228-:128];
			always @(*) uop_rob2dp_o[(i * 254) + 212-:128] = sv2v_tmp_86FD5;
			wire [53:1] sv2v_tmp_6E61F;
			assign sv2v_tmp_6E61F = alluop_info[(i * 131) + 53-:53];
			always @(*) uop_rob2dp_o[(i * 254) + 52-:53] = sv2v_tmp_6E61F;
			always @(*) begin
				if (_sv2v_0)
					;
				begin : sv2v_autoblock_5
					reg signed [31:0] j;
					for (j = 0; j < 16; j = j + 1)
						uop_rob2dp_o[(i * 254) + (53 + (j * 2))+:2] = (is_ff[i] && !rt_ff_strobe[(i * 16) + j] ? 2'b01 : alluop_info[(i * 131) + (55 + (j * 2))+:2]);
				end
			end
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
