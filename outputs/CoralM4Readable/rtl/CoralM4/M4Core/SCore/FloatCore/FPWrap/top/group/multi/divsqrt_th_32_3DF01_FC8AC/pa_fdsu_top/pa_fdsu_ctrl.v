// 直接子实例  gated_clk_cell ×4
// CoralNPU M4 | pa_fdsu_ctrl | SV → Verilog
module pa_fdsu_ctrl (
	cp0_fpu_icg_en,
	cp0_yy_clk_en,
	cpurst_b,
	ctrl_fdsu_ex1_sel,
	ctrl_xx_ex1_cmplt_dp,
	ctrl_xx_ex1_inst_vld,
	ctrl_xx_ex1_stall,
	ctrl_xx_ex1_warm_up,
	ctrl_xx_ex2_warm_up,
	ctrl_xx_ex3_warm_up,
	ex1_div,
	ex1_expnt_adder_op0,
	ex1_of_result_lfn,
	ex1_op0_id,
	ex1_op0_norm,
	ex1_op1_id_vld,
	ex1_op1_norm,
	ex1_op1_sel,
	ex1_oper_id_expnt,
	ex1_oper_id_expnt_f,
	ex1_pipedown,
	ex1_pipedown_gate,
	ex1_result_sign,
	ex1_rm,
	ex1_save_op0,
	ex1_save_op0_gate,
	ex1_sqrt,
	ex1_srt_skip,
	ex2_expnt_adder_op0,
	ex2_of,
	ex2_pipe_clk,
	ex2_pipedown,
	ex2_potnt_of,
	ex2_potnt_uf,
	ex2_result_inf,
	ex2_result_lfn,
	ex2_rslt_denorm,
	ex2_srt_expnt_rst,
	ex2_srt_first_round,
	ex2_uf,
	ex2_uf_srt_skip,
	ex3_expnt_adjust_result,
	ex3_pipedown,
	ex3_rslt_denorm,
	fdsu_ex1_sel,
	fdsu_fpu_debug_info,
	fdsu_fpu_ex1_cmplt,
	fdsu_fpu_ex1_cmplt_dp,
	fdsu_fpu_ex1_stall,
	fdsu_fpu_no_op,
	fdsu_frbus_wb_vld,
	fdsu_yy_div,
	fdsu_yy_expnt_rst,
	fdsu_yy_of,
	fdsu_yy_of_rm_lfn,
	fdsu_yy_op0_norm,
	fdsu_yy_op1_norm,
	fdsu_yy_potnt_of,
	fdsu_yy_potnt_uf,
	fdsu_yy_result_inf,
	fdsu_yy_result_lfn,
	fdsu_yy_result_sign,
	fdsu_yy_rm,
	fdsu_yy_rslt_denorm,
	fdsu_yy_sqrt,
	fdsu_yy_uf,
	fdsu_yy_wb_freg,
	forever_cpuclk,
	frbus_fdsu_wb_grant,
	idu_fpu_ex1_dst_freg,
	idu_fpu_ex1_eu_sel,
	pad_yy_icg_scan_en,
	rtu_xx_ex1_cancel,
	rtu_xx_ex2_cancel,
	rtu_yy_xx_async_flush,
	rtu_yy_xx_flush,
	srt_remainder_zero,
	srt_sm_on
);
	input wire cp0_fpu_icg_en;
	input wire cp0_yy_clk_en;
	input wire cpurst_b;
	input wire ctrl_fdsu_ex1_sel;
	input wire ctrl_xx_ex1_cmplt_dp;
	input wire ctrl_xx_ex1_inst_vld;
	input wire ctrl_xx_ex1_stall;
	input wire ctrl_xx_ex1_warm_up;
	input wire ctrl_xx_ex2_warm_up;
	input wire ctrl_xx_ex3_warm_up;
	input wire ex1_div;
	input wire [12:0] ex1_expnt_adder_op0;
	input wire ex1_of_result_lfn;
	input wire ex1_op0_id;
	input ex1_op0_norm;
	input wire ex1_op1_id_vld;
	input ex1_op1_norm;
	input wire [12:0] ex1_oper_id_expnt;
	input wire ex1_result_sign;
	input wire [2:0] ex1_rm;
	input wire ex1_sqrt;
	input wire ex1_srt_skip;
	input wire ex2_of;
	input wire ex2_potnt_of;
	input wire ex2_potnt_uf;
	input wire ex2_result_inf;
	input wire ex2_result_lfn;
	input wire ex2_rslt_denorm;
	input wire [9:0] ex2_srt_expnt_rst;
	input wire ex2_uf;
	input wire ex2_uf_srt_skip;
	input wire [9:0] ex3_expnt_adjust_result;
	input wire ex3_rslt_denorm;
	input wire forever_cpuclk;
	input wire frbus_fdsu_wb_grant;
	input wire [4:0] idu_fpu_ex1_dst_freg;
	input wire [2:0] idu_fpu_ex1_eu_sel;
	input wire pad_yy_icg_scan_en;
	input wire rtu_xx_ex1_cancel;
	input wire rtu_xx_ex2_cancel;
	input wire rtu_yy_xx_async_flush;
	input wire rtu_yy_xx_flush;
	input wire srt_remainder_zero;
	output wire ex1_op1_sel;
	output wire [12:0] ex1_oper_id_expnt_f;
	output wire ex1_pipedown;
	output wire ex1_pipedown_gate;
	output wire ex1_save_op0;
	output wire ex1_save_op0_gate;
	output wire [9:0] ex2_expnt_adder_op0;
	output wire ex2_pipe_clk;
	output wire ex2_pipedown;
	output reg ex2_srt_first_round;
	output wire ex3_pipedown;
	output wire fdsu_ex1_sel;
	output wire [4:0] fdsu_fpu_debug_info;
	output wire fdsu_fpu_ex1_cmplt;
	output wire fdsu_fpu_ex1_cmplt_dp;
	output wire fdsu_fpu_ex1_stall;
	output wire fdsu_fpu_no_op;
	output wire fdsu_frbus_wb_vld;
	output wire fdsu_yy_div;
	output wire [9:0] fdsu_yy_expnt_rst;
	output wire fdsu_yy_of;
	output wire fdsu_yy_of_rm_lfn;
	output wire fdsu_yy_op0_norm;
	output wire fdsu_yy_op1_norm;
	output wire fdsu_yy_potnt_of;
	output wire fdsu_yy_potnt_uf;
	output wire fdsu_yy_result_inf;
	output wire fdsu_yy_result_lfn;
	output wire fdsu_yy_result_sign;
	output wire [2:0] fdsu_yy_rm;
	output reg fdsu_yy_rslt_denorm;
	output wire fdsu_yy_sqrt;
	output wire fdsu_yy_uf;
	output wire [4:0] fdsu_yy_wb_freg;
	output wire srt_sm_on;
	reg [2:0] fdsu_cur_state;
	reg fdsu_div;
	reg [9:0] fdsu_expnt_rst;
	reg [2:0] fdsu_next_state;
	reg fdsu_of;
	reg fdsu_of_rm_lfn;
	reg fdsu_potnt_of;
	reg fdsu_potnt_uf;
	reg fdsu_result_inf;
	reg fdsu_result_lfn;
	reg fdsu_result_sign;
	reg [2:0] fdsu_rm;
	reg fdsu_sqrt;
	reg fdsu_uf;
	reg [4:0] fdsu_wb_freg;
	reg [4:0] srt_cnt;
	reg [1:0] wb_cur_state;
	reg [1:0] wb_nxt_state;
	wire ctrl_fdsu_ex1_stall;
	wire ctrl_fdsu_wb_vld;
	wire ctrl_iter_start;
	wire ctrl_iter_start_gate;
	wire ctrl_pack;
	wire ctrl_result_vld;
	wire ctrl_round;
	wire ctrl_sm_cmplt;
	wire ctrl_sm_ex1;
	wire ctrl_sm_idle;
	wire ctrl_sm_start;
	wire ctrl_sm_start_gate;
	wire ctrl_srt_idle;
	wire ctrl_srt_itering;
	wire ctrl_wb_idle;
	wire ctrl_wb_sm_cmplt;
	wire ctrl_wb_sm_ex2;
	wire ctrl_wb_sm_idle;
	wire ctrl_wfi2;
	wire ctrl_wfwb;
	wire ex1_pipe_clk;
	wire ex1_pipe_clk_en;
	wire [4:0] ex1_wb_freg;
	wire ex2_pipe_clk_en;
	wire expnt_rst_clk;
	wire expnt_rst_clk_en;
	wire fdsu_busy;
	wire fdsu_clk;
	wire fdsu_clk_en;
	wire fdsu_dn_stall;
	wire fdsu_ex1_inst_vld;
	wire fdsu_ex1_res_vld;
	wire fdsu_flush;
	wire fdsu_op0_norm;
	wire fdsu_op1_norm;
	wire fdsu_wb_grant;
	wire [4:0] srt_cnt_ini;
	wire srt_cnt_zero;
	wire srt_last_round;
	wire srt_skip;
	assign ex1_wb_freg[4:0] = idu_fpu_ex1_dst_freg[4:0];
	assign fdsu_ex1_inst_vld = ctrl_xx_ex1_inst_vld && ctrl_fdsu_ex1_sel;
	assign fdsu_ex1_sel = idu_fpu_ex1_eu_sel[2];
	assign fdsu_ex1_res_vld = fdsu_ex1_inst_vld && ex1_srt_skip;
	assign fdsu_wb_grant = frbus_fdsu_wb_grant;
	assign ctrl_iter_start = (ctrl_sm_start && !fdsu_dn_stall) || ctrl_wfi2;
	assign ctrl_iter_start_gate = (ctrl_sm_start_gate && !fdsu_dn_stall) || ctrl_wfi2;
	assign ctrl_sm_start = (fdsu_ex1_inst_vld && ctrl_srt_idle) && !ex1_srt_skip;
	assign ctrl_sm_start_gate = fdsu_ex1_inst_vld && ctrl_srt_idle;
	assign srt_last_round = ((srt_skip || srt_remainder_zero) || srt_cnt_zero) && ctrl_srt_itering;
	assign srt_skip = ex2_of || ex2_uf_srt_skip;
	assign srt_cnt_zero = ~|srt_cnt[4:0];
	assign fdsu_dn_stall = ctrl_sm_start && ex1_op1_id_vld;
	parameter IDLE = 3'b000;
	parameter WFI2 = 3'b001;
	parameter ITER = 3'b010;
	parameter RND = 3'b011;
	parameter PACK = 3'b100;
	parameter WFWB = 3'b101;
	always @(posedge fdsu_clk or negedge cpurst_b)
		if (!cpurst_b)
			fdsu_cur_state[2:0] <= IDLE;
		else if (fdsu_flush)
			fdsu_cur_state[2:0] <= IDLE;
		else
			fdsu_cur_state[2:0] <= fdsu_next_state[2:0];
	always @(ctrl_sm_start or fdsu_dn_stall or srt_last_round or fdsu_cur_state[2:0] or fdsu_wb_grant)
		case (fdsu_cur_state[2:0])
			IDLE:
				if (ctrl_sm_start) begin
					if (fdsu_dn_stall)
						fdsu_next_state[2:0] = WFI2;
					else
						fdsu_next_state[2:0] = ITER;
				end
				else
					fdsu_next_state[2:0] = IDLE;
			WFI2: fdsu_next_state[2:0] = ITER;
			ITER:
				if (srt_last_round)
					fdsu_next_state[2:0] = RND;
				else
					fdsu_next_state[2:0] = ITER;
			RND: fdsu_next_state[2:0] = PACK;
			PACK:
				if (fdsu_wb_grant) begin
					if (ctrl_sm_start) begin
						if (fdsu_dn_stall)
							fdsu_next_state[2:0] = WFI2;
						else
							fdsu_next_state[2:0] = ITER;
					end
					else
						fdsu_next_state[2:0] = IDLE;
				end
				else
					fdsu_next_state[2:0] = WFWB;
			WFWB:
				if (fdsu_wb_grant) begin
					if (ctrl_sm_start) begin
						if (fdsu_dn_stall)
							fdsu_next_state[2:0] = WFI2;
						else
							fdsu_next_state[2:0] = ITER;
					end
					else
						fdsu_next_state[2:0] = IDLE;
				end
				else
					fdsu_next_state[2:0] = WFWB;
			default: fdsu_next_state[2:0] = IDLE;
		endcase
	assign ctrl_sm_idle = fdsu_cur_state[2:0] == IDLE;
	assign ctrl_wfi2 = fdsu_cur_state[2:0] == WFI2;
	assign ctrl_srt_itering = fdsu_cur_state[2:0] == ITER;
	assign ctrl_round = fdsu_cur_state[2:0] == RND;
	assign ctrl_pack = fdsu_cur_state[2:0] == PACK;
	assign ctrl_wfwb = fdsu_cur_state[2:0] == WFWB;
	assign ctrl_sm_cmplt = ctrl_pack || ctrl_wfwb;
	assign ctrl_srt_idle = ctrl_sm_idle || fdsu_wb_grant;
	assign ctrl_sm_ex1 = ctrl_srt_idle || ctrl_wfi2;
	always @(posedge fdsu_clk)
		if (fdsu_flush)
			srt_cnt[4:0] <= 5'b00000;
		else if (ctrl_iter_start)
			srt_cnt[4:0] <= srt_cnt_ini[4:0];
		else if (ctrl_srt_itering)
			srt_cnt[4:0] <= srt_cnt[4:0] - 5'b00001;
		else
			srt_cnt[4:0] <= srt_cnt[4:0];
	assign srt_cnt_ini[4:0] = 5'b01110;
	always @(posedge fdsu_clk or negedge cpurst_b)
		if (!cpurst_b)
			ex2_srt_first_round <= 1'b0;
		else if (fdsu_flush)
			ex2_srt_first_round <= 1'b0;
		else if (ex1_pipedown)
			ex2_srt_first_round <= 1'b1;
		else
			ex2_srt_first_round <= 1'b0;
	parameter WB_IDLE = 2'b00;
	parameter WB_EX2 = 2'b10;
	parameter WB_CMPLT = 2'b01;
	always @(posedge fdsu_clk or negedge cpurst_b)
		if (!cpurst_b)
			wb_cur_state[1:0] <= WB_IDLE;
		else if (fdsu_flush)
			wb_cur_state[1:0] <= WB_IDLE;
		else
			wb_cur_state[1:0] <= wb_nxt_state[1:0];
	always @(ctrl_fdsu_wb_vld or fdsu_dn_stall or ctrl_xx_ex1_stall or fdsu_ex1_inst_vld or ctrl_iter_start or fdsu_ex1_res_vld or wb_cur_state[1:0])
		case (wb_cur_state[1:0])
			WB_IDLE:
				if (fdsu_ex1_inst_vld) begin
					if ((ctrl_xx_ex1_stall || fdsu_ex1_res_vld) || fdsu_dn_stall)
						wb_nxt_state[1:0] = WB_IDLE;
					else
						wb_nxt_state[1:0] = WB_EX2;
				end
				else
					wb_nxt_state[1:0] = WB_IDLE;
			WB_EX2:
				if (ctrl_fdsu_wb_vld) begin
					if (ctrl_iter_start && !ctrl_xx_ex1_stall)
						wb_nxt_state[1:0] = WB_EX2;
					else
						wb_nxt_state[1:0] = WB_IDLE;
				end
				else
					wb_nxt_state[1:0] = WB_CMPLT;
			WB_CMPLT:
				if (ctrl_fdsu_wb_vld) begin
					if (ctrl_iter_start && !ctrl_xx_ex1_stall)
						wb_nxt_state[1:0] = WB_EX2;
					else
						wb_nxt_state[1:0] = WB_IDLE;
				end
				else
					wb_nxt_state[1:0] = WB_CMPLT;
			default: wb_nxt_state[1:0] = WB_IDLE;
		endcase
	assign ctrl_wb_idle = (wb_cur_state[1:0] == WB_IDLE) || ((wb_cur_state[1:0] == WB_CMPLT) && ctrl_fdsu_wb_vld);
	assign ctrl_wb_sm_idle = wb_cur_state[1:0] == WB_IDLE;
	assign ctrl_wb_sm_ex2 = wb_cur_state[1:0] == WB_EX2;
	assign ctrl_wb_sm_cmplt = (wb_cur_state[1:0] == WB_EX2) || (wb_cur_state[1:0] == WB_CMPLT);
	assign ctrl_result_vld = ctrl_sm_cmplt && ctrl_wb_sm_cmplt;
	assign ctrl_fdsu_wb_vld = ctrl_result_vld && frbus_fdsu_wb_grant;
	assign ctrl_fdsu_ex1_stall = ((fdsu_ex1_inst_vld && !ctrl_sm_ex1) && !ctrl_wb_idle) || (fdsu_ex1_inst_vld && fdsu_dn_stall);
	always @(posedge ex1_pipe_clk)
		if (ex1_pipedown) begin
			fdsu_wb_freg[4:0] <= ex1_wb_freg[4:0];
			fdsu_result_sign <= ex1_result_sign;
			fdsu_of_rm_lfn <= ex1_of_result_lfn;
			fdsu_div <= ex1_div;
			fdsu_sqrt <= ex1_sqrt;
			fdsu_rm[2:0] <= ex1_rm[2:0];
		end
		else begin
			fdsu_wb_freg[4:0] <= fdsu_wb_freg[4:0];
			fdsu_result_sign <= fdsu_result_sign;
			fdsu_of_rm_lfn <= fdsu_of_rm_lfn;
			fdsu_div <= fdsu_div;
			fdsu_sqrt <= fdsu_sqrt;
			fdsu_rm[2:0] <= fdsu_rm[2:0];
		end
	assign fdsu_op0_norm = 1'b1;
	assign fdsu_op1_norm = 1'b1;
	always @(posedge expnt_rst_clk)
		if (ex1_save_op0)
			fdsu_expnt_rst[9:0] <= ex1_oper_id_expnt[9:0];
		else if (ex1_pipedown)
			fdsu_expnt_rst[9:0] <= ex1_expnt_adder_op0[9:0];
		else if (ex2_pipedown)
			fdsu_expnt_rst[9:0] <= ex2_srt_expnt_rst[9:0];
		else if (ex3_pipedown)
			fdsu_expnt_rst[9:0] <= ex3_expnt_adjust_result[9:0];
		else
			fdsu_expnt_rst[9:0] <= fdsu_expnt_rst[9:0];
	assign ex1_oper_id_expnt_f[12:0] = {3'b001, fdsu_expnt_rst[9:0]};
	always @(posedge expnt_rst_clk)
		if (ex2_pipedown)
			fdsu_yy_rslt_denorm <= ex2_rslt_denorm;
		else if (ex3_pipedown)
			fdsu_yy_rslt_denorm <= ex3_rslt_denorm;
		else
			fdsu_yy_rslt_denorm <= fdsu_yy_rslt_denorm;
	always @(posedge ex2_pipe_clk)
		if (ex2_pipedown) begin
			fdsu_result_inf <= ex2_result_inf;
			fdsu_result_lfn <= ex2_result_lfn;
			fdsu_of <= ex2_of;
			fdsu_uf <= ex2_uf;
			fdsu_potnt_of <= ex2_potnt_of;
			fdsu_potnt_uf <= ex2_potnt_uf;
		end
		else begin
			fdsu_result_inf <= fdsu_result_inf;
			fdsu_result_lfn <= fdsu_result_lfn;
			fdsu_of <= fdsu_of;
			fdsu_uf <= fdsu_uf;
			fdsu_potnt_of <= fdsu_potnt_of;
			fdsu_potnt_uf <= fdsu_potnt_uf;
		end
	assign fdsu_flush = (((rtu_xx_ex1_cancel && ctrl_wb_idle) || (rtu_xx_ex2_cancel && ctrl_wb_sm_ex2)) || ctrl_xx_ex1_warm_up) || rtu_yy_xx_async_flush;
	assign fdsu_busy = (fdsu_ex1_inst_vld || !ctrl_sm_idle) || !ctrl_wb_sm_idle;
	assign fdsu_clk_en = (fdsu_busy || !ctrl_sm_idle) || rtu_yy_xx_flush;
	gated_clk_cell x_fdsu_clk(
		.clk_in(forever_cpuclk),
		.clk_out(fdsu_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(fdsu_clk_en),
		.module_en(cp0_fpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign ex1_pipe_clk_en = ex1_pipedown_gate;
	gated_clk_cell x_ex1_pipe_clk(
		.clk_in(forever_cpuclk),
		.clk_out(ex1_pipe_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(ex1_pipe_clk_en),
		.module_en(cp0_fpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign ex2_pipe_clk_en = ex2_pipedown;
	gated_clk_cell x_ex2_pipe_clk(
		.clk_in(forever_cpuclk),
		.clk_out(ex2_pipe_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(ex2_pipe_clk_en),
		.module_en(cp0_fpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign expnt_rst_clk_en = ((ex1_save_op0_gate || ex1_pipedown_gate) || ex2_pipedown) || ex3_pipedown;
	gated_clk_cell x_expnt_rst_clk(
		.clk_in(forever_cpuclk),
		.clk_out(expnt_rst_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(expnt_rst_clk_en),
		.module_en(cp0_fpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign fdsu_yy_wb_freg[4:0] = fdsu_wb_freg[4:0];
	assign fdsu_yy_result_sign = fdsu_result_sign;
	assign fdsu_yy_op0_norm = fdsu_op0_norm;
	assign fdsu_yy_op1_norm = fdsu_op1_norm;
	assign fdsu_yy_of_rm_lfn = fdsu_of_rm_lfn;
	assign fdsu_yy_div = fdsu_div;
	assign fdsu_yy_sqrt = fdsu_sqrt;
	assign fdsu_yy_rm[2:0] = fdsu_rm[2:0];
	assign fdsu_yy_expnt_rst[9:0] = fdsu_expnt_rst[9:0];
	assign ex2_expnt_adder_op0[9:0] = fdsu_expnt_rst[9:0];
	assign fdsu_yy_result_inf = fdsu_result_inf;
	assign fdsu_yy_result_lfn = fdsu_result_lfn;
	assign fdsu_yy_of = fdsu_of;
	assign fdsu_yy_uf = fdsu_uf;
	assign fdsu_yy_potnt_of = fdsu_potnt_of;
	assign fdsu_yy_potnt_uf = fdsu_potnt_uf;
	assign ex1_pipedown = ctrl_iter_start || ctrl_xx_ex1_warm_up;
	assign ex1_pipedown_gate = ctrl_iter_start_gate || ctrl_xx_ex1_warm_up;
	assign ex2_pipedown = (ctrl_srt_itering && srt_last_round) || ctrl_xx_ex2_warm_up;
	assign ex3_pipedown = ctrl_round || ctrl_xx_ex3_warm_up;
	assign srt_sm_on = ctrl_srt_itering;
	assign fdsu_fpu_ex1_cmplt = fdsu_ex1_inst_vld;
	assign fdsu_fpu_ex1_cmplt_dp = ctrl_xx_ex1_cmplt_dp && idu_fpu_ex1_eu_sel[2];
	assign fdsu_fpu_ex1_stall = ctrl_fdsu_ex1_stall;
	assign fdsu_frbus_wb_vld = ctrl_result_vld;
	assign fdsu_fpu_no_op = !fdsu_busy;
	assign ex1_op1_sel = ctrl_wfi2;
	assign ex1_save_op0 = (ctrl_sm_start && ex1_op0_id) && ex1_op1_id_vld;
	assign ex1_save_op0_gate = (ctrl_sm_start_gate && ex1_op0_id) && ex1_op1_id_vld;
	assign fdsu_fpu_debug_info[4:0] = {wb_cur_state[1:0], fdsu_cur_state[2:0]};
endmodule
