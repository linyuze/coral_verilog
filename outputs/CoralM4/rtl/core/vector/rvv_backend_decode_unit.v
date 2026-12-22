// 原始实现  hdl/verilog/rvv/design/rvv_backend_decode_unit.sv
// 直接子实例  rvv_backend_decode_unit_lsu ×1   rvv_backend_decode_unit_ari ×1
// CoralNPU M4 | rvv_backend_decode_unit | SV → Verilog
module rvv_backend_decode_unit (
	inst_valid,
	inst,
	lcmd_valid,
	lcmd
);
	reg _sv2v_0;
	input wire inst_valid;
	input wire [147:0] inst;
	output reg lcmd_valid;
	output reg [198:0] lcmd;
	wire valid_ari;
	wire valid_lsu;
	wire lcmd_valid_ari;
	wire [198:0] lcmd_ari;
	wire lcmd_valid_lsu;
	wire [198:0] lcmd_lsu;
	assign valid_lsu = inst_valid & ((inst[111-:2] == 2'd0) | (inst[111-:2] == 2'd1));
	assign valid_ari = inst_valid & (inst[111-:2] == 2'd2);
	rvv_backend_decode_unit_lsu u_lsu_decode(
		.inst_valid(valid_lsu),
		.inst(inst),
		.lcmd_valid(lcmd_valid_lsu),
		.lcmd(lcmd_lsu)
	);
	rvv_backend_decode_unit_ari u_ari_decode(
		.inst_valid(valid_ari),
		.inst(inst),
		.lcmd_valid(lcmd_valid_ari),
		.lcmd(lcmd_ari)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		lcmd_valid = 'b0;
		lcmd = 'b0;
		case (1'b1)
			valid_lsu: begin
				lcmd_valid = lcmd_valid_lsu;
				lcmd = lcmd_lsu;
			end
			valid_ari: begin
				lcmd_valid = lcmd_valid_ari;
				lcmd = lcmd_ari;
			end
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
