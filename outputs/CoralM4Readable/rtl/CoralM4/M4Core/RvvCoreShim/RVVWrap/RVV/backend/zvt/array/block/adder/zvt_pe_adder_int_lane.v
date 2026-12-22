// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_pe_adder_int_lane.sv
// 直接子实例  edff_D401E ×1   edff_CA450 ×1
// CoralNPU M4 | zvt_pe_adder_int_lane | SV → Verilog
module zvt_pe_adder_int_lane (
	clk_i,
	rst_n_i,
	reg_enable_i,
	up_valid_i,
	operands_i,
	do_subtract_i,
	result_o,
	status_o,
	down_valid_o
);
	parameter [31:0] NUM_MID_REGS = 1;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [NUM_MID_REGS - 1:0] reg_enable_i;  // 输入 reg 使能
	input wire up_valid_i;  // 输入 up 有效
	input wire [63:0] operands_i;  // 输入 operands
	input wire do_subtract_i;  // 输入 do
	output wire [31:0] result_o;  // 输出 result
	output wire [4:0] status_o;  // 输出 状态
	output wire down_valid_o;  // 输出 down 有效
	wire in_valid = up_valid_i && reg_enable_i[0];
	wire [63:0] iso_operands = (in_valid ? operands_i : {64 {1'sb0}});
	wire iso_do_subtract = (in_valid ? do_subtract_i : 1'b0);
	wire [31:0] src2 = (iso_do_subtract ? ~iso_operands[32+:32] : iso_operands[32+:32]);
	wire carry_in = iso_do_subtract;
	(* use_dsp = "yes" *) wire [31:0] sum = (iso_operands[0+:32] + src2) + carry_in;
	wire [0:NUM_MID_REGS] mid_valid;
	wire [(0 >= NUM_MID_REGS ? ((1 - NUM_MID_REGS) * 32) + ((NUM_MID_REGS * 32) - 1) : ((NUM_MID_REGS + 1) * 32) - 1):(0 >= NUM_MID_REGS ? NUM_MID_REGS * 32 : 0)] mid_pipe;
	assign mid_valid[0] = up_valid_i;
	assign mid_pipe[((0 >= NUM_MID_REGS ? 0 : NUM_MID_REGS) * 32) + 31-:32] = sum;
	genvar _gv_i_77;
	generate
		for (_gv_i_77 = 0; _gv_i_77 < NUM_MID_REGS; _gv_i_77 = _gv_i_77 + 1) begin : gen_mid_pipeline
			localparam i = _gv_i_77;
			edff_D401E mid_valid_reg(
				.q_o(mid_valid[i + 1]),
				.d_i(mid_valid[i]),
				.e_i(reg_enable_i[i]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
			edff_CA450 mid_reg(
				.q_o(mid_pipe[(0 >= NUM_MID_REGS ? i + 1 : NUM_MID_REGS - (i + 1)) * 32+:32]),
				.d_i(mid_pipe[(0 >= NUM_MID_REGS ? i : NUM_MID_REGS - i) * 32+:32]),
				.e_i(reg_enable_i[i] & mid_valid[i]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
		end
	endgenerate
	assign result_o = mid_pipe[((0 >= NUM_MID_REGS ? NUM_MID_REGS : NUM_MID_REGS - NUM_MID_REGS) * 32) + 31-:32];
	assign status_o = 1'sb0;
	assign down_valid_o = mid_valid[NUM_MID_REGS];
endmodule
