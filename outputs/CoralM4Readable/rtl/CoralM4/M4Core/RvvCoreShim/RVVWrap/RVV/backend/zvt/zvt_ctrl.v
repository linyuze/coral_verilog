// 接收矩阵微操作。按操作类型调度运算、矩阵寄存器访问和 LSU 请求。
// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_ctrl.sv
// 直接子实例  barrel_shifter ×3   cdffr_21D0E ×1
// CoralNPU M4 | zvt_ctrl | SV → Verilog
module zvt_ctrl (
	clk_i,
	rst_n_i,
	uopVld_i,
	uop_i,
	uopRdy_o,
	resVme2rvvVld_o,
	resVme2rvv_o,
	resVme2rvvRdy_i,
	vmelsuVld_o,
	vmelsu_o,
	vmelsuRdy_i,
	vmelsuresVld_i,
	vmelsures_i,
	vmelsuresRdy_o,
	peCmdVld_o,
	peCmdRdy_i,
	peBusy_i,
	peReadMtIdx_i,
	peReadSubIdx_i,
	peReadPc_i,
	peWritePc_i,
	peWriteEn_i,
	peWriteMtIdx_i,
	peWriteSubIdx_i,
	peWriteData_i,
	readMtIdx_o,
	readSubIdx_o,
	readData_i,
	writeEn_o,
	writeMtIdx_o,
	writeSubIdx_o,
	writeData_o,
	rtCmdVld_o,
	rtCmd_o,
	rtCmdRdy_i,
	miscRtVld_o,
	miscRtInfo_o
);
	reg _sv2v_0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [3:0] uopVld_i;  // 输入 uopVld
	input wire [1487:0] uop_i;  // 输入 uop
	output reg [3:0] uopRdy_o;  // 输出 uopRdy
	output reg resVme2rvvVld_o;  // 输出 resVme2rvvVld
	output reg [260:0] resVme2rvv_o;  // 输出 rvv
	input wire resVme2rvvRdy_i;  // 输入 resVme2rvvRdy
	output reg vmelsuVld_o;  // 输出 vmelsuVld
	output reg [162:0] vmelsu_o;  // 输出 vmelsu
	input wire vmelsuRdy_i;  // 输入 vmelsuRdy
	input wire vmelsuresVld_i;  // 输入 vmelsuresVld
	input wire [162:0] vmelsures_i;  // 输入 vmelsures
	output reg vmelsuresRdy_o;  // 输出 vmelsuresRdy
	output reg [3:0] peCmdVld_o;  // 输出 peCmdVld
	input wire [3:0] peCmdRdy_i;  // 输入 peCmdRdy
	input wire peBusy_i;  // 输入 peBusy
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;  // 输入 inp
		sv2v_cast_32_signed = inp;
	endfunction
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peReadMtIdx_i;  // 输入 peReadMtIdx
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peReadSubIdx_i;  // 输入 peReadSubIdx
	input wire [127:0] peReadPc_i;  // 输入 peReadPc
	input wire [127:0] peWritePc_i;  // 输入 peWritePc
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 16) - 1:0] peWriteEn_i;  // 输入 peWriteEn
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peWriteMtIdx_i;  // 输入 peWriteMtIdx
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peWriteSubIdx_i;  // 输入 peWriteSubIdx
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] peWriteData_i;  // 输入 peWriteData
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] readMtIdx_o;  // 输出 readMtIdx
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] readSubIdx_o;  // 输出 readSubIdx
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] readData_i;  // 输入 readData
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 16) - 1:0] writeEn_o;  // 输出 writeEn
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] writeMtIdx_o;  // 输出 writeMtIdx
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] writeSubIdx_o;  // 输出 writeSubIdx
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] writeData_o;  // 输出 writeData
	output wire rtCmdVld_o;  // 输出 rtCmdVld
	output wire [52:0] rtCmd_o;  // 输出 rtCmd
	input wire rtCmdRdy_i;  // 输入 rtCmdRdy
	output reg miscRtVld_o;  // 输出 miscRtVld
	output wire [35:0] miscRtInfo_o;  // 输出 miscRtInfo
	wire isStore;
	wire isLoad;
	reg isMv2Rvv;
	reg isMv2Vme;
	reg isZero;
	reg [3:0] isPe;
	assign isStore = ((((!peBusy_i && uopVld_i[0]) && uop_i[317]) && uop_i[316]) && vmelsuRdy_i) && (!uop_i[4] || rtCmdRdy_i);
	assign isLoad = ((((!peBusy_i && uopVld_i[0]) && uop_i[317]) && !uop_i[316]) && vmelsuresVld_i) && (!uop_i[4] || rtCmdRdy_i);
	localparam OPFVV = 3'b001;
	localparam OPIVV = 3'b000;
	always @(*) begin
		if (_sv2v_0)
			;
		isPe = 'b0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				case (uop_i[(i * 372) + 325-:3])
					OPIVV, OPFVV: isPe[i] = uopVld_i[i] && !uop_i[(i * 372) + 317];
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
		case (uop_i[325-:3])
			OPMVX:
				case (uop_i[331-:6])
					VWRXUNARY0: begin
						isZero = (((!peBusy_i && uopVld_i[0]) && !uop_i[317]) && (uop_i[322-:5] == VTZERO)) && rtCmdRdy_i;
						isMv2Rvv = ((!peBusy_i && uopVld_i[0]) && !uop_i[317]) && (uop_i[322-:5] == VTMVVT);
					end
					VCOMPRESS_VTMVTV: isMv2Vme = ((!peBusy_i && uopVld_i[0]) && !uop_i[317]) && (!uop_i[4] || rtCmdRdy_i);
				endcase
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		peCmdVld_o = {3'sd0, isPe[0] && rtCmdRdy_i};
		begin : sv2v_autoblock_2
			reg signed [31:0] i;
			for (i = 1; i < 4; i = i + 1)
				peCmdVld_o[i] = peCmdVld_o[i - 1] && isPe[i];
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
			tile = uop_i[9-:4];
		else
			case (uop_i[280-:3])
				3'd2: tile = uop_i[274-:4];
				3'd3: tile = {uop_i[274-:3], 1'b0};
				default: tile = {uop_i[274-:2], 2'b00};
			endcase
	end
	assign pattern = uop_i[270];
	assign index = uop_i[269-:4];
	assign vstart = uop_i[315-:7];
	assign tm = uop_i[296-:5];
	assign tn = ((isStore || isLoad) & (uop_i[291-:5] > 16) ? 16 : uop_i[291-:5]);
	assign uop_index = uop_i[2-:3];
	barrel_shifter #(.DATA_WIDTH(16)) u_prestart(
		.din_i(16'b1111111111111111),
		.shift_amount_i(vstart[3:0]),
		.shift_mode_i(2'b00),
		.dout_o(notVstart)
	);
	barrel_shifter #(.DATA_WIDTH(16)) u_tailtm(
		.din_i(16'b1111111111111111),
		.shift_amount_i(tm[3:0]),
		.shift_mode_i(2'b00),
		.dout_o(tailTmTmp)
	);
	barrel_shifter #(.DATA_WIDTH(16)) u_tailtn(
		.din_i(16'b1111111111111111),
		.shift_amount_i(tn[3:0]),
		.shift_mode_i(2'b00),
		.dout_o(tailTnTmp)
	);
	assign notTailTm = {16 {tm[4]}} | ~tailTmTmp;
	assign notTailTn = {16 {tn[4]}} | ~tailTnTmp;
	assign bodyTm = notVstart & notTailTm;
	assign bodyTn = notVstart & notTailTn;
	always @(*) begin
		if (_sv2v_0)
			;
		vsrc = 'b0;
		resVme2rvv_o = 'b0;
		vmelsu_o = 'b0;
		case (1'b1)
			isMv2Vme: vsrc = uop_i[137-:128];
			isLoad: vsrc = vmelsures_i[127-:128];
			isMv2Rvv: begin
				resVme2rvv_o[260-:32] = uop_i[371-:32];
				resVme2rvv_o[228-:4] = uop_i[335-:4];
				resVme2rvv_o[224-:128] = vdst;
				resVme2rvv_o[96] = 1'b1;
				resVme2rvv_o[95-:16] = 'b0;
				resVme2rvv_o[79-:80] = 'b0;
			end
			isStore: begin
				vmelsu_o[162-:32] = uop_i[371-:32];
				vmelsu_o[130-:3] = uop_index;
				vmelsu_o[127-:128] = vdst;
			end
		endcase
	end
	assign mvlsuWriteMtIdx = mvlsuReadMtIdx;
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;  // 输入 inp
		sv2v_cast_4 = inp;
	endfunction
	function automatic signed [3:0] sv2v_cast_4_signed;
		input reg signed [3:0] inp;  // 输入 inp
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
		case (uop_i[280-:3])
			3'd2: begin : sv2v_autoblock_3
				reg signed [31:0] i;
				for (i = 0; i < 4; i = i + 1)
					if (pattern) begin
						mvlsuReadMtIdx[(0 + i) * 4+:4] = tile;
						mvlsuReadSubIdx[(0 + i) * 4+:4] = sv2v_cast_4(index / 4) + sv2v_cast_4_signed((i * 16) / 4);
						vdst[i * 32+:32] = {readData_i[((0 + i) * 128) + ({2'b11, index[1:0]} * 8)+:8], readData_i[((0 + i) * 128) + ({2'b10, index[1:0]} * 8)+:8], readData_i[((0 + i) * 128) + ({2'b01, index[1:0]} * 8)+:8], readData_i[((0 + i) * 128) + ({2'b00, index[1:0]} * 8)+:8]};
						mvlsuWriteSubIdx[(0 + i) * 4+:4] = mvlsuReadSubIdx[(0 + i) * 4+:4];
						{mvlsuWriteEn[((0 + i) * 16) + ({2'b00, index[1:0]} + 4'd12)], mvlsuWriteEn[((0 + i) * 16) + ({2'b00, index[1:0]} + 4'd8)], mvlsuWriteEn[((0 + i) * 16) + ({2'b00, index[1:0]} + 4'd4)], mvlsuWriteEn[((0 + i) * 16) + {2'b00, index[1:0]}]} = {bodyTn[4 * i+:4]};
						{mvlsuWriteData[((0 + i) * 128) + ({2'b11, index[1:0]} * 8)+:8], mvlsuWriteData[((0 + i) * 128) + ({2'b10, index[1:0]} * 8)+:8], mvlsuWriteData[((0 + i) * 128) + ({2'b01, index[1:0]} * 8)+:8], mvlsuWriteData[((0 + i) * 128) + ({2'b00, index[1:0]} * 8)+:8]} = vsrc[i * 32+:32];
					end
					else begin
						mvlsuReadMtIdx[(0 + i) * 4+:4] = tile;
						mvlsuReadSubIdx[(0 + i) * 4+:4] = sv2v_cast_4(((index / 4) * 16) / 4) + sv2v_cast_4_signed(i);
						vdst[i * 32+:32] = readData_i[((0 + i) * 128) + ({index[1:0], 2'b00} * 8)+:32];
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
						vdst[(i * 2) * 32+:64] = {readData_i[((0 + ((2 * i) + 1)) * 128) + ({index[1], 1'b1, index[0], 1'b0} * 8)+:16], readData_i[((0 + ((2 * i) + 1)) * 128) + ({index[1], 1'b0, index[0], 1'b0} * 8)+:16], readData_i[((0 + (2 * i)) * 128) + ({index[1], 1'b1, index[0], 1'b0} * 8)+:16], readData_i[((0 + (2 * i)) * 128) + ({index[1], 1'b0, index[0], 1'b0} * 8)+:16]};
						mvlsuWriteSubIdx[(0 + (2 * i)) * 4+:4] = mvlsuReadSubIdx[(0 + (2 * i)) * 4+:4];
						mvlsuWriteSubIdx[(0 + ((2 * i) + 1)) * 4+:4] = mvlsuReadSubIdx[(0 + ((2 * i) + 1)) * 4+:4];
						{mvlsuWriteEn[((0 + ((2 * i) + 1)) * 16) + {index[1], 1'b1, index[0], 1'b0}+:2], mvlsuWriteEn[((0 + ((2 * i) + 1)) * 16) + {index[1], 1'b0, index[0], 1'b0}+:2], mvlsuWriteEn[((0 + (2 * i)) * 16) + {index[1], 1'b1, index[0], 1'b0}+:2], mvlsuWriteEn[((0 + (2 * i)) * 16) + {index[1], 1'b0, index[0], 1'b0}+:2]} = {{2 {bodyTn[(((uop_index[0] * 16) / 2) + (4 * i)) + 3]}}, {2 {bodyTn[(((uop_index[0] * 16) / 2) + (4 * i)) + 2]}}, {2 {bodyTn[(((uop_index[0] * 16) / 2) + (4 * i)) + 1]}}, {2 {bodyTn[((uop_index[0] * 16) / 2) + (4 * i)]}}};
						{mvlsuWriteData[((0 + ((2 * i) + 1)) * 128) + ({index[1], 1'b1, index[0], 1'b0} * 8)+:16], mvlsuWriteData[((0 + ((2 * i) + 1)) * 128) + ({index[1], 1'b0, index[0], 1'b0} * 8)+:16], mvlsuWriteData[((0 + (2 * i)) * 128) + ({index[1], 1'b1, index[0], 1'b0} * 8)+:16], mvlsuWriteData[((0 + (2 * i)) * 128) + ({index[1], 1'b0, index[0], 1'b0} * 8)+:16]} = vsrc[(i * 2) * 32+:64];
					end
					else begin
						mvlsuReadMtIdx[(0 + i) * 4+:4] = {tile[3:1], index[1]};
						mvlsuReadSubIdx[(0 + i) * 4+:4] = sv2v_cast_4(((index / 4) * 16) / 4) + sv2v_cast_4({uop_index[0], i[0:0]});
						vdst[(i * 2) * 32+:64] = {readData_i[((0 + i) * 128) + ({1'b1, index[0], 2'b00} * 8)+:32], readData_i[((0 + i) * 128) + ({1'b0, index[0], 2'b00} * 8)+:32]};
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
						vdst[(i * 4) * 32+:128] = {readData_i[((0 + ((2 * i) + 1)) * 128) + (({1'b0, index[0], 2'b00} + 4'd8) * 8)+:32], readData_i[((0 + ((2 * i) + 1)) * 128) + ({1'b0, index[0], 2'b00} * 8)+:32], readData_i[((0 + (2 * i)) * 128) + (({1'b0, index[0], 2'b00} + 4'd8) * 8)+:32], readData_i[((0 + (2 * i)) * 128) + ({1'b0, index[0], 2'b00} * 8)+:32]};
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
						vdst[(i * 4) * 32+:128] = {readData_i[((0 + ((2 * i) + 1)) * 128) + ({index[0], 3'b000} * 8)+:64], readData_i[((0 + (2 * i)) * 128) + ({index[0], 3'b000} * 8)+:64]};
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
		.q_o(cnt),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(cntEn),
		.c_i(cntCr),
		.d_i(cnt + 2'd1)
	);
	reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 16) - 1:0] zeroWriteEn;
	reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] zeroWriteMtIdx;
	reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] zeroWriteSubIdx;
	function automatic [15:0] sv2v_cast_16;
		input reg [15:0] inp;  // 输入 inp
		sv2v_cast_16 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		zeroWriteEn = 'b0;
		zeroWriteMtIdx = 'b0;
		zeroWriteSubIdx = 'b0;
		case (uop_i[280-:3])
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
		vmelsuVld_o = 'b0;
		resVme2rvvVld_o = 'b0;
		uopRdy_o = 'b0;
		vmelsuresRdy_o = 'b0;
		case (1'b1)
			isStore: begin
				vmelsuVld_o = 1'b1;
				uopRdy_o[0] = 1'b1;
			end
			isLoad: begin
				uopRdy_o[0] = 1'b1;
				vmelsuresRdy_o = 1'b1;
			end
			isMv2Rvv: begin
				resVme2rvvVld_o = 1'b1;
				uopRdy_o[0] = resVme2rvvRdy_i;
			end
			isMv2Vme: uopRdy_o[0] = 1'b1;
			isZero: uopRdy_o[0] = cntCr;
			default: uopRdy_o = peCmdRdy_i;
		endcase
	end
	reg [127:0] readMtPc;
	reg [127:0] writeMtPc;
	always @(*) begin
		if (_sv2v_0)
			;
		case (1'b1)
			isMv2Rvv, isStore: begin
				readMtPc[0+:32] = uop_i[371-:32];
				readMtPc[32+:32] = uop_i[371-:32];
				readMtPc[64+:32] = uop_i[371-:32];
				readMtPc[96+:32] = uop_i[371-:32];
				writeMtPc = 'b0;
				readMtIdx_o = mvlsuReadMtIdx;
				readSubIdx_o = mvlsuReadSubIdx;
				writeEn_o = 'b0;
				writeMtIdx_o = 'b0;
				writeSubIdx_o = 'b0;
				writeData_o = 'b0;
			end
			isMv2Vme, isLoad: begin
				readMtPc = 'b0;
				writeMtPc[0+:32] = uop_i[371-:32];
				writeMtPc[32+:32] = uop_i[371-:32];
				writeMtPc[64+:32] = uop_i[371-:32];
				writeMtPc[96+:32] = uop_i[371-:32];
				readMtIdx_o = 'b0;
				readSubIdx_o = 'b0;
				writeEn_o = mvlsuWriteEn;
				writeMtIdx_o = mvlsuWriteMtIdx;
				writeSubIdx_o = mvlsuWriteSubIdx;
				writeData_o = mvlsuWriteData;
			end
			isZero: begin
				readMtPc = 'b0;
				writeMtPc[0+:32] = uop_i[371-:32];
				writeMtPc[32+:32] = uop_i[371-:32];
				writeMtPc[64+:32] = uop_i[371-:32];
				writeMtPc[96+:32] = uop_i[371-:32];
				readMtIdx_o = 'b0;
				readSubIdx_o = 'b0;
				writeEn_o = zeroWriteEn;
				writeMtIdx_o = zeroWriteMtIdx;
				writeSubIdx_o = zeroWriteSubIdx;
				writeData_o = 'b0;
			end
			default: begin
				readMtPc = peReadPc_i;
				writeMtPc = peWritePc_i;
				readMtIdx_o = peReadMtIdx_i;
				readSubIdx_o = peReadSubIdx_i;
				writeEn_o = peWriteEn_i;
				writeMtIdx_o = peWriteMtIdx_i;
				writeSubIdx_o = peWriteSubIdx_i;
				writeData_o = peWriteData_i;
			end
		endcase
	end
	assign rtCmdVld_o = (isPe[0] ? &(peCmdVld_o & peCmdRdy_i) : ((!isMv2Rvv & uopVld_i[0]) & uopRdy_o[0]) & uop_i[3]);
	assign rtCmd_o[52-:32] = uop_i[371-:32];
	assign rtCmd_o[20-:4] = uop_i[339-:4];
	assign rtCmd_o[16] = isStore;
	assign rtCmd_o[15] = isLoad;
	assign rtCmd_o[14] = isMv2Vme;
	assign rtCmd_o[13] = isZero;
	assign rtCmd_o[12] = isPe[0];
	assign rtCmd_o[11-:4] = tile;
	assign rtCmd_o[7-:4] = index;
	assign rtCmd_o[3] = pattern;
	assign rtCmd_o[2-:3] = uop_i[280-:3];
	assign miscRtInfo_o[35-:32] = uop_i[371-:32];
	assign miscRtInfo_o[3-:4] = tile;
	always @(*) begin
		if (_sv2v_0)
			;
		case (1'b1)
			isStore, isLoad, isMv2Vme: miscRtVld_o = (uopVld_i[0] & uopRdy_o[0]) & uop_i[3];
			isZero: miscRtVld_o = (uopVld_i[0] & uopRdy_o[0]) & cntCr;
			default: miscRtVld_o = 'b0;
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
