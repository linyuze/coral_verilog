// 接收矩阵微操作。按操作类型调度运算、矩阵寄存器访问和 LSU 请求。
// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_ctrl.sv
// 直接子实例  barrel_shifter ×3   cdffr_21D0E ×1
// CoralNPU M4 | zvt_ctrl | SV → Verilog
module zvt_ctrl (
	clk,
	rst_n,
	uopVld,
	uop,
	uopRdy,
	resVme2rvvVld,
	resVme2rvv,
	resVme2rvvRdy,
	vmelsuVld,
	vmelsu,
	vmelsuRdy,
	vmelsuresVld,
	vmelsures,
	vmelsuresRdy,
	peCmdVld,
	peCmdRdy,
	peBusy,
	peReadMtIdx,
	peReadSubIdx,
	peReadPc,
	peWritePc,
	peWriteEn,
	peWriteMtIdx,
	peWriteSubIdx,
	peWriteData,
	readMtIdx,
	readSubIdx,
	readData,
	writeEn,
	writeMtIdx,
	writeSubIdx,
	writeData,
	rtCmdVld,
	rtCmd,
	rtCmdRdy,
	miscRtVld,
	miscRtInfo
);
	reg _sv2v_0;
	input wire clk;
	input wire rst_n;
	input wire [3:0] uopVld;
	input wire [1487:0] uop;
	output reg [3:0] uopRdy;
	output reg resVme2rvvVld;
	output reg [260:0] resVme2rvv;
	input wire resVme2rvvRdy;
	output reg vmelsuVld;
	output reg [162:0] vmelsu;
	input wire vmelsuRdy;
	input wire vmelsuresVld;
	input wire [162:0] vmelsures;
	output reg vmelsuresRdy;
	output reg [3:0] peCmdVld;
	input wire [3:0] peCmdRdy;
	input wire peBusy;
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peReadMtIdx;
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peReadSubIdx;
	input wire [127:0] peReadPc;
	input wire [127:0] peWritePc;
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 16) - 1:0] peWriteEn;
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peWriteMtIdx;
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peWriteSubIdx;
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] peWriteData;
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] readMtIdx;
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] readSubIdx;
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] readData;
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 16) - 1:0] writeEn;
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] writeMtIdx;
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] writeSubIdx;
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] writeData;
	output wire rtCmdVld;
	output wire [52:0] rtCmd;
	input wire rtCmdRdy;
	output reg miscRtVld;
	output wire [35:0] miscRtInfo;
	wire isStore;
	wire isLoad;
	reg isMv2Rvv;
	reg isMv2Vme;
	reg isZero;
	reg [3:0] isPe;
	assign isStore = ((((!peBusy && uopVld[0]) && uop[317]) && uop[316]) && vmelsuRdy) && (!uop[4] || rtCmdRdy);
	assign isLoad = ((((!peBusy && uopVld[0]) && uop[317]) && !uop[316]) && vmelsuresVld) && (!uop[4] || rtCmdRdy);
	localparam OPFVV = 3'b001;
	localparam OPIVV = 3'b000;
	always @(*) begin
		if (_sv2v_0)
			;
		isPe = 'b0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				case (uop[(i * 372) + 325-:3])
					OPIVV, OPFVV: isPe[i] = uopVld[i] && !uop[(i * 372) + 317];
				endcase
		end
	end
	localparam OPMVX = 3'b110;
	localparam VCOMPRESS_VTMVTV = 6'b010111;
	localparam VTMVVT = 5'b11111;
	localparam VTZERO = 5'b11110;
	localparam VWRXUNARY0 = 6'b010000;
	always @(*) begin
		if (_sv2v_0)
			;
		isMv2Rvv = 'b0;
		isMv2Vme = 'b0;
		isZero = 'b0;
		case (uop[325-:3])
			OPMVX:
				case (uop[331-:6])
					VWRXUNARY0: begin
						isZero = (((!peBusy && uopVld[0]) && !uop[317]) && (uop[322-:5] == VTZERO)) && rtCmdRdy;
						isMv2Rvv = ((!peBusy && uopVld[0]) && !uop[317]) && (uop[322-:5] == VTMVVT);
					end
					VCOMPRESS_VTMVTV: isMv2Vme = ((!peBusy && uopVld[0]) && !uop[317]) && (!uop[4] || rtCmdRdy);
				endcase
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		peCmdVld = {3'sd0, isPe[0] && rtCmdRdy};
		begin : sv2v_autoblock_2
			reg signed [31:0] i;
			for (i = 1; i < 4; i = i + 1)
				peCmdVld[i] = peCmdVld[i - 1] && isPe[i];
		end
	end
	reg [3:0] tile;
	wire pattern;
	wire [3:0] index;
	wire [6:0] vstart;
	wire [4:0] tm;
	wire [4:0] tn;
	wire [15:0] notVstart;
	wire [15:0] tailTmTmp;
	wire [15:0] tailTnTmp;
	wire [15:0] notTailTm;
	wire [15:0] notTailTn;
	wire [15:0] bodyTm;
	wire [15:0] bodyTn;
	wire [2:0] uop_index;
	reg [127:0] vsrc;
	reg [127:0] vdst;
	reg [(sv2v_cast_32_signed((1 * 16) / 4) * 4) - 1:0] partSubIdx32;
	reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] mvlsuReadMtIdx;
	reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] mvlsuReadSubIdx;
	reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 16) - 1:0] mvlsuWriteEn;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] mvlsuWriteMtIdx;
	reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] mvlsuWriteSubIdx;
	reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] mvlsuWriteData;
	always @(*) begin
		if (_sv2v_0)
			;
		if (isPe[0] || isZero)
			tile = uop[9-:4];
		else
			case (uop[280-:3])
				3'd2: tile = uop[274-:4];
				3'd3: tile = {uop[274-:3], 1'b0};
				default: tile = {uop[274-:2], 2'b00};
			endcase
	end
	assign pattern = uop[270];
	assign index = uop[269-:4];
	assign vstart = uop[315-:7];
	assign tm = uop[296-:5];
	assign tn = ((isStore || isLoad) & (uop[291-:5] > 16) ? 16 : uop[291-:5]);
	assign uop_index = uop[2-:3];
	barrel_shifter #(.DATA_WIDTH(16)) u_prestart(
		.din(16'b1111111111111111),
		.shift_amount(vstart[3:0]),
		.shift_mode(2'b00),
		.dout(notVstart)
	);
	barrel_shifter #(.DATA_WIDTH(16)) u_tailtm(
		.din(16'b1111111111111111),
		.shift_amount(tm[3:0]),
		.shift_mode(2'b00),
		.dout(tailTmTmp)
	);
	barrel_shifter #(.DATA_WIDTH(16)) u_tailtn(
		.din(16'b1111111111111111),
		.shift_amount(tn[3:0]),
		.shift_mode(2'b00),
		.dout(tailTnTmp)
	);
	assign notTailTm = {16 {tm[4]}} | ~tailTmTmp;
	assign notTailTn = {16 {tn[4]}} | ~tailTnTmp;
	assign bodyTm = notVstart & notTailTm;
	assign bodyTn = notVstart & notTailTn;
	always @(*) begin
		if (_sv2v_0)
			;
		vsrc = 'b0;
		resVme2rvv = 'b0;
		vmelsu = 'b0;
		case (1'b1)
			isMv2Vme: vsrc = uop[137-:128];
			isLoad: vsrc = vmelsures[127-:128];
			isMv2Rvv: begin
				resVme2rvv[260-:32] = uop[371-:32];
				resVme2rvv[228-:4] = uop[335-:4];
				resVme2rvv[224-:128] = vdst;
				resVme2rvv[96] = 1'b1;
				resVme2rvv[95-:16] = 'b0;
				resVme2rvv[79-:80] = 'b0;
			end
			isStore: begin
				vmelsu[162-:32] = uop[371-:32];
				vmelsu[130-:3] = uop_index;
				vmelsu[127-:128] = vdst;
			end
		endcase
	end
	assign mvlsuWriteMtIdx = mvlsuReadMtIdx;
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	function automatic signed [3:0] sv2v_cast_4_signed;
		input reg signed [3:0] inp;
		sv2v_cast_4_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		mvlsuReadMtIdx = 'b0;
		mvlsuReadSubIdx = 'b0;
		mvlsuWriteEn = 'b0;
		mvlsuWriteSubIdx = 'b0;
		mvlsuWriteData = 'b0;
		case (uop[280-:3])
			3'd2: begin : sv2v_autoblock_3
				reg signed [31:0] i;
				for (i = 0; i < 4; i = i + 1)
					if (pattern) begin
						mvlsuReadMtIdx[(0 + i) * 4+:4] = tile;
						mvlsuReadSubIdx[(0 + i) * 4+:4] = sv2v_cast_4(index / 4) + sv2v_cast_4_signed((i * 16) / 4);
						vdst[i * 32+:32] = {readData[((0 + i) * 128) + ({2'b11, index[1:0]} * 8)+:8], readData[((0 + i) * 128) + ({2'b10, index[1:0]} * 8)+:8], readData[((0 + i) * 128) + ({2'b01, index[1:0]} * 8)+:8], readData[((0 + i) * 128) + ({2'b00, index[1:0]} * 8)+:8]};
						mvlsuWriteSubIdx[(0 + i) * 4+:4] = mvlsuReadSubIdx[(0 + i) * 4+:4];
						{mvlsuWriteEn[((0 + i) * 16) + ({2'b00, index[1:0]} + 4'd12)], mvlsuWriteEn[((0 + i) * 16) + ({2'b00, index[1:0]} + 4'd8)], mvlsuWriteEn[((0 + i) * 16) + ({2'b00, index[1:0]} + 4'd4)], mvlsuWriteEn[((0 + i) * 16) + {2'b00, index[1:0]}]} = {bodyTn[4 * i+:4]};
						{mvlsuWriteData[((0 + i) * 128) + ({2'b11, index[1:0]} * 8)+:8], mvlsuWriteData[((0 + i) * 128) + ({2'b10, index[1:0]} * 8)+:8], mvlsuWriteData[((0 + i) * 128) + ({2'b01, index[1:0]} * 8)+:8], mvlsuWriteData[((0 + i) * 128) + ({2'b00, index[1:0]} * 8)+:8]} = vsrc[i * 32+:32];
					end
					else begin
						mvlsuReadMtIdx[(0 + i) * 4+:4] = tile;
						mvlsuReadSubIdx[(0 + i) * 4+:4] = sv2v_cast_4(((index / 4) * 16) / 4) + sv2v_cast_4_signed(i);
						vdst[i * 32+:32] = readData[((0 + i) * 128) + ({index[1:0], 2'b00} * 8)+:32];
						mvlsuWriteSubIdx[(0 + i) * 4+:4] = mvlsuReadSubIdx[(0 + i) * 4+:4];
						mvlsuWriteEn[((0 + i) * 16) + {index[1:0], 2'b00}+:4] = bodyTn[4 * i+:4];
						mvlsuWriteData[((0 + i) * 128) + ({index[1:0], 2'b00} * 8)+:32] = vsrc[i * 32+:32];
					end
			end
			3'd3: begin : sv2v_autoblock_4
				reg signed [31:0] i;
				for (i = 0; i < 2; i = i + 1)
					if (pattern) begin
						mvlsuReadMtIdx[(0 + (2 * i)) * 4+:4] = {tile[3:1], 1'b0};
						mvlsuReadMtIdx[(0 + ((2 * i) + 1)) * 4+:4] = {tile[3:1], 1'b1};
						mvlsuReadSubIdx[(0 + (2 * i)) * 4+:4] = sv2v_cast_4(index / 4) + sv2v_cast_4(({uop_index[0], i[0:0]} * 16) / 4);
						mvlsuReadSubIdx[(0 + ((2 * i) + 1)) * 4+:4] = mvlsuReadSubIdx[(0 + (2 * i)) * 4+:4];
						vdst[(i * 2) * 32+:64] = {readData[((0 + ((2 * i) + 1)) * 128) + ({index[1], 1'b1, index[0], 1'b0} * 8)+:16], readData[((0 + ((2 * i) + 1)) * 128) + ({index[1], 1'b0, index[0], 1'b0} * 8)+:16], readData[((0 + (2 * i)) * 128) + ({index[1], 1'b1, index[0], 1'b0} * 8)+:16], readData[((0 + (2 * i)) * 128) + ({index[1], 1'b0, index[0], 1'b0} * 8)+:16]};
						mvlsuWriteSubIdx[(0 + (2 * i)) * 4+:4] = mvlsuReadSubIdx[(0 + (2 * i)) * 4+:4];
						mvlsuWriteSubIdx[(0 + ((2 * i) + 1)) * 4+:4] = mvlsuReadSubIdx[(0 + ((2 * i) + 1)) * 4+:4];
						{mvlsuWriteEn[((0 + ((2 * i) + 1)) * 16) + {index[1], 1'b1, index[0], 1'b0}+:2], mvlsuWriteEn[((0 + ((2 * i) + 1)) * 16) + {index[1], 1'b0, index[0], 1'b0}+:2], mvlsuWriteEn[((0 + (2 * i)) * 16) + {index[1], 1'b1, index[0], 1'b0}+:2], mvlsuWriteEn[((0 + (2 * i)) * 16) + {index[1], 1'b0, index[0], 1'b0}+:2]} = {{2 {bodyTn[(((uop_index[0] * 16) / 2) + (4 * i)) + 3]}}, {2 {bodyTn[(((uop_index[0] * 16) / 2) + (4 * i)) + 2]}}, {2 {bodyTn[(((uop_index[0] * 16) / 2) + (4 * i)) + 1]}}, {2 {bodyTn[((uop_index[0] * 16) / 2) + (4 * i)]}}};
						{mvlsuWriteData[((0 + ((2 * i) + 1)) * 128) + ({index[1], 1'b1, index[0], 1'b0} * 8)+:16], mvlsuWriteData[((0 + ((2 * i) + 1)) * 128) + ({index[1], 1'b0, index[0], 1'b0} * 8)+:16], mvlsuWriteData[((0 + (2 * i)) * 128) + ({index[1], 1'b1, index[0], 1'b0} * 8)+:16], mvlsuWriteData[((0 + (2 * i)) * 128) + ({index[1], 1'b0, index[0], 1'b0} * 8)+:16]} = vsrc[(i * 2) * 32+:64];
					end
					else begin
						mvlsuReadMtIdx[(0 + i) * 4+:4] = {tile[3:1], index[1]};
						mvlsuReadSubIdx[(0 + i) * 4+:4] = sv2v_cast_4(((index / 4) * 16) / 4) + sv2v_cast_4({uop_index[0], i[0:0]});
						vdst[(i * 2) * 32+:64] = {readData[((0 + i) * 128) + ({1'b1, index[0], 2'b00} * 8)+:32], readData[((0 + i) * 128) + ({1'b0, index[0], 2'b00} * 8)+:32]};
						mvlsuWriteSubIdx[(0 + i) * 4+:4] = mvlsuReadSubIdx[(0 + i) * 4+:4];
						{mvlsuWriteEn[((0 + i) * 16) + {1'b1, index[0], 2'b00}+:4], mvlsuWriteEn[((0 + i) * 16) + {1'b0, index[0], 2'b00}+:4]} = {{2 {bodyTn[(((uop_index[0] * 16) / 2) + (4 * i)) + 3]}}, {2 {bodyTn[(((uop_index[0] * 16) / 2) + (4 * i)) + 2]}}, {2 {bodyTn[(((uop_index[0] * 16) / 2) + (4 * i)) + 1]}}, {2 {bodyTn[((uop_index[0] * 16) / 2) + (4 * i)]}}};
						{mvlsuWriteData[((0 + i) * 128) + ({1'b1, index[0], 2'b00} * 8)+:32], mvlsuWriteData[((0 + i) * 128) + ({1'b0, index[0], 2'b00} * 8)+:32]} = vsrc[(i * 2) * 32+:64];
					end
			end
			default: begin : sv2v_autoblock_5
				reg signed [31:0] i;
				for (i = 0; i < 1; i = i + 1)
					if (pattern) begin
						mvlsuReadMtIdx[(0 + (2 * i)) * 4+:4] = {tile[3:2], uop_index[1], index[1]};
						mvlsuReadMtIdx[(0 + ((2 * i) + 1)) * 4+:4] = mvlsuReadMtIdx[(0 + (2 * i)) * 4+:4];
						mvlsuReadSubIdx[(0 + (2 * i)) * 4+:4] = sv2v_cast_4(index / 4) + sv2v_cast_4((partSubIdx32[i * 4+:4] * 16) / 4);
						mvlsuReadSubIdx[(0 + ((2 * i) + 1)) * 4+:4] = sv2v_cast_4(index / 4) + sv2v_cast_4(({partSubIdx32[(i * 4) + 3-:3], 1'b1} * 16) / 4);
						vdst[(i * 4) * 32+:128] = {readData[((0 + ((2 * i) + 1)) * 128) + (({1'b0, index[0], 2'b00} + 4'd8) * 8)+:32], readData[((0 + ((2 * i) + 1)) * 128) + ({1'b0, index[0], 2'b00} * 8)+:32], readData[((0 + (2 * i)) * 128) + (({1'b0, index[0], 2'b00} + 4'd8) * 8)+:32], readData[((0 + (2 * i)) * 128) + ({1'b0, index[0], 2'b00} * 8)+:32]};
						mvlsuWriteSubIdx[(0 + (2 * i)) * 4+:4] = mvlsuReadSubIdx[(0 + (2 * i)) * 4+:4];
						mvlsuWriteSubIdx[(0 + ((2 * i) + 1)) * 4+:4] = mvlsuReadSubIdx[(0 + ((2 * i) + 1)) * 4+:4];
						{mvlsuWriteEn[((0 + ((2 * i) + 1)) * 16) + {1'b1, index[0], 2'b00}+:4], mvlsuWriteEn[((0 + ((2 * i) + 1)) * 16) + {1'b0, index[0], 2'b00}+:4], mvlsuWriteEn[((0 + (2 * i)) * 16) + {1'b1, index[0], 2'b00}+:4], mvlsuWriteEn[((0 + (2 * i)) * 16) + {1'b0, index[0], 2'b00}+:4]} = {{4 {bodyTn[(((uop_index[1:0] * 16) / 4) + (4 * i)) + 3]}}, {4 {bodyTn[(((uop_index[1:0] * 16) / 4) + (4 * i)) + 2]}}, {4 {bodyTn[(((uop_index[1:0] * 16) / 4) + (4 * i)) + 1]}}, {4 {bodyTn[((uop_index[1:0] * 16) / 4) + (4 * i)]}}};
						{mvlsuWriteData[((0 + ((2 * i) + 1)) * 128) + ({1'b1, index[0], 2'b00} * 8)+:32], mvlsuWriteData[((0 + ((2 * i) + 1)) * 128) + ({1'b0, index[0], 2'b00} * 8)+:32], mvlsuWriteData[((0 + (2 * i)) * 128) + ({1'b1, index[0], 2'b00} * 8)+:32], mvlsuWriteData[((0 + (2 * i)) * 128) + ({1'b0, index[0], 2'b00} * 8)+:32]} = vsrc[(i * 4) * 32+:128];
					end
					else begin
						mvlsuReadMtIdx[(0 + (2 * i)) * 4+:4] = {tile[3:2], index[3], 1'b0};
						mvlsuReadMtIdx[(0 + ((2 * i) + 1)) * 4+:4] = {tile[3:2], index[3], 1'b1};
						mvlsuReadSubIdx[(0 + (2 * i)) * 4+:4] = sv2v_cast_4((index[2:1] * 16) / 4) + partSubIdx32[i * 4+:4];
						mvlsuReadSubIdx[(0 + ((2 * i) + 1)) * 4+:4] = mvlsuReadSubIdx[(0 + (2 * i)) * 4+:4];
						vdst[(i * 4) * 32+:128] = {readData[((0 + ((2 * i) + 1)) * 128) + ({index[0], 3'b000} * 8)+:64], readData[((0 + (2 * i)) * 128) + ({index[0], 3'b000} * 8)+:64]};
						mvlsuWriteSubIdx[(0 + (2 * i)) * 4+:4] = mvlsuReadSubIdx[(0 + (2 * i)) * 4+:4];
						mvlsuWriteSubIdx[(0 + ((2 * i) + 1)) * 4+:4] = mvlsuReadSubIdx[(0 + ((2 * i) + 1)) * 4+:4];
						{mvlsuWriteEn[((0 + ((2 * i) + 1)) * 16) + {index[0], 3'b000}+:8], mvlsuWriteEn[((0 + (2 * i)) * 16) + {index[0], 3'b000}+:8]} = {{4 {bodyTn[(((uop_index[1:0] * 16) / 4) + (4 * i)) + 3]}}, {4 {bodyTn[(((uop_index[1:0] * 16) / 4) + (4 * i)) + 2]}}, {4 {bodyTn[(((uop_index[1:0] * 16) / 4) + (4 * i)) + 1]}}, {4 {bodyTn[((uop_index[1:0] * 16) / 4) + (4 * i)]}}};
						{mvlsuWriteData[((0 + ((2 * i) + 1)) * 128) + ({index[0], 3'b000} * 8)+:64], mvlsuWriteData[((0 + (2 * i)) * 128) + ({index[0], 3'b000} * 8)+:64]} = vsrc[(i * 4) * 32+:128];
					end
			end
		endcase
	end
	generate
		if (1) begin : genblk1
			always @(*) begin
				if (_sv2v_0)
					;
				begin : sv2v_autoblock_6
					reg signed [31:0] i;
					for (i = 0; i < 1; i = i + 1)
						if (pattern)
							partSubIdx32[i * 4+:4] = sv2v_cast_4({uop_index[0], 1'b0});
						else
							partSubIdx32[i * 4+:4] = sv2v_cast_4(uop_index[1:0]);
				end
			end
		end
	endgenerate
	wire [1:0] cnt;
	wire [1:0] cntMax;
	wire cntEn;
	wire cntCr;
	assign cntMax = 3;
	assign cntCr = cnt == cntMax;
	assign cntEn = isZero;
	cdffr_21D0E counter(
		.q(cnt),
		.clk(clk),
		.rst_n(rst_n),
		.e(cntEn),
		.c(cntCr),
		.d(cnt + 2'd1)
	);
	reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 16) - 1:0] zeroWriteEn;
	reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] zeroWriteMtIdx;
	reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] zeroWriteSubIdx;
	function automatic [15:0] sv2v_cast_16;
		input reg [15:0] inp;
		sv2v_cast_16 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		zeroWriteEn = 'b0;
		zeroWriteMtIdx = 'b0;
		zeroWriteSubIdx = 'b0;
		case (uop[280-:3])
			3'd2: begin : sv2v_autoblock_7
				reg signed [31:0] i;
				for (i = 0; i < 1; i = i + 1)
					begin : sv2v_autoblock_8
						reg signed [31:0] j;
						for (j = 0; j < 1; j = j + 1)
							begin
								zeroWriteMtIdx[(0 + ((1 * i) + j)) * 4+:4] = tile;
								zeroWriteMtIdx[(sv2v_cast_32_signed((1 * 16) / 4) + ((1 * i) + j)) * 4+:4] = tile;
								zeroWriteMtIdx[((2 * sv2v_cast_32_signed((1 * 16) / 4)) + ((1 * i) + j)) * 4+:4] = tile;
								zeroWriteMtIdx[((3 * sv2v_cast_32_signed((1 * 16) / 4)) + ((1 * i) + j)) * 4+:4] = tile;
								zeroWriteSubIdx[(0 + ((1 * i) + j)) * 4+:4] = sv2v_cast_16(((4 * cnt) + (4 * i)) + (4 * j));
								zeroWriteSubIdx[(sv2v_cast_32_signed((1 * 16) / 4) + ((1 * i) + j)) * 4+:4] = sv2v_cast_16((((4 * cnt) + (4 * i)) + (4 * j)) + 'd1);
								zeroWriteSubIdx[((2 * sv2v_cast_32_signed((1 * 16) / 4)) + ((1 * i) + j)) * 4+:4] = sv2v_cast_16((((4 * cnt) + (4 * i)) + (4 * j)) + 'd2);
								zeroWriteSubIdx[((3 * sv2v_cast_32_signed((1 * 16) / 4)) + ((1 * i) + j)) * 4+:4] = sv2v_cast_16((((4 * cnt) + (4 * i)) + (4 * j)) + 'd3);
								zeroWriteEn[(0 + ((1 * i) + j)) * 16+:16] = {{4 {bodyTm[((4 * cnt) + (4 * i)) + 3]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 2]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 1]}}, {4 {bodyTm[(4 * cnt) + (4 * i)]}}} & {4 {bodyTn[16 * j+:4]}};
								zeroWriteEn[(sv2v_cast_32_signed((1 * 16) / 4) + ((1 * i) + j)) * 16+:16] = {{4 {bodyTm[((4 * cnt) + (4 * i)) + 3]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 2]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 1]}}, {4 {bodyTm[(4 * cnt) + (4 * i)]}}} & {4 {bodyTn[(16 * j) + 4+:4]}};
								zeroWriteEn[((2 * sv2v_cast_32_signed((1 * 16) / 4)) + ((1 * i) + j)) * 16+:16] = {{4 {bodyTm[((4 * cnt) + (4 * i)) + 3]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 2]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 1]}}, {4 {bodyTm[(4 * cnt) + (4 * i)]}}} & {4 {bodyTn[(16 * j) + 8+:4]}};
								zeroWriteEn[((3 * sv2v_cast_32_signed((1 * 16) / 4)) + ((1 * i) + j)) * 16+:16] = {{4 {bodyTm[((4 * cnt) + (4 * i)) + 3]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 2]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 1]}}, {4 {bodyTm[(4 * cnt) + (4 * i)]}}} & {4 {bodyTn[(16 * j) + 12+:4]}};
							end
					end
			end
			3'd3: begin : sv2v_autoblock_9
				reg signed [31:0] i;
				for (i = 0; i < 1; i = i + 1)
					begin : sv2v_autoblock_10
						reg signed [31:0] j;
						for (j = 0; j < 2; j = j + 1)
							begin
								zeroWriteMtIdx[(0 + ((2 * i) + j)) * 4+:4] = {tile[3:1], 1'b0};
								zeroWriteMtIdx[(sv2v_cast_32_signed((1 * 16) / 4) + ((2 * i) + j)) * 4+:4] = {tile[3:1], 1'b0};
								zeroWriteMtIdx[((2 * sv2v_cast_32_signed((1 * 16) / 4)) + ((2 * i) + j)) * 4+:4] = {tile[3:1], 1'b1};
								zeroWriteMtIdx[((3 * sv2v_cast_32_signed((1 * 16) / 4)) + ((2 * i) + j)) * 4+:4] = {tile[3:1], 1'b1};
								zeroWriteSubIdx[(0 + ((2 * i) + j)) * 4+:4] = sv2v_cast_16(((4 * cnt) + (4 * i)) + (2 * j));
								zeroWriteSubIdx[(sv2v_cast_32_signed((1 * 16) / 4) + ((2 * i) + j)) * 4+:4] = sv2v_cast_16((((4 * cnt) + (4 * i)) + (2 * j)) + 'd1);
								zeroWriteSubIdx[((2 * sv2v_cast_32_signed((1 * 16) / 4)) + ((2 * i) + j)) * 4+:4] = sv2v_cast_16(((4 * cnt) + (4 * i)) + (2 * j));
								zeroWriteSubIdx[((3 * sv2v_cast_32_signed((1 * 16) / 4)) + ((2 * i) + j)) * 4+:4] = sv2v_cast_16((((4 * cnt) + (4 * i)) + (2 * j)) + 'd1);
								zeroWriteEn[(0 + ((2 * i) + j)) * 16+:16] = {{4 {bodyTm[((4 * cnt) + (4 * i)) + 1]}}, {4 {bodyTm[(4 * cnt) + (4 * i)]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 1]}}, {4 {bodyTm[(4 * cnt) + (4 * i)]}}} & {{2 {bodyTn[(8 * j) + 3]}}, {2 {bodyTn[(8 * j) + 2]}}, {2 {bodyTn[(8 * j) + 3]}}, {2 {bodyTn[(8 * j) + 2]}}, {2 {bodyTn[(8 * j) + 1]}}, {2 {bodyTn[(8 * j) + 0]}}, {2 {bodyTn[(8 * j) + 1]}}, {2 {bodyTn[(8 * j) + 0]}}};
								zeroWriteEn[(sv2v_cast_32_signed((1 * 16) / 4) + ((2 * i) + j)) * 16+:16] = {{4 {bodyTm[((4 * cnt) + (4 * i)) + 1]}}, {4 {bodyTm[(4 * cnt) + (4 * i)]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 1]}}, {4 {bodyTm[(4 * cnt) + (4 * i)]}}} & {{2 {bodyTn[(8 * j) + 7]}}, {2 {bodyTn[(8 * j) + 6]}}, {2 {bodyTn[(8 * j) + 7]}}, {2 {bodyTn[(8 * j) + 6]}}, {2 {bodyTn[(8 * j) + 5]}}, {2 {bodyTn[(8 * j) + 4]}}, {2 {bodyTn[(8 * j) + 5]}}, {2 {bodyTn[(8 * j) + 4]}}};
								zeroWriteEn[((2 * sv2v_cast_32_signed((1 * 16) / 4)) + ((2 * i) + j)) * 16+:16] = {{4 {bodyTm[((4 * cnt) + (4 * i)) + 3]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 2]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 3]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 2]}}} & {{2 {bodyTn[(8 * j) + 3]}}, {2 {bodyTn[(8 * j) + 2]}}, {2 {bodyTn[(8 * j) + 3]}}, {2 {bodyTn[(8 * j) + 2]}}, {2 {bodyTn[(8 * j) + 1]}}, {2 {bodyTn[(8 * j) + 0]}}, {2 {bodyTn[(8 * j) + 1]}}, {2 {bodyTn[(8 * j) + 0]}}};
								zeroWriteEn[((3 * sv2v_cast_32_signed((1 * 16) / 4)) + ((2 * i) + j)) * 16+:16] = {{4 {bodyTm[((4 * cnt) + (4 * i)) + 3]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 2]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 3]}}, {4 {bodyTm[((4 * cnt) + (4 * i)) + 2]}}} & {{2 {bodyTn[(8 * j) + 7]}}, {2 {bodyTn[(8 * j) + 6]}}, {2 {bodyTn[(8 * j) + 7]}}, {2 {bodyTn[(8 * j) + 6]}}, {2 {bodyTn[(8 * j) + 5]}}, {2 {bodyTn[(8 * j) + 4]}}, {2 {bodyTn[(8 * j) + 5]}}, {2 {bodyTn[(8 * j) + 4]}}};
							end
					end
			end
			default: begin : sv2v_autoblock_11
				reg signed [31:0] i;
				for (i = 0; i < 1; i = i + 1)
					begin : sv2v_autoblock_12
						reg signed [31:0] j;
						for (j = 0; j < 4; j = j + 1)
							begin
								zeroWriteMtIdx[(0 + ((4 * i) + j)) * 4+:4] = {tile[3:2], 2'd0};
								zeroWriteMtIdx[(sv2v_cast_32_signed((1 * 16) / 4) + ((4 * i) + j)) * 4+:4] = {tile[3:2], 2'd1};
								zeroWriteMtIdx[((2 * sv2v_cast_32_signed((1 * 16) / 4)) + ((4 * i) + j)) * 4+:4] = {tile[3:2], 2'd2};
								zeroWriteMtIdx[((3 * sv2v_cast_32_signed((1 * 16) / 4)) + ((4 * i) + j)) * 4+:4] = {tile[3:2], 2'd3};
								zeroWriteSubIdx[(0 + ((4 * i) + j)) * 4+:4] = sv2v_cast_16(((4 * cnt) + (4 * i)) + j);
								zeroWriteSubIdx[(sv2v_cast_32_signed((1 * 16) / 4) + ((4 * i) + j)) * 4+:4] = sv2v_cast_16(((4 * cnt) + (4 * i)) + j);
								zeroWriteSubIdx[((2 * sv2v_cast_32_signed((1 * 16) / 4)) + ((4 * i) + j)) * 4+:4] = sv2v_cast_16(((4 * cnt) + (4 * i)) + j);
								zeroWriteSubIdx[((3 * sv2v_cast_32_signed((1 * 16) / 4)) + ((4 * i) + j)) * 4+:4] = sv2v_cast_16(((4 * cnt) + (4 * i)) + j);
								zeroWriteEn[(0 + ((4 * i) + j)) * 16+:16] = {{8 {bodyTm[((2 * cnt) + (2 * i)) + 1]}}, {8 {bodyTm[(2 * cnt) + (2 * i)]}}} & {{4 {bodyTn[(4 * j) + 1]}}, {4 {bodyTn[(4 * j) + 0]}}, {4 {bodyTn[(4 * j) + 1]}}, {4 {bodyTn[(4 * j) + 0]}}};
								zeroWriteEn[(sv2v_cast_32_signed((1 * 16) / 4) + ((4 * i) + j)) * 16+:16] = {{8 {bodyTm[((2 * cnt) + (2 * i)) + 1]}}, {8 {bodyTm[(2 * cnt) + (2 * i)]}}} & {{4 {bodyTn[(4 * j) + 3]}}, {4 {bodyTn[(4 * j) + 2]}}, {4 {bodyTn[(4 * j) + 3]}}, {4 {bodyTn[(4 * j) + 2]}}};
								zeroWriteEn[((2 * sv2v_cast_32_signed((1 * 16) / 4)) + ((4 * i) + j)) * 16+:16] = {{8 {bodyTm[((8 + (2 * cnt)) + (2 * i)) + 1]}}, {8 {bodyTm[(8 + (2 * cnt)) + (2 * i)]}}} & {{4 {bodyTn[(4 * j) + 1]}}, {4 {bodyTn[(4 * j) + 0]}}, {4 {bodyTn[(4 * j) + 1]}}, {4 {bodyTn[(4 * j) + 0]}}};
								zeroWriteEn[((3 * sv2v_cast_32_signed((1 * 16) / 4)) + ((4 * i) + j)) * 16+:16] = {{8 {bodyTm[((8 + (2 * cnt)) + (2 * i)) + 1]}}, {8 {bodyTm[(8 + (2 * cnt)) + (2 * i)]}}} & {{4 {bodyTn[(4 * j) + 3]}}, {4 {bodyTn[(4 * j) + 2]}}, {4 {bodyTn[(4 * j) + 3]}}, {4 {bodyTn[(4 * j) + 2]}}};
							end
					end
			end
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		vmelsuVld = 'b0;
		resVme2rvvVld = 'b0;
		uopRdy = 'b0;
		vmelsuresRdy = 'b0;
		case (1'b1)
			isStore: begin
				vmelsuVld = 1'b1;
				uopRdy[0] = 1'b1;
			end
			isLoad: begin
				uopRdy[0] = 1'b1;
				vmelsuresRdy = 1'b1;
			end
			isMv2Rvv: begin
				resVme2rvvVld = 1'b1;
				uopRdy[0] = resVme2rvvRdy;
			end
			isMv2Vme: uopRdy[0] = 1'b1;
			isZero: uopRdy[0] = cntCr;
			default: uopRdy = peCmdRdy;
		endcase
	end
	reg [127:0] readMtPc;
	reg [127:0] writeMtPc;
	always @(*) begin
		if (_sv2v_0)
			;
		case (1'b1)
			isMv2Rvv, isStore: begin
				readMtPc[0+:32] = uop[371-:32];
				readMtPc[32+:32] = uop[371-:32];
				readMtPc[64+:32] = uop[371-:32];
				readMtPc[96+:32] = uop[371-:32];
				writeMtPc = 'b0;
				readMtIdx = mvlsuReadMtIdx;
				readSubIdx = mvlsuReadSubIdx;
				writeEn = 'b0;
				writeMtIdx = 'b0;
				writeSubIdx = 'b0;
				writeData = 'b0;
			end
			isMv2Vme, isLoad: begin
				readMtPc = 'b0;
				writeMtPc[0+:32] = uop[371-:32];
				writeMtPc[32+:32] = uop[371-:32];
				writeMtPc[64+:32] = uop[371-:32];
				writeMtPc[96+:32] = uop[371-:32];
				readMtIdx = 'b0;
				readSubIdx = 'b0;
				writeEn = mvlsuWriteEn;
				writeMtIdx = mvlsuWriteMtIdx;
				writeSubIdx = mvlsuWriteSubIdx;
				writeData = mvlsuWriteData;
			end
			isZero: begin
				readMtPc = 'b0;
				writeMtPc[0+:32] = uop[371-:32];
				writeMtPc[32+:32] = uop[371-:32];
				writeMtPc[64+:32] = uop[371-:32];
				writeMtPc[96+:32] = uop[371-:32];
				readMtIdx = 'b0;
				readSubIdx = 'b0;
				writeEn = zeroWriteEn;
				writeMtIdx = zeroWriteMtIdx;
				writeSubIdx = zeroWriteSubIdx;
				writeData = 'b0;
			end
			default: begin
				readMtPc = peReadPc;
				writeMtPc = peWritePc;
				readMtIdx = peReadMtIdx;
				readSubIdx = peReadSubIdx;
				writeEn = peWriteEn;
				writeMtIdx = peWriteMtIdx;
				writeSubIdx = peWriteSubIdx;
				writeData = peWriteData;
			end
		endcase
	end
	assign rtCmdVld = (isPe[0] ? &(peCmdVld & peCmdRdy) : ((!isMv2Rvv & uopVld[0]) & uopRdy[0]) & uop[3]);
	assign rtCmd[52-:32] = uop[371-:32];
	assign rtCmd[20-:4] = uop[339-:4];
	assign rtCmd[16] = isStore;
	assign rtCmd[15] = isLoad;
	assign rtCmd[14] = isMv2Vme;
	assign rtCmd[13] = isZero;
	assign rtCmd[12] = isPe[0];
	assign rtCmd[11-:4] = tile;
	assign rtCmd[7-:4] = index;
	assign rtCmd[3] = pattern;
	assign rtCmd[2-:3] = uop[280-:3];
	assign miscRtInfo[35-:32] = uop[371-:32];
	assign miscRtInfo[3-:4] = tile;
	always @(*) begin
		if (_sv2v_0)
			;
		case (1'b1)
			isStore, isLoad, isMv2Vme: miscRtVld = (uopVld[0] & uopRdy[0]) & uop[3];
			isZero: miscRtVld = (uopVld[0] & uopRdy[0]) & cntCr;
			default: miscRtVld = 'b0;
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
