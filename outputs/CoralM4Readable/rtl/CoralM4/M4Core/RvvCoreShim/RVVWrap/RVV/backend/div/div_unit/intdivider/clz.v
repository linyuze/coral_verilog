// 原始实现  hdl/verilog/rvv/common/clz.sv
// CoralNPU M4 | clz | SV → Verilog
module clz (
	src_i,
	mode_i,
	cnt_o
);
	reg _sv2v_0;
	parameter WIDTH = 2;
	localparam CNT_WIDTH = $clog2(WIDTH) + 1;
	input wire [WIDTH - 1:0] src_i;  // 输入 源
	input wire mode_i;  // 输入 模式
	output wire [CNT_WIDTH - 1:0] cnt_o;  // 输出 计数
	reg [WIDTH - 1:0] source;
	always @(*) begin
		if (_sv2v_0)
			;
		if (mode_i == 1) begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < WIDTH; i = i + 1)
				source[i] = src_i[(WIDTH - 1) - i];
		end
		else
			source = src_i;
	end
	function [1:0] f_clzb2;
		input reg [1:0] src_i;  // 输入 源
		if (src_i[1])
			f_clzb2 = 2'b00;
		else if (src_i[0])
			f_clzb2 = 2'b01;
		else
			f_clzb2 = 2'b10;
	endfunction
	function [2:0] f_clzb4;
		input reg [3:0] src_i;  // 输入 源
		reg [1:0] hi;
		reg [1:0] lo;
		begin
			hi = f_clzb2(src_i[3:2]);
			lo = f_clzb2(src_i[1:0]);
			if ((hi[1] == 1'b1) & (lo[1] == 1'b1))
				f_clzb4 = 3'b100;
			else if (hi[1] == 1'b0)
				f_clzb4 = {1'b0, hi};
			else
				f_clzb4 = {2'b01, lo[0]};
		end
	endfunction
	function [3:0] f_clzb8;
		input reg [7:0] src_i;  // 输入 源
		reg [2:0] hi;
		reg [2:0] lo;
		begin
			hi = f_clzb4(src_i[7:4]);
			lo = f_clzb4(src_i[3:0]);
			if ((hi[2] == 1'b1) & (lo[2] == 1'b1))
				f_clzb8 = 4'b1000;
			else if (hi[2] == 1'b0)
				f_clzb8 = {1'b0, hi};
			else
				f_clzb8 = {2'b01, lo[1:0]};
		end
	endfunction
	function [4:0] f_clzb16;
		input reg [15:0] src_i;  // 输入 源
		reg [3:0] hi;
		reg [3:0] lo;
		begin
			hi = f_clzb8(src_i[15:8]);
			lo = f_clzb8(src_i[7:0]);
			if ((hi[3] == 1'b1) & (lo[3] == 1'b1))
				f_clzb16 = 5'b10000;
			else if (hi[3] == 1'b0)
				f_clzb16 = {1'b0, hi};
			else
				f_clzb16 = {2'b01, lo[2:0]};
		end
	endfunction
	function [5:0] f_clzb32;
		input reg [31:0] src_i;  // 输入 源
		reg [4:0] hi;
		reg [4:0] lo;
		begin
			hi = f_clzb16(src_i[31:16]);
			lo = f_clzb16(src_i[15:0]);
			if ((hi[4] == 1'b1) & (lo[4] == 1'b1))
				f_clzb32 = 6'b100000;
			else if (hi[4] == 1'b0)
				f_clzb32 = {1'b0, hi};
			else
				f_clzb32 = {2'b01, lo[3:0]};
		end
	endfunction
	generate
		if (WIDTH == 32) begin : genblk1
			assign cnt_o = f_clzb32(source);
		end
		else if (WIDTH == 16) begin : genblk1
			assign cnt_o = f_clzb16(source);
		end
		else if (WIDTH == 8) begin : genblk1
			assign cnt_o = f_clzb8(source);
		end
		else if (WIDTH == 4) begin : genblk1
			assign cnt_o = f_clzb4(source);
		end
		else if (WIDTH == 2) begin : genblk1
			assign cnt_o = f_clzb2(source);
		end
		else begin : genblk1
			initial $display("Error [elaboration] work/clean.sv:16153:7 - clz.genblk1\n msg: ", "clz module does not this WIDTH=%d.\n", WIDTH);
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
