// 直接子实例  gated_clk_cell ×4
// CoralNPU M4 | pa_fdsu_ctrl | SV → Verilog
module pa_fdsu_ctrl (
	cp0_fpu_icg_en_i,
	cp0_yy_clk_en_i,
	cpurst_b_i,
	ctrl_fdsu_ex1_sel_i,
	ctrl_xx_ex1_cmplt_dp_i,
	ctrl_xx_ex1_inst_vld_i,
	ctrl_xx_ex1_stall_i,
	ctrl_xx_ex1_warm_up_i,
	ctrl_xx_ex2_warm_up_i,
	ctrl_xx_ex3_warm_up_i,
	ex1_div_i,
	ex1_expnt_adder_op0_i,
	ex1_of_result_lfn_i,
	ex1_op0_id_i,
	ex1_op0_norm_i,
	ex1_op1_id_vld_i,
	ex1_op1_norm_i,
	ex1_op1_sel_o,
	ex1_oper_id_expnt_i,
	ex1_oper_id_expnt_f_o,
	ex1_pipedown_o,
	ex1_pipedown_gate_o,
	ex1_result_sign_i,
	ex1_rm_i,
	ex1_save_op0_o,
	ex1_save_op0_gate_o,
	ex1_sqrt_i,
	ex1_srt_skip_i,
	ex2_expnt_adder_op0_o,
	ex2_of_i,
	ex2_pipe_clk_o,
	ex2_pipedown_o,
	ex2_potnt_of_i,
	ex2_potnt_uf_i,
	ex2_result_inf_i,
	ex2_result_lfn_i,
	ex2_rslt_denorm_i,
	ex2_srt_expnt_rst_i,
	ex2_srt_first_round_o,
	ex2_uf_i,
	ex2_uf_srt_skip_i,
	ex3_expnt_adjust_result_i,
	ex3_pipedown_o,
	ex3_rslt_denorm_i,
	fdsu_ex1_sel_o,
	fdsu_fpu_debug_info_o,
	fdsu_fpu_ex1_cmplt_o,
	fdsu_fpu_ex1_cmplt_dp_o,
	fdsu_fpu_ex1_stall_o,
	fdsu_fpu_no_op_o,
	fdsu_frbus_wb_vld_o,
	fdsu_yy_div_o,
	fdsu_yy_expnt_rst_o,
	fdsu_yy_of_o,
	fdsu_yy_of_rm_lfn_o,
	fdsu_yy_op0_norm_o,
	fdsu_yy_op1_norm_o,
	fdsu_yy_potnt_of_o,
	fdsu_yy_potnt_uf_o,
	fdsu_yy_result_inf_o,
	fdsu_yy_result_lfn_o,
	fdsu_yy_result_sign_o,
	fdsu_yy_rm_o,
	fdsu_yy_rslt_denorm_o,
	fdsu_yy_sqrt_o,
	fdsu_yy_uf_o,
	fdsu_yy_wb_freg_o,
	forever_cpuclk_i,
	frbus_fdsu_wb_grant_i,
	idu_fpu_ex1_dst_freg_i,
	idu_fpu_ex1_eu_sel_i,
	pad_yy_icg_scan_en_i,
	rtu_xx_ex1_cancel_i,
	rtu_xx_ex2_cancel_i,
	rtu_yy_xx_async_flush_i,
	rtu_yy_xx_flush_i,
	srt_remainder_zero_i,
	srt_sm_on_o
);
	input wire cp0_fpu_icg_en_i;  // 输入 cp fpu 时钟门控 使能
	input wire cp0_yy_clk_en_i;  // 输入 cp yy 时钟 使能
	input wire cpurst_b_i;  // 输入 b
	input wire ctrl_fdsu_ex1_sel_i;  // 输入 控制 fdsu ex 选择
	input wire ctrl_xx_ex1_cmplt_dp_i;  // 输入 控制 xx ex cmplt dp
	input wire ctrl_xx_ex1_inst_vld_i;  // 输入 控制 xx ex 指令 vld
	input wire ctrl_xx_ex1_stall_i;  // 输入 控制 xx ex 停顿
	input wire ctrl_xx_ex1_warm_up_i;  // 输入 控制 xx ex warm up
	input wire ctrl_xx_ex2_warm_up_i;  // 输入 控制 xx ex warm up
	input wire ctrl_xx_ex3_warm_up_i;  // 输入 控制 xx ex warm up
	input wire ex1_div_i;  // 输入 ex 除法
	input wire [12:0] ex1_expnt_adder_op0_i;  // 输入 ex expnt adder 操作码
	input wire ex1_of_result_lfn_i;  // 输入 ex of lfn
	input wire ex1_op0_id_i;  // 输入 ex 操作码 编号
	input ex1_op0_norm_i;  // 输入 ex 操作码 norm
	input wire ex1_op1_id_vld_i;  // 输入 ex 操作码 编号 vld
	input ex1_op1_norm_i;  // 输入 ex 操作码 norm
	input wire [12:0] ex1_oper_id_expnt_i;  // 输入 ex oper 编号 expnt
	input wire ex1_result_sign_i;  // 输入 ex 符号
	input wire [2:0] ex1_rm_i;  // 输入 ex rm
	input wire ex1_sqrt_i;  // 输入 ex 开方
	input wire ex1_srt_skip_i;  // 输入 ex srt skip
	input wire ex2_of_i;  // 输入 ex of
	input wire ex2_potnt_of_i;  // 输入 ex potnt of
	input wire ex2_potnt_uf_i;  // 输入 ex potnt uf
	input wire ex2_result_inf_i;  // 输入 ex inf
	input wire ex2_result_lfn_i;  // 输入 ex lfn
	input wire ex2_rslt_denorm_i;  // 输入 ex rslt
	input wire [9:0] ex2_srt_expnt_rst_i;  // 输入 ex srt expnt 复位
	input wire ex2_uf_i;  // 输入 ex uf
	input wire ex2_uf_srt_skip_i;  // 输入 ex uf srt skip
	input wire [9:0] ex3_expnt_adjust_result_i;  // 输入 ex expnt
	input wire ex3_rslt_denorm_i;  // 输入 ex rslt
	input wire forever_cpuclk_i;  // 输入 forever_cpuclk
	input wire frbus_fdsu_wb_grant_i;  // 输入 frbus fdsu wb 授权
	input wire [4:0] idu_fpu_ex1_dst_freg_i;  // 输入 idu fpu ex 目的 浮点寄存器堆
	input wire [2:0] idu_fpu_ex1_eu_sel_i;  // 输入 idu fpu ex eu 选择
	input wire pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	input wire rtu_xx_ex1_cancel_i;  // 输入 rtu xx ex
	input wire rtu_xx_ex2_cancel_i;  // 输入 rtu xx ex
	input wire rtu_yy_xx_async_flush_i;  // 输入 rtu yy xx async 冲刷
	input wire rtu_yy_xx_flush_i;  // 输入 rtu yy xx 冲刷
	input wire srt_remainder_zero_i;  // 输入 srt 零
	output wire ex1_op1_sel_o;  // 输出 ex 操作码 选择
	output wire [12:0] ex1_oper_id_expnt_f_o;  // 输出 ex oper 编号 expnt f
	output wire ex1_pipedown_o;  // 输出 ex
	output wire ex1_pipedown_gate_o;  // 输出 ex gate
	output wire ex1_save_op0_o;  // 输出 ex save 操作码
	output wire ex1_save_op0_gate_o;  // 输出 ex save 操作码 gate
	output wire [9:0] ex2_expnt_adder_op0_o;  // 输出 ex expnt adder 操作码
	output wire ex2_pipe_clk_o;  // 输出 ex pipe 时钟
	output wire ex2_pipedown_o;  // 输出 ex
	output reg ex2_srt_first_round_o;  // 输出 ex srt first round
	output wire ex3_pipedown_o;  // 输出 ex
	output wire fdsu_ex1_sel_o;  // 输出 fdsu ex 选择
	output wire [4:0] fdsu_fpu_debug_info_o;  // 输出 fdsu fpu 调试 info
	output wire fdsu_fpu_ex1_cmplt_o;  // 输出 fdsu fpu ex cmplt
	output wire fdsu_fpu_ex1_cmplt_dp_o;  // 输出 fdsu fpu ex cmplt dp
	output wire fdsu_fpu_ex1_stall_o;  // 输出 fdsu fpu ex 停顿
	output wire fdsu_fpu_no_op_o;  // 输出 fdsu fpu no 操作码
	output wire fdsu_frbus_wb_vld_o;  // 输出 fdsu frbus wb vld
	output wire fdsu_yy_div_o;  // 输出 fdsu yy 除法
	output wire [9:0] fdsu_yy_expnt_rst_o;  // 输出 fdsu yy expnt 复位
	output wire fdsu_yy_of_o;  // 输出 fdsu yy of
	output wire fdsu_yy_of_rm_lfn_o;  // 输出 fdsu yy of rm lfn
	output wire fdsu_yy_op0_norm_o;  // 输出 fdsu yy 操作码 norm
	output wire fdsu_yy_op1_norm_o;  // 输出 fdsu yy 操作码 norm
	output wire fdsu_yy_potnt_of_o;  // 输出 fdsu yy potnt of
	output wire fdsu_yy_potnt_uf_o;  // 输出 fdsu yy potnt uf
	output wire fdsu_yy_result_inf_o;  // 输出 fdsu yy inf
	output wire fdsu_yy_result_lfn_o;  // 输出 fdsu yy lfn
	output wire fdsu_yy_result_sign_o;  // 输出 fdsu yy 符号
	output wire [2:0] fdsu_yy_rm_o;  // 输出 fdsu yy rm
	output reg fdsu_yy_rslt_denorm_o;  // 输出 fdsu yy rslt
	output wire fdsu_yy_sqrt_o;  // 输出 fdsu yy 开方
	output wire fdsu_yy_uf_o;  // 输出 fdsu yy uf
	output wire [4:0] fdsu_yy_wb_freg_o;  // 输出 fdsu yy wb 浮点寄存器堆
	output wire srt_sm_on_o;  // 输出 srt sm on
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
	assign ex1_wb_freg[4:0] = idu_fpu_ex1_dst_freg_i[4:0];
	assign fdsu_ex1_inst_vld = ctrl_xx_ex1_inst_vld_i && ctrl_fdsu_ex1_sel_i;
	assign fdsu_ex1_sel_o = idu_fpu_ex1_eu_sel_i[2];
	assign fdsu_ex1_res_vld = fdsu_ex1_inst_vld && ex1_srt_skip_i;
	assign fdsu_wb_grant = frbus_fdsu_wb_grant_i;
	assign ctrl_iter_start = (ctrl_sm_start && !fdsu_dn_stall) || ctrl_wfi2;
	assign ctrl_iter_start_gate = (ctrl_sm_start_gate && !fdsu_dn_stall) || ctrl_wfi2;
	assign ctrl_sm_start = (fdsu_ex1_inst_vld && ctrl_srt_idle) && !ex1_srt_skip_i;
	assign ctrl_sm_start_gate = fdsu_ex1_inst_vld && ctrl_srt_idle;
	assign srt_last_round = ((srt_skip || srt_remainder_zero_i) || srt_cnt_zero) && ctrl_srt_itering;
	assign srt_skip = ex2_of_i || ex2_uf_srt_skip_i;
	assign srt_cnt_zero = ~|srt_cnt[4:0];
	assign fdsu_dn_stall = ctrl_sm_start && ex1_op1_id_vld_i;
	parameter IDLE = 3'b000;
	parameter WFI2 = 3'b001;
	parameter ITER = 3'b010;
	parameter RND = 3'b011;
	parameter PACK = 3'b100;
	parameter WFWB = 3'b101;
	always @(posedge fdsu_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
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
	always @(posedge fdsu_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			ex2_srt_first_round_o <= 1'b0;
		else if (fdsu_flush)
			ex2_srt_first_round_o <= 1'b0;
		else if (ex1_pipedown_o)
			ex2_srt_first_round_o <= 1'b1;
		else
			ex2_srt_first_round_o <= 1'b0;
	parameter WB_IDLE = 2'b00;
	parameter WB_EX2 = 2'b10;
	parameter WB_CMPLT = 2'b01;
	always @(posedge fdsu_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			wb_cur_state[1:0] <= WB_IDLE;
		else if (fdsu_flush)
			wb_cur_state[1:0] <= WB_IDLE;
		else
			wb_cur_state[1:0] <= wb_nxt_state[1:0];
	always @(ctrl_fdsu_wb_vld or fdsu_dn_stall or ctrl_xx_ex1_stall_i or fdsu_ex1_inst_vld or ctrl_iter_start or fdsu_ex1_res_vld or wb_cur_state[1:0])
		case (wb_cur_state[1:0])
			WB_IDLE:
				if (fdsu_ex1_inst_vld) begin
					if ((ctrl_xx_ex1_stall_i || fdsu_ex1_res_vld) || fdsu_dn_stall)
						wb_nxt_state[1:0] = WB_IDLE;
					else
						wb_nxt_state[1:0] = WB_EX2;
				end
				else
					wb_nxt_state[1:0] = WB_IDLE;
			WB_EX2:
				if (ctrl_fdsu_wb_vld) begin
					if (ctrl_iter_start && !ctrl_xx_ex1_stall_i)
						wb_nxt_state[1:0] = WB_EX2;
					else
						wb_nxt_state[1:0] = WB_IDLE;
				end
				else
					wb_nxt_state[1:0] = WB_CMPLT;
			WB_CMPLT:
				if (ctrl_fdsu_wb_vld) begin
					if (ctrl_iter_start && !ctrl_xx_ex1_stall_i)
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
	assign ctrl_fdsu_wb_vld = ctrl_result_vld && frbus_fdsu_wb_grant_i;
	assign ctrl_fdsu_ex1_stall = ((fdsu_ex1_inst_vld && !ctrl_sm_ex1) && !ctrl_wb_idle) || (fdsu_ex1_inst_vld && fdsu_dn_stall);
	always @(posedge ex1_pipe_clk)
		if (ex1_pipedown_o) begin
			fdsu_wb_freg[4:0] <= ex1_wb_freg[4:0];
			fdsu_result_sign <= ex1_result_sign_i;
			fdsu_of_rm_lfn <= ex1_of_result_lfn_i;
			fdsu_div <= ex1_div_i;
			fdsu_sqrt <= ex1_sqrt_i;
			fdsu_rm[2:0] <= ex1_rm_i[2:0];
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
		if (ex1_save_op0_o)
			fdsu_expnt_rst[9:0] <= ex1_oper_id_expnt_i[9:0];
		else if (ex1_pipedown_o)
			fdsu_expnt_rst[9:0] <= ex1_expnt_adder_op0_i[9:0];
		else if (ex2_pipedown_o)
			fdsu_expnt_rst[9:0] <= ex2_srt_expnt_rst_i[9:0];
		else if (ex3_pipedown_o)
			fdsu_expnt_rst[9:0] <= ex3_expnt_adjust_result_i[9:0];
		else
			fdsu_expnt_rst[9:0] <= fdsu_expnt_rst[9:0];
	assign ex1_oper_id_expnt_f_o[12:0] = {3'b001, fdsu_expnt_rst[9:0]};
	always @(posedge expnt_rst_clk)
		if (ex2_pipedown_o)
			fdsu_yy_rslt_denorm_o <= ex2_rslt_denorm_i;
		else if (ex3_pipedown_o)
			fdsu_yy_rslt_denorm_o <= ex3_rslt_denorm_i;
		else
			fdsu_yy_rslt_denorm_o <= fdsu_yy_rslt_denorm_o;
	always @(posedge ex2_pipe_clk_o)
		if (ex2_pipedown_o) begin
			fdsu_result_inf <= ex2_result_inf_i;
			fdsu_result_lfn <= ex2_result_lfn_i;
			fdsu_of <= ex2_of_i;
			fdsu_uf <= ex2_uf_i;
			fdsu_potnt_of <= ex2_potnt_of_i;
			fdsu_potnt_uf <= ex2_potnt_uf_i;
		end
		else begin
			fdsu_result_inf <= fdsu_result_inf;
			fdsu_result_lfn <= fdsu_result_lfn;
			fdsu_of <= fdsu_of;
			fdsu_uf <= fdsu_uf;
			fdsu_potnt_of <= fdsu_potnt_of;
			fdsu_potnt_uf <= fdsu_potnt_uf;
		end
	assign fdsu_flush = (((rtu_xx_ex1_cancel_i && ctrl_wb_idle) || (rtu_xx_ex2_cancel_i && ctrl_wb_sm_ex2)) || ctrl_xx_ex1_warm_up_i) || rtu_yy_xx_async_flush_i;
	assign fdsu_busy = (fdsu_ex1_inst_vld || !ctrl_sm_idle) || !ctrl_wb_sm_idle;
	assign fdsu_clk_en = (fdsu_busy || !ctrl_sm_idle) || rtu_yy_xx_flush_i;
	gated_clk_cell x_fdsu_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(fdsu_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(fdsu_clk_en),
		.module_en_i(cp0_fpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign ex1_pipe_clk_en = ex1_pipedown_gate_o;
	gated_clk_cell x_ex1_pipe_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(ex1_pipe_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(ex1_pipe_clk_en),
		.module_en_i(cp0_fpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign ex2_pipe_clk_en = ex2_pipedown_o;
	gated_clk_cell x_ex2_pipe_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(ex2_pipe_clk_o),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(ex2_pipe_clk_en),
		.module_en_i(cp0_fpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign expnt_rst_clk_en = ((ex1_save_op0_gate_o || ex1_pipedown_gate_o) || ex2_pipedown_o) || ex3_pipedown_o;
	gated_clk_cell x_expnt_rst_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(expnt_rst_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(expnt_rst_clk_en),
		.module_en_i(cp0_fpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign fdsu_yy_wb_freg_o[4:0] = fdsu_wb_freg[4:0];
	assign fdsu_yy_result_sign_o = fdsu_result_sign;
	assign fdsu_yy_op0_norm_o = fdsu_op0_norm;
	assign fdsu_yy_op1_norm_o = fdsu_op1_norm;
	assign fdsu_yy_of_rm_lfn_o = fdsu_of_rm_lfn;
	assign fdsu_yy_div_o = fdsu_div;
	assign fdsu_yy_sqrt_o = fdsu_sqrt;
	assign fdsu_yy_rm_o[2:0] = fdsu_rm[2:0];
	assign fdsu_yy_expnt_rst_o[9:0] = fdsu_expnt_rst[9:0];
	assign ex2_expnt_adder_op0_o[9:0] = fdsu_expnt_rst[9:0];
	assign fdsu_yy_result_inf_o = fdsu_result_inf;
	assign fdsu_yy_result_lfn_o = fdsu_result_lfn;
	assign fdsu_yy_of_o = fdsu_of;
	assign fdsu_yy_uf_o = fdsu_uf;
	assign fdsu_yy_potnt_of_o = fdsu_potnt_of;
	assign fdsu_yy_potnt_uf_o = fdsu_potnt_uf;
	assign ex1_pipedown_o = ctrl_iter_start || ctrl_xx_ex1_warm_up_i;
	assign ex1_pipedown_gate_o = ctrl_iter_start_gate || ctrl_xx_ex1_warm_up_i;
	assign ex2_pipedown_o = (ctrl_srt_itering && srt_last_round) || ctrl_xx_ex2_warm_up_i;
	assign ex3_pipedown_o = ctrl_round || ctrl_xx_ex3_warm_up_i;
	assign srt_sm_on_o = ctrl_srt_itering;
	assign fdsu_fpu_ex1_cmplt_o = fdsu_ex1_inst_vld;
	assign fdsu_fpu_ex1_cmplt_dp_o = ctrl_xx_ex1_cmplt_dp_i && idu_fpu_ex1_eu_sel_i[2];
	assign fdsu_fpu_ex1_stall_o = ctrl_fdsu_ex1_stall;
	assign fdsu_frbus_wb_vld_o = ctrl_result_vld;
	assign fdsu_fpu_no_op_o = !fdsu_busy;
	assign ex1_op1_sel_o = ctrl_wfi2;
	assign ex1_save_op0_o = (ctrl_sm_start && ex1_op0_id_i) && ex1_op1_id_vld_i;
	assign ex1_save_op0_gate_o = (ctrl_sm_start_gate && ex1_op0_id_i) && ex1_op1_id_vld_i;
	assign fdsu_fpu_debug_info_o[4:0] = {wb_cur_state[1:0], fdsu_cur_state[2:0]};
endmodule
