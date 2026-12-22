// 原始实现  hdl/verilog/rvv/common/handshake_multistage_ctrl.sv
// 直接子实例  cdffr_62329 ×1   cdffr_516E9_3CA87 ×1
// CoralNPU M4 | handshake_multistage_ctrl | SV → Verilog
module handshake_multistage_ctrl (
	clk_i,
	rst_n_i,
	up_valid_i,
	up_ready_o,
	down_valid_o,
	down_ready_i,
	flush_i,
	reg_enable_o,
	valids_o,
	busy_o
);
	parameter [31:0] NUM_PIPE_REGS = 1;
	parameter REMV_PIPE_BUBBLE = 0;
	localparam [31:0] N = NUM_PIPE_REGS;
	input clk_i;  // 输入 时钟
	input rst_n_i;  // 输入 复位 n
	input up_valid_i;  // 输入 up 有效
	output wire up_ready_o;  // 输出 up 就绪
	output wire down_valid_o;  // 输出 down 有效
	input down_ready_i;  // 输入 down 就绪
	input flush_i;  // 输入 冲刷
	output wire [N - 1:0] reg_enable_o;  // 输出 reg 使能
	output wire [N:1] valids_o;  // 输出 valids
	output wire busy_o;  // 输出 忙
	wire [N:0] pip_valid;
	wire [N:0] pip_ready;
	assign pip_valid[0] = up_valid_i;
	assign up_ready_o = pip_ready[0];
	assign down_valid_o = pip_valid[NUM_PIPE_REGS];
	assign pip_ready[NUM_PIPE_REGS] = down_ready_i;
	assign valids_o = pip_valid[N:1];
	assign busy_o = |pip_valid[N:1];
	generate
		if (REMV_PIPE_BUBBLE) begin : remv_bubb
			genvar _gv_i_19;
			for (_gv_i_19 = 0; _gv_i_19 < NUM_PIPE_REGS; _gv_i_19 = _gv_i_19 + 1) begin : gen_handshake
				localparam i = _gv_i_19;
				assign pip_ready[i] = pip_ready[i + 1] | ~pip_valid[i + 1];
				cdffr_62329 valid_reg(
					.q_o(pip_valid[i + 1]),
					.d_i(pip_valid[i]),
					.c_i(flush_i),
					.e_i(pip_ready[i]),
					.clk_i(clk_i),
					.rst_n_i(rst_n_i)
				);
				assign reg_enable_o[i] = pip_valid[i] & pip_ready[i];
			end
		end
		else begin : keep_bubb
			wire can_shift;
			assign can_shift = pip_ready[NUM_PIPE_REGS] | ~pip_valid[NUM_PIPE_REGS];
			assign pip_ready[NUM_PIPE_REGS - 1:0] = {NUM_PIPE_REGS {can_shift}};
			cdffr_516E9_3CA87 #(.T_NUM_PIPE_REGS(NUM_PIPE_REGS)) valid_shift_reg(
				.q_o(pip_valid[N:1]),
				.d_i(pip_valid[N - 1:0]),
				.c_i(flush_i),
				.e_i(can_shift),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
			assign reg_enable_o = {NUM_PIPE_REGS {can_shift}};
		end
	endgenerate
endmodule
