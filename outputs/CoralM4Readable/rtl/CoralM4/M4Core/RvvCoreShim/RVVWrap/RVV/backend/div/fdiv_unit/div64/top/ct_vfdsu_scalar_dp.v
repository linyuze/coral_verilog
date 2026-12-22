// 直接子实例  gated_clk_cell ×1
// CoralNPU M4 | ct_vfdsu_scalar_dp | SV → Verilog
module ct_vfdsu_scalar_dp (
	cp0_vfpu_icg_en_i,
	cp0_yy_clk_en_i,
	cpurst_b_i,
	dp_vfdsu_ex1_pipex_dst_ereg_i,
	dp_vfdsu_ex1_pipex_dst_vreg_i,
	dp_vfdsu_ex1_pipex_iid_i,
	dp_vfdsu_ex1_pipex_imm0_i,
	dp_vfdsu_ex1_pipex_srcf0_i,
	dp_vfdsu_ex1_pipex_srcf1_i,
	ex1_data_clk_i,
	ex1_div_o,
	ex1_double_o,
	ex1_pipedown_i,
	ex1_scalar_o,
	ex1_half_o,
	ex1_bfloat_o,
	ex1_single_o,
	ex1_sqrt_o,
	ex1_src0_o,
	ex1_src1_o,
	ex1_static_rm_o,
	ex2_data_clk_i,
	ex2_pipedown_i,
	ex3_data_clk_i,
	ex3_pipedown_i,
	ex4_out_expt_i,
	ex4_out_result_i,
	forever_cpuclk_i,
	idu_vfpu_rf_pipex_func_i,
	idu_vfpu_rf_pipex_gateclk_sel_i,
	pad_yy_icg_scan_en_i,
	pipex_dp_vfdsu_ereg_o,
	pipex_dp_vfdsu_ereg_data_o,
	pipex_dp_vfdsu_freg_data_o,
	pipex_dp_vfdsu_vreg_o,
	vfdsu_ex2_double_o,
	vfdsu_ex2_single_o,
	vfdsu_ex2_half_o,
	vfdsu_ex2_bfloat_o
);
	input wire cp0_vfpu_icg_en_i;  // 输入 cp vfpu 时钟门控 使能
	input wire cp0_yy_clk_en_i;  // 输入 cp yy 时钟 使能
	input wire cpurst_b_i;  // 输入 b
	input wire [4:0] dp_vfdsu_ex1_pipex_dst_ereg_i;  // 输入 dp vfdsu ex pipex 目的 ereg
	input wire [6:0] dp_vfdsu_ex1_pipex_dst_vreg_i;  // 输入 dp vfdsu ex pipex 目的 vreg
	input wire [6:0] dp_vfdsu_ex1_pipex_iid_i;  // 输入 dp vfdsu ex pipex iid
	input wire [2:0] dp_vfdsu_ex1_pipex_imm0_i;  // 输入 dp vfdsu ex pipex imm
	input wire [63:0] dp_vfdsu_ex1_pipex_srcf0_i;  // 输入 dp vfdsu ex pipex srcf
	input wire [63:0] dp_vfdsu_ex1_pipex_srcf1_i;  // 输入 dp vfdsu ex pipex srcf
	input wire ex1_data_clk_i;  // 输入 ex 数据 时钟
	input wire ex1_pipedown_i;  // 输入 ex
	input wire ex2_data_clk_i;  // 输入 ex 数据 时钟
	input wire ex2_pipedown_i;  // 输入 ex
	input wire ex3_data_clk_i;  // 输入 ex 数据 时钟
	input wire ex3_pipedown_i;  // 输入 ex
	input wire [4:0] ex4_out_expt_i;  // 输入 ex out expt
	input wire [63:0] ex4_out_result_i;  // 输入 ex out
	input wire forever_cpuclk_i;  // 输入 forever_cpuclk
	input wire [19:0] idu_vfpu_rf_pipex_func_i;  // 输入 idu vfpu 寄存器堆 pipex func
	input wire idu_vfpu_rf_pipex_gateclk_sel_i;  // 输入 idu vfpu 寄存器堆 pipex 选择
	input wire pad_yy_icg_scan_en_i;  // 输入 pad yy 时钟门控 scan 使能
	output reg ex1_div_o;  // 输出 ex 除法
	output reg ex1_double_o;  // 输出 ex
	output wire ex1_scalar_o;  // 输出 ex 标量
	output reg ex1_single_o;  // 输出 ex
	output reg ex1_half_o;  // 输出 ex half
	output reg ex1_bfloat_o;  // 输出 ex
	output reg ex1_sqrt_o;  // 输出 ex 开方
	output wire [63:0] ex1_src0_o;  // 输出 ex 源
	output wire [63:0] ex1_src1_o;  // 输出 ex 源
	output wire [2:0] ex1_static_rm_o;  // 输出 ex rm
	output wire [4:0] pipex_dp_vfdsu_ereg_o;  // 输出 pipex dp vfdsu ereg
	output wire [4:0] pipex_dp_vfdsu_ereg_data_o;  // 输出 pipex dp vfdsu ereg 数据
	output wire [63:0] pipex_dp_vfdsu_freg_data_o;  // 输出 pipex dp vfdsu 浮点寄存器堆 数据
	output wire [6:0] pipex_dp_vfdsu_vreg_o;  // 输出 pipex dp vfdsu vreg
	output reg vfdsu_ex2_double_o;  // 输出 vfdsu ex
	output reg vfdsu_ex2_single_o;  // 输出 vfdsu ex
	output reg vfdsu_ex2_half_o;  // 输出 vfdsu ex half
	output reg vfdsu_ex2_bfloat_o;  // 输出 vfdsu ex
	reg vfdsu_ex2_div;
	reg [4:0] vfdsu_ex2_dst_ereg;
	reg [6:0] vfdsu_ex2_dst_vreg;
	reg [6:0] vfdsu_ex2_iid;
	reg vfdsu_ex2_sqrt;
	reg [4:0] vfdsu_ex3_dst_ereg;
	reg [6:0] vfdsu_ex3_dst_vreg;
	reg [6:0] vfdsu_ex3_iid;
	reg [4:0] vfdsu_ex4_dst_ereg;
	reg [6:0] vfdsu_ex4_dst_vreg;
	reg [6:0] vfdsu_ex4_iid;
	wire vfdsu_sew_clk;
	wire vfdsu_sew_clk_en;
	gated_clk_cell x_vfdsu_sew_clk(
		.clk_in_i(forever_cpuclk_i),
		.clk_out_o(vfdsu_sew_clk),
		.external_en_i(1'b0),
		.global_en_i(cp0_yy_clk_en_i),
		.local_en_i(vfdsu_sew_clk_en),
		.module_en_i(cp0_vfpu_icg_en_i),
		.pad_yy_icg_scan_en_i(pad_yy_icg_scan_en_i)
	);
	assign vfdsu_sew_clk_en = idu_vfpu_rf_pipex_gateclk_sel_i;
	always @(posedge vfdsu_sew_clk or negedge cpurst_b_i)
		if (!cpurst_b_i) begin
			ex1_div_o <= 1'b0;
			ex1_sqrt_o <= 1'b0;
			ex1_double_o <= 1'b0;
			ex1_single_o <= 1'b0;
			ex1_half_o <= 1'b0;
			ex1_bfloat_o <= 1'b0;
		end
		else if (idu_vfpu_rf_pipex_gateclk_sel_i) begin
			ex1_div_o <= idu_vfpu_rf_pipex_func_i[0];
			ex1_sqrt_o <= idu_vfpu_rf_pipex_func_i[1];
			ex1_double_o <= idu_vfpu_rf_pipex_func_i[16];
			ex1_single_o <= idu_vfpu_rf_pipex_func_i[15];
			ex1_half_o <= idu_vfpu_rf_pipex_func_i[14];
			ex1_bfloat_o <= idu_vfpu_rf_pipex_func_i[13];
		end
	assign ex1_scalar_o = 1'b1;
	assign ex1_static_rm_o[2:0] = dp_vfdsu_ex1_pipex_imm0_i[2:0];
	assign ex1_src0_o[63:0] = dp_vfdsu_ex1_pipex_srcf0_i[63:0];
	assign ex1_src1_o[63:0] = dp_vfdsu_ex1_pipex_srcf1_i[63:0];
	always @(posedge ex1_data_clk_i or negedge cpurst_b_i)
		if (!cpurst_b_i) begin
			vfdsu_ex2_dst_ereg[4:0] <= 5'b00000;
			vfdsu_ex2_dst_vreg[6:0] <= 7'b0000000;
			vfdsu_ex2_iid[6:0] <= 7'b0000000;
			vfdsu_ex2_double_o <= 1'b0;
			vfdsu_ex2_single_o <= 1'b0;
			vfdsu_ex2_half_o <= 1'b0;
			vfdsu_ex2_bfloat_o <= 1'b0;
			vfdsu_ex2_div <= 1'b0;
			vfdsu_ex2_sqrt <= 1'b0;
		end
		else if (ex1_pipedown_i) begin
			vfdsu_ex2_dst_ereg[4:0] <= dp_vfdsu_ex1_pipex_dst_ereg_i[4:0];
			vfdsu_ex2_dst_vreg[6:0] <= dp_vfdsu_ex1_pipex_dst_vreg_i[6:0];
			vfdsu_ex2_iid[6:0] <= dp_vfdsu_ex1_pipex_iid_i[6:0];
			vfdsu_ex2_double_o <= ex1_double_o;
			vfdsu_ex2_single_o <= ex1_single_o;
			vfdsu_ex2_half_o <= ex1_half_o;
			vfdsu_ex2_bfloat_o <= ex1_bfloat_o;
			vfdsu_ex2_div <= ex1_div_o;
			vfdsu_ex2_sqrt <= ex1_sqrt_o;
		end
		else begin
			vfdsu_ex2_dst_ereg[4:0] <= vfdsu_ex2_dst_ereg[4:0];
			vfdsu_ex2_dst_vreg[6:0] <= vfdsu_ex2_dst_vreg[6:0];
			vfdsu_ex2_iid[6:0] <= vfdsu_ex2_iid[6:0];
			vfdsu_ex2_double_o <= vfdsu_ex2_double_o;
			vfdsu_ex2_single_o <= vfdsu_ex2_single_o;
			vfdsu_ex2_half_o <= ex1_half_o;
			vfdsu_ex2_bfloat_o <= ex1_bfloat_o;
			vfdsu_ex2_div <= vfdsu_ex2_div;
			vfdsu_ex2_sqrt <= vfdsu_ex2_sqrt;
		end
	always @(posedge ex2_data_clk_i or negedge cpurst_b_i)
		if (!cpurst_b_i) begin
			vfdsu_ex3_dst_ereg[4:0] <= 5'b00000;
			vfdsu_ex3_dst_vreg[6:0] <= 7'b0000000;
			vfdsu_ex3_iid[6:0] <= 7'b0000000;
		end
		else if (ex2_pipedown_i) begin
			vfdsu_ex3_dst_ereg[4:0] <= vfdsu_ex2_dst_ereg[4:0];
			vfdsu_ex3_dst_vreg[6:0] <= vfdsu_ex2_dst_vreg[6:0];
			vfdsu_ex3_iid[6:0] <= vfdsu_ex2_iid[6:0];
		end
		else begin
			vfdsu_ex3_dst_ereg[4:0] <= vfdsu_ex3_dst_ereg[4:0];
			vfdsu_ex3_dst_vreg[6:0] <= vfdsu_ex3_dst_vreg[6:0];
			vfdsu_ex3_iid[6:0] <= vfdsu_ex3_iid[6:0];
		end
	always @(posedge ex3_data_clk_i or negedge cpurst_b_i)
		if (!cpurst_b_i) begin
			vfdsu_ex4_dst_ereg[4:0] <= 5'b00000;
			vfdsu_ex4_dst_vreg[6:0] <= 7'b0000000;
			vfdsu_ex4_iid[6:0] <= 7'b0000000;
		end
		else if (ex3_pipedown_i) begin
			vfdsu_ex4_dst_ereg[4:0] <= vfdsu_ex3_dst_ereg[4:0];
			vfdsu_ex4_dst_vreg[6:0] <= vfdsu_ex3_dst_vreg[6:0];
			vfdsu_ex4_iid[6:0] <= vfdsu_ex3_iid[6:0];
		end
		else begin
			vfdsu_ex4_dst_ereg[4:0] <= vfdsu_ex4_dst_ereg[4:0];
			vfdsu_ex4_dst_vreg[6:0] <= vfdsu_ex4_dst_vreg[6:0];
			vfdsu_ex4_iid[6:0] <= vfdsu_ex4_iid[6:0];
		end
	assign pipex_dp_vfdsu_ereg_data_o[4:0] = ex4_out_expt_i[4:0];
	assign pipex_dp_vfdsu_freg_data_o[63:0] = ex4_out_result_i[63:0];
	assign pipex_dp_vfdsu_ereg_o[4:0] = vfdsu_ex4_dst_ereg[4:0];
	assign pipex_dp_vfdsu_vreg_o[6:0] = vfdsu_ex4_dst_vreg[6:0];
endmodule
