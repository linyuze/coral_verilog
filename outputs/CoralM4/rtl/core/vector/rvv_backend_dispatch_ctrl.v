// 原始实现  hdl/verilog/rvv/design/rvv_backend_dispatch_ctrl.sv
// CoralNPU M4 | rvv_backend_dispatch_ctrl | SV → Verilog
module rvv_backend_dispatch_ctrl (
	raw_uop_rob,
	raw_uop_uop,
	arch_hazard,
	uop_ctrl,
	uop_valid_uop2dp,
	uop_ready_dp2uop,
	rs_valid_dp2alu,
	rs_ready_alu2dp,
	rs_valid_dp2pmtrdt,
	rs_ready_pmtrdt2dp,
	rs_valid_dp2mul,
	rs_ready_mul2dp,
	rs_valid_dp2div,
	rs_ready_div2dp,
	rs_valid_dp2falu,
	rs_ready_falu2dp,
	rs_valid_dp2zvt,
	rs_ready_zvt2dp,
	rs_valid_dp2lsu,
	rs_ready_lsu2dp,
	mapinfo_valid_dp2lsu,
	mapinfo_ready_lsu2dp,
	uop_valid_dp2rob,
	uop_ready_rob2dp
);
	reg _sv2v_0;
	input wire [203:0] raw_uop_rob;
	input wire [11:4] raw_uop_uop;
	input wire [0:0] arch_hazard;
	input wire [20:0] uop_ctrl;
	input wire [2:0] uop_valid_uop2dp;
	output wire [2:0] uop_ready_dp2uop;
	output wire [2:0] rs_valid_dp2alu;
	input wire [2:0] rs_ready_alu2dp;
	output wire [2:0] rs_valid_dp2pmtrdt;
	input wire [2:0] rs_ready_pmtrdt2dp;
	output wire [2:0] rs_valid_dp2mul;
	input wire [2:0] rs_ready_mul2dp;
	output wire [2:0] rs_valid_dp2div;
	input wire [2:0] rs_ready_div2dp;
	output wire [2:0] rs_valid_dp2falu;
	input wire [2:0] rs_ready_falu2dp;
	output wire [2:0] rs_valid_dp2zvt;
	input wire [2:0] rs_ready_zvt2dp;
	output wire [2:0] rs_valid_dp2lsu;
	input wire [2:0] rs_ready_lsu2dp;
	output wire [2:0] mapinfo_valid_dp2lsu;
	input wire [2:0] mapinfo_ready_lsu2dp;
	output wire [2:0] uop_valid_dp2rob;
	input wire [2:0] uop_ready_rob2dp;
	wire [2:0] uop_valid;
	reg [2:0] rs_ready;
	genvar _gv_i_36;
	generate
		for (_gv_i_36 = 0; _gv_i_36 < 3; _gv_i_36 = _gv_i_36 + 1) begin : gen_uop_valid
			localparam i = _gv_i_36;
			if (i == 0) begin : gen_first
				assign uop_valid[0] = (((uop_valid_uop2dp[0] & ~raw_uop_rob[51]) & ~raw_uop_rob[34]) & ~raw_uop_rob[17]) & ~raw_uop_rob[0];
			end
			else if (i < 2) begin : gen_i
				assign uop_valid[i] = ((((((((uop_valid[i - 1] & uop_valid_uop2dp[i]) & ~raw_uop_rob[(i * 68) + 51]) & ~raw_uop_rob[(i * 68) + 34]) & ~raw_uop_rob[(i * 68) + 17]) & ~raw_uop_rob[i * 68]) & ~raw_uop_uop[(i * 4) + 3]) & ~raw_uop_uop[(i * 4) + 2]) & ~raw_uop_uop[(i * 4) + 1]) & ~raw_uop_uop[i * 4];
			end
			else begin : gen_last
				assign uop_valid[i] = (((((((((uop_valid[i - 1] & uop_valid_uop2dp[i]) & ~raw_uop_rob[(i * 68) + 51]) & ~raw_uop_rob[(i * 68) + 34]) & ~raw_uop_rob[(i * 68) + 17]) & ~raw_uop_rob[i * 68]) & ~raw_uop_uop[(i * 4) + 3]) & ~raw_uop_uop[(i * 4) + 2]) & ~raw_uop_uop[(i * 4) + 1]) & ~raw_uop_uop[i * 4]) & ~arch_hazard[0];
			end
		end
		for (_gv_i_36 = 0; _gv_i_36 < 3; _gv_i_36 = _gv_i_36 + 1) begin : gen_rs_ready
			localparam i = _gv_i_36;
			if (i == 0) begin : gen_first
				always @(*) begin
					if (_sv2v_0)
						;
					case (uop_ctrl[(i * 7) + 6-:5])
						5'd15, 5'd16: rs_ready[0] = rs_ready_zvt2dp[0];
						5'd5, 5'd0: rs_ready[0] = rs_ready_alu2dp[0];
						5'd1, 5'd2: rs_ready[0] = rs_ready_mul2dp[0];
						5'd17, 5'd3, 5'd10, 5'd4: rs_ready[0] = rs_ready_pmtrdt2dp[0];
						5'd11, 5'd12, 5'd8, 5'd9, 5'd14: rs_ready[0] = rs_ready_falu2dp[0];
						5'd13, 5'd6: rs_ready[0] = rs_ready_div2dp[0];
						5'd7: rs_ready[0] = (!uop_ctrl[0] || rs_ready_lsu2dp[0]) & mapinfo_ready_lsu2dp[0];
						default: rs_ready[0] = 1'b0;
					endcase
				end
			end
			else begin : gen_i
				always @(*) begin
					if (_sv2v_0)
						;
					case (uop_ctrl[(i * 7) + 6-:5])
						5'd15, 5'd16: rs_ready[i] = rs_ready[i - 1] & rs_ready_zvt2dp[i];
						5'd5, 5'd0: rs_ready[i] = rs_ready[i - 1] & rs_ready_alu2dp[i];
						5'd1, 5'd2: rs_ready[i] = rs_ready[i - 1] & rs_ready_mul2dp[i];
						5'd17, 5'd3, 5'd10, 5'd4: rs_ready[i] = rs_ready[i - 1] & rs_ready_pmtrdt2dp[i];
						5'd11, 5'd12, 5'd8, 5'd9: rs_ready[i] = rs_ready[i - 1] & rs_ready_falu2dp[i];
						5'd13, 5'd6: rs_ready[i] = rs_ready[i - 1] & rs_ready_div2dp[i];
						5'd7: rs_ready[i] = (rs_ready[i - 1] & (!uop_ctrl[i * 7] || rs_ready_lsu2dp[i])) & mapinfo_ready_lsu2dp[i];
						default: rs_ready[i] = 1'b0;
					endcase
				end
			end
		end
		for (_gv_i_36 = 0; _gv_i_36 < 3; _gv_i_36 = _gv_i_36 + 1) begin : gen_ctrl_output
			localparam i = _gv_i_36;
			assign uop_ready_dp2uop[i] = (uop_valid[i] & uop_ready_rob2dp[i]) & rs_ready[i];
			assign uop_valid_dp2rob[i] = uop_ready_dp2uop[i] & uop_ctrl[(i * 7) + 1];
			assign rs_valid_dp2zvt[i] = uop_ready_dp2uop[i] & ((uop_ctrl[(i * 7) + 6-:5] == 5'd15) || (uop_ctrl[(i * 7) + 6-:5] == 5'd16));
			assign rs_valid_dp2alu[i] = uop_ready_dp2uop[i] & ((uop_ctrl[(i * 7) + 6-:5] == 5'd0) || (uop_ctrl[(i * 7) + 6-:5] == 5'd5));
			assign rs_valid_dp2pmtrdt[i] = uop_ready_dp2uop[i] & ((((uop_ctrl[(i * 7) + 6-:5] == 5'd17) || (uop_ctrl[(i * 7) + 6-:5] == 5'd10)) || (uop_ctrl[(i * 7) + 6-:5] == 5'd3)) || (uop_ctrl[(i * 7) + 6-:5] == 5'd4));
			assign rs_valid_dp2mul[i] = uop_ready_dp2uop[i] & ((uop_ctrl[(i * 7) + 6-:5] == 5'd1) || (uop_ctrl[(i * 7) + 6-:5] == 5'd2));
			assign rs_valid_dp2falu[i] = uop_ready_dp2uop[i] & (((((uop_ctrl[(i * 7) + 6-:5] == 5'd8) || (uop_ctrl[(i * 7) + 6-:5] == 5'd11)) || (uop_ctrl[(i * 7) + 6-:5] == 5'd12)) || (uop_ctrl[(i * 7) + 6-:5] == 5'd14)) || (uop_ctrl[(i * 7) + 6-:5] == 5'd9));
			assign rs_valid_dp2div[i] = uop_ready_dp2uop[i] & ((uop_ctrl[(i * 7) + 6-:5] == 5'd13) || (uop_ctrl[(i * 7) + 6-:5] == 5'd6));
			assign rs_valid_dp2lsu[i] = (uop_ready_dp2uop[i] & uop_ctrl[i * 7]) & (uop_ctrl[(i * 7) + 6-:5] == 5'd7);
			assign mapinfo_valid_dp2lsu[i] = uop_valid_dp2rob[i] & (uop_ctrl[(i * 7) + 6-:5] == 5'd7);
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
