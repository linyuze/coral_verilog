// 直接子实例  gated_clk_cell ×1
// CoralNPU M4 | pa_fdsu_round_single | SV → Verilog
module pa_fdsu_round_single (
	cp0_fpu_icg_en_i,
	cp0_yy_clk_en_i,
	ex3_expnt_adjust_result_o,
	ex3_frac_final_rst_o,
	ex3_pipedown_i,
	ex3_rslt_denorm_o,
	fdsu_ex3_id_srt_skip_i,
	fdsu_ex3_rem_sign_i,
	fdsu_ex3_rem_zero_i,
	fdsu_ex3_result_denorm_round_add_num_i,
	fdsu_ex4_denorm_to_tiny_frac_o,
	fdsu_ex4_nx_o,
	fdsu_ex4_potnt_norm_o,
	fdsu_ex4_result_nor_o,
	fdsu_yy_expnt_rst_i,
	fdsu_yy_result_inf_i,
	fdsu_yy_result_lfn_i,
	fdsu_yy_result_sign_i,
	fdsu_yy_rm_i,
	fdsu_yy_rslt_denorm_i,
	forever_cpuclk_i,
	pad_yy_icg_scan_en_i,
	total_qt_rt_30_i
);
	input wire cp0_fpu_icg_en_i;  // 输入 cp fpu 时钟门控 使能
	input wire cp0_yy_clk_en_i;  // 输入 cp yy 时钟 使能
	input wire ex3_pipedown_i;  // 输入 ex
	input wire fdsu_ex3_id_srt_skip_i;  // 输入 fdsu ex 编号 srt skip
	input wire fdsu_ex3_rem_sign_i;  // 输入 fdsu ex rem 符号
	input wire fdsu_ex3_rem_zero_i;  // 输入 fdsu ex rem 零
	input wire [23:0] fdsu_ex3_result_denorm_round_add_num_i;  // 输入 fdsu ex round 加法 num
	input wire [9:0] fdsu_yy_expnt_rst_i;  // 输入 fdsu yy expnt 复位
	input wire fdsu_yy_result_inf_i;  // 输入 fdsu yy inf
	input wire fdsu_yy_result_lfn_i;  // 输入 fdsu yy lfn
	input wire fdsu_yy_result_sign_i;  // 输入 fdsu yy 符号
	input wire [2:0] fdsu_yy_rm_i;  // 输入 fdsu yy rm
	input wire fdsu_yy_rslt_denorm_i;  // 输入 fdsu yy rslt
	input wire forever_cpuclk_i;  // 输入 forever_cpuclk
	input wire pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	input wire [29:0] total_qt_rt_30_i;  // 输入 total qt rt
	output wire [9:0] ex3_expnt_adjust_result_o;  // 输出 ex expnt
	output wire [25:0] ex3_frac_final_rst_o;  // 输出 ex frac final 复位
	output wire ex3_rslt_denorm_o;  // 输出 ex rslt
	output reg fdsu_ex4_denorm_to_tiny_frac_o;  // 输出 fdsu ex to tiny frac
	output reg fdsu_ex4_nx_o;  // 输出 fdsu ex nx
	output reg [1:0] fdsu_ex4_potnt_norm_o;  // 输出 fdsu ex potnt norm
	output reg fdsu_ex4_result_nor_o;  // 输出 fdsu ex nor
	reg denorm_to_tiny_frac;
	reg [25:0] frac_add1_op1;
	reg frac_add_1;
	reg frac_orig;
	reg [25:0] frac_sub1_op1;
	reg frac_sub_1;
	reg [27:0] qt_result_single_denorm_for_round;
	reg single_denorm_lst_frac;
	wire ex3_denorm_eq;
	wire ex3_denorm_gr;
	wire ex3_denorm_lst_frac;
	wire ex3_denorm_nx;
	wire ex3_denorm_plus;
	wire ex3_denorm_potnt_norm;
	wire ex3_denorm_zero;
	wire [9:0] ex3_expnt_adjst;
	wire ex3_nx;
	wire ex3_pipe_clk;
	wire ex3_pipe_clk_en;
	wire [1:0] ex3_potnt_norm;
	wire ex3_qt_eq;
	wire ex3_qt_gr;
	wire ex3_qt_sing_lo3_not0;
	wire ex3_qt_sing_lo4_not0;
	wire ex3_qt_zero;
	wire ex3_rst_eq_1;
	wire ex3_rst_nor;
	wire ex3_single_denorm_eq;
	wire ex3_single_denorm_gr;
	wire ex3_single_denorm_zero;
	wire ex3_single_low_not_zero;
	wire [9:0] fdsu_ex3_expnt_rst;
	wire fdsu_ex3_result_inf;
	wire fdsu_ex3_result_lfn;
	wire fdsu_ex3_result_sign;
	wire [2:0] fdsu_ex3_rm;
	wire fdsu_ex3_rslt_denorm;
	wire [25:0] frac_add1_op1_with_denorm;
	wire [25:0] frac_add1_rst;
	wire frac_denorm_rdn_add_1;
	wire frac_denorm_rdn_sub_1;
	wire frac_denorm_rmm_add_1;
	wire frac_denorm_rne_add_1;
	wire frac_denorm_rtz_sub_1;
	wire frac_denorm_rup_add_1;
	wire frac_denorm_rup_sub_1;
	wire [25:0] frac_final_rst;
	wire frac_rdn_add_1;
	wire frac_rdn_sub_1;
	wire frac_rmm_add_1;
	wire frac_rne_add_1;
	wire frac_rtz_sub_1;
	wire frac_rup_add_1;
	wire frac_rup_sub_1;
	wire [25:0] frac_sub1_op1_with_denorm;
	wire [25:0] frac_sub1_rst;
	assign fdsu_ex3_result_sign = fdsu_yy_result_sign_i;
	assign fdsu_ex3_expnt_rst[9:0] = fdsu_yy_expnt_rst_i[9:0];
	assign fdsu_ex3_result_inf = fdsu_yy_result_inf_i;
	assign fdsu_ex3_result_lfn = fdsu_yy_result_lfn_i;
	assign fdsu_ex3_rm[2:0] = fdsu_yy_rm_i[2:0];
	assign fdsu_ex3_rslt_denorm = fdsu_yy_rslt_denorm_i;
	assign ex3_qt_sing_lo4_not0 = |total_qt_rt_30_i[3:0];
	assign ex3_qt_sing_lo3_not0 = |total_qt_rt_30_i[2:0];
	assign ex3_qt_gr = (total_qt_rt_30_i[28] ? total_qt_rt_30_i[4] && ex3_qt_sing_lo4_not0 : total_qt_rt_30_i[3] && ex3_qt_sing_lo3_not0);
	assign ex3_qt_eq = (total_qt_rt_30_i[28] ? total_qt_rt_30_i[4] && !ex3_qt_sing_lo4_not0 : total_qt_rt_30_i[3] && !ex3_qt_sing_lo3_not0);
	assign ex3_qt_zero = (total_qt_rt_30_i[28] ? ~|total_qt_rt_30_i[4:0] : ~|total_qt_rt_30_i[3:0]);
	assign ex3_rst_eq_1 = total_qt_rt_30_i[28] && ~|total_qt_rt_30_i[27:5];
	assign ex3_denorm_plus = !total_qt_rt_30_i[28] && (fdsu_ex3_expnt_rst[9:0] == 10'h382);
	assign ex3_denorm_potnt_norm = total_qt_rt_30_i[28] && (fdsu_ex3_expnt_rst[9:0] == 10'h381);
	assign ex3_rslt_denorm_o = ex3_denorm_plus || fdsu_ex3_rslt_denorm;
	always @(total_qt_rt_30_i[28:0] or fdsu_ex3_expnt_rst[9:0])
		case (fdsu_ex3_expnt_rst[9:0])
			10'h382: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[4:0], 23'b00000000000000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[5];
			end
			10'h381: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[5:0], 22'b0000000000000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[6];
			end
			10'h380: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[6:0], 21'b000000000000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[7];
			end
			10'h37f: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[7:0], 20'b00000000000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[8];
			end
			10'h37e: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[8:0], 19'b0000000000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[9];
			end
			10'h37d: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[9:0], 18'b000000000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[10];
			end
			10'h37c: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[10:0], 17'b00000000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[11];
			end
			10'h37b: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[11:0], 16'b0000000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[12];
			end
			10'h37a: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[12:0], 15'b000000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[13];
			end
			10'h379: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[13:0], 14'b00000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[14];
			end
			10'h378: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[14:0], 13'b0000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[15];
			end
			10'h377: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[15:0], 12'b000000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[16];
			end
			10'h376: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[16:0], 11'b00000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[17];
			end
			10'h375: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[17:0], 10'b0000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[18];
			end
			10'h374: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[18:0], 9'b000000000};
				single_denorm_lst_frac = total_qt_rt_30_i[19];
			end
			10'h373: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[19:0], 8'b00000000};
				single_denorm_lst_frac = total_qt_rt_30_i[20];
			end
			10'h372: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[20:0], 7'b0000000};
				single_denorm_lst_frac = total_qt_rt_30_i[21];
			end
			10'h371: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[21:0], 6'b000000};
				single_denorm_lst_frac = total_qt_rt_30_i[22];
			end
			10'h370: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[22:0], 5'b00000};
				single_denorm_lst_frac = total_qt_rt_30_i[23];
			end
			10'h36f: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[23:0], 4'b0000};
				single_denorm_lst_frac = total_qt_rt_30_i[24];
			end
			10'h36e: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[24:0], 3'b000};
				single_denorm_lst_frac = total_qt_rt_30_i[25];
			end
			10'h36d: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[25:0], 2'b00};
				single_denorm_lst_frac = total_qt_rt_30_i[26];
			end
			10'h36c: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[26:0], 1'b0};
				single_denorm_lst_frac = total_qt_rt_30_i[27];
			end
			10'h36b: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[27:0]};
				single_denorm_lst_frac = total_qt_rt_30_i[28];
			end
			default: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_30_i[28:1]};
				single_denorm_lst_frac = 1'b0;
			end
		endcase
	assign ex3_single_denorm_eq = qt_result_single_denorm_for_round[27] && !ex3_single_low_not_zero;
	assign ex3_single_low_not_zero = |qt_result_single_denorm_for_round[26:0];
	assign ex3_single_denorm_gr = qt_result_single_denorm_for_round[27] && ex3_single_low_not_zero;
	assign ex3_single_denorm_zero = !qt_result_single_denorm_for_round[27] && !ex3_single_low_not_zero;
	assign ex3_denorm_eq = ex3_single_denorm_eq;
	assign ex3_denorm_gr = ex3_single_denorm_gr;
	assign ex3_denorm_zero = ex3_single_denorm_zero;
	assign ex3_denorm_lst_frac = single_denorm_lst_frac;
	assign frac_rne_add_1 = ex3_qt_gr || (ex3_qt_eq && !fdsu_ex3_rem_sign_i);
	assign frac_rtz_sub_1 = ex3_qt_zero && fdsu_ex3_rem_sign_i;
	assign frac_rup_add_1 = !fdsu_ex3_result_sign && (!ex3_qt_zero || (!fdsu_ex3_rem_sign_i && !fdsu_ex3_rem_zero_i));
	assign frac_rup_sub_1 = fdsu_ex3_result_sign && (ex3_qt_zero && fdsu_ex3_rem_sign_i);
	assign frac_rdn_add_1 = fdsu_ex3_result_sign && (!ex3_qt_zero || (!fdsu_ex3_rem_sign_i && !fdsu_ex3_rem_zero_i));
	assign frac_rdn_sub_1 = !fdsu_ex3_result_sign && (ex3_qt_zero && fdsu_ex3_rem_sign_i);
	assign frac_rmm_add_1 = ex3_qt_gr || (ex3_qt_eq && !fdsu_ex3_rem_sign_i);
	assign frac_denorm_rne_add_1 = ex3_denorm_gr || (ex3_denorm_eq && ((fdsu_ex3_rem_zero_i && ex3_denorm_lst_frac) || (!fdsu_ex3_rem_zero_i && !fdsu_ex3_rem_sign_i)));
	assign frac_denorm_rtz_sub_1 = ex3_denorm_zero && fdsu_ex3_rem_sign_i;
	assign frac_denorm_rup_add_1 = !fdsu_ex3_result_sign && (!ex3_denorm_zero || (!fdsu_ex3_rem_sign_i && !fdsu_ex3_rem_zero_i));
	assign frac_denorm_rup_sub_1 = fdsu_ex3_result_sign && (ex3_denorm_zero && fdsu_ex3_rem_sign_i);
	assign frac_denorm_rdn_add_1 = fdsu_ex3_result_sign && (!ex3_denorm_zero || (!fdsu_ex3_rem_sign_i && !fdsu_ex3_rem_zero_i));
	assign frac_denorm_rdn_sub_1 = !fdsu_ex3_result_sign && (ex3_denorm_zero && fdsu_ex3_rem_sign_i);
	assign frac_denorm_rmm_add_1 = ex3_denorm_gr || (ex3_denorm_eq && !fdsu_ex3_rem_sign_i);
	always @(fdsu_ex3_rm[2:0] or frac_denorm_rdn_add_1 or frac_rne_add_1 or frac_denorm_rdn_sub_1 or fdsu_ex3_result_sign or frac_rup_add_1 or frac_denorm_rup_sub_1 or frac_rdn_sub_1 or frac_rtz_sub_1 or frac_rdn_add_1 or fdsu_ex3_id_srt_skip_i or frac_denorm_rtz_sub_1 or ex3_rslt_denorm_o or frac_rup_sub_1 or frac_denorm_rmm_add_1 or frac_denorm_rup_add_1 or frac_denorm_rne_add_1 or frac_rmm_add_1)
		case (fdsu_ex3_rm[2:0])
			3'b000: begin
				frac_add_1 = (ex3_rslt_denorm_o ? frac_denorm_rne_add_1 : frac_rne_add_1);
				frac_sub_1 = 1'b0;
				frac_orig = (ex3_rslt_denorm_o ? !frac_denorm_rne_add_1 : !frac_rne_add_1);
				denorm_to_tiny_frac = (fdsu_ex3_id_srt_skip_i ? 1'b0 : frac_denorm_rne_add_1);
			end
			3'b001: begin
				frac_add_1 = 1'b0;
				frac_sub_1 = (ex3_rslt_denorm_o ? frac_denorm_rtz_sub_1 : frac_rtz_sub_1);
				frac_orig = (ex3_rslt_denorm_o ? !frac_denorm_rtz_sub_1 : !frac_rtz_sub_1);
				denorm_to_tiny_frac = 1'b0;
			end
			3'b010: begin
				frac_add_1 = (ex3_rslt_denorm_o ? frac_denorm_rdn_add_1 : frac_rdn_add_1);
				frac_sub_1 = (ex3_rslt_denorm_o ? frac_denorm_rdn_sub_1 : frac_rdn_sub_1);
				frac_orig = (ex3_rslt_denorm_o ? !frac_denorm_rdn_add_1 && !frac_denorm_rdn_sub_1 : !frac_rdn_add_1 && !frac_rdn_sub_1);
				denorm_to_tiny_frac = (fdsu_ex3_id_srt_skip_i ? fdsu_ex3_result_sign : frac_denorm_rdn_add_1);
			end
			3'b011: begin
				frac_add_1 = (ex3_rslt_denorm_o ? frac_denorm_rup_add_1 : frac_rup_add_1);
				frac_sub_1 = (ex3_rslt_denorm_o ? frac_denorm_rup_sub_1 : frac_rup_sub_1);
				frac_orig = (ex3_rslt_denorm_o ? !frac_denorm_rup_add_1 && !frac_denorm_rup_sub_1 : !frac_rup_add_1 && !frac_rup_sub_1);
				denorm_to_tiny_frac = (fdsu_ex3_id_srt_skip_i ? !fdsu_ex3_result_sign : frac_denorm_rup_add_1);
			end
			3'b100: begin
				frac_add_1 = (ex3_rslt_denorm_o ? frac_denorm_rmm_add_1 : frac_rmm_add_1);
				frac_sub_1 = 1'b0;
				frac_orig = (ex3_rslt_denorm_o ? !frac_denorm_rmm_add_1 : !frac_rmm_add_1);
				denorm_to_tiny_frac = (fdsu_ex3_id_srt_skip_i ? 1'b0 : frac_denorm_rmm_add_1);
			end
			default: begin
				frac_add_1 = 1'b0;
				frac_sub_1 = 1'b0;
				frac_orig = 1'b0;
				denorm_to_tiny_frac = 1'b0;
			end
		endcase
	always @(total_qt_rt_30_i[28])
		case (total_qt_rt_30_i[28])
			1'b0: begin
				frac_add1_op1[25:0] = 26'b00000000000000000000000001;
				frac_sub1_op1[25:0] = {2'b11, {24 {1'b1}}};
			end
			1'b1: begin
				frac_add1_op1[25:0] = 26'b00000000000000000000000010;
				frac_sub1_op1[25:0] = {{25 {1'b1}}, 1'b0};
			end
			default: begin
				frac_add1_op1[25:0] = 26'b00000000000000000000000000;
				frac_sub1_op1[25:0] = 26'b00000000000000000000000000;
			end
		endcase
	assign frac_add1_rst[25:0] = {1'b0, total_qt_rt_30_i[28:4]} + frac_add1_op1_with_denorm[25:0];
	assign frac_add1_op1_with_denorm[25:0] = (ex3_rslt_denorm_o ? {1'b0, fdsu_ex3_result_denorm_round_add_num_i[23:0], 1'b0} : frac_add1_op1[25:0]);
	assign frac_sub1_rst[25:0] = (ex3_rst_eq_1 ? {3'b000, {23 {1'b1}}} : ({1'b0, total_qt_rt_30_i[28:4]} + frac_sub1_op1_with_denorm[25:0]) + {25'b0000000000000000000000000, ex3_rslt_denorm_o});
	assign frac_sub1_op1_with_denorm[25:0] = (ex3_rslt_denorm_o ? ~{1'b0, fdsu_ex3_result_denorm_round_add_num_i[23:0], 1'b0} : frac_sub1_op1[25:0]);
	assign frac_final_rst[25:0] = ((frac_add1_rst[25:0] & {26 {frac_add_1}}) | (frac_sub1_rst[25:0] & {26 {frac_sub_1}})) | ({1'b0, total_qt_rt_30_i[28:4]} & {26 {frac_orig}});
	assign ex3_rst_nor = !fdsu_ex3_result_inf && !fdsu_ex3_result_lfn;
	assign ex3_nx = ex3_rst_nor && ((!ex3_qt_zero || !fdsu_ex3_rem_zero_i) || ex3_denorm_nx);
	assign ex3_denorm_nx = ex3_rslt_denorm_o && (!ex3_denorm_zero || !fdsu_ex3_rem_zero_i);
	assign ex3_expnt_adjst[9:0] = 10'h07f;
	assign ex3_expnt_adjust_result_o[9:0] = fdsu_ex3_expnt_rst[9:0] + ex3_expnt_adjst[9:0];
	assign ex3_potnt_norm[1:0] = {ex3_denorm_plus, ex3_denorm_potnt_norm};
	gated_clk_cell x_ex3_pipe_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(ex3_pipe_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(ex3_pipe_clk_en),
		.module_en_i(cp0_fpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign ex3_pipe_clk_en = ex3_pipedown_i;
	always @(posedge ex3_pipe_clk)
		if (ex3_pipedown_i) begin
			fdsu_ex4_result_nor_o <= ex3_rst_nor;
			fdsu_ex4_nx_o <= ex3_nx;
			fdsu_ex4_denorm_to_tiny_frac_o <= denorm_to_tiny_frac;
			fdsu_ex4_potnt_norm_o[1:0] <= ex3_potnt_norm[1:0];
		end
		else begin
			fdsu_ex4_result_nor_o <= fdsu_ex4_result_nor_o;
			fdsu_ex4_nx_o <= fdsu_ex4_nx_o;
			fdsu_ex4_denorm_to_tiny_frac_o <= fdsu_ex4_denorm_to_tiny_frac_o;
			fdsu_ex4_potnt_norm_o[1:0] <= fdsu_ex4_potnt_norm_o[1:0];
		end
	assign ex3_frac_final_rst_o[25:0] = frac_final_rst[25:0];
endmodule
