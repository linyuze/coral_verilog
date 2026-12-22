// 配对主机写地址和写数据，保留字节使能，等待片内响应后返回写状态。
// 原始实现  hdl/chisel/src/bus/AxiWrite2TLUL.scala
// 直接子实例  AxiAddressGenerator ×1
module AxiWrite2TLUL (
	clock,
	reset,
	io_axiWrite_addr_ready,
	io_axiWrite_addr_valid,
	io_axiWrite_addr_bits_addr,
	io_axiWrite_addr_bits_prot,
	io_axiWrite_addr_bits_id,
	io_axiWrite_addr_bits_len,
	io_axiWrite_addr_bits_size,
	io_axiWrite_addr_bits_burst,
	io_axiWrite_addr_bits_lock,
	io_axiWrite_addr_bits_cache,
	io_axiWrite_addr_bits_qos,
	io_axiWrite_addr_bits_region,
	io_axiWrite_data_ready,
	io_axiWrite_data_valid,
	io_axiWrite_data_bits_data,
	io_axiWrite_data_bits_strb,
	io_axiWrite_resp_ready,
	io_axiWrite_resp_valid,
	io_axiWrite_resp_bits_id,
	io_axiWrite_resp_bits_resp,
	io_tl_a_ready,
	io_tl_a_valid,
	io_tl_a_bits_opcode,
	io_tl_a_bits_size,
	io_tl_a_bits_source,
	io_tl_a_bits_address,
	io_tl_a_bits_mask,
	io_tl_a_bits_data,
	io_tl_d_ready,
	io_tl_d_valid,
	io_tl_d_bits_source,
	io_tl_d_bits_error
);
	input clock;
	input reset;
	output wire io_axiWrite_addr_ready;
	input io_axiWrite_addr_valid;
	input [31:0] io_axiWrite_addr_bits_addr;
	input [2:0] io_axiWrite_addr_bits_prot;
	input [5:0] io_axiWrite_addr_bits_id;
	input [7:0] io_axiWrite_addr_bits_len;
	input [2:0] io_axiWrite_addr_bits_size;
	input [1:0] io_axiWrite_addr_bits_burst;
	input io_axiWrite_addr_bits_lock;
	input [3:0] io_axiWrite_addr_bits_cache;
	input [3:0] io_axiWrite_addr_bits_qos;
	input [3:0] io_axiWrite_addr_bits_region;
	output wire io_axiWrite_data_ready;
	input io_axiWrite_data_valid;
	input [127:0] io_axiWrite_data_bits_data;
	input [15:0] io_axiWrite_data_bits_strb;
	input io_axiWrite_resp_ready;
	output wire io_axiWrite_resp_valid;
	output wire [5:0] io_axiWrite_resp_bits_id;
	output wire [1:0] io_axiWrite_resp_bits_resp;
	input io_tl_a_ready;
	output wire io_tl_a_valid;
	output wire [2:0] io_tl_a_bits_opcode;
	output wire [3:0] io_tl_a_bits_size;
	output wire [5:0] io_tl_a_bits_source;
	output wire [31:0] io_tl_a_bits_address;
	output wire [15:0] io_tl_a_bits_mask;
	output wire [127:0] io_tl_a_bits_data;
	output wire io_tl_d_ready;
	input io_tl_d_valid;
	input [5:0] io_tl_d_bits_source;
	input io_tl_d_bits_error;
	wire _addrGen_io_in_ready;
	wire _addrGen_io_out_valid;
	wire [2:0] _addrGen_io_out_bits_size;
	reg activeWrites_0_valid;
	reg [7:0] activeWrites_0_bits_beatsLeft;
	reg activeWrites_0_bits_errAccum;
	reg activeWrites_1_valid;
	reg [7:0] activeWrites_1_bits_beatsLeft;
	reg activeWrites_1_bits_errAccum;
	reg activeWrites_2_valid;
	reg [7:0] activeWrites_2_bits_beatsLeft;
	reg activeWrites_2_bits_errAccum;
	reg activeWrites_3_valid;
	reg [7:0] activeWrites_3_bits_beatsLeft;
	reg activeWrites_3_bits_errAccum;
	reg activeWrites_4_valid;
	reg [7:0] activeWrites_4_bits_beatsLeft;
	reg activeWrites_4_bits_errAccum;
	reg activeWrites_5_valid;
	reg [7:0] activeWrites_5_bits_beatsLeft;
	reg activeWrites_5_bits_errAccum;
	reg activeWrites_6_valid;
	reg [7:0] activeWrites_6_bits_beatsLeft;
	reg activeWrites_6_bits_errAccum;
	reg activeWrites_7_valid;
	reg [7:0] activeWrites_7_bits_beatsLeft;
	reg activeWrites_7_bits_errAccum;
	reg activeWrites_8_valid;
	reg [7:0] activeWrites_8_bits_beatsLeft;
	reg activeWrites_8_bits_errAccum;
	reg activeWrites_9_valid;
	reg [7:0] activeWrites_9_bits_beatsLeft;
	reg activeWrites_9_bits_errAccum;
	reg activeWrites_10_valid;
	reg [7:0] activeWrites_10_bits_beatsLeft;
	reg activeWrites_10_bits_errAccum;
	reg activeWrites_11_valid;
	reg [7:0] activeWrites_11_bits_beatsLeft;
	reg activeWrites_11_bits_errAccum;
	reg activeWrites_12_valid;
	reg [7:0] activeWrites_12_bits_beatsLeft;
	reg activeWrites_12_bits_errAccum;
	reg activeWrites_13_valid;
	reg [7:0] activeWrites_13_bits_beatsLeft;
	reg activeWrites_13_bits_errAccum;
	reg activeWrites_14_valid;
	reg [7:0] activeWrites_14_bits_beatsLeft;
	reg activeWrites_14_bits_errAccum;
	reg activeWrites_15_valid;
	reg [7:0] activeWrites_15_bits_beatsLeft;
	reg activeWrites_15_bits_errAccum;
	reg activeWrites_16_valid;
	reg [7:0] activeWrites_16_bits_beatsLeft;
	reg activeWrites_16_bits_errAccum;
	reg activeWrites_17_valid;
	reg [7:0] activeWrites_17_bits_beatsLeft;
	reg activeWrites_17_bits_errAccum;
	reg activeWrites_18_valid;
	reg [7:0] activeWrites_18_bits_beatsLeft;
	reg activeWrites_18_bits_errAccum;
	reg activeWrites_19_valid;
	reg [7:0] activeWrites_19_bits_beatsLeft;
	reg activeWrites_19_bits_errAccum;
	reg activeWrites_20_valid;
	reg [7:0] activeWrites_20_bits_beatsLeft;
	reg activeWrites_20_bits_errAccum;
	reg activeWrites_21_valid;
	reg [7:0] activeWrites_21_bits_beatsLeft;
	reg activeWrites_21_bits_errAccum;
	reg activeWrites_22_valid;
	reg [7:0] activeWrites_22_bits_beatsLeft;
	reg activeWrites_22_bits_errAccum;
	reg activeWrites_23_valid;
	reg [7:0] activeWrites_23_bits_beatsLeft;
	reg activeWrites_23_bits_errAccum;
	reg activeWrites_24_valid;
	reg [7:0] activeWrites_24_bits_beatsLeft;
	reg activeWrites_24_bits_errAccum;
	reg activeWrites_25_valid;
	reg [7:0] activeWrites_25_bits_beatsLeft;
	reg activeWrites_25_bits_errAccum;
	reg activeWrites_26_valid;
	reg [7:0] activeWrites_26_bits_beatsLeft;
	reg activeWrites_26_bits_errAccum;
	reg activeWrites_27_valid;
	reg [7:0] activeWrites_27_bits_beatsLeft;
	reg activeWrites_27_bits_errAccum;
	reg activeWrites_28_valid;
	reg [7:0] activeWrites_28_bits_beatsLeft;
	reg activeWrites_28_bits_errAccum;
	reg activeWrites_29_valid;
	reg [7:0] activeWrites_29_bits_beatsLeft;
	reg activeWrites_29_bits_errAccum;
	reg activeWrites_30_valid;
	reg [7:0] activeWrites_30_bits_beatsLeft;
	reg activeWrites_30_bits_errAccum;
	reg activeWrites_31_valid;
	reg [7:0] activeWrites_31_bits_beatsLeft;
	reg activeWrites_31_bits_errAccum;
	reg activeWrites_32_valid;
	reg [7:0] activeWrites_32_bits_beatsLeft;
	reg activeWrites_32_bits_errAccum;
	reg activeWrites_33_valid;
	reg [7:0] activeWrites_33_bits_beatsLeft;
	reg activeWrites_33_bits_errAccum;
	reg activeWrites_34_valid;
	reg [7:0] activeWrites_34_bits_beatsLeft;
	reg activeWrites_34_bits_errAccum;
	reg activeWrites_35_valid;
	reg [7:0] activeWrites_35_bits_beatsLeft;
	reg activeWrites_35_bits_errAccum;
	reg activeWrites_36_valid;
	reg [7:0] activeWrites_36_bits_beatsLeft;
	reg activeWrites_36_bits_errAccum;
	reg activeWrites_37_valid;
	reg [7:0] activeWrites_37_bits_beatsLeft;
	reg activeWrites_37_bits_errAccum;
	reg activeWrites_38_valid;
	reg [7:0] activeWrites_38_bits_beatsLeft;
	reg activeWrites_38_bits_errAccum;
	reg activeWrites_39_valid;
	reg [7:0] activeWrites_39_bits_beatsLeft;
	reg activeWrites_39_bits_errAccum;
	reg activeWrites_40_valid;
	reg [7:0] activeWrites_40_bits_beatsLeft;
	reg activeWrites_40_bits_errAccum;
	reg activeWrites_41_valid;
	reg [7:0] activeWrites_41_bits_beatsLeft;
	reg activeWrites_41_bits_errAccum;
	reg activeWrites_42_valid;
	reg [7:0] activeWrites_42_bits_beatsLeft;
	reg activeWrites_42_bits_errAccum;
	reg activeWrites_43_valid;
	reg [7:0] activeWrites_43_bits_beatsLeft;
	reg activeWrites_43_bits_errAccum;
	reg activeWrites_44_valid;
	reg [7:0] activeWrites_44_bits_beatsLeft;
	reg activeWrites_44_bits_errAccum;
	reg activeWrites_45_valid;
	reg [7:0] activeWrites_45_bits_beatsLeft;
	reg activeWrites_45_bits_errAccum;
	reg activeWrites_46_valid;
	reg [7:0] activeWrites_46_bits_beatsLeft;
	reg activeWrites_46_bits_errAccum;
	reg activeWrites_47_valid;
	reg [7:0] activeWrites_47_bits_beatsLeft;
	reg activeWrites_47_bits_errAccum;
	reg activeWrites_48_valid;
	reg [7:0] activeWrites_48_bits_beatsLeft;
	reg activeWrites_48_bits_errAccum;
	reg activeWrites_49_valid;
	reg [7:0] activeWrites_49_bits_beatsLeft;
	reg activeWrites_49_bits_errAccum;
	reg activeWrites_50_valid;
	reg [7:0] activeWrites_50_bits_beatsLeft;
	reg activeWrites_50_bits_errAccum;
	reg activeWrites_51_valid;
	reg [7:0] activeWrites_51_bits_beatsLeft;
	reg activeWrites_51_bits_errAccum;
	reg activeWrites_52_valid;
	reg [7:0] activeWrites_52_bits_beatsLeft;
	reg activeWrites_52_bits_errAccum;
	reg activeWrites_53_valid;
	reg [7:0] activeWrites_53_bits_beatsLeft;
	reg activeWrites_53_bits_errAccum;
	reg activeWrites_54_valid;
	reg [7:0] activeWrites_54_bits_beatsLeft;
	reg activeWrites_54_bits_errAccum;
	reg activeWrites_55_valid;
	reg [7:0] activeWrites_55_bits_beatsLeft;
	reg activeWrites_55_bits_errAccum;
	reg activeWrites_56_valid;
	reg [7:0] activeWrites_56_bits_beatsLeft;
	reg activeWrites_56_bits_errAccum;
	reg activeWrites_57_valid;
	reg [7:0] activeWrites_57_bits_beatsLeft;
	reg activeWrites_57_bits_errAccum;
	reg activeWrites_58_valid;
	reg [7:0] activeWrites_58_bits_beatsLeft;
	reg activeWrites_58_bits_errAccum;
	reg activeWrites_59_valid;
	reg [7:0] activeWrites_59_bits_beatsLeft;
	reg activeWrites_59_bits_errAccum;
	reg activeWrites_60_valid;
	reg [7:0] activeWrites_60_bits_beatsLeft;
	reg activeWrites_60_bits_errAccum;
	reg activeWrites_61_valid;
	reg [7:0] activeWrites_61_bits_beatsLeft;
	reg activeWrites_61_bits_errAccum;
	reg activeWrites_62_valid;
	reg [7:0] activeWrites_62_bits_beatsLeft;
	reg activeWrites_62_bits_errAccum;
	reg activeWrites_63_valid;
	reg [7:0] activeWrites_63_bits_beatsLeft;
	reg activeWrites_63_bits_errAccum;
	wire [63:0] _GEN = {activeWrites_63_valid, activeWrites_62_valid, activeWrites_61_valid, activeWrites_60_valid, activeWrites_59_valid, activeWrites_58_valid, activeWrites_57_valid, activeWrites_56_valid, activeWrites_55_valid, activeWrites_54_valid, activeWrites_53_valid, activeWrites_52_valid, activeWrites_51_valid, activeWrites_50_valid, activeWrites_49_valid, activeWrites_48_valid, activeWrites_47_valid, activeWrites_46_valid, activeWrites_45_valid, activeWrites_44_valid, activeWrites_43_valid, activeWrites_42_valid, activeWrites_41_valid, activeWrites_40_valid, activeWrites_39_valid, activeWrites_38_valid, activeWrites_37_valid, activeWrites_36_valid, activeWrites_35_valid, activeWrites_34_valid, activeWrites_33_valid, activeWrites_32_valid, activeWrites_31_valid, activeWrites_30_valid, activeWrites_29_valid, activeWrites_28_valid, activeWrites_27_valid, activeWrites_26_valid, activeWrites_25_valid, activeWrites_24_valid, activeWrites_23_valid, activeWrites_22_valid, activeWrites_21_valid, activeWrites_20_valid, activeWrites_19_valid, activeWrites_18_valid, activeWrites_17_valid, activeWrites_16_valid, activeWrites_15_valid, activeWrites_14_valid, activeWrites_13_valid, activeWrites_12_valid, activeWrites_11_valid, activeWrites_10_valid, activeWrites_9_valid, activeWrites_8_valid, activeWrites_7_valid, activeWrites_6_valid, activeWrites_5_valid, activeWrites_4_valid, activeWrites_3_valid, activeWrites_2_valid, activeWrites_1_valid, activeWrites_0_valid};
	wire io_axiWrite_addr_ready_0 = _addrGen_io_in_ready & ~_GEN[io_axiWrite_addr_bits_id];
	wire [511:0] _GEN_0 = {activeWrites_63_bits_beatsLeft, activeWrites_62_bits_beatsLeft, activeWrites_61_bits_beatsLeft, activeWrites_60_bits_beatsLeft, activeWrites_59_bits_beatsLeft, activeWrites_58_bits_beatsLeft, activeWrites_57_bits_beatsLeft, activeWrites_56_bits_beatsLeft, activeWrites_55_bits_beatsLeft, activeWrites_54_bits_beatsLeft, activeWrites_53_bits_beatsLeft, activeWrites_52_bits_beatsLeft, activeWrites_51_bits_beatsLeft, activeWrites_50_bits_beatsLeft, activeWrites_49_bits_beatsLeft, activeWrites_48_bits_beatsLeft, activeWrites_47_bits_beatsLeft, activeWrites_46_bits_beatsLeft, activeWrites_45_bits_beatsLeft, activeWrites_44_bits_beatsLeft, activeWrites_43_bits_beatsLeft, activeWrites_42_bits_beatsLeft, activeWrites_41_bits_beatsLeft, activeWrites_40_bits_beatsLeft, activeWrites_39_bits_beatsLeft, activeWrites_38_bits_beatsLeft, activeWrites_37_bits_beatsLeft, activeWrites_36_bits_beatsLeft, activeWrites_35_bits_beatsLeft, activeWrites_34_bits_beatsLeft, activeWrites_33_bits_beatsLeft, activeWrites_32_bits_beatsLeft, activeWrites_31_bits_beatsLeft, activeWrites_30_bits_beatsLeft, activeWrites_29_bits_beatsLeft, activeWrites_28_bits_beatsLeft, activeWrites_27_bits_beatsLeft, activeWrites_26_bits_beatsLeft, activeWrites_25_bits_beatsLeft, activeWrites_24_bits_beatsLeft, activeWrites_23_bits_beatsLeft, activeWrites_22_bits_beatsLeft, activeWrites_21_bits_beatsLeft, activeWrites_20_bits_beatsLeft, activeWrites_19_bits_beatsLeft, activeWrites_18_bits_beatsLeft, activeWrites_17_bits_beatsLeft, activeWrites_16_bits_beatsLeft, activeWrites_15_bits_beatsLeft, activeWrites_14_bits_beatsLeft, activeWrites_13_bits_beatsLeft, activeWrites_12_bits_beatsLeft, activeWrites_11_bits_beatsLeft, activeWrites_10_bits_beatsLeft, activeWrites_9_bits_beatsLeft, activeWrites_8_bits_beatsLeft, activeWrites_7_bits_beatsLeft, activeWrites_6_bits_beatsLeft, activeWrites_5_bits_beatsLeft, activeWrites_4_bits_beatsLeft, activeWrites_3_bits_beatsLeft, activeWrites_2_bits_beatsLeft, activeWrites_1_bits_beatsLeft, activeWrites_0_bits_beatsLeft};
	wire [63:0] _GEN_1 = {activeWrites_63_bits_errAccum, activeWrites_62_bits_errAccum, activeWrites_61_bits_errAccum, activeWrites_60_bits_errAccum, activeWrites_59_bits_errAccum, activeWrites_58_bits_errAccum, activeWrites_57_bits_errAccum, activeWrites_56_bits_errAccum, activeWrites_55_bits_errAccum, activeWrites_54_bits_errAccum, activeWrites_53_bits_errAccum, activeWrites_52_bits_errAccum, activeWrites_51_bits_errAccum, activeWrites_50_bits_errAccum, activeWrites_49_bits_errAccum, activeWrites_48_bits_errAccum, activeWrites_47_bits_errAccum, activeWrites_46_bits_errAccum, activeWrites_45_bits_errAccum, activeWrites_44_bits_errAccum, activeWrites_43_bits_errAccum, activeWrites_42_bits_errAccum, activeWrites_41_bits_errAccum, activeWrites_40_bits_errAccum, activeWrites_39_bits_errAccum, activeWrites_38_bits_errAccum, activeWrites_37_bits_errAccum, activeWrites_36_bits_errAccum, activeWrites_35_bits_errAccum, activeWrites_34_bits_errAccum, activeWrites_33_bits_errAccum, activeWrites_32_bits_errAccum, activeWrites_31_bits_errAccum, activeWrites_30_bits_errAccum, activeWrites_29_bits_errAccum, activeWrites_28_bits_errAccum, activeWrites_27_bits_errAccum, activeWrites_26_bits_errAccum, activeWrites_25_bits_errAccum, activeWrites_24_bits_errAccum, activeWrites_23_bits_errAccum, activeWrites_22_bits_errAccum, activeWrites_21_bits_errAccum, activeWrites_20_bits_errAccum, activeWrites_19_bits_errAccum, activeWrites_18_bits_errAccum, activeWrites_17_bits_errAccum, activeWrites_16_bits_errAccum, activeWrites_15_bits_errAccum, activeWrites_14_bits_errAccum, activeWrites_13_bits_errAccum, activeWrites_12_bits_errAccum, activeWrites_11_bits_errAccum, activeWrites_10_bits_errAccum, activeWrites_9_bits_errAccum, activeWrites_8_bits_errAccum, activeWrites_7_bits_errAccum, activeWrites_6_bits_errAccum, activeWrites_5_bits_errAccum, activeWrites_4_bits_errAccum, activeWrites_3_bits_errAccum, activeWrites_2_bits_errAccum, activeWrites_1_bits_errAccum, activeWrites_0_bits_errAccum};
	wire wDLast = _GEN_0[io_tl_d_bits_source * 8+:8] == 8'h00;
	wire io_tl_d_ready_0 = ~wDLast | io_axiWrite_resp_ready;
	wire _isAwFire_T_126 = io_axiWrite_addr_ready_0 & io_axiWrite_addr_valid;
	wire isAwFire = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h00);
	wire _isDResp_T_126 = io_tl_d_ready_0 & io_tl_d_valid;
	wire isDResp = _isDResp_T_126 & (io_tl_d_bits_source == 6'h00);
	wire isAwFire_1 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h01);
	wire isDResp_1 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h01);
	wire isAwFire_2 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h02);
	wire isDResp_2 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h02);
	wire isAwFire_3 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h03);
	wire isDResp_3 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h03);
	wire isAwFire_4 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h04);
	wire isDResp_4 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h04);
	wire isAwFire_5 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h05);
	wire isDResp_5 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h05);
	wire isAwFire_6 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h06);
	wire isDResp_6 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h06);
	wire isAwFire_7 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h07);
	wire isDResp_7 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h07);
	wire isAwFire_8 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h08);
	wire isDResp_8 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h08);
	wire isAwFire_9 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h09);
	wire isDResp_9 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h09);
	wire isAwFire_10 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h0a);
	wire isDResp_10 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h0a);
	wire isAwFire_11 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h0b);
	wire isDResp_11 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h0b);
	wire isAwFire_12 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h0c);
	wire isDResp_12 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h0c);
	wire isAwFire_13 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h0d);
	wire isDResp_13 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h0d);
	wire isAwFire_14 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h0e);
	wire isDResp_14 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h0e);
	wire isAwFire_15 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h0f);
	wire isDResp_15 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h0f);
	wire isAwFire_16 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h10);
	wire isDResp_16 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h10);
	wire isAwFire_17 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h11);
	wire isDResp_17 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h11);
	wire isAwFire_18 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h12);
	wire isDResp_18 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h12);
	wire isAwFire_19 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h13);
	wire isDResp_19 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h13);
	wire isAwFire_20 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h14);
	wire isDResp_20 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h14);
	wire isAwFire_21 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h15);
	wire isDResp_21 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h15);
	wire isAwFire_22 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h16);
	wire isDResp_22 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h16);
	wire isAwFire_23 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h17);
	wire isDResp_23 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h17);
	wire isAwFire_24 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h18);
	wire isDResp_24 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h18);
	wire isAwFire_25 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h19);
	wire isDResp_25 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h19);
	wire isAwFire_26 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h1a);
	wire isDResp_26 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h1a);
	wire isAwFire_27 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h1b);
	wire isDResp_27 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h1b);
	wire isAwFire_28 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h1c);
	wire isDResp_28 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h1c);
	wire isAwFire_29 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h1d);
	wire isDResp_29 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h1d);
	wire isAwFire_30 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h1e);
	wire isDResp_30 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h1e);
	wire isAwFire_31 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h1f);
	wire isDResp_31 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h1f);
	wire isAwFire_32 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h20);
	wire isDResp_32 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h20);
	wire isAwFire_33 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h21);
	wire isDResp_33 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h21);
	wire isAwFire_34 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h22);
	wire isDResp_34 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h22);
	wire isAwFire_35 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h23);
	wire isDResp_35 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h23);
	wire isAwFire_36 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h24);
	wire isDResp_36 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h24);
	wire isAwFire_37 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h25);
	wire isDResp_37 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h25);
	wire isAwFire_38 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h26);
	wire isDResp_38 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h26);
	wire isAwFire_39 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h27);
	wire isDResp_39 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h27);
	wire isAwFire_40 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h28);
	wire isDResp_40 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h28);
	wire isAwFire_41 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h29);
	wire isDResp_41 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h29);
	wire isAwFire_42 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h2a);
	wire isDResp_42 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h2a);
	wire isAwFire_43 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h2b);
	wire isDResp_43 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h2b);
	wire isAwFire_44 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h2c);
	wire isDResp_44 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h2c);
	wire isAwFire_45 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h2d);
	wire isDResp_45 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h2d);
	wire isAwFire_46 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h2e);
	wire isDResp_46 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h2e);
	wire isAwFire_47 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h2f);
	wire isDResp_47 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h2f);
	wire isAwFire_48 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h30);
	wire isDResp_48 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h30);
	wire isAwFire_49 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h31);
	wire isDResp_49 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h31);
	wire isAwFire_50 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h32);
	wire isDResp_50 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h32);
	wire isAwFire_51 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h33);
	wire isDResp_51 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h33);
	wire isAwFire_52 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h34);
	wire isDResp_52 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h34);
	wire isAwFire_53 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h35);
	wire isDResp_53 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h35);
	wire isAwFire_54 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h36);
	wire isDResp_54 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h36);
	wire isAwFire_55 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h37);
	wire isDResp_55 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h37);
	wire isAwFire_56 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h38);
	wire isDResp_56 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h38);
	wire isAwFire_57 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h39);
	wire isDResp_57 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h39);
	wire isAwFire_58 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h3a);
	wire isDResp_58 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h3a);
	wire isAwFire_59 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h3b);
	wire isDResp_59 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h3b);
	wire isAwFire_60 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h3c);
	wire isDResp_60 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h3c);
	wire isAwFire_61 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h3d);
	wire isDResp_61 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h3d);
	wire isAwFire_62 = _isAwFire_T_126 & (io_axiWrite_addr_bits_id == 6'h3e);
	wire isDResp_62 = _isDResp_T_126 & (io_tl_d_bits_source == 6'h3e);
	wire isAwFire_63 = _isAwFire_T_126 & (&io_axiWrite_addr_bits_id);
	wire isDResp_63 = _isDResp_T_126 & (&io_tl_d_bits_source);
	always @(posedge clock or posedge reset)
		if (reset) begin
			activeWrites_0_valid <= 1'h0;
			activeWrites_0_bits_beatsLeft <= 8'h00;
			activeWrites_0_bits_errAccum <= 1'h0;
			activeWrites_1_valid <= 1'h0;
			activeWrites_1_bits_beatsLeft <= 8'h00;
			activeWrites_1_bits_errAccum <= 1'h0;
			activeWrites_2_valid <= 1'h0;
			activeWrites_2_bits_beatsLeft <= 8'h00;
			activeWrites_2_bits_errAccum <= 1'h0;
			activeWrites_3_valid <= 1'h0;
			activeWrites_3_bits_beatsLeft <= 8'h00;
			activeWrites_3_bits_errAccum <= 1'h0;
			activeWrites_4_valid <= 1'h0;
			activeWrites_4_bits_beatsLeft <= 8'h00;
			activeWrites_4_bits_errAccum <= 1'h0;
			activeWrites_5_valid <= 1'h0;
			activeWrites_5_bits_beatsLeft <= 8'h00;
			activeWrites_5_bits_errAccum <= 1'h0;
			activeWrites_6_valid <= 1'h0;
			activeWrites_6_bits_beatsLeft <= 8'h00;
			activeWrites_6_bits_errAccum <= 1'h0;
			activeWrites_7_valid <= 1'h0;
			activeWrites_7_bits_beatsLeft <= 8'h00;
			activeWrites_7_bits_errAccum <= 1'h0;
			activeWrites_8_valid <= 1'h0;
			activeWrites_8_bits_beatsLeft <= 8'h00;
			activeWrites_8_bits_errAccum <= 1'h0;
			activeWrites_9_valid <= 1'h0;
			activeWrites_9_bits_beatsLeft <= 8'h00;
			activeWrites_9_bits_errAccum <= 1'h0;
			activeWrites_10_valid <= 1'h0;
			activeWrites_10_bits_beatsLeft <= 8'h00;
			activeWrites_10_bits_errAccum <= 1'h0;
			activeWrites_11_valid <= 1'h0;
			activeWrites_11_bits_beatsLeft <= 8'h00;
			activeWrites_11_bits_errAccum <= 1'h0;
			activeWrites_12_valid <= 1'h0;
			activeWrites_12_bits_beatsLeft <= 8'h00;
			activeWrites_12_bits_errAccum <= 1'h0;
			activeWrites_13_valid <= 1'h0;
			activeWrites_13_bits_beatsLeft <= 8'h00;
			activeWrites_13_bits_errAccum <= 1'h0;
			activeWrites_14_valid <= 1'h0;
			activeWrites_14_bits_beatsLeft <= 8'h00;
			activeWrites_14_bits_errAccum <= 1'h0;
			activeWrites_15_valid <= 1'h0;
			activeWrites_15_bits_beatsLeft <= 8'h00;
			activeWrites_15_bits_errAccum <= 1'h0;
			activeWrites_16_valid <= 1'h0;
			activeWrites_16_bits_beatsLeft <= 8'h00;
			activeWrites_16_bits_errAccum <= 1'h0;
			activeWrites_17_valid <= 1'h0;
			activeWrites_17_bits_beatsLeft <= 8'h00;
			activeWrites_17_bits_errAccum <= 1'h0;
			activeWrites_18_valid <= 1'h0;
			activeWrites_18_bits_beatsLeft <= 8'h00;
			activeWrites_18_bits_errAccum <= 1'h0;
			activeWrites_19_valid <= 1'h0;
			activeWrites_19_bits_beatsLeft <= 8'h00;
			activeWrites_19_bits_errAccum <= 1'h0;
			activeWrites_20_valid <= 1'h0;
			activeWrites_20_bits_beatsLeft <= 8'h00;
			activeWrites_20_bits_errAccum <= 1'h0;
			activeWrites_21_valid <= 1'h0;
			activeWrites_21_bits_beatsLeft <= 8'h00;
			activeWrites_21_bits_errAccum <= 1'h0;
			activeWrites_22_valid <= 1'h0;
			activeWrites_22_bits_beatsLeft <= 8'h00;
			activeWrites_22_bits_errAccum <= 1'h0;
			activeWrites_23_valid <= 1'h0;
			activeWrites_23_bits_beatsLeft <= 8'h00;
			activeWrites_23_bits_errAccum <= 1'h0;
			activeWrites_24_valid <= 1'h0;
			activeWrites_24_bits_beatsLeft <= 8'h00;
			activeWrites_24_bits_errAccum <= 1'h0;
			activeWrites_25_valid <= 1'h0;
			activeWrites_25_bits_beatsLeft <= 8'h00;
			activeWrites_25_bits_errAccum <= 1'h0;
			activeWrites_26_valid <= 1'h0;
			activeWrites_26_bits_beatsLeft <= 8'h00;
			activeWrites_26_bits_errAccum <= 1'h0;
			activeWrites_27_valid <= 1'h0;
			activeWrites_27_bits_beatsLeft <= 8'h00;
			activeWrites_27_bits_errAccum <= 1'h0;
			activeWrites_28_valid <= 1'h0;
			activeWrites_28_bits_beatsLeft <= 8'h00;
			activeWrites_28_bits_errAccum <= 1'h0;
			activeWrites_29_valid <= 1'h0;
			activeWrites_29_bits_beatsLeft <= 8'h00;
			activeWrites_29_bits_errAccum <= 1'h0;
			activeWrites_30_valid <= 1'h0;
			activeWrites_30_bits_beatsLeft <= 8'h00;
			activeWrites_30_bits_errAccum <= 1'h0;
			activeWrites_31_valid <= 1'h0;
			activeWrites_31_bits_beatsLeft <= 8'h00;
			activeWrites_31_bits_errAccum <= 1'h0;
			activeWrites_32_valid <= 1'h0;
			activeWrites_32_bits_beatsLeft <= 8'h00;
			activeWrites_32_bits_errAccum <= 1'h0;
			activeWrites_33_valid <= 1'h0;
			activeWrites_33_bits_beatsLeft <= 8'h00;
			activeWrites_33_bits_errAccum <= 1'h0;
			activeWrites_34_valid <= 1'h0;
			activeWrites_34_bits_beatsLeft <= 8'h00;
			activeWrites_34_bits_errAccum <= 1'h0;
			activeWrites_35_valid <= 1'h0;
			activeWrites_35_bits_beatsLeft <= 8'h00;
			activeWrites_35_bits_errAccum <= 1'h0;
			activeWrites_36_valid <= 1'h0;
			activeWrites_36_bits_beatsLeft <= 8'h00;
			activeWrites_36_bits_errAccum <= 1'h0;
			activeWrites_37_valid <= 1'h0;
			activeWrites_37_bits_beatsLeft <= 8'h00;
			activeWrites_37_bits_errAccum <= 1'h0;
			activeWrites_38_valid <= 1'h0;
			activeWrites_38_bits_beatsLeft <= 8'h00;
			activeWrites_38_bits_errAccum <= 1'h0;
			activeWrites_39_valid <= 1'h0;
			activeWrites_39_bits_beatsLeft <= 8'h00;
			activeWrites_39_bits_errAccum <= 1'h0;
			activeWrites_40_valid <= 1'h0;
			activeWrites_40_bits_beatsLeft <= 8'h00;
			activeWrites_40_bits_errAccum <= 1'h0;
			activeWrites_41_valid <= 1'h0;
			activeWrites_41_bits_beatsLeft <= 8'h00;
			activeWrites_41_bits_errAccum <= 1'h0;
			activeWrites_42_valid <= 1'h0;
			activeWrites_42_bits_beatsLeft <= 8'h00;
			activeWrites_42_bits_errAccum <= 1'h0;
			activeWrites_43_valid <= 1'h0;
			activeWrites_43_bits_beatsLeft <= 8'h00;
			activeWrites_43_bits_errAccum <= 1'h0;
			activeWrites_44_valid <= 1'h0;
			activeWrites_44_bits_beatsLeft <= 8'h00;
			activeWrites_44_bits_errAccum <= 1'h0;
			activeWrites_45_valid <= 1'h0;
			activeWrites_45_bits_beatsLeft <= 8'h00;
			activeWrites_45_bits_errAccum <= 1'h0;
			activeWrites_46_valid <= 1'h0;
			activeWrites_46_bits_beatsLeft <= 8'h00;
			activeWrites_46_bits_errAccum <= 1'h0;
			activeWrites_47_valid <= 1'h0;
			activeWrites_47_bits_beatsLeft <= 8'h00;
			activeWrites_47_bits_errAccum <= 1'h0;
			activeWrites_48_valid <= 1'h0;
			activeWrites_48_bits_beatsLeft <= 8'h00;
			activeWrites_48_bits_errAccum <= 1'h0;
			activeWrites_49_valid <= 1'h0;
			activeWrites_49_bits_beatsLeft <= 8'h00;
			activeWrites_49_bits_errAccum <= 1'h0;
			activeWrites_50_valid <= 1'h0;
			activeWrites_50_bits_beatsLeft <= 8'h00;
			activeWrites_50_bits_errAccum <= 1'h0;
			activeWrites_51_valid <= 1'h0;
			activeWrites_51_bits_beatsLeft <= 8'h00;
			activeWrites_51_bits_errAccum <= 1'h0;
			activeWrites_52_valid <= 1'h0;
			activeWrites_52_bits_beatsLeft <= 8'h00;
			activeWrites_52_bits_errAccum <= 1'h0;
			activeWrites_53_valid <= 1'h0;
			activeWrites_53_bits_beatsLeft <= 8'h00;
			activeWrites_53_bits_errAccum <= 1'h0;
			activeWrites_54_valid <= 1'h0;
			activeWrites_54_bits_beatsLeft <= 8'h00;
			activeWrites_54_bits_errAccum <= 1'h0;
			activeWrites_55_valid <= 1'h0;
			activeWrites_55_bits_beatsLeft <= 8'h00;
			activeWrites_55_bits_errAccum <= 1'h0;
			activeWrites_56_valid <= 1'h0;
			activeWrites_56_bits_beatsLeft <= 8'h00;
			activeWrites_56_bits_errAccum <= 1'h0;
			activeWrites_57_valid <= 1'h0;
			activeWrites_57_bits_beatsLeft <= 8'h00;
			activeWrites_57_bits_errAccum <= 1'h0;
			activeWrites_58_valid <= 1'h0;
			activeWrites_58_bits_beatsLeft <= 8'h00;
			activeWrites_58_bits_errAccum <= 1'h0;
			activeWrites_59_valid <= 1'h0;
			activeWrites_59_bits_beatsLeft <= 8'h00;
			activeWrites_59_bits_errAccum <= 1'h0;
			activeWrites_60_valid <= 1'h0;
			activeWrites_60_bits_beatsLeft <= 8'h00;
			activeWrites_60_bits_errAccum <= 1'h0;
			activeWrites_61_valid <= 1'h0;
			activeWrites_61_bits_beatsLeft <= 8'h00;
			activeWrites_61_bits_errAccum <= 1'h0;
			activeWrites_62_valid <= 1'h0;
			activeWrites_62_bits_beatsLeft <= 8'h00;
			activeWrites_62_bits_errAccum <= 1'h0;
			activeWrites_63_valid <= 1'h0;
			activeWrites_63_bits_beatsLeft <= 8'h00;
			activeWrites_63_bits_errAccum <= 1'h0;
		end
		else begin
			activeWrites_0_valid <= isAwFire | (isDResp ? |activeWrites_0_bits_beatsLeft : activeWrites_0_valid);
			if (isAwFire)
				activeWrites_0_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp)
				activeWrites_0_bits_beatsLeft <= activeWrites_0_bits_beatsLeft - 8'h01;
			activeWrites_0_bits_errAccum <= ~isAwFire & ((isDResp & io_tl_d_bits_error) | activeWrites_0_bits_errAccum);
			activeWrites_1_valid <= isAwFire_1 | (isDResp_1 ? |activeWrites_1_bits_beatsLeft : activeWrites_1_valid);
			if (isAwFire_1)
				activeWrites_1_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_1)
				activeWrites_1_bits_beatsLeft <= activeWrites_1_bits_beatsLeft - 8'h01;
			activeWrites_1_bits_errAccum <= ~isAwFire_1 & ((isDResp_1 & io_tl_d_bits_error) | activeWrites_1_bits_errAccum);
			activeWrites_2_valid <= isAwFire_2 | (isDResp_2 ? |activeWrites_2_bits_beatsLeft : activeWrites_2_valid);
			if (isAwFire_2)
				activeWrites_2_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_2)
				activeWrites_2_bits_beatsLeft <= activeWrites_2_bits_beatsLeft - 8'h01;
			activeWrites_2_bits_errAccum <= ~isAwFire_2 & ((isDResp_2 & io_tl_d_bits_error) | activeWrites_2_bits_errAccum);
			activeWrites_3_valid <= isAwFire_3 | (isDResp_3 ? |activeWrites_3_bits_beatsLeft : activeWrites_3_valid);
			if (isAwFire_3)
				activeWrites_3_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_3)
				activeWrites_3_bits_beatsLeft <= activeWrites_3_bits_beatsLeft - 8'h01;
			activeWrites_3_bits_errAccum <= ~isAwFire_3 & ((isDResp_3 & io_tl_d_bits_error) | activeWrites_3_bits_errAccum);
			activeWrites_4_valid <= isAwFire_4 | (isDResp_4 ? |activeWrites_4_bits_beatsLeft : activeWrites_4_valid);
			if (isAwFire_4)
				activeWrites_4_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_4)
				activeWrites_4_bits_beatsLeft <= activeWrites_4_bits_beatsLeft - 8'h01;
			activeWrites_4_bits_errAccum <= ~isAwFire_4 & ((isDResp_4 & io_tl_d_bits_error) | activeWrites_4_bits_errAccum);
			activeWrites_5_valid <= isAwFire_5 | (isDResp_5 ? |activeWrites_5_bits_beatsLeft : activeWrites_5_valid);
			if (isAwFire_5)
				activeWrites_5_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_5)
				activeWrites_5_bits_beatsLeft <= activeWrites_5_bits_beatsLeft - 8'h01;
			activeWrites_5_bits_errAccum <= ~isAwFire_5 & ((isDResp_5 & io_tl_d_bits_error) | activeWrites_5_bits_errAccum);
			activeWrites_6_valid <= isAwFire_6 | (isDResp_6 ? |activeWrites_6_bits_beatsLeft : activeWrites_6_valid);
			if (isAwFire_6)
				activeWrites_6_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_6)
				activeWrites_6_bits_beatsLeft <= activeWrites_6_bits_beatsLeft - 8'h01;
			activeWrites_6_bits_errAccum <= ~isAwFire_6 & ((isDResp_6 & io_tl_d_bits_error) | activeWrites_6_bits_errAccum);
			activeWrites_7_valid <= isAwFire_7 | (isDResp_7 ? |activeWrites_7_bits_beatsLeft : activeWrites_7_valid);
			if (isAwFire_7)
				activeWrites_7_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_7)
				activeWrites_7_bits_beatsLeft <= activeWrites_7_bits_beatsLeft - 8'h01;
			activeWrites_7_bits_errAccum <= ~isAwFire_7 & ((isDResp_7 & io_tl_d_bits_error) | activeWrites_7_bits_errAccum);
			activeWrites_8_valid <= isAwFire_8 | (isDResp_8 ? |activeWrites_8_bits_beatsLeft : activeWrites_8_valid);
			if (isAwFire_8)
				activeWrites_8_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_8)
				activeWrites_8_bits_beatsLeft <= activeWrites_8_bits_beatsLeft - 8'h01;
			activeWrites_8_bits_errAccum <= ~isAwFire_8 & ((isDResp_8 & io_tl_d_bits_error) | activeWrites_8_bits_errAccum);
			activeWrites_9_valid <= isAwFire_9 | (isDResp_9 ? |activeWrites_9_bits_beatsLeft : activeWrites_9_valid);
			if (isAwFire_9)
				activeWrites_9_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_9)
				activeWrites_9_bits_beatsLeft <= activeWrites_9_bits_beatsLeft - 8'h01;
			activeWrites_9_bits_errAccum <= ~isAwFire_9 & ((isDResp_9 & io_tl_d_bits_error) | activeWrites_9_bits_errAccum);
			activeWrites_10_valid <= isAwFire_10 | (isDResp_10 ? |activeWrites_10_bits_beatsLeft : activeWrites_10_valid);
			if (isAwFire_10)
				activeWrites_10_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_10)
				activeWrites_10_bits_beatsLeft <= activeWrites_10_bits_beatsLeft - 8'h01;
			activeWrites_10_bits_errAccum <= ~isAwFire_10 & ((isDResp_10 & io_tl_d_bits_error) | activeWrites_10_bits_errAccum);
			activeWrites_11_valid <= isAwFire_11 | (isDResp_11 ? |activeWrites_11_bits_beatsLeft : activeWrites_11_valid);
			if (isAwFire_11)
				activeWrites_11_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_11)
				activeWrites_11_bits_beatsLeft <= activeWrites_11_bits_beatsLeft - 8'h01;
			activeWrites_11_bits_errAccum <= ~isAwFire_11 & ((isDResp_11 & io_tl_d_bits_error) | activeWrites_11_bits_errAccum);
			activeWrites_12_valid <= isAwFire_12 | (isDResp_12 ? |activeWrites_12_bits_beatsLeft : activeWrites_12_valid);
			if (isAwFire_12)
				activeWrites_12_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_12)
				activeWrites_12_bits_beatsLeft <= activeWrites_12_bits_beatsLeft - 8'h01;
			activeWrites_12_bits_errAccum <= ~isAwFire_12 & ((isDResp_12 & io_tl_d_bits_error) | activeWrites_12_bits_errAccum);
			activeWrites_13_valid <= isAwFire_13 | (isDResp_13 ? |activeWrites_13_bits_beatsLeft : activeWrites_13_valid);
			if (isAwFire_13)
				activeWrites_13_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_13)
				activeWrites_13_bits_beatsLeft <= activeWrites_13_bits_beatsLeft - 8'h01;
			activeWrites_13_bits_errAccum <= ~isAwFire_13 & ((isDResp_13 & io_tl_d_bits_error) | activeWrites_13_bits_errAccum);
			activeWrites_14_valid <= isAwFire_14 | (isDResp_14 ? |activeWrites_14_bits_beatsLeft : activeWrites_14_valid);
			if (isAwFire_14)
				activeWrites_14_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_14)
				activeWrites_14_bits_beatsLeft <= activeWrites_14_bits_beatsLeft - 8'h01;
			activeWrites_14_bits_errAccum <= ~isAwFire_14 & ((isDResp_14 & io_tl_d_bits_error) | activeWrites_14_bits_errAccum);
			activeWrites_15_valid <= isAwFire_15 | (isDResp_15 ? |activeWrites_15_bits_beatsLeft : activeWrites_15_valid);
			if (isAwFire_15)
				activeWrites_15_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_15)
				activeWrites_15_bits_beatsLeft <= activeWrites_15_bits_beatsLeft - 8'h01;
			activeWrites_15_bits_errAccum <= ~isAwFire_15 & ((isDResp_15 & io_tl_d_bits_error) | activeWrites_15_bits_errAccum);
			activeWrites_16_valid <= isAwFire_16 | (isDResp_16 ? |activeWrites_16_bits_beatsLeft : activeWrites_16_valid);
			if (isAwFire_16)
				activeWrites_16_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_16)
				activeWrites_16_bits_beatsLeft <= activeWrites_16_bits_beatsLeft - 8'h01;
			activeWrites_16_bits_errAccum <= ~isAwFire_16 & ((isDResp_16 & io_tl_d_bits_error) | activeWrites_16_bits_errAccum);
			activeWrites_17_valid <= isAwFire_17 | (isDResp_17 ? |activeWrites_17_bits_beatsLeft : activeWrites_17_valid);
			if (isAwFire_17)
				activeWrites_17_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_17)
				activeWrites_17_bits_beatsLeft <= activeWrites_17_bits_beatsLeft - 8'h01;
			activeWrites_17_bits_errAccum <= ~isAwFire_17 & ((isDResp_17 & io_tl_d_bits_error) | activeWrites_17_bits_errAccum);
			activeWrites_18_valid <= isAwFire_18 | (isDResp_18 ? |activeWrites_18_bits_beatsLeft : activeWrites_18_valid);
			if (isAwFire_18)
				activeWrites_18_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_18)
				activeWrites_18_bits_beatsLeft <= activeWrites_18_bits_beatsLeft - 8'h01;
			activeWrites_18_bits_errAccum <= ~isAwFire_18 & ((isDResp_18 & io_tl_d_bits_error) | activeWrites_18_bits_errAccum);
			activeWrites_19_valid <= isAwFire_19 | (isDResp_19 ? |activeWrites_19_bits_beatsLeft : activeWrites_19_valid);
			if (isAwFire_19)
				activeWrites_19_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_19)
				activeWrites_19_bits_beatsLeft <= activeWrites_19_bits_beatsLeft - 8'h01;
			activeWrites_19_bits_errAccum <= ~isAwFire_19 & ((isDResp_19 & io_tl_d_bits_error) | activeWrites_19_bits_errAccum);
			activeWrites_20_valid <= isAwFire_20 | (isDResp_20 ? |activeWrites_20_bits_beatsLeft : activeWrites_20_valid);
			if (isAwFire_20)
				activeWrites_20_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_20)
				activeWrites_20_bits_beatsLeft <= activeWrites_20_bits_beatsLeft - 8'h01;
			activeWrites_20_bits_errAccum <= ~isAwFire_20 & ((isDResp_20 & io_tl_d_bits_error) | activeWrites_20_bits_errAccum);
			activeWrites_21_valid <= isAwFire_21 | (isDResp_21 ? |activeWrites_21_bits_beatsLeft : activeWrites_21_valid);
			if (isAwFire_21)
				activeWrites_21_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_21)
				activeWrites_21_bits_beatsLeft <= activeWrites_21_bits_beatsLeft - 8'h01;
			activeWrites_21_bits_errAccum <= ~isAwFire_21 & ((isDResp_21 & io_tl_d_bits_error) | activeWrites_21_bits_errAccum);
			activeWrites_22_valid <= isAwFire_22 | (isDResp_22 ? |activeWrites_22_bits_beatsLeft : activeWrites_22_valid);
			if (isAwFire_22)
				activeWrites_22_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_22)
				activeWrites_22_bits_beatsLeft <= activeWrites_22_bits_beatsLeft - 8'h01;
			activeWrites_22_bits_errAccum <= ~isAwFire_22 & ((isDResp_22 & io_tl_d_bits_error) | activeWrites_22_bits_errAccum);
			activeWrites_23_valid <= isAwFire_23 | (isDResp_23 ? |activeWrites_23_bits_beatsLeft : activeWrites_23_valid);
			if (isAwFire_23)
				activeWrites_23_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_23)
				activeWrites_23_bits_beatsLeft <= activeWrites_23_bits_beatsLeft - 8'h01;
			activeWrites_23_bits_errAccum <= ~isAwFire_23 & ((isDResp_23 & io_tl_d_bits_error) | activeWrites_23_bits_errAccum);
			activeWrites_24_valid <= isAwFire_24 | (isDResp_24 ? |activeWrites_24_bits_beatsLeft : activeWrites_24_valid);
			if (isAwFire_24)
				activeWrites_24_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_24)
				activeWrites_24_bits_beatsLeft <= activeWrites_24_bits_beatsLeft - 8'h01;
			activeWrites_24_bits_errAccum <= ~isAwFire_24 & ((isDResp_24 & io_tl_d_bits_error) | activeWrites_24_bits_errAccum);
			activeWrites_25_valid <= isAwFire_25 | (isDResp_25 ? |activeWrites_25_bits_beatsLeft : activeWrites_25_valid);
			if (isAwFire_25)
				activeWrites_25_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_25)
				activeWrites_25_bits_beatsLeft <= activeWrites_25_bits_beatsLeft - 8'h01;
			activeWrites_25_bits_errAccum <= ~isAwFire_25 & ((isDResp_25 & io_tl_d_bits_error) | activeWrites_25_bits_errAccum);
			activeWrites_26_valid <= isAwFire_26 | (isDResp_26 ? |activeWrites_26_bits_beatsLeft : activeWrites_26_valid);
			if (isAwFire_26)
				activeWrites_26_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_26)
				activeWrites_26_bits_beatsLeft <= activeWrites_26_bits_beatsLeft - 8'h01;
			activeWrites_26_bits_errAccum <= ~isAwFire_26 & ((isDResp_26 & io_tl_d_bits_error) | activeWrites_26_bits_errAccum);
			activeWrites_27_valid <= isAwFire_27 | (isDResp_27 ? |activeWrites_27_bits_beatsLeft : activeWrites_27_valid);
			if (isAwFire_27)
				activeWrites_27_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_27)
				activeWrites_27_bits_beatsLeft <= activeWrites_27_bits_beatsLeft - 8'h01;
			activeWrites_27_bits_errAccum <= ~isAwFire_27 & ((isDResp_27 & io_tl_d_bits_error) | activeWrites_27_bits_errAccum);
			activeWrites_28_valid <= isAwFire_28 | (isDResp_28 ? |activeWrites_28_bits_beatsLeft : activeWrites_28_valid);
			if (isAwFire_28)
				activeWrites_28_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_28)
				activeWrites_28_bits_beatsLeft <= activeWrites_28_bits_beatsLeft - 8'h01;
			activeWrites_28_bits_errAccum <= ~isAwFire_28 & ((isDResp_28 & io_tl_d_bits_error) | activeWrites_28_bits_errAccum);
			activeWrites_29_valid <= isAwFire_29 | (isDResp_29 ? |activeWrites_29_bits_beatsLeft : activeWrites_29_valid);
			if (isAwFire_29)
				activeWrites_29_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_29)
				activeWrites_29_bits_beatsLeft <= activeWrites_29_bits_beatsLeft - 8'h01;
			activeWrites_29_bits_errAccum <= ~isAwFire_29 & ((isDResp_29 & io_tl_d_bits_error) | activeWrites_29_bits_errAccum);
			activeWrites_30_valid <= isAwFire_30 | (isDResp_30 ? |activeWrites_30_bits_beatsLeft : activeWrites_30_valid);
			if (isAwFire_30)
				activeWrites_30_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_30)
				activeWrites_30_bits_beatsLeft <= activeWrites_30_bits_beatsLeft - 8'h01;
			activeWrites_30_bits_errAccum <= ~isAwFire_30 & ((isDResp_30 & io_tl_d_bits_error) | activeWrites_30_bits_errAccum);
			activeWrites_31_valid <= isAwFire_31 | (isDResp_31 ? |activeWrites_31_bits_beatsLeft : activeWrites_31_valid);
			if (isAwFire_31)
				activeWrites_31_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_31)
				activeWrites_31_bits_beatsLeft <= activeWrites_31_bits_beatsLeft - 8'h01;
			activeWrites_31_bits_errAccum <= ~isAwFire_31 & ((isDResp_31 & io_tl_d_bits_error) | activeWrites_31_bits_errAccum);
			activeWrites_32_valid <= isAwFire_32 | (isDResp_32 ? |activeWrites_32_bits_beatsLeft : activeWrites_32_valid);
			if (isAwFire_32)
				activeWrites_32_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_32)
				activeWrites_32_bits_beatsLeft <= activeWrites_32_bits_beatsLeft - 8'h01;
			activeWrites_32_bits_errAccum <= ~isAwFire_32 & ((isDResp_32 & io_tl_d_bits_error) | activeWrites_32_bits_errAccum);
			activeWrites_33_valid <= isAwFire_33 | (isDResp_33 ? |activeWrites_33_bits_beatsLeft : activeWrites_33_valid);
			if (isAwFire_33)
				activeWrites_33_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_33)
				activeWrites_33_bits_beatsLeft <= activeWrites_33_bits_beatsLeft - 8'h01;
			activeWrites_33_bits_errAccum <= ~isAwFire_33 & ((isDResp_33 & io_tl_d_bits_error) | activeWrites_33_bits_errAccum);
			activeWrites_34_valid <= isAwFire_34 | (isDResp_34 ? |activeWrites_34_bits_beatsLeft : activeWrites_34_valid);
			if (isAwFire_34)
				activeWrites_34_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_34)
				activeWrites_34_bits_beatsLeft <= activeWrites_34_bits_beatsLeft - 8'h01;
			activeWrites_34_bits_errAccum <= ~isAwFire_34 & ((isDResp_34 & io_tl_d_bits_error) | activeWrites_34_bits_errAccum);
			activeWrites_35_valid <= isAwFire_35 | (isDResp_35 ? |activeWrites_35_bits_beatsLeft : activeWrites_35_valid);
			if (isAwFire_35)
				activeWrites_35_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_35)
				activeWrites_35_bits_beatsLeft <= activeWrites_35_bits_beatsLeft - 8'h01;
			activeWrites_35_bits_errAccum <= ~isAwFire_35 & ((isDResp_35 & io_tl_d_bits_error) | activeWrites_35_bits_errAccum);
			activeWrites_36_valid <= isAwFire_36 | (isDResp_36 ? |activeWrites_36_bits_beatsLeft : activeWrites_36_valid);
			if (isAwFire_36)
				activeWrites_36_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_36)
				activeWrites_36_bits_beatsLeft <= activeWrites_36_bits_beatsLeft - 8'h01;
			activeWrites_36_bits_errAccum <= ~isAwFire_36 & ((isDResp_36 & io_tl_d_bits_error) | activeWrites_36_bits_errAccum);
			activeWrites_37_valid <= isAwFire_37 | (isDResp_37 ? |activeWrites_37_bits_beatsLeft : activeWrites_37_valid);
			if (isAwFire_37)
				activeWrites_37_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_37)
				activeWrites_37_bits_beatsLeft <= activeWrites_37_bits_beatsLeft - 8'h01;
			activeWrites_37_bits_errAccum <= ~isAwFire_37 & ((isDResp_37 & io_tl_d_bits_error) | activeWrites_37_bits_errAccum);
			activeWrites_38_valid <= isAwFire_38 | (isDResp_38 ? |activeWrites_38_bits_beatsLeft : activeWrites_38_valid);
			if (isAwFire_38)
				activeWrites_38_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_38)
				activeWrites_38_bits_beatsLeft <= activeWrites_38_bits_beatsLeft - 8'h01;
			activeWrites_38_bits_errAccum <= ~isAwFire_38 & ((isDResp_38 & io_tl_d_bits_error) | activeWrites_38_bits_errAccum);
			activeWrites_39_valid <= isAwFire_39 | (isDResp_39 ? |activeWrites_39_bits_beatsLeft : activeWrites_39_valid);
			if (isAwFire_39)
				activeWrites_39_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_39)
				activeWrites_39_bits_beatsLeft <= activeWrites_39_bits_beatsLeft - 8'h01;
			activeWrites_39_bits_errAccum <= ~isAwFire_39 & ((isDResp_39 & io_tl_d_bits_error) | activeWrites_39_bits_errAccum);
			activeWrites_40_valid <= isAwFire_40 | (isDResp_40 ? |activeWrites_40_bits_beatsLeft : activeWrites_40_valid);
			if (isAwFire_40)
				activeWrites_40_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_40)
				activeWrites_40_bits_beatsLeft <= activeWrites_40_bits_beatsLeft - 8'h01;
			activeWrites_40_bits_errAccum <= ~isAwFire_40 & ((isDResp_40 & io_tl_d_bits_error) | activeWrites_40_bits_errAccum);
			activeWrites_41_valid <= isAwFire_41 | (isDResp_41 ? |activeWrites_41_bits_beatsLeft : activeWrites_41_valid);
			if (isAwFire_41)
				activeWrites_41_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_41)
				activeWrites_41_bits_beatsLeft <= activeWrites_41_bits_beatsLeft - 8'h01;
			activeWrites_41_bits_errAccum <= ~isAwFire_41 & ((isDResp_41 & io_tl_d_bits_error) | activeWrites_41_bits_errAccum);
			activeWrites_42_valid <= isAwFire_42 | (isDResp_42 ? |activeWrites_42_bits_beatsLeft : activeWrites_42_valid);
			if (isAwFire_42)
				activeWrites_42_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_42)
				activeWrites_42_bits_beatsLeft <= activeWrites_42_bits_beatsLeft - 8'h01;
			activeWrites_42_bits_errAccum <= ~isAwFire_42 & ((isDResp_42 & io_tl_d_bits_error) | activeWrites_42_bits_errAccum);
			activeWrites_43_valid <= isAwFire_43 | (isDResp_43 ? |activeWrites_43_bits_beatsLeft : activeWrites_43_valid);
			if (isAwFire_43)
				activeWrites_43_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_43)
				activeWrites_43_bits_beatsLeft <= activeWrites_43_bits_beatsLeft - 8'h01;
			activeWrites_43_bits_errAccum <= ~isAwFire_43 & ((isDResp_43 & io_tl_d_bits_error) | activeWrites_43_bits_errAccum);
			activeWrites_44_valid <= isAwFire_44 | (isDResp_44 ? |activeWrites_44_bits_beatsLeft : activeWrites_44_valid);
			if (isAwFire_44)
				activeWrites_44_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_44)
				activeWrites_44_bits_beatsLeft <= activeWrites_44_bits_beatsLeft - 8'h01;
			activeWrites_44_bits_errAccum <= ~isAwFire_44 & ((isDResp_44 & io_tl_d_bits_error) | activeWrites_44_bits_errAccum);
			activeWrites_45_valid <= isAwFire_45 | (isDResp_45 ? |activeWrites_45_bits_beatsLeft : activeWrites_45_valid);
			if (isAwFire_45)
				activeWrites_45_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_45)
				activeWrites_45_bits_beatsLeft <= activeWrites_45_bits_beatsLeft - 8'h01;
			activeWrites_45_bits_errAccum <= ~isAwFire_45 & ((isDResp_45 & io_tl_d_bits_error) | activeWrites_45_bits_errAccum);
			activeWrites_46_valid <= isAwFire_46 | (isDResp_46 ? |activeWrites_46_bits_beatsLeft : activeWrites_46_valid);
			if (isAwFire_46)
				activeWrites_46_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_46)
				activeWrites_46_bits_beatsLeft <= activeWrites_46_bits_beatsLeft - 8'h01;
			activeWrites_46_bits_errAccum <= ~isAwFire_46 & ((isDResp_46 & io_tl_d_bits_error) | activeWrites_46_bits_errAccum);
			activeWrites_47_valid <= isAwFire_47 | (isDResp_47 ? |activeWrites_47_bits_beatsLeft : activeWrites_47_valid);
			if (isAwFire_47)
				activeWrites_47_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_47)
				activeWrites_47_bits_beatsLeft <= activeWrites_47_bits_beatsLeft - 8'h01;
			activeWrites_47_bits_errAccum <= ~isAwFire_47 & ((isDResp_47 & io_tl_d_bits_error) | activeWrites_47_bits_errAccum);
			activeWrites_48_valid <= isAwFire_48 | (isDResp_48 ? |activeWrites_48_bits_beatsLeft : activeWrites_48_valid);
			if (isAwFire_48)
				activeWrites_48_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_48)
				activeWrites_48_bits_beatsLeft <= activeWrites_48_bits_beatsLeft - 8'h01;
			activeWrites_48_bits_errAccum <= ~isAwFire_48 & ((isDResp_48 & io_tl_d_bits_error) | activeWrites_48_bits_errAccum);
			activeWrites_49_valid <= isAwFire_49 | (isDResp_49 ? |activeWrites_49_bits_beatsLeft : activeWrites_49_valid);
			if (isAwFire_49)
				activeWrites_49_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_49)
				activeWrites_49_bits_beatsLeft <= activeWrites_49_bits_beatsLeft - 8'h01;
			activeWrites_49_bits_errAccum <= ~isAwFire_49 & ((isDResp_49 & io_tl_d_bits_error) | activeWrites_49_bits_errAccum);
			activeWrites_50_valid <= isAwFire_50 | (isDResp_50 ? |activeWrites_50_bits_beatsLeft : activeWrites_50_valid);
			if (isAwFire_50)
				activeWrites_50_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_50)
				activeWrites_50_bits_beatsLeft <= activeWrites_50_bits_beatsLeft - 8'h01;
			activeWrites_50_bits_errAccum <= ~isAwFire_50 & ((isDResp_50 & io_tl_d_bits_error) | activeWrites_50_bits_errAccum);
			activeWrites_51_valid <= isAwFire_51 | (isDResp_51 ? |activeWrites_51_bits_beatsLeft : activeWrites_51_valid);
			if (isAwFire_51)
				activeWrites_51_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_51)
				activeWrites_51_bits_beatsLeft <= activeWrites_51_bits_beatsLeft - 8'h01;
			activeWrites_51_bits_errAccum <= ~isAwFire_51 & ((isDResp_51 & io_tl_d_bits_error) | activeWrites_51_bits_errAccum);
			activeWrites_52_valid <= isAwFire_52 | (isDResp_52 ? |activeWrites_52_bits_beatsLeft : activeWrites_52_valid);
			if (isAwFire_52)
				activeWrites_52_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_52)
				activeWrites_52_bits_beatsLeft <= activeWrites_52_bits_beatsLeft - 8'h01;
			activeWrites_52_bits_errAccum <= ~isAwFire_52 & ((isDResp_52 & io_tl_d_bits_error) | activeWrites_52_bits_errAccum);
			activeWrites_53_valid <= isAwFire_53 | (isDResp_53 ? |activeWrites_53_bits_beatsLeft : activeWrites_53_valid);
			if (isAwFire_53)
				activeWrites_53_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_53)
				activeWrites_53_bits_beatsLeft <= activeWrites_53_bits_beatsLeft - 8'h01;
			activeWrites_53_bits_errAccum <= ~isAwFire_53 & ((isDResp_53 & io_tl_d_bits_error) | activeWrites_53_bits_errAccum);
			activeWrites_54_valid <= isAwFire_54 | (isDResp_54 ? |activeWrites_54_bits_beatsLeft : activeWrites_54_valid);
			if (isAwFire_54)
				activeWrites_54_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_54)
				activeWrites_54_bits_beatsLeft <= activeWrites_54_bits_beatsLeft - 8'h01;
			activeWrites_54_bits_errAccum <= ~isAwFire_54 & ((isDResp_54 & io_tl_d_bits_error) | activeWrites_54_bits_errAccum);
			activeWrites_55_valid <= isAwFire_55 | (isDResp_55 ? |activeWrites_55_bits_beatsLeft : activeWrites_55_valid);
			if (isAwFire_55)
				activeWrites_55_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_55)
				activeWrites_55_bits_beatsLeft <= activeWrites_55_bits_beatsLeft - 8'h01;
			activeWrites_55_bits_errAccum <= ~isAwFire_55 & ((isDResp_55 & io_tl_d_bits_error) | activeWrites_55_bits_errAccum);
			activeWrites_56_valid <= isAwFire_56 | (isDResp_56 ? |activeWrites_56_bits_beatsLeft : activeWrites_56_valid);
			if (isAwFire_56)
				activeWrites_56_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_56)
				activeWrites_56_bits_beatsLeft <= activeWrites_56_bits_beatsLeft - 8'h01;
			activeWrites_56_bits_errAccum <= ~isAwFire_56 & ((isDResp_56 & io_tl_d_bits_error) | activeWrites_56_bits_errAccum);
			activeWrites_57_valid <= isAwFire_57 | (isDResp_57 ? |activeWrites_57_bits_beatsLeft : activeWrites_57_valid);
			if (isAwFire_57)
				activeWrites_57_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_57)
				activeWrites_57_bits_beatsLeft <= activeWrites_57_bits_beatsLeft - 8'h01;
			activeWrites_57_bits_errAccum <= ~isAwFire_57 & ((isDResp_57 & io_tl_d_bits_error) | activeWrites_57_bits_errAccum);
			activeWrites_58_valid <= isAwFire_58 | (isDResp_58 ? |activeWrites_58_bits_beatsLeft : activeWrites_58_valid);
			if (isAwFire_58)
				activeWrites_58_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_58)
				activeWrites_58_bits_beatsLeft <= activeWrites_58_bits_beatsLeft - 8'h01;
			activeWrites_58_bits_errAccum <= ~isAwFire_58 & ((isDResp_58 & io_tl_d_bits_error) | activeWrites_58_bits_errAccum);
			activeWrites_59_valid <= isAwFire_59 | (isDResp_59 ? |activeWrites_59_bits_beatsLeft : activeWrites_59_valid);
			if (isAwFire_59)
				activeWrites_59_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_59)
				activeWrites_59_bits_beatsLeft <= activeWrites_59_bits_beatsLeft - 8'h01;
			activeWrites_59_bits_errAccum <= ~isAwFire_59 & ((isDResp_59 & io_tl_d_bits_error) | activeWrites_59_bits_errAccum);
			activeWrites_60_valid <= isAwFire_60 | (isDResp_60 ? |activeWrites_60_bits_beatsLeft : activeWrites_60_valid);
			if (isAwFire_60)
				activeWrites_60_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_60)
				activeWrites_60_bits_beatsLeft <= activeWrites_60_bits_beatsLeft - 8'h01;
			activeWrites_60_bits_errAccum <= ~isAwFire_60 & ((isDResp_60 & io_tl_d_bits_error) | activeWrites_60_bits_errAccum);
			activeWrites_61_valid <= isAwFire_61 | (isDResp_61 ? |activeWrites_61_bits_beatsLeft : activeWrites_61_valid);
			if (isAwFire_61)
				activeWrites_61_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_61)
				activeWrites_61_bits_beatsLeft <= activeWrites_61_bits_beatsLeft - 8'h01;
			activeWrites_61_bits_errAccum <= ~isAwFire_61 & ((isDResp_61 & io_tl_d_bits_error) | activeWrites_61_bits_errAccum);
			activeWrites_62_valid <= isAwFire_62 | (isDResp_62 ? |activeWrites_62_bits_beatsLeft : activeWrites_62_valid);
			if (isAwFire_62)
				activeWrites_62_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_62)
				activeWrites_62_bits_beatsLeft <= activeWrites_62_bits_beatsLeft - 8'h01;
			activeWrites_62_bits_errAccum <= ~isAwFire_62 & ((isDResp_62 & io_tl_d_bits_error) | activeWrites_62_bits_errAccum);
			activeWrites_63_valid <= isAwFire_63 | (isDResp_63 ? |activeWrites_63_bits_beatsLeft : activeWrites_63_valid);
			if (isAwFire_63)
				activeWrites_63_bits_beatsLeft <= io_axiWrite_addr_bits_len;
			else if (isDResp_63)
				activeWrites_63_bits_beatsLeft <= activeWrites_63_bits_beatsLeft - 8'h01;
			activeWrites_63_bits_errAccum <= ~isAwFire_63 & ((isDResp_63 & io_tl_d_bits_error) | activeWrites_63_bits_errAccum);
		end
	AxiAddressGenerator addrGen(
		.clock(clock),
		.reset(reset),
		.io_in_ready(_addrGen_io_in_ready),
		.io_in_valid(io_axiWrite_addr_valid & ~_GEN[io_axiWrite_addr_bits_id]),
		.io_in_bits_addr(io_axiWrite_addr_bits_addr),
		.io_in_bits_prot(io_axiWrite_addr_bits_prot),
		.io_in_bits_id(io_axiWrite_addr_bits_id),
		.io_in_bits_len(io_axiWrite_addr_bits_len),
		.io_in_bits_size(io_axiWrite_addr_bits_size),
		.io_in_bits_burst(io_axiWrite_addr_bits_burst),
		.io_in_bits_lock(io_axiWrite_addr_bits_lock),
		.io_in_bits_cache(io_axiWrite_addr_bits_cache),
		.io_in_bits_qos(io_axiWrite_addr_bits_qos),
		.io_in_bits_region(io_axiWrite_addr_bits_region),
		.io_out_ready(io_tl_a_ready & io_axiWrite_data_valid),
		.io_out_valid(_addrGen_io_out_valid),
		.io_out_bits_addr(io_tl_a_bits_address),
		.io_out_bits_id(io_tl_a_bits_source),
		.io_out_bits_size(_addrGen_io_out_bits_size)
	);
	assign io_axiWrite_addr_ready = io_axiWrite_addr_ready_0;
	assign io_axiWrite_data_ready = io_tl_a_ready & _addrGen_io_out_valid;
	assign io_axiWrite_resp_valid = io_tl_d_valid & wDLast;
	assign io_axiWrite_resp_bits_id = io_tl_d_bits_source;
	assign io_axiWrite_resp_bits_resp = {io_tl_d_bits_error | _GEN_1[io_tl_d_bits_source], 1'h0};
	assign io_tl_a_valid = _addrGen_io_out_valid & io_axiWrite_data_valid;
	assign io_tl_a_bits_opcode = {2'h0, io_axiWrite_data_bits_strb != 16'hffff};
	assign io_tl_a_bits_size = {1'h0, _addrGen_io_out_bits_size};
	assign io_tl_a_bits_mask = io_axiWrite_data_bits_strb;
	assign io_tl_a_bits_data = io_axiWrite_data_bits_data;
	assign io_tl_d_ready = io_tl_d_ready_0;
endmodule
