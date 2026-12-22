// 每个计算块包含乘法与加法路径。沿 mulbulk 看部分积，沿 adder 看累加和规格化。
// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_pe_block.sv
// 直接子实例  zvt_pe_mulbulk_5717B_3B701 ×1   zvt_pe_mulbulk ×1   handshake_ff_7FB7A_FA603 ×1   zvt_pe_adder_7ADD0 ×1   zvt_pe_adder ×1
// CoralNPU M4 | zvt_pe_block | SV → Verilog
module zvt_pe_block (
	clk,
	rst_n,
	blkCmdVld,
	blkCmd,
	blkCmdRdy,
	mulbulkTagOutVld,
	mulbulkTagOut,
	readMtIdx,
	readSubIdx,
	readData,
	readPc,
	writePc,
	writeEn,
	writeMtIdx,
	writeSubIdx,
	writeData,
	fpexpVld,
	fpexp,
	fpexpRdy,
	blkRtVld,
	blkRtInfo,
	flush,
	busy
);
	reg _sv2v_0;
	parameter MULBULKPIPENUM = 3;
	parameter ADDERPIPENUM = 3;
	parameter BLKID = 2'b00;
	input wire clk;
	input wire rst_n;
	input wire blkCmdVld;
	localparam [31:0] fpnew_pkg_NUM_FP_FORMATS = 5;
	localparam [31:0] fpnew_pkg_FP_FORMAT_BITS = 3;
	localparam [31:0] fpnew_pkg_NUM_INT_FORMATS = 4;
	localparam [31:0] fpnew_pkg_INT_FORMAT_BITS = 2;
	input wire [414:0] blkCmd;
	output wire blkCmdRdy;
	output wire [ADDERPIPENUM:1] mulbulkTagOutVld;
	output wire [(ADDERPIPENUM >= 1 ? (ADDERPIPENUM * 49) + 48 : ((2 - ADDERPIPENUM) * 49) + ((ADDERPIPENUM * 49) - 1)):(ADDERPIPENUM >= 1 ? 49 : ADDERPIPENUM * 49)] mulbulkTagOut;
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	output reg [(sv2v_cast_32_signed((1 * 16) / 4) * 4) - 1:0] readMtIdx;
	output reg [(sv2v_cast_32_signed((1 * 16) / 4) * 4) - 1:0] readSubIdx;
	input wire [(sv2v_cast_32_signed((1 * 16) / 4) * 128) - 1:0] readData;
	output wire [31:0] readPc;
	output reg [31:0] writePc;
	output reg [(sv2v_cast_32_signed((1 * 16) / 4) * 16) - 1:0] writeEn;
	output reg [(sv2v_cast_32_signed((1 * 16) / 4) * 4) - 1:0] writeMtIdx;
	output reg [(sv2v_cast_32_signed((1 * 16) / 4) * 4) - 1:0] writeSubIdx;
	output reg [(sv2v_cast_32_signed((1 * 16) / 4) * 128) - 1:0] writeData;
	output wire fpexpVld;
	output reg [4:0] fpexp;
	input wire fpexpRdy;
	output wire blkRtVld;
	output wire [40:0] blkRtInfo;
	input wire flush;
	output wire busy;
	wire [48:0] mulbulkTagIn;
	wire [63:0] maskIn;
	wire [(MULBULKPIPENUM >= 1 ? (16 * MULBULKPIPENUM) + 0 : (16 * (2 - MULBULKPIPENUM)) + (MULBULKPIPENUM - 1)):(MULBULKPIPENUM >= 1 ? 1 : MULBULKPIPENUM + 0)] mulbulkOutVld;
	wire mulbulkResVld;
	reg [629:0] mulbulkRes;
	wire mulbulkResRdy;
	wire [(MULBULKPIPENUM >= 1 ? (MULBULKPIPENUM * 49) + 48 : ((2 - MULBULKPIPENUM) * 49) + ((MULBULKPIPENUM * 49) - 1)):(MULBULKPIPENUM >= 1 ? 49 : MULBULKPIPENUM * 49)] mulbulkTagPipe;
	wire [79:0] mulbulkResStatus;
	wire mulbulkBusy;
	assign mulbulkTagIn[48-:32] = blkCmd[414-:32];
	function automatic [2:0] sv2v_cast_5D882;
		input reg [2:0] inp;
		sv2v_cast_5D882 = inp;
	endfunction
	assign mulbulkTagIn[16-:3] = ((blkCmd[307-:2] == 2'd0) && (blkCmd[304-:3] != sv2v_cast_5D882('d0)) ? 3'b101 : blkCmd[310-:3]);
	assign mulbulkTagIn[13-:2] = blkCmd[307-:2];
	assign mulbulkTagIn[11-:3] = blkCmd[299-:3];
	assign mulbulkTagIn[8-:2] = blkCmd[296-:2];
	assign mulbulkTagIn[6-:4] = blkCmd[294-:4];
	assign mulbulkTagIn[2-:2] = blkCmd[290-:2];
	assign mulbulkTagIn[0] = blkCmd[288];
	genvar _gv_i_79;
	generate
		for (_gv_i_79 = 0; _gv_i_79 < 2; _gv_i_79 = _gv_i_79 + 1) begin : mul_bulk_row
			localparam i = _gv_i_79;
			genvar _gv_j_27;
			for (_gv_j_27 = 0; _gv_j_27 < 8; _gv_j_27 = _gv_j_27 + 1) begin : mul_bulk_col
				localparam j = _gv_j_27;
				assign maskIn[((i * 8) + j) * 4+:4] = blkCmd[311 + (i * 4)+:4] & blkCmd[0 + (j * 4)+:4];
				if ((i == 0) & (j == 0)) begin : genblk1
					wire [32:1] sv2v_tmp_peMulBulk_result;
					always @(*) mulbulkRes[118 + (((i * 8) + j) * 32)+:32] = sv2v_tmp_peMulBulk_result;

  // peMulBulk  |  根据数据格式选择整数或浮点乘法通路，生成供后级加法使用的部分积
					zvt_pe_mulbulk_5717B_3B701 #(
						.TAG_TYPE_fpnew_pkg_FP_FORMAT_BITS(fpnew_pkg_FP_FORMAT_BITS),
						.TAG_TYPE_fpnew_pkg_INT_FORMAT_BITS(fpnew_pkg_INT_FORMAT_BITS),
						.FP_FMT_CONFIG(5'b10001),
						.INT_FMT_CONFIG(2'b11),
						.NUM_PIPE_REGS(MULBULKPIPENUM),
						.PIPE_CONFIG(2'd3),
						.REMV_PIPE_BUBBLE(1)
					) peMulBulk(
						.clk(clk),
						.rst_n(rst_n),
						.operands({blkCmd[32 + (j * 32)+:32], blkCmd[319 + (i * 32)+:32]}),
						.rnd_mode(blkCmd[310-:3]),
						.op(blkCmd[307-:2]),
						.op_mod(blkCmd[305]),
						.fsrc_fmt(blkCmd[304-:3]),
						.isrc_fmt(blkCmd[301-:2]),
						.fdst_fmt(blkCmd[299-:3]),
						.idst_fmt(blkCmd[296-:2]),
						.in_tag(mulbulkTagIn),
						.mask(maskIn[((i * 8) + j) * 4+:4]),
						.in_valid(blkCmdVld && |maskIn[((i * 8) + j) * 4+:4]),
						.in_ready(blkCmdRdy),
						.flush(flush),
						.result(sv2v_tmp_peMulBulk_result),
						.status(mulbulkResStatus[((i * 8) + j) * 5+:5]),
						.out_tag(mulbulkTagPipe),
						.out_valid(mulbulkOutVld[(MULBULKPIPENUM >= 1 ? 1 : MULBULKPIPENUM) + (((i * 8) + j) * (MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 2 - MULBULKPIPENUM))+:(MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 2 - MULBULKPIPENUM)]),
						.out_ready(mulbulkResRdy),
						.busy(mulbulkBusy)
					);
				end
				else begin : genblk1
					localparam [0:0] sv2v_uu_peMulBulk_ext_in_tag_0 = 1'sb0;
					wire [32:1] sv2v_tmp_peMulBulk_result;
					always @(*) mulbulkRes[118 + (((i * 8) + j) * 32)+:32] = sv2v_tmp_peMulBulk_result;

  // peMulBulk  |  根据数据格式选择整数或浮点乘法通路，生成供后级加法使用的部分积
					zvt_pe_mulbulk #(
						.FP_FMT_CONFIG(5'b10001),
						.INT_FMT_CONFIG(2'b11),
						.NUM_PIPE_REGS(MULBULKPIPENUM),
						.PIPE_CONFIG(2'd3),
						.REMV_PIPE_BUBBLE(1)
					) peMulBulk(
						.clk(clk),
						.rst_n(rst_n),
						.operands({blkCmd[32 + (j * 32)+:32], blkCmd[319 + (i * 32)+:32]}),
						.rnd_mode(blkCmd[310-:3]),
						.op(blkCmd[307-:2]),
						.op_mod(blkCmd[305]),
						.fsrc_fmt(blkCmd[304-:3]),
						.isrc_fmt(blkCmd[301-:2]),
						.fdst_fmt(blkCmd[299-:3]),
						.idst_fmt(blkCmd[296-:2]),
						.in_tag(sv2v_uu_peMulBulk_ext_in_tag_0),
						.mask(maskIn[((i * 8) + j) * 4+:4]),
						.in_valid(blkCmdVld && |maskIn[((i * 8) + j) * 4+:4]),
						.in_ready(),
						.flush(flush),
						.result(sv2v_tmp_peMulBulk_result),
						.status(mulbulkResStatus[((i * 8) + j) * 5+:5]),
						.out_tag(),
						.out_valid(mulbulkOutVld[(MULBULKPIPENUM >= 1 ? 1 : MULBULKPIPENUM) + (((i * 8) + j) * (MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 2 - MULBULKPIPENUM))+:(MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 2 - MULBULKPIPENUM)]),
						.out_ready(mulbulkResRdy),
						.busy()
					);
				end
				wire [4:1] sv2v_tmp_9C9A4;
				assign sv2v_tmp_9C9A4 = {4 {mulbulkOutVld[(((i * 8) + j) * (MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 2 - MULBULKPIPENUM)) + (MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 1 - (MULBULKPIPENUM - MULBULKPIPENUM))]}};
				always @(*) mulbulkRes[54 + (((i * 8) + j) * 4)+:4] = sv2v_tmp_9C9A4;
			end
		end
	endgenerate
	wire [49:1] sv2v_tmp_AC44C;
	assign sv2v_tmp_AC44C = mulbulkTagPipe[0 + ((MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 1 - (MULBULKPIPENUM - MULBULKPIPENUM)) * 49)+:49];
	always @(*) mulbulkRes[48-:49] = sv2v_tmp_AC44C;
	assign mulbulkResVld = mulbulkOutVld[0 + (MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 1 - (MULBULKPIPENUM - MULBULKPIPENUM))];
	always @(*) begin
		if (_sv2v_0)
			;
		mulbulkRes[53-:5] = 'b0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 2; i = i + 1)
				begin : sv2v_autoblock_2
					reg signed [31:0] j;
					for (j = 0; j < 8; j = j + 1)
						begin
							mulbulkRes[51] = mulbulkRes[51] | (mulbulkOutVld[(((i * 8) + j) * (MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 2 - MULBULKPIPENUM)) + (MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 1 - (MULBULKPIPENUM - MULBULKPIPENUM))] & mulbulkResStatus[(((i * 8) + j) * 5) + 2]);
							mulbulkRes[53] = mulbulkRes[53] | (mulbulkOutVld[(((i * 8) + j) * (MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 2 - MULBULKPIPENUM)) + (MULBULKPIPENUM >= 1 ? MULBULKPIPENUM : 1 - (MULBULKPIPENUM - MULBULKPIPENUM))] & mulbulkResStatus[(((i * 8) + j) * 5) + 4]);
						end
				end
		end
	end
	genvar _gv_i_80;
	generate
		for (_gv_i_80 = 1; _gv_i_80 <= ADDERPIPENUM; _gv_i_80 = _gv_i_80 + 1) begin : genblk2
			localparam i = _gv_i_80;
			assign mulbulkTagOutVld[i] = mulbulkOutVld[0 + (MULBULKPIPENUM >= 1 ? i : 1 - (i - MULBULKPIPENUM))];
			assign mulbulkTagOut[0 + ((ADDERPIPENUM >= 1 ? i : 1 - (i - ADDERPIPENUM)) * 49)+:49] = mulbulkTagPipe[0 + ((MULBULKPIPENUM >= 1 ? i : 1 - (i - MULBULKPIPENUM)) * 49)+:49];
		end
	endgenerate
	wire mulbulkCmdVld;
	wire [629:0] mulbulkCmd;
	wire mulbulkCmdRdy;
	handshake_ff_7FB7A_FA603 #(
		.T_fpnew_pkg_FP_FORMAT_BITS(fpnew_pkg_FP_FORMAT_BITS),
		.T_fpnew_pkg_INT_FORMAT_BITS(fpnew_pkg_INT_FORMAT_BITS)
	) mulbulkPipe(
		.indata(mulbulkRes),
		.invalid(mulbulkResVld),
		.inready(mulbulkResRdy),
		.outdata(mulbulkCmd),
		.outvalid(mulbulkCmdVld),
		.outready(mulbulkCmdRdy),
		.c(flush),
		.clk(clk),
		.rst_n(rst_n)
	);
	wire [43:0] adderTagIn;
	wire adderRdy;
	wire [(ADDERPIPENUM >= 1 ? (16 * ADDERPIPENUM) + 0 : (16 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)):(ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0)] adderOutVld;
	wire [15:0] adderResVld;
	wire adderResRdy;
	wire [511:0] adderRes;
	wire [79:0] adderStatus;
	wire [(ADDERPIPENUM >= 1 ? (ADDERPIPENUM * 44) + 43 : ((2 - ADDERPIPENUM) * 44) + ((ADDERPIPENUM * 44) - 1)):(ADDERPIPENUM >= 1 ? 44 : ADDERPIPENUM * 44)] adderTagOut;
	wire [43:0] adderResTag;
	wire adderBusy;
	assign mulbulkCmdRdy = adderRdy;
	assign readPc = mulbulkCmd[48-:32];
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		if (mulbulkCmdVld) begin : sv2v_autoblock_3
			reg signed [31:0] i;
			for (i = 0; i < 1; i = i + 1)
				begin : SubtileRow
					begin : sv2v_autoblock_4
						reg signed [31:0] j;
						for (j = 0; j < 2; j = j + 1)
							begin : SubtileCol
								readMtIdx[((4 * i) + (2 * j)) * 4+:4] = {mulbulkCmd[6:5], BLKID[1], 1'b0};
								readMtIdx[((4 * i) + ((2 * j) + 1)) * 4+:4] = {mulbulkCmd[6:5], BLKID[1], 1'b1};
								readSubIdx[((4 * i) + (2 * j)) * 4+:4] = sv2v_cast_4(((2 * BLKID[0]) + (((1 * mulbulkCmd[2-:2]) + i) * 4)) + j);
								readSubIdx[((4 * i) + ((2 * j) + 1)) * 4+:4] = sv2v_cast_4(((2 * BLKID[0]) + (((1 * mulbulkCmd[2-:2]) + i) * 4)) + j);
							end
					end
				end
		end
		else begin
			readMtIdx = 'b0;
			readSubIdx = 'b0;
		end
	end
	reg [511:0] operands;
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_5
			reg signed [31:0] i;
			for (i = 0; i < 2; i = i + 1)
				begin : blkRow
					begin : sv2v_autoblock_6
						reg signed [31:0] j;
						for (j = 0; j < 8; j = j + 1)
							begin : blkCol
								operands[((i * 8) + j) * 32+:32] = readData[(((4 * (i / 2)) + (j / 2)) * 128) + (32 * {i[0], j[0]})+:32];
							end
					end
				end
		end
	end
	assign adderTagIn[43-:32] = mulbulkCmd[48-:32];
	assign adderTagIn[11-:5] = mulbulkCmd[53-:5];
	assign adderTagIn[6-:4] = mulbulkCmd[6-:4];
	assign adderTagIn[2-:2] = mulbulkCmd[2-:2];
	assign adderTagIn[0] = mulbulkCmd[0];
	genvar _gv_i_81;
	generate
		for (_gv_i_81 = 0; _gv_i_81 < 2; _gv_i_81 = _gv_i_81 + 1) begin : adderRow
			localparam i = _gv_i_81;
			genvar _gv_j_28;
			for (_gv_j_28 = 0; _gv_j_28 < 8; _gv_j_28 = _gv_j_28 + 1) begin : adderCol
				localparam j = _gv_j_28;
				if ((i == 0) & (j == 0)) begin : genblk1
					localparam [0:0] sv2v_uu_peAdder_ext_op_mod_0 = 1'sb0;

  // peAdder  |  汇总部分积与累加值
					zvt_pe_adder_7ADD0 #(
						.NUM_PIPE_REGS(ADDERPIPENUM),
						.PIPE_CONFIG(2'd3),
						.REMV_PIPE_BUBBLE(1)
					) peAdder(
						.clk(clk),
						.rst_n(rst_n),
						.operands({operands[((i * 8) + j) * 32+:32], mulbulkCmd[118 + (((i * 8) + j) * 32)+:32]}),
						.rnd_mode(mulbulkCmd[16-:3]),
						.op_mod(sv2v_uu_peAdder_ext_op_mod_0),
						.op(mulbulkCmd[13-:2] == 2'd0),
						.in_tag(adderTagIn),
						.in_valid(mulbulkCmdVld & (&mulbulkCmd[54 + (((i * 8) + j) * 4)+:4])),
						.in_ready(adderRdy),
						.flush(flush),
						.result(adderRes[((i * 8) + j) * 32+:32]),
						.status(adderStatus[((i * 8) + j) * 5+:5]),
						.out_tag(adderTagOut),
						.out_valid(adderOutVld[(ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM) + (((i * 8) + j) * (ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM))+:(ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM)]),
						.out_ready(adderResRdy),
						.busy(adderBusy)
					);
				end
				else begin : genblk1
					localparam [0:0] sv2v_uu_peAdder_ext_op_mod_0 = 1'sb0;
					localparam [0:0] sv2v_uu_peAdder_ext_in_tag_0 = 1'sb0;

  // peAdder  |  汇总部分积与累加值
					zvt_pe_adder #(
						.NUM_PIPE_REGS(ADDERPIPENUM),
						.PIPE_CONFIG(2'd3),
						.REMV_PIPE_BUBBLE(1)
					) peAdder(
						.clk(clk),
						.rst_n(rst_n),
						.operands({operands[((i * 8) + j) * 32+:32], mulbulkCmd[118 + (((i * 8) + j) * 32)+:32]}),
						.rnd_mode(mulbulkCmd[16-:3]),
						.op_mod(sv2v_uu_peAdder_ext_op_mod_0),
						.op(mulbulkCmd[13-:2] == 2'd0),
						.in_tag(sv2v_uu_peAdder_ext_in_tag_0),
						.in_valid(mulbulkCmdVld & (&mulbulkCmd[54 + (((i * 8) + j) * 4)+:4])),
						.in_ready(),
						.flush(flush),
						.result(adderRes[((i * 8) + j) * 32+:32]),
						.status(adderStatus[((i * 8) + j) * 5+:5]),
						.out_tag(),
						.out_valid(adderOutVld[(ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM) + (((i * 8) + j) * (ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM))+:(ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM)]),
						.out_ready(adderResRdy),
						.busy()
					);
				end
			end
		end
	endgenerate
	genvar _gv_i_82;
	generate
		for (_gv_i_82 = 0; _gv_i_82 < 2; _gv_i_82 = _gv_i_82 + 1) begin : gen_res_vld_i
			localparam i = _gv_i_82;
			genvar _gv_j_29;
			for (_gv_j_29 = 0; _gv_j_29 < 8; _gv_j_29 = _gv_j_29 + 1) begin : gen_res_vld_j
				localparam j = _gv_j_29;
				assign adderResVld[(i * 8) + j] = adderOutVld[(((i * 8) + j) * (ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM)) + (ADDERPIPENUM >= 1 ? ADDERPIPENUM : 1 - (ADDERPIPENUM - ADDERPIPENUM))];
			end
		end
	endgenerate
	assign adderResTag = adderTagOut[(ADDERPIPENUM >= 1 ? ADDERPIPENUM : 1 - (ADDERPIPENUM - ADDERPIPENUM)) * 44+:44];
	always @(*) begin
		if (_sv2v_0)
			;
		fpexp = 'b0;
		fpexp[2] = adderResTag[9];
		fpexp[4] = adderResTag[11];
		begin : sv2v_autoblock_7
			reg signed [31:0] i;
			for (i = 0; i < 2; i = i + 1)
				begin : sv2v_autoblock_8
					reg signed [31:0] j;
					for (j = 0; j < 8; j = j + 1)
						begin
							fpexp[2] = fpexp[2] | (adderResVld[(i * 8) + j] & adderStatus[(((i * 8) + j) * 5) + 2]);
							fpexp[4] = fpexp[4] | (adderResVld[(i * 8) + j] & adderStatus[(((i * 8) + j) * 5) + 4]);
						end
				end
		end
	end
	assign fpexpVld = |fpexp;
	assign adderResRdy = !fpexpVld || fpexpRdy;
	always @(*) begin
		if (_sv2v_0)
			;
		writePc = adderResTag[43-:32];
		writeEn = 'b0;
		writeMtIdx = 'b0;
		writeSubIdx = 'b0;
		writeData = 'b0;
		begin : sv2v_autoblock_9
			reg signed [31:0] i;
			for (i = 0; i < 2; i = i + 1)
				begin : sv2v_autoblock_10
					reg signed [31:0] j;
					for (j = 0; j < 8; j = j + 1)
						begin
							writeMtIdx[((4 * (i / 2)) + (j / 2)) * 4+:4] = {adderResTag[6:5], BLKID[1], j[1]};
							writeSubIdx[((4 * (i / 2)) + (j / 2)) * 4+:4] = ((4'sd2 * BLKID[0]) + (4 * ((1 * adderResTag[2-:2]) + (i / 2)))) + (j / 4);
							writeEn[(((4 * (i / 2)) + (j / 2)) * 16) + ({i[0], j[0]} * 4)+:4] = {4 {adderResVld[(i * 8) + j] && adderResRdy}};
							writeData[(((4 * (i / 2)) + (j / 2)) * 128) + ({i[0], j[0]} * 32)+:32] = adderRes[((i * 8) + j) * 32+:32];
						end
				end
		end
	end
	assign blkRtVld = adderResVld[0] && adderResTag[0];
	assign blkRtInfo[40-:32] = (adderResVld[0] ? adderResTag[43-:32] : 'b0);
	assign blkRtInfo[8-:4] = (adderResVld[0] ? adderResTag[6-:4] : 'b0);
	assign blkRtInfo[4-:5] = (adderResVld[0] ? fpexp : 'b0);
	assign busy = (mulbulkBusy || mulbulkCmdVld) || adderBusy;
	initial _sv2v_0 = 0;
endmodule
