// 原始实现  hdl/verilog/rvv/design/rvv_backend_alu.sv
// 直接子实例  rvv_backend_alu_unit ×2
// CoralNPU M4 | rvv_backend_alu | SV → Verilog
module rvv_backend_alu (
	clk,
	rst_n,
	pop,
	uop_valid,
	uop,
	result_valid,
	result,
	result_ready,
	trap_flush_rvv
);
	reg _sv2v_0;
	input wire clk;
	input wire rst_n;
	output reg [1:0] pop;
	input wire [1:0] uop_valid;
	input wire [1193:0] uop;
	output wire [1:0] result_valid;
	output wire [521:0] result;
	input wire [1:0] result_ready;
	input wire trap_flush_rvv;
	reg [1:0] alu_valid;
	reg [1193:0] alu_uop;
	wire [1:0] alu_pop;
	genvar _gv_i_32;
	always @(*) begin
		if (_sv2v_0)
			;
		case (result_ready)
			2'b01: begin
				alu_valid[0] = uop_valid[0];
				alu_valid[1] = 'b0;
				alu_uop[0+:597] = uop[0+:597];
				alu_uop[597+:597] = 'b0;
				pop[0] = alu_pop[0];
				pop[1] = 'b0;
			end
			2'b10: begin
				alu_valid[0] = 'b0;
				alu_valid[1] = uop_valid[0] & !uop[551];
				alu_uop[0+:597] = 'b0;
				alu_uop[597+:597] = uop[0+:597];
				pop[0] = alu_pop[1];
				pop[1] = 'b0;
			end
			2'b11: begin
				alu_valid[0] = uop_valid[0];
				alu_valid[1] = uop_valid[1] & !uop[1148];
				alu_uop[0+:597] = uop[0+:597];
				alu_uop[597+:597] = uop[597+:597];
				pop[0] = alu_pop[0];
				pop[1] = alu_pop[1];
			end
			default: begin
				alu_valid[0] = 'b0;
				alu_valid[1] = 'b0;
				alu_uop[0+:597] = 'b0;
				alu_uop[597+:597] = 'b0;
				pop[0] = 'b0;
				pop[1] = 'b0;
			end
		endcase
	end
	rvv_backend_alu_unit #(.CMP_SUPPORT(1'b1)) u_alu_cmp_unit(
		.clk(clk),
		.rst_n(rst_n),
		.alu_uop_valid(alu_valid[0]),
		.alu_uop(alu_uop[0+:597]),
		.result_ready(result_ready[0]),
		.pop_rs(alu_pop[0]),
		.result_valid(result_valid[0]),
		.result(result[0+:261]),
		.trap_flush_rvv(trap_flush_rvv)
	);
	generate
		for (_gv_i_32 = 1; _gv_i_32 < 2; _gv_i_32 = _gv_i_32 + 1) begin : ALU_UNIT
			localparam i = _gv_i_32;
			rvv_backend_alu_unit u_alu_unit(
				.clk(clk),
				.rst_n(rst_n),
				.alu_uop_valid(alu_valid[i]),
				.alu_uop(alu_uop[i * 597+:597]),
				.result_ready(result_ready[i]),
				.pop_rs(alu_pop[i]),
				.result_valid(result_valid[i]),
				.result(result[i * 261+:261]),
				.trap_flush_rvv(trap_flush_rvv)
			);
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
