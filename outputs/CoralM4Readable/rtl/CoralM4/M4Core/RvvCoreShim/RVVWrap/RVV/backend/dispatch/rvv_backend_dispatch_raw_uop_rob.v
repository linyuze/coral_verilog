// 原始实现  hdl/verilog/rvv/design/rvv_backend_dispatch_raw_uop_rob.sv
// CoralNPU M4 | rvv_backend_dispatch_raw_uop_rob | SV → Verilog
module rvv_backend_dispatch_raw_uop_rob (
	raw_uop_rob_o,
	suc_uop_i,
	pre_uop_i
);
	output wire [67:0] raw_uop_rob_o;  // 输出 raw uop rob
	input wire [18:0] suc_uop_i;  // 输入 suc uop
	input wire [143:0] pre_uop_i;  // 输入 pre uop
	wire [15:0] vs1_cmp;
	wire [15:0] vs2_cmp;
	wire [15:0] vd_cmp;
	wire [15:0] v0_cmp;
	wire [15:0] vs1_hit;
	wire [15:0] vs2_hit;
	wire [15:0] vd_hit;
	wire [15:0] v0_hit;
	wire [15:0] vs1_wait;
	wire [15:0] vs2_wait;
	wire [15:0] vd_wait;
	wire [15:0] v0_wait;
	genvar _gv_i_38;
	generate
		for (_gv_i_38 = 0; _gv_i_38 < 16; _gv_i_38 = _gv_i_38 + 1) begin : gen_compare_result
			localparam i = _gv_i_38;
			assign vs1_cmp[i] = suc_uop_i[18-:5] == pre_uop_i[(i * 9) + 8-:5];
			assign vs2_cmp[i] = suc_uop_i[12-:5] == pre_uop_i[(i * 9) + 8-:5];
			assign vd_cmp[i] = suc_uop_i[6-:5] == pre_uop_i[(i * 9) + 8-:5];
			assign v0_cmp[i] = 5'b00000 == pre_uop_i[(i * 9) + 8-:5];
		end
		for (_gv_i_38 = 0; _gv_i_38 < 16; _gv_i_38 = _gv_i_38 + 1) begin : gen_hit_result
			localparam i = _gv_i_38;
			assign vs1_hit[i] = ((vs1_cmp[i] & suc_uop_i[13]) & pre_uop_i[i * 9]) & (pre_uop_i[(i * 9) + 3-:2] == 2'd1);
			assign vs2_hit[i] = ((vs2_cmp[i] & suc_uop_i[7]) & pre_uop_i[i * 9]) & (pre_uop_i[(i * 9) + 3-:2] == 2'd1);
			assign vd_hit[i] = ((vd_cmp[i] & suc_uop_i[1]) & pre_uop_i[i * 9]) & (pre_uop_i[(i * 9) + 3-:2] == 2'd1);
			assign v0_hit[i] = ((v0_cmp[i] & ~suc_uop_i[0]) & pre_uop_i[i * 9]) & (pre_uop_i[(i * 9) + 3-:2] == 2'd1);
		end
		for (_gv_i_38 = 0; _gv_i_38 < 16; _gv_i_38 = _gv_i_38 + 1) begin : gen_wait_result
			localparam i = _gv_i_38;
			assign vs1_wait[i] = vs1_hit[i] & ~pre_uop_i[(i * 9) + 1];
			assign vs2_wait[i] = vs2_hit[i] & ~pre_uop_i[(i * 9) + 1];
			assign vd_wait[i] = vd_hit[i] & ~pre_uop_i[(i * 9) + 1];
			assign v0_wait[i] = v0_hit[i] & ~pre_uop_i[(i * 9) + 1];
		end
	endgenerate
	assign raw_uop_rob_o[67-:16] = vs1_hit;
	assign raw_uop_rob_o[50-:16] = vs2_hit;
	assign raw_uop_rob_o[33-:16] = vd_hit;
	assign raw_uop_rob_o[16-:16] = v0_hit;
	assign raw_uop_rob_o[51] = |vs1_wait;
	assign raw_uop_rob_o[34] = |vs2_wait;
	assign raw_uop_rob_o[17] = |vd_wait;
	assign raw_uop_rob_o[0] = |v0_wait;
endmodule
