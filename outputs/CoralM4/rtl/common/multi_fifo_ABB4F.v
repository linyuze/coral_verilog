// 原始实现  hdl/verilog/rvv/common/multi_fifo.sv
// 直接子实例  cdffr_9FE4B_7C73C ×1   cdffr_11373_7E1C7 ×2
// CoralNPU M4 | multi_fifo_ABB4F | SV → Verilog
module multi_fifo_ABB4F (
	clk,
	rst_n,
	push,
	pushRdy,
	datain,
	full,
	almost_full,
	pop,
	dataout,
	empty,
	almost_empty,
	clear,
	fifo_data,
	wptr,
	rptr,
	entry_count
);
	reg _sv2v_0;
	parameter M = 4;
	parameter N = 4;
	parameter DEPTH = 16;
	parameter POP_CLEAR = 1'b0;
	parameter ASYNC_RSTN = 1'b0;
	parameter CHAOS_PUSH = 1'b0;
	parameter DATAOUT_REG = 1'b0;
	parameter FULL_PUSH = 1'b0;
	localparam DEPTH_BITS = $clog2(DEPTH);
	input wire clk;
	input wire rst_n;
	input wire [M - 1:0] push;
	output reg [M - 1:0] pushRdy;
	input wire [(M * 4310) - 1:0] datain;
	output wire full;
	output wire [M - 1:0] almost_full;
	input wire [N - 1:0] pop;
	output reg [(N * 4310) - 1:0] dataout;
	output wire empty;
	output wire [N - 1:0] almost_empty;
	input wire clear;
	output wire [(DEPTH * 4310) - 1:0] fifo_data;
	output wire [DEPTH_BITS - 1:0] wptr;
	output wire [DEPTH_BITS - 1:0] rptr;
	output wire [DEPTH_BITS:0] entry_count;
	reg [4309:0] mem [DEPTH - 1:0];
	wire entry_count_en;
	wire [DEPTH_BITS:0] entry_count_now;
	wire [DEPTH_BITS:0] next_entry_count;
	reg [DEPTH_BITS:0] push_count;
	reg [DEPTH_BITS:0] pop_count;
	wire [DEPTH_BITS - 1:0] next_wptr;
	wire [DEPTH_BITS - 1:0] next_rptr;
	wire [DEPTH_BITS - 1:0] wind_rptr [DEPTH - 1:0];
	wire [DEPTH_BITS - 1:0] wind_wptr [DEPTH - 1:0];
	reg [M - 1:0] push_seq;
	reg [(M * 4310) - 1:0] datain_seq;
	wire [DEPTH_BITS:0] ptr_diff1;
	wire [DEPTH_BITS:0] ptr_diff2;
	wire [DEPTH_BITS - 1:0] offset;
	wire [DEPTH - 1:0] push_extend;
	wire [(2 * DEPTH) - 1:0] pop_shift;
	wire [DEPTH - 1:0] pop_extend;
	genvar _gv_i_26;
	integer l;
	integer k;
	assign next_entry_count = (entry_count + push_count) - pop_count;
	assign entry_count_en = |push | (|pop);
	cdffr_9FE4B_7C73C #(.T_DEPTH_BITS(DEPTH_BITS)) u_entry_count_reg(
		.q(entry_count),
		.c(clear),
		.e(entry_count_en),
		.d(next_entry_count),
		.clk(clk),
		.rst_n(rst_n)
	);
	generate
		if (FULL_PUSH) begin : genblk1
			assign entry_count_now = entry_count - pop_count;
		end
		else begin : genblk1
			assign entry_count_now = entry_count;
		end
	endgenerate
	assign full = entry_count_now == DEPTH;
	assign almost_full[0] = full;
	generate
		for (_gv_i_26 = 1; _gv_i_26 < M; _gv_i_26 = _gv_i_26 + 1) begin : gen_almost_full
			localparam i = _gv_i_26;
			assign almost_full[i] = (entry_count_now + i) >= DEPTH;
		end
	endgenerate
	assign empty = entry_count == {(DEPTH_BITS >= 0 ? DEPTH_BITS + 1 : 1 - DEPTH_BITS) {1'sb0}};
	assign almost_empty[0] = empty;
	generate
		for (_gv_i_26 = 1; _gv_i_26 < N; _gv_i_26 = _gv_i_26 + 1) begin : gen_almost_empty
			localparam i = _gv_i_26;
			assign almost_empty[i] = entry_count <= i;
		end
		for (_gv_i_26 = 0; _gv_i_26 < DEPTH; _gv_i_26 = _gv_i_26 + 1) begin : gen_fifo_data
			localparam i = _gv_i_26;
			assign fifo_data[i * 4310+:4310] = mem[wind_rptr[i]];
		end
		for (_gv_i_26 = 0; _gv_i_26 < DEPTH; _gv_i_26 = _gv_i_26 + 1) begin : gen_wind_ptr
			localparam i = _gv_i_26;
			assign wind_rptr[i] = rptr + i;
			assign wind_wptr[i] = wptr + i;
		end
	endgenerate
	function automatic signed [DEPTH_BITS - 1:0] sv2v_cast_34C41_signed;
		input reg signed [DEPTH_BITS - 1:0] inp;
		sv2v_cast_34C41_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		pop_count = {sv2v_cast_34C41_signed(0), pop[0]};
		begin : sv2v_autoblock_1
			reg signed [31:0] j;
			for (j = 1; j < N; j = j + 1)
				pop_count = pop_count + pop[j];
		end
	end
	assign next_rptr = rptr + pop_count;
	cdffr_11373_7E1C7 #(.T_DEPTH_BITS(DEPTH_BITS)) u_rptr_reg(
		.q(rptr),
		.c(clear),
		.e(|pop),
		.d(next_rptr),
		.clk(clk),
		.rst_n(rst_n)
	);
	generate
		if (DATAOUT_REG) begin : genblk6
			wire [DEPTH_BITS:0] remain_count;
			wire [(N * DEPTH_BITS) - 1:0] current_rptr_mem;
			wire [(N * DEPTH_BITS) - 1:0] current_rptr_psh;
			assign remain_count = entry_count - pop_count;
			for (_gv_i_26 = 0; _gv_i_26 < N; _gv_i_26 = _gv_i_26 + 1) begin : gen_rptr
				localparam i = _gv_i_26;
				assign current_rptr_mem[i * DEPTH_BITS+:DEPTH_BITS] = next_rptr + i;
				assign current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS] = i - remain_count;
			end
			if (ASYNC_RSTN) begin : genblk2
				for (_gv_i_26 = 0; _gv_i_26 < N; _gv_i_26 = _gv_i_26 + 1) begin : gen_dataout
					localparam i = _gv_i_26;
					always @(posedge clk or negedge rst_n)
						if (!rst_n)
							dataout[i * 4310+:4310] <= 'b0;
						else if ((i < remain_count) & |pop)
							dataout[i * 4310+:4310] <= mem[current_rptr_mem[i * DEPTH_BITS+:DEPTH_BITS]];
						else if ((push_seq[current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS]] & (current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS] < sv2v_cast_34C41_signed(M))) & (|pop | (|push_seq)))
							dataout[i * 4310+:4310] <= datain_seq[current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS] * 4310+:4310];
				end
			end
			else begin : genblk2
				for (_gv_i_26 = 0; _gv_i_26 < N; _gv_i_26 = _gv_i_26 + 1) begin : gen_dataout
					localparam i = _gv_i_26;
					always @(posedge clk)
						if ((i < remain_count) & |pop)
							dataout[i * 4310+:4310] <= mem[current_rptr_mem[i * DEPTH_BITS+:DEPTH_BITS]];
						else if ((push_seq[current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS]] & (current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS] < sv2v_cast_34C41_signed(M))) & (|pop | (|push_seq)))
							dataout[i * 4310+:4310] <= datain_seq[current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS] * 4310+:4310];
				end
			end
		end
		else begin : genblk6
			for (_gv_i_26 = 0; _gv_i_26 < N; _gv_i_26 = _gv_i_26 + 1) begin : gen_dataout
				localparam i = _gv_i_26;
				wire [4310:1] sv2v_tmp_9298A;
				assign sv2v_tmp_9298A = mem[wind_rptr[i]];
				always @(*) dataout[i * 4310+:4310] = sv2v_tmp_9298A;
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		push_count = {sv2v_cast_34C41_signed(0), push[0]};
		begin : sv2v_autoblock_2
			reg signed [31:0] j;
			for (j = 1; j < M; j = j + 1)
				push_count = push_count + push[j];
		end
	end
	assign next_wptr = wptr + push_count;
	cdffr_11373_7E1C7 #(.T_DEPTH_BITS(DEPTH_BITS)) u_wptr_reg(
		.q(wptr),
		.c(clear),
		.e(|push),
		.d(next_wptr),
		.clk(clk),
		.rst_n(rst_n)
	);
	generate
		if (CHAOS_PUSH) begin : genblk7
			always @(*) begin
				if (_sv2v_0)
					;
				push_seq = 1'sb0;
				pushRdy = 1'sb0;
				datain_seq = 1'sb0;
				l = 0;
				for (k = 0; k < M; k = k + 1)
					begin
						pushRdy[k] = !almost_full[l];
						if (push[k]) begin
							push_seq[l] = 1'b1;
							datain_seq[l * 4310+:4310] = datain[k * 4310+:4310];
							l = l + 1;
						end
					end
			end
		end
		else begin : genblk7
			wire [M:1] sv2v_tmp_EB9AF;
			assign sv2v_tmp_EB9AF = push;
			always @(*) push_seq = sv2v_tmp_EB9AF;
			wire [M:1] sv2v_tmp_B4365;
			assign sv2v_tmp_B4365 = ~almost_full;
			always @(*) pushRdy = sv2v_tmp_B4365;
			wire [M * 4310:1] sv2v_tmp_B7EE3;
			assign sv2v_tmp_B7EE3 = datain;
			always @(*) datain_seq = sv2v_tmp_B7EE3;
		end
	endgenerate
	function automatic [DEPTH - 1:0] sv2v_cast_758CD;
		input reg [DEPTH - 1:0] inp;
		sv2v_cast_758CD = inp;
	endfunction
	generate
		if (POP_CLEAR & FULL_PUSH) begin : genblk8
			assign ptr_diff1 = {1'b0, rptr} - {1'b0, wptr};
			assign ptr_diff2 = {1'b1, rptr} - {1'b0, wptr};
			assign offset = (ptr_diff1[DEPTH_BITS] ? ptr_diff2[DEPTH_BITS - 1:0] : ptr_diff1[DEPTH_BITS - 1:0]);
			assign push_extend = sv2v_cast_758CD(push_seq);
			assign pop_shift = {sv2v_cast_758CD(pop), sv2v_cast_758CD(pop)} << offset;
			assign pop_extend = pop_shift[(2 * DEPTH) - 1:DEPTH];
		end
		if (ASYNC_RSTN) begin : genblk9
			if (POP_CLEAR & FULL_PUSH) begin : genblk1
				always @(posedge clk or negedge rst_n)
					if (!rst_n) begin : sv2v_autoblock_3
						reg signed [31:0] j;
						for (j = 0; j < DEPTH; j = j + 1)
							mem[j] <= 1'sb0;
					end
					else if (clear) begin : sv2v_autoblock_4
						reg signed [31:0] j;
						for (j = 0; j < DEPTH; j = j + 1)
							mem[j] <= 1'sb0;
					end
					else begin : sv2v_autoblock_5
						reg signed [31:0] j;
						for (j = 0; j < DEPTH; j = j + 1)
							if (push_extend[j] & (j < M))
								mem[wind_wptr[j]] <= datain_seq[j * 4310+:4310];
							else if (pop_extend[j])
								mem[wind_wptr[j]] <= 'b0;
					end
			end
			else if (POP_CLEAR) begin : genblk1
				always @(posedge clk or negedge rst_n)
					if (!rst_n) begin : sv2v_autoblock_6
						reg signed [31:0] j;
						for (j = 0; j < DEPTH; j = j + 1)
							mem[j] <= 1'sb0;
					end
					else if (clear) begin : sv2v_autoblock_7
						reg signed [31:0] j;
						for (j = 0; j < DEPTH; j = j + 1)
							mem[j] <= 1'sb0;
					end
					else begin
						begin : sv2v_autoblock_8
							reg signed [31:0] j;
							for (j = 0; j < M; j = j + 1)
								if (push_seq[j])
									mem[wind_wptr[j]] <= datain_seq[j * 4310+:4310];
						end
						begin : sv2v_autoblock_9
							reg signed [31:0] j;
							for (j = 0; j < N; j = j + 1)
								if (pop[j])
									mem[wind_rptr[j]] <= 1'sb0;
						end
					end
			end
			else begin : genblk1
				always @(posedge clk or negedge rst_n)
					if (!rst_n) begin : sv2v_autoblock_10
						reg signed [31:0] j;
						for (j = 0; j < DEPTH; j = j + 1)
							mem[j] <= 1'sb0;
					end
					else begin : sv2v_autoblock_11
						reg signed [31:0] j;
						for (j = 0; j < M; j = j + 1)
							if (push_seq[j])
								mem[wind_wptr[j]] <= datain_seq[j * 4310+:4310];
					end
			end
		end
		else begin : genblk9
			if (POP_CLEAR & FULL_PUSH) begin : genblk1
				always @(posedge clk)
					if (clear) begin : sv2v_autoblock_12
						reg signed [31:0] j;
						for (j = 0; j < DEPTH; j = j + 1)
							mem[j] <= 1'sb0;
					end
					else begin : sv2v_autoblock_13
						reg signed [31:0] j;
						for (j = 0; j < DEPTH; j = j + 1)
							if (push_extend[j] & (j < M))
								mem[wind_wptr[j]] <= datain_seq[j * 4310+:4310];
							else if (pop_extend[j])
								mem[wind_wptr[j]] <= 'b0;
					end
			end
			else if (POP_CLEAR) begin : genblk1
				always @(posedge clk or negedge rst_n)
					if (clear) begin : sv2v_autoblock_14
						reg signed [31:0] j;
						for (j = 0; j < DEPTH; j = j + 1)
							mem[j] <= 1'sb0;
					end
					else begin
						begin : sv2v_autoblock_15
							reg signed [31:0] j;
							for (j = 0; j < M; j = j + 1)
								if (push_seq[j])
									mem[wind_wptr[j]] <= datain_seq[j * 4310+:4310];
						end
						begin : sv2v_autoblock_16
							reg signed [31:0] j;
							for (j = 0; j < N; j = j + 1)
								if (pop[j])
									mem[wind_rptr[j]] <= 1'sb0;
						end
					end
			end
			else begin : genblk1
				always @(posedge clk) begin : sv2v_autoblock_17
					reg signed [31:0] j;
					for (j = 0; j < M; j = j + 1)
						if (push_seq[j])
							mem[wind_wptr[j]] <= datain_seq[j * 4310+:4310];
				end
			end
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
