// 原始实现  hdl/verilog/rvv/design/rvv_backend_dispatch_structure_hazard.sv
// CoralNPU M4 | rvv_backend_dispatch_structure_hazard | SV → Verilog
module rvv_backend_dispatch_structure_hazard (
	rd_index,
	arch_hazard,
	strct_uop
);
	reg _sv2v_0;
	output reg [29:0] rd_index;
	output reg [0:0] arch_hazard;
	input wire [77:0] strct_uop;
	always @(*) begin
		if (_sv2v_0)
			;
		rd_index[0+:5] = strct_uop[25-:5];
		rd_index[5+:5] = strct_uop[19-:5];
		rd_index[10+:5] = strct_uop[13-:5];
		rd_index[15+:5] = strct_uop[51-:5];
		rd_index[20+:5] = strct_uop[45-:5];
		rd_index[25+:5] = strct_uop[39-:5];
		arch_hazard[0] = 1'b1;
		case (strct_uop[54-:3])
			3'd0: arch_hazard[0] = 'b0;
			3'd1, 3'd2, 3'd4:
				case (strct_uop[2-:3])
					3'd1, 3'd3: begin
						case (1'b1)
							strct_uop[60]: rd_index[10+:5] = strct_uop[65-:5];
							strct_uop[66]: rd_index[10+:5] = strct_uop[71-:5];
							default: rd_index[10+:5] = strct_uop[77-:5];
						endcase
						arch_hazard[0] = 'b0;
					end
					3'd0, 3'd2, 3'd4, 3'd6: begin
						case (1'b1)
							strct_uop[60]: rd_index[0+:5] = strct_uop[65-:5];
							strct_uop[66]: rd_index[0+:5] = strct_uop[71-:5];
							default: rd_index[0+:5] = strct_uop[77-:5];
						endcase
						arch_hazard[0] = 'b0;
					end
					3'd7:
						case (strct_uop[28-:3])
							3'd1, 3'd3: begin
								case (1'b1)
									strct_uop[60]: rd_index[25+:5] = strct_uop[65-:5];
									strct_uop[66]: rd_index[25+:5] = strct_uop[71-:5];
									default: rd_index[25+:5] = strct_uop[77-:5];
								endcase
								arch_hazard[0] = 'b0;
							end
							3'd0, 3'd2, 3'd4, 3'd6: begin
								case (1'b1)
									strct_uop[60]: rd_index[15+:5] = strct_uop[65-:5];
									strct_uop[66]: rd_index[15+:5] = strct_uop[71-:5];
									default: rd_index[15+:5] = strct_uop[77-:5];
								endcase
								arch_hazard[0] = 'b0;
							end
						endcase
				endcase
			3'd3, 3'd6:
				case (strct_uop[2-:3])
					3'd0, 3'd4: begin
						rd_index[0+:5] = (strct_uop[72] ? strct_uop[77-:5] : strct_uop[65-:5]);
						rd_index[5+:5] = strct_uop[71-:5];
						arch_hazard[0] = 'b0;
					end
					3'd1: begin
						rd_index[10+:5] = (strct_uop[72] ? strct_uop[77-:5] : strct_uop[65-:5]);
						rd_index[5+:5] = strct_uop[71-:5];
						arch_hazard[0] = 'b0;
					end
					3'd2: begin
						rd_index[0+:5] = (strct_uop[72] ? strct_uop[77-:5] : strct_uop[65-:5]);
						rd_index[10+:5] = strct_uop[71-:5];
						arch_hazard[0] = 'b0;
					end
					3'd3, 3'd6:
						case (strct_uop[28-:3])
							3'd0, 3'd4: begin
								rd_index[15+:5] = (strct_uop[72] ? strct_uop[77-:5] : strct_uop[65-:5]);
								rd_index[20+:5] = strct_uop[71-:5];
								arch_hazard[0] = 'b0;
							end
							3'd1: begin
								rd_index[25+:5] = (strct_uop[72] ? strct_uop[77-:5] : strct_uop[65-:5]);
								rd_index[20+:5] = strct_uop[71-:5];
								arch_hazard[0] = 'b0;
							end
							3'd2: begin
								rd_index[15+:5] = (strct_uop[72] ? strct_uop[77-:5] : strct_uop[65-:5]);
								rd_index[25+:5] = strct_uop[71-:5];
								arch_hazard[0] = 'b0;
							end
							3'd6: begin
								if (strct_uop[20] == 'b0)
									rd_index[0+:5] = strct_uop[71-:5];
								else
									rd_index[10+:5] = strct_uop[71-:5];
								rd_index[15+:5] = (strct_uop[72] ? strct_uop[77-:5] : strct_uop[65-:5]);
								arch_hazard[0] = 'b0;
							end
							3'd3: begin
								if (strct_uop[20] == 'b0)
									rd_index[0+:5] = strct_uop[71-:5];
								else
									rd_index[10+:5] = strct_uop[71-:5];
								rd_index[25+:5] = (strct_uop[72] ? strct_uop[77-:5] : strct_uop[65-:5]);
								arch_hazard[0] = 'b0;
							end
						endcase
					3'd7:
						case (strct_uop[28-:3])
							3'd0, 3'd4: begin
								rd_index[15+:5] = (strct_uop[72] ? strct_uop[77-:5] : strct_uop[65-:5]);
								rd_index[20+:5] = strct_uop[71-:5];
								arch_hazard[0] = 'b0;
							end
							3'd2: begin
								rd_index[15+:5] = (strct_uop[72] ? strct_uop[77-:5] : strct_uop[65-:5]);
								rd_index[25+:5] = strct_uop[71-:5];
								arch_hazard[0] = 'b0;
							end
							3'd1: begin
								rd_index[20+:5] = (strct_uop[72] ? strct_uop[77-:5] : strct_uop[65-:5]);
								rd_index[25+:5] = strct_uop[71-:5];
								arch_hazard[0] = 'b0;
							end
							3'd7: arch_hazard[0] = 'b1;
						endcase
				endcase
			3'd7:
				case ({strct_uop[2-:3], strct_uop[28-:3]})
					6'h00, 6'h01, 6'h02, 6'h04, 6'h03, 6'h06, 6'h07: begin
						rd_index[0+:5] = strct_uop[77-:5];
						rd_index[5+:5] = strct_uop[71-:5];
						rd_index[10+:5] = strct_uop[65-:5];
						arch_hazard[0] = 'b0;
					end
					6'h08, 6'h10, 6'h20, 6'h18, 6'h30, 6'h38: begin
						rd_index[15+:5] = strct_uop[77-:5];
						rd_index[20+:5] = strct_uop[71-:5];
						rd_index[25+:5] = strct_uop[65-:5];
						arch_hazard[0] = 'b0;
					end
					6'h0c, 6'h0e: begin
						rd_index[5+:5] = strct_uop[71-:5];
						rd_index[10+:5] = strct_uop[65-:5];
						rd_index[15+:5] = strct_uop[77-:5];
						arch_hazard[0] = 'b0;
					end
					6'h09, 6'h0a, 6'h0b: begin
						rd_index[5+:5] = strct_uop[71-:5];
						rd_index[10+:5] = strct_uop[65-:5];
						rd_index[25+:5] = strct_uop[77-:5];
						arch_hazard[0] = 'b0;
					end
					6'h14, 6'h16: begin
						rd_index[0+:5] = strct_uop[77-:5];
						rd_index[10+:5] = strct_uop[65-:5];
						rd_index[15+:5] = strct_uop[71-:5];
						arch_hazard[0] = 'b0;
					end
					6'h11, 6'h12, 6'h13: begin
						rd_index[0+:5] = strct_uop[77-:5];
						rd_index[10+:5] = strct_uop[65-:5];
						rd_index[25+:5] = strct_uop[71-:5];
						arch_hazard[0] = 'b0;
					end
					6'h24, 6'h26: begin
						rd_index[0+:5] = strct_uop[77-:5];
						rd_index[5+:5] = strct_uop[71-:5];
						rd_index[15+:5] = strct_uop[65-:5];
						arch_hazard[0] = 'b0;
					end
					6'h21, 6'h22, 6'h23: begin
						rd_index[0+:5] = strct_uop[77-:5];
						rd_index[5+:5] = strct_uop[71-:5];
						rd_index[25+:5] = strct_uop[65-:5];
						arch_hazard[0] = 'b0;
					end
					6'h1c: begin
						rd_index[10+:5] = strct_uop[65-:5];
						rd_index[15+:5] = strct_uop[77-:5];
						rd_index[20+:5] = strct_uop[71-:5];
						arch_hazard[0] = 'b0;
					end
					6'h1a: begin
						rd_index[10+:5] = strct_uop[71-:5];
						rd_index[15+:5] = strct_uop[77-:5];
						rd_index[25+:5] = strct_uop[65-:5];
						arch_hazard[0] = 'b0;
					end
					6'h19: begin
						rd_index[10+:5] = strct_uop[77-:5];
						rd_index[20+:5] = strct_uop[71-:5];
						rd_index[25+:5] = strct_uop[65-:5];
						arch_hazard[0] = 'b0;
					end
					6'h34: begin
						rd_index[0+:5] = strct_uop[65-:5];
						rd_index[15+:5] = strct_uop[77-:5];
						rd_index[20+:5] = strct_uop[71-:5];
						arch_hazard[0] = 'b0;
					end
					6'h32: begin
						rd_index[0+:5] = strct_uop[71-:5];
						rd_index[15+:5] = strct_uop[77-:5];
						rd_index[25+:5] = strct_uop[65-:5];
						arch_hazard[0] = 'b0;
					end
					6'h31: begin
						rd_index[0+:5] = strct_uop[77-:5];
						rd_index[20+:5] = strct_uop[71-:5];
						rd_index[25+:5] = strct_uop[65-:5];
						arch_hazard[0] = 'b0;
					end
					default: arch_hazard[0] = 'b1;
				endcase
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
