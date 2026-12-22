// 原始实现  hdl/verilog/rvv/design/rvv_backend_falu_unit.sv
// 直接子实例  15 个，按下方实例名查找
// CoralNPU M4 | rvv_backend_falu_unit | SV → Verilog
module rvv_backend_falu_unit (
	clk_i,
	rst_n_i,
	falu_uop_vld_i,
	falu_uop_i,
	falu_type_i,
	falu_uop_addmul_rdy_o,
	falu_uop_cmp_rdy_o,
	falu_uop_cvt_rdy_o,
	falu_uop_tbl_rdy_o,
	trap_flush_rvv_i,
	falu_result_vld_o,
	falu_result_o,
	falu_result_rdy_i
);
	reg _sv2v_0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire falu_uop_vld_i;  // 输入 falu uop vld
	input wire [533:0] falu_uop_i;  // 输入 falu uop
	input wire [3:0] falu_type_i;  // 输入 falu type
	output wire falu_uop_addmul_rdy_o;  // 输出 falu uop rdy
	output wire falu_uop_cmp_rdy_o;  // 输出 falu uop cmp rdy
	output wire falu_uop_cvt_rdy_o;  // 输出 falu uop cvt rdy
	output wire falu_uop_tbl_rdy_o;  // 输出 falu uop tbl rdy
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	output wire falu_result_vld_o;  // 输出 falu vld
	output reg [260:0] falu_result_o;  // 输出 falu
	input wire falu_result_rdy_i;  // 输入 falu rdy
	wire addmul_vld;
	wire allcmp_vld;
	wire cvt_vld;
	wire tbl_vld;
	reg [127:0] src1;
	reg [127:0] src2;
	reg [127:0] src3;
	reg [383:0] op_i;
	reg [2:0] vd_eew;
	reg [2:0] rnd_mod_i;
	localparam [31:0] fpnew_pkg_OP_BITS = 4;
	reg [3:0] op_type;
	reg op_mod;
	localparam [31:0] fpnew_pkg_NUM_FP_FORMATS = 5;
	localparam [31:0] fpnew_pkg_FP_FORMAT_BITS = 3;
	reg [2:0] src_fmt;
	reg [2:0] src2_fmt;
	reg [2:0] dst_fmt;
	localparam [31:0] fpnew_pkg_NUM_INT_FORMATS = 4;
	localparam [31:0] fpnew_pkg_INT_FORMAT_BITS = 2;
	reg [1:0] int_fmt;
	wire [35:0] tag_fma;
	wire [40:0] tag_fcmp;
	wire [39:0] tag_fcvt;
	wire [35:0] tag_ftbl;
	wire [3:0] result_vld;
	wire [3:0] arb_rdy;
	reg [59:0] addmul_NaNboxing;
	wire addmul_result_vld;
	wire [127:0] addmul_result;
	wire [19:0] addmul_status_o;
	wire [35:0] addmul_tag_o;
	wire addmul_result_rdy;
	wire cvt_result_vld;
	wire [127:0] cvt_result;
	wire [19:0] cvt_status_o;
	wire [39:0] cvt_tag_o;
	wire cvt_result_rdy;
	wire tbl_result_vld;
	wire [127:0] tbl_result;
	wire [19:0] tbl_status_o;
	wire [35:0] tbl_tag_o;
	wire tbl_result_rdy;
	wire allcmp_result_vld_tmp;
	reg allcmp_result_vld;
	wire is_class_o;
	wire [127:0] allcmp_unit_res;
	wire [39:0] class_result;
	reg [127:0] allcmp_result;
	wire [19:0] allcmp_status_o;
	wire [40:0] allcmp_tag_o;
	reg allcmp_result_rdy_tmp;
	wire allcmp_result_rdy;
	wire [9:0] info_vld;
	wire [4:0] info_rdy;
	wire [879:0] cmp_info;
	wire [127:0] v0;
	wire [127:0] vstart_elements_tmp;
	wire [127:0] vstart_elements;
	wire [127:0] tail_elements_tmp;
	wire [127:0] tail_elements;
	wire [6:0] cmp_en;
	reg [31:0] cmp;
	wire [27:0] cmp_d1;
	wire [127:0] cmp_res_tmp;
	reg [127:0] cmp_res;
	reg [159:0] cmp_status;
	wire [139:0] cmp_status_d1;
	wire [639:0] cmp_fexp_tmp;
	reg [639:0] cmp_fexp_per1;
	reg [79:0] cmp_fexp;
	reg [79:0] allcmp_fexp;
	genvar _gv_i_57;
	assign addmul_vld = falu_uop_vld_i & falu_type_i[0];
	assign allcmp_vld = falu_uop_vld_i & falu_type_i[1];
	assign cvt_vld = falu_uop_vld_i & falu_type_i[2];
	assign tbl_vld = falu_uop_vld_i & falu_type_i[3];
	localparam VFNCVTBF16 = 5'b11101;
	localparam VFNCVTRTZXF = 5'b10111;
	localparam VFNCVTRTZXUF = 5'b10110;
	localparam VFNCVTXF = 5'b10001;
	localparam VFNCVTXUF = 5'b10000;
	localparam VFUNARY0 = 6'b010010;
	always @(*) begin
		if (_sv2v_0)
			;
		vd_eew = 3'd4;
		if (falu_uop_i[497-:6] == VFUNARY0)
			case (falu_uop_i[431-:5])
				VFNCVTBF16, VFNCVTXUF, VFNCVTXF, VFNCVTRTZXUF, VFNCVTRTZXF: vd_eew = 3'd3;
			endcase
	end
	localparam OPFVF = 3'b101;
	localparam OPFVV = 3'b001;
	localparam VFWCVTBF16 = 5'b01101;
	localparam VFWCVTFX = 5'b01011;
	localparam VFWCVTFXU = 5'b01010;
	localparam VFWMACCBF16 = 6'b111011;
	always @(*) begin
		if (_sv2v_0)
			;
		src1 = falu_uop_i[426-:128];
		src2 = falu_uop_i[297-:128];
		src3 = falu_uop_i[165-:128];
		addmul_NaNboxing = 1'sb1;
		case (falu_uop_i[491-:3])
			OPFVF: begin
				src1 = {4 {falu_uop_i[36-:32]}};
				if (falu_uop_i[497-:6] == VFWMACCBF16) begin : sv2v_autoblock_1
					reg signed [31:0] i;
					for (i = 0; i < 4; i = i + 1)
						begin
							addmul_NaNboxing[((i * 5) + 4) * 3] = {4 {&src1[31:16]}};
							if (falu_uop_i[0])
								src2[i * 32+:32] = {16'b1111111111111111, falu_uop_i[234 + (i * 16)+:16]};
							else
								src2[i * 32+:32] = {16'b1111111111111111, falu_uop_i[170 + (i * 16)+:16]};
						end
				end
			end
			OPFVV:
				case (falu_uop_i[497-:6])
					VFUNARY0:
						case (falu_uop_i[431-:5])
							VFWCVTBF16, VFWCVTFXU, VFWCVTFX: begin : sv2v_autoblock_2
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									if (falu_uop_i[0])
										src2[i * 32+:32] = {16'b1111111111111111, falu_uop_i[234 + (i * 16)+:16]};
									else
										src2[i * 32+:32] = {16'b1111111111111111, falu_uop_i[170 + (i * 16)+:16]};
							end
						endcase
					VFWMACCBF16: begin : sv2v_autoblock_3
						reg signed [31:0] i;
						for (i = 0; i < 4; i = i + 1)
							if (falu_uop_i[0]) begin
								src1[i * 32+:32] = {16'b1111111111111111, falu_uop_i[363 + (i * 16)+:16]};
								src2[i * 32+:32] = {16'b1111111111111111, falu_uop_i[234 + (i * 16)+:16]};
							end
							else begin
								src1[i * 32+:32] = {16'b1111111111111111, falu_uop_i[299 + (i * 16)+:16]};
								src2[i * 32+:32] = {16'b1111111111111111, falu_uop_i[170 + (i * 16)+:16]};
							end
					end
				endcase
		endcase
	end
	localparam VFADD = 6'b000000;
	localparam VFCVT_FXUV = 5'b00010;
	localparam VFCVT_FXV = 5'b00011;
	localparam VFCVT_RTZXFV = 5'b00111;
	localparam VFCVT_RTZXUFV = 5'b00110;
	localparam VFCVT_XFV = 5'b00001;
	localparam VFCVT_XUFV = 5'b00000;
	localparam VFMACC = 6'b101100;
	localparam VFMADD = 6'b101000;
	localparam VFMAX = 6'b000110;
	localparam VFMIN = 6'b000100;
	localparam VFMSAC = 6'b101110;
	localparam VFMSUB = 6'b101010;
	localparam VFMUL = 6'b100100;
	localparam VFNMACC = 6'b101101;
	localparam VFNMADD = 6'b101001;
	localparam VFNMSAC = 6'b101111;
	localparam VFNMSUB = 6'b101011;
	localparam VFRSUB = 6'b100111;
	localparam VFSGNJ = 6'b001000;
	localparam VFSGNJN = 6'b001001;
	localparam VFSGNJX = 6'b001010;
	localparam VFSUB = 6'b000010;
	localparam VFUNARY1 = 6'b010011;
	localparam VMFEQ = 6'b011000;
	localparam VMFGE = 6'b011111;
	localparam VMFGT = 6'b011101;
	localparam VMFLE = 6'b011001;
	localparam VMFLT = 6'b011011;
	localparam VMFNE = 6'b011100;
	function automatic [3:0] sv2v_cast_4CD2E;
		input reg [3:0] inp;  // 输入 inp
		sv2v_cast_4CD2E = inp;
	endfunction
	function automatic [2:0] sv2v_cast_5D882;
		input reg [2:0] inp;  // 输入 inp
		sv2v_cast_5D882 = inp;
	endfunction
	function automatic [1:0] sv2v_cast_CDB06;
		input reg [1:0] inp;  // 输入 inp
		sv2v_cast_CDB06 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_4
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				op_i[32 * (i * 3)+:96] = {src3[i * 32+:32], src2[i * 32+:32], src1[i * 32+:32]};
		end
		rnd_mod_i = falu_uop_i[467-:3];
		op_type = sv2v_cast_4CD2E(0);
		op_mod = 1'b0;
		src_fmt = sv2v_cast_5D882('d0);
		src2_fmt = sv2v_cast_5D882('d0);
		dst_fmt = sv2v_cast_5D882('d0);
		int_fmt = sv2v_cast_CDB06(2);
		case (1'b1)
			addmul_vld:
				case (falu_uop_i[497-:6])
					VFADD: begin
						op_type = sv2v_cast_4CD2E(2);
						begin : sv2v_autoblock_5
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								op_i[32 * (i * 3)+:96] = {src1[i * 32+:32], src2[i * 32+:32], 32'b00000000000000000000000000000000};
						end
					end
					VFSUB: begin
						op_type = sv2v_cast_4CD2E(2);
						op_mod = 1'b1;
						begin : sv2v_autoblock_6
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								op_i[32 * (i * 3)+:96] = {src1[i * 32+:32], src2[i * 32+:32], 32'b00000000000000000000000000000000};
						end
					end
					VFRSUB: begin
						op_type = sv2v_cast_4CD2E(2);
						op_mod = 1'b1;
						begin : sv2v_autoblock_7
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								op_i[32 * (i * 3)+:96] = {src2[i * 32+:32], src1[i * 32+:32], 32'b00000000000000000000000000000000};
						end
					end
					VFMUL: op_type = sv2v_cast_4CD2E(3);
					VFMACC: op_type = sv2v_cast_4CD2E(0);
					VFNMACC: begin
						op_type = sv2v_cast_4CD2E(1);
						op_mod = 1'b1;
					end
					VFMSAC: begin
						op_type = sv2v_cast_4CD2E(0);
						op_mod = 1'b1;
					end
					VFNMSAC: op_type = sv2v_cast_4CD2E(1);
					VFMADD: begin
						op_type = sv2v_cast_4CD2E(0);
						begin : sv2v_autoblock_8
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								op_i[32 * (i * 3)+:96] = {src2[i * 32+:32], src3[i * 32+:32], src1[i * 32+:32]};
						end
					end
					VFNMADD: begin
						op_type = sv2v_cast_4CD2E(1);
						op_mod = 1'b1;
						begin : sv2v_autoblock_9
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								op_i[32 * (i * 3)+:96] = {src2[i * 32+:32], src3[i * 32+:32], src1[i * 32+:32]};
						end
					end
					VFMSUB: begin
						op_type = sv2v_cast_4CD2E(0);
						op_mod = 1'b1;
						begin : sv2v_autoblock_10
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								op_i[32 * (i * 3)+:96] = {src2[i * 32+:32], src3[i * 32+:32], src1[i * 32+:32]};
						end
					end
					VFNMSUB: begin
						op_type = sv2v_cast_4CD2E(1);
						begin : sv2v_autoblock_11
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								op_i[32 * (i * 3)+:96] = {src2[i * 32+:32], src3[i * 32+:32], src1[i * 32+:32]};
						end
					end
					VFWMACCBF16: begin
						op_type = sv2v_cast_4CD2E(0);
						src_fmt = sv2v_cast_5D882('d4);
						src2_fmt = sv2v_cast_5D882('d0);
						dst_fmt = sv2v_cast_5D882('d0);
					end
				endcase
			allcmp_vld:
				case (falu_uop_i[497-:6])
					VMFEQ: begin
						op_type = sv2v_cast_4CD2E(8);
						rnd_mod_i = 3'b010;
					end
					VMFNE: begin
						op_type = sv2v_cast_4CD2E(8);
						rnd_mod_i = 3'b010;
						op_mod = 1'b1;
					end
					VMFLT: begin
						op_type = sv2v_cast_4CD2E(8);
						rnd_mod_i = 3'b000;
						op_mod = 1'b1;
					end
					VMFLE: begin
						op_type = sv2v_cast_4CD2E(8);
						rnd_mod_i = 3'b001;
						op_mod = 1'b1;
					end
					VMFGT: begin
						op_type = sv2v_cast_4CD2E(8);
						rnd_mod_i = 3'b001;
					end
					VMFGE: begin
						op_type = sv2v_cast_4CD2E(8);
						rnd_mod_i = 3'b000;
					end
					VFSGNJ: begin
						op_type = sv2v_cast_4CD2E(6);
						rnd_mod_i = 3'b000;
						begin : sv2v_autoblock_12
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								op_i[32 * (i * 3)+:96] = {src3[i * 32+:32], src1[i * 32+:32], src2[i * 32+:32]};
						end
					end
					VFSGNJN: begin
						op_type = sv2v_cast_4CD2E(6);
						rnd_mod_i = 3'b001;
						begin : sv2v_autoblock_13
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								op_i[32 * (i * 3)+:96] = {src3[i * 32+:32], src1[i * 32+:32], src2[i * 32+:32]};
						end
					end
					VFSGNJX: begin
						op_type = sv2v_cast_4CD2E(6);
						rnd_mod_i = 3'b010;
						begin : sv2v_autoblock_14
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								op_i[32 * (i * 3)+:96] = {src3[i * 32+:32], src1[i * 32+:32], src2[i * 32+:32]};
						end
					end
					VFMIN: begin
						op_type = sv2v_cast_4CD2E(7);
						rnd_mod_i = 3'b000;
					end
					VFMAX: begin
						op_type = sv2v_cast_4CD2E(7);
						rnd_mod_i = 3'b001;
					end
					VFUNARY1: begin
						op_type = sv2v_cast_4CD2E(9);
						begin : sv2v_autoblock_15
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								op_i[32 * (i * 3)+:96] = {64'b0000000000000000000000000000000000000000000000000000000000000000, src2[i * 32+:32]};
						end
					end
				endcase
			cvt_vld:
				case (falu_uop_i[431-:5])
					VFCVT_XUFV: begin
						op_type = sv2v_cast_4CD2E(11);
						op_mod = 1'b1;
					end
					VFCVT_XFV: op_type = sv2v_cast_4CD2E(11);
					VFCVT_FXUV: begin
						op_type = sv2v_cast_4CD2E(12);
						op_mod = 1'b1;
					end
					VFCVT_FXV: op_type = sv2v_cast_4CD2E(12);
					VFCVT_RTZXUFV: begin
						op_type = sv2v_cast_4CD2E(11);
						rnd_mod_i = 3'b001;
						op_mod = 1'b1;
					end
					VFCVT_RTZXFV: begin
						op_type = sv2v_cast_4CD2E(11);
						rnd_mod_i = 3'b001;
					end
					VFWCVTFXU: begin
						op_type = sv2v_cast_4CD2E(12);
						op_mod = 1'b1;
						int_fmt = sv2v_cast_CDB06(1);
					end
					VFWCVTFX: begin
						op_type = sv2v_cast_4CD2E(12);
						int_fmt = sv2v_cast_CDB06(1);
					end
					VFNCVTXUF: begin
						op_type = sv2v_cast_4CD2E(11);
						op_mod = 1'b1;
						int_fmt = sv2v_cast_CDB06(1);
					end
					VFNCVTXF: begin
						op_type = sv2v_cast_4CD2E(11);
						int_fmt = sv2v_cast_CDB06(1);
					end
					VFNCVTRTZXUF: begin
						op_type = sv2v_cast_4CD2E(11);
						op_mod = 1'b1;
						int_fmt = sv2v_cast_CDB06(1);
						rnd_mod_i = 3'b001;
					end
					VFNCVTRTZXF: begin
						op_type = sv2v_cast_4CD2E(11);
						int_fmt = sv2v_cast_CDB06(1);
						rnd_mod_i = 3'b001;
					end
					VFNCVTBF16: begin
						op_type = sv2v_cast_4CD2E(10);
						src2_fmt = sv2v_cast_5D882('d0);
						dst_fmt = sv2v_cast_5D882('d4);
					end
					VFWCVTBF16: begin
						op_type = sv2v_cast_4CD2E(10);
						src2_fmt = sv2v_cast_5D882('d4);
						dst_fmt = sv2v_cast_5D882('d0);
					end
				endcase
		endcase
	end
	assign tag_fma[35-:32] = falu_uop_i[533-:32];
	assign tag_fcmp[40-:32] = falu_uop_i[533-:32];
	assign tag_fcvt[39-:32] = falu_uop_i[533-:32];
	assign tag_ftbl[35-:32] = falu_uop_i[533-:32];
	assign tag_fma[3-:4] = falu_uop_i[501-:4];
	assign tag_fcmp[8-:4] = falu_uop_i[501-:4];
	assign tag_fcmp[4] = falu_uop_i[488-:5] == 5'd12;
	assign tag_fcmp[3-:3] = falu_uop_i[2-:3];
	assign tag_fcmp[0] = falu_uop_i[3];
	assign tag_fcvt[7-:4] = falu_uop_i[501-:4];
	assign tag_fcvt[3-:3] = vd_eew;
	assign tag_fcvt[0] = falu_uop_i[0];
	assign tag_ftbl[3-:4] = falu_uop_i[501-:4];
	localparam [0:0] sv2v_uu_addmul_ext_mask_i_0 = 1'sb0;
	localparam [0:0] sv2v_uu_addmul_ext_aux_i_0 = 1'sb0;
	localparam [31:0] sv2v_uu_addmul_NumPipeRegs = 4;
	localparam [31:0] sv2v_uu_addmul_ExtRegEnaWidth = sv2v_uu_addmul_NumPipeRegs;
	localparam [3:0] sv2v_uu_addmul_ext_reg_ena_i_0 = 1'sb0;
	fpnew_fma_multi_D4613 #(
		.FpFmtConfig(5'b10001),
		.NumPipeRegs(4),
		.PipeConfig(2'd3)
	) addmul(
		.clk_i(clk_i),
		.rst_ni_i(rst_n_i),
		.operands_i(op_i[0+:96]),
		.is_boxed_i(addmul_NaNboxing[0+:15]),
		.rnd_mode_i(rnd_mod_i),
		.op_i(op_type),
		.op_mod_i(op_mod),
		.src_fmt_i(src_fmt),
		.src2_fmt_i(src2_fmt),
		.dst_fmt_i(dst_fmt),
		.tag_i(tag_fma),
		.mask_i(sv2v_uu_addmul_ext_mask_i_0),
		.aux_i(sv2v_uu_addmul_ext_aux_i_0),
		.in_valid_i(addmul_vld),
		.in_ready_o(falu_uop_addmul_rdy_o),
		.flush_i(trap_flush_rvv_i),
		.result_o(addmul_result[0+:32]),
		.status_o(addmul_status_o[0+:5]),
		.extension_bit_o(),
		.tag_o(addmul_tag_o),
		.mask_o(),
		.aux_o(),
		.out_valid_o(addmul_result_vld),
		.out_ready_i(addmul_result_rdy),
		.busy_o(),
		.reg_ena_i(sv2v_uu_addmul_ext_reg_ena_i_0),
		.early_out_valid_o()
	);
	localparam [1:0] sv2v_uu_allcmp_ext_is_boxed_i_1 = 1'sb1;
	localparam [0:0] sv2v_uu_allcmp_ext_mask_i_0 = 1'sb0;
	localparam [0:0] sv2v_uu_allcmp_ext_aux_i_0 = 1'sb0;
	localparam [31:0] sv2v_uu_allcmp_NumPipeRegs = 4;
	localparam [31:0] sv2v_uu_allcmp_ExtRegEnaWidth = sv2v_uu_allcmp_NumPipeRegs;
	localparam [3:0] sv2v_uu_allcmp_ext_reg_ena_i_0 = 1'sb0;
	fpnew_noncomp_4486B #(
		.FpFormat(sv2v_cast_5D882('d0)),
		.NumPipeRegs(4),
		.PipeConfig(2'd3)
	) allcmp(
		.clk_i(clk_i),
		.rst_ni_i(rst_n_i),
		.operands_i({op_i[32+:32], op_i[0+:32]}),
		.is_boxed_i(sv2v_uu_allcmp_ext_is_boxed_i_1),
		.rnd_mode_i(rnd_mod_i),
		.op_i(op_type),
		.op_mod_i(op_mod),
		.tag_i(tag_fcmp),
		.mask_i(sv2v_uu_allcmp_ext_mask_i_0),
		.aux_i(sv2v_uu_allcmp_ext_aux_i_0),
		.in_valid_i(allcmp_vld),
		.in_ready_o(falu_uop_cmp_rdy_o),
		.flush_i(trap_flush_rvv_i),
		.result_o(allcmp_unit_res[0+:32]),
		.status_o(allcmp_status_o[0+:5]),
		.extension_bit_o(),
		.class_mask_o(class_result[0+:10]),
		.is_class_o(is_class_o),
		.tag_o(allcmp_tag_o),
		.mask_o(),
		.aux_o(),
		.out_valid_o(allcmp_result_vld_tmp),
		.out_ready_i(allcmp_result_rdy_tmp),
		.busy_o(),
		.reg_ena_i(sv2v_uu_allcmp_ext_reg_ena_i_0),
		.early_out_valid_o()
	);
	localparam [31:0] sv2v_uu_cvt_fpnew_pkg_NUM_FP_FORMATS = 5;
	localparam [31:0] sv2v_uu_cvt_NUM_FORMATS = sv2v_uu_cvt_fpnew_pkg_NUM_FP_FORMATS;
	localparam [4:0] sv2v_uu_cvt_ext_is_boxed_i_1 = 1'sb1;
	localparam [0:0] sv2v_uu_cvt_ext_mask_i_0 = 1'sb0;
	localparam [0:0] sv2v_uu_cvt_ext_aux_i_0 = 1'sb0;
	localparam [31:0] sv2v_uu_cvt_NumPipeRegs = 4;
	localparam [31:0] sv2v_uu_cvt_ExtRegEnaWidth = sv2v_uu_cvt_NumPipeRegs;
	localparam [3:0] sv2v_uu_cvt_ext_reg_ena_i_0 = 1'sb0;
	fpnew_cast_multi_EAE5A #(
		.FpFmtConfig(5'b10001),
		.IntFmtConfig(4'b1110),
		.NumPipeRegs(4),
		.PipeConfig(2'd3)
	) cvt(
		.clk_i(clk_i),
		.rst_ni_i(rst_n_i),
		.operands_i(src2[0+:32]),
		.is_boxed_i(sv2v_uu_cvt_ext_is_boxed_i_1),
		.rnd_mode_i(rnd_mod_i),
		.op_i(op_type),
		.op_mod_i(op_mod),
		.src_fmt_i(src2_fmt),
		.dst_fmt_i(dst_fmt),
		.int_fmt_i(int_fmt),
		.tag_i(tag_fcvt),
		.mask_i(sv2v_uu_cvt_ext_mask_i_0),
		.aux_i(sv2v_uu_cvt_ext_aux_i_0),
		.in_valid_i(cvt_vld),
		.in_ready_o(falu_uop_cvt_rdy_o),
		.flush_i(trap_flush_rvv_i),
		.result_o(cvt_result[0+:32]),
		.status_o(cvt_status_o[0+:5]),
		.extension_bit_o(),
		.tag_o(cvt_tag_o),
		.mask_o(),
		.aux_o(),
		.out_valid_o(cvt_result_vld),
		.out_ready_i(cvt_result_rdy),
		.busy_o(),
		.reg_ena_i(sv2v_uu_cvt_ext_reg_ena_i_0),
		.early_out_valid_o()
	);
	rvv_backend_sqrt7_rec7_70A14 tbl(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.operand_i(src2[0+:32]),
		.vs1_i(falu_uop_i[431-:5]),
		.rnd_mode_i(falu_uop_i[467-:3]),
		.tag_i(tag_ftbl),
		.in_valid_i(tbl_vld),
		.in_ready_o(falu_uop_tbl_rdy_o),
		.flush_i(trap_flush_rvv_i),
		.result_o(tbl_result[0+:32]),
		.tbl_status_o(tbl_status_o[0+:5]),
		.tag_o(tbl_tag_o),
		.out_valid_o(tbl_result_vld),
		.out_ready_i(tbl_result_rdy)
	);
	generate
		for (_gv_i_57 = 1; _gv_i_57 < 4; _gv_i_57 = _gv_i_57 + 1) begin : sub_unit
			localparam i = _gv_i_57;
			localparam [0:0] sv2v_uu_addmul_ext_tag_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_addmul_ext_mask_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_addmul_ext_aux_i_0 = 1'sb0;
			localparam [31:0] sv2v_uu_addmul_NumPipeRegs = 4;
			localparam [31:0] sv2v_uu_addmul_ExtRegEnaWidth = sv2v_uu_addmul_NumPipeRegs;
			localparam [3:0] sv2v_uu_addmul_ext_reg_ena_i_0 = 1'sb0;
			fpnew_fma_multi #(
				.FpFmtConfig(5'b10001),
				.NumPipeRegs(4),
				.PipeConfig(2'd3)
			) addmul(
				.clk_i(clk_i),
				.rst_ni_i(rst_n_i),
				.operands_i(op_i[32 * (i * 3)+:96]),
				.is_boxed_i(addmul_NaNboxing[3 * (i * 5)+:15]),
				.rnd_mode_i(rnd_mod_i),
				.op_i(op_type),
				.op_mod_i(op_mod),
				.src_fmt_i(src_fmt),
				.src2_fmt_i(src2_fmt),
				.dst_fmt_i(dst_fmt),
				.tag_i(sv2v_uu_addmul_ext_tag_i_0),
				.mask_i(sv2v_uu_addmul_ext_mask_i_0),
				.aux_i(sv2v_uu_addmul_ext_aux_i_0),
				.in_valid_i(addmul_vld),
				.in_ready_o(),
				.flush_i(trap_flush_rvv_i),
				.result_o(addmul_result[i * 32+:32]),
				.status_o(addmul_status_o[i * 5+:5]),
				.extension_bit_o(),
				.tag_o(),
				.mask_o(),
				.aux_o(),
				.out_valid_o(),
				.out_ready_i(addmul_result_rdy),
				.busy_o(),
				.reg_ena_i(sv2v_uu_addmul_ext_reg_ena_i_0),
				.early_out_valid_o()
			);
			localparam [1:0] sv2v_uu_allcmp_ext_is_boxed_i_1 = 1'sb1;
			localparam [0:0] sv2v_uu_allcmp_ext_tag_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_allcmp_ext_mask_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_allcmp_ext_aux_i_0 = 1'sb0;
			localparam [31:0] sv2v_uu_allcmp_NumPipeRegs = 4;
			localparam [31:0] sv2v_uu_allcmp_ExtRegEnaWidth = sv2v_uu_allcmp_NumPipeRegs;
			localparam [3:0] sv2v_uu_allcmp_ext_reg_ena_i_0 = 1'sb0;
			fpnew_noncomp #(
				.FpFormat(sv2v_cast_5D882('d0)),
				.NumPipeRegs(4),
				.PipeConfig(2'd3)
			) allcmp(
				.clk_i(clk_i),
				.rst_ni_i(rst_n_i),
				.operands_i({op_i[((i * 3) + 1) * 32+:32], op_i[(i * 3) * 32+:32]}),
				.is_boxed_i(sv2v_uu_allcmp_ext_is_boxed_i_1),
				.rnd_mode_i(rnd_mod_i),
				.op_i(op_type),
				.op_mod_i(op_mod),
				.tag_i(sv2v_uu_allcmp_ext_tag_i_0),
				.mask_i(sv2v_uu_allcmp_ext_mask_i_0),
				.aux_i(sv2v_uu_allcmp_ext_aux_i_0),
				.in_valid_i(allcmp_vld),
				.in_ready_o(),
				.flush_i(trap_flush_rvv_i),
				.result_o(allcmp_unit_res[i * 32+:32]),
				.status_o(allcmp_status_o[i * 5+:5]),
				.extension_bit_o(),
				.class_mask_o(class_result[i * 10+:10]),
				.is_class_o(),
				.tag_o(),
				.mask_o(),
				.aux_o(),
				.out_valid_o(),
				.out_ready_i(allcmp_result_rdy_tmp),
				.busy_o(),
				.reg_ena_i(sv2v_uu_allcmp_ext_reg_ena_i_0),
				.early_out_valid_o()
			);
			localparam [31:0] sv2v_uu_cvt_fpnew_pkg_NUM_FP_FORMATS = 5;
			localparam [31:0] sv2v_uu_cvt_NUM_FORMATS = sv2v_uu_cvt_fpnew_pkg_NUM_FP_FORMATS;
			localparam [4:0] sv2v_uu_cvt_ext_is_boxed_i_1 = 1'sb1;
			localparam [39:0] sv2v_uu_cvt_ext_tag_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_cvt_ext_mask_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_cvt_ext_aux_i_0 = 1'sb0;
			localparam [31:0] sv2v_uu_cvt_NumPipeRegs = 4;
			localparam [31:0] sv2v_uu_cvt_ExtRegEnaWidth = sv2v_uu_cvt_NumPipeRegs;
			localparam [3:0] sv2v_uu_cvt_ext_reg_ena_i_0 = 1'sb0;
			fpnew_cast_multi_EAE5A #(
				.FpFmtConfig(5'b10001),
				.IntFmtConfig(4'b1110),
				.NumPipeRegs(4),
				.PipeConfig(2'd3)
			) cvt(
				.clk_i(clk_i),
				.rst_ni_i(rst_n_i),
				.operands_i(src2[i * 32+:32]),
				.is_boxed_i(sv2v_uu_cvt_ext_is_boxed_i_1),
				.rnd_mode_i(rnd_mod_i),
				.op_i(op_type),
				.op_mod_i(op_mod),
				.src_fmt_i(src2_fmt),
				.dst_fmt_i(dst_fmt),
				.int_fmt_i(int_fmt),
				.tag_i(sv2v_uu_cvt_ext_tag_i_0),
				.mask_i(sv2v_uu_cvt_ext_mask_i_0),
				.aux_i(sv2v_uu_cvt_ext_aux_i_0),
				.in_valid_i(cvt_vld),
				.in_ready_o(),
				.flush_i(trap_flush_rvv_i),
				.result_o(cvt_result[i * 32+:32]),
				.status_o(cvt_status_o[i * 5+:5]),
				.extension_bit_o(),
				.tag_o(),
				.mask_o(),
				.aux_o(),
				.out_valid_o(),
				.out_ready_i(cvt_result_rdy),
				.busy_o(),
				.reg_ena_i(sv2v_uu_cvt_ext_reg_ena_i_0),
				.early_out_valid_o()
			);
			localparam [0:0] sv2v_uu_tbl_ext_tag_i_0 = 1'sb0;
			rvv_backend_sqrt7_rec7 tbl(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.operand_i(src2[i * 32+:32]),
				.vs1_i(falu_uop_i[431-:5]),
				.rnd_mode_i(falu_uop_i[467-:3]),
				.tag_i(sv2v_uu_tbl_ext_tag_i_0),
				.in_valid_i(tbl_vld),
				.in_ready_o(),
				.flush_i(trap_flush_rvv_i),
				.result_o(tbl_result[i * 32+:32]),
				.tbl_status_o(tbl_status_o[i * 5+:5]),
				.tag_o(),
				.out_valid_o(),
				.out_ready_i(tbl_result_rdy)
			);
		end
	endgenerate
	assign info_vld[0] = falu_uop_vld_i & (falu_uop_i[488-:5] == 5'd12);
	assign info_vld[1] = falu_uop_vld_i & (falu_uop_i[488-:5] == 5'd11);
	assign info_rdy[4] = allcmp_result_rdy_tmp;
	assign cmp_info[175-:7] = falu_uop_i[483-:7];
	assign cmp_info[168-:8] = falu_uop_i[476-:8];
	assign cmp_info[160] = falu_uop_i[468];
	assign cmp_info[159-:32] = (falu_uop_i[432] ? falu_uop_i[464-:32] : {32 {1'sb1}});
	assign cmp_info[127-:128] = falu_uop_i[165-:128];
	generate
		for (_gv_i_57 = 0; _gv_i_57 < 4; _gv_i_57 = _gv_i_57 + 1) begin : genblk2
			localparam i = _gv_i_57;
			assign info_rdy[i] = !(|info_vld[(i + 1) * 2+:2]) || info_rdy[i + 1];
			cdffr_21D0E fcmp_vld_pipe(
				.q_o(info_vld[(i + 1) * 2+:2]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.c_i(trap_flush_rvv_i),
				.e_i(info_rdy[i]),
				.d_i(info_vld[i * 2+:2])
			);
			edff_612E3 fcmp_info_pipe(
				.q_o(cmp_info[(i + 1) * 176+:176]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.e_i(info_vld[i * 2] & info_rdy[i]),
				.d_i(cmp_info[i * 176+:176])
			);
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_16
			reg signed [31:0] i;
			for (i = 0; i < 8; i = i + 1)
				if (allcmp_tag_o[3-:3] == i) begin : sv2v_autoblock_17
					reg signed [31:0] j;
					for (j = 0; j < 4; j = j + 1)
						begin
							cmp[(i * 4) + j] = allcmp_unit_res[j * 32];
							cmp_status[((i * 4) + j) * 5+:5] = allcmp_status_o[j * 5+:5];
						end
				end
				else begin
					cmp[i * 4+:4] = 'b0;
					cmp_status[5 * (i * 4)+:20] = 'b0;
				end
		end
	end
	generate
		for (_gv_i_57 = 0; _gv_i_57 < 7; _gv_i_57 = _gv_i_57 + 1) begin : genblk3
			localparam i = _gv_i_57;
			assign cmp_en[i] = ((allcmp_result_vld_tmp & allcmp_tag_o[4]) & !allcmp_tag_o[0]) & (allcmp_tag_o[3-:3] == i);
			cdffr_617CC fcmp_res(
				.q_o(cmp_d1[i * 4+:4]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.c_i((((allcmp_result_vld_tmp & allcmp_tag_o[4]) & allcmp_tag_o[0]) & allcmp_result_rdy_tmp) | trap_flush_rvv_i),
				.e_i(cmp_en[i]),
				.d_i(cmp[i * 4+:4])
			);
			cdffr_793AE fcmp_exp(
				.q_o(cmp_status_d1[5 * (i * 4)+:20]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.c_i((((allcmp_result_vld_tmp & allcmp_tag_o[4]) & allcmp_tag_o[0]) & allcmp_result_rdy_tmp) | trap_flush_rvv_i),
				.e_i(cmp_en[i]),
				.d_i(cmp_status[5 * (i * 4)+:20])
			);
		end
	endgenerate
	assign cmp_res_tmp = {96'sd0, cmp[31:28], cmp[27:0] | cmp_d1};
	assign cmp_fexp_tmp = {480'sd0, cmp_status[140+:20], cmp_status[0+:140] | cmp_status_d1};
	barrel_shifter #(.DATA_WIDTH(128)) u_prestart(
		.din_i(128'b11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111),
		.shift_amount_i(cmp_info[879-:7]),
		.shift_mode_i(2'b00),
		.dout_o(vstart_elements_tmp)
	);
	barrel_shifter #(.DATA_WIDTH(128)) u_tail(
		.din_i(128'b11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111),
		.shift_amount_i(cmp_info[871-:7]),
		.shift_mode_i(2'b00),
		.dout_o(tail_elements_tmp)
	);
	assign vstart_elements = ~vstart_elements_tmp;
	assign tail_elements = (cmp_info[872] ? 'b0 : tail_elements_tmp);
	assign v0 = {96'sd0, cmp_info[863-:32]};
	generate
		for (_gv_i_57 = 0; _gv_i_57 < 128; _gv_i_57 = _gv_i_57 + 1) begin : FCMP_MERGE
			localparam i = _gv_i_57;
			always @(*) begin
				if (_sv2v_0)
					;
				if (!(vstart_elements[i] | tail_elements[i]) & (cmp_info[864] | v0[i])) begin
					cmp_res[i] = cmp_res_tmp[i];
					cmp_fexp_per1[i * 5+:5] = cmp_fexp_tmp[i * 5+:5];
				end
				else begin
					cmp_res[i] = cmp_info[704 + i];
					cmp_fexp_per1[i * 5+:5] = 'b0;
				end
			end
		end
		for (_gv_i_57 = 0; _gv_i_57 < 16; _gv_i_57 = _gv_i_57 + 1) begin : genblk5
			localparam i = _gv_i_57;
			always @(*) begin
				if (_sv2v_0)
					;
				cmp_fexp[i * 5+:5] = 'b0;
				begin : sv2v_autoblock_18
					reg signed [31:0] j;
					for (j = 0; j < 8; j = j + 1)
						cmp_fexp[i * 5+:5] = cmp_fexp[i * 5+:5] | cmp_fexp_per1[((i * 8) + j) * 5+:5];
				end
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		allcmp_result_vld = 'b0;
		allcmp_result = allcmp_unit_res;
		allcmp_result_rdy_tmp = 'b1;
		allcmp_fexp = 'b0;
		if (allcmp_result_vld_tmp) begin
			if (is_class_o) begin
				allcmp_result_vld = 'b1;
				allcmp_result_rdy_tmp = allcmp_result_rdy;
				begin : sv2v_autoblock_19
					reg signed [31:0] i;
					for (i = 0; i < 4; i = i + 1)
						begin
							allcmp_result[i * 32+:32] = {22'b0000000000000000000000, class_result[i * 10+:10]};
							allcmp_fexp[5 * (4 * i)+:20] = {4 {allcmp_status_o[i * 5+:5]}};
						end
				end
			end
			else if (!allcmp_tag_o[4]) begin
				allcmp_result_vld = 'b1;
				allcmp_result = allcmp_unit_res;
				allcmp_result_rdy_tmp = allcmp_result_rdy;
				begin : sv2v_autoblock_20
					reg signed [31:0] i;
					for (i = 0; i < 4; i = i + 1)
						allcmp_fexp[5 * (4 * i)+:20] = {4 {allcmp_status_o[i * 5+:5]}};
				end
			end
			else if (allcmp_tag_o[0]) begin
				allcmp_result_vld = 'b1;
				allcmp_result = cmp_res;
				allcmp_result_rdy_tmp = allcmp_result_rdy;
				allcmp_fexp = cmp_fexp;
			end
		end
	end
	localparam sv2v_uu_arb2rob_REQ_NUM = 4;
	localparam [3:0] sv2v_uu_arb2rob_ext_reqData_0 = 1'sb0;
	arb_round_robin #(.REQ_NUM(4)) arb2rob(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.req_i(result_vld),
		.reqData_i(sv2v_uu_arb2rob_ext_reqData_0),
		.grant_o(arb_rdy),
		.grantData_o()
	);
	assign result_vld = (falu_result_rdy_i ? {tbl_result_vld, cvt_result_vld, allcmp_result_vld, addmul_result_vld} : 'b0);
	assign falu_result_vld_o = |result_vld;
	assign addmul_result_rdy = arb_rdy[0];
	assign allcmp_result_rdy = arb_rdy[1];
	assign cvt_result_rdy = arb_rdy[2];
	assign tbl_result_rdy = arb_rdy[3];
	always @(*) begin
		if (_sv2v_0)
			;
		falu_result_o = 'b0;
		case (1'b1)
			arb_rdy[3]: begin
				falu_result_o[260-:32] = tbl_tag_o[35-:32];
				falu_result_o[228-:4] = tbl_tag_o[3-:4];
				falu_result_o[96] = 'b1;
				falu_result_o[95-:16] = 'b0;
				falu_result_o[224-:128] = tbl_result;
				begin : sv2v_autoblock_21
					reg signed [31:0] i;
					for (i = 0; i < 4; i = i + 1)
						falu_result_o[0 + (5 * (4 * i))+:20] = {4 {tbl_status_o[i * 5+:5]}};
				end
			end
			arb_rdy[2]: begin
				falu_result_o[260-:32] = cvt_tag_o[39-:32];
				falu_result_o[228-:4] = cvt_tag_o[7-:4];
				falu_result_o[96] = 'b1;
				falu_result_o[95-:16] = 'b0;
				begin : sv2v_autoblock_22
					reg signed [31:0] i;
					for (i = 0; i < 4; i = i + 1)
						case (cvt_tag_o[3-:3])
							3'd3:
								if (cvt_tag_o[0]) begin
									falu_result_o[161 + (i * 16)+:16] = cvt_result[i * 32+:16];
									falu_result_o[97 + (i * 16)+:16] = 'b0;
									falu_result_o[0 + (5 * (8 + (2 * i)))+:10] = {2 {cvt_status_o[i * 5+:5]}};
									falu_result_o[0 + (5 * (2 * i))+:10] = 'b0;
								end
								else begin
									falu_result_o[161 + (i * 16)+:16] = 'b0;
									falu_result_o[97 + (i * 16)+:16] = cvt_result[i * 32+:16];
									falu_result_o[0 + (5 * (8 + (2 * i)))+:10] = 'b0;
									falu_result_o[0 + (5 * (2 * i))+:10] = {2 {cvt_status_o[i * 5+:5]}};
								end
							default: begin
								falu_result_o[97 + (i * 32)+:32] = cvt_result[i * 32+:32];
								falu_result_o[0 + (5 * (4 * i))+:20] = {4 {cvt_status_o[i * 5+:5]}};
							end
						endcase
				end
			end
			arb_rdy[1]: begin
				falu_result_o[260-:32] = allcmp_tag_o[40-:32];
				falu_result_o[228-:4] = allcmp_tag_o[8-:4];
				falu_result_o[96] = 'b1;
				falu_result_o[95-:16] = 'b0;
				falu_result_o[224-:128] = allcmp_result;
				falu_result_o[79-:80] = allcmp_fexp;
			end
			arb_rdy[0]: begin
				falu_result_o[260-:32] = addmul_tag_o[35-:32];
				falu_result_o[228-:4] = addmul_tag_o[3-:4];
				falu_result_o[96] = 'b1;
				falu_result_o[95-:16] = 'b0;
				falu_result_o[224-:128] = addmul_result;
				begin : sv2v_autoblock_23
					reg signed [31:0] i;
					for (i = 0; i < 4; i = i + 1)
						falu_result_o[0 + (5 * (4 * i))+:20] = {4 {addmul_status_o[i * 5+:5]}};
				end
			end
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
