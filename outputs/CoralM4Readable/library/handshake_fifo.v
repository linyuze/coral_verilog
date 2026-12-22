// 原始实现  hdl/verilog/rvv/common/handshake_multi_fifo.sv
// 直接子实例  multi_fifo_27F70 ×1
// CoralNPU M4 | handshake_fifo | SV → Verilog
module handshake_fifo (
	indata,
	invalid,
	inready,
	outdata,
	outvalid,
	outready,
	clear,
	fifo_data,
	wptr,
	rptr,
	entry_count,
	clk,
	rst_n
);
	parameter M = 4;
	parameter N = 4;
	parameter DEPTH = 16;
	parameter POP_CLEAR = 1'b0;
	parameter ASYNC_RSTN = 1'b0;
	parameter CHAOS_PUSH = 1'b0;
	parameter DATAOUT_REG = 1'b0;
	localparam DEPTH_BITS = $clog2(DEPTH);
	output wire [(N * 8) - 1:0] outdata;
	output wire [N - 1:0] outvalid;
	input wire [N - 1:0] outready;
	input wire [(M * 8) - 1:0] indata;
	input wire [M - 1:0] invalid;
	output wire [M - 1:0] inready;
	input wire clk;
	input wire rst_n;
	input wire clear;
	output wire [(DEPTH * 8) - 1:0] fifo_data;
	output wire [DEPTH_BITS - 1:0] wptr;
	output wire [DEPTH_BITS - 1:0] rptr;
	output wire [DEPTH_BITS:0] entry_count;
	wire [M - 1:0] push;
	wire [N - 1:0] pop;
	wire full;
	wire [M - 1:0] almost_full;
	wire empty;
	wire [N - 1:0] almost_empty;
	genvar _gv_i_20;
	generate
		for (_gv_i_20 = 0; _gv_i_20 < M; _gv_i_20 = _gv_i_20 + 1) begin : gen_push
			localparam i = _gv_i_20;
			assign inready[i] = ~almost_full[i];
			assign push[i] = invalid[i] & inready[i];
		end
		for (_gv_i_20 = 0; _gv_i_20 < N; _gv_i_20 = _gv_i_20 + 1) begin : gen_pop
			localparam i = _gv_i_20;
			assign outvalid[i] = ~almost_empty[i];
			assign pop[i] = outvalid[i] & outready[i];
		end
	endgenerate
	multi_fifo_27F70 #(
		.M(M),
		.N(N),
		.DEPTH(DEPTH),
		.POP_CLEAR(POP_CLEAR),
		.ASYNC_RSTN(ASYNC_RSTN),
		.CHAOS_PUSH(CHAOS_PUSH),
		.DATAOUT_REG(DATAOUT_REG)
	) u_div_rs(
		.clk(clk),
		.rst_n(rst_n),
		.push(push),
		.datain(indata),
		.pushRdy(),
		.pop(pop),
		.dataout(outdata),
		.full(full),
		.almost_full(almost_full),
		.empty(empty),
		.almost_empty(almost_empty),
		.clear(clear),
		.fifo_data(fifo_data),
		.wptr(wptr),
		.rptr(rptr),
		.entry_count(entry_count)
	);
endmodule
