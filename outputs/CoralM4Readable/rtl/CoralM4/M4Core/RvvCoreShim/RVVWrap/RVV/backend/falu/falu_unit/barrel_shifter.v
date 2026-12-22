// 原始实现  hdl/verilog/rvv/common/barrel_shifter.sv
// CoralNPU M4 | barrel_shifter | SV → Verilog
module barrel_shifter (
	din_i,
	shift_amount_i,
	shift_mode_i,
	dout_o
);
	reg _sv2v_0;
	parameter DATA_WIDTH = 32;
	localparam SHIFT_WIDTH = $clog2(DATA_WIDTH);
	localparam SHIFT_SLL = 2'b00;
	localparam SHIFT_SRL = 2'b01;
	localparam SHIFT_SRA = 2'b10;
	input wire [DATA_WIDTH - 1:0] din_i;  // 输入 din
	input wire [SHIFT_WIDTH - 1:0] shift_amount_i;  // 输入 shift
	input wire [1:0] shift_mode_i;  // 输入 shift 模式
	output wire [DATA_WIDTH - 1:0] dout_o;  // 输出 dout
	reg [(SHIFT_WIDTH >= 0 ? ((SHIFT_WIDTH + 1) * DATA_WIDTH) - 1 : ((1 - SHIFT_WIDTH) * DATA_WIDTH) + ((SHIFT_WIDTH * DATA_WIDTH) - 1)):(SHIFT_WIDTH >= 0 ? 0 : SHIFT_WIDTH * DATA_WIDTH)] stage;
	wire [DATA_WIDTH * 1:1] sv2v_tmp_66D33;
	assign sv2v_tmp_66D33 = din_i;
	always @(*) stage[(SHIFT_WIDTH >= 0 ? 0 : SHIFT_WIDTH) * DATA_WIDTH+:DATA_WIDTH] = sv2v_tmp_66D33;
	assign dout_o = stage[(SHIFT_WIDTH >= 0 ? SHIFT_WIDTH : SHIFT_WIDTH - SHIFT_WIDTH) * DATA_WIDTH+:DATA_WIDTH];
	genvar _gv_j_2;
	generate
		for (_gv_j_2 = 0; _gv_j_2 < SHIFT_WIDTH; _gv_j_2 = _gv_j_2 + 1) begin : gen_shift_stages
			localparam j = _gv_j_2;
			localparam SHIFT_AMOUNT = 1 << j;
			always @(*) begin
				if (_sv2v_0)
					;
				if (shift_amount_i[j])
					case (shift_mode_i)
						SHIFT_SLL: stage[(SHIFT_WIDTH >= 0 ? j + 1 : SHIFT_WIDTH - (j + 1)) * DATA_WIDTH+:DATA_WIDTH] = {stage[((SHIFT_WIDTH >= 0 ? j : SHIFT_WIDTH - j) * DATA_WIDTH) + (((DATA_WIDTH - 1) - SHIFT_AMOUNT) >= 0 ? (DATA_WIDTH - 1) - SHIFT_AMOUNT : (((DATA_WIDTH - 1) - SHIFT_AMOUNT) + (((DATA_WIDTH - 1) - SHIFT_AMOUNT) >= 0 ? ((DATA_WIDTH - 1) - SHIFT_AMOUNT) + 1 : 1 - ((DATA_WIDTH - 1) - SHIFT_AMOUNT))) - 1)-:(((DATA_WIDTH - 1) - SHIFT_AMOUNT) >= 0 ? ((DATA_WIDTH - 1) - SHIFT_AMOUNT) + 1 : 1 - ((DATA_WIDTH - 1) - SHIFT_AMOUNT))], {SHIFT_AMOUNT {1'b0}}};
						SHIFT_SRL: stage[(SHIFT_WIDTH >= 0 ? j + 1 : SHIFT_WIDTH - (j + 1)) * DATA_WIDTH+:DATA_WIDTH] = {{SHIFT_AMOUNT {1'b0}}, stage[((SHIFT_WIDTH >= 0 ? j : SHIFT_WIDTH - j) * DATA_WIDTH) + ((DATA_WIDTH - 1) >= SHIFT_AMOUNT ? DATA_WIDTH - 1 : ((DATA_WIDTH - 1) + ((DATA_WIDTH - 1) >= SHIFT_AMOUNT ? ((DATA_WIDTH - 1) - SHIFT_AMOUNT) + 1 : (SHIFT_AMOUNT - (DATA_WIDTH - 1)) + 1)) - 1)-:((DATA_WIDTH - 1) >= SHIFT_AMOUNT ? ((DATA_WIDTH - 1) - SHIFT_AMOUNT) + 1 : (SHIFT_AMOUNT - (DATA_WIDTH - 1)) + 1)]};
						SHIFT_SRA: stage[(SHIFT_WIDTH >= 0 ? j + 1 : SHIFT_WIDTH - (j + 1)) * DATA_WIDTH+:DATA_WIDTH] = {{SHIFT_AMOUNT {stage[((SHIFT_WIDTH >= 0 ? j : SHIFT_WIDTH - j) * DATA_WIDTH) + (DATA_WIDTH - 1)]}}, stage[((SHIFT_WIDTH >= 0 ? j : SHIFT_WIDTH - j) * DATA_WIDTH) + ((DATA_WIDTH - 1) >= SHIFT_AMOUNT ? DATA_WIDTH - 1 : ((DATA_WIDTH - 1) + ((DATA_WIDTH - 1) >= SHIFT_AMOUNT ? ((DATA_WIDTH - 1) - SHIFT_AMOUNT) + 1 : (SHIFT_AMOUNT - (DATA_WIDTH - 1)) + 1)) - 1)-:((DATA_WIDTH - 1) >= SHIFT_AMOUNT ? ((DATA_WIDTH - 1) - SHIFT_AMOUNT) + 1 : (SHIFT_AMOUNT - (DATA_WIDTH - 1)) + 1)]};
						default: stage[(SHIFT_WIDTH >= 0 ? j + 1 : SHIFT_WIDTH - (j + 1)) * DATA_WIDTH+:DATA_WIDTH] = stage[(SHIFT_WIDTH >= 0 ? j : SHIFT_WIDTH - j) * DATA_WIDTH+:DATA_WIDTH];
					endcase
				else
					stage[(SHIFT_WIDTH >= 0 ? j + 1 : SHIFT_WIDTH - (j + 1)) * DATA_WIDTH+:DATA_WIDTH] = stage[(SHIFT_WIDTH >= 0 ? j : SHIFT_WIDTH - j) * DATA_WIDTH+:DATA_WIDTH];
			end
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
