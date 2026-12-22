// 标量整数运算。请求拍锁存地址和操作码，执行拍选出加减、逻辑、移位或位操作的结果。
// 原始实现  hdl/chisel/src/coralnpu/scalar/Alu.scala
module Alu (
	clock,
	reset,
	io_req_valid,
	io_req_bits_addr,
	io_req_bits_op,
	io_rs1_valid,
	io_rs1_data,
	io_rs2_valid,
	io_rs2_data,
	io_rd_valid,
	io_rd_bits_addr,
	io_rd_bits_data
);
	input clock;
	input reset;
	input io_req_valid;
	input [4:0] io_req_bits_addr;
	input [5:0] io_req_bits_op;
	input io_rs1_valid;
	input [31:0] io_rs1_data;
	input io_rs2_valid;
	input [31:0] io_rs2_data;
	output wire io_rd_valid;
	output wire [4:0] io_rd_bits_addr;
	output wire [31:0] io_rd_bits_data;
	reg valid;
	reg [4:0] addr;
	reg [5:0] op;
	wire r2IsGreater = $signed(io_rs1_data) < $signed(io_rs2_data);
	wire r2IsGreaterU = io_rs1_data < io_rs2_data;
	wire [31:0] _io_rd_bits_data_T_15 = io_rs1_data + io_rs2_data;
	wire [31:0] _io_rd_bits_data_T_20 = io_rs1_data - io_rs2_data;
	wire [31:0] _io_rd_bits_data_T_46 = io_rs1_data ^ io_rs2_data;
	wire [62:0] _GEN = {31'h00000000, io_rs1_data};
	wire [62:0] _GEN_0 = {58'h000000000000000, io_rs2_data[4:0]};
	wire [62:0] _io_rd_bits_data_T_7 = _GEN << _GEN_0;
	wire [31:0] _GEN_1 = {27'h0000000, io_rs2_data[4:0]};
	wire [62:0] _io_rd_bits_data_T_26 = _GEN << _GEN_0;
	wire [31:0] _io_rd_bits_data_T_56 = {16'h0000, io_rs1_data[31:16]} | {io_rs1_data[15:0], 16'h0000};
	wire [31:0] _io_rd_bits_data_T_66 = {8'h00, _io_rd_bits_data_T_56[31:8] & 24'hff00ff} | {_io_rd_bits_data_T_56[23:0] & 24'hff00ff, 8'h00};
	wire [31:0] _io_rd_bits_data_T_76 = {4'h0, _io_rd_bits_data_T_66[31:4] & 28'hf0f0f0f} | {_io_rd_bits_data_T_66[27:0] & 28'hf0f0f0f, 4'h0};
	wire [31:0] _io_rd_bits_data_T_86 = {2'h0, _io_rd_bits_data_T_76[31:2] & 30'h33333333} | {_io_rd_bits_data_T_76[29:0] & 30'h33333333, 2'h0};
	wire [31:0] _io_rd_bits_data_T_96 = {1'h0, _io_rd_bits_data_T_86[31:1] & 31'h55555555} | {_io_rd_bits_data_T_86[30:0] & 31'h55555555, 1'h0};
	wire [31:0] _io_rd_bits_data_T_343 = (io_rs2_data[0] ? {io_rs1_data[30:0], io_rs1_data[31]} : io_rs1_data);
	wire [31:0] _io_rd_bits_data_T_347 = (io_rs2_data[1] ? {_io_rd_bits_data_T_343[29:0], _io_rd_bits_data_T_343[31:30]} : _io_rd_bits_data_T_343);
	wire [31:0] _io_rd_bits_data_T_351 = (io_rs2_data[2] ? {_io_rd_bits_data_T_347[27:0], _io_rd_bits_data_T_347[31:28]} : _io_rd_bits_data_T_347);
	wire [31:0] _io_rd_bits_data_T_355 = (io_rs2_data[3] ? {_io_rd_bits_data_T_351[23:0], _io_rd_bits_data_T_351[31:24]} : _io_rd_bits_data_T_351);
	wire [31:0] _io_rd_bits_data_T_368 = (io_rs2_data[0] ? {io_rs1_data[0], io_rs1_data[31:1]} : io_rs1_data);
	wire [31:0] _io_rd_bits_data_T_372 = (io_rs2_data[1] ? {_io_rd_bits_data_T_368[1:0], _io_rd_bits_data_T_368[31:2]} : _io_rd_bits_data_T_368);
	wire [31:0] _io_rd_bits_data_T_376 = (io_rs2_data[2] ? {_io_rd_bits_data_T_372[3:0], _io_rd_bits_data_T_372[31:4]} : _io_rd_bits_data_T_372);
	wire [31:0] _io_rd_bits_data_T_380 = (io_rs2_data[3] ? {_io_rd_bits_data_T_376[7:0], _io_rd_bits_data_T_376[31:8]} : _io_rd_bits_data_T_376);
	wire [31:0] _io_rd_bits_data_T_400 = {16'h0000, io_rs1_data[31:16]} | {io_rs1_data[15:0], 16'h0000};
	wire [31:0] _io_rd_bits_data_T_410 = {8'h00, _io_rd_bits_data_T_400[31:8] & 24'hff00ff} | {_io_rd_bits_data_T_400[23:0] & 24'hff00ff, 8'h00};
	wire [31:0] _io_rd_bits_data_T_420 = {4'h0, _io_rd_bits_data_T_410[31:4] & 28'hf0f0f0f} | {_io_rd_bits_data_T_410[27:0] & 28'hf0f0f0f, 4'h0};
	wire [31:0] _io_rd_bits_data_T_430 = {2'h0, _io_rd_bits_data_T_420[31:2] & 30'h33333333} | {_io_rd_bits_data_T_420[29:0] & 30'h33333333, 2'h0};
	wire [31:0] _io_rd_bits_data_T_440 = {1'h0, _io_rd_bits_data_T_430[31:1] & 31'h55555555} | {_io_rd_bits_data_T_430[30:0] & 31'h55555555, 1'h0};
	wire [31:0] _io_rd_bits_data_T_687 = (io_rs2_data[0] ? {io_rs1_data[30:0], io_rs1_data[31]} : io_rs1_data);
	wire [31:0] _io_rd_bits_data_T_691 = (io_rs2_data[1] ? {_io_rd_bits_data_T_687[29:0], _io_rd_bits_data_T_687[31:30]} : _io_rd_bits_data_T_687);
	wire [31:0] _io_rd_bits_data_T_695 = (io_rs2_data[2] ? {_io_rd_bits_data_T_691[27:0], _io_rd_bits_data_T_691[31:28]} : _io_rd_bits_data_T_691);
	wire [31:0] _io_rd_bits_data_T_699 = (io_rs2_data[3] ? {_io_rd_bits_data_T_695[23:0], _io_rd_bits_data_T_695[31:24]} : _io_rd_bits_data_T_695);
	wire [31:0] _io_rd_bits_data_T_715 = (io_rs2_data[0] ? {io_rs1_data[0], io_rs1_data[31:1]} : io_rs1_data);
	wire [31:0] _io_rd_bits_data_T_719 = (io_rs2_data[1] ? {_io_rd_bits_data_T_715[1:0], _io_rd_bits_data_T_715[31:2]} : _io_rd_bits_data_T_715);
	wire [31:0] _io_rd_bits_data_T_723 = (io_rs2_data[2] ? {_io_rd_bits_data_T_719[3:0], _io_rd_bits_data_T_719[31:4]} : _io_rd_bits_data_T_719);
	wire [31:0] _io_rd_bits_data_T_727 = (io_rs2_data[3] ? {_io_rd_bits_data_T_723[7:0], _io_rd_bits_data_T_723[31:8]} : _io_rd_bits_data_T_723);
	wire [31:0] _io_rd_bits_data_T_778 = (op == (6'h15) ? {26'h0000000, {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, io_rs1_data[0]} + {1'h0, io_rs1_data[1]}} + {1'h0, {1'h0, io_rs1_data[2]} + {1'h0, io_rs1_data[3]}}} + {1'h0, {1'h0, {1'h0, io_rs1_data[4]} + {1'h0, io_rs1_data[5]}} + {1'h0, {1'h0, io_rs1_data[6]} + {1'h0, io_rs1_data[7]}}}} + {1'h0, {1'h0, {1'h0, {1'h0, io_rs1_data[8]} + {1'h0, io_rs1_data[9]}} + {1'h0, {1'h0, io_rs1_data[10]} + {1'h0, io_rs1_data[11]}}} + {1'h0, {1'h0, {1'h0, io_rs1_data[12]} + {1'h0, io_rs1_data[13]}} + {1'h0, {1'h0, io_rs1_data[14]} + {1'h0, io_rs1_data[15]}}}}} + {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, io_rs1_data[16]} + {1'h0, io_rs1_data[17]}} + {1'h0, {1'h0, io_rs1_data[18]} + {1'h0, io_rs1_data[19]}}} + {1'h0, {1'h0, {1'h0, io_rs1_data[20]} + {1'h0, io_rs1_data[21]}} + {1'h0, {1'h0, io_rs1_data[22]} + {1'h0, io_rs1_data[23]}}}} + {1'h0, {1'h0, {1'h0, {1'h0, io_rs1_data[24]} + {1'h0, io_rs1_data[25]}} + {1'h0, {1'h0, io_rs1_data[26]} + {1'h0, io_rs1_data[27]}}} + {1'h0, {1'h0, {1'h0, io_rs1_data[28]} + {1'h0, io_rs1_data[29]}} + {1'h0, {1'h0, io_rs1_data[30]} + {1'h0, io_rs1_data[31]}}}}}} : (op == (6'h14) ? {26'h0000000, (io_rs1_data[0] ? 6'h00 : (io_rs1_data[1] ? 6'h01 : (io_rs1_data[2] ? 6'h02 : (io_rs1_data[3] ? 6'h03 : (io_rs1_data[4] ? 6'h04 : (io_rs1_data[5] ? 6'h05 : (io_rs1_data[6] ? 6'h06 : (io_rs1_data[7] ? 6'h07 : (io_rs1_data[8] ? 6'h08 : (io_rs1_data[9] ? 6'h09 : (io_rs1_data[10] ? 6'h0a : (io_rs1_data[11] ? 6'h0b : (io_rs1_data[12] ? 6'h0c : (io_rs1_data[13] ? 6'h0d : (io_rs1_data[14] ? 6'h0e : (io_rs1_data[15] ? 6'h0f : (io_rs1_data[16] ? 6'h10 : (io_rs1_data[17] ? 6'h11 : (io_rs1_data[18] ? 6'h12 : (io_rs1_data[19] ? 6'h13 : (io_rs1_data[20] ? 6'h14 : (io_rs1_data[21] ? 6'h15 : (io_rs1_data[22] ? 6'h16 : (io_rs1_data[23] ? 6'h17 : (io_rs1_data[24] ? 6'h18 : (io_rs1_data[25] ? 6'h19 : (io_rs1_data[26] ? 6'h1a : (io_rs1_data[27] ? 6'h1b : (io_rs1_data[28] ? 6'h1c : (io_rs1_data[29] ? 6'h1d : (io_rs1_data[30] ? 6'h1e : (io_rs1_data[31] ? 6'h1f : 6'h20))))))))))))))))))))))))))))))))} : (op == (6'h13) ? {26'h0000000, (_io_rd_bits_data_T_96[0] ? 6'h00 : (_io_rd_bits_data_T_96[1] ? 6'h01 : (_io_rd_bits_data_T_96[2] ? 6'h02 : (_io_rd_bits_data_T_96[3] ? 6'h03 : (_io_rd_bits_data_T_96[4] ? 6'h04 : (_io_rd_bits_data_T_96[5] ? 6'h05 : (_io_rd_bits_data_T_96[6] ? 6'h06 : (_io_rd_bits_data_T_96[7] ? 6'h07 : (_io_rd_bits_data_T_96[8] ? 6'h08 : (_io_rd_bits_data_T_96[9] ? 6'h09 : (_io_rd_bits_data_T_96[10] ? 6'h0a : (_io_rd_bits_data_T_96[11] ? 6'h0b : (_io_rd_bits_data_T_96[12] ? 6'h0c : (_io_rd_bits_data_T_96[13] ? 6'h0d : (_io_rd_bits_data_T_96[14] ? 6'h0e : (_io_rd_bits_data_T_96[15] ? 6'h0f : (_io_rd_bits_data_T_96[16] ? 6'h10 : (_io_rd_bits_data_T_96[17] ? 6'h11 : (_io_rd_bits_data_T_96[18] ? 6'h12 : (_io_rd_bits_data_T_96[19] ? 6'h13 : (_io_rd_bits_data_T_96[20] ? 6'h14 : (_io_rd_bits_data_T_96[21] ? 6'h15 : (_io_rd_bits_data_T_96[22] ? 6'h16 : (_io_rd_bits_data_T_96[23] ? 6'h17 : (_io_rd_bits_data_T_96[24] ? 6'h18 : (_io_rd_bits_data_T_96[25] ? 6'h19 : (_io_rd_bits_data_T_96[26] ? 6'h1a : (_io_rd_bits_data_T_96[27] ? 6'h1b : (_io_rd_bits_data_T_96[28] ? 6'h1c : (_io_rd_bits_data_T_96[29] ? 6'h1d : (_io_rd_bits_data_T_96[30] ? 6'h1e : (_io_rd_bits_data_T_96[31] ? 6'h1f : 6'h20))))))))))))))))))))))))))))))))} : (op == (6'h12) ? ~_io_rd_bits_data_T_46 : (op == (6'h11) ? io_rs1_data | ~io_rs2_data : (op == (6'h10) ? io_rs1_data & ~io_rs2_data : (op == (6'h0f) ? $signed($signed(io_rs1_data) >>> _GEN_1) : (op == (6'h0e) ? io_rs1_data >> _GEN_1 : (op == (6'h0d) ? _io_rd_bits_data_T_26[31:0] : (op == (6'h0c) ? _io_rd_bits_data_T_20 : (op == (6'h0b) ? _io_rd_bits_data_T_15 : (op == (6'h0a) ? io_rs2_data : (op == (6'h09) ? $signed($signed(io_rs1_data) >>> _GEN_1) : (op == (6'h08) ? io_rs1_data >> _GEN_1 : (op == (6'h07) ? _io_rd_bits_data_T_7[31:0] : (op == (6'h06) ? io_rs1_data & io_rs2_data : (op == (6'h05) ? io_rs1_data | io_rs2_data : (op == (6'h04) ? _io_rd_bits_data_T_46 : (op == (6'h03) ? {31'h00000000, r2IsGreaterU} : (op == (6'h02) ? {31'h00000000, r2IsGreater} : (op == (6'h01) ? _io_rd_bits_data_T_20 : (op == (6'h00) ? _io_rd_bits_data_T_15 : 32'h00000000))))))))))))))))))))));
	wire [31:0] _io_rd_bits_data_T_806 = (op == (6'h23) ? {26'h0000000, {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, io_rs1_data[0]} + {1'h0, io_rs1_data[1]}} + {1'h0, {1'h0, io_rs1_data[2]} + {1'h0, io_rs1_data[3]}}} + {1'h0, {1'h0, {1'h0, io_rs1_data[4]} + {1'h0, io_rs1_data[5]}} + {1'h0, {1'h0, io_rs1_data[6]} + {1'h0, io_rs1_data[7]}}}} + {1'h0, {1'h0, {1'h0, {1'h0, io_rs1_data[8]} + {1'h0, io_rs1_data[9]}} + {1'h0, {1'h0, io_rs1_data[10]} + {1'h0, io_rs1_data[11]}}} + {1'h0, {1'h0, {1'h0, io_rs1_data[12]} + {1'h0, io_rs1_data[13]}} + {1'h0, {1'h0, io_rs1_data[14]} + {1'h0, io_rs1_data[15]}}}}} + {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, io_rs1_data[16]} + {1'h0, io_rs1_data[17]}} + {1'h0, {1'h0, io_rs1_data[18]} + {1'h0, io_rs1_data[19]}}} + {1'h0, {1'h0, {1'h0, io_rs1_data[20]} + {1'h0, io_rs1_data[21]}} + {1'h0, {1'h0, io_rs1_data[22]} + {1'h0, io_rs1_data[23]}}}} + {1'h0, {1'h0, {1'h0, {1'h0, io_rs1_data[24]} + {1'h0, io_rs1_data[25]}} + {1'h0, {1'h0, io_rs1_data[26]} + {1'h0, io_rs1_data[27]}}} + {1'h0, {1'h0, {1'h0, io_rs1_data[28]} + {1'h0, io_rs1_data[29]}} + {1'h0, {1'h0, io_rs1_data[30]} + {1'h0, io_rs1_data[31]}}}}}} : (op == (6'h22) ? {26'h0000000, (io_rs1_data[0] ? 6'h00 : (io_rs1_data[1] ? 6'h01 : (io_rs1_data[2] ? 6'h02 : (io_rs1_data[3] ? 6'h03 : (io_rs1_data[4] ? 6'h04 : (io_rs1_data[5] ? 6'h05 : (io_rs1_data[6] ? 6'h06 : (io_rs1_data[7] ? 6'h07 : (io_rs1_data[8] ? 6'h08 : (io_rs1_data[9] ? 6'h09 : (io_rs1_data[10] ? 6'h0a : (io_rs1_data[11] ? 6'h0b : (io_rs1_data[12] ? 6'h0c : (io_rs1_data[13] ? 6'h0d : (io_rs1_data[14] ? 6'h0e : (io_rs1_data[15] ? 6'h0f : (io_rs1_data[16] ? 6'h10 : (io_rs1_data[17] ? 6'h11 : (io_rs1_data[18] ? 6'h12 : (io_rs1_data[19] ? 6'h13 : (io_rs1_data[20] ? 6'h14 : (io_rs1_data[21] ? 6'h15 : (io_rs1_data[22] ? 6'h16 : (io_rs1_data[23] ? 6'h17 : (io_rs1_data[24] ? 6'h18 : (io_rs1_data[25] ? 6'h19 : (io_rs1_data[26] ? 6'h1a : (io_rs1_data[27] ? 6'h1b : (io_rs1_data[28] ? 6'h1c : (io_rs1_data[29] ? 6'h1d : (io_rs1_data[30] ? 6'h1e : (io_rs1_data[31] ? 6'h1f : 6'h20))))))))))))))))))))))))))))))))} : (op == (6'h21) ? {26'h0000000, (_io_rd_bits_data_T_440[0] ? 6'h00 : (_io_rd_bits_data_T_440[1] ? 6'h01 : (_io_rd_bits_data_T_440[2] ? 6'h02 : (_io_rd_bits_data_T_440[3] ? 6'h03 : (_io_rd_bits_data_T_440[4] ? 6'h04 : (_io_rd_bits_data_T_440[5] ? 6'h05 : (_io_rd_bits_data_T_440[6] ? 6'h06 : (_io_rd_bits_data_T_440[7] ? 6'h07 : (_io_rd_bits_data_T_440[8] ? 6'h08 : (_io_rd_bits_data_T_440[9] ? 6'h09 : (_io_rd_bits_data_T_440[10] ? 6'h0a : (_io_rd_bits_data_T_440[11] ? 6'h0b : (_io_rd_bits_data_T_440[12] ? 6'h0c : (_io_rd_bits_data_T_440[13] ? 6'h0d : (_io_rd_bits_data_T_440[14] ? 6'h0e : (_io_rd_bits_data_T_440[15] ? 6'h0f : (_io_rd_bits_data_T_440[16] ? 6'h10 : (_io_rd_bits_data_T_440[17] ? 6'h11 : (_io_rd_bits_data_T_440[18] ? 6'h12 : (_io_rd_bits_data_T_440[19] ? 6'h13 : (_io_rd_bits_data_T_440[20] ? 6'h14 : (_io_rd_bits_data_T_440[21] ? 6'h15 : (_io_rd_bits_data_T_440[22] ? 6'h16 : (_io_rd_bits_data_T_440[23] ? 6'h17 : (_io_rd_bits_data_T_440[24] ? 6'h18 : (_io_rd_bits_data_T_440[25] ? 6'h19 : (_io_rd_bits_data_T_440[26] ? 6'h1a : (_io_rd_bits_data_T_440[27] ? 6'h1b : (_io_rd_bits_data_T_440[28] ? 6'h1c : (_io_rd_bits_data_T_440[29] ? 6'h1d : (_io_rd_bits_data_T_440[30] ? 6'h1e : (_io_rd_bits_data_T_440[31] ? 6'h1f : 6'h20))))))))))))))))))))))))))))))))} : (op == (6'h20) ? {16'h0000, io_rs1_data[15:0]} : (op == (6'h1f) ? {io_rs1_data[7:0], io_rs1_data[15:8], io_rs1_data[23:16], io_rs1_data[31:24]} : (op == (6'h1e) ? {(io_rs1_data[31:24] == (8'h00) ? 8'h00 : 8'hff), (io_rs1_data[23:16] == (8'h00) ? 8'h00 : 8'hff), (io_rs1_data[15:8] == (8'h00) ? 8'h00 : 8'hff), (io_rs1_data[7:0] == (8'h00) ? 8'h00 : 8'hff)} : (op == (6'h1d) ? (io_rs2_data[4] ? {_io_rd_bits_data_T_380[15:0], _io_rd_bits_data_T_380[31:16]} : _io_rd_bits_data_T_380) : (op == (6'h1c) ? (io_rs2_data[4] ? {_io_rd_bits_data_T_355[15:0], _io_rd_bits_data_T_355[31:16]} : _io_rd_bits_data_T_355) : (op == (6'h1b) ? {{16 {io_rs1_data[15]}}, io_rs1_data[15:0]} : (op == (6'h1a) ? {{24 {io_rs1_data[7]}}, io_rs1_data[7:0]} : (op == (6'h19) ? (r2IsGreaterU ? io_rs1_data : io_rs2_data) : (op == (6'h18) ? (r2IsGreater ? io_rs1_data : io_rs2_data) : (op == (6'h17) ? (r2IsGreaterU ? io_rs2_data : io_rs1_data) : (op == (6'h16) ? (r2IsGreater ? io_rs2_data : io_rs1_data) : _io_rd_bits_data_T_778))))))))))))));
	always @(posedge clock or posedge reset)
		if (reset) begin
			valid <= 1'h0;
			addr <= 5'h00;
			op <= 6'h00;
		end
		else begin
			valid <= io_req_valid;
			if (io_req_valid) begin
				addr <= io_req_bits_addr;
				op <= io_req_bits_op;
			end
		end
	assign io_rd_valid = valid;
	assign io_rd_bits_addr = addr;
	assign io_rd_bits_data = (op == (6'h25) ? (io_rs2_data[4] ? {_io_rd_bits_data_T_727[15:0], _io_rd_bits_data_T_727[31:16]} : _io_rd_bits_data_T_727) : (op == (6'h24) ? (io_rs2_data[4] ? {_io_rd_bits_data_T_699[15:0], _io_rd_bits_data_T_699[31:16]} : _io_rd_bits_data_T_699) : _io_rd_bits_data_T_806));
endmodule
