// 原始实现  hdl/verilog/rvv/design/rvv_backend_alu_unit_mask_viota.sv
// 直接子实例  rvv_backend_alu_unit_mask_viota7 ×1   rvv_backend_alu_unit_mask_viota4 ×1
// CoralNPU M4 | rvv_backend_alu_unit_mask_viota32 | SV → Verilog
module rvv_backend_alu_unit_mask_viota32 (
	source,
	result_viota32
);
	input wire [31:0] source;
	output wire [191:0] result_viota32;
	wire [83:0] result_viota7;
	wire [20:0] sum_20to14;
	wire [20:0] carry_20to14;
	wire [20:0] sum_27to21;
	wire [20:0] carry_27to21;
	wire [20:0] cout_27to21;
	wire [11:0] result_viota4;
	wire [11:0] sum_31to28;
	wire [11:0] carry_31to28;
	wire [11:0] cout_31to28;
	genvar _gv_j_9;
	generate
		for (_gv_j_9 = 0; _gv_j_9 < 4; _gv_j_9 = _gv_j_9 + 1) begin : GET_VIOTA7_FOR_27_0_BIT
			localparam j = _gv_j_9;
			rvv_backend_alu_unit_mask_viota7 u_viota7(
				.source(source[j * 7+:7]),
				.result_viota7(result_viota7[3 * (j * 7)+:21])
			);
		end
	endgenerate
	rvv_backend_alu_unit_mask_viota4 u_viota4(
		.source(source[31:28]),
		.result_viota4(result_viota4)
	);
	function automatic [5:0] sv2v_cast_6;
		input reg [5:0] inp;
		sv2v_cast_6 = inp;
	endfunction
	generate
		for (_gv_j_9 = 0; _gv_j_9 < 7; _gv_j_9 = _gv_j_9 + 1) begin : GET_VIOTA32_27_0
			localparam j = _gv_j_9;
			assign result_viota32[j * 6+:6] = sv2v_cast_6(result_viota7[(0 + j) * 3+:3]);
			assign result_viota32[(j + 7) * 6+:6] = sv2v_cast_6(result_viota7[(7 + j) * 3+:3]) + sv2v_cast_6(result_viota7[18+:3]);
			assign result_viota32[(j + 14) * 6+:6] = sv2v_cast_6(sum_20to14[j * 3+:3]) + sv2v_cast_6({carry_20to14[j * 3+:3], 1'b0});
			assign result_viota32[(j + 21) * 6+:6] = sv2v_cast_6(sum_27to21[j * 3+:3]) + sv2v_cast_6({{1'b0, carry_27to21[j * 3+:3]} + sv2v_cast_6({1'b0, cout_27to21[j * 3+:3]}), 1'b0});
			compressor_3_2 #(.WIDTH(3)) viota32_20to14(
				.src1(result_viota7[18+:3]),
				.src2(result_viota7[39+:3]),
				.src3(result_viota7[(14 + j) * 3+:3]),
				.result_sum(sum_20to14[j * 3+:3]),
				.result_carry(carry_20to14[j * 3+:3])
			);
			localparam signed [31:0] sv2v_uu_viota32_27to21_WIDTH = 3;
			localparam [2:0] sv2v_uu_viota32_27to21_ext_cin_0 = 1'sb0;
			compressor_4_2 #(.WIDTH(3)) viota32_27to21(
				.src1(result_viota7[18+:3]),
				.src2(result_viota7[39+:3]),
				.src3(result_viota7[60+:3]),
				.src4(result_viota7[(21 + j) * 3+:3]),
				.cin(sv2v_uu_viota32_27to21_ext_cin_0),
				.result_sum(sum_27to21[j * 3+:3]),
				.result_carry(carry_27to21[j * 3+:3]),
				.result_cout(cout_27to21[j * 3+:3])
			);
		end
		for (_gv_j_9 = 0; _gv_j_9 < 4; _gv_j_9 = _gv_j_9 + 1) begin : GET_VIOTA32_31_28
			localparam j = _gv_j_9;
			assign result_viota32[(j + 28) * 6+:6] = sv2v_cast_6(sum_31to28[j * 3+:3]) + sv2v_cast_6({{1'b0, carry_31to28[j * 3+:3]} + sv2v_cast_6({1'b0, cout_31to28[j * 3+:3]}), 1'b0});
			compressor_4_2 #(.WIDTH(3)) viota32_31to28(
				.src1(result_viota7[18+:3]),
				.src2(result_viota7[39+:3]),
				.src3(result_viota7[60+:3]),
				.src4(result_viota7[81+:3]),
				.cin(result_viota4[j * 3+:3]),
				.result_sum(sum_31to28[j * 3+:3]),
				.result_carry(carry_31to28[j * 3+:3]),
				.result_cout(cout_31to28[j * 3+:3])
			);
		end
	endgenerate
endmodule
