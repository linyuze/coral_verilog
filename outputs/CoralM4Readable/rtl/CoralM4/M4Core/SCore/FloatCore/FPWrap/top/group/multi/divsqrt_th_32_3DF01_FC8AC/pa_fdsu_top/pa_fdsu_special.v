// CoralNPU M4 | pa_fdsu_special | SV → Verilog
module pa_fdsu_special (
	cp0_fpu_xx_dqnan_i,
	dp_xx_ex1_cnan_i,
	dp_xx_ex1_id_i,
	dp_xx_ex1_inf_i,
	dp_xx_ex1_qnan_i,
	dp_xx_ex1_snan_i,
	dp_xx_ex1_zero_i,
	ex1_div_i,
	ex1_op0_id_o,
	ex1_op0_norm_o,
	ex1_op0_sign_i,
	ex1_op1_id_o,
	ex1_op1_norm_o,
	ex1_result_sign_i,
	ex1_sqrt_i,
	ex1_srt_skip_o,
	fdsu_fpu_ex1_fflags_o,
	fdsu_fpu_ex1_special_sel_o,
	fdsu_fpu_ex1_special_sign_o
);
	input wire cp0_fpu_xx_dqnan_i;  // 输入 cp fpu xx dqnan
	input wire [2:0] dp_xx_ex1_cnan_i;  // 输入 dp xx ex cnan
	input wire [2:0] dp_xx_ex1_id_i;  // 输入 dp xx ex 编号
	input wire [2:0] dp_xx_ex1_inf_i;  // 输入 dp xx ex inf
	input wire [2:0] dp_xx_ex1_qnan_i;  // 输入 dp xx ex qnan
	input wire [2:0] dp_xx_ex1_snan_i;  // 输入 dp xx ex snan
	input wire [2:0] dp_xx_ex1_zero_i;  // 输入 dp xx ex 零
	input wire ex1_div_i;  // 输入 ex 除法
	input wire ex1_op0_sign_i;  // 输入 ex 操作码 符号
	input wire ex1_result_sign_i;  // 输入 ex 符号
	input wire ex1_sqrt_i;  // 输入 ex 开方
	output wire ex1_op0_id_o;  // 输出 ex 操作码 编号
	output wire ex1_op0_norm_o;  // 输出 ex 操作码 norm
	output wire ex1_op1_id_o;  // 输出 ex 操作码 编号
	output wire ex1_op1_norm_o;  // 输出 ex 操作码 norm
	output wire ex1_srt_skip_o;  // 输出 ex srt skip
	output wire [4:0] fdsu_fpu_ex1_fflags_o;  // 输出 fdsu fpu ex
	output wire [7:0] fdsu_fpu_ex1_special_sel_o;  // 输出 fdsu fpu ex 选择
	output wire [3:0] fdsu_fpu_ex1_special_sign_o;  // 输出 fdsu fpu ex 符号
	reg ex1_result_cnan;
	reg ex1_result_qnan_op0;
	reg ex1_result_qnan_op1;
	wire ex1_div_dz;
	wire ex1_div_nv;
	wire ex1_div_rst_inf;
	wire ex1_div_rst_qnan;
	wire ex1_div_rst_zero;
	wire ex1_dz;
	wire [4:0] ex1_fflags;
	wire ex1_nv;
	wire ex1_op0_cnan;
	wire ex1_op0_inf;
	wire ex1_op0_is_qnan;
	wire ex1_op0_is_snan;
	wire ex1_op0_qnan;
	wire ex1_op0_snan;
	wire ex1_op0_tt_zero;
	wire ex1_op0_zero;
	wire ex1_op1_cnan;
	wire ex1_op1_inf;
	wire ex1_op1_is_qnan;
	wire ex1_op1_is_snan;
	wire ex1_op1_qnan;
	wire ex1_op1_snan;
	wire ex1_op1_tt_zero;
	wire ex1_op1_zero;
	wire ex1_result_inf;
	wire ex1_result_lfn;
	wire ex1_result_qnan;
	wire ex1_result_zero;
	wire ex1_rst_default_qnan;
	wire [7:0] ex1_special_sel;
	wire [3:0] ex1_special_sign;
	wire ex1_sqrt_nv;
	wire ex1_sqrt_rst_inf;
	wire ex1_sqrt_rst_qnan;
	wire ex1_sqrt_rst_zero;
	assign ex1_op0_inf = dp_xx_ex1_inf_i[0];
	assign ex1_op1_inf = dp_xx_ex1_inf_i[1];
	assign ex1_op0_zero = dp_xx_ex1_zero_i[0];
	assign ex1_op1_zero = dp_xx_ex1_zero_i[1];
	assign ex1_op0_id_o = dp_xx_ex1_id_i[0];
	assign ex1_op1_id_o = dp_xx_ex1_id_i[1];
	assign ex1_op0_cnan = dp_xx_ex1_cnan_i[0];
	assign ex1_op1_cnan = dp_xx_ex1_cnan_i[1];
	assign ex1_op0_snan = dp_xx_ex1_snan_i[0];
	assign ex1_op1_snan = dp_xx_ex1_snan_i[1];
	assign ex1_op0_qnan = dp_xx_ex1_qnan_i[0];
	assign ex1_op1_qnan = dp_xx_ex1_qnan_i[1];
	assign ex1_nv = (ex1_div_i && ex1_div_nv) || (ex1_sqrt_i && ex1_sqrt_nv);
	assign ex1_div_nv = ((ex1_op0_snan || ex1_op1_snan) || (ex1_op0_tt_zero && ex1_op1_tt_zero)) || (ex1_op0_inf && ex1_op1_inf);
	assign ex1_op0_tt_zero = ex1_op0_zero;
	assign ex1_op1_tt_zero = ex1_op1_zero;
	assign ex1_sqrt_nv = ex1_op0_snan || (ex1_op0_sign_i && (ex1_op0_norm_o || ex1_op0_inf));
	assign ex1_op0_norm_o = (((!ex1_op0_inf && !ex1_op0_zero) && !ex1_op0_snan) && !ex1_op0_qnan) && !ex1_op0_cnan;
	assign ex1_op1_norm_o = (((!ex1_op1_inf && !ex1_op1_zero) && !ex1_op1_snan) && !ex1_op1_qnan) && !ex1_op1_cnan;
	assign ex1_dz = ex1_div_i && ex1_div_dz;
	assign ex1_div_dz = ex1_op1_tt_zero && ex1_op0_norm_o;
	assign ex1_result_zero = (ex1_div_rst_zero && ex1_div_i) || (ex1_sqrt_rst_zero && ex1_sqrt_i);
	assign ex1_div_rst_zero = (ex1_op0_tt_zero && ex1_op1_norm_o) || ((((!ex1_op0_inf && !ex1_op0_qnan) && !ex1_op0_snan) && !ex1_op0_cnan) && ex1_op1_inf);
	assign ex1_sqrt_rst_zero = ex1_op0_tt_zero;
	assign ex1_result_qnan = ((ex1_div_rst_qnan && ex1_div_i) || (ex1_sqrt_rst_qnan && ex1_sqrt_i)) || ex1_nv;
	assign ex1_div_rst_qnan = ex1_op0_qnan || ex1_op1_qnan;
	assign ex1_sqrt_rst_qnan = ex1_op0_qnan;
	assign ex1_rst_default_qnan = (((ex1_div_i && ex1_op0_zero) && ex1_op1_zero) || ((ex1_div_i && ex1_op0_inf) && ex1_op1_inf)) || ((ex1_sqrt_i && ex1_op0_sign_i) && (ex1_op0_norm_o || ex1_op0_inf));
	assign ex1_result_inf = ((ex1_div_rst_inf && ex1_div_i) || (ex1_sqrt_rst_inf && ex1_sqrt_i)) || ex1_dz;
	assign ex1_div_rst_inf = (((ex1_op0_inf && !ex1_op1_inf) && !ex1_op1_qnan) && !ex1_op1_snan) && !ex1_op1_cnan;
	assign ex1_sqrt_rst_inf = ex1_op0_inf && !ex1_op0_sign_i;
	assign ex1_result_lfn = 1'b0;
	assign ex1_op0_is_snan = ex1_op0_snan;
	assign ex1_op1_is_snan = ex1_op1_snan && ex1_div_i;
	assign ex1_op0_is_qnan = ex1_op0_qnan;
	assign ex1_op1_is_qnan = ex1_op1_qnan && ex1_div_i;
	always @(ex1_op0_is_snan or ex1_op0_cnan or ex1_result_qnan or ex1_op0_is_qnan or ex1_rst_default_qnan or cp0_fpu_xx_dqnan_i or ex1_op1_cnan or ex1_op1_is_qnan or ex1_op1_is_snan)
		if (ex1_rst_default_qnan) begin
			ex1_result_qnan_op0 = 1'b0;
			ex1_result_qnan_op1 = 1'b0;
			ex1_result_cnan = ex1_result_qnan;
		end
		else if (ex1_op0_is_snan && cp0_fpu_xx_dqnan_i) begin
			ex1_result_qnan_op0 = ex1_result_qnan;
			ex1_result_qnan_op1 = 1'b0;
			ex1_result_cnan = 1'b0;
		end
		else if (ex1_op1_is_snan && cp0_fpu_xx_dqnan_i) begin
			ex1_result_qnan_op0 = 1'b0;
			ex1_result_qnan_op1 = ex1_result_qnan;
			ex1_result_cnan = 1'b0;
		end
		else if (ex1_op0_is_qnan && cp0_fpu_xx_dqnan_i) begin
			ex1_result_qnan_op0 = ex1_result_qnan && !ex1_op0_cnan;
			ex1_result_qnan_op1 = 1'b0;
			ex1_result_cnan = ex1_result_qnan && ex1_op0_cnan;
		end
		else if (ex1_op1_is_qnan && cp0_fpu_xx_dqnan_i) begin
			ex1_result_qnan_op0 = 1'b0;
			ex1_result_qnan_op1 = ex1_result_qnan && !ex1_op1_cnan;
			ex1_result_cnan = ex1_result_qnan && ex1_op1_cnan;
		end
		else begin
			ex1_result_qnan_op0 = 1'b0;
			ex1_result_qnan_op1 = 1'b0;
			ex1_result_cnan = ex1_result_qnan;
		end
	assign ex1_srt_skip_o = ((ex1_result_zero || ex1_result_qnan) || ex1_result_lfn) || ex1_result_inf;
	assign ex1_fflags[4:0] = {ex1_nv, ex1_dz, 3'b000};
	assign ex1_special_sel[7:0] = {1'b0, ex1_result_qnan_op1, ex1_result_qnan_op0, ex1_result_cnan, ex1_result_lfn, ex1_result_inf, ex1_result_zero, 1'b0};
	assign ex1_special_sign[3:0] = {ex1_result_sign_i, ex1_result_sign_i, ex1_result_sign_i, 1'b0};
	assign fdsu_fpu_ex1_fflags_o[4:0] = ex1_fflags[4:0];
	assign fdsu_fpu_ex1_special_sel_o[7:0] = ex1_special_sel[7:0];
	assign fdsu_fpu_ex1_special_sign_o[3:0] = ex1_special_sign[3:0];
endmodule
