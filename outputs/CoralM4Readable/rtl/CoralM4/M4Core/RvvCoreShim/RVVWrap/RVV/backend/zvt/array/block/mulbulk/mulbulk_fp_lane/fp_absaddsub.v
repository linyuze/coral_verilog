// 原始实现  hdl/verilog/rvv/design/Zvt/fp_absaddsub.sv
// 直接子实例  fp_lza ×1
// CoralNPU M4 | fp_absaddsub | SV → Verilog
module fp_absaddsub (
	a,
	b,
	do_subtract,
	sum,
	sum_negative,
	lza_scnt
);
	parameter [31:0] IN_WIDTH = 32'd24;
	parameter [31:0] VALID_HIGH_BITS = IN_WIDTH;
	parameter [0:0] PARALLEL_ADDSUB = 1'b1;
	parameter [0:0] ENABLE_LZA = 1'b0;
	input wire [IN_WIDTH - 1:0] a;
	input wire [IN_WIDTH - 1:0] b;
	input wire do_subtract;
	output wire [IN_WIDTH:0] sum;
	output wire sum_negative;
	output wire [$clog2(IN_WIDTH + 1) - 1:0] lza_scnt;
	localparam [31:0] LOW_BITS = IN_WIDTH - VALID_HIGH_BITS;
	generate
		if (LOW_BITS == 0) begin : g_no_split
			wire [IN_WIDTH - 1:0] b_s = (do_subtract ? ~b : b);
			wire carry_in = do_subtract;
			wire [IN_WIDTH:0] raw_sum = ({1'b0, a} + {do_subtract, b_s}) + carry_in;
			assign sum_negative = do_subtract && raw_sum[IN_WIDTH];
			if (PARALLEL_ADDSUB) begin : genblk1
				assign sum = (sum_negative ? {1'b0, b - a} : raw_sum);
			end
			else begin : genblk1
				assign sum = (sum_negative ? -raw_sum : raw_sum);
			end
		end
		else begin : g_split
			wire [VALID_HIGH_BITS - 1:0] a_high = a[IN_WIDTH - 1-:VALID_HIGH_BITS];
			wire [VALID_HIGH_BITS - 1:0] b_high = b[IN_WIDTH - 1-:VALID_HIGH_BITS];
			wire [LOW_BITS - 1:0] a_low = a[LOW_BITS - 1:0];
			wire [LOW_BITS - 1:0] b_low = b[LOW_BITS - 1:0];
			wire [LOW_BITS - 1:0] nonzero_low = a_low | b_low;
			wire nonzero_low_is_zero = ~|nonzero_low;
			wire [LOW_BITS - 1:0] low_result = (do_subtract ? ~nonzero_low + 1'b1 : nonzero_low);
			wire carry_in_ab = do_subtract & ~|b_low;
			wire [VALID_HIGH_BITS - 1:0] b_high_s = (do_subtract ? ~b_high : b_high);
			wire [VALID_HIGH_BITS:0] ab_high = ({1'b0, a_high} + {do_subtract, b_high_s}) + carry_in_ab;
			assign sum_negative = do_subtract && ab_high[VALID_HIGH_BITS];
			if (PARALLEL_ADDSUB) begin : g_par
				wire carry_in_ba = do_subtract & ~|a_low;
				wire [VALID_HIGH_BITS - 1:0] a_high_s = (do_subtract ? ~a_high : a_high);
				wire [VALID_HIGH_BITS:0] ba_high = ({1'b0, b_high} + a_high_s) + carry_in_ba;
				wire [VALID_HIGH_BITS - 1:0] sub_high = (sum_negative ? ba_high[VALID_HIGH_BITS - 1:0] : ab_high[VALID_HIGH_BITS - 1:0]);
				assign sum = {(do_subtract ? {1'b0, sub_high} : ab_high), low_result};
			end
			else begin : g_neg
				wire [VALID_HIGH_BITS - 1:0] ba_high_bits = ~ab_high[VALID_HIGH_BITS - 1:0] + nonzero_low_is_zero;
				wire [VALID_HIGH_BITS - 1:0] sub_high = (sum_negative ? ba_high_bits : ab_high[VALID_HIGH_BITS - 1:0]);
				assign sum = {(do_subtract ? {1'b0, sub_high} : ab_high), low_result};
			end
		end
		if (ENABLE_LZA) begin : g_lza
			fp_lza #(.WIDTH(IN_WIDTH + 1)) u_lza(
				.a({1'b0, a}),
				.b({do_subtract, (do_subtract ? ~b : b)}),
				.cin(do_subtract),
				.sub(do_subtract),
				.scnt(lza_scnt)
			);
		end
		else begin : g_no_lza
			assign lza_scnt = 1'sb0;
		end
	endgenerate
endmodule
