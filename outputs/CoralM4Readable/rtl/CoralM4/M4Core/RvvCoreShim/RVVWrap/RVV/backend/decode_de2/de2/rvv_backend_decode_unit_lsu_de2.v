// 原始实现  hdl/verilog/rvv/design/rvv_backend_decode_unit_lsu_de2.sv
// CoralNPU M4 | rvv_backend_decode_unit_lsu_de2 | SV → Verilog
module rvv_backend_decode_unit_lsu_de2 (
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
	wire [2:0] inst_nf;
	wire [0:0] inst_vm;
	wire [4:0] inst_vs2;
	wire [4:0] inst_umop;
	wire [2:0] inst_funct3;
	wire [4:0] inst_vd;
	wire [1:0] inst_opcode;
	wire lsu_is_store;
	wire [52:0] vector_csr_lsu;
	wire [6:0] csr_vstart;
	wire [31:0] rs1;
	wire [4:0] uop_index_max;
	wire [2:0] reduced_lmul;
	wire [3:0] emul_vd;
	wire [3:0] emul_vs2;
	wire [3:0] emul_max;
	wire [2:0] eew_vd;
	wire [2:0] eew_vs2;
	wire [2:0] eew_max;
	wire valid_lsu_opcode;
	reg valid_lsu_mop;
	wire [4:0] uop_index_base;
	wire [35:0] uop_index_current;
	reg [5:0] first_uop_valid;
	reg [5:0] last_uop_valid;
	wire [4:0] uop_exe_unit;
	reg [2:0] uop_class;
	reg [317:0] vector_csr;
	reg [29:0] vd_index;
	reg [17:0] vd_offset;
	reg vd_valid;
	reg vs3_valid;
	reg [29:0] vs2_index;
	reg [17:0] vs2_offset;
	reg [5:0] vs2_valid;
	wire mt_valid;
	reg [29:0] uop_index;
	reg [17:0] seg_field_index;
	reg [5:0] pshrob_valid;
	wire pshlsu_valid;
	reg [5:0] funct6_lsu;
	assign inst_funct6 = (lcmd_valid_i ? lcmd_i[160:155] : 'b0);
	assign inst_nf = (lcmd_valid_i ? lcmd_i[160:158] : 'b0);
	assign inst_vm = (lcmd_valid_i ? lcmd_i[154] : 'b0);
	assign inst_vs2 = (lcmd_valid_i ? lcmd_i[153:149] : 'b0);
	assign inst_umop = (lcmd_valid_i ? lcmd_i[153:149] : 'b0);
	assign inst_funct3 = (lcmd_valid_i ? lcmd_i[143:141] : 'b0);
	assign inst_vd = (lcmd_valid_i ? lcmd_i[140:136] : 'b0);
	assign inst_opcode = (lcmd_valid_i ? lcmd_i[162-:2] : 2'd2);
	assign vector_csr_lsu = (lcmd_valid_i ? lcmd_i[103-:53] : 'b0);
	assign csr_vstart = (lcmd_valid_i ? lcmd_i[94-:7] : 'b0);
	assign rs1 = (lcmd_valid_i ? lcmd_i[135-:32] : 'b0);
	assign uop_index_max = (lcmd_valid_i ? lcmd_i[14-:5] : 'b0);
	assign emul_vd = (lcmd_valid_i ? lcmd_i[27-:4] : 4'd8);
	assign emul_vs2 = (lcmd_valid_i ? lcmd_i[31-:4] : 4'd8);
	assign emul_max = (lcmd_valid_i ? lcmd_i[23-:4] : 4'd8);
	assign eew_vd = (lcmd_valid_i ? lcmd_i[44-:3] : 3'd0);
	assign eew_vs2 = (lcmd_valid_i ? lcmd_i[47-:3] : 3'd0);
	assign eew_max = (lcmd_valid_i ? lcmd_i[38-:3] : 3'd0);
	assign reduced_lmul = (lcmd_valid_i ? lcmd_i[76-:3] : 3'd4);
	assign valid_lsu_opcode = (inst_opcode == 2'd0) || (inst_opcode == 2'd1);
	assign lsu_is_store = inst_opcode == 2'd1;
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
	assign uop_index_base = uop_index_remain_i;
	genvar _gv_j_18;
	generate
		for (_gv_j_18 = 0; _gv_j_18 < 6; _gv_j_18 = _gv_j_18 + 1) begin : GET_UOP_INDEX
			localparam j = _gv_j_18;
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
					uop_valid_o[i] = lcmd_valid_i & (uop_index_current[i * 6+:6] <= {1'b0, uop_index_max});
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_2
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_UOP_LAST
					first_uop_valid[i] = uop_index_current[(i * 6) + 4-:5] == 'b0;
					last_uop_valid[i] = uop_index_current[(i * 6) + 4-:5] == uop_index_max;
				end
		end
	end
	assign uop_exe_unit = (inst_funct6[2:0] == TILE_LDST ? 5'd16 : 5'd7);
	always @(*) begin
		if (_sv2v_0)
			;
		uop_class = 3'd0;
		case (inst_opcode)
			2'd0:
				case (inst_funct6[2:0])
					TILE_LDST, UNIT_STRIDE, CONSTANT_STRIDE: uop_class = 3'd0;
					UNORDERED_INDEX, ORDERED_INDEX: uop_class = 3'd2;
				endcase
			2'd1:
				case (inst_funct6[2:0])
					UNIT_STRIDE, CONSTANT_STRIDE: uop_class = 3'd4;
					UNORDERED_INDEX, ORDERED_INDEX: uop_class = 3'd6;
					TILE_LDST: uop_class = 3'd0;
				endcase
		endcase
	end
	function automatic [6:0] sv2v_cast_7;
		input reg [6:0] inp;  // 输入 inp
		sv2v_cast_7 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_3
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_UOP_VCSR
					vector_csr[i * 53+:53] = vector_csr_lsu;
					if (funct6_lsu[0] != 1'd0)
						case ({eew_vd, eew_vs2})
							6'h13: vector_csr[(i * 53) + 43-:7] = (sv2v_cast_7({uop_index[(i * 5) + 4-:4], 4'b0000}) < csr_vstart ? csr_vstart : sv2v_cast_7({uop_index[(i * 5) + 4-:4], 4'b0000}));
							6'h1c: vector_csr[(i * 53) + 43-:7] = (sv2v_cast_7({uop_index[(i * 5) + 4-:4], 3'b000}) < csr_vstart ? csr_vstart : sv2v_cast_7({uop_index[(i * 5) + 4-:4], 3'b000}));
							6'h14: vector_csr[(i * 53) + 43-:7] = (sv2v_cast_7({uop_index[(i * 5) + 4-:3], 4'b0000}) < csr_vstart ? csr_vstart : sv2v_cast_7({uop_index[(i * 5) + 4-:3], 4'b0000}));
							default:
								case (eew_max)
									3'd2: vector_csr[(i * 53) + 43-:7] = (sv2v_cast_7({uop_index[(i * 5) + 4-:5], 4'b0000}) < csr_vstart ? csr_vstart : sv2v_cast_7({uop_index[(i * 5) + 4-:5], 4'b0000}));
									3'd3: vector_csr[(i * 53) + 43-:7] = (sv2v_cast_7({uop_index[(i * 5) + 4-:5], 3'b000}) < csr_vstart ? csr_vstart : sv2v_cast_7({uop_index[(i * 5) + 4-:5], 3'b000}));
									3'd4: vector_csr[(i * 53) + 43-:7] = (sv2v_cast_7({uop_index[(i * 5) + 4-:5], 2'b00}) < csr_vstart ? csr_vstart : sv2v_cast_7({uop_index[(i * 5) + 4-:5], 2'b00}));
								endcase
						endcase
				end
		end
	end
	localparam NF2 = 3'b001;
	localparam NF3 = 3'b010;
	localparam NF4 = 3'b011;
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_4
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_VD_OFFSET
					vd_offset[i * 3+:3] = 'b0;
					case (inst_funct6[2:0])
						UNIT_STRIDE:
							case (inst_umop)
								US_REGULAR, US_FAULT_FIRST:
									case ({inst_nf, emul_vd})
										{NF2, 4'd2}: vd_offset[i * 3+:3] = {uop_index_current[i * 6], uop_index_current[(i * 6) + 2-:2]};
										{NF2, 4'd1}: vd_offset[i * 3+:3] = {1'b0, uop_index_current[i * 6], uop_index_current[(i * 6) + 1]};
										{NF3, 4'd1}:
											case (uop_index_current[(i * 6) + 4-:5])
												5'd1: vd_offset[i * 3+:3] = 3'd2;
												5'd2: vd_offset[i * 3+:3] = 3'd4;
												5'd3: vd_offset[i * 3+:3] = 3'd1;
												5'd4: vd_offset[i * 3+:3] = 3'd3;
												default: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
											endcase
										{NF4, 4'd1}: vd_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1-:2], uop_index_current[(i * 6) + 2]};
										default: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									endcase
								US_WHOLE_REGISTER: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
								US_MASK: vd_offset[i * 3+:3] = 'b0;
							endcase
						CONSTANT_STRIDE:
							case ({inst_nf, emul_vd})
								{NF2, 4'd2}: vd_offset[i * 3+:3] = {uop_index_current[i * 6], uop_index_current[(i * 6) + 2-:2]};
								{NF2, 4'd1}: vd_offset[i * 3+:3] = {1'b0, uop_index_current[i * 6], uop_index_current[(i * 6) + 1]};
								{NF3, 4'd1}:
									case (uop_index_current[(i * 6) + 4-:5])
										5'd1: vd_offset[i * 3+:3] = 3'd2;
										5'd2: vd_offset[i * 3+:3] = 3'd4;
										5'd3: vd_offset[i * 3+:3] = 3'd1;
										5'd4: vd_offset[i * 3+:3] = 3'd3;
										default: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									endcase
								{NF4, 4'd1}: vd_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1-:2], uop_index_current[(i * 6) + 2]};
								default: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
							endcase
						UNORDERED_INDEX, ORDERED_INDEX:
							case ({eew_vs2, eew_vd})
								6'h12, 6'h1b, 6'h24, 6'h13, 6'h1c, 6'h14:
									case ({inst_nf, emul_vd})
										{NF2, 4'd2}: vd_offset[i * 3+:3] = {uop_index_current[i * 6], uop_index_current[(i * 6) + 2-:2]};
										{NF2, 4'd1}: vd_offset[i * 3+:3] = {1'b0, uop_index_current[i * 6], uop_index_current[(i * 6) + 1]};
										{NF3, 4'd1}:
											case (uop_index_current[(i * 6) + 4-:5])
												5'd1: vd_offset[i * 3+:3] = 3'd2;
												5'd2: vd_offset[i * 3+:3] = 3'd4;
												5'd3: vd_offset[i * 3+:3] = 3'd1;
												5'd4: vd_offset[i * 3+:3] = 3'd3;
												default: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
											endcase
										{NF4, 4'd1}: vd_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1-:2], uop_index_current[(i * 6) + 2]};
										default: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
									endcase
								6'h1a, 6'h23:
									case (emul_vs2)
										4'd0: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
										4'd1: vd_offset[i * 3+:3] = (reduced_lmul == 3'd0 ? uop_index_current[(i * 6) + 3-:3] : uop_index_current[(i * 6) + 2-:3]);
										4'd2:
											case (inst_nf)
												NF2:
													case (reduced_lmul)
														3'd0, 3'd1: vd_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 1], uop_index_current[(i * 6) + 2]};
														default: vd_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1-:2], 1'b0};
													endcase
												NF3:
													case (reduced_lmul)
														3'd0, 3'd1:
															case (uop_index_current[(i * 6) + 4-:4])
																4'd1: vd_offset[i * 3+:3] = 3'd2;
																4'd2: vd_offset[i * 3+:3] = 3'd4;
																4'd3: vd_offset[i * 3+:3] = 3'd1;
																4'd4: vd_offset[i * 3+:3] = 3'd3;
																default: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 3-:3];
															endcase
														default: vd_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1-:2], 1'b0};
													endcase
												NF4:
													case (reduced_lmul)
														3'd0, 3'd1: vd_offset[i * 3+:3] = {uop_index_current[(i * 6) + 2-:2], uop_index_current[(i * 6) + 3]};
														default: vd_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1-:2], 1'b0};
													endcase
												default: vd_offset[i * 3+:3] = (reduced_lmul == 3'd7 ? uop_index_current[(i * 6) + 2-:3] : {1'b0, uop_index_current[(i * 6) + 2-:2]});
											endcase
										4'd3:
											if (inst_nf == NF2)
												case (reduced_lmul)
													3'd0, 3'd1, 3'd2: vd_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1], uop_index_current[(i * 6) + 3-:2]};
													default: vd_offset[i * 3+:3] = {uop_index_current[i * 6], 2'b00};
												endcase
											else
												case (reduced_lmul)
													3'd0, 3'd1, 3'd2: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 3-:3];
													default: vd_offset[i * 3+:3] = 'b0;
												endcase
									endcase
								6'h22:
									case (emul_vs2)
										4'd0, 4'd1, 4'd2:
											case (reduced_lmul)
												3'd7: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 3-:3];
												3'd0: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 4-:3];
												default: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
											endcase
										4'd3:
											case (reduced_lmul)
												3'd7:
													case (inst_nf)
														NF2: vd_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 1], 1'b0};
														NF3, NF4: vd_offset[i * 3+:3] = {uop_index_current[(i * 6) + 2-:2], 1'b0};
														default: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 3-:3];
													endcase
												3'd0, 3'd1:
													case (inst_nf)
														NF2: vd_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2], uop_index_current[(i * 6) + 3]};
														NF3:
															case (uop_index_current[(i * 6) + 4-:3])
																3'd1: vd_offset[i * 3+:3] = 3'd2;
																3'd2: vd_offset[i * 3+:3] = 3'd4;
																3'd3: vd_offset[i * 3+:3] = 3'd1;
																3'd4: vd_offset[i * 3+:3] = 3'd3;
																default: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 4-:3];
															endcase
														NF4: vd_offset[i * 3+:3] = {uop_index_current[(i * 6) + 3-:2], uop_index_current[(i * 6) + 4]};
														default: vd_offset[i * 3+:3] = uop_index_current[(i * 6) + 4-:3];
													endcase
												default: vd_offset[i * 3+:3] = {uop_index_current[(i * 6) + 1-:2], 1'b0};
											endcase
									endcase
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
				begin : GET_VD
					vd_index[i * 5+:5] = inst_vd + {2'b00, vd_offset[i * 3+:3]};
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		if (uop_exe_unit == 5'd16) begin
			vs3_valid = 1'b0;
			vd_valid = 1'b0;
		end
		else if (inst_opcode == 2'd1) begin
			vs3_valid = 1'b1;
			vd_valid = 1'b0;
		end
		else begin
			vs3_valid = 1'b0;
			vd_valid = 1'b1;
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		vs2_offset = 'b0;
		vs2_valid = 'b0;
		begin : sv2v_autoblock_6
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_VS2_OFFSET
					case (inst_funct6[2:0])
						UNORDERED_INDEX, ORDERED_INDEX: begin
							vs2_valid[i] = 1'b1;
							case ({eew_vs2, eew_vd})
								6'h12, 6'h1b, 6'h24:
									case (emul_vs2)
										4'd1:
											case (inst_nf)
												NF2: vs2_offset[i * 3+:3] = (reduced_lmul == 3'd1 ? {2'b00, uop_index_current[(i * 6) + 1]} : 'b0);
												NF3: vs2_offset[i * 3+:3] = (reduced_lmul == 3'd1 ? {2'b00, uop_index_current[i * 6+:6] >= 'd3} : 'b0);
												NF4: vs2_offset[i * 3+:3] = (reduced_lmul == 3'd1 ? {2'b00, uop_index_current[(i * 6) + 2]} : 'b0);
												default: vs2_offset[i * 3+:3] = (reduced_lmul == 3'd1 ? {2'b00, uop_index_current[i * 6]} : 'b0);
											endcase
										4'd2:
											case (reduced_lmul)
												3'd1: vs2_offset[i * 3+:3] = (inst_nf == NF2 ? {2'b00, uop_index_current[(i * 6) + 1]} : uop_index_current[(i * 6) + 2-:3]);
												3'd2: vs2_offset[i * 3+:3] = (inst_nf == NF2 ? {1'b0, uop_index_current[(i * 6) + 2-:2]} : {1'b0, uop_index_current[(i * 6) + 1-:2]});
												default: vs2_offset[i * 3+:3] = 'b0;
											endcase
										4'd3: vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
										default: vs2_offset[i * 3+:3] = 'b0;
									endcase
								6'h1a, 6'h23:
									case (emul_vs2)
										4'd1: vs2_offset[i * 3+:3] = (reduced_lmul == 3'd0 ? {2'b00, uop_index_current[i * 6]} : 'b0);
										4'd2:
											case (reduced_lmul)
												3'd1:
													case (inst_nf)
														NF2: vs2_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2], uop_index_current[i * 6]};
														NF3: vs2_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 3-:3] >= 3'd3, uop_index_current[i * 6]};
														NF4: vs2_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 3], uop_index_current[i * 6]};
														default: vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
													endcase
												3'd0: vs2_offset[i * 3+:3] = {2'b00, uop_index_current[i * 6]};
												default: vs2_offset[i * 3+:3] = 'b0;
											endcase
										4'd3:
											case (reduced_lmul)
												3'd0, 3'd1, 3'd2: vs2_offset[i * 3+:3] = (inst_nf == NF2 ? {uop_index_current[(i * 6) + 3-:2], uop_index_current[i * 6]} : uop_index_current[(i * 6) + 2-:3]);
												default: vs2_offset[i * 3+:3] = 'b0;
											endcase
										default: vs2_offset[i * 3+:3] = 'b0;
									endcase
								6'h22:
									case (emul_vs2)
										4'd1, 4'd2: begin
											case (reduced_lmul)
												3'd7: vs2_offset[i * 3+:3] = {2'b00, uop_index_current[i * 6]};
												3'd0: vs2_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 1-:2]};
												default: vs2_offset[i * 3+:3] = 'b0;
											endcase
											vs2_valid[i] = 1'b1;
										end
										4'd3: begin
											case (reduced_lmul)
												3'd1:
													case (inst_nf)
														NF2: vs2_offset[i * 3+:3] = {uop_index_current[(i * 6) + 3], uop_index_current[(i * 6) + 1-:2]};
														NF3: vs2_offset[i * 3+:3] = {uop_index_current[(i * 6) + 4-:3] >= 3'd3, uop_index_current[(i * 6) + 1-:2]};
														NF4: vs2_offset[i * 3+:3] = {uop_index_current[(i * 6) + 4], uop_index_current[(i * 6) + 1-:2]};
														default: vs2_offset[i * 3+:3] = uop_index_current[(i * 6) + 2-:3];
													endcase
												3'd0: vs2_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 1-:2]};
												3'd7: vs2_offset[i * 3+:3] = {2'b00, uop_index_current[i * 6]};
												default: vs2_offset[i * 3+:3] = 'b0;
											endcase
											vs2_valid[i] = 1'b1;
										end
										default: begin
											vs2_offset[i * 3+:3] = 'b0;
											vs2_valid[i] = 1'b1;
										end
									endcase
								6'h13, 6'h1c:
									case (emul_vs2)
										4'd0: begin
											vs2_offset[i * 3+:3] = 'b0;
											vs2_valid[i] = 1'b1;
										end
										4'd1: begin
											vs2_offset[i * 3+:3] = (inst_nf == NF2 ? {2'b00, uop_index_current[(i * 6) + 2]} : {2'b00, uop_index_current[(i * 6) + 1]});
											vs2_valid[i] = 1'b1;
										end
										4'd2: begin
											vs2_offset[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
											vs2_valid[i] = 1'b1;
										end
									endcase
								6'h14:
									case (emul_vs2)
										4'd0: begin
											vs2_offset[i * 3+:3] = 'b0;
											vs2_valid[i] = 1'b1;
										end
										4'd1: begin
											vs2_offset[i * 3+:3] = {2'b00, uop_index_current[(i * 6) + 2]};
											vs2_valid[i] = 1'b1;
										end
									endcase
							endcase
						end
					endcase
				end
		end
	end
	assign mt_valid = lsu_is_store && (inst_funct6[2:0] == TILE_LDST);
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_7
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_VS2
					vs2_index[i * 5+:5] = inst_vs2 + {2'b00, vs2_offset[i * 3+:3]};
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_8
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
		begin : sv2v_autoblock_9
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : GET_SEG_INDEX
					if (inst_nf == NF2)
						seg_field_index[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2-:2]};
					else if (inst_nf == NF3)
						seg_field_index[i * 3+:3] = (uop_index_current[i * 6+:6] >= 6'd3 ? 'd1 : 'b0);
					else if (inst_nf == NF4)
						seg_field_index[i * 3+:3] = {2'b00, uop_index_current[(i * 6) + 2]};
					else
						seg_field_index[i * 3+:3] = 'b0;
					case (inst_funct6[2:0])
						UNORDERED_INDEX, ORDERED_INDEX:
							case ({eew_vs2, eew_vd})
								6'h1a, 6'h23:
									case (emul_vs2)
										4'd1, 4'd2:
											case (reduced_lmul)
												3'd0: seg_field_index[i * 3+:3] = {2'b00, uop_index_current[i * 6]};
												3'd1:
													case (inst_nf)
														NF3: seg_field_index[i * 3+:3] = {1'b0, uop_index_current[i * 6+:6] >= 'd6, uop_index_current[i * 6]};
														NF4: seg_field_index[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 3], uop_index_current[i * 6]};
														default: seg_field_index[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 2], uop_index_current[i * 6]};
													endcase
												default: seg_field_index[i * 3+:3] = 'b0;
											endcase
										4'd3:
											case (reduced_lmul)
												3'd0: seg_field_index[i * 3+:3] = {2'b00, uop_index_current[i * 6]};
												3'd1, 3'd2: seg_field_index[i * 3+:3] = {uop_index_current[(i * 6) + 3-:2], uop_index_current[i * 6]};
												default: seg_field_index[i * 3+:3] = 'b0;
											endcase
									endcase
								6'h22:
									case (reduced_lmul)
										3'd7: seg_field_index[i * 3+:3] = {2'b00, uop_index_current[i * 6]};
										3'd0: seg_field_index[i * 3+:3] = {1'b0, uop_index_current[(i * 6) + 1-:2]};
										3'd1:
											case (inst_nf)
												NF3: seg_field_index[i * 3+:3] = {uop_index_current[i * 6+:6] >= 'd12, uop_index_current[(i * 6) + 1-:2]};
												NF4: seg_field_index[i * 3+:3] = {uop_index_current[(i * 6) + 4], uop_index_current[(i * 6) + 1-:2]};
												default: seg_field_index[i * 3+:3] = {uop_index_current[(i * 6) + 3], uop_index_current[(i * 6) + 1-:2]};
											endcase
										default: seg_field_index[i * 3+:3] = 'b0;
									endcase
							endcase
					endcase
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_10
			reg signed [31:0] i;
			for (i = 0; i < 6; i = i + 1)
				begin : PSHROB_VLD
					if (uop_exe_unit == 5'd16)
						pshrob_valid[i] = 'b0;
					else
						case ({eew_vs2, eew_vd})
							6'h1a, 6'h23:
								case (reduced_lmul)
									3'd0, 3'd1, 3'd2: pshrob_valid[i] = uop_index_current[i * 6];
									default: pshrob_valid[i] = 'b1;
								endcase
							6'h22:
								case (reduced_lmul)
									3'd7: pshrob_valid[i] = uop_index_current[i * 6];
									3'd0, 3'd1: pshrob_valid[i] = uop_index_current[(i * 6) + 1-:2] == 2'b11;
									default: pshrob_valid[i] = 'b1;
								endcase
							default: pshrob_valid[i] = 'b1;
						endcase
				end
		end
	end
	assign pshlsu_valid = (uop_exe_unit == 5'd7) && !((inst_vm & !lsu_is_store) & ((funct6_lsu[5-:3] == 3'd0) || (funct6_lsu[5-:3] == 3'd2)));
	genvar _gv_j_19;
	generate
		for (_gv_j_19 = 0; _gv_j_19 < 6; _gv_j_19 = _gv_j_19 + 1) begin : ASSIGN_RES
			localparam j = _gv_j_19;
			assign uop_o[(j * 201) + 200-:32] = lcmd_i[198-:32];
			assign uop_o[(j * 201) + 167-:4] = lcmd_i[166-:4];
			assign uop_o[(j * 201) + 168] = 'b1;
			assign uop_o[(j * 201) + 163-:3] = inst_funct3;
			assign uop_o[(j * 201) + 160-:6] = funct6_lsu;
			assign uop_o[(j * 201) + 154-:5] = uop_exe_unit;
			assign uop_o[(j * 201) + 149-:3] = uop_class;
			assign uop_o[(j * 201) + 146] = lsu_is_store;
			assign uop_o[(j * 201) + 145-:53] = vector_csr[j * 53+:53];
			assign uop_o[(j * 201) + 92-:8] = lcmd_i[9-:8];
			assign uop_o[(j * 201) + 84] = 'b0;
			assign uop_o[(j * 201) + 83] = 'b0;
			assign uop_o[(j * 201) + 82] = lcmd_i[1];
			assign uop_o[(j * 201) + 81] = lcmd_i[0];
			assign uop_o[(j * 201) + 80] = inst_vm;
			assign uop_o[(j * 201) + 79] = 'b1;
			assign uop_o[(j * 201) + 78-:5] = (mt_valid ? inst_vd : vd_index[j * 5+:5]);
			assign uop_o[(j * 201) + 73-:3] = lcmd_i[44-:3];
			assign uop_o[(j * 201) + 70] = vd_valid;
			assign uop_o[(j * 201) + 69] = vs3_valid;
			assign uop_o[(j * 201) + 68] = 'b0;
			assign uop_o[(j * 201) + 67] = 'b0;
			assign uop_o[(j * 201) + 66] = mt_valid;
			assign uop_o[(j * 201) + 65-:3] = lcmd_i[41-:3];
			assign uop_o[(j * 201) + 62-:5] = 'b0;
			assign uop_o[(j * 201) + 57-:3] = 3'd0;
			assign uop_o[(j * 201) + 54] = 'b0;
			assign uop_o[(j * 201) + 53-:5] = vs2_index[j * 5+:5];
			assign uop_o[(j * 201) + 48-:3] = lcmd_i[47-:3];
			assign uop_o[(j * 201) + 45] = vs2_valid[j];
			assign uop_o[(j * 201) + 44-:32] = rs1;
			assign uop_o[(j * 201) + 12] = uop_exe_unit == 5'd16;
			assign uop_o[(j * 201) + 11-:5] = uop_index[j * 5+:5];
			assign uop_o[(j * 201) + 6] = first_uop_valid[j];
			assign uop_o[(j * 201) + 5] = last_uop_valid[j];
			assign uop_o[(j * 201) + 4-:3] = seg_field_index[j * 3+:3];
			assign uop_o[(j * 201) + 1] = pshrob_valid[j];
			assign uop_o[j * 201] = pshlsu_valid;
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
