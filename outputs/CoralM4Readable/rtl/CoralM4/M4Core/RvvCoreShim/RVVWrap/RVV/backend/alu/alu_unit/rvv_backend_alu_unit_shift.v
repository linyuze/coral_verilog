// 原始实现  hdl/verilog/rvv/design/rvv_backend_alu_unit_shift.sv
// 直接子实例  barrel_shifter ×3
// CoralNPU M4 | rvv_backend_alu_unit_shift | SV → Verilog
module rvv_backend_alu_unit_shift (
	alu_uop_valid_i,
	alu_uop_i,
	result_valid_o,
	result_o
);
	reg _sv2v_0;
	localparam SHIFT_SLL = 2'b00;
	localparam SHIFT_SRL = 2'b01;
	localparam SHIFT_SRA = 2'b10;
	input wire alu_uop_valid_i;  // 输入 算术逻辑单元 uop 有效
	input wire [596:0] alu_uop_i;  // 输入 算术逻辑单元 uop
	output reg result_valid_o;  // 输出 有效
	output reg [260:0] result_o;  // 输出 result
	wire [3:0] rob_entry;
	wire [5:0] uop_funct6;
	wire [2:0] uop_funct3;
	wire [1:0] vxrm;
	wire [127:0] vs1_data;
	wire [127:0] vs2_data;
	wire [2:0] vs2_eew;
	wire [31:0] rs1_data;
	wire [2:0] uop_index;
	reg [63:0] src2_data8;
	reg [63:0] src2_data16;
	reg [127:0] src2_data32;
	reg [23:0] shift_amount8;
	reg [15:0] shift_amount16;
	reg [19:0] shift_amount32;
	wire [63:0] product8_tmp;
	wire [63:0] product16_tmp;
	wire [127:0] product32_tmp;
	reg [127:0] product8;
	reg [127:0] product16;
	reg [127:0] product32;
	wire [63:0] round_bits8_tmp;
	wire [63:0] round_bits16_tmp;
	wire [127:0] round_bits32_tmp;
	reg [127:0] round_bits8;
	reg [127:0] round_bits16;
	reg [127:0] round_bits32;
	reg [15:0] round_increment8;
	reg [7:0] round_increment16;
	reg [3:0] round_increment32;
	reg [127:0] round8;
	reg [127:0] round16;
	reg [127:0] round32;
	reg [7:0] cout16;
	reg [3:0] cout32;
	reg [15:0] upoverflow;
	reg [15:0] underoverflow;
	reg [127:0] result_data;
	reg [1:0] shift_mode;
	genvar _gv_j_12;
	assign rob_entry = alu_uop_i[564-:4];
	assign uop_funct6 = alu_uop_i[560-:6];
	assign uop_funct3 = alu_uop_i[554-:3];
	assign vxrm = alu_uop_i[534-:2];
	assign vs1_data = alu_uop_i[266-:128];
	assign rs1_data = alu_uop_i[170:139];
	assign vs2_data = alu_uop_i[136-:128];
	assign vs2_eew = alu_uop_i[7-:3];
	assign uop_index = alu_uop_i[2-:3];
	localparam OPIVI = 3'b011;
	localparam OPIVV = 3'b000;
	localparam OPIVX = 3'b100;
	localparam VNCLIP = 6'b101111;
	localparam VNCLIPU = 6'b101110;
	localparam VNSRA = 6'b101101;
	localparam VNSRL = 6'b101100;
	localparam VSLL = 6'b100101;
	localparam VSRA = 6'b101001;
	localparam VSRL = 6'b101000;
	localparam VSSRA = 6'b101011;
	localparam VSSRL = 6'b101010;
	always @(*) begin
		if (_sv2v_0)
			;
		result_valid_o = 'b0;
		case (uop_funct3)
			OPIVV, OPIVX, OPIVI:
				case (uop_funct6[5-:6])
					VSLL, VSRL, VSRA, VSSRL, VSSRA, VNSRL, VNSRA, VNCLIPU, VNCLIP: result_valid_o = alu_uop_valid_i;
				endcase
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		src2_data8 = 'b0;
		src2_data16 = 'b0;
		src2_data32 = 'b0;
		shift_amount8 = 'b0;
		shift_amount16 = 'b0;
		shift_amount32 = 'b0;
		case (uop_funct3)
			OPIVV:
				case (uop_funct6[5-:6])
					VSLL, VSRL, VSSRL:
						case (vs2_eew)
							3'd2: begin
								begin : sv2v_autoblock_1
									reg signed [31:0] i;
									for (i = 0; i < 8; i = i + 1)
										begin
											src2_data8[i * 8+:8] = vs2_data[i * 8+:8];
											shift_amount8[i * 3+:3] = vs1_data[i * 8+:3];
										end
								end
								begin : sv2v_autoblock_2
									reg signed [31:0] i;
									for (i = 8; i < 12; i = i + 1)
										begin
											src2_data16[(i - 8) * 16+:16] = {8'b00000000, vs2_data[i * 8+:8]};
											shift_amount16[(i - 8) * 4+:4] = {1'b0, vs1_data[i * 8+:3]};
										end
								end
								begin : sv2v_autoblock_3
									reg signed [31:0] i;
									for (i = 12; i < 16; i = i + 1)
										begin
											src2_data32[(i - 12) * 32+:32] = {24'b000000000000000000000000, vs2_data[i * 8+:8]};
											shift_amount32[(i - 12) * 5+:5] = {2'b00, vs1_data[i * 8+:3]};
										end
								end
							end
							3'd3: begin
								begin : sv2v_autoblock_4
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											shift_amount16[i * 4+:4] = vs1_data[i * 16+:4];
										end
								end
								begin : sv2v_autoblock_5
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {16'b0000000000000000, vs2_data[i * 16+:16]};
											shift_amount32[(i - 4) * 5+:5] = {1'b0, vs1_data[i * 16+:4]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_6
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										shift_amount32[i * 5+:5] = vs1_data[i * 32+:5];
									end
							end
						endcase
					VSRA, VSSRA:
						case (vs2_eew)
							3'd2: begin
								begin : sv2v_autoblock_7
									reg signed [31:0] i;
									for (i = 0; i < 8; i = i + 1)
										begin
											src2_data8[i * 8+:8] = vs2_data[i * 8+:8];
											shift_amount8[i * 3+:3] = vs1_data[i * 8+:3];
										end
								end
								begin : sv2v_autoblock_8
									reg signed [31:0] i;
									for (i = 8; i < 12; i = i + 1)
										begin
											src2_data16[(i - 8) * 16+:16] = {{8 {vs2_data[((i + 1) * 8) - 1]}}, vs2_data[i * 8+:8]};
											shift_amount16[(i - 8) * 4+:4] = {1'b0, vs1_data[i * 8+:3]};
										end
								end
								begin : sv2v_autoblock_9
									reg signed [31:0] i;
									for (i = 12; i < 16; i = i + 1)
										begin
											src2_data32[(i - 12) * 32+:32] = {{24 {vs2_data[((i + 1) * 8) - 1]}}, vs2_data[i * 8+:8]};
											shift_amount32[(i - 12) * 5+:5] = {2'b00, vs1_data[i * 8+:3]};
										end
								end
							end
							3'd3: begin
								begin : sv2v_autoblock_10
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											shift_amount16[i * 4+:4] = vs1_data[i * 16+:4];
										end
								end
								begin : sv2v_autoblock_11
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {{16 {vs2_data[((i + 1) * 16) - 1]}}, vs2_data[i * 16+:16]};
											shift_amount32[(i - 4) * 5+:5] = {1'b0, vs1_data[i * 16+:4]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_12
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										shift_amount32[i * 5+:5] = vs1_data[i * 32+:5];
									end
							end
						endcase
					VNSRL, VNCLIPU:
						case (vs2_eew)
							3'd3: begin
								begin : sv2v_autoblock_13
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											if (uop_index[0] == 1'b0)
												shift_amount16[i * 4+:4] = vs1_data[i * 8+:4];
											else
												shift_amount16[i * 4+:4] = vs1_data[64 + (i * 8)+:4];
										end
								end
								begin : sv2v_autoblock_14
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {16'b0000000000000000, vs2_data[i * 16+:16]};
											if (uop_index[0] == 1'b0)
												shift_amount32[(i - 4) * 5+:5] = {1'b0, vs1_data[i * 8+:4]};
											else
												shift_amount32[(i - 4) * 5+:5] = {1'b0, vs1_data[64 + (i * 8)+:4]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_15
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										if (uop_index[0] == 1'b0)
											shift_amount32[i * 5+:5] = vs1_data[i * 16+:5];
										else
											shift_amount32[i * 5+:5] = vs1_data[64 + (i * 16)+:5];
									end
							end
						endcase
					VNSRA, VNCLIP:
						case (vs2_eew)
							3'd3: begin
								begin : sv2v_autoblock_16
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											if (uop_index[0] == 1'b0)
												shift_amount16[i * 4+:4] = vs1_data[i * 8+:4];
											else
												shift_amount16[i * 4+:4] = vs1_data[64 + (i * 8)+:4];
										end
								end
								begin : sv2v_autoblock_17
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {{16 {vs2_data[((i + 1) * 16) - 1]}}, vs2_data[i * 16+:16]};
											if (uop_index[0] == 1'b0)
												shift_amount32[(i - 4) * 5+:5] = {1'b0, vs1_data[i * 8+:4]};
											else
												shift_amount32[(i - 4) * 5+:5] = {1'b0, vs1_data[64 + (i * 8)+:4]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_18
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										if (uop_index[0] == 1'b0)
											shift_amount32[i * 5+:5] = vs1_data[i * 16+:5];
										else
											shift_amount32[i * 5+:5] = vs1_data[64 + (i * 16)+:5];
									end
							end
						endcase
				endcase
			OPIVX, OPIVI:
				case (uop_funct6[5-:6])
					VSLL, VSRL, VSSRL:
						case (vs2_eew)
							3'd2: begin
								begin : sv2v_autoblock_19
									reg signed [31:0] i;
									for (i = 0; i < 8; i = i + 1)
										begin
											src2_data8[i * 8+:8] = vs2_data[i * 8+:8];
											shift_amount8[i * 3+:3] = rs1_data[0+:3];
										end
								end
								begin : sv2v_autoblock_20
									reg signed [31:0] i;
									for (i = 8; i < 12; i = i + 1)
										begin
											src2_data16[(i - 8) * 16+:16] = {8'b00000000, vs2_data[i * 8+:8]};
											shift_amount16[(i - 8) * 4+:4] = {1'b0, rs1_data[0+:3]};
										end
								end
								begin : sv2v_autoblock_21
									reg signed [31:0] i;
									for (i = 12; i < 16; i = i + 1)
										begin
											src2_data32[(i - 12) * 32+:32] = {24'b000000000000000000000000, vs2_data[i * 8+:8]};
											shift_amount32[(i - 12) * 5+:5] = {2'b00, rs1_data[0+:3]};
										end
								end
							end
							3'd3: begin
								begin : sv2v_autoblock_22
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											shift_amount16[i * 4+:4] = rs1_data[0+:4];
										end
								end
								begin : sv2v_autoblock_23
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {16'b0000000000000000, vs2_data[i * 16+:16]};
											shift_amount32[(i - 4) * 5+:5] = {1'b0, rs1_data[0+:4]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_24
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										shift_amount32[i * 5+:5] = rs1_data[0+:5];
									end
							end
						endcase
					VSRA, VSSRA:
						case (vs2_eew)
							3'd2: begin
								begin : sv2v_autoblock_25
									reg signed [31:0] i;
									for (i = 0; i < 8; i = i + 1)
										begin
											src2_data8[i * 8+:8] = vs2_data[i * 8+:8];
											shift_amount8[i * 3+:3] = rs1_data[0+:3];
										end
								end
								begin : sv2v_autoblock_26
									reg signed [31:0] i;
									for (i = 8; i < 12; i = i + 1)
										begin
											src2_data16[(i - 8) * 16+:16] = {{8 {vs2_data[((i + 1) * 8) - 1]}}, vs2_data[i * 8+:8]};
											shift_amount16[(i - 8) * 4+:4] = {1'b0, rs1_data[0+:3]};
										end
								end
								begin : sv2v_autoblock_27
									reg signed [31:0] i;
									for (i = 12; i < 16; i = i + 1)
										begin
											src2_data32[(i - 12) * 32+:32] = {{24 {vs2_data[((i + 1) * 8) - 1]}}, vs2_data[i * 8+:8]};
											shift_amount32[(i - 12) * 5+:5] = {2'b00, rs1_data[0+:3]};
										end
								end
							end
							3'd3: begin
								begin : sv2v_autoblock_28
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											shift_amount16[i * 4+:4] = rs1_data[0+:4];
										end
								end
								begin : sv2v_autoblock_29
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {{16 {vs2_data[((i + 1) * 16) - 1]}}, vs2_data[i * 16+:16]};
											shift_amount32[(i - 4) * 5+:5] = {1'b0, rs1_data[0+:4]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_30
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										shift_amount32[i * 5+:5] = rs1_data[0+:5];
									end
							end
						endcase
					VNSRL, VNCLIPU:
						case (vs2_eew)
							3'd3: begin
								begin : sv2v_autoblock_31
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											shift_amount16[i * 4+:4] = rs1_data[0+:4];
										end
								end
								begin : sv2v_autoblock_32
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {16'b0000000000000000, vs2_data[i * 16+:16]};
											shift_amount32[(i - 4) * 5+:5] = {1'b0, rs1_data[0+:4]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_33
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										shift_amount32[i * 5+:5] = rs1_data[0+:5];
									end
							end
						endcase
					VNSRA, VNCLIP:
						case (vs2_eew)
							3'd3: begin
								begin : sv2v_autoblock_34
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											shift_amount16[i * 4+:4] = rs1_data[0+:4];
										end
								end
								begin : sv2v_autoblock_35
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {{16 {vs2_data[((i + 1) * 16) - 1]}}, vs2_data[i * 16+:16]};
											shift_amount32[(i - 4) * 5+:5] = {1'b0, rs1_data[0+:4]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_36
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										shift_amount32[i * 5+:5] = rs1_data[0+:5];
									end
							end
						endcase
				endcase
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		shift_mode = SHIFT_SLL;
		case (uop_funct3)
			OPIVV, OPIVX, OPIVI:
				case (uop_funct6[5-:6])
					VSLL: shift_mode = SHIFT_SLL;
					VSRL, VNSRL, VSSRL, VNCLIPU: shift_mode = SHIFT_SRL;
					VSRA, VNSRA, VSSRA, VNCLIP: shift_mode = SHIFT_SRA;
				endcase
		endcase
	end
	generate
		for (_gv_j_12 = 0; _gv_j_12 < 8; _gv_j_12 = _gv_j_12 + 1) begin : EXE_PROD8
			localparam j = _gv_j_12;
			barrel_shifter #(.DATA_WIDTH(16)) shifter8(
				.din_i({src2_data8[j * 8+:8], 8'b00000000}),
				.shift_amount_i({1'b0, shift_amount8[j * 3+:3]}),
				.shift_mode_i(shift_mode),
				.dout_o({product8_tmp[j * 8+:8], round_bits8_tmp[j * 8+:8]})
			);
		end
		for (_gv_j_12 = 0; _gv_j_12 < 4; _gv_j_12 = _gv_j_12 + 1) begin : EXE_PROD16
			localparam j = _gv_j_12;
			barrel_shifter #(.DATA_WIDTH(32)) shifter16(
				.din_i({src2_data16[j * 16+:16], 16'b0000000000000000}),
				.shift_amount_i({1'b0, shift_amount16[j * 4+:4]}),
				.shift_mode_i(shift_mode),
				.dout_o({product16_tmp[j * 16+:16], round_bits16_tmp[j * 16+:16]})
			);
		end
		for (_gv_j_12 = 0; _gv_j_12 < 4; _gv_j_12 = _gv_j_12 + 1) begin : EXE_PROD32
			localparam j = _gv_j_12;
			barrel_shifter #(.DATA_WIDTH(64)) shifter32(
				.din_i({src2_data32[j * 32+:32], 32'b00000000000000000000000000000000}),
				.shift_amount_i({1'b0, shift_amount32[j * 5+:5]}),
				.shift_mode_i(shift_mode),
				.dout_o({product32_tmp[j * 32+:32], round_bits32_tmp[j * 32+:32]})
			);
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		product8 = 'b0;
		round_bits8 = 'b0;
		begin : sv2v_autoblock_37
			reg signed [31:0] i;
			for (i = 0; i < 8; i = i + 1)
				begin
					product8[i * 8+:8] = product8_tmp[i * 8+:8];
					round_bits8[i * 8+:8] = round_bits8_tmp[i * 8+:8];
				end
		end
		begin : sv2v_autoblock_38
			reg signed [31:0] i;
			for (i = 8; i < 12; i = i + 1)
				begin
					product8[i * 8+:8] = product16_tmp[(i - 8) * 16+:8];
					round_bits8[i * 8+:8] = round_bits16_tmp[((i - 8) * 16) + 8+:8];
				end
		end
		begin : sv2v_autoblock_39
			reg signed [31:0] i;
			for (i = 12; i < 16; i = i + 1)
				begin
					product8[i * 8+:8] = product32_tmp[(i - 12) * 32+:8];
					round_bits8[i * 8+:8] = round_bits32_tmp[((i - 12) * 32) + 24+:8];
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		product16 = 'b0;
		round_bits16 = 'b0;
		begin : sv2v_autoblock_40
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				begin
					product16[i * 16+:16] = product16_tmp[i * 16+:16];
					round_bits16[i * 16+:16] = round_bits16_tmp[i * 16+:16];
				end
		end
		begin : sv2v_autoblock_41
			reg signed [31:0] i;
			for (i = 4; i < 8; i = i + 1)
				begin
					product16[i * 16+:16] = product32_tmp[(i - 4) * 32+:16];
					round_bits16[i * 16+:16] = round_bits32_tmp[((i - 4) * 32) + 16+:16];
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		product32 = 'b0;
		round_bits32 = 'b0;
		begin : sv2v_autoblock_42
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				begin
					product32[i * 32+:32] = product32_tmp[i * 32+:32];
					round_bits32[i * 32+:32] = round_bits32_tmp[i * 32+:32];
				end
		end
	end
	generate
		for (_gv_j_12 = 0; _gv_j_12 < 16; _gv_j_12 = _gv_j_12 + 1) begin : INCREMENT8
			localparam j = _gv_j_12;
			always @(*) begin
				if (_sv2v_0)
					;
				round_increment8[j] = 'b0;
				case (vxrm)
					2'd0: round_increment8[j] = round_bits8[(j * 8) + 7];
					2'd1: round_increment8[j] = round_bits8[(j * 8) + 7] & ((round_bits8[(j * 8) + 6-:7] != 'b0) | product8[j * 8]);
					2'd2: round_increment8[j] = 'b0;
					2'd3: round_increment8[j] = !product8[j * 8] & (round_bits8[j * 8+:8] != 'b0);
				endcase
			end
		end
		for (_gv_j_12 = 0; _gv_j_12 < 8; _gv_j_12 = _gv_j_12 + 1) begin : INCREMENT16
			localparam j = _gv_j_12;
			always @(*) begin
				if (_sv2v_0)
					;
				round_increment16[j] = 'b0;
				case (vxrm)
					2'd0: round_increment16[j] = round_bits16[(j * 16) + 15];
					2'd1: round_increment16[j] = round_bits16[(j * 16) + 15] & ((round_bits16[(j * 16) + 14-:15] != 'b0) | product16[j * 16]);
					2'd2: round_increment16[j] = 'b0;
					2'd3: round_increment16[j] = !product16[j * 16] & (round_bits16[j * 16+:16] != 'b0);
				endcase
			end
		end
		for (_gv_j_12 = 0; _gv_j_12 < 4; _gv_j_12 = _gv_j_12 + 1) begin : INCREMENT32
			localparam j = _gv_j_12;
			always @(*) begin
				if (_sv2v_0)
					;
				round_increment32[j] = 'b0;
				case (vxrm)
					2'd0: round_increment32[j] = round_bits32[(j * 32) + 31];
					2'd1: round_increment32[j] = round_bits32[(j * 32) + 31] & ((round_bits32[(j * 32) + 30-:31] != 'b0) | product32[j * 32]);
					2'd2: round_increment32[j] = 'b0;
					2'd3: round_increment32[j] = !product32[j * 32] & (round_bits32[j * 32+:32] != 'b0);
				endcase
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_43
			reg signed [31:0] i;
			for (i = 0; i < 16; i = i + 1)
				begin : ROUND8
					if (shift_mode == SHIFT_SLL)
						round8[i * 8+:8] = 'b0;
					else
						round8[i * 8+:8] = (round_increment8[i] ? product8[i * 8+:8] + 'b1 : product8[i * 8+:8]);
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_44
			reg signed [31:0] i;
			for (i = 0; i < 8; i = i + 1)
				begin : ROUND16
					if (shift_mode == SHIFT_SRL)
						{cout16[i], round16[i * 16+:16]} = (round_increment16[i] ? {1'b0, product16[i * 16+:16]} + 'b1 : {1'b0, product16[i * 16+:16]});
					else if (shift_mode == SHIFT_SRA)
						{cout16[i], round16[i * 16+:16]} = (round_increment16[i] ? {product16[(i * 16) + 15], product16[i * 16+:16]} + 'b1 : {product16[(i * 16) + 15], product16[i * 16+:16]});
					else begin
						cout16[i] = 'b0;
						round16[i * 16+:16] = 'b0;
					end
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_45
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				begin : ROUND32
					if (shift_mode == SHIFT_SRL)
						{cout32[i], round32[i * 32+:32]} = (round_increment32[i] ? {1'b0, product32[i * 32+:32]} + 'b1 : {1'b0, product32[i * 32+:32]});
					else if (shift_mode == SHIFT_SRA)
						{cout32[i], round32[i * 32+:32]} = (round_increment32[i] ? {product32[(i * 32) + 31], product32[i * 32+:32]} + 'b1 : {product32[(i * 32) + 31], product32[i * 32+:32]});
					else begin
						cout32[i] = 'b0;
						round32[i * 32+:32] = 'b0;
					end
				end
		end
	end
	generate
		for (_gv_j_12 = 0; _gv_j_12 < 2; _gv_j_12 = _gv_j_12 + 1) begin : GET_OVERFLOW
			localparam j = _gv_j_12;
			always @(*) begin
				if (_sv2v_0)
					;
				upoverflow[4 * j+:4] = 'b0;
				underoverflow[4 * j+:4] = 'b0;
				upoverflow[4 * (j + 2)+:4] = 'b0;
				underoverflow[4 * (j + 2)+:4] = 'b0;
				case (vs2_eew)
					3'd3:
						case (shift_mode)
							SHIFT_SRL:
								if (uop_index[0] == 1'b0) begin
									upoverflow[4 * j+:4] = {{cout16[(4 * j) + 3], round16[(((4 * j) + 3) * 16) + 8+:8]} != 32'b00000000000000000000000000000000, {cout16[(4 * j) + 2], round16[(((4 * j) + 2) * 16) + 8+:8]} != 32'b00000000000000000000000000000000, {cout16[(4 * j) + 1], round16[(((4 * j) + 1) * 16) + 8+:8]} != 32'b00000000000000000000000000000000, {cout16[4 * j], round16[((4 * j) * 16) + 8+:8]} != 32'b00000000000000000000000000000000};
									upoverflow[4 * (j + 2)+:4] = 'b0;
								end
								else begin
									upoverflow[4 * j+:4] = 'b0;
									upoverflow[4 * (j + 2)+:4] = {{cout16[(4 * j) + 3], round16[(((4 * j) + 3) * 16) + 8+:8]} != 32'b00000000000000000000000000000000, {cout16[(4 * j) + 2], round16[(((4 * j) + 2) * 16) + 8+:8]} != 32'b00000000000000000000000000000000, {cout16[(4 * j) + 1], round16[(((4 * j) + 1) * 16) + 8+:8]} != 32'b00000000000000000000000000000000, {cout16[4 * j], round16[((4 * j) * 16) + 8+:8]} != 32'b00000000000000000000000000000000};
								end
							SHIFT_SRA:
								if (uop_index[0] == 1'b0) begin
									upoverflow[4 * j+:4] = {(cout16[(4 * j) + 3] == 32'b00000000000000000000000000000000) & (round16[(((4 * j) + 3) * 16) + 7+:9] != 32'b00000000000000000000000000000000), (cout16[(4 * j) + 2] == 32'b00000000000000000000000000000000) & (round16[(((4 * j) + 2) * 16) + 7+:9] != 32'b00000000000000000000000000000000), (cout16[(4 * j) + 1] == 32'b00000000000000000000000000000000) & (round16[(((4 * j) + 1) * 16) + 7+:9] != 32'b00000000000000000000000000000000), (cout16[4 * j] == 32'b00000000000000000000000000000000) & (round16[((4 * j) * 16) + 7+:9] != 32'b00000000000000000000000000000000)};
									underoverflow[4 * j+:4] = {(cout16[(4 * j) + 3] == 32'b00000000000000000000000000000001) & (round16[(((4 * j) + 3) * 16) + 7+:9] != 32'h000001ff), (cout16[(4 * j) + 2] == 32'b00000000000000000000000000000001) & (round16[(((4 * j) + 2) * 16) + 7+:9] != 32'h000001ff), (cout16[(4 * j) + 1] == 32'b00000000000000000000000000000001) & (round16[(((4 * j) + 1) * 16) + 7+:9] != 32'h000001ff), (cout16[4 * j] == 32'b00000000000000000000000000000001) & (round16[((4 * j) * 16) + 7+:9] != 32'h000001ff)};
									upoverflow[4 * (j + 2)+:4] = 'b0;
									underoverflow[4 * (j + 2)+:4] = 'b0;
								end
								else begin
									upoverflow[4 * j+:4] = 'b0;
									underoverflow[4 * j+:4] = 'b0;
									upoverflow[4 * (j + 2)+:4] = {(cout16[(4 * j) + 3] == 32'b00000000000000000000000000000000) & (round16[(((4 * j) + 3) * 16) + 7+:9] != 32'b00000000000000000000000000000000), (cout16[(4 * j) + 2] == 32'b00000000000000000000000000000000) & (round16[(((4 * j) + 2) * 16) + 7+:9] != 32'b00000000000000000000000000000000), (cout16[(4 * j) + 1] == 32'b00000000000000000000000000000000) & (round16[(((4 * j) + 1) * 16) + 7+:9] != 32'b00000000000000000000000000000000), (cout16[4 * j] == 32'b00000000000000000000000000000000) & (round16[((4 * j) * 16) + 7+:9] != 32'b00000000000000000000000000000000)};
									underoverflow[4 * (j + 2)+:4] = {(cout16[(4 * j) + 3] == 32'b00000000000000000000000000000001) & (round16[(((4 * j) + 3) * 16) + 7+:9] != 32'h000001ff), (cout16[(4 * j) + 2] == 32'b00000000000000000000000000000001) & (round16[(((4 * j) + 2) * 16) + 7+:9] != 32'h000001ff), (cout16[(4 * j) + 1] == 32'b00000000000000000000000000000001) & (round16[(((4 * j) + 1) * 16) + 7+:9] != 32'h000001ff), (cout16[4 * j] == 32'b00000000000000000000000000000001) & (round16[((4 * j) * 16) + 7+:9] != 32'h000001ff)};
								end
						endcase
					3'd4:
						case (shift_mode)
							SHIFT_SRL:
								if (uop_index[0] == 1'b0) begin
									upoverflow[4 * j+:4] = {{cout32[(2 * j) + 1], round32[(((2 * j) + 1) * 32) + 16+:16]} != 'b0, 1'b0, {cout32[2 * j], round32[((2 * j) * 32) + 16+:16]} != 'b0, 1'b0};
									upoverflow[4 * (j + 2)+:4] = 'b0;
								end
								else begin
									upoverflow[4 * j+:4] = 'b0;
									upoverflow[4 * (j + 2)+:4] = {{cout32[(2 * j) + 1], round32[(((2 * j) + 1) * 32) + 16+:16]} != 'b0, 1'b0, {cout32[2 * j], round32[((2 * j) * 32) + 16+:16]} != 'b0, 1'b0};
								end
							SHIFT_SRA:
								if (uop_index[0] == 1'b0) begin
									upoverflow[4 * j+:4] = {(cout32[(2 * j) + 1] == 'b0) & (round32[(((2 * j) + 1) * 32) + 15+:17] != 'b0), 1'b0, (cout32[2 * j] == 'b0) & (round32[((2 * j) * 32) + 15+:17] != 'b0), 1'b0};
									underoverflow[4 * j+:4] = {(cout32[(2 * j) + 1] == 'b1) & (round32[(((2 * j) + 1) * 32) + 15+:17] != 'h1ffff), 1'b0, (cout32[2 * j] == 'b1) & (round32[((2 * j) * 32) + 15+:17] != 'h1ffff), 1'b0};
									upoverflow[4 * (j + 2)+:4] = 'b0;
									underoverflow[4 * (j + 2)+:4] = 'b0;
								end
								else begin
									upoverflow[4 * j+:4] = 'b0;
									underoverflow[4 * j+:4] = 'b0;
									upoverflow[4 * (j + 2)+:4] = {(cout32[(2 * j) + 1] == 'b0) & (round32[(((2 * j) + 1) * 32) + 15+:17] != 'b0), 1'b0, (cout32[2 * j] == 'b0) & (round32[((2 * j) * 32) + 15+:17] != 'b0), 1'b0};
									underoverflow[4 * (j + 2)+:4] = {(cout32[(2 * j) + 1] == 'b1) & (round32[(((2 * j) + 1) * 32) + 15+:17] != 'h1ffff), 1'b0, (cout32[2 * j] == 'b1) & (round32[((2 * j) * 32) + 15+:17] != 'h1ffff), 1'b0};
								end
						endcase
				endcase
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		result_data = 'b0;
		begin : sv2v_autoblock_46
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				case (uop_funct3)
					OPIVV, OPIVX, OPIVI:
						case (uop_funct6[5-:6])
							VSLL, VSRL, VSRA:
								case (vs2_eew)
									3'd2: result_data[i * 32+:32] = {product8[((4 * i) + 3) * 8+:8], product8[((4 * i) + 2) * 8+:8], product8[((4 * i) + 1) * 8+:8], product8[(4 * i) * 8+:8]};
									3'd3: result_data[i * 32+:32] = {product16[((2 * i) + 1) * 16+:16], product16[(2 * i) * 16+:16]};
									3'd4: result_data[i * 32+:32] = product32[i * 32+:32];
								endcase
							VNSRL, VNSRA:
								case (vs2_eew)
									3'd3:
										if (uop_index[0] == 1'b0)
											result_data[i * 16+:16] = {product16[(((2 * i) + 1) * 16) + 7-:8], product16[((2 * i) * 16) + 7-:8]};
										else
											result_data[64 + (i * 16)+:16] = {product16[(((2 * i) + 1) * 16) + 7-:8], product16[((2 * i) * 16) + 7-:8]};
									3'd4:
										if (uop_index[0] == 1'b0)
											result_data[i * 16+:16] = product32[(i * 32) + 15-:16];
										else
											result_data[64 + (i * 16)+:16] = product32[(i * 32) + 15-:16];
								endcase
							VSSRL, VSSRA:
								case (vs2_eew)
									3'd2: result_data[i * 32+:32] = {round8[((4 * i) + 3) * 8+:8], round8[((4 * i) + 2) * 8+:8], round8[((4 * i) + 1) * 8+:8], round8[(4 * i) * 8+:8]};
									3'd3: result_data[i * 32+:32] = {round16[((2 * i) + 1) * 16+:16], round16[(2 * i) * 16+:16]};
									3'd4: result_data[i * 32+:32] = round32[i * 32+:32];
								endcase
							VNCLIPU:
								case (vs2_eew)
									3'd3:
										if (i < 2) begin
											if (upoverflow[4 * i])
												result_data[(4 * i) * 8+:8] = 'hff;
											else
												result_data[(4 * i) * 8+:8] = round16[((4 * i) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 1])
												result_data[((4 * i) + 1) * 8+:8] = 'hff;
											else
												result_data[((4 * i) + 1) * 8+:8] = round16[(((4 * i) + 1) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 2])
												result_data[((4 * i) + 2) * 8+:8] = 'hff;
											else
												result_data[((4 * i) + 2) * 8+:8] = round16[(((4 * i) + 2) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 3])
												result_data[((4 * i) + 3) * 8+:8] = 'hff;
											else
												result_data[((4 * i) + 3) * 8+:8] = round16[(((4 * i) + 3) * 16) + 7-:8];
										end
										else begin
											if (upoverflow[4 * i])
												result_data[(4 * i) * 8+:8] = 'hff;
											else
												result_data[(4 * i) * 8+:8] = round16[((4 * (i - 2)) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 1])
												result_data[((4 * i) + 1) * 8+:8] = 'hff;
											else
												result_data[((4 * i) + 1) * 8+:8] = round16[(((4 * (i - 2)) + 1) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 2])
												result_data[((4 * i) + 2) * 8+:8] = 'hff;
											else
												result_data[((4 * i) + 2) * 8+:8] = round16[(((4 * (i - 2)) + 2) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 3])
												result_data[((4 * i) + 3) * 8+:8] = 'hff;
											else
												result_data[((4 * i) + 3) * 8+:8] = round16[(((4 * (i - 2)) + 3) * 16) + 7-:8];
										end
									3'd4:
										if (i < 2) begin
											if (upoverflow[(4 * i) + 1])
												result_data[(2 * i) * 16+:16] = 'hffff;
											else
												result_data[(2 * i) * 16+:16] = round32[((2 * i) * 32) + 15-:16];
											if (upoverflow[(4 * i) + 3])
												result_data[((2 * i) + 1) * 16+:16] = 'hffff;
											else
												result_data[((2 * i) + 1) * 16+:16] = round32[(((2 * i) + 1) * 32) + 15-:16];
										end
										else begin
											if (upoverflow[(4 * i) + 1])
												result_data[(2 * i) * 16+:16] = 'hffff;
											else
												result_data[(2 * i) * 16+:16] = round32[((2 * (i - 2)) * 32) + 15-:16];
											if (upoverflow[(4 * i) + 3])
												result_data[((2 * i) + 1) * 16+:16] = 'hffff;
											else
												result_data[((2 * i) + 1) * 16+:16] = round32[(((2 * (i - 2)) + 1) * 32) + 15-:16];
										end
								endcase
							VNCLIP:
								case (vs2_eew)
									3'd3:
										if (i < 2) begin
											if (upoverflow[4 * i])
												result_data[(4 * i) * 8+:8] = 'h7f;
											else if (underoverflow[4 * i])
												result_data[(4 * i) * 8+:8] = 'h80;
											else
												result_data[(4 * i) * 8+:8] = round16[((4 * i) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 1])
												result_data[((4 * i) + 1) * 8+:8] = 'h7f;
											else if (underoverflow[(4 * i) + 1])
												result_data[((4 * i) + 1) * 8+:8] = 'h80;
											else
												result_data[((4 * i) + 1) * 8+:8] = round16[(((4 * i) + 1) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 2])
												result_data[((4 * i) + 2) * 8+:8] = 'h7f;
											else if (underoverflow[(4 * i) + 2])
												result_data[((4 * i) + 2) * 8+:8] = 'h80;
											else
												result_data[((4 * i) + 2) * 8+:8] = round16[(((4 * i) + 2) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 3])
												result_data[((4 * i) + 3) * 8+:8] = 'h7f;
											else if (underoverflow[(4 * i) + 3])
												result_data[((4 * i) + 3) * 8+:8] = 'h80;
											else
												result_data[((4 * i) + 3) * 8+:8] = round16[(((4 * i) + 3) * 16) + 7-:8];
										end
										else begin
											if (upoverflow[4 * i])
												result_data[(4 * i) * 8+:8] = 'h7f;
											else if (underoverflow[4 * i])
												result_data[(4 * i) * 8+:8] = 'h80;
											else
												result_data[(4 * i) * 8+:8] = round16[((4 * (i - 2)) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 1])
												result_data[((4 * i) + 1) * 8+:8] = 'h7f;
											else if (underoverflow[(4 * i) + 1])
												result_data[((4 * i) + 1) * 8+:8] = 'h80;
											else
												result_data[((4 * i) + 1) * 8+:8] = round16[(((4 * (i - 2)) + 1) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 2])
												result_data[((4 * i) + 2) * 8+:8] = 'h7f;
											else if (underoverflow[(4 * i) + 2])
												result_data[((4 * i) + 2) * 8+:8] = 'h80;
											else
												result_data[((4 * i) + 2) * 8+:8] = round16[(((4 * (i - 2)) + 2) * 16) + 7-:8];
											if (upoverflow[(4 * i) + 3])
												result_data[((4 * i) + 3) * 8+:8] = 'h7f;
											else if (underoverflow[(4 * i) + 3])
												result_data[((4 * i) + 3) * 8+:8] = 'h80;
											else
												result_data[((4 * i) + 3) * 8+:8] = round16[(((4 * (i - 2)) + 3) * 16) + 7-:8];
										end
									3'd4:
										if (i < 2) begin
											if (upoverflow[(4 * i) + 1])
												result_data[(2 * i) * 16+:16] = 'h7fff;
											else if (underoverflow[(4 * i) + 1])
												result_data[(2 * i) * 16+:16] = 'h8000;
											else
												result_data[(2 * i) * 16+:16] = round32[((2 * i) * 32) + 15-:16];
											if (upoverflow[(4 * i) + 3])
												result_data[((2 * i) + 1) * 16+:16] = 'h7fff;
											else if (underoverflow[(4 * i) + 3])
												result_data[((2 * i) + 1) * 16+:16] = 'h8000;
											else
												result_data[((2 * i) + 1) * 16+:16] = round32[(((2 * i) + 1) * 32) + 15-:16];
										end
										else begin
											if (upoverflow[(4 * i) + 1])
												result_data[(2 * i) * 16+:16] = 'h7fff;
											else if (underoverflow[(4 * i) + 1])
												result_data[(2 * i) * 16+:16] = 'h8000;
											else
												result_data[(2 * i) * 16+:16] = round32[((2 * (i - 2)) * 32) + 15-:16];
											if (upoverflow[(4 * i) + 3])
												result_data[((2 * i) + 1) * 16+:16] = 'h7fff;
											else if (underoverflow[(4 * i) + 3])
												result_data[((2 * i) + 1) * 16+:16] = 'h8000;
											else
												result_data[((2 * i) + 1) * 16+:16] = round32[(((2 * (i - 2)) + 1) * 32) + 15-:16];
										end
								endcase
						endcase
				endcase
		end
	end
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
					VNCLIPU: result_o[95-:16] = upoverflow;
					VNCLIP: result_o[95-:16] = underoverflow | upoverflow;
				endcase
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
