// 原始实现  hdl/verilog/rvv/design/Zvt/fp_absaddsub.sv
// 直接子实例  fp_lza ×1
// CoralNPU M4 | fp_absaddsub | SV → Verilog
module fp_absaddsub (
	a_i,
	b_i,
	do_subtract_i,
	sum_o,
	sum_negative_o,
	lza_scnt_o
);
	parameter [31:0] IN_WIDTH = 32'd24;
	parameter [31:0] VALID_HIGH_BITS = IN_WIDTH;
	parameter [0:0] PARALLEL_ADDSUB = 1'b1;
	parameter [0:0] ENABLE_LZA = 1'b0;
	input wire [IN_WIDTH - 1:0] a_i;  // 输入 a
	input wire [IN_WIDTH - 1:0] b_i;  // 输入 b
	input wire do_subtract_i;  // 输入 do
	output wire [IN_WIDTH:0] sum_o;  // 输出 sum
	output wire sum_negative_o;  // 输出 sum
	output wire [$clog2(IN_WIDTH + 1) - 1:0] lza_scnt_o;  // 输出 lza scnt
	localparam [31:0] LOW_BITS = IN_WIDTH - VALID_HIGH_BITS;
	generate
		if (LOW_BITS == 0) begin : g_no_split
			wire [IN_WIDTH - 1:0] b_s = (do_subtract_i ? ~b_i : b_i);
			wire carry_in = do_subtract_i;
			wire [IN_WIDTH:0] raw_sum = ({1'b0, a_i} + {do_subtract_i, b_s}) + carry_in;
			assign sum_negative_o = do_subtract_i && raw_sum[IN_WIDTH];
			if (PARALLEL_ADDSUB) begin : genblk1
				assign sum_o = (sum_negative_o ? {1'b0, b_i - a_i} : raw_sum);
			end
			else begin : genblk1
				assign sum_o = (sum_negative_o ? -raw_sum : raw_sum);
			end
		end
		else begin : g_split
			wire [VALID_HIGH_BITS - 1:0] a_high = a_i[IN_WIDTH - 1-:VALID_HIGH_BITS];
			wire [VALID_HIGH_BITS - 1:0] b_high = b_i[IN_WIDTH - 1-:VALID_HIGH_BITS];
			wire [LOW_BITS - 1:0] a_low = a_i[LOW_BITS - 1:0];
			wire [LOW_BITS - 1:0] b_low = b_i[LOW_BITS - 1:0];
			wire [LOW_BITS - 1:0] nonzero_low = a_low | b_low;
			wire nonzero_low_is_zero = ~|nonzero_low;
			wire [LOW_BITS - 1:0] low_result = (do_subtract_i ? ~nonzero_low + 1'b1 : nonzero_low);
			wire carry_in_ab = do_subtract_i & ~|b_low;
			wire [VALID_HIGH_BITS - 1:0] b_high_s = (do_subtract_i ? ~b_high : b_high);
			wire [VALID_HIGH_BITS:0] ab_high = ({1'b0, a_high} + {do_subtract_i, b_high_s}) + carry_in_ab;
			assign sum_negative_o = do_subtract_i && ab_high[VALID_HIGH_BITS];
			if (PARALLEL_ADDSUB) begin : g_par
				wire carry_in_ba = do_subtract_i & ~|a_low;
				wire [VALID_HIGH_BITS - 1:0] a_high_s = (do_subtract_i ? ~a_high : a_high);
				wire [VALID_HIGH_BITS:0] ba_high = ({1'b0, b_high} + a_high_s) + carry_in_ba;
				wire [VALID_HIGH_BITS - 1:0] sub_high = (sum_negative_o ? ba_high[VALID_HIGH_BITS - 1:0] : ab_high[VALID_HIGH_BITS - 1:0]);
				assign sum_o = {(do_subtract_i ? {1'b0, sub_high} : ab_high), low_result};
			end
			else begin : g_neg
				wire [VALID_HIGH_BITS - 1:0] ba_high_bits = ~ab_high[VALID_HIGH_BITS - 1:0] + nonzero_low_is_zero;
				wire [VALID_HIGH_BITS - 1:0] sub_high = (sum_negative_o ? ba_high_bits : ab_high[VALID_HIGH_BITS - 1:0]);
				assign sum_o = {(do_subtract_i ? {1'b0, sub_high} : ab_high), low_result};
			end
		end
		if (ENABLE_LZA) begin : g_lza
			fp_lza #(.WIDTH(IN_WIDTH + 1)) u_lza(
				.a_i({1'b0, a_i}),
				.b_i({do_subtract_i, (do_subtract_i ? ~b_i : b_i)}),
				.cin_i(do_subtract_i),
				.sub_i(do_subtract_i),
				.scnt_o(lza_scnt_o)
			);
		end
		else begin : g_no_lza
			assign lza_scnt_o = 1'sb0;
		end
	endgenerate
endmodule
