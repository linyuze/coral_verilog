// 原始实现  hdl/verilog/rvv/design/rvv_backend_dispatch_operand.sv
// CoralNPU M4 | rvv_backend_dispatch_operand | SV → Verilog
module rvv_backend_dispatch_operand (
	vrf_byp,
	uop_uop2dp,
	rd_data_vrf2dp,
	v0_mask_vrf2dp
);
	reg _sv2v_0;
	output reg [1535:0] vrf_byp;
	input wire [602:0] uop_uop2dp;
	input wire [767:0] rd_data_vrf2dp;
	input wire [127:0] v0_mask_vrf2dp;
	always @(*) begin
		if (_sv2v_0)
			;
		vrf_byp[127-:128] = v0_mask_vrf2dp;
		vrf_byp[511-:128] = rd_data_vrf2dp[0+:128];
		vrf_byp[383-:128] = rd_data_vrf2dp[128+:128];
		vrf_byp[255-:128] = rd_data_vrf2dp[256+:128];
		vrf_byp[639-:128] = v0_mask_vrf2dp;
		vrf_byp[1023-:128] = rd_data_vrf2dp[384+:128];
		vrf_byp[895-:128] = rd_data_vrf2dp[512+:128];
		vrf_byp[767-:128] = rd_data_vrf2dp[640+:128];
		vrf_byp[1151-:128] = v0_mask_vrf2dp;
		vrf_byp[1535-:128] = 'b0;
		vrf_byp[1407-:128] = 'b0;
		vrf_byp[1279-:128] = 'b0;
		case (uop_uop2dp[551-:3])
			3'd1, 3'd2, 3'd4:
				case (uop_uop2dp[149-:3])
					3'd1, 3'd3: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[256+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[256+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[256+:128];
					end
					3'd0, 3'd2, 3'd4, 3'd6: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[0+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[0+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[0+:128];
					end
					3'd7:
						case (uop_uop2dp[350-:3])
							3'd1, 3'd3: begin
								vrf_byp[1535-:128] = rd_data_vrf2dp[640+:128];
								vrf_byp[1407-:128] = rd_data_vrf2dp[640+:128];
								vrf_byp[1279-:128] = rd_data_vrf2dp[640+:128];
							end
							3'd0, 3'd2, 3'd4, 3'd6: begin
								vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
								vrf_byp[1407-:128] = rd_data_vrf2dp[384+:128];
								vrf_byp[1279-:128] = rd_data_vrf2dp[384+:128];
							end
						endcase
				endcase
			3'd3, 3'd6:
				case (uop_uop2dp[149-:3])
					3'd0, 3'd4: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[0+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[128+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[0+:128];
					end
					3'd1: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[256+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[128+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[256+:128];
					end
					3'd2: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[0+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[256+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[0+:128];
					end
					3'd3, 3'd6:
						case (uop_uop2dp[350-:3])
							3'd0, 3'd4: begin
								vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
								vrf_byp[1407-:128] = rd_data_vrf2dp[512+:128];
								vrf_byp[1279-:128] = rd_data_vrf2dp[384+:128];
							end
							3'd1: begin
								vrf_byp[1535-:128] = rd_data_vrf2dp[640+:128];
								vrf_byp[1407-:128] = rd_data_vrf2dp[512+:128];
								vrf_byp[1279-:128] = rd_data_vrf2dp[640+:128];
							end
							3'd2: begin
								vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
								vrf_byp[1407-:128] = rd_data_vrf2dp[640+:128];
								vrf_byp[1279-:128] = rd_data_vrf2dp[384+:128];
							end
							3'd6: begin
								vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
								vrf_byp[1407-:128] = (uop_uop2dp[54] ? rd_data_vrf2dp[256+:128] : rd_data_vrf2dp[0+:128]);
								vrf_byp[1279-:128] = rd_data_vrf2dp[384+:128];
							end
							3'd3: begin
								vrf_byp[1535-:128] = rd_data_vrf2dp[640+:128];
								vrf_byp[1407-:128] = (uop_uop2dp[54] ? rd_data_vrf2dp[256+:128] : rd_data_vrf2dp[0+:128]);
								vrf_byp[1279-:128] = rd_data_vrf2dp[640+:128];
							end
						endcase
					3'd7:
						case (uop_uop2dp[350-:3])
							3'd0, 3'd4: begin
								vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
								vrf_byp[1407-:128] = rd_data_vrf2dp[512+:128];
								vrf_byp[1279-:128] = rd_data_vrf2dp[384+:128];
							end
							3'd2: begin
								vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
								vrf_byp[1407-:128] = rd_data_vrf2dp[640+:128];
								vrf_byp[1279-:128] = rd_data_vrf2dp[384+:128];
							end
							3'd1: begin
								vrf_byp[1535-:128] = rd_data_vrf2dp[512+:128];
								vrf_byp[1407-:128] = rd_data_vrf2dp[640+:128];
								vrf_byp[1279-:128] = rd_data_vrf2dp[512+:128];
							end
						endcase
				endcase
			3'd7:
				case ({uop_uop2dp[149-:3], uop_uop2dp[350-:3]})
					6'h00, 6'h01, 6'h02, 6'h04, 6'h03, 6'h06, 6'h07: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[0+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[128+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[256+:128];
					end
					6'h08, 6'h10, 6'h20, 6'h18, 6'h30, 6'h38: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[512+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[640+:128];
					end
					6'h0c, 6'h0e: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[128+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[256+:128];
					end
					6'h09, 6'h0a, 6'h0b: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[640+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[128+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[256+:128];
					end
					6'h14, 6'h16: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[0+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[384+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[256+:128];
					end
					6'h11, 6'h12, 6'h13: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[0+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[640+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[256+:128];
					end
					6'h24, 6'h26: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[0+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[128+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[384+:128];
					end
					6'h21, 6'h22, 6'h23: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[0+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[128+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[640+:128];
					end
					6'h1c: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[512+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[256+:128];
					end
					6'h1a: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[256+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[640+:128];
					end
					6'h19: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[256+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[512+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[640+:128];
					end
					6'h34: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[512+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[0+:128];
					end
					6'h32: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[384+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[0+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[640+:128];
					end
					6'h31: begin
						vrf_byp[1535-:128] = rd_data_vrf2dp[0+:128];
						vrf_byp[1407-:128] = rd_data_vrf2dp[512+:128];
						vrf_byp[1279-:128] = rd_data_vrf2dp[640+:128];
					end
				endcase
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
