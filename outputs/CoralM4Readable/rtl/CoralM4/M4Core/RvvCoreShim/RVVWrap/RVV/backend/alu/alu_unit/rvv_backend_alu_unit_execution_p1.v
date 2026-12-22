// 原始实现  hdl/verilog/rvv/design/rvv_backend_alu_unit_execution_p1.sv
// 直接子实例  cdffr_617CC ×1   barrel_shifter ×2
// CoralNPU M4 | rvv_backend_alu_unit_execution_p1 | SV → Verilog
module rvv_backend_alu_unit_execution_p1 (
	clk_i,
	rst_n_i,
	alu_uop_valid_i,
	alu_uop_i,
	result_valid_o,
	result_o,
	trap_flush_rvv_i
);
	reg _sv2v_0;
	parameter CMP_SUPPORT = 1'b0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire alu_uop_valid_i;  // 输入 算术逻辑单元 uop 有效
	input wire [505:0] alu_uop_i;  // 输入 算术逻辑单元 uop
	output reg result_valid_o;  // 输出 有效
	output reg [260:0] result_o;  // 输出 result
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	wire [0:0] opcode;
	wire [5:0] uop_funct6;
	wire [2:0] uop_funct3;
	wire [6:0] vstart;
	wire [7:0] vl;
	wire vm;
	wire [1:0] vxrm;
	wire [127:0] v0_data;
	wire [127:0] vd_data;
	wire [2:0] vs2_eew;
	wire last_uop_valid;
	wire [2:0] uop_index;
	wire is_cmp;
	wire [127:0] src2_data;
	wire [127:0] src1_data;
	wire [15:0] src2_sgn;
	wire [15:0] src1_sgn;
	wire [127:0] product8;
	reg [127:0] product16;
	reg [127:0] product32;
	wire [15:0] cout8;
	reg [7:0] cout16;
	reg [3:0] cout32;
	reg [127:0] round8_src;
	reg [127:0] round16_src;
	reg [127:0] round32_src;
	reg [127:0] round8;
	reg [127:0] round16;
	reg [127:0] round32;
	reg [15:0] addu_upoverflow;
	reg [15:0] add_upoverflow;
	reg [15:0] add_underoverflow;
	reg [15:0] subu_underoverflow;
	reg [15:0] sub_upoverflow;
	reg [15:0] sub_underoverflow;
	reg [127:0] result_minmax8;
	reg [127:0] result_minmax16;
	reg [127:0] result_minmax32;
	reg [127:0] result_data;
	genvar _gv_j_8;
	wire [127:0] vstart_elements_tmp;
	wire [127:0] vstart_elements;
	wire [127:0] tail_elements_tmp;
	wire [127:0] tail_elements;
	reg [127:0] cmp_tmp;
	reg [127:0] cmp;
	reg [27:0] cmp_en;
	wire [111:0] cmp_d1;
	wire [127:0] cmp_res_tmp;
	wire [127:0] cmp_res;
	wire [127:0] vmadcsbc_res;
	assign opcode = alu_uop_i[469];
	assign uop_funct6 = alu_uop_i[468-:6];
	assign uop_funct3 = alu_uop_i[462-:3];
	assign is_cmp = alu_uop_i[458];
	assign vs2_eew = alu_uop_i[183-:3];
	assign vstart = alu_uop_i[457-:7];
	assign vl = alu_uop_i[450-:8];
	assign vm = alu_uop_i[442];
	assign vxrm = alu_uop_i[441-:2];
	assign v0_data = alu_uop_i[439-:128];
	assign vd_data = alu_uop_i[311-:128];
	assign src2_data = alu_uop_i[439-:128];
	assign src1_data = alu_uop_i[311-:128];
	assign src2_sgn = alu_uop_i[35-:16];
	assign src1_sgn = alu_uop_i[19-:16];
	assign product8 = alu_uop_i[180-:128];
	assign cout8 = alu_uop_i[51-:16];
	assign last_uop_valid = alu_uop_i[3];
	assign uop_index = alu_uop_i[2-:3];
	localparam OPIVI = 3'b011;
	localparam OPIVV = 3'b000;
	localparam OPIVX = 3'b100;
	localparam VMADC = 6'b010001;
	localparam VMSBC = 6'b010011;
	localparam VMSEQ = 6'b011000;
	localparam VMSGT = 6'b011111;
	localparam VMSGTU = 6'b011110;
	localparam VMSLE = 6'b011101;
	localparam VMSLEU = 6'b011100;
	localparam VMSLT = 6'b011011;
	localparam VMSLTU = 6'b011010;
	localparam VMSNE = 6'b011001;
	always @(*) begin
		if (_sv2v_0)
			;
		result_valid_o = alu_uop_valid_i;
		if (CMP_SUPPORT)
			case (uop_funct3)
				OPIVV:
					case (uop_funct6[5-:6])
						VMADC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE: result_valid_o = alu_uop_valid_i & last_uop_valid;
					endcase
				OPIVX:
					case (uop_funct6[5-:6])
						VMADC, VMSBC, VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT: result_valid_o = alu_uop_valid_i & last_uop_valid;
					endcase
				OPIVI:
					case (uop_funct6[5-:6])
						VMADC, VMSEQ, VMSNE, VMSLEU, VMSLE, VMSGTU, VMSGT: result_valid_o = alu_uop_valid_i & last_uop_valid;
					endcase
			endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 8; i = i + 1)
				begin : VADDSUB_PROD16
					if (opcode == 1'd0)
						{cout16[i], product16[i * 16+:16]} = {{cout8[(2 * i) + 1], product8[((2 * i) + 1) * 8+:8]} + cout8[2 * i], product8[(2 * i) * 8+:8]};
					else
						{cout16[i], product16[i * 16+:16]} = {{cout8[(2 * i) + 1], product8[((2 * i) + 1) * 8+:8]} - cout8[2 * i], product8[(2 * i) * 8+:8]};
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_2
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				begin : VADDSUB_PROD32
					if (opcode == 1'd0)
						{cout32[i], product32[i * 32+:32]} = {{cout16[(2 * i) + 1], product16[((2 * i) + 1) * 16+:16]} + cout16[2 * i], product16[(2 * i) * 16+:16]};
					else
						{cout32[i], product32[i * 32+:32]} = {{cout16[(2 * i) + 1], product16[((2 * i) + 1) * 16+:16]} - cout16[2 * i], product16[(2 * i) * 16+:16]};
				end
		end
	end
	localparam VAADD = 6'b001001;
	localparam VAADDU = 6'b001000;
	localparam VASUB = 6'b001011;
	localparam VASUBU = 6'b001010;
	always @(*) begin
		if (_sv2v_0)
			;
		round8_src = 'b0;
		round16_src = 'b0;
		round32_src = 'b0;
		round8 = 'b0;
		round16 = 'b0;
		round32 = 'b0;
		case (uop_funct6[5-:6])
			VAADDU, VASUBU:
				case (vxrm)
					2'd0: begin
						begin : sv2v_autoblock_3
							reg signed [31:0] i;
							for (i = 0; i < 16; i = i + 1)
								begin
									round8_src[i * 8+:8] = {cout8[i], product8[(i * 8) + 7-:7]};
									round8[i * 8+:8] = (product8[i * 8] ? round8_src[i * 8+:8] + 1'b1 : round8_src[i * 8+:8]);
								end
						end
						begin : sv2v_autoblock_4
							reg signed [31:0] i;
							for (i = 0; i < 8; i = i + 1)
								begin
									round16_src[i * 16+:16] = {cout16[i], product16[(i * 16) + 15-:15]};
									round16[i * 16+:16] = (product16[i * 16] ? round16_src[i * 16+:16] + 1'b1 : round16_src[i * 16+:16]);
								end
						end
						begin : sv2v_autoblock_5
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								begin
									round32_src[i * 32+:32] = {cout32[i], product32[(i * 32) + 31-:31]};
									round32[i * 32+:32] = (product32[i * 32] ? round32_src[i * 32+:32] + 1'b1 : round32_src[i * 32+:32]);
								end
						end
					end
					2'd1: begin
						begin : sv2v_autoblock_6
							reg signed [31:0] i;
							for (i = 0; i < 16; i = i + 1)
								begin
									round8_src[i * 8+:8] = {cout8[i], product8[(i * 8) + 7-:7]};
									round8[i * 8+:8] = (product8[i * 8] & product8[(i * 8) + 1] ? round8_src[i * 8+:8] + 1'b1 : round8_src[i * 8+:8]);
								end
						end
						begin : sv2v_autoblock_7
							reg signed [31:0] i;
							for (i = 0; i < 8; i = i + 1)
								begin
									round16_src[i * 16+:16] = {cout16[i], product16[(i * 16) + 15-:15]};
									round16[i * 16+:16] = (product16[i * 16] & product16[(i * 16) + 1] ? round16_src[i * 16+:16] + 1'b1 : round16_src[i * 16+:16]);
								end
						end
						begin : sv2v_autoblock_8
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								begin
									round32_src[i * 32+:32] = {cout32[i], product32[(i * 32) + 31-:31]};
									round32[i * 32+:32] = (product32[i * 32] & product32[(i * 32) + 1] ? round32_src[i * 32+:32] + 1'b1 : round32_src[i * 32+:32]);
								end
						end
					end
					2'd2: begin
						begin : sv2v_autoblock_9
							reg signed [31:0] i;
							for (i = 0; i < 16; i = i + 1)
								begin
									round8_src[i * 8+:8] = {cout8[i], product8[(i * 8) + 7-:7]};
									round8[i * 8+:8] = round8_src[i * 8+:8];
								end
						end
						begin : sv2v_autoblock_10
							reg signed [31:0] i;
							for (i = 0; i < 8; i = i + 1)
								begin
									round16_src[i * 16+:16] = {cout16[i], product16[(i * 16) + 15-:15]};
									round16[i * 16+:16] = round16_src[i * 16+:16];
								end
						end
						begin : sv2v_autoblock_11
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								begin
									round32_src[i * 32+:32] = {cout32[i], product32[(i * 32) + 31-:31]};
									round32[i * 32+:32] = round32_src[i * 32+:32];
								end
						end
					end
					2'd3: begin
						begin : sv2v_autoblock_12
							reg signed [31:0] i;
							for (i = 0; i < 16; i = i + 1)
								begin
									round8_src[i * 8+:8] = {cout8[i], product8[(i * 8) + 7-:7]};
									round8[i * 8+:8] = (!product8[(i * 8) + 1] & product8[i * 8] ? round8_src[i * 8+:8] + 1'b1 : round8_src[i * 8+:8]);
								end
						end
						begin : sv2v_autoblock_13
							reg signed [31:0] i;
							for (i = 0; i < 8; i = i + 1)
								begin
									round16_src[i * 16+:16] = {cout16[i], product16[(i * 16) + 15-:15]};
									round16[i * 16+:16] = (!product16[(i * 16) + 1] & product16[i * 16] ? round16_src[i * 16+:16] + 1'b1 : round16_src[i * 16+:16]);
								end
						end
						begin : sv2v_autoblock_14
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								begin
									round32_src[i * 32+:32] = {cout32[i], product32[(i * 32) + 31-:31]};
									round32[i * 32+:32] = (!product32[(i * 32) + 1] & product32[i * 32] ? round32_src[i * 32+:32] + 1'b1 : round32_src[i * 32+:32]);
								end
						end
					end
				endcase
			VAADD, VASUB:
				case (vxrm)
					2'd0: begin
						begin : sv2v_autoblock_15
							reg signed [31:0] i;
							for (i = 0; i < 16; i = i + 1)
								begin
									round8_src[i * 8+:8] = {(src2_sgn[i] ^ src1_sgn[i] ? !cout8[i] : cout8[i]), product8[(i * 8) + 7-:7]};
									round8[i * 8+:8] = (product8[i * 8] ? round8_src[i * 8+:8] + 1'b1 : round8_src[i * 8+:8]);
								end
						end
						begin : sv2v_autoblock_16
							reg signed [31:0] i;
							for (i = 0; i < 8; i = i + 1)
								begin
									round16_src[i * 16+:16] = {(src2_sgn[(2 * i) + 1] ^ src1_sgn[(2 * i) + 1] ? !cout16[i] : cout16[i]), product16[(i * 16) + 15-:15]};
									round16[i * 16+:16] = (product16[i * 16] ? round16_src[i * 16+:16] + 1'b1 : round16_src[i * 16+:16]);
								end
						end
						begin : sv2v_autoblock_17
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								begin
									round32_src[i * 32+:32] = {(src2_sgn[(4 * i) + 3] ^ src1_sgn[(4 * i) + 3] ? !cout32[i] : cout32[i]), product32[(i * 32) + 31-:31]};
									round32[i * 32+:32] = (product32[i * 32] ? round32_src[i * 32+:32] + 1'b1 : round32_src[i * 32+:32]);
								end
						end
					end
					2'd1: begin
						begin : sv2v_autoblock_18
							reg signed [31:0] i;
							for (i = 0; i < 16; i = i + 1)
								begin
									round8_src[i * 8+:8] = {(src2_sgn[i] ^ src1_sgn[i] ? !cout8[i] : cout8[i]), product8[(i * 8) + 7-:7]};
									round8[i * 8+:8] = (product8[i * 8] & product8[(i * 8) + 1] ? round8_src[i * 8+:8] + 1'b1 : round8_src[i * 8+:8]);
								end
						end
						begin : sv2v_autoblock_19
							reg signed [31:0] i;
							for (i = 0; i < 8; i = i + 1)
								begin
									round16_src[i * 16+:16] = {(src2_sgn[(2 * i) + 1] ^ src1_sgn[(2 * i) + 1] ? !cout16[i] : cout16[i]), product16[(i * 16) + 15-:15]};
									round16[i * 16+:16] = (product16[i * 16] & product16[(i * 16) + 1] ? round16_src[i * 16+:16] + 1'b1 : round16_src[i * 16+:16]);
								end
						end
						begin : sv2v_autoblock_20
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								begin
									round32_src[i * 32+:32] = {(src2_sgn[(4 * i) + 3] ^ src1_sgn[(4 * i) + 3] ? !cout32[i] : cout32[i]), product32[(i * 32) + 31-:31]};
									round32[i * 32+:32] = (product32[i * 32] & product32[(i * 32) + 1] ? round32_src[i * 32+:32] + 1'b1 : round32_src[i * 32+:32]);
								end
						end
					end
					2'd2: begin
						begin : sv2v_autoblock_21
							reg signed [31:0] i;
							for (i = 0; i < 16; i = i + 1)
								begin
									round8_src[i * 8+:8] = {(src2_sgn[i] ^ src1_sgn[i] ? !cout8[i] : cout8[i]), product8[(i * 8) + 7-:7]};
									round8[i * 8+:8] = round8_src[i * 8+:8];
								end
						end
						begin : sv2v_autoblock_22
							reg signed [31:0] i;
							for (i = 0; i < 8; i = i + 1)
								begin
									round16_src[i * 16+:16] = {(src2_sgn[(2 * i) + 1] ^ src1_sgn[(2 * i) + 1] ? !cout16[i] : cout16[i]), product16[(i * 16) + 15-:15]};
									round16[i * 16+:16] = round16_src[i * 16+:16];
								end
						end
						begin : sv2v_autoblock_23
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								begin
									round32_src[i * 32+:32] = {(src2_sgn[(4 * i) + 3] ^ src1_sgn[(4 * i) + 3] ? !cout32[i] : cout32[i]), product32[(i * 32) + 31-:31]};
									round32[i * 32+:32] = round32_src[i * 32+:32];
								end
						end
					end
					2'd3: begin
						begin : sv2v_autoblock_24
							reg signed [31:0] i;
							for (i = 0; i < 16; i = i + 1)
								begin
									round8_src[i * 8+:8] = {(src2_sgn[i] ^ src1_sgn[i] ? !cout8[i] : cout8[i]), product8[(i * 8) + 7-:7]};
									round8[i * 8+:8] = (!product8[(i * 8) + 1] & product8[i * 8] ? round8_src[i * 8+:8] + 1'b1 : round8_src[i * 8+:8]);
								end
						end
						begin : sv2v_autoblock_25
							reg signed [31:0] i;
							for (i = 0; i < 8; i = i + 1)
								begin
									round16_src[i * 16+:16] = {(src2_sgn[(2 * i) + 1] ^ src1_sgn[(2 * i) + 1] ? !cout16[i] : cout16[i]), product16[(i * 16) + 15-:15]};
									round16[i * 16+:16] = (!product16[(i * 16) + 1] & product16[i * 16] ? round16_src[i * 16+:16] + 1'b1 : round16_src[i * 16+:16]);
								end
						end
						begin : sv2v_autoblock_26
							reg signed [31:0] i;
							for (i = 0; i < 4; i = i + 1)
								begin
									round32_src[i * 32+:32] = {(src2_sgn[(4 * i) + 3] ^ src1_sgn[(4 * i) + 3] ? !cout32[i] : cout32[i]), product32[(i * 32) + 31-:31]};
									round32[i * 32+:32] = (!product32[(i * 32) + 1] & product32[i * 32] ? round32_src[i * 32+:32] + 1'b1 : round32_src[i * 32+:32]);
								end
						end
					end
				endcase
		endcase
	end
	generate
		for (_gv_j_8 = 0; _gv_j_8 < 4; _gv_j_8 = _gv_j_8 + 1) begin : OVERFLOW
			localparam j = _gv_j_8;
			always @(*) begin
				if (_sv2v_0)
					;
				addu_upoverflow[4 * j+:4] = 'b0;
				add_upoverflow[4 * j+:4] = 'b0;
				add_underoverflow[4 * j+:4] = 'b0;
				subu_underoverflow[4 * j+:4] = 'b0;
				sub_upoverflow[4 * j+:4] = 'b0;
				sub_underoverflow[4 * j+:4] = 'b0;
				case (vs2_eew)
					3'd2: begin
						addu_upoverflow[4 * j+:4] = {cout8[(4 * j) + 3], cout8[(4 * j) + 2], cout8[(4 * j) + 1], cout8[4 * j]};
						add_upoverflow[4 * j+:4] = {(product8[(((4 * j) + 3) * 8) + 7] & !src2_sgn[(4 * j) + 3]) & !src1_sgn[(4 * j) + 3], (product8[(((4 * j) + 2) * 8) + 7] & !src2_sgn[(4 * j) + 2]) & !src1_sgn[(4 * j) + 2], (product8[(((4 * j) + 1) * 8) + 7] & !src2_sgn[(4 * j) + 1]) & !src1_sgn[(4 * j) + 1], (product8[((4 * j) * 8) + 7] & !src2_sgn[4 * j]) & !src1_sgn[4 * j]};
						add_underoverflow[4 * j+:4] = {(!product8[(((4 * j) + 3) * 8) + 7] & src2_sgn[(4 * j) + 3]) & src1_sgn[(4 * j) + 3], (!product8[(((4 * j) + 2) * 8) + 7] & src2_sgn[(4 * j) + 2]) & src1_sgn[(4 * j) + 2], (!product8[(((4 * j) + 1) * 8) + 7] & src2_sgn[(4 * j) + 1]) & src1_sgn[(4 * j) + 1], (!product8[((4 * j) * 8) + 7] & src2_sgn[4 * j]) & src1_sgn[4 * j]};
						subu_underoverflow[4 * j+:4] = {cout8[(4 * j) + 3], cout8[(4 * j) + 2], cout8[(4 * j) + 1], cout8[4 * j]};
						sub_upoverflow[4 * j+:4] = {(product8[(((4 * j) + 3) * 8) + 7] & !src2_sgn[(4 * j) + 3]) & src1_sgn[(4 * j) + 3], (product8[(((4 * j) + 2) * 8) + 7] & !src2_sgn[(4 * j) + 2]) & src1_sgn[(4 * j) + 2], (product8[(((4 * j) + 1) * 8) + 7] & !src2_sgn[(4 * j) + 1]) & src1_sgn[(4 * j) + 1], (product8[((4 * j) * 8) + 7] & !src2_sgn[4 * j]) & src1_sgn[4 * j]};
						sub_underoverflow[4 * j+:4] = {(!product8[(((4 * j) + 3) * 8) + 7] & src2_sgn[(4 * j) + 3]) & !src1_sgn[(4 * j) + 3], (!product8[(((4 * j) + 2) * 8) + 7] & src2_sgn[(4 * j) + 2]) & !src1_sgn[(4 * j) + 2], (!product8[(((4 * j) + 1) * 8) + 7] & src2_sgn[(4 * j) + 1]) & !src1_sgn[(4 * j) + 1], (!product8[((4 * j) * 8) + 7] & src2_sgn[4 * j]) & !src1_sgn[4 * j]};
					end
					3'd3: begin
						addu_upoverflow[4 * j+:4] = {cout16[(2 * j) + 1], 1'b0, cout16[2 * j], 1'b0};
						add_upoverflow[4 * j+:4] = {(product16[(((2 * j) + 1) * 16) + 15] & !src2_sgn[(4 * j) + 3]) & !src1_sgn[(4 * j) + 3], 1'b0, (product16[((2 * j) * 16) + 15] & !src2_sgn[(4 * j) + 1]) & !src1_sgn[(4 * j) + 1], 1'b0};
						add_underoverflow[4 * j+:4] = {(!product16[(((2 * j) + 1) * 16) + 15] & src2_sgn[(4 * j) + 3]) & src1_sgn[(4 * j) + 3], 1'b0, (!product16[((2 * j) * 16) + 15] & src2_sgn[(4 * j) + 1]) & src1_sgn[(4 * j) + 1], 1'b0};
						subu_underoverflow[4 * j+:4] = {cout16[(2 * j) + 1], 1'b0, cout16[2 * j], 1'b0};
						sub_upoverflow[4 * j+:4] = {(product16[(((2 * j) + 1) * 16) + 15] & !src2_sgn[(4 * j) + 3]) & src1_sgn[(4 * j) + 3], 1'b0, (product16[((2 * j) * 16) + 15] & !src2_sgn[(4 * j) + 1]) & src1_sgn[(4 * j) + 1], 1'b0};
						sub_underoverflow[4 * j+:4] = {(!product16[(((2 * j) + 1) * 16) + 15] & src2_sgn[(4 * j) + 3]) & !src1_sgn[(4 * j) + 3], 1'b0, (!product16[((2 * j) * 16) + 15] & src2_sgn[(4 * j) + 1]) & !src1_sgn[(4 * j) + 1], 1'b0};
					end
					3'd4: begin
						addu_upoverflow[4 * j+:4] = {cout32[j], 3'b000};
						add_upoverflow[4 * j+:4] = {(product32[(j * 32) + 31] & !src2_sgn[(4 * j) + 3]) & !src1_sgn[(4 * j) + 3], 3'b000};
						add_underoverflow[4 * j+:4] = {(!product32[(j * 32) + 31] & src2_sgn[(4 * j) + 3]) & src1_sgn[(4 * j) + 3], 3'b000};
						subu_underoverflow[4 * j+:4] = {cout32[j], 3'b000};
						sub_upoverflow[4 * j+:4] = {(product32[(j * 32) + 31] & !src2_sgn[(4 * j) + 3]) & src1_sgn[(4 * j) + 3], 3'b000};
						sub_underoverflow[4 * j+:4] = {(!product32[(j * 32) + 31] & src2_sgn[(4 * j) + 3]) & !src1_sgn[(4 * j) + 3], 3'b000};
					end
				endcase
			end
		end
	endgenerate
	localparam OPMVV = 3'b010;
	localparam OPMVX = 3'b110;
	localparam VADC = 6'b010000;
	localparam VADD = 6'b000000;
	localparam VMAX = 6'b000111;
	localparam VMAXU = 6'b000110;
	localparam VMIN = 6'b000101;
	localparam VMINU = 6'b000100;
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
	generate
		if (CMP_SUPPORT) begin : genblk2
			always @(*) begin
				if (_sv2v_0)
					;
				cmp_tmp = 'b0;
				cmp = 'b0;
				cmp_en = 'b0;
				begin : sv2v_autoblock_27
					reg signed [31:0] i;
					for (i = 0; i < 4; i = i + 1)
						case (uop_funct6[5-:6])
							VMSEQ, VMSNE:
								case (vs2_eew)
									3'd2: begin
										cmp_tmp[((4 * uop_index) * 4) + i] = |product8[(0 + i) * 8+:8];
										cmp_tmp[(((4 * uop_index) + 1) * 4) + i] = |product8[(4 + i) * 8+:8];
										cmp_tmp[(((4 * uop_index) + 2) * 4) + i] = |product8[(8 + i) * 8+:8];
										cmp_tmp[(((4 * uop_index) + 3) * 4) + i] = |product8[(12 + i) * 8+:8];
										cmp[((4 * uop_index) * 4) + i] = (uop_funct6[5-:6] == VMSNE ? cmp_tmp[((4 * uop_index) * 4) + i] : !cmp_tmp[((4 * uop_index) * 4) + i]);
										cmp[(((4 * uop_index) + 1) * 4) + i] = (uop_funct6[5-:6] == VMSNE ? cmp_tmp[(((4 * uop_index) + 1) * 4) + i] : !cmp_tmp[(((4 * uop_index) + 1) * 4) + i]);
										cmp[(((4 * uop_index) + 2) * 4) + i] = (uop_funct6[5-:6] == VMSNE ? cmp_tmp[(((4 * uop_index) + 2) * 4) + i] : !cmp_tmp[(((4 * uop_index) + 2) * 4) + i]);
										cmp[(((4 * uop_index) + 3) * 4) + i] = (uop_funct6[5-:6] == VMSNE ? cmp_tmp[(((4 * uop_index) + 3) * 4) + i] : !cmp_tmp[(((4 * uop_index) + 3) * 4) + i]);
										cmp_en[uop_index * 4+:4] = {4 {(alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid}};
									end
									3'd3: begin
										cmp_tmp[((2 * uop_index) * 4) + i] = |product16[(0 + i) * 16+:16];
										cmp_tmp[(((2 * uop_index) + 1) * 4) + i] = |product16[(4 + i) * 16+:16];
										cmp[((2 * uop_index) * 4) + i] = (uop_funct6[5-:6] == VMSNE ? cmp_tmp[((2 * uop_index) * 4) + i] : !cmp_tmp[((2 * uop_index) * 4) + i]);
										cmp[(((2 * uop_index) + 1) * 4) + i] = (uop_funct6[5-:6] == VMSNE ? cmp_tmp[(((2 * uop_index) + 1) * 4) + i] : !cmp_tmp[(((2 * uop_index) + 1) * 4) + i]);
										cmp_en[uop_index * 2+:2] = {2 {(alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid}};
									end
									3'd4: begin
										cmp_tmp[(uop_index * 4) + i] = |product32[(0 + i) * 32+:32];
										cmp[(uop_index * 4) + i] = (uop_funct6[5-:6] == VMSNE ? cmp_tmp[(uop_index * 4) + i] : !cmp_tmp[(uop_index * 4) + i]);
										cmp_en[uop_index] = (alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid;
									end
								endcase
							VMADC, VMSBC:
								case (vs2_eew)
									3'd2: begin
										cmp[((4 * uop_index) * 4) + i] = cout8[0 + i];
										cmp[(((4 * uop_index) + 1) * 4) + i] = cout8[4 + i];
										cmp[(((4 * uop_index) + 2) * 4) + i] = cout8[8 + i];
										cmp[(((4 * uop_index) + 3) * 4) + i] = cout8[12 + i];
										cmp_en[uop_index * 4+:4] = {4 {(alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid}};
									end
									3'd3: begin
										cmp[((2 * uop_index) * 4) + i] = cout16[0 + i];
										cmp[(((2 * uop_index) + 1) * 4) + i] = cout16[4 + i];
										cmp_en[uop_index * 2+:2] = {2 {(alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid}};
									end
									3'd4: begin
										cmp[(uop_index * 4) + i] = cout32[0 + i];
										cmp_en[uop_index] = (alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid;
									end
								endcase
							VMSLT, VMSLE, VMSGT:
								case (vs2_eew)
									3'd2: begin
										cmp_tmp[((4 * uop_index) * 4) + i] = sub_underoverflow[0 + i] || (!sub_upoverflow[0 + i] && product8[((0 + i) * 8) + 7]);
										cmp_tmp[(((4 * uop_index) + 1) * 4) + i] = sub_underoverflow[4 + i] || (!sub_upoverflow[4 + i] && product8[((4 + i) * 8) + 7]);
										cmp_tmp[(((4 * uop_index) + 2) * 4) + i] = sub_underoverflow[8 + i] || (!sub_upoverflow[8 + i] && product8[((8 + i) * 8) + 7]);
										cmp_tmp[(((4 * uop_index) + 3) * 4) + i] = sub_underoverflow[12 + i] || (!sub_upoverflow[12 + i] && product8[((12 + i) * 8) + 7]);
										cmp[((4 * uop_index) * 4) + i] = (uop_funct6[5-:6] == VMSLE ? cmp_tmp[((4 * uop_index) * 4) + i] | !(|product8[(0 + i) * 8+:8]) : cmp_tmp[((4 * uop_index) * 4) + i]);
										cmp[(((4 * uop_index) + 1) * 4) + i] = (uop_funct6[5-:6] == VMSLE ? cmp_tmp[(((4 * uop_index) + 1) * 4) + i] | !(|product8[(4 + i) * 8+:8]) : cmp_tmp[(((4 * uop_index) + 1) * 4) + i]);
										cmp[(((4 * uop_index) + 2) * 4) + i] = (uop_funct6[5-:6] == VMSLE ? cmp_tmp[(((4 * uop_index) + 2) * 4) + i] | !(|product8[(8 + i) * 8+:8]) : cmp_tmp[(((4 * uop_index) + 2) * 4) + i]);
										cmp[(((4 * uop_index) + 3) * 4) + i] = (uop_funct6[5-:6] == VMSLE ? cmp_tmp[(((4 * uop_index) + 3) * 4) + i] | !(|product8[(12 + i) * 8+:8]) : cmp_tmp[(((4 * uop_index) + 3) * 4) + i]);
										cmp_en[uop_index * 4+:4] = {4 {(alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid}};
									end
									3'd3: begin
										cmp_tmp[((2 * uop_index) * 4) + i] = sub_underoverflow[(0 + (2 * i)) + 1] || (!sub_upoverflow[(0 + (2 * i)) + 1] && product16[((0 + i) * 16) + 15]);
										cmp_tmp[(((2 * uop_index) + 1) * 4) + i] = sub_underoverflow[(8 + (2 * i)) + 1] || (!sub_upoverflow[(8 + (2 * i)) + 1] && product16[((4 + i) * 16) + 15]);
										cmp[((2 * uop_index) * 4) + i] = (uop_funct6[5-:6] == VMSLE ? cmp_tmp[((2 * uop_index) * 4) + i] | !(|product16[(0 + i) * 16+:16]) : cmp_tmp[((2 * uop_index) * 4) + i]);
										cmp[(((2 * uop_index) + 1) * 4) + i] = (uop_funct6[5-:6] == VMSLE ? cmp_tmp[(((2 * uop_index) + 1) * 4) + i] | !(|product16[(4 + i) * 16+:16]) : cmp_tmp[(((2 * uop_index) + 1) * 4) + i]);
										cmp_en[uop_index * 2+:2] = {2 {(alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid}};
									end
									3'd4: begin
										cmp_tmp[(uop_index * 4) + i] = sub_underoverflow[(4 * i) + 3] || (!sub_upoverflow[(4 * i) + 3] && product32[(i * 32) + 31]);
										cmp[(uop_index * 4) + i] = (uop_funct6[5-:6] == VMSLE ? cmp_tmp[(uop_index * 4) + i] | !(|product32[i * 32+:32]) : cmp_tmp[(uop_index * 4) + i]);
										cmp_en[uop_index] = (alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid;
									end
								endcase
							VMSLTU, VMSLEU, VMSGTU:
								case (vs2_eew)
									3'd2: begin
										cmp_tmp[((4 * uop_index) * 4) + i] = subu_underoverflow[0 + i] || cout8[0 + i];
										cmp_tmp[(((4 * uop_index) + 1) * 4) + i] = subu_underoverflow[4 + i] || cout8[4 + i];
										cmp_tmp[(((4 * uop_index) + 2) * 4) + i] = subu_underoverflow[8 + i] || cout8[8 + i];
										cmp_tmp[(((4 * uop_index) + 3) * 4) + i] = subu_underoverflow[12 + i] || cout8[12 + i];
										cmp[((4 * uop_index) * 4) + i] = (uop_funct6[5-:6] == VMSLEU ? cmp_tmp[((4 * uop_index) * 4) + i] | !(|product8[(0 + i) * 8+:8]) : cmp_tmp[((4 * uop_index) * 4) + i]);
										cmp[(((4 * uop_index) + 1) * 4) + i] = (uop_funct6[5-:6] == VMSLEU ? cmp_tmp[(((4 * uop_index) + 1) * 4) + i] | !(|product8[(4 + i) * 8+:8]) : cmp_tmp[(((4 * uop_index) + 1) * 4) + i]);
										cmp[(((4 * uop_index) + 2) * 4) + i] = (uop_funct6[5-:6] == VMSLEU ? cmp_tmp[(((4 * uop_index) + 2) * 4) + i] | !(|product8[(8 + i) * 8+:8]) : cmp_tmp[(((4 * uop_index) + 2) * 4) + i]);
										cmp[(((4 * uop_index) + 3) * 4) + i] = (uop_funct6[5-:6] == VMSLEU ? cmp_tmp[(((4 * uop_index) + 3) * 4) + i] | !(|product8[(12 + i) * 8+:8]) : cmp_tmp[(((4 * uop_index) + 3) * 4) + i]);
										cmp_en[uop_index * 4+:4] = {4 {(alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid}};
									end
									3'd3: begin
										cmp_tmp[((2 * uop_index) * 4) + i] = subu_underoverflow[(0 + (2 * i)) + 1] || cout16[0 + i];
										cmp_tmp[(((2 * uop_index) + 1) * 4) + i] = subu_underoverflow[(8 + (2 * i)) + 1] || cout16[4 + i];
										cmp[((2 * uop_index) * 4) + i] = (uop_funct6[5-:6] == VMSLEU ? cmp_tmp[((2 * uop_index) * 4) + i] | !(|product16[(0 + i) * 16+:16]) : cmp_tmp[((2 * uop_index) * 4) + i]);
										cmp[(((2 * uop_index) + 1) * 4) + i] = (uop_funct6[5-:6] == VMSLEU ? cmp_tmp[(((2 * uop_index) + 1) * 4) + i] | !(|product16[(4 + i) * 16+:16]) : cmp_tmp[(((2 * uop_index) + 1) * 4) + i]);
										cmp_en[uop_index * 2+:2] = {2 {(alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid}};
									end
									3'd4: begin
										cmp_tmp[(uop_index * 4) + i] = subu_underoverflow[(4 * i) + 3] || cout32[i];
										cmp[(uop_index * 4) + i] = (uop_funct6[5-:6] == VMSLEU ? cmp_tmp[(uop_index * 4) + i] | !(|product32[i * 32+:32]) : cmp_tmp[(uop_index * 4) + i]);
										cmp_en[uop_index] = (alu_uop_valid_i & alu_uop_i[458]) & !last_uop_valid;
									end
								endcase
						endcase
				end
			end
			for (_gv_j_8 = 0; _gv_j_8 < 28; _gv_j_8 = _gv_j_8 + 1) begin : genblk1
				localparam j = _gv_j_8;
				cdffr_617CC cmp_pipe(
					.q_o(cmp_d1[j * 4+:4]),
					.clk_i(clk_i),
					.rst_n_i(rst_n_i),
					.c_i(((alu_uop_valid_i & is_cmp) & last_uop_valid) | trap_flush_rvv_i),
					.e_i(cmp_en[j]),
					.d_i(cmp[j * 4+:4])
				);
			end
			assign cmp_res_tmp = {cmp[127:112], cmp[111:0] | cmp_d1};
			barrel_shifter #(.DATA_WIDTH(128)) u_prestart(
				.din_i(128'b11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111),
				.shift_amount_i(vstart[6:0]),
				.shift_mode_i(2'b00),
				.dout_o(vstart_elements_tmp)
			);
			barrel_shifter #(.DATA_WIDTH(128)) u_tail(
				.din_i(128'b11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111),
				.shift_amount_i(vl[6:0]),
				.shift_mode_i(2'b00),
				.dout_o(tail_elements_tmp)
			);
			assign vstart_elements = ~vstart_elements_tmp;
			assign tail_elements = (vl[7] ? 'b0 : tail_elements_tmp);
			for (_gv_j_8 = 0; _gv_j_8 < 128; _gv_j_8 = _gv_j_8 + 1) begin : CMP_MERGE
				localparam j = _gv_j_8;
				assign cmp_res[j] = (!(vstart_elements[j] | tail_elements[j]) & (vm | v0_data[j]) ? cmp_res_tmp[j] : vd_data[j]);
				assign vmadcsbc_res[j] = (vstart_elements[j] | tail_elements[j] ? vd_data[j] : cmp_res_tmp[j]);
			end
		end
		for (_gv_j_8 = 0; _gv_j_8 < 4; _gv_j_8 = _gv_j_8 + 1) begin : GET_RESULT_DATA
			localparam j = _gv_j_8;
			always @(*) begin
				if (_sv2v_0)
					;
				result_data[j * 32+:32] = alu_uop_i[53 + (j * 32)+:32];
				result_minmax8[((4 * j) + 3) * 8+:8] = 'b0;
				result_minmax8[((4 * j) + 2) * 8+:8] = 'b0;
				result_minmax8[((4 * j) + 1) * 8+:8] = 'b0;
				result_minmax8[(4 * j) * 8+:8] = 'b0;
				result_minmax16[((2 * j) + 1) * 16+:16] = 'b0;
				result_minmax16[(2 * j) * 16+:16] = 'b0;
				result_minmax32[j * 32+:32] = 'b0;
				if (CMP_SUPPORT)
					case (uop_funct3)
						OPIVV, OPIVX, OPIVI:
							case (uop_funct6[5-:6])
								VADD, VSUB, VRSUB, VADC, VSBC:
									case (vs2_eew)
										3'd2: result_data[j * 32+:32] = {product8[((4 * j) + 3) * 8+:8], product8[((4 * j) + 2) * 8+:8], product8[((4 * j) + 1) * 8+:8], product8[(4 * j) * 8+:8]};
										3'd3: result_data[j * 32+:32] = {product16[((2 * j) + 1) * 16+:16], product16[(2 * j) * 16+:16]};
										3'd4: result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VSADDU:
									case (vs2_eew)
										3'd2: begin
											if (addu_upoverflow[4 * j])
												result_data[j * 32+:8] = 'hff;
											else
												result_data[j * 32+:8] = product8[(4 * j) * 8+:8];
											if (addu_upoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'hff;
											else
												result_data[(j * 32) + 8+:8] = product8[((4 * j) + 1) * 8+:8];
											if (addu_upoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'hff;
											else
												result_data[(j * 32) + 16+:8] = product8[((4 * j) + 2) * 8+:8];
											if (addu_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'hff;
											else
												result_data[(j * 32) + 24+:8] = product8[((4 * j) + 3) * 8+:8];
										end
										3'd3: begin
											if (addu_upoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'hffff;
											else
												result_data[j * 32+:16] = product16[(2 * j) * 16+:16];
											if (addu_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'hffff;
											else
												result_data[(j * 32) + 16+:16] = product16[((2 * j) + 1) * 16+:16];
										end
										3'd4:
											if (addu_upoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'hffffffff;
											else
												result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VSADD:
									case (vs2_eew)
										3'd2: begin
											if (add_upoverflow[4 * j])
												result_data[j * 32+:8] = 'h7f;
											else if (add_underoverflow[4 * j])
												result_data[j * 32+:8] = 'h80;
											else
												result_data[j * 32+:8] = product8[(4 * j) * 8+:8];
											if (add_upoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'h7f;
											else if (add_underoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'h80;
											else
												result_data[(j * 32) + 8+:8] = product8[((4 * j) + 1) * 8+:8];
											if (add_upoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'h7f;
											else if (add_underoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'h80;
											else
												result_data[(j * 32) + 16+:8] = product8[((4 * j) + 2) * 8+:8];
											if (add_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'h7f;
											else if (add_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'h80;
											else
												result_data[(j * 32) + 24+:8] = product8[((4 * j) + 3) * 8+:8];
										end
										3'd3: begin
											if (add_upoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'h7fff;
											else if (add_underoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'h8000;
											else
												result_data[j * 32+:16] = product16[(2 * j) * 16+:16];
											if (add_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'h7fff;
											else if (add_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'h8000;
											else
												result_data[(j * 32) + 16+:16] = product16[((2 * j) + 1) * 16+:16];
										end
										3'd4:
											if (add_upoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'h7fffffff;
											else if (add_underoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'h80000000;
											else
												result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VSSUBU:
									case (vs2_eew)
										3'd2: begin
											if (subu_underoverflow[4 * j])
												result_data[j * 32+:8] = 'd0;
											else
												result_data[j * 32+:8] = product8[(4 * j) * 8+:8];
											if (subu_underoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'd0;
											else
												result_data[(j * 32) + 8+:8] = product8[((4 * j) + 1) * 8+:8];
											if (subu_underoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'd0;
											else
												result_data[(j * 32) + 16+:8] = product8[((4 * j) + 2) * 8+:8];
											if (subu_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'd0;
											else
												result_data[(j * 32) + 24+:8] = product8[((4 * j) + 3) * 8+:8];
										end
										3'd3: begin
											if (subu_underoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'd0;
											else
												result_data[j * 32+:16] = product16[(2 * j) * 16+:16];
											if (subu_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'd0;
											else
												result_data[(j * 32) + 16+:16] = product16[((2 * j) + 1) * 16+:16];
										end
										3'd4:
											if (subu_underoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'd0;
											else
												result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VSSUB:
									case (vs2_eew)
										3'd2: begin
											if (sub_upoverflow[4 * j])
												result_data[j * 32+:8] = 'h7f;
											else if (sub_underoverflow[4 * j])
												result_data[j * 32+:8] = 'h80;
											else
												result_data[j * 32+:8] = product8[(4 * j) * 8+:8];
											if (sub_upoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'h7f;
											else if (sub_underoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'h80;
											else
												result_data[(j * 32) + 8+:8] = product8[((4 * j) + 1) * 8+:8];
											if (sub_upoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'h7f;
											else if (sub_underoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'h80;
											else
												result_data[(j * 32) + 16+:8] = product8[((4 * j) + 2) * 8+:8];
											if (sub_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'h7f;
											else if (sub_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'h80;
											else
												result_data[(j * 32) + 24+:8] = product8[((4 * j) + 3) * 8+:8];
										end
										3'd3: begin
											if (sub_upoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'h7fff;
											else if (sub_underoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'h8000;
											else
												result_data[j * 32+:16] = product16[(2 * j) * 16+:16];
											if (sub_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'h7fff;
											else if (sub_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'h8000;
											else
												result_data[(j * 32) + 16+:16] = product16[((2 * j) + 1) * 16+:16];
										end
										3'd4:
											if (sub_upoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'h7fffffff;
											else if (sub_underoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'h80000000;
											else
												result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VMADC, VMSBC: result_data[j * 32+:32] = vmadcsbc_res[j * 32+:32];
								VMSEQ, VMSNE, VMSLTU, VMSLT, VMSLEU, VMSLE, VMSGTU, VMSGT: result_data[j * 32+:32] = cmp_res[j * 32+:32];
								VMINU:
									case (vs2_eew)
										3'd2: begin
											result_minmax8[((4 * j) + 3) * 8+:8] = (cout8[(4 * j) + 3] ? src2_data[((4 * j) + 3) * 8+:8] : src1_data[((4 * j) + 3) * 8+:8]);
											result_minmax8[((4 * j) + 2) * 8+:8] = (cout8[(4 * j) + 2] ? src2_data[((4 * j) + 2) * 8+:8] : src1_data[((4 * j) + 2) * 8+:8]);
											result_minmax8[((4 * j) + 1) * 8+:8] = (cout8[(4 * j) + 1] ? src2_data[((4 * j) + 1) * 8+:8] : src1_data[((4 * j) + 1) * 8+:8]);
											result_minmax8[(4 * j) * 8+:8] = (cout8[4 * j] ? src2_data[(4 * j) * 8+:8] : src1_data[(4 * j) * 8+:8]);
											result_data[j * 32+:32] = {result_minmax8[((4 * j) + 3) * 8+:8], result_minmax8[((4 * j) + 2) * 8+:8], result_minmax8[((4 * j) + 1) * 8+:8], result_minmax8[(4 * j) * 8+:8]};
										end
										3'd3: begin
											result_minmax16[((2 * j) + 1) * 16+:16] = (cout16[(2 * j) + 1] ? {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]} : {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]});
											result_minmax16[(2 * j) * 16+:16] = (cout16[2 * j] ? {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]} : {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]});
											result_data[j * 32+:32] = {result_minmax16[((2 * j) + 1) * 16+:16], result_minmax16[(2 * j) * 16+:16]};
										end
										3'd4: begin
											result_minmax32[j * 32+:32] = (cout32[j] ? {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]} : {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]});
											result_data[j * 32+:32] = result_minmax32[j * 32+:32];
										end
									endcase
								VMIN:
									case (vs2_eew)
										3'd2: begin
											case ({src2_data[((4 * j) * 8) + 7], src1_data[((4 * j) * 8) + 7]})
												2'b10: result_minmax8[(4 * j) * 8+:8] = src2_data[(4 * j) * 8+:8];
												2'b01: result_minmax8[(4 * j) * 8+:8] = src1_data[(4 * j) * 8+:8];
												default: result_minmax8[(4 * j) * 8+:8] = (product8[((4 * j) * 8) + 7] ? src2_data[(4 * j) * 8+:8] : src1_data[(4 * j) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 1) * 8) + 7], src1_data[(((4 * j) + 1) * 8) + 7]})
												2'b10: result_minmax8[((4 * j) + 1) * 8+:8] = src2_data[((4 * j) + 1) * 8+:8];
												2'b01: result_minmax8[((4 * j) + 1) * 8+:8] = src1_data[((4 * j) + 1) * 8+:8];
												default: result_minmax8[((4 * j) + 1) * 8+:8] = (product8[(((4 * j) + 1) * 8) + 7] ? src2_data[((4 * j) + 1) * 8+:8] : src1_data[((4 * j) + 1) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 2) * 8) + 7], src1_data[(((4 * j) + 2) * 8) + 7]})
												2'b10: result_minmax8[((4 * j) + 2) * 8+:8] = src2_data[((4 * j) + 2) * 8+:8];
												2'b01: result_minmax8[((4 * j) + 2) * 8+:8] = src1_data[((4 * j) + 2) * 8+:8];
												default: result_minmax8[((4 * j) + 2) * 8+:8] = (product8[(((4 * j) + 2) * 8) + 7] ? src2_data[((4 * j) + 2) * 8+:8] : src1_data[((4 * j) + 2) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b10: result_minmax8[((4 * j) + 3) * 8+:8] = src2_data[((4 * j) + 3) * 8+:8];
												2'b01: result_minmax8[((4 * j) + 3) * 8+:8] = src1_data[((4 * j) + 3) * 8+:8];
												default: result_minmax8[((4 * j) + 3) * 8+:8] = (product8[(((4 * j) + 3) * 8) + 7] ? src2_data[((4 * j) + 3) * 8+:8] : src1_data[((4 * j) + 3) * 8+:8]);
											endcase
											result_data[j * 32+:32] = {result_minmax8[((4 * j) + 3) * 8+:8], result_minmax8[((4 * j) + 2) * 8+:8], result_minmax8[((4 * j) + 1) * 8+:8], result_minmax8[(4 * j) * 8+:8]};
										end
										3'd3: begin
											case ({src2_data[(((4 * j) + 1) * 8) + 7], src1_data[(((4 * j) + 1) * 8) + 7]})
												2'b10: result_minmax16[(2 * j) * 16+:16] = {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]};
												2'b01: result_minmax16[(2 * j) * 16+:16] = {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]};
												default: result_minmax16[(2 * j) * 16+:16] = (product16[((2 * j) * 16) + 15] ? {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]} : {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]});
											endcase
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b10: result_minmax16[((2 * j) + 1) * 16+:16] = {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]};
												2'b01: result_minmax16[((2 * j) + 1) * 16+:16] = {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]};
												default: result_minmax16[((2 * j) + 1) * 16+:16] = (product16[(((2 * j) + 1) * 16) + 15] ? {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]} : {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]});
											endcase
											result_data[j * 32+:32] = {result_minmax16[((2 * j) + 1) * 16+:16], result_minmax16[(2 * j) * 16+:16]};
										end
										3'd4: begin
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b10: result_minmax32[j * 32+:32] = {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]};
												2'b01: result_minmax32[j * 32+:32] = {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]};
												default: result_minmax32[j * 32+:32] = (product32[(j * 32) + 31] ? {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]} : {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]});
											endcase
											result_data[j * 32+:32] = result_minmax32[j * 32+:32];
										end
									endcase
								VMAXU:
									case (vs2_eew)
										3'd2: begin
											result_minmax8[((4 * j) + 3) * 8+:8] = (cout8[(4 * j) + 3] ? src1_data[((4 * j) + 3) * 8+:8] : src2_data[((4 * j) + 3) * 8+:8]);
											result_minmax8[((4 * j) + 2) * 8+:8] = (cout8[(4 * j) + 2] ? src1_data[((4 * j) + 2) * 8+:8] : src2_data[((4 * j) + 2) * 8+:8]);
											result_minmax8[((4 * j) + 1) * 8+:8] = (cout8[(4 * j) + 1] ? src1_data[((4 * j) + 1) * 8+:8] : src2_data[((4 * j) + 1) * 8+:8]);
											result_minmax8[(4 * j) * 8+:8] = (cout8[4 * j] ? src1_data[(4 * j) * 8+:8] : src2_data[(4 * j) * 8+:8]);
											result_data[j * 32+:32] = {result_minmax8[((4 * j) + 3) * 8+:8], result_minmax8[((4 * j) + 2) * 8+:8], result_minmax8[((4 * j) + 1) * 8+:8], result_minmax8[(4 * j) * 8+:8]};
										end
										3'd3: begin
											result_minmax16[((2 * j) + 1) * 16+:16] = (cout16[(2 * j) + 1] ? {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]} : {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]});
											result_minmax16[(2 * j) * 16+:16] = (cout16[2 * j] ? {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]} : {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]});
											result_data[j * 32+:32] = {result_minmax16[((2 * j) + 1) * 16+:16], result_minmax16[(2 * j) * 16+:16]};
										end
										3'd4: begin
											result_minmax32[j * 32+:32] = (cout32[j] ? {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]} : {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]});
											result_data[j * 32+:32] = result_minmax32[j * 32+:32];
										end
									endcase
								VMAX:
									case (vs2_eew)
										3'd2: begin
											case ({src2_data[((4 * j) * 8) + 7], src1_data[((4 * j) * 8) + 7]})
												2'b01: result_minmax8[(4 * j) * 8+:8] = src2_data[(4 * j) * 8+:8];
												2'b10: result_minmax8[(4 * j) * 8+:8] = src1_data[(4 * j) * 8+:8];
												default: result_minmax8[(4 * j) * 8+:8] = (product8[((4 * j) * 8) + 7] ? src1_data[(4 * j) * 8+:8] : src2_data[(4 * j) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 1) * 8) + 7], src1_data[(((4 * j) + 1) * 8) + 7]})
												2'b01: result_minmax8[((4 * j) + 1) * 8+:8] = src2_data[((4 * j) + 1) * 8+:8];
												2'b10: result_minmax8[((4 * j) + 1) * 8+:8] = src1_data[((4 * j) + 1) * 8+:8];
												default: result_minmax8[((4 * j) + 1) * 8+:8] = (product8[(((4 * j) + 1) * 8) + 7] ? src1_data[((4 * j) + 1) * 8+:8] : src2_data[((4 * j) + 1) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 2) * 8) + 7], src1_data[(((4 * j) + 2) * 8) + 7]})
												2'b01: result_minmax8[((4 * j) + 2) * 8+:8] = src2_data[((4 * j) + 2) * 8+:8];
												2'b10: result_minmax8[((4 * j) + 2) * 8+:8] = src1_data[((4 * j) + 2) * 8+:8];
												default: result_minmax8[((4 * j) + 2) * 8+:8] = (product8[(((4 * j) + 2) * 8) + 7] ? src1_data[((4 * j) + 2) * 8+:8] : src2_data[((4 * j) + 2) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b01: result_minmax8[((4 * j) + 3) * 8+:8] = src2_data[((4 * j) + 3) * 8+:8];
												2'b10: result_minmax8[((4 * j) + 3) * 8+:8] = src1_data[((4 * j) + 3) * 8+:8];
												default: result_minmax8[((4 * j) + 3) * 8+:8] = (product8[(((4 * j) + 3) * 8) + 7] ? src1_data[((4 * j) + 3) * 8+:8] : src2_data[((4 * j) + 3) * 8+:8]);
											endcase
											result_data[j * 32+:32] = {result_minmax8[((4 * j) + 3) * 8+:8], result_minmax8[((4 * j) + 2) * 8+:8], result_minmax8[((4 * j) + 1) * 8+:8], result_minmax8[(4 * j) * 8+:8]};
										end
										3'd3: begin
											case ({src2_data[(((4 * j) + 1) * 8) + 7], src1_data[(((4 * j) + 1) * 8) + 7]})
												2'b01: result_minmax16[(2 * j) * 16+:16] = {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]};
												2'b10: result_minmax16[(2 * j) * 16+:16] = {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]};
												default: result_minmax16[(2 * j) * 16+:16] = (product16[((2 * j) * 16) + 15] ? {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]} : {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]});
											endcase
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b01: result_minmax16[((2 * j) + 1) * 16+:16] = {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]};
												2'b10: result_minmax16[((2 * j) + 1) * 16+:16] = {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]};
												default: result_minmax16[((2 * j) + 1) * 16+:16] = (product16[(((2 * j) + 1) * 16) + 15] ? {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]} : {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]});
											endcase
											result_data[j * 32+:32] = {result_minmax16[((2 * j) + 1) * 16+:16], result_minmax16[(2 * j) * 16+:16]};
										end
										3'd4: begin
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b01: result_minmax32[j * 32+:32] = {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]};
												2'b10: result_minmax32[j * 32+:32] = {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]};
												default: result_minmax32[j * 32+:32] = (product32[(j * 32) + 31] ? {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]} : {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]});
											endcase
											result_data[j * 32+:32] = result_minmax32[j * 32+:32];
										end
									endcase
							endcase
						OPMVV, OPMVX:
							case (uop_funct6[5-:6])
								VWADDU, VWSUBU, VWADD, VWSUB:
									case (vs2_eew)
										3'd2: result_data[j * 32+:32] = {product16[((2 * j) + 1) * 16+:16], product16[(2 * j) * 16+:16]};
										3'd3: result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W:
									case (vs2_eew)
										3'd3: result_data[j * 32+:32] = {product16[((2 * j) + 1) * 16+:16], product16[(2 * j) * 16+:16]};
										3'd4: result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VAADDU, VAADD, VASUBU, VASUB:
									case (vs2_eew)
										3'd2: result_data[j * 32+:32] = {round8[((4 * j) + 3) * 8+:8], round8[((4 * j) + 2) * 8+:8], round8[((4 * j) + 1) * 8+:8], round8[(4 * j) * 8+:8]};
										3'd3: result_data[j * 32+:32] = {round16[((2 * j) + 1) * 16+:16], round16[(2 * j) * 16+:16]};
										3'd4: result_data[j * 32+:32] = round32[j * 32+:32];
									endcase
							endcase
					endcase
				else
					case (uop_funct3)
						OPIVV, OPIVX, OPIVI:
							case (uop_funct6[5-:6])
								VADD, VSUB, VRSUB, VADC, VSBC:
									case (vs2_eew)
										3'd2: result_data[j * 32+:32] = {product8[((4 * j) + 3) * 8+:8], product8[((4 * j) + 2) * 8+:8], product8[((4 * j) + 1) * 8+:8], product8[(4 * j) * 8+:8]};
										3'd3: result_data[j * 32+:32] = {product16[((2 * j) + 1) * 16+:16], product16[(2 * j) * 16+:16]};
										3'd4: result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VSADDU:
									case (vs2_eew)
										3'd2: begin
											if (addu_upoverflow[4 * j])
												result_data[j * 32+:8] = 'hff;
											else
												result_data[j * 32+:8] = product8[(4 * j) * 8+:8];
											if (addu_upoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'hff;
											else
												result_data[(j * 32) + 8+:8] = product8[((4 * j) + 1) * 8+:8];
											if (addu_upoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'hff;
											else
												result_data[(j * 32) + 16+:8] = product8[((4 * j) + 2) * 8+:8];
											if (addu_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'hff;
											else
												result_data[(j * 32) + 24+:8] = product8[((4 * j) + 3) * 8+:8];
										end
										3'd3: begin
											if (addu_upoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'hffff;
											else
												result_data[j * 32+:16] = product16[(2 * j) * 16+:16];
											if (addu_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'hffff;
											else
												result_data[(j * 32) + 16+:16] = product16[((2 * j) + 1) * 16+:16];
										end
										3'd4:
											if (addu_upoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'hffffffff;
											else
												result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VSADD:
									case (vs2_eew)
										3'd2: begin
											if (add_upoverflow[4 * j])
												result_data[j * 32+:8] = 'h7f;
											else if (add_underoverflow[4 * j])
												result_data[j * 32+:8] = 'h80;
											else
												result_data[j * 32+:8] = product8[(4 * j) * 8+:8];
											if (add_upoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'h7f;
											else if (add_underoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'h80;
											else
												result_data[(j * 32) + 8+:8] = product8[((4 * j) + 1) * 8+:8];
											if (add_upoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'h7f;
											else if (add_underoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'h80;
											else
												result_data[(j * 32) + 16+:8] = product8[((4 * j) + 2) * 8+:8];
											if (add_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'h7f;
											else if (add_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'h80;
											else
												result_data[(j * 32) + 24+:8] = product8[((4 * j) + 3) * 8+:8];
										end
										3'd3: begin
											if (add_upoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'h7fff;
											else if (add_underoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'h8000;
											else
												result_data[j * 32+:16] = product16[(2 * j) * 16+:16];
											if (add_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'h7fff;
											else if (add_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'h8000;
											else
												result_data[(j * 32) + 16+:16] = product16[((2 * j) + 1) * 16+:16];
										end
										3'd4:
											if (add_upoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'h7fffffff;
											else if (add_underoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'h80000000;
											else
												result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VSSUBU:
									case (vs2_eew)
										3'd2: begin
											if (subu_underoverflow[4 * j])
												result_data[j * 32+:8] = 'd0;
											else
												result_data[j * 32+:8] = product8[(4 * j) * 8+:8];
											if (subu_underoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'd0;
											else
												result_data[(j * 32) + 8+:8] = product8[((4 * j) + 1) * 8+:8];
											if (subu_underoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'd0;
											else
												result_data[(j * 32) + 16+:8] = product8[((4 * j) + 2) * 8+:8];
											if (subu_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'd0;
											else
												result_data[(j * 32) + 24+:8] = product8[((4 * j) + 3) * 8+:8];
										end
										3'd3: begin
											if (subu_underoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'd0;
											else
												result_data[j * 32+:16] = product16[(2 * j) * 16+:16];
											if (subu_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'd0;
											else
												result_data[(j * 32) + 16+:16] = product16[((2 * j) + 1) * 16+:16];
										end
										3'd4:
											if (subu_underoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'd0;
											else
												result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VSSUB:
									case (vs2_eew)
										3'd2: begin
											if (sub_upoverflow[4 * j])
												result_data[j * 32+:8] = 'h7f;
											else if (sub_underoverflow[4 * j])
												result_data[j * 32+:8] = 'h80;
											else
												result_data[j * 32+:8] = product8[(4 * j) * 8+:8];
											if (sub_upoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'h7f;
											else if (sub_underoverflow[(4 * j) + 1])
												result_data[(j * 32) + 8+:8] = 'h80;
											else
												result_data[(j * 32) + 8+:8] = product8[((4 * j) + 1) * 8+:8];
											if (sub_upoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'h7f;
											else if (sub_underoverflow[(4 * j) + 2])
												result_data[(j * 32) + 16+:8] = 'h80;
											else
												result_data[(j * 32) + 16+:8] = product8[((4 * j) + 2) * 8+:8];
											if (sub_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'h7f;
											else if (sub_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 24+:8] = 'h80;
											else
												result_data[(j * 32) + 24+:8] = product8[((4 * j) + 3) * 8+:8];
										end
										3'd3: begin
											if (sub_upoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'h7fff;
											else if (sub_underoverflow[(4 * j) + 1])
												result_data[j * 32+:16] = 'h8000;
											else
												result_data[j * 32+:16] = product16[(2 * j) * 16+:16];
											if (sub_upoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'h7fff;
											else if (sub_underoverflow[(4 * j) + 3])
												result_data[(j * 32) + 16+:16] = 'h8000;
											else
												result_data[(j * 32) + 16+:16] = product16[((2 * j) + 1) * 16+:16];
										end
										3'd4:
											if (sub_upoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'h7fffffff;
											else if (sub_underoverflow[(4 * j) + 3])
												result_data[j * 32+:32] = 'h80000000;
											else
												result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VMINU:
									case (vs2_eew)
										3'd2: begin
											result_minmax8[((4 * j) + 3) * 8+:8] = (cout8[(4 * j) + 3] ? src2_data[((4 * j) + 3) * 8+:8] : src1_data[((4 * j) + 3) * 8+:8]);
											result_minmax8[((4 * j) + 2) * 8+:8] = (cout8[(4 * j) + 2] ? src2_data[((4 * j) + 2) * 8+:8] : src1_data[((4 * j) + 2) * 8+:8]);
											result_minmax8[((4 * j) + 1) * 8+:8] = (cout8[(4 * j) + 1] ? src2_data[((4 * j) + 1) * 8+:8] : src1_data[((4 * j) + 1) * 8+:8]);
											result_minmax8[(4 * j) * 8+:8] = (cout8[4 * j] ? src2_data[(4 * j) * 8+:8] : src1_data[(4 * j) * 8+:8]);
											result_data[j * 32+:32] = {result_minmax8[((4 * j) + 3) * 8+:8], result_minmax8[((4 * j) + 2) * 8+:8], result_minmax8[((4 * j) + 1) * 8+:8], result_minmax8[(4 * j) * 8+:8]};
										end
										3'd3: begin
											result_minmax16[((2 * j) + 1) * 16+:16] = (cout16[(2 * j) + 1] ? {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]} : {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]});
											result_minmax16[(2 * j) * 16+:16] = (cout16[2 * j] ? {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]} : {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]});
											result_data[j * 32+:32] = {result_minmax16[((2 * j) + 1) * 16+:16], result_minmax16[(2 * j) * 16+:16]};
										end
										3'd4: begin
											result_minmax32[j * 32+:32] = (cout32[j] ? {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]} : {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]});
											result_data[j * 32+:32] = result_minmax32[j * 32+:32];
										end
									endcase
								VMIN:
									case (vs2_eew)
										3'd2: begin
											case ({src2_data[((4 * j) * 8) + 7], src1_data[((4 * j) * 8) + 7]})
												2'b10: result_minmax8[(4 * j) * 8+:8] = src2_data[(4 * j) * 8+:8];
												2'b01: result_minmax8[(4 * j) * 8+:8] = src1_data[(4 * j) * 8+:8];
												default: result_minmax8[(4 * j) * 8+:8] = (product8[((4 * j) * 8) + 7] ? src2_data[(4 * j) * 8+:8] : src1_data[(4 * j) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 1) * 8) + 7], src1_data[(((4 * j) + 1) * 8) + 7]})
												2'b10: result_minmax8[((4 * j) + 1) * 8+:8] = src2_data[((4 * j) + 1) * 8+:8];
												2'b01: result_minmax8[((4 * j) + 1) * 8+:8] = src1_data[((4 * j) + 1) * 8+:8];
												default: result_minmax8[((4 * j) + 1) * 8+:8] = (product8[(((4 * j) + 1) * 8) + 7] ? src2_data[((4 * j) + 1) * 8+:8] : src1_data[((4 * j) + 1) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 2) * 8) + 7], src1_data[(((4 * j) + 2) * 8) + 7]})
												2'b10: result_minmax8[((4 * j) + 2) * 8+:8] = src2_data[((4 * j) + 2) * 8+:8];
												2'b01: result_minmax8[((4 * j) + 2) * 8+:8] = src1_data[((4 * j) + 2) * 8+:8];
												default: result_minmax8[((4 * j) + 2) * 8+:8] = (product8[(((4 * j) + 2) * 8) + 7] ? src2_data[((4 * j) + 2) * 8+:8] : src1_data[((4 * j) + 2) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b10: result_minmax8[((4 * j) + 3) * 8+:8] = src2_data[((4 * j) + 3) * 8+:8];
												2'b01: result_minmax8[((4 * j) + 3) * 8+:8] = src1_data[((4 * j) + 3) * 8+:8];
												default: result_minmax8[((4 * j) + 3) * 8+:8] = (product8[(((4 * j) + 3) * 8) + 7] ? src2_data[((4 * j) + 3) * 8+:8] : src1_data[((4 * j) + 3) * 8+:8]);
											endcase
											result_data[j * 32+:32] = {result_minmax8[((4 * j) + 3) * 8+:8], result_minmax8[((4 * j) + 2) * 8+:8], result_minmax8[((4 * j) + 1) * 8+:8], result_minmax8[(4 * j) * 8+:8]};
										end
										3'd3: begin
											case ({src2_data[(((4 * j) + 1) * 8) + 7], src1_data[(((4 * j) + 1) * 8) + 7]})
												2'b10: result_minmax16[(2 * j) * 16+:16] = {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]};
												2'b01: result_minmax16[(2 * j) * 16+:16] = {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]};
												default: result_minmax16[(2 * j) * 16+:16] = (product16[((2 * j) * 16) + 15] ? {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]} : {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]});
											endcase
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b10: result_minmax16[((2 * j) + 1) * 16+:16] = {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]};
												2'b01: result_minmax16[((2 * j) + 1) * 16+:16] = {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]};
												default: result_minmax16[((2 * j) + 1) * 16+:16] = (product16[(((2 * j) + 1) * 16) + 15] ? {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]} : {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]});
											endcase
											result_data[j * 32+:32] = {result_minmax16[((2 * j) + 1) * 16+:16], result_minmax16[(2 * j) * 16+:16]};
										end
										3'd4: begin
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b10: result_minmax32[j * 32+:32] = {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]};
												2'b01: result_minmax32[j * 32+:32] = {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]};
												default: result_minmax32[j * 32+:32] = (product32[(j * 32) + 31] ? {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]} : {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]});
											endcase
											result_data[j * 32+:32] = result_minmax32[j * 32+:32];
										end
									endcase
								VMAXU:
									case (vs2_eew)
										3'd2: begin
											result_minmax8[((4 * j) + 3) * 8+:8] = (cout8[(4 * j) + 3] ? src1_data[((4 * j) + 3) * 8+:8] : src2_data[((4 * j) + 3) * 8+:8]);
											result_minmax8[((4 * j) + 2) * 8+:8] = (cout8[(4 * j) + 2] ? src1_data[((4 * j) + 2) * 8+:8] : src2_data[((4 * j) + 2) * 8+:8]);
											result_minmax8[((4 * j) + 1) * 8+:8] = (cout8[(4 * j) + 1] ? src1_data[((4 * j) + 1) * 8+:8] : src2_data[((4 * j) + 1) * 8+:8]);
											result_minmax8[(4 * j) * 8+:8] = (cout8[4 * j] ? src1_data[(4 * j) * 8+:8] : src2_data[(4 * j) * 8+:8]);
											result_data[j * 32+:32] = {result_minmax8[((4 * j) + 3) * 8+:8], result_minmax8[((4 * j) + 2) * 8+:8], result_minmax8[((4 * j) + 1) * 8+:8], result_minmax8[(4 * j) * 8+:8]};
										end
										3'd3: begin
											result_minmax16[((2 * j) + 1) * 16+:16] = (cout16[(2 * j) + 1] ? {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]} : {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]});
											result_minmax16[(2 * j) * 16+:16] = (cout16[2 * j] ? {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]} : {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]});
											result_data[j * 32+:32] = {result_minmax16[((2 * j) + 1) * 16+:16], result_minmax16[(2 * j) * 16+:16]};
										end
										3'd4: begin
											result_minmax32[j * 32+:32] = (cout32[j] ? {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]} : {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]});
											result_data[j * 32+:32] = result_minmax32[j * 32+:32];
										end
									endcase
								VMAX:
									case (vs2_eew)
										3'd2: begin
											case ({src2_data[((4 * j) * 8) + 7], src1_data[((4 * j) * 8) + 7]})
												2'b01: result_minmax8[(4 * j) * 8+:8] = src2_data[(4 * j) * 8+:8];
												2'b10: result_minmax8[(4 * j) * 8+:8] = src1_data[(4 * j) * 8+:8];
												default: result_minmax8[(4 * j) * 8+:8] = (product8[((4 * j) * 8) + 7] ? src1_data[(4 * j) * 8+:8] : src2_data[(4 * j) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 1) * 8) + 7], src1_data[(((4 * j) + 1) * 8) + 7]})
												2'b01: result_minmax8[((4 * j) + 1) * 8+:8] = src2_data[((4 * j) + 1) * 8+:8];
												2'b10: result_minmax8[((4 * j) + 1) * 8+:8] = src1_data[((4 * j) + 1) * 8+:8];
												default: result_minmax8[((4 * j) + 1) * 8+:8] = (product8[(((4 * j) + 1) * 8) + 7] ? src1_data[((4 * j) + 1) * 8+:8] : src2_data[((4 * j) + 1) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 2) * 8) + 7], src1_data[(((4 * j) + 2) * 8) + 7]})
												2'b01: result_minmax8[((4 * j) + 2) * 8+:8] = src2_data[((4 * j) + 2) * 8+:8];
												2'b10: result_minmax8[((4 * j) + 2) * 8+:8] = src1_data[((4 * j) + 2) * 8+:8];
												default: result_minmax8[((4 * j) + 2) * 8+:8] = (product8[(((4 * j) + 2) * 8) + 7] ? src1_data[((4 * j) + 2) * 8+:8] : src2_data[((4 * j) + 2) * 8+:8]);
											endcase
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b01: result_minmax8[((4 * j) + 3) * 8+:8] = src2_data[((4 * j) + 3) * 8+:8];
												2'b10: result_minmax8[((4 * j) + 3) * 8+:8] = src1_data[((4 * j) + 3) * 8+:8];
												default: result_minmax8[((4 * j) + 3) * 8+:8] = (product8[(((4 * j) + 3) * 8) + 7] ? src1_data[((4 * j) + 3) * 8+:8] : src2_data[((4 * j) + 3) * 8+:8]);
											endcase
											result_data[j * 32+:32] = {result_minmax8[((4 * j) + 3) * 8+:8], result_minmax8[((4 * j) + 2) * 8+:8], result_minmax8[((4 * j) + 1) * 8+:8], result_minmax8[(4 * j) * 8+:8]};
										end
										3'd3: begin
											case ({src2_data[(((4 * j) + 1) * 8) + 7], src1_data[(((4 * j) + 1) * 8) + 7]})
												2'b01: result_minmax16[(2 * j) * 16+:16] = {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]};
												2'b10: result_minmax16[(2 * j) * 16+:16] = {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]};
												default: result_minmax16[(2 * j) * 16+:16] = (product16[((2 * j) * 16) + 15] ? {src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]} : {src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]});
											endcase
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b01: result_minmax16[((2 * j) + 1) * 16+:16] = {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]};
												2'b10: result_minmax16[((2 * j) + 1) * 16+:16] = {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]};
												default: result_minmax16[((2 * j) + 1) * 16+:16] = (product16[(((2 * j) + 1) * 16) + 15] ? {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8]} : {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8]});
											endcase
											result_data[j * 32+:32] = {result_minmax16[((2 * j) + 1) * 16+:16], result_minmax16[(2 * j) * 16+:16]};
										end
										3'd4: begin
											case ({src2_data[(((4 * j) + 3) * 8) + 7], src1_data[(((4 * j) + 3) * 8) + 7]})
												2'b01: result_minmax32[j * 32+:32] = {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]};
												2'b10: result_minmax32[j * 32+:32] = {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]};
												default: result_minmax32[j * 32+:32] = (product32[(j * 32) + 31] ? {src1_data[((4 * j) + 3) * 8+:8], src1_data[((4 * j) + 2) * 8+:8], src1_data[((4 * j) + 1) * 8+:8], src1_data[(4 * j) * 8+:8]} : {src2_data[((4 * j) + 3) * 8+:8], src2_data[((4 * j) + 2) * 8+:8], src2_data[((4 * j) + 1) * 8+:8], src2_data[(4 * j) * 8+:8]});
											endcase
											result_data[j * 32+:32] = result_minmax32[j * 32+:32];
										end
									endcase
							endcase
						OPMVV, OPMVX:
							case (uop_funct6[5-:6])
								VWADDU, VWSUBU, VWADD, VWSUB:
									case (vs2_eew)
										3'd2: result_data[j * 32+:32] = {product16[((2 * j) + 1) * 16+:16], product16[(2 * j) * 16+:16]};
										3'd3: result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VWADDU_W, VWSUBU_W, VWADD_W, VWSUB_W:
									case (vs2_eew)
										3'd3: result_data[j * 32+:32] = {product16[((2 * j) + 1) * 16+:16], product16[(2 * j) * 16+:16]};
										3'd4: result_data[j * 32+:32] = product32[j * 32+:32];
									endcase
								VAADDU, VAADD, VASUBU, VASUB:
									case (vs2_eew)
										3'd2: result_data[j * 32+:32] = {round8[((4 * j) + 3) * 8+:8], round8[((4 * j) + 2) * 8+:8], round8[((4 * j) + 1) * 8+:8], round8[(4 * j) * 8+:8]};
										3'd3: result_data[j * 32+:32] = {round16[((2 * j) + 1) * 16+:16], round16[(2 * j) * 16+:16]};
										3'd4: result_data[j * 32+:32] = round32[j * 32+:32];
									endcase
							endcase
					endcase
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		result_o[260-:32] = alu_uop_i[505-:32];
		result_o[228-:4] = alu_uop_i[473-:4];
		result_o[96] = (alu_uop_i[459] ? 'b1 : alu_uop_i[52]);
		result_o[224-:128] = (alu_uop_i[459] ? result_data : alu_uop_i[180-:128]);
		result_o[95-:16] = (alu_uop_i[459] ? 'b0 : alu_uop_i[51-:16]);
		result_o[79-:80] = 'b0;
		case (uop_funct3)
			OPIVV, OPIVX, OPIVI:
				case (uop_funct6[5-:6])
					VSADDU: result_o[95-:16] = addu_upoverflow;
					VSADD: result_o[95-:16] = add_upoverflow | add_underoverflow;
					VSSUBU: result_o[95-:16] = subu_underoverflow;
					VSSUB: result_o[95-:16] = sub_upoverflow | sub_underoverflow;
				endcase
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
