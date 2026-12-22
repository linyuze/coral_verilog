// 入口 uopVld / uopRdy → zvtCtrl → zvtPeArray ↔ zvtMt → retire_rows。访存走单独的 LSU 接口。flush 取消在途操作。
// 原始实现  hdl/verilog/rvv/design/Zvt/zvt.sv
// 直接子实例  21 个，按下方实例名查找
// CoralNPU M4 | zvt | SV → Verilog
module zvt (
	clk,
	rst_n,
	uopVld,
	uop,
	uopRdy,
	res_vme2rvv_vld,
	res_vme2rvv,
	res_vme2rvv_rdy,
	uop_vme2lsu_vld,
	uop_vme2lsu,
	uop_vme2lsu_rdy,
	uop_lsu2vme_vld,
	uop_lsu2vme,
	uop_lsu2vme_rdy,
	fpexpVld,
	fpexp,
	fpexpRdy,
	vmeRtVld,
	vmeRt,
	vmeRtRdy,
	flush,
	zvtBusy
);
	reg _sv2v_0;
	input wire clk;
	input wire rst_n;
	input wire [3:0] uopVld;
	input wire [1487:0] uop;
	output wire [3:0] uopRdy;
	output wire res_vme2rvv_vld;
	output wire [260:0] res_vme2rvv;
	input wire res_vme2rvv_rdy;
	output wire uop_vme2lsu_vld;
	output wire [162:0] uop_vme2lsu;
	input wire uop_vme2lsu_rdy;
	input wire uop_lsu2vme_vld;
	input wire [162:0] uop_lsu2vme;
	output wire uop_lsu2vme_rdy;
	output wire vmeRtVld;
	output wire [8241:0] vmeRt;
    reg [8241:8192] retire_control;
	input wire vmeRtRdy;
	output wire fpexpVld;
	output wire [4:0] fpexp;
	input wire fpexpRdy;
	input wire flush;
	output wire zvtBusy;
	wire vmelsuVld;
	wire [162:0] vmelsu;
	wire vmelsuRdy;
	wire vmelsuAfull;
	wire vmelsuAempty;
	wire vmelsuresVld;
	wire [162:0] vmelsures;
	wire vmelsuresRdy;
	wire vmelsuresAfull;
	wire vmelsuresAempty;
	wire [3:0] peCmdVld;
	wire [3:0] peCmdRdy;
	wire peBusy;
	wire [127:0] peReadPc;
	wire [127:0] peWritePc;
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peReadMtIdx;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peReadSubIdx;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 16) - 1:0] peWriteEn;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peWriteMtIdx;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] peWriteSubIdx;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] peWriteData;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] readMtIdx;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] readSubIdx;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] readData;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 16) - 1:0] writeEn;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] writeMtIdx;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] writeSubIdx;
	wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] writeData;
	wire rtCmdVld;
	wire [52:0] rtCmd;
	wire rtCmdRdy;
	wire miscRtVld;
	wire [3:0] peRtVld;
	wire miscRtVldD1;
	wire [3:0] blkRtVld;
	wire [35:0] miscRtInfo;
	wire [163:0] peRtInfo;

  // zvtCtrl  |  接收矩阵微操作
	zvt_ctrl zvtCtrl(
		.clk(clk),
		.rst_n(rst_n),
		.uopVld(uopVld),
		.uop(uop),
		.uopRdy(uopRdy),
		.resVme2rvvVld(res_vme2rvv_vld),
		.resVme2rvv(res_vme2rvv),
		.resVme2rvvRdy(res_vme2rvv_rdy),
		.vmelsuVld(vmelsuVld),
		.vmelsu(vmelsu),
		.vmelsuRdy(vmelsuRdy),
		.vmelsuresVld(vmelsuresVld),
		.vmelsures(vmelsures),
		.vmelsuresRdy(vmelsuresRdy),
		.peCmdVld(peCmdVld),
		.peCmdRdy(peCmdRdy),
		.peBusy(peBusy || |blkRtVld),
		.peReadMtIdx(peReadMtIdx),
		.peReadSubIdx(peReadSubIdx),
		.peReadPc(peReadPc),
		.peWritePc(peWritePc),
		.peWriteEn(peWriteEn),
		.peWriteMtIdx(peWriteMtIdx),
		.peWriteSubIdx(peWriteSubIdx),
		.peWriteData(peWriteData),
		.readMtIdx(readMtIdx),
		.readSubIdx(readSubIdx),
		.readData(readData),
		.writeEn(writeEn),
		.writeMtIdx(writeMtIdx),
		.writeSubIdx(writeSubIdx),
		.writeData(writeData),
		.rtCmdVld(rtCmdVld),
		.rtCmd(rtCmd),
		.rtCmdRdy(rtCmdRdy),
		.miscRtVld(miscRtVld),
		.miscRtInfo(miscRtInfo)
	);
	assign vmelsuRdy = ~vmelsuAfull;
	assign uop_vme2lsu_vld = ~vmelsuAempty;
	assign uop_lsu2vme_rdy = ~vmelsuresAfull;
	assign vmelsuresVld = ~vmelsuresAempty;
	multi_fifo_2C795 #(
		.M(1),
		.N(1),
		.DEPTH(2),
		.ASYNC_RSTN(1'b1)
	) u_vmelsu_rs(
		.clk(clk),
		.rst_n(rst_n),
		.push(vmelsuVld & vmelsuRdy),
		.pushRdy(),
		.datain(vmelsu),
		.pop(uop_vme2lsu_vld & uop_vme2lsu_rdy),
		.dataout(uop_vme2lsu),
		.full(),
		.almost_full(vmelsuAfull),
		.empty(),
		.almost_empty(vmelsuAempty),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count(),
		.clear(flush)
	);
	multi_fifo_CA2A0 #(
		.M(1),
		.N(1),
		.DEPTH(2),
		.ASYNC_RSTN(1'b1)
	) u_vmelsures_rs(
		.clk(clk),
		.rst_n(rst_n),
		.push(uop_lsu2vme_vld & uop_lsu2vme_rdy),
		.pushRdy(),
		.datain(uop_lsu2vme),
		.pop(vmelsuresVld & vmelsuresRdy),
		.dataout(vmelsures),
		.full(),
		.almost_full(vmelsuresAfull),
		.empty(),
		.almost_empty(vmelsuresAempty),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count(),
		.clear(flush)
	);

  // zvtPeArray  |  把输入分配到并行计算块
	zvt_pe_array zvtPeArray(
		.clk(clk),
		.rst_n(rst_n),
		.peCmdVld(peCmdVld),
		.peCmd(uop),
		.peCmdRdy(peCmdRdy),
		.readMtIdx(peReadMtIdx),
		.readSubIdx(peReadSubIdx),
		.readData(readData),
		.readPc(peReadPc),
		.writePc(peWritePc),
		.writeEn(peWriteEn),
		.writeMtIdx(peWriteMtIdx),
		.writeSubIdx(peWriteSubIdx),
		.writeData(peWriteData),
		.fpexpVld(fpexpVld),
		.fpexp(fpexp),
		.fpexpRdy(fpexpRdy),
		.peRtVld(peRtVld),
		.peRtInfo(peRtInfo),
		.flush(flush),
		.busy(peBusy)
	);
	wire vmeRtCmdVld;
	wire vmeRtCmdVldD1;
	wire [52:0] vmeRtCmd;
	wire [52:0] vmeRtCmdD1;
	reg vmeRtCmdPop;
	wire rtCmdAempty;
	multi_fifo_9990B #(
		.M(1),
		.N(1),
		.DEPTH(8),
		.ASYNC_RSTN(1'b1)
	) rtCmdRs(
		.clk(clk),
		.rst_n(rst_n),
		.push(rtCmdVld),
		.datain(rtCmd),
		.pushRdy(rtCmdRdy),
		.pop(vmeRtCmdPop),
		.dataout(vmeRtCmd),
		.full(),
		.almost_full(),
		.empty(),
		.almost_empty(rtCmdAempty),
		.fifo_data(),
		.wptr(),
		.rptr(),
		.entry_count(),
		.clear(flush)
	);
	assign vmeRtCmdVld = ~rtCmdAempty;
	always @(*) begin
		if (_sv2v_0)
			;
		if (vmeRtCmdVld)
			vmeRtCmdPop = (vmeRtCmd[12] ? blkRtVld[3] : miscRtVldD1);
		else
			vmeRtCmdPop = 'b0;
	end
	dff regVmeRtCmdVldD1(
		.q(vmeRtCmdVldD1),
		.d(vmeRtCmdPop),
		.clk(clk),
		.rst_n(rst_n)
	);
	edff_7F4C4 regVmeRtCmdD1(
		.q(vmeRtCmdD1),
		.d(vmeRtCmd),
		.e(vmeRtCmdPop),
		.clk(clk),
		.rst_n(rst_n)
	);
	dff regMiscRtVld(
		.q(miscRtVldD1),
		.clk(clk),
		.rst_n(rst_n),
		.d(miscRtVld)
	);
	dff regBlk0RtVld(
		.q(blkRtVld[0]),
		.clk(clk),
		.rst_n(rst_n),
		.d(peRtVld[0])
	);
	dff regBlk1RtVld(
		.q(blkRtVld[1]),
		.clk(clk),
		.rst_n(rst_n),
		.d(blkRtVld[0])
	);
	dff regBlk3RtVld(
		.q(blkRtVld[3]),
		.clk(clk),
		.rst_n(rst_n),
		.d(blkRtVld[1])
	);
	assign blkRtVld[2] = blkRtVld[1];
	wire [31:0] miscRtInfoPcD1;
	wire [127:0] pcBlkD1;
	dff #(.WIDTH(32)) regMiscRtInfoPc(
		.q(miscRtInfoPcD1),
		.clk(clk),
		.rst_n(rst_n),
		.d(miscRtInfo[35-:32])
	);
	genvar _gv_i_68;
	generate
		for (_gv_i_68 = 0; _gv_i_68 < 4; _gv_i_68 = _gv_i_68 + 1) begin : genblk1
			localparam i = _gv_i_68;
			dff #(.WIDTH(32)) regBlk0Pc(
				.q(pcBlkD1[i * 32+:32]),
				.clk(clk),
				.rst_n(rst_n),
				.d(peRtInfo[(i * 41) + 40-:32])
			);
		end
	endgenerate
	reg [19:0] statusBlk;
	wire [19:0] statusBlkD1;
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				begin
					statusBlk[i * 5+:5] = 1'sb0;
					if (blkRtVld[i]) begin
						statusBlk[(i * 5) + 2] = peRtInfo[(i * 41) + 2];
						statusBlk[(i * 5) + 4] = peRtInfo[(i * 41) + 4];
					end
					else begin
						statusBlk[(i * 5) + 2] = statusBlkD1[(i * 5) + 2] | peRtInfo[(i * 41) + 2];
						statusBlk[(i * 5) + 4] = statusBlkD1[(i * 5) + 4] | peRtInfo[(i * 41) + 4];
					end
				end
		end
	end
	genvar _gv_i_69;
	generate
		for (_gv_i_69 = 0; _gv_i_69 < 4; _gv_i_69 = _gv_i_69 + 1) begin : genblk2
			localparam i = _gv_i_69;
			dff #(.WIDTH(5)) regBlk0Status(
				.q(statusBlkD1[i * 5+:5]),
				.clk(clk),
				.rst_n(rst_n),
				.d(statusBlk[i * 5+:5])
			);
		end
	endgenerate
	wire [3:0] miscRtMtIdxD1;
	wire [3:0] blk0RtMtIdx;
	wire [3:0] blk1RtMtIdx;
	wire [3:0] blk2RtMtIdx;
	wire [3:0] blk3RtMtIdx;
	dff #(.WIDTH(4)) regMiscRtMtIdx(
		.q(miscRtMtIdxD1),
		.clk(clk),
		.rst_n(rst_n),
		.d(miscRtInfo[3-:4])
	);
	dff #(.WIDTH(4)) regBlk0RtMtIdx(
		.q(blk0RtMtIdx),
		.clk(clk),
		.rst_n(rst_n),
		.d(peRtInfo[8-:4])
	);
	dff #(.WIDTH(4)) regBlk1RtMtIdx(
		.q(blk1RtMtIdx),
		.clk(clk),
		.rst_n(rst_n),
		.d(blk0RtMtIdx)
	);
	dff #(.WIDTH(4)) regBlk3RtMtIdx(
		.q(blk3RtMtIdx),
		.clk(clk),
		.rst_n(rst_n),
		.d(blk1RtMtIdx)
	);
	assign blk2RtMtIdx = blk1RtMtIdx;
	reg [63:0] rvviMtIdx;
	reg [127:0] rvviSubVld;
	reg [511:0] rvviSubIdx;
	wire [16383:0] rvviMtData;
	localparam BLKID0 = 0;
	localparam BLKID1 = 1;
	localparam BLKID2 = 2;
	localparam BLKID3 = 3;
	always @(*) begin
		if (_sv2v_0)
			;
		rvviMtIdx = 1'sbx;
		rvviSubVld = 'b0;
		rvviSubIdx = 1'sbx;
		if (miscRtVldD1)
			case (vmeRtCmd[2-:3])
				3'd2: begin
					rvviMtIdx[0+:4] = miscRtMtIdxD1;
					rvviMtIdx[16+:4] = miscRtMtIdxD1;
					rvviMtIdx[32+:4] = miscRtMtIdxD1;
					rvviMtIdx[48+:4] = miscRtMtIdxD1;
					begin : sv2v_autoblock_2
						reg signed [31:0] i;
						for (i = 0; i < 2; i = i + 1)
							begin : sv2v_autoblock_3
								reg signed [31:0] j;
								for (j = 0; j < 2; j = j + 1)
									begin
										rvviSubVld[0 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[32 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[64 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[96 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubIdx[(0 + (((i * 16) / 8) + j)) * 4+:4] = ((i * 16) / 4) + j;
										rvviSubIdx[(32 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 2) + j;
										rvviSubIdx[(64 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 8) + j;
										rvviSubIdx[(96 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 10) + j;
									end
							end
					end
				end
				3'd3: begin
					rvviMtIdx[0+:4] = miscRtMtIdxD1;
					rvviMtIdx[4+:4] = miscRtMtIdxD1 + 'd1;
					rvviMtIdx[16+:4] = miscRtMtIdxD1;
					rvviMtIdx[20+:4] = miscRtMtIdxD1 + 'd1;
					rvviMtIdx[32+:4] = miscRtMtIdxD1;
					rvviMtIdx[36+:4] = miscRtMtIdxD1 + 'd1;
					rvviMtIdx[48+:4] = miscRtMtIdxD1;
					rvviMtIdx[52+:4] = miscRtMtIdxD1 + 'd1;
					begin : sv2v_autoblock_4
						reg signed [31:0] i;
						for (i = 0; i < 2; i = i + 1)
							begin : sv2v_autoblock_5
								reg signed [31:0] j;
								for (j = 0; j < 2; j = j + 1)
									begin
										rvviSubVld[0 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[8 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[32 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[40 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[64 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[72 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[96 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[104 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubIdx[(0 + (((i * 16) / 8) + j)) * 4+:4] = ((i * 16) / 4) + j;
										rvviSubIdx[(8 + (((i * 16) / 8) + j)) * 4+:4] = ((i * 16) / 4) + j;
										rvviSubIdx[(32 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 2) + j;
										rvviSubIdx[(40 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 2) + j;
										rvviSubIdx[(64 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 8) + j;
										rvviSubIdx[(72 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 8) + j;
										rvviSubIdx[(96 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 10) + j;
										rvviSubIdx[(104 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 10) + j;
									end
							end
					end
				end
				default: begin
					rvviMtIdx[0+:4] = miscRtMtIdxD1;
					rvviMtIdx[4+:4] = miscRtMtIdxD1 + 'd1;
					rvviMtIdx[8+:4] = miscRtMtIdxD1 + 'd2;
					rvviMtIdx[12+:4] = miscRtMtIdxD1 + 'd3;
					rvviMtIdx[16+:4] = miscRtMtIdxD1;
					rvviMtIdx[20+:4] = miscRtMtIdxD1 + 'd1;
					rvviMtIdx[24+:4] = miscRtMtIdxD1 + 'd2;
					rvviMtIdx[28+:4] = miscRtMtIdxD1 + 'd3;
					rvviMtIdx[32+:4] = miscRtMtIdxD1;
					rvviMtIdx[36+:4] = miscRtMtIdxD1 + 'd1;
					rvviMtIdx[40+:4] = miscRtMtIdxD1 + 'd2;
					rvviMtIdx[44+:4] = miscRtMtIdxD1 + 'd3;
					rvviMtIdx[48+:4] = miscRtMtIdxD1;
					rvviMtIdx[52+:4] = miscRtMtIdxD1 + 'd1;
					rvviMtIdx[56+:4] = miscRtMtIdxD1 + 'd2;
					rvviMtIdx[60+:4] = miscRtMtIdxD1 + 'd3;
					begin : sv2v_autoblock_6
						reg signed [31:0] i;
						for (i = 0; i < 4; i = i + 1)
							begin : sv2v_autoblock_7
								reg signed [31:0] j;
								for (j = 0; j < 2; j = j + 1)
									begin
										rvviSubVld[0 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[8 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[32 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[40 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[80 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[88 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[112 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubVld[120 + (((i * 16) / 8) + j)] = 1'b1;
										rvviSubIdx[(0 + (((i * 16) / 8) + j)) * 4+:4] = ((i * 16) / 4) + j;
										rvviSubIdx[(8 + (((i * 16) / 8) + j)) * 4+:4] = ((i * 16) / 4) + j;
										rvviSubIdx[(32 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 2) + j;
										rvviSubIdx[(40 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 2) + j;
										rvviSubIdx[(80 + (((i * 16) / 8) + j)) * 4+:4] = ((i * 16) / 4) + j;
										rvviSubIdx[(88 + (((i * 16) / 8) + j)) * 4+:4] = ((i * 16) / 4) + j;
										rvviSubIdx[(112 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 2) + j;
										rvviSubIdx[(120 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 2) + j;
									end
							end
					end
				end
			endcase
		else begin
			if (blkRtVld[0]) begin
				rvviMtIdx[0+:4] = blk0RtMtIdx;
				rvviMtIdx[4+:4] = blk0RtMtIdx + 'd1;
				rvviMtIdx[8+:4] = blk0RtMtIdx + 'd2;
				rvviMtIdx[12+:4] = blk0RtMtIdx + 'd3;
				begin : sv2v_autoblock_8
					reg signed [31:0] i;
					for (i = 0; i < 4; i = i + 1)
						begin : sv2v_autoblock_9
							reg signed [31:0] j;
							for (j = 0; j < 2; j = j + 1)
								begin
									rvviSubVld[0 + (((i * 16) / 8) + j)] = 1'b1;
									rvviSubVld[8 + (((i * 16) / 8) + j)] = 1'b1;
									rvviSubIdx[(0 + (((i * 16) / 8) + j)) * 4+:4] = ((i * 16) / 4) + j;
									rvviSubIdx[(8 + (((i * 16) / 8) + j)) * 4+:4] = ((i * 16) / 4) + j;
								end
						end
				end
			end
			if (blkRtVld[1] || blkRtVld[2]) begin
				rvviMtIdx[16+:4] = blk1RtMtIdx;
				rvviMtIdx[20+:4] = blk1RtMtIdx + 'd1;
				rvviMtIdx[24+:4] = blk1RtMtIdx + 'd2;
				rvviMtIdx[28+:4] = blk1RtMtIdx + 'd3;
				rvviMtIdx[32+:4] = blk1RtMtIdx;
				rvviMtIdx[36+:4] = blk1RtMtIdx + 'd1;
				rvviMtIdx[40+:4] = blk1RtMtIdx + 'd2;
				rvviMtIdx[44+:4] = blk1RtMtIdx + 'd3;
				begin : sv2v_autoblock_10
					reg signed [31:0] i;
					for (i = 0; i < 4; i = i + 1)
						begin : sv2v_autoblock_11
							reg signed [31:0] j;
							for (j = 0; j < 2; j = j + 1)
								begin
									rvviSubVld[32 + (((i * 16) / 8) + j)] = 1'b1;
									rvviSubVld[40 + (((i * 16) / 8) + j)] = 1'b1;
									rvviSubVld[80 + (((i * 16) / 8) + j)] = 1'b1;
									rvviSubVld[88 + (((i * 16) / 8) + j)] = 1'b1;
									rvviSubIdx[(32 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 2) + j;
									rvviSubIdx[(40 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 2) + j;
									rvviSubIdx[(80 + (((i * 16) / 8) + j)) * 4+:4] = ((i * 16) / 4) + j;
									rvviSubIdx[(88 + (((i * 16) / 8) + j)) * 4+:4] = ((i * 16) / 4) + j;
								end
						end
				end
			end
			if (blkRtVld[3]) begin
				rvviMtIdx[48+:4] = blk3RtMtIdx;
				rvviMtIdx[52+:4] = blk3RtMtIdx + 'd1;
				rvviMtIdx[56+:4] = blk3RtMtIdx + 'd2;
				rvviMtIdx[60+:4] = blk3RtMtIdx + 'd3;
				begin : sv2v_autoblock_12
					reg signed [31:0] i;
					for (i = 0; i < 4; i = i + 1)
						begin : sv2v_autoblock_13
							reg signed [31:0] j;
							for (j = 0; j < 2; j = j + 1)
								begin
									rvviSubVld[112 + (((i * 16) / 8) + j)] = 1'b1;
									rvviSubVld[120 + (((i * 16) / 8) + j)] = 1'b1;
									rvviSubIdx[(112 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 2) + j;
									rvviSubIdx[(120 + (((i * 16) / 8) + j)) * 4+:4] = (((i * 16) / 4) + 2) + j;
								end
						end
				end
			end
		end
	end

  // zvtMt  |  矩阵寄存器存储体
	zvt_mt zvtMt(
		.clk(clk),
		.rst_n(rst_n),
		.readMtIdx(readMtIdx),
		.readSubIdx(readSubIdx),
		.readData(readData),
		.rvviMtIdx(rvviMtIdx),
		.rvviSubIdx(rvviSubIdx),
		.rvviReadData(rvviMtData),
		.writeEn(writeEn),
		.writeMtIdx(writeMtIdx),
		.writeSubIdx(writeSubIdx),
		.writeData(writeData)
	);
	wire [17239:0] mtInfo;
	wire [3:0] mtInfoRdy;
	wire [3:0] mtRtInfoVld;
	wire [17239:0] mtRtInfo;
	wire [3:0] mtInfoAempty;
	genvar _gv_i_70;
	generate
		for (_gv_i_70 = 0; _gv_i_70 < 4; _gv_i_70 = _gv_i_70 + 1) begin : genblk3
			localparam i = _gv_i_70;
			assign mtInfo[(i * 4310) + 4309] = blkRtVld[i] || miscRtVldD1;
			assign mtInfo[(i * 4310) + 4308-:32] = (miscRtVldD1 ? miscRtInfoPcD1 : pcBlkD1[i * 32+:32]);
			assign mtInfo[(i * 4310) + 4276-:5] = statusBlkD1[i * 5+:5];
			assign mtInfo[(i * 4310) + 4271-:16] = rvviMtIdx[4 * (i * 4)+:16];
			assign mtInfo[(i * 4310) + 4255-:32] = rvviSubVld[8 * (i * 4)+:32];
			assign mtInfo[(i * 4310) + 4223-:128] = rvviSubIdx[4 * (8 * (i * 4))+:128];
			assign mtInfo[(i * 4310) + 4095-:4096] = rvviMtData[128 * (8 * (i * 4))+:4096];
		end
	endgenerate
	genvar _gv_i_71;
	generate
		for (_gv_i_71 = 0; _gv_i_71 < 4; _gv_i_71 = _gv_i_71 + 1) begin : store_mt_info
			localparam i = _gv_i_71;
			multi_fifo_ABB4F #(
				.M(1),
				.N(1),
				.DEPTH(8),
				.ASYNC_RSTN(1'b1)
			) mtInfoRs(
				.clk(clk),
				.rst_n(rst_n),
				.push(mtInfo[(i * 4310) + 4309]),
				.datain(mtInfo[i * 4310+:4310]),
				.pushRdy(mtInfoRdy[i]),
				.pop(vmeRtVld & vmeRtRdy),
				.dataout(mtRtInfo[i * 4310+:4310]),
				.full(),
				.almost_full(),
				.empty(),
				.almost_empty(mtInfoAempty[i]),
				.fifo_data(),
				.wptr(),
				.rptr(),
				.entry_count(),
				.clear(flush)
			);
			assign mtRtInfoVld[i] = ~mtInfoAempty[i];
		end
	endgenerate
	assign vmeRtVld = vmeRtCmdVldD1 && &mtRtInfoVld;
	wire [32:1] sv2v_tmp_52C4B;
	assign sv2v_tmp_52C4B = vmeRtCmdD1[52-:32];
	always @(*) retire_control[8241-:32] = sv2v_tmp_52C4B;
	wire [4:1] sv2v_tmp_0F194;
	assign sv2v_tmp_0F194 = vmeRtCmdD1[20-:4];
	always @(*) retire_control[8209-:4] = sv2v_tmp_0F194;
	wire [1:1] sv2v_tmp_17133;
	assign sv2v_tmp_17133 = vmeRtCmdD1[16];
	always @(*) retire_control[8205] = sv2v_tmp_17133;
	always @(*) begin
		if (_sv2v_0)
			;
		case (vmeRtCmdD1[2-:3])
			3'd2: retire_control[8204-:4] = (vmeRtCmdD1[16] ? 'b0 : 4'b0001);
			3'd3:
				if (vmeRtCmdD1[16])
					retire_control[8204-:4] = 'b0;
				else if (vmeRtCmdD1[14] && !vmeRtCmdD1[3])
					retire_control[8204-:4] = (vmeRtCmdD1[5] ? 4'b0010 : 4'b0001);
				else
					retire_control[8204-:4] = 4'b0011;
			default:
				if (vmeRtCmdD1[16])
					retire_control[8204-:4] = 'b0;
				else if (vmeRtCmdD1[14] && !vmeRtCmdD1[3])
					retire_control[8204-:4] = (vmeRtCmdD1[7] ? 4'b1100 : 4'b0011);
				else if (vmeRtCmdD1[14] && vmeRtCmdD1[3])
					retire_control[8204-:4] = (vmeRtCmdD1[5] ? 4'b1010 : 4'b0101);
				else
					retire_control[8204-:4] = 4'b1111;
		endcase
	end
	wire [4:1] sv2v_tmp_C546F;
	assign sv2v_tmp_C546F = vmeRtCmdD1[11-:4];
	always @(*) retire_control[8200-:4] = sv2v_tmp_C546F;
	always @(*) begin
		if (_sv2v_0)
			;
		retire_control[8196-:5] = 'b0;
		begin : sv2v_autoblock_14
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				retire_control[8196-:5] = retire_control[8196-:5] | mtRtInfo[(i * 4310) + 4276-:5];
		end
	end
	// 退休包高 50 位为控制字段，低 8192 位为四个矩阵块的行数据。
    M4TileRetire retire_rows (
        .valid      (vmeRtVld),
        .block_info (mtRtInfo),
        .rows       (vmeRt[8191:0])
    );
    assign vmeRt[8241:8192] = retire_control;
assign zvtBusy = ((peBusy || !vmelsuAempty) || !vmelsuresAempty) || !rtCmdAempty;
	initial _sv2v_0 = 0;
endmodule
