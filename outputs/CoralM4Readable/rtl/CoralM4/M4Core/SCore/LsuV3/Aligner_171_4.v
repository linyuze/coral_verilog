// 原始实现  hdl/verilog/rvv/design/Aligner.sv
// 直接子实例  Aligner_129BA ×1
// CoralNPU M4 | Aligner_171_4 | SV → Verilog
module Aligner_171_4 (
	in_0_valid,
	in_1_valid,
	in_2_valid,
	in_3_valid,
	in_0_bits,
	in_1_bits,
	in_2_bits,
	in_3_bits,
	out_0_valid,
	out_1_valid,
	out_2_valid,
	out_3_valid,
	out_0_bits,
	out_1_bits,
	out_2_bits,
	out_3_bits
);
	input wire in_0_valid;
	input wire in_1_valid;
	input wire in_2_valid;
	input wire in_3_valid;
	input wire [170:0] in_0_bits;
	input wire [170:0] in_1_bits;
	input wire [170:0] in_2_bits;
	input wire [170:0] in_3_bits;
	output wire out_0_valid;
	output wire out_1_valid;
	output wire out_2_valid;
	output wire out_3_valid;
	output wire [170:0] out_0_bits;
	output wire [170:0] out_1_bits;
	output wire [170:0] out_2_bits;
	output wire [170:0] out_3_bits;
	wire [3:0] valid_in;
	assign valid_in[0] = in_0_valid;
	assign valid_in[1] = in_1_valid;
	assign valid_in[2] = in_2_valid;
	assign valid_in[3] = in_3_valid;
	wire [683:0] data_in;
	assign data_in[0+:171] = in_0_bits;
	assign data_in[171+:171] = in_1_bits;
	assign data_in[342+:171] = in_2_bits;
	assign data_in[513+:171] = in_3_bits;
	wire [3:0] valid_out;
	assign out_0_valid = valid_out[0];
	assign out_1_valid = valid_out[1];
	assign out_2_valid = valid_out[2];
	assign out_3_valid = valid_out[3];
	wire [683:0] data_out;
	assign out_0_bits = data_out[0+:171];
	assign out_1_bits = data_out[171+:171];
	assign out_2_bits = data_out[342+:171];
	assign out_3_bits = data_out[513+:171];
	Aligner_129BA #(.N(4)) aligner(
		.valid_in(valid_in),
		.data_in(data_in),
		.valid_out(valid_out),
		.data_out(data_out)
	);
endmodule
