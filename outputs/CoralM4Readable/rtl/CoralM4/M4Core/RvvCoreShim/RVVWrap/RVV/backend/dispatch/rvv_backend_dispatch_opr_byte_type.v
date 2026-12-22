// 原始实现  hdl/verilog/rvv/design/rvv_backend_dispatch_opr_byte_type.sv
// CoralNPU M4 | rvv_backend_dispatch_opr_byte_type | SV → Verilog
module rvv_backend_dispatch_opr_byte_type (
	operand_byte_type_o,
	uop_info_i,
	v0_data_i
);
	reg _sv2v_0;
	localparam VLENB_WIDTH = 4;
	output wire [79:0] operand_byte_type_o;  // 输出 字节 type
	input wire [34:0] uop_info_i;  // 输入 uop info
	input wire [127:0] v0_data_i;  // 输入 v 数据
	reg [2:0] eew_max;
	reg [1:0] eew_max_shift;
	reg [1:0] vs2_eew_shift;
	reg [6:0] uop_vs2_start;
	wire [6:0] uop_vs2_offset;
	wire [127:0] vs2_ele_index;
	wire [15:0] vs2_enable;
	wire [15:0] vs2_enable_tmp;
	reg [6:0] ele_start;
	reg [1:0] vd_eew_shift;
	reg [6:0] uop_vd_start;
	reg [6:0] uop_vd_end;
	wire [127:0] vd_ele_index;
	wire [15:0] vd_enable;
	reg [6:0] uop_v0_start;
	reg [6:0] uop_v0_start_offset;
	reg [6:0] uop_v0_end;
	reg [6:0] uop_v0_end_offset;
	wire [15:0] v0_enable;
	wire [15:0] v0_enable_tmp;
	reg [31:0] vs2;
	reg [31:0] vd;
	reg [15:0] v0_strobe;
	genvar _gv_i_37;
	always @(*) begin
		if (_sv2v_0)
			;
		if (((uop_info_i[23-:3] == 3'd4) || (uop_info_i[20-:3] == 3'd4)) || (uop_info_i[26-:3] == 3'd4)) begin
			eew_max = 3'd4;
			eew_max_shift = 2'h2;
		end
		else if (((uop_info_i[23-:3] == 3'd3) || (uop_info_i[20-:3] == 3'd3)) || (uop_info_i[26-:3] == 3'd3)) begin
			eew_max = 3'd3;
			eew_max_shift = 2'h1;
		end
		else if (((uop_info_i[23-:3] == 3'd2) || (uop_info_i[20-:3] == 3'd2)) || (uop_info_i[26-:3] == 3'd2)) begin
			eew_max = 3'd2;
			eew_max_shift = 2'h0;
		end
		else if (((uop_info_i[23-:3] == 3'd1) || (uop_info_i[20-:3] == 3'd1)) || (uop_info_i[26-:3] == 3'd1)) begin
			eew_max = 3'd1;
			eew_max_shift = 2'h0;
		end
		else begin
			eew_max = 3'd0;
			eew_max_shift = 2'h0;
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		case (uop_info_i[20-:3])
			3'd2: vs2_eew_shift = 2'h0;
			3'd3: vs2_eew_shift = 2'h1;
			3'd4: vs2_eew_shift = 2'h2;
			default: vs2_eew_shift = 2'h0;
		endcase
	end
	function automatic [6:0] sv2v_cast_7;
		input reg [6:0] inp;  // 输入 inp
		sv2v_cast_7 = inp;
	endfunction
	assign uop_vs2_offset = sv2v_cast_7(VLENB_WIDTH - vs2_eew_shift);
	always @(*) begin
		if (_sv2v_0)
			;
		case (uop_info_i[31-:5])
			5'd10, 5'd4: uop_vs2_start = sv2v_cast_7(uop_info_i[34-:3]) << uop_vs2_offset;
			default:
				case ({eew_max, uop_info_i[20-:3]})
					6'h24, 6'h1b, 6'h12: uop_vs2_start = sv2v_cast_7(uop_info_i[34-:3]) << uop_vs2_offset;
					6'h23, 6'h1a: uop_vs2_start = sv2v_cast_7(uop_info_i[34:33]) << uop_vs2_offset;
					6'h22: uop_vs2_start = sv2v_cast_7(uop_info_i[34:34]) << uop_vs2_offset;
					default: uop_vs2_start = 'b0;
				endcase
		endcase
	end
	assign vs2_enable_tmp = v0_data_i[uop_vs2_start+:16];
	function automatic [7:0] sv2v_cast_8;
		input reg [7:0] inp;  // 输入 inp
		sv2v_cast_8 = inp;
	endfunction
	generate
		for (_gv_i_37 = 0; _gv_i_37 < 16; _gv_i_37 = _gv_i_37 + 1) begin : gen_vs2_byte_type
			localparam i = _gv_i_37;
			assign vs2_enable[i] = (uop_info_i[2] ? 1'b1 : vs2_enable_tmp[i >> vs2_eew_shift]);
			assign vs2_ele_index[i * 8+:8] = sv2v_cast_8(uop_vs2_start) + (i >> vs2_eew_shift);
			always @(*) begin
				if (_sv2v_0)
					;
				if (uop_info_i[0] & uop_info_i[1])
					vs2[i * 2+:2] = 2'b11;
				else if (vs2_ele_index[i * 8+:8] >= uop_info_i[10-:8])
					vs2[i * 2+:2] = 2'b01;
				else if (vs2_ele_index[i * 8+:8] < {1'b0, uop_info_i[17-:7]})
					vs2[i * 2+:2] = 2'b00;
				else
					vs2[i * 2+:2] = (vs2_enable[i] || uop_info_i[1] ? 2'b11 : 2'b10);
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		case (uop_info_i[26-:3])
			3'd2: vd_eew_shift = 2'h0;
			3'd3: vd_eew_shift = 2'h1;
			3'd4: vd_eew_shift = 2'h2;
			default: vd_eew_shift = 2'h0;
		endcase
	end
	function automatic signed [6:0] sv2v_cast_7_signed;
		input reg signed [6:0] inp;  // 输入 inp
		sv2v_cast_7_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		case ({eew_max, uop_info_i[26-:3]})
			6'h24, 6'h1b, 6'h12: begin
				ele_start = sv2v_cast_7(uop_info_i[34-:3]) << (VLENB_WIDTH - vd_eew_shift);
				uop_v0_start_offset = 'b0;
				uop_v0_end_offset = (16 >> vd_eew_shift) - 1'b1;
				uop_v0_start = ele_start;
				uop_v0_end = ele_start + uop_v0_end_offset;
				uop_vd_start = uop_v0_start;
				uop_vd_end = uop_v0_end;
			end
			6'h23, 6'h1a: begin
				ele_start = sv2v_cast_7(uop_info_i[34:33] << (VLENB_WIDTH - vd_eew_shift));
				uop_v0_start_offset = (uop_info_i[32] ? sv2v_cast_7_signed(16 >> eew_max_shift) : 'b0);
				uop_v0_end_offset = (uop_info_i[32] ? (16 >> vd_eew_shift) - 1'b1 : (16 >> eew_max_shift) - 1'b1);
				uop_v0_start = ele_start + uop_v0_start_offset;
				uop_v0_end = ele_start + uop_v0_end_offset;
				if (uop_info_i[31-:5] == 5'd7) begin
					uop_vd_start = ele_start;
					uop_vd_end = (ele_start + (16 >> vd_eew_shift)) - 1'b1;
				end
				else begin
					uop_vd_start = uop_v0_start;
					uop_vd_end = uop_v0_end;
				end
			end
			6'h22: begin
				ele_start = sv2v_cast_7(uop_info_i[34:34]) << VLENB_WIDTH;
				case (uop_info_i[33:32])
					2'd3: begin
						uop_v0_start_offset = 12;
						uop_v0_end_offset = 15;
					end
					2'd2: begin
						uop_v0_start_offset = 8;
						uop_v0_end_offset = 11;
					end
					2'd1: begin
						uop_v0_start_offset = 4;
						uop_v0_end_offset = 7;
					end
					default: begin
						uop_v0_start_offset = 'b0;
						uop_v0_end_offset = 3;
					end
				endcase
				uop_v0_start = ele_start + uop_v0_start_offset;
				uop_v0_end = ele_start + uop_v0_end_offset;
				if (uop_info_i[31-:5] == 5'd7) begin
					uop_vd_start = ele_start;
					uop_vd_end = (ele_start + (16 >> vd_eew_shift)) - 1'b1;
				end
				else begin
					uop_vd_start = uop_v0_start;
					uop_vd_end = uop_v0_end;
				end
			end
			default: begin
				ele_start = 'b0;
				uop_v0_start_offset = 'b0;
				uop_v0_end_offset = 'b0;
				uop_v0_start = uop_info_i[17-:7];
				uop_v0_end = uop_info_i[10-:8];
				uop_vd_start = uop_v0_start;
				uop_vd_end = uop_v0_end;
			end
		endcase
	end
	assign v0_enable_tmp = v0_data_i[ele_start+:16];
	generate
		for (_gv_i_37 = 0; _gv_i_37 < 16; _gv_i_37 = _gv_i_37 + 1) begin : gen_vd_byte_type
			localparam i = _gv_i_37;
			assign v0_enable[i] = (uop_info_i[2] ? 1'b1 : v0_enable_tmp[i >> vd_eew_shift]);
			assign vd_enable[i] = v0_enable[i];
			assign vd_ele_index[i * 8+:8] = sv2v_cast_8(ele_start) + (i >> vd_eew_shift);
			always @(*) begin
				if (_sv2v_0)
					;
				if (uop_info_i[0] & uop_info_i[1])
					v0_strobe[i] = 'b1;
				else if (vd_ele_index[i * 8+:8] >= uop_info_i[10-:8])
					v0_strobe[i] = 'b0;
				else if ((vd_ele_index[i * 8+:8] < {1'b0, uop_info_i[17-:7]}) || (vd_ele_index[i * 8+:8] < {1'b0, uop_v0_start}))
					v0_strobe[i] = 'b0;
				else if (vd_ele_index[i * 8+:8] > {1'b0, uop_v0_end})
					v0_strobe[i] = 'b0;
				else
					v0_strobe[i] = v0_enable[i] || uop_info_i[1];
			end
			always @(*) begin
				if (_sv2v_0)
					;
				case (uop_info_i[31-:5])
					5'd10, 5'd4:
						case (uop_info_i[26-:3])
							3'd4: vd[i * 2+:2] = (i < 4 ? 2'b11 : 2'b01);
							3'd3: vd[i * 2+:2] = (i < 2 ? 2'b11 : 2'b01);
							default: vd[i * 2+:2] = (i < 1 ? 2'b11 : 2'b01);
						endcase
					default:
						if (uop_info_i[0] & uop_info_i[1])
							vd[i * 2+:2] = 2'b11;
						else if (vd_ele_index[i * 8+:8] >= uop_info_i[10-:8])
							vd[i * 2+:2] = 2'b01;
						else if ((vd_ele_index[i * 8+:8] < {1'b0, uop_info_i[17-:7]}) || (vd_ele_index[i * 8+:8] < {1'b0, uop_vd_start}))
							vd[i * 2+:2] = 2'b00;
						else if (vd_ele_index[i * 8+:8] > {1'b0, uop_vd_end})
							vd[i * 2+:2] = 2'b10;
						else
							vd[i * 2+:2] = (vd_enable[i] || uop_info_i[1] ? 2'b11 : 2'b10);
				endcase
			end
		end
	endgenerate
	assign operand_byte_type_o[79-:32] = vs2;
	assign operand_byte_type_o[47-:32] = vd;
	assign operand_byte_type_o[15-:16] = v0_strobe;
	initial _sv2v_0 = 0;
endmodule
