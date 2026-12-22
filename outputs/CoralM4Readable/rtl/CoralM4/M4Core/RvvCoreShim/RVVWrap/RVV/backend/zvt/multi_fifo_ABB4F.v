// 原始实现  hdl/verilog/rvv/common/multi_fifo.sv
// 直接子实例  cdffr_9FE4B_7C73C ×1   cdffr_11373_7E1C7 ×2
// CoralNPU M4 | multi_fifo_ABB4F | SV → Verilog
module multi_fifo_ABB4F (
	clk_i,
	rst_n_i,
	push_i,
	pushRdy_o,
	datain_i,
	full_o,
	almost_full_o,
	pop_i,
	dataout_o,
	empty_o,
	almost_empty_o,
	clear_i,
	fifo_data_o,
	wptr_o,
	rptr_o,
	entry_count_o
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
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [M - 1:0] push_i;  // 输入 push
	output reg [M - 1:0] pushRdy_o;  // 输出 pushRdy
	input wire [(M * 4310) - 1:0] datain_i;  // 输入 datain
	output wire full_o;  // 输出 满
	output wire [M - 1:0] almost_full_o;  // 输出 满
	input wire [N - 1:0] pop_i;  // 输入 pop
	output reg [(N * 4310) - 1:0] dataout_o;  // 输出 dataout
	output wire empty_o;  // 输出 空
	output wire [N - 1:0] almost_empty_o;  // 输出 空
	input wire clear_i;  // 输入 清除
	output wire [(DEPTH * 4310) - 1:0] fifo_data_o;  // 输出 队列 数据
	output wire [DEPTH_BITS - 1:0] wptr_o;  // 输出 wptr
	output wire [DEPTH_BITS - 1:0] rptr_o;  // 输出 rptr
	output wire [DEPTH_BITS:0] entry_count_o;  // 输出 表项 计数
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
	assign next_entry_count = (entry_count_o + push_count) - pop_count;
	assign entry_count_en = |push_i | (|pop_i);
	cdffr_9FE4B_7C73C #(.T_DEPTH_BITS(DEPTH_BITS)) u_entry_count_reg(
		.q_o(entry_count_o),
		.c_i(clear_i),
		.e_i(entry_count_en),
		.d_i(next_entry_count),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	generate
		if (FULL_PUSH) begin : genblk1
			assign entry_count_now = entry_count_o - pop_count;
		end
		else begin : genblk1
			assign entry_count_now = entry_count_o;
		end
	endgenerate
	assign full_o = entry_count_now == DEPTH;
	assign almost_full_o[0] = full_o;
	generate
		for (_gv_i_26 = 1; _gv_i_26 < M; _gv_i_26 = _gv_i_26 + 1) begin : gen_almost_full
			localparam i = _gv_i_26;
			assign almost_full_o[i] = (entry_count_now + i) >= DEPTH;
		end
	endgenerate
	assign empty_o = entry_count_o == {(DEPTH_BITS >= 0 ? DEPTH_BITS + 1 : 1 - DEPTH_BITS) {1'sb0}};
	assign almost_empty_o[0] = empty_o;
	generate
		for (_gv_i_26 = 1; _gv_i_26 < N; _gv_i_26 = _gv_i_26 + 1) begin : gen_almost_empty
			localparam i = _gv_i_26;
			assign almost_empty_o[i] = entry_count_o <= i;
		end
		for (_gv_i_26 = 0; _gv_i_26 < DEPTH; _gv_i_26 = _gv_i_26 + 1) begin : gen_fifo_data
			localparam i = _gv_i_26;
			assign fifo_data_o[i * 4310+:4310] = mem[wind_rptr[i]];
		end
		for (_gv_i_26 = 0; _gv_i_26 < DEPTH; _gv_i_26 = _gv_i_26 + 1) begin : gen_wind_ptr
			localparam i = _gv_i_26;
			assign wind_rptr[i] = rptr_o + i;
			assign wind_wptr[i] = wptr_o + i;
		end
	endgenerate
	function automatic signed [DEPTH_BITS - 1:0] sv2v_cast_34C41_signed;
		input reg signed [DEPTH_BITS - 1:0] inp;  // 输入 inp
		sv2v_cast_34C41_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		pop_count = {sv2v_cast_34C41_signed(0), pop_i[0]};
		begin : sv2v_autoblock_1
			reg signed [31:0] j;
			for (j = 1; j < N; j = j + 1)
				pop_count = pop_count + pop_i[j];
		end
	end
	assign next_rptr = rptr_o + pop_count;
	cdffr_11373_7E1C7 #(.T_DEPTH_BITS(DEPTH_BITS)) u_rptr_reg(
		.q_o(rptr_o),
		.c_i(clear_i),
		.e_i(|pop_i),
		.d_i(next_rptr),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	generate
		if (DATAOUT_REG) begin : genblk6
			wire [DEPTH_BITS:0] remain_count;
			wire [(N * DEPTH_BITS) - 1:0] current_rptr_mem;
			wire [(N * DEPTH_BITS) - 1:0] current_rptr_psh;
			assign remain_count = entry_count_o - pop_count;
			for (_gv_i_26 = 0; _gv_i_26 < N; _gv_i_26 = _gv_i_26 + 1) begin : gen_rptr
				localparam i = _gv_i_26;
				assign current_rptr_mem[i * DEPTH_BITS+:DEPTH_BITS] = next_rptr + i;
				assign current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS] = i - remain_count;
			end
			if (ASYNC_RSTN) begin : genblk2
				for (_gv_i_26 = 0; _gv_i_26 < N; _gv_i_26 = _gv_i_26 + 1) begin : gen_dataout
					localparam i = _gv_i_26;
					always @(posedge clk_i or negedge rst_n_i)
						if (!rst_n_i)
							dataout_o[i * 4310+:4310] <= 'b0;
						else if ((i < remain_count) & |pop_i)
							dataout_o[i * 4310+:4310] <= mem[current_rptr_mem[i * DEPTH_BITS+:DEPTH_BITS]];
						else if ((push_seq[current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS]] & (current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS] < sv2v_cast_34C41_signed(M))) & (|pop_i | (|push_seq)))
							dataout_o[i * 4310+:4310] <= datain_seq[current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS] * 4310+:4310];
				end
			end
			else begin : genblk2
				for (_gv_i_26 = 0; _gv_i_26 < N; _gv_i_26 = _gv_i_26 + 1) begin : gen_dataout
					localparam i = _gv_i_26;
					always @(posedge clk_i)
						if ((i < remain_count) & |pop_i)
							dataout_o[i * 4310+:4310] <= mem[current_rptr_mem[i * DEPTH_BITS+:DEPTH_BITS]];
						else if ((push_seq[current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS]] & (current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS] < sv2v_cast_34C41_signed(M))) & (|pop_i | (|push_seq)))
							dataout_o[i * 4310+:4310] <= datain_seq[current_rptr_psh[i * DEPTH_BITS+:DEPTH_BITS] * 4310+:4310];
				end
			end
		end
		else begin : genblk6
			for (_gv_i_26 = 0; _gv_i_26 < N; _gv_i_26 = _gv_i_26 + 1) begin : gen_dataout
				localparam i = _gv_i_26;
				wire [4310:1] sv2v_tmp_9298A;
				assign sv2v_tmp_9298A = mem[wind_rptr[i]];
				always @(*) dataout_o[i * 4310+:4310] = sv2v_tmp_9298A;
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		push_count = {sv2v_cast_34C41_signed(0), push_i[0]};
		begin : sv2v_autoblock_2
			reg signed [31:0] j;
			for (j = 1; j < M; j = j + 1)
				push_count = push_count + push_i[j];
		end
	end
	assign next_wptr = wptr_o + push_count;
	cdffr_11373_7E1C7 #(.T_DEPTH_BITS(DEPTH_BITS)) u_wptr_reg(
		.q_o(wptr_o),
		.c_i(clear_i),
		.e_i(|push_i),
		.d_i(next_wptr),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	generate
		if (CHAOS_PUSH) begin : genblk7
			always @(*) begin
				if (_sv2v_0)
					;
				push_seq = 1'sb0;
				pushRdy_o = 1'sb0;
				datain_seq = 1'sb0;
				l = 0;
				for (k = 0; k < M; k = k + 1)
					begin
						pushRdy_o[k] = !almost_full_o[l];
						if (push_i[k]) begin
							push_seq[l] = 1'b1;
							datain_seq[l * 4310+:4310] = datain_i[k * 4310+:4310];
							l = l + 1;
						end
					end
			end
		end
		else begin : genblk7
			wire [M:1] sv2v_tmp_EB9AF;
			assign sv2v_tmp_EB9AF = push_i;
			always @(*) push_seq = sv2v_tmp_EB9AF;
			wire [M:1] sv2v_tmp_B4365;
			assign sv2v_tmp_B4365 = ~almost_full_o;
			always @(*) pushRdy_o = sv2v_tmp_B4365;
			wire [M * 4310:1] sv2v_tmp_B7EE3;
			assign sv2v_tmp_B7EE3 = datain_i;
			always @(*) datain_seq = sv2v_tmp_B7EE3;
		end
	endgenerate
	function automatic [DEPTH - 1:0] sv2v_cast_758CD;
		input reg [DEPTH - 1:0] inp;  // 输入 inp
		sv2v_cast_758CD = inp;
	endfunction
	generate
		if (POP_CLEAR & FULL_PUSH) begin : genblk8
			assign ptr_diff1 = {1'b0, rptr_o} - {1'b0, wptr_o};
			assign ptr_diff2 = {1'b1, rptr_o} - {1'b0, wptr_o};
			assign offset = (ptr_diff1[DEPTH_BITS] ? ptr_diff2[DEPTH_BITS - 1:0] : ptr_diff1[DEPTH_BITS - 1:0]);
			assign push_extend = sv2v_cast_758CD(push_seq);
			assign pop_shift = {sv2v_cast_758CD(pop_i), sv2v_cast_758CD(pop_i)} << offset;
			assign pop_extend = pop_shift[(2 * DEPTH) - 1:DEPTH];
		end
		if (ASYNC_RSTN) begin : genblk9
			if (POP_CLEAR & FULL_PUSH) begin : genblk1
				always @(posedge clk_i or negedge rst_n_i)
					if (!rst_n_i) begin : sv2v_autoblock_3
						reg signed [31:0] j;
						for (j = 0; j < DEPTH; j = j + 1)
							mem[j] <= 1'sb0;
					end
					else if (clear_i) begin : sv2v_autoblock_4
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
				always @(posedge clk_i or negedge rst_n_i)
					if (!rst_n_i) begin : sv2v_autoblock_6
						reg signed [31:0] j;
						for (j = 0; j < DEPTH; j = j + 1)
							mem[j] <= 1'sb0;
					end
					else if (clear_i) begin : sv2v_autoblock_7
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
								if (pop_i[j])
									mem[wind_rptr[j]] <= 1'sb0;
						end
					end
			end
			else begin : genblk1
				always @(posedge clk_i or negedge rst_n_i)
					if (!rst_n_i) begin : sv2v_autoblock_10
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
				always @(posedge clk_i)
					if (clear_i) begin : sv2v_autoblock_12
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
				always @(posedge clk_i or negedge rst_n_i)
					if (clear_i) begin : sv2v_autoblock_14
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
								if (pop_i[j])
									mem[wind_rptr[j]] <= 1'sb0;
						end
					end
			end
			else begin : genblk1
				always @(posedge clk_i) begin : sv2v_autoblock_17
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
