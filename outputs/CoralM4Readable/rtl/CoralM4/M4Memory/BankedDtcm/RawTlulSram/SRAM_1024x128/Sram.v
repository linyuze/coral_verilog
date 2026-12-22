// 128 位读写，16 个独立字节使能。读地址在使能且非写入时锁存，下一拍读数据有效。
// CoralNPU M4 | Sram | SV → Verilog
module Sram (
	clock,
	enable,
	write,
	addr,
	wdata,
	wmask,
	rdata,
	rvalid
);
	parameter NUM_ENTRIES = 128;
	parameter GLOBAL_BASE_ADDR = 0;
	input clock;
	input enable;
	input write;
	input [$clog2(NUM_ENTRIES) - 1:0] addr;
	input [127:0] wdata;
	input [15:0] wmask;
	output wire [127:0] rdata;
	output wire rvalid;
	localparam SRAM_WIDTH_BYTES = 16;
	localparam ADDR_WIDTH = $clog2(NUM_ENTRIES);
	reg rvalid_reg;
	always @(posedge clock) rvalid_reg <= enable;
	assign rvalid = rvalid_reg;
	(* ram_style = "ultra" *) reg [127:0] mem [0:NUM_ENTRIES - 1];
	reg [ADDR_WIDTH - 1:0] raddr;
	assign rdata = mem[raddr];
	always @(posedge clock) begin
		begin : mem_write
			integer i;
			for (i = 0; i < 16; i = i + 1)
				if ((enable & write) & wmask[i])
					mem[addr][i * 8+:8] <= wdata[8 * i+:8];
		end
		if (enable & ~write)
			raddr <= addr;
	end
endmodule
