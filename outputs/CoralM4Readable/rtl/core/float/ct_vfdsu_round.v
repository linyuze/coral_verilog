// 直接子实例  gated_clk_cell ×1
// CoralNPU M4 | ct_vfdsu_round | SV → Verilog
module ct_vfdsu_round (
	cp0_vfpu_icg_en,
	cp0_yy_clk_en,
	cpurst_b,
	ex3_pipedown,
	forever_cpuclk,
	pad_yy_icg_scan_en,
	total_qt_rt_58,
	vfdsu_ex2_of_rm_lfn,
	vfdsu_ex3_doub_expnt_rst,
	vfdsu_ex3_double,
	vfdsu_ex3_dz,
	vfdsu_ex3_half_expnt_rst,
	vfdsu_ex3_bfloat_expnt_rst,
	vfdsu_ex3_id_srt_skip,
	vfdsu_ex3_nv,
	vfdsu_ex3_of,
	vfdsu_ex3_potnt_of,
	vfdsu_ex3_potnt_uf,
	vfdsu_ex3_qnan_f,
	vfdsu_ex3_qnan_sign,
	vfdsu_ex3_rem_sign,
	vfdsu_ex3_rem_zero,
	vfdsu_ex3_result_denorm_round_add_num,
	vfdsu_ex3_result_inf,
	vfdsu_ex3_result_lfn,
	vfdsu_ex3_result_qnan,
	vfdsu_ex3_result_sign,
	vfdsu_ex3_result_zero,
	vfdsu_ex3_rm,
	vfdsu_ex3_rslt_denorm,
	vfdsu_ex3_sing_expnt_rst,
	vfdsu_ex3_single,
	vfdsu_ex3_half,
	vfdsu_ex3_bfloat,
	vfdsu_ex3_uf,
	vfdsu_ex4_denorm_to_tiny_frac,
	vfdsu_ex4_double,
	vfdsu_ex4_dz,
	vfdsu_ex4_expnt_rst,
	vfdsu_ex4_frac,
	vfdsu_ex4_nv,
	vfdsu_ex4_nx,
	vfdsu_ex4_of,
	vfdsu_ex4_of_rst_lfn,
	vfdsu_ex4_potnt_norm,
	vfdsu_ex4_potnt_of,
	vfdsu_ex4_potnt_uf,
	vfdsu_ex4_qnan_f,
	vfdsu_ex4_qnan_sign,
	vfdsu_ex4_result_inf,
	vfdsu_ex4_result_lfn,
	vfdsu_ex4_result_nor,
	vfdsu_ex4_result_qnan,
	vfdsu_ex4_result_sign,
	vfdsu_ex4_result_zero,
	vfdsu_ex4_rslt_denorm,
	vfdsu_ex4_single,
	vfdsu_ex4_half,
	vfdsu_ex4_bfloat,
	vfdsu_ex4_uf
);
	input wire cp0_vfpu_icg_en;
	input wire cp0_yy_clk_en;
	input wire cpurst_b;
	input wire ex3_pipedown;
	input wire forever_cpuclk;
	input wire pad_yy_icg_scan_en;
	input wire [57:0] total_qt_rt_58;
	input wire vfdsu_ex2_of_rm_lfn;
	input wire [12:0] vfdsu_ex3_doub_expnt_rst;
	input wire vfdsu_ex3_double;
	input wire vfdsu_ex3_dz;
	input wire [12:0] vfdsu_ex3_half_expnt_rst;
	input wire [12:0] vfdsu_ex3_bfloat_expnt_rst;
	input wire vfdsu_ex3_id_srt_skip;
	input wire vfdsu_ex3_nv;
	input wire vfdsu_ex3_of;
	input wire vfdsu_ex3_potnt_of;
	input wire vfdsu_ex3_potnt_uf;
	input wire [51:0] vfdsu_ex3_qnan_f;
	input wire vfdsu_ex3_qnan_sign;
	input wire vfdsu_ex3_rem_sign;
	input wire vfdsu_ex3_rem_zero;
	input wire [52:0] vfdsu_ex3_result_denorm_round_add_num;
	input wire vfdsu_ex3_result_inf;
	input wire vfdsu_ex3_result_lfn;
	input wire vfdsu_ex3_result_qnan;
	input wire vfdsu_ex3_result_sign;
	input wire vfdsu_ex3_result_zero;
	input wire [2:0] vfdsu_ex3_rm;
	input wire vfdsu_ex3_rslt_denorm;
	input wire [8:0] vfdsu_ex3_sing_expnt_rst;
	input wire vfdsu_ex3_single;
	input wire vfdsu_ex3_half;
	input wire vfdsu_ex3_bfloat;
	input wire vfdsu_ex3_uf;
	output reg vfdsu_ex4_denorm_to_tiny_frac;
	output reg vfdsu_ex4_double;
	output reg vfdsu_ex4_dz;
	output reg [12:0] vfdsu_ex4_expnt_rst;
	output reg [54:0] vfdsu_ex4_frac;
	output reg vfdsu_ex4_nv;
	output reg vfdsu_ex4_nx;
	output reg vfdsu_ex4_of;
	output reg vfdsu_ex4_of_rst_lfn;
	output reg [1:0] vfdsu_ex4_potnt_norm;
	output reg vfdsu_ex4_potnt_of;
	output reg vfdsu_ex4_potnt_uf;
	output reg [51:0] vfdsu_ex4_qnan_f;
	output reg vfdsu_ex4_qnan_sign;
	output reg vfdsu_ex4_result_inf;
	output reg vfdsu_ex4_result_lfn;
	output reg vfdsu_ex4_result_nor;
	output reg vfdsu_ex4_result_qnan;
	output reg vfdsu_ex4_result_sign;
	output reg vfdsu_ex4_result_zero;
	output reg vfdsu_ex4_rslt_denorm;
	output reg vfdsu_ex4_single;
	output reg vfdsu_ex4_half;
	output reg vfdsu_ex4_bfloat;
	output reg vfdsu_ex4_uf;
	reg denorm_to_tiny_frac;
	reg double_denorm_lst_frac;
	reg [54:0] frac_add1_op1;
	reg frac_add_1;
	reg frac_orig;
	reg [54:0] frac_sub1_op1;
	reg frac_sub_1;
	reg half_denorm_lst_frac;
	reg bfloat_denorm_lst_frac;
	reg [56:0] qt_result_double_denorm_for_round;
	reg [13:0] qt_result_half_denorm_for_round;
	reg [10:0] qt_result_bfloat_denorm_for_round;
	reg [27:0] qt_result_single_denorm_for_round;
	reg single_denorm_lst_frac;
	wire ex3_denorm_eq;
	wire ex3_denorm_gr;
	wire ex3_denorm_lst_frac;
	wire ex3_denorm_nx;
	wire ex3_denorm_plus;
	wire ex3_denorm_potnt_norm;
	wire ex3_denorm_zero;
	wire ex3_doub_denorm_plus;
	wire ex3_doub_denorm_potnt_norm;
	wire ex3_doub_eq;
	wire ex3_doub_gr;
	wire ex3_doub_rst_eq_1;
	wire ex3_doub_zero;
	wire ex3_double_denorm_eq;
	wire ex3_double_denorm_gr;
	wire ex3_double_denorm_zero;
	wire ex3_double_low_not_zero;
	wire [12:0] ex3_expnt_adjst;
	wire [12:0] ex3_expnt_adjust_result;
	wire ex3_half_denorm_eq;
	wire ex3_half_denorm_gr;
	wire ex3_half_denorm_plus;
	wire ex3_half_denorm_potnt_norm;
	wire ex3_half_denorm_zero;
	wire ex3_half_eq;
	wire ex3_half_gr;
	wire ex3_half_low_not_zero;
	wire ex3_half_rst_eq_1;
	wire ex3_half_zero;
	wire ex3_bfloat_denorm_eq;
	wire ex3_bfloat_denorm_gr;
	wire ex3_bfloat_denorm_plus;
	wire ex3_bfloat_denorm_potnt_norm;
	wire ex3_bfloat_denorm_zero;
	wire ex3_bfloat_eq;
	wire ex3_bfloat_gr;
	wire ex3_bfloat_low_not_zero;
	wire ex3_bfloat_rst_eq_1;
	wire ex3_bfloat_zero;
	wire ex3_nx;
	wire ex3_pipe_clk;
	wire ex3_pipe_clk_en;
	wire [1:0] ex3_potnt_norm;
	wire ex3_qt_doub_lo2_not0;
	wire ex3_qt_doub_lo3_not0;
	wire ex3_qt_eq;
	wire ex3_qt_gr;
	wire ex3_qt_half_lo2_not0;
	wire ex3_qt_half_lo3_not0;
	wire ex3_qt_bfloat_lo2_not0;
	wire ex3_qt_bfloat_lo3_not0;
	wire ex3_qt_sing_lo3_not0;
	wire ex3_qt_sing_lo4_not0;
	wire ex3_qt_zero;
	wire ex3_rslt_denorm;
	wire ex3_rst_eq_1;
	wire ex3_rst_nor;
	wire ex3_sing_denorm_plus;
	wire ex3_sing_denorm_potnt_norm;
	wire ex3_sing_eq;
	wire ex3_sing_gr;
	wire ex3_sing_rst_eq_1;
	wire ex3_sing_zero;
	wire ex3_single_denorm_eq;
	wire ex3_single_denorm_gr;
	wire ex3_single_denorm_zero;
	wire ex3_single_low_not_zero;
	wire [54:0] frac_add1_op1_with_denorm;
	wire [54:0] frac_add1_rst;
	wire frac_denorm_rdn_add_1;
	wire frac_denorm_rdn_sub_1;
	wire frac_denorm_rmm_add_1;
	wire frac_denorm_rne_add_1;
	wire frac_denorm_rtz_sub_1;
	wire frac_denorm_rup_add_1;
	wire frac_denorm_rup_sub_1;
	wire [54:0] frac_final_rst;
	wire frac_rdn_add_1;
	wire frac_rdn_sub_1;
	wire frac_rmm_add_1;
	wire frac_rne_add_1;
	wire frac_rtz_sub_1;
	wire frac_rup_add_1;
	wire frac_rup_sub_1;
	wire [54:0] frac_sub1_op1_with_denorm;
	wire [54:0] frac_sub1_rst;
	wire [12:0] vfdsu_ex3_expnt_rst;
	assign ex3_qt_half_lo3_not0 = |total_qt_rt_58[44:42];
	assign ex3_qt_half_lo2_not0 = |total_qt_rt_58[43:42];
	assign ex3_half_gr = (total_qt_rt_58[56] ? total_qt_rt_58[45] && ex3_qt_half_lo3_not0 : total_qt_rt_58[44] && ex3_qt_half_lo2_not0);
	assign ex3_half_eq = (total_qt_rt_58[56] ? total_qt_rt_58[45] && !ex3_qt_sing_lo4_not0 : total_qt_rt_58[44] && !ex3_qt_sing_lo3_not0);
	assign ex3_half_zero = (total_qt_rt_58[56] ? ~|total_qt_rt_58[45:42] : ~|total_qt_rt_58[44:42]);
	assign ex3_half_rst_eq_1 = total_qt_rt_58[56] && ~|total_qt_rt_58[55:46];
	assign ex3_half_denorm_plus = !total_qt_rt_58[56] && (vfdsu_ex3_expnt_rst[12:0] == 13'h1ff2);
	assign ex3_half_denorm_potnt_norm = total_qt_rt_58[56] && (vfdsu_ex3_expnt_rst[12:0] == 13'h1ff1);
	assign ex3_qt_bfloat_lo3_not0 = |total_qt_rt_58[47:45];
	assign ex3_qt_bfloat_lo2_not0 = |total_qt_rt_58[46:45];
	assign ex3_bfloat_gr = (total_qt_rt_58[56] ? total_qt_rt_58[48] && ex3_qt_bfloat_lo3_not0 : total_qt_rt_58[47] && ex3_qt_bfloat_lo2_not0);
	assign ex3_bfloat_eq = (total_qt_rt_58[56] ? total_qt_rt_58[48] && !ex3_qt_sing_lo4_not0 : total_qt_rt_58[47] && !ex3_qt_sing_lo3_not0);
	assign ex3_bfloat_zero = (total_qt_rt_58[56] ? ~|total_qt_rt_58[48:45] : ~|total_qt_rt_58[47:45]);
	assign ex3_bfloat_rst_eq_1 = total_qt_rt_58[56] && ~|total_qt_rt_58[55:49];
	assign ex3_bfloat_denorm_plus = !total_qt_rt_58[56] && (vfdsu_ex3_expnt_rst[12:0] == 13'h1f82);
	assign ex3_bfloat_denorm_potnt_norm = total_qt_rt_58[56] && (vfdsu_ex3_expnt_rst[12:0] == 13'h1f81);
	assign vfdsu_ex3_expnt_rst[12:0] = vfdsu_ex3_half_expnt_rst[12:0];
	assign ex3_qt_doub_lo3_not0 = |total_qt_rt_58[2:0];
	assign ex3_qt_doub_lo2_not0 = |total_qt_rt_58[1:0];
	assign ex3_qt_sing_lo4_not0 = |total_qt_rt_58[31:28];
	assign ex3_qt_sing_lo3_not0 = |total_qt_rt_58[30:28];
	assign ex3_doub_gr = (total_qt_rt_58[56] ? total_qt_rt_58[3] && ex3_qt_doub_lo3_not0 : total_qt_rt_58[2] && ex3_qt_doub_lo2_not0);
	assign ex3_sing_gr = (total_qt_rt_58[56] ? total_qt_rt_58[32] && ex3_qt_sing_lo4_not0 : total_qt_rt_58[31] && ex3_qt_sing_lo3_not0);
	assign ex3_doub_eq = (total_qt_rt_58[56] ? total_qt_rt_58[3] && !ex3_qt_doub_lo3_not0 : total_qt_rt_58[2] && !ex3_qt_doub_lo2_not0);
	assign ex3_sing_eq = (total_qt_rt_58[56] ? total_qt_rt_58[32] && !ex3_qt_sing_lo4_not0 : total_qt_rt_58[31] && !ex3_qt_sing_lo3_not0);
	assign ex3_doub_zero = (total_qt_rt_58[56] ? ~|total_qt_rt_58[3:0] : ~|total_qt_rt_58[2:0]);
	assign ex3_sing_zero = (total_qt_rt_58[56] ? ~|total_qt_rt_58[32:28] : ~|total_qt_rt_58[31:28]);
	assign ex3_doub_rst_eq_1 = total_qt_rt_58[56] && ~|total_qt_rt_58[55:4];
	assign ex3_sing_rst_eq_1 = total_qt_rt_58[56] && ~|total_qt_rt_58[55:33];
	assign ex3_doub_denorm_plus = !total_qt_rt_58[56] && (vfdsu_ex3_expnt_rst[12:0] == 13'h1c02);
	assign ex3_sing_denorm_plus = !total_qt_rt_58[56] && (vfdsu_ex3_expnt_rst[12:0] == 13'h1f82);
	assign ex3_doub_denorm_potnt_norm = total_qt_rt_58[56] && (vfdsu_ex3_expnt_rst[12:0] == 13'h1c01);
	assign ex3_sing_denorm_potnt_norm = total_qt_rt_58[56] && (vfdsu_ex3_expnt_rst[12:0] == 13'h1f81);
	assign ex3_rslt_denorm = ex3_denorm_plus || vfdsu_ex3_rslt_denorm;
	assign ex3_denorm_potnt_norm = (vfdsu_ex3_double ? ex3_doub_denorm_potnt_norm : (vfdsu_ex3_single ? ex3_sing_denorm_potnt_norm : (vfdsu_ex3_half ? ex3_half_denorm_potnt_norm : ex3_bfloat_denorm_potnt_norm)));
	assign ex3_rst_eq_1 = (vfdsu_ex3_double ? ex3_doub_rst_eq_1 : (vfdsu_ex3_single ? ex3_sing_rst_eq_1 : (vfdsu_ex3_half ? ex3_half_rst_eq_1 : ex3_bfloat_rst_eq_1)));
	assign ex3_qt_eq = (vfdsu_ex3_double ? ex3_doub_eq : (vfdsu_ex3_single ? ex3_sing_eq : (vfdsu_ex3_half ? ex3_half_eq : ex3_bfloat_eq)));
	assign ex3_qt_gr = (vfdsu_ex3_double ? ex3_doub_gr : (vfdsu_ex3_single ? ex3_sing_gr : (vfdsu_ex3_half ? ex3_half_gr : ex3_bfloat_gr)));
	assign ex3_qt_zero = (vfdsu_ex3_double ? ex3_doub_zero : (vfdsu_ex3_single ? ex3_sing_zero : (vfdsu_ex3_half ? ex3_half_zero : ex3_bfloat_zero)));
	assign ex3_denorm_plus = (vfdsu_ex3_double ? ex3_doub_denorm_plus : (vfdsu_ex3_single ? ex3_sing_denorm_plus : (vfdsu_ex3_half ? ex3_half_denorm_plus : ex3_bfloat_denorm_plus)));
	always @(vfdsu_ex3_doub_expnt_rst[12:0] or total_qt_rt_58[56:0])
		case (vfdsu_ex3_doub_expnt_rst[12:0])
			13'h1c02: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[3:0], 53'b00000000000000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[4];
			end
			13'h1c01: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[4:0], 52'b0000000000000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[5];
			end
			13'h1c00: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[5:0], 51'b000000000000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[6];
			end
			13'h1bff: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[6:0], 50'b00000000000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[7];
			end
			13'h1bfe: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[7:0], 49'b0000000000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[8];
			end
			13'h1bfd: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[8:0], 48'b000000000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[9];
			end
			13'h1bfc: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[9:0], 47'b00000000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[10];
			end
			13'h1bfb: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[10:0], 46'b0000000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[11];
			end
			13'h1bfa: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[11:0], 45'b000000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[12];
			end
			13'h1bf9: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[12:0], 44'b00000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[13];
			end
			13'h1bf8: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[13:0], 43'b0000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[14];
			end
			13'h1bf7: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[14:0], 42'b000000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[15];
			end
			13'h1bf6: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[15:0], 41'b00000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[16];
			end
			13'h1bf5: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[16:0], 40'b0000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[17];
			end
			13'h1bf4: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[17:0], 39'b000000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[18];
			end
			13'h1bf3: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[18:0], 38'b00000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[19];
			end
			13'h1bf2: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[19:0], 37'b0000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[20];
			end
			13'h1bf1: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[20:0], 36'b000000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[21];
			end
			13'h1bf0: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[21:0], 35'b00000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[22];
			end
			13'h1bef: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[22:0], 34'b0000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[23];
			end
			13'h1bee: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[23:0], 33'b000000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[24];
			end
			13'h1bed: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[24:0], 32'b00000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[25];
			end
			13'h1bec: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[25:0], 31'b0000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[26];
			end
			13'h1beb: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[26:0], 30'b000000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[27];
			end
			13'h1bea: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[27:0], 29'b00000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[28];
			end
			13'h1be9: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[28:0], 28'b0000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[29];
			end
			13'h1be8: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[29:0], 27'b000000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[30];
			end
			13'h1be7: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[30:0], 26'b00000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[31];
			end
			13'h1be6: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[31:0], 25'b0000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[32];
			end
			13'h1be5: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[32:0], 24'b000000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[33];
			end
			13'h1be4: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[33:0], 23'b00000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[34];
			end
			13'h1be3: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[34:0], 22'b0000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[35];
			end
			13'h1be2: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[35:0], 21'b000000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[36];
			end
			13'h1be1: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[36:0], 20'b00000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[37];
			end
			13'h1be0: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[37:0], 19'b0000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[38];
			end
			13'h1bdf: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[38:0], 18'b000000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[39];
			end
			13'h1bde: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[39:0], 17'b00000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[40];
			end
			13'h1bdd: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[40:0], 16'b0000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[41];
			end
			13'h1bdc: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[41:0], 15'b000000000000000};
				double_denorm_lst_frac = total_qt_rt_58[42];
			end
			13'h1bdb: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[42:0], 14'b00000000000000};
				double_denorm_lst_frac = total_qt_rt_58[43];
			end
			13'h1bda: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[43:0], 13'b0000000000000};
				double_denorm_lst_frac = total_qt_rt_58[44];
			end
			13'h1bd9: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[44:0], 12'b000000000000};
				double_denorm_lst_frac = total_qt_rt_58[45];
			end
			13'h1bd8: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[45:0], 11'b00000000000};
				double_denorm_lst_frac = total_qt_rt_58[46];
			end
			13'h1bd7: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[46:0], 10'b0000000000};
				double_denorm_lst_frac = total_qt_rt_58[47];
			end
			13'h1bd6: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[47:0], 9'b000000000};
				double_denorm_lst_frac = total_qt_rt_58[48];
			end
			13'h1bd5: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[48:0], 8'b00000000};
				double_denorm_lst_frac = total_qt_rt_58[49];
			end
			13'h1bd4: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[49:0], 7'b0000000};
				double_denorm_lst_frac = total_qt_rt_58[50];
			end
			13'h1bd3: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[50:0], 6'b000000};
				double_denorm_lst_frac = total_qt_rt_58[51];
			end
			13'h1bd2: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[51:0], 5'b00000};
				double_denorm_lst_frac = total_qt_rt_58[52];
			end
			13'h1bd1: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[52:0], 4'b0000};
				double_denorm_lst_frac = total_qt_rt_58[53];
			end
			13'h1bd0: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[53:0], 3'b000};
				double_denorm_lst_frac = total_qt_rt_58[54];
			end
			13'h1bcf: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[54:0], 2'b00};
				double_denorm_lst_frac = total_qt_rt_58[55];
			end
			13'h1bce: begin
				qt_result_double_denorm_for_round[56:0] = {total_qt_rt_58[55:0], 1'b0};
				double_denorm_lst_frac = total_qt_rt_58[56];
			end
			default: begin
				qt_result_double_denorm_for_round[56:0] = total_qt_rt_58[56:0];
				double_denorm_lst_frac = 1'b0;
			end
		endcase
	assign ex3_double_denorm_eq = qt_result_double_denorm_for_round[56] && !ex3_double_low_not_zero;
	assign ex3_double_low_not_zero = |qt_result_double_denorm_for_round[55:0];
	assign ex3_double_denorm_gr = qt_result_double_denorm_for_round[56] && ex3_double_low_not_zero;
	assign ex3_double_denorm_zero = !qt_result_double_denorm_for_round[56] && !ex3_double_low_not_zero;
	always @(vfdsu_ex3_sing_expnt_rst[8:0] or total_qt_rt_58[56:28])
		case (vfdsu_ex3_sing_expnt_rst[8:0])
			9'h182: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[32:28], 23'b00000000000000000000000};
				single_denorm_lst_frac = total_qt_rt_58[33];
			end
			9'h181: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[33:28], 22'b0000000000000000000000};
				single_denorm_lst_frac = total_qt_rt_58[34];
			end
			9'h180: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[34:28], 21'b000000000000000000000};
				single_denorm_lst_frac = total_qt_rt_58[35];
			end
			9'h17f: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[35:28], 20'b00000000000000000000};
				single_denorm_lst_frac = total_qt_rt_58[36];
			end
			9'h17e: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[36:28], 19'b0000000000000000000};
				single_denorm_lst_frac = total_qt_rt_58[37];
			end
			9'h17d: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[37:28], 18'b000000000000000000};
				single_denorm_lst_frac = total_qt_rt_58[38];
			end
			9'h17c: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[38:28], 17'b00000000000000000};
				single_denorm_lst_frac = total_qt_rt_58[39];
			end
			9'h17b: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[39:28], 16'b0000000000000000};
				single_denorm_lst_frac = total_qt_rt_58[40];
			end
			9'h17a: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[40:28], 15'b000000000000000};
				single_denorm_lst_frac = total_qt_rt_58[41];
			end
			9'h179: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[41:28], 14'b00000000000000};
				single_denorm_lst_frac = total_qt_rt_58[42];
			end
			9'h178: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[42:28], 13'b0000000000000};
				single_denorm_lst_frac = total_qt_rt_58[43];
			end
			9'h177: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[43:28], 12'b000000000000};
				single_denorm_lst_frac = total_qt_rt_58[44];
			end
			9'h176: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[44:28], 11'b00000000000};
				single_denorm_lst_frac = total_qt_rt_58[45];
			end
			9'h175: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[45:28], 10'b0000000000};
				single_denorm_lst_frac = total_qt_rt_58[46];
			end
			9'h174: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[46:28], 9'b000000000};
				single_denorm_lst_frac = total_qt_rt_58[47];
			end
			9'h173: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[47:28], 8'b00000000};
				single_denorm_lst_frac = total_qt_rt_58[48];
			end
			9'h172: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[48:28], 7'b0000000};
				single_denorm_lst_frac = total_qt_rt_58[49];
			end
			9'h171: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[49:28], 6'b000000};
				single_denorm_lst_frac = total_qt_rt_58[50];
			end
			9'h170: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[50:28], 5'b00000};
				single_denorm_lst_frac = total_qt_rt_58[51];
			end
			9'h16f: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[51:28], 4'b0000};
				single_denorm_lst_frac = total_qt_rt_58[52];
			end
			9'h16e: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[52:28], 3'b000};
				single_denorm_lst_frac = total_qt_rt_58[53];
			end
			9'h16d: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[53:28], 2'b00};
				single_denorm_lst_frac = total_qt_rt_58[54];
			end
			9'h16c: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[54:28], 1'b0};
				single_denorm_lst_frac = total_qt_rt_58[55];
			end
			9'h16b: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[55:28]};
				single_denorm_lst_frac = total_qt_rt_58[56];
			end
			default: begin
				qt_result_single_denorm_for_round[27:0] = {total_qt_rt_58[56:29]};
				single_denorm_lst_frac = 1'b0;
			end
		endcase
	assign ex3_single_denorm_eq = qt_result_single_denorm_for_round[27] && !ex3_single_low_not_zero;
	assign ex3_single_low_not_zero = |qt_result_single_denorm_for_round[26:0];
	assign ex3_single_denorm_gr = qt_result_single_denorm_for_round[27] && ex3_single_low_not_zero;
	assign ex3_single_denorm_zero = !qt_result_single_denorm_for_round[27] && !ex3_single_low_not_zero;
	always @(total_qt_rt_58[56:42] or vfdsu_ex3_half_expnt_rst[12:0])
		case (vfdsu_ex3_half_expnt_rst[12:0])
			13'h1ff2: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[45:42], 10'b0000000000};
				half_denorm_lst_frac = total_qt_rt_58[46];
			end
			13'h1ff1: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[46:42], 9'b000000000};
				half_denorm_lst_frac = total_qt_rt_58[47];
			end
			13'h1ff0: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[47:42], 8'b00000000};
				half_denorm_lst_frac = total_qt_rt_58[48];
			end
			13'h1fef: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[48:42], 7'b0000000};
				half_denorm_lst_frac = total_qt_rt_58[49];
			end
			13'h1fee: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[49:42], 6'b000000};
				half_denorm_lst_frac = total_qt_rt_58[50];
			end
			13'h1fed: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[50:42], 5'b00000};
				half_denorm_lst_frac = total_qt_rt_58[51];
			end
			13'h1fec: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[51:42], 4'b0000};
				half_denorm_lst_frac = total_qt_rt_58[52];
			end
			13'h1feb: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[52:42], 3'b000};
				half_denorm_lst_frac = total_qt_rt_58[53];
			end
			13'h1fea: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[53:42], 2'b00};
				half_denorm_lst_frac = total_qt_rt_58[54];
			end
			13'h1fe9: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[54:42], 1'b0};
				half_denorm_lst_frac = total_qt_rt_58[55];
			end
			13'h1fe8: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[55:42]};
				half_denorm_lst_frac = total_qt_rt_58[56];
			end
			default: begin
				qt_result_half_denorm_for_round[13:0] = {total_qt_rt_58[56:43]};
				half_denorm_lst_frac = 1'b0;
			end
		endcase
	assign ex3_half_denorm_eq = qt_result_half_denorm_for_round[13] && !ex3_half_low_not_zero;
	assign ex3_half_low_not_zero = |qt_result_half_denorm_for_round[12:0];
	assign ex3_half_denorm_gr = qt_result_half_denorm_for_round[13] && ex3_half_low_not_zero;
	assign ex3_half_denorm_zero = !qt_result_half_denorm_for_round[13] && !ex3_half_low_not_zero;
	always @(vfdsu_ex3_bfloat_expnt_rst[8:0] or total_qt_rt_58[56:45])
		case (vfdsu_ex3_bfloat_expnt_rst[8:0])
			9'h182: begin
				qt_result_bfloat_denorm_for_round[10:0] = {total_qt_rt_58[48:45], 7'b0000000};
				bfloat_denorm_lst_frac = total_qt_rt_58[49];
			end
			9'h181: begin
				qt_result_bfloat_denorm_for_round[10:0] = {total_qt_rt_58[49:45], 6'b000000};
				bfloat_denorm_lst_frac = total_qt_rt_58[50];
			end
			9'h180: begin
				qt_result_bfloat_denorm_for_round[10:0] = {total_qt_rt_58[50:45], 5'b00000};
				bfloat_denorm_lst_frac = total_qt_rt_58[51];
			end
			9'h17f: begin
				qt_result_bfloat_denorm_for_round[10:0] = {total_qt_rt_58[51:45], 4'b0000};
				bfloat_denorm_lst_frac = total_qt_rt_58[52];
			end
			9'h17e: begin
				qt_result_bfloat_denorm_for_round[10:0] = {total_qt_rt_58[52:45], 3'b000};
				bfloat_denorm_lst_frac = total_qt_rt_58[53];
			end
			9'h17d: begin
				qt_result_bfloat_denorm_for_round[10:0] = {total_qt_rt_58[53:45], 2'b00};
				bfloat_denorm_lst_frac = total_qt_rt_58[54];
			end
			9'h17c: begin
				qt_result_bfloat_denorm_for_round[10:0] = {total_qt_rt_58[54:45], 1'b0};
				bfloat_denorm_lst_frac = total_qt_rt_58[55];
			end
			9'h17b: begin
				qt_result_bfloat_denorm_for_round[10:0] = {total_qt_rt_58[55:45]};
				bfloat_denorm_lst_frac = total_qt_rt_58[56];
			end
			9'h17a: begin
				qt_result_bfloat_denorm_for_round[10:0] = {total_qt_rt_58[56:46]};
				bfloat_denorm_lst_frac = 1'b0;
			end
			default: begin
				qt_result_bfloat_denorm_for_round[10:0] = 11'b00000000000;
				bfloat_denorm_lst_frac = 1'b0;
			end
		endcase
	assign ex3_bfloat_denorm_eq = qt_result_bfloat_denorm_for_round[10] && !ex3_bfloat_low_not_zero;
	assign ex3_bfloat_low_not_zero = |qt_result_bfloat_denorm_for_round[9:0];
	assign ex3_bfloat_denorm_gr = qt_result_bfloat_denorm_for_round[10] && ex3_bfloat_low_not_zero;
	assign ex3_bfloat_denorm_zero = !qt_result_bfloat_denorm_for_round[10] && !ex3_bfloat_low_not_zero;
	assign ex3_denorm_eq = (vfdsu_ex3_double ? ex3_double_denorm_eq : (vfdsu_ex3_single ? ex3_single_denorm_eq : (vfdsu_ex3_half ? ex3_half_denorm_eq : ex3_bfloat_denorm_eq)));
	assign ex3_denorm_gr = (vfdsu_ex3_double ? ex3_double_denorm_gr : (vfdsu_ex3_single ? ex3_single_denorm_gr : (vfdsu_ex3_half ? ex3_half_denorm_gr : ex3_bfloat_denorm_gr)));
	assign ex3_denorm_zero = (vfdsu_ex3_double ? ex3_double_denorm_zero : (vfdsu_ex3_single ? ex3_single_denorm_zero : (vfdsu_ex3_half ? ex3_half_denorm_zero : ex3_bfloat_denorm_zero)));
	assign ex3_denorm_lst_frac = (vfdsu_ex3_double ? double_denorm_lst_frac : (vfdsu_ex3_single ? single_denorm_lst_frac : (vfdsu_ex3_half ? half_denorm_lst_frac : bfloat_denorm_lst_frac)));
	assign frac_rne_add_1 = ex3_qt_gr || (ex3_qt_eq && !vfdsu_ex3_rem_sign);
	assign frac_rtz_sub_1 = ex3_qt_zero && vfdsu_ex3_rem_sign;
	assign frac_rup_add_1 = !vfdsu_ex3_result_sign && (!ex3_qt_zero || (!vfdsu_ex3_rem_sign && !vfdsu_ex3_rem_zero));
	assign frac_rup_sub_1 = vfdsu_ex3_result_sign && (ex3_qt_zero && vfdsu_ex3_rem_sign);
	assign frac_rdn_add_1 = vfdsu_ex3_result_sign && (!ex3_qt_zero || (!vfdsu_ex3_rem_sign && !vfdsu_ex3_rem_zero));
	assign frac_rdn_sub_1 = !vfdsu_ex3_result_sign && (ex3_qt_zero && vfdsu_ex3_rem_sign);
	assign frac_rmm_add_1 = ex3_qt_gr || (ex3_qt_eq && !vfdsu_ex3_rem_sign);
	assign frac_denorm_rne_add_1 = ex3_denorm_gr || (ex3_denorm_eq && ((vfdsu_ex3_rem_zero && ex3_denorm_lst_frac) || (!vfdsu_ex3_rem_zero && !vfdsu_ex3_rem_sign)));
	assign frac_denorm_rtz_sub_1 = ex3_denorm_zero && vfdsu_ex3_rem_sign;
	assign frac_denorm_rup_add_1 = !vfdsu_ex3_result_sign && (!ex3_denorm_zero || (!vfdsu_ex3_rem_sign && !vfdsu_ex3_rem_zero));
	assign frac_denorm_rup_sub_1 = vfdsu_ex3_result_sign && (ex3_denorm_zero && vfdsu_ex3_rem_sign);
	assign frac_denorm_rdn_add_1 = vfdsu_ex3_result_sign && (!ex3_denorm_zero || (!vfdsu_ex3_rem_sign && !vfdsu_ex3_rem_zero));
	assign frac_denorm_rdn_sub_1 = !vfdsu_ex3_result_sign && (ex3_denorm_zero && vfdsu_ex3_rem_sign);
	assign frac_denorm_rmm_add_1 = ex3_denorm_gr || (ex3_denorm_eq && !vfdsu_ex3_rem_sign);
	always @(vfdsu_ex3_result_sign or frac_rtz_sub_1 or frac_rdn_add_1 or frac_denorm_rtz_sub_1 or frac_rup_sub_1 or frac_denorm_rmm_add_1 or frac_denorm_rne_add_1 or frac_rmm_add_1 or frac_denorm_rdn_add_1 or frac_rne_add_1 or frac_denorm_rdn_sub_1 or frac_rup_add_1 or frac_denorm_rup_sub_1 or frac_rdn_sub_1 or ex3_rslt_denorm or vfdsu_ex3_rm[2:0] or frac_denorm_rup_add_1 or vfdsu_ex3_id_srt_skip)
		case (vfdsu_ex3_rm[2:0])
			3'b000: begin
				frac_add_1 = (ex3_rslt_denorm ? frac_denorm_rne_add_1 : frac_rne_add_1);
				frac_sub_1 = 1'b0;
				frac_orig = (ex3_rslt_denorm ? !frac_denorm_rne_add_1 : !frac_rne_add_1);
				denorm_to_tiny_frac = (vfdsu_ex3_id_srt_skip ? 1'b0 : frac_denorm_rne_add_1);
			end
			3'b001: begin
				frac_add_1 = 1'b0;
				frac_sub_1 = (ex3_rslt_denorm ? frac_denorm_rtz_sub_1 : frac_rtz_sub_1);
				frac_orig = (ex3_rslt_denorm ? !frac_denorm_rtz_sub_1 : !frac_rtz_sub_1);
				denorm_to_tiny_frac = 1'b0;
			end
			3'b010: begin
				frac_add_1 = (ex3_rslt_denorm ? frac_denorm_rdn_add_1 : frac_rdn_add_1);
				frac_sub_1 = (ex3_rslt_denorm ? frac_denorm_rdn_sub_1 : frac_rdn_sub_1);
				frac_orig = (ex3_rslt_denorm ? !frac_denorm_rdn_add_1 && !frac_denorm_rdn_sub_1 : !frac_rdn_add_1 && !frac_rdn_sub_1);
				denorm_to_tiny_frac = (vfdsu_ex3_id_srt_skip ? vfdsu_ex3_result_sign : frac_denorm_rdn_add_1);
			end
			3'b011: begin
				frac_add_1 = (ex3_rslt_denorm ? frac_denorm_rup_add_1 : frac_rup_add_1);
				frac_sub_1 = (ex3_rslt_denorm ? frac_denorm_rup_sub_1 : frac_rup_sub_1);
				frac_orig = (ex3_rslt_denorm ? !frac_denorm_rup_add_1 && !frac_denorm_rup_sub_1 : !frac_rup_add_1 && !frac_rup_sub_1);
				denorm_to_tiny_frac = (vfdsu_ex3_id_srt_skip ? !vfdsu_ex3_result_sign : frac_denorm_rup_add_1);
			end
			3'b100: begin
				frac_add_1 = (ex3_rslt_denorm ? frac_denorm_rmm_add_1 : frac_rmm_add_1);
				frac_sub_1 = 1'b0;
				frac_orig = (ex3_rslt_denorm ? !frac_denorm_rmm_add_1 : !frac_rmm_add_1);
				denorm_to_tiny_frac = (vfdsu_ex3_id_srt_skip ? 1'b0 : frac_denorm_rmm_add_1);
			end
			default: begin
				frac_add_1 = 1'b0;
				frac_sub_1 = 1'b0;
				frac_orig = 1'b0;
				denorm_to_tiny_frac = 1'b0;
			end
		endcase
	always @(total_qt_rt_58[56] or vfdsu_ex3_single or vfdsu_ex3_double or vfdsu_ex3_half or vfdsu_ex3_bfloat)
		case ({total_qt_rt_58[56], vfdsu_ex3_double, vfdsu_ex3_single})
			3'b001: begin
				frac_add1_op1[54:0] = 55'b0000000000000000000000000100000000000000000000000000000;
				frac_sub1_op1[54:0] = {2'b11, {24 {1'b1}}, 29'b00000000000000000000000000000};
			end
			3'b010: begin
				frac_add1_op1[54:0] = 55'b0000000000000000000000000000000000000000000000000000001;
				frac_sub1_op1[54:0] = {55 {1'b1}};
			end
			3'b101: begin
				frac_add1_op1[54:0] = 55'b0000000000000000000000001000000000000000000000000000000;
				frac_sub1_op1[54:0] = {{25 {1'b1}}, 30'b000000000000000000000000000000};
			end
			3'b110: begin
				frac_add1_op1[54:0] = 55'b0000000000000000000000000000000000000000000000000000010;
				frac_sub1_op1[54:0] = {{54 {1'b1}}, 1'b0};
			end
			3'b100:
				if (vfdsu_ex3_half) begin
					frac_add1_op1[54:0] = 55'b0000000000010000000000000000000000000000000000000000000;
					frac_sub1_op1[54:0] = {{12 {1'b1}}, 43'b0000000000000000000000000000000000000000000};
				end
				else begin
					frac_add1_op1[54:0] = 55'b0000000010000000000000000000000000000000000000000000000;
					frac_sub1_op1[54:0] = {{9 {1'b1}}, 46'b0000000000000000000000000000000000000000000000};
				end
			3'b000:
				if (vfdsu_ex3_half) begin
					frac_add1_op1[54:0] = 55'b0000000000001000000000000000000000000000000000000000000;
					frac_sub1_op1[54:0] = {{13 {1'b1}}, 42'b000000000000000000000000000000000000000000};
				end
				else begin
					frac_add1_op1[54:0] = 55'b0000000001000000000000000000000000000000000000000000000;
					frac_sub1_op1[54:0] = {{10 {1'b1}}, 45'b000000000000000000000000000000000000000000000};
				end
			default: begin
				frac_add1_op1[54:0] = 55'b0000000000000000000000000000000000000000000000000000000;
				frac_sub1_op1[54:0] = 55'b0000000000000000000000000000000000000000000000000000000;
			end
		endcase
	assign frac_add1_rst[54:0] = {1'b0, total_qt_rt_58[56:3]} + frac_add1_op1_with_denorm[54:0];
	assign frac_add1_op1_with_denorm[54:0] = (ex3_rslt_denorm ? {1'b0, vfdsu_ex3_result_denorm_round_add_num[52:0], 1'b0} : frac_add1_op1[54:0]);
	assign frac_sub1_rst[54:0] = (ex3_rst_eq_1 ? {2'b00, {53 {1'b1}}} : ({1'b0, total_qt_rt_58[56:3]} + frac_sub1_op1_with_denorm[54:0]) + {54'b000000000000000000000000000000000000000000000000000000, ex3_rslt_denorm});
	assign frac_sub1_op1_with_denorm[54:0] = (ex3_rslt_denorm ? ~{1'b0, vfdsu_ex3_result_denorm_round_add_num[52:0], 1'b0} : frac_sub1_op1[54:0]);
	assign frac_final_rst[54:0] = ((frac_add1_rst[54:0] & {55 {frac_add_1}}) | (frac_sub1_rst[54:0] & {55 {frac_sub_1}})) | ({1'b0, total_qt_rt_58[56:3]} & {55 {frac_orig}});
	assign ex3_rst_nor = ((!vfdsu_ex3_result_zero && !vfdsu_ex3_result_qnan) && !vfdsu_ex3_result_inf) && !vfdsu_ex3_result_lfn;
	assign ex3_nx = ex3_rst_nor && ((!ex3_qt_zero || !vfdsu_ex3_rem_zero) || ex3_denorm_nx);
	assign ex3_denorm_nx = ex3_rslt_denorm && (!ex3_denorm_zero || !vfdsu_ex3_rem_zero);
	assign ex3_expnt_adjst[12:0] = (vfdsu_ex3_double ? 13'h03ff : (vfdsu_ex3_single ? 13'h007f : (vfdsu_ex3_half ? 13'h000f : 13'h007f)));
	assign ex3_expnt_adjust_result[12:0] = vfdsu_ex3_expnt_rst[12:0] + ex3_expnt_adjst[12:0];
	assign ex3_potnt_norm[1:0] = {ex3_denorm_plus, ex3_denorm_potnt_norm};
	gated_clk_cell x_ex3_pipe_clk(
		.clk_in(forever_cpuclk),
		.clk_out(ex3_pipe_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(ex3_pipe_clk_en),
		.module_en(cp0_vfpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign ex3_pipe_clk_en = ex3_pipedown;
	always @(posedge ex3_pipe_clk or negedge cpurst_b)
		if (!cpurst_b) begin
			vfdsu_ex4_result_zero <= 1'b0;
			vfdsu_ex4_result_qnan <= 1'b0;
			vfdsu_ex4_result_inf <= 1'b0;
			vfdsu_ex4_result_lfn <= 1'b0;
			vfdsu_ex4_result_sign <= 1'b0;
			vfdsu_ex4_potnt_of <= 1'b0;
			vfdsu_ex4_potnt_uf <= 1'b0;
			vfdsu_ex4_result_nor <= 1'b0;
			vfdsu_ex4_expnt_rst[12:0] <= 13'b0000000000000;
			vfdsu_ex4_nv <= 1'b0;
			vfdsu_ex4_nx <= 1'b0;
			vfdsu_ex4_uf <= 1'b0;
			vfdsu_ex4_of <= 1'b0;
			vfdsu_ex4_dz <= 1'b0;
			vfdsu_ex4_of_rst_lfn <= 1'b0;
			vfdsu_ex4_frac[54:0] <= 55'b0000000000000000000000000000000000000000000000000000000;
			vfdsu_ex4_qnan_sign <= 1'b0;
			vfdsu_ex4_qnan_f[51:0] <= 52'b0000000000000000000000000000000000000000000000000000;
			vfdsu_ex4_rslt_denorm <= 1'b0;
			vfdsu_ex4_denorm_to_tiny_frac <= 1'b0;
			vfdsu_ex4_potnt_norm[1:0] <= 2'b00;
			vfdsu_ex4_double <= 1'b0;
			vfdsu_ex4_single <= 1'b0;
			vfdsu_ex4_half <= 1'b0;
			vfdsu_ex4_bfloat <= 1'b0;
		end
		else if (ex3_pipedown) begin
			vfdsu_ex4_result_zero <= vfdsu_ex3_result_zero;
			vfdsu_ex4_result_qnan <= vfdsu_ex3_result_qnan;
			vfdsu_ex4_result_inf <= vfdsu_ex3_result_inf;
			vfdsu_ex4_result_lfn <= vfdsu_ex3_result_lfn;
			vfdsu_ex4_result_sign <= vfdsu_ex3_result_sign;
			vfdsu_ex4_potnt_of <= vfdsu_ex3_potnt_of;
			vfdsu_ex4_potnt_uf <= vfdsu_ex3_potnt_uf;
			vfdsu_ex4_result_nor <= ex3_rst_nor;
			vfdsu_ex4_expnt_rst[12:0] <= ex3_expnt_adjust_result[12:0];
			vfdsu_ex4_nv <= vfdsu_ex3_nv;
			vfdsu_ex4_nx <= ex3_nx;
			vfdsu_ex4_uf <= vfdsu_ex3_uf;
			vfdsu_ex4_of <= vfdsu_ex3_of;
			vfdsu_ex4_dz <= vfdsu_ex3_dz;
			vfdsu_ex4_of_rst_lfn <= vfdsu_ex2_of_rm_lfn;
			vfdsu_ex4_frac[54:0] <= frac_final_rst[54:0];
			vfdsu_ex4_qnan_sign <= vfdsu_ex3_qnan_sign;
			vfdsu_ex4_qnan_f[51:0] <= vfdsu_ex3_qnan_f[51:0];
			vfdsu_ex4_rslt_denorm <= ex3_rslt_denorm;
			vfdsu_ex4_denorm_to_tiny_frac <= denorm_to_tiny_frac;
			vfdsu_ex4_potnt_norm[1:0] <= ex3_potnt_norm[1:0];
			vfdsu_ex4_double <= vfdsu_ex3_double;
			vfdsu_ex4_single <= vfdsu_ex3_single;
			vfdsu_ex4_half <= vfdsu_ex3_half;
			vfdsu_ex4_bfloat <= vfdsu_ex3_bfloat;
		end
		else begin
			vfdsu_ex4_result_zero <= vfdsu_ex4_result_zero;
			vfdsu_ex4_result_qnan <= vfdsu_ex4_result_qnan;
			vfdsu_ex4_result_inf <= vfdsu_ex4_result_inf;
			vfdsu_ex4_result_lfn <= vfdsu_ex4_result_lfn;
			vfdsu_ex4_result_sign <= vfdsu_ex4_result_sign;
			vfdsu_ex4_potnt_of <= vfdsu_ex4_potnt_of;
			vfdsu_ex4_potnt_uf <= vfdsu_ex4_potnt_uf;
			vfdsu_ex4_result_nor <= vfdsu_ex4_result_nor;
			vfdsu_ex4_expnt_rst[12:0] <= vfdsu_ex4_expnt_rst[12:0];
			vfdsu_ex4_nv <= vfdsu_ex4_nv;
			vfdsu_ex4_nx <= vfdsu_ex4_nx;
			vfdsu_ex4_uf <= vfdsu_ex4_uf;
			vfdsu_ex4_of <= vfdsu_ex4_of;
			vfdsu_ex4_dz <= vfdsu_ex4_dz;
			vfdsu_ex4_of_rst_lfn <= vfdsu_ex4_of_rst_lfn;
			vfdsu_ex4_frac[54:0] <= vfdsu_ex4_frac[54:0];
			vfdsu_ex4_qnan_sign <= vfdsu_ex4_qnan_sign;
			vfdsu_ex4_qnan_f[51:0] <= vfdsu_ex4_qnan_f[51:0];
			vfdsu_ex4_rslt_denorm <= vfdsu_ex4_rslt_denorm;
			vfdsu_ex4_denorm_to_tiny_frac <= vfdsu_ex4_denorm_to_tiny_frac;
			vfdsu_ex4_potnt_norm[1:0] <= vfdsu_ex4_potnt_norm[1:0];
			vfdsu_ex4_double <= vfdsu_ex4_double;
			vfdsu_ex4_single <= vfdsu_ex4_single;
			vfdsu_ex4_half <= vfdsu_ex4_half;
			vfdsu_ex4_bfloat <= vfdsu_ex4_bfloat;
		end
endmodule
