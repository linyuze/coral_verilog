// 原始实现  hdl/verilog/rvv/design/Aligner.sv
// CoralNPU M4 | Aligner_A2951 | SV → Verilog
module Aligner_A2951 (
	valid_in,
	data_in,
	valid_out,
	data_out
);
	reg _sv2v_0;
	parameter N = 8;
	input wire [N - 1:0] valid_in;
	input wire [(N * 148) - 1:0] data_in;
	output reg [N - 1:0] valid_out;
	output reg [(N * 148) - 1:0] data_out;
	localparam COUNTBITS = $clog2(N);
	reg [COUNTBITS - 1:0] valid_count [N - 1:0];
	always @(*) begin
		if (_sv2v_0)
			;
		valid_count[0] = 0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < (N - 1); i = i + 1)
				valid_count[i + 1] = valid_count[i] + valid_in[i];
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
								output_valid_map[(o * N) + i] = (valid_count[i] == o) && valid_in[i];
								valid_idx[o] = valid_idx[o] | (output_valid_map[(o * N) + i] ? i : 0);
							end
					end
					valid_out[o] = |output_valid_map[o * N+:N];
					data_out[o * 148+:148] = data_in[valid_idx[o] * 148+:148];
				end
		end
	end
	initial _sv2v_0 = 0;
endmodule
