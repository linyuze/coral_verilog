// 汇总部分积与累加值。整数和浮点路径使用各自的数据格式。
// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_pe_adder.sv
// 直接子实例  6 个，按下方实例名查找
// CoralNPU M4 | zvt_pe_adder_7ADD0 | SV → Verilog
module zvt_pe_adder_7ADD0 (
	clk,
	rst_n,
	operands,
	rnd_mode,
	op_mod,
	op,
	in_tag,
	in_valid,
	in_ready,
	flush,
	result,
	status,
	out_tag,
	out_valid,
	out_ready,
	busy
);
	reg _sv2v_0;
	parameter [31:0] NUM_PIPE_REGS = 32'b00000000000000000000000000000000;
	parameter [1:0] PIPE_CONFIG = 2'd0;
	parameter REMV_PIPE_BUBBLE = 0;
	input wire clk;
	input wire rst_n;
	input wire [63:0] operands;
	input wire [2:0] rnd_mode;
	input wire op_mod;
	input wire op;
	input wire [43:0] in_tag;
	input wire in_valid;
	output wire in_ready;
	input wire flush;
	output wire [31:0] result;
	output wire [4:0] status;
	output wire [(NUM_PIPE_REGS >= 1 ? (NUM_PIPE_REGS * 44) + 43 : ((2 - NUM_PIPE_REGS) * 44) + ((NUM_PIPE_REGS * 44) - 1)):(NUM_PIPE_REGS >= 1 ? 44 : NUM_PIPE_REGS * 44)] out_tag;
	output wire [NUM_PIPE_REGS:1] out_valid;
	input wire out_ready;
	output wire busy;
	wire [NUM_PIPE_REGS - 1:0] reg_enable;
	handshake_multistage_ctrl #(
		.NUM_PIPE_REGS(NUM_PIPE_REGS),
		.REMV_PIPE_BUBBLE(REMV_PIPE_BUBBLE)
	) u_handshake(
		.clk(clk),
		.rst_n(rst_n),
		.flush(flush),
		.up_valid(in_valid),
		.up_ready(in_ready),
		.down_valid(),
		.down_ready(out_ready),
		.reg_enable(reg_enable),
		.valids(out_valid),
		.busy(busy)
	);
	wire [(NUM_PIPE_REGS >= 0 ? ((NUM_PIPE_REGS + 1) * 44) - 1 : ((1 - NUM_PIPE_REGS) * 44) + ((NUM_PIPE_REGS * 44) - 1)):(NUM_PIPE_REGS >= 0 ? 0 : NUM_PIPE_REGS * 44)] pip_tag;
	assign pip_tag[(NUM_PIPE_REGS >= 0 ? 0 : NUM_PIPE_REGS) * 44+:44] = in_tag;
	assign out_tag = pip_tag[44 * (NUM_PIPE_REGS >= 0 ? (NUM_PIPE_REGS >= 0 ? (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1) - ((NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS) - 1) : (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1)) : NUM_PIPE_REGS - (NUM_PIPE_REGS >= 0 ? (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1) - ((NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS) - 1) : (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1)))+:44 * (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)];
	genvar _gv_i_73;
	generate
		for (_gv_i_73 = 0; _gv_i_73 < NUM_PIPE_REGS; _gv_i_73 = _gv_i_73 + 1) begin : gen_tag_pip
			localparam i = _gv_i_73;
			edff_A843A tag_reg(
				.q(pip_tag[(NUM_PIPE_REGS >= 0 ? i + 1 : NUM_PIPE_REGS - (i + 1)) * 44+:44]),
				.d(pip_tag[(NUM_PIPE_REGS >= 0 ? i : NUM_PIPE_REGS - i) * 44+:44]),
				.e(reg_enable[i]),
				.clk(clk),
				.rst_n(rst_n)
			);
		end
	endgenerate
	localparam NUM_INP_REGS = (PIPE_CONFIG == 2'd0 ? NUM_PIPE_REGS : (PIPE_CONFIG == 2'd3 ? (NUM_PIPE_REGS + 1) / 3 : 0));
	localparam NUM_MID_REGS = (PIPE_CONFIG == 2'd2 ? NUM_PIPE_REGS : (PIPE_CONFIG == 2'd3 ? (NUM_PIPE_REGS + 2) / 3 : 0));
	localparam NUM_OUT_REGS = (PIPE_CONFIG == 2'd1 ? NUM_PIPE_REGS : (PIPE_CONFIG == 2'd3 ? NUM_PIPE_REGS / 3 : 0));
	wire [(0 >= NUM_INP_REGS ? ((1 - NUM_INP_REGS) * 69) + ((NUM_INP_REGS * 69) - 1) : ((NUM_INP_REGS + 1) * 69) - 1):(0 >= NUM_INP_REGS ? NUM_INP_REGS * 69 : 0)] input_pipe;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 69) + 68-:64] = operands;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 69) + 4-:3] = rnd_mode;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 69) + 1] = op;
	assign input_pipe[(0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 69] = op_mod;
	genvar _gv_i_74;
	generate
		for (_gv_i_74 = 0; _gv_i_74 < NUM_INP_REGS; _gv_i_74 = _gv_i_74 + 1) begin : gen_input_pipeline
			localparam i = _gv_i_74;
			edff_04A19 input_reg(
				.q(input_pipe[(0 >= NUM_INP_REGS ? i + 1 : NUM_INP_REGS - (i + 1)) * 69+:69]),
				.d(input_pipe[(0 >= NUM_INP_REGS ? i : NUM_INP_REGS - i) * 69+:69]),
				.e(reg_enable[i]),
				.clk(clk),
				.rst_n(rst_n)
			);
		end
	endgenerate
	wire [63:0] operands_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 69) + 68-:64];
	wire [2:0] rnd_mode_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 69) + 4-:3];
	wire op_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 69) + 1];
	wire op_mod_q = input_pipe[(0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 69];
	wire inp_lane_fp = op_q == 1'b1;
	wire inp_lane_int = op_q == 1'b0;
	wire [NUM_MID_REGS - 1:0] mid_reg_enable = reg_enable[NUM_INP_REGS+:NUM_MID_REGS];
	wire [31:0] fp_result;
	wire [31:0] int_result;
	reg [31:0] lanes_result;
	wire [4:0] fp_status;
	wire [4:0] int_status;
	reg [4:0] lanes_status;
	wire fp_valid;
	wire int_valid;
	always @(*) begin
		if (_sv2v_0)
			;
		if (fp_valid) begin
			lanes_result = fp_result;
			lanes_status = fp_status;
		end
		else begin
			lanes_result = int_result;
			lanes_status = int_status;
		end
	end
	zvt_pe_adder_fp_lane #(.NUM_MID_REGS(NUM_MID_REGS)) u_float_lane(
		.clk(clk),
		.rst_n(rst_n),
		.reg_enable(mid_reg_enable),
		.up_valid(inp_lane_fp),
		.operands(operands_q),
		.do_subtract(op_mod_q),
		.rnd_mode(rnd_mode_q),
		.result(fp_result),
		.status(fp_status),
		.down_valid(fp_valid)
	);
	zvt_pe_adder_int_lane #(.NUM_MID_REGS(NUM_MID_REGS)) u_int_lane(
		.clk(clk),
		.rst_n(rst_n),
		.reg_enable(mid_reg_enable),
		.up_valid(inp_lane_int),
		.operands(operands_q),
		.do_subtract(op_mod_q),
		.result(int_result),
		.status(int_status),
		.down_valid(int_valid)
	);
	wire [NUM_OUT_REGS - 1:0] out_reg_enable = reg_enable[NUM_INP_REGS + NUM_MID_REGS+:NUM_OUT_REGS];
	wire [(0 >= NUM_OUT_REGS ? ((1 - NUM_OUT_REGS) * 37) + ((NUM_OUT_REGS * 37) - 1) : ((NUM_OUT_REGS + 1) * 37) - 1):(0 >= NUM_OUT_REGS ? NUM_OUT_REGS * 37 : 0)] output_pipe;
	assign output_pipe[((0 >= NUM_OUT_REGS ? 0 : NUM_OUT_REGS) * 37) + 36-:32] = lanes_result;
	assign output_pipe[((0 >= NUM_OUT_REGS ? 0 : NUM_OUT_REGS) * 37) + 4-:5] = lanes_status;
	genvar _gv_i_75;
	generate
		for (_gv_i_75 = 0; _gv_i_75 < NUM_OUT_REGS; _gv_i_75 = _gv_i_75 + 1) begin : genblk3
			localparam i = _gv_i_75;
			edff_9270B output_reg(
				.q(output_pipe[(0 >= NUM_OUT_REGS ? i + 1 : NUM_OUT_REGS - (i + 1)) * 37+:37]),
				.d(output_pipe[(0 >= NUM_OUT_REGS ? i : NUM_OUT_REGS - i) * 37+:37]),
				.e(out_reg_enable[i]),
				.clk(clk),
				.rst_n(rst_n)
			);
		end
	endgenerate
	assign result = output_pipe[((0 >= NUM_OUT_REGS ? NUM_OUT_REGS : NUM_OUT_REGS - NUM_OUT_REGS) * 37) + 36-:32];
	assign status = output_pipe[((0 >= NUM_OUT_REGS ? NUM_OUT_REGS : NUM_OUT_REGS - NUM_OUT_REGS) * 37) + 4-:5];
	initial _sv2v_0 = 0;
endmodule
