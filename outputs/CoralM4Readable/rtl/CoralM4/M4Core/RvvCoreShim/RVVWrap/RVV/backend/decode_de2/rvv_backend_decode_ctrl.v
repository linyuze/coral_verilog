// 原始实现  hdl/verilog/rvv/design/rvv_backend_decode_ctrl.sv
// 直接子实例  cdffr_0A44B ×1
// CoralNPU M4 | rvv_backend_decode_ctrl | SV → Verilog
module rvv_backend_decode_ctrl (
	clk,
	rst_n,
	de_uop_valid,
	de_uop,
	uop_index_remain,
	pop,
	push,
	uop,
	uq_ready,
	trap_flush_rvv
);
	reg _sv2v_0;
	input wire clk;
	input wire rst_n;
	input wire [(3'd2 * 6) - 1:0] de_uop_valid;
	input wire [((3'd2 * 6) * 201) - 1:0] de_uop;
	output wire [4:0] uop_index_remain;
	output reg [3'd2 - 1:0] pop;
	output reg [5:0] push;
	output reg [1205:0] uop;
	input wire [5:0] uq_ready;
	input wire trap_flush_rvv;
	wire [5:0] last_uop;
	wire uop_index_en;
	reg [4:0] uop_index_din;
	integer i;
	genvar _gv_j_15;
	wire [1:1] sv2v_tmp_E071C;
	assign sv2v_tmp_E071C = de_uop_valid[0] & uq_ready[0];
	always @(*) push[0] = sv2v_tmp_E071C;
	wire [201:1] sv2v_tmp_016BA;
	assign sv2v_tmp_016BA = de_uop[0+:201];
	always @(*) uop[0+:201] = sv2v_tmp_016BA;
	generate
		if (1) begin : gen_push1_uop1
			if (1) begin : genblk1
				wire [1:1] sv2v_tmp_DA7ED;
				assign sv2v_tmp_DA7ED = (de_uop_valid[1] | de_uop_valid[6] ? uq_ready[1] : 'b0);
				always @(*) push[1] = sv2v_tmp_DA7ED;
				wire [201:1] sv2v_tmp_05A25;
				assign sv2v_tmp_05A25 = (de_uop_valid[1] ? de_uop[201+:201] : de_uop[1206+:201]);
				always @(*) uop[201+:201] = sv2v_tmp_05A25;
			end
		end
		if (1) begin : if_inst_eq_2
			if (1) begin : gen_push2_uop2
				always @(*) begin
					if (_sv2v_0)
						;
					casez ({de_uop_valid[7-:2], de_uop_valid[2-:2]})
						4'bzz11: begin
							push[2] = uq_ready[2];
							uop[402+:201] = de_uop[402+:201];
						end
						4'bz101: begin
							push[2] = uq_ready[2];
							uop[402+:201] = de_uop[1206+:201];
						end
						4'b11z0: begin
							push[2] = uq_ready[2];
							uop[402+:201] = de_uop[1407+:201];
						end
						default: begin
							push[2] = 'b0;
							uop[402+:201] = de_uop[402+:201];
						end
					endcase
				end
			end
			if (1) begin : gen_push3_uop3
				always @(*) begin
					if (_sv2v_0)
						;
					casez ({de_uop_valid[8-:3], de_uop_valid[3-:3]})
						6'bzzz111: begin
							push[3] = uq_ready[3];
							uop[603+:201] = de_uop[603+:201];
						end
						6'bzz1011: begin
							push[3] = uq_ready[3];
							uop[603+:201] = de_uop[1206+:201];
						end
						6'bz11z01: begin
							push[3] = uq_ready[3];
							uop[603+:201] = de_uop[1407+:201];
						end
						6'b111zz0: begin
							push[3] = uq_ready[3];
							uop[603+:201] = de_uop[1608+:201];
						end
						default: begin
							push[3] = 'b0;
							uop[603+:201] = de_uop[603+:201];
						end
					endcase
				end
			end
			if (1) begin : gen_push4_uop4
				always @(*) begin
					if (_sv2v_0)
						;
					casez ({de_uop_valid[9-:4], de_uop_valid[4-:4]})
						8'bzzzz1111: begin
							push[4] = uq_ready[4];
							uop[804+:201] = de_uop[804+:201];
						end
						8'bzzz10111: begin
							push[4] = uq_ready[4];
							uop[804+:201] = de_uop[1206+:201];
						end
						8'bzz11z011: begin
							push[4] = uq_ready[4];
							uop[804+:201] = de_uop[1407+:201];
						end
						8'bz111zz01: begin
							push[4] = uq_ready[4];
							uop[804+:201] = de_uop[1608+:201];
						end
						8'b1111zzz0: begin
							push[4] = uq_ready[4];
							uop[804+:201] = de_uop[1809+:201];
						end
						default: begin
							push[4] = 'b0;
							uop[804+:201] = de_uop[804+:201];
						end
					endcase
				end
			end
			if (1) begin : gen_push5_uop5
				always @(*) begin
					if (_sv2v_0)
						;
					casez ({de_uop_valid[10-:5], de_uop_valid[5-:5]})
						10'bzzzzz11111: begin
							push[5] = uq_ready[5];
							uop[1005+:201] = de_uop[1005+:201];
						end
						10'bzzzz101111: begin
							push[5] = uq_ready[5];
							uop[1005+:201] = de_uop[1206+:201];
						end
						10'bzzz11z0111: begin
							push[5] = uq_ready[5];
							uop[1005+:201] = de_uop[1407+:201];
						end
						10'bzz111zz011: begin
							push[5] = uq_ready[5];
							uop[1005+:201] = de_uop[1608+:201];
						end
						10'bz1111zzz01: begin
							push[5] = uq_ready[5];
							uop[1005+:201] = de_uop[1809+:201];
						end
						10'b11111zzzz0: begin
							push[5] = uq_ready[5];
							uop[1005+:201] = de_uop[2010+:201];
						end
						default: begin
							push[5] = 'b0;
							uop[1005+:201] = de_uop[1005+:201];
						end
					endcase
				end
			end
		end
		for (_gv_j_15 = 0; _gv_j_15 < 6; _gv_j_15 = _gv_j_15 + 1) begin : gen_last_uop
			localparam j = _gv_j_15;
			assign last_uop[j] = push[j] & uop[(j * 201) + 5];
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		pop = 'b0;
		i = 0;
		begin : sv2v_autoblock_1
			reg signed [31:0] k;
			for (k = 0; k < 6; k = k + 1)
				if (i < 3'd2) begin
					if (last_uop[k]) begin
						pop[i] = 1'b1;
						i = i + 1;
					end
				end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		uop_index_din = 'b0;
		begin : sv2v_autoblock_2
			reg signed [31:0] k;
			for (k = 0; k < 6; k = k + 1)
				if (push[k])
					uop_index_din = (uop[(k * 201) + 5] ? 'b0 : uop[(k * 201) + 11-:5] + 5'd1);
		end
	end
	assign uop_index_en = |push;
	cdffr_0A44B uop_index_cdffr(
		.clk(clk),
		.rst_n(rst_n),
		.c(trap_flush_rvv),
		.e(uop_index_en),
		.d(uop_index_din),
		.q(uop_index_remain)
	);
	initial _sv2v_0 = 0;
endmodule
