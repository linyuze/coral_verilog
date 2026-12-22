// 原始实现  hdl/verilog/rvv/design/rvv_backend_decode_unit_ari.sv
// CoralNPU M4 | rvv_backend_decode_unit_ari | SV → Verilog
module rvv_backend_decode_unit_ari (
	inst_valid_i,
	inst_i,
	lcmd_valid_o,
	lcmd_o
);
	reg _sv2v_0;
	input wire inst_valid_i;  // 输入 指令 有效
	input wire [147:0] inst_i;  // 输入 指令
	output wire lcmd_valid_o;  // 输出 lcmd 有效
	output reg [198:0] lcmd_o;  // 输出 lcmd
	wire [5:0] inst_funct6;
	wire [0:0] inst_vm;
	wire [4:0] inst_vs2;
	wire [4:0] inst_vs1;
	wire [4:0] inst_imm;
	wire [2:0] inst_funct3;
	wire [4:0] inst_vd;
	wire [2:0] inst_nr;
	wire [4:0] vs1_opcode;
	wire [4:0] vs2_opcode;
	wire [31:0] rs1;
	wire [31:0] offset;
	wire csr_vill;
	wire [6:0] csr_vstart;
	reg [7:0] evstart;
	wire [7:0] csr_vl;
	reg [7:0] evl;
	wire [2:0] csr_sew;
	wire [2:0] csr_lmul;
	wire [2:0] reduced_lmul;
	wire csr_altfmt;
	wire [1:0] csr_mtwiden;
	wire [4:0] csr_tm;
	wire [4:0] csr_tn;
	wire [2:0] csr_tk;
	reg [3:0] emul_vd;
	reg [3:0] emul_vs2;
	reg [3:0] emul_vs1;
	reg [3:0] emul_max;
	reg [2:0] eew_vd;
	reg [2:0] eew_mt;
	reg [2:0] eew_vs2;
	reg [2:0] eew_vs1;
	reg [2:0] eew_max;
	reg valid_opi;
	reg valid_opm;
	reg valid_opf;
	wire inst_encoding_correct;
	reg check_special;
	wire check_vd_overlap_v0;
	reg check_vd_part_overlap_vs2;
	reg check_vd_part_overlap_vs1;
	reg check_vd_overlap_vs2;
	reg check_vd_overlap_vs1;
	reg check_vs2_overlap_vs1;
	reg check_vs2_part_overlap_vd_2_1;
	reg check_vs1_part_overlap_vd_2_1;
	reg check_vs2_part_overlap_vd_4_1;
	reg check_mtd_align;
	reg check_vme_vs1_align;
	reg check_vme_vs2_align;
	wire check_tm;
	wire check_tn;
	reg check_tk;
	reg isVmeAlu;
	wire check_common;
	reg check_vd_align;
	reg check_vs2_align;
	reg check_vs1_align;
	wire check_sew;
	wire check_lmul;
	reg check_vl_not_0;
	reg check_vstart_sle_vl;
	wire check_frm;
	reg [4:0] uop_vstart;
	reg [4:0] uop_index_max;
	wire force_vma_agnostic;
	wire force_vta_agnostic;
	genvar _gv_j_13;
	assign inst_funct6 = (inst_valid_i ? inst_i[109:104] : 'b0);
	assign inst_vm = (inst_valid_i ? inst_i[103] : 'b0);
	assign inst_vs2 = (inst_valid_i ? inst_i[102:98] : 'b0);
	assign vs2_opcode = (inst_valid_i ? inst_i[102:98] : 'b0);
	assign inst_vs1 = (inst_valid_i ? inst_i[97:93] : 'b0);
	assign vs1_opcode = (inst_valid_i ? inst_i[97:93] : 'b0);
	assign inst_imm = (inst_valid_i ? inst_i[97:93] : 'b0);
	assign inst_funct3 = (inst_valid_i ? inst_i[92:90] : 'b0);
	assign inst_vd = (inst_valid_i ? inst_i[89:85] : 'b0);
	assign inst_nr = (inst_valid_i ? inst_vs1[2:0] : 'b0);
	assign rs1 = (inst_valid_i ? inst_i[84-:32] : 'b0);
	assign csr_vill = (inst_valid_i ? inst_i[52] : 'b0);
	assign csr_vstart = (inst_valid_i ? inst_i[43-:7] : 'b0);
	assign csr_vl = (inst_valid_i ? inst_i[51-:8] : 'b0);
	assign csr_sew = (inst_valid_i ? inst_i[28-:3] : 3'd0);
	assign csr_lmul = (inst_valid_i ? inst_i[22-:3] : 3'd0);
	assign reduced_lmul = (inst_valid_i ? inst_i[25-:3] : 3'd0);
	assign csr_altfmt = (inst_valid_i ? inst_i[19] : 'b0);
	assign csr_mtwiden = (inst_valid_i ? inst_i[18-:2] : 'b0);
	assign csr_tm = (inst_valid_i ? inst_i[16-:14] : 'b0);
	assign csr_tn = csr_vl[4:0];
	assign csr_tk = (inst_valid_i ? inst_i[2-:3] : 'b0);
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
			OPIVV, OPIVX, OPIVI: valid_opi = inst_valid_i;
			OPMVV, OPMVX: valid_opm = inst_valid_i;
			OPFVV, OPFVF: valid_opf = inst_valid_i;
		endcase
	end
	localparam NREG1 = 3'b000;
	localparam NREG2 = 3'b001;
	localparam NREG4 = 3'b011;
	localparam NREG8 = 3'b111;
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
	localparam VFIRST = 5'b10001;
	localparam VFMACC = 6'b101100;
	localparam VFMADD = 6'b101000;
	localparam VFMAX = 6'b000110;
	localparam VFMERGE_VFMV = 6'b010111;
	localparam VFMIN = 6'b000100;
	localparam VFMSAC = 6'b101110;
	localparam VFMSUB = 6'b101010;
	localparam VFMUL = 6'b100100;
	localparam VFMV_F_S = 5'b00000;
	localparam VFMV_S_F = 5'b00000;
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
	localparam VFSLIDE1UP = 6'b001110;
	localparam VFSQRT = 5'b00000;
	localparam VFSUB = 6'b000010;
	localparam VFUNARY0 = 6'b010010;
	localparam VFUNARY1 = 6'b010011;
	localparam VFWCVTBF16 = 5'b01101;
	localparam VFWCVTFX = 5'b01011;
	localparam VFWCVTFXU = 5'b01010;
	localparam VFWMACCBF16 = 6'b111011;
	localparam VID = 5'b10001;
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
	localparam VMSBF = 5'b00001;
	localparam VMSEQ = 6'b011000;
	localparam VMSGT = 6'b011111;
	localparam VMSGTU = 6'b011110;
	localparam VMSIF = 5'b00011;
	localparam VMSLE = 6'b011101;
	localparam VMSLEU = 6'b011100;
	localparam VMSLT = 6'b011011;
	localparam VMSLTU = 6'b011010;
	localparam VMSNE = 6'b011001;
	localparam VMSOF = 5'b00010;
	localparam VMUL = 6'b100101;
	localparam VMULH = 6'b100111;
	localparam VMULHSU = 6'b100110;
	localparam VMULHU = 6'b100100;
	localparam VMUNARY0 = 6'b010100;
	localparam VMV_S_X = 5'b00000;
	localparam VMV_X_S = 5'b00000;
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
	localparam VRGATHER = 6'b001100;
	localparam VRSUB = 6'b000011;
	localparam VSADD = 6'b100001;
	localparam VSADDU = 6'b100000;
	localparam VSBC = 6'b010010;
	localparam VSEXT_VF2 = 5'b00111;
	localparam VSEXT_VF4 = 5'b00101;
	localparam VSLIDE1DOWN = 6'b001111;
	localparam VSLIDE1UP = 6'b001110;
	localparam VSLIDEDOWN = 6'b001111;
	localparam VSLIDEUP_RGATHEREI16 = 6'b001110;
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
	localparam VZEXT_VF2 = 5'b00110;
	localparam VZEXT_VF4 = 5'b00100;
	always @(*) begin
		if (_sv2v_0)
			;
		emul_vd = 4'd8;
		emul_vs2 = 4'd8;
		emul_vs1 = 4'd8;
		emul_max = 4'd8;
		uop_index_max = 'd0;
		case (inst_funct3)
			OPIVV:
				case (inst_funct6)
					VADD, VADC, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VSADDU, VSADD, VSSRL, VSSRA, VRGATHER, VSUB, VSBC, VMINU, VMIN, VMAXU, VMAX, VSSUBU, VSSUB, VSMUL_VMVNRR: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VMADC, VMSBC, VMSEQ, VMSNE, VMSLEU, VMSLE, VMSLTU, VMSLT: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VNSRL, VNSRA, VNCLIPU, VNCLIP: begin
						case (reduced_lmul)
							3'd0: uop_index_max = 5'd1;
							3'd1: uop_index_max = 5'd3;
							3'd2: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd0;
								emul_max = 4'd1;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd1;
								emul_max = 4'd2;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd2;
								emul_max = 4'd3;
							end
						endcase
					end
					VMERGE_VMV: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd1;
								emul_vs1 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd2;
								emul_vs1 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd3;
								emul_vs1 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VWREDSUMU, VWREDSUM: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd0;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd0;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd0;
								emul_max = 4'd3;
							end
						endcase
					end
					VSLIDEUP_RGATHEREI16:
						case (csr_lmul)
							3'd6:
								case (csr_sew)
									3'd0, 3'd1: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_vs1 = 4'd0;
										emul_max = 4'd0;
									end
								endcase
							3'd7: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd0:
								case (csr_sew)
									3'd0:
										case (reduced_lmul)
											3'd0: begin
												emul_vd = 4'd0;
												emul_vs2 = 4'd0;
												emul_vs1 = 4'd1;
												emul_max = 4'd1;
												uop_index_max = 5'd1;
											end
											default: begin
												emul_vd = 4'd0;
												emul_vs2 = 4'd0;
												emul_vs1 = 4'd0;
												emul_max = 4'd0;
											end
										endcase
									3'd1, 3'd2: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_vs1 = 4'd0;
										emul_max = 4'd0;
									end
								endcase
							3'd1:
								case (csr_sew)
									3'd0: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd1;
										emul_vs1 = 4'd2;
										emul_max = 4'd2;
										case (reduced_lmul)
											3'd0: uop_index_max = 5'd1;
											3'd1: uop_index_max = 5'd3;
											default: begin
												emul_vd = 4'd0;
												emul_vs2 = 4'd0;
												emul_vs1 = 4'd0;
												emul_max = 4'd0;
											end
										endcase
									end
									3'd1: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd1;
										emul_vs1 = 4'd1;
										emul_max = 4'd1;
										case (reduced_lmul)
											3'd1: uop_index_max = 5'd1;
										endcase
									end
									3'd2: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd1;
										emul_vs1 = 4'd0;
										emul_max = 4'd1;
										case (reduced_lmul)
											3'd1: uop_index_max = 5'd1;
											default: begin
												emul_vd = 4'd0;
												emul_vs2 = 4'd0;
												emul_vs1 = 4'd0;
												emul_max = 4'd0;
											end
										endcase
									end
								endcase
							3'd2:
								case (csr_sew)
									3'd0: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd2;
										emul_vs1 = 4'd3;
										emul_max = 4'd3;
										case (reduced_lmul)
											3'd0: uop_index_max = 5'd1;
											3'd1: uop_index_max = 5'd3;
											3'd2: uop_index_max = 5'd7;
											default: begin
												emul_vd = 4'd0;
												emul_vs2 = 4'd0;
												emul_vs1 = 4'd0;
												emul_max = 4'd0;
											end
										endcase
									end
									3'd1: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd2;
										emul_vs1 = 4'd2;
										emul_max = 4'd2;
										case (reduced_lmul)
											3'd1: uop_index_max = 5'd1;
											3'd2: uop_index_max = 5'd3;
										endcase
									end
									3'd2: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd2;
										emul_vs1 = 4'd1;
										emul_max = 4'd2;
										case (reduced_lmul)
											3'd1: uop_index_max = 5'd1;
											3'd2: uop_index_max = 5'd3;
											default: begin
												emul_vd = 4'd0;
												emul_vs2 = 4'd0;
												emul_vs1 = 4'd0;
												emul_max = 4'd0;
											end
										endcase
									end
								endcase
							3'd3: begin
								case (csr_sew)
									3'd1: begin
										emul_vd = 4'd3;
										emul_vs2 = 4'd3;
										emul_vs1 = 4'd3;
										emul_max = 4'd3;
									end
									3'd2: begin
										emul_vd = 4'd3;
										emul_vs2 = 4'd3;
										emul_vs1 = 4'd2;
										emul_max = 4'd3;
									end
								endcase
								case (reduced_lmul)
									3'd1: uop_index_max = 5'd1;
									3'd2: uop_index_max = 5'd3;
									3'd3: uop_index_max = 5'd7;
									default: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_vs1 = 4'd0;
										emul_max = 4'd0;
									end
								endcase
							end
						endcase
					VTXMMXTVV:
						case (1'b1)
							(csr_sew == 3'd1) && (csr_lmul == 3'd1), (csr_sew == 3'd0) && (csr_lmul == 3'd0): begin
								uop_index_max = 5'd3;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd2;
								emul_max = 4'd2;
							end
						endcase
				endcase
			OPIVX:
				case (inst_funct6)
					VADD, VADC, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VSADDU, VSADD, VSSRL, VSSRA, VRGATHER, VSUB, VSBC, VMINU, VMIN, VMAXU, VMAX, VSSUBU, VSSUB, VRSUB, VSLIDEDOWN, VSMUL_VMVNRR, VSLIDEUP_RGATHEREI16: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VMADC, VMSBC, VMSEQ, VMSNE, VMSLEU, VMSLE, VMSLTU, VMSLT, VMSGTU, VMSGT: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VNSRL, VNSRA, VNCLIPU, VNCLIP: begin
						case (reduced_lmul)
							3'd0: uop_index_max = 5'd1;
							3'd1: uop_index_max = 5'd3;
							3'd2: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VMERGE_VMV: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
				endcase
			OPIVI:
				case (inst_funct6)
					VADD, VADC, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VSADDU, VSADD, VSSRL, VSSRA, VRGATHER, VRSUB, VSLIDEDOWN, VSLIDEUP_RGATHEREI16: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VMADC, VMSEQ, VMSNE, VMSLEU, VMSLE, VMSGTU, VMSGT: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VNSRL, VNSRA, VNCLIPU, VNCLIP: begin
						case (reduced_lmul)
							3'd0: uop_index_max = 5'd1;
							3'd1: uop_index_max = 5'd3;
							3'd2: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VMERGE_VMV: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VSMUL_VMVNRR:
						case (inst_nr)
							NREG1: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							NREG2: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
								uop_index_max = 5'd1;
							end
							NREG4: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
								uop_index_max = 5'd3;
							end
							NREG8: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
								uop_index_max = 5'd7;
							end
						endcase
				endcase
			OPMVV:
				case (inst_funct6)
					VWADDU, VWSUBU, VWADD, VWSUB, VWMUL, VWMULU, VWMULSU, VWMACCU, VWMACC, VWMACCSU: begin
						case (reduced_lmul)
							3'd0: uop_index_max = 5'd1;
							3'd1: uop_index_max = 5'd3;
							3'd2: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd0: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd1;
							end
							3'd1: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd1;
								emul_max = 4'd2;
							end
							3'd2: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd2;
								emul_max = 4'd3;
							end
						endcase
					end
					VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W: begin
						case (reduced_lmul)
							3'd0: uop_index_max = 5'd1;
							3'd1: uop_index_max = 5'd3;
							3'd2: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd0: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd0;
								emul_max = 4'd1;
							end
							3'd1: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd1;
								emul_max = 4'd2;
							end
							3'd2: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd2;
								emul_max = 4'd3;
							end
						endcase
					end
					VXUNARY0:
						case (vs1_opcode)
							VZEXT_VF2, VSEXT_VF2: begin
								case (reduced_lmul)
									3'd1: uop_index_max = 5'd1;
									3'd2: uop_index_max = 5'd3;
									3'd3: uop_index_max = 5'd7;
								endcase
								case (csr_lmul)
									3'd7, 3'd0: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_max = 4'd0;
									end
									3'd1: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd0;
										emul_max = 4'd1;
									end
									3'd2: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd1;
										emul_max = 4'd2;
									end
									3'd3: begin
										emul_vd = 4'd3;
										emul_vs2 = 4'd2;
										emul_max = 4'd3;
									end
								endcase
							end
							VZEXT_VF4, VSEXT_VF4: begin
								case (reduced_lmul)
									3'd1: uop_index_max = 5'd1;
									3'd2: uop_index_max = 5'd3;
									3'd3: uop_index_max = 5'd7;
								endcase
								case (csr_lmul)
									3'd0: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_max = 4'd0;
									end
									3'd1: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd0;
										emul_max = 4'd1;
									end
									3'd2: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd0;
										emul_max = 4'd2;
									end
									3'd3: begin
										emul_vd = 4'd3;
										emul_vs2 = 4'd1;
										emul_max = 4'd3;
									end
								endcase
							end
						endcase
					VMUL, VMULH, VMULHU, VMULHSU, VDIVU, VDIV, VREMU, VREM, VMACC, VNMSAC, VMADD, VNMSUB, VAADDU, VAADD, VASUBU, VASUB: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VREDSUM, VREDMAXU, VREDMAX, VREDMINU, VREDMIN, VREDAND, VREDOR, VREDXOR: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd0;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd0;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd0;
								emul_max = 4'd3;
							end
						endcase
					end
					VMAND, VMNAND, VMANDN, VMXOR, VMOR, VMNOR, VMORN, VMXNOR: begin
						emul_vd = 4'd0;
						emul_vs2 = 4'd0;
						emul_vs1 = 4'd0;
						emul_max = 4'd0;
					end
					VWRXUNARY0:
						case (vs1_opcode)
							VCPOP, VFIRST, VMV_X_S: begin
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
						endcase
					VMUNARY0:
						case (vs1_opcode)
							VMSBF, VMSIF, VMSOF: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							VIOTA: begin
								case (reduced_lmul)
									3'd1: uop_index_max = 5'd1;
									3'd2: uop_index_max = 5'd3;
									3'd3: uop_index_max = 5'd7;
								endcase
								case (csr_lmul)
									3'd6, 3'd7, 3'd0: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_max = 4'd0;
									end
									3'd1: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd0;
										emul_max = 4'd1;
									end
									3'd2: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd0;
										emul_max = 4'd2;
									end
									3'd3: begin
										emul_vd = 4'd3;
										emul_vs2 = 4'd0;
										emul_max = 4'd3;
									end
								endcase
							end
							VID: begin
								case (reduced_lmul)
									3'd1: uop_index_max = 5'd1;
									3'd2: uop_index_max = 5'd3;
									3'd3: uop_index_max = 5'd7;
								endcase
								case (csr_lmul)
									3'd6, 3'd7, 3'd0: begin
										emul_vd = 4'd0;
										emul_max = 4'd0;
									end
									3'd1: begin
										emul_vd = 4'd1;
										emul_max = 4'd1;
									end
									3'd2: begin
										emul_vd = 4'd2;
										emul_max = 4'd2;
									end
									3'd3: begin
										emul_vd = 4'd3;
										emul_max = 4'd3;
									end
								endcase
							end
						endcase
					VCOMPRESS_VTMVTV: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd0;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd0;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd0;
								emul_max = 4'd3;
							end
						endcase
					end
				endcase
			OPMVX:
				case (inst_funct6)
					VWADDU, VWSUBU, VWADD, VWSUB, VWMUL, VWMULU, VWMULSU, VWMACCU, VWMACC, VWMACCSU: begin
						case (reduced_lmul)
							3'd0: uop_index_max = 5'd1;
							3'd1: uop_index_max = 5'd3;
							3'd2: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd0: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd0;
								emul_max = 4'd1;
							end
							3'd1: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd1;
								emul_max = 4'd2;
							end
							3'd2: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd2;
								emul_max = 4'd3;
							end
						endcase
					end
					VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W: begin
						case (reduced_lmul)
							3'd0: uop_index_max = 5'd1;
							3'd1: uop_index_max = 5'd3;
							3'd2: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd0: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd1: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd2: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VMUL, VMULH, VMULHU, VMULHSU, VDIVU, VDIV, VREMU, VREM, VMACC, VNMSAC, VMADD, VNMSUB, VAADDU, VAADD, VASUBU, VASUB: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VWMACCUS: begin
						case (reduced_lmul)
							3'd0: uop_index_max = 5'd1;
							3'd1: uop_index_max = 5'd3;
							3'd2: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd0: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd0;
								emul_max = 4'd1;
							end
							3'd1: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd1;
								emul_max = 4'd2;
							end
							3'd2: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd2;
								emul_max = 4'd3;
							end
						endcase
					end
					VREDSUM, VREDMAXU, VREDMAX, VREDMINU, VREDMIN, VREDAND, VREDOR, VREDXOR: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd0;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd0;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd0;
								emul_max = 4'd3;
							end
						endcase
					end
					VWRXUNARY0:
						if (vs2_opcode == VMV_S_X) begin
							emul_vd = 4'd0;
							emul_max = 4'd0;
						end
						else if (vs2_opcode == VTMVVT)
							case (csr_lmul)
								3'd6, 3'd7, 3'd0:
									if (csr_sew == 3'd0) begin
										emul_vd = 4'd0;
										emul_max = 4'd0;
									end
								3'd1:
									if (csr_sew == 3'd1) begin
										emul_vd = 4'd1;
										emul_max = 4'd1;
										uop_index_max = 5'd1;
									end
								3'd2:
									if (csr_sew == 3'd2) begin
										emul_vd = 4'd2;
										emul_max = 4'd2;
										uop_index_max = 5'd3;
									end
							endcase
						else if (vs2_opcode == VTZERO)
							case (csr_sew)
								3'd0, 3'd1, 3'd2: emul_max = 4'd0;
							endcase
					VSLIDE1UP, VSLIDE1DOWN: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VCOMPRESS_VTMVTV:
						case (csr_lmul)
							3'd6, 3'd7, 3'd0:
								if (csr_sew == 3'd0) begin
									emul_vs2 = 4'd0;
									emul_max = 4'd0;
								end
							3'd1:
								if (csr_sew == 3'd1) begin
									uop_index_max = 5'd1;
									emul_vs2 = 4'd1;
									emul_max = 4'd1;
								end
							3'd2:
								if (csr_sew == 3'd2) begin
									uop_index_max = 5'd3;
									emul_vs2 = 4'd2;
									emul_max = 4'd2;
								end
						endcase
				endcase
			OPFVV:
				case (inst_funct6)
					VFADD, VFSUB, VFMUL, VFDIV, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB, VFMIN, VFMAX, VFSGNJ, VFSGNJN, VFSGNJX: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VFUNARY1: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (vs1_opcode)
							VFSQRT, VFRSQRT7, VFREC7, VFCLASS:
								case (csr_lmul)
									3'd6, 3'd7, 3'd0: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_max = 4'd0;
									end
									3'd1: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd1;
										emul_max = 4'd1;
									end
									3'd2: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd2;
										emul_max = 4'd2;
									end
									3'd3: begin
										emul_vd = 4'd3;
										emul_vs2 = 4'd3;
										emul_max = 4'd3;
									end
								endcase
						endcase
					end
					VMFEQ, VMFNE, VMFLT, VMFLE: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VFUNARY0:
						case (vs1_opcode)
							VFNCVTBF16: begin
								case (reduced_lmul)
									3'd0: uop_index_max = 5'd1;
									3'd1: uop_index_max = 5'd3;
									3'd2: uop_index_max = 5'd7;
								endcase
								case (csr_lmul)
									3'd6, 3'd7: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_max = 4'd0;
									end
									3'd0: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd1;
										emul_max = 4'd1;
									end
									3'd1: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd2;
										emul_max = 4'd2;
									end
									3'd2: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd3;
										emul_max = 4'd3;
									end
								endcase
							end
							VFWCVTBF16: begin
								case (reduced_lmul)
									3'd0: uop_index_max = 5'd1;
									3'd1: uop_index_max = 5'd3;
									3'd2: uop_index_max = 5'd7;
								endcase
								case (csr_lmul)
									3'd6, 3'd7: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_max = 4'd0;
									end
									3'd0: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd0;
										emul_max = 4'd1;
									end
									3'd1: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd1;
										emul_max = 4'd2;
									end
									3'd2: begin
										emul_vd = 4'd3;
										emul_vs2 = 4'd2;
										emul_max = 4'd3;
									end
								endcase
							end
							VFCVT_XUFV, VFCVT_XFV, VFCVT_RTZXUFV, VFCVT_RTZXFV, VFCVT_FXUV, VFCVT_FXV: begin
								case (reduced_lmul)
									3'd1: uop_index_max = 5'd1;
									3'd2: uop_index_max = 5'd3;
									3'd3: uop_index_max = 5'd7;
								endcase
								case (csr_lmul)
									3'd6, 3'd7, 3'd0: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_max = 4'd0;
									end
									3'd1: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd1;
										emul_max = 4'd1;
									end
									3'd2: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd2;
										emul_max = 4'd2;
									end
									3'd3: begin
										emul_vd = 4'd3;
										emul_vs2 = 4'd3;
										emul_max = 4'd3;
									end
								endcase
							end
							VFWCVTFXU, VFWCVTFX: begin
								case (reduced_lmul)
									3'd0: uop_index_max = 5'd1;
									3'd1: uop_index_max = 5'd3;
									3'd2: uop_index_max = 5'd7;
								endcase
								case (csr_lmul)
									3'd6, 3'd7: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_max = 4'd0;
									end
									3'd0: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd0;
										emul_max = 4'd1;
									end
									3'd1: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd1;
										emul_max = 4'd2;
									end
									3'd2: begin
										emul_vd = 4'd3;
										emul_vs2 = 4'd2;
										emul_max = 4'd3;
									end
								endcase
							end
							VFNCVTXUF, VFNCVTXF, VFNCVTRTZXUF, VFNCVTRTZXF: begin
								case (reduced_lmul)
									3'd0: uop_index_max = 5'd1;
									3'd1: uop_index_max = 5'd3;
									3'd2: uop_index_max = 5'd7;
								endcase
								case (csr_lmul)
									3'd6, 3'd7: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd0;
										emul_max = 4'd0;
									end
									3'd0: begin
										emul_vd = 4'd0;
										emul_vs2 = 4'd1;
										emul_max = 4'd1;
									end
									3'd1: begin
										emul_vd = 4'd1;
										emul_vs2 = 4'd2;
										emul_max = 4'd2;
									end
									3'd2: begin
										emul_vd = 4'd2;
										emul_vs2 = 4'd3;
										emul_max = 4'd3;
									end
								endcase
							end
						endcase
					VFREDOSUM, VFREDUSUM, VFREDMAX, VFREDMIN: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd0;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd0;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd3;
								emul_vs1 = 4'd0;
								emul_max = 4'd3;
							end
						endcase
					end
					VWRFUNARY0:
						if (vs1_opcode == VFMV_F_S) begin
							emul_vs2 = 4'd0;
							emul_max = 4'd0;
						end
					VFWMACCBF16: begin
						case (reduced_lmul)
							3'd0: uop_index_max = 5'd1;
							3'd1: uop_index_max = 5'd3;
							3'd2: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd0;
							end
							3'd0: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd0;
								emul_vs1 = 4'd0;
								emul_max = 4'd1;
							end
							3'd1: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd1;
								emul_vs1 = 4'd1;
								emul_max = 4'd2;
							end
							3'd2: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd2;
								emul_max = 4'd3;
							end
						endcase
					end
					VTXMMXTVV:
						case (1'b1)
							(csr_sew == 3'd1) && (csr_lmul == 3'd1), (csr_sew == 3'd2) && (csr_lmul == 3'd2): begin
								uop_index_max = 5'd3;
								emul_vs2 = 4'd2;
								emul_vs1 = 4'd2;
								emul_max = 4'd2;
							end
						endcase
				endcase
			OPFVF:
				case (inst_funct6)
					VFADD, VFSUB, VFRSUB, VFMUL, VFDIV, VFRDIV, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB, VFMIN, VFMAX, VFSGNJ, VFSGNJN, VFSGNJX, VFSLIDE1UP, VFSLIDE1DOWN: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VFMERGE_VFMV: begin
						case (reduced_lmul)
							3'd1: uop_index_max = 5'd1;
							3'd2: uop_index_max = 5'd3;
							3'd3: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7, 3'd0: begin
								emul_vd = 4'd0;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd1: begin
								emul_vd = 4'd1;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd1;
								emul_max = 4'd1;
							end
							3'd2: begin
								emul_vd = 4'd2;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd2;
								emul_max = 4'd2;
							end
							3'd3: begin
								emul_vd = 4'd3;
								if (inst_vm == 'b0)
									emul_vs2 = 4'd3;
								emul_max = 4'd3;
							end
						endcase
					end
					VWRFUNARY0:
						if (vs2_opcode == VFMV_S_F) begin
							emul_vd = 4'd0;
							emul_max = 4'd0;
						end
					VFWMACCBF16: begin
						case (reduced_lmul)
							3'd0: uop_index_max = 5'd1;
							3'd1: uop_index_max = 5'd3;
							3'd2: uop_index_max = 5'd7;
						endcase
						case (csr_lmul)
							3'd6, 3'd7: begin
								emul_vd = 4'd0;
								emul_vs2 = 4'd0;
								emul_max = 4'd0;
							end
							3'd0: begin
								emul_vd = 4'd1;
								emul_vs2 = 4'd0;
								emul_max = 4'd1;
							end
							3'd1: begin
								emul_vd = 4'd2;
								emul_vs2 = 4'd1;
								emul_max = 4'd2;
							end
							3'd2: begin
								emul_vd = 4'd3;
								emul_vs2 = 4'd2;
								emul_max = 4'd3;
							end
						endcase
					end
				endcase
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		eew_mt = 3'd0;
		eew_vd = 3'd0;
		eew_vs2 = 3'd0;
		eew_vs1 = 3'd0;
		eew_max = 3'd0;
		case (1'b1)
			valid_opi:
				case (inst_funct6)
					VADD, VSUB, VRSUB, VADC, VSBC, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VSADDU, VSADD, VSSRL, VSSRA, VMINU, VMIN, VMAXU, VMAX, VSSUBU, VSSUB, VSMUL_VMVNRR, VSLIDEDOWN, VRGATHER:
						case (csr_sew)
							3'd0: begin
								eew_vd = 3'd2;
								eew_vs2 = 3'd2;
								if (inst_funct3 == OPIVV)
									eew_vs1 = 3'd2;
								eew_max = 3'd2;
							end
							3'd1: begin
								eew_vd = 3'd3;
								eew_vs2 = 3'd3;
								if (inst_funct3 == OPIVV)
									eew_vs1 = 3'd3;
								eew_max = 3'd3;
							end
							3'd2: begin
								eew_vd = 3'd4;
								eew_vs2 = 3'd4;
								if (inst_funct3 == OPIVV)
									eew_vs1 = 3'd4;
								eew_max = 3'd4;
							end
						endcase
					VMADC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT:
						case (csr_sew)
							3'd0: begin
								eew_vd = 3'd1;
								eew_vs2 = 3'd2;
								if (inst_funct3 == OPIVV)
									eew_vs1 = 3'd2;
								eew_max = 3'd2;
							end
							3'd1: begin
								eew_vd = 3'd1;
								eew_vs2 = 3'd3;
								if (inst_funct3 == OPIVV)
									eew_vs1 = 3'd3;
								eew_max = 3'd3;
							end
							3'd2: begin
								eew_vd = 3'd1;
								eew_vs2 = 3'd4;
								if (inst_funct3 == OPIVV)
									eew_vs1 = 3'd4;
								eew_max = 3'd4;
							end
						endcase
					VNSRL, VNSRA, VNCLIPU, VNCLIP:
						case (csr_sew)
							3'd0: begin
								eew_vd = 3'd2;
								eew_vs2 = 3'd3;
								if (inst_funct3 == OPIVV)
									eew_vs1 = 3'd2;
								eew_max = 3'd3;
							end
							3'd1: begin
								eew_vd = 3'd3;
								eew_vs2 = 3'd4;
								if (inst_funct3 == OPIVV)
									eew_vs1 = 3'd3;
								eew_max = 3'd4;
							end
						endcase
					VMERGE_VMV:
						case (csr_sew)
							3'd0: begin
								eew_vd = 3'd2;
								if (inst_vm == 'b0)
									eew_vs2 = 3'd2;
								if (inst_funct3 == OPIVV)
									eew_vs1 = 3'd2;
								eew_max = 3'd2;
							end
							3'd1: begin
								eew_vd = 3'd3;
								if (inst_vm == 'b0)
									eew_vs2 = 3'd3;
								if (inst_funct3 == OPIVV)
									eew_vs1 = 3'd3;
								eew_max = 3'd3;
							end
							3'd2: begin
								eew_vd = 3'd4;
								if (inst_vm == 'b0)
									eew_vs2 = 3'd4;
								if (inst_funct3 == OPIVV)
									eew_vs1 = 3'd4;
								eew_max = 3'd4;
							end
						endcase
					VWREDSUMU, VWREDSUM:
						case (csr_sew)
							3'd0: begin
								eew_vd = 3'd3;
								eew_vs2 = 3'd2;
								eew_vs1 = 3'd3;
								eew_max = 3'd3;
							end
							3'd1: begin
								eew_vd = 3'd4;
								eew_vs2 = 3'd3;
								eew_vs1 = 3'd4;
								eew_max = 3'd4;
							end
						endcase
					VSLIDEUP_RGATHEREI16:
						case (inst_funct3)
							OPIVV:
								case (csr_sew)
									3'd0: begin
										eew_vd = 3'd2;
										eew_vs2 = 3'd2;
										eew_vs1 = 3'd3;
										eew_max = 3'd3;
									end
									3'd1: begin
										eew_vd = 3'd3;
										eew_vs2 = 3'd3;
										eew_vs1 = 3'd3;
										eew_max = 3'd3;
									end
									3'd2: begin
										eew_vd = 3'd4;
										eew_vs2 = 3'd4;
										eew_vs1 = 3'd3;
										eew_max = 3'd4;
									end
								endcase
							OPIVX, OPIVI:
								case (csr_sew)
									3'd0: begin
										eew_vd = 3'd2;
										eew_vs2 = 3'd2;
										eew_max = 3'd2;
									end
									3'd1: begin
										eew_vd = 3'd3;
										eew_vs2 = 3'd3;
										eew_max = 3'd3;
									end
									3'd2: begin
										eew_vd = 3'd4;
										eew_vs2 = 3'd4;
										eew_max = 3'd4;
									end
								endcase
						endcase
					VTXMMXTVV:
						case (inst_funct3)
							OPIVV:
								case ({csr_sew, csr_mtwiden})
									5'h03: begin
										eew_mt = 3'd4;
										eew_vs2 = 3'd2;
										eew_vs1 = 3'd2;
										eew_max = 3'd4;
									end
									5'h06: begin
										eew_mt = 3'd4;
										eew_vs2 = 3'd3;
										eew_vs1 = 3'd3;
										eew_max = 3'd4;
									end
								endcase
						endcase
				endcase
			valid_opm:
				case (inst_funct6)
					VWADDU, VWSUBU, VWADD, VWSUB, VWMUL, VWMULU, VWMULSU, VWMACCU, VWMACC, VWMACCSU:
						case (csr_sew)
							3'd0: begin
								eew_vd = 3'd3;
								eew_vs2 = 3'd2;
								if (inst_funct3 == OPMVV)
									eew_vs1 = 3'd2;
								eew_max = 3'd3;
							end
							3'd1: begin
								eew_vd = 3'd4;
								eew_vs2 = 3'd3;
								if (inst_funct3 == OPMVV)
									eew_vs1 = 3'd3;
								eew_max = 3'd4;
							end
						endcase
					VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W:
						case (csr_sew)
							3'd0: begin
								eew_vd = 3'd3;
								eew_vs2 = 3'd3;
								if (inst_funct3 == OPMVV)
									eew_vs1 = 3'd2;
								eew_max = 3'd3;
							end
							3'd1: begin
								eew_vd = 3'd4;
								eew_vs2 = 3'd4;
								if (inst_funct3 == OPMVV)
									eew_vs1 = 3'd3;
								eew_max = 3'd4;
							end
						endcase
					VXUNARY0:
						case (vs1_opcode)
							VZEXT_VF2, VSEXT_VF2:
								case (csr_sew)
									3'd1: begin
										eew_vd = 3'd3;
										eew_vs2 = 3'd2;
										eew_max = 3'd3;
									end
									3'd2: begin
										eew_vd = 3'd4;
										eew_vs2 = 3'd3;
										eew_max = 3'd4;
									end
								endcase
							VZEXT_VF4, VSEXT_VF4:
								case (csr_sew)
									3'd2: begin
										eew_vd = 3'd4;
										eew_vs2 = 3'd2;
										eew_max = 3'd4;
									end
								endcase
						endcase
					VMUL, VMULH, VMULHU, VMULHSU, VDIVU, VDIV, VREMU, VREM, VMACC, VNMSAC, VMADD, VNMSUB, VAADDU, VAADD, VASUBU, VASUB, VREDSUM, VREDMAXU, VREDMAX, VREDMINU, VREDMIN, VREDAND, VREDOR, VREDXOR, VSLIDE1UP, VSLIDE1DOWN:
						case (csr_sew)
							3'd0: begin
								eew_vd = 3'd2;
								eew_vs2 = 3'd2;
								if (inst_funct3 == OPMVV)
									eew_vs1 = 3'd2;
								eew_max = 3'd2;
							end
							3'd1: begin
								eew_vd = 3'd3;
								eew_vs2 = 3'd3;
								if (inst_funct3 == OPMVV)
									eew_vs1 = 3'd3;
								eew_max = 3'd3;
							end
							3'd2: begin
								eew_vd = 3'd4;
								eew_vs2 = 3'd4;
								if (inst_funct3 == OPMVV)
									eew_vs1 = 3'd4;
								eew_max = 3'd4;
							end
						endcase
					VWMACCUS:
						case (csr_sew)
							3'd0: begin
								eew_vd = 3'd3;
								eew_vs2 = 3'd2;
								eew_max = 3'd3;
							end
							3'd1: begin
								eew_vd = 3'd4;
								eew_vs2 = 3'd3;
								eew_max = 3'd4;
							end
						endcase
					VMAND, VMNAND, VMANDN, VMXOR, VMOR, VMNOR, VMORN, VMXNOR:
						case (csr_sew)
							3'd0, 3'd1, 3'd2: begin
								eew_vd = 3'd1;
								eew_vs2 = 3'd1;
								eew_vs1 = 3'd1;
								eew_max = 3'd1;
							end
						endcase
					VWRXUNARY0:
						case (inst_funct3)
							OPMVV:
								case (vs1_opcode)
									VCPOP, VFIRST, VMV_X_S:
										case (csr_sew)
											3'd0: begin
												eew_vs2 = 3'd2;
												eew_max = 3'd2;
											end
											3'd1: begin
												eew_vs2 = 3'd3;
												eew_max = 3'd3;
											end
											3'd2: begin
												eew_vs2 = 3'd4;
												eew_max = 3'd4;
											end
										endcase
								endcase
							OPMVX:
								if (vs2_opcode == VMV_S_X)
									case (csr_sew)
										3'd0: begin
											eew_vd = 3'd2;
											eew_max = 3'd2;
										end
										3'd1: begin
											eew_vd = 3'd3;
											eew_max = 3'd3;
										end
										3'd2: begin
											eew_vd = 3'd4;
											eew_max = 3'd4;
										end
									endcase
								else if (vs2_opcode == VTMVVT)
									case (csr_sew)
										3'd0: begin
											eew_mt = 3'd2;
											eew_vd = 3'd2;
											eew_max = 3'd2;
										end
										3'd1: begin
											eew_mt = 3'd3;
											eew_vd = 3'd3;
											eew_max = 3'd3;
										end
										3'd2: begin
											eew_mt = 3'd4;
											eew_vd = 3'd4;
											eew_max = 3'd4;
										end
									endcase
								else if (vs2_opcode == VTZERO)
									case ({csr_sew, csr_mtwiden})
										5'h01: begin
											eew_mt = 3'd2;
											eew_max = 3'd2;
										end
										5'h02, 5'h05: begin
											eew_mt = 3'd3;
											eew_max = 3'd3;
										end
										5'h03, 5'h06, 5'h09: begin
											eew_mt = 3'd4;
											eew_max = 3'd4;
										end
									endcase
						endcase
					VMUNARY0:
						case (inst_funct3)
							OPMVV:
								case (vs1_opcode)
									VMSBF, VMSIF, VMSOF:
										case (csr_sew)
											3'd0, 3'd1, 3'd2: begin
												eew_vd = 3'd1;
												eew_vs2 = 3'd1;
												eew_max = 3'd1;
											end
										endcase
									VIOTA:
										case (csr_sew)
											3'd0: begin
												eew_vd = 3'd2;
												eew_vs2 = 3'd1;
												eew_max = 3'd2;
											end
											3'd1: begin
												eew_vd = 3'd3;
												eew_vs2 = 3'd1;
												eew_max = 3'd3;
											end
											3'd2: begin
												eew_vd = 3'd4;
												eew_vs2 = 3'd1;
												eew_max = 3'd4;
											end
										endcase
									VID:
										case (csr_sew)
											3'd0: begin
												eew_vd = 3'd2;
												eew_max = 3'd2;
											end
											3'd1: begin
												eew_vd = 3'd3;
												eew_max = 3'd3;
											end
											3'd2: begin
												eew_vd = 3'd4;
												eew_max = 3'd4;
											end
										endcase
								endcase
						endcase
					VCOMPRESS_VTMVTV:
						case (inst_funct3)
							OPMVV:
								case (csr_sew)
									3'd0: begin
										eew_vd = 3'd2;
										eew_vs2 = 3'd2;
										eew_vs1 = 3'd1;
										eew_max = 3'd2;
									end
									3'd1: begin
										eew_vd = 3'd3;
										eew_vs2 = 3'd3;
										eew_vs1 = 3'd1;
										eew_max = 3'd3;
									end
									3'd2: begin
										eew_vd = 3'd4;
										eew_vs2 = 3'd4;
										eew_vs1 = 3'd1;
										eew_max = 3'd4;
									end
								endcase
							OPMVX:
								case (csr_sew)
									3'd0: begin
										eew_mt = 3'd2;
										eew_vs2 = 3'd2;
										eew_max = 3'd2;
									end
									3'd1: begin
										eew_mt = 3'd3;
										eew_vs2 = 3'd3;
										eew_max = 3'd3;
									end
									3'd2: begin
										eew_mt = 3'd4;
										eew_vs2 = 3'd4;
										eew_max = 3'd4;
									end
								endcase
						endcase
				endcase
			valid_opf:
				case (inst_funct6)
					VFWMACCBF16:
						case (csr_sew)
							3'd1: begin
								eew_vd = 3'd4;
								eew_vs2 = 3'd3;
								if (inst_funct3 == OPFVV)
									eew_vs1 = 3'd3;
								eew_max = 3'd4;
							end
						endcase
					VFADD, VFSUB, VFRSUB, VFMUL, VFDIV, VFRDIV, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB, VFMIN, VFMAX, VFSGNJ, VFSGNJN, VFSGNJX, VFREDOSUM, VFREDUSUM, VFREDMAX, VFREDMIN, VFSLIDE1UP, VFSLIDE1DOWN:
						case (csr_sew)
							3'd2: begin
								eew_vd = 3'd4;
								eew_vs2 = 3'd4;
								if (inst_funct3 == OPFVV)
									eew_vs1 = 3'd4;
								eew_max = 3'd4;
							end
						endcase
					VFUNARY1:
						case (vs1_opcode)
							VFSQRT, VFRSQRT7, VFREC7, VFCLASS:
								case (csr_sew)
									3'd2: begin
										eew_vd = 3'd4;
										eew_vs2 = 3'd4;
										eew_max = 3'd4;
									end
								endcase
						endcase
					VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE:
						case (csr_sew)
							3'd2: begin
								eew_vd = 3'd1;
								eew_vs2 = 3'd4;
								if (inst_funct3 == OPFVV)
									eew_vs1 = 3'd4;
								eew_max = 3'd4;
							end
						endcase
					VFMERGE_VFMV:
						case (csr_sew)
							3'd2: begin
								eew_vd = 3'd4;
								if (inst_vm == 'b0)
									eew_vs2 = 3'd4;
								eew_max = 3'd4;
							end
						endcase
					VFUNARY0:
						case (vs1_opcode)
							VFNCVTBF16:
								case (csr_sew)
									3'd1: begin
										eew_vd = 3'd3;
										eew_vs2 = 3'd4;
										eew_max = 3'd4;
									end
								endcase
							VFWCVTBF16:
								case (csr_sew)
									3'd1: begin
										eew_vd = 3'd4;
										eew_vs2 = 3'd3;
										eew_max = 3'd4;
									end
								endcase
							VFCVT_XUFV, VFCVT_XFV, VFCVT_RTZXUFV, VFCVT_RTZXFV, VFCVT_FXUV, VFCVT_FXV:
								case (csr_sew)
									3'd2: begin
										eew_vd = 3'd4;
										eew_vs2 = 3'd4;
										eew_max = 3'd4;
									end
								endcase
							VFWCVTFXU, VFWCVTFX:
								case (csr_sew)
									3'd1: begin
										eew_vd = 3'd4;
										eew_vs2 = 3'd3;
										eew_max = 3'd4;
									end
								endcase
							VFNCVTXUF, VFNCVTXF, VFNCVTRTZXUF, VFNCVTRTZXF:
								case (csr_sew)
									3'd1: begin
										eew_vd = 3'd3;
										eew_vs2 = 3'd4;
										eew_max = 3'd4;
									end
								endcase
						endcase
					VWRFUNARY0:
						case (csr_sew)
							3'd2: begin
								if (inst_funct3 == OPFVV)
									eew_vs2 = 3'd4;
								else
									eew_vd = 3'd4;
								eew_max = 3'd4;
							end
						endcase
					VTXMMXTVV:
						case (inst_funct3)
							OPFVV:
								case ({csr_sew, csr_mtwiden, csr_altfmt})
									6'h0d: begin
										eew_mt = 3'd4;
										eew_vs2 = 3'd3;
										eew_vs1 = 3'd3;
										eew_max = 3'd4;
									end
									6'h12: begin
										eew_mt = 3'd4;
										eew_vs2 = 3'd4;
										eew_vs1 = 3'd4;
										eew_max = 3'd4;
									end
								endcase
						endcase
				endcase
		endcase
	end
	assign inst_encoding_correct = (check_special & check_common) & inst_valid_i;
	assign check_vd_overlap_v0 = ((inst_vm == 1'b0) & (inst_vd != 'b0)) | (inst_vm == 1'b1);
	always @(*) begin
		if (_sv2v_0)
			;
		check_vd_part_overlap_vs2 = 'b0;
		case (emul_vs2)
			4'd0: check_vd_part_overlap_vs2 = 1'b1;
			4'd1: check_vd_part_overlap_vs2 = !((inst_vd[0] != 'b0) & (inst_vd[4:1] == inst_vs2[4:1]));
			4'd2: check_vd_part_overlap_vs2 = !((inst_vd[1:0] != 'b0) & (inst_vd[4:2] == inst_vs2[4:2]));
			4'd3: check_vd_part_overlap_vs2 = !((inst_vd[2:0] != 'b0) & (inst_vd[4:3] == inst_vs2[4:3]));
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		check_vd_part_overlap_vs1 = 'b0;
		case (emul_vs1)
			4'd0: check_vd_part_overlap_vs1 = 1'b1;
			4'd1: check_vd_part_overlap_vs1 = !((inst_vd[0] != 'b0) & (inst_vd[4:1] == inst_vs1[4:1]));
			4'd2: check_vd_part_overlap_vs1 = !((inst_vd[1:0] != 'b0) & (inst_vd[4:2] == inst_vs1[4:2]));
			4'd3: check_vd_part_overlap_vs1 = !((inst_vd[2:0] != 'b0) & (inst_vd[4:3] == inst_vs1[4:3]));
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		if ((emul_vd == 4'd3) | (emul_vs2 == 4'd3))
			check_vd_overlap_vs2 = inst_vd[4:3] != inst_vs2[4:3];
		else if ((emul_vd == 4'd2) | (emul_vs2 == 4'd2))
			check_vd_overlap_vs2 = inst_vd[4:2] != inst_vs2[4:2];
		else if ((emul_vd == 4'd1) | (emul_vs2 == 4'd1))
			check_vd_overlap_vs2 = inst_vd[4:1] != inst_vs2[4:1];
		else if ((emul_vd == 4'd0) | (emul_vs2 == 4'd0))
			check_vd_overlap_vs2 = inst_vd != inst_vs2;
		else
			check_vd_overlap_vs2 = 'b0;
	end
	always @(*) begin
		if (_sv2v_0)
			;
		if ((emul_vd == 4'd3) | (emul_vs1 == 4'd3))
			check_vd_overlap_vs1 = inst_vd[4:3] != inst_vs1[4:3];
		else if ((emul_vd == 4'd2) | (emul_vs1 == 4'd2))
			check_vd_overlap_vs1 = inst_vd[4:2] != inst_vs1[4:2];
		else if ((emul_vd == 4'd1) | (emul_vs1 == 4'd1))
			check_vd_overlap_vs1 = inst_vd[4:1] != inst_vs1[4:1];
		else if ((emul_vd == 4'd0) | (emul_vs1 == 4'd0))
			check_vd_overlap_vs1 = inst_vd != inst_vs1;
		else
			check_vd_overlap_vs1 = 'b0;
	end
	always @(*) begin
		if (_sv2v_0)
			;
		if ((emul_vs2 == 4'd3) | (emul_vs1 == 4'd3))
			check_vs2_overlap_vs1 = inst_vs2[4:3] != inst_vs1[4:3];
		else if ((emul_vs2 == 4'd2) | (emul_vs1 == 4'd2))
			check_vs2_overlap_vs1 = inst_vs2[4:2] != inst_vs1[4:2];
		else if ((emul_vs2 == 4'd1) | (emul_vs1 == 4'd1))
			check_vs2_overlap_vs1 = inst_vs2[4:1] != inst_vs1[4:1];
		else if ((emul_vs2 == 4'd0) | (emul_vs1 == 4'd0))
			check_vs2_overlap_vs1 = inst_vs2 != inst_vs1;
		else
			check_vs2_overlap_vs1 = 'b0;
	end
	always @(*) begin
		if (_sv2v_0)
			;
		check_vs2_part_overlap_vd_2_1 = 'b0;
		case (emul_vd)
			4'd0: check_vs2_part_overlap_vd_2_1 = inst_vd != inst_vs2;
			4'd1: check_vs2_part_overlap_vd_2_1 = !((inst_vd[4:1] == inst_vs2[4:1]) & (inst_vs2[0] != 1'b1));
			4'd2: check_vs2_part_overlap_vd_2_1 = !((inst_vd[4:2] == inst_vs2[4:2]) & (inst_vs2[1:0] != 2'b10));
			4'd3: check_vs2_part_overlap_vd_2_1 = !((inst_vd[4:3] == inst_vs2[4:3]) & (inst_vs2[2:0] != 3'b100));
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		check_vs1_part_overlap_vd_2_1 = 'b0;
		case (emul_vd)
			4'd0: check_vs1_part_overlap_vd_2_1 = inst_vd != inst_vs1;
			4'd1: check_vs1_part_overlap_vd_2_1 = !((inst_vd[4:1] == inst_vs1[4:1]) & (inst_vs1[0] != 1'b1));
			4'd2: check_vs1_part_overlap_vd_2_1 = !((inst_vd[4:2] == inst_vs1[4:2]) & (inst_vs1[1:0] != 2'b10));
			4'd3: check_vs1_part_overlap_vd_2_1 = !((inst_vd[4:3] == inst_vs1[4:3]) & (inst_vs1[2:0] != 3'b100));
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		check_vs2_part_overlap_vd_4_1 = 'b0;
		case (emul_vd)
			4'd0: check_vs2_part_overlap_vd_4_1 = inst_vd != inst_vs2;
			4'd1: check_vs2_part_overlap_vd_4_1 = inst_vd[4:1] != inst_vs2[4:1];
			4'd2: check_vs2_part_overlap_vd_4_1 = !((inst_vd[4:2] == inst_vs2[4:2]) & (inst_vs2[1:0] != 2'b11));
			4'd3: check_vs2_part_overlap_vd_4_1 = !((inst_vd[4:3] == inst_vs2[4:3]) & (inst_vs2[2:0] != 3'b110));
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		case (eew_mt)
			3'd3: check_mtd_align = inst_vd[1] == 'b0;
			3'd4: check_mtd_align = inst_vd[2:1] == 'b0;
			default: check_mtd_align = 1'b1;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		check_vme_vs1_align = 'b0;
		check_vme_vs2_align = 'b0;
		case (eew_vs1)
			3'd3: check_vme_vs1_align = (inst_vs1[2] == 'b0) && (inst_vs1[0] == 'b0);
			3'd4: check_vme_vs1_align = inst_vs1[1:0] == 'b0;
			default: check_vme_vs1_align = inst_vs1[2:1] == 'b0;
		endcase
		case (eew_vs2)
			3'd3: check_vme_vs2_align = (inst_vs2[2] == 'b0) && (inst_vs2[0] == 'b0);
			3'd4: check_vme_vs2_align = inst_vs2[1:0] == 'b0;
			default: check_vme_vs2_align = inst_vs2[2:1] == 'b0;
		endcase
	end
	assign check_tm = |csr_tm && (csr_tm <= 16);
	assign check_tn = |csr_tn && (csr_tn <= 16);
	always @(*) begin
		if (_sv2v_0)
			;
		case (csr_sew)
			3'd0: check_tk = |csr_tk && (csr_tk <= 3'd4);
			3'd1: check_tk = |csr_tk && (csr_tk <= 3'd2);
			3'd2: check_tk = csr_tk == 3'd1;
			default: check_tk = 'b0;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		check_special = 'b0;
		case (inst_funct3)
			OPIVV:
				case (inst_funct6)
					VADD, VSUB, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VMINU, VMIN, VMAXU, VMAX, VSADDU, VSADD, VSSUBU, VSSUB, VSMUL_VMVNRR, VSSRL, VSSRA, VSLIDEDOWN: check_special = check_vd_overlap_v0;
					VADC, VSBC: check_special = (inst_vm == 1'b0) & (inst_vd != 'b0);
					VMADC, VMSBC, VMSEQ, VMSNE, VMSLEU, VMSLE, VMSLTU, VMSLT: check_special = check_vd_part_overlap_vs2 & check_vd_part_overlap_vs1;
					VNSRL, VNSRA, VNCLIPU, VNCLIP: check_special = (check_vd_overlap_v0 & check_vd_part_overlap_vs2) & check_vs2_overlap_vs1;
					VMERGE_VMV: check_special = ((inst_vm == 'b0) & (inst_vd != 'b0)) | ((inst_vm == 1'b1) & (inst_vs2 == 'b0));
					VWREDSUMU, VWREDSUM: check_special = (csr_vstart == 'b0) & check_vs2_overlap_vs1;
					VSLIDEUP_RGATHEREI16: check_special = ((check_vd_overlap_v0 & check_vd_overlap_vs2) & check_vd_overlap_vs1) & ((csr_sew == 3'd1) | check_vs2_overlap_vs1);
					VRGATHER: check_special = (check_vd_overlap_v0 & check_vd_overlap_vs2) & check_vd_overlap_vs1;
					VTXMMXTVV: check_special = (((((inst_vm & check_tm) & check_tn) & check_tk) & check_mtd_align) & (csr_vstart == 'b0)) & (csr_mtwiden != 2'b00);
				endcase
			OPIVX:
				case (inst_funct6)
					VADD, VSUB, VRSUB, VAND, VOR, VXOR, VMINU, VMIN, VMAXU, VMAX, VSLL, VSRL, VSRA, VSADDU, VSADD, VSSUBU, VSSUB, VSMUL_VMVNRR, VSSRL, VSSRA, VSLIDEDOWN: check_special = check_vd_overlap_v0;
					VADC, VSBC: check_special = (inst_vm == 1'b0) & (inst_vd != 'b0);
					VMADC, VMSBC, VMSEQ, VMSNE, VMSLEU, VMSLE, VMSLTU, VMSLT, VMSGTU, VMSGT: check_special = check_vd_part_overlap_vs2;
					VNSRL, VNSRA, VNCLIPU, VNCLIP: check_special = check_vd_overlap_v0 & check_vd_part_overlap_vs2;
					VMERGE_VMV: check_special = ((inst_vm == 'b0) & (inst_vd != 'b0)) | ((inst_vm == 1'b1) & (inst_vs2 == 'b0));
					VSLIDEUP_RGATHEREI16, VRGATHER: check_special = check_vd_overlap_v0 & check_vd_overlap_vs2;
				endcase
			OPIVI:
				case (inst_funct6)
					VADD, VRSUB, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VSADDU, VSADD, VSSRL, VSSRA, VSLIDEDOWN: check_special = check_vd_overlap_v0;
					VADC: check_special = (inst_vm == 1'b0) & (inst_vd != 'b0);
					VMADC, VMSEQ, VMSNE, VMSLEU, VMSLE, VMSGTU, VMSGT: check_special = check_vd_part_overlap_vs2;
					VNSRL, VNSRA, VNCLIPU, VNCLIP: check_special = check_vd_overlap_v0 & check_vd_part_overlap_vs2;
					VMERGE_VMV: check_special = ((inst_vm == 'b0) & (inst_vd != 'b0)) | ((inst_vm == 1'b1) & (inst_vs2 == 'b0));
					VSMUL_VMVNRR: check_special = ((inst_vm == 1'b1) & (inst_vs1[4:3] == 2'b00)) & ((((inst_nr == NREG1) | (inst_nr == NREG2)) | (inst_nr == NREG4)) | (inst_nr == NREG8));
					VSLIDEUP_RGATHEREI16, VRGATHER: check_special = check_vd_overlap_v0 & check_vd_overlap_vs2;
				endcase
			OPMVV:
				case (inst_funct6)
					VWADDU, VWSUBU, VWADD, VWSUB, VWMUL, VWMULU, VWMULSU: check_special = (check_vd_overlap_v0 & check_vs2_part_overlap_vd_2_1) & check_vs1_part_overlap_vd_2_1;
					VWMACCU, VWMACC, VWMACCSU: check_special = (check_vd_overlap_v0 & check_vd_overlap_vs2) & check_vd_overlap_vs1;
					VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W: check_special = (check_vd_overlap_v0 & check_vs1_part_overlap_vd_2_1) & check_vs2_overlap_vs1;
					VXUNARY0:
						case (vs1_opcode)
							VZEXT_VF2, VSEXT_VF2: check_special = check_vd_overlap_v0 & check_vs2_part_overlap_vd_2_1;
							VZEXT_VF4, VSEXT_VF4: check_special = check_vd_overlap_v0 & check_vs2_part_overlap_vd_4_1;
						endcase
					VMUL, VMULH, VMULHU, VMULHSU, VDIVU, VDIV, VREMU, VREM, VMACC, VNMSAC, VMADD, VNMSUB, VAADDU, VAADD, VASUBU, VASUB: check_special = check_vd_overlap_v0;
					VREDSUM, VREDMAXU, VREDMAX, VREDMINU, VREDMIN, VREDAND, VREDOR, VREDXOR: check_special = csr_vstart == 'b0;
					VMAND, VMNAND, VMANDN, VMXOR, VMOR, VMNOR, VMORN, VMXNOR: check_special = inst_vm;
					VWRXUNARY0:
						case (vs1_opcode)
							VCPOP, VFIRST: check_special = csr_vstart == 'b0;
							VMV_X_S: check_special = inst_vm == 1'b1;
						endcase
					VMUNARY0:
						case (vs1_opcode)
							VMSBF, VMSIF, VMSOF, VIOTA: check_special = ((csr_vstart == 'b0) & check_vd_overlap_v0) & check_vd_overlap_vs2;
							VID: check_special = (inst_vs2 == 'b0) & check_vd_overlap_v0;
						endcase
					VCOMPRESS_VTMVTV: check_special = ((((csr_vstart == 'b0) & inst_vm) & check_vd_overlap_vs2) & check_vd_overlap_vs1) & check_vs2_overlap_vs1;
				endcase
			OPMVX:
				case (inst_funct6)
					VWADDU, VWSUBU, VWADD, VWSUB, VWMUL, VWMULU, VWMULSU: check_special = check_vd_overlap_v0 & check_vs2_part_overlap_vd_2_1;
					VWMACCU, VWMACC, VWMACCSU, VWMACCUS: check_special = check_vd_overlap_v0 & check_vd_overlap_vs2;
					VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W, VMUL, VMULH, VMULHU, VMULHSU, VDIVU, VDIV, VREMU, VREM, VMACC, VNMSAC, VMADD, VNMSUB, VAADDU, VAADD, VASUBU, VASUB, VSLIDE1DOWN: check_special = check_vd_overlap_v0;
					VWRXUNARY0:
						case (vs2_opcode)
							VMV_S_X: check_special = inst_vm;
							VTMVVT: check_special = inst_vm & (csr_mtwiden != 2'b00);
							VTZERO: check_special = (((((inst_vm & (inst_vs1 == 5'b00000)) & (inst_vd[0] == 'b0)) & check_mtd_align) & check_tm) & check_tn) & (csr_mtwiden != 2'b00);
						endcase
					VSLIDE1UP: check_special = check_vd_overlap_v0 & check_vd_overlap_vs2;
					VCOMPRESS_VTMVTV: check_special = (((inst_vm & (inst_vd == 5'b00000)) & check_tn) & check_vstart_sle_vl) & (csr_mtwiden != 2'b00);
				endcase
			OPFVV:
				case (inst_funct6)
					VFWMACCBF16: check_special = (check_vd_overlap_v0 & check_vd_overlap_vs2) & check_vd_overlap_vs1;
					VFADD, VFSUB, VFMUL, VFDIV, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB, VFMIN, VFMAX, VFSGNJ, VFSGNJN, VFSGNJX: check_special = check_vd_overlap_v0;
					VFUNARY1:
						case (vs1_opcode)
							VFSQRT, VFRSQRT7, VFREC7, VFCLASS: check_special = check_vd_overlap_v0;
						endcase
					VMFEQ, VMFNE, VMFLT, VMFLE: check_special = check_vd_part_overlap_vs2 & check_vd_part_overlap_vs1;
					VFUNARY0:
						case (vs1_opcode)
							VFNCVTBF16: check_special = check_vd_overlap_v0 & check_vd_part_overlap_vs2;
							VFWCVTBF16: check_special = check_vd_overlap_v0 & check_vs2_part_overlap_vd_2_1;
							VFCVT_XUFV, VFCVT_XFV, VFCVT_RTZXUFV, VFCVT_RTZXFV, VFCVT_FXUV, VFCVT_FXV: check_special = check_vd_overlap_v0;
							VFWCVTFXU, VFWCVTFX: check_special = check_vd_overlap_v0 & check_vs2_part_overlap_vd_2_1;
							VFNCVTXUF, VFNCVTXF, VFNCVTRTZXUF, VFNCVTRTZXF: check_special = check_vd_overlap_v0 & check_vd_part_overlap_vs2;
						endcase
					VFREDOSUM, VFREDUSUM, VFREDMAX, VFREDMIN: check_special = csr_vstart == 'b0;
					VWRFUNARY0: check_special = inst_vm & (vs1_opcode == VFMV_F_S);
					VTXMMXTVV: check_special = (((((inst_vm & check_tm) & check_tn) & check_tk) & check_mtd_align) & (csr_vstart == 'b0)) & (csr_mtwiden != 2'b00);
				endcase
			OPFVF:
				case (inst_funct6)
					VFWMACCBF16: check_special = check_vd_overlap_v0 & check_vd_overlap_vs2;
					VFADD, VFSUB, VFRSUB, VFMUL, VFDIV, VFRDIV, VFMACC, VFNMACC, VFMSAC, VFNMSAC, VFMADD, VFNMADD, VFMSUB, VFNMSUB, VFMIN, VFMAX, VFSGNJ, VFSGNJN, VFSGNJX, VFSLIDE1DOWN: check_special = check_vd_overlap_v0;
					VMFEQ, VMFNE, VMFLT, VMFLE, VMFGT, VMFGE: check_special = check_vd_part_overlap_vs2;
					VFMERGE_VFMV: check_special = ((inst_vm == 'b0) & (inst_vd != 'b0)) | ((inst_vm == 1'b1) & (vs2_opcode == 'b0));
					VWRFUNARY0: check_special = inst_vm & (vs2_opcode == VFMV_S_F);
					VFSLIDE1UP: check_special = check_vd_overlap_v0 & check_vd_overlap_vs2;
				endcase
		endcase
	end
	wire is_vmv_nr;
	assign is_vmv_nr = (inst_funct3 == OPIVI) && (inst_funct6 == VSMUL_VMVNRR);
	assign check_common = (((((!csr_vill || is_vmv_nr) & check_vd_align) & check_sew) & check_lmul) & (((check_vs2_align & check_vs1_align) & !isVmeAlu) || ((isVmeAlu & check_vme_vs1_align) & check_vme_vs2_align))) & check_frm;
	always @(*) begin
		if (_sv2v_0)
			;
		check_vd_align = 'b0;
		case (emul_vd)
			4'd8, 4'd0: check_vd_align = 1'b1;
			4'd1: check_vd_align = inst_vd[0] == 1'b0;
			4'd2: check_vd_align = inst_vd[1:0] == 2'b00;
			4'd3: check_vd_align = inst_vd[2:0] == 3'b000;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		case (inst_funct3)
			OPFVV, OPIVV: isVmeAlu = inst_funct6 == VTXMMXTVV;
			default: isVmeAlu = 'b0;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		check_vs2_align = 'b0;
		case (emul_vs2)
			4'd8, 4'd0: check_vs2_align = 1'b1;
			4'd1: check_vs2_align = inst_vs2[0] == 1'b0;
			4'd2: check_vs2_align = inst_vs2[1:0] == 2'b00;
			4'd3: check_vs2_align = inst_vs2[2:0] == 3'b000;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		check_vs1_align = 'b0;
		case (emul_vs1)
			4'd8, 4'd0: check_vs1_align = 1'b1;
			4'd1: check_vs1_align = inst_vs1[0] == 1'b0;
			4'd2: check_vs1_align = inst_vs1[1:0] == 2'b00;
			4'd3: check_vs1_align = inst_vs1[2:0] == 3'b000;
		endcase
	end
	assign check_sew = eew_max != 3'd0;
	assign check_lmul = emul_max != 4'd8;
	function automatic [31:0] sv2v_cast_32;
		input reg [31:0] inp;  // 输入 inp
		sv2v_cast_32 = inp;
	endfunction
	assign offset = (inst_funct3 == OPIVI ? sv2v_cast_32(inst_imm) : rs1);
	always @(*) begin
		if (_sv2v_0)
			;
		evstart = {1'b0, csr_vstart};
		case (inst_funct3)
			OPIVX, OPIVI:
				case (inst_funct6)
					VSLIDEUP_RGATHEREI16:
						case (csr_sew)
							3'd0:
								if (|offset[31:7])
									evstart = 8'b11111111;
								else if (csr_vstart < offset[6:0])
									evstart = {1'b0, offset[6:0]};
							3'd1:
								if (|offset[31:6] || csr_vstart[6])
									evstart = 8'b11111111;
								else if (csr_vstart[5:0] < offset[5:0])
									evstart = {2'b00, offset[5:0]};
							default:
								if (|offset[31:5] || |csr_vstart[5])
									evstart = 8'b11111111;
								else if (csr_vstart[4:0] < offset[4:0])
									evstart = {3'b000, offset[4:0]};
						endcase
				endcase
			OPMVX:
				case (inst_funct6)
					VWRXUNARY0:
						case (vs2_opcode)
							VTZERO, VMV_S_X: evstart = 'b0;
						endcase
				endcase
			OPFVF:
				case (inst_funct6)
					VWRFUNARY0:
						case (vs2_opcode)
							VFMV_S_F: evstart = 'b0;
						endcase
				endcase
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		evl = csr_vl;
		case (inst_funct3)
			OPIVI:
				case (inst_funct6)
					VSMUL_VMVNRR:
						case (emul_max)
							4'd0:
								case (eew_max)
									3'd2: evl = 16;
									3'd3: evl = 8;
									3'd4: evl = 4;
								endcase
							4'd1:
								case (eew_max)
									3'd2: evl = 32;
									3'd3: evl = 16;
									3'd4: evl = 8;
								endcase
							4'd2:
								case (eew_max)
									3'd2: evl = 64;
									3'd3: evl = 32;
									3'd4: evl = 16;
								endcase
							4'd3:
								case (eew_max)
									3'd2: evl = 128;
									3'd3: evl = 64;
									3'd4: evl = 32;
								endcase
						endcase
				endcase
			OPMVX:
				case (inst_funct6)
					VWRXUNARY0:
						if (vs2_opcode == VMV_S_X)
							evl = 'b1;
				endcase
			OPFVF:
				case (inst_funct6)
					VWRFUNARY0:
						if (vs2_opcode == VFMV_S_F)
							evl = 'b1;
				endcase
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		check_vl_not_0 = |csr_vl;
		check_vstart_sle_vl = evstart < csr_vl;
		case (inst_funct3)
			OPIVI:
				case (inst_funct6)
					VSMUL_VMVNRR: begin
						check_vl_not_0 = |evl;
						check_vstart_sle_vl = {1'b0, csr_vstart} < evl;
					end
				endcase
			OPMVV:
				case (inst_funct6)
					VWRXUNARY0:
						case (vs1_opcode)
							VCPOP, VFIRST, VMV_X_S: begin
								check_vl_not_0 = 'b1;
								check_vstart_sle_vl = 'b1;
							end
						endcase
				endcase
			OPMVX:
				case (inst_funct6)
					VWRXUNARY0:
						case (vs2_opcode)
							VMV_S_X: check_vstart_sle_vl = {1'b0, csr_vstart} < csr_vl;
						endcase
				endcase
			OPFVV:
				case (inst_funct6)
					VWRFUNARY0:
						if (vs1_opcode == VFMV_F_S) begin
							check_vl_not_0 = 'b1;
							check_vstart_sle_vl = 'b1;
						end
				endcase
			OPFVF:
				case (inst_funct6)
					VWRFUNARY0:
						case (vs2_opcode)
							VFMV_S_F: check_vstart_sle_vl = {1'b0, csr_vstart} < csr_vl;
						endcase
				endcase
		endcase
	end
	assign check_frm = ((inst_i[31-:3] < 3'd5) && valid_opf) || !valid_opf;
	function automatic [4:0] sv2v_cast_5;
		input reg [4:0] inp;  // 输入 inp
		sv2v_cast_5 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		if (((inst_funct6 == VWRXUNARY0) & (inst_funct3 == OPMVV)) & (vs1_opcode == VMV_X_S))
			uop_vstart = 'b0;
		else if (((inst_funct6 == VWRFUNARY0) & (inst_funct3 == OPFVV)) & (vs1_opcode == VFMV_F_S))
			uop_vstart = 'b0;
		else
			case (eew_max)
				3'd2: uop_vstart = sv2v_cast_5(evstart[4+:3]);
				3'd3: uop_vstart = sv2v_cast_5(evstart[3+:3]);
				3'd4: uop_vstart = sv2v_cast_5(evstart[2+:3]);
				default: uop_vstart = 'b0;
			endcase
	end
	assign force_vma_agnostic = ((((check_vd_overlap_vs2 == 1'b0) & (eew_vd != eew_vs2)) & (eew_vd != 3'd0)) & (eew_vs2 != 3'd0)) | ((((check_vd_overlap_vs1 == 1'b0) & (eew_vd != eew_vs1)) & (eew_vd != 3'd0)) & (eew_vs1 != 3'd0));
	assign force_vta_agnostic = ((eew_vd == 3'd1) | ((((check_vd_overlap_vs2 == 1'b0) & (eew_vd != eew_vs2)) & (eew_vd != 3'd0)) & (eew_vs2 != 3'd0))) | ((((check_vd_overlap_vs1 == 1'b0) & (eew_vd != eew_vs1)) & (eew_vd != 3'd0)) & (eew_vs1 != 3'd0));
	always @(*) begin
		if (_sv2v_0)
			;
		lcmd_o[198-:148] = inst_i;
		lcmd_o[94-:7] = evstart;
	end
	assign lcmd_valid_o = inst_encoding_correct;
	wire [3:1] sv2v_tmp_8AEE0;
	assign sv2v_tmp_8AEE0 = eew_vs1;
	always @(*) lcmd_o[50-:3] = sv2v_tmp_8AEE0;
	wire [3:1] sv2v_tmp_BBA55;
	assign sv2v_tmp_BBA55 = eew_vs2;
	always @(*) lcmd_o[47-:3] = sv2v_tmp_BBA55;
	wire [3:1] sv2v_tmp_31A32;
	assign sv2v_tmp_31A32 = eew_vd;
	always @(*) lcmd_o[44-:3] = sv2v_tmp_31A32;
	wire [3:1] sv2v_tmp_0BB9C;
	assign sv2v_tmp_0BB9C = eew_mt;
	always @(*) lcmd_o[41-:3] = sv2v_tmp_0BB9C;
	wire [3:1] sv2v_tmp_A6D6E;
	assign sv2v_tmp_A6D6E = eew_max;
	always @(*) lcmd_o[38-:3] = sv2v_tmp_A6D6E;
	wire [4:1] sv2v_tmp_64281;
	assign sv2v_tmp_64281 = emul_vs1;
	always @(*) lcmd_o[35-:4] = sv2v_tmp_64281;
	wire [4:1] sv2v_tmp_D38C6;
	assign sv2v_tmp_D38C6 = emul_vs2;
	always @(*) lcmd_o[31-:4] = sv2v_tmp_D38C6;
	wire [4:1] sv2v_tmp_BC327;
	assign sv2v_tmp_BC327 = emul_vd;
	always @(*) lcmd_o[27-:4] = sv2v_tmp_BC327;
	wire [4:1] sv2v_tmp_2E006;
	assign sv2v_tmp_2E006 = emul_max;
	always @(*) lcmd_o[23-:4] = sv2v_tmp_2E006;
	wire [5:1] sv2v_tmp_89909;
	assign sv2v_tmp_89909 = uop_vstart;
	always @(*) lcmd_o[19-:5] = sv2v_tmp_89909;
	wire [5:1] sv2v_tmp_26494;
	assign sv2v_tmp_26494 = uop_index_max;
	always @(*) lcmd_o[14-:5] = sv2v_tmp_26494;
	wire [8:1] sv2v_tmp_778A1;
	assign sv2v_tmp_778A1 = evl;
	always @(*) lcmd_o[9-:8] = sv2v_tmp_778A1;
	wire [1:1] sv2v_tmp_9DC68;
	assign sv2v_tmp_9DC68 = force_vma_agnostic;
	always @(*) lcmd_o[1] = sv2v_tmp_9DC68;
	wire [1:1] sv2v_tmp_5B9D0;
	assign sv2v_tmp_5B9D0 = force_vta_agnostic;
	always @(*) lcmd_o[0] = sv2v_tmp_5B9D0;
	initial _sv2v_0 = 0;
endmodule
