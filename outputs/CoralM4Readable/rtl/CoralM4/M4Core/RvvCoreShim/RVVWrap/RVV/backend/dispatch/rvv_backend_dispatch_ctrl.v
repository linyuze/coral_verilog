// 原始实现  hdl/verilog/rvv/design/rvv_backend_dispatch_ctrl.sv
// CoralNPU M4 | rvv_backend_dispatch_ctrl | SV → Verilog
module rvv_backend_dispatch_ctrl (
	raw_uop_rob_i,
	raw_uop_uop_i,
	arch_hazard_i,
	uop_ctrl_i,
	uop_valid_uop2dp_i,
	uop_ready_dp2uop_o,
	rs_valid_dp2alu_o,
	rs_ready_alu2dp_i,
	rs_valid_dp2pmtrdt_o,
	rs_ready_pmtrdt2dp_i,
	rs_valid_dp2mul_o,
	rs_ready_mul2dp_i,
	rs_valid_dp2div_o,
	rs_ready_div2dp_i,
	rs_valid_dp2falu_o,
	rs_ready_falu2dp_i,
	rs_valid_dp2zvt_o,
	rs_ready_zvt2dp_i,
	rs_valid_dp2lsu_o,
	rs_ready_lsu2dp_i,
	mapinfo_valid_dp2lsu_o,
	mapinfo_ready_lsu2dp_i,
	uop_valid_dp2rob_o,
	uop_ready_rob2dp_i
);
	reg _sv2v_0;
	input wire [203:0] raw_uop_rob_i;  // 输入 raw uop rob
	input wire [11:4] raw_uop_uop_i;  // 输入 raw uop uop
	input wire [0:0] arch_hazard_i;  // 输入 arch 冒险
	input wire [20:0] uop_ctrl_i;  // 输入 uop 控制
	input wire [2:0] uop_valid_uop2dp_i;  // 输入 uop 有效 uop dp
	output wire [2:0] uop_ready_dp2uop_o;  // 输出 uop 就绪 dp uop
	output wire [2:0] rs_valid_dp2alu_o;  // 输出 rs 有效 dp 算术逻辑单元
	input wire [2:0] rs_ready_alu2dp_i;  // 输入 rs 就绪 算术逻辑单元 dp
	output wire [2:0] rs_valid_dp2pmtrdt_o;  // 输出 rs 有效 dp
	input wire [2:0] rs_ready_pmtrdt2dp_i;  // 输入 rs 就绪 dp
	output wire [2:0] rs_valid_dp2mul_o;  // 输出 rs 有效 dp 乘法
	input wire [2:0] rs_ready_mul2dp_i;  // 输入 rs 就绪 乘法 dp
	output wire [2:0] rs_valid_dp2div_o;  // 输出 rs 有效 dp 除法
	input wire [2:0] rs_ready_div2dp_i;  // 输入 rs 就绪 除法 dp
	output wire [2:0] rs_valid_dp2falu_o;  // 输出 rs 有效 dp falu
	input wire [2:0] rs_ready_falu2dp_i;  // 输入 rs 就绪 falu dp
	output wire [2:0] rs_valid_dp2zvt_o;  // 输出 rs 有效 dp zvt
	input wire [2:0] rs_ready_zvt2dp_i;  // 输入 rs 就绪 zvt dp
	output wire [2:0] rs_valid_dp2lsu_o;  // 输出 rs 有效 dp 访存单元
	input wire [2:0] rs_ready_lsu2dp_i;  // 输入 rs 就绪 访存单元 dp
	output wire [2:0] mapinfo_valid_dp2lsu_o;  // 输出 有效 dp 访存单元
	input wire [2:0] mapinfo_ready_lsu2dp_i;  // 输入 就绪 访存单元 dp
	output wire [2:0] uop_valid_dp2rob_o;  // 输出 uop 有效 dp rob
	input wire [2:0] uop_ready_rob2dp_i;  // 输入 uop 就绪 rob dp
	wire [2:0] uop_valid;
	reg [2:0] rs_ready;
	genvar _gv_i_36;
	generate
		for (_gv_i_36 = 0; _gv_i_36 < 3; _gv_i_36 = _gv_i_36 + 1) begin : gen_uop_valid
			localparam i = _gv_i_36;
			if (i == 0) begin : gen_first
				assign uop_valid[0] = (((uop_valid_uop2dp_i[0] & ~raw_uop_rob_i[51]) & ~raw_uop_rob_i[34]) & ~raw_uop_rob_i[17]) & ~raw_uop_rob_i[0];
			end
			else if (i < 2) begin : gen_i
				assign uop_valid[i] = ((((((((uop_valid[i - 1] & uop_valid_uop2dp_i[i]) & ~raw_uop_rob_i[(i * 68) + 51]) & ~raw_uop_rob_i[(i * 68) + 34]) & ~raw_uop_rob_i[(i * 68) + 17]) & ~raw_uop_rob_i[i * 68]) & ~raw_uop_uop_i[(i * 4) + 3]) & ~raw_uop_uop_i[(i * 4) + 2]) & ~raw_uop_uop_i[(i * 4) + 1]) & ~raw_uop_uop_i[i * 4];
			end
			else begin : gen_last
				assign uop_valid[i] = (((((((((uop_valid[i - 1] & uop_valid_uop2dp_i[i]) & ~raw_uop_rob_i[(i * 68) + 51]) & ~raw_uop_rob_i[(i * 68) + 34]) & ~raw_uop_rob_i[(i * 68) + 17]) & ~raw_uop_rob_i[i * 68]) & ~raw_uop_uop_i[(i * 4) + 3]) & ~raw_uop_uop_i[(i * 4) + 2]) & ~raw_uop_uop_i[(i * 4) + 1]) & ~raw_uop_uop_i[i * 4]) & ~arch_hazard_i[0];
			end
		end
		for (_gv_i_36 = 0; _gv_i_36 < 3; _gv_i_36 = _gv_i_36 + 1) begin : gen_rs_ready
			localparam i = _gv_i_36;
			if (i == 0) begin : gen_first
				always @(*) begin
					if (_sv2v_0)
						;
					case (uop_ctrl_i[(i * 7) + 6-:5])
						5'd15, 5'd16: rs_ready[0] = rs_ready_zvt2dp_i[0];
						5'd5, 5'd0: rs_ready[0] = rs_ready_alu2dp_i[0];
						5'd1, 5'd2: rs_ready[0] = rs_ready_mul2dp_i[0];
						5'd17, 5'd3, 5'd10, 5'd4: rs_ready[0] = rs_ready_pmtrdt2dp_i[0];
						5'd11, 5'd12, 5'd8, 5'd9, 5'd14: rs_ready[0] = rs_ready_falu2dp_i[0];
						5'd13, 5'd6: rs_ready[0] = rs_ready_div2dp_i[0];
						5'd7: rs_ready[0] = (!uop_ctrl_i[0] || rs_ready_lsu2dp_i[0]) & mapinfo_ready_lsu2dp_i[0];
						default: rs_ready[0] = 1'b0;
					endcase
				end
			end
			else begin : gen_i
				always @(*) begin
					if (_sv2v_0)
						;
					case (uop_ctrl_i[(i * 7) + 6-:5])
						5'd15, 5'd16: rs_ready[i] = rs_ready[i - 1] & rs_ready_zvt2dp_i[i];
						5'd5, 5'd0: rs_ready[i] = rs_ready[i - 1] & rs_ready_alu2dp_i[i];
						5'd1, 5'd2: rs_ready[i] = rs_ready[i - 1] & rs_ready_mul2dp_i[i];
						5'd17, 5'd3, 5'd10, 5'd4: rs_ready[i] = rs_ready[i - 1] & rs_ready_pmtrdt2dp_i[i];
						5'd11, 5'd12, 5'd8, 5'd9: rs_ready[i] = rs_ready[i - 1] & rs_ready_falu2dp_i[i];
						5'd13, 5'd6: rs_ready[i] = rs_ready[i - 1] & rs_ready_div2dp_i[i];
						5'd7: rs_ready[i] = (rs_ready[i - 1] & (!uop_ctrl_i[i * 7] || rs_ready_lsu2dp_i[i])) & mapinfo_ready_lsu2dp_i[i];
						default: rs_ready[i] = 1'b0;
					endcase
				end
			end
		end
		for (_gv_i_36 = 0; _gv_i_36 < 3; _gv_i_36 = _gv_i_36 + 1) begin : gen_ctrl_output
			localparam i = _gv_i_36;
			assign uop_ready_dp2uop_o[i] = (uop_valid[i] & uop_ready_rob2dp_i[i]) & rs_ready[i];
			assign uop_valid_dp2rob_o[i] = uop_ready_dp2uop_o[i] & uop_ctrl_i[(i * 7) + 1];
			assign rs_valid_dp2zvt_o[i] = uop_ready_dp2uop_o[i] & ((uop_ctrl_i[(i * 7) + 6-:5] == 5'd15) || (uop_ctrl_i[(i * 7) + 6-:5] == 5'd16));
			assign rs_valid_dp2alu_o[i] = uop_ready_dp2uop_o[i] & ((uop_ctrl_i[(i * 7) + 6-:5] == 5'd0) || (uop_ctrl_i[(i * 7) + 6-:5] == 5'd5));
			assign rs_valid_dp2pmtrdt_o[i] = uop_ready_dp2uop_o[i] & ((((uop_ctrl_i[(i * 7) + 6-:5] == 5'd17) || (uop_ctrl_i[(i * 7) + 6-:5] == 5'd10)) || (uop_ctrl_i[(i * 7) + 6-:5] == 5'd3)) || (uop_ctrl_i[(i * 7) + 6-:5] == 5'd4));
			assign rs_valid_dp2mul_o[i] = uop_ready_dp2uop_o[i] & ((uop_ctrl_i[(i * 7) + 6-:5] == 5'd1) || (uop_ctrl_i[(i * 7) + 6-:5] == 5'd2));
			assign rs_valid_dp2falu_o[i] = uop_ready_dp2uop_o[i] & (((((uop_ctrl_i[(i * 7) + 6-:5] == 5'd8) || (uop_ctrl_i[(i * 7) + 6-:5] == 5'd11)) || (uop_ctrl_i[(i * 7) + 6-:5] == 5'd12)) || (uop_ctrl_i[(i * 7) + 6-:5] == 5'd14)) || (uop_ctrl_i[(i * 7) + 6-:5] == 5'd9));
			assign rs_valid_dp2div_o[i] = uop_ready_dp2uop_o[i] & ((uop_ctrl_i[(i * 7) + 6-:5] == 5'd13) || (uop_ctrl_i[(i * 7) + 6-:5] == 5'd6));
			assign rs_valid_dp2lsu_o[i] = (uop_ready_dp2uop_o[i] & uop_ctrl_i[i * 7]) & (uop_ctrl_i[(i * 7) + 6-:5] == 5'd7);
			assign mapinfo_valid_dp2lsu_o[i] = uop_valid_dp2rob_o[i] & (uop_ctrl_i[(i * 7) + 6-:5] == 5'd7);
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
