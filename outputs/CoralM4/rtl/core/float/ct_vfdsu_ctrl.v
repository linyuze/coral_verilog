// 直接子实例  gated_clk_cell ×7
// CoralNPU M4 | ct_vfdsu_ctrl | SV → Verilog
module ct_vfdsu_ctrl (
	cp0_vfpu_icg_en,
	cp0_yy_clk_en,
	cpurst_b,
	dp_vfdsu_ex1_pipex_sel,
	dp_vfdsu_fdiv_gateclk_issue,
	dp_vfdsu_idu_fdiv_issue,
	ex1_data_clk,
	ex1_double,
	ex1_pipedown,
	ex1_single,
	ex1_half,
	ex1_bfloat,
	ex2_data_clk,
	ex2_pipedown,
	ex2_srt_first_round,
	ex3_data_clk,
	ex3_pipedown,
	forever_cpuclk,
	pad_yy_icg_scan_en,
	pipex_dp_vfdsu_inst_vld,
	rtu_yy_xx_flush,
	srt_ctrl_rem_zero,
	srt_ctrl_skip_srt,
	srt_secd_round,
	srt_sm_on,
	vfdsu_dp_fdiv_busy,
	vfdsu_dp_inst_wb_req,
	vfdsu_ex2_double,
	vfdsu_ex2_single,
	vfdsu_ex2_half,
	vfdsu_ex2_bfloat,
	vfdsu_ifu_debug_ex2_wait,
	vfdsu_ifu_debug_idle,
	vfdsu_ifu_debug_pipe_busy
);
	input wire cp0_vfpu_icg_en;
	input wire cp0_yy_clk_en;
	input wire cpurst_b;
	input wire dp_vfdsu_ex1_pipex_sel;
	input wire dp_vfdsu_fdiv_gateclk_issue;
	input wire dp_vfdsu_idu_fdiv_issue;
	input wire ex1_double;
	input wire ex1_single;
	input wire ex1_half;
	input wire ex1_bfloat;
	input wire forever_cpuclk;
	input wire pad_yy_icg_scan_en;
	input wire rtu_yy_xx_flush;
	input wire srt_ctrl_rem_zero;
	input wire srt_ctrl_skip_srt;
	input wire vfdsu_ex2_double;
	input wire vfdsu_ex2_single;
	input wire vfdsu_ex2_half;
	input wire vfdsu_ex2_bfloat;
	output wire ex1_data_clk;
	output wire ex1_pipedown;
	output wire ex2_data_clk;
	output wire ex2_pipedown;
	output reg ex2_srt_first_round;
	output wire ex3_data_clk;
	output wire ex3_pipedown;
	output wire pipex_dp_vfdsu_inst_vld;
	output wire srt_secd_round;
	output wire srt_sm_on;
	output wire vfdsu_dp_fdiv_busy;
	output wire vfdsu_dp_inst_wb_req;
	output wire vfdsu_ifu_debug_ex2_wait;
	output wire vfdsu_ifu_debug_idle;
	output wire vfdsu_ifu_debug_pipe_busy;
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
	assign ex1_pipedown = dp_vfdsu_ex1_pipex_sel;
	parameter SRT_IDLE = 1'b0;
	parameter SRT_BUSY = 1'b1;
	gated_clk_cell x_srt_sm_clk(
		.clk_in(forever_cpuclk),
		.clk_out(srt_sm_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(srt_sm_clk_en),
		.module_en(cp0_vfpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign srt_sm_clk_en = (srt_cur_state || ex1_pipedown) || rtu_yy_xx_flush;
	always @(posedge srt_sm_clk or negedge cpurst_b)
		if (!cpurst_b)
			srt_cur_state <= SRT_IDLE;
		else if (rtu_yy_xx_flush)
			srt_cur_state <= SRT_IDLE;
		else
			srt_cur_state <= srt_nxt_state;
	always @(ex1_pipedown or srt_last_round or srt_cur_state)
		case (srt_cur_state)
			SRT_IDLE:
				if (ex1_pipedown)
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
	assign srt_sm_on = srt_cur_state;
	assign srt_last_round = ((skip_srt || srt_ctrl_rem_zero) || srt_cnt_zero) && srt_sm_on;
	assign skip_srt = srt_ctrl_skip_srt;
	assign srt_cnt_zero = ~|srt_cnt[4:0];
	always @(posedge srt_sm_clk or negedge cpurst_b)
		if (!cpurst_b)
			srt_cnt[4:0] <= 5'b00000;
		else if (rtu_yy_xx_flush)
			srt_cnt[4:0] <= 5'b00000;
		else if (ex1_pipedown)
			srt_cnt[4:0] <= srt_cnt_ini[4:0];
		else if (srt_sm_on)
			srt_cnt[4:0] <= srt_cnt[4:0] - 5'b00001;
		else
			srt_cnt[4:0] <= srt_cnt[4:0];
	assign srt_cnt_ini[4:0] = (ex1_double ? 5'b01101 : (ex1_single ? 5'b00110 : (ex1_half ? 5'b00011 : 5'b00010)));
	assign ex2_pipedown = srt_last_round && div_st_ex2;
	always @(posedge srt_sm_clk or negedge cpurst_b)
		if (!cpurst_b)
			ex2_srt_first_round <= 1'b0;
		else if (rtu_yy_xx_flush)
			ex2_srt_first_round <= 1'b0;
		else if (ex1_pipedown)
			ex2_srt_first_round <= 1'h1;
		else
			ex2_srt_first_round <= 1'b0;
	always @(posedge srt_sm_clk or negedge cpurst_b)
		if (!cpurst_b)
			ex2_srt_secd_round <= 1'b0;
		else if (rtu_yy_xx_flush)
			ex2_srt_secd_round <= 1'b0;
		else
			ex2_srt_secd_round <= {ex2_srt_secd_round_pre};
	assign srt_secd_round = ex2_srt_secd_round;
	assign ex2_srt_secd_round_pre = srt_sm_on && srt_secd_round_pre;
	assign srt_secd_round_pre = (vfdsu_ex2_double ? srt_cnt[4:0] == 5'b01101 : (vfdsu_ex2_single ? srt_cnt[4:0] == 5'b00110 : (vfdsu_ex2_half ? srt_cnt[4:0] == 5'b00011 : srt_cnt[4:0] == 5'b00010)));
	gated_clk_cell x_ex2_pipe_clk(
		.clk_in(forever_cpuclk),
		.clk_out(ex2_pipe_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(ex2_pipe_clk_en),
		.module_en(cp0_vfpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign ex2_pipe_clk_en = (vfdsu_ex2_vld || vfdsu_ex3_vld) || rtu_yy_xx_flush;
	assign vfdsu_ex2_vld = ex2_pipedown;
	always @(posedge ex2_pipe_clk or negedge cpurst_b)
		if (!cpurst_b)
			vfdsu_ex3_vld <= 1'b0;
		else if (rtu_yy_xx_flush)
			vfdsu_ex3_vld <= 1'b0;
		else if (ex2_pipedown)
			vfdsu_ex3_vld <= 1'b1;
		else
			vfdsu_ex3_vld <= 1'b0;
	assign ex3_pipedown = vfdsu_ex3_vld;
	gated_clk_cell x_ex3_pipe_clk(
		.clk_in(forever_cpuclk),
		.clk_out(ex3_pipe_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(ex3_pipe_clk_en),
		.module_en(cp0_vfpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign ex3_pipe_clk_en = (ex3_pipedown || vfdsu_ex4_vld) || rtu_yy_xx_flush;
	always @(posedge ex3_pipe_clk or negedge cpurst_b)
		if (!cpurst_b)
			vfdsu_ex4_vld <= 1'b0;
		else if (rtu_yy_xx_flush)
			vfdsu_ex4_vld <= 1'b0;
		else if (ex3_pipedown)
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
		.clk_in(forever_cpuclk),
		.clk_out(div_sm_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(div_sm_clk_en),
		.module_en(cp0_vfpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign div_sm_clk_en = dp_vfdsu_fdiv_gateclk_issue || (div_cur_state[3:0] != IDLE);
	always @(posedge div_sm_clk or negedge cpurst_b)
		if (!cpurst_b)
			div_cur_state[3:0] <= IDLE;
		else if (rtu_yy_xx_flush)
			div_cur_state[3:0] <= IDLE;
		else
			div_cur_state[3:0] <= div_next_state[3:0];
	always @(dp_vfdsu_idu_fdiv_issue or dp_vfdsu_ex1_pipex_sel or ex4_pipedown or srt_last_round or div_cur_state[3:0])
		case (div_cur_state[3:0])
			IDLE:
				if (dp_vfdsu_idu_fdiv_issue)
					div_next_state[3:0] = RF;
				else
					div_next_state[3:0] = IDLE;
			RF: div_next_state[3:0] = EX1;
			EX1:
				if (dp_vfdsu_ex1_pipex_sel)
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
				if (dp_vfdsu_idu_fdiv_issue)
					div_next_state[3:0] = RF;
				else
					div_next_state[3:0] = IDLE;
			default: div_next_state[3:0] = IDLE;
		endcase
	assign div_st_ex2 = div_cur_state[3:0] == EX2;
	gated_clk_cell x_ex1_data_clk(
		.clk_in(forever_cpuclk),
		.clk_out(ex1_data_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(ex1_data_clk_en),
		.module_en(cp0_vfpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign ex1_data_clk_en = ex1_pipedown;
	gated_clk_cell x_ex2_data_clk(
		.clk_in(forever_cpuclk),
		.clk_out(ex2_data_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(ex2_data_clk_en),
		.module_en(cp0_vfpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign ex2_data_clk_en = ex2_pipedown;
	gated_clk_cell x_ex3_data_clk(
		.clk_in(forever_cpuclk),
		.clk_out(ex3_data_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(ex3_data_clk_en),
		.module_en(cp0_vfpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign ex3_data_clk_en = ex3_pipedown;
	assign pipex_dp_vfdsu_inst_vld = div_cur_state[3:0] == WB;
	assign vfdsu_dp_inst_wb_req = vfdsu_ex3_vld;
	assign vfdsu_dp_fdiv_busy = div_cur_state[2];
	assign vfdsu_ifu_debug_ex2_wait = 1'b0;
	assign vfdsu_ifu_debug_idle = div_cur_state[3:0] == IDLE;
	assign vfdsu_ifu_debug_pipe_busy = 1'b0;
endmodule
