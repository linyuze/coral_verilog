// 128 位读写，16 个独立字节使能。读地址在使能且非写入时锁存，下一拍读数据有效。
// CoralNPU M4 | Sram | SV → Verilog
module Sram (
	clock_i,
	enable_i,
	write_i,
	addr_i,
	wdata_i,
	wmask_i,
	rdata_o,
	rvalid_o
);
	parameter NUM_ENTRIES = 128;
	parameter GLOBAL_BASE_ADDR = 0;
	input clock_i;  // 输入 时钟
	input enable_i;  // 输入 使能
	input write_i;  // 输入 写
	input [$clog2(NUM_ENTRIES) - 1:0] addr_i;  // 输入 地址
	input [127:0] wdata_i;  // 输入 wdata
	input [15:0] wmask_i;  // 输入 wmask
	output wire [127:0] rdata_o;  // 输出 rdata
	output wire rvalid_o;  // 输出 rvalid
	localparam SRAM_WIDTH_BYTES = 16;
	localparam ADDR_WIDTH = $clog2(NUM_ENTRIES);
	reg rvalid_reg;
	always @(posedge clock_i) rvalid_reg <= enable_i;
	assign rvalid_o = rvalid_reg;
	(* ram_style = "ultra" *) reg [127:0] mem [0:NUM_ENTRIES - 1];
	reg [ADDR_WIDTH - 1:0] raddr;
	assign rdata_o = mem[raddr];
	always @(posedge clock_i) begin
		begin : mem_write
			integer i;
			for (i = 0; i < 16; i = i + 1)
				if ((enable_i & write_i) & wmask_i[i])
					mem[addr_i][i * 8+:8] <= wdata_i[8 * i+:8];
		end
		if (enable_i & ~write_i)
			raddr <= addr_i;
	end
endmodule
