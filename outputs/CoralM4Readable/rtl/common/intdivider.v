// 原始实现  hdl/verilog/rvv/common/intdivider.sv
// 直接子实例  cdffr_619B1_5049D ×4   edff_F5176_829FA ×1   cdffr ×2   edff_E977D ×1   clz ×1
// CoralNPU M4 | intdivider | SV → Verilog
module intdivider (
	clk,
	rst_n,
	div_valid,
	div_ready,
	opcode,
	src2_dividend,
	src1_divisor,
	result_quotient,
	result_remainder,
	result_valid,
	result_ready,
	trap_flush_rvv
);
	reg _sv2v_0;
	parameter [7:0] DIV_WIDTH = 8'd32;
	localparam DIV_SIGN = 0;
	localparam DIV_ZERO = 1;
	input wire clk;
	input wire rst_n;
	input wire opcode;
	input wire div_valid;
	output wire div_ready;
	input wire [DIV_WIDTH - 1:0] src2_dividend;
	input wire [DIV_WIDTH - 1:0] src1_divisor;
	output reg [DIV_WIDTH - 1:0] result_quotient;
	output reg [DIV_WIDTH - 1:0] result_remainder;
	output reg result_valid;
	input wire result_ready;
	input wire trap_flush_rvv;
	wire [1:0] state;
	reg [1:0] next_state;
	reg [$clog2(DIV_WIDTH):0] cnt_clzb;
	wire [$clog2(DIV_WIDTH):0] clzb;
	wire [$clog2(DIV_WIDTH):0] count_shift;
	reg [DIV_WIDTH - 1:0] quotient_r1;
	reg [DIV_WIDTH - 1:0] quotient_r2;
	reg [DIV_WIDTH - 1:0] quotient_r3;
	reg [DIV_WIDTH - 1:0] remainder_r1;
	reg [DIV_WIDTH - 1:0] remainder_r2;
	reg [DIV_WIDTH - 1:0] remainder_r3;
	reg [$clog2(DIV_WIDTH):0] count_r1;
	reg [$clog2(DIV_WIDTH):0] count_r2;
	reg [$clog2(DIV_WIDTH):0] count_r3;
	reg dividend_en;
	reg [DIV_WIDTH - 1:0] dividend_d;
	wire [DIV_WIDTH - 1:0] dividend_q;
	reg divisor_en;
	reg [DIV_WIDTH - 1:0] divisor_d;
	wire [DIV_WIDTH - 1:0] divisor_q;
	reg quotient_en;
	reg [DIV_WIDTH - 1:0] quotient_d;
	wire [DIV_WIDTH - 1:0] quotient_q;
	reg remainder_en;
	reg [DIV_WIDTH - 1:0] remainder_d;
	wire [DIV_WIDTH - 1:0] remainder_q;
	reg count_en;
	reg [$clog2(DIV_WIDTH):0] count_d;
	wire [$clog2(DIV_WIDTH):0] count_q;
	reg q_sgn_en;
	reg q_sgn_d;
	wire q_sgn_q;
	reg r_sgn_en;
	reg r_sgn_d;
	wire r_sgn_q;
	reg res_reuse_valid_p0;
	cdffr_619B1_5049D #(.T_DIV_WIDTH(DIV_WIDTH)) dividend(
		.clk(clk),
		.rst_n(rst_n),
		.e(dividend_en),
		.c(trap_flush_rvv),
		.d(dividend_d),
		.q(dividend_q)
	);
	cdffr_619B1_5049D #(.T_DIV_WIDTH(DIV_WIDTH)) divisor(
		.clk(clk),
		.rst_n(rst_n),
		.e(divisor_en),
		.c(trap_flush_rvv),
		.d(divisor_d),
		.q(divisor_q)
	);
	cdffr_619B1_5049D #(.T_DIV_WIDTH(DIV_WIDTH)) quotient(
		.clk(clk),
		.rst_n(rst_n),
		.e(quotient_en),
		.c(trap_flush_rvv),
		.d(quotient_d),
		.q(quotient_q)
	);
	cdffr_619B1_5049D #(.T_DIV_WIDTH(DIV_WIDTH)) remainder(
		.clk(clk),
		.rst_n(rst_n),
		.e(remainder_en),
		.c(trap_flush_rvv),
		.d(remainder_d),
		.q(remainder_q)
	);
	localparam integer count_sv2v_pfunc_D5DD6 = $clog2(DIV_WIDTH);
	edff_F5176_829FA #(.T_count_sv2v_pfunc_D5DD6(count_sv2v_pfunc_D5DD6)) count(
		.clk(clk),
		.rst_n(rst_n),
		.e(count_en),
		.d(count_d),
		.q(count_q)
	);
	cdffr q_sgn(
		.clk(clk),
		.rst_n(rst_n),
		.e(q_sgn_en),
		.c(trap_flush_rvv),
		.d(q_sgn_d),
		.q(q_sgn_q)
	);
	cdffr r_sgn(
		.clk(clk),
		.rst_n(rst_n),
		.e(r_sgn_en),
		.c(trap_flush_rvv),
		.d(r_sgn_d),
		.q(r_sgn_q)
	);
	edff_E977D #(.INIT(2'd0)) fsm_state(
		.clk(clk),
		.rst_n(rst_n),
		.e(next_state != state),
		.d(next_state),
		.q(state)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		next_state = state;
		case (state)
			2'd0:
				if (div_valid & !trap_flush_rvv) begin
					if ((count_en == 'b1) & (count_d == 'b1))
						next_state = 2'd2;
					else
						next_state = 2'd1;
				end
				else
					next_state = 2'd0;
			2'd1:
				if (div_valid & !trap_flush_rvv) begin
					if ((count_en == 'b1) & (count_d == 'b1))
						next_state = 2'd2;
					else
						next_state = 2'd1;
				end
				else
					next_state = 2'd0;
			2'd2:
				if ((div_valid & !result_ready) & !trap_flush_rvv)
					next_state = 2'd2;
				else
					next_state = 2'd0;
		endcase
	end
	clz #(.WIDTH(DIV_WIDTH)) u_clz(
		.src(dividend_d),
		.mode(1'b0),
		.cnt(clzb)
	);
	function automatic [(($clog2(DIV_WIDTH) + 0) >= 0 ? $clog2(DIV_WIDTH) + 1 : 1 - ($clog2(DIV_WIDTH) + 0)) - 1:0] sv2v_cast_E5E82;
		input reg [(($clog2(DIV_WIDTH) + 0) >= 0 ? $clog2(DIV_WIDTH) + 1 : 1 - ($clog2(DIV_WIDTH) + 0)) - 1:0] inp;
		sv2v_cast_E5E82 = inp;
	endfunction
	assign count_shift = sv2v_cast_E5E82(DIV_WIDTH + 1) - clzb;
	assign div_ready = state == 2'd0;
	task f_div_step;
		input reg [DIV_WIDTH - 1:0] remainder_in;
		input reg [DIV_WIDTH - 1:0] quotient_in;
		input reg [DIV_WIDTH - 1:0] divisor_in;
		output reg [DIV_WIDTH - 1:0] remainder_out;
		output reg [DIV_WIDTH - 1:0] quotient_out;
		reg [DIV_WIDTH - 1:0] remainder_tmp;
		reg [DIV_WIDTH:0] diff;
		begin
			remainder_tmp = {remainder_in[DIV_WIDTH - 2:0], quotient_in[DIV_WIDTH - 1]};
			diff = {1'b0, remainder_tmp} - {1'b0, divisor_in};
			if (diff[DIV_WIDTH]) begin
				remainder_out = remainder_tmp;
				quotient_out = {quotient_in[DIV_WIDTH - 2:0], 1'b0};
			end
			else begin
				remainder_out = diff[DIV_WIDTH - 1:0];
				quotient_out = {quotient_in[DIV_WIDTH - 2:0], 1'b1};
			end
		end
	endtask
	always @(*) begin
		if (_sv2v_0)
			;
		dividend_en = 'b0;
		dividend_d = 'b0;
		divisor_en = 'b0;
		divisor_d = 'b0;
		quotient_en = 'b0;
		quotient_d = 'b0;
		remainder_en = 'b0;
		remainder_d = 'b0;
		count_en = 'b0;
		count_d = 'b0;
		q_sgn_en = 'b0;
		q_sgn_d = 'b0;
		r_sgn_en = 'b0;
		r_sgn_d = 'b0;
		cnt_clzb = 'b0;
		quotient_r1 = 'b0;
		quotient_r2 = 'b0;
		quotient_r3 = 'b0;
		remainder_r1 = 'b0;
		remainder_r2 = 'b0;
		remainder_r3 = 'b0;
		count_r1 = 'b0;
		count_r2 = 'b0;
		count_r3 = 'b0;
		result_quotient = 'b0;
		result_remainder = 'b0;
		result_valid = 'b0;
		res_reuse_valid_p0 = 'b0;
		case (state)
			2'd0:
				if (div_valid) begin
					if (src1_divisor == 'b0) begin
						dividend_en = 'b1;
						dividend_d = 'b0;
						divisor_en = 'b1;
						divisor_d = 'b0;
						quotient_en = 'b1;
						quotient_d = 1'sb1;
						remainder_en = 'b1;
						remainder_d = src2_dividend;
						q_sgn_en = 'b1;
						q_sgn_d = 'b0;
						r_sgn_en = 'b1;
						r_sgn_d = 'b0;
						count_en = 'b1;
						count_d = 'b1;
					end
					else if (((opcode == DIV_SIGN) & (src2_dividend == {1'b1, {DIV_WIDTH - 1 {1'b0}}})) & (src1_divisor == {DIV_WIDTH {1'sb1}})) begin
						dividend_en = 'b1;
						dividend_d = 'b0;
						divisor_en = 'b1;
						divisor_d = 'b0;
						quotient_en = 'b1;
						quotient_d = {1'b1, {DIV_WIDTH - 1 {1'b0}}};
						remainder_en = 'b1;
						remainder_d = 'b0;
						q_sgn_en = 'b1;
						q_sgn_d = 'b0;
						r_sgn_en = 'b1;
						r_sgn_d = 'b0;
						count_en = 'b1;
						count_d = 'b1;
					end
					else begin
						if (opcode == DIV_SIGN) begin
							dividend_d = (src2_dividend[DIV_WIDTH - 1] ? ~src2_dividend + 1 : src2_dividend);
							divisor_d = (src1_divisor[DIV_WIDTH - 1] ? ~src1_divisor + 1 : src1_divisor);
							q_sgn_d = src2_dividend[DIV_WIDTH - 1] ^ src1_divisor[DIV_WIDTH - 1];
							r_sgn_d = src2_dividend[DIV_WIDTH - 1];
						end
						else begin
							dividend_d = src2_dividend;
							divisor_d = src1_divisor;
							q_sgn_d = 'b0;
							r_sgn_d = 'b0;
						end
						if ((((dividend_d == dividend_q) & (divisor_d == divisor_q)) & (q_sgn_d == q_sgn_q)) & (r_sgn_d == r_sgn_q)) begin
							dividend_en = 'b0;
							divisor_en = 'b0;
							q_sgn_en = 'b0;
							r_sgn_en = 'b0;
							count_en = 'b1;
							count_d = 'b1;
							res_reuse_valid_p0 = 1'b1;
						end
						else begin
							dividend_en = 'b1;
							divisor_en = 'b1;
							q_sgn_en = 'b1;
							r_sgn_en = 'b1;
							cnt_clzb = clzb;
							count_en = 'b1;
							count_d = count_shift;
							quotient_en = 'b1;
							quotient_d = dividend_d << cnt_clzb;
							remainder_en = 'b1;
							remainder_d = 'b0;
						end
					end
				end
			2'd1:
				if (div_valid) begin
					f_div_step(remainder_q, quotient_q, divisor_q, remainder_r1, quotient_r1);
					f_div_step(remainder_r1, quotient_r1, divisor_q, remainder_r2, quotient_r2);
					f_div_step(remainder_r2, quotient_r2, divisor_q, remainder_r3, quotient_r3);
					count_r1 = count_q - 'd1;
					count_r2 = count_q - 'd2;
					count_r3 = count_q - 'd3;
					quotient_en = 'b1;
					remainder_en = 'b1;
					count_en = 'b1;
					case ({{$clog2(DIV_WIDTH) - 1 {1'b0}}, 1'b1})
						count_r1: begin
							quotient_d = quotient_r1;
							remainder_d = remainder_r1;
							count_d = 'b1;
						end
						count_r2: begin
							quotient_d = quotient_r2;
							remainder_d = remainder_r2;
							count_d = 'b1;
						end
						default: begin
							quotient_d = quotient_r3;
							remainder_d = remainder_r3;
							count_d = count_r3;
						end
					endcase
				end
			2'd2: begin
				result_valid = 'b1;
				result_quotient = (q_sgn_q ? ~quotient_q + 'd1 : quotient_q);
				result_remainder = (r_sgn_q ? ~remainder_q + 'd1 : remainder_q);
				count_en = result_ready;
				count_d = 'b0;
			end
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
