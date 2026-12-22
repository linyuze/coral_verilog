// 直接子实例  pa_fpu_src_type ×3   gated_clk_cell ×1
// CoralNPU M4 | pa_fpu_dp | SV → Verilog
module pa_fpu_dp (
	cp0_fpu_icg_en_i,
	cp0_fpu_xx_rm_i,
	cp0_yy_clk_en_i,
	ctrl_xx_ex1_inst_vld_i,
	ctrl_xx_ex1_stall_i,
	ctrl_xx_ex1_warm_up_i,
	dp_frbus_ex2_data_o,
	dp_frbus_ex2_fflags_o,
	dp_xx_ex1_cnan_o,
	dp_xx_ex1_id_o,
	dp_xx_ex1_inf_o,
	dp_xx_ex1_norm_o,
	dp_xx_ex1_qnan_o,
	dp_xx_ex1_snan_o,
	dp_xx_ex1_zero_o,
	ex2_inst_wb_o,
	fdsu_fpu_ex1_fflags_i,
	fdsu_fpu_ex1_special_sel_i,
	fdsu_fpu_ex1_special_sign_i,
	forever_cpuclk_i,
	idu_fpu_ex1_eu_sel_i,
	idu_fpu_ex1_func_i,
	idu_fpu_ex1_gateclk_vld_i,
	idu_fpu_ex1_rm_i,
	idu_fpu_ex1_srcf0_i,
	idu_fpu_ex1_srcf1_i,
	idu_fpu_ex1_srcf2_i,
	pad_yy_icg_scan_en_i
);
	input wire cp0_fpu_icg_en_i;  // 输入 cp fpu 时钟门控 使能
	input wire [2:0] cp0_fpu_xx_rm_i;  // 输入 cp fpu xx rm
	input wire cp0_yy_clk_en_i;  // 输入 cp yy 时钟 使能
	input wire ctrl_xx_ex1_inst_vld_i;  // 输入 控制 xx ex 指令 vld
	input wire ctrl_xx_ex1_stall_i;  // 输入 控制 xx ex 停顿
	input wire ctrl_xx_ex1_warm_up_i;  // 输入 控制 xx ex warm up
	input wire [4:0] fdsu_fpu_ex1_fflags_i;  // 输入 fdsu fpu ex
	input wire [7:0] fdsu_fpu_ex1_special_sel_i;  // 输入 fdsu fpu ex 选择
	input wire [3:0] fdsu_fpu_ex1_special_sign_i;  // 输入 fdsu fpu ex 符号
	input wire forever_cpuclk_i;  // 输入 forever_cpuclk
	input wire [2:0] idu_fpu_ex1_eu_sel_i;  // 输入 idu fpu ex eu 选择
	input wire [9:0] idu_fpu_ex1_func_i;  // 输入 idu fpu ex func
	input wire idu_fpu_ex1_gateclk_vld_i;  // 输入 idu fpu ex vld
	input wire [2:0] idu_fpu_ex1_rm_i;  // 输入 idu fpu ex rm
	input wire [31:0] idu_fpu_ex1_srcf0_i;  // 输入 idu fpu ex srcf
	input wire [31:0] idu_fpu_ex1_srcf1_i;  // 输入 idu fpu ex srcf
	input wire [31:0] idu_fpu_ex1_srcf2_i;  // 输入 idu fpu ex srcf
	input wire pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	output wire [31:0] dp_frbus_ex2_data_o;  // 输出 dp frbus ex 数据
	output wire [4:0] dp_frbus_ex2_fflags_o;  // 输出 dp frbus ex
	output wire [2:0] dp_xx_ex1_cnan_o;  // 输出 dp xx ex cnan
	output wire [2:0] dp_xx_ex1_id_o;  // 输出 dp xx ex 编号
	output wire [2:0] dp_xx_ex1_inf_o;  // 输出 dp xx ex inf
	output wire [2:0] dp_xx_ex1_norm_o;  // 输出 dp xx ex norm
	output wire [2:0] dp_xx_ex1_qnan_o;  // 输出 dp xx ex qnan
	output wire [2:0] dp_xx_ex1_snan_o;  // 输出 dp xx ex snan
	output wire [2:0] dp_xx_ex1_zero_o;  // 输出 dp xx ex 零
	output wire ex2_inst_wb_o;  // 输出 ex 指令 wb
	reg [4:0] ex1_fflags;
	reg [31:0] ex1_special_data;
	reg [8:0] ex1_special_sel;
	reg [3:0] ex1_special_sign;
	reg [4:0] ex2_fflags;
	reg [31:0] ex2_result;
	reg [31:0] ex2_special_data;
	reg [6:0] ex2_special_sel;
	reg [3:0] ex2_special_sign;
	wire [2:0] ex1_decode_rm;
	wire ex1_double;
	wire [2:0] ex1_eu_sel;
	wire [9:0] ex1_func;
	wire [2:0] ex1_global_rm;
	wire [2:0] ex1_rm;
	wire ex1_single;
	wire [31:0] ex1_special_data_final;
	wire [63:0] ex1_src0;
	wire [63:0] ex1_src1;
	wire [63:0] ex1_src2;
	wire ex1_src2_vld;
	wire [2:0] ex1_src_cnan;
	wire [2:0] ex1_src_id;
	wire [2:0] ex1_src_inf;
	wire [2:0] ex1_src_norm;
	wire [2:0] ex1_src_qnan;
	wire [2:0] ex1_src_snan;
	wire [2:0] ex1_src_zero;
	wire ex2_data_clk;
	wire ex2_data_clk_en;
	parameter DOUBLE_WIDTH = 64;
	parameter SINGLE_WIDTH = 32;
	parameter FUNC_WIDTH = 10;
	assign ex1_eu_sel[2:0] = idu_fpu_ex1_eu_sel_i[2:0];
	assign ex1_func[FUNC_WIDTH - 1:0] = idu_fpu_ex1_func_i[FUNC_WIDTH - 1:0];
	assign ex1_global_rm[2:0] = cp0_fpu_xx_rm_i[2:0];
	assign ex1_decode_rm[2:0] = idu_fpu_ex1_rm_i[2:0];
	assign ex1_rm[2:0] = (ex1_decode_rm[2:0] == 3'b111 ? ex1_global_rm[2:0] : ex1_decode_rm[2:0]);
	assign ex1_src2_vld = idu_fpu_ex1_eu_sel_i[1] && ex1_func[0];
	assign ex1_src0[DOUBLE_WIDTH - 1:0] = {{SINGLE_WIDTH {1'b1}}, idu_fpu_ex1_srcf0_i[SINGLE_WIDTH - 1:0]};
	assign ex1_src1[DOUBLE_WIDTH - 1:0] = {{SINGLE_WIDTH {1'b1}}, idu_fpu_ex1_srcf1_i[SINGLE_WIDTH - 1:0]};
	assign ex1_src2[DOUBLE_WIDTH - 1:0] = (ex1_src2_vld ? {{SINGLE_WIDTH {1'b1}}, idu_fpu_ex1_srcf2_i[SINGLE_WIDTH - 1:0]} : {{SINGLE_WIDTH {1'b1}}, {SINGLE_WIDTH {1'b0}}});
	assign ex1_double = 1'b0;
	assign ex1_single = 1'b1;
	pa_fpu_src_type x_pa_fpu_ex1_srcf0_type(
		.inst_double_i(ex1_double),
		.inst_single_i(ex1_single),
		.src_cnan_o(ex1_src_cnan[0]),
		.src_id_o(ex1_src_id[0]),
		.src_in_i(ex1_src0),
		.src_inf_o(ex1_src_inf[0]),
		.src_norm_o(ex1_src_norm[0]),
		.src_qnan_o(ex1_src_qnan[0]),
		.src_snan_o(ex1_src_snan[0]),
		.src_zero_o(ex1_src_zero[0])
	);
	pa_fpu_src_type x_pa_fpu_ex1_srcf1_type(
		.inst_double_i(ex1_double),
		.inst_single_i(ex1_single),
		.src_cnan_o(ex1_src_cnan[1]),
		.src_id_o(ex1_src_id[1]),
		.src_in_i(ex1_src1),
		.src_inf_o(ex1_src_inf[1]),
		.src_norm_o(ex1_src_norm[1]),
		.src_qnan_o(ex1_src_qnan[1]),
		.src_snan_o(ex1_src_snan[1]),
		.src_zero_o(ex1_src_zero[1])
	);
	pa_fpu_src_type x_pa_fpu_ex1_srcf2_type(
		.inst_double_i(ex1_double),
		.inst_single_i(ex1_single),
		.src_cnan_o(ex1_src_cnan[2]),
		.src_id_o(ex1_src_id[2]),
		.src_in_i(ex1_src2),
		.src_inf_o(ex1_src_inf[2]),
		.src_norm_o(ex1_src_norm[2]),
		.src_qnan_o(ex1_src_qnan[2]),
		.src_snan_o(ex1_src_snan[2]),
		.src_zero_o(ex1_src_zero[2])
	);
	assign dp_xx_ex1_cnan_o[2:0] = ex1_src_cnan[2:0];
	assign dp_xx_ex1_snan_o[2:0] = ex1_src_snan[2:0];
	assign dp_xx_ex1_qnan_o[2:0] = ex1_src_qnan[2:0];
	assign dp_xx_ex1_norm_o[2:0] = ex1_src_norm[2:0];
	assign dp_xx_ex1_zero_o[2:0] = ex1_src_zero[2:0];
	assign dp_xx_ex1_inf_o[2:0] = ex1_src_inf[2:0];
	assign dp_xx_ex1_id_o[2:0] = ex1_src_id[2:0];
	always @(fdsu_fpu_ex1_special_sign_i[3:0] or fdsu_fpu_ex1_fflags_i[4:0] or ex1_eu_sel[2:0] or fdsu_fpu_ex1_special_sel_i[7:0])
		case (ex1_eu_sel[2:0])
			3'b100: begin
				ex1_fflags[4:0] = fdsu_fpu_ex1_fflags_i[4:0];
				ex1_special_sel[8:0] = {1'b0, fdsu_fpu_ex1_special_sel_i[7:0]};
				ex1_special_sign[3:0] = fdsu_fpu_ex1_special_sign_i[3:0];
			end
			default: begin
				ex1_fflags[4:0] = {5 {1'b0}};
				ex1_special_sel[8:0] = {9 {1'b0}};
				ex1_special_sign[3:0] = {4 {1'b0}};
			end
		endcase
	always @(ex1_special_sel[8:5] or ex1_src0[31:0] or ex1_src1[31:0] or ex1_src2[31:0])
		case (ex1_special_sel[8:5])
			4'b0001: ex1_special_data[SINGLE_WIDTH - 1:0] = ex1_src0[SINGLE_WIDTH - 1:0];
			4'b0010: ex1_special_data[SINGLE_WIDTH - 1:0] = ex1_src1[SINGLE_WIDTH - 1:0];
			4'b0100: ex1_special_data[SINGLE_WIDTH - 1:0] = ex1_src2[SINGLE_WIDTH - 1:0];
			default: ex1_special_data[SINGLE_WIDTH - 1:0] = ex1_src2[SINGLE_WIDTH - 1:0];
		endcase
	assign ex1_special_data_final[SINGLE_WIDTH - 1:0] = ex1_special_data[SINGLE_WIDTH - 1:0];
	assign ex2_data_clk_en = idu_fpu_ex1_gateclk_vld_i || ctrl_xx_ex1_warm_up_i;
	gated_clk_cell x_fpu_data_ex2_gated_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(ex2_data_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(ex2_data_clk_en),
		.module_en_i(cp0_fpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	always @(posedge ex2_data_clk)
		if ((ctrl_xx_ex1_inst_vld_i && !ctrl_xx_ex1_stall_i) || ctrl_xx_ex1_warm_up_i) begin
			ex2_fflags[4:0] <= ex1_fflags[4:0];
			ex2_special_sign[3:0] <= ex1_special_sign[3:0];
			ex2_special_sel[6:0] <= {ex1_special_sel[8], |ex1_special_sel[7:5], ex1_special_sel[4:0]};
			ex2_special_data[SINGLE_WIDTH - 1:0] <= ex1_special_data_final[SINGLE_WIDTH - 1:0];
		end
	assign ex2_inst_wb_o = |ex2_special_sel[6:0];
	always @(ex2_special_sel[6:0] or ex2_special_data[31:0] or ex2_special_sign[3:0])
		case (ex2_special_sel[6:0])
			7'b0000001: ex2_result[SINGLE_WIDTH - 1:0] = {ex2_special_sign[0], ex2_special_data[SINGLE_WIDTH - 2:0]};
			7'b0000010: ex2_result[SINGLE_WIDTH - 1:0] = {ex2_special_sign[1], {31 {1'b0}}};
			7'b0000100: ex2_result[SINGLE_WIDTH - 1:0] = {ex2_special_sign[2], {8 {1'b1}}, {23 {1'b0}}};
			7'b0001000: ex2_result[SINGLE_WIDTH - 1:0] = {ex2_special_sign[3], {7 {1'b1}}, 1'b0, {23 {1'b1}}};
			7'b0010000: ex2_result[SINGLE_WIDTH - 1:0] = {1'b0, {8 {1'b1}}, 1'b1, {22 {1'b0}}};
			7'b0100000: ex2_result[SINGLE_WIDTH - 1:0] = {ex2_special_data[31], {8 {1'b1}}, 1'b1, ex2_special_data[21:0]};
			7'b1000000: ex2_result[SINGLE_WIDTH - 1:0] = ex2_special_data[SINGLE_WIDTH - 1:0];
			default: ex2_result[SINGLE_WIDTH - 1:0] = {SINGLE_WIDTH {1'b0}};
		endcase
	assign dp_frbus_ex2_data_o[SINGLE_WIDTH - 1:0] = ex2_result[SINGLE_WIDTH - 1:0];
	assign dp_frbus_ex2_fflags_o[4:0] = ex2_fflags[4:0];
endmodule
