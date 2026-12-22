// 直接子实例  gated_clk_cell ×1   ct_vfdsu_srt_radix16_with_sqrt ×1
// CoralNPU M4 | ct_vfdsu_srt | SV → Verilog
module ct_vfdsu_srt (
	cp0_vfpu_icg_en,
	cp0_yy_clk_en,
	cpurst_b,
	ex1_div,
	ex1_divisor,
	ex1_pipedown,
	ex1_remainder,
	ex1_sqrt,
	ex2_pipedown,
	ex2_srt_first_round,
	forever_cpuclk,
	pad_yy_icg_scan_en,
	srt_ctrl_rem_zero,
	srt_ctrl_skip_srt,
	srt_secd_round,
	srt_sm_on,
	total_qt_rt_58,
	vfdsu_ex2_div,
	vfdsu_ex2_double,
	vfdsu_ex2_dz,
	vfdsu_ex2_expnt_add0,
	vfdsu_ex2_expnt_add1,
	vfdsu_ex2_nv,
	vfdsu_ex2_of_rm_lfn,
	vfdsu_ex2_op0_norm,
	vfdsu_ex2_op1_norm,
	vfdsu_ex2_qnan_f,
	vfdsu_ex2_qnan_sign,
	vfdsu_ex2_result_inf,
	vfdsu_ex2_result_qnan,
	vfdsu_ex2_result_sign,
	vfdsu_ex2_result_zero,
	vfdsu_ex2_rm,
	vfdsu_ex2_single,
	vfdsu_ex2_half,
	vfdsu_ex2_bfloat,
	vfdsu_ex2_sqrt,
	vfdsu_ex2_srt_skip,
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
	vfdsu_ex3_uf
);
	input wire cp0_vfpu_icg_en;
	input wire cp0_yy_clk_en;
	input wire cpurst_b;
	input wire ex1_div;
	input wire [52:0] ex1_divisor;
	input wire ex1_pipedown;
	input wire [59:0] ex1_remainder;
	input wire ex1_sqrt;
	input wire ex2_pipedown;
	input wire ex2_srt_first_round;
	input wire forever_cpuclk;
	input wire pad_yy_icg_scan_en;
	input wire srt_secd_round;
	input wire srt_sm_on;
	input wire vfdsu_ex2_div;
	input wire vfdsu_ex2_double;
	input wire vfdsu_ex2_dz;
	input wire [12:0] vfdsu_ex2_expnt_add0;
	input wire [12:0] vfdsu_ex2_expnt_add1;
	input wire vfdsu_ex2_nv;
	input wire vfdsu_ex2_of_rm_lfn;
	input wire vfdsu_ex2_op0_norm;
	input wire vfdsu_ex2_op1_norm;
	input wire [51:0] vfdsu_ex2_qnan_f;
	input wire vfdsu_ex2_qnan_sign;
	input wire vfdsu_ex2_result_inf;
	input wire vfdsu_ex2_result_qnan;
	input wire vfdsu_ex2_result_sign;
	input wire vfdsu_ex2_result_zero;
	input wire [2:0] vfdsu_ex2_rm;
	input wire vfdsu_ex2_single;
	input wire vfdsu_ex2_half;
	input wire vfdsu_ex2_bfloat;
	input wire vfdsu_ex2_sqrt;
	input wire vfdsu_ex2_srt_skip;
	output wire srt_ctrl_rem_zero;
	output wire srt_ctrl_skip_srt;
	output wire [57:0] total_qt_rt_58;
	output reg [12:0] vfdsu_ex3_doub_expnt_rst;
	output reg vfdsu_ex3_double;
	output reg vfdsu_ex3_dz;
	output reg [12:0] vfdsu_ex3_half_expnt_rst;
	output reg [12:0] vfdsu_ex3_bfloat_expnt_rst;
	output reg vfdsu_ex3_id_srt_skip;
	output reg vfdsu_ex3_nv;
	output reg vfdsu_ex3_of;
	output reg vfdsu_ex3_potnt_of;
	output reg vfdsu_ex3_potnt_uf;
	output reg [51:0] vfdsu_ex3_qnan_f;
	output reg vfdsu_ex3_qnan_sign;
	output reg vfdsu_ex3_rem_sign;
	output wire vfdsu_ex3_rem_zero;
	output reg [52:0] vfdsu_ex3_result_denorm_round_add_num;
	output reg vfdsu_ex3_result_inf;
	output reg vfdsu_ex3_result_lfn;
	output reg vfdsu_ex3_result_qnan;
	output reg vfdsu_ex3_result_sign;
	output reg vfdsu_ex3_result_zero;
	output reg [2:0] vfdsu_ex3_rm;
	output reg vfdsu_ex3_rslt_denorm;
	output reg [8:0] vfdsu_ex3_sing_expnt_rst;
	output reg vfdsu_ex3_single;
	output reg vfdsu_ex3_half;
	output reg vfdsu_ex3_bfloat;
	output reg vfdsu_ex3_uf;
	reg [52:0] ex2_result_double_denorm_round_add_num;
	reg [52:0] ex2_result_half_denorm_round_add_num;
	reg [52:0] ex2_result_single_denorm_round_add_num;
	reg [52:0] ex2_result_bfloat_denorm_round_add_num;
	wire ex2_div_of;
	wire ex2_div_uf;
	wire ex2_doub_expnt_of;
	wire ex2_doub_expnt_uf;
	wire ex2_doub_potnt_of;
	wire ex2_doub_potnt_uf;
	wire ex2_double_id_nor_srt_skip;
	wire ex2_expnt_of;
	wire [12:0] ex2_expnt_result;
	wire ex2_expnt_uf;
	wire ex2_half_expnt_of;
	wire ex2_half_expnt_uf;
	wire ex2_half_id_nor_srt_skip;
	wire ex2_half_potnt_of;
	wire ex2_half_potnt_uf;
	wire ex2_bfloat_expnt_of;
	wire ex2_bfloat_expnt_uf;
	wire ex2_bfloat_id_nor_srt_skip;
	wire ex2_bfloat_potnt_of;
	wire ex2_bfloat_potnt_uf;
	wire ex2_id_nor_srt_skip;
	wire ex2_of;
	wire ex2_of_plus;
	wire ex2_pipe_clk;
	wire ex2_pipe_clk_en;
	wire ex2_potnt_of;
	wire ex2_potnt_of_pre;
	wire ex2_potnt_uf;
	wire ex2_potnt_uf_pre;
	wire [52:0] ex2_result_denorm_round_add_num;
	wire ex2_result_inf;
	wire ex2_result_lfn;
	wire ex2_result_qnan;
	wire ex2_result_zero;
	wire ex2_rslt_denorm;
	wire ex2_sing_expnt_of;
	wire ex2_sing_expnt_uf;
	wire ex2_sing_potnt_of;
	wire ex2_sing_potnt_uf;
	wire ex2_single_id_nor_srt_skip;
	wire [12:0] ex2_sqrt_expnt_result;
	wire ex2_uf;
	wire ex2_uf_plus;
	wire [6:0] initial_bound_sel_in;
	wire [55:0] initial_divisor_in;
	wire [60:0] initial_remainder_in;
	wire initial_srt_en;
	wire initial_srt_sel_div_in;
	wire initial_srt_sel_sqrt_in;
	wire srt_first_round;
	wire [60:0] srt_remainder;
	wire [59:0] srt_remainder_out;
	wire srt_remainder_sign;
	wire [57:0] total_qt_rt;
	wire [57:0] vdiv_qt_rt;
	wire [12:0] vfdsu_ex2_expnt_rst;
	assign vfdsu_ex2_expnt_rst[12:0] = (vfdsu_ex2_sqrt ? ex2_sqrt_expnt_result[12:0] : ex2_expnt_result[12:0]);
	assign ex2_sqrt_expnt_result[12:0] = {ex2_expnt_result[12], ex2_expnt_result[12:1]};
	assign ex2_expnt_result[12:0] = vfdsu_ex2_expnt_add0[12:0] - vfdsu_ex2_expnt_add1[12:0];
	assign ex2_doub_expnt_of = ~vfdsu_ex2_expnt_rst[12] && (vfdsu_ex2_expnt_rst[11] || (vfdsu_ex2_expnt_rst[10] && |vfdsu_ex2_expnt_rst[9:0]));
	assign ex2_sing_expnt_of = ~vfdsu_ex2_expnt_rst[9] && (vfdsu_ex2_expnt_rst[8] || (vfdsu_ex2_expnt_rst[7] && |vfdsu_ex2_expnt_rst[6:0]));
	assign ex2_half_expnt_of = ~vfdsu_ex2_expnt_rst[6] && (vfdsu_ex2_expnt_rst[5] || (vfdsu_ex2_expnt_rst[4] && |vfdsu_ex2_expnt_rst[3:0]));
	assign ex2_bfloat_expnt_of = ~vfdsu_ex2_expnt_rst[9] && (vfdsu_ex2_expnt_rst[8] || (vfdsu_ex2_expnt_rst[7] && |vfdsu_ex2_expnt_rst[6:0]));
	assign ex2_expnt_of = (vfdsu_ex2_double ? ex2_doub_expnt_of : (vfdsu_ex2_single ? ex2_sing_expnt_of : (vfdsu_ex2_half ? ex2_half_expnt_of : ex2_bfloat_expnt_of)));
	assign ex2_potnt_of_pre = (vfdsu_ex2_double ? ex2_doub_potnt_of : (vfdsu_ex2_single ? ex2_sing_potnt_of : (vfdsu_ex2_half ? ex2_half_potnt_of : ex2_bfloat_potnt_of)));
	assign ex2_potnt_uf_pre = (vfdsu_ex2_double ? ex2_doub_potnt_uf : (vfdsu_ex2_single ? ex2_sing_potnt_uf : (vfdsu_ex2_half ? ex2_half_potnt_uf : ex2_bfloat_potnt_uf)));
	assign ex2_expnt_uf = (vfdsu_ex2_double ? ex2_doub_expnt_uf : (vfdsu_ex2_single ? ex2_sing_expnt_uf : (vfdsu_ex2_half ? ex2_half_expnt_uf : ex2_bfloat_expnt_uf)));
	assign ex2_id_nor_srt_skip = (vfdsu_ex2_double ? ex2_double_id_nor_srt_skip : (vfdsu_ex2_single ? ex2_single_id_nor_srt_skip : (vfdsu_ex2_half ? ex2_half_id_nor_srt_skip : ex2_bfloat_id_nor_srt_skip)));
	assign ex2_result_denorm_round_add_num[52:0] = (vfdsu_ex2_double ? ex2_result_double_denorm_round_add_num[52:0] : (vfdsu_ex2_single ? ex2_result_single_denorm_round_add_num[52:0] : (vfdsu_ex2_half ? ex2_result_half_denorm_round_add_num[52:0] : ex2_result_bfloat_denorm_round_add_num[52:0])));
	assign ex2_doub_potnt_of = ((~vfdsu_ex2_expnt_rst[12] && ~vfdsu_ex2_expnt_rst[11]) && vfdsu_ex2_expnt_rst[10]) && ~|vfdsu_ex2_expnt_rst[9:0];
	assign ex2_sing_potnt_of = ((~vfdsu_ex2_expnt_rst[9] && ~vfdsu_ex2_expnt_rst[8]) && vfdsu_ex2_expnt_rst[7]) && ~|vfdsu_ex2_expnt_rst[6:0];
	assign ex2_half_potnt_of = ((~vfdsu_ex2_expnt_rst[6] && ~vfdsu_ex2_expnt_rst[5]) && vfdsu_ex2_expnt_rst[4]) && ~|vfdsu_ex2_expnt_rst[3:0];
	assign ex2_bfloat_potnt_of = ((~vfdsu_ex2_expnt_rst[9] && ~vfdsu_ex2_expnt_rst[8]) && vfdsu_ex2_expnt_rst[7]) && ~|vfdsu_ex2_expnt_rst[6:0];
	assign ex2_potnt_of = ((ex2_potnt_of_pre && vfdsu_ex2_op0_norm) && vfdsu_ex2_op1_norm) && vfdsu_ex2_div;
	assign ex2_doub_expnt_uf = vfdsu_ex2_expnt_rst[12] && (vfdsu_ex2_expnt_rst[11:0] <= 12'hc01);
	assign ex2_sing_expnt_uf = vfdsu_ex2_expnt_rst[12] && (vfdsu_ex2_expnt_rst[11:0] <= 12'hf81);
	assign ex2_bfloat_expnt_uf = vfdsu_ex2_expnt_rst[12] && (vfdsu_ex2_expnt_rst[11:0] <= 12'hf81);
	assign ex2_half_expnt_uf = vfdsu_ex2_expnt_rst[12] && (vfdsu_ex2_expnt_rst[11:0] <= 12'hff1);
	assign ex2_half_potnt_uf = ((&vfdsu_ex2_expnt_rst[6:4] && ~|vfdsu_ex2_expnt_rst[3:2]) && vfdsu_ex2_expnt_rst[1]) && !vfdsu_ex2_expnt_rst[0];
	assign ex2_doub_potnt_uf = ((&vfdsu_ex2_expnt_rst[12:10] && ~|vfdsu_ex2_expnt_rst[9:2]) && vfdsu_ex2_expnt_rst[1]) && !vfdsu_ex2_expnt_rst[0];
	assign ex2_sing_potnt_uf = ((&vfdsu_ex2_expnt_rst[9:7] && ~|vfdsu_ex2_expnt_rst[6:2]) && vfdsu_ex2_expnt_rst[1]) && !vfdsu_ex2_expnt_rst[0];
	assign ex2_bfloat_potnt_uf = ((&vfdsu_ex2_expnt_rst[9:7] && ~|vfdsu_ex2_expnt_rst[6:2]) && vfdsu_ex2_expnt_rst[1]) && !vfdsu_ex2_expnt_rst[0];
	assign ex2_potnt_uf = (((ex2_potnt_uf_pre && vfdsu_ex2_op0_norm) && vfdsu_ex2_op1_norm) && vfdsu_ex2_div) || (ex2_potnt_uf_pre && vfdsu_ex2_op0_norm);
	assign ex2_of = ex2_of_plus;
	assign ex2_of_plus = ex2_div_of && vfdsu_ex2_div;
	assign ex2_div_of = (vfdsu_ex2_op0_norm && vfdsu_ex2_op1_norm) && ex2_expnt_of;
	assign ex2_uf = ex2_uf_plus;
	assign ex2_uf_plus = ex2_div_uf && vfdsu_ex2_div;
	assign ex2_div_uf = (vfdsu_ex2_op0_norm && vfdsu_ex2_op1_norm) && ex2_expnt_uf;
	assign ex2_double_id_nor_srt_skip = vfdsu_ex2_expnt_rst[12] && (vfdsu_ex2_expnt_rst[11:0] < 12'hbcd);
	assign ex2_single_id_nor_srt_skip = vfdsu_ex2_expnt_rst[12] && (vfdsu_ex2_expnt_rst[11:0] < 12'hf6a);
	assign ex2_half_id_nor_srt_skip = vfdsu_ex2_expnt_rst[12] && (vfdsu_ex2_expnt_rst[11:0] < 12'hfe7);
	assign ex2_bfloat_id_nor_srt_skip = vfdsu_ex2_expnt_rst[12] && (vfdsu_ex2_expnt_rst[11:0] < 12'hf6a);
	assign ex2_rslt_denorm = ex2_uf;
	assign srt_ctrl_skip_srt = (ex2_of || ex2_id_nor_srt_skip) || vfdsu_ex2_srt_skip;
	always @(vfdsu_ex2_expnt_rst[12:0])
		case (vfdsu_ex2_expnt_rst[12:0])
			13'h1c02: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000001;
			13'h1c01: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000002;
			13'h1c00: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000004;
			13'h1bff: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000008;
			13'h1bfe: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000010;
			13'h1bfd: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000020;
			13'h1bfc: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000040;
			13'h1bfb: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000080;
			13'h1bfa: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000100;
			13'h1bf9: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000200;
			13'h1bf8: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000400;
			13'h1bf7: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000800;
			13'h1bf6: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000001000;
			13'h1bf5: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000002000;
			13'h1bf4: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000004000;
			13'h1bf3: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000008000;
			13'h1bf2: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000010000;
			13'h1bf1: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000020000;
			13'h1bf0: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000040000;
			13'h1bef: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000080000;
			13'h1bee: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000100000;
			13'h1bed: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000200000;
			13'h1bec: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000400000;
			13'h1beb: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000800000;
			13'h1bea: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000001000000;
			13'h1be9: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000002000000;
			13'h1be8: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000004000000;
			13'h1be7: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000008000000;
			13'h1be6: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000010000000;
			13'h1be5: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000020000000;
			13'h1be4: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000040000000;
			13'h1be3: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000080000000;
			13'h1be2: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000100000000;
			13'h1be1: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000200000000;
			13'h1be0: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000400000000;
			13'h1bdf: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000800000000;
			13'h1bde: ex2_result_double_denorm_round_add_num[52:0] = 53'h00001000000000;
			13'h1bdd: ex2_result_double_denorm_round_add_num[52:0] = 53'h00002000000000;
			13'h1bdc: ex2_result_double_denorm_round_add_num[52:0] = 53'h00004000000000;
			13'h1bdb: ex2_result_double_denorm_round_add_num[52:0] = 53'h00008000000000;
			13'h1bda: ex2_result_double_denorm_round_add_num[52:0] = 53'h00010000000000;
			13'h1bd9: ex2_result_double_denorm_round_add_num[52:0] = 53'h00020000000000;
			13'h1bd8: ex2_result_double_denorm_round_add_num[52:0] = 53'h00040000000000;
			13'h1bd7: ex2_result_double_denorm_round_add_num[52:0] = 53'h00080000000000;
			13'h1bd6: ex2_result_double_denorm_round_add_num[52:0] = 53'h00100000000000;
			13'h1bd5: ex2_result_double_denorm_round_add_num[52:0] = 53'h00200000000000;
			13'h1bd4: ex2_result_double_denorm_round_add_num[52:0] = 53'h00400000000000;
			13'h1bd3: ex2_result_double_denorm_round_add_num[52:0] = 53'h00800000000000;
			13'h1bd2: ex2_result_double_denorm_round_add_num[52:0] = 53'h01000000000000;
			13'h1bd1: ex2_result_double_denorm_round_add_num[52:0] = 53'h02000000000000;
			13'h1bd0: ex2_result_double_denorm_round_add_num[52:0] = 53'h04000000000000;
			13'h1bcf: ex2_result_double_denorm_round_add_num[52:0] = 53'h08000000000000;
			13'h1bce: ex2_result_double_denorm_round_add_num[52:0] = 53'h10000000000000;
			default: ex2_result_double_denorm_round_add_num[52:0] = 53'h00000000000000;
		endcase
	always @(vfdsu_ex2_expnt_rst[12:0])
		case (vfdsu_ex2_expnt_rst[12:0])
			13'h1f82: ex2_result_single_denorm_round_add_num[52:0] = 53'h00000020000000;
			13'h1f81: ex2_result_single_denorm_round_add_num[52:0] = 53'h00000040000000;
			13'h1f80: ex2_result_single_denorm_round_add_num[52:0] = 53'h00000080000000;
			13'h1f7f: ex2_result_single_denorm_round_add_num[52:0] = 53'h00000100000000;
			13'h1f7e: ex2_result_single_denorm_round_add_num[52:0] = 53'h00000200000000;
			13'h1f7d: ex2_result_single_denorm_round_add_num[52:0] = 53'h00000400000000;
			13'h1f7c: ex2_result_single_denorm_round_add_num[52:0] = 53'h00000800000000;
			13'h1f7b: ex2_result_single_denorm_round_add_num[52:0] = 53'h00001000000000;
			13'h1f7a: ex2_result_single_denorm_round_add_num[52:0] = 53'h00002000000000;
			13'h1f79: ex2_result_single_denorm_round_add_num[52:0] = 53'h00004000000000;
			13'h1f78: ex2_result_single_denorm_round_add_num[52:0] = 53'h00008000000000;
			13'h1f77: ex2_result_single_denorm_round_add_num[52:0] = 53'h00010000000000;
			13'h1f76: ex2_result_single_denorm_round_add_num[52:0] = 53'h00020000000000;
			13'h1f75: ex2_result_single_denorm_round_add_num[52:0] = 53'h00040000000000;
			13'h1f74: ex2_result_single_denorm_round_add_num[52:0] = 53'h00080000000000;
			13'h1f73: ex2_result_single_denorm_round_add_num[52:0] = 53'h00100000000000;
			13'h1f72: ex2_result_single_denorm_round_add_num[52:0] = 53'h00200000000000;
			13'h1f71: ex2_result_single_denorm_round_add_num[52:0] = 53'h00400000000000;
			13'h1f70: ex2_result_single_denorm_round_add_num[52:0] = 53'h00800000000000;
			13'h1f6f: ex2_result_single_denorm_round_add_num[52:0] = 53'h01000000000000;
			13'h1f6e: ex2_result_single_denorm_round_add_num[52:0] = 53'h02000000000000;
			13'h1f6d: ex2_result_single_denorm_round_add_num[52:0] = 53'h04000000000000;
			13'h1f6c: ex2_result_single_denorm_round_add_num[52:0] = 53'h08000000000000;
			13'h1f6b: ex2_result_single_denorm_round_add_num[52:0] = 53'h10000000000000;
			default: ex2_result_single_denorm_round_add_num[52:0] = 53'h00000000000000;
		endcase
	always @(vfdsu_ex2_expnt_rst[12:0])
		case (vfdsu_ex2_expnt_rst[12:0])
			13'h1ff2: ex2_result_half_denorm_round_add_num[52:0] = 53'h00040000000000;
			13'h1ff1: ex2_result_half_denorm_round_add_num[52:0] = 53'h00080000000000;
			13'h1ff0: ex2_result_half_denorm_round_add_num[52:0] = 53'h00100000000000;
			13'h1fef: ex2_result_half_denorm_round_add_num[52:0] = 53'h00200000000000;
			13'h1fee: ex2_result_half_denorm_round_add_num[52:0] = 53'h00400000000000;
			13'h1fed: ex2_result_half_denorm_round_add_num[52:0] = 53'h00800000000000;
			13'h1fec: ex2_result_half_denorm_round_add_num[52:0] = 53'h01000000000000;
			13'h1feb: ex2_result_half_denorm_round_add_num[52:0] = 53'h02000000000000;
			13'h1fea: ex2_result_half_denorm_round_add_num[52:0] = 53'h04000000000000;
			13'h1fe9: ex2_result_half_denorm_round_add_num[52:0] = 53'h08000000000000;
			13'h1fe8: ex2_result_half_denorm_round_add_num[52:0] = 53'h10000000000000;
			default: ex2_result_half_denorm_round_add_num[52:0] = 53'h00000000000000;
		endcase
	always @(vfdsu_ex2_expnt_rst[12:0])
		case (vfdsu_ex2_expnt_rst[12:0])
			13'h1f82: ex2_result_bfloat_denorm_round_add_num[52:0] = 53'h00200000000000;
			13'h1f81: ex2_result_bfloat_denorm_round_add_num[52:0] = 53'h00400000000000;
			13'h1f80: ex2_result_bfloat_denorm_round_add_num[52:0] = 53'h00800000000000;
			13'h1f7f: ex2_result_bfloat_denorm_round_add_num[52:0] = 53'h01000000000000;
			13'h1f7e: ex2_result_bfloat_denorm_round_add_num[52:0] = 53'h02000000000000;
			13'h1f7d: ex2_result_bfloat_denorm_round_add_num[52:0] = 53'h04000000000000;
			13'h1f7c: ex2_result_bfloat_denorm_round_add_num[52:0] = 53'h08000000000000;
			13'h1f7b: ex2_result_bfloat_denorm_round_add_num[52:0] = 53'h10000000000000;
			default: ex2_result_bfloat_denorm_round_add_num[52:0] = 53'h00000000000000;
		endcase
	assign ex2_result_zero = vfdsu_ex2_result_zero;
	assign ex2_result_qnan = vfdsu_ex2_result_qnan;
	assign ex2_result_inf = vfdsu_ex2_result_inf || (ex2_of_plus && !vfdsu_ex2_of_rm_lfn);
	assign ex2_result_lfn = ex2_of_plus && vfdsu_ex2_of_rm_lfn;
	gated_clk_cell x_ex2_pipe_clk(
		.clk_in(forever_cpuclk),
		.clk_out(ex2_pipe_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(ex2_pipe_clk_en),
		.module_en(cp0_vfpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign ex2_pipe_clk_en = ex2_pipedown;
	always @(posedge ex2_pipe_clk or negedge cpurst_b)
		if (!cpurst_b) begin
			vfdsu_ex3_result_zero <= 1'b0;
			vfdsu_ex3_result_qnan <= 1'b0;
			vfdsu_ex3_result_inf <= 1'b0;
			vfdsu_ex3_result_lfn <= 1'b0;
			vfdsu_ex3_of <= 1'b0;
			vfdsu_ex3_uf <= 1'b0;
			vfdsu_ex3_nv <= 1'b0;
			vfdsu_ex3_dz <= 1'b0;
			vfdsu_ex3_potnt_of <= 1'b0;
			vfdsu_ex3_potnt_uf <= 1'b0;
			vfdsu_ex3_rem_sign <= 1'b0;
			vfdsu_ex3_doub_expnt_rst[12:0] <= 13'b0000000000000;
			vfdsu_ex3_sing_expnt_rst[8:0] <= 9'b000000000;
			vfdsu_ex3_half_expnt_rst[12:0] <= 13'b0000000000000;
			vfdsu_ex3_bfloat_expnt_rst[12:0] <= 13'b0000000000000;
			vfdsu_ex3_result_sign <= 1'b0;
			vfdsu_ex3_qnan_sign <= 1'b0;
			vfdsu_ex3_qnan_f[51:0] <= 52'b0000000000000000000000000000000000000000000000000000;
			vfdsu_ex3_rm[2:0] <= 3'b000;
			vfdsu_ex3_result_denorm_round_add_num[52:0] <= 53'b00000000000000000000000000000000000000000000000000000;
			vfdsu_ex3_rslt_denorm <= 1'b0;
			vfdsu_ex3_id_srt_skip <= 1'b0;
			vfdsu_ex3_double <= 1'b0;
			vfdsu_ex3_single <= 1'b0;
			vfdsu_ex3_half <= 1'b0;
			vfdsu_ex3_bfloat <= 1'b0;
		end
		else if (ex2_pipedown) begin
			vfdsu_ex3_result_zero <= ex2_result_zero;
			vfdsu_ex3_result_qnan <= ex2_result_qnan;
			vfdsu_ex3_result_inf <= ex2_result_inf;
			vfdsu_ex3_result_lfn <= ex2_result_lfn;
			vfdsu_ex3_of <= ex2_of;
			vfdsu_ex3_uf <= ex2_uf;
			vfdsu_ex3_nv <= vfdsu_ex2_nv;
			vfdsu_ex3_dz <= vfdsu_ex2_dz;
			vfdsu_ex3_potnt_of <= ex2_potnt_of;
			vfdsu_ex3_potnt_uf <= ex2_potnt_uf;
			vfdsu_ex3_rem_sign <= srt_remainder_sign;
			vfdsu_ex3_doub_expnt_rst[12:0] <= vfdsu_ex2_expnt_rst[12:0];
			vfdsu_ex3_sing_expnt_rst[8:0] <= vfdsu_ex2_expnt_rst[8:0];
			vfdsu_ex3_half_expnt_rst[12:0] <= vfdsu_ex2_expnt_rst[12:0];
			vfdsu_ex3_bfloat_expnt_rst[12:0] <= vfdsu_ex2_expnt_rst[12:0];
			vfdsu_ex3_result_sign <= vfdsu_ex2_result_sign;
			vfdsu_ex3_qnan_sign <= vfdsu_ex2_qnan_sign;
			vfdsu_ex3_qnan_f[51:0] <= vfdsu_ex2_qnan_f[51:0];
			vfdsu_ex3_rm[2:0] <= vfdsu_ex2_rm[2:0];
			vfdsu_ex3_result_denorm_round_add_num[52:0] <= ex2_result_denorm_round_add_num[52:0];
			vfdsu_ex3_rslt_denorm <= ex2_rslt_denorm;
			vfdsu_ex3_id_srt_skip <= ex2_id_nor_srt_skip;
			vfdsu_ex3_double <= vfdsu_ex2_double;
			vfdsu_ex3_single <= vfdsu_ex2_single;
			vfdsu_ex3_half <= vfdsu_ex2_half;
			vfdsu_ex3_bfloat <= vfdsu_ex2_bfloat;
		end
		else begin
			vfdsu_ex3_result_zero <= vfdsu_ex3_result_zero;
			vfdsu_ex3_result_qnan <= vfdsu_ex3_result_qnan;
			vfdsu_ex3_result_inf <= vfdsu_ex3_result_inf;
			vfdsu_ex3_result_lfn <= vfdsu_ex3_result_lfn;
			vfdsu_ex3_of <= vfdsu_ex3_of;
			vfdsu_ex3_uf <= vfdsu_ex3_uf;
			vfdsu_ex3_nv <= vfdsu_ex3_nv;
			vfdsu_ex3_dz <= vfdsu_ex3_dz;
			vfdsu_ex3_potnt_of <= vfdsu_ex3_potnt_of;
			vfdsu_ex3_potnt_uf <= vfdsu_ex3_potnt_uf;
			vfdsu_ex3_rem_sign <= vfdsu_ex3_rem_sign;
			vfdsu_ex3_doub_expnt_rst[12:0] <= vfdsu_ex3_doub_expnt_rst[12:0];
			vfdsu_ex3_sing_expnt_rst[8:0] <= vfdsu_ex3_sing_expnt_rst[8:0];
			vfdsu_ex3_half_expnt_rst[12:0] <= vfdsu_ex3_half_expnt_rst[12:0];
			vfdsu_ex3_bfloat_expnt_rst[12:0] <= vfdsu_ex3_bfloat_expnt_rst[12:0];
			vfdsu_ex3_result_sign <= vfdsu_ex3_result_sign;
			vfdsu_ex3_qnan_sign <= vfdsu_ex3_qnan_sign;
			vfdsu_ex3_qnan_f[51:0] <= vfdsu_ex3_qnan_f[51:0];
			vfdsu_ex3_rm[2:0] <= vfdsu_ex3_rm[2:0];
			vfdsu_ex3_result_denorm_round_add_num[52:0] <= vfdsu_ex3_result_denorm_round_add_num[52:0];
			vfdsu_ex3_rslt_denorm <= vfdsu_ex3_rslt_denorm;
			vfdsu_ex3_id_srt_skip <= vfdsu_ex3_id_srt_skip;
			vfdsu_ex3_double <= vfdsu_ex3_double;
			vfdsu_ex3_single <= vfdsu_ex3_single;
			vfdsu_ex3_half <= vfdsu_ex3_half;
			vfdsu_ex3_bfloat <= vfdsu_ex3_bfloat;
		end
	assign vfdsu_ex3_rem_zero = ~|srt_remainder[60:0];
	assign srt_ctrl_rem_zero = vfdsu_ex3_rem_zero;
	assign initial_divisor_in[55:0] = {ex1_divisor[52:0], 3'b000};
	assign initial_remainder_in[60:0] = {2'b00, ex1_remainder[59:1]};
	assign initial_bound_sel_in[6:0] = (ex1_div ? initial_divisor_in[55:49] : {7 {1'b0}});
	assign initial_srt_en = ex1_pipedown;
	assign initial_srt_sel_div_in = ex1_div;
	assign initial_srt_sel_sqrt_in = ex1_sqrt;
	assign srt_first_round = ex2_srt_first_round;
	ct_vfdsu_srt_radix16_with_sqrt x_ct_vfdsu_srt_radix16_with_sqrt(
		.cp0_vfpu_icg_en(cp0_vfpu_icg_en),
		.cp0_yy_clk_en(cp0_yy_clk_en),
		.cpurst_b(cpurst_b),
		.forever_cpuclk(forever_cpuclk),
		.initial_bound_sel_in(initial_bound_sel_in),
		.initial_divisor_in(initial_divisor_in),
		.initial_remainder_in(initial_remainder_in),
		.initial_srt_en(initial_srt_en),
		.initial_srt_sel_div_in(initial_srt_sel_div_in),
		.initial_srt_sel_sqrt_in(initial_srt_sel_sqrt_in),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en),
		.srt_first_round(srt_first_round),
		.srt_remainder(srt_remainder),
		.srt_remainder_out(srt_remainder_out),
		.srt_remainder_sign(srt_remainder_sign),
		.srt_secd_round(srt_secd_round),
		.srt_sm_on(srt_sm_on),
		.total_qt_rt(total_qt_rt),
		.vdiv_qt_rt(vdiv_qt_rt)
	);
	assign total_qt_rt_58[57:0] = {total_qt_rt[57:2], 2'b00};
endmodule
