// CoralNPU M4 | ct_vfdsu_pack | SV → Verilog
module ct_vfdsu_pack (
	ex4_out_expt_o,
	ex4_out_result_o,
	vfdsu_ex4_denorm_to_tiny_frac_i,
	vfdsu_ex4_double_i,
	vfdsu_ex4_dz_i,
	vfdsu_ex4_expnt_rst_i,
	vfdsu_ex4_frac_i,
	vfdsu_ex4_nv_i,
	vfdsu_ex4_nx_i,
	vfdsu_ex4_of_i,
	vfdsu_ex4_of_rst_lfn_i,
	vfdsu_ex4_potnt_norm_i,
	vfdsu_ex4_potnt_of_i,
	vfdsu_ex4_potnt_uf_i,
	vfdsu_ex4_qnan_f_i,
	vfdsu_ex4_qnan_sign_i,
	vfdsu_ex4_result_inf_i,
	vfdsu_ex4_result_lfn_i,
	vfdsu_ex4_result_nor_i,
	vfdsu_ex4_result_qnan_i,
	vfdsu_ex4_result_sign_i,
	vfdsu_ex4_result_zero_i,
	vfdsu_ex4_rslt_denorm_i,
	vfdsu_ex4_single_i,
	vfdsu_ex4_half_i,
	vfdsu_ex4_bfloat_i,
	vfdsu_ex4_uf_i
);
	input wire vfdsu_ex4_denorm_to_tiny_frac_i;  // 输入 vfdsu ex to tiny frac
	input wire vfdsu_ex4_double_i;  // 输入 vfdsu ex
	input wire vfdsu_ex4_dz_i;  // 输入 vfdsu ex dz
	input wire [12:0] vfdsu_ex4_expnt_rst_i;  // 输入 vfdsu ex expnt 复位
	input wire [54:0] vfdsu_ex4_frac_i;  // 输入 vfdsu ex frac
	input wire vfdsu_ex4_nv_i;  // 输入 vfdsu ex nv
	input wire vfdsu_ex4_nx_i;  // 输入 vfdsu ex nx
	input wire vfdsu_ex4_of_i;  // 输入 vfdsu ex of
	input wire vfdsu_ex4_of_rst_lfn_i;  // 输入 vfdsu ex of 复位 lfn
	input wire [1:0] vfdsu_ex4_potnt_norm_i;  // 输入 vfdsu ex potnt norm
	input wire vfdsu_ex4_potnt_of_i;  // 输入 vfdsu ex potnt of
	input wire vfdsu_ex4_potnt_uf_i;  // 输入 vfdsu ex potnt uf
	input wire [51:0] vfdsu_ex4_qnan_f_i;  // 输入 vfdsu ex qnan f
	input wire vfdsu_ex4_qnan_sign_i;  // 输入 vfdsu ex qnan 符号
	input wire vfdsu_ex4_result_inf_i;  // 输入 vfdsu ex inf
	input wire vfdsu_ex4_result_lfn_i;  // 输入 vfdsu ex lfn
	input wire vfdsu_ex4_result_nor_i;  // 输入 vfdsu ex nor
	input wire vfdsu_ex4_result_qnan_i;  // 输入 vfdsu ex qnan
	input wire vfdsu_ex4_result_sign_i;  // 输入 vfdsu ex 符号
	input wire vfdsu_ex4_result_zero_i;  // 输入 vfdsu ex 零
	input wire vfdsu_ex4_rslt_denorm_i;  // 输入 vfdsu ex rslt
	input wire vfdsu_ex4_single_i;  // 输入 vfdsu ex
	input wire vfdsu_ex4_half_i;  // 输入 vfdsu ex half
	input wire vfdsu_ex4_bfloat_i;  // 输入 vfdsu ex
	input wire vfdsu_ex4_uf_i;  // 输入 vfdsu ex uf
	output wire [4:0] ex4_out_expt_o;  // 输出 ex out expt
	output reg [63:0] ex4_out_result_o;  // 输出 ex out
	reg [51:0] ex4_denorm_frac;
	reg [51:0] ex4_frac_52;
	reg [51:0] ex4_half_denorm_frac;
	reg [51:0] ex4_bfloat_denorm_frac;
	reg [51:0] ex4_single_denorm_frac;
	reg [12:0] expnt_add_op1;
	wire ex4_cor_nx;
	wire ex4_cor_uf;
	wire ex4_denorm_potnt_norm;
	wire [63:0] ex4_denorm_result;
	wire [63:0] ex4_doub_lfn;
	wire [63:0] ex4_doub_rst0;
	wire [63:0] ex4_doub_rst_inf;
	wire [63:0] ex4_doub_rst_norm;
	wire [63:0] ex4_doub_rst_qnan;
	wire [12:0] ex4_expnt_rst;
	wire ex4_final_rst_norm;
	wire [54:0] ex4_frac;
	wire [63:0] ex4_half_lfn;
	wire [63:0] ex4_half_rst0;
	wire [63:0] ex4_half_rst_inf;
	wire [63:0] ex4_half_rst_norm;
	wire [63:0] ex4_half_rst_qnan;
	wire [63:0] ex4_bfloat_lfn;
	wire [63:0] ex4_bfloat_rst0;
	wire [63:0] ex4_bfloat_rst_inf;
	wire [63:0] ex4_bfloat_rst_norm;
	wire [63:0] ex4_bfloat_rst_qnan;
	wire ex4_of_plus;
	wire ex4_result_inf;
	wire ex4_result_lfn;
	wire ex4_rslt_denorm;
	wire [63:0] ex4_rst0;
	wire [63:0] ex4_rst_inf;
	wire [63:0] ex4_rst_lfn;
	wire ex4_rst_nor;
	wire [63:0] ex4_rst_norm;
	wire [63:0] ex4_rst_qnan;
	wire [63:0] ex4_sing_lfn;
	wire [63:0] ex4_sing_rst0;
	wire [63:0] ex4_sing_rst_inf;
	wire [63:0] ex4_sing_rst_norm;
	wire [63:0] ex4_sing_rst_qnan;
	wire ex4_uf_plus;
	assign ex4_frac[54:0] = vfdsu_ex4_frac_i[54:0];
	always @(ex4_frac[54:53])
		casez (ex4_frac[54:53])
			2'b00: expnt_add_op1[12:0] = 13'h0fff;
			2'b01: expnt_add_op1[12:0] = 13'h0000;
			2'b1z: expnt_add_op1[12:0] = 13'h0001;
			default: expnt_add_op1[12:0] = 13'b0000000000000;
		endcase
	assign ex4_expnt_rst[12:0] = vfdsu_ex4_expnt_rst_i[12:0] + expnt_add_op1[12:0];
	always @(vfdsu_ex4_expnt_rst_i[12:0] or ex4_frac[54:1] or vfdsu_ex4_denorm_to_tiny_frac_i)
		case (vfdsu_ex4_expnt_rst_i[12:0])
			13'h0001: ex4_denorm_frac[51:0] = {ex4_frac[52:1]};
			13'h0000: ex4_denorm_frac[51:0] = {ex4_frac[53:2]};
			13'h1fff: ex4_denorm_frac[51:0] = {ex4_frac[54:3]};
			13'h1ffe: ex4_denorm_frac[51:0] = {1'b0, ex4_frac[54:4]};
			13'h1ffd: ex4_denorm_frac[51:0] = {2'b00, ex4_frac[54:5]};
			13'h1ffc: ex4_denorm_frac[51:0] = {3'b000, ex4_frac[54:6]};
			13'h1ffb: ex4_denorm_frac[51:0] = {4'b0000, ex4_frac[54:7]};
			13'h1ffa: ex4_denorm_frac[51:0] = {5'b00000, ex4_frac[54:8]};
			13'h1ff9: ex4_denorm_frac[51:0] = {6'b000000, ex4_frac[54:9]};
			13'h1ff8: ex4_denorm_frac[51:0] = {7'b0000000, ex4_frac[54:10]};
			13'h1ff7: ex4_denorm_frac[51:0] = {8'b00000000, ex4_frac[54:11]};
			13'h1ff6: ex4_denorm_frac[51:0] = {9'b000000000, ex4_frac[54:12]};
			13'h1ff5: ex4_denorm_frac[51:0] = {10'b0000000000, ex4_frac[54:13]};
			13'h1ff4: ex4_denorm_frac[51:0] = {11'b00000000000, ex4_frac[54:14]};
			13'h1ff3: ex4_denorm_frac[51:0] = {12'b000000000000, ex4_frac[54:15]};
			13'h1ff2: ex4_denorm_frac[51:0] = {13'b0000000000000, ex4_frac[54:16]};
			13'h1ff1: ex4_denorm_frac[51:0] = {14'b00000000000000, ex4_frac[54:17]};
			13'h1ff0: ex4_denorm_frac[51:0] = {15'b000000000000000, ex4_frac[54:18]};
			13'h1fef: ex4_denorm_frac[51:0] = {16'b0000000000000000, ex4_frac[54:19]};
			13'h1fee: ex4_denorm_frac[51:0] = {17'b00000000000000000, ex4_frac[54:20]};
			13'h1fed: ex4_denorm_frac[51:0] = {18'b000000000000000000, ex4_frac[54:21]};
			13'h1fec: ex4_denorm_frac[51:0] = {19'b0000000000000000000, ex4_frac[54:22]};
			13'h1feb: ex4_denorm_frac[51:0] = {20'b00000000000000000000, ex4_frac[54:23]};
			13'h1fea: ex4_denorm_frac[51:0] = {21'b000000000000000000000, ex4_frac[54:24]};
			13'h1fe9: ex4_denorm_frac[51:0] = {22'b0000000000000000000000, ex4_frac[54:25]};
			13'h1fe8: ex4_denorm_frac[51:0] = {23'b00000000000000000000000, ex4_frac[54:26]};
			13'h1fe7: ex4_denorm_frac[51:0] = {24'b000000000000000000000000, ex4_frac[54:27]};
			13'h1fe6: ex4_denorm_frac[51:0] = {25'b0000000000000000000000000, ex4_frac[54:28]};
			13'h1fe5: ex4_denorm_frac[51:0] = {26'b00000000000000000000000000, ex4_frac[54:29]};
			13'h1fe4: ex4_denorm_frac[51:0] = {27'b000000000000000000000000000, ex4_frac[54:30]};
			13'h1fe3: ex4_denorm_frac[51:0] = {28'b0000000000000000000000000000, ex4_frac[54:31]};
			13'h1fe2: ex4_denorm_frac[51:0] = {29'b00000000000000000000000000000, ex4_frac[54:32]};
			13'h1fe1: ex4_denorm_frac[51:0] = {30'b000000000000000000000000000000, ex4_frac[54:33]};
			13'h1fe0: ex4_denorm_frac[51:0] = {31'b0000000000000000000000000000000, ex4_frac[54:34]};
			13'h1fdf: ex4_denorm_frac[51:0] = {32'b00000000000000000000000000000000, ex4_frac[54:35]};
			13'h1fde: ex4_denorm_frac[51:0] = {33'b000000000000000000000000000000000, ex4_frac[54:36]};
			13'h1fdd: ex4_denorm_frac[51:0] = {34'b0000000000000000000000000000000000, ex4_frac[54:37]};
			13'h1fdc: ex4_denorm_frac[51:0] = {35'b00000000000000000000000000000000000, ex4_frac[54:38]};
			13'h1fdb: ex4_denorm_frac[51:0] = {36'b000000000000000000000000000000000000, ex4_frac[54:39]};
			13'h1fda: ex4_denorm_frac[51:0] = {37'b0000000000000000000000000000000000000, ex4_frac[54:40]};
			13'h1fd9: ex4_denorm_frac[51:0] = {38'b00000000000000000000000000000000000000, ex4_frac[54:41]};
			13'h1fd8: ex4_denorm_frac[51:0] = {39'b000000000000000000000000000000000000000, ex4_frac[54:42]};
			13'h1fd7: ex4_denorm_frac[51:0] = {40'b0000000000000000000000000000000000000000, ex4_frac[54:43]};
			13'h1fd6: ex4_denorm_frac[51:0] = {41'b00000000000000000000000000000000000000000, ex4_frac[54:44]};
			13'h1fd5: ex4_denorm_frac[51:0] = {42'b000000000000000000000000000000000000000000, ex4_frac[54:45]};
			13'h1fd4: ex4_denorm_frac[51:0] = {43'b0000000000000000000000000000000000000000000, ex4_frac[54:46]};
			13'h1fd3: ex4_denorm_frac[51:0] = {44'b00000000000000000000000000000000000000000000, ex4_frac[54:47]};
			13'h1fd2: ex4_denorm_frac[51:0] = {45'b000000000000000000000000000000000000000000000, ex4_frac[54:48]};
			13'h1fd1: ex4_denorm_frac[51:0] = {46'b0000000000000000000000000000000000000000000000, ex4_frac[54:49]};
			13'h1fd0: ex4_denorm_frac[51:0] = {47'b00000000000000000000000000000000000000000000000, ex4_frac[54:50]};
			13'h1fcf: ex4_denorm_frac[51:0] = {48'b000000000000000000000000000000000000000000000000, ex4_frac[54:51]};
			13'h1fce: ex4_denorm_frac[51:0] = {49'b0000000000000000000000000000000000000000000000000, ex4_frac[54:52]};
			13'h1fcd: ex4_denorm_frac[51:0] = {50'b00000000000000000000000000000000000000000000000000, ex4_frac[54:53]};
			default: ex4_denorm_frac[51:0] = (vfdsu_ex4_denorm_to_tiny_frac_i ? 52'b0000000000000000000000000000000000000000000000000001 : 52'b0000000000000000000000000000000000000000000000000000);
		endcase
	always @(vfdsu_ex4_expnt_rst_i[12:0] or ex4_frac[54:1] or vfdsu_ex4_denorm_to_tiny_frac_i)
		case (vfdsu_ex4_expnt_rst_i[12:0])
			13'h0001: ex4_single_denorm_frac[51:0] = {ex4_frac[52:1]};
			13'h0000: ex4_single_denorm_frac[51:0] = {ex4_frac[53:2]};
			13'h1fff: ex4_single_denorm_frac[51:0] = {ex4_frac[54:3]};
			13'h1ffe: ex4_single_denorm_frac[51:0] = {1'b0, ex4_frac[54:4]};
			13'h1ffd: ex4_single_denorm_frac[51:0] = {2'b00, ex4_frac[54:5]};
			13'h1ffc: ex4_single_denorm_frac[51:0] = {3'b000, ex4_frac[54:6]};
			13'h1ffb: ex4_single_denorm_frac[51:0] = {4'b0000, ex4_frac[54:7]};
			13'h1ffa: ex4_single_denorm_frac[51:0] = {5'b00000, ex4_frac[54:8]};
			13'h1ff9: ex4_single_denorm_frac[51:0] = {6'b000000, ex4_frac[54:9]};
			13'h1ff8: ex4_single_denorm_frac[51:0] = {7'b0000000, ex4_frac[54:10]};
			13'h1ff7: ex4_single_denorm_frac[51:0] = {8'b00000000, ex4_frac[54:11]};
			13'h1ff6: ex4_single_denorm_frac[51:0] = {9'b000000000, ex4_frac[54:12]};
			13'h1ff5: ex4_single_denorm_frac[51:0] = {10'b0000000000, ex4_frac[54:13]};
			13'h1ff4: ex4_single_denorm_frac[51:0] = {11'b00000000000, ex4_frac[54:14]};
			13'h1ff3: ex4_single_denorm_frac[51:0] = {12'b000000000000, ex4_frac[54:15]};
			13'h1ff2: ex4_single_denorm_frac[51:0] = {13'b0000000000000, ex4_frac[54:16]};
			13'h1ff1: ex4_single_denorm_frac[51:0] = {14'b00000000000000, ex4_frac[54:17]};
			13'h1ff0: ex4_single_denorm_frac[51:0] = {15'b000000000000000, ex4_frac[54:18]};
			13'h1fef: ex4_single_denorm_frac[51:0] = {16'b0000000000000000, ex4_frac[54:19]};
			13'h1fee: ex4_single_denorm_frac[51:0] = {17'b00000000000000000, ex4_frac[54:20]};
			13'h1fed: ex4_single_denorm_frac[51:0] = {18'b000000000000000000, ex4_frac[54:21]};
			13'h1fec: ex4_single_denorm_frac[51:0] = {19'b0000000000000000000, ex4_frac[54:22]};
			13'h1feb: ex4_single_denorm_frac[51:0] = {20'b00000000000000000000, ex4_frac[54:23]};
			13'h1fea: ex4_single_denorm_frac[51:0] = {21'b000000000000000000000, ex4_frac[54:24]};
			default: ex4_single_denorm_frac[51:0] = (vfdsu_ex4_denorm_to_tiny_frac_i ? 52'b0000000000000000000000100000000000000000000000000000 : 52'b0000000000000000000000000000000000000000000000000000);
		endcase
	always @(vfdsu_ex4_expnt_rst_i[12:0] or ex4_frac[54:1] or vfdsu_ex4_denorm_to_tiny_frac_i)
		case (vfdsu_ex4_expnt_rst_i[12:0])
			13'h0001: ex4_half_denorm_frac[51:0] = {ex4_frac[52:1]};
			13'h0000: ex4_half_denorm_frac[51:0] = {ex4_frac[53:2]};
			13'h1fff: ex4_half_denorm_frac[51:0] = {ex4_frac[54:3]};
			13'h1ffe: ex4_half_denorm_frac[51:0] = {1'b0, ex4_frac[54:4]};
			13'h1ffd: ex4_half_denorm_frac[51:0] = {2'b00, ex4_frac[54:5]};
			13'h1ffc: ex4_half_denorm_frac[51:0] = {3'b000, ex4_frac[54:6]};
			13'h1ffb: ex4_half_denorm_frac[51:0] = {4'b0000, ex4_frac[54:7]};
			13'h1ffa: ex4_half_denorm_frac[51:0] = {5'b00000, ex4_frac[54:8]};
			13'h1ff9: ex4_half_denorm_frac[51:0] = {6'b000000, ex4_frac[54:9]};
			13'h1ff8: ex4_half_denorm_frac[51:0] = {7'b0000000, ex4_frac[54:10]};
			13'h1ff7: ex4_half_denorm_frac[51:0] = {8'b00000000, ex4_frac[54:11]};
			default: ex4_half_denorm_frac[51:0] = (vfdsu_ex4_denorm_to_tiny_frac_i ? 52'b0000000001000000000000000000000000000000000000000000 : 52'b0000000000000000000000000000000000000000000000000000);
		endcase
	always @(vfdsu_ex4_expnt_rst_i[12:0] or ex4_frac[54:1] or vfdsu_ex4_denorm_to_tiny_frac_i)
		case (vfdsu_ex4_expnt_rst_i[12:0])
			13'h0001: ex4_bfloat_denorm_frac[51:0] = {ex4_frac[52:1]};
			13'h0000: ex4_bfloat_denorm_frac[51:0] = {ex4_frac[53:2]};
			13'h1fff: ex4_bfloat_denorm_frac[51:0] = {ex4_frac[54:3]};
			13'h1ffe: ex4_bfloat_denorm_frac[51:0] = {1'b0, ex4_frac[54:4]};
			13'h1ffd: ex4_bfloat_denorm_frac[51:0] = {2'b00, ex4_frac[54:5]};
			13'h1ffc: ex4_bfloat_denorm_frac[51:0] = {3'b000, ex4_frac[54:6]};
			13'h1ffb: ex4_bfloat_denorm_frac[51:0] = {4'b0000, ex4_frac[54:7]};
			13'h1ffa: ex4_bfloat_denorm_frac[51:0] = {5'b00000, ex4_frac[54:8]};
			default: ex4_bfloat_denorm_frac[51:0] = (vfdsu_ex4_denorm_to_tiny_frac_i ? 52'b0000001000000000000000000000000000000000000000000000 : 52'b0000000000000000000000000000000000000000000000000000);
		endcase
	assign ex4_denorm_potnt_norm = (vfdsu_ex4_potnt_norm_i[1] && ex4_frac[53]) || (vfdsu_ex4_potnt_norm_i[0] && ex4_frac[54]);
	assign ex4_rslt_denorm = (!vfdsu_ex4_result_qnan_i && !vfdsu_ex4_result_zero_i) && (vfdsu_ex4_rslt_denorm_i && !ex4_denorm_potnt_norm);
	assign ex4_denorm_result[63:0] = (vfdsu_ex4_double_i ? {vfdsu_ex4_result_sign_i, 11'h000, ex4_denorm_frac[51:0]} : (vfdsu_ex4_single_i ? {32'hffffffff, vfdsu_ex4_result_sign_i, 8'h00, ex4_single_denorm_frac[51:29]} : (vfdsu_ex4_half_i ? {48'hffffffffffff, vfdsu_ex4_result_sign_i, 5'h00, ex4_half_denorm_frac[51:42]} : {48'hffffffffffff, vfdsu_ex4_result_sign_i, 8'h00, ex4_bfloat_denorm_frac[51:45]})));
	assign ex4_half_lfn[63:0] = {48'hffffffffffff, vfdsu_ex4_result_sign_i, 5'h1e, {10 {1'b1}}};
	assign ex4_half_rst_qnan[63:0] = {48'hffffffffffff, vfdsu_ex4_qnan_sign_i, 6'h3f, vfdsu_ex4_qnan_f_i[8:0]};
	assign ex4_half_rst_inf[63:0] = {48'hffffffffffff, vfdsu_ex4_result_sign_i, 15'h7c00};
	assign ex4_half_rst_norm[63:0] = {48'hffffffffffff, vfdsu_ex4_result_sign_i, ex4_expnt_rst[4:0], ex4_frac_52[51:42]};
	assign ex4_half_rst0[63:0] = {48'hffffffffffff, vfdsu_ex4_result_sign_i, 15'h0000};
	assign ex4_bfloat_lfn[63:0] = {48'hffffffffffff, vfdsu_ex4_result_sign_i, 8'hfe, {7 {1'b1}}};
	assign ex4_bfloat_rst_qnan[63:0] = {48'hffffffffffff, vfdsu_ex4_qnan_sign_i, 9'h1ff, vfdsu_ex4_qnan_f_i[5:0]};
	assign ex4_bfloat_rst_inf[63:0] = {48'hffffffffffff, vfdsu_ex4_result_sign_i, 15'h7f80};
	assign ex4_bfloat_rst_norm[63:0] = {48'hffffffffffff, vfdsu_ex4_result_sign_i, ex4_expnt_rst[7:0], ex4_frac_52[51:45]};
	assign ex4_bfloat_rst0[63:0] = {48'hffffffffffff, vfdsu_ex4_result_sign_i, 15'h0000};
	assign ex4_rst_nor = vfdsu_ex4_result_nor_i;
	assign ex4_of_plus = (vfdsu_ex4_potnt_of_i && |ex4_frac[54:53]) && ex4_rst_nor;
	assign ex4_uf_plus = (vfdsu_ex4_potnt_uf_i && ~|ex4_frac[54:53]) && ex4_rst_nor;
	assign ex4_result_lfn = (ex4_of_plus && vfdsu_ex4_of_rst_lfn_i) || vfdsu_ex4_result_lfn_i;
	assign ex4_result_inf = (ex4_of_plus && !vfdsu_ex4_of_rst_lfn_i) || vfdsu_ex4_result_inf_i;
	assign ex4_doub_lfn[63:0] = {vfdsu_ex4_result_sign_i, 11'h7fe, {52 {1'b1}}};
	assign ex4_sing_lfn[63:0] = {32'hffffffff, vfdsu_ex4_result_sign_i, 8'hfe, {23 {1'b1}}};
	assign ex4_doub_rst0[63:0] = {vfdsu_ex4_result_sign_i, 63'b000000000000000000000000000000000000000000000000000000000000000};
	assign ex4_sing_rst0[63:0] = {32'hffffffff, vfdsu_ex4_result_sign_i, 31'b0000000000000000000000000000000};
	assign ex4_doub_rst_qnan[63:0] = {vfdsu_ex4_qnan_sign_i, 12'hfff, vfdsu_ex4_qnan_f_i[50:0]};
	assign ex4_sing_rst_qnan[63:0] = {32'hffffffff, vfdsu_ex4_qnan_sign_i, 9'h1ff, vfdsu_ex4_qnan_f_i[21:0]};
	assign ex4_doub_rst_inf[63:0] = {vfdsu_ex4_result_sign_i, 63'h7ff0000000000000};
	assign ex4_sing_rst_inf[63:0] = {32'hffffffff, vfdsu_ex4_result_sign_i, 31'h7f800000};
	always @(ex4_frac[54:0])
		casez (ex4_frac[54:53])
			2'b00: ex4_frac_52[51:0] = ex4_frac[51:0];
			2'b01: ex4_frac_52[51:0] = ex4_frac[52:1];
			2'b1z: ex4_frac_52[51:0] = ex4_frac[53:2];
			default: ex4_frac_52[51:0] = 52'b0000000000000000000000000000000000000000000000000000;
		endcase
	assign ex4_doub_rst_norm[63:0] = {vfdsu_ex4_result_sign_i, ex4_expnt_rst[10:0], ex4_frac_52[51:0]};
	assign ex4_sing_rst_norm[63:0] = {32'hffffffff, vfdsu_ex4_result_sign_i, ex4_expnt_rst[7:0], ex4_frac_52[51:29]};
	assign ex4_rst_lfn[63:0] = (vfdsu_ex4_double_i ? ex4_doub_lfn[63:0] : (vfdsu_ex4_single_i ? ex4_sing_lfn[63:0] : (vfdsu_ex4_half_i ? ex4_half_lfn[63:0] : ex4_bfloat_lfn[63:0])));
	assign ex4_rst0[63:0] = (vfdsu_ex4_double_i ? ex4_doub_rst0[63:0] : (vfdsu_ex4_single_i ? ex4_sing_rst0[63:0] : (vfdsu_ex4_half_i ? ex4_half_rst0[63:0] : ex4_bfloat_rst0[63:0])));
	assign ex4_rst_qnan[63:0] = (vfdsu_ex4_double_i ? ex4_doub_rst_qnan[63:0] : (vfdsu_ex4_single_i ? ex4_sing_rst_qnan[63:0] : (vfdsu_ex4_half_i ? ex4_half_rst_qnan[63:0] : ex4_bfloat_rst_qnan[63:0])));
	assign ex4_rst_norm[63:0] = (vfdsu_ex4_double_i ? ex4_doub_rst_norm[63:0] : (vfdsu_ex4_single_i ? ex4_sing_rst_norm[63:0] : (vfdsu_ex4_half_i ? ex4_half_rst_norm[63:0] : ex4_bfloat_rst_norm[63:0])));
	assign ex4_rst_inf[63:0] = (vfdsu_ex4_double_i ? ex4_doub_rst_inf[63:0] : (vfdsu_ex4_single_i ? ex4_sing_rst_inf[63:0] : (vfdsu_ex4_half_i ? ex4_half_rst_inf[63:0] : ex4_bfloat_rst_inf[63:0])));
	assign ex4_cor_uf = ((vfdsu_ex4_uf_i || ex4_denorm_potnt_norm) || ex4_uf_plus) && vfdsu_ex4_nx_i;
	assign ex4_cor_nx = (vfdsu_ex4_nx_i || vfdsu_ex4_of_i) || ex4_of_plus;
	assign ex4_out_expt_o[4:0] = {vfdsu_ex4_nv_i, vfdsu_ex4_dz_i, vfdsu_ex4_of_i | ex4_of_plus, ex4_cor_uf, ex4_cor_nx};
	assign ex4_final_rst_norm = (((!vfdsu_ex4_result_qnan_i && !ex4_result_inf) && !ex4_result_lfn) && !vfdsu_ex4_result_zero_i) && !ex4_rslt_denorm;
	always @(ex4_rst_norm[63:0] or ex4_result_lfn or vfdsu_ex4_result_qnan_i or ex4_rst_qnan[63:0] or ex4_rst0[63:0] or ex4_rslt_denorm or ex4_denorm_result[63:0] or ex4_result_inf or ex4_final_rst_norm or ex4_rst_lfn[63:0] or vfdsu_ex4_result_zero_i or ex4_rst_inf[63:0])
		case ({ex4_rslt_denorm, vfdsu_ex4_result_qnan_i, ex4_result_inf, ex4_result_lfn, vfdsu_ex4_result_zero_i, ex4_final_rst_norm})
			6'b100000: ex4_out_result_o[63:0] = ex4_denorm_result[63:0];
			6'b010000: ex4_out_result_o[63:0] = ex4_rst_qnan[63:0];
			6'b001000: ex4_out_result_o[63:0] = ex4_rst_inf[63:0];
			6'b000100: ex4_out_result_o[63:0] = ex4_rst_lfn[63:0];
			6'b000010: ex4_out_result_o[63:0] = ex4_rst0[63:0];
			6'b000001: ex4_out_result_o[63:0] = ex4_rst_norm[63:0];
			default: ex4_out_result_o[63:0] = 64'b0000000000000000000000000000000000000000000000000000000000000000;
		endcase
endmodule
