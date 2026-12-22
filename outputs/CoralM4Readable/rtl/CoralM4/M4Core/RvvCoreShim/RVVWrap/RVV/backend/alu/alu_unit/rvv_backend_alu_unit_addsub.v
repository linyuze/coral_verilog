// 原始实现  hdl/verilog/rvv/design/rvv_backend_alu_unit_addsub.sv
// CoralNPU M4 | rvv_backend_alu_unit_addsub | SV → Verilog
module rvv_backend_alu_unit_addsub (
	alu_uop_valid_i,
	alu_uop_i,
	result_valid_o,
	result_o
);
	reg _sv2v_0;
	parameter CMP_SUPPORT = 1'b0;
	input wire alu_uop_valid_i;  // 输入 算术逻辑单元 uop 有效
	input wire [596:0] alu_uop_i;  // 输入 算术逻辑单元 uop
	output reg result_valid_o;  // 输出 有效
	output reg [505:0] result_o;  // 输出 result
	wire [5:0] uop_funct6;
	wire [2:0] uop_funct3;
	wire vm;
	wire [127:0] v0_data;
	wire [127:0] vs1_data;
	wire [127:0] vs2_data;
	wire [2:0] vs2_eew;
	wire [31:0] rs1_data;
	wire [2:0] uop_index;
	reg [15:0] v0_data_in_use;
	reg [127:0] src2_data;
	reg [127:0] src1_data;
	reg [15:0] src2_sgn;
	reg [15:0] src1_sgn;
	reg [15:0] cin;
	reg [127:0] product8;
	reg [15:0] cout8;
	reg [0:0] opcode;
	genvar _gv_j_7;
	assign uop_funct6 = alu_uop_i[560-:6];
	assign uop_funct3 = alu_uop_i[554-:3];
	assign vm = alu_uop_i[535];
	assign v0_data = alu_uop_i[532-:128];
	assign vs1_data = alu_uop_i[266-:128];
	assign rs1_data = alu_uop_i[170:139];
	assign vs2_data = alu_uop_i[136-:128];
	assign vs2_eew = alu_uop_i[7-:3];
	assign uop_index = alu_uop_i[2-:3];
	localparam OPIVI = 3'b011;
	localparam OPIVV = 3'b000;
	localparam OPIVX = 3'b100;
	localparam OPMVV = 3'b010;
	localparam OPMVX = 3'b110;
	localparam VAADD = 6'b001001;
	localparam VAADDU = 6'b001000;
	localparam VADC = 6'b010000;
	localparam VADD = 6'b000000;
	localparam VASUB = 6'b001011;
	localparam VASUBU = 6'b001010;
	localparam VMADC = 6'b010001;
	localparam VMAX = 6'b000111;
	localparam VMAXU = 6'b000110;
	localparam VMIN = 6'b000101;
	localparam VMINU = 6'b000100;
	localparam VMSBC = 6'b010011;
	localparam VMSEQ = 6'b011000;
	localparam VMSGT = 6'b011111;
	localparam VMSGTU = 6'b011110;
	localparam VMSLE = 6'b011101;
	localparam VMSLEU = 6'b011100;
	localparam VMSLT = 6'b011011;
	localparam VMSLTU = 6'b011010;
	localparam VMSNE = 6'b011001;
	localparam VRSUB = 6'b000011;
	localparam VSADD = 6'b100001;
	localparam VSADDU = 6'b100000;
	localparam VSBC = 6'b010010;
	localparam VSSUB = 6'b100011;
	localparam VSSUBU = 6'b100010;
	localparam VSUB = 6'b000010;
	localparam VWADD = 6'b110001;
	localparam VWADDU = 6'b110000;
	localparam VWADDU_W = 6'b110100;
	localparam VWADD_W = 6'b110101;
	localparam VWSUB = 6'b110011;
	localparam VWSUBU = 6'b110010;
	localparam VWSUBU_W = 6'b110110;
	localparam VWSUB_W = 6'b110111;
	always @(*) begin
		if (_sv2v_0)
			;
		result_valid_o = 'b0;
		if (CMP_SUPPORT)
			case (uop_funct3)
				OPIVV:
					case (uop_funct6[5-:6])
						VADD, VSUB, VSADD, VSSUB, VSADDU, VSSUBU, VADC, VSBC, VMADC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMINU, VMIN, VMAXU, VMAX: result_valid_o = alu_uop_valid_i;
					endcase
				OPIVX:
					case (uop_funct6[5-:6])
						VADD, VSUB, VRSUB, VSADD, VSSUB, VSADDU, VSSUBU, VADC, VSBC, VMADC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT, VMINU, VMIN, VMAXU, VMAX: result_valid_o = alu_uop_valid_i;
					endcase
				OPIVI:
					case (uop_funct6[5-:6])
						VADD, VRSUB, VSADD, VSADDU, VADC, VMADC, VMSEQ, VMSNE, VMSLEU, VMSLE, VMSGTU, VMSGT: result_valid_o = alu_uop_valid_i;
					endcase
				OPMVV:
					case (uop_funct6[5-:6])
						VWADDU, VWADD, VWSUBU, VWSUB, VWADDU_W, VWADD_W, VWSUBU_W, VWSUB_W, VAADDU, VAADD, VASUBU, VASUB: result_valid_o = alu_uop_valid_i;
					endcase
				OPMVX:
					case (uop_funct6[5-:6])
						VWADDU, VWADD, VWSUBU, VWSUB, VWADDU_W, VWADD_W, VWSUBU_W, VWSUB_W, VAADDU, VAADD, VASUBU, VASUB: result_valid_o = alu_uop_valid_i;
					endcase
			endcase
		else
			case (uop_funct3)
				OPIVV:
					case (uop_funct6[5-:6])
						VADD, VSUB, VSADD, VSSUB, VSADDU, VSSUBU, VADC, VSBC, VMINU, VMIN, VMAXU, VMAX: result_valid_o = alu_uop_valid_i;
					endcase
				OPIVX:
					case (uop_funct6[5-:6])
						VADD, VSUB, VRSUB, VSADD, VSSUB, VSADDU, VSSUBU, VADC, VSBC, VMINU, VMIN, VMAXU, VMAX: result_valid_o = alu_uop_valid_i;
					endcase
				OPIVI:
					case (uop_funct6[5-:6])
						VADD, VRSUB, VSADD, VSADDU, VADC: result_valid_o = alu_uop_valid_i;
					endcase
				OPMVV:
					case (uop_funct6[5-:6])
						VWADDU, VWADD, VWSUBU, VWSUB, VWADDU_W, VWADD_W, VWSUBU_W, VWSUB_W, VAADDU, VAADD, VASUBU, VASUB: result_valid_o = alu_uop_valid_i;
					endcase
				OPMVX:
					case (uop_funct6[5-:6])
						VWADDU, VWADD, VWSUBU, VWSUB, VWADDU_W, VWADD_W, VWSUBU_W, VWSUB_W, VAADDU, VAADD, VASUBU, VASUB: result_valid_o = alu_uop_valid_i;
					endcase
			endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		src2_data = vs2_data;
		src1_data = vs1_data;
		if (CMP_SUPPORT)
			case (uop_funct3)
				OPIVX:
					case (uop_funct6[5-:6])
						VADD, VSUB, VADC, VSBC, VMADC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VSADDU, VSADD, VSSUBU, VSSUB, VMINU, VMIN, VMAXU, VMAX: begin : sv2v_autoblock_1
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
						VMSGTU, VMSGT, VRSUB: begin
							begin : sv2v_autoblock_2
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									case (vs2_eew)
										3'd2: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[0+:8];
										end
										3'd3: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[8+:8];
										end
										3'd4: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[16+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[24+:8];
										end
									endcase
							end
							src1_data = vs2_data;
						end
					endcase
				OPIVI:
					case (uop_funct6[5-:6])
						VADD, VADC, VMADC, VMSEQ, VMSNE, VMSLEU, VMSLE, VSADDU, VSADD: begin : sv2v_autoblock_3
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
						VMSGTU, VMSGT, VRSUB: begin
							begin : sv2v_autoblock_4
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									case (vs2_eew)
										3'd2: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[0+:8];
										end
										3'd3: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[8+:8];
										end
										3'd4: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[16+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[24+:8];
										end
									endcase
							end
							src1_data = vs2_data;
						end
					endcase
				OPMVV:
					case (uop_funct6[5-:6])
						VWADDU, VWSUBU: begin : sv2v_autoblock_5
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd2:
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = 'b0;
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = 'b0;
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = 'b0;
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = 'b0;
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
									3'd3:
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = 'b0;
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = 'b0;
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 2) * 8+:8] = 'b0;
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 2) * 8+:8] = 'b0;
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
								endcase
						end
						VWADD, VWSUB: begin : sv2v_autoblock_6
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd2:
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = {8 {vs2_data[(((2 * i) + 1) * 8) - 1]}};
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = {8 {vs1_data[(((2 * i) + 1) * 8) - 1]}};
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 1) * 8)) - 1]}};
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 1) * 8)) - 1]}};
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
									3'd3:
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 2) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 2) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
								endcase
						end
						VWADDU_W, VWSUBU_W: begin : sv2v_autoblock_7
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd3:
										if (uop_index[0] == 1'b0) begin
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = 'b0;
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = 'b0;
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
									3'd4:
										if (uop_index[0] == 1'b0) begin
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = 'b0;
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 2) * 8+:8] = 'b0;
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
								endcase
						end
						VWADD_W, VWSUB_W: begin : sv2v_autoblock_8
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd3:
										if (uop_index[0] == 1'b0) begin
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = {8 {vs1_data[(((2 * i) + 1) * 8) - 1]}};
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 1) * 8)) - 1]}};
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
									3'd4:
										if (uop_index[0] == 1'b0) begin
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 2) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
								endcase
						end
					endcase
				OPMVX:
					case (uop_funct6[5-:6])
						VWADDU, VWSUBU: begin : sv2v_autoblock_9
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd2: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = 'b0;
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = 'b0;
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = 'b0;
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
									end
									3'd3: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = 'b0;
										src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = 'b0;
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 2) * 8+:8] = 'b0;
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
									end
								endcase
						end
						VWADD, VWSUB: begin : sv2v_autoblock_10
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd2: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = {8 {rs1_data[7]}};
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = {8 {rs1_data[7]}};
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = {8 {vs2_data[(((2 * i) + 1) * 8) - 1]}};
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 1) * 8)) - 1]}};
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
									end
									3'd3: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = {8 {rs1_data[15]}};
										src1_data[((4 * i) + 3) * 8+:8] = {8 {rs1_data[15]}};
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 2) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
									end
								endcase
						end
						VWADDU_W, VWSUBU_W: begin : sv2v_autoblock_11
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd3: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = 'b0;
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = 'b0;
									end
									3'd4: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = 'b0;
										src1_data[((4 * i) + 3) * 8+:8] = 'b0;
									end
								endcase
						end
						VWADD_W, VWSUB_W: begin : sv2v_autoblock_12
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd3: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = {8 {rs1_data[7]}};
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = {8 {rs1_data[7]}};
									end
									3'd4: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = {8 {rs1_data[15]}};
										src1_data[((4 * i) + 3) * 8+:8] = {8 {rs1_data[15]}};
									end
								endcase
						end
						VAADDU, VASUBU, VAADD, VASUB: begin : sv2v_autoblock_13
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
					endcase
			endcase
		else
			case (uop_funct3)
				OPIVX:
					case (uop_funct6[5-:6])
						VADD, VSUB, VADC, VSBC, VSADDU, VSADD, VSSUBU, VSSUB, VMINU, VMIN, VMAXU, VMAX: begin : sv2v_autoblock_14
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
						VRSUB: begin
							begin : sv2v_autoblock_15
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									case (vs2_eew)
										3'd2: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[0+:8];
										end
										3'd3: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[8+:8];
										end
										3'd4: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[16+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[24+:8];
										end
									endcase
							end
							src1_data = vs2_data;
						end
					endcase
				OPIVI:
					case (uop_funct6[5-:6])
						VADD, VADC, VSADDU, VSADD: begin : sv2v_autoblock_16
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
						VRSUB: begin
							begin : sv2v_autoblock_17
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									case (vs2_eew)
										3'd2: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[0+:8];
										end
										3'd3: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[8+:8];
										end
										3'd4: begin
											src2_data[(4 * i) * 8+:8] = rs1_data[0+:8];
											src2_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = rs1_data[16+:8];
											src2_data[((4 * i) + 3) * 8+:8] = rs1_data[24+:8];
										end
									endcase
							end
							src1_data = vs2_data;
						end
					endcase
				OPMVV:
					case (uop_funct6[5-:6])
						VWADDU, VWSUBU: begin : sv2v_autoblock_18
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd2:
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = 'b0;
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = 'b0;
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = 'b0;
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = 'b0;
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
									3'd3:
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = 'b0;
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = 'b0;
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 2) * 8+:8] = 'b0;
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 2) * 8+:8] = 'b0;
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
								endcase
						end
						VWADD, VWSUB: begin : sv2v_autoblock_19
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd2:
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = {8 {vs2_data[(((2 * i) + 1) * 8) - 1]}};
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = {8 {vs1_data[(((2 * i) + 1) * 8) - 1]}};
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 1) * 8)) - 1]}};
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 1) * 8)) - 1]}};
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
									3'd3:
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 2) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 2) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
								endcase
						end
						VWADDU_W, VWSUBU_W: begin : sv2v_autoblock_20
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd3:
										if (uop_index[0] == 1'b0) begin
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = 'b0;
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = 'b0;
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
									3'd4:
										if (uop_index[0] == 1'b0) begin
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = 'b0;
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 2) * 8+:8] = 'b0;
											src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
								endcase
						end
						VWADD_W, VWSUB_W: begin : sv2v_autoblock_21
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd3:
										if (uop_index[0] == 1'b0) begin
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = {8 {vs1_data[(((2 * i) + 1) * 8) - 1]}};
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 1) * 8)) - 1]}};
											src1_data[((4 * i) + 2) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
									3'd4:
										if (uop_index[0] == 1'b0) begin
											src1_data[(4 * i) * 8+:8] = vs1_data[(2 * i) * 8+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[((2 * i) + 1) * 8+:8];
											src1_data[((4 * i) + 2) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src1_data[(4 * i) * 8+:8] = vs1_data[64 + ((2 * i) * 8)+:8];
											src1_data[((4 * i) + 1) * 8+:8] = vs1_data[64 + (((2 * i) + 1) * 8)+:8];
											src1_data[((4 * i) + 2) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src1_data[((4 * i) + 3) * 8+:8] = {8 {vs1_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
								endcase
						end
					endcase
				OPMVX:
					case (uop_funct6[5-:6])
						VWADDU, VWSUBU: begin : sv2v_autoblock_22
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd2: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = 'b0;
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = 'b0;
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = 'b0;
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
									end
									3'd3: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = 'b0;
										src1_data[((4 * i) + 3) * 8+:8] = 'b0;
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = 'b0;
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 2) * 8+:8] = 'b0;
											src2_data[((4 * i) + 3) * 8+:8] = 'b0;
										end
									end
								endcase
						end
						VWADD, VWSUB: begin : sv2v_autoblock_23
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd2: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = {8 {rs1_data[7]}};
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = {8 {rs1_data[7]}};
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = {8 {vs2_data[(((2 * i) + 1) * 8) - 1]}};
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 1) * 8)) - 1]}};
											src2_data[((4 * i) + 2) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
									end
									3'd3: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = {8 {rs1_data[15]}};
										src1_data[((4 * i) + 3) * 8+:8] = {8 {rs1_data[15]}};
										if (uop_index[0] == 1'b0) begin
											src2_data[(4 * i) * 8+:8] = vs2_data[(2 * i) * 8+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[((2 * i) + 1) * 8+:8];
											src2_data[((4 * i) + 2) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(((2 * i) + 2) * 8) - 1]}};
										end
										else begin
											src2_data[(4 * i) * 8+:8] = vs2_data[64 + ((2 * i) * 8)+:8];
											src2_data[((4 * i) + 1) * 8+:8] = vs2_data[64 + (((2 * i) + 1) * 8)+:8];
											src2_data[((4 * i) + 2) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
											src2_data[((4 * i) + 3) * 8+:8] = {8 {vs2_data[(64 + (((2 * i) + 2) * 8)) - 1]}};
										end
									end
								endcase
						end
						VWADDU_W, VWSUBU_W: begin : sv2v_autoblock_24
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd3: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = 'b0;
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = 'b0;
									end
									3'd4: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = 'b0;
										src1_data[((4 * i) + 3) * 8+:8] = 'b0;
									end
								endcase
						end
						VWADD_W, VWSUB_W: begin : sv2v_autoblock_25
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd3: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = {8 {rs1_data[7]}};
										src1_data[((4 * i) + 2) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 3) * 8+:8] = {8 {rs1_data[7]}};
									end
									3'd4: begin
										src1_data[(4 * i) * 8+:8] = rs1_data[0+:8];
										src1_data[((4 * i) + 1) * 8+:8] = rs1_data[8+:8];
										src1_data[((4 * i) + 2) * 8+:8] = {8 {rs1_data[15]}};
										src1_data[((4 * i) + 3) * 8+:8] = {8 {rs1_data[15]}};
									end
								endcase
						end
						VAADDU, VASUBU, VAADD, VASUB: begin : sv2v_autoblock_26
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
					endcase
			endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		src2_sgn = 'b0;
		src1_sgn = 'b0;
		begin : sv2v_autoblock_27
			reg signed [31:0] i;
			for (i = 0; i < 16; i = i + 1)
				begin
					src2_sgn[i] = src2_data[(i * 8) + 7];
					src1_sgn[i] = src1_data[(i * 8) + 7];
				end
		end
	end
	function automatic [15:0] sv2v_cast_16;
		input reg [15:0] inp;  // 输入 inp
		sv2v_cast_16 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		v0_data_in_use = 'b0;
		case (vs2_eew)
			3'd2: v0_data_in_use = v0_data[{uop_index, {4 {1'b0}}}+:16];
			3'd3: v0_data_in_use = sv2v_cast_16(v0_data[{uop_index, {3 {1'b0}}}+:8]);
			3'd4: v0_data_in_use = sv2v_cast_16(v0_data[{uop_index, {2 {1'b0}}}+:4]);
		endcase
	end
	generate
		for (_gv_j_7 = 0; _gv_j_7 < 4; _gv_j_7 = _gv_j_7 + 1) begin : GET_CIN
			localparam j = _gv_j_7;
			always @(*) begin
				if (_sv2v_0)
					;
				cin[4 * j] = 'b0;
				cin[(4 * j) + 1] = 'b0;
				cin[(4 * j) + 2] = 'b0;
				cin[(4 * j) + 3] = 'b0;
				if (CMP_SUPPORT)
					case (uop_funct3)
						OPIVV, OPIVX, OPIVI:
							case (uop_funct6[5-:6])
								VADC, VSBC:
									case (vs2_eew)
										3'd2: begin
											cin[4 * j] = v0_data_in_use[4 * j];
											cin[(4 * j) + 1] = v0_data_in_use[(4 * j) + 1];
											cin[(4 * j) + 2] = v0_data_in_use[(4 * j) + 2];
											cin[(4 * j) + 3] = v0_data_in_use[(4 * j) + 3];
										end
										3'd3: begin
											cin[4 * j] = v0_data_in_use[2 * j];
											cin[(4 * j) + 1] = 'b0;
											cin[(4 * j) + 2] = v0_data_in_use[(2 * j) + 1];
											cin[(4 * j) + 3] = 'b0;
										end
										3'd4: begin
											cin[4 * j] = v0_data_in_use[j];
											cin[(4 * j) + 1] = 'b0;
											cin[(4 * j) + 2] = 'b0;
											cin[(4 * j) + 3] = 'b0;
										end
									endcase
								VMADC, VMSBC:
									case (vs2_eew)
										3'd2: begin
											cin[4 * j] = (vm ? 'b0 : v0_data_in_use[4 * j]);
											cin[(4 * j) + 1] = (vm ? 'b0 : v0_data_in_use[(4 * j) + 1]);
											cin[(4 * j) + 2] = (vm ? 'b0 : v0_data_in_use[(4 * j) + 2]);
											cin[(4 * j) + 3] = (vm ? 'b0 : v0_data_in_use[(4 * j) + 3]);
										end
										3'd3: begin
											cin[4 * j] = (vm ? 'b0 : v0_data_in_use[2 * j]);
											cin[(4 * j) + 1] = 'b0;
											cin[(4 * j) + 2] = (vm ? 'b0 : v0_data_in_use[(2 * j) + 1]);
											cin[(4 * j) + 3] = 'b0;
										end
										3'd4: begin
											cin[4 * j] = (vm ? 'b0 : v0_data_in_use[j]);
											cin[(4 * j) + 1] = 'b0;
											cin[(4 * j) + 2] = 'b0;
											cin[(4 * j) + 3] = 'b0;
										end
									endcase
							endcase
					endcase
				else
					case (uop_funct3)
						OPIVV, OPIVX, OPIVI:
							case (uop_funct6[5-:6])
								VADC, VSBC:
									case (vs2_eew)
										3'd2: begin
											cin[4 * j] = v0_data_in_use[4 * j];
											cin[(4 * j) + 1] = v0_data_in_use[(4 * j) + 1];
											cin[(4 * j) + 2] = v0_data_in_use[(4 * j) + 2];
											cin[(4 * j) + 3] = v0_data_in_use[(4 * j) + 3];
										end
										3'd3: begin
											cin[4 * j] = v0_data_in_use[2 * j];
											cin[(4 * j) + 1] = 'b0;
											cin[(4 * j) + 2] = v0_data_in_use[(2 * j) + 1];
											cin[(4 * j) + 3] = 'b0;
										end
										3'd4: begin
											cin[4 * j] = v0_data_in_use[j];
											cin[(4 * j) + 1] = 'b0;
											cin[(4 * j) + 2] = 'b0;
											cin[(4 * j) + 3] = 'b0;
										end
									endcase
							endcase
					endcase
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		opcode = 1'd0;
		if (CMP_SUPPORT)
			case (uop_funct3)
				OPIVV, OPIVX, OPIVI:
					case (uop_funct6[5-:6])
						VADD, VADC, VMADC, VSADDU, VSADD: opcode = 1'd0;
						VSUB, VRSUB, VSBC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT, VSSUBU, VSSUB, VMINU, VMIN, VMAXU, VMAX: opcode = 1'd1;
					endcase
				OPMVV, OPMVX:
					case (uop_funct6[5-:6])
						VWADDU, VWADD, VWADDU_W, VWADD_W, VAADDU, VAADD: opcode = 1'd0;
						VWSUBU, VWSUB, VWSUBU_W, VWSUB_W, VASUBU, VASUB: opcode = 1'd1;
					endcase
			endcase
		else
			case (uop_funct3)
				OPIVV, OPIVX, OPIVI:
					case (uop_funct6[5-:6])
						VADD, VADC, VSADDU, VSADD: opcode = 1'd0;
						VSUB, VRSUB, VSBC, VSSUBU, VSSUB, VMINU, VMIN, VMAXU, VMAX: opcode = 1'd1;
					endcase
				OPMVV, OPMVX:
					case (uop_funct6[5-:6])
						VWADDU, VWADD, VWADDU_W, VWADD_W, VAADDU, VAADD: opcode = 1'd0;
						VWSUBU, VWSUB, VWSUBU_W, VWSUB_W, VASUBU, VASUB: opcode = 1'd1;
					endcase
			endcase
	end
	function automatic [8:0] sv2v_cast_9;
		input reg [8:0] inp;  // 输入 inp
		sv2v_cast_9 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_28
			reg signed [31:0] i;
			for (i = 0; i < 16; i = i + 1)
				begin : VADDSUB_PROD8
					if (opcode == 1'd0)
						{cout8[i], product8[i * 8+:8]} = (sv2v_cast_9(src2_data[i * 8+:8]) + sv2v_cast_9(src1_data[i * 8+:8])) + cin[i];
					else
						{cout8[i], product8[i * 8+:8]} = (sv2v_cast_9(src2_data[i * 8+:8]) - sv2v_cast_9(src1_data[i * 8+:8])) - cin[i];
				end
		end
	end
	wire [32:1] sv2v_tmp_DEA74;
	assign sv2v_tmp_DEA74 = alu_uop_i[596-:32];
	always @(*) result_o[505-:32] = sv2v_tmp_DEA74;
	wire [4:1] sv2v_tmp_8A32B;
	assign sv2v_tmp_8A32B = alu_uop_i[564-:4];
	always @(*) result_o[473-:4] = sv2v_tmp_8A32B;
	wire [1:1] sv2v_tmp_1102A;
	assign sv2v_tmp_1102A = opcode;
	always @(*) result_o[469] = sv2v_tmp_1102A;
	wire [6:1] sv2v_tmp_0A615;
	assign sv2v_tmp_0A615 = alu_uop_i[560-:6];
	always @(*) result_o[468-:6] = sv2v_tmp_0A615;
	wire [3:1] sv2v_tmp_16DC8;
	assign sv2v_tmp_16DC8 = alu_uop_i[554-:3];
	always @(*) result_o[462-:3] = sv2v_tmp_16DC8;
	wire [1:1] sv2v_tmp_143DA;
	assign sv2v_tmp_143DA = 'b1;
	always @(*) result_o[459] = sv2v_tmp_143DA;
	wire [1:1] sv2v_tmp_B75EE;
	assign sv2v_tmp_B75EE = alu_uop_i[551];
	always @(*) result_o[458] = sv2v_tmp_B75EE;
	wire [7:1] sv2v_tmp_312FA;
	assign sv2v_tmp_312FA = alu_uop_i[550-:7];
	always @(*) result_o[457-:7] = sv2v_tmp_312FA;
	wire [8:1] sv2v_tmp_1D9AF;
	assign sv2v_tmp_1D9AF = alu_uop_i[543-:8];
	always @(*) result_o[450-:8] = sv2v_tmp_1D9AF;
	wire [1:1] sv2v_tmp_FA617;
	assign sv2v_tmp_FA617 = alu_uop_i[535];
	always @(*) result_o[442] = sv2v_tmp_FA617;
	wire [2:1] sv2v_tmp_2B52F;
	assign sv2v_tmp_2B52F = alu_uop_i[534-:2];
	always @(*) result_o[441-:2] = sv2v_tmp_2B52F;
	wire [3:1] sv2v_tmp_4552F;
	assign sv2v_tmp_4552F = alu_uop_i[7-:3];
	always @(*) result_o[183-:3] = sv2v_tmp_4552F;
	wire [1:1] sv2v_tmp_99365;
	assign sv2v_tmp_99365 = 'b0;
	always @(*) result_o[52] = sv2v_tmp_99365;
	wire [16:1] sv2v_tmp_7CBCD;
	assign sv2v_tmp_7CBCD = src2_sgn;
	always @(*) result_o[35-:16] = sv2v_tmp_7CBCD;
	wire [16:1] sv2v_tmp_586C0;
	assign sv2v_tmp_586C0 = src1_sgn;
	always @(*) result_o[19-:16] = sv2v_tmp_586C0;
	wire [1:1] sv2v_tmp_01EEA;
	assign sv2v_tmp_01EEA = alu_uop_i[3];
	always @(*) result_o[3] = sv2v_tmp_01EEA;
	wire [3:1] sv2v_tmp_5FE00;
	assign sv2v_tmp_5FE00 = alu_uop_i[2-:3];
	always @(*) result_o[2-:3] = sv2v_tmp_5FE00;
	wire [128:1] sv2v_tmp_B916A;
	assign sv2v_tmp_B916A = product8;
	always @(*) result_o[180-:128] = sv2v_tmp_B916A;
	wire [16:1] sv2v_tmp_A50F0;
	assign sv2v_tmp_A50F0 = cout8;
	always @(*) result_o[51-:16] = sv2v_tmp_A50F0;
	always @(*) begin
		if (_sv2v_0)
			;
		result_o[439-:128] = v0_data;
		result_o[311-:128] = alu_uop_i[403-:128];
		case (uop_funct3)
			OPIVV, OPIVX:
				case (uop_funct6[5-:6])
					VMINU, VMIN, VMAXU, VMAX: begin
						result_o[439-:128] = src2_data;
						result_o[311-:128] = src1_data;
					end
				endcase
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
