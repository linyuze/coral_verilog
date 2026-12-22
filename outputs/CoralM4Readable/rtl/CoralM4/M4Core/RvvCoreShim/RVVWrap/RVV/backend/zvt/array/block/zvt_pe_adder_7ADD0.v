// 汇总部分积与累加值。整数和浮点路径使用各自的数据格式。
// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_pe_adder.sv
// 直接子实例  6 个，按下方实例名查找
// CoralNPU M4 | zvt_pe_adder_7ADD0 | SV → Verilog
module zvt_pe_adder_7ADD0 (
	clk_i,
	rst_n_i,
	operands_i,
	rnd_mode_i,
	op_mod_i,
	op_i,
	in_tag_i,
	in_valid_i,
	in_ready_o,
	flush_i,
	result_o,
	status_o,
	out_tag_o,
	out_valid_o,
	out_ready_i,
	busy_o
);
	reg _sv2v_0;
	parameter [31:0] NUM_PIPE_REGS = 32'b00000000000000000000000000000000;
	parameter [1:0] PIPE_CONFIG = 2'd0;
	parameter REMV_PIPE_BUBBLE = 0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [63:0] operands_i;  // 输入 operands
	input wire [2:0] rnd_mode_i;  // 输入 rnd 模式
	input wire op_mod_i;  // 输入 操作码 mod
	input wire op_i;  // 输入 操作码
	input wire [43:0] in_tag_i;  // 输入 in 标签
	input wire in_valid_i;  // 输入 in 有效
	output wire in_ready_o;  // 输出 in 就绪
	input wire flush_i;  // 输入 冲刷
	output wire [31:0] result_o;  // 输出 result
	output wire [4:0] status_o;  // 输出 状态
	output wire [(NUM_PIPE_REGS >= 1 ? (NUM_PIPE_REGS * 44) + 43 : ((2 - NUM_PIPE_REGS) * 44) + ((NUM_PIPE_REGS * 44) - 1)):(NUM_PIPE_REGS >= 1 ? 44 : NUM_PIPE_REGS * 44)] out_tag_o;  // 输出 out 标签
	output wire [NUM_PIPE_REGS:1] out_valid_o;  // 输出 out 有效
	input wire out_ready_i;  // 输入 out 就绪
	output wire busy_o;  // 输出 忙
	wire [NUM_PIPE_REGS - 1:0] reg_enable;
	handshake_multistage_ctrl #(
		.NUM_PIPE_REGS(NUM_PIPE_REGS),
		.REMV_PIPE_BUBBLE(REMV_PIPE_BUBBLE)
	) u_handshake(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.flush_i(flush_i),
		.up_valid_i(in_valid_i),
		.up_ready_o(in_ready_o),
		.down_valid_o(),
		.down_ready_i(out_ready_i),
		.reg_enable_o(reg_enable),
		.valids_o(out_valid_o),
		.busy_o(busy_o)
	);
	wire [(NUM_PIPE_REGS >= 0 ? ((NUM_PIPE_REGS + 1) * 44) - 1 : ((1 - NUM_PIPE_REGS) * 44) + ((NUM_PIPE_REGS * 44) - 1)):(NUM_PIPE_REGS >= 0 ? 0 : NUM_PIPE_REGS * 44)] pip_tag;
	assign pip_tag[(NUM_PIPE_REGS >= 0 ? 0 : NUM_PIPE_REGS) * 44+:44] = in_tag_i;
	assign out_tag_o = pip_tag[44 * (NUM_PIPE_REGS >= 0 ? (NUM_PIPE_REGS >= 0 ? (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1) - ((NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS) - 1) : (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1)) : NUM_PIPE_REGS - (NUM_PIPE_REGS >= 0 ? (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1) - ((NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS) - 1) : (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1)))+:44 * (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)];
	genvar _gv_i_73;
	generate
		for (_gv_i_73 = 0; _gv_i_73 < NUM_PIPE_REGS; _gv_i_73 = _gv_i_73 + 1) begin : gen_tag_pip
			localparam i = _gv_i_73;
			edff_A843A tag_reg(
				.q_o(pip_tag[(NUM_PIPE_REGS >= 0 ? i + 1 : NUM_PIPE_REGS - (i + 1)) * 44+:44]),
				.d_i(pip_tag[(NUM_PIPE_REGS >= 0 ? i : NUM_PIPE_REGS - i) * 44+:44]),
				.e_i(reg_enable[i]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
		end
	endgenerate
	localparam NUM_INP_REGS = (PIPE_CONFIG == 2'd0 ? NUM_PIPE_REGS : (PIPE_CONFIG == 2'd3 ? (NUM_PIPE_REGS + 1) / 3 : 0));
	localparam NUM_MID_REGS = (PIPE_CONFIG == 2'd2 ? NUM_PIPE_REGS : (PIPE_CONFIG == 2'd3 ? (NUM_PIPE_REGS + 2) / 3 : 0));
	localparam NUM_OUT_REGS = (PIPE_CONFIG == 2'd1 ? NUM_PIPE_REGS : (PIPE_CONFIG == 2'd3 ? NUM_PIPE_REGS / 3 : 0));
	wire [(0 >= NUM_INP_REGS ? ((1 - NUM_INP_REGS) * 69) + ((NUM_INP_REGS * 69) - 1) : ((NUM_INP_REGS + 1) * 69) - 1):(0 >= NUM_INP_REGS ? NUM_INP_REGS * 69 : 0)] input_pipe;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 69) + 68-:64] = operands_i;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 69) + 4-:3] = rnd_mode_i;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 69) + 1] = op_i;
	assign input_pipe[(0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 69] = op_mod_i;
	genvar _gv_i_74;
	generate
		for (_gv_i_74 = 0; _gv_i_74 < NUM_INP_REGS; _gv_i_74 = _gv_i_74 + 1) begin : gen_input_pipeline
			localparam i = _gv_i_74;
			edff_04A19 input_reg(
				.q_o(input_pipe[(0 >= NUM_INP_REGS ? i + 1 : NUM_INP_REGS - (i + 1)) * 69+:69]),
				.d_i(input_pipe[(0 >= NUM_INP_REGS ? i : NUM_INP_REGS - i) * 69+:69]),
				.e_i(reg_enable[i]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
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
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.reg_enable_i(mid_reg_enable),
		.up_valid_i(inp_lane_fp),
		.operands_i(operands_q),
		.do_subtract_i(op_mod_q),
		.rnd_mode_i(rnd_mode_q),
		.result_o(fp_result),
		.status_o(fp_status),
		.down_valid_o(fp_valid)
	);
	zvt_pe_adder_int_lane #(.NUM_MID_REGS(NUM_MID_REGS)) u_int_lane(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.reg_enable_i(mid_reg_enable),
		.up_valid_i(inp_lane_int),
		.operands_i(operands_q),
		.do_subtract_i(op_mod_q),
		.result_o(int_result),
		.status_o(int_status),
		.down_valid_o(int_valid)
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
				.q_o(output_pipe[(0 >= NUM_OUT_REGS ? i + 1 : NUM_OUT_REGS - (i + 1)) * 37+:37]),
				.d_i(output_pipe[(0 >= NUM_OUT_REGS ? i : NUM_OUT_REGS - i) * 37+:37]),
				.e_i(out_reg_enable[i]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
		end
	endgenerate
	assign result_o = output_pipe[((0 >= NUM_OUT_REGS ? NUM_OUT_REGS : NUM_OUT_REGS - NUM_OUT_REGS) * 37) + 36-:32];
	assign status_o = output_pipe[((0 >= NUM_OUT_REGS ? NUM_OUT_REGS : NUM_OUT_REGS - NUM_OUT_REGS) * 37) + 4-:5];
	initial _sv2v_0 = 0;
endmodule
