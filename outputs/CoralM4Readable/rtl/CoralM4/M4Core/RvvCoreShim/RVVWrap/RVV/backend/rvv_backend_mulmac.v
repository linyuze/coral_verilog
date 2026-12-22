// 原始实现  hdl/verilog/rvv/design/rvv_backend_mulmac.sv
// 直接子实例  rvv_backend_mac_unit ×1
// CoralNPU M4 | rvv_backend_mulmac | SV → Verilog
module rvv_backend_mulmac (
	clk_i,
	rst_n_i,
	trap_flush_rvv_i,
	uop_valid_rs2ex_i,
	mac_uop_rs2ex_i,
	pop_o,
	res_valid_ex2rob_o,
	res_ex2rob_o,
	res_ready_rob2ex_i
);
	reg _sv2v_0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	input wire [1:0] uop_valid_rs2ex_i;  // 输入 uop 有效 rs ex
	input wire [877:0] mac_uop_rs2ex_i;  // 输入 mac uop rs ex
	output reg [1:0] pop_o;  // 输出 pop
	output wire [1:0] res_valid_ex2rob_o;  // 输出 res 有效 ex rob
	output wire [521:0] res_ex2rob_o;  // 输出 res ex rob
	input wire [1:0] res_ready_rob2ex_i;  // 输入 res 就绪 rob ex
	reg [1:0] mac_valid;
	reg [877:0] mac_uop;
	wire [1:0] mac_ready;
	wire [1:0] mac_pipe_vld_en;
	wire [1:0] mac_pipe_data_en;
	genvar _gv_i_45;
	assign mac_ready = ~res_valid_ex2rob_o | res_ready_rob2ex_i;
	always @(*) begin
		if (_sv2v_0)
			;
		case (mac_ready)
			2'b01: begin
				mac_valid[0] = uop_valid_rs2ex_i[0];
				mac_valid[1] = 'b0;
				mac_uop[0+:439] = mac_uop_rs2ex_i[0+:439];
				mac_uop[439+:439] = 'b0;
				pop_o[0] = uop_valid_rs2ex_i[0];
				pop_o[1] = 'b0;
			end
			2'b10: begin
				mac_valid[0] = 'b0;
				mac_valid[1] = uop_valid_rs2ex_i[0];
				mac_uop[0+:439] = 'b0;
				mac_uop[439+:439] = mac_uop_rs2ex_i[0+:439];
				pop_o[0] = uop_valid_rs2ex_i[0];
				pop_o[1] = 'b0;
			end
			2'b11: begin
				mac_valid[0] = uop_valid_rs2ex_i[0];
				mac_valid[1] = uop_valid_rs2ex_i[1];
				mac_uop[0+:439] = mac_uop_rs2ex_i[0+:439];
				mac_uop[439+:439] = mac_uop_rs2ex_i[439+:439];
				pop_o[0] = uop_valid_rs2ex_i[0];
				pop_o[1] = uop_valid_rs2ex_i[1];
			end
			default: begin
				mac_valid[0] = 'b0;
				mac_valid[1] = 'b0;
				mac_uop[0+:439] = 'b0;
				mac_uop[439+:439] = 'b0;
				pop_o[0] = 'b0;
				pop_o[1] = 'b0;
			end
		endcase
	end
	assign mac_pipe_vld_en = mac_valid | (res_valid_ex2rob_o & res_ready_rob2ex_i);
	assign mac_pipe_data_en = mac_valid;
	generate
		for (_gv_i_45 = 0; _gv_i_45 < 2; _gv_i_45 = _gv_i_45 + 1) begin : INST_MAC
			localparam i = _gv_i_45;
			rvv_backend_mac_unit u_mac(
				.mac2rob_uop_valid_o(res_valid_ex2rob_o[i]),
				.mac2rob_uop_data_o(res_ex2rob_o[i * 261+:261]),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i),
				.rs2mac_uop_valid_i(mac_valid[i]),
				.rs2mac_uop_data_i(mac_uop[i * 439+:439]),
				.mac_pipe_vld_en_i(mac_pipe_vld_en[i]),
				.mac_pipe_data_en_i(mac_pipe_data_en[i]),
				.trap_flush_rvv_i(trap_flush_rvv_i)
			);
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
