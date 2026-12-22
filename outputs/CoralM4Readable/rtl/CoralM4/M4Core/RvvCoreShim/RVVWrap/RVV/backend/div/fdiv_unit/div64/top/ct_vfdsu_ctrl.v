// 直接子实例  gated_clk_cell ×7
// CoralNPU M4 | ct_vfdsu_ctrl | SV → Verilog
module ct_vfdsu_ctrl (
	cp0_vfpu_icg_en_i,
	cp0_yy_clk_en_i,
	cpurst_b_i,
	dp_vfdsu_ex1_pipex_sel_i,
	dp_vfdsu_fdiv_gateclk_issue_i,
	dp_vfdsu_idu_fdiv_issue_i,
	ex1_data_clk_o,
	ex1_double_i,
	ex1_pipedown_o,
	ex1_single_i,
	ex1_half_i,
	ex1_bfloat_i,
	ex2_data_clk_o,
	ex2_pipedown_o,
	ex2_srt_first_round_o,
	ex3_data_clk_o,
	ex3_pipedown_o,
	forever_cpuclk_i,
	pad_yy_icg_scan_en_i,
	pipex_dp_vfdsu_inst_vld_o,
	rtu_yy_xx_flush_i,
	srt_ctrl_rem_zero_i,
	srt_ctrl_skip_srt_i,
	srt_secd_round_o,
	srt_sm_on_o,
	vfdsu_dp_fdiv_busy_o,
	vfdsu_dp_inst_wb_req_o,
	vfdsu_ex2_double_i,
	vfdsu_ex2_single_i,
	vfdsu_ex2_half_i,
	vfdsu_ex2_bfloat_i,
	vfdsu_ifu_debug_ex2_wait_o,
	vfdsu_ifu_debug_idle_o,
	vfdsu_ifu_debug_pipe_busy_o
);
	input wire cp0_vfpu_icg_en_i;  // 输入 cp vfpu 时钟门控 使能
	input wire cp0_yy_clk_en_i;  // 输入 cp yy 时钟 使能
	input wire cpurst_b_i;  // 输入 b
	input wire dp_vfdsu_ex1_pipex_sel_i;  // 输入 dp vfdsu ex pipex 选择
	input wire dp_vfdsu_fdiv_gateclk_issue_i;  // 输入 dp vfdsu 浮点除法 发射
	input wire dp_vfdsu_idu_fdiv_issue_i;  // 输入 dp vfdsu idu 浮点除法 发射
	input wire ex1_double_i;  // 输入 ex
	input wire ex1_single_i;  // 输入 ex
	input wire ex1_half_i;  // 输入 ex half
	input wire ex1_bfloat_i;  // 输入 ex
	input wire forever_cpuclk_i;  // 输入 forever_cpuclk
	input wire pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	input wire rtu_yy_xx_flush_i;  // 输入 rtu yy xx 冲刷
	input wire srt_ctrl_rem_zero_i;  // 输入 srt 控制 rem 零
	input wire srt_ctrl_skip_srt_i;  // 输入 srt 控制 skip srt
	input wire vfdsu_ex2_double_i;  // 输入 vfdsu ex
	input wire vfdsu_ex2_single_i;  // 输入 vfdsu ex
	input wire vfdsu_ex2_half_i;  // 输入 vfdsu ex half
	input wire vfdsu_ex2_bfloat_i;  // 输入 vfdsu ex
	output wire ex1_data_clk_o;  // 输出 ex 数据 时钟
	output wire ex1_pipedown_o;  // 输出 ex
	output wire ex2_data_clk_o;  // 输出 ex 数据 时钟
	output wire ex2_pipedown_o;  // 输出 ex
	output reg ex2_srt_first_round_o;  // 输出 ex srt first round
	output wire ex3_data_clk_o;  // 输出 ex 数据 时钟
	output wire ex3_pipedown_o;  // 输出 ex
	output wire pipex_dp_vfdsu_inst_vld_o;  // 输出 pipex dp vfdsu 指令 vld
	output wire srt_secd_round_o;  // 输出 srt secd round
	output wire srt_sm_on_o;  // 输出 srt sm on
	output wire vfdsu_dp_fdiv_busy_o;  // 输出 vfdsu dp 浮点除法 忙
	output wire vfdsu_dp_inst_wb_req_o;  // 输出 vfdsu dp 指令 wb 请求
	output wire vfdsu_ifu_debug_ex2_wait_o;  // 输出 vfdsu ifu 调试 ex wait
	output wire vfdsu_ifu_debug_idle_o;  // 输出 vfdsu ifu 调试 idle
	output wire vfdsu_ifu_debug_pipe_busy_o;  // 输出 vfdsu ifu 调试 pipe 忙
	reg [3:0] div_cur_state;
	reg [3:0] div_next_state;
	reg ex2_srt_secd_round;
	reg [4:0] srt_cnt;
	reg srt_cur_state;
	reg srt_nxt_state;
	reg vfdsu_ex3_vld;
	reg vfdsu_ex4_vld;
	wire div_sm_clk;
	wire div_sm_clk_en;
	wire div_st_ex2;
	wire ex1_data_clk_en;
	wire ex2_data_clk_en;
	wire ex2_pipe_clk;
	wire ex2_pipe_clk_en;
	wire ex2_srt_secd_round_pre;
	wire ex3_data_clk_en;
	wire ex3_pipe_clk;
	wire ex3_pipe_clk_en;
	wire ex4_pipedown;
	wire skip_srt;
	wire [4:0] srt_cnt_ini;
	wire srt_cnt_zero;
	wire srt_last_round;
	wire srt_secd_round_pre;
	wire srt_sm_clk;
	wire srt_sm_clk_en;
	wire vfdsu_ex2_vld;
	assign ex1_pipedown_o = dp_vfdsu_ex1_pipex_sel_i;
	parameter SRT_IDLE = 1'b0;
	parameter SRT_BUSY = 1'b1;
	gated_clk_cell x_srt_sm_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(srt_sm_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(srt_sm_clk_en),
		.module_en_i(cp0_vfpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign srt_sm_clk_en = (srt_cur_state || ex1_pipedown_o) || rtu_yy_xx_flush_i;
	always @(posedge srt_sm_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			srt_cur_state <= SRT_IDLE;
		else if (rtu_yy_xx_flush_i)
			srt_cur_state <= SRT_IDLE;
		else
			srt_cur_state <= srt_nxt_state;
	always @(ex1_pipedown_o or srt_last_round or srt_cur_state)
		case (srt_cur_state)
			SRT_IDLE:
				if (ex1_pipedown_o)
					srt_nxt_state = SRT_BUSY;
				else
					srt_nxt_state = SRT_IDLE;
			SRT_BUSY:
				if (srt_last_round)
					srt_nxt_state = SRT_IDLE;
				else
					srt_nxt_state = SRT_BUSY;
			default: srt_nxt_state = SRT_IDLE;
		endcase
	assign srt_sm_on_o = srt_cur_state;
	assign srt_last_round = ((skip_srt || srt_ctrl_rem_zero_i) || srt_cnt_zero) && srt_sm_on_o;
	assign skip_srt = srt_ctrl_skip_srt_i;
	assign srt_cnt_zero = ~|srt_cnt[4:0];
	always @(posedge srt_sm_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			srt_cnt[4:0] <= 5'b00000;
		else if (rtu_yy_xx_flush_i)
			srt_cnt[4:0] <= 5'b00000;
		else if (ex1_pipedown_o)
			srt_cnt[4:0] <= srt_cnt_ini[4:0];
		else if (srt_sm_on_o)
			srt_cnt[4:0] <= srt_cnt[4:0] - 5'b00001;
		else
			srt_cnt[4:0] <= srt_cnt[4:0];
	assign srt_cnt_ini[4:0] = (ex1_double_i ? 5'b01101 : (ex1_single_i ? 5'b00110 : (ex1_half_i ? 5'b00011 : 5'b00010)));
	assign ex2_pipedown_o = srt_last_round && div_st_ex2;
	always @(posedge srt_sm_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			ex2_srt_first_round_o <= 1'b0;
		else if (rtu_yy_xx_flush_i)
			ex2_srt_first_round_o <= 1'b0;
		else if (ex1_pipedown_o)
			ex2_srt_first_round_o <= 1'h1;
		else
			ex2_srt_first_round_o <= 1'b0;
	always @(posedge srt_sm_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			ex2_srt_secd_round <= 1'b0;
		else if (rtu_yy_xx_flush_i)
			ex2_srt_secd_round <= 1'b0;
		else
			ex2_srt_secd_round <= {ex2_srt_secd_round_pre};
	assign srt_secd_round_o = ex2_srt_secd_round;
	assign ex2_srt_secd_round_pre = srt_sm_on_o && srt_secd_round_pre;
	assign srt_secd_round_pre = (vfdsu_ex2_double_i ? srt_cnt[4:0] == 5'b01101 : (vfdsu_ex2_single_i ? srt_cnt[4:0] == 5'b00110 : (vfdsu_ex2_half_i ? srt_cnt[4:0] == 5'b00011 : srt_cnt[4:0] == 5'b00010)));
	gated_clk_cell x_ex2_pipe_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(ex2_pipe_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(ex2_pipe_clk_en),
		.module_en_i(cp0_vfpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign ex2_pipe_clk_en = (vfdsu_ex2_vld || vfdsu_ex3_vld) || rtu_yy_xx_flush_i;
	assign vfdsu_ex2_vld = ex2_pipedown_o;
	always @(posedge ex2_pipe_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			vfdsu_ex3_vld <= 1'b0;
		else if (rtu_yy_xx_flush_i)
			vfdsu_ex3_vld <= 1'b0;
		else if (ex2_pipedown_o)
			vfdsu_ex3_vld <= 1'b1;
		else
			vfdsu_ex3_vld <= 1'b0;
	assign ex3_pipedown_o = vfdsu_ex3_vld;
	gated_clk_cell x_ex3_pipe_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(ex3_pipe_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(ex3_pipe_clk_en),
		.module_en_i(cp0_vfpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign ex3_pipe_clk_en = (ex3_pipedown_o || vfdsu_ex4_vld) || rtu_yy_xx_flush_i;
	always @(posedge ex3_pipe_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			vfdsu_ex4_vld <= 1'b0;
		else if (rtu_yy_xx_flush_i)
			vfdsu_ex4_vld <= 1'b0;
		else if (ex3_pipedown_o)
			vfdsu_ex4_vld <= 1'b1;
		else
			vfdsu_ex4_vld <= 1'b0;
	assign ex4_pipedown = vfdsu_ex4_vld;
	parameter IDLE = 4'b0000;
	parameter RF = 4'b0100;
	parameter EX1 = 4'b0101;
	parameter EX2 = 4'b0110;
	parameter WB_REQ = 4'b0111;
	parameter WB = 4'b1000;
	gated_clk_cell x_div_sm_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(div_sm_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(div_sm_clk_en),
		.module_en_i(cp0_vfpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign div_sm_clk_en = dp_vfdsu_fdiv_gateclk_issue_i || (div_cur_state[3:0] != IDLE);
	always @(posedge div_sm_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			div_cur_state[3:0] <= IDLE;
		else if (rtu_yy_xx_flush_i)
			div_cur_state[3:0] <= IDLE;
		else
			div_cur_state[3:0] <= div_next_state[3:0];
	always @(dp_vfdsu_idu_fdiv_issue_i or dp_vfdsu_ex1_pipex_sel_i or ex4_pipedown or srt_last_round or div_cur_state[3:0])
		case (div_cur_state[3:0])
			IDLE:
				if (dp_vfdsu_idu_fdiv_issue_i)
					div_next_state[3:0] = RF;
				else
					div_next_state[3:0] = IDLE;
			RF: div_next_state[3:0] = EX1;
			EX1:
				if (dp_vfdsu_ex1_pipex_sel_i)
					div_next_state[3:0] = EX2;
				else
					div_next_state[3:0] = IDLE;
			EX2:
				if (srt_last_round)
					div_next_state[3:0] = WB_REQ;
				else
					div_next_state[3:0] = EX2;
			WB_REQ:
				if (ex4_pipedown)
					div_next_state[3:0] = WB;
				else
					div_next_state[3:0] = WB_REQ;
			WB:
				if (dp_vfdsu_idu_fdiv_issue_i)
					div_next_state[3:0] = RF;
				else
					div_next_state[3:0] = IDLE;
			default: div_next_state[3:0] = IDLE;
		endcase
	assign div_st_ex2 = div_cur_state[3:0] == EX2;
	gated_clk_cell x_ex1_data_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(ex1_data_clk_o),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(ex1_data_clk_en),
		.module_en_i(cp0_vfpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign ex1_data_clk_en = ex1_pipedown_o;
	gated_clk_cell x_ex2_data_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(ex2_data_clk_o),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(ex2_data_clk_en),
		.module_en_i(cp0_vfpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign ex2_data_clk_en = ex2_pipedown_o;
	gated_clk_cell x_ex3_data_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(ex3_data_clk_o),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(ex3_data_clk_en),
		.module_en_i(cp0_vfpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign ex3_data_clk_en = ex3_pipedown_o;
	assign pipex_dp_vfdsu_inst_vld_o = div_cur_state[3:0] == WB;
	assign vfdsu_dp_inst_wb_req_o = vfdsu_ex3_vld;
	assign vfdsu_dp_fdiv_busy_o = div_cur_state[2];
	assign vfdsu_ifu_debug_ex2_wait_o = 1'b0;
	assign vfdsu_ifu_debug_idle_o = div_cur_state[3:0] == IDLE;
	assign vfdsu_ifu_debug_pipe_busy_o = 1'b0;
endmodule
