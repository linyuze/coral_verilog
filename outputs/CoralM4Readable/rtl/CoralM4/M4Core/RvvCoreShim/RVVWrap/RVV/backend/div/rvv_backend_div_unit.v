// 原始实现  hdl/verilog/rvv/design/rvv_backend_div_unit.sv
// 直接子实例  cdffr ×1   edff_CABA5 ×1   intdivider ×3
// CoralNPU M4 | rvv_backend_div_unit | SV → Verilog
module rvv_backend_div_unit (
	clk_i,
	rst_n_i,
	div_uop_valid_i,
	div_uop_i,
	div_uop_ready_o,
	result_valid_o,
	result_o,
	result_ready_i,
	trap_flush_rvv_i
);
	reg _sv2v_0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire div_uop_valid_i;  // 输入 除法 uop 有效
	input wire [315:0] div_uop_i;  // 输入 除法 uop
	output reg div_uop_ready_o;  // 输出 除法 uop 就绪
	output wire result_valid_o;  // 输出 有效
	output wire [260:0] result_o;  // 输出 result
	input wire result_ready_i;  // 输入 就绪
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	wire [3:0] rob_entry;
	wire [5:0] uop_funct6;
	wire [2:0] uop_funct3;
	wire [127:0] vs1_data;
	wire [127:0] vs2_data;
	wire [2:0] vs2_eew;
	wire [31:0] rs1_data;
	wire uop_valid;
	wire uop_valid_e;
	wire uop_valid_d1;
	wire [7:0] div_ready8;
	wire [3:0] div_ready16;
	wire [3:0] div_ready32;
	reg [63:0] src2_data8;
	reg [63:0] src2_data16;
	reg [127:0] src2_data32;
	reg [63:0] src1_data8;
	reg [63:0] src1_data16;
	reg [127:0] src1_data32;
	wire [47:0] res_info;
	wire [47:0] res_info_d1;
	wire [63:0] quotient8;
	wire [63:0] quotient16;
	wire [127:0] quotient32;
	wire [63:0] remainder8;
	wire [63:0] remainder16;
	wire [127:0] remainder32;
	wire [7:0] result_valid8;
	wire [3:0] result_valid16;
	wire [3:0] result_valid32;
	reg [127:0] result_data;
	reg result_all_valid;
	reg opcode;
	localparam DIV_SIGN = 0;
	localparam DIV_ZERO = 1;
	genvar _gv_j_21;
	assign rob_entry = div_uop_i[283-:4];
	assign uop_funct6 = div_uop_i[279-:6];
	assign uop_funct3 = div_uop_i[273-:3];
	assign vs1_data = div_uop_i[269-:128];
	assign rs1_data = div_uop_i[173:142];
	assign vs2_data = div_uop_i[139-:128];
	assign vs2_eew = div_uop_i[10-:3];
	assign uop_valid = div_uop_valid_i & div_uop_ready_o;
	localparam OPMVV = 3'b010;
	localparam OPMVX = 3'b110;
	localparam VDIV = 6'b100001;
	localparam VDIVU = 6'b100000;
	localparam VREM = 6'b100011;
	localparam VREMU = 6'b100010;
	always @(*) begin
		if (_sv2v_0)
			;
		src2_data8 = 'b0;
		src2_data16 = 'b0;
		src2_data32 = 'b0;
		src1_data8 = 'b0;
		src1_data16 = 'b0;
		src1_data32 = 'b0;
		case (uop_funct3)
			OPMVV:
				case (uop_funct6[5-:6])
					VDIVU, VREMU:
						case (vs2_eew)
							3'd2: begin
								begin : sv2v_autoblock_1
									reg signed [31:0] i;
									for (i = 0; i < 8; i = i + 1)
										begin
											src2_data8[i * 8+:8] = vs2_data[i * 8+:8];
											src1_data8[i * 8+:8] = vs1_data[i * 8+:8];
										end
								end
								begin : sv2v_autoblock_2
									reg signed [31:0] i;
									for (i = 8; i < 12; i = i + 1)
										begin
											src2_data16[(i - 8) * 16+:16] = {8'b00000000, vs2_data[i * 8+:8]};
											src1_data16[(i - 8) * 16+:16] = {8'b00000000, vs1_data[i * 8+:8]};
										end
								end
								begin : sv2v_autoblock_3
									reg signed [31:0] i;
									for (i = 12; i < 16; i = i + 1)
										begin
											src2_data32[(i - 12) * 32+:32] = {24'b000000000000000000000000, vs2_data[i * 8+:8]};
											src1_data32[(i - 12) * 32+:32] = {24'b000000000000000000000000, vs1_data[i * 8+:8]};
										end
								end
							end
							3'd3: begin
								begin : sv2v_autoblock_4
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											src1_data16[i * 16+:16] = vs1_data[i * 16+:16];
										end
								end
								begin : sv2v_autoblock_5
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {16'b0000000000000000, vs2_data[i * 16+:16]};
											src1_data32[(i - 4) * 32+:32] = {16'b0000000000000000, vs1_data[i * 16+:16]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_6
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										src1_data32[i * 32+:32] = vs1_data[i * 32+:32];
									end
							end
						endcase
					VDIV, VREM:
						case (vs2_eew)
							3'd2: begin
								begin : sv2v_autoblock_7
									reg signed [31:0] i;
									for (i = 0; i < 8; i = i + 1)
										begin
											src2_data8[i * 8+:8] = vs2_data[i * 8+:8];
											src1_data8[i * 8+:8] = vs1_data[i * 8+:8];
										end
								end
								begin : sv2v_autoblock_8
									reg signed [31:0] i;
									for (i = 8; i < 12; i = i + 1)
										begin
											src2_data16[(i - 8) * 16+:16] = {{8 {vs2_data[((i + 1) * 8) - 1]}}, vs2_data[i * 8+:8]};
											src1_data16[(i - 8) * 16+:16] = {{8 {vs1_data[((i + 1) * 8) - 1]}}, vs1_data[i * 8+:8]};
										end
								end
								begin : sv2v_autoblock_9
									reg signed [31:0] i;
									for (i = 12; i < 16; i = i + 1)
										begin
											src2_data32[(i - 12) * 32+:32] = {{24 {vs2_data[((i + 1) * 8) - 1]}}, vs2_data[i * 8+:8]};
											src1_data32[(i - 12) * 32+:32] = {{24 {vs1_data[((i + 1) * 8) - 1]}}, vs1_data[i * 8+:8]};
										end
								end
							end
							3'd3: begin
								begin : sv2v_autoblock_10
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											src1_data16[i * 16+:16] = vs1_data[i * 16+:16];
										end
								end
								begin : sv2v_autoblock_11
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {{16 {vs2_data[((i + 1) * 16) - 1]}}, vs2_data[i * 16+:16]};
											src1_data32[(i - 4) * 32+:32] = {{16 {vs1_data[((i + 1) * 16) - 1]}}, vs1_data[i * 16+:16]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_12
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										src1_data32[i * 32+:32] = vs1_data[i * 32+:32];
									end
							end
						endcase
				endcase
			OPMVX:
				case (uop_funct6[5-:6])
					VDIVU, VREMU:
						case (vs2_eew)
							3'd2: begin
								begin : sv2v_autoblock_13
									reg signed [31:0] i;
									for (i = 0; i < 8; i = i + 1)
										begin
											src2_data8[i * 8+:8] = vs2_data[i * 8+:8];
											src1_data8[i * 8+:8] = rs1_data[0+:8];
										end
								end
								begin : sv2v_autoblock_14
									reg signed [31:0] i;
									for (i = 8; i < 12; i = i + 1)
										begin
											src2_data16[(i - 8) * 16+:16] = {8'b00000000, vs2_data[i * 8+:8]};
											src1_data16[(i - 8) * 16+:16] = {8'b00000000, rs1_data[0+:8]};
										end
								end
								begin : sv2v_autoblock_15
									reg signed [31:0] i;
									for (i = 12; i < 16; i = i + 1)
										begin
											src2_data32[(i - 12) * 32+:32] = {24'b000000000000000000000000, vs2_data[i * 8+:8]};
											src1_data32[(i - 12) * 32+:32] = {24'b000000000000000000000000, rs1_data[0+:8]};
										end
								end
							end
							3'd3: begin
								begin : sv2v_autoblock_16
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											src1_data16[i * 16+:16] = rs1_data[0+:16];
										end
								end
								begin : sv2v_autoblock_17
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {16'b0000000000000000, vs2_data[i * 16+:16]};
											src1_data32[(i - 4) * 32+:32] = {16'b0000000000000000, rs1_data[0+:16]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_18
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										src1_data32[i * 32+:32] = rs1_data[0+:32];
									end
							end
						endcase
					VDIV, VREM:
						case (vs2_eew)
							3'd2: begin
								begin : sv2v_autoblock_19
									reg signed [31:0] i;
									for (i = 0; i < 8; i = i + 1)
										begin
											src2_data8[i * 8+:8] = vs2_data[i * 8+:8];
											src1_data8[i * 8+:8] = rs1_data[0+:8];
										end
								end
								begin : sv2v_autoblock_20
									reg signed [31:0] i;
									for (i = 8; i < 12; i = i + 1)
										begin
											src2_data16[(i - 8) * 16+:16] = {{8 {vs2_data[((i + 1) * 8) - 1]}}, vs2_data[i * 8+:8]};
											src1_data16[(i - 8) * 16+:16] = {{8 {rs1_data[7]}}, rs1_data[0+:8]};
										end
								end
								begin : sv2v_autoblock_21
									reg signed [31:0] i;
									for (i = 12; i < 16; i = i + 1)
										begin
											src2_data32[(i - 12) * 32+:32] = {{24 {vs2_data[((i + 1) * 8) - 1]}}, vs2_data[i * 8+:8]};
											src1_data32[(i - 12) * 32+:32] = {{24 {rs1_data[7]}}, rs1_data[0+:8]};
										end
								end
							end
							3'd3: begin
								begin : sv2v_autoblock_22
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										begin
											src2_data16[i * 16+:16] = vs2_data[i * 16+:16];
											src1_data16[i * 16+:16] = rs1_data[0+:16];
										end
								end
								begin : sv2v_autoblock_23
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										begin
											src2_data32[(i - 4) * 32+:32] = {{16 {vs2_data[((i + 1) * 16) - 1]}}, vs2_data[i * 16+:16]};
											src1_data32[(i - 4) * 32+:32] = {{16 {rs1_data[15]}}, rs1_data[0+:16]};
										end
								end
							end
							3'd4: begin : sv2v_autoblock_24
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									begin
										src2_data32[i * 32+:32] = vs2_data[i * 32+:32];
										src1_data32[i * 32+:32] = rs1_data[0+:32];
									end
							end
						endcase
				endcase
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		opcode = DIV_SIGN;
		case (uop_funct3)
			OPMVV, OPMVX:
				case (uop_funct6[5-:6])
					VDIV, VREM: opcode = DIV_SIGN;
					VDIVU, VREMU: opcode = DIV_ZERO;
				endcase
		endcase
	end
	assign uop_valid_e = uop_valid || (result_valid_o & result_ready_i);
	cdffr div_vld(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(uop_valid_e),
		.c_i(trap_flush_rvv_i),
		.d_i(uop_valid),
		.q_o(uop_valid_d1)
	);
	assign res_info[47-:32] = div_uop_i[315-:32];
	assign res_info[15-:6] = uop_funct6;
	assign res_info[9-:3] = uop_funct3;
	assign res_info[6-:4] = rob_entry;
	assign res_info[2-:3] = vs2_eew;
	function automatic [47:0] sv2v_cast_9E9F0;
		input reg [47:0] inp;  // 输入 inp
		sv2v_cast_9E9F0 = inp;
	endfunction
	edff_CABA5 #(.INIT(sv2v_cast_9E9F0(4'h0))) res_information(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(uop_valid),
		.d_i(res_info),
		.q_o(res_info_d1)
	);
	generate
		for (_gv_j_21 = 0; _gv_j_21 < 8; _gv_j_21 = _gv_j_21 + 1) begin : DIVIDER8
			localparam j = _gv_j_21;
			intdivider #(.DIV_WIDTH(8'd8)) divider_8bit(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.div_valid_i((uop_valid & (vs2_eew == 3'd2)) || (uop_valid_d1 & (res_info_d1[2-:3] == 3'd2))),
				.div_ready_o(div_ready8[j]),
				.opcode_i(opcode),
				.src2_dividend_i(src2_data8[j * 8+:8]),
				.src1_divisor_i(src1_data8[j * 8+:8]),
				.result_quotient_o(quotient8[j * 8+:8]),
				.result_remainder_o(remainder8[j * 8+:8]),
				.result_valid_o(result_valid8[j]),
				.result_ready_i(result_ready_i & result_valid_o),
				.trap_flush_rvv_i(trap_flush_rvv_i)
			);
		end
		for (_gv_j_21 = 0; _gv_j_21 < 4; _gv_j_21 = _gv_j_21 + 1) begin : DIVIDER16
			localparam j = _gv_j_21;
			intdivider #(.DIV_WIDTH(8'd16)) divider_16bit(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.div_valid_i((uop_valid & (vs2_eew != 3'd4)) || (uop_valid_d1 & (res_info_d1[2-:3] != 3'd4))),
				.div_ready_o(div_ready16[j]),
				.opcode_i(opcode),
				.src2_dividend_i(src2_data16[j * 16+:16]),
				.src1_divisor_i(src1_data16[j * 16+:16]),
				.result_quotient_o(quotient16[j * 16+:16]),
				.result_remainder_o(remainder16[j * 16+:16]),
				.result_valid_o(result_valid16[j]),
				.result_ready_i(result_ready_i & result_valid_o),
				.trap_flush_rvv_i(trap_flush_rvv_i)
			);
		end
		for (_gv_j_21 = 0; _gv_j_21 < 4; _gv_j_21 = _gv_j_21 + 1) begin : DIVIDER32
			localparam j = _gv_j_21;
			intdivider #(.DIV_WIDTH(8'd32)) divider_32bit(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.div_valid_i(uop_valid || uop_valid_d1),
				.div_ready_o(div_ready32[j]),
				.opcode_i(opcode),
				.src2_dividend_i(src2_data32[j * 32+:32]),
				.src1_divisor_i(src1_data32[j * 32+:32]),
				.result_quotient_o(quotient32[j * 32+:32]),
				.result_remainder_o(remainder32[j * 32+:32]),
				.result_valid_o(result_valid32[j]),
				.result_ready_i(result_ready_i & result_valid_o),
				.trap_flush_rvv_i(trap_flush_rvv_i)
			);
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		case (vs2_eew)
			3'd2: div_uop_ready_o = &{div_ready32, div_ready16, div_ready8};
			3'd3: div_uop_ready_o = &{div_ready32, div_ready16};
			3'd4: div_uop_ready_o = &{div_ready32};
			default: div_uop_ready_o = 'b0;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		result_all_valid = 'b0;
		case (res_info_d1[2-:3])
			3'd2: result_all_valid = {result_valid8, result_valid16, result_valid32} == {16 {1'sb1}};
			3'd3: result_all_valid = {result_valid16, result_valid32} == {8 {1'sb1}};
			3'd4: result_all_valid = result_valid32 == {4 {1'sb1}};
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		result_data = 'b0;
		case (res_info_d1[9-:3])
			OPMVV, OPMVX:
				case (res_info_d1[15-:6])
					VDIVU, VDIV:
						case (res_info_d1[2-:3])
							3'd2: begin
								begin : sv2v_autoblock_25
									reg signed [31:0] i;
									for (i = 0; i < 8; i = i + 1)
										result_data[i * 8+:8] = quotient8[i * 8+:8];
								end
								begin : sv2v_autoblock_26
									reg signed [31:0] i;
									for (i = 8; i < 12; i = i + 1)
										result_data[i * 8+:8] = quotient16[(i - 8) * 16+:8];
								end
								begin : sv2v_autoblock_27
									reg signed [31:0] i;
									for (i = 12; i < 16; i = i + 1)
										result_data[i * 8+:8] = quotient32[(i - 12) * 32+:8];
								end
							end
							3'd3: begin
								begin : sv2v_autoblock_28
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										result_data[i * 16+:16] = quotient16[i * 16+:16];
								end
								begin : sv2v_autoblock_29
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										result_data[i * 16+:16] = quotient32[(i - 4) * 32+:16];
								end
							end
							3'd4: begin : sv2v_autoblock_30
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									result_data[i * 32+:32] = quotient32[i * 32+:32];
							end
						endcase
					VREMU, VREM:
						case (res_info_d1[2-:3])
							3'd2: begin
								begin : sv2v_autoblock_31
									reg signed [31:0] i;
									for (i = 0; i < 8; i = i + 1)
										result_data[i * 8+:8] = remainder8[i * 8+:8];
								end
								begin : sv2v_autoblock_32
									reg signed [31:0] i;
									for (i = 8; i < 12; i = i + 1)
										result_data[i * 8+:8] = remainder16[(i - 8) * 16+:8];
								end
								begin : sv2v_autoblock_33
									reg signed [31:0] i;
									for (i = 12; i < 16; i = i + 1)
										result_data[i * 8+:8] = remainder32[(i - 12) * 32+:8];
								end
							end
							3'd3: begin
								begin : sv2v_autoblock_34
									reg signed [31:0] i;
									for (i = 0; i < 4; i = i + 1)
										result_data[i * 16+:16] = remainder16[i * 16+:16];
								end
								begin : sv2v_autoblock_35
									reg signed [31:0] i;
									for (i = 4; i < 8; i = i + 1)
										result_data[i * 16+:16] = remainder32[(i - 4) * 32+:16];
								end
							end
							3'd4: begin : sv2v_autoblock_36
								reg signed [31:0] i;
								for (i = 0; i < 4; i = i + 1)
									result_data[i * 32+:32] = remainder32[i * 32+:32];
							end
						endcase
				endcase
		endcase
	end
	assign result_o[260-:32] = res_info_d1[47-:32];
	assign result_valid_o = result_all_valid;
	assign result_o[228-:4] = res_info_d1[6-:4];
	assign result_o[224-:128] = result_data;
	assign result_o[96] = result_all_valid;
	assign result_o[95-:16] = 'b0;
	assign result_o[79-:80] = 'b0;
	initial _sv2v_0 = 0;
endmodule
