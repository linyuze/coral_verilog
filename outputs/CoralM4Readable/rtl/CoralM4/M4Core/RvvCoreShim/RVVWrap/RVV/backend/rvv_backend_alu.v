// 原始实现  hdl/verilog/rvv/design/rvv_backend_alu.sv
// 直接子实例  rvv_backend_alu_unit ×2
// CoralNPU M4 | rvv_backend_alu | SV → Verilog
module rvv_backend_alu (
	clk_i,
	rst_n_i,
	pop_o,
	uop_valid_i,
	uop_i,
	result_valid_o,
	result_o,
	result_ready_i,
	trap_flush_rvv_i
);
	reg _sv2v_0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	output reg [1:0] pop_o;  // 输出 pop
	input wire [1:0] uop_valid_i;  // 输入 uop 有效
	input wire [1193:0] uop_i;  // 输入 uop
	output wire [1:0] result_valid_o;  // 输出 有效
	output wire [521:0] result_o;  // 输出 result
	input wire [1:0] result_ready_i;  // 输入 就绪
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	reg [1:0] alu_valid;
	reg [1193:0] alu_uop;
	wire [1:0] alu_pop;
	genvar _gv_i_32;
	always @(*) begin
		if (_sv2v_0)
			;
		case (result_ready_i)
			2'b01: begin
				alu_valid[0] = uop_valid_i[0];
				alu_valid[1] = 'b0;
				alu_uop[0+:597] = uop_i[0+:597];
				alu_uop[597+:597] = 'b0;
				pop_o[0] = alu_pop[0];
				pop_o[1] = 'b0;
			end
			2'b10: begin
				alu_valid[0] = 'b0;
				alu_valid[1] = uop_valid_i[0] & !uop_i[551];
				alu_uop[0+:597] = 'b0;
				alu_uop[597+:597] = uop_i[0+:597];
				pop_o[0] = alu_pop[1];
				pop_o[1] = 'b0;
			end
			2'b11: begin
				alu_valid[0] = uop_valid_i[0];
				alu_valid[1] = uop_valid_i[1] & !uop_i[1148];
				alu_uop[0+:597] = uop_i[0+:597];
				alu_uop[597+:597] = uop_i[597+:597];
				pop_o[0] = alu_pop[0];
				pop_o[1] = alu_pop[1];
			end
			default: begin
				alu_valid[0] = 'b0;
				alu_valid[1] = 'b0;
				alu_uop[0+:597] = 'b0;
				alu_uop[597+:597] = 'b0;
				pop_o[0] = 'b0;
				pop_o[1] = 'b0;
			end
		endcase
	end
	rvv_backend_alu_unit #(.CMP_SUPPORT(1'b1)) u_alu_cmp_unit(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.alu_uop_valid_i(alu_valid[0]),
		.alu_uop_i(alu_uop[0+:597]),
		.result_ready_i(result_ready_i[0]),
		.pop_rs_o(alu_pop[0]),
		.result_valid_o(result_valid_o[0]),
		.result_o(result_o[0+:261]),
		.trap_flush_rvv_i(trap_flush_rvv_i)
	);
	generate
		for (_gv_i_32 = 1; _gv_i_32 < 2; _gv_i_32 = _gv_i_32 + 1) begin : ALU_UNIT
			localparam i = _gv_i_32;
			rvv_backend_alu_unit u_alu_unit(
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.alu_uop_valid_i(alu_valid[i]),
				.alu_uop_i(alu_uop[i * 597+:597]),
				.result_ready_i(result_ready_i[i]),
				.pop_rs_o(alu_pop[i]),
				.result_valid_o(result_valid_o[i]),
				.result_o(result_o[i * 261+:261]),
				.trap_flush_rvv_i(trap_flush_rvv_i)
			);
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
