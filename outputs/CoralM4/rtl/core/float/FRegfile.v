// 浮点寄存器堆。数据分为符号、指数和尾数。记分牌跟踪未完成写入。
// 原始实现  hdl/chisel/src/coralnpu/scalar/FRegfile.scala
module FRegfile (
	clock,
	reset,
	io_read_ports_0_valid,
	io_read_ports_0_addr,
	io_read_ports_0_data_mantissa,
	io_read_ports_0_data_exponent,
	io_read_ports_0_data_sign,
	io_read_ports_1_valid,
	io_read_ports_1_addr,
	io_read_ports_1_data_mantissa,
	io_read_ports_1_data_exponent,
	io_read_ports_1_data_sign,
	io_read_ports_2_valid,
	io_read_ports_2_addr,
	io_read_ports_2_data_mantissa,
	io_read_ports_2_data_exponent,
	io_read_ports_2_data_sign,
	io_read_ports_3_valid,
	io_read_ports_3_addr,
	io_read_ports_3_data_mantissa,
	io_read_ports_3_data_exponent,
	io_read_ports_3_data_sign,
	io_write_ports_0_valid,
	io_write_ports_0_addr,
	io_write_ports_0_data_mantissa,
	io_write_ports_0_data_exponent,
	io_write_ports_0_data_sign,
	io_write_ports_1_valid,
	io_write_ports_1_addr,
	io_write_ports_1_data_mantissa,
	io_write_ports_1_data_exponent,
	io_write_ports_1_data_sign,
	io_dm_write_valid,
	io_pipelineFlush,
	io_scoreboard_set,
	io_scoreboard,
	io_busPort_data_0,
	io_busPortAddr
);
	input clock;
	input reset;
	input io_read_ports_0_valid;
	input [4:0] io_read_ports_0_addr;
	output wire [22:0] io_read_ports_0_data_mantissa;
	output wire [7:0] io_read_ports_0_data_exponent;
	output wire io_read_ports_0_data_sign;
	input io_read_ports_1_valid;
	input [4:0] io_read_ports_1_addr;
	output wire [22:0] io_read_ports_1_data_mantissa;
	output wire [7:0] io_read_ports_1_data_exponent;
	output wire io_read_ports_1_data_sign;
	input io_read_ports_2_valid;
	input [4:0] io_read_ports_2_addr;
	output wire [22:0] io_read_ports_2_data_mantissa;
	output wire [7:0] io_read_ports_2_data_exponent;
	output wire io_read_ports_2_data_sign;
	input io_read_ports_3_valid;
	input [4:0] io_read_ports_3_addr;
	output wire [22:0] io_read_ports_3_data_mantissa;
	output wire [7:0] io_read_ports_3_data_exponent;
	output wire io_read_ports_3_data_sign;
	input io_write_ports_0_valid;
	input [4:0] io_write_ports_0_addr;
	input [22:0] io_write_ports_0_data_mantissa;
	input [7:0] io_write_ports_0_data_exponent;
	input io_write_ports_0_data_sign;
	input io_write_ports_1_valid;
	input [4:0] io_write_ports_1_addr;
	input [22:0] io_write_ports_1_data_mantissa;
	input [7:0] io_write_ports_1_data_exponent;
	input io_write_ports_1_data_sign;
	input io_dm_write_valid;
	input io_pipelineFlush;
	input [31:0] io_scoreboard_set;
	output wire [31:0] io_scoreboard;
	output wire [31:0] io_busPort_data_0;
	input [4:0] io_busPortAddr;
	reg [22:0] fregfile_0_mantissa;
	reg [7:0] fregfile_0_exponent;
	reg fregfile_0_sign;
	reg [22:0] fregfile_1_mantissa;
	reg [7:0] fregfile_1_exponent;
	reg fregfile_1_sign;
	reg [22:0] fregfile_2_mantissa;
	reg [7:0] fregfile_2_exponent;
	reg fregfile_2_sign;
	reg [22:0] fregfile_3_mantissa;
	reg [7:0] fregfile_3_exponent;
	reg fregfile_3_sign;
	reg [22:0] fregfile_4_mantissa;
	reg [7:0] fregfile_4_exponent;
	reg fregfile_4_sign;
	reg [22:0] fregfile_5_mantissa;
	reg [7:0] fregfile_5_exponent;
	reg fregfile_5_sign;
	reg [22:0] fregfile_6_mantissa;
	reg [7:0] fregfile_6_exponent;
	reg fregfile_6_sign;
	reg [22:0] fregfile_7_mantissa;
	reg [7:0] fregfile_7_exponent;
	reg fregfile_7_sign;
	reg [22:0] fregfile_8_mantissa;
	reg [7:0] fregfile_8_exponent;
	reg fregfile_8_sign;
	reg [22:0] fregfile_9_mantissa;
	reg [7:0] fregfile_9_exponent;
	reg fregfile_9_sign;
	reg [22:0] fregfile_10_mantissa;
	reg [7:0] fregfile_10_exponent;
	reg fregfile_10_sign;
	reg [22:0] fregfile_11_mantissa;
	reg [7:0] fregfile_11_exponent;
	reg fregfile_11_sign;
	reg [22:0] fregfile_12_mantissa;
	reg [7:0] fregfile_12_exponent;
	reg fregfile_12_sign;
	reg [22:0] fregfile_13_mantissa;
	reg [7:0] fregfile_13_exponent;
	reg fregfile_13_sign;
	reg [22:0] fregfile_14_mantissa;
	reg [7:0] fregfile_14_exponent;
	reg fregfile_14_sign;
	reg [22:0] fregfile_15_mantissa;
	reg [7:0] fregfile_15_exponent;
	reg fregfile_15_sign;
	reg [22:0] fregfile_16_mantissa;
	reg [7:0] fregfile_16_exponent;
	reg fregfile_16_sign;
	reg [22:0] fregfile_17_mantissa;
	reg [7:0] fregfile_17_exponent;
	reg fregfile_17_sign;
	reg [22:0] fregfile_18_mantissa;
	reg [7:0] fregfile_18_exponent;
	reg fregfile_18_sign;
	reg [22:0] fregfile_19_mantissa;
	reg [7:0] fregfile_19_exponent;
	reg fregfile_19_sign;
	reg [22:0] fregfile_20_mantissa;
	reg [7:0] fregfile_20_exponent;
	reg fregfile_20_sign;
	reg [22:0] fregfile_21_mantissa;
	reg [7:0] fregfile_21_exponent;
	reg fregfile_21_sign;
	reg [22:0] fregfile_22_mantissa;
	reg [7:0] fregfile_22_exponent;
	reg fregfile_22_sign;
	reg [22:0] fregfile_23_mantissa;
	reg [7:0] fregfile_23_exponent;
	reg fregfile_23_sign;
	reg [22:0] fregfile_24_mantissa;
	reg [7:0] fregfile_24_exponent;
	reg fregfile_24_sign;
	reg [22:0] fregfile_25_mantissa;
	reg [7:0] fregfile_25_exponent;
	reg fregfile_25_sign;
	reg [22:0] fregfile_26_mantissa;
	reg [7:0] fregfile_26_exponent;
	reg fregfile_26_sign;
	reg [22:0] fregfile_27_mantissa;
	reg [7:0] fregfile_27_exponent;
	reg fregfile_27_sign;
	reg [22:0] fregfile_28_mantissa;
	reg [7:0] fregfile_28_exponent;
	reg fregfile_28_sign;
	reg [22:0] fregfile_29_mantissa;
	reg [7:0] fregfile_29_exponent;
	reg fregfile_29_sign;
	reg [22:0] fregfile_30_mantissa;
	reg [7:0] fregfile_30_exponent;
	reg fregfile_30_sign;
	reg [22:0] fregfile_31_mantissa;
	reg [7:0] fregfile_31_exponent;
	reg fregfile_31_sign;
	reg [31:0] scoreboard;
	reg [31:0] flushed_scoreboard;
	reg scoreboard_error;
	wire [735:0] _GEN = {fregfile_31_mantissa, fregfile_30_mantissa, fregfile_29_mantissa, fregfile_28_mantissa, fregfile_27_mantissa, fregfile_26_mantissa, fregfile_25_mantissa, fregfile_24_mantissa, fregfile_23_mantissa, fregfile_22_mantissa, fregfile_21_mantissa, fregfile_20_mantissa, fregfile_19_mantissa, fregfile_18_mantissa, fregfile_17_mantissa, fregfile_16_mantissa, fregfile_15_mantissa, fregfile_14_mantissa, fregfile_13_mantissa, fregfile_12_mantissa, fregfile_11_mantissa, fregfile_10_mantissa, fregfile_9_mantissa, fregfile_8_mantissa, fregfile_7_mantissa, fregfile_6_mantissa, fregfile_5_mantissa, fregfile_4_mantissa, fregfile_3_mantissa, fregfile_2_mantissa, fregfile_1_mantissa, fregfile_0_mantissa};
	wire [255:0] _GEN_0 = {fregfile_31_exponent, fregfile_30_exponent, fregfile_29_exponent, fregfile_28_exponent, fregfile_27_exponent, fregfile_26_exponent, fregfile_25_exponent, fregfile_24_exponent, fregfile_23_exponent, fregfile_22_exponent, fregfile_21_exponent, fregfile_20_exponent, fregfile_19_exponent, fregfile_18_exponent, fregfile_17_exponent, fregfile_16_exponent, fregfile_15_exponent, fregfile_14_exponent, fregfile_13_exponent, fregfile_12_exponent, fregfile_11_exponent, fregfile_10_exponent, fregfile_9_exponent, fregfile_8_exponent, fregfile_7_exponent, fregfile_6_exponent, fregfile_5_exponent, fregfile_4_exponent, fregfile_3_exponent, fregfile_2_exponent, fregfile_1_exponent, fregfile_0_exponent};
	wire [31:0] _GEN_1 = {fregfile_31_sign, fregfile_30_sign, fregfile_29_sign, fregfile_28_sign, fregfile_27_sign, fregfile_26_sign, fregfile_25_sign, fregfile_24_sign, fregfile_23_sign, fregfile_22_sign, fregfile_21_sign, fregfile_20_sign, fregfile_19_sign, fregfile_18_sign, fregfile_17_sign, fregfile_16_sign, fregfile_15_sign, fregfile_14_sign, fregfile_13_sign, fregfile_12_sign, fregfile_11_sign, fregfile_10_sign, fregfile_9_sign, fregfile_8_sign, fregfile_7_sign, fregfile_6_sign, fregfile_5_sign, fregfile_4_sign, fregfile_3_sign, fregfile_2_sign, fregfile_1_sign, fregfile_0_sign};
	wire [31:0] scoreboard_clr = (io_write_ports_0_valid ? 32'h00000001 << io_write_ports_0_addr : 32'h00000000) | (io_write_ports_1_valid ? 32'h00000001 << io_write_ports_1_addr : 32'h00000000);
	wire valid_0 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h00);
	wire valid_0_1 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h01);
	wire valid_0_2 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h02);
	wire valid_0_3 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h03);
	wire valid_0_4 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h04);
	wire valid_0_5 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h05);
	wire valid_0_6 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h06);
	wire valid_0_7 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h07);
	wire valid_0_8 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h08);
	wire valid_0_9 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h09);
	wire valid_0_10 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h0a);
	wire valid_0_11 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h0b);
	wire valid_0_12 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h0c);
	wire valid_0_13 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h0d);
	wire valid_0_14 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h0e);
	wire valid_0_15 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h0f);
	wire valid_0_16 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h10);
	wire valid_0_17 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h11);
	wire valid_0_18 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h12);
	wire valid_0_19 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h13);
	wire valid_0_20 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h14);
	wire valid_0_21 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h15);
	wire valid_0_22 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h16);
	wire valid_0_23 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h17);
	wire valid_0_24 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h18);
	wire valid_0_25 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h19);
	wire valid_0_26 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h1a);
	wire valid_0_27 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h1b);
	wire valid_0_28 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h1c);
	wire valid_0_29 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h1d);
	wire valid_0_30 = io_write_ports_0_valid & (io_write_ports_0_addr == 5'h1e);
	wire valid_0_31 = io_write_ports_0_valid & (&io_write_ports_0_addr);
	always @(posedge clock or posedge reset)
		if (reset) begin
			fregfile_0_mantissa <= 23'h000000;
			fregfile_0_exponent <= 8'h00;
			fregfile_0_sign <= 1'h0;
			fregfile_1_mantissa <= 23'h000000;
			fregfile_1_exponent <= 8'h00;
			fregfile_1_sign <= 1'h0;
			fregfile_2_mantissa <= 23'h000000;
			fregfile_2_exponent <= 8'h00;
			fregfile_2_sign <= 1'h0;
			fregfile_3_mantissa <= 23'h000000;
			fregfile_3_exponent <= 8'h00;
			fregfile_3_sign <= 1'h0;
			fregfile_4_mantissa <= 23'h000000;
			fregfile_4_exponent <= 8'h00;
			fregfile_4_sign <= 1'h0;
			fregfile_5_mantissa <= 23'h000000;
			fregfile_5_exponent <= 8'h00;
			fregfile_5_sign <= 1'h0;
			fregfile_6_mantissa <= 23'h000000;
			fregfile_6_exponent <= 8'h00;
			fregfile_6_sign <= 1'h0;
			fregfile_7_mantissa <= 23'h000000;
			fregfile_7_exponent <= 8'h00;
			fregfile_7_sign <= 1'h0;
			fregfile_8_mantissa <= 23'h000000;
			fregfile_8_exponent <= 8'h00;
			fregfile_8_sign <= 1'h0;
			fregfile_9_mantissa <= 23'h000000;
			fregfile_9_exponent <= 8'h00;
			fregfile_9_sign <= 1'h0;
			fregfile_10_mantissa <= 23'h000000;
			fregfile_10_exponent <= 8'h00;
			fregfile_10_sign <= 1'h0;
			fregfile_11_mantissa <= 23'h000000;
			fregfile_11_exponent <= 8'h00;
			fregfile_11_sign <= 1'h0;
			fregfile_12_mantissa <= 23'h000000;
			fregfile_12_exponent <= 8'h00;
			fregfile_12_sign <= 1'h0;
			fregfile_13_mantissa <= 23'h000000;
			fregfile_13_exponent <= 8'h00;
			fregfile_13_sign <= 1'h0;
			fregfile_14_mantissa <= 23'h000000;
			fregfile_14_exponent <= 8'h00;
			fregfile_14_sign <= 1'h0;
			fregfile_15_mantissa <= 23'h000000;
			fregfile_15_exponent <= 8'h00;
			fregfile_15_sign <= 1'h0;
			fregfile_16_mantissa <= 23'h000000;
			fregfile_16_exponent <= 8'h00;
			fregfile_16_sign <= 1'h0;
			fregfile_17_mantissa <= 23'h000000;
			fregfile_17_exponent <= 8'h00;
			fregfile_17_sign <= 1'h0;
			fregfile_18_mantissa <= 23'h000000;
			fregfile_18_exponent <= 8'h00;
			fregfile_18_sign <= 1'h0;
			fregfile_19_mantissa <= 23'h000000;
			fregfile_19_exponent <= 8'h00;
			fregfile_19_sign <= 1'h0;
			fregfile_20_mantissa <= 23'h000000;
			fregfile_20_exponent <= 8'h00;
			fregfile_20_sign <= 1'h0;
			fregfile_21_mantissa <= 23'h000000;
			fregfile_21_exponent <= 8'h00;
			fregfile_21_sign <= 1'h0;
			fregfile_22_mantissa <= 23'h000000;
			fregfile_22_exponent <= 8'h00;
			fregfile_22_sign <= 1'h0;
			fregfile_23_mantissa <= 23'h000000;
			fregfile_23_exponent <= 8'h00;
			fregfile_23_sign <= 1'h0;
			fregfile_24_mantissa <= 23'h000000;
			fregfile_24_exponent <= 8'h00;
			fregfile_24_sign <= 1'h0;
			fregfile_25_mantissa <= 23'h000000;
			fregfile_25_exponent <= 8'h00;
			fregfile_25_sign <= 1'h0;
			fregfile_26_mantissa <= 23'h000000;
			fregfile_26_exponent <= 8'h00;
			fregfile_26_sign <= 1'h0;
			fregfile_27_mantissa <= 23'h000000;
			fregfile_27_exponent <= 8'h00;
			fregfile_27_sign <= 1'h0;
			fregfile_28_mantissa <= 23'h000000;
			fregfile_28_exponent <= 8'h00;
			fregfile_28_sign <= 1'h0;
			fregfile_29_mantissa <= 23'h000000;
			fregfile_29_exponent <= 8'h00;
			fregfile_29_sign <= 1'h0;
			fregfile_30_mantissa <= 23'h000000;
			fregfile_30_exponent <= 8'h00;
			fregfile_30_sign <= 1'h0;
			fregfile_31_mantissa <= 23'h000000;
			fregfile_31_exponent <= 8'h00;
			fregfile_31_sign <= 1'h0;
			scoreboard <= 32'h00000000;
			flushed_scoreboard <= 32'h00000000;
			scoreboard_error <= 1'h0;
		end
		else begin
			if (valid_0 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h00))) begin
				fregfile_0_mantissa <= (valid_0 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_0_exponent <= (valid_0 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_0_sign <= (valid_0 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_1 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h01))) begin
				fregfile_1_mantissa <= (valid_0_1 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_1_exponent <= (valid_0_1 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_1_sign <= (valid_0_1 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_2 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h02))) begin
				fregfile_2_mantissa <= (valid_0_2 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_2_exponent <= (valid_0_2 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_2_sign <= (valid_0_2 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_3 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h03))) begin
				fregfile_3_mantissa <= (valid_0_3 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_3_exponent <= (valid_0_3 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_3_sign <= (valid_0_3 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_4 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h04))) begin
				fregfile_4_mantissa <= (valid_0_4 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_4_exponent <= (valid_0_4 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_4_sign <= (valid_0_4 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_5 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h05))) begin
				fregfile_5_mantissa <= (valid_0_5 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_5_exponent <= (valid_0_5 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_5_sign <= (valid_0_5 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_6 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h06))) begin
				fregfile_6_mantissa <= (valid_0_6 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_6_exponent <= (valid_0_6 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_6_sign <= (valid_0_6 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_7 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h07))) begin
				fregfile_7_mantissa <= (valid_0_7 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_7_exponent <= (valid_0_7 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_7_sign <= (valid_0_7 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_8 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h08))) begin
				fregfile_8_mantissa <= (valid_0_8 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_8_exponent <= (valid_0_8 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_8_sign <= (valid_0_8 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_9 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h09))) begin
				fregfile_9_mantissa <= (valid_0_9 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_9_exponent <= (valid_0_9 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_9_sign <= (valid_0_9 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_10 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h0a))) begin
				fregfile_10_mantissa <= (valid_0_10 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_10_exponent <= (valid_0_10 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_10_sign <= (valid_0_10 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_11 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h0b))) begin
				fregfile_11_mantissa <= (valid_0_11 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_11_exponent <= (valid_0_11 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_11_sign <= (valid_0_11 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_12 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h0c))) begin
				fregfile_12_mantissa <= (valid_0_12 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_12_exponent <= (valid_0_12 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_12_sign <= (valid_0_12 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_13 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h0d))) begin
				fregfile_13_mantissa <= (valid_0_13 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_13_exponent <= (valid_0_13 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_13_sign <= (valid_0_13 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_14 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h0e))) begin
				fregfile_14_mantissa <= (valid_0_14 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_14_exponent <= (valid_0_14 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_14_sign <= (valid_0_14 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_15 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h0f))) begin
				fregfile_15_mantissa <= (valid_0_15 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_15_exponent <= (valid_0_15 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_15_sign <= (valid_0_15 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_16 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h10))) begin
				fregfile_16_mantissa <= (valid_0_16 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_16_exponent <= (valid_0_16 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_16_sign <= (valid_0_16 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_17 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h11))) begin
				fregfile_17_mantissa <= (valid_0_17 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_17_exponent <= (valid_0_17 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_17_sign <= (valid_0_17 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_18 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h12))) begin
				fregfile_18_mantissa <= (valid_0_18 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_18_exponent <= (valid_0_18 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_18_sign <= (valid_0_18 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_19 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h13))) begin
				fregfile_19_mantissa <= (valid_0_19 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_19_exponent <= (valid_0_19 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_19_sign <= (valid_0_19 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_20 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h14))) begin
				fregfile_20_mantissa <= (valid_0_20 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_20_exponent <= (valid_0_20 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_20_sign <= (valid_0_20 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_21 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h15))) begin
				fregfile_21_mantissa <= (valid_0_21 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_21_exponent <= (valid_0_21 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_21_sign <= (valid_0_21 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_22 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h16))) begin
				fregfile_22_mantissa <= (valid_0_22 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_22_exponent <= (valid_0_22 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_22_sign <= (valid_0_22 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_23 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h17))) begin
				fregfile_23_mantissa <= (valid_0_23 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_23_exponent <= (valid_0_23 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_23_sign <= (valid_0_23 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_24 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h18))) begin
				fregfile_24_mantissa <= (valid_0_24 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_24_exponent <= (valid_0_24 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_24_sign <= (valid_0_24 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_25 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h19))) begin
				fregfile_25_mantissa <= (valid_0_25 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_25_exponent <= (valid_0_25 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_25_sign <= (valid_0_25 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_26 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h1a))) begin
				fregfile_26_mantissa <= (valid_0_26 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_26_exponent <= (valid_0_26 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_26_sign <= (valid_0_26 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_27 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h1b))) begin
				fregfile_27_mantissa <= (valid_0_27 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_27_exponent <= (valid_0_27 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_27_sign <= (valid_0_27 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_28 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h1c))) begin
				fregfile_28_mantissa <= (valid_0_28 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_28_exponent <= (valid_0_28 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_28_sign <= (valid_0_28 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_29 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h1d))) begin
				fregfile_29_mantissa <= (valid_0_29 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_29_exponent <= (valid_0_29 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_29_sign <= (valid_0_29 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_30 | (io_write_ports_1_valid & (io_write_ports_1_addr == 5'h1e))) begin
				fregfile_30_mantissa <= (valid_0_30 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_30_exponent <= (valid_0_30 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_30_sign <= (valid_0_30 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			if (valid_0_31 | (io_write_ports_1_valid & (&io_write_ports_1_addr))) begin
				fregfile_31_mantissa <= (valid_0_31 ? io_write_ports_0_data_mantissa : io_write_ports_1_data_mantissa);
				fregfile_31_exponent <= (valid_0_31 ? io_write_ports_0_data_exponent : io_write_ports_1_data_exponent);
				fregfile_31_sign <= (valid_0_31 ? io_write_ports_0_data_sign : io_write_ports_1_data_sign);
			end
			scoreboard <= (({32 {~io_pipelineFlush}} & scoreboard) & ~scoreboard_clr) | io_scoreboard_set;
			flushed_scoreboard <= (io_pipelineFlush ? (scoreboard | flushed_scoreboard) & ~scoreboard_clr : flushed_scoreboard & ~scoreboard_clr);
			scoreboard_error <= (((scoreboard | flushed_scoreboard) & scoreboard_clr) != scoreboard_clr) & ~io_dm_write_valid;
		end
	assign io_read_ports_0_data_mantissa = (io_read_ports_0_valid ? _GEN[io_read_ports_0_addr * 23+:23] : 23'h000000);
	assign io_read_ports_0_data_exponent = (io_read_ports_0_valid ? _GEN_0[io_read_ports_0_addr * 8+:8] : 8'h00);
	assign io_read_ports_0_data_sign = io_read_ports_0_valid & _GEN_1[io_read_ports_0_addr];
	assign io_read_ports_1_data_mantissa = (io_read_ports_1_valid ? _GEN[io_read_ports_1_addr * 23+:23] : 23'h000000);
	assign io_read_ports_1_data_exponent = (io_read_ports_1_valid ? _GEN_0[io_read_ports_1_addr * 8+:8] : 8'h00);
	assign io_read_ports_1_data_sign = io_read_ports_1_valid & _GEN_1[io_read_ports_1_addr];
	assign io_read_ports_2_data_mantissa = (io_read_ports_2_valid ? _GEN[io_read_ports_2_addr * 23+:23] : 23'h000000);
	assign io_read_ports_2_data_exponent = (io_read_ports_2_valid ? _GEN_0[io_read_ports_2_addr * 8+:8] : 8'h00);
	assign io_read_ports_2_data_sign = io_read_ports_2_valid & _GEN_1[io_read_ports_2_addr];
	assign io_read_ports_3_data_mantissa = (io_read_ports_3_valid ? _GEN[io_read_ports_3_addr * 23+:23] : 23'h000000);
	assign io_read_ports_3_data_exponent = (io_read_ports_3_valid ? _GEN_0[io_read_ports_3_addr * 8+:8] : 8'h00);
	assign io_read_ports_3_data_sign = io_read_ports_3_valid & _GEN_1[io_read_ports_3_addr];
	assign io_scoreboard = scoreboard;
	assign io_busPort_data_0 = {_GEN_1[io_busPortAddr], _GEN_0[io_busPortAddr * 8+:8], _GEN[io_busPortAddr * 23+:23]};
endmodule
