// 根据数据格式选择整数或浮点乘法通路，生成供后级加法使用的部分积。
// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_pe_mulbulk.sv
// 直接子实例  6 个，按下方实例名查找
// CoralNPU M4 | zvt_pe_mulbulk_5717B_3B701 | SV → Verilog
module zvt_pe_mulbulk_5717B_3B701 (
	clk,
	rst_n,
	operands,
	rnd_mode,
	op,
	op_mod,
	fsrc_fmt,
	isrc_fmt,
	fdst_fmt,
	idst_fmt,
	in_tag,
	mask,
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
	parameter [31:0] TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS = 0;
	parameter [31:0] TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS = 0;
	reg _sv2v_0;
	localparam [31:0] fpnew_pkg_NUM_FP_FORMATS = 5;
	parameter [0:4] FP_FMT_CONFIG = 5'b10001;
	parameter [1:0] INT_FMT_CONFIG = 2'b11;
	parameter [31:0] NUM_PIPE_REGS = 32'b00000000000000000000000000000000;
	parameter [1:0] PIPE_CONFIG = 2'd0;
	parameter REMV_PIPE_BUBBLE = 0;
	localparam [31:0] WIDTH = 32'd32;
	input wire clk;
	input wire rst_n;
	input wire [63:0] operands;
	input wire [2:0] rnd_mode;
	input wire [1:0] op;
	input wire op_mod;
	localparam [31:0] fpnew_pkg_FP_FORMAT_BITS = 3;
	input wire [2:0] fsrc_fmt;
	localparam [31:0] fpnew_pkg_NUM_INT_FORMATS = 4;
	localparam [31:0] fpnew_pkg_INT_FORMAT_BITS = 2;
	input wire [1:0] isrc_fmt;
	input wire [2:0] fdst_fmt;
	input wire [1:0] idst_fmt;
	input wire [((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6:0] in_tag;
	input wire [3:0] mask;
	input wire in_valid;
	output wire in_ready;
	input wire flush;
	output wire [31:0] result;
	output wire [4:0] status;
	output wire [(NUM_PIPE_REGS >= 1 ? ((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? (NUM_PIPE_REGS * (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7)) + (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) : (NUM_PIPE_REGS * (1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6))) + (((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) + (1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6))) - 1)) : ((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((2 - NUM_PIPE_REGS) * (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7)) + ((NUM_PIPE_REGS * (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7)) - 1) : ((2 - NUM_PIPE_REGS) * (1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6))) + (((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) + (NUM_PIPE_REGS * (1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6)))) - 1))):(NUM_PIPE_REGS >= 1 ? ((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7 : (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) + (1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6))) : ((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? NUM_PIPE_REGS * (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7) : (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) + (NUM_PIPE_REGS * (1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6)))))] out_tag;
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
	wire [(NUM_PIPE_REGS >= 0 ? ((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((NUM_PIPE_REGS + 1) * (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7)) - 1 : ((NUM_PIPE_REGS + 1) * (1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6))) + (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 5)) : ((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((1 - NUM_PIPE_REGS) * (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7)) + ((NUM_PIPE_REGS * (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7)) - 1) : ((1 - NUM_PIPE_REGS) * (1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6))) + (((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) + (NUM_PIPE_REGS * (1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6)))) - 1))):(NUM_PIPE_REGS >= 0 ? ((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? 0 : ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) : ((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? NUM_PIPE_REGS * (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7) : (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) + (NUM_PIPE_REGS * (1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6)))))] pip_tag;
	assign pip_tag[((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? 0 : ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) + ((NUM_PIPE_REGS >= 0 ? 0 : NUM_PIPE_REGS) * ((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6)))+:((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6))] = in_tag;
	assign out_tag = pip_tag[((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? 0 : ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) + (((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6)) * (NUM_PIPE_REGS >= 0 ? (NUM_PIPE_REGS >= 0 ? (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1) - ((NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS) - 1) : (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1)) : NUM_PIPE_REGS - (NUM_PIPE_REGS >= 0 ? (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1) - ((NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS) - 1) : (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : (NUM_PIPE_REGS + (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)) - 1))))+:((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6)) * (NUM_PIPE_REGS >= 1 ? NUM_PIPE_REGS : 2 - NUM_PIPE_REGS)];
	genvar _gv_i_83;
	generate
		for (_gv_i_83 = 0; _gv_i_83 < NUM_PIPE_REGS; _gv_i_83 = _gv_i_83 + 1) begin : gen_tag_pip
			localparam i = _gv_i_83;
			edff_EA5AF_BE687 #(
				.T_TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS(TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS),
				.T_TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS(TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS)
			) tag_reg(
				.q(pip_tag[((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? 0 : ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) + ((NUM_PIPE_REGS >= 0 ? i + 1 : NUM_PIPE_REGS - (i + 1)) * ((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6)))+:((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6))]),
				.d(pip_tag[((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? 0 : ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) + ((NUM_PIPE_REGS >= 0 ? i : NUM_PIPE_REGS - i) * ((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6)))+:((((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6) >= 0 ? ((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 7 : 1 - (((37 + TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS) + TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS) + 6))]),
				.e(reg_enable[i]),
				.clk(clk),
				.rst_n(rst_n)
			);
		end
	endgenerate
	localparam NUM_INP_REGS = (PIPE_CONFIG == 2'd0 ? NUM_PIPE_REGS : (PIPE_CONFIG == 2'd3 ? (NUM_PIPE_REGS + 1) / 3 : 0));
	localparam NUM_MID_REGS = (PIPE_CONFIG == 2'd2 ? NUM_PIPE_REGS : (PIPE_CONFIG == 2'd3 ? (NUM_PIPE_REGS + 2) / 3 : 0));
	localparam NUM_OUT_REGS = (PIPE_CONFIG == 2'd1 ? NUM_PIPE_REGS : (PIPE_CONFIG == 2'd3 ? NUM_PIPE_REGS / 3 : 0));
	wire [(0 >= NUM_INP_REGS ? ((1 - NUM_INP_REGS) * 84) + ((NUM_INP_REGS * 84) - 1) : ((NUM_INP_REGS + 1) * 84) - 1):(0 >= NUM_INP_REGS ? NUM_INP_REGS * 84 : 0)] input_pipe;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 84) + 83-:64] = operands;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 84) + 19-:4] = mask;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 84) + 15-:3] = rnd_mode;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 84) + 12-:2] = op;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 84) + 10] = op_mod;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 84) + 9-:3] = fsrc_fmt;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 84) + 6-:2] = isrc_fmt;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 84) + 4-:3] = fdst_fmt;
	assign input_pipe[((0 >= NUM_INP_REGS ? 0 : NUM_INP_REGS) * 84) + 1-:fpnew_pkg_INT_FORMAT_BITS] = idst_fmt;
	genvar _gv_i_84;
	generate
		for (_gv_i_84 = 0; _gv_i_84 < NUM_INP_REGS; _gv_i_84 = _gv_i_84 + 1) begin : gen_input_pipeline
			localparam i = _gv_i_84;
			edff_14203_B75AB #(
				.T_WIDTH(WIDTH),
				.T_fpnew_pkg_FP_FORMAT_BITS(fpnew_pkg_FP_FORMAT_BITS),
				.T_fpnew_pkg_INT_FORMAT_BITS(fpnew_pkg_INT_FORMAT_BITS)
			) input_reg(
				.q(input_pipe[(0 >= NUM_INP_REGS ? i + 1 : NUM_INP_REGS - (i + 1)) * 84+:84]),
				.d(input_pipe[(0 >= NUM_INP_REGS ? i : NUM_INP_REGS - i) * 84+:84]),
				.e(reg_enable[i]),
				.clk(clk),
				.rst_n(rst_n)
			);
		end
	endgenerate
	wire [63:0] operands_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 84) + 83-:64];
	wire [3:0] mask_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 84) + 19-:4];
	wire [2:0] rnd_mode_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 84) + 15-:3];
	wire [1:0] op_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 84) + 12-:2];
	wire op_mod_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 84) + 10];
	wire [2:0] fsrc_fmt_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 84) + 9-:3];
	wire [1:0] isrc_fmt_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 84) + 6-:2];
	wire [2:0] fdst_fmt_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 84) + 4-:3];
	wire [1:0] idst_fmt_q = input_pipe[((0 >= NUM_INP_REGS ? NUM_INP_REGS : NUM_INP_REGS - NUM_INP_REGS) * 84) + 1-:fpnew_pkg_INT_FORMAT_BITS];
	wire inp_lane_fp;
	wire inp_lane_int;
	assign inp_lane_fp = op_q == 2'd0;
	assign inp_lane_int = (op_q == 2'd1) || (op_q == 2'd2);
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
	zvt_pe_mulbulk_fp_lane #(
		.FP_FMT_CONFIG(FP_FMT_CONFIG),
		.NUM_MID_REGS(NUM_MID_REGS)
	) u_float_lane(
		.clk(clk),
		.rst_n(rst_n),
		.reg_enable(mid_reg_enable),
		.up_valid(inp_lane_fp),
		.operands(operands_q),
		.rnd_mode(rnd_mode_q),
		.mask(mask_q),
		.src_fmt(fsrc_fmt_q),
		.dst_fmt(fdst_fmt_q),
		.result(fp_result),
		.status(fp_status),
		.down_valid(fp_valid)
	);
	zvt_pe_mulbulk_int_lane #(
		.WIDTH(WIDTH),
		.INT_FMT_CONFIG(INT_FMT_CONFIG),
		.NUM_MID_REGS(NUM_MID_REGS)
	) u_int_lane(
		.clk(clk),
		.rst_n(rst_n),
		.reg_enable(mid_reg_enable),
		.up_valid(inp_lane_int),
		.operand_signed({op_mod_q, op_q == 2'd1}),
		.operands(operands_q),
		.mask(mask_q),
		.src_fmt(isrc_fmt_q),
		.dst_fmt(idst_fmt_q),
		.result(int_result),
		.status(int_status),
		.down_valid(int_valid)
	);
	localparam OUT_REG_START = (NUM_OUT_REGS < 1 ? 0 : NUM_INP_REGS + NUM_MID_REGS);
	localparam NUM_OUT_REGS_OR_1 = (NUM_OUT_REGS < 1 ? 1 : NUM_OUT_REGS);
	wire [NUM_OUT_REGS_OR_1 - 1:0] out_reg_enable = reg_enable[OUT_REG_START+:NUM_OUT_REGS_OR_1];
	wire [(0 >= NUM_OUT_REGS ? ((1 - NUM_OUT_REGS) * 37) + ((NUM_OUT_REGS * 37) - 1) : ((NUM_OUT_REGS + 1) * 37) - 1):(0 >= NUM_OUT_REGS ? NUM_OUT_REGS * 37 : 0)] output_pipe;
	assign output_pipe[((0 >= NUM_OUT_REGS ? 0 : NUM_OUT_REGS) * 37) + 36-:32] = lanes_result;
	assign output_pipe[((0 >= NUM_OUT_REGS ? 0 : NUM_OUT_REGS) * 37) + 4-:5] = lanes_status;
	genvar _gv_i_85;
	generate
		for (_gv_i_85 = 0; _gv_i_85 < NUM_OUT_REGS; _gv_i_85 = _gv_i_85 + 1) begin : genblk3
			localparam i = _gv_i_85;
			edff_AF91E_FAAC3 #(.T_WIDTH(WIDTH)) output_reg(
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
