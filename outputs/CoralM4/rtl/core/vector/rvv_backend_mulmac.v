// 原始实现  hdl/verilog/rvv/design/rvv_backend_mulmac.sv
// 直接子实例  rvv_backend_mac_unit ×1
// CoralNPU M4 | rvv_backend_mulmac | SV → Verilog
module rvv_backend_mulmac (
	clk,
	rst_n,
	trap_flush_rvv,
	uop_valid_rs2ex,
	mac_uop_rs2ex,
	pop,
	res_valid_ex2rob,
	res_ex2rob,
	res_ready_rob2ex
);
	reg _sv2v_0;
	input wire clk;
	input wire rst_n;
	input wire trap_flush_rvv;
	input wire [1:0] uop_valid_rs2ex;
	input wire [877:0] mac_uop_rs2ex;
	output reg [1:0] pop;
	output wire [1:0] res_valid_ex2rob;
	output wire [521:0] res_ex2rob;
	input wire [1:0] res_ready_rob2ex;
	reg [1:0] mac_valid;
	reg [877:0] mac_uop;
	wire [1:0] mac_ready;
	wire [1:0] mac_pipe_vld_en;
	wire [1:0] mac_pipe_data_en;
	genvar _gv_i_45;
	assign mac_ready = ~res_valid_ex2rob | res_ready_rob2ex;
	always @(*) begin
		if (_sv2v_0)
			;
		case (mac_ready)
			2'b01: begin
				mac_valid[0] = uop_valid_rs2ex[0];
				mac_valid[1] = 'b0;
				mac_uop[0+:439] = mac_uop_rs2ex[0+:439];
				mac_uop[439+:439] = 'b0;
				pop[0] = uop_valid_rs2ex[0];
				pop[1] = 'b0;
			end
			2'b10: begin
				mac_valid[0] = 'b0;
				mac_valid[1] = uop_valid_rs2ex[0];
				mac_uop[0+:439] = 'b0;
				mac_uop[439+:439] = mac_uop_rs2ex[0+:439];
				pop[0] = uop_valid_rs2ex[0];
				pop[1] = 'b0;
			end
			2'b11: begin
				mac_valid[0] = uop_valid_rs2ex[0];
				mac_valid[1] = uop_valid_rs2ex[1];
				mac_uop[0+:439] = mac_uop_rs2ex[0+:439];
				mac_uop[439+:439] = mac_uop_rs2ex[439+:439];
				pop[0] = uop_valid_rs2ex[0];
				pop[1] = uop_valid_rs2ex[1];
			end
			default: begin
				mac_valid[0] = 'b0;
				mac_valid[1] = 'b0;
				mac_uop[0+:439] = 'b0;
				mac_uop[439+:439] = 'b0;
				pop[0] = 'b0;
				pop[1] = 'b0;
			end
		endcase
	end
	assign mac_pipe_vld_en = mac_valid | (res_valid_ex2rob & res_ready_rob2ex);
	assign mac_pipe_data_en = mac_valid;
	generate
		for (_gv_i_45 = 0; _gv_i_45 < 2; _gv_i_45 = _gv_i_45 + 1) begin : INST_MAC
			localparam i = _gv_i_45;
			rvv_backend_mac_unit u_mac(
				.mac2rob_uop_valid(res_valid_ex2rob[i]),
				.mac2rob_uop_data(res_ex2rob[i * 261+:261]),
				.clk(clk),
				.rst_n(rst_n),
				.rs2mac_uop_valid(mac_valid[i]),
				.rs2mac_uop_data(mac_uop[i * 439+:439]),
				.mac_pipe_vld_en(mac_pipe_vld_en[i]),
				.mac_pipe_data_en(mac_pipe_data_en[i]),
				.trap_flush_rvv(trap_flush_rvv)
			);
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
