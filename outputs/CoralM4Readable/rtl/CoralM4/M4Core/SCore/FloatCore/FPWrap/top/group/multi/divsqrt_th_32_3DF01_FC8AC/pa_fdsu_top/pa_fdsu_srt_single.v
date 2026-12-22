// 直接子实例  gated_clk_cell ×3
// CoralNPU M4 | pa_fdsu_srt_single | SV → Verilog
module pa_fdsu_srt_single (
	cp0_fpu_icg_en_i,
	cp0_yy_clk_en_i,
	ex1_divisor_i,
	ex1_expnt_adder_op1_i,
	ex1_oper_id_frac_i,
	ex1_oper_id_frac_f_o,
	ex1_pipedown_i,
	ex1_pipedown_gate_i,
	ex1_remainder_i,
	ex1_save_op0_i,
	ex1_save_op0_gate_i,
	ex2_expnt_adder_op0_i,
	ex2_of_o,
	ex2_pipe_clk_i,
	ex2_pipedown_i,
	ex2_potnt_of_o,
	ex2_potnt_uf_o,
	ex2_result_inf_o,
	ex2_result_lfn_o,
	ex2_rslt_denorm_o,
	ex2_srt_expnt_rst_o,
	ex2_srt_first_round_i,
	ex2_uf_o,
	ex2_uf_srt_skip_o,
	ex3_frac_final_rst_i,
	ex3_pipedown_i,
	fdsu_ex3_id_srt_skip_o,
	fdsu_ex3_rem_sign_o,
	fdsu_ex3_rem_zero_o,
	fdsu_ex3_result_denorm_round_add_num_o,
	fdsu_ex4_frac_o,
	fdsu_yy_div_i,
	fdsu_yy_of_rm_lfn_i,
	fdsu_yy_op0_norm_i,
	fdsu_yy_op1_norm_i,
	fdsu_yy_sqrt_i,
	forever_cpuclk_i,
	pad_yy_icg_scan_en_i,
	srt_remainder_zero_o,
	srt_sm_on_i,
	total_qt_rt_30_o
);
	input wire cp0_fpu_icg_en_i;  // 输入 cp fpu 时钟门控 使能
	input wire cp0_yy_clk_en_i;  // 输入 cp yy 时钟 使能
	input wire [23:0] ex1_divisor_i;  // 输入 ex
	input wire [12:0] ex1_expnt_adder_op1_i;  // 输入 ex expnt adder 操作码
	input wire [51:0] ex1_oper_id_frac_i;  // 输入 ex oper 编号 frac
	input wire ex1_pipedown_i;  // 输入 ex
	input wire ex1_pipedown_gate_i;  // 输入 ex gate
	input wire [31:0] ex1_remainder_i;  // 输入 ex
	input wire ex1_save_op0_i;  // 输入 ex save 操作码
	input wire ex1_save_op0_gate_i;  // 输入 ex save 操作码 gate
	input wire [9:0] ex2_expnt_adder_op0_i;  // 输入 ex expnt adder 操作码
	input wire ex2_pipe_clk_i;  // 输入 ex pipe 时钟
	input wire ex2_pipedown_i;  // 输入 ex
	input wire ex2_srt_first_round_i;  // 输入 ex srt first round
	input wire [25:0] ex3_frac_final_rst_i;  // 输入 ex frac final 复位
	input wire ex3_pipedown_i;  // 输入 ex
	input wire fdsu_yy_div_i;  // 输入 fdsu yy 除法
	input wire fdsu_yy_of_rm_lfn_i;  // 输入 fdsu yy of rm lfn
	input wire fdsu_yy_op0_norm_i;  // 输入 fdsu yy 操作码 norm
	input wire fdsu_yy_op1_norm_i;  // 输入 fdsu yy 操作码 norm
	input wire fdsu_yy_sqrt_i;  // 输入 fdsu yy 开方
	input wire forever_cpuclk_i;  // 输入 forever_cpuclk
	input wire pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	input wire srt_sm_on_i;  // 输入 srt sm on
	output wire [51:0] ex1_oper_id_frac_f_o;  // 输出 ex oper 编号 frac f
	output wire ex2_of_o;  // 输出 ex of
	output wire ex2_potnt_of_o;  // 输出 ex potnt of
	output wire ex2_potnt_uf_o;  // 输出 ex potnt uf
	output wire ex2_result_inf_o;  // 输出 ex inf
	output wire ex2_result_lfn_o;  // 输出 ex lfn
	output wire ex2_rslt_denorm_o;  // 输出 ex rslt
	output wire [9:0] ex2_srt_expnt_rst_o;  // 输出 ex srt expnt 复位
	output wire ex2_uf_o;  // 输出 ex uf
	output wire ex2_uf_srt_skip_o;  // 输出 ex uf srt skip
	output reg fdsu_ex3_id_srt_skip_o;  // 输出 fdsu ex 编号 srt skip
	output reg fdsu_ex3_rem_sign_o;  // 输出 fdsu ex rem 符号
	output reg fdsu_ex3_rem_zero_o;  // 输出 fdsu ex rem 零
	output reg [23:0] fdsu_ex3_result_denorm_round_add_num_o;  // 输出 fdsu ex round 加法 num
	output wire [25:0] fdsu_ex4_frac_o;  // 输出 fdsu ex frac
	output wire srt_remainder_zero_o;  // 输出 srt 零
	output reg [29:0] total_qt_rt_30_o;  // 输出 total qt rt
	reg [31:0] cur_rem;
	reg [7:0] digit_bound_1;
	reg [7:0] digit_bound_2;
	reg [23:0] ex2_result_denorm_round_add_num;
	reg [29:0] qt_rt_const_shift_std;
	reg [7:0] qtrt_sel_rem;
	reg [31:0] rem_add1_op1;
	reg [31:0] rem_add2_op1;
	reg [25:0] srt_divisor;
	reg [31:0] srt_remainder;
	reg [29:0] total_qt_rt_30_next;
	reg [29:0] total_qt_rt_minus_30;
	reg [29:0] total_qt_rt_minus_30_next;
	wire [7:0] bound1_cmp_result;
	wire bound1_cmp_sign;
	wire [7:0] bound2_cmp_result;
	wire bound2_cmp_sign;
	wire [3:0] bound_sel;
	wire [31:0] cur_doub_rem_1;
	wire [31:0] cur_doub_rem_2;
	wire [31:0] cur_rem_1;
	wire [31:0] cur_rem_2;
	wire [31:0] div_qt_1_rem_add_op1;
	wire [31:0] div_qt_2_rem_add_op1;
	wire [31:0] div_qt_r1_rem_add_op1;
	wire [31:0] div_qt_r2_rem_add_op1;
	wire ex1_ex2_pipe_clk;
	wire ex1_ex2_pipe_clk_en;
	wire ex2_div_of;
	wire ex2_div_uf;
	wire [9:0] ex2_expnt_adder_op1;
	wire ex2_expnt_of;
	wire [9:0] ex2_expnt_result;
	wire ex2_expnt_uf;
	wire ex2_id_nor_srt_skip;
	wire ex2_of_plus;
	wire ex2_potnt_of_pre;
	wire ex2_potnt_uf_pre;
	wire [9:0] ex2_sqrt_expnt_result;
	wire ex2_uf_plus;
	wire fdsu_ex2_div;
	wire [9:0] fdsu_ex2_expnt_rst;
	wire fdsu_ex2_of_rm_lfn;
	wire fdsu_ex2_op0_norm;
	wire fdsu_ex2_op1_norm;
	wire fdsu_ex2_result_lfn;
	wire fdsu_ex2_sqrt;
	wire qt_clk;
	wire qt_clk_en;
	wire [29:0] qt_rt_const_pre_sel_q1;
	wire [29:0] qt_rt_const_pre_sel_q2;
	wire [29:0] qt_rt_const_q1;
	wire [29:0] qt_rt_const_q2;
	wire [29:0] qt_rt_const_q3;
	wire [29:0] qt_rt_const_shift_std_next;
	wire [29:0] qt_rt_mins_const_pre_sel_q1;
	wire [29:0] qt_rt_mins_const_pre_sel_q2;
	wire rem_sign;
	wire [31:0] sqrt_qt_1_rem_add_op1;
	wire [31:0] sqrt_qt_2_rem_add_op1;
	wire [31:0] sqrt_qt_r1_rem_add_op1;
	wire [31:0] sqrt_qt_r2_rem_add_op1;
	wire srt_div_clk;
	wire srt_div_clk_en;
	wire [31:0] srt_remainder_nxt;
	wire [31:0] srt_remainder_shift;
	wire srt_remainder_sign;
	wire [29:0] total_qt_rt_pre_sel;
	assign fdsu_ex2_div = fdsu_yy_div_i;
	assign fdsu_ex2_sqrt = fdsu_yy_sqrt_i;
	assign fdsu_ex2_op0_norm = fdsu_yy_op0_norm_i;
	assign fdsu_ex2_op1_norm = fdsu_yy_op1_norm_i;
	assign fdsu_ex2_of_rm_lfn = fdsu_yy_of_rm_lfn_i;
	assign fdsu_ex2_result_lfn = 1'b0;
	assign ex2_expnt_result[9:0] = ex2_expnt_adder_op0_i[9:0] - ex2_expnt_adder_op1[9:0];
	assign ex2_sqrt_expnt_result[9:0] = {ex2_expnt_result[9], ex2_expnt_result[9:1]};
	assign ex2_srt_expnt_rst_o[9:0] = (fdsu_ex2_sqrt ? ex2_sqrt_expnt_result[9:0] : ex2_expnt_result[9:0]);
	assign fdsu_ex2_expnt_rst[9:0] = ex2_srt_expnt_rst_o[9:0];
	assign ex2_expnt_of = ~fdsu_ex2_expnt_rst[9] && (fdsu_ex2_expnt_rst[8] || (fdsu_ex2_expnt_rst[7] && |fdsu_ex2_expnt_rst[6:0]));
	assign ex2_potnt_of_pre = ((~fdsu_ex2_expnt_rst[9] && ~fdsu_ex2_expnt_rst[8]) && fdsu_ex2_expnt_rst[7]) && ~|fdsu_ex2_expnt_rst[6:0];
	assign ex2_potnt_of_o = ((ex2_potnt_of_pre && fdsu_ex2_op0_norm) && fdsu_ex2_op1_norm) && fdsu_ex2_div;
	assign ex2_expnt_uf = fdsu_ex2_expnt_rst[9] && (fdsu_ex2_expnt_rst[8:0] <= 9'h181);
	assign ex2_potnt_uf_pre = ((&fdsu_ex2_expnt_rst[9:7] && ~|fdsu_ex2_expnt_rst[6:2]) && fdsu_ex2_expnt_rst[1]) && !fdsu_ex2_expnt_rst[0];
	assign ex2_potnt_uf_o = (((ex2_potnt_uf_pre && fdsu_ex2_op0_norm) && fdsu_ex2_op1_norm) && fdsu_ex2_div) || (ex2_potnt_uf_pre && fdsu_ex2_op0_norm);
	assign ex2_of_o = ex2_of_plus;
	assign ex2_of_plus = ex2_div_of && fdsu_ex2_div;
	assign ex2_div_of = (fdsu_ex2_op0_norm && fdsu_ex2_op1_norm) && ex2_expnt_of;
	assign ex2_uf_o = ex2_uf_plus;
	assign ex2_uf_plus = ex2_div_uf && fdsu_ex2_div;
	assign ex2_div_uf = (fdsu_ex2_op0_norm && fdsu_ex2_op1_norm) && ex2_expnt_uf;
	assign ex2_id_nor_srt_skip = fdsu_ex2_expnt_rst[9] && (fdsu_ex2_expnt_rst[8:0] < 9'h16a);
	assign ex2_uf_srt_skip_o = ex2_id_nor_srt_skip;
	assign ex2_rslt_denorm_o = ex2_uf_o;
	always @(fdsu_ex2_expnt_rst[9:0])
		case (fdsu_ex2_expnt_rst[9:0])
			10'h382: ex2_result_denorm_round_add_num[23:0] = 24'h000001;
			10'h381: ex2_result_denorm_round_add_num[23:0] = 24'h000002;
			10'h380: ex2_result_denorm_round_add_num[23:0] = 24'h000004;
			10'h37f: ex2_result_denorm_round_add_num[23:0] = 24'h000008;
			10'h37e: ex2_result_denorm_round_add_num[23:0] = 24'h000010;
			10'h37d: ex2_result_denorm_round_add_num[23:0] = 24'h000020;
			10'h37c: ex2_result_denorm_round_add_num[23:0] = 24'h000040;
			10'h37b: ex2_result_denorm_round_add_num[23:0] = 24'h000080;
			10'h37a: ex2_result_denorm_round_add_num[23:0] = 24'h000100;
			10'h379: ex2_result_denorm_round_add_num[23:0] = 24'h000200;
			10'h378: ex2_result_denorm_round_add_num[23:0] = 24'h000400;
			10'h377: ex2_result_denorm_round_add_num[23:0] = 24'h000800;
			10'h376: ex2_result_denorm_round_add_num[23:0] = 24'h001000;
			10'h375: ex2_result_denorm_round_add_num[23:0] = 24'h002000;
			10'h374: ex2_result_denorm_round_add_num[23:0] = 24'h004000;
			10'h373: ex2_result_denorm_round_add_num[23:0] = 24'h008000;
			10'h372: ex2_result_denorm_round_add_num[23:0] = 24'h010000;
			10'h371: ex2_result_denorm_round_add_num[23:0] = 24'h020000;
			10'h370: ex2_result_denorm_round_add_num[23:0] = 24'h040000;
			10'h36f: ex2_result_denorm_round_add_num[23:0] = 24'h080000;
			10'h36e: ex2_result_denorm_round_add_num[23:0] = 24'h100000;
			10'h36d: ex2_result_denorm_round_add_num[23:0] = 24'h200000;
			10'h36c: ex2_result_denorm_round_add_num[23:0] = 24'h400000;
			10'h36b: ex2_result_denorm_round_add_num[23:0] = 24'h800000;
			default: ex2_result_denorm_round_add_num[23:0] = 24'h000000;
		endcase
	assign ex2_result_inf_o = ex2_of_plus && !fdsu_ex2_of_rm_lfn;
	assign ex2_result_lfn_o = fdsu_ex2_result_lfn || (ex2_of_plus && fdsu_ex2_of_rm_lfn);
	always @(posedge ex1_ex2_pipe_clk)
		if (ex1_pipedown_i)
			fdsu_ex3_result_denorm_round_add_num_o[23:0] <= {14'b00000000000000, ex1_expnt_adder_op1_i[9:0]};
		else if (ex2_pipedown_i)
			fdsu_ex3_result_denorm_round_add_num_o[23:0] <= ex2_result_denorm_round_add_num[23:0];
		else
			fdsu_ex3_result_denorm_round_add_num_o[23:0] <= fdsu_ex3_result_denorm_round_add_num_o[23:0];
	assign ex2_expnt_adder_op1 = fdsu_ex3_result_denorm_round_add_num_o[9:0];
	assign ex1_ex2_pipe_clk_en = ex1_pipedown_gate_i || ex2_pipedown_i;
	gated_clk_cell x_ex1_ex2_pipe_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(ex1_ex2_pipe_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(ex1_ex2_pipe_clk_en),
		.module_en_i(cp0_fpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	always @(posedge ex2_pipe_clk_i)
		if (ex2_pipedown_i) begin
			fdsu_ex3_rem_sign_o <= srt_remainder_sign;
			fdsu_ex3_rem_zero_o <= srt_remainder_zero_o;
			fdsu_ex3_id_srt_skip_o <= ex2_id_nor_srt_skip;
		end
		else begin
			fdsu_ex3_rem_sign_o <= fdsu_ex3_rem_sign_o;
			fdsu_ex3_rem_zero_o <= fdsu_ex3_rem_zero_o;
			fdsu_ex3_id_srt_skip_o <= fdsu_ex3_id_srt_skip_o;
		end
	always @(posedge qt_clk)
		if (ex1_pipedown_i)
			srt_remainder[31:0] <= ex1_remainder_i[31:0];
		else if (srt_sm_on_i)
			srt_remainder[31:0] <= srt_remainder_nxt[31:0];
		else
			srt_remainder[31:0] <= srt_remainder[31:0];
	gated_clk_cell x_srt_div_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(srt_div_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(srt_div_clk_en),
		.module_en_i(cp0_fpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign srt_div_clk_en = (ex1_pipedown_gate_i || ex1_save_op0_gate_i) || ex3_pipedown_i;
	always @(posedge srt_div_clk)
		if (ex1_save_op0_i)
			srt_divisor[25:0] <= {3'b000, ex1_oper_id_frac_i[51:29]};
		else if (ex1_pipedown_i)
			srt_divisor[25:0] <= {2'b00, ex1_divisor_i[23:0]};
		else if (ex3_pipedown_i)
			srt_divisor[25:0] <= ex3_frac_final_rst_i[25:0];
		else
			srt_divisor[25:0] <= srt_divisor[25:0];
	assign ex1_oper_id_frac_f_o[51:0] = {srt_divisor[22:0], 29'b00000000000000000000000000000};
	assign fdsu_ex4_frac_o[25:0] = srt_divisor[25:0];
	assign bound_sel[3:0] = (fdsu_ex2_div ? srt_divisor[23:20] : (ex2_srt_first_round_i ? 4'b1010 : total_qt_rt_30_o[28:25]));
	always @(bound_sel[3:0])
		case (bound_sel[3:0])
			4'b0000: begin
				digit_bound_1[7:0] = 8'b11110100;
				digit_bound_2[7:0] = 8'b11010001;
			end
			4'b1000: begin
				digit_bound_1[7:0] = 8'b11111001;
				digit_bound_2[7:0] = 8'b11100111;
			end
			4'b1001: begin
				digit_bound_1[7:0] = 8'b11111001;
				digit_bound_2[7:0] = 8'b11100100;
			end
			4'b1010: begin
				digit_bound_1[7:0] = 8'b11111000;
				digit_bound_2[7:0] = 8'b11100001;
			end
			4'b1011: begin
				digit_bound_1[7:0] = 8'b11110111;
				digit_bound_2[7:0] = 8'b11011111;
			end
			4'b1100: begin
				digit_bound_1[7:0] = 8'b11110111;
				digit_bound_2[7:0] = 8'b11011100;
			end
			4'b1101: begin
				digit_bound_1[7:0] = 8'b11110110;
				digit_bound_2[7:0] = 8'b11011001;
			end
			4'b1110: begin
				digit_bound_1[7:0] = 8'b11110101;
				digit_bound_2[7:0] = 8'b11010111;
			end
			4'b1111: begin
				digit_bound_1[7:0] = 8'b11110100;
				digit_bound_2[7:0] = 8'b11010001;
			end
			default: begin
				digit_bound_1[7:0] = 8'b11111001;
				digit_bound_2[7:0] = 8'b11100111;
			end
		endcase
	assign bound1_cmp_result[7:0] = qtrt_sel_rem[7:0] + digit_bound_1[7:0];
	assign bound2_cmp_result[7:0] = qtrt_sel_rem[7:0] + digit_bound_2[7:0];
	assign bound1_cmp_sign = bound1_cmp_result[7];
	assign bound2_cmp_sign = bound2_cmp_result[7];
	assign rem_sign = srt_remainder[29];
	always @(ex2_srt_first_round_i or fdsu_ex2_sqrt or srt_remainder[29:21])
		if (ex2_srt_first_round_i && fdsu_ex2_sqrt)
			qtrt_sel_rem[7:0] = {srt_remainder[29], srt_remainder[27:21]};
		else
			qtrt_sel_rem[7:0] = (srt_remainder[29] ? ~srt_remainder[29:22] : srt_remainder[29:22]);
	gated_clk_cell x_qt_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(qt_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(qt_clk_en),
		.module_en_i(cp0_fpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign qt_clk_en = srt_sm_on_i || ex1_pipedown_gate_i;
	always @(posedge qt_clk)
		if (ex1_pipedown_i) begin
			qt_rt_const_shift_std[29:0] <= 30'b010000000000000000000000000000;
			total_qt_rt_30_o[29:0] <= 30'b000000000000000000000000000000;
			total_qt_rt_minus_30[29:0] <= 30'b000000000000000000000000000000;
		end
		else if (srt_sm_on_i) begin
			qt_rt_const_shift_std[29:0] <= qt_rt_const_shift_std_next[29:0];
			total_qt_rt_30_o[29:0] <= total_qt_rt_30_next[29:0];
			total_qt_rt_minus_30[29:0] <= total_qt_rt_minus_30_next[29:0];
		end
		else begin
			qt_rt_const_shift_std[29:0] <= qt_rt_const_shift_std[29:0];
			total_qt_rt_30_o[29:0] <= total_qt_rt_30_o[29:0];
			total_qt_rt_minus_30[29:0] <= total_qt_rt_minus_30[29:0];
		end
	assign qt_rt_const_q1[29:0] = qt_rt_const_shift_std[29:0];
	assign qt_rt_const_q2[29:0] = {qt_rt_const_shift_std[28:0], 1'b0};
	assign qt_rt_const_q3[29:0] = qt_rt_const_q1[29:0] | qt_rt_const_q2[29:0];
	assign qt_rt_const_shift_std_next[29:0] = {2'b00, qt_rt_const_shift_std[29:2]};
	assign total_qt_rt_pre_sel[29:0] = (rem_sign ? total_qt_rt_minus_30[29:0] : total_qt_rt_30_o[29:0]);
	assign qt_rt_const_pre_sel_q2[29:0] = qt_rt_const_q2[29:0];
	assign qt_rt_mins_const_pre_sel_q2[29:0] = qt_rt_const_q1[29:0];
	assign qt_rt_const_pre_sel_q1[29:0] = (rem_sign ? qt_rt_const_q3[29:0] : qt_rt_const_q1[29:0]);
	assign qt_rt_mins_const_pre_sel_q1[29:0] = (rem_sign ? qt_rt_const_q2[29:0] : 30'b000000000000000000000000000000);
	always @(qt_rt_const_q3[29:0] or qt_rt_mins_const_pre_sel_q1[29:0] or bound1_cmp_sign or total_qt_rt_30_o[29:0] or qt_rt_mins_const_pre_sel_q2[29:0] or total_qt_rt_minus_30[29:0] or bound2_cmp_sign or qt_rt_const_pre_sel_q2[29:0] or qt_rt_const_pre_sel_q1[29:0] or total_qt_rt_pre_sel[29:0])
		casez ({bound1_cmp_sign, bound2_cmp_sign})
			2'b00: begin
				total_qt_rt_30_next[29:0] = total_qt_rt_pre_sel[29:0] | qt_rt_const_pre_sel_q2[29:0];
				total_qt_rt_minus_30_next[29:0] = total_qt_rt_pre_sel[29:0] | qt_rt_mins_const_pre_sel_q2[29:0];
			end
			2'b01: begin
				total_qt_rt_30_next[29:0] = total_qt_rt_pre_sel[29:0] | qt_rt_const_pre_sel_q1[29:0];
				total_qt_rt_minus_30_next[29:0] = total_qt_rt_pre_sel[29:0] | qt_rt_mins_const_pre_sel_q1[29:0];
			end
			2'b1z: begin
				total_qt_rt_30_next[29:0] = total_qt_rt_30_o[29:0];
				total_qt_rt_minus_30_next[29:0] = total_qt_rt_minus_30[29:0] | qt_rt_const_q3[29:0];
			end
			default: begin
				total_qt_rt_30_next[29:0] = 30'b000000000000000000000000000000;
				total_qt_rt_minus_30_next[29:0] = 30'b000000000000000000000000000000;
			end
		endcase
	assign div_qt_1_rem_add_op1[31:0] = ~{3'b000, srt_divisor[23:0], 5'b00000};
	assign div_qt_2_rem_add_op1[31:0] = ~{2'b00, srt_divisor[23:0], 6'b000000};
	assign div_qt_r1_rem_add_op1[31:0] = {3'b000, srt_divisor[23:0], 5'b00000};
	assign div_qt_r2_rem_add_op1[31:0] = {2'b00, srt_divisor[23:0], 6'b000000};
	assign sqrt_qt_1_rem_add_op1[31:0] = ~({2'b00, total_qt_rt_30_o[29:0]} | {3'b000, qt_rt_const_q1[29:1]});
	assign sqrt_qt_2_rem_add_op1[31:0] = ~({1'b0, total_qt_rt_30_o[29:0], 1'b0} | {1'b0, qt_rt_const_q1[29:0], 1'b0});
	assign sqrt_qt_r1_rem_add_op1[31:0] = (({2'b00, total_qt_rt_minus_30[29:0]} | {1'b0, qt_rt_const_q1[29:0], 1'b0}) | {2'b00, qt_rt_const_q1[29:0]}) | {3'b000, qt_rt_const_q1[29:1]};
	assign sqrt_qt_r2_rem_add_op1[31:0] = ({1'b0, total_qt_rt_minus_30[29:0], 1'b0} | {qt_rt_const_q1[29:0], 2'b00}) | {1'b0, qt_rt_const_q1[29:0], 1'b0};
	always @(div_qt_2_rem_add_op1[31:0] or sqrt_qt_r2_rem_add_op1[31:0] or sqrt_qt_r1_rem_add_op1[31:0] or rem_sign or div_qt_r2_rem_add_op1[31:0] or div_qt_1_rem_add_op1[31:0] or sqrt_qt_2_rem_add_op1[31:0] or fdsu_ex2_sqrt or div_qt_r1_rem_add_op1[31:0] or sqrt_qt_1_rem_add_op1[31:0])
		case ({rem_sign, fdsu_ex2_sqrt})
			2'b01: begin
				rem_add1_op1[31:0] = sqrt_qt_1_rem_add_op1[31:0];
				rem_add2_op1[31:0] = sqrt_qt_2_rem_add_op1[31:0];
			end
			2'b00: begin
				rem_add1_op1[31:0] = div_qt_1_rem_add_op1[31:0];
				rem_add2_op1[31:0] = div_qt_2_rem_add_op1[31:0];
			end
			2'b11: begin
				rem_add1_op1[31:0] = sqrt_qt_r1_rem_add_op1[31:0];
				rem_add2_op1[31:0] = sqrt_qt_r2_rem_add_op1[31:0];
			end
			2'b10: begin
				rem_add1_op1[31:0] = div_qt_r1_rem_add_op1[31:0];
				rem_add2_op1[31:0] = div_qt_r2_rem_add_op1[31:0];
			end
			default: begin
				rem_add1_op1[31:0] = 32'b00000000000000000000000000000000;
				rem_add2_op1[31:0] = 32'b00000000000000000000000000000000;
			end
		endcase
	assign srt_remainder_shift[31:0] = {srt_remainder[31], srt_remainder[28:0], 2'b00};
	assign cur_doub_rem_1[31:0] = (srt_remainder_shift[31:0] + rem_add1_op1[31:0]) + {31'b0000000000000000000000000000000, ~rem_sign};
	assign cur_doub_rem_2[31:0] = (srt_remainder_shift[31:0] + rem_add2_op1[31:0]) + {31'b0000000000000000000000000000000, ~rem_sign};
	assign cur_rem_1[31:0] = cur_doub_rem_1[31:0];
	assign cur_rem_2[31:0] = cur_doub_rem_2[31:0];
	always @(cur_rem_2[31:0] or bound1_cmp_sign or srt_remainder_shift[31:0] or bound2_cmp_sign or cur_rem_1[31:0])
		case ({bound1_cmp_sign, bound2_cmp_sign})
			2'b00: cur_rem[31:0] = cur_rem_2[31:0];
			2'b01: cur_rem[31:0] = cur_rem_1[31:0];
			default: cur_rem[31:0] = srt_remainder_shift[31:0];
		endcase
	assign srt_remainder_nxt[31:0] = cur_rem[31:0];
	assign srt_remainder_zero_o = ~|srt_remainder[31:0];
	assign srt_remainder_sign = srt_remainder[31];
endmodule
