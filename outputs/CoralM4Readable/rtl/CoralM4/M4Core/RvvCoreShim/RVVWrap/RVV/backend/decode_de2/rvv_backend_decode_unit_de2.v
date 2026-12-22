// 原始实现  hdl/verilog/rvv/design/rvv_backend_decode_unit_de2.sv
// 直接子实例  rvv_backend_decode_unit_lsu_de2 ×1   rvv_backend_decode_unit_ari_de2 ×1
// CoralNPU M4 | rvv_backend_decode_unit_de2 | SV → Verilog
module rvv_backend_decode_unit_de2 (
	lcmd_valid_i,
	lcmd_i,
	uop_index_remain_i,
	uop_valid_o,
	uop_o
);
	reg _sv2v_0;
	input wire lcmd_valid_i;  // 输入 lcmd 有效
	input wire [198:0] lcmd_i;  // 输入 lcmd
	input wire [4:0] uop_index_remain_i;  // 输入 uop 索引
	output reg [5:0] uop_valid_o;  // 输出 uop 有效
	output reg [1205:0] uop_o;  // 输出 uop
	wire valid_ari;
	wire valid_lsu;
	wire [5:0] uop_valid_ari;
	wire [1205:0] uop_ari;
	wire [5:0] uop_valid_lsu;
	wire [1205:0] uop_lsu;
	assign valid_lsu = lcmd_valid_i & ((lcmd_i[162-:2] == 2'd0) | (lcmd_i[162-:2] == 2'd1));
	assign valid_ari = lcmd_valid_i & (lcmd_i[162-:2] == 2'd2);
	rvv_backend_decode_unit_lsu_de2 u_lsu_decode_de2(
		.lcmd_valid_i(valid_lsu),
		.lcmd_i(lcmd_i),
		.uop_index_remain_i(uop_index_remain_i),
		.uop_valid_o(uop_valid_lsu),
		.uop_o(uop_lsu)
	);
	rvv_backend_decode_unit_ari_de2 u_ari_decode_de2(
		.lcmd_valid_i(valid_ari),
		.lcmd_i(lcmd_i),
		.uop_index_remain_i(uop_index_remain_i),
		.uop_valid_o(uop_valid_ari),
		.uop_o(uop_ari)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		uop_valid_o = 'b0;
		uop_o = 'b0;
		case (1'b1)
			valid_lsu: begin
				uop_valid_o = uop_valid_lsu;
				uop_o = uop_lsu;
			end
			valid_ari: begin
				uop_valid_o = uop_valid_ari;
				uop_o = uop_ari;
			end
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
