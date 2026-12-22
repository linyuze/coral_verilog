// 原始实现  hdl/verilog/rvv/design/rvv_backend_alu_unit.sv
// 直接子实例  7 个，按下方实例名查找
// CoralNPU M4 | rvv_backend_alu_unit | SV → Verilog
module rvv_backend_alu_unit (
	clk_i,
	rst_n_i,
	alu_uop_valid_i,
	alu_uop_i,
	pop_rs_o,
	result_valid_o,
	result_o,
	result_ready_i,
	trap_flush_rvv_i
);
	reg _sv2v_0;
	parameter CMP_SUPPORT = 1'b0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire alu_uop_valid_i;  // 输入 算术逻辑单元 uop 有效
	input wire [596:0] alu_uop_i;  // 输入 算术逻辑单元 uop
	output reg pop_rs_o;  // 输出 pop rs
	output reg result_valid_o;  // 输出 有效
	output reg [260:0] result_o;  // 输出 result
	input wire result_ready_i;  // 输入 就绪
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	wire result_valid_addsub_p0;
	wire [505:0] result_addsub_p0;
	wire result_valid_shift_p0;
	wire [260:0] result_shift_p0;
	wire result_valid_mask_p0;
	wire [260:0] result_mask_p0;
	wire result_valid_other_p0;
	wire [260:0] result_other_p0;
	wire result_valid_p1;
	wire [260:0] result_p1;
	reg alu_uop_valid_p1_en;
	reg alu_uop_valid_p1_in;
	wire alu_uop_valid_p1;
	reg alu_uop_p1_en;
	reg [505:0] alu_uop_p1_in;
	wire [505:0] alu_uop_p1;
	rvv_backend_alu_unit_addsub #(.CMP_SUPPORT(CMP_SUPPORT)) u_alu_addsub(
		.alu_uop_valid_i(alu_uop_valid_i),
		.alu_uop_i(alu_uop_i),
		.result_valid_o(result_valid_addsub_p0),
		.result_o(result_addsub_p0)
	);
	rvv_backend_alu_unit_shift u_alu_shift(
		.alu_uop_valid_i(alu_uop_valid_i),
		.alu_uop_i(alu_uop_i),
		.result_valid_o(result_valid_shift_p0),
		.result_o(result_shift_p0)
	);
	rvv_backend_alu_unit_mask u_alu_mask(
		.alu_uop_valid_i(alu_uop_valid_i),
		.alu_uop_i(alu_uop_i),
		.result_valid_o(result_valid_mask_p0),
		.result_o(result_mask_p0)
	);
	rvv_backend_alu_unit_other u_alu_other(
		.alu_uop_valid_i(alu_uop_valid_i),
		.alu_uop_i(alu_uop_i),
		.result_valid_o(result_valid_other_p0),
		.result_o(result_other_p0)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		case ({result_valid_p1, ((result_valid_addsub_p0 | result_valid_shift_p0) | result_valid_mask_p0) | result_valid_other_p0})
			2'b01: begin
				alu_uop_valid_p1_en = result_valid_addsub_p0;
				alu_uop_valid_p1_in = 1'b1;
				alu_uop_p1_en = result_valid_addsub_p0;
			end
			2'b11: begin
				alu_uop_valid_p1_en = 1'b0;
				alu_uop_valid_p1_in = 1'b1;
				alu_uop_p1_en = result_ready_i;
			end
			2'b10: begin
				alu_uop_valid_p1_en = result_ready_i;
				alu_uop_valid_p1_in = 1'b0;
				alu_uop_p1_en = 1'b0;
			end
			default: begin
				alu_uop_valid_p1_en = 1'b0;
				alu_uop_valid_p1_in = 1'b0;
				alu_uop_p1_en = 1'b0;
			end
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		alu_uop_p1_in = 'b0;
		case (1'b1)
			result_valid_addsub_p0: alu_uop_p1_in = result_addsub_p0;
			result_valid_shift_p0: begin
				alu_uop_p1_in[505-:32] = result_shift_p0[260-:32];
				alu_uop_p1_in[473-:4] = result_shift_p0[228-:4];
				alu_uop_p1_in[180-:128] = result_shift_p0[224-:128];
				alu_uop_p1_in[52] = result_shift_p0[96];
				alu_uop_p1_in[51-:16] = result_shift_p0[95-:16];
			end
			result_valid_other_p0: begin
				alu_uop_p1_in[505-:32] = result_other_p0[260-:32];
				alu_uop_p1_in[473-:4] = result_other_p0[228-:4];
				alu_uop_p1_in[180-:128] = result_other_p0[224-:128];
				alu_uop_p1_in[52] = result_other_p0[96];
				alu_uop_p1_in[51-:16] = result_other_p0[95-:16];
			end
			result_valid_mask_p0: begin
				alu_uop_p1_in[505-:32] = result_mask_p0[260-:32];
				alu_uop_p1_in[473-:4] = result_mask_p0[228-:4];
				alu_uop_p1_in[180-:128] = result_mask_p0[224-:128];
				alu_uop_p1_in[52] = result_mask_p0[96];
				alu_uop_p1_in[51-:16] = result_mask_p0[95-:16];
			end
		endcase
	end
	cdffr uop_valid_p1(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.c_i(trap_flush_rvv_i),
		.e_i(alu_uop_valid_p1_en),
		.d_i(alu_uop_valid_p1_in),
		.q_o(alu_uop_valid_p1)
	);
	edff_841C7 uop_p1(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(alu_uop_p1_en),
		.d_i(alu_uop_p1_in),
		.q_o(alu_uop_p1)
	);
	rvv_backend_alu_unit_execution_p1 #(.CMP_SUPPORT(CMP_SUPPORT)) u_alu_p1(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.alu_uop_valid_i(alu_uop_valid_p1),
		.alu_uop_i(alu_uop_p1),
		.result_valid_o(result_valid_p1),
		.result_o(result_p1),
		.trap_flush_rvv_i(trap_flush_rvv_i)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		case ({result_valid_p1, ((result_valid_addsub_p0 | result_valid_shift_p0) | result_valid_mask_p0) | result_valid_other_p0})
			2'b01:
				case (1'b1)
					result_valid_addsub_p0: begin
						result_valid_o = 'b0;
						result_o = 'b0;
						pop_rs_o = 1'b1;
					end
					result_valid_shift_p0: begin
						result_valid_o = 1'b1;
						result_o = result_shift_p0;
						pop_rs_o = result_ready_i;
					end
					result_valid_other_p0: begin
						result_valid_o = 1'b1;
						result_o = result_other_p0;
						pop_rs_o = result_ready_i;
					end
					result_valid_mask_p0: begin
						result_valid_o = 1'b1;
						result_o = result_mask_p0;
						pop_rs_o = result_ready_i;
					end
					default: begin
						result_valid_o = 'b0;
						result_o = 'b0;
						pop_rs_o = 'b0;
					end
				endcase
			2'b10: begin
				result_valid_o = 1'b1;
				result_o = result_p1;
				pop_rs_o = 'b0;
			end
			2'b11: begin
				result_valid_o = 1'b1;
				result_o = result_p1;
				pop_rs_o = result_ready_i;
			end
			default: begin
				result_valid_o = 'b0;
				result_o = 'b0;
				pop_rs_o = 'b0;
			end
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
