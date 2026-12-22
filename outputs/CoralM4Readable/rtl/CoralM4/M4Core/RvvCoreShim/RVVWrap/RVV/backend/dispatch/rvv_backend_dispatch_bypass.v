// 原始实现  hdl/verilog/rvv/design/rvv_backend_dispatch_bypass.sv
// CoralNPU M4 | rvv_backend_dispatch_bypass | SV → Verilog
module rvv_backend_dispatch_bypass (
	uop_operand_o,
	rob_byp_i,
	vrf_byp_i,
	raw_uop_rob_i
);
	reg _sv2v_0;
	output reg [511:0] uop_operand_o;  // 输出 uop
	input wire [2591:0] rob_byp_i;  // 输入 rob byp
	input wire [511:0] vrf_byp_i;  // 输入 vrf byp
	input wire [67:0] raw_uop_rob_i;  // 输入 raw uop rob
	wire [255:0] vs1_sel;
	wire [255:0] vs2_sel;
	wire [255:0] vd_sel;
	wire [255:0] v0_sel;
	wire [255:0] agnostic;
	genvar _gv_i_35;
	genvar _gv_j_20;
	generate
		for (_gv_i_35 = 0; _gv_i_35 < 16; _gv_i_35 = _gv_i_35 + 1) begin : gen_data_sel
			localparam i = _gv_i_35;
			for (_gv_j_20 = 0; _gv_j_20 < 16; _gv_j_20 = _gv_j_20 + 1) begin : genblk1
				localparam j = _gv_j_20;
				assign vs1_sel[(i * 16) + j] = (raw_uop_rob_i[52 + i] == 1'b1) & (((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b11) | ((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b10) & rob_byp_i[i * 162])) | ((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b01) & rob_byp_i[(i * 162) + 1]));
				assign vs2_sel[(i * 16) + j] = (raw_uop_rob_i[35 + i] == 1'b1) & (((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b11) | ((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b10) & rob_byp_i[i * 162])) | ((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b01) & rob_byp_i[(i * 162) + 1]));
				assign vd_sel[(i * 16) + j] = (raw_uop_rob_i[18 + i] == 1'b1) & (((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b11) | ((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b10) & rob_byp_i[i * 162])) | ((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b01) & rob_byp_i[(i * 162) + 1]));
				assign v0_sel[(i * 16) + j] = (raw_uop_rob_i[1 + i] == 1'b1) & (((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b11) | ((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b10) & rob_byp_i[i * 162])) | ((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b01) & rob_byp_i[(i * 162) + 1]));
				assign agnostic[(i * 16) + j] = ((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b10) & rob_byp_i[i * 162]) | ((rob_byp_i[(i * 162) + (2 + (j * 2))+:2] == 2'b01) & rob_byp_i[(i * 162) + 1]);
			end
		end
		for (_gv_j_20 = 0; _gv_j_20 < 16; _gv_j_20 = _gv_j_20 + 1) begin : bypass
			localparam j = _gv_j_20;
			always @(*) begin
				if (_sv2v_0)
					;
				uop_operand_o[384 + (8 * j)+:8] = vrf_byp_i[384 + (8 * j)+:8];
				uop_operand_o[256 + (8 * j)+:8] = vrf_byp_i[256 + (8 * j)+:8];
				uop_operand_o[128 + (8 * j)+:8] = vrf_byp_i[128 + (8 * j)+:8];
				uop_operand_o[0 + (8 * j)+:8] = vrf_byp_i[0 + (8 * j)+:8];
				begin : sv2v_autoblock_1
					reg signed [31:0] i;
					for (i = 0; i < 16; i = i + 1)
						begin
							if (vs1_sel[(i * 16) + j])
								uop_operand_o[384 + (8 * j)+:8] = (agnostic[(i * 16) + j] ? 8'hff : rob_byp_i[(i * 162) + (34 + (8 * j))+:8]);
							if (vs2_sel[(i * 16) + j])
								uop_operand_o[256 + (8 * j)+:8] = (agnostic[(i * 16) + j] ? 8'hff : rob_byp_i[(i * 162) + (34 + (8 * j))+:8]);
							if (vd_sel[(i * 16) + j])
								uop_operand_o[128 + (8 * j)+:8] = (agnostic[(i * 16) + j] ? 8'hff : rob_byp_i[(i * 162) + (34 + (8 * j))+:8]);
							if (v0_sel[(i * 16) + j])
								uop_operand_o[0 + (8 * j)+:8] = (agnostic[(i * 16) + j] ? 8'hff : rob_byp_i[(i * 162) + (34 + (8 * j))+:8]);
						end
				end
			end
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
