// 原始实现  hdl/verilog/rvv/design/rvv_backend_decode_de2.sv
// 直接子实例  rvv_backend_decode_unit_de2 ×2   rvv_backend_decode_ctrl ×1
// CoralNPU M4 | rvv_backend_decode_de2 | SV → Verilog
module rvv_backend_decode_de2 (
	clk,
	rst_n,
	lcmd_valid,
	lcmd,
	pop,
	push,
	uop,
	uq_ready,
	trap_flush_rvv
);
	input wire clk;
	input wire rst_n;
	input wire [3'd2 - 1:0] lcmd_valid;
	input wire [(3'd2 * 199) - 1:0] lcmd;
	output wire [3'd2 - 1:0] pop;
	output wire [5:0] push;
	output wire [1205:0] uop;
	input wire [5:0] uq_ready;
	input wire trap_flush_rvv;
	wire [(3'd2 * 6) - 1:0] de_uop_valid;
	wire [((3'd2 * 6) * 201) - 1:0] de_uop;
	wire [4:0] uop_index_remain;
	genvar _gv_i_34;
	rvv_backend_decode_unit_de2 u_decode_unit0_de2(
		.lcmd_valid(lcmd_valid[0]),
		.lcmd(lcmd[0+:199]),
		.uop_index_remain(uop_index_remain),
		.uop_valid(de_uop_valid[0+:6]),
		.uop(de_uop[0+:1206])
	);
	generate
		for (_gv_i_34 = 1; _gv_i_34 < 3'd2; _gv_i_34 = _gv_i_34 + 1) begin : DECODE_UNIT
			localparam i = _gv_i_34;
			rvv_backend_decode_unit_de2 u_decode_unit_de2(
				.lcmd_valid(lcmd_valid[i]),
				.lcmd(lcmd[i * 199+:199]),
				.uop_index_remain({5 {1'b0}}),
				.uop_valid(de_uop_valid[i * 6+:6]),
				.uop(de_uop[201 * (i * 6)+:1206])
			);
		end
	endgenerate
	rvv_backend_decode_ctrl u_decode_ctrl(
		.clk(clk),
		.rst_n(rst_n),
		.de_uop_valid(de_uop_valid),
		.de_uop(de_uop),
		.uop_index_remain(uop_index_remain),
		.pop(pop),
		.push(push),
		.uop(uop),
		.uq_ready(uq_ready),
		.trap_flush_rvv(trap_flush_rvv)
	);
endmodule
