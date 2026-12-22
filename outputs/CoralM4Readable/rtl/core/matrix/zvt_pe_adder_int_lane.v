// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_pe_adder_int_lane.sv
// 直接子实例  edff_D401E ×1   edff_CA450 ×1
// CoralNPU M4 | zvt_pe_adder_int_lane | SV → Verilog
module zvt_pe_adder_int_lane (
	clk,
	rst_n,
	reg_enable,
	up_valid,
	operands,
	do_subtract,
	result,
	status,
	down_valid
);
	parameter [31:0] NUM_MID_REGS = 1;
	input wire clk;
	input wire rst_n;
	input wire [NUM_MID_REGS - 1:0] reg_enable;
	input wire up_valid;
	input wire [63:0] operands;
	input wire do_subtract;
	output wire [31:0] result;
	output wire [4:0] status;
	output wire down_valid;
	wire in_valid = up_valid && reg_enable[0];
	wire [63:0] iso_operands = (in_valid ? operands : {64 {1'sb0}});
	wire iso_do_subtract = (in_valid ? do_subtract : 1'b0);
	wire [31:0] src2 = (iso_do_subtract ? ~iso_operands[32+:32] : iso_operands[32+:32]);
	wire carry_in = iso_do_subtract;
	(* use_dsp = "yes" *) wire [31:0] sum = (iso_operands[0+:32] + src2) + carry_in;
	wire [0:NUM_MID_REGS] mid_valid;
	wire [(0 >= NUM_MID_REGS ? ((1 - NUM_MID_REGS) * 32) + ((NUM_MID_REGS * 32) - 1) : ((NUM_MID_REGS + 1) * 32) - 1):(0 >= NUM_MID_REGS ? NUM_MID_REGS * 32 : 0)] mid_pipe;
	assign mid_valid[0] = up_valid;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 32) + 31-:32] = sum;
	genvar _gv_i_77;
	generate
		for (_gv_i_77 = 0; _gv_i_77 < NUM_MID_REGS; _gv_i_77 = _gv_i_77 + 1) begin : gen_mid_pipeline
			localparam i = _gv_i_77;
			edff_D401E mid_valid_reg(
				.q(mid_valid[i + 1]),
				.d(mid_valid[i]),
				.e(reg_enable[i]),
				.clk(clk),
				.rst_n(rst_n)
			);
			edff_CA450 mid_reg(
				.q(mid_pipe[(0 >= NUM_MID_REGS ? i + 1 : NUM_MID_REGS - (i + 1)) * 32+:32]),
				.d(mid_pipe[(0 >= NUM_MID_REGS ? i : NUM_MID_REGS - i) * 32+:32]),
				.e(reg_enable[i] & mid_valid[i]),
				.clk(clk),
				.rst_n(rst_n)
			);
		end
	endgenerate
	assign result = mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 32) + 31-:32];
	assign status = 1'sb0;
	assign down_valid = mid_valid[NUM_MID_REGS];
endmodule
