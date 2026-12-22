// 原始实现  hdl/verilog/rvv/design/rvv_backend_alu_unit_mask_viota.sv
// CoralNPU M4 | rvv_backend_alu_unit_mask_viota4 | SV → Verilog
module rvv_backend_alu_unit_mask_viota4 (
	source,
	result_viota4
);
	reg _sv2v_0;
	input wire [3:0] source;
	output reg [11:0] result_viota4;
	always @(*) begin
		if (_sv2v_0)
			;
		case (source[0])
			1'b0: result_viota4[0+:3] = 3'd0;
			1'b1: result_viota4[0+:3] = 3'd1;
			default: result_viota4[0+:3] = 3'd0;
		endcase
		case (source[1:0])
			2'b00: result_viota4[3+:3] = 3'd0;
			2'b01, 2'b10: result_viota4[3+:3] = 3'd1;
			2'b11: result_viota4[3+:3] = 3'd2;
			default: result_viota4[3+:3] = 3'd0;
		endcase
		case (source[2:0])
			3'b000: result_viota4[6+:3] = 3'd0;
			3'b001, 3'b010, 3'b100: result_viota4[6+:3] = 3'd1;
			3'b011, 3'b101, 3'b110: result_viota4[6+:3] = 3'd2;
			3'b111: result_viota4[6+:3] = 3'd3;
			default: result_viota4[6+:3] = 3'd0;
		endcase
		case (source)
			4'b0000: result_viota4[9+:3] = 3'd0;
			4'b0001, 4'b0010, 4'b0100, 4'b1000: result_viota4[9+:3] = 3'd1;
			4'b0011, 4'b0101, 4'b1001, 4'b0110, 4'b1010, 4'b1100: result_viota4[9+:3] = 3'd2;
			4'b0111, 4'b1011, 4'b1101, 4'b1110: result_viota4[9+:3] = 3'd3;
			4'b1111: result_viota4[9+:3] = 3'd4;
			default: result_viota4[9+:3] = 3'd0;
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
