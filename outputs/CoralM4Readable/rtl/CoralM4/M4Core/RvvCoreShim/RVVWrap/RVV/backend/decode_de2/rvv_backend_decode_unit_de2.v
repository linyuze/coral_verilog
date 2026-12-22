// 原始实现  hdl/verilog/rvv/design/rvv_backend_decode_unit_de2.sv
// 直接子实例  rvv_backend_decode_unit_lsu_de2 ×1   rvv_backend_decode_unit_ari_de2 ×1
// CoralNPU M4 | rvv_backend_decode_unit_de2 | SV → Verilog
module rvv_backend_decode_unit_de2 (
	lcmd_valid,
	lcmd,
	uop_index_remain,
	uop_valid,
	uop
);
	reg _sv2v_0;
	input wire lcmd_valid;
	input wire [198:0] lcmd;
	input wire [4:0] uop_index_remain;
	output reg [5:0] uop_valid;
	output reg [1205:0] uop;
	wire valid_ari;
	wire valid_lsu;
	wire [5:0] uop_valid_ari;
	wire [1205:0] uop_ari;
	wire [5:0] uop_valid_lsu;
	wire [1205:0] uop_lsu;
	assign valid_lsu = lcmd_valid & ((lcmd[162-:2] == 2'd0) | (lcmd[162-:2] == 2'd1));
	assign valid_ari = lcmd_valid & (lcmd[162-:2] == 2'd2);
	rvv_backend_decode_unit_lsu_de2 u_lsu_decode_de2(
		.lcmd_valid(valid_lsu),
		.lcmd(lcmd),
		.uop_index_remain(uop_index_remain),
		.uop_valid(uop_valid_lsu),
		.uop(uop_lsu)
	);
	rvv_backend_decode_unit_ari_de2 u_ari_decode_de2(
		.lcmd_valid(valid_ari),
		.lcmd(lcmd),
		.uop_index_remain(uop_index_remain),
		.uop_valid(uop_valid_ari),
		.uop(uop_ari)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		uop_valid = 'b0;
		uop = 'b0;
		case (1'b1)
			valid_lsu: begin
				uop_valid = uop_valid_lsu;
				uop = uop_lsu;
			end
			valid_ari: begin
				uop_valid = uop_valid_ari;
				uop = uop_ari;
			end
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
