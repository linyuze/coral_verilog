// 原始实现  hdl/verilog/rvv/design/rvv_backend_decode_unit_ari_de2.sv
// CoralNPU M4 | rvv_backend_decode_unit_ari_de2 | SV → Verilog
module rvv_backend_decode_unit_ari_de2 (
	lcmd_valid_i,
	lcmd_i,
	uop_index_remain_i,
	uop_valid_o,
	uop_o
);
	reg _sv2v_0;
	input wire lcmd_valid_i;  // 输入 lcmd 有效
	input wire [198:0] lcmd_i;  // 输入 lcmd
	input wire [4:0] uop_index_remain_i;  // 输入 uop 索引
	output reg [5:0] uop_valid_o;  // 输出 uop 有效
	output wire [1205:0] uop_o;  // 输出 uop
	wire [5:0] inst_funct6;
	wire [0:0] inst_vm;
	wire [4:0] inst_vs2;
	wire [4:0] inst_vs1;
	wire [4:0] inst_imm;
	wire [2:0] inst_funct3;
	wire [4:0] inst_vd;
	wire [4:0] inst_rd;
	wire [4:0] uop_vstart;
	wire [31:0] rs1;
	wire [4:0] vs1_opcode;
	wire [4:0] vs2_opcode;
	wire [52:0] vector_csr_ari;
	wire [6:0] csr_vstart;
	wire has_mask_tail;
	wire [4:0] uop_index_max;
	wire [3:0] emul_vd;
	wire [3:0] emul_vs2;
	wire [3:0] emul_vs1;
	wire [3:0] emul_max;
	wire [2:0] eew_max;
	reg [5:0] res_updating_end;
	reg valid_opi;
	reg valid_opm;
	reg valid_opf;
	reg [4:0] uop_index_base;
	wire [35:0] uop_index_current;
	reg [5:0] first_uop_valid;
	reg [5:0] last_uop_valid;
	reg [4:0] uop_exe_unit;
	reg [17:0] uop_class;
	reg [317:0] vector_csr;
	reg ignore_vma;
	reg ignore_vta;
	reg [5:0] v0_valid;
	reg [29:0] vd_index;
	reg [17:0] vd_offset;
	reg [5:0] vd_valid;
	reg [5:0] vs3_valid;
	reg [29:0] vs1;
	reg [17:0] vs1_offset;
	reg [5:0] vs1_valid;
	reg [29:0] vs2_index;
	reg [17:0] vs2_offset;
	reg [5:0] vs2_valid;
	reg xd_valid;
	reg fd_valid;
	reg mt_valid;
	reg [31:0] rs1_data;
	reg rs1_data_valid;
	reg [29:0] uop_index;
	wire [17:0] seg_field_index;
	reg [5:0] pshrob_valid;
	assign inst_funct6 = (lcmd_valid_i ? lcmd_i[160:155] : 'b0);
	assign inst_vm = (lcmd_valid_i ? lcmd_i[154] : 'b0);
	assign inst_vs2 = (lcmd_valid_i ? lcmd_i[153:149] : 'b0);
	assign vs2_opcode = (lcmd_valid_i ? lcmd_i[153:149] : 'b0);
	assign inst_vs1 = (lcmd_valid_i ? lcmd_i[148:144] : 'b0);
	assign vs1_opcode = (lcmd_valid_i ? lcmd_i[148:144] : 'b0);
	assign inst_imm = (lcmd_valid_i ? lcmd_i[148:144] : 'b0);
	assign inst_funct3 = (lcmd_valid_i ? lcmd_i[143:141] : 'b0);
	assign inst_vd = (lcmd_valid_i ? lcmd_i[140:136] : 'b0);
	assign inst_rd = (lcmd_valid_i ? lcmd_i[140:136] : 'b0);
	assign vector_csr_ari = (lcmd_valid_i ? lcmd_i[103-:53] : 'b0);
	assign csr_vstart = (lcmd_valid_i ? lcmd_i[94-:7] : 'b0);
	assign has_mask_tail = (lcmd_valid_i ? !vector_csr_ari[51] : 1'b0);
	assign rs1 = (lcmd_valid_i ? lcmd_i[135-:32] : 'b0);
	assign uop_vstart = (lcmd_valid_i ? lcmd_i[19-:5] : 'b0);
	assign uop_index_max = (lcmd_valid_i ? lcmd_i[14-:5] : 'b0);
	assign emul_vd = (lcmd_valid_i ? lcmd_i[27-:4] : 4'd8);
	assign emul_vs2 = (lcmd_valid_i ? lcmd_i[31-:4] : 4'd8);
	assign emul_vs1 = (lcmd_valid_i ? lcmd_i[35-:4] : 4'd8);
	assign emul_max = (lcmd_valid_i ? lcmd_i[23-:4] : 4'd8);
	assign eew_max = (lcmd_valid_i ? lcmd_i[38-:3] : 3'd0);
	localparam OPFVF = 3'b101;
	localparam OPFVV = 3'b001;
	localparam OPIVI = 3'b011;
	localparam OPIVV = 3'b000;
	localparam OPIVX = 3'b100;
	localparam OPMVV = 3'b010;
	localparam OPMVX = 3'b110;
	always @(*) begin
		if (_sv2v_0)
			;
		valid_opi = 'b0;
		valid_opm = 'b0;
		valid_opf = 'b0;
		case (inst_funct3)
			OPIVV, OPIVX, OPIVI: valid_opi = lcmd_valid_i;
			OPMVV, OPMVX: valid_opm = lcmd_valid_i;
			OPFVV, OPFVF: valid_opf = lcmd_valid_i;
		endcase
	end
	localparam VFSLIDE1UP = 6'b001110;
	localparam VRGATHER = 6'b001100;
	localparam VSLIDE1UP = 6'b001110;
	localparam VSLIDEUP_RGATHEREI16 = 6'b001110;
	always @(*) begin
		if (_sv2v_0)
			;
		uop_index_base = (|uop_index_remain_i ? uop_index_remain_i : uop_vstart);
		case (1'b1)
			valid_opi:
				case (inst_funct6)
					VSLIDEUP_RGATHEREI16, VRGATHER: uop_index_base = uop_index_remain_i;
				endcase
			valid_opm:
				case (inst_funct6)
					VSLIDE1UP: uop_index_base = uop_index_remain_i;
				endcase
			valid_opf:
				case (inst_funct6)
					VFSLIDE1UP: uop_index_base = uop_index_remain_i;
				endcase
		endcase
	end
	genvar _gv_j_16;
	generate
		for (_gv_j_16 = 0; _gv_j_16 < 6; _gv_j_16 = _gv_j_16 + 1) begin : GET_UOP_INDEX
			localparam j = _gv_j_16;
			assign uop_index_current[j * 6+:6] = {1'b0, uop_index_base} + j[5:0];
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_UOP_VALID
					uop_valid_o[i] = lcmd_valid_i & ({1'b1, uop_index_base} <= ({1'b1, uop_index_max} - i[5:0]));
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		first_uop_valid = 'b0;
		begin : sv2v_autoblock_2
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_UOP_FIRST
					first_uop_valid[i] = uop_index_current[(i * 6) + 4-:5] == uop_vstart;
					case (1'b1)
						valid_opi:
							case (inst_funct6)
								VSLIDEUP_RGATHEREI16, VRGATHER: first_uop_valid[i] = uop_index_current[(i * 6) + 4-:5] == 'b0;
							endcase
						valid_opm:
							case (inst_funct6)
								VSLIDE1UP: first_uop_valid[i] = uop_index_current[(i * 6) + 4-:5] == 'b0;
							endcase
						valid_opf:
							case (inst_funct6)
								VFSLIDE1UP: first_uop_valid[i] = uop_index_current[(i * 6) + 4-:5] == 'b0;
							endcase
					endcase
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_3
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_UOP_LAST
					last_uop_valid[i] = uop_index_current[(i * 6) + 4-:5] == uop_index_max;
				end
		end
	end
	localparam VAADD = 6'b001001;
	localparam VAADDU = 6'b001000;
	localparam VADC = 6'b010000;
	localparam VADD = 6'b000000;
	localparam VAND = 6'b001001;
	localparam VASUB = 6'b001011;
	localparam VASUBU = 6'b001010;
	localparam VCOMPRESS_VTMVTV = 6'b010111;
	localparam VCPOP = 5'b10000;
	localparam VDIV = 6'b100001;
	localparam VDIVU = 6'b100000;
	localparam VFADD = 6'b000000;
	localparam VFCLASS = 5'b10000;
	localparam VFCVT_FXUV = 5'b00010;
	localparam VFCVT_FXV = 5'b00011;
	localparam VFCVT_RTZXFV = 5'b00111;
	localparam VFCVT_RTZXUFV = 5'b00110;
	localparam VFCVT_XFV = 5'b00001;
	localparam VFCVT_XUFV = 5'b00000;
	localparam VFDIV = 6'b100000;
	localparam VFMACC = 6'b101100;
	localparam VFMADD = 6'b101000;
	localparam VFMAX = 6'b000110;
	localparam VFMERGE_VFMV = 6'b010111;
	localparam VFMIN = 6'b000100;
	localparam VFMSAC = 6'b101110;
	localparam VFMSUB = 6'b101010;
	localparam VFMUL = 6'b100100;
	localparam VFNCVTBF16 = 5'b11101;
	localparam VFNCVTRTZXF = 5'b10111;
	localparam VFNCVTRTZXUF = 5'b10110;
	localparam VFNCVTXF = 5'b10001;
	localparam VFNCVTXUF = 5'b10000;
	localparam VFNMACC = 6'b101101;
	localparam VFNMADD = 6'b101001;
	localparam VFNMSAC = 6'b101111;
	localparam VFNMSUB = 6'b101011;
	localparam VFRDIV = 6'b100001;
	localparam VFREC7 = 5'b00101;
	localparam VFREDMAX = 6'b000111;
	localparam VFREDMIN = 6'b000101;
	localparam VFREDOSUM = 6'b000011;
	localparam VFREDUSUM = 6'b000001;
	localparam VFRSQRT7 = 5'b00100;
	localparam VFRSUB = 6'b100111;
	localparam VFSGNJ = 6'b001000;
	localparam VFSGNJN = 6'b001001;
	localparam VFSGNJX = 6'b001010;
	localparam VFSLIDE1DOWN = 6'b001111;
	localparam VFSQRT = 5'b00000;
	localparam VFSUB = 6'b000010;
	localparam VFUNARY0 = 6'b010010;
	localparam VFUNARY1 = 6'b010011;
	localparam VFWCVTBF16 = 5'b01101;
	localparam VFWCVTFX = 5'b01011;
	localparam VFWCVTFXU = 5'b01010;
	localparam VFWMACCBF16 = 6'b111011;
	localparam VIOTA = 5'b10000;
	localparam VMACC = 6'b101101;
	localparam VMADC = 6'b010001;
	localparam VMADD = 6'b101001;
	localparam VMAND = 6'b011001;
	localparam VMANDN = 6'b011000;
	localparam VMAX = 6'b000111;
	localparam VMAXU = 6'b000110;
	localparam VMERGE_VMV = 6'b010111;
	localparam VMFEQ = 6'b011000;
	localparam VMFGE = 6'b011111;
	localparam VMFGT = 6'b011101;
	localparam VMFLE = 6'b011001;
	localparam VMFLT = 6'b011011;
	localparam VMFNE = 6'b011100;
	localparam VMIN = 6'b000101;
	localparam VMINU = 6'b000100;
	localparam VMNAND = 6'b011101;
	localparam VMNOR = 6'b011110;
	localparam VMOR = 6'b011010;
	localparam VMORN = 6'b011100;
	localparam VMSBC = 6'b010011;
	localparam VMSEQ = 6'b011000;
	localparam VMSGT = 6'b011111;
	localparam VMSGTU = 6'b011110;
	localparam VMSLE = 6'b011101;
	localparam VMSLEU = 6'b011100;
	localparam VMSLT = 6'b011011;
	localparam VMSLTU = 6'b011010;
	localparam VMSNE = 6'b011001;
	localparam VMUL = 6'b100101;
	localparam VMULH = 6'b100111;
	localparam VMULHSU = 6'b100110;
	localparam VMULHU = 6'b100100;
	localparam VMUNARY0 = 6'b010100;
	localparam VMV_S_X = 5'b00000;
	localparam VMXNOR = 6'b011111;
	localparam VMXOR = 6'b011011;
	localparam VNCLIP = 6'b101111;
	localparam VNCLIPU = 6'b101110;
	localparam VNMSAC = 6'b101111;
	localparam VNMSUB = 6'b101011;
	localparam VNSRA = 6'b101101;
	localparam VNSRL = 6'b101100;
	localparam VOR = 6'b001010;
	localparam VREDAND = 6'b000001;
	localparam VREDMAX = 6'b000111;
	localparam VREDMAXU = 6'b000110;
	localparam VREDMIN = 6'b000101;
	localparam VREDMINU = 6'b000100;
	localparam VREDOR = 6'b000010;
	localparam VREDSUM = 6'b000000;
	localparam VREDXOR = 6'b000011;
	localparam VREM = 6'b100011;
	localparam VREMU = 6'b100010;
	localparam VRSUB = 6'b000011;
	localparam VSADD = 6'b100001;
	localparam VSADDU = 6'b100000;
	localparam VSBC = 6'b010010;
	localparam VSLIDE1DOWN = 6'b001111;
	localparam VSLIDEDOWN = 6'b001111;
	localparam VSLL = 6'b100101;
	localparam VSMUL_VMVNRR = 6'b100111;
	localparam VSRA = 6'b101001;
	localparam VSRL = 6'b101000;
	localparam VSSRA = 6'b101011;
	localparam VSSRL = 6'b101010;
	localparam VSSUB = 6'b100011;
	localparam VSSUBU = 6'b100010;
	localparam VSUB = 6'b000010;
	localparam VTMVVT = 5'b11111;
	localparam VTXMMXTVV = 6'b111100;
	localparam VTZERO = 5'b11110;
	localparam VWADD = 6'b110001;
	localparam VWADDU = 6'b110000;
	localparam VWADDU_W = 6'b110100;
	localparam VWADD_W = 6'b110101;
	localparam VWMACC = 6'b111101;
	localparam VWMACCSU = 6'b111111;
	localparam VWMACCU = 6'b111100;
	localparam VWMACCUS = 6'b111110;
	localparam VWMUL = 6'b111011;
	localparam VWMULSU = 6'b111010;
	localparam VWMULU = 6'b111000;
	localparam VWREDSUM = 6'b110001;
	localparam VWREDSUMU = 6'b110000;
	localparam VWRFUNARY0 = 6'b010000;
	localparam VWRXUNARY0 = 6'b010000;
	localparam VWSUB = 6'b110011;
	localparam VWSUBU = 6'b110010;
	localparam VWSUBU_W = 6'b110110;
	localparam VWSUB_W = 6'b110111;
	localparam VXOR = 6'b001011;
	localparam VXUNARY0 = 6'b010010;
	always @(*) begin
		if (_sv2v_0)
			;
		uop_exe_unit = 5'd0;
		case (1'b1)
			valid_opi:
				case (inst_funct6)
					VADD, VSUB, VRSUB, VADC, VSBC, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VNSRL, VNSRA, VMINU, VMIN, VMAXU, VMAX, VMERGE_VMV, VSADDU, VSADD, VSSUBU, VSSUB, VSSRL, VSSRA, VNCLIPU, VNCLIP: uop_exe_unit = 5'd0;
					VMADC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT: uop_exe_unit = 5'd5;
					VWREDSUMU, VWREDSUM: uop_exe_unit = 5'd4;
					VSLIDEUP_RGATHEREI16, VSLIDEDOWN, VRGATHER: uop_exe_unit = 5'd3;
					VSMUL_VMVNRR: uop_exe_unit = (inst_funct3 == OPIVI ? 5'd0 : 5'd1);
					VTXMMXTVV: uop_exe_unit = 5'd15;
				endcase
			valid_opm:
				case (inst_funct6)
					VWADDU, VWSUBU, VWADD, VWSUB, VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W, VXUNARY0, VAADDU, VAADD, VASUBU, VASUB, VMAND, VMNAND, VMANDN, VMXOR, VMOR, VMNOR, VMORN, VMXNOR: uop_exe_unit = 5'd0;
					VMUL, VMULH, VMULHU, VMULHSU, VWMUL, VWMULU, VWMULSU: uop_exe_unit = 5'd1;
					VDIVU, VDIV, VREMU, VREM: uop_exe_unit = 5'd6;
					VMACC, VNMSAC, VMADD, VNMSUB, VWMACCU, VWMACC, VWMACCSU, VWMACCUS: uop_exe_unit = 5'd2;
					VREDSUM, VREDMAXU, VREDMAX, VREDMINU, VREDMIN, VREDAND, VREDOR, VREDXOR: uop_exe_unit = 5'd4;
					VWRXUNARY0:
						if (inst_funct3 == OPMVV)
							uop_exe_unit = (vs1_opcode == VCPOP ? 5'd17 : 5'd0);
						else
							case (vs2_opcode)
								VMV_S_X: uop_exe_unit = 5'd0;
								VTMVVT, VTZERO: uop_exe_unit = 5'd15;
							endcase
					VMUNARY0: uop_exe_unit = (vs1_opcode == VIOTA ? 5'd17 : 5'd0);
					VSLIDE1UP, VSLIDE1DOWN: uop_exe_unit = 5'd3;
					VCOMPRESS_VTMVTV:
						if (inst_funct3 == OPMVV)
							uop_exe_unit = 5'd3;
						else
							uop_exe_unit = 5'd15;
				endcase
			valid_opf:
				case (inst_funct6)
					VFWMACCBF16, VFADD, VFSUB, VFRSUB, VFMUL, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB: uop_exe_unit = 5'd8;
					VFDIV, VFRDIV: uop_exe_unit = 5'd13;
					VFUNARY1:
						case (vs1_opcode)
							VFSQRT: uop_exe_unit = 5'd13;
							VFRSQRT7, VFREC7: uop_exe_unit = 5'd14;
							VFCLASS: uop_exe_unit = 5'd11;
						endcase
					VFMIN, VFMAX, VFSGNJ, VFSGNJN, VFSGNJX: uop_exe_unit = 5'd11;
					VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE: uop_exe_unit = 5'd12;
					VFMERGE_VFMV, VWRFUNARY0: uop_exe_unit = 5'd0;
					VFUNARY0:
						case (vs1_opcode)
							VFNCVTBF16, VFWCVTBF16, VFCVT_XUFV, VFCVT_XFV, VFCVT_RTZXUFV, VFCVT_RTZXFV, VFCVT_FXUV, VFCVT_FXV, VFWCVTFXU, VFWCVTFX, VFNCVTXUF, VFNCVTXF, VFNCVTRTZXUF, VFNCVTRTZXF: uop_exe_unit = 5'd9;
						endcase
					VFREDOSUM, VFREDUSUM, VFREDMAX, VFREDMIN: uop_exe_unit = 5'd10;
					VFSLIDE1UP, VFSLIDE1DOWN: uop_exe_unit = 5'd3;
					VTXMMXTVV: uop_exe_unit = 5'd15;
				endcase
		endcase
	end
	localparam VID = 5'b10001;
	localparam VMSBF = 5'b00001;
	localparam VMSIF = 5'b00011;
	localparam VMSOF = 5'b00010;
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_4
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_UOP_CLASS
					uop_class[i * 3+:3] = 3'd0;
					case (1'b1)
						valid_opi:
							case (inst_funct6)
								VADD, VSUB, VRSUB, VADC, VSBC, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VNSRL, VNSRA, VMINU, VMIN, VMAXU, VMAX, VSADDU, VSADD, VSSUBU, VSSUB, VSMUL_VMVNRR, VSSRL, VSSRA, VNCLIPU, VNCLIP:
									if (inst_funct3 == OPIVV)
										uop_class[i * 3+:3] = 3'd3;
									else
										uop_class[i * 3+:3] = 3'd2;
								VWREDSUMU, VWREDSUM:
									if (first_uop_valid[i])
										uop_class[i * 3+:3] = 3'd3;
									else
										uop_class[i * 3+:3] = 3'd2;
								VMADC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT:
									if (last_uop_valid[i])
										uop_class[i * 3+:3] = (inst_funct3 == OPIVV ? 3'd7 : 3'd6);
									else
										uop_class[i * 3+:3] = (inst_funct3 == OPIVV ? 3'd3 : 3'd2);
								VMERGE_VMV:
									if (inst_funct3 == OPIVV)
										uop_class[i * 3+:3] = (inst_vm ? 3'd1 : 3'd3);
									else
										uop_class[i * 3+:3] = (inst_vm ? 3'd0 : 3'd2);
								VSLIDEUP_RGATHEREI16, VSLIDEDOWN, VRGATHER:
									if (inst_funct3 == OPIVV)
										uop_class[i * 3+:3] = 3'd1;
									else
										uop_class[i * 3+:3] = 3'd0;
								VTXMMXTVV: uop_class[i * 3+:3] = 3'd3;
							endcase
						valid_opm:
							case (inst_funct6)
								VWADDU, VWSUBU, VWADD, VWSUB, VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W, VMUL, VMULH, VMULHU, VMULHSU, VDIVU, VDIV, VREMU, VREM, VWMUL, VWMULU, VWMULSU, VAADDU, VAADD, VASUBU, VASUB:
									if (inst_funct3 == OPMVV)
										uop_class[i * 3+:3] = 3'd3;
									else
										uop_class[i * 3+:3] = 3'd2;
								VREDSUM, VREDMAXU, VREDMAX, VREDMINU, VREDMIN, VREDAND, VREDOR, VREDXOR:
									if (first_uop_valid[i])
										uop_class[i * 3+:3] = 3'd3;
									else
										uop_class[i * 3+:3] = 3'd2;
								VSLIDE1UP, VSLIDE1DOWN: uop_class[i * 3+:3] = 3'd0;
								VXUNARY0: uop_class[i * 3+:3] = 3'd2;
								VMACC, VNMSAC, VMADD, VNMSUB, VWMACCU, VWMACC, VWMACCSU, VWMACCUS:
									if (inst_funct3 == OPMVV)
										uop_class[i * 3+:3] = 3'd7;
									else
										uop_class[i * 3+:3] = 3'd6;
								VCOMPRESS_VTMVTV:
									if (inst_funct3 == OPMVV)
										uop_class[i * 3+:3] = (first_uop_valid[i] ? 3'd1 : 3'd0);
									else
										uop_class[i * 3+:3] = 3'd2;
								VMAND, VMNAND, VMANDN, VMXOR, VMOR, VMNOR, VMORN, VMXNOR: uop_class[i * 3+:3] = ((csr_vstart == 'b0) && !has_mask_tail ? 3'd3 : 3'd7);
								VWRXUNARY0:
									if (inst_funct3 == OPMVV)
										uop_class[i * 3+:3] = 3'd2;
									else
										uop_class[i * 3+:3] = 3'd0;
								VMUNARY0:
									case (vs1_opcode)
										VMSBF, VMSIF, VMSOF: uop_class[i * 3+:3] = (inst_vm && !has_mask_tail ? 3'd2 : 3'd6);
										VIOTA: uop_class[i * 3+:3] = (first_uop_valid[i] ? 3'd2 : 3'd0);
										VID: uop_class[i * 3+:3] = 3'd0;
									endcase
							endcase
						valid_opf:
							case (inst_funct6)
								VFADD, VFSUB, VFRSUB, VFMUL, VFDIV, VFRDIV, VFMIN, VFMAX, VFSGNJ, VFSGNJN, VFSGNJX, VFSLIDE1UP, VFSLIDE1DOWN:
									if (inst_funct3 == OPFVV)
										uop_class[i * 3+:3] = 3'd3;
									else
										uop_class[i * 3+:3] = 3'd2;
								VFWMACCBF16, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB:
									if (inst_funct3 == OPFVV)
										uop_class[i * 3+:3] = 3'd7;
									else
										uop_class[i * 3+:3] = 3'd6;
								VFREDOSUM, VFREDUSUM, VFREDMAX, VFREDMIN:
									if (first_uop_valid[i])
										uop_class[i * 3+:3] = 3'd3;
									else
										uop_class[i * 3+:3] = 3'd2;
								VFUNARY0, VFUNARY1: uop_class[i * 3+:3] = 3'd2;
								VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE:
									if (last_uop_valid[i])
										uop_class[i * 3+:3] = (inst_funct3 == OPFVV ? 3'd7 : 3'd6);
									else
										uop_class[i * 3+:3] = (inst_funct3 == OPFVV ? 3'd3 : 3'd2);
								VFMERGE_VFMV:
									if (inst_vm)
										uop_class[i * 3+:3] = 3'd0;
									else
										uop_class[i * 3+:3] = 3'd2;
								VWRFUNARY0:
									if (inst_funct3 == OPFVV)
										uop_class[i * 3+:3] = 3'd2;
									else
										uop_class[i * 3+:3] = 3'd0;
								VTXMMXTVV: uop_class[i * 3+:3] = 3'd3;
							endcase
					endcase
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_5
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_UOP_VCSR
					vector_csr[i * 53+:53] = vector_csr_ari;
					if (uop_index_current[i * 6+:6] > {1'b0, uop_vstart})
						case (1'b1)
							valid_opi:
								case (inst_funct6)
									VMADC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT, VWREDSUMU, VWREDSUM: vector_csr[(i * 53) + 43-:7] = vector_csr_ari[43-:7];
									default:
										case (eew_max)
											3'd2: vector_csr[(i * 53) + 43-:7] = {uop_index_current[(i * 6) + 2-:3], {4 {1'b0}}};
											3'd3: vector_csr[(i * 53) + 43-:7] = {1'b0, uop_index_current[(i * 6) + 2-:3], {3 {1'b0}}};
											3'd4: vector_csr[(i * 53) + 43-:7] = {2'b00, uop_index_current[(i * 6) + 2-:3], {2 {1'b0}}};
										endcase
								endcase
							valid_opm:
								case (inst_funct6)
									VREDSUM, VREDMAXU, VREDMAX, VREDMINU, VREDMIN, VREDAND, VREDOR, VREDXOR, VCOMPRESS_VTMVTV: vector_csr[(i * 53) + 43-:7] = vector_csr_ari[43-:7];
									default:
										case (eew_max)
											3'd2: vector_csr[(i * 53) + 43-:7] = {uop_index_current[(i * 6) + 2-:3], {4 {1'b0}}};
											3'd3: vector_csr[(i * 53) + 43-:7] = {1'b0, uop_index_current[(i * 6) + 2-:3], {3 {1'b0}}};
											3'd4: vector_csr[(i * 53) + 43-:7] = {2'b00, uop_index_current[(i * 6) + 2-:3], {2 {1'b0}}};
										endcase
								endcase
							valid_opf:
								case (inst_funct6)
									VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE, VFREDOSUM, VFREDUSUM, VFREDMAX, VFREDMIN: vector_csr[(i * 53) + 43-:7] = vector_csr_ari[43-:7];
									default:
										case (eew_max)
											3'd2: vector_csr[(i * 53) + 43-:7] = {uop_index_current[(i * 6) + 4-:5], {4 {1'b0}}};
											3'd3: vector_csr[(i * 53) + 43-:7] = {1'b0, uop_index_current[(i * 6) + 4-:5], {3 {1'b0}}};
											3'd4: vector_csr[(i * 53) + 43-:7] = {2'b00, uop_index_current[(i * 6) + 4-:5], {2 {1'b0}}};
										endcase
								endcase
						endcase
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		ignore_vma = 'b0;
		ignore_vta = 'b0;
		case (inst_funct3)
			OPIVV, OPIVX, OPIVI:
				case (inst_funct6)
					VADC, VSBC: begin
						ignore_vma = 1'b1;
						ignore_vta = 1'b0;
					end
					VMADC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT: begin
						ignore_vma = 1'b1;
						ignore_vta = 1'b1;
					end
					VMERGE_VMV:
						if (inst_vm == 'b0)
							ignore_vma = 1'b1;
				endcase
			OPMVV:
				case (inst_funct6)
					VMANDN, VMAND, VMOR, VMXOR, VMORN, VMNAND, VMNOR, VMXNOR: begin
						ignore_vma = 1'b1;
						ignore_vta = 1'b1;
					end
					VMUNARY0:
						case (vs1_opcode)
							VMSBF, VMSOF, VMSIF: begin
								ignore_vma = 1'b1;
								ignore_vta = 1'b1;
							end
						endcase
				endcase
			OPFVV:
				case (inst_funct6)
					VMFEQ, VMFNE, VMFLT, VMFLE: begin
						ignore_vma = 1'b1;
						ignore_vta = 1'b1;
					end
					VWRFUNARY0: begin
						ignore_vma = 1'b1;
						ignore_vta = 1'b0;
					end
				endcase
			OPFVF:
				case (inst_funct6)
					VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE: begin
						ignore_vma = 1'b1;
						ignore_vta = 1'b1;
					end
					VFMERGE_VFMV, VWRFUNARY0: begin
						ignore_vma = 1'b1;
						ignore_vta = 1'b0;
					end
				endcase
		endcase
	end
	localparam VFIRST = 5'b10001;
	always @(*) begin
		if (_sv2v_0)
			;
		v0_valid = 'b0;
		begin : sv2v_autoblock_6
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_UOP_V0
					case (1'b1)
						valid_opi:
							case (inst_funct6)
								VADC, VMADC, VSBC, VMSBC, VMERGE_VMV: v0_valid[i] = !inst_vm;
								VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT: v0_valid[i] = (inst_vm ? 'b0 : last_uop_valid[i]);
							endcase
						valid_opm:
							case (inst_funct6)
								VWRXUNARY0:
									case (vs1_opcode)
										VCPOP, VFIRST: v0_valid[i] = !inst_vm;
									endcase
								VMUNARY0:
									case (vs1_opcode)
										VMSBF, VMSOF, VMSIF, VIOTA: v0_valid[i] = !inst_vm;
									endcase
							endcase
						valid_opf:
							case (inst_funct6)
								VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE: v0_valid[i] = (inst_vm ? 'b0 : last_uop_valid[i]);
								VFMERGE_VFMV: v0_valid[i] = !inst_vm;
							endcase
					endcase
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		vd_offset = 'b0;
		vd_valid = 'b0;
		res_updating_end = 1'sb1;
		begin : sv2v_autoblock_7
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_VD_OFFSET
					case (1'b1)
						valid_opi:
							case (inst_funct6)
								VADD, VSUB, VRSUB, VADC, VSBC, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VMINU, VMIN, VMAXU, VMAX, VMERGE_VMV, VSADDU, VSADD, VSSUBU, VSSUB, VSMUL_VMVNRR, VSSRL, VSSRA, VSLIDEDOWN, VRGATHER: begin
									vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vd_valid[i] = 1'b1;
								end
								VMADC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT, VWREDSUMU, VWREDSUM: begin
									vd_offset[i * 3+:3] = 'b0;
									vd_valid[i] = last_uop_valid[i];
								end
								VNSRL, VNSRA, VNCLIPU, VNCLIP: begin
									vd_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
									vd_valid[i] = 1'b1;
									res_updating_end[i] = ((emul_max == 4'd0) || (uop_index_max == 'b0)) || uop_index_current[i * 6];
								end
								VSLIDEUP_RGATHEREI16:
									case (inst_funct3)
										OPIVV:
											case ({emul_max, emul_vd})
												8'h00, 8'h11, 8'h22, 8'h33: begin
													vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
													vd_valid[i] = 1'b1;
												end
												8'h10, 8'h21, 8'h32: begin
													vd_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
													vd_valid[i] = 1'b1;
													res_updating_end[i] = uop_index_current[i * 6];
												end
											endcase
										OPIVX, OPIVI: begin
											vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
											vd_valid[i] = 1'b1;
										end
									endcase
							endcase
						valid_opm:
							case (inst_funct6)
								VWADDU, VWSUBU, VWADD, VWSUB, VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W, VXUNARY0, VMUL, VMULH, VMULHU, VMULHSU, VDIVU, VDIV, VREMU, VREM, VWMUL, VWMULU, VWMULSU, VWMACCUS, VMACC, VNMSAC, VMADD, VNMSUB, VWMACCU, VWMACC, VWMACCSU, VAADDU, VAADD, VASUBU, VASUB, VSLIDE1UP, VSLIDE1DOWN: begin
									vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vd_valid[i] = 1'b1;
								end
								VCOMPRESS_VTMVTV:
									if (inst_funct3 == OPMVV) begin
										vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
										vd_valid[i] = 1'b1;
									end
								VREDSUM, VREDMAXU, VREDMAX, VREDMINU, VREDMIN, VREDAND, VREDOR, VREDXOR: begin
									vd_offset[i * 3+:3] = 'b0;
									vd_valid[i] = last_uop_valid[i];
								end
								VMAND, VMNAND, VMANDN, VMXOR, VMOR, VMNOR, VMORN, VMXNOR: begin
									vd_offset[i * 3+:3] = 'b0;
									vd_valid[i] = 1'b1;
								end
								VWRXUNARY0:
									case (inst_funct3)
										OPMVX:
											case (vs2_opcode)
												VMV_S_X: begin
													vd_offset[i * 3+:3] = 'b0;
													vd_valid[i] = 1'b1;
												end
												VTMVVT: begin
													vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
													vd_valid[i] = inst_vs2[0];
												end
											endcase
									endcase
								VMUNARY0:
									case (vs1_opcode)
										VMSBF, VMSIF, VMSOF: begin
											vd_offset[i * 3+:3] = 'b0;
											vd_valid[i] = 1'b1;
										end
										VIOTA, VID: begin
											vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
											vd_valid[i] = 1'b1;
										end
									endcase
							endcase
						valid_opf:
							case (inst_funct6)
								VFWMACCBF16, VFADD, VFSUB, VFRSUB, VFMUL, VFDIV, VFRDIV, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB, VFUNARY1, VFMIN, VFMAX, VFSGNJ, VFSGNJN, VFSGNJX, VFMERGE_VFMV, VFSLIDE1UP, VFSLIDE1DOWN: begin
									vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vd_valid[i] = 1'b1;
								end
								VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE, VFREDOSUM, VFREDUSUM, VFREDMAX, VFREDMIN: begin
									vd_offset[i * 3+:3] = 'b0;
									vd_valid[i] = last_uop_valid[i];
								end
								VFUNARY0:
									case (vs1_opcode)
										VFWCVTBF16, VFCVT_XUFV, VFCVT_XFV, VFCVT_RTZXUFV, VFCVT_RTZXFV, VFCVT_FXUV, VFCVT_FXV, VFWCVTFXU, VFWCVTFX: begin
											vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
											vd_valid[i] = 1'b1;
										end
										VFNCVTBF16, VFNCVTXUF, VFNCVTXF, VFNCVTRTZXUF, VFNCVTRTZXF: begin
											vd_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
											vd_valid[i] = 1'b1;
											res_updating_end[i] = ((emul_max == 4'd0) || (uop_index_max == 'b0)) || uop_index_current[i * 6];
										end
									endcase
								VWRFUNARY0:
									case (inst_funct3)
										OPFVF: begin
											vd_offset[i * 3+:3] = 'b0;
											vd_valid[i] = 1'b1;
										end
									endcase
							endcase
					endcase
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_8
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_VD_OFFSET
					vd_index[i * 5+:5] = inst_vd + {2'b00, vd_offset[i * 3+:3]};
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		vs3_valid = 'b0;
		begin : sv2v_autoblock_9
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_VS3_VALID
					case (1'b1)
						valid_opi:
							case (inst_funct6)
								VMADC, VMSBC, VMSEQ, VMSNE, VMSLEU, VMSLE, VMSLTU, VMSLT, VMSGTU, VMSGT: vs3_valid[i] = last_uop_valid[i];
							endcase
						valid_opm:
							case (inst_funct6)
								VMAND, VMNAND, VMANDN, VMXOR, VMOR, VMNOR, VMORN, VMXNOR: vs3_valid[i] = (csr_vstart != 'b0) || has_mask_tail;
								VMACC, VNMSAC, VMADD, VNMSUB, VWMACCU, VWMACC, VWMACCSU, VWMACCUS: vs3_valid[i] = 1'b1;
								VMUNARY0:
									case (inst_funct3)
										OPMVV:
											case (vs1_opcode)
												VMSBF, VMSIF, VMSOF: vs3_valid[i] = (inst_vm == 1'b0) || has_mask_tail;
											endcase
									endcase
							endcase
						valid_opf:
							case (inst_funct6)
								VFWMACCBF16, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB: vs3_valid[i] = 1'b1;
								VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE: vs3_valid[i] = last_uop_valid[i];
							endcase
					endcase
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		vs1_offset = 'b0;
		vs1_valid = 'b0;
		begin : sv2v_autoblock_10
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_VS1_OFFSET
					case (inst_funct3)
						OPIVV:
							case (inst_funct6)
								VADD, VSUB, VADC, VMADC, VSBC, VMSBC, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMINU, VMIN, VMAXU, VMAX, VMERGE_VMV, VSADDU, VSADD, VSSUBU, VSSUB, VSMUL_VMVNRR, VSSRL, VSSRA, VRGATHER: begin
									vs1_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vs1_valid[i] = 1'b1;
								end
								VNSRL, VNSRA, VNCLIPU, VNCLIP: begin
									vs1_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
									vs1_valid[i] = 1'b1;
								end
								VWREDSUMU, VWREDSUM: begin
									vs1_offset[i * 3+:3] = 'b0;
									vs1_valid[i] = first_uop_valid[i];
								end
								VSLIDEUP_RGATHEREI16:
									case ({emul_max, emul_vs1})
										8'h00, 8'h11, 8'h22, 8'h33: begin
											vs1_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
											vs1_valid[i] = 1'b1;
										end
										8'h10, 8'h21, 8'h32: begin
											vs1_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
											vs1_valid[i] = 1'b1;
										end
									endcase
								VTXMMXTVV: begin
									case (lcmd_i[50-:3])
										3'd2: vs1_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1-:2], 1'b0};
										3'd3: vs1_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1], 1'b0, uop_index_current[i * 6]};
									endcase
									vs1_valid[i] = 1'b1;
								end
							endcase
						OPMVV:
							case (inst_funct6)
								VWADDU, VWSUBU, VWADD, VWSUB, VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W, VWMUL, VWMULU, VWMULSU, VWMACCU, VWMACC, VWMACCSU: begin
									vs1_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
									vs1_valid[i] = 1'b1;
								end
								VMUL, VMULH, VMULHU, VMULHSU, VDIVU, VDIV, VREMU, VREM, VMACC, VNMSAC, VMADD, VNMSUB, VAADDU, VAADD, VASUBU, VASUB: begin
									vs1_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vs1_valid[i] = 1'b1;
								end
								VREDSUM, VREDMAXU, VREDMAX, VREDMINU, VREDMIN, VREDAND, VREDOR, VREDXOR: begin
									vs1_offset[i * 3+:3] = 'b0;
									vs1_valid[i] = first_uop_valid[i];
								end
								VMAND, VMNAND, VMANDN, VMXOR, VMOR, VMNOR, VMORN, VMXNOR: begin
									vs1_offset[i * 3+:3] = 'b0;
									vs1_valid[i] = 1'b1;
								end
								VCOMPRESS_VTMVTV: begin
									vs1_offset[i * 3+:3] = 'b0;
									vs1_valid[i] = first_uop_valid[i];
								end
							endcase
						OPFVV:
							case (inst_funct6)
								VFWMACCBF16: begin
									vs1_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
									vs1_valid[i] = 1'b1;
								end
								VFADD, VFSUB, VFMUL, VFDIV, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB, VFMIN, VFMAX, VFSGNJ, VFSGNJN, VFSGNJX, VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE: begin
									vs1_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vs1_valid[i] = 1'b1;
								end
								VFMERGE_VFMV: begin
									vs1_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vs1_valid[i] = !inst_vm;
								end
								VFREDOSUM, VFREDUSUM, VFREDMAX, VFREDMIN: begin
									vs1_offset[i * 3+:3] = 'b0;
									vs1_valid[i] = first_uop_valid[i];
								end
								VTXMMXTVV: begin
									case (lcmd_i[50-:3])
										3'd3: vs1_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1], 1'b0, uop_index_current[i * 6]};
										3'd4: vs1_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									endcase
									vs1_valid[i] = 1'b1;
								end
							endcase
					endcase
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_11
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_VS1
					vs1[i * 5+:5] = inst_vs1 + {2'b00, vs1_offset[i * 3+:3]};
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		vs2_offset = 'b0;
		vs2_valid = 'b0;
		begin : sv2v_autoblock_12
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_VS2_OFFSET
					case (1'b1)
						valid_opi:
							case (inst_funct6)
								VADD, VSUB, VRSUB, VADC, VSBC, VMADC, VMSBC, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VNSRL, VNSRA, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT, VMINU, VMIN, VMAXU, VMAX, VSADDU, VSADD, VSSUBU, VSSUB, VSMUL_VMVNRR, VSSRL, VSSRA, VNCLIPU, VNCLIP, VWREDSUMU, VWREDSUM: begin
									vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vs2_valid[i] = 1'b1;
								end
								VMERGE_VMV: begin
									vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vs2_valid[i] = !inst_vm;
								end
								VTXMMXTVV: begin
									case (lcmd_i[47-:3])
										3'd2: vs2_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1-:2], 1'b0};
										3'd3: vs2_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1], 1'b0, uop_index_current[i * 6]};
									endcase
									vs2_valid[i] = 1'b1;
								end
							endcase
						valid_opm:
							case (inst_funct6)
								VWADDU, VWSUBU, VWADD, VWSUB, VWMUL, VWMULU, VWMULSU, VWMACCU, VWMACC, VWMACCSU, VWMACCUS: begin
									vs2_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
									vs2_valid[i] = 1'b1;
								end
								VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W, VMUL, VMULH, VMULHU, VMULHSU, VDIVU, VDIV, VREMU, VREM, VMACC, VNMSAC, VMADD, VNMSUB, VAADDU, VAADD, VASUBU, VASUB, VREDSUM, VREDMAXU, VREDMAX, VREDMINU, VREDMIN, VREDAND, VREDOR, VREDXOR: begin
									vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vs2_valid[i] = 1'b1;
								end
								VWRXUNARY0: begin
									vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vs2_valid[i] = 1'b1;
									if ((inst_funct3 == OPMVX) && ((vs2_opcode == VTZERO) || (vs2_opcode == VTMVVT))) begin
										vs2_offset[i * 3+:3] = 'b0;
										vs2_valid[i] = 1'b0;
									end
								end
								VXUNARY0:
									case (inst_funct3)
										OPMVV:
											case ({emul_max, emul_vs2})
												8'h00, 8'h10, 8'h20: begin
													vs2_offset[i * 3+:3] = 'b0;
													vs2_valid[i] = 1'b1;
												end
												8'h21, 8'h32: begin
													vs2_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
													vs2_valid[i] = 1'b1;
												end
												8'h31: begin
													vs2_offset[i * 3+:3] = {2'b00, uop_index_current[(i * 6) + 2-:1]};
													vs2_valid[i] = 1'b1;
												end
											endcase
									endcase
								VMAND, VMNAND, VMANDN, VMXOR, VMOR, VMNOR, VMORN, VMXNOR: begin
									vs2_offset[i * 3+:3] = 'b0;
									vs2_valid[i] = 1'b1;
								end
								VMUNARY0:
									case (inst_funct3)
										OPMVV:
											case (vs1_opcode)
												VMSBF, VMSIF, VMSOF, VIOTA: begin
													vs2_offset[i * 3+:3] = 'b0;
													vs2_valid[i] = 1'b1;
												end
											endcase
									endcase
								VCOMPRESS_VTMVTV:
									if (inst_funct3 == OPMVX) begin
										vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
										vs2_valid[i] = 1'b1;
									end
							endcase
						valid_opf:
							case (inst_funct6)
								VFWMACCBF16: begin
									vs2_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
									vs2_valid[i] = 1'b1;
								end
								VFADD, VFSUB, VFRSUB, VFMUL, VFDIV, VFRDIV, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB, VFUNARY1, VFMIN, VFMAX, VFSGNJ, VFSGNJN, VFSGNJX, VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE, VFREDOSUM, VFREDUSUM, VFREDMAX, VFREDMIN: begin
									vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									vs2_valid[i] = 1'b1;
								end
								VFMERGE_VFMV:
									if (!inst_vm) begin
										vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
										vs2_valid[i] = 1'b1;
									end
								VFUNARY0:
									case (vs1_opcode)
										VFWCVTBF16: begin
											vs2_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
											vs2_valid[i] = 1'b1;
										end
										VFNCVTBF16, VFCVT_XUFV, VFCVT_XFV, VFCVT_RTZXUFV, VFCVT_RTZXFV, VFCVT_FXUV, VFCVT_FXV, VFNCVTXUF, VFNCVTXF, VFNCVTRTZXUF, VFNCVTRTZXF: begin
											vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
											vs2_valid[i] = 1'b1;
										end
										VFWCVTFXU, VFWCVTFX: begin
											vs2_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
											vs2_valid[i] = 1'b1;
										end
									endcase
								VWRFUNARY0:
									if (inst_vm) begin
										vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
										vs2_valid[i] = 1'b1;
									end
								VTXMMXTVV: begin
									case (lcmd_i[47-:3])
										3'd3: vs2_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1], 1'b0, uop_index_current[i * 6]};
										3'd4: vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									endcase
									vs2_valid[i] = 1'b1;
								end
							endcase
					endcase
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_13
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_VS2
					vs2_index[i * 5+:5] = inst_vs2 + {2'b00, vs2_offset[i * 3+:3]};
				end
		end
	end
	localparam VMV_X_S = 5'b00000;
	always @(*) begin
		if (_sv2v_0)
			;
		xd_valid = 'b0;
		fd_valid = 'b0;
		mt_valid = 'b0;
		case (inst_funct3)
			OPIVV:
				case (inst_funct6)
					VTXMMXTVV: mt_valid = 1'b1;
				endcase
			OPMVX:
				case (inst_funct6)
					VCOMPRESS_VTMVTV: mt_valid = 1'b1;
					VWRXUNARY0: mt_valid = vs2_opcode == VTZERO;
				endcase
			OPMVV:
				case (inst_funct6)
					VWRXUNARY0:
						case (vs1_opcode)
							VCPOP, VFIRST, VMV_X_S: xd_valid = 1'b1;
						endcase
				endcase
			OPFVV:
				case (inst_funct6)
					VWRFUNARY0: fd_valid = 1'b1;
					VTXMMXTVV: mt_valid = 1'b1;
				endcase
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		rs1_data = rs1;
		rs1_data_valid = 'b0;
		case (inst_funct3)
			OPIVX:
				case (inst_funct6)
					VADD, VSUB, VRSUB, VADC, VMADC, VSBC, VMSBC, VAND, VOR, VXOR, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT, VMINU, VMIN, VMAXU, VMAX, VMERGE_VMV, VSADDU, VSADD, VSSUBU, VSSUB, VSMUL_VMVNRR, VSLL, VSRL, VSRA, VNSRL, VNSRA, VSSRL, VSSRA, VNCLIPU, VNCLIP, VSLIDEUP_RGATHEREI16, VSLIDEDOWN, VRGATHER: rs1_data_valid = 1'b1;
				endcase
			OPIVI:
				case (inst_funct6)
					VADD, VRSUB, VADC, VMADC, VAND, VOR, VXOR, VMSEQ, VMSNE, VMSLEU, VMSLE, VMSGTU, VMSGT, VMERGE_VMV, VSADDU, VSADD: begin
						rs1_data = {{27 {inst_imm[4]}}, inst_imm[4:0]};
						rs1_data_valid = 1'b1;
					end
					VSLL, VSRL, VSRA, VNSRL, VNSRA, VSSRL, VSSRA, VNCLIPU, VNCLIP, VSLIDEUP_RGATHEREI16, VSLIDEDOWN, VRGATHER: begin
						rs1_data = {{27 {1'b0}}, inst_imm[4:0]};
						rs1_data_valid = 1'b1;
					end
				endcase
			OPMVX:
				case (inst_funct6)
					VCOMPRESS_VTMVTV, VWADDU, VWSUBU, VWADD, VWSUB, VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W, VMUL, VMULH, VMULHU, VMULHSU, VDIVU, VDIV, VREMU, VREM, VWMUL, VWMULU, VWMULSU, VMACC, VNMSAC, VMADD, VNMSUB, VWMACCU, VWMACC, VWMACCSU, VWMACCUS, VAADDU, VAADD, VASUBU, VASUB, VSLIDE1UP, VSLIDE1DOWN: rs1_data_valid = 1'b1;
					VWRXUNARY0:
						case (vs2_opcode)
							VMV_S_X: rs1_data_valid = 1'b1;
							VTMVVT: rs1_data_valid = 1'b1;
						endcase
				endcase
			OPFVF:
				case (inst_funct6)
					VFWMACCBF16, VFADD, VFSUB, VFRSUB, VFMUL, VFDIV, VFRDIV, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB, VFMIN, VFMAX, VFSGNJ, VFSGNJN, VFSGNJX, VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE, VFMERGE_VFMV, VFSLIDE1UP, VFSLIDE1DOWN: rs1_data_valid = 1'b1;
					VWRFUNARY0: rs1_data_valid = inst_vm;
				endcase
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_14
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : ASSIGN_UOP_INDEX
					uop_index[i * 5+:5] = uop_index_current[(i * 6) + 4-:5];
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_15
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : PSHROB_VLD
					case (uop_exe_unit)
						5'd15: pshrob_valid[i] = ((inst_funct3 == OPMVX) && (inst_funct6 == VWRXUNARY0)) && (vs2_opcode == VTMVVT);
						5'd12, 5'd10, 5'd5, 5'd4: pshrob_valid[i] = last_uop_valid[i];
						default: pshrob_valid[i] = 1'b1;
					endcase
				end
		end
	end
	genvar _gv_j_17;
	generate
		for (_gv_j_17 = 0; _gv_j_17 < 6; _gv_j_17 = _gv_j_17 + 1) begin : ASSIGN_RES
			localparam j = _gv_j_17;
			assign uop_o[(j * 201) + 200-:32] = lcmd_i[198-:32];
			assign uop_o[(j * 201) + 168] = res_updating_end[j];
			assign uop_o[(j * 201) + 167-:4] = lcmd_i[166-:4];
			assign uop_o[(j * 201) + 163-:3] = inst_funct3;
			assign uop_o[(j * 201) + 160-:6] = inst_funct6;
			assign uop_o[(j * 201) + 154-:5] = uop_exe_unit;
			assign uop_o[(j * 201) + 149-:3] = uop_class[j * 3+:3];
			assign uop_o[(j * 201) + 146] = 'b0;
			assign uop_o[(j * 201) + 145-:53] = vector_csr[j * 53+:53];
			assign uop_o[(j * 201) + 92-:8] = lcmd_i[9-:8];
			assign uop_o[(j * 201) + 84] = ignore_vma;
			assign uop_o[(j * 201) + 83] = ignore_vta;
			assign uop_o[(j * 201) + 82] = lcmd_i[1];
			assign uop_o[(j * 201) + 81] = lcmd_i[0];
			assign uop_o[(j * 201) + 80] = inst_vm;
			assign uop_o[(j * 201) + 79] = v0_valid[j];
			assign uop_o[(j * 201) + 78-:5] = ((xd_valid || fd_valid) || mt_valid ? inst_vd : vd_index[j * 5+:5]);
			assign uop_o[(j * 201) + 73-:3] = lcmd_i[44-:3];
			assign uop_o[(j * 201) + 70] = vd_valid[j];
			assign uop_o[(j * 201) + 69] = vs3_valid[j];
			assign uop_o[(j * 201) + 68] = xd_valid;
			assign uop_o[(j * 201) + 67] = fd_valid;
			assign uop_o[(j * 201) + 66] = mt_valid;
			assign uop_o[(j * 201) + 65-:3] = lcmd_i[41-:3];
			assign uop_o[(j * 201) + 62-:5] = vs1[j * 5+:5];
			assign uop_o[(j * 201) + 57-:3] = lcmd_i[50-:3];
			assign uop_o[(j * 201) + 54] = vs1_valid[j];
			assign uop_o[(j * 201) + 53-:5] = vs2_index[j * 5+:5];
			assign uop_o[(j * 201) + 48-:3] = lcmd_i[47-:3];
			assign uop_o[(j * 201) + 45] = vs2_valid[j];
			assign uop_o[(j * 201) + 44-:32] = rs1_data;
			assign uop_o[(j * 201) + 12] = rs1_data_valid;
			assign uop_o[(j * 201) + 11-:5] = uop_index[j * 5+:5];
			assign uop_o[(j * 201) + 6] = first_uop_valid[j];
			assign uop_o[(j * 201) + 5] = last_uop_valid[j];
			assign uop_o[(j * 201) + 4-:3] = 'b0;
			assign uop_o[(j * 201) + 1] = pshrob_valid[j];
			assign uop_o[j * 201] = 'b0;
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
