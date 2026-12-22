// 原始实现  hdl/verilog/rvv/common/handshake_multistage_ctrl.sv
// 直接子实例  cdffr_62329 ×1   cdffr_516E9_3CA87 ×1
// CoralNPU M4 | handshake_multistage_ctrl | SV → Verilog
module handshake_multistage_ctrl (
	clk,
	rst_n,
	up_valid,
	up_ready,
	down_valid,
	down_ready,
	flush,
	reg_enable,
	valids,
	busy
);
	parameter [31:0] NUM_PIPE_REGS = 1;
	parameter REMV_PIPE_BUBBLE = 0;
	localparam [31:0] N = NUM_PIPE_REGS;
	input clk;
	input rst_n;
	input up_valid;
	output wire up_ready;
	output wire down_valid;
	input down_ready;
	input flush;
	output wire [N - 1:0] reg_enable;
	output wire [N:1] valids;
	output wire busy;
	wire [N:0] pip_valid;
	wire [N:0] pip_ready;
	assign pip_valid[0] = up_valid;
	assign up_ready = pip_ready[0];
	assign down_valid = pip_valid[NUM_PIPE_REGS];
	assign pip_ready[NUM_PIPE_REGS] = down_ready;
	assign valids = pip_valid[N:1];
	assign busy = |pip_valid[N:1];
	generate
		if (REMV_PIPE_BUBBLE) begin : remv_bubb
			genvar _gv_i_19;
			for (_gv_i_19 = 0; _gv_i_19 < NUM_PIPE_REGS; _gv_i_19 = _gv_i_19 + 1) begin : gen_handshake
				localparam i = _gv_i_19;
				assign pip_ready[i] = pip_ready[i + 1] | ~pip_valid[i + 1];
				cdffr_62329 valid_reg(
					.q(pip_valid[i + 1]),
					.d(pip_valid[i]),
					.c(flush),
					.e(pip_ready[i]),
					.clk(clk),
					.rst_n(rst_n)
				);
				assign reg_enable[i] = pip_valid[i] & pip_ready[i];
			end
		end
		else begin : keep_bubb
			wire can_shift;
			assign can_shift = pip_ready[NUM_PIPE_REGS] | ~pip_valid[NUM_PIPE_REGS];
			assign pip_ready[NUM_PIPE_REGS - 1:0] = {NUM_PIPE_REGS {can_shift}};
			cdffr_516E9_3CA87 #(.T_NUM_PIPE_REGS(NUM_PIPE_REGS)) valid_shift_reg(
				.q(pip_valid[N:1]),
				.d(pip_valid[N - 1:0]),
				.c(flush),
				.e(can_shift),
				.clk(clk),
				.rst_n(rst_n)
			);
			assign reg_enable = {NUM_PIPE_REGS {can_shift}};
		end
	endgenerate
endmodule
