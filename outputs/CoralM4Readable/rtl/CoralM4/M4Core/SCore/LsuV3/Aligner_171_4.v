// 原始实现  hdl/verilog/rvv/design/Aligner.sv
// 直接子实例  Aligner_129BA ×1
// CoralNPU M4 | Aligner_171_4 | SV → Verilog
module Aligner_171_4 (
	in_0_valid_i,
	in_1_valid_i,
	in_2_valid_i,
	in_3_valid_i,
	in_0_bits_i,
	in_1_bits_i,
	in_2_bits_i,
	in_3_bits_i,
	out_0_valid_o,
	out_1_valid_o,
	out_2_valid_o,
	out_3_valid_o,
	out_0_bits_o,
	out_1_bits_o,
	out_2_bits_o,
	out_3_bits_o
);
	input wire in_0_valid_i;  // 输入 in 有效
	input wire in_1_valid_i;  // 输入 in 有效
	input wire in_2_valid_i;  // 输入 in 有效
	input wire in_3_valid_i;  // 输入 in 有效
	input wire [170:0] in_0_bits_i;  // 输入 in 位域
	input wire [170:0] in_1_bits_i;  // 输入 in 位域
	input wire [170:0] in_2_bits_i;  // 输入 in 位域
	input wire [170:0] in_3_bits_i;  // 输入 in 位域
	output wire out_0_valid_o;  // 输出 out 有效
	output wire out_1_valid_o;  // 输出 out 有效
	output wire out_2_valid_o;  // 输出 out 有效
	output wire out_3_valid_o;  // 输出 out 有效
	output wire [170:0] out_0_bits_o;  // 输出 out 位域
	output wire [170:0] out_1_bits_o;  // 输出 out 位域
	output wire [170:0] out_2_bits_o;  // 输出 out 位域
	output wire [170:0] out_3_bits_o;  // 输出 out 位域
	wire [3:0] valid_in;
	assign valid_in[0] = in_0_valid_i;
	assign valid_in[1] = in_1_valid_i;
	assign valid_in[2] = in_2_valid_i;
	assign valid_in[3] = in_3_valid_i;
	wire [683:0] data_in;
	assign data_in[0+:171] = in_0_bits_i;
	assign data_in[171+:171] = in_1_bits_i;
	assign data_in[342+:171] = in_2_bits_i;
	assign data_in[513+:171] = in_3_bits_i;
	wire [3:0] valid_out;
	assign out_0_valid_o = valid_out[0];
	assign out_1_valid_o = valid_out[1];
	assign out_2_valid_o = valid_out[2];
	assign out_3_valid_o = valid_out[3];
	wire [683:0] data_out;
	assign out_0_bits_o = data_out[0+:171];
	assign out_1_bits_o = data_out[171+:171];
	assign out_2_bits_o = data_out[342+:171];
	assign out_3_bits_o = data_out[513+:171];
	Aligner_129BA #(.N(4)) aligner(
		.valid_in_i(valid_in),
		.data_in_i(data_in),
		.valid_out_o(valid_out),
		.data_out_o(data_out)
	);
endmodule
