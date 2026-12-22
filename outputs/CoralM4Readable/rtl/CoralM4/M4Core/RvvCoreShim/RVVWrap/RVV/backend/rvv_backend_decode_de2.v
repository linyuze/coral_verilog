// 原始实现  hdl/verilog/rvv/design/rvv_backend_decode_de2.sv
// 直接子实例  rvv_backend_decode_unit_de2 ×2   rvv_backend_decode_ctrl ×1
// CoralNPU M4 | rvv_backend_decode_de2 | SV → Verilog
module rvv_backend_decode_de2 (
	clk_i,
	rst_n_i,
	lcmd_valid_i,
	lcmd_i,
	pop_o,
	push_o,
	uop_o,
	uq_ready_i,
	trap_flush_rvv_i
);
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [3'd2 - 1:0] lcmd_valid_i;  // 输入 lcmd 有效
	input wire [(3'd2 * 199) - 1:0] lcmd_i;  // 输入 lcmd
	output wire [3'd2 - 1:0] pop_o;  // 输出 pop
	output wire [5:0] push_o;  // 输出 push
	output wire [1205:0] uop_o;  // 输出 uop
	input wire [5:0] uq_ready_i;  // 输入 uq 就绪
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	wire [(3'd2 * 6) - 1:0] de_uop_valid;
	wire [((3'd2 * 6) * 201) - 1:0] de_uop;
	wire [4:0] uop_index_remain;
	genvar _gv_i_34;
	rvv_backend_decode_unit_de2 u_decode_unit0_de2(
		.lcmd_valid_i(lcmd_valid_i[0]),
		.lcmd_i(lcmd_i[0+:199]),
		.uop_index_remain_i(uop_index_remain),
		.uop_valid_o(de_uop_valid[0+:6]),
		.uop_o(de_uop[0+:1206])
	);
	generate
		for (_gv_i_34 = 1; _gv_i_34 < 3'd2; _gv_i_34 = _gv_i_34 + 1) begin : DECODE_UNIT
			localparam i = _gv_i_34;
			rvv_backend_decode_unit_de2 u_decode_unit_de2(
				.lcmd_valid_i(lcmd_valid_i[i]),
				.lcmd_i(lcmd_i[i * 199+:199]),
				.uop_index_remain_i({5 {1'b0}}),
				.uop_valid_o(de_uop_valid[i * 6+:6]),
				.uop_o(de_uop[201 * (i * 6)+:1206])
			);
		end
	endgenerate
	rvv_backend_decode_ctrl u_decode_ctrl(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.de_uop_valid_i(de_uop_valid),
		.de_uop_i(de_uop),
		.uop_index_remain_o(uop_index_remain),
		.pop_o(pop_o),
		.push_o(push_o),
		.uop_o(uop_o),
		.uq_ready_i(uq_ready_i),
		.trap_flush_rvv_i(trap_flush_rvv_i)
	);
endmodule
