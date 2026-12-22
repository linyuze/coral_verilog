// 原始实现  hdl/verilog/rvv/design/rvv_backend_decode_unit_lsu.sv
// CoralNPU M4 | rvv_backend_decode_unit_lsu | SV → Verilog
module rvv_backend_decode_unit_lsu (
	inst_valid_i,
	inst_i,
	lcmd_valid_o,
	lcmd_o
);
	reg _sv2v_0;
	input wire inst_valid_i;  // 输入 指令 有效
	input wire [147:0] inst_i;  // 输入 指令
	output wire lcmd_valid_o;  // 输出 lcmd 有效
	output wire [198:0] lcmd_o;  // 输出 lcmd
	wire [5:0] inst_funct6;
	wire [2:0] inst_nf;
	wire [0:0] inst_vm;
	wire [4:0] inst_vs2;
	wire [4:0] inst_umop;
	wire [2:0] inst_funct3;
	wire [4:0] inst_vd;
	wire [1:0] inst_opcode;
	wire [31:0] rs1;
	wire csr_vill;
	wire [6:0] csr_vstart;
	wire [7:0] csr_vl;
	reg [7:0] evl;
	wire [2:0] csr_sew;
	wire [2:0] csr_lmul;
	wire [2:0] reduced_lmul;
	wire [1:0] csr_mtwiden;
	wire [4:0] csr_tm;
	reg [3:0] emul_vd;
	reg [3:0] emul_vs2;
	reg [3:0] emul_vd_nf;
	reg [3:0] emul_max;
	reg [4:0] uop_index_max;
	reg [2:0] eew_vd;
	reg [2:0] eew_mt;
	reg [2:0] eew_vs2;
	reg [2:0] eew_max;
	wire valid_lsu;
	wire valid_lsu_opcode;
	reg valid_lsu_mop;
	wire inst_encoding_correct;
	reg check_special;
	wire check_vd_overlap_v0;
	reg check_vd_part_overlap_vs2;
	wire [5:0] vd_index_start;
	wire [5:0] vd_index_end;
	reg [4:0] vd_index_offset;
	reg check_vd_overlap_vs2;
	reg check_vs2_part_overlap_vd_2_1;
	reg check_vs2_part_overlap_vd_4_1;
	wire check_common;
	reg check_vd_align;
	reg check_vs2_align;
	wire check_vd_in_range;
	reg [4:0] check_vd_cmp;
	wire check_sew;
	wire check_lmul;
	wire check_evl_not_0;
	wire check_vstart_sle_evl;
	reg [5:0] funct6_lsu;
	wire force_vma_agnostic;
	wire force_vta_agnostic;
	genvar _gv_j_14;
	localparam SEW_8 = 3'b000;
	localparam SEW_16 = 3'b101;
	localparam SEW_32 = 3'b110;
	localparam TILESEW8 = 3'b000;
	localparam TILESEW16 = 3'b001;
	localparam TILESEW32 = 3'b010;
	assign inst_funct6 = (inst_valid_i ? inst_i[109:104] : 'b0);
	assign inst_nf = (inst_valid_i ? inst_i[109:107] : 'b0);
	assign inst_vm = (inst_valid_i ? inst_i[103] : 'b0);
	assign inst_vs2 = (inst_valid_i ? inst_i[102:98] : 'b0);
	assign inst_umop = (inst_valid_i ? inst_i[102:98] : 'b0);
	assign inst_funct3 = (inst_valid_i ? inst_i[92:90] : 'b0);
	assign inst_vd = (inst_valid_i ? inst_i[89:85] : 'b0);
	assign inst_opcode = (inst_valid_i ? inst_i[111-:2] : 2'd0);
	assign rs1 = (inst_valid_i ? inst_i[84-:32] : 'b0);
	assign csr_vill = (inst_valid_i ? inst_i[52] : 'b0);
	assign csr_vstart = (inst_valid_i ? inst_i[43-:7] : 'b0);
	assign csr_vl = (inst_valid_i ? inst_i[51-:8] : 'b0);
	assign csr_sew = (inst_valid_i ? inst_i[28-:3] : 3'd0);
	assign csr_lmul = (inst_valid_i ? inst_i[22-:3] : 3'd4);
	assign reduced_lmul = (inst_valid_i ? inst_i[25-:3] : 3'd4);
	assign csr_mtwiden = (inst_valid_i ? inst_i[18-:2] : 'b0);
	assign csr_tm = (inst_valid_i ? inst_i[16-:14] : 'b0);
	assign valid_lsu_opcode = (inst_opcode == 2'd0) || (inst_opcode == 2'd1);
	assign valid_lsu = (valid_lsu_opcode & valid_lsu_mop) & inst_valid_i;
	localparam CONSTANT_STRIDE = 3'b010;
	localparam NF1 = 3'b000;
	localparam ORDERED_INDEX = 3'b011;
	localparam TILE_LDST = 3'b100;
	localparam UNIT_STRIDE = 3'b000;
	localparam UNORDERED_INDEX = 3'b001;
	localparam US_FAULT_FIRST = 5'b10000;
	localparam US_MASK = 5'b01011;
	localparam US_REGULAR = 5'b00000;
	localparam US_WHOLE_REGISTER = 5'b01000;
	always @(*) begin
		if (_sv2v_0)
			;
		funct6_lsu[5-:3] = 3'd0;
		funct6_lsu[2-:2] = 2'd0;
		funct6_lsu[0] = 1'd1;
		valid_lsu_mop = 'b0;
		case (inst_funct6[2:0])
			UNIT_STRIDE:
				case (inst_umop)
					US_REGULAR: begin
						funct6_lsu[5-:3] = 3'd0;
						funct6_lsu[2-:2] = 2'd0;
						valid_lsu_mop = 1'b1;
						funct6_lsu[0] = (inst_nf != NF1 ? 1'd0 : 1'd1);
					end
					US_WHOLE_REGISTER: begin
						funct6_lsu[5-:3] = 3'd0;
						funct6_lsu[2-:2] = 2'd1;
						valid_lsu_mop = 1'b1;
					end
					US_MASK: begin
						funct6_lsu[5-:3] = 3'd0;
						funct6_lsu[2-:2] = 2'd2;
						valid_lsu_mop = 1'b1;
					end
					US_FAULT_FIRST: begin
						funct6_lsu[5-:3] = 3'd0;
						funct6_lsu[2-:2] = 2'd3;
						valid_lsu_mop = 1'b1;
						funct6_lsu[0] = (inst_nf != NF1 ? 1'd0 : 1'd1);
					end
				endcase
			UNORDERED_INDEX: begin
				funct6_lsu[5-:3] = 3'd1;
				valid_lsu_mop = 1'b1;
				funct6_lsu[0] = (inst_nf != NF1 ? 1'd0 : 1'd1);
			end
			CONSTANT_STRIDE: begin
				funct6_lsu[5-:3] = 3'd2;
				valid_lsu_mop = 1'b1;
				funct6_lsu[0] = (inst_nf != NF1 ? 1'd0 : 1'd1);
			end
			ORDERED_INDEX: begin
				funct6_lsu[5-:3] = 3'd3;
				valid_lsu_mop = 1'b1;
				funct6_lsu[0] = (inst_nf != NF1 ? 1'd0 : 1'd1);
			end
			TILE_LDST: begin
				funct6_lsu[5-:3] = 3'd4;
				valid_lsu_mop = 1'b1;
				funct6_lsu[0] = 1'd1;
			end
		endcase
	end
	localparam NF2 = 3'b001;
	localparam NF3 = 3'b010;
	localparam NF4 = 3'b011;
	localparam NF5 = 3'b100;
	localparam NF6 = 3'b101;
	localparam NF7 = 3'b110;
	localparam NF8 = 3'b111;
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;  // 输入 inp
		sv2v_cast_4 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		emul_vd = 4'd8;
		emul_vs2 = 4'd8;
		emul_vd_nf = 4'd8;
		emul_max = 4'd8;
		uop_index_max = 'd0;
		if (valid_lsu)
			case (funct6_lsu[5-:3])
				3'd0:
					case (funct6_lsu[2-:2])
						2'd0, 2'd3:
							case (inst_nf)
								NF1:
									case ({inst_funct3, csr_sew})
										{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
											case (reduced_lmul)
												3'd1: uop_index_max = 5'd1;
												3'd2: uop_index_max = 5'd3;
												3'd3: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd6, 3'd7, 3'd0: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd0;
													emul_max = 4'd0;
												end
												3'd1: begin
													emul_vd = sv2v_cast_4({1'b0, csr_lmul});
													emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
													emul_max = sv2v_cast_4({1'b0, csr_lmul});
												end
												3'd2: begin
													emul_vd = sv2v_cast_4({1'b0, csr_lmul});
													emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
													emul_max = sv2v_cast_4({1'b0, csr_lmul});
												end
												3'd3: begin
													emul_vd = sv2v_cast_4({1'b0, csr_lmul});
													emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
													emul_max = sv2v_cast_4({1'b0, csr_lmul});
												end
											endcase
										end
										{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
											case (reduced_lmul)
												3'd0: uop_index_max = 5'd1;
												3'd1: uop_index_max = 5'd3;
												3'd2: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd6, 3'd7: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd0;
													emul_max = 4'd0;
												end
												3'd0: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd1;
													emul_max = 4'd1;
												end
												3'd1: begin
													emul_vd = 4'd2;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
												3'd2: begin
													emul_vd = 4'd3;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_32, 3'd0}: begin
											case (reduced_lmul)
												3'd7: uop_index_max = 5'd1;
												3'd0: uop_index_max = 5'd3;
												3'd1: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd6: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd0;
													emul_max = 4'd0;
												end
												3'd7: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd1;
													emul_max = 4'd1;
												end
												3'd0: begin
													emul_vd = 4'd2;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
												3'd1: begin
													emul_vd = 4'd3;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
											case (reduced_lmul)
												3'd2: uop_index_max = 5'd1;
												3'd3: uop_index_max = 5'd3;
											endcase
											case (csr_lmul)
												3'd7, 3'd0, 3'd1: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd0;
													emul_max = 4'd0;
												end
												3'd2: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd1;
													emul_max = 4'd1;
												end
												3'd3: begin
													emul_vd = 4'd2;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
											endcase
										end
										{SEW_8, 3'd2}: begin
											case (reduced_lmul)
												3'd3: uop_index_max = 5'd1;
											endcase
											case (csr_lmul)
												3'd0, 3'd1, 3'd2: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd0;
													emul_max = 4'd0;
												end
												3'd3: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd1;
													emul_max = 4'd1;
												end
											endcase
										end
									endcase
								NF2:
									case ({inst_funct3, csr_sew})
										{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
											case (reduced_lmul)
												3'd6, 3'd7, 3'd0: uop_index_max = 5'd1;
												3'd1: uop_index_max = 5'd3;
												3'd2: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd6, 3'd7, 3'd0: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd1;
													emul_max = 4'd1;
												end
												3'd1: begin
													emul_vd = sv2v_cast_4({1'b0, csr_lmul});
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
												3'd2: begin
													emul_vd = sv2v_cast_4({1'b0, csr_lmul});
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
											case (reduced_lmul)
												3'd6, 3'd7: uop_index_max = 5'd1;
												3'd0: uop_index_max = 5'd3;
												3'd1: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd6, 3'd7: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd1;
													emul_max = 4'd1;
												end
												3'd0: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
												3'd1: begin
													emul_vd = 4'd2;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_32, 3'd0}: begin
											case (reduced_lmul)
												3'd6: uop_index_max = 5'd1;
												3'd7: uop_index_max = 5'd3;
												3'd0: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd6: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd1;
													emul_max = 4'd1;
												end
												3'd7: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
												3'd0: begin
													emul_vd = 4'd2;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
											case (reduced_lmul)
												3'd6, 3'd7, 3'd0, 3'd1: uop_index_max = 5'd1;
												3'd2: uop_index_max = 5'd3;
												3'd3: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd7, 3'd0, 3'd1: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd1;
													emul_max = 4'd1;
												end
												3'd2: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
												3'd3: begin
													emul_vd = 4'd2;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_8, 3'd2}: begin
											case (reduced_lmul)
												3'd6, 3'd7, 3'd0, 3'd1, 3'd2: uop_index_max = 5'd1;
												3'd3: uop_index_max = 5'd3;
											endcase
											case (csr_lmul)
												3'd0, 3'd1, 3'd2: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd1;
													emul_max = 4'd1;
												end
												3'd3: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
											endcase
										end
									endcase
								NF3:
									case ({inst_funct3, csr_sew})
										{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
											case (reduced_lmul)
												3'd6, 3'd7, 3'd0: uop_index_max = 5'd2;
												3'd1: uop_index_max = 5'd5;
											endcase
											case (csr_lmul)
												3'd6, 3'd7, 3'd0: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd4;
													emul_max = 4'd4;
												end
												3'd1: begin
													emul_vd = sv2v_cast_4({1'b0, csr_lmul});
													emul_vd_nf = 4'd6;
													emul_max = 4'd6;
												end
											endcase
										end
										{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
											case (reduced_lmul)
												3'd6, 3'd7: uop_index_max = 5'd2;
												3'd0: uop_index_max = 5'd5;
											endcase
											case (csr_lmul)
												3'd6, 3'd7: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd4;
													emul_max = 4'd4;
												end
												3'd0: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd6;
													emul_max = 4'd6;
												end
											endcase
										end
										{SEW_32, 3'd0}: begin
											case (reduced_lmul)
												3'd6: uop_index_max = 5'd2;
												3'd7: uop_index_max = 5'd5;
											endcase
											case (csr_lmul)
												3'd6: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd4;
													emul_max = 4'd4;
												end
												3'd7: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd6;
													emul_max = 4'd6;
												end
											endcase
										end
										{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
											case (reduced_lmul)
												3'd6, 3'd7, 3'd0, 3'd1: uop_index_max = 5'd2;
												3'd2: uop_index_max = 5'd5;
											endcase
											case (csr_lmul)
												3'd7, 3'd0, 3'd1: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd4;
													emul_max = 4'd4;
												end
												3'd2: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd6;
													emul_max = 4'd6;
												end
											endcase
										end
										{SEW_8, 3'd2}: begin
											case (reduced_lmul)
												3'd6, 3'd7, 3'd0, 3'd1, 3'd2: uop_index_max = 5'd2;
												3'd3: uop_index_max = 5'd5;
											endcase
											case (csr_lmul)
												3'd0, 3'd1, 3'd2: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd4;
													emul_max = 4'd4;
												end
												3'd3: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd6;
													emul_max = 4'd6;
												end
											endcase
										end
									endcase
								NF4:
									case ({inst_funct3, csr_sew})
										{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
											case (reduced_lmul)
												3'd6, 3'd7, 3'd0: uop_index_max = 5'd3;
												3'd1: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd6, 3'd7, 3'd0: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
												3'd1: begin
													emul_vd = sv2v_cast_4({1'b0, csr_lmul});
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
											case (reduced_lmul)
												3'd6, 3'd7: uop_index_max = 5'd3;
												3'd0: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd6, 3'd7: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
												3'd0: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_32, 3'd0}: begin
											case (reduced_lmul)
												3'd6: uop_index_max = 5'd3;
												3'd7: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd6: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
												3'd7: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
											case (reduced_lmul)
												3'd6, 3'd7, 3'd0, 3'd1: uop_index_max = 5'd3;
												3'd2: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd7, 3'd0, 3'd1: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
												3'd2: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_8, 3'd2}: begin
											case (reduced_lmul)
												3'd6, 3'd7, 3'd0, 3'd1, 3'd2: uop_index_max = 5'd3;
												3'd3: uop_index_max = 5'd7;
											endcase
											case (csr_lmul)
												3'd0, 3'd1, 3'd2: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd2;
													emul_max = 4'd2;
												end
												3'd3: begin
													emul_vd = 4'd1;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
									endcase
								NF5:
									case ({inst_funct3, csr_sew})
										{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
											uop_index_max = 5'd4;
											case (csr_lmul)
												3'd6, 3'd7, 3'd0: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd5;
													emul_max = 4'd5;
												end
											endcase
										end
										{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
											uop_index_max = 5'd4;
											case (csr_lmul)
												3'd6, 3'd7: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd5;
													emul_max = 4'd5;
												end
											endcase
										end
										{SEW_32, 3'd0}: begin
											uop_index_max = 5'd4;
											case (csr_lmul)
												3'd6: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd5;
													emul_max = 4'd5;
												end
											endcase
										end
										{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
											uop_index_max = 5'd4;
											case (csr_lmul)
												3'd7, 3'd0, 3'd1: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd5;
													emul_max = 4'd5;
												end
											endcase
										end
										{SEW_8, 3'd2}: begin
											uop_index_max = 5'd4;
											case (csr_lmul)
												3'd0, 3'd1, 3'd2: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd5;
													emul_max = 4'd5;
												end
											endcase
										end
									endcase
								NF6:
									case ({inst_funct3, csr_sew})
										{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
											uop_index_max = 5'd5;
											case (csr_lmul)
												3'd6, 3'd7, 3'd0: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd6;
													emul_max = 4'd6;
												end
											endcase
										end
										{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
											uop_index_max = 5'd5;
											case (csr_lmul)
												3'd6, 3'd7: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd6;
													emul_max = 4'd6;
												end
											endcase
										end
										{SEW_32, 3'd0}: begin
											uop_index_max = 5'd5;
											case (csr_lmul)
												3'd6: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd6;
													emul_max = 4'd6;
												end
											endcase
										end
										{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
											uop_index_max = 5'd5;
											case (csr_lmul)
												3'd7, 3'd0, 3'd1: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd6;
													emul_max = 4'd6;
												end
											endcase
										end
										{SEW_8, 3'd2}: begin
											uop_index_max = 5'd5;
											case (csr_lmul)
												3'd0, 3'd1, 3'd2: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd6;
													emul_max = 4'd6;
												end
											endcase
										end
									endcase
								NF7:
									case ({inst_funct3, csr_sew})
										{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
											uop_index_max = 5'd6;
											case (csr_lmul)
												3'd6, 3'd7, 3'd0: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd7;
													emul_max = 4'd7;
												end
											endcase
										end
										{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
											uop_index_max = 5'd6;
											case (csr_lmul)
												3'd6, 3'd7: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd7;
													emul_max = 4'd7;
												end
											endcase
										end
										{SEW_32, 3'd0}: begin
											uop_index_max = 5'd6;
											case (csr_lmul)
												3'd6: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd7;
													emul_max = 4'd7;
												end
											endcase
										end
										{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
											uop_index_max = 5'd6;
											case (csr_lmul)
												3'd7, 3'd0, 3'd1: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd7;
													emul_max = 4'd7;
												end
											endcase
										end
										{SEW_8, 3'd2}: begin
											uop_index_max = 5'd6;
											case (csr_lmul)
												3'd0, 3'd1, 3'd2: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd7;
													emul_max = 4'd7;
												end
											endcase
										end
									endcase
								NF8:
									case ({inst_funct3, csr_sew})
										{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
											uop_index_max = 5'd7;
											case (csr_lmul)
												3'd6, 3'd7, 3'd0: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
											uop_index_max = 5'd7;
											case (csr_lmul)
												3'd6, 3'd7: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_32, 3'd0}: begin
											uop_index_max = 5'd7;
											case (csr_lmul)
												3'd6: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
											uop_index_max = 5'd7;
											case (csr_lmul)
												3'd7, 3'd0, 3'd1: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
										{SEW_8, 3'd2}: begin
											uop_index_max = 5'd7;
											case (csr_lmul)
												3'd0, 3'd1, 3'd2: begin
													emul_vd = 4'd0;
													emul_vd_nf = 4'd3;
													emul_max = 4'd3;
												end
											endcase
										end
									endcase
							endcase
						2'd1:
							case (inst_nf)
								NF1: begin
									emul_vd = 4'd0;
									emul_vd_nf = 4'd0;
									emul_max = 4'd0;
									uop_index_max = 5'd0;
								end
								NF2: begin
									emul_vd = 4'd1;
									emul_vd_nf = 4'd1;
									emul_max = 4'd1;
									uop_index_max = 5'd1;
								end
								NF4: begin
									emul_vd = 4'd2;
									emul_vd_nf = 4'd2;
									emul_max = 4'd2;
									uop_index_max = 5'd3;
								end
								NF8: begin
									emul_vd = 4'd3;
									emul_vd_nf = 4'd3;
									emul_max = 4'd3;
									uop_index_max = 5'd7;
								end
							endcase
						2'd2:
							case (csr_lmul)
								3'd6, 3'd7, 3'd0, 3'd1, 3'd2, 3'd3: begin
									emul_vd = 4'd0;
									emul_vd_nf = 4'd0;
									emul_max = 4'd0;
								end
							endcase
					endcase
				3'd2:
					case (inst_nf)
						NF1:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									case (reduced_lmul)
										3'd1: uop_index_max = 5'd1;
										3'd2: uop_index_max = 5'd3;
										3'd3: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd0;
											emul_max = 4'd0;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
										3'd2: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
										3'd3: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd0: uop_index_max = 5'd1;
										3'd1: uop_index_max = 5'd3;
										3'd2: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd0;
											emul_max = 4'd0;
										end
										3'd0: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd1;
											emul_max = 4'd1;
										end
										3'd1: begin
											emul_vd = 4'd2;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
										3'd2: begin
											emul_vd = 4'd3;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd7: uop_index_max = 5'd1;
										3'd0: uop_index_max = 5'd3;
										3'd1: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd0;
											emul_max = 4'd0;
										end
										3'd7: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd1;
											emul_max = 4'd1;
										end
										3'd0: begin
											emul_vd = 4'd2;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
										3'd1: begin
											emul_vd = 4'd3;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									case (reduced_lmul)
										3'd2: uop_index_max = 5'd1;
										3'd3: uop_index_max = 5'd3;
									endcase
									case (csr_lmul)
										3'd7, 3'd0, 3'd1: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd0;
											emul_max = 4'd0;
										end
										3'd2: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd1;
											emul_max = 4'd1;
										end
										3'd3: begin
											emul_vd = 4'd2;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									case (reduced_lmul)
										3'd3: uop_index_max = 5'd1;
									endcase
									case (csr_lmul)
										3'd0, 3'd1, 3'd2: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd0;
											emul_max = 4'd0;
										end
										3'd3: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd1;
											emul_max = 4'd1;
										end
									endcase
								end
							endcase
						NF2:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd1;
										3'd1: uop_index_max = 5'd3;
										3'd2: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd1;
											emul_max = 4'd1;
										end
										3'd1: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
										3'd2: begin
											emul_vd = 4'd2;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd6, 3'd7: uop_index_max = 5'd1;
										3'd0: uop_index_max = 5'd3;
										3'd1: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd1;
											emul_max = 4'd1;
										end
										3'd0: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
										3'd1: begin
											emul_vd = 4'd2;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd6: uop_index_max = 5'd1;
										3'd7: uop_index_max = 5'd3;
										3'd0: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd1;
											emul_max = 4'd1;
										end
										3'd7: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
										3'd0: begin
											emul_vd = 4'd2;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0, 3'd1: uop_index_max = 5'd1;
										3'd2: uop_index_max = 5'd3;
										3'd3: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd7, 3'd0, 3'd1: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd1;
											emul_max = 4'd1;
										end
										3'd2: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
										3'd3: begin
											emul_vd = 4'd2;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0, 3'd1, 3'd2: uop_index_max = 5'd1;
										3'd3: uop_index_max = 5'd3;
									endcase
									case (csr_lmul)
										3'd0, 3'd1, 3'd2: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd1;
											emul_max = 4'd1;
										end
										3'd3: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
									endcase
								end
							endcase
						NF3:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd2;
										3'd1: uop_index_max = 5'd5;
									endcase
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd4;
											emul_max = 4'd4;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd6;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd6, 3'd7: uop_index_max = 5'd2;
										3'd0: uop_index_max = 5'd5;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd4;
											emul_max = 4'd4;
										end
										3'd0: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd6;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd6: uop_index_max = 5'd2;
										3'd7: uop_index_max = 5'd5;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd4;
											emul_max = 4'd4;
										end
										3'd7: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd6;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0, 3'd1: uop_index_max = 5'd2;
										3'd2: uop_index_max = 5'd5;
									endcase
									case (csr_lmul)
										3'd7, 3'd0, 3'd1: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd4;
											emul_max = 4'd4;
										end
										3'd2: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd6;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0, 3'd1, 3'd2: uop_index_max = 5'd2;
										3'd3: uop_index_max = 5'd5;
									endcase
									case (csr_lmul)
										3'd0, 3'd1, 3'd2: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd4;
											emul_max = 4'd4;
										end
										3'd3: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd6;
											emul_max = 4'd6;
										end
									endcase
								end
							endcase
						NF4:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd3;
										3'd1: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd6, 3'd7: uop_index_max = 5'd3;
										3'd0: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
										3'd0: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd6: uop_index_max = 5'd3;
										3'd7: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
										3'd7: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0, 3'd1: uop_index_max = 5'd3;
										3'd2: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd7, 3'd0, 3'd1: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
										3'd2: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0, 3'd1, 3'd2: uop_index_max = 5'd3;
										3'd3: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd0, 3'd1, 3'd2: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd2;
											emul_max = 4'd2;
										end
										3'd3: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
							endcase
						NF5:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									uop_index_max = 5'd4;
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd5;
											emul_max = 4'd5;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									uop_index_max = 5'd4;
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd5;
											emul_max = 4'd5;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									uop_index_max = 5'd4;
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd5;
											emul_max = 4'd5;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									uop_index_max = 5'd4;
									case (csr_lmul)
										3'd7, 3'd0, 3'd1: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd5;
											emul_max = 4'd5;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									uop_index_max = 5'd4;
									case (csr_lmul)
										3'd0, 3'd1, 3'd2: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd5;
											emul_max = 4'd5;
										end
									endcase
								end
							endcase
						NF6:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									uop_index_max = 5'd5;
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd6;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									uop_index_max = 5'd5;
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd6;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									uop_index_max = 5'd5;
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd6;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									uop_index_max = 5'd5;
									case (csr_lmul)
										3'd7, 3'd0, 3'd1: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd6;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									uop_index_max = 5'd5;
									case (csr_lmul)
										3'd0, 3'd1, 3'd2: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd6;
											emul_max = 4'd6;
										end
									endcase
								end
							endcase
						NF7:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									uop_index_max = 5'd6;
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd7;
											emul_max = 4'd7;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									uop_index_max = 5'd6;
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd7;
											emul_max = 4'd7;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									uop_index_max = 5'd6;
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd7;
											emul_max = 4'd7;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									uop_index_max = 5'd6;
									case (csr_lmul)
										3'd7, 3'd0, 3'd1: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd7;
											emul_max = 4'd7;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									uop_index_max = 5'd6;
									case (csr_lmul)
										3'd0, 3'd1, 3'd2: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd7;
											emul_max = 4'd7;
										end
									endcase
								end
							endcase
						NF8:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									uop_index_max = 5'd7;
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									uop_index_max = 5'd7;
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									uop_index_max = 5'd7;
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									uop_index_max = 5'd7;
									case (csr_lmul)
										3'd7, 3'd0, 3'd1: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									uop_index_max = 5'd7;
									case (csr_lmul)
										3'd0, 3'd1, 3'd2: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
							endcase
					endcase
				3'd1, 3'd3:
					case (inst_nf)
						NF1:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									case (reduced_lmul)
										3'd1: uop_index_max = 5'd1;
										3'd2: uop_index_max = 5'd3;
										3'd3: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd0;
											emul_vs2 = 4'd0;
											emul_max = 4'd0;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = sv2v_cast_4({1'b0, csr_lmul});
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
										3'd2: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = sv2v_cast_4({1'b0, csr_lmul});
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
										3'd3: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = sv2v_cast_4({1'b0, csr_lmul});
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd0: uop_index_max = 5'd1;
										3'd1: uop_index_max = 5'd3;
										3'd2: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd0;
											emul_vs2 = 4'd0;
											emul_max = 4'd0;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = 4'd1;
											emul_max = 4'd1;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = 4'd2;
											emul_max = 4'd2;
										end
										3'd2: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd7: uop_index_max = 5'd1;
										3'd0: uop_index_max = 5'd3;
										3'd1: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd0;
											emul_vs2 = 4'd0;
											emul_max = 4'd0;
										end
										3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd0;
											emul_vs2 = 4'd1;
											emul_max = 4'd1;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = 4'd2;
											emul_max = 4'd2;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									case (reduced_lmul)
										3'd1: uop_index_max = 5'd1;
										3'd2: uop_index_max = 5'd3;
										3'd3: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd0;
											emul_vs2 = 4'd0;
											emul_max = 4'd0;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = 4'd0;
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
										3'd2: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = 4'd1;
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
										3'd3: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = 4'd2;
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									case (reduced_lmul)
										3'd1: uop_index_max = 5'd1;
										3'd2: uop_index_max = 5'd3;
										3'd3: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd0;
											emul_vs2 = 4'd0;
											emul_max = 4'd0;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = 4'd0;
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
										3'd2: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = 4'd0;
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
										3'd3: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = sv2v_cast_4({1'b0, csr_lmul});
											emul_vs2 = 4'd1;
											emul_max = sv2v_cast_4({1'b0, csr_lmul});
										end
									endcase
								end
							endcase
						NF2:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd1;
										3'd1: uop_index_max = 5'd3;
										3'd2: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd1;
											emul_vs2 = 4'd0;
											emul_max = 4'd1;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd2;
											emul_vs2 = sv2v_cast_4({1'b0, csr_lmul});
											emul_max = 4'd2;
										end
										3'd2: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd3;
											emul_vs2 = sv2v_cast_4({1'b0, csr_lmul});
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd6, 3'd7: uop_index_max = 5'd1;
										3'd0: uop_index_max = 5'd3;
										3'd1: uop_index_max = 5'd7;
										3'd2: uop_index_max = 5'd15;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd1;
											emul_vs2 = 4'd0;
											emul_max = 4'd1;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd1;
											emul_vs2 = 4'd1;
											emul_max = 4'd1;
										end
										3'd1: begin
											emul_vd = 4'd1;
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd2;
											emul_max = 4'd2;
										end
										3'd2: begin
											emul_vd = 4'd2;
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd6: uop_index_max = 5'd1;
										3'd7: uop_index_max = 5'd3;
										3'd0: uop_index_max = 5'd7;
										3'd1: uop_index_max = 5'd15;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd1;
											emul_vs2 = 4'd0;
											emul_max = 4'd1;
										end
										3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd1;
											emul_vs2 = 4'd1;
											emul_max = 4'd1;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd1;
											emul_vs2 = 4'd2;
											emul_max = 4'd2;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd1;
										3'd1: uop_index_max = 5'd3;
										3'd2: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd1;
											emul_vs2 = 4'd0;
											emul_max = 4'd1;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd0;
											emul_max = 4'd2;
										end
										3'd2: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd1;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd1;
										3'd1: uop_index_max = 5'd3;
										3'd2: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd1;
											emul_vs2 = 4'd0;
											emul_max = 4'd1;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd0;
											emul_max = 4'd2;
										end
										3'd2: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd0;
											emul_max = 4'd3;
										end
									endcase
								end
							endcase
						NF3:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd2;
										3'd1: uop_index_max = 5'd5;
									endcase
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd4;
											emul_vs2 = 4'd0;
											emul_max = 4'd4;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd6;
											emul_vs2 = sv2v_cast_4({1'b0, csr_lmul});
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd6, 3'd7: uop_index_max = 5'd2;
										3'd0: uop_index_max = 5'd5;
										3'd1: uop_index_max = 5'd11;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd4;
											emul_vs2 = 4'd0;
											emul_max = 4'd4;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd4;
											emul_vs2 = 4'd1;
											emul_max = 4'd4;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd2;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd6: uop_index_max = 5'd2;
										3'd7: uop_index_max = 5'd5;
										3'd0: uop_index_max = 5'd11;
										3'd1: uop_index_max = 5'd23;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd4;
											emul_vs2 = 4'd0;
											emul_max = 4'd4;
										end
										3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd4;
											emul_vs2 = 4'd1;
											emul_max = 4'd4;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd4;
											emul_vs2 = 4'd2;
											emul_max = 4'd2;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd2;
										3'd1: uop_index_max = 5'd5;
									endcase
									case (csr_lmul)
										3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd4;
											emul_vs2 = 4'd0;
											emul_max = 4'd4;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd0;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd2;
										3'd1: uop_index_max = 5'd5;
									endcase
									case (csr_lmul)
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd4;
											emul_vs2 = 4'd0;
											emul_max = 4'd4;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd0;
											emul_max = 4'd6;
										end
									endcase
								end
							endcase
						NF4:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd3;
										3'd1: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd0;
											emul_max = 4'd2;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd3;
											emul_vs2 = sv2v_cast_4({1'b0, csr_lmul});
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd6, 3'd7: uop_index_max = 5'd3;
										3'd0: uop_index_max = 5'd7;
										3'd1: uop_index_max = 5'd15;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd0;
											emul_max = 4'd2;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd1;
											emul_max = 4'd2;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd2;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd6: uop_index_max = 5'd3;
										3'd7: uop_index_max = 5'd7;
										3'd0: uop_index_max = 5'd15;
										3'd1: uop_index_max = 5'd31;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd0;
											emul_max = 4'd2;
										end
										3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd1;
											emul_max = 4'd2;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd2;
											emul_max = 4'd2;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd3;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd3;
										3'd1: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd0;
											emul_max = 4'd2;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd0;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									case (reduced_lmul)
										3'd6, 3'd7, 3'd0: uop_index_max = 5'd3;
										3'd1: uop_index_max = 5'd7;
									endcase
									case (csr_lmul)
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd2;
											emul_vs2 = 4'd0;
											emul_max = 4'd2;
										end
										3'd1: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd0;
											emul_max = 4'd3;
										end
									endcase
								end
							endcase
						NF5:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									uop_index_max = 5'd4;
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd5;
											emul_vs2 = 4'd0;
											emul_max = 4'd5;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd6, 3'd7: uop_index_max = 5'd4;
										3'd0: uop_index_max = 5'd9;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd5;
											emul_vs2 = 4'd0;
											emul_max = 4'd5;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd5;
											emul_vs2 = 4'd1;
											emul_max = 4'd5;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd6: uop_index_max = 5'd4;
										3'd7: uop_index_max = 5'd9;
										3'd0: uop_index_max = 5'd19;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd5;
											emul_vs2 = 4'd0;
											emul_max = 4'd5;
										end
										3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd5;
											emul_vs2 = 4'd1;
											emul_max = 4'd5;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd5;
											emul_vs2 = 4'd2;
											emul_max = 4'd5;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									uop_index_max = 5'd4;
									case (csr_lmul)
										3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd5;
											emul_vs2 = 4'd0;
											emul_max = 4'd5;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									uop_index_max = 5'd4;
									case (csr_lmul)
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd5;
											emul_vs2 = 4'd0;
											emul_max = 4'd5;
										end
									endcase
								end
							endcase
						NF6:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									uop_index_max = 5'd5;
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd0;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd6, 3'd7: uop_index_max = 5'd5;
										3'd0: uop_index_max = 5'd11;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd0;
											emul_max = 4'd6;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd1;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd6: uop_index_max = 5'd5;
										3'd7: uop_index_max = 5'd11;
										3'd0: uop_index_max = 5'd23;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd0;
											emul_max = 4'd6;
										end
										3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd1;
											emul_max = 4'd6;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd2;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									uop_index_max = 5'd5;
									case (csr_lmul)
										3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd0;
											emul_max = 4'd6;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									uop_index_max = 5'd5;
									case (csr_lmul)
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd6;
											emul_vs2 = 4'd0;
											emul_max = 4'd6;
										end
									endcase
								end
							endcase
						NF7:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									uop_index_max = 5'd6;
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd7;
											emul_vs2 = 4'd0;
											emul_max = 4'd7;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd6, 3'd7: uop_index_max = 5'd6;
										3'd0: uop_index_max = 5'd13;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd7;
											emul_vs2 = 4'd0;
											emul_max = 4'd7;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd7;
											emul_vs2 = 4'd1;
											emul_max = 4'd7;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd6: uop_index_max = 5'd6;
										3'd7: uop_index_max = 5'd13;
										3'd0: uop_index_max = 5'd27;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd7;
											emul_vs2 = 4'd0;
											emul_max = 4'd7;
										end
										3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd7;
											emul_vs2 = 4'd1;
											emul_max = 4'd7;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd7;
											emul_vs2 = 4'd2;
											emul_max = 4'd7;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									uop_index_max = 5'd6;
									case (csr_lmul)
										3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd7;
											emul_vs2 = 4'd0;
											emul_max = 4'd7;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									uop_index_max = 5'd6;
									case (csr_lmul)
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd7;
											emul_vs2 = 4'd0;
											emul_max = 4'd7;
										end
									endcase
								end
							endcase
						NF8:
							case ({inst_funct3, csr_sew})
								{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: begin
									uop_index_max = 5'd7;
									case (csr_lmul)
										3'd6, 3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd0;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_16, 3'd0}, {SEW_32, 3'd1}: begin
									case (reduced_lmul)
										3'd6, 3'd7: uop_index_max = 5'd7;
										3'd0: uop_index_max = 5'd15;
									endcase
									case (csr_lmul)
										3'd6, 3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd0;
											emul_max = 4'd3;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd1;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_32, 3'd0}: begin
									case (reduced_lmul)
										3'd6: uop_index_max = 5'd7;
										3'd7: uop_index_max = 5'd15;
										3'd0: uop_index_max = 5'd31;
									endcase
									case (csr_lmul)
										3'd6: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd0;
											emul_max = 4'd3;
										end
										3'd7: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd1;
											emul_max = 4'd3;
										end
										3'd0: begin
											emul_vd = sv2v_cast_4({1'b0, csr_lmul});
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd2;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd1}, {SEW_16, 3'd2}: begin
									uop_index_max = 5'd7;
									case (csr_lmul)
										3'd7, 3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd0;
											emul_max = 4'd3;
										end
									endcase
								end
								{SEW_8, 3'd2}: begin
									uop_index_max = 5'd7;
									case (csr_lmul)
										3'd0: begin
											emul_vd = 4'd0;
											emul_vd_nf = 4'd3;
											emul_vs2 = 4'd0;
											emul_max = 4'd3;
										end
									endcase
								end
							endcase
					endcase
				3'd4:
					case (inst_funct6[5:3])
						TILESEW8: emul_max = 4'd0;
						TILESEW16: begin
							emul_max = 4'd1;
							uop_index_max = (csr_vl > 8 ? 5'd1 : 5'd0);
						end
						TILESEW32: begin
							emul_max = 4'd2;
							if (csr_vl > 12)
								uop_index_max = 5'd3;
							else if (csr_vl > 8)
								uop_index_max = 5'd2;
							else if (csr_vl > 4)
								uop_index_max = 5'd1;
							else
								uop_index_max = 5'd0;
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
		eew_max = 3'd0;
		if (valid_lsu)
			case (funct6_lsu[5-:3])
				3'd0:
					case (funct6_lsu[2-:2])
						2'd0, 2'd1, 2'd3:
							case (inst_funct3)
								SEW_8: begin
									eew_vd = 3'd2;
									eew_max = 3'd2;
								end
								SEW_16: begin
									eew_vd = 3'd3;
									eew_max = 3'd3;
								end
								SEW_32: begin
									eew_vd = 3'd4;
									eew_max = 3'd4;
								end
							endcase
						2'd2:
							case (inst_funct3)
								SEW_8: begin
									eew_vd = 3'd1;
									eew_max = 3'd1;
								end
							endcase
					endcase
				3'd2:
					case (inst_funct3)
						SEW_8: begin
							eew_vd = 3'd2;
							eew_max = 3'd2;
						end
						SEW_16: begin
							eew_vd = 3'd3;
							eew_max = 3'd3;
						end
						SEW_32: begin
							eew_vd = 3'd4;
							eew_max = 3'd4;
						end
					endcase
				3'd1, 3'd3:
					case ({inst_funct3, csr_sew})
						{SEW_8, 3'd0}: begin
							eew_vd = 3'd2;
							eew_vs2 = 3'd2;
							eew_max = 3'd2;
						end
						{SEW_8, 3'd1}: begin
							eew_vd = 3'd3;
							eew_vs2 = 3'd2;
							eew_max = 3'd3;
						end
						{SEW_8, 3'd2}: begin
							eew_vd = 3'd4;
							eew_vs2 = 3'd2;
							eew_max = 3'd4;
						end
						{SEW_16, 3'd0}: begin
							eew_vd = 3'd2;
							eew_vs2 = 3'd3;
							eew_max = 3'd3;
						end
						{SEW_16, 3'd1}: begin
							eew_vd = 3'd3;
							eew_vs2 = 3'd3;
							eew_max = 3'd3;
						end
						{SEW_16, 3'd2}: begin
							eew_vd = 3'd4;
							eew_vs2 = 3'd3;
							eew_max = 3'd4;
						end
						{SEW_32, 3'd0}: begin
							eew_vd = 3'd2;
							eew_vs2 = 3'd4;
							eew_max = 3'd4;
						end
						{SEW_32, 3'd1}: begin
							eew_vd = 3'd3;
							eew_vs2 = 3'd4;
							eew_max = 3'd4;
						end
						{SEW_32, 3'd2}: begin
							eew_vd = 3'd4;
							eew_vs2 = 3'd4;
							eew_max = 3'd4;
						end
					endcase
				3'd4:
					case (csr_sew)
						3'd0, 3'd1, 3'd2:
							case (inst_funct6[5:3])
								TILESEW8: begin
									eew_mt = 3'd2;
									eew_max = 3'd2;
								end
								TILESEW16: begin
									eew_mt = 3'd3;
									eew_max = 3'd3;
								end
								TILESEW32: begin
									eew_mt = 3'd4;
									eew_max = 3'd4;
								end
							endcase
					endcase
			endcase
	end
	assign inst_encoding_correct = (check_special & check_common) & valid_lsu;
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
	assign vd_index_start = {1'b0, inst_vd};
	always @(*) begin
		if (_sv2v_0)
			;
		case (emul_vd_nf)
			4'd1: vd_index_offset = 5'd1;
			4'd4: vd_index_offset = 5'd2;
			4'd2: vd_index_offset = 5'd3;
			4'd5: vd_index_offset = 5'd4;
			4'd6: vd_index_offset = 5'd5;
			4'd7: vd_index_offset = 5'd6;
			4'd3: vd_index_offset = 5'd7;
			default: vd_index_offset = 'b0;
		endcase
	end
	assign vd_index_end = {1'b0, inst_vd + vd_index_offset};
	always @(*) begin
		if (_sv2v_0)
			;
		check_vd_overlap_vs2 = 'b0;
		case (emul_vs2)
			4'd0: check_vd_overlap_vs2 = ({1'b0, inst_vs2} < vd_index_start) || ({1'b0, inst_vs2} > vd_index_end);
			4'd1: check_vd_overlap_vs2 = ({1'b0, inst_vs2[4:1]} < vd_index_start[5:1]) || ({1'b0, inst_vs2[4:1]} > vd_index_end[5:1]);
			4'd2: check_vd_overlap_vs2 = ({1'b0, inst_vs2[4:2]} < vd_index_start[5:2]) || ({1'b0, inst_vs2[4:2]} > vd_index_end[5:2]);
			4'd3: check_vd_overlap_vs2 = ({1'b0, inst_vs2[4:3]} < vd_index_start[5:3]) || ({1'b0, inst_vs2[4:3]} > vd_index_end[5:3]);
		endcase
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
		check_special = 'b0;
		case (inst_funct6[2:0])
			UNIT_STRIDE:
				case (inst_umop)
					US_REGULAR: check_special = (inst_opcode == 2'd0 ? check_vd_overlap_v0 : 1'b1);
					US_WHOLE_REGISTER: check_special = inst_vm & ((inst_opcode == 2'd0) || ((inst_opcode == 2'd1) & (inst_funct3 == SEW_8)));
					US_MASK: check_special = (inst_vm & (inst_funct3 == SEW_8)) & (inst_funct6[5:3] == 'b0);
					US_FAULT_FIRST: check_special = check_vd_overlap_v0 & (inst_opcode == 2'd0);
				endcase
			CONSTANT_STRIDE: check_special = (inst_opcode == 2'd0 ? check_vd_overlap_v0 : 1'b1);
			UNORDERED_INDEX, ORDERED_INDEX:
				if (inst_nf == NF1)
					case ({inst_funct3, csr_sew})
						{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: check_special = (inst_opcode == 2'd0 ? check_vd_overlap_v0 : 1'b1);
						{SEW_16, 3'd0}, {SEW_32, 3'd1}, {SEW_32, 3'd0}: check_special = (inst_opcode == 2'd0 ? check_vd_overlap_v0 & check_vd_part_overlap_vs2 : check_vd_overlap_vs2);
						{SEW_8, 3'd1}, {SEW_16, 3'd2}: check_special = (inst_opcode == 2'd0 ? check_vd_overlap_v0 & check_vs2_part_overlap_vd_2_1 : check_vd_overlap_vs2);
						{SEW_8, 3'd2}: check_special = (inst_opcode == 2'd0 ? check_vd_overlap_v0 & check_vs2_part_overlap_vd_4_1 : check_vd_overlap_vs2);
					endcase
				else
					case ({inst_funct3, csr_sew})
						{SEW_8, 3'd0}, {SEW_16, 3'd1}, {SEW_32, 3'd2}: check_special = (inst_opcode == 2'd0 ? check_vd_overlap_v0 & check_vd_overlap_vs2 : 1'b1);
						default: check_special = (inst_opcode == 2'd0 ? check_vd_overlap_v0 & check_vd_overlap_vs2 : check_vd_overlap_vs2);
					endcase
			TILE_LDST: check_special = ((inst_vm & check_evl_not_0) & check_vstart_sle_evl) & (csr_mtwiden != 2'b00);
		endcase
	end
	assign check_common = (((((!csr_vill || (funct6_lsu[2-:2] == 2'd1)) & check_vd_align) & check_vs2_align) & check_vd_in_range) & check_sew) & check_lmul;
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
		case (emul_vd_nf)
			4'd0: check_vd_cmp = 'd31;
			4'd1: check_vd_cmp = 'd30;
			4'd4: check_vd_cmp = 'd29;
			4'd2: check_vd_cmp = 'd28;
			4'd5: check_vd_cmp = 'd27;
			4'd6: check_vd_cmp = 'd26;
			4'd7: check_vd_cmp = 'd25;
			4'd3: check_vd_cmp = 'd24;
			default: check_vd_cmp = 'b0;
		endcase
	end
	assign check_vd_in_range = (inst_funct6[2:0] == TILE_LDST ? 1'b1 : (emul_vd_nf != 4'd8 ? inst_vd <= check_vd_cmp : 'b0));
	assign check_sew = eew_max != 3'd0;
	assign check_lmul = emul_max != 4'd8;
	always @(*) begin
		if (_sv2v_0)
			;
		evl = csr_vl;
		case (inst_funct6[2:0])
			UNIT_STRIDE:
				case (inst_umop)
					US_WHOLE_REGISTER:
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
					US_MASK: evl = {3'b000, csr_vl[7:3]} + (csr_vl[2:0] != 'b0);
				endcase
			TILE_LDST: evl = (csr_vl > 16 ? 16 : csr_vl);
		endcase
	end
	assign check_evl_not_0 = |evl;
	assign check_vstart_sle_evl = {1'b0, csr_vstart} < evl;
	assign force_vma_agnostic = (((check_vd_overlap_vs2 == 1'b0) & (eew_vd != eew_vs2)) & (eew_vd != 3'd0)) & (eew_vs2 != 3'd0);
	assign force_vta_agnostic = (eew_vd == 3'd1) | ((((check_vd_overlap_vs2 == 1'b0) & (eew_vd != eew_vs2)) & (eew_vd != 3'd0)) & (eew_vs2 != 3'd0));
	assign lcmd_valid_o = inst_encoding_correct;
	assign lcmd_o[198-:148] = inst_i;
	assign lcmd_o[50-:3] = 3'd0;
	assign lcmd_o[47-:3] = eew_vs2;
	assign lcmd_o[44-:3] = eew_vd;
	assign lcmd_o[41-:3] = eew_mt;
	assign lcmd_o[38-:3] = eew_max;
	assign lcmd_o[35-:4] = 4'd8;
	assign lcmd_o[31-:4] = emul_vs2;
	assign lcmd_o[27-:4] = emul_vd;
	assign lcmd_o[23-:4] = emul_max;
	assign lcmd_o[19-:5] = 'b0;
	assign lcmd_o[14-:5] = uop_index_max;
	assign lcmd_o[9-:8] = evl;
	assign lcmd_o[1] = force_vma_agnostic;
	assign lcmd_o[0] = force_vta_agnostic;
	initial _sv2v_0 = 0;
endmodule
