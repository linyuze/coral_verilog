// 把输入分配到并行计算块。观察计数器、输入有效位和分块写回地址如何对齐。
// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_pe_array.sv
// 直接子实例  16 个，按下方实例名查找
// CoralNPU M4 | zvt_pe_array | SV → Verilog
module zvt_pe_array (
	clk_i,
	rst_n_i,
	peCmdVld_i,
	peCmd_i,
	peCmdRdy_o,
	readMtIdx_o,
	readSubIdx_o,
	readData_i,
	readPc_o,
	writePc_o,
	writeEn_o,
	writeMtIdx_o,
	writeSubIdx_o,
	writeData_o,
	fpexpVld_o,
	fpexp_o,
	fpexpRdy_i,
	peRtVld_o,
	peRtInfo_o,
	flush_i,
	busy_o
);
	reg _sv2v_0;
	parameter MULBULKPIPENUM = 32'd3;
	parameter ADDERPIPENUM = 32'd3;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [3:0] peCmdVld_i;  // 输入 peCmdVld
	input wire [1487:0] peCmd_i;  // 输入 peCmd
	output wire [3:0] peCmdRdy_o;  // 输出 peCmdRdy
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;  // 输入 inp
		sv2v_cast_32_signed = inp;
	endfunction
	output wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] readMtIdx_o;  // 输出 readMtIdx
	output wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] readSubIdx_o;  // 输出 readSubIdx
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] readData_i;  // 输入 readData
	output wire [127:0] readPc_o;  // 输出 readPc
	output wire [127:0] writePc_o;  // 输出 writePc
	output wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 16) - 1:0] writeEn_o;  // 输出 writeEn
	output wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] writeMtIdx_o;  // 输出 writeMtIdx
	output wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] writeSubIdx_o;  // 输出 writeSubIdx
	output wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] writeData_o;  // 输出 writeData
	output reg fpexpVld_o;  // 输出 fpexpVld
	output reg [4:0] fpexp_o;  // 输出 fpexp
	input wire fpexpRdy_i;  // 输入 fpexpRdy
	output wire [3:0] peRtVld_o;  // 输出 peRtVld
	output wire [163:0] peRtInfo_o;  // 输出 peRtInfo
	input wire flush_i;  // 输入 冲刷
	output wire busy_o;  // 输出 忙
	wire [15:0] tailTm;
	wire [15:0] tailTmTmp;
	wire [15:0] tailTn;
	wire [15:0] tailTnTmp;
	reg [255:0] vaGroupLo;
	reg [255:0] vaGroupHi;
	reg [31:0] vaMaskLo;
	reg [31:0] vaMaskHi;
	reg [255:0] vbGroupLo;
	reg [255:0] vbGroupHi;
	reg [31:0] vbMaskLo;
	reg [31:0] vbMaskHi;
	barrel_shifter #(.DATA_WIDTH(16)) tm_tail(
		.din_i(16'b1111111111111111),
		.shift_amount_i(peCmd_i[295-:4]),
		.shift_mode_i(2'b00),
		.dout_o(tailTmTmp)
	);
	barrel_shifter #(.DATA_WIDTH(16)) tn_tail(
		.din_i(16'b1111111111111111),
		.shift_amount_i(peCmd_i[290-:4]),
		.shift_mode_i(2'b00),
		.dout_o(tailTnTmp)
	);
	assign tailTm = {16 {!peCmd_i[296]}} & tailTmTmp;
	assign tailTn = {16 {!peCmd_i[291]}} & tailTnTmp;
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 8; i = i + 1)
				begin
					vaMaskLo[i * 4+:4] = {4 {!tailTm[i]}};
					vbMaskLo[i * 4+:4] = {4 {!tailTn[i]}};
					vaMaskHi[i * 4+:4] = {4 {!tailTm[i + 8]}};
					vbMaskHi[i * 4+:4] = {4 {!tailTn[i + 8]}};
					case (peCmd_i[283-:3])
						3'd1:
							if (peCmd_i[286-:3] == 3'd1) begin
								vaMaskLo[i * 4+:4] = {2'b00, {2 {!tailTm[i]}}};
								vbMaskLo[i * 4+:4] = {2'b00, {2 {!tailTn[i]}}};
								vaMaskHi[i * 4+:4] = {2'b00, {2 {!tailTm[i + 8]}}};
								vbMaskHi[i * 4+:4] = {2'b00, {2 {!tailTn[i + 8]}}};
							end
						3'd0:
							if (peCmd_i[286-:3] == 3'd1) begin
								vaMaskLo[i * 4+:4] = {3'b000, !tailTm[i]};
								vbMaskLo[i * 4+:4] = {3'b000, !tailTn[i]};
								vaMaskHi[i * 4+:4] = {3'b000, !tailTm[i + 8]};
								vbMaskHi[i * 4+:4] = {3'b000, !tailTn[i + 8]};
							end
							else if (peCmd_i[286-:3] == 3'd2) begin
								vaMaskLo[i * 4+:4] = {2'b00, {2 {!tailTm[i]}}};
								vbMaskLo[i * 4+:4] = {2'b00, {2 {!tailTn[i]}}};
								vaMaskHi[i * 4+:4] = {2'b00, {2 {!tailTm[i + 8]}}};
								vbMaskHi[i * 4+:4] = {2'b00, {2 {!tailTn[i + 8]}}};
							end
							else if (peCmd_i[286-:3] == 3'd3) begin
								vaMaskLo[i * 4+:4] = {1'b0, {3 {!tailTm[i]}}};
								vbMaskLo[i * 4+:4] = {1'b0, {3 {!tailTn[i]}}};
								vaMaskHi[i * 4+:4] = {1'b0, {3 {!tailTm[i + 8]}}};
								vbMaskHi[i * 4+:4] = {1'b0, {3 {!tailTn[i + 8]}}};
							end
					endcase
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		case (peCmd_i[283-:3])
			3'd0: begin : sv2v_autoblock_2
				reg signed [31:0] i;
				for (i = 0; i < 8; i = i + 1)
					begin
						vaGroupLo[i * 32+:32] = {peCmd_i[1126 + (i * 8)+:8], peCmd_i[754 + (i * 8)+:8], peCmd_i[382 + (i * 8)+:8], peCmd_i[10 + (i * 8)+:8]};
						vbGroupLo[i * 32+:32] = {peCmd_i[1254 + (i * 8)+:8], peCmd_i[882 + (i * 8)+:8], peCmd_i[510 + (i * 8)+:8], peCmd_i[138 + (i * 8)+:8]};
						vaGroupHi[i * 32+:32] = {peCmd_i[1126 + ((i + 8) * 8)+:8], peCmd_i[754 + ((i + 8) * 8)+:8], peCmd_i[382 + ((i + 8) * 8)+:8], peCmd_i[10 + ((i + 8) * 8)+:8]};
						vbGroupHi[i * 32+:32] = {peCmd_i[1254 + ((i + 8) * 8)+:8], peCmd_i[882 + ((i + 8) * 8)+:8], peCmd_i[510 + ((i + 8) * 8)+:8], peCmd_i[138 + ((i + 8) * 8)+:8]};
					end
			end
			3'd1: begin : sv2v_autoblock_3
				reg signed [31:0] i;
				for (i = 0; i < 8; i = i + 1)
					begin
						vaGroupLo[i * 32+:32] = {peCmd_i[754 + (i * 16)+:16], peCmd_i[10 + (i * 16)+:16]};
						vbGroupLo[i * 32+:32] = {peCmd_i[882 + (i * 16)+:16], peCmd_i[138 + (i * 16)+:16]};
						vaGroupHi[i * 32+:32] = {peCmd_i[1126 + (i * 16)+:16], peCmd_i[382 + (i * 16)+:16]};
						vbGroupHi[i * 32+:32] = {peCmd_i[1254 + (i * 16)+:16], peCmd_i[510 + (i * 16)+:16]};
					end
			end
			default: begin
				vaGroupHi = {peCmd_i[1253-:128], peCmd_i[881-:128]};
				vaGroupLo = {peCmd_i[509-:128], peCmd_i[137-:128]};
				vbGroupHi = {peCmd_i[1381-:128], peCmd_i[1009-:128]};
				vbGroupLo = {peCmd_i[637-:128], peCmd_i[265-:128]};
			end
		endcase
	end
	wire [(ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)):(ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0)] mulbulkTagOutVld;
	localparam [31:0] fpnew_pkg_NUM_FP_FORMATS = 5;
	localparam [31:0] fpnew_pkg_FP_FORMAT_BITS = 3;
	localparam [31:0] fpnew_pkg_NUM_INT_FORMATS = 4;
	localparam [31:0] fpnew_pkg_INT_FORMAT_BITS = 2;
	wire [((ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)) >= (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) ? ((((ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)) - (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0)) + 1) * 49) + (((ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) * 49) - 1) : ((((ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) - (ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1))) + 1) * 49) + (((ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)) * 49) - 1)):((ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)) >= (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) ? (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) * 49 : (ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)) * 49)] mulbulkTagOut;
	reg hitRaw;
	wire canStart;
	wire [4:0] tmsub1;
	wire [4:0] tnsub1;
	wire [1:0] cnt;
	wire [1:0] cntMax00;
	wire [1:0] cntMax10;
	wire cntEn;
	wire cntCr;
	wire vaHiActive;
	wire vbHiActive;
	wire pipeLaEn;
	wire pipeHa0En;
	wire pipeHa1En;
	wire pipeLbEn;
	wire pipeHb0En;
	wire pipeHb1En;
	wire pipeLaVld;
	wire pipeHa0Vld;
	wire pipeHa1Vld;
	wire pipeLbVld;
	wire pipeHb0Vld;
	wire pipeHb1Vld;
	reg [126:0] vaInfoLo;
	reg [126:0] vaInfoHi;
	wire [126:0] vaInfoLoD1;
	wire [126:0] vaInfoHiD1;
	wire [126:0] vaInfoHiD2;
	wire [287:0] vbInfoLo;
	wire [287:0] vbInfoHi;
	wire [287:0] vbInfoLoD1;
	wire [287:0] vbInfoHiD1;
	wire [287:0] vbInfoHiD2;
	wire [3:0] blkCmdVld;
	wire [1659:0] blkCmd;
	wire [3:0] blkCmdRdy;
	always @(*) begin
		if (_sv2v_0)
			;
		hitRaw = 'b0;
		begin : sv2v_autoblock_4
			reg signed [31:0] i;
			for (i = 1; i <= ADDERPIPENUM; i = i + 1)
				hitRaw = hitRaw || ((((cnt == 'b0) && mulbulkTagOutVld[0 + (ADDERPIPENUM >= 1 ? i : 1 - (i - ADDERPIPENUM))]) && (mulbulkTagOut[(((ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)) >= (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) ? 0 + (ADDERPIPENUM >= 1 ? i : 1 - (i - ADDERPIPENUM)) : (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) - ((0 + (ADDERPIPENUM >= 1 ? i : 1 - (i - ADDERPIPENUM))) - (ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)))) * 49) + 6-:4] == peCmd_i[9-:4])) && (mulbulkTagOut[(((ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)) >= (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) ? 0 + (ADDERPIPENUM >= 1 ? i : 1 - (i - ADDERPIPENUM)) : (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) - ((0 + (ADDERPIPENUM >= 1 ? i : 1 - (i - ADDERPIPENUM))) - (ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)))) * 49) + 2-:2] == 'b0));
		end
	end
	assign canStart = (&peCmdVld_i[3:0] && peCmd_i[4]) && (peCmd_i[1119] & !hitRaw);
	assign peCmdRdy_o = {4 {canStart && cntCr}};
	cdffr_21D0E counter(
		.q_o(cnt),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(cntEn),
		.c_i(cntCr),
		.d_i(cnt + 2'd1)
	);
	assign tmsub1 = peCmd_i[305-:14] - 'd1;
	assign tnsub1 = peCmd_i[291-:5] - 'd1;
	assign cntMax00 = (tmsub1[3] ? 2'sd3 : tmsub1[2:1]);
	assign cntCr = cnt == cntMax00;
	assign cntEn = canStart && blkCmdRdy[0];
	assign vbHiActive = tnsub1[3];
	assign pipeLaEn = canStart & vbHiActive;
	assign pipeHb0En = canStart & vbHiActive;
	assign vaHiActive = tmsub1[3];
	assign cntMax10 = tmsub1[2:1];
	assign pipeHa0En = (canStart & vaHiActive) & (cnt <= cntMax10);
	assign pipeLbEn = canStart & vaHiActive;
	assign pipeHa1En = pipeHa0Vld & pipeHb0Vld;
	assign pipeHb1En = pipeHa0Vld & pipeHb0Vld;
	wire [32:1] sv2v_tmp_20D80;
	assign sv2v_tmp_20D80 = peCmd_i[371-:32];
	always @(*) vaInfoLo[126-:32] = sv2v_tmp_20D80;
	wire [32:1] sv2v_tmp_04282;
	assign sv2v_tmp_04282 = peCmd_i[371-:32];
	always @(*) vaInfoHi[126-:32] = sv2v_tmp_04282;
	wire [3:1] sv2v_tmp_EAF61;
	assign sv2v_tmp_EAF61 = peCmd_i[277-:3];
	always @(*) vaInfoLo[22-:3] = sv2v_tmp_EAF61;
	wire [3:1] sv2v_tmp_156A3;
	assign sv2v_tmp_156A3 = peCmd_i[277-:3];
	always @(*) vaInfoHi[22-:3] = sv2v_tmp_156A3;
	wire [4:1] sv2v_tmp_14865;
	assign sv2v_tmp_14865 = peCmd_i[9-:4];
	always @(*) vaInfoLo[6-:4] = sv2v_tmp_14865;
	wire [4:1] sv2v_tmp_26C67;
	assign sv2v_tmp_26C67 = peCmd_i[9-:4];
	always @(*) vaInfoHi[6-:4] = sv2v_tmp_26C67;
	wire [2:1] sv2v_tmp_94F5E;
	assign sv2v_tmp_94F5E = cnt;
	always @(*) vaInfoLo[2-:2] = sv2v_tmp_94F5E;
	wire [2:1] sv2v_tmp_C0A1C;
	assign sv2v_tmp_C0A1C = cnt;
	always @(*) vaInfoHi[2-:2] = sv2v_tmp_C0A1C;
	wire [1:1] sv2v_tmp_1102F;
	assign sv2v_tmp_1102F = cntCr;
	always @(*) vaInfoLo[0] = sv2v_tmp_1102F;
	wire [1:1] sv2v_tmp_57F4D;
	assign sv2v_tmp_57F4D = cntCr;
	always @(*) vaInfoHi[0] = sv2v_tmp_57F4D;
	localparam OPFVV = 3'b001;
	localparam OPIVV = 3'b000;
	function automatic [2:0] sv2v_cast_5D882;
		input reg [2:0] inp;  // 输入 inp
		sv2v_cast_5D882 = inp;
	endfunction
	function automatic [1:0] sv2v_cast_CDB06;
		input reg [1:0] inp;  // 输入 inp
		sv2v_cast_CDB06 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		vaInfoLo[19-:2] = 2'd1;
		vaInfoHi[19-:2] = 2'd1;
		vaInfoLo[17] = 'b0;
		vaInfoHi[17] = 'b0;
		vaInfoLo[16-:3] = sv2v_cast_5D882('d0);
		vaInfoHi[16-:3] = sv2v_cast_5D882('d0);
		vaInfoLo[13-:2] = sv2v_cast_CDB06(2);
		vaInfoHi[13-:2] = sv2v_cast_CDB06(2);
		vaInfoLo[11-:3] = sv2v_cast_5D882('d0);
		vaInfoHi[11-:3] = sv2v_cast_5D882('d0);
		vaInfoLo[8-:2] = sv2v_cast_CDB06(2);
		vaInfoHi[8-:2] = sv2v_cast_CDB06(2);
		case (peCmd_i[325-:3])
			OPIVV: begin
				vaInfoLo[19-:2] = (peCmd_i[5] ? 2'd1 : 2'd2);
				vaInfoHi[19-:2] = (peCmd_i[5] ? 2'd1 : 2'd2);
				vaInfoLo[17] = peCmd_i[308];
				vaInfoHi[17] = peCmd_i[308];
				vaInfoLo[13-:2] = (peCmd_i[283-:3] == 3'd1 ? sv2v_cast_CDB06(1) : sv2v_cast_CDB06(0));
				vaInfoHi[13-:2] = (peCmd_i[283-:3] == 3'd1 ? sv2v_cast_CDB06(1) : sv2v_cast_CDB06(0));
				vaInfoLo[8-:2] = sv2v_cast_CDB06(2);
				vaInfoHi[8-:2] = sv2v_cast_CDB06(2);
			end
			OPFVV: begin
				vaInfoLo[19-:2] = 2'd0;
				vaInfoHi[19-:2] = 2'd0;
				vaInfoLo[16-:3] = (peCmd_i[283-:3] == 3'd1 ? sv2v_cast_5D882('d4) : sv2v_cast_5D882('d0));
				vaInfoHi[16-:3] = (peCmd_i[283-:3] == 3'd1 ? sv2v_cast_5D882('d4) : sv2v_cast_5D882('d0));
				vaInfoLo[11-:3] = sv2v_cast_5D882('d0);
				vaInfoHi[11-:3] = sv2v_cast_5D882('d0);
			end
		endcase
	end
	localparam ROWS_PER_CNT = 2;
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_5
			reg signed [31:0] k;
			for (k = 0; k < ROWS_PER_CNT; k = k + 1)
				begin
					vaInfoLo[31 + (k * 32)+:32] = vaGroupLo[(k + (ROWS_PER_CNT * cnt)) * 32+:32];
					vaInfoLo[23 + (k * 4)+:4] = vaMaskLo[(k + (ROWS_PER_CNT * cnt)) * 4+:4];
					vaInfoHi[31 + (k * 32)+:32] = vaGroupHi[(k + (ROWS_PER_CNT * cnt)) * 32+:32];
					vaInfoHi[23 + (k * 4)+:4] = vaMaskHi[(k + (ROWS_PER_CNT * cnt)) * 4+:4];
				end
		end
	end
	assign vbInfoLo[287-:256] = vbGroupLo;
	assign vbInfoLo[31-:32] = vbMaskLo;
	assign vbInfoHi[287-:256] = vbGroupHi;
	assign vbInfoHi[31-:32] = vbMaskHi;
	dff regLaVld(
		.q_o(pipeLaVld),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.d_i(pipeLaEn)
	);
	dff regHa0Vld(
		.q_o(pipeHa0Vld),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.d_i(pipeHa0En)
	);
	dff regHa1Vld(
		.q_o(pipeHa1Vld),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.d_i(pipeHa1En)
	);
	dff regLbVld(
		.q_o(pipeLbVld),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.d_i(pipeLbEn)
	);
	dff regHb0Vld(
		.q_o(pipeHb0Vld),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.d_i(pipeHb0En)
	);
	dff regHb1Vld(
		.q_o(pipeHb1Vld),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.d_i(pipeHb1En)
	);
	edff_B6C8D_361DC #(
		.T_fpnew_pkg_FP_FORMAT_BITS(fpnew_pkg_FP_FORMAT_BITS),
		.T_fpnew_pkg_INT_FORMAT_BITS(fpnew_pkg_INT_FORMAT_BITS)
	) regLaData(
		.q_o(vaInfoLoD1),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(pipeLaEn),
		.d_i(vaInfoLo)
	);
	edff_B6C8D_361DC #(
		.T_fpnew_pkg_FP_FORMAT_BITS(fpnew_pkg_FP_FORMAT_BITS),
		.T_fpnew_pkg_INT_FORMAT_BITS(fpnew_pkg_INT_FORMAT_BITS)
	) regHa0Data(
		.q_o(vaInfoHiD1),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(pipeHa0En),
		.d_i(vaInfoHi)
	);
	edff_B6C8D_361DC #(
		.T_fpnew_pkg_FP_FORMAT_BITS(fpnew_pkg_FP_FORMAT_BITS),
		.T_fpnew_pkg_INT_FORMAT_BITS(fpnew_pkg_INT_FORMAT_BITS)
	) regHa1Data(
		.q_o(vaInfoHiD2),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(pipeHa1En),
		.d_i(vaInfoHiD1)
	);
	edff_81961 regLbData(
		.q_o(vbInfoLoD1),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(pipeLbEn && (cnt == 'd0)),
		.d_i(vbInfoLo)
	);
	edff_81961 regHb0Data(
		.q_o(vbInfoHiD1),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(pipeHb0En && (cnt == 'd0)),
		.d_i(vbInfoHi)
	);
	edff_81961 regHb1Data(
		.q_o(vbInfoHiD2),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(pipeHb1En && (cnt == 'd1)),
		.d_i(vbInfoHiD1)
	);
	assign blkCmdVld[0] = canStart && blkCmdRdy[0];
	assign blkCmdVld[1] = (pipeLaVld && pipeHb0Vld) && blkCmdRdy[1];
	assign blkCmdVld[2] = (pipeHa0Vld && pipeLbVld) && blkCmdRdy[2];
	assign blkCmdVld[3] = (pipeHa1Vld && pipeHb1Vld) && blkCmdRdy[3];
	assign blkCmd[414-:127] = vaInfoLo;
	assign blkCmd[287-:288] = vbInfoLo;
	assign blkCmd[829-:127] = vaInfoLoD1;
	assign blkCmd[702-:288] = vbInfoHiD1;
	assign blkCmd[1244-:127] = vaInfoHiD1;
	assign blkCmd[1117-:288] = vbInfoLoD1;
	assign blkCmd[1659-:127] = vaInfoHiD2;
	assign blkCmd[1532-:288] = vbInfoHiD2;
	wire [3:0] fpexpBlkVld;
	wire [19:0] fpexpBlk;
	wire [3:0] blkBusy;
	genvar _gv_i_78;
	function automatic signed [1:0] sv2v_cast_2_signed;
		input reg signed [1:0] inp;  // 输入 inp
		sv2v_cast_2_signed = inp;
	endfunction
	generate
		for (_gv_i_78 = 0; _gv_i_78 < 4; _gv_i_78 = _gv_i_78 + 1) begin : peBlkID
			localparam i = _gv_i_78;

  // peBlock  |  每个计算块包含乘法与加法路径
			zvt_pe_block #(
				.MULBULKPIPENUM(MULBULKPIPENUM),
				.ADDERPIPENUM(ADDERPIPENUM),
				.BLKID(sv2v_cast_2_signed(i))
			) peBlock(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.blkCmdVld_i(blkCmdVld[i]),
				.blkCmd_i(blkCmd[i * 415+:415]),
				.blkCmdRdy_o(blkCmdRdy[i]),
				.mulbulkTagOutVld_o(mulbulkTagOutVld[(ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM) + (i * (ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM))+:(ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM)]),
				.mulbulkTagOut_o(mulbulkTagOut[0 + (49 * ((ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)) >= (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) ? ((ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)) >= (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) ? (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM) + (i * (ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM)) : ((ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM) + (i * (ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM))) + ((ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM) - 1)) : (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) - (((ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)) >= (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM + 0) ? (ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM) + (i * (ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM)) : ((ADDERPIPENUM >= 1 ? 1 : ADDERPIPENUM) + (i * (ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM))) + ((ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM) - 1)) - (ADDERPIPENUM >= 1 ? (4 * ADDERPIPENUM) + 0 : (4 * (2 - ADDERPIPENUM)) + (ADDERPIPENUM - 1)))))+:49 * (ADDERPIPENUM >= 1 ? ADDERPIPENUM : 2 - ADDERPIPENUM)]),
				.readMtIdx_o(readMtIdx_o[4 * (i * sv2v_cast_32_signed((1 * 16) / 4))+:4 * sv2v_cast_32_signed((1 * 16) / 4)]),
				.readSubIdx_o(readSubIdx_o[4 * (i * sv2v_cast_32_signed((1 * 16) / 4))+:4 * sv2v_cast_32_signed((1 * 16) / 4)]),
				.readData_i(readData_i[128 * (i * sv2v_cast_32_signed((1 * 16) / 4))+:128 * sv2v_cast_32_signed((1 * 16) / 4)]),
				.readPc_o(readPc_o[i * 32+:32]),
				.writePc_o(writePc_o[i * 32+:32]),
				.writeEn_o(writeEn_o[16 * (i * sv2v_cast_32_signed((1 * 16) / 4))+:16 * sv2v_cast_32_signed((1 * 16) / 4)]),
				.writeMtIdx_o(writeMtIdx_o[4 * (i * sv2v_cast_32_signed((1 * 16) / 4))+:4 * sv2v_cast_32_signed((1 * 16) / 4)]),
				.writeSubIdx_o(writeSubIdx_o[4 * (i * sv2v_cast_32_signed((1 * 16) / 4))+:4 * sv2v_cast_32_signed((1 * 16) / 4)]),
				.writeData_o(writeData_o[128 * (i * sv2v_cast_32_signed((1 * 16) / 4))+:128 * sv2v_cast_32_signed((1 * 16) / 4)]),
				.fpexpVld_o(fpexpBlkVld[i]),
				.fpexp_o(fpexpBlk[i * 5+:5]),
				.fpexpRdy_i(fpexpRdy_i),
				.blkRtVld_o(peRtVld_o[i]),
				.blkRtInfo_o(peRtInfo_o[i * 41+:41]),
				.flush_i(flush_i),
				.busy_o(blkBusy[i])
			);
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		fpexpVld_o = |fpexpBlkVld;
		fpexp_o = 'b0;
		begin : sv2v_autoblock_6
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				begin
					fpexp_o[2] = fpexp_o[2] | (fpexpBlkVld[i] && fpexpBlk[(i * 5) + 2]);
					fpexp_o[4] = fpexp_o[4] | (fpexpBlkVld[i] && fpexpBlk[(i * 5) + 4]);
				end
		end
	end
	assign busy_o = |blkBusy;
	initial _sv2v_0 = 0;
endmodule
