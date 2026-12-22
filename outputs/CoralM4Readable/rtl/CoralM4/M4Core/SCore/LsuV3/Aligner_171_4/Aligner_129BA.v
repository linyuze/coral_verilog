// 原始实现  hdl/verilog/rvv/design/Aligner.sv
// CoralNPU M4 | Aligner_129BA | SV → Verilog
module Aligner_129BA (
	valid_in_i,
	data_in_i,
	valid_out_o,
	data_out_o
);
	reg _sv2v_0;
	parameter N = 8;
	input wire [N - 1:0] valid_in_i;  // 输入 有效 in
	input wire [(N * 171) - 1:0] data_in_i;  // 输入 数据 in
	output reg [N - 1:0] valid_out_o;  // 输出 有效 out
	output reg [(N * 171) - 1:0] data_out_o;  // 输出 数据 out
	localparam COUNTBITS = $clog2(N);
	reg [COUNTBITS - 1:0] valid_count [N - 1:0];
	always @(*) begin
		if (_sv2v_0)
			;
		valid_count[0] = 0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < (N - 1); i = i + 1)
				valid_count[i + 1] = valid_count[i] + valid_in_i[i];
		end
	end
	reg [(N * N) - 1:0] output_valid_map;
	reg [COUNTBITS - 1:0] valid_idx [N - 1:0];
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_2
			reg signed [31:0] o;
			for (o = 0; o < N; o = o + 1)
				begin
					valid_idx[o] = 0;
					begin : sv2v_autoblock_3
						reg signed [31:0] i;
						for (i = 0; i < N; i = i + 1)
							begin
								output_valid_map[(o * N) + i] = (valid_count[i] == o) && valid_in_i[i];
								valid_idx[o] = valid_idx[o] | (output_valid_map[(o * N) + i] ? i : 0);
							end
					end
					valid_out_o[o] = |output_valid_map[o * N+:N];
					data_out_o[o * 171+:171] = data_in_i[valid_idx[o] * 171+:171];
				end
		end
	end
	initial _sv2v_0 = 0;
endmodule
