// 矩阵寄存器存储体。按矩阵号和子块号定位读写数据。
// 原始实现  hdl/verilog/rvv/design/Zvt/zvt_mt.sv
// 直接子实例  zvt_mt_reg ×1
// CoralNPU M4 | zvt_mt | SV → Verilog
module zvt_mt (
	clk,
	rst_n,
	readMtIdx,
	readSubIdx,
	readData,
	rvviMtIdx,
	rvviSubIdx,
	rvviReadData,
	writeEn,
	writeMtIdx,
	writeSubIdx,
	writeData
);
	reg _sv2v_0;
	input wire clk;
	input wire rst_n;
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] readMtIdx;
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] readSubIdx;
	output reg [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] readData;
	input wire [63:0] rvviMtIdx;
	input wire [511:0] rvviSubIdx;
	output reg [16383:0] rvviReadData;
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 16) - 1:0] writeEn;
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] writeMtIdx;
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 4) - 1:0] writeSubIdx;
	input wire [((4 * sv2v_cast_32_signed((1 * 16) / 4)) * 128) - 1:0] writeData;
	reg [4095:0] wen;
	reg [32767:0] wdata;
	wire [32767:0] mt;
	always @(*) begin
		if (_sv2v_0)
			;
		wen = 'b0;
		wdata = 'b0;
		readData = 'b0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				begin : block_addr
					begin : sv2v_autoblock_2
						reg signed [31:0] j;
						for (j = 0; j < sv2v_cast_32_signed((1 * 16) / 4); j = j + 1)
							begin : block_subtile_addr
								if (|writeEn[((i * sv2v_cast_32_signed((1 * 16) / 4)) + j) * 16+:16]) begin
									wen[((writeMtIdx[((i * sv2v_cast_32_signed((1 * 16) / 4)) + j) * 4+:4] * 16) + writeSubIdx[((i * sv2v_cast_32_signed((1 * 16) / 4)) + j) * 4+:4]) * 16+:16] = writeEn[((i * sv2v_cast_32_signed((1 * 16) / 4)) + j) * 16+:16];
									wdata[((writeMtIdx[((i * sv2v_cast_32_signed((1 * 16) / 4)) + j) * 4+:4] * 16) + writeSubIdx[((i * sv2v_cast_32_signed((1 * 16) / 4)) + j) * 4+:4]) * 128+:128] = writeData[((i * sv2v_cast_32_signed((1 * 16) / 4)) + j) * 128+:128];
								end
								readData[((i * sv2v_cast_32_signed((1 * 16) / 4)) + j) * 128+:128] = mt[((readMtIdx[((i * sv2v_cast_32_signed((1 * 16) / 4)) + j) * 4+:4] * 16) + readSubIdx[((i * sv2v_cast_32_signed((1 * 16) / 4)) + j) * 4+:4]) * 128+:128];
							end
					end
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_3
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				begin : sv2v_autoblock_4
					reg signed [31:0] j;
					for (j = 0; j < 4; j = j + 1)
						begin : sv2v_autoblock_5
							reg signed [31:0] k;
							for (k = 0; k < 8; k = k + 1)
								rvviReadData[((((i * 4) + j) * 8) + k) * 128+:128] = mt[((rvviMtIdx[((i * 4) + j) * 4+:4] * 16) + rvviSubIdx[((((i * 4) + j) * 8) + k) * 4+:4]) * 128+:128];
						end
				end
		end
	end
	zvt_mt_reg mtReg(
		.clk(clk),
		.rst_n(rst_n),
		.wen(wen),
		.wdata(wdata),
		.mt(mt)
	);
	initial _sv2v_0 = 0;
endmodule
