// 原始实现  hdl/verilog/rvv/design/rvv_backend_alu_unit_mask.sv
// 直接子实例  barrel_shifter ×1
// CoralNPU M4 | rvv_backend_alu_unit_mask | SV → Verilog
module rvv_backend_alu_unit_mask (
	alu_uop_valid_i,
	alu_uop_i,
	result_valid_o,
	result_o
);
	reg _sv2v_0;
	input wire alu_uop_valid_i;  // 输入 算术逻辑单元 uop 有效
	input wire [596:0] alu_uop_i;  // 输入 算术逻辑单元 uop
	output reg result_valid_o;  // 输出 有效
	output reg [260:0] result_o;  // 输出 result
	wire [3:0] rob_entry;
	wire [5:0] uop_funct6;
	wire [2:0] uop_funct3;
	wire [6:0] vstart;
	wire [127:0] vstart_elements_tmp;
	wire [127:0] vstart_elements;
	wire [7:0] vl;
	wire [127:0] v0_data;
	wire [127:0] vd_data;
	wire [2:0] vd_eew;
	wire [4:0] vs1_opcode;
	wire [127:0] vs1_data;
	wire [127:0] vs2_data;
	wire [2:0] vs2_eew;
	wire [31:0] rs1_data;
	wire [2:0] uop_index;
	reg [127:0] src2_data;
	wire [127:0] src2_data_sub1;
	reg [127:0] src1_data;
	wire [127:0] tail_mask;
	reg [127:0] result_data;
	wire [127:0] result_data_andn;
	wire [127:0] result_data_and;
	wire [127:0] result_data_or;
	wire [127:0] result_data_xor;
	wire [127:0] result_data_orn;
	wire [127:0] result_data_nand;
	wire [127:0] result_data_nor;
	wire [127:0] result_data_xnor;
	wire [127:0] result_data_vmsof;
	wire [127:0] result_vmsif;
	wire [127:0] result_data_vmsif;
	wire [127:0] result_data_vmsbf;
	reg [127:0] result_data_vfirst;
	wire [127:0] result_data_vid8;
	wire [127:0] result_data_vid16;
	wire [127:0] result_data_vid32;
	genvar _gv_j_10;
	genvar _gv_h_1;
	assign rob_entry = alu_uop_i[564-:4];
	assign uop_funct6 = alu_uop_i[560-:6];
	assign uop_funct3 = alu_uop_i[554-:3];
	assign vstart = alu_uop_i[550-:7];
	assign vl = alu_uop_i[543-:8];
	assign v0_data = alu_uop_i[532-:128];
	assign vd_data = alu_uop_i[403-:128];
	assign vd_eew = alu_uop_i[274-:3];
	assign vs1_opcode = alu_uop_i[271-:5];
	assign vs1_data = alu_uop_i[266-:128];
	assign rs1_data = alu_uop_i[170:139];
	assign vs2_data = alu_uop_i[136-:128];
	assign vs2_eew = alu_uop_i[7-:3];
	assign uop_index = alu_uop_i[2-:3];
	generate
		for (_gv_j_10 = 0; _gv_j_10 < 128; _gv_j_10 = _gv_j_10 + 1) begin : genblk1
			localparam j = _gv_j_10;
			assign tail_mask[j] = j[7:0] < vl;
		end
	endgenerate
	localparam OPIVI = 3'b011;
	localparam OPIVV = 3'b000;
	localparam OPIVX = 3'b100;
	localparam OPMVV = 3'b010;
	localparam VAND = 6'b001001;
	localparam VFIRST = 5'b10001;
	localparam VID = 5'b10001;
	localparam VMAND = 6'b011001;
	localparam VMANDN = 6'b011000;
	localparam VMNAND = 6'b011101;
	localparam VMNOR = 6'b011110;
	localparam VMOR = 6'b011010;
	localparam VMORN = 6'b011100;
	localparam VMSBF = 5'b00001;
	localparam VMSIF = 5'b00011;
	localparam VMSOF = 5'b00010;
	localparam VMUNARY0 = 6'b010100;
	localparam VMXNOR = 6'b011111;
	localparam VMXOR = 6'b011011;
	localparam VOR = 6'b001010;
	localparam VWRXUNARY0 = 6'b010000;
	localparam VXOR = 6'b001011;
	always @(*) begin
		if (_sv2v_0)
			;
		result_valid_o = 'b0;
		case (uop_funct3)
			OPIVV, OPIVX, OPIVI:
				case (uop_funct6[5-:6])
					VAND, VOR, VXOR: result_valid_o = alu_uop_valid_i;
				endcase
			OPMVV:
				case (uop_funct6[5-:6])
					VMANDN, VMAND, VMOR, VMXOR, VMORN, VMNAND, VMNOR, VMXNOR: result_valid_o = alu_uop_valid_i;
					VWRXUNARY0:
						case (vs1_opcode)
							VFIRST: result_valid_o = alu_uop_valid_i;
						endcase
					VMUNARY0:
						case (vs1_opcode)
							VMSBF, VMSOF, VMSIF, VID: result_valid_o = alu_uop_valid_i;
						endcase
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
					VAND, VOR, VXOR: begin
						src2_data = vs2_data;
						src1_data = vs1_data;
					end
				endcase
			OPIVX, OPIVI:
				case (uop_funct6[5-:6])
					VAND, VOR, VXOR: begin
						src2_data = vs2_data;
						begin : sv2v_autoblock_1
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								case (vs2_eew)
									3'd2: src1_data[i * 32+:32] = {4 {rs1_data[0+:8]}};
									3'd3: src1_data[i * 32+:32] = {2 {rs1_data[0+:16]}};
									3'd4: src1_data[i * 32+:32] = rs1_data;
								endcase
						end
					end
				endcase
			OPMVV:
				case (uop_funct6[5-:6])
					VMANDN, VMAND, VMOR, VMXOR, VMORN, VMNAND, VMNOR, VMXNOR: begin
						src2_data = vs2_data;
						src1_data = vs1_data;
					end
					VWRXUNARY0:
						case (vs1_opcode)
							VFIRST:
								if (alu_uop_i[535] == 1'b1)
									src2_data = vs2_data & tail_mask;
								else
									src2_data = (vs2_data & tail_mask) & v0_data;
						endcase
					VMUNARY0:
						case (vs1_opcode)
							VMSBF, VMSOF, VMSIF:
								if (alu_uop_i[535] == 1'b1)
									src2_data = vs2_data & tail_mask;
								else
									src2_data = (vs2_data & tail_mask) & v0_data;
						endcase
				endcase
		endcase
	end
	assign result_data_and = src2_data & src1_data;
	assign result_data_andn = src2_data & ~src1_data;
	assign result_data_or = src2_data | src1_data;
	assign result_data_xor = src2_data ^ src1_data;
	assign result_data_orn = src2_data | ~src1_data;
	assign result_data_nand = ~(src2_data & src1_data);
	assign result_data_nor = ~(src2_data | src1_data);
	assign result_data_xnor = ~(src2_data ^ src1_data);
	assign src2_data_sub1 = src2_data - 1'b1;
	assign result_data_vmsof = src2_data & ~src2_data_sub1;
	assign result_vmsif = src2_data ^ src2_data_sub1;
	assign result_data_vmsif = (src2_data == 0 ? {128 {1'b1}} : result_vmsif);
	assign result_data_vmsbf = (src2_data == 0 ? {128 {1'b1}} : {1'b0, result_vmsif[127:1]});
	function automatic signed [127:0] sv2v_cast_128_signed;
		input reg signed [127:0] inp;  // 输入 inp
		sv2v_cast_128_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		result_data_vfirst = 'b0;
		if (src2_data == 'b0)
			result_data_vfirst = {128 {1'b1}};
		else begin : sv2v_autoblock_2
			reg signed [31:0] i;
			for (i = 0; i < 128; i = i + 1)
				if (result_data_vmsof[i] == 1'b1)
					result_data_vfirst = sv2v_cast_128_signed(i);
		end
	end
	function automatic [7:0] sv2v_cast_8;
		input reg [7:0] inp;  // 输入 inp
		sv2v_cast_8 = inp;
	endfunction
	generate
		for (_gv_j_10 = 0; _gv_j_10 < 16; _gv_j_10 = _gv_j_10 + 1) begin : GET_VID8
			localparam j = _gv_j_10;
			assign result_data_vid8[j * 8+:8] = sv2v_cast_8({uop_index, j[3:0]});
		end
	endgenerate
	function automatic [15:0] sv2v_cast_16;
		input reg [15:0] inp;  // 输入 inp
		sv2v_cast_16 = inp;
	endfunction
	generate
		for (_gv_j_10 = 0; _gv_j_10 < 8; _gv_j_10 = _gv_j_10 + 1) begin : GET_VID16
			localparam j = _gv_j_10;
			assign result_data_vid16[j * 16+:16] = sv2v_cast_16({uop_index, j[2:0]});
		end
	endgenerate
	function automatic [31:0] sv2v_cast_32;
		input reg [31:0] inp;  // 输入 inp
		sv2v_cast_32 = inp;
	endfunction
	generate
		for (_gv_j_10 = 0; _gv_j_10 < 4; _gv_j_10 = _gv_j_10 + 1) begin : GET_VID32
			localparam j = _gv_j_10;
			assign result_data_vid32[j * 32+:32] = sv2v_cast_32({uop_index, j[1:0]});
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		result_data = 'b0;
		case (uop_funct3)
			OPIVV, OPIVX, OPIVI:
				case (uop_funct6[5-:6])
					VAND: result_data = result_data_and;
					VOR: result_data = result_data_or;
					VXOR: result_data = result_data_xor;
				endcase
			OPMVV:
				case (uop_funct6[5-:6])
					VMANDN: result_data = result_data_andn;
					VMAND: result_data = result_data_and;
					VMOR: result_data = result_data_or;
					VMXOR: result_data = result_data_xor;
					VMORN: result_data = result_data_orn;
					VMNAND: result_data = result_data_nand;
					VMNOR: result_data = result_data_nor;
					VMXNOR: result_data = result_data_xnor;
					VWRXUNARY0:
						case (vs1_opcode)
							VFIRST: result_data = result_data_vfirst;
						endcase
					VMUNARY0:
						case (vs1_opcode)
							VMSBF: result_data = result_data_vmsbf;
							VMSOF: result_data = result_data_vmsof;
							VMSIF: result_data = result_data_vmsif;
							VID:
								case (vd_eew)
									3'd2: result_data = result_data_vid8;
									3'd3: result_data = result_data_vid16;
									3'd4: result_data = result_data_vid32;
								endcase
						endcase
				endcase
		endcase
	end
	barrel_shifter #(.DATA_WIDTH(128)) u_prestart(
		.din_i(128'b11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111),
		.shift_amount_i(vstart[6:0]),
		.shift_mode_i(2'b00),
		.dout_o(vstart_elements_tmp)
	);
	assign vstart_elements = ~vstart_elements_tmp;
	always @(*) begin
		if (_sv2v_0)
			;
		result_o[260-:32] = alu_uop_i[596-:32];
		result_o[228-:4] = rob_entry;
		result_o[224-:128] = result_data;
		result_o[96] = result_valid_o;
		result_o[95-:16] = 'b0;
		result_o[79-:80] = 'b0;
		case (uop_funct3)
			OPIVV, OPIVX, OPIVI:
				case (uop_funct6[5-:6])
					VAND, VOR, VXOR: result_o[224-:128] = result_data;
				endcase
			OPMVV:
				case (uop_funct6[5-:6])
					VMANDN, VMAND, VMOR, VMXOR, VMORN, VMNAND, VMNOR, VMXNOR: result_o[224-:128] = ((result_data & ~vstart_elements) & tail_mask) | (vd_data & (vstart_elements | ~tail_mask));
					VWRXUNARY0:
						case (vs1_opcode)
							VFIRST: result_o[224-:128] = result_data;
						endcase
					VMUNARY0:
						case (vs1_opcode)
							VMSBF, VMSOF, VMSIF:
								if (alu_uop_i[535] == 1'b1)
									result_o[224-:128] = (result_data & tail_mask) | (vd_data & ~tail_mask);
								else
									result_o[224-:128] = ((result_data & v0_data) & tail_mask) | (vd_data & ~(v0_data & tail_mask));
							VID: result_o[224-:128] = result_data;
						endcase
				endcase
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
