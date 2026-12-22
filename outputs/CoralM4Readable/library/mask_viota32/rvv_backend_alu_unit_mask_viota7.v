// 原始实现  hdl/verilog/rvv/design/rvv_backend_alu_unit_mask_viota.sv
// 直接子实例  rvv_backend_alu_unit_mask_viota4 ×1
// CoralNPU M4 | rvv_backend_alu_unit_mask_viota7 | SV → Verilog
module rvv_backend_alu_unit_mask_viota7 (
	source,
	result_viota7
);
	reg _sv2v_0;
	input wire [6:0] source;
	output reg [20:0] result_viota7;
	wire [11:0] result_viota4;
	rvv_backend_alu_unit_mask_viota4 u_viota4(
		.source(source[3:0]),
		.result_viota4(result_viota4)
	);
	wire [12:1] sv2v_tmp_D70F3;
	assign sv2v_tmp_D70F3 = result_viota4;
	always @(*) result_viota7[0+:12] = sv2v_tmp_D70F3;
	always @(*) begin
		if (_sv2v_0)
			;
		case (source[4])
			1'b0: result_viota7[12+:3] = result_viota4[9+:3];
			1'b1: result_viota7[12+:3] = result_viota4[9+:3] + 1'b1;
			default: result_viota7[12+:3] = result_viota4[9+:3];
		endcase
		case (source[5:4])
			2'b00: result_viota7[15+:3] = result_viota4[9+:3];
			2'b01, 2'b10: result_viota7[15+:3] = result_viota4[9+:3] + 1'b1;
			2'b11: result_viota7[15+:3] = result_viota4[9+:3] + 2'd2;
			default: result_viota7[15+:3] = result_viota4[9+:3];
		endcase
		case (source[6:4])
			3'b000: result_viota7[18+:3] = result_viota4[9+:3];
			3'b001, 3'b010, 3'b100: result_viota7[18+:3] = result_viota4[9+:3] + 1'b1;
			3'b011, 3'b101, 3'b110: result_viota7[18+:3] = result_viota4[9+:3] + 2'd2;
			3'b111: result_viota7[18+:3] = result_viota4[9+:3] + 2'd3;
			default: result_viota7[18+:3] = result_viota4[9+:3];
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
