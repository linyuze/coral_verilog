// 直接子实例  gated_clk_cell ×2   ct_vfdsu_srt_radix16_bound_table ×1
// CoralNPU M4 | ct_vfdsu_srt_radix16_with_sqrt | SV → Verilog
module ct_vfdsu_srt_radix16_with_sqrt (
	cp0_vfpu_icg_en_i,
	cp0_yy_clk_en_i,
	cpurst_b_i,
	forever_cpuclk_i,
	initial_bound_sel_in_i,
	initial_divisor_in_i,
	initial_remainder_in_i,
	initial_srt_en_i,
	initial_srt_sel_div_in_i,
	initial_srt_sel_sqrt_in_i,
	pad_yy_icg_scan_en_i,
	srt_first_round_i,
	srt_remainder_o,
	srt_remainder_out_o,
	srt_remainder_sign_o,
	srt_secd_round_i,
	srt_sm_on_i,
	total_qt_rt_o,
	vdiv_qt_rt_o
);
	input wire cp0_vfpu_icg_en_i;  // 输入 cp vfpu 时钟门控 使能
	input wire cp0_yy_clk_en_i;  // 输入 cp yy 时钟 使能
	input wire cpurst_b_i;  // 输入 b
	input wire forever_cpuclk_i;  // 输入 forever_cpuclk
	input wire [6:0] initial_bound_sel_in_i;  // 输入 bound 选择 in
	input wire [55:0] initial_divisor_in_i;  // 输入 in
	input wire [60:0] initial_remainder_in_i;  // 输入 in
	input wire initial_srt_en_i;  // 输入 srt 使能
	input wire initial_srt_sel_div_in_i;  // 输入 srt 选择 除法 in
	input wire initial_srt_sel_sqrt_in_i;  // 输入 srt 选择 开方 in
	input wire pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	input wire srt_first_round_i;  // 输入 srt first round
	input wire srt_secd_round_i;  // 输入 srt secd round
	input wire srt_sm_on_i;  // 输入 srt sm on
	output reg [60:0] srt_remainder_o;  // 输出 srt
	output wire [59:0] srt_remainder_out_o;  // 输出 srt out
	output wire srt_remainder_sign_o;  // 输出 srt 符号
	output reg [57:0] total_qt_rt_o;  // 输出 total qt rt
	output wire [57:0] vdiv_qt_rt_o;  // 输出 vdiv qt rt
	reg [6:0] bound_sel;
	reg [60:0] cur_rem;
	reg [57:0] qt_rt_const_shift_std;
	reg [55:0] srt_divisor;
	reg [60:0] srt_remainder_minus;
	reg [60:0] srt_remainder_minus_nxt;
	reg srt_sel_div;
	reg srt_sel_sqrt;
	reg [57:0] total_qt_rt_minus;
	reg [57:0] total_qt_rt_minus_next;
	reg [57:0] total_qt_rt_next;
	wire bound1_cmp_sign;
	wire bound2_cmp_sign;
	wire bound3_cmp_sign;
	wire bound4_cmp_sign;
	wire bound5_cmp_sign;
	wire bound6_cmp_sign;
	wire bound7_cmp_sign;
	wire bound8_cmp_sign;
	wire bound9_cmp_sign;
	wire [8:0] bound_cmp_sign;
	wire [60:0] cur_rem_1;
	wire [60:0] cur_rem_2;
	wire [60:0] cur_rem_3;
	wire [60:0] cur_rem_4;
	wire [60:0] cur_rem_5;
	wire [60:0] cur_rem_6;
	wire [60:0] cur_rem_7;
	wire [60:0] cur_rem_8;
	wire [60:0] cur_rem_9;
	wire [11:0] digit_bound_1;
	wire [11:0] digit_bound_2;
	wire [11:0] digit_bound_3;
	wire [11:0] digit_bound_4;
	wire [11:0] digit_bound_5;
	wire [11:0] digit_bound_6;
	wire [11:0] digit_bound_7;
	wire [11:0] digit_bound_8;
	wire [11:0] digit_bound_9;
	wire [60:0] div_qt_1_rem_add_op1;
	wire [60:0] div_qt_2_rem_add_op1;
	wire [60:0] div_qt_3_rem_add_op1_0;
	wire [60:0] div_qt_3_rem_add_op1_1;
	wire [60:0] div_qt_4_rem_add_op1;
	wire [60:0] div_qt_5_rem_add_op1_0;
	wire [60:0] div_qt_5_rem_add_op1_1;
	wire [60:0] div_qt_6_rem_add_op1_0;
	wire [60:0] div_qt_6_rem_add_op1_1;
	wire [60:0] div_qt_7_rem_add_op1_0;
	wire [60:0] div_qt_7_rem_add_op1_1;
	wire [60:0] div_qt_8_rem_add_op1;
	wire [60:0] div_qt_9_rem_add_op1_0;
	wire [60:0] div_qt_9_rem_add_op1_1;
	wire [60:0] div_qt_r1_rem_add_op1;
	wire [60:0] div_qt_r2_rem_add_op1;
	wire [60:0] div_qt_r3_rem_add_op1_0;
	wire [60:0] div_qt_r3_rem_add_op1_1;
	wire [60:0] div_qt_r4_rem_add_op1;
	wire [60:0] div_qt_r5_rem_add_op1_0;
	wire [60:0] div_qt_r5_rem_add_op1_1;
	wire [60:0] div_qt_r6_rem_add_op1_0;
	wire [60:0] div_qt_r6_rem_add_op1_1;
	wire [60:0] div_qt_r7_rem_add_op1_0;
	wire [60:0] div_qt_r7_rem_add_op1_1;
	wire [60:0] div_qt_r8_rem_add_op1;
	wire [60:0] div_qt_r9_rem_add_op1_0;
	wire [60:0] div_qt_r9_rem_add_op1_1;
	wire [60:0] div_rem_add1_op1;
	wire [60:0] div_rem_add2_op1;
	wire [60:0] div_rem_add3_op1_0;
	wire [60:0] div_rem_add3_op1_1;
	wire [60:0] div_rem_add4_op1;
	wire [60:0] div_rem_add5_op1_0;
	wire [60:0] div_rem_add5_op1_1;
	wire [60:0] div_rem_add6_op1_0;
	wire [60:0] div_rem_add6_op1_1;
	wire [60:0] div_rem_add7_op1_0;
	wire [60:0] div_rem_add7_op1_1;
	wire [60:0] div_rem_add8_op1;
	wire [60:0] div_rem_add9_op1_0;
	wire [60:0] div_rem_add9_op1_1;
	wire [11:0] part_rem;
	wire [62:0] qt_rt_const_q1;
	wire [62:0] qt_rt_const_q10;
	wire [62:0] qt_rt_const_q11;
	wire [62:0] qt_rt_const_q112;
	wire [62:0] qt_rt_const_q12;
	wire [62:0] qt_rt_const_q128;
	wire [62:0] qt_rt_const_q13;
	wire [62:0] qt_rt_const_q14;
	wire [62:0] qt_rt_const_q15;
	wire [62:0] qt_rt_const_q16;
	wire [62:0] qt_rt_const_q17;
	wire [62:0] qt_rt_const_q192;
	wire [62:0] qt_rt_const_q2;
	wire [62:0] qt_rt_const_q23;
	wire [62:0] qt_rt_const_q24;
	wire [62:0] qt_rt_const_q27;
	wire [62:0] qt_rt_const_q3;
	wire [62:0] qt_rt_const_q31;
	wire [62:0] qt_rt_const_q32;
	wire [62:0] qt_rt_const_q4;
	wire [62:0] qt_rt_const_q44;
	wire [62:0] qt_rt_const_q5;
	wire [62:0] qt_rt_const_q56;
	wire [62:0] qt_rt_const_q6;
	wire [62:0] qt_rt_const_q60;
	wire [62:0] qt_rt_const_q64;
	wire [62:0] qt_rt_const_q7;
	wire [62:0] qt_rt_const_q8;
	wire [62:0] qt_rt_const_q80;
	wire [62:0] qt_rt_const_q9;
	wire [57:0] qt_rt_const_shift_std_next;
	wire [60:0] rem_add1_op1;
	wire [60:0] rem_add2_op1;
	wire [60:0] rem_add3_op1_0;
	wire [60:0] rem_add3_op1_1;
	wire [60:0] rem_add4_op1;
	wire [60:0] rem_add5_op1_0;
	wire [60:0] rem_add5_op1_1;
	wire [60:0] rem_add6_op1_0;
	wire [60:0] rem_add6_op1_1;
	wire [60:0] rem_add7_op1_0;
	wire [60:0] rem_add7_op1_1;
	wire [60:0] rem_add8_op1;
	wire [60:0] rem_add9_op1_0;
	wire [60:0] rem_add9_op1_1;
	wire [60:0] rem_minus_minus_6;
	wire rem_sign;
	wire [60:0] remainder_minus_nor_nxt_0;
	wire [60:0] remainder_minus_nor_nxt_1;
	wire [60:0] remainder_minus_nor_nxt_2;
	wire [60:0] remainder_minus_nor_nxt_3;
	wire [60:0] remainder_minus_nor_nxt_4;
	wire [60:0] remainder_minus_nor_nxt_5;
	wire [60:0] remainder_minus_nor_nxt_6;
	wire [60:0] remainder_minus_nor_nxt_7;
	wire [60:0] remainder_minus_nor_nxt_8;
	wire [60:0] remainder_minus_nor_nxt_9;
	wire [60:0] remainder_minus_shift;
	wire [60:0] remainder_shift;
	wire sqrt_first_round;
	wire [60:0] sqrt_qt_1_rem_add_op1;
	wire [60:0] sqrt_qt_2_rem_add_op1;
	wire [60:0] sqrt_qt_3_rem_add_op1_0;
	wire [60:0] sqrt_qt_3_rem_add_op1_1;
	wire [60:0] sqrt_qt_4_rem_add_op1;
	wire [60:0] sqrt_qt_5_rem_add_op1_0;
	wire [60:0] sqrt_qt_5_rem_add_op1_1;
	wire [60:0] sqrt_qt_6_rem_add_op1_0;
	wire [60:0] sqrt_qt_6_rem_add_op1_1;
	wire [60:0] sqrt_qt_7_rem_add_op1_0;
	wire [60:0] sqrt_qt_7_rem_add_op1_1;
	wire [60:0] sqrt_qt_8_rem_add_op1;
	wire [60:0] sqrt_qt_9_rem_add_op1_0;
	wire [60:0] sqrt_qt_9_rem_add_op1_1;
	wire [60:0] sqrt_qt_r1_rem_add_op1;
	wire [60:0] sqrt_qt_r2_rem_add_op1;
	wire [60:0] sqrt_qt_r3_rem_add_op1_0;
	wire [60:0] sqrt_qt_r3_rem_add_op1_1;
	wire [60:0] sqrt_qt_r4_rem_add_op1;
	wire [60:0] sqrt_qt_r5_rem_add_op1_0;
	wire [60:0] sqrt_qt_r5_rem_add_op1_1;
	wire [60:0] sqrt_qt_r6_rem_add_op1_0;
	wire [60:0] sqrt_qt_r6_rem_add_op1_1;
	wire [60:0] sqrt_qt_r7_rem_add_op1_0;
	wire [60:0] sqrt_qt_r7_rem_add_op1_1;
	wire [60:0] sqrt_qt_r8_rem_add_op1;
	wire [60:0] sqrt_qt_r9_rem_add_op1_0;
	wire [60:0] sqrt_qt_r9_rem_add_op1_1;
	wire [60:0] sqrt_rem_add1_op1;
	wire [60:0] sqrt_rem_add2_op1;
	wire [60:0] sqrt_rem_add3_op1_0;
	wire [60:0] sqrt_rem_add3_op1_1;
	wire [60:0] sqrt_rem_add4_op1;
	wire [60:0] sqrt_rem_add5_op1_0;
	wire [60:0] sqrt_rem_add5_op1_1;
	wire [60:0] sqrt_rem_add6_op1_0;
	wire [60:0] sqrt_rem_add6_op1_1;
	wire [60:0] sqrt_rem_add7_op1_0;
	wire [60:0] sqrt_rem_add7_op1_1;
	wire [60:0] sqrt_rem_add8_op1;
	wire [60:0] sqrt_rem_add9_op1_0;
	wire [60:0] sqrt_rem_add9_op1_1;
	wire sqrt_secd_round;
	wire sqrt_secd_round_sign;
	wire srt_div_clk;
	wire srt_div_clk_en;
	wire srt_qt_rem_clk;
	wire srt_qt_rem_clk_en;
	wire [60:0] srt_remainder_nxt;
	parameter DATA_WIDTH = 56;
	parameter REM_WIDTH = 61;
	parameter QT_WIDTH = 58;
	assign srt_qt_rem_clk_en = initial_srt_en_i || srt_sm_on_i;
	gated_clk_cell x_srt_qt_rem_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(srt_qt_rem_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(srt_qt_rem_clk_en),
		.module_en_i(cp0_vfpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign srt_div_clk_en = initial_srt_en_i;
	gated_clk_cell x_srt_div_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(srt_div_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(srt_div_clk_en),
		.module_en_i(cp0_vfpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	always @(posedge srt_qt_rem_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			srt_remainder_o[REM_WIDTH - 1:0] <= {REM_WIDTH {1'b0}};
		else if (initial_srt_en_i)
			srt_remainder_o[REM_WIDTH - 1:0] <= initial_remainder_in_i[REM_WIDTH - 1:0];
		else if (srt_sm_on_i)
			srt_remainder_o[REM_WIDTH - 1:0] <= srt_remainder_nxt[REM_WIDTH - 1:0];
		else
			srt_remainder_o[REM_WIDTH - 1:0] <= srt_remainder_o[REM_WIDTH - 1:0];
	always @(posedge srt_div_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			srt_divisor[DATA_WIDTH - 1:0] <= {DATA_WIDTH {1'b0}};
		else if (initial_srt_en_i)
			srt_divisor[DATA_WIDTH - 1:0] <= initial_divisor_in_i[DATA_WIDTH - 1:0];
		else
			srt_divisor[DATA_WIDTH - 1:0] <= srt_divisor[DATA_WIDTH - 1:0];
	always @(posedge srt_qt_rem_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			bound_sel[6:0] <= {7 {1'b0}};
		else if (initial_srt_en_i)
			bound_sel[6:0] <= initial_bound_sel_in_i[6:0];
		else if (srt_sm_on_i && srt_sel_sqrt)
			bound_sel[6:0] <= total_qt_rt_next[QT_WIDTH - 2:QT_WIDTH - 8];
		else
			bound_sel[6:0] <= bound_sel[6:0];
	always @(posedge srt_div_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			srt_sel_div <= 1'b0;
		else if (initial_srt_en_i)
			srt_sel_div <= initial_srt_sel_div_in_i;
		else
			srt_sel_div <= srt_sel_div;
	always @(posedge srt_div_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			srt_sel_sqrt <= 1'b0;
		else if (initial_srt_en_i)
			srt_sel_sqrt <= initial_srt_sel_sqrt_in_i;
		else
			srt_sel_sqrt <= srt_sel_sqrt;
	always @(posedge srt_qt_rem_clk or negedge cpurst_b_i)
		if (!cpurst_b_i) begin
			qt_rt_const_shift_std[QT_WIDTH - 1:0] <= {QT_WIDTH {1'b0}};
			total_qt_rt_o[QT_WIDTH - 1:0] <= {QT_WIDTH {1'b0}};
			total_qt_rt_minus[QT_WIDTH - 1:0] <= {QT_WIDTH {1'b0}};
		end
		else if (initial_srt_en_i) begin
			qt_rt_const_shift_std[QT_WIDTH - 1:0] <= {4'b0001, {QT_WIDTH - 4 {1'b0}}};
			total_qt_rt_o[QT_WIDTH - 1:0] <= {QT_WIDTH {1'b0}};
			total_qt_rt_minus[QT_WIDTH - 1:0] <= {QT_WIDTH {1'b0}};
		end
		else if (srt_sm_on_i) begin
			qt_rt_const_shift_std[QT_WIDTH - 1:0] <= qt_rt_const_shift_std_next[QT_WIDTH - 1:0];
			total_qt_rt_o[QT_WIDTH - 1:0] <= total_qt_rt_next[QT_WIDTH - 1:0];
			total_qt_rt_minus[QT_WIDTH - 1:0] <= total_qt_rt_minus_next[QT_WIDTH - 1:0];
		end
		else begin
			qt_rt_const_shift_std[QT_WIDTH - 1:0] <= qt_rt_const_shift_std[QT_WIDTH - 1:0];
			total_qt_rt_o[QT_WIDTH - 1:0] <= total_qt_rt_o[QT_WIDTH - 1:0];
			total_qt_rt_minus[QT_WIDTH - 1:0] <= total_qt_rt_minus[QT_WIDTH - 1:0];
		end
	assign vdiv_qt_rt_o[QT_WIDTH - 1:0] = (srt_remainder_o[REM_WIDTH - 1] ? total_qt_rt_minus[QT_WIDTH - 1:0] : total_qt_rt_o[QT_WIDTH - 1:0]);
	assign qt_rt_const_shift_std_next[QT_WIDTH - 1:0] = {4'b0000, qt_rt_const_shift_std[QT_WIDTH - 1:4]};
	ct_vfdsu_srt_radix16_bound_table x_ct_vfdsu_srt_radix16_bound_table(
		.bound_sel_i(bound_sel),
		.digit_bound_1_o(digit_bound_1),
		.digit_bound_2_o(digit_bound_2),
		.digit_bound_3_o(digit_bound_3),
		.digit_bound_4_o(digit_bound_4),
		.digit_bound_5_o(digit_bound_5),
		.digit_bound_6_o(digit_bound_6),
		.digit_bound_7_o(digit_bound_7),
		.digit_bound_8_o(digit_bound_8),
		.digit_bound_9_o(digit_bound_9),
		.sqrt_first_round_i(sqrt_first_round),
		.sqrt_secd_round_i(sqrt_secd_round),
		.sqrt_secd_round_sign_i(sqrt_secd_round_sign)
	);
	assign sqrt_first_round = srt_sel_sqrt && srt_first_round_i;
	assign sqrt_secd_round = srt_sel_sqrt && srt_secd_round_i;
	assign sqrt_secd_round_sign = rem_sign;
	assign rem_sign = srt_remainder_o[REM_WIDTH - 1];
	assign part_rem[11:0] = (rem_sign ? ~srt_remainder_o[REM_WIDTH - 5:REM_WIDTH - 16] : srt_remainder_o[REM_WIDTH - 5:REM_WIDTH - 16]);
	assign bound1_cmp_sign = part_rem[11:0] < digit_bound_1[11:0];
	assign bound2_cmp_sign = part_rem[11:0] < digit_bound_2[11:0];
	assign bound3_cmp_sign = part_rem[11:0] < digit_bound_3[11:0];
	assign bound4_cmp_sign = part_rem[11:0] < digit_bound_4[11:0];
	assign bound5_cmp_sign = part_rem[11:0] < digit_bound_5[11:0];
	assign bound6_cmp_sign = part_rem[11:0] < digit_bound_6[11:0];
	assign bound7_cmp_sign = part_rem[11:0] < digit_bound_7[11:0];
	assign bound8_cmp_sign = part_rem[11:0] < digit_bound_8[11:0];
	assign bound9_cmp_sign = part_rem[11:0] < digit_bound_9[11:0];
	assign qt_rt_const_q1[REM_WIDTH + 1:0] = {5'b00000, qt_rt_const_shift_std[QT_WIDTH - 1:0]};
	assign qt_rt_const_q2[REM_WIDTH + 1:0] = {4'b0000, qt_rt_const_shift_std[QT_WIDTH - 1:0], 1'b0};
	assign qt_rt_const_q4[REM_WIDTH + 1:0] = {3'b000, qt_rt_const_shift_std[QT_WIDTH - 1:0], 2'b00};
	assign qt_rt_const_q8[REM_WIDTH + 1:0] = {2'b00, qt_rt_const_shift_std[QT_WIDTH - 1:0], 3'b000};
	assign qt_rt_const_q16[REM_WIDTH + 1:0] = {1'b0, qt_rt_const_shift_std[QT_WIDTH - 1:0], 4'b0000};
	assign qt_rt_const_q32[REM_WIDTH + 1:0] = {qt_rt_const_shift_std[QT_WIDTH - 1:0], 5'b00000};
	assign qt_rt_const_q64[REM_WIDTH + 1:0] = {qt_rt_const_shift_std[QT_WIDTH - 2:0], 6'b000000};
	assign qt_rt_const_q128[REM_WIDTH + 1:0] = {qt_rt_const_shift_std[QT_WIDTH - 3:0], 7'b0000000};
	assign qt_rt_const_q3[REM_WIDTH + 1:0] = qt_rt_const_q1[REM_WIDTH + 1:0] | qt_rt_const_q2[REM_WIDTH + 1:0];
	assign qt_rt_const_q5[REM_WIDTH + 1:0] = qt_rt_const_q1[REM_WIDTH + 1:0] | qt_rt_const_q4[REM_WIDTH + 1:0];
	assign qt_rt_const_q6[REM_WIDTH + 1:0] = qt_rt_const_q2[REM_WIDTH + 1:0] | qt_rt_const_q4[REM_WIDTH + 1:0];
	assign qt_rt_const_q7[REM_WIDTH + 1:0] = (qt_rt_const_q1[REM_WIDTH + 1:0] | qt_rt_const_q2[REM_WIDTH + 1:0]) | qt_rt_const_q4[REM_WIDTH + 1:0];
	assign qt_rt_const_q9[REM_WIDTH + 1:0] = qt_rt_const_q1[REM_WIDTH + 1:0] | qt_rt_const_q8[REM_WIDTH + 1:0];
	assign qt_rt_const_q10[REM_WIDTH + 1:0] = qt_rt_const_q2[REM_WIDTH + 1:0] | qt_rt_const_q8[REM_WIDTH + 1:0];
	assign qt_rt_const_q11[REM_WIDTH + 1:0] = (qt_rt_const_q1[REM_WIDTH + 1:0] | qt_rt_const_q2[REM_WIDTH + 1:0]) | qt_rt_const_q8[REM_WIDTH + 1:0];
	assign qt_rt_const_q12[REM_WIDTH + 1:0] = qt_rt_const_q4[REM_WIDTH + 1:0] | qt_rt_const_q8[REM_WIDTH + 1:0];
	assign qt_rt_const_q13[REM_WIDTH + 1:0] = (qt_rt_const_q1[REM_WIDTH + 1:0] | qt_rt_const_q4[REM_WIDTH + 1:0]) | qt_rt_const_q8[REM_WIDTH + 1:0];
	assign qt_rt_const_q14[REM_WIDTH + 1:0] = (qt_rt_const_q2[REM_WIDTH + 1:0] | qt_rt_const_q4[REM_WIDTH + 1:0]) | qt_rt_const_q8[REM_WIDTH + 1:0];
	assign qt_rt_const_q15[REM_WIDTH + 1:0] = ((qt_rt_const_q1[REM_WIDTH + 1:0] | qt_rt_const_q2[REM_WIDTH + 1:0]) | qt_rt_const_q4[REM_WIDTH + 1:0]) | qt_rt_const_q8[REM_WIDTH + 1:0];
	assign qt_rt_const_q17[REM_WIDTH + 1:0] = qt_rt_const_q1[REM_WIDTH + 1:0] | qt_rt_const_q16[REM_WIDTH + 1:0];
	assign qt_rt_const_q23[REM_WIDTH + 1:0] = ((qt_rt_const_q1[REM_WIDTH + 1:0] | qt_rt_const_q2[REM_WIDTH + 1:0]) | qt_rt_const_q4[REM_WIDTH + 1:0]) | qt_rt_const_q16[REM_WIDTH + 1:0];
	assign qt_rt_const_q24[REM_WIDTH + 1:0] = qt_rt_const_q8[REM_WIDTH + 1:0] | qt_rt_const_q16[REM_WIDTH + 1:0];
	assign qt_rt_const_q27[REM_WIDTH + 1:0] = ((qt_rt_const_q1[REM_WIDTH + 1:0] | qt_rt_const_q2[REM_WIDTH + 1:0]) | qt_rt_const_q8[REM_WIDTH + 1:0]) | qt_rt_const_q16[REM_WIDTH + 1:0];
	assign qt_rt_const_q31[REM_WIDTH + 1:0] = (((qt_rt_const_q1[REM_WIDTH + 1:0] | qt_rt_const_q2[REM_WIDTH + 1:0]) | qt_rt_const_q4[REM_WIDTH + 1:0]) | qt_rt_const_q8[REM_WIDTH + 1:0]) | qt_rt_const_q16[REM_WIDTH + 1:0];
	assign qt_rt_const_q44[REM_WIDTH + 1:0] = (qt_rt_const_q4[REM_WIDTH + 1:0] | qt_rt_const_q8[REM_WIDTH + 1:0]) | qt_rt_const_q32[REM_WIDTH + 1:0];
	assign qt_rt_const_q56[REM_WIDTH + 1:0] = (qt_rt_const_q8[REM_WIDTH + 1:0] | qt_rt_const_q16[REM_WIDTH + 1:0]) | qt_rt_const_q32[REM_WIDTH + 1:0];
	assign qt_rt_const_q60[REM_WIDTH + 1:0] = ((qt_rt_const_q4[REM_WIDTH + 1:0] | qt_rt_const_q8[REM_WIDTH + 1:0]) | qt_rt_const_q16[REM_WIDTH + 1:0]) | qt_rt_const_q32[REM_WIDTH + 1:0];
	assign qt_rt_const_q80[REM_WIDTH + 1:0] = qt_rt_const_q16[REM_WIDTH + 1:0] | qt_rt_const_q64[REM_WIDTH + 1:0];
	assign qt_rt_const_q112[REM_WIDTH + 1:0] = (qt_rt_const_q16[REM_WIDTH + 1:0] | qt_rt_const_q32[REM_WIDTH + 1:0]) | qt_rt_const_q64[REM_WIDTH + 1:0];
	assign qt_rt_const_q192[REM_WIDTH + 1:0] = qt_rt_const_q64[REM_WIDTH + 1:0] | qt_rt_const_q128[REM_WIDTH + 1:0];
	assign sqrt_qt_r1_rem_add_op1[REM_WIDTH - 1:0] = {4'b0000, total_qt_rt_minus[QT_WIDTH - 1:1]} | qt_rt_const_q31[REM_WIDTH + 1:2];
	assign sqrt_qt_r2_rem_add_op1[REM_WIDTH - 1:0] = {3'b000, total_qt_rt_minus[QT_WIDTH - 1:0]} | qt_rt_const_q60[REM_WIDTH + 1:2];
	assign sqrt_qt_r4_rem_add_op1[REM_WIDTH - 1:0] = {2'b00, total_qt_rt_minus[QT_WIDTH - 1:0], 1'b0} | qt_rt_const_q112[REM_WIDTH + 1:2];
	assign sqrt_qt_r8_rem_add_op1[REM_WIDTH - 1:0] = {1'b0, total_qt_rt_minus[QT_WIDTH - 1:0], 2'b00} | qt_rt_const_q192[REM_WIDTH + 1:2];
	assign sqrt_qt_r3_rem_add_op1_0[REM_WIDTH - 1:0] = sqrt_qt_r2_rem_add_op1[REM_WIDTH - 1:0];
	assign sqrt_qt_r3_rem_add_op1_1[REM_WIDTH - 1:0] = {4'b0000, total_qt_rt_minus[QT_WIDTH - 1:1]} | qt_rt_const_q27[REM_WIDTH + 1:2];
	assign sqrt_qt_r5_rem_add_op1_0[REM_WIDTH - 1:0] = sqrt_qt_r4_rem_add_op1[REM_WIDTH - 1:0];
	assign sqrt_qt_r5_rem_add_op1_1[REM_WIDTH - 1:0] = {4'b0000, total_qt_rt_minus[QT_WIDTH - 1:1]} | qt_rt_const_q23[REM_WIDTH + 1:2];
	assign sqrt_qt_r6_rem_add_op1_0[REM_WIDTH - 1:0] = sqrt_qt_r4_rem_add_op1[REM_WIDTH - 1:0];
	assign sqrt_qt_r6_rem_add_op1_1[REM_WIDTH - 1:0] = {3'b000, total_qt_rt_minus[QT_WIDTH - 1:0]} | qt_rt_const_q44[REM_WIDTH + 1:2];
	assign sqrt_qt_r7_rem_add_op1_0[REM_WIDTH - 1:0] = sqrt_qt_r8_rem_add_op1[REM_WIDTH - 1:0];
	assign sqrt_qt_r7_rem_add_op1_1[REM_WIDTH - 1:0] = ~({4'b0000, total_qt_rt_minus[QT_WIDTH - 1:1]} | qt_rt_const_q17[REM_WIDTH + 1:2]);
	assign sqrt_qt_r9_rem_add_op1_0[REM_WIDTH - 1:0] = sqrt_qt_r8_rem_add_op1[REM_WIDTH - 1:0];
	assign sqrt_qt_r9_rem_add_op1_1[REM_WIDTH - 1:0] = {4'b0000, total_qt_rt_minus[QT_WIDTH - 1:1]} | qt_rt_const_q15[REM_WIDTH + 1:2];
	assign sqrt_qt_1_rem_add_op1[REM_WIDTH - 1:0] = ~({4'b0000, total_qt_rt_o[QT_WIDTH - 1:1]} | qt_rt_const_q1[REM_WIDTH + 1:2]);
	assign sqrt_qt_2_rem_add_op1[REM_WIDTH - 1:0] = ~({3'b000, total_qt_rt_o[QT_WIDTH - 1:0]} | qt_rt_const_q4[REM_WIDTH + 1:2]);
	assign sqrt_qt_4_rem_add_op1[REM_WIDTH - 1:0] = ~({2'b00, total_qt_rt_o[QT_WIDTH - 1:0], 1'b0} | qt_rt_const_q16[REM_WIDTH + 1:2]);
	assign sqrt_qt_8_rem_add_op1[REM_WIDTH - 1:0] = ~({1'b0, total_qt_rt_o[QT_WIDTH - 1:0], 2'b00} | qt_rt_const_q64[REM_WIDTH + 1:2]);
	assign sqrt_qt_3_rem_add_op1_0[REM_WIDTH - 1:0] = ~({3'b000, total_qt_rt_o[QT_WIDTH - 1:0]} | qt_rt_const_q8[REM_WIDTH + 1:2]);
	assign sqrt_qt_3_rem_add_op1_1[REM_WIDTH - 1:0] = sqrt_qt_1_rem_add_op1[REM_WIDTH - 1:0];
	assign sqrt_qt_5_rem_add_op1_0[REM_WIDTH - 1:0] = ~({2'b00, total_qt_rt_o[QT_WIDTH - 1:0], 1'b0} | qt_rt_const_q24[REM_WIDTH + 1:2]);
	assign sqrt_qt_5_rem_add_op1_1[REM_WIDTH - 1:0] = sqrt_qt_1_rem_add_op1[REM_WIDTH - 1:0];
	assign sqrt_qt_6_rem_add_op1_0[REM_WIDTH - 1:0] = ~({2'b00, total_qt_rt_o[QT_WIDTH - 1:0], 1'b0} | qt_rt_const_q32[REM_WIDTH + 1:2]);
	assign sqrt_qt_6_rem_add_op1_1[REM_WIDTH - 1:0] = sqrt_qt_2_rem_add_op1[REM_WIDTH - 1:0];
	assign sqrt_qt_7_rem_add_op1_0[REM_WIDTH - 1:0] = ~({1'b0, total_qt_rt_o[QT_WIDTH - 1:0], 2'b00} | qt_rt_const_q56[REM_WIDTH + 1:2]);
	assign sqrt_qt_7_rem_add_op1_1[REM_WIDTH - 1:0] = {4'b0000, total_qt_rt_o[QT_WIDTH - 1:1]} | qt_rt_const_q7[REM_WIDTH + 1:2];
	assign sqrt_qt_9_rem_add_op1_0[REM_WIDTH - 1:0] = ~({1'b0, total_qt_rt_o[QT_WIDTH - 1:0], 2'b00} | qt_rt_const_q80[REM_WIDTH + 1:2]);
	assign sqrt_qt_9_rem_add_op1_1[REM_WIDTH - 1:0] = sqrt_qt_1_rem_add_op1[REM_WIDTH - 1:0];
	assign sqrt_rem_add1_op1[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r1_rem_add_op1[REM_WIDTH - 1:0] : sqrt_qt_1_rem_add_op1[REM_WIDTH - 1:0]);
	assign sqrt_rem_add2_op1[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r2_rem_add_op1[REM_WIDTH - 1:0] : sqrt_qt_2_rem_add_op1[REM_WIDTH - 1:0]);
	assign sqrt_rem_add4_op1[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r4_rem_add_op1[REM_WIDTH - 1:0] : sqrt_qt_4_rem_add_op1[REM_WIDTH - 1:0]);
	assign sqrt_rem_add8_op1[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r8_rem_add_op1[REM_WIDTH - 1:0] : sqrt_qt_8_rem_add_op1[REM_WIDTH - 1:0]);
	assign sqrt_rem_add3_op1_0[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r3_rem_add_op1_0[REM_WIDTH - 1:0] : sqrt_qt_3_rem_add_op1_0[REM_WIDTH - 1:0]);
	assign sqrt_rem_add3_op1_1[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r3_rem_add_op1_1[REM_WIDTH - 1:0] : sqrt_qt_3_rem_add_op1_1[REM_WIDTH - 1:0]);
	assign sqrt_rem_add5_op1_0[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r5_rem_add_op1_0[REM_WIDTH - 1:0] : sqrt_qt_5_rem_add_op1_0[REM_WIDTH - 1:0]);
	assign sqrt_rem_add5_op1_1[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r5_rem_add_op1_1[REM_WIDTH - 1:0] : sqrt_qt_5_rem_add_op1_1[REM_WIDTH - 1:0]);
	assign sqrt_rem_add6_op1_0[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r6_rem_add_op1_0[REM_WIDTH - 1:0] : sqrt_qt_6_rem_add_op1_0[REM_WIDTH - 1:0]);
	assign sqrt_rem_add6_op1_1[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r6_rem_add_op1_1[REM_WIDTH - 1:0] : sqrt_qt_6_rem_add_op1_1[REM_WIDTH - 1:0]);
	assign sqrt_rem_add7_op1_0[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r7_rem_add_op1_0[REM_WIDTH - 1:0] : sqrt_qt_7_rem_add_op1_0[REM_WIDTH - 1:0]);
	assign sqrt_rem_add7_op1_1[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r7_rem_add_op1_1[REM_WIDTH - 1:0] : sqrt_qt_7_rem_add_op1_1[REM_WIDTH - 1:0]);
	assign sqrt_rem_add9_op1_0[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r9_rem_add_op1_0[REM_WIDTH - 1:0] : sqrt_qt_9_rem_add_op1_0[REM_WIDTH - 1:0]);
	assign sqrt_rem_add9_op1_1[REM_WIDTH - 1:0] = (rem_sign ? sqrt_qt_r9_rem_add_op1_1[REM_WIDTH - 1:0] : sqrt_qt_9_rem_add_op1_1[REM_WIDTH - 1:0]);
	assign div_qt_r1_rem_add_op1[REM_WIDTH - 1:0] = {5'b00000, srt_divisor[DATA_WIDTH - 1:0]};
	assign div_qt_r2_rem_add_op1[REM_WIDTH - 1:0] = {4'b0000, srt_divisor[DATA_WIDTH - 1:0], 1'b0};
	assign div_qt_r4_rem_add_op1[REM_WIDTH - 1:0] = {3'b000, srt_divisor[DATA_WIDTH - 1:0], 2'b00};
	assign div_qt_r8_rem_add_op1[REM_WIDTH - 1:0] = {2'b00, srt_divisor[DATA_WIDTH - 1:0], 3'b000};
	assign div_qt_r3_rem_add_op1_0[REM_WIDTH - 1:0] = div_qt_r2_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_r3_rem_add_op1_1[REM_WIDTH - 1:0] = div_qt_r1_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_r5_rem_add_op1_0[REM_WIDTH - 1:0] = div_qt_r4_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_r5_rem_add_op1_1[REM_WIDTH - 1:0] = div_qt_r1_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_r6_rem_add_op1_0[REM_WIDTH - 1:0] = div_qt_r4_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_r6_rem_add_op1_1[REM_WIDTH - 1:0] = div_qt_r2_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_r7_rem_add_op1_0[REM_WIDTH - 1:0] = div_qt_r8_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_r7_rem_add_op1_1[REM_WIDTH - 1:0] = ~div_qt_r1_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_r9_rem_add_op1_0[REM_WIDTH - 1:0] = div_qt_r8_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_r9_rem_add_op1_1[REM_WIDTH - 1:0] = div_qt_r1_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_1_rem_add_op1[REM_WIDTH - 1:0] = ~div_qt_r1_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_2_rem_add_op1[REM_WIDTH - 1:0] = ~div_qt_r2_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_4_rem_add_op1[REM_WIDTH - 1:0] = ~div_qt_r4_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_8_rem_add_op1[REM_WIDTH - 1:0] = ~div_qt_r8_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_3_rem_add_op1_0[REM_WIDTH - 1:0] = div_qt_2_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_3_rem_add_op1_1[REM_WIDTH - 1:0] = div_qt_1_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_5_rem_add_op1_0[REM_WIDTH - 1:0] = div_qt_4_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_5_rem_add_op1_1[REM_WIDTH - 1:0] = div_qt_1_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_6_rem_add_op1_0[REM_WIDTH - 1:0] = div_qt_4_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_6_rem_add_op1_1[REM_WIDTH - 1:0] = div_qt_2_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_7_rem_add_op1_0[REM_WIDTH - 1:0] = div_qt_8_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_7_rem_add_op1_1[REM_WIDTH - 1:0] = ~div_qt_1_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_9_rem_add_op1_0[REM_WIDTH - 1:0] = div_qt_8_rem_add_op1[REM_WIDTH - 1:0];
	assign div_qt_9_rem_add_op1_1[REM_WIDTH - 1:0] = div_qt_1_rem_add_op1[REM_WIDTH - 1:0];
	assign div_rem_add1_op1[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r1_rem_add_op1[REM_WIDTH - 1:0] : div_qt_1_rem_add_op1[REM_WIDTH - 1:0]);
	assign div_rem_add2_op1[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r2_rem_add_op1[REM_WIDTH - 1:0] : div_qt_2_rem_add_op1[REM_WIDTH - 1:0]);
	assign div_rem_add4_op1[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r4_rem_add_op1[REM_WIDTH - 1:0] : div_qt_4_rem_add_op1[REM_WIDTH - 1:0]);
	assign div_rem_add8_op1[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r8_rem_add_op1[REM_WIDTH - 1:0] : div_qt_8_rem_add_op1[REM_WIDTH - 1:0]);
	assign div_rem_add3_op1_0[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r3_rem_add_op1_0[REM_WIDTH - 1:0] : div_qt_3_rem_add_op1_0[REM_WIDTH - 1:0]);
	assign div_rem_add3_op1_1[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r3_rem_add_op1_1[REM_WIDTH - 1:0] : div_qt_3_rem_add_op1_1[REM_WIDTH - 1:0]);
	assign div_rem_add5_op1_0[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r5_rem_add_op1_0[REM_WIDTH - 1:0] : div_qt_5_rem_add_op1_0[REM_WIDTH - 1:0]);
	assign div_rem_add5_op1_1[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r5_rem_add_op1_1[REM_WIDTH - 1:0] : div_qt_5_rem_add_op1_1[REM_WIDTH - 1:0]);
	assign div_rem_add6_op1_0[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r6_rem_add_op1_0[REM_WIDTH - 1:0] : div_qt_6_rem_add_op1_0[REM_WIDTH - 1:0]);
	assign div_rem_add6_op1_1[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r6_rem_add_op1_1[REM_WIDTH - 1:0] : div_qt_6_rem_add_op1_1[REM_WIDTH - 1:0]);
	assign div_rem_add7_op1_0[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r7_rem_add_op1_0[REM_WIDTH - 1:0] : div_qt_7_rem_add_op1_0[REM_WIDTH - 1:0]);
	assign div_rem_add7_op1_1[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r7_rem_add_op1_1[REM_WIDTH - 1:0] : div_qt_7_rem_add_op1_1[REM_WIDTH - 1:0]);
	assign div_rem_add9_op1_0[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r9_rem_add_op1_0[REM_WIDTH - 1:0] : div_qt_9_rem_add_op1_0[REM_WIDTH - 1:0]);
	assign div_rem_add9_op1_1[REM_WIDTH - 1:0] = (rem_sign ? div_qt_r9_rem_add_op1_1[REM_WIDTH - 1:0] : div_qt_9_rem_add_op1_1[REM_WIDTH - 1:0]);
	assign rem_add1_op1[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add1_op1[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add1_op1[REM_WIDTH - 1:0]);
	assign rem_add2_op1[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add2_op1[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add2_op1[REM_WIDTH - 1:0]);
	assign rem_add4_op1[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add4_op1[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add4_op1[REM_WIDTH - 1:0]);
	assign rem_add8_op1[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add8_op1[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add8_op1[REM_WIDTH - 1:0]);
	assign rem_add3_op1_0[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add3_op1_0[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add3_op1_0[REM_WIDTH - 1:0]);
	assign rem_add3_op1_1[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add3_op1_1[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add3_op1_1[REM_WIDTH - 1:0]);
	assign rem_add5_op1_0[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add5_op1_0[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add5_op1_0[REM_WIDTH - 1:0]);
	assign rem_add5_op1_1[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add5_op1_1[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add5_op1_1[REM_WIDTH - 1:0]);
	assign rem_add6_op1_0[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add6_op1_0[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add6_op1_0[REM_WIDTH - 1:0]);
	assign rem_add6_op1_1[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add6_op1_1[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add6_op1_1[REM_WIDTH - 1:0]);
	assign rem_add7_op1_0[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add7_op1_0[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add7_op1_0[REM_WIDTH - 1:0]);
	assign rem_add7_op1_1[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add7_op1_1[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add7_op1_1[REM_WIDTH - 1:0]);
	assign rem_add9_op1_0[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add9_op1_0[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add9_op1_0[REM_WIDTH - 1:0]);
	assign rem_add9_op1_1[REM_WIDTH - 1:0] = ({REM_WIDTH {srt_sel_div}} & div_rem_add9_op1_1[REM_WIDTH - 1:0]) | ({REM_WIDTH {srt_sel_sqrt}} & sqrt_rem_add9_op1_1[REM_WIDTH - 1:0]);
	assign remainder_shift[REM_WIDTH - 1:0] = {srt_remainder_o[REM_WIDTH - 5:0], 4'b0000};
	assign cur_rem_1[REM_WIDTH - 1:0] = $unsigned(($signed(remainder_shift[REM_WIDTH - 1:0]) + $signed(rem_add1_op1[REM_WIDTH - 1:0])) + $signed({{REM_WIDTH - 1 {1'b0}}, ~rem_sign}));
	assign cur_rem_2[REM_WIDTH - 1:0] = $unsigned(($signed(remainder_shift[REM_WIDTH - 1:0]) + $signed(rem_add2_op1[REM_WIDTH - 1:0])) + $signed({{REM_WIDTH - 1 {1'b0}}, ~rem_sign}));
	assign cur_rem_4[REM_WIDTH - 1:0] = $unsigned(($signed(remainder_shift[REM_WIDTH - 1:0]) + $signed(rem_add4_op1[REM_WIDTH - 1:0])) + $signed({{REM_WIDTH - 1 {1'b0}}, ~rem_sign}));
	assign cur_rem_8[REM_WIDTH - 1:0] = $unsigned(($signed(remainder_shift[REM_WIDTH - 1:0]) + $signed(rem_add8_op1[REM_WIDTH - 1:0])) + $signed({{REM_WIDTH - 1 {1'b0}}, ~rem_sign}));
	assign cur_rem_3[REM_WIDTH - 1:0] = $unsigned((($signed(remainder_shift[REM_WIDTH - 1:0]) + $signed(rem_add3_op1_0[REM_WIDTH - 1:0])) + $signed(rem_add3_op1_1[REM_WIDTH - 1:0])) + $signed({{REM_WIDTH - 2 {1'b0}}, ~rem_sign, 1'b0}));
	assign cur_rem_5[REM_WIDTH - 1:0] = $unsigned((($signed(remainder_shift[REM_WIDTH - 1:0]) + $signed(rem_add5_op1_0[REM_WIDTH - 1:0])) + $signed(rem_add5_op1_1[REM_WIDTH - 1:0])) + $signed({{REM_WIDTH - 2 {1'b0}}, ~rem_sign, 1'b0}));
	assign cur_rem_6[REM_WIDTH - 1:0] = $unsigned((($signed(remainder_shift[REM_WIDTH - 1:0]) + $signed(rem_add6_op1_0[REM_WIDTH - 1:0])) + $signed(rem_add6_op1_1[REM_WIDTH - 1:0])) + $signed({{REM_WIDTH - 2 {1'b0}}, ~rem_sign, 1'b0}));
	assign cur_rem_7[REM_WIDTH - 1:0] = $unsigned((($signed(remainder_shift[REM_WIDTH - 1:0]) + $signed(rem_add7_op1_0[REM_WIDTH - 1:0])) + $signed(rem_add7_op1_1[REM_WIDTH - 1:0])) + $signed({{REM_WIDTH - 1 {1'b0}}, 1'b1}));
	assign cur_rem_9[REM_WIDTH - 1:0] = $unsigned((($signed(remainder_shift[REM_WIDTH - 1:0]) + $signed(rem_add9_op1_0[REM_WIDTH - 1:0])) + $signed(rem_add9_op1_1[REM_WIDTH - 1:0])) + $signed({{REM_WIDTH - 2 {1'b0}}, ~rem_sign, 1'b0}));
	assign bound_cmp_sign[8:0] = {bound1_cmp_sign, bound2_cmp_sign, bound3_cmp_sign, bound4_cmp_sign, bound5_cmp_sign, bound6_cmp_sign, bound7_cmp_sign, bound8_cmp_sign, bound9_cmp_sign};
	always @(rem_sign or bound_cmp_sign[8:0] or qt_rt_const_q10[57:0] or qt_rt_const_q6[57:0] or qt_rt_const_q12[57:0] or qt_rt_const_q13[57:0] or qt_rt_const_q5[57:0] or qt_rt_const_q9[57:0] or qt_rt_const_q8[57:0] or total_qt_rt_minus[57:0] or qt_rt_const_q4[57:0] or qt_rt_const_q2[57:0] or qt_rt_const_q15[57:0] or qt_rt_const_q1[57:0] or qt_rt_const_q7[57:0] or qt_rt_const_q14[57:0] or qt_rt_const_q3[57:0] or qt_rt_const_q11[57:0] or total_qt_rt_o[57:0])
		case ({rem_sign, bound_cmp_sign[8:0]})
			10'b0111111111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q15[QT_WIDTH - 1:0];
			end
			10'b0011111111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q1[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0];
			end
			10'b0001111111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q2[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q1[QT_WIDTH - 1:0];
			end
			10'b0000111111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q3[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q2[QT_WIDTH - 1:0];
			end
			10'b0000011111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q4[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q3[QT_WIDTH - 1:0];
			end
			10'b0000001111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q5[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q4[QT_WIDTH - 1:0];
			end
			10'b0000000111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q6[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q5[QT_WIDTH - 1:0];
			end
			10'b0000000011: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q7[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q6[QT_WIDTH - 1:0];
			end
			10'b0000000001: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q8[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q7[QT_WIDTH - 1:0];
			end
			10'b0000000000: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q9[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0] | qt_rt_const_q8[QT_WIDTH - 1:0];
			end
			10'b1111111111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_o[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q15[QT_WIDTH - 1:0];
			end
			10'b1011111111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q15[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q14[QT_WIDTH - 1:0];
			end
			10'b1001111111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q14[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q13[QT_WIDTH - 1:0];
			end
			10'b1000111111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q13[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q12[QT_WIDTH - 1:0];
			end
			10'b1000011111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q12[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q11[QT_WIDTH - 1:0];
			end
			10'b1000001111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q11[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q10[QT_WIDTH - 1:0];
			end
			10'b1000000111: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q10[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q9[QT_WIDTH - 1:0];
			end
			10'b1000000011: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q9[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q8[QT_WIDTH - 1:0];
			end
			10'b1000000001: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q8[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q7[QT_WIDTH - 1:0];
			end
			10'b1000000000: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q7[QT_WIDTH - 1:0];
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = total_qt_rt_minus[QT_WIDTH - 1:0] | qt_rt_const_q6[QT_WIDTH - 1:0];
			end
			default: begin
				total_qt_rt_next[QT_WIDTH - 1:0] = {QT_WIDTH {1'bx}};
				total_qt_rt_minus_next[QT_WIDTH - 1:0] = {QT_WIDTH {1'bx}};
			end
		endcase
	always @(cur_rem_2[60:0] or remainder_shift[60:0] or bound_cmp_sign[8:0] or cur_rem_6[60:0] or cur_rem_8[60:0] or cur_rem_3[60:0] or cur_rem_7[60:0] or cur_rem_4[60:0] or cur_rem_5[60:0] or cur_rem_9[60:0] or cur_rem_1[60:0])
		case (bound_cmp_sign[8:0])
			9'b111111111: cur_rem[REM_WIDTH - 1:0] = remainder_shift[REM_WIDTH - 1:0];
			9'b011111111: cur_rem[REM_WIDTH - 1:0] = cur_rem_1[REM_WIDTH - 1:0];
			9'b001111111: cur_rem[REM_WIDTH - 1:0] = cur_rem_2[REM_WIDTH - 1:0];
			9'b000111111: cur_rem[REM_WIDTH - 1:0] = cur_rem_3[REM_WIDTH - 1:0];
			9'b000011111: cur_rem[REM_WIDTH - 1:0] = cur_rem_4[REM_WIDTH - 1:0];
			9'b000001111: cur_rem[REM_WIDTH - 1:0] = cur_rem_5[REM_WIDTH - 1:0];
			9'b000000111: cur_rem[REM_WIDTH - 1:0] = cur_rem_6[REM_WIDTH - 1:0];
			9'b000000011: cur_rem[REM_WIDTH - 1:0] = cur_rem_7[REM_WIDTH - 1:0];
			9'b000000001: cur_rem[REM_WIDTH - 1:0] = cur_rem_8[REM_WIDTH - 1:0];
			9'b000000000: cur_rem[REM_WIDTH - 1:0] = cur_rem_9[REM_WIDTH - 1:0];
			default: cur_rem[REM_WIDTH - 1:0] = {REM_WIDTH {1'bx}};
		endcase
	assign srt_remainder_nxt[REM_WIDTH - 1:0] = cur_rem[REM_WIDTH - 1:0];
	assign srt_remainder_sign_o = srt_remainder_nxt[REM_WIDTH - 1];
	always @(posedge srt_qt_rem_clk or negedge cpurst_b_i)
		if (!cpurst_b_i)
			srt_remainder_minus[REM_WIDTH - 1:0] <= {REM_WIDTH {1'b0}};
		else if (srt_sm_on_i)
			srt_remainder_minus[REM_WIDTH - 1:0] <= srt_remainder_minus_nxt[REM_WIDTH - 1:0];
		else
			srt_remainder_minus[REM_WIDTH - 1:0] <= srt_remainder_minus[REM_WIDTH - 1:0];
	assign srt_remainder_out_o[REM_WIDTH - 2:0] = (srt_remainder_o[REM_WIDTH - 1] ? srt_remainder_minus[REM_WIDTH - 2:0] : srt_remainder_o[REM_WIDTH - 2:0]);
	assign remainder_minus_shift[REM_WIDTH - 1:0] = {srt_remainder_minus[REM_WIDTH - 5:0], 4'b0000};
	assign rem_minus_minus_6[REM_WIDTH - 1:0] = $unsigned(($signed(remainder_minus_shift[REM_WIDTH - 1:0]) - $signed({div_qt_r4_rem_add_op1[REM_WIDTH - 1:0]})) - $signed({div_qt_r2_rem_add_op1[REM_WIDTH - 1:0]}));
	assign remainder_minus_nor_nxt_0[REM_WIDTH - 1:0] = (rem_sign ? cur_rem_1[REM_WIDTH - 1:0] : remainder_minus_shift[REM_WIDTH - 1:0]);
	assign remainder_minus_nor_nxt_1[REM_WIDTH - 1:0] = (rem_sign ? cur_rem_2[REM_WIDTH - 1:0] : remainder_shift[REM_WIDTH - 1:0]);
	assign remainder_minus_nor_nxt_2[REM_WIDTH - 1:0] = (rem_sign ? cur_rem_3[REM_WIDTH - 1:0] : cur_rem_1[REM_WIDTH - 1:0]);
	assign remainder_minus_nor_nxt_3[REM_WIDTH - 1:0] = (rem_sign ? cur_rem_4[REM_WIDTH - 1:0] : cur_rem_2[REM_WIDTH - 1:0]);
	assign remainder_minus_nor_nxt_4[REM_WIDTH - 1:0] = (rem_sign ? cur_rem_5[REM_WIDTH - 1:0] : cur_rem_3[REM_WIDTH - 1:0]);
	assign remainder_minus_nor_nxt_5[REM_WIDTH - 1:0] = (rem_sign ? cur_rem_6[REM_WIDTH - 1:0] : cur_rem_4[REM_WIDTH - 1:0]);
	assign remainder_minus_nor_nxt_6[REM_WIDTH - 1:0] = (rem_sign ? cur_rem_7[REM_WIDTH - 1:0] : cur_rem_5[REM_WIDTH - 1:0]);
	assign remainder_minus_nor_nxt_7[REM_WIDTH - 1:0] = (rem_sign ? cur_rem_8[REM_WIDTH - 1:0] : cur_rem_6[REM_WIDTH - 1:0]);
	assign remainder_minus_nor_nxt_8[REM_WIDTH - 1:0] = (rem_sign ? cur_rem_9[REM_WIDTH - 1:0] : cur_rem_7[REM_WIDTH - 1:0]);
	assign remainder_minus_nor_nxt_9[REM_WIDTH - 1:0] = (rem_sign ? rem_minus_minus_6[REM_WIDTH - 1:0] : cur_rem_8[REM_WIDTH - 1:0]);
	always @(bound_cmp_sign[8:0] or remainder_minus_nor_nxt_7[60:0] or remainder_minus_nor_nxt_1[60:0] or remainder_minus_nor_nxt_4[60:0] or remainder_minus_nor_nxt_5[60:0] or remainder_minus_nor_nxt_2[60:0] or remainder_minus_nor_nxt_9[60:0] or remainder_minus_nor_nxt_8[60:0] or remainder_minus_nor_nxt_0[60:0] or remainder_minus_nor_nxt_3[60:0] or remainder_minus_nor_nxt_6[60:0])
		case ({bound_cmp_sign[8:0]})
			9'b111111111: srt_remainder_minus_nxt[REM_WIDTH - 1:0] = remainder_minus_nor_nxt_0[REM_WIDTH - 1:0];
			9'b011111111: srt_remainder_minus_nxt[REM_WIDTH - 1:0] = remainder_minus_nor_nxt_1[REM_WIDTH - 1:0];
			9'b001111111: srt_remainder_minus_nxt[REM_WIDTH - 1:0] = remainder_minus_nor_nxt_2[REM_WIDTH - 1:0];
			9'b000111111: srt_remainder_minus_nxt[REM_WIDTH - 1:0] = remainder_minus_nor_nxt_3[REM_WIDTH - 1:0];
			9'b000011111: srt_remainder_minus_nxt[REM_WIDTH - 1:0] = remainder_minus_nor_nxt_4[REM_WIDTH - 1:0];
			9'b000001111: srt_remainder_minus_nxt[REM_WIDTH - 1:0] = remainder_minus_nor_nxt_5[REM_WIDTH - 1:0];
			9'b000000111: srt_remainder_minus_nxt[REM_WIDTH - 1:0] = remainder_minus_nor_nxt_6[REM_WIDTH - 1:0];
			9'b000000011: srt_remainder_minus_nxt[REM_WIDTH - 1:0] = remainder_minus_nor_nxt_7[REM_WIDTH - 1:0];
			9'b000000001: srt_remainder_minus_nxt[REM_WIDTH - 1:0] = remainder_minus_nor_nxt_8[REM_WIDTH - 1:0];
			9'b000000000: srt_remainder_minus_nxt[REM_WIDTH - 1:0] = remainder_minus_nor_nxt_9[REM_WIDTH - 1:0];
			default: srt_remainder_minus_nxt[REM_WIDTH - 1:0] = {REM_WIDTH {1'bx}};
		endcase
endmodule
