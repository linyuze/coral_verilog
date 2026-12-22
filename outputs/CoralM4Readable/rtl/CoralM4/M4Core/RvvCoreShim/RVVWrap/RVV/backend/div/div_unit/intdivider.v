// 原始实现  hdl/verilog/rvv/common/intdivider.sv
// 直接子实例  cdffr_619B1_5049D ×4   edff_F5176_829FA ×1   cdffr ×2   edff_E977D ×1   clz ×1
// CoralNPU M4 | intdivider | SV → Verilog
module intdivider (
	clk_i,
	rst_n_i,
	div_valid_i,
	div_ready_o,
	opcode_i,
	src2_dividend_i,
	src1_divisor_i,
	result_quotient_o,
	result_remainder_o,
	result_valid_o,
	result_ready_i,
	trap_flush_rvv_i
);
	reg _sv2v_0;
	parameter [7:0] DIV_WIDTH = 8'd32;
	localparam DIV_SIGN = 0;
	localparam DIV_ZERO = 1;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire opcode_i;  // 输入 操作码
	input wire div_valid_i;  // 输入 除法 有效
	output wire div_ready_o;  // 输出 除法 就绪
	input wire [DIV_WIDTH - 1:0] src2_dividend_i;  // 输入 源
	input wire [DIV_WIDTH - 1:0] src1_divisor_i;  // 输入 源
	output reg [DIV_WIDTH - 1:0] result_quotient_o;  // 输出 result_quotient
	output reg [DIV_WIDTH - 1:0] result_remainder_o;  // 输出 result_remainder
	output reg result_valid_o;  // 输出 有效
	input wire result_ready_i;  // 输入 就绪
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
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
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(dividend_en),
		.c_i(trap_flush_rvv_i),
		.d_i(dividend_d),
		.q_o(dividend_q)
	);
	cdffr_619B1_5049D #(.T_DIV_WIDTH(DIV_WIDTH)) divisor(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(divisor_en),
		.c_i(trap_flush_rvv_i),
		.d_i(divisor_d),
		.q_o(divisor_q)
	);
	cdffr_619B1_5049D #(.T_DIV_WIDTH(DIV_WIDTH)) quotient(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(quotient_en),
		.c_i(trap_flush_rvv_i),
		.d_i(quotient_d),
		.q_o(quotient_q)
	);
	cdffr_619B1_5049D #(.T_DIV_WIDTH(DIV_WIDTH)) remainder(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(remainder_en),
		.c_i(trap_flush_rvv_i),
		.d_i(remainder_d),
		.q_o(remainder_q)
	);
	localparam integer count_sv2v_pfunc_D5DD6 = $clog2(DIV_WIDTH);
	edff_F5176_829FA #(.T_count_sv2v_pfunc_D5DD6(count_sv2v_pfunc_D5DD6)) count(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(count_en),
		.d_i(count_d),
		.q_o(count_q)
	);
	cdffr q_sgn(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(q_sgn_en),
		.c_i(trap_flush_rvv_i),
		.d_i(q_sgn_d),
		.q_o(q_sgn_q)
	);
	cdffr r_sgn(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(r_sgn_en),
		.c_i(trap_flush_rvv_i),
		.d_i(r_sgn_d),
		.q_o(r_sgn_q)
	);
	edff_E977D #(.INIT(2'd0)) fsm_state(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(next_state != state),
		.d_i(next_state),
		.q_o(state)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		next_state = state;
		case (state)
			2'd0:
				if (div_valid_i & !trap_flush_rvv_i) begin
					if ((count_en == 'b1) & (count_d == 'b1))
						next_state = 2'd2;
					else
						next_state = 2'd1;
				end
				else
					next_state = 2'd0;
			2'd1:
				if (div_valid_i & !trap_flush_rvv_i) begin
					if ((count_en == 'b1) & (count_d == 'b1))
						next_state = 2'd2;
					else
						next_state = 2'd1;
				end
				else
					next_state = 2'd0;
			2'd2:
				if ((div_valid_i & !result_ready_i) & !trap_flush_rvv_i)
					next_state = 2'd2;
				else
					next_state = 2'd0;
		endcase
	end
	clz #(.WIDTH(DIV_WIDTH)) u_clz(
		.src_i(dividend_d),
		.mode_i(1'b0),
		.cnt_o(clzb)
	);
	function automatic [(($clog2(DIV_WIDTH) + 0) >= 0 ? $clog2(DIV_WIDTH) + 1 : 1 - ($clog2(DIV_WIDTH) + 0)) - 1:0] sv2v_cast_E5E82;
		input reg [(($clog2(DIV_WIDTH) + 0) >= 0 ? $clog2(DIV_WIDTH) + 1 : 1 - ($clog2(DIV_WIDTH) + 0)) - 1:0] inp;  // 输入 inp
		sv2v_cast_E5E82 = inp;
	endfunction
	assign count_shift = sv2v_cast_E5E82(DIV_WIDTH + 1) - clzb;
	assign div_ready_o = state == 2'd0;
	task f_div_step;
		input reg [DIV_WIDTH - 1:0] remainder_in;  // 输入 in
		input reg [DIV_WIDTH - 1:0] quotient_in;  // 输入 in
		input reg [DIV_WIDTH - 1:0] divisor_in;  // 输入 in
		output reg [DIV_WIDTH - 1:0] remainder_out;  // 输出 out
		output reg [DIV_WIDTH - 1:0] quotient_out;  // 输出 out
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
		result_quotient_o = 'b0;
		result_remainder_o = 'b0;
		result_valid_o = 'b0;
		res_reuse_valid_p0 = 'b0;
		case (state)
			2'd0:
				if (div_valid_i) begin
					if (src1_divisor_i == 'b0) begin
						dividend_en = 'b1;
						dividend_d = 'b0;
						divisor_en = 'b1;
						divisor_d = 'b0;
						quotient_en = 'b1;
						quotient_d = 1'sb1;
						remainder_en = 'b1;
						remainder_d = src2_dividend_i;
						q_sgn_en = 'b1;
						q_sgn_d = 'b0;
						r_sgn_en = 'b1;
						r_sgn_d = 'b0;
						count_en = 'b1;
						count_d = 'b1;
					end
					else if (((opcode_i == DIV_SIGN) & (src2_dividend_i == {1'b1, {DIV_WIDTH - 1 {1'b0}}})) & (src1_divisor_i == {DIV_WIDTH {1'sb1}})) begin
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
						if (opcode_i == DIV_SIGN) begin
							dividend_d = (src2_dividend_i[DIV_WIDTH - 1] ? ~src2_dividend_i + 1 : src2_dividend_i);
							divisor_d = (src1_divisor_i[DIV_WIDTH - 1] ? ~src1_divisor_i + 1 : src1_divisor_i);
							q_sgn_d = src2_dividend_i[DIV_WIDTH - 1] ^ src1_divisor_i[DIV_WIDTH - 1];
							r_sgn_d = src2_dividend_i[DIV_WIDTH - 1];
						end
						else begin
							dividend_d = src2_dividend_i;
							divisor_d = src1_divisor_i;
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
				if (div_valid_i) begin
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
				result_valid_o = 'b1;
				result_quotient_o = (q_sgn_q ? ~quotient_q + 'd1 : quotient_q);
				result_remainder_o = (r_sgn_q ? ~remainder_q + 'd1 : remainder_q);
				count_en = result_ready_i;
				count_d = 'b0;
			end
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
