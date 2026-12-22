// 原始实现  hdl/verilog/rvv/design/rvv_backend_dispatch_raw_uop_uop.sv
// CoralNPU M4 | rvv_backend_dispatch_raw_uop_uop | SV → Verilog
module rvv_backend_dispatch_raw_uop_uop (
	raw_uop_uop_o,
	suc_uop_i,
	pre_uop_i
);
	parameter PREUOP_NUM = 1;
	output wire [3:0] raw_uop_uop_o;  // 输出 raw uop uop
	input wire [18:0] suc_uop_i;  // 输入 suc uop
	input wire [(PREUOP_NUM * 9) - 1:0] pre_uop_i;  // 输入 pre uop
	wire [PREUOP_NUM - 1:0] vs1_cmp;
	wire [PREUOP_NUM - 1:0] vs2_cmp;
	wire [PREUOP_NUM - 1:0] vd_cmp;
	wire [PREUOP_NUM - 1:0] v0_cmp;
	wire [PREUOP_NUM - 1:0] vs1_hit;
	wire [PREUOP_NUM - 1:0] vs2_hit;
	wire [PREUOP_NUM - 1:0] vd_hit;
	wire [PREUOP_NUM - 1:0] v0_hit;
	wire [PREUOP_NUM - 1:0] vs1_wait;
	wire [PREUOP_NUM - 1:0] vs2_wait;
	wire [PREUOP_NUM - 1:0] vd_wait;
	wire [PREUOP_NUM - 1:0] v0_wait;
	genvar _gv_i_39;
	generate
		for (_gv_i_39 = 0; _gv_i_39 < PREUOP_NUM; _gv_i_39 = _gv_i_39 + 1) begin : gen_compare_result
			localparam i = _gv_i_39;
			assign vs1_cmp[i] = suc_uop_i[18-:5] == pre_uop_i[(i * 9) + 8-:5];
			assign vs2_cmp[i] = suc_uop_i[12-:5] == pre_uop_i[(i * 9) + 8-:5];
			assign vd_cmp[i] = suc_uop_i[6-:5] == pre_uop_i[(i * 9) + 8-:5];
			assign v0_cmp[i] = 5'b00000 == pre_uop_i[(i * 9) + 8-:5];
		end
		for (_gv_i_39 = 0; _gv_i_39 < PREUOP_NUM; _gv_i_39 = _gv_i_39 + 1) begin : gen_hit_result
			localparam i = _gv_i_39;
			assign vs1_hit[i] = ((vs1_cmp[i] & suc_uop_i[13]) & pre_uop_i[i * 9]) & (pre_uop_i[(i * 9) + 3-:2] == 2'd1);
			assign vs2_hit[i] = ((vs2_cmp[i] & suc_uop_i[7]) & pre_uop_i[i * 9]) & (pre_uop_i[(i * 9) + 3-:2] == 2'd1);
			assign vd_hit[i] = ((vd_cmp[i] & suc_uop_i[1]) & pre_uop_i[i * 9]) & (pre_uop_i[(i * 9) + 3-:2] == 2'd1);
			assign v0_hit[i] = ((v0_cmp[i] & ~suc_uop_i[0]) & pre_uop_i[i * 9]) & (pre_uop_i[(i * 9) + 3-:2] == 2'd1);
		end
		for (_gv_i_39 = 0; _gv_i_39 < PREUOP_NUM; _gv_i_39 = _gv_i_39 + 1) begin : gen_wait_result
			localparam i = _gv_i_39;
			assign vs1_wait[i] = vs1_hit[i] & ~pre_uop_i[(i * 9) + 1];
			assign vs2_wait[i] = vs2_hit[i] & ~pre_uop_i[(i * 9) + 1];
			assign vd_wait[i] = vd_hit[i] & ~pre_uop_i[(i * 9) + 1];
			assign v0_wait[i] = v0_hit[i] & ~pre_uop_i[(i * 9) + 1];
		end
	endgenerate
	assign raw_uop_uop_o[3] = |vs1_wait;
	assign raw_uop_uop_o[2] = |vs2_wait;
	assign raw_uop_uop_o[1] = |vd_wait;
	assign raw_uop_uop_o[0] = |v0_wait;
endmodule
