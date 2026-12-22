// 原始实现  hdl/verilog/rvv/design/rvv_backend_alu_unit_other.sv
// CoralNPU M4 | rvv_backend_alu_unit_other | SV → Verilog
module rvv_backend_alu_unit_other (
	alu_uop_valid_i,
	alu_uop_i,
	result_valid_o,
	result_o
);
	reg _sv2v_0;
	input wire alu_uop_valid_i;  // 输入 算术逻辑单元 uop 有效
	input wire [596:0] alu_uop_i;  // 输入 算术逻辑单元 uop
	output reg result_valid_o;  // 输出 有效
	output wire [260:0] result_o;  // 输出 result
	wire [3:0] rob_entry;
	wire [5:0] uop_funct6;
	wire [2:0] uop_funct3;
	wire [2:0] vd_eew;
	wire [127:0] v0_data;
	wire [4:0] vs1_opcode;
	wire [127:0] vs1_data;
	wire [127:0] vs2_data;
	wire [2:0] vs2_eew;
	wire [31:0] rs1_data;
	wire [2:0] uop_index;
	reg [15:0] v0_data_in_use;
	reg [127:0] src2_data;
	reg [127:0] src1_data;
	reg [127:0] result_data;
	reg [127:0] result_data_extend;
	reg [127:0] result_data_vmerge;
	genvar _gv_j_11;
	assign rob_entry = alu_uop_i[564-:4];
	assign uop_funct6 = alu_uop_i[560-:6];
	assign uop_funct3 = alu_uop_i[554-:3];
	assign v0_data = alu_uop_i[532-:128];
	assign vd_eew = alu_uop_i[274-:3];
	assign vs1_opcode = alu_uop_i[271-:5];
	assign vs1_data = alu_uop_i[266-:128];
	assign rs1_data = alu_uop_i[170:139];
	assign vs2_data = alu_uop_i[136-:128];
	assign vs2_eew = alu_uop_i[7-:3];
	assign uop_index = alu_uop_i[2-:3];
	localparam OPFVF = 3'b101;
	localparam OPFVV = 3'b001;
	localparam OPIVI = 3'b011;
	localparam OPIVV = 3'b000;
	localparam OPIVX = 3'b100;
	localparam OPMVV = 3'b010;
	localparam OPMVX = 3'b110;
	localparam VFMERGE_VFMV = 6'b010111;
	localparam VMERGE_VMV = 6'b010111;
	localparam VMV_X_S = 5'b00000;
	localparam VSEXT_VF2 = 5'b00111;
	localparam VSEXT_VF4 = 5'b00101;
	localparam VSMUL_VMVNRR = 6'b100111;
	localparam VWRFUNARY0 = 6'b010000;
	localparam VWRXUNARY0 = 6'b010000;
	localparam VXUNARY0 = 6'b010010;
	localparam VZEXT_VF2 = 5'b00110;
	localparam VZEXT_VF4 = 5'b00100;
	always @(*) begin
		if (_sv2v_0)
			;
		result_valid_o = 'b0;
		case (uop_funct3)
			OPIVV, OPIVX:
				case (uop_funct6[5-:6])
					VMERGE_VMV: result_valid_o = alu_uop_valid_i;
				endcase
			OPIVI:
				case (uop_funct6[5-:6])
					VMERGE_VMV, VSMUL_VMVNRR: result_valid_o = alu_uop_valid_i;
				endcase
			OPMVV:
				case (uop_funct6[5-:6])
					VXUNARY0:
						case (vs1_opcode)
							VZEXT_VF2, VSEXT_VF2, VZEXT_VF4, VSEXT_VF4: result_valid_o = alu_uop_valid_i;
						endcase
					VWRXUNARY0:
						case (vs1_opcode)
							VMV_X_S: result_valid_o = alu_uop_valid_i;
						endcase
				endcase
			OPMVX:
				case (uop_funct6[5-:6])
					VWRXUNARY0: result_valid_o = alu_uop_valid_i;
				endcase
			OPFVV:
				case (uop_funct6[5-:6])
					VWRFUNARY0: result_valid_o = alu_uop_valid_i;
				endcase
			OPFVF:
				case (uop_funct6[5-:6])
					VFMERGE_VFMV, VWRFUNARY0: result_valid_o = alu_uop_valid_i;
				endcase
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		src2_data = 'b0;
		src1_data = 'b0;
		case (uop_funct3)
			OPIVV:
				case (uop_funct6[5-:6])
					VMERGE_VMV:
						if (alu_uop_i[535])
							src1_data = vs1_data;
						else begin
							src2_data = vs2_data;
							src1_data = vs1_data;
						end
				endcase
			OPIVX:
				case (uop_funct6[5-:6])
					VMERGE_VMV:
						if (alu_uop_i[535] == 1'b1) begin : sv2v_autoblock_1
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vd_eew)
									3'd2: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = rs1_data[0+:8];
									end
									3'd3: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = rs1_data[8+:8];
									end
									3'd4: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[16+:8];
										src1_data[((4 * i) + 3) * 8+:8] = rs1_data[24+:8];
									end
								endcase
						end
						else begin
							src2_data = vs2_data;
							begin : sv2v_autoblock_2
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									case (vs2_eew)
										3'd2: begin
											src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 1) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 3) * 8+:8] = rs1_data[0+:8];
										end
										3'd3: begin
											src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 3) * 8+:8] = rs1_data[8+:8];
										end
										3'd4: begin
											src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = rs1_data[16+:8];
											src1_data[((4 * i) + 3) * 8+:8] = rs1_data[24+:8];
										end
									endcase
							end
						end
				endcase
			OPIVI:
				case (uop_funct6[5-:6])
					VMERGE_VMV:
						if (alu_uop_i[535] == 1'b1) begin : sv2v_autoblock_3
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vd_eew)
									3'd2: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = rs1_data[0+:8];
									end
									3'd3: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = rs1_data[8+:8];
									end
									3'd4: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[16+:8];
										src1_data[((4 * i) + 3) * 8+:8] = rs1_data[24+:8];
									end
								endcase
						end
						else begin
							src2_data = vs2_data;
							begin : sv2v_autoblock_4
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									case (vs2_eew)
										3'd2: begin
											src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 1) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 3) * 8+:8] = rs1_data[0+:8];
										end
										3'd3: begin
											src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 3) * 8+:8] = rs1_data[8+:8];
										end
										3'd4: begin
											src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = rs1_data[16+:8];
											src1_data[((4 * i) + 3) * 8+:8] = rs1_data[24+:8];
										end
									endcase
							end
						end
					VSMUL_VMVNRR:
						if (alu_uop_i[535])
							src2_data = vs2_data;
				endcase
			OPMVV:
				case (uop_funct6[5-:6])
					VXUNARY0:
						case (vs1_opcode)
							VZEXT_VF2, VSEXT_VF2:
								if (uop_index[0] == 1'b0)
									src2_data = {2 {vs2_data[0+:64]}};
								else
									src2_data = {2 {vs2_data[64+:64]}};
							VZEXT_VF4, VSEXT_VF4:
								if (uop_index[1:0] == 2'b00)
									src2_data = {4 {vs2_data[0+:32]}};
								else if (uop_index[1:0] == 2'b01)
									src2_data = {4 {vs2_data[32+:32]}};
								else if (uop_index[1:0] == 2'b10)
									src2_data = {4 {vs2_data[64+:32]}};
								else
									src2_data = {4 {vs2_data[96+:32]}};
						endcase
					VWRXUNARY0:
						if (vs1_opcode == VMV_X_S)
							case (vs2_eew)
								3'd2: src2_data[0+:32] = {{24 {vs2_data[7]}}, vs2_data[0+:8]};
								3'd3: src2_data[0+:32] = {{16 {vs2_data[15]}}, vs2_data[0+:16]};
								3'd4: src2_data[0+:32] = {vs2_data[0+:32]};
							endcase
				endcase
			OPMVX:
				case (uop_funct6[5-:6])
					VWRXUNARY0:
						case (vd_eew)
							3'd2: src1_data[0+:8] = rs1_data[0+:8];
							3'd3: src1_data[0+:16] = rs1_data[0+:16];
							3'd4: src1_data[0+:32] = rs1_data[0+:32];
						endcase
				endcase
			OPFVF:
				case (uop_funct6[5-:6])
					VFMERGE_VFMV:
						if (alu_uop_i[535] == 1'b1) begin : sv2v_autoblock_5
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vd_eew)
									3'd4: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[16+:8];
										src1_data[((4 * i) + 3) * 8+:8] = rs1_data[24+:8];
									end
								endcase
						end
						else begin
							src2_data = vs2_data;
							begin : sv2v_autoblock_6
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									case (vs2_eew)
										3'd4: begin
											src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = rs1_data[16+:8];
											src1_data[((4 * i) + 3) * 8+:8] = rs1_data[24+:8];
										end
									endcase
							end
						end
					VWRFUNARY0:
						case (vd_eew)
							3'd4: src1_data[0+:32] = rs1_data[0+:32];
						endcase
				endcase
			OPFVV:
				case (uop_funct6[5-:6])
					VWRFUNARY0:
						case (vs2_eew)
							3'd4: src2_data[0+:32] = vs2_data[0+:32];
						endcase
				endcase
		endcase
	end
	generate
		for (_gv_j_11 = 0; _gv_j_11 < 4; _gv_j_11 = _gv_j_11 + 1) begin : EXE_EXTEND
			localparam j = _gv_j_11;
			always @(*) begin
				if (_sv2v_0)
					;
				result_data_extend[j * 32+:32] = 'b0;
				case (vs1_opcode)
					VZEXT_VF2:
						case (vs2_eew)
							3'd2: begin
								result_data_extend[(2 * j) * 16+:16] = {8'b00000000, src2_data[(2 * j) * 8+:8]};
								result_data_extend[((2 * j) + 1) * 16+:16] = {8'b00000000, src2_data[((2 * j) + 1) * 8+:8]};
							end
							3'd3: result_data_extend[j * 32+:32] = {16'b0000000000000000, src2_data[j * 16+:16]};
						endcase
					VSEXT_VF2:
						case (vs2_eew)
							3'd2: begin
								result_data_extend[(2 * j) * 16+:16] = {{8 {src2_data[(((2 * j) + 1) * 8) - 1]}}, src2_data[(2 * j) * 8+:8]};
								result_data_extend[((2 * j) + 1) * 16+:16] = {{8 {src2_data[(((2 * j) + 2) * 8) - 1]}}, src2_data[((2 * j) + 1) * 8+:8]};
							end
							3'd3: result_data_extend[j * 32+:32] = {{16 {src2_data[((j + 1) * 16) - 1]}}, src2_data[j * 16+:16]};
						endcase
					VZEXT_VF4:
						case (vs2_eew)
							3'd2: result_data_extend[j * 32+:32] = {24'b000000000000000000000000, src2_data[j * 8+:8]};
						endcase
					VSEXT_VF4:
						case (vs2_eew)
							3'd2: result_data_extend[j * 32+:32] = {{24 {src2_data[((j + 1) * 8) - 1]}}, src2_data[j * 8+:8]};
						endcase
				endcase
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		v0_data_in_use = 'b0;
		case (vs2_eew)
			3'd2: v0_data_in_use = v0_data[{uop_index, {4 {1'b0}}}+:16];
			3'd3: v0_data_in_use = {{8 {1'b0}}, v0_data[{uop_index, {3 {1'b0}}}+:8]};
			3'd4: v0_data_in_use = {{12 {1'b0}}, v0_data[{uop_index, {2 {1'b0}}}+:4]};
		endcase
	end
	generate
		for (_gv_j_11 = 0; _gv_j_11 < 4; _gv_j_11 = _gv_j_11 + 1) begin : EXE_VMERGE
			localparam j = _gv_j_11;
			always @(*) begin
				if (_sv2v_0)
					;
				result_data_vmerge[j * 32+:32] = 'b0;
				case (vs2_eew)
					3'd2: begin
						result_data_vmerge[(4 * j) * 8+:8] = (v0_data_in_use[4 * j] ? src1_data[(4 * j) * 8+:8] : src2_data[(4 * j) * 8+:8]);
						result_data_vmerge[((4 * j) + 1) * 8+:8] = (v0_data_in_use[(4 * j) + 1] ? src1_data[((4 * j) + 1) * 8+:8] : src2_data[((4 * j) + 1) * 8+:8]);
						result_data_vmerge[((4 * j) + 2) * 8+:8] = (v0_data_in_use[(4 * j) + 2] ? src1_data[((4 * j) + 2) * 8+:8] : src2_data[((4 * j) + 2) * 8+:8]);
						result_data_vmerge[((4 * j) + 3) * 8+:8] = (v0_data_in_use[(4 * j) + 3] ? src1_data[((4 * j) + 3) * 8+:8] : src2_data[((4 * j) + 3) * 8+:8]);
					end
					3'd3: begin
						result_data_vmerge[(2 * j) * 16+:16] = (v0_data_in_use[2 * j] ? src1_data[(2 * j) * 16+:16] : src2_data[(2 * j) * 16+:16]);
						result_data_vmerge[((2 * j) + 1) * 16+:16] = (v0_data_in_use[(2 * j) + 1] ? src1_data[((2 * j) + 1) * 16+:16] : src2_data[((2 * j) + 1) * 16+:16]);
					end
					3'd4: result_data_vmerge[j * 32+:32] = (v0_data_in_use[j] ? src1_data[j * 32+:32] : src2_data[j * 32+:32]);
				endcase
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		result_data = 'b0;
		case (uop_funct3)
			OPIVV, OPIVX, OPIVI:
				case (uop_funct6[5-:6])
					VMERGE_VMV:
						if (alu_uop_i[535] == 1'b0)
							result_data = result_data_vmerge;
						else
							result_data = src1_data;
					VSMUL_VMVNRR: result_data = src2_data;
				endcase
			OPMVV:
				case (uop_funct6[5-:6])
					VXUNARY0: result_data = result_data_extend;
					VWRXUNARY0: result_data = src2_data;
				endcase
			OPMVX:
				case (uop_funct6[5-:6])
					VWRXUNARY0: result_data = src1_data;
				endcase
			OPFVF:
				case (uop_funct6[5-:6])
					VFMERGE_VFMV:
						if (alu_uop_i[535] == 1'b0)
							result_data = result_data_vmerge;
						else
							result_data = src1_data;
					VWRFUNARY0: result_data = src1_data;
				endcase
			OPFVV:
				case (uop_funct6[5-:6])
					VWRFUNARY0: result_data = src2_data;
				endcase
		endcase
	end
	assign result_o[260-:32] = alu_uop_i[596-:32];
	assign result_o[228-:4] = rob_entry;
	assign result_o[224-:128] = result_data;
	assign result_o[96] = result_valid_o;
	assign result_o[95-:16] = 'b0;
	assign result_o[79-:80] = 'b0;
	initial _sv2v_0 = 0;
endmodule
