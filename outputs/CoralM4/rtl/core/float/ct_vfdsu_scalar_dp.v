// 直接子实例  gated_clk_cell ×1
// CoralNPU M4 | ct_vfdsu_scalar_dp | SV → Verilog
module ct_vfdsu_scalar_dp (
	cp0_vfpu_icg_en,
	cp0_yy_clk_en,
	cpurst_b,
	dp_vfdsu_ex1_pipex_dst_ereg,
	dp_vfdsu_ex1_pipex_dst_vreg,
	dp_vfdsu_ex1_pipex_iid,
	dp_vfdsu_ex1_pipex_imm0,
	dp_vfdsu_ex1_pipex_srcf0,
	dp_vfdsu_ex1_pipex_srcf1,
	ex1_data_clk,
	ex1_div,
	ex1_double,
	ex1_pipedown,
	ex1_scalar,
	ex1_half,
	ex1_bfloat,
	ex1_single,
	ex1_sqrt,
	ex1_src0,
	ex1_src1,
	ex1_static_rm,
	ex2_data_clk,
	ex2_pipedown,
	ex3_data_clk,
	ex3_pipedown,
	ex4_out_expt,
	ex4_out_result,
	forever_cpuclk,
	idu_vfpu_rf_pipex_func,
	idu_vfpu_rf_pipex_gateclk_sel,
	pad_yy_icg_scan_en,
	pipex_dp_vfdsu_ereg,
	pipex_dp_vfdsu_ereg_data,
	pipex_dp_vfdsu_freg_data,
	pipex_dp_vfdsu_vreg,
	vfdsu_ex2_double,
	vfdsu_ex2_single,
	vfdsu_ex2_half,
	vfdsu_ex2_bfloat
);
	input wire cp0_vfpu_icg_en;
	input wire cp0_yy_clk_en;
	input wire cpurst_b;
	input wire [4:0] dp_vfdsu_ex1_pipex_dst_ereg;
	input wire [6:0] dp_vfdsu_ex1_pipex_dst_vreg;
	input wire [6:0] dp_vfdsu_ex1_pipex_iid;
	input wire [2:0] dp_vfdsu_ex1_pipex_imm0;
	input wire [63:0] dp_vfdsu_ex1_pipex_srcf0;
	input wire [63:0] dp_vfdsu_ex1_pipex_srcf1;
	input wire ex1_data_clk;
	input wire ex1_pipedown;
	input wire ex2_data_clk;
	input wire ex2_pipedown;
	input wire ex3_data_clk;
	input wire ex3_pipedown;
	input wire [4:0] ex4_out_expt;
	input wire [63:0] ex4_out_result;
	input wire forever_cpuclk;
	input wire [19:0] idu_vfpu_rf_pipex_func;
	input wire idu_vfpu_rf_pipex_gateclk_sel;
	input wire pad_yy_icg_scan_en;
	output reg ex1_div;
	output reg ex1_double;
	output wire ex1_scalar;
	output reg ex1_single;
	output reg ex1_half;
	output reg ex1_bfloat;
	output reg ex1_sqrt;
	output wire [63:0] ex1_src0;
	output wire [63:0] ex1_src1;
	output wire [2:0] ex1_static_rm;
	output wire [4:0] pipex_dp_vfdsu_ereg;
	output wire [4:0] pipex_dp_vfdsu_ereg_data;
	output wire [63:0] pipex_dp_vfdsu_freg_data;
	output wire [6:0] pipex_dp_vfdsu_vreg;
	output reg vfdsu_ex2_double;
	output reg vfdsu_ex2_single;
	output reg vfdsu_ex2_half;
	output reg vfdsu_ex2_bfloat;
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
		.clk_in(forever_cpuclk),
		.clk_out(vfdsu_sew_clk),
		.external_en(1'b0),
		.global_en(cp0_yy_clk_en),
		.local_en(vfdsu_sew_clk_en),
		.module_en(cp0_vfpu_icg_en),
		.pad_yy_icg_scan_en(pad_yy_icg_scan_en)
	);
	assign vfdsu_sew_clk_en = idu_vfpu_rf_pipex_gateclk_sel;
	always @(posedge vfdsu_sew_clk or negedge cpurst_b)
		if (!cpurst_b) begin
			ex1_div <= 1'b0;
			ex1_sqrt <= 1'b0;
			ex1_double <= 1'b0;
			ex1_single <= 1'b0;
			ex1_half <= 1'b0;
			ex1_bfloat <= 1'b0;
		end
		else if (idu_vfpu_rf_pipex_gateclk_sel) begin
			ex1_div <= idu_vfpu_rf_pipex_func[0];
			ex1_sqrt <= idu_vfpu_rf_pipex_func[1];
			ex1_double <= idu_vfpu_rf_pipex_func[16];
			ex1_single <= idu_vfpu_rf_pipex_func[15];
			ex1_half <= idu_vfpu_rf_pipex_func[14];
			ex1_bfloat <= idu_vfpu_rf_pipex_func[13];
		end
	assign ex1_scalar = 1'b1;
	assign ex1_static_rm[2:0] = dp_vfdsu_ex1_pipex_imm0[2:0];
	assign ex1_src0[63:0] = dp_vfdsu_ex1_pipex_srcf0[63:0];
	assign ex1_src1[63:0] = dp_vfdsu_ex1_pipex_srcf1[63:0];
	always @(posedge ex1_data_clk or negedge cpurst_b)
		if (!cpurst_b) begin
			vfdsu_ex2_dst_ereg[4:0] <= 5'b00000;
			vfdsu_ex2_dst_vreg[6:0] <= 7'b0000000;
			vfdsu_ex2_iid[6:0] <= 7'b0000000;
			vfdsu_ex2_double <= 1'b0;
			vfdsu_ex2_single <= 1'b0;
			vfdsu_ex2_half <= 1'b0;
			vfdsu_ex2_bfloat <= 1'b0;
			vfdsu_ex2_div <= 1'b0;
			vfdsu_ex2_sqrt <= 1'b0;
		end
		else if (ex1_pipedown) begin
			vfdsu_ex2_dst_ereg[4:0] <= dp_vfdsu_ex1_pipex_dst_ereg[4:0];
			vfdsu_ex2_dst_vreg[6:0] <= dp_vfdsu_ex1_pipex_dst_vreg[6:0];
			vfdsu_ex2_iid[6:0] <= dp_vfdsu_ex1_pipex_iid[6:0];
			vfdsu_ex2_double <= ex1_double;
			vfdsu_ex2_single <= ex1_single;
			vfdsu_ex2_half <= ex1_half;
			vfdsu_ex2_bfloat <= ex1_bfloat;
			vfdsu_ex2_div <= ex1_div;
			vfdsu_ex2_sqrt <= ex1_sqrt;
		end
		else begin
			vfdsu_ex2_dst_ereg[4:0] <= vfdsu_ex2_dst_ereg[4:0];
			vfdsu_ex2_dst_vreg[6:0] <= vfdsu_ex2_dst_vreg[6:0];
			vfdsu_ex2_iid[6:0] <= vfdsu_ex2_iid[6:0];
			vfdsu_ex2_double <= vfdsu_ex2_double;
			vfdsu_ex2_single <= vfdsu_ex2_single;
			vfdsu_ex2_half <= ex1_half;
			vfdsu_ex2_bfloat <= ex1_bfloat;
			vfdsu_ex2_div <= vfdsu_ex2_div;
			vfdsu_ex2_sqrt <= vfdsu_ex2_sqrt;
		end
	always @(posedge ex2_data_clk or negedge cpurst_b)
		if (!cpurst_b) begin
			vfdsu_ex3_dst_ereg[4:0] <= 5'b00000;
			vfdsu_ex3_dst_vreg[6:0] <= 7'b0000000;
			vfdsu_ex3_iid[6:0] <= 7'b0000000;
		end
		else if (ex2_pipedown) begin
			vfdsu_ex3_dst_ereg[4:0] <= vfdsu_ex2_dst_ereg[4:0];
			vfdsu_ex3_dst_vreg[6:0] <= vfdsu_ex2_dst_vreg[6:0];
			vfdsu_ex3_iid[6:0] <= vfdsu_ex2_iid[6:0];
		end
		else begin
			vfdsu_ex3_dst_ereg[4:0] <= vfdsu_ex3_dst_ereg[4:0];
			vfdsu_ex3_dst_vreg[6:0] <= vfdsu_ex3_dst_vreg[6:0];
			vfdsu_ex3_iid[6:0] <= vfdsu_ex3_iid[6:0];
		end
	always @(posedge ex3_data_clk or negedge cpurst_b)
		if (!cpurst_b) begin
			vfdsu_ex4_dst_ereg[4:0] <= 5'b00000;
			vfdsu_ex4_dst_vreg[6:0] <= 7'b0000000;
			vfdsu_ex4_iid[6:0] <= 7'b0000000;
		end
		else if (ex3_pipedown) begin
			vfdsu_ex4_dst_ereg[4:0] <= vfdsu_ex3_dst_ereg[4:0];
			vfdsu_ex4_dst_vreg[6:0] <= vfdsu_ex3_dst_vreg[6:0];
			vfdsu_ex4_iid[6:0] <= vfdsu_ex3_iid[6:0];
		end
		else begin
			vfdsu_ex4_dst_ereg[4:0] <= vfdsu_ex4_dst_ereg[4:0];
			vfdsu_ex4_dst_vreg[6:0] <= vfdsu_ex4_dst_vreg[6:0];
			vfdsu_ex4_iid[6:0] <= vfdsu_ex4_iid[6:0];
		end
	assign pipex_dp_vfdsu_ereg_data[4:0] = ex4_out_expt[4:0];
	assign pipex_dp_vfdsu_freg_data[63:0] = ex4_out_result[63:0];
	assign pipex_dp_vfdsu_ereg[4:0] = vfdsu_ex4_dst_ereg[4:0];
	assign pipex_dp_vfdsu_vreg[6:0] = vfdsu_ex4_dst_vreg[6:0];
endmodule
