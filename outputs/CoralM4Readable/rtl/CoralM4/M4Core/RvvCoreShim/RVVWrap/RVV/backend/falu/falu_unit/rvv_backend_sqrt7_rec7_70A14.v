// 原始实现  hdl/verilog/rvv/design/rvv_backend_sqrt7_rec7.sv
// CoralNPU M4 | rvv_backend_sqrt7_rec7_70A14 | SV → Verilog
module rvv_backend_sqrt7_rec7_70A14 (
	clk_i,
	rst_n_i,
	operand_i,
	vs1_i,
	rnd_mode_i,
	tag_i,
	in_valid_i,
	in_ready_o,
	flush_i,
	result_o,
	tbl_status_o,
	tag_o,
	out_valid_o,
	out_ready_i
);
	reg _sv2v_0;
	localparam CANO_NAN_SIGN = 1'b0;
	localparam CANO_NAN_EXP = 8'hff;
	localparam CANO_NAN_MAN = 23'h400000;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input [31:0] operand_i;  // 输入 operand
	input [4:0] vs1_i;  // 输入 vs
	input wire [2:0] rnd_mode_i;  // 输入 rnd 模式
	input wire [35:0] tag_i;  // 输入 标签
	input wire in_valid_i;  // 输入 in 有效
	output wire in_ready_o;  // 输出 in 就绪
	input wire flush_i;  // 输入 冲刷
	output wire [31:0] result_o;  // 输出 result
	output wire [4:0] tbl_status_o;  // 输出 tbl 状态
	output wire [35:0] tag_o;  // 输出 标签
	output wire out_valid_o;  // 输出 out 有效
	input wire out_ready_i;  // 输入 out 就绪
	wire rec7_vld;
	wire stall_pip;
	wire invld;
	wire sign_in;
	wire [7:0] exp_in;
	wire [22:0] man_in;
	wire pip1_infinite;
	wire pip1_NaN;
	wire pip1_qNaN;
	wire pip1_zero;
	wire [4:0] pip1_lead_z;
	wire [7:0] pip1_exp_normed;
	wire [6:0] pip1_man_index;
	wire [7:0] pip2_sqrt7_exp;
	wire [8:0] pip2_sqrt7_exp_bf_sft;
	wire [7:0] pip2_rec7_exp;
	reg [6:0] pip2_sqrt7_man;
	reg [6:0] pip2_rec7_man;
	wire pip2_subn;
	wire pip3_rec7_exp_subn;
	wire pip3_rec7_unused_bit;
	wire [22:0] pip3_rec7_man_normed;
	wire [1:0] pip3_rec7_rnd_bit;
	reg sqrt7_result_sign;
	reg [7:0] sqrt7_result_exp;
	reg [22:0] sqrt7_result_man;
	wire [31:0] sqrt7_result;
	reg [4:0] sqrt7_result_excp;
	reg rec7_result_sign;
	reg [7:0] rec7_result_exp;
	reg [22:0] rec7_result_man;
	wire [31:0] rec7_result;
	reg [4:0] rec7_result_excp;
	reg pip1_vld;
	reg pip1_sqrt7_vld;
	reg pip1_sign;
	reg [2:0] pip1_rnd;
	reg [7:0] pip1_exp;
	reg [22:0] pip1_man;
	reg pip1_subn;
	reg [35:0] pip1_tag;
	reg pip2_vld;
	reg pip2_sqrt7_vld;
	reg pip2_sign;
	reg [2:0] pip2_rnd;
	reg [7:0] pip2_exp;
	reg [22:0] pip2_man;
	reg pip2_infinite;
	reg pip2_NaN;
	reg pip2_qNaN;
	reg pip2_zero;
	reg pip2_lead_z_eq_z;
	reg [35:0] pip2_tag;
	reg [7:0] pip2_exp_normed;
	reg [6:0] pip2_man_index;
	reg pip3_vld;
	reg pip3_sqrt7_vld;
	reg pip3_sign;
	reg [2:0] pip3_rnd;
	reg [7:0] pip3_exp;
	reg [22:0] pip3_man;
	reg pip3_infinite;
	reg pip3_NaN;
	reg pip3_qNaN;
	reg pip3_zero;
	reg [7:0] pip3_sqrt7_exp;
	reg [7:0] pip3_rec7_exp;
	reg [6:0] pip3_sqrt7_man;
	reg [6:0] pip3_rec7_man;
	reg [35:0] pip3_tag;
	reg pip4_vld;
	reg pip4_sqrt7_vld;
	reg [31:0] pip4_sqrt7_result;
	reg [31:0] pip4_rec7_result;
	reg [4:0] pip4_sqrt7_fexp;
	reg [4:0] pip4_rec7_fexp;
	reg [35:0] pip4_tag;
	assign rec7_vld = vs1_i[0];
	assign invld = (in_valid_i & in_ready_o) & !flush_i;
	assign stall_pip = out_valid_o & !out_ready_i;
	assign sign_in = operand_i[31];
	assign exp_in = operand_i[30-:8];
	assign man_in = operand_i[22:0];
	assign pip1_infinite = (pip1_exp == {8 {1'sb1}}) && (pip1_man == {23 {1'sb0}});
	assign pip1_NaN = (pip1_exp == {8 {1'sb1}}) && (pip1_man != {23 {1'sb0}});
	assign pip1_qNaN = pip1_NaN && (pip1_man[22] == 1'b1);
	assign pip1_zero = (pip1_exp == {8 {1'sb0}}) && (pip1_man == {23 {1'sb0}});
	function [4:0] leading_zero_cnt;
		input [22:0] mantissa;  // 输入 尾数
		reg [11:0] level1_data;
		reg [5:0] level2_data;
		reg [2:0] level3_data;
		reg [1:0] level4_adder;
		reg level1_add;
		reg level2_add;
		reg level3_add;
		begin
			level1_add = !(|mantissa[22:11]);
			level1_data = (|mantissa[22:11] ? mantissa[22:11] : mantissa[11:0]);
			level2_add = !(|level1_data[11:6]);
			level2_data = (|level1_data[11:6] ? level1_data[11:6] : level1_data[5:0]);
			level3_add = !(|level2_data[5:3]);
			level3_data = (|level2_data[5:3] ? level2_data[5:3] : level2_data[2:0]);
			if (level3_data[2])
				level4_adder = 2'b00;
			else if (level3_data[1])
				level4_adder = 2'b01;
			else
				level4_adder = 2'b10;
			leading_zero_cnt = ((({5 {level1_add}} & 5'd11) + ({5 {level2_add}} & 5'd6)) + ({5 {level3_add}} & 5'd3)) + level4_adder;
		end
	endfunction
	assign pip1_lead_z = leading_zero_cnt(pip1_man);
	assign pip1_exp_normed = (pip1_subn ? 8'h00 - pip1_lead_z : pip1_exp);
	function [6:0] man7_normed;
		input subn;  // 输入 subn
		input [7:0] exp;  // 输入 指数
		input [22:0] man;  // 输入 man
		reg [7:0] subn_sft_cnt;
		reg [22:0] man_shifted;
		begin
			subn_sft_cnt = 8'b00000001 - exp;
			man_shifted = man << subn_sft_cnt;
			man7_normed = (subn ? man_shifted[22-:7] : man[22-:7]);
		end
	endfunction
	assign pip1_man_index = man7_normed(pip1_subn, pip1_exp_normed, pip1_man);
	assign pip2_subn = (pip2_exp == 8'h00) && |pip2_man;
	assign pip2_sqrt7_exp_bf_sft = 9'h17c - {pip2_subn & !pip2_lead_z_eq_z, pip2_exp_normed};
	assign pip2_sqrt7_exp = pip2_sqrt7_exp_bf_sft[8:1];
	assign pip2_rec7_exp = 8'hfd - pip2_exp_normed;
	assign pip3_rec7_exp_subn = (pip3_rec7_exp == {8 {1'sb0}}) || (pip3_rec7_exp == {8 {1'sb1}});
	assign {pip3_rec7_unused_bit, pip3_rec7_man_normed} = {1'b1, pip3_rec7_man, 16'b0000000000000000} >> (7'b0000001 - pip3_rec7_exp);
	assign in_ready_o = ~stall_pip;
	assign out_valid_o = pip4_vld;
	assign tag_o = pip4_tag;
	assign result_o = (pip4_sqrt7_vld ? pip4_sqrt7_result : pip4_rec7_result);
	assign tbl_status_o = (pip4_sqrt7_vld ? pip4_sqrt7_fexp : pip4_rec7_fexp);
	always @(posedge clk_i or negedge rst_n_i)
		if (!rst_n_i) begin
			pip1_vld <= 1'sb0;
			pip1_sqrt7_vld <= 1'sb0;
			pip1_sign <= 1'sb0;
			pip1_rnd <= 3'b000;
			pip1_exp <= 1'sb0;
			pip1_man <= 1'sb0;
			pip1_subn <= 1'sb0;
			pip1_tag <= 1'sb0;
			pip2_vld <= 1'sb0;
			pip2_sqrt7_vld <= 1'sb0;
			pip2_sign <= 1'sb0;
			pip2_rnd <= 3'b000;
			pip2_exp <= 1'sb0;
			pip2_man <= 1'sb0;
			pip2_infinite <= 1'sb0;
			pip2_NaN <= 1'sb0;
			pip2_qNaN <= 1'sb0;
			pip2_zero <= 1'sb0;
			pip2_lead_z_eq_z <= 1'sb0;
			pip2_tag <= 1'sb0;
			pip2_exp_normed <= 1'sb0;
			pip2_man_index <= 1'sb0;
			pip3_vld <= 1'sb0;
			pip3_sqrt7_vld <= 1'sb0;
			pip3_sign <= 1'sb0;
			pip3_rnd <= 3'b000;
			pip3_exp <= 1'sb0;
			pip3_man <= 1'sb0;
			pip3_infinite <= 1'sb0;
			pip3_NaN <= 1'sb0;
			pip3_qNaN <= 1'sb0;
			pip3_zero <= 1'sb0;
			pip3_sqrt7_exp <= 1'sb0;
			pip3_rec7_exp <= 1'sb0;
			pip3_sqrt7_man <= 1'sb0;
			pip3_rec7_man <= 1'sb0;
			pip3_tag <= 1'sb0;
			pip4_vld <= 1'sb0;
			pip4_sqrt7_vld <= 1'sb0;
			pip4_sqrt7_result <= 1'sb0;
			pip4_rec7_result <= 1'sb0;
			pip4_sqrt7_fexp <= 1'sb0;
			pip4_rec7_fexp <= 1'sb0;
			pip4_tag <= 1'sb0;
		end
		else if (flush_i) begin
			pip1_vld <= 1'b0;
			pip2_vld <= 1'b0;
			pip3_vld <= 1'b0;
			pip4_vld <= 1'b0;
		end
		else if (!stall_pip) begin
			if (invld) begin
				pip1_vld <= 1'b1;
				pip1_sqrt7_vld <= !rec7_vld;
				pip1_sign <= sign_in;
				pip1_rnd <= rnd_mode_i;
				pip1_exp <= exp_in;
				pip1_man <= man_in;
				pip1_subn <= (exp_in == {8 {1'sb0}}) && (man_in != {23 {1'sb0}});
				pip1_tag <= tag_i;
			end
			else
				pip1_vld <= 1'b0;
			pip2_vld <= pip1_vld;
			pip2_sqrt7_vld <= pip1_sqrt7_vld;
			pip2_sign <= pip1_sign;
			pip2_rnd <= pip1_rnd;
			pip2_exp <= pip1_exp;
			pip2_man <= pip1_man;
			pip2_infinite <= pip1_infinite;
			pip2_NaN <= pip1_NaN;
			pip2_qNaN <= pip1_qNaN;
			pip2_zero <= pip1_zero;
			pip2_lead_z_eq_z <= pip1_lead_z == {5 {1'sb0}};
			pip2_tag <= pip1_tag;
			pip2_exp_normed <= pip1_exp_normed;
			pip2_man_index <= pip1_man_index;
			pip3_vld <= pip2_vld;
			pip3_sqrt7_vld <= pip2_sqrt7_vld;
			pip3_sign <= pip2_sign;
			pip3_rnd <= pip2_rnd;
			pip3_exp <= pip2_exp;
			pip3_man <= pip2_man;
			pip3_infinite <= pip2_infinite;
			pip3_NaN <= pip2_NaN;
			pip3_qNaN <= pip2_qNaN;
			pip3_zero <= pip2_zero;
			pip3_sqrt7_exp <= pip2_sqrt7_exp;
			pip3_rec7_exp <= pip2_rec7_exp;
			pip3_sqrt7_man <= pip2_sqrt7_man;
			pip3_rec7_man <= pip2_rec7_man;
			pip3_tag <= pip2_tag;
			pip4_vld <= pip3_vld;
			pip4_sqrt7_vld <= pip3_sqrt7_vld;
			pip4_sqrt7_result <= {sqrt7_result_sign, sqrt7_result_exp, sqrt7_result_man};
			pip4_rec7_result <= {rec7_result_sign, rec7_result_exp, rec7_result_man};
			pip4_sqrt7_fexp <= (pip3_qNaN ? {5 {1'sb0}} : sqrt7_result_excp);
			pip4_rec7_fexp <= (pip3_qNaN ? {5 {1'sb0}} : rec7_result_excp);
			pip4_tag <= pip3_tag;
		end
	always @(*) begin
		if (_sv2v_0)
			;
		sqrt7_result_excp = 1'sb0;
		if (pip3_zero) begin
			sqrt7_result_sign = pip3_sign;
			sqrt7_result_exp = 1'sb1;
			sqrt7_result_man = 1'sb0;
			sqrt7_result_excp[3] = 1'b1;
		end
		else if (pip3_sign) begin
			sqrt7_result_sign = CANO_NAN_SIGN;
			sqrt7_result_exp = CANO_NAN_EXP;
			sqrt7_result_man = CANO_NAN_MAN;
			sqrt7_result_excp[4] = 1'b1;
		end
		else if (pip3_infinite) begin
			sqrt7_result_sign = pip3_sign;
			sqrt7_result_exp = 1'sb0;
			sqrt7_result_man = 1'sb0;
		end
		else if (pip3_NaN) begin
			sqrt7_result_sign = CANO_NAN_SIGN;
			sqrt7_result_exp = CANO_NAN_EXP;
			sqrt7_result_man = CANO_NAN_MAN;
			sqrt7_result_excp[4] = 1'b1;
		end
		else begin
			sqrt7_result_sign = pip3_sign;
			sqrt7_result_exp = pip3_sqrt7_exp;
			sqrt7_result_man = {pip3_sqrt7_man, 16'h0000};
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		rec7_result_excp = 1'sb0;
		if (pip3_zero) begin
			rec7_result_sign = pip3_sign;
			rec7_result_exp = 1'sb1;
			rec7_result_man = 1'sb0;
			rec7_result_excp[3] = 1'b1;
		end
		else if (pip3_infinite) begin
			rec7_result_sign = pip3_sign;
			rec7_result_exp = 1'sb0;
			rec7_result_man = 1'sb0;
		end
		else if (pip3_NaN) begin
			rec7_result_sign = CANO_NAN_SIGN;
			rec7_result_exp = CANO_NAN_EXP;
			rec7_result_man = CANO_NAN_MAN;
			rec7_result_excp[4] = 1'b1;
		end
		else if ((pip3_exp == 8'b00000000) && |pip3_man) begin
			if (|pip3_man[22:21]) begin
				rec7_result_sign = pip3_sign;
				rec7_result_exp = pip3_rec7_exp;
				rec7_result_man = {pip3_rec7_man, 16'b0000000000000000};
			end
			else begin
				rec7_result_excp[0] = 1'b1;
				rec7_result_excp[2] = 1'b1;
				rec7_result_sign = pip3_sign;
				if (pip3_sign) begin
					if ((pip3_rnd == 3'd3) || (pip3_rnd == 3'd1)) begin
						rec7_result_exp = 8'b11111110;
						rec7_result_man = 1'sb1;
					end
					else begin
						rec7_result_exp = 1'sb1;
						rec7_result_man = 1'sb0;
					end
				end
				else if ((pip3_rnd == 3'd2) || (pip3_rnd == 3'd1)) begin
					rec7_result_exp = 8'b11111110;
					rec7_result_man = 1'sb1;
				end
				else begin
					rec7_result_exp = 1'sb1;
					rec7_result_man = 1'sb0;
				end
			end
		end
		else if (pip3_rec7_exp_subn) begin
			rec7_result_sign = pip3_sign;
			rec7_result_exp = 1'sb0;
			rec7_result_man = pip3_rec7_man_normed;
		end
		else begin
			rec7_result_sign = pip3_sign;
			rec7_result_exp = pip3_rec7_exp;
			rec7_result_man = {pip3_rec7_man, 16'b0000000000000000};
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		case ({pip2_exp_normed[0], pip2_man_index[6:1]})
			7'h00: pip2_sqrt7_man = 7'd52;
			7'h01: pip2_sqrt7_man = 7'd51;
			7'h02: pip2_sqrt7_man = 7'd50;
			7'h03: pip2_sqrt7_man = 7'd48;
			7'h04: pip2_sqrt7_man = 7'd47;
			7'h05: pip2_sqrt7_man = 7'd46;
			7'h06: pip2_sqrt7_man = 7'd44;
			7'h07: pip2_sqrt7_man = 7'd43;
			7'h08: pip2_sqrt7_man = 7'd42;
			7'h09: pip2_sqrt7_man = 7'd41;
			7'h0a: pip2_sqrt7_man = 7'd40;
			7'h0b: pip2_sqrt7_man = 7'd39;
			7'h0c: pip2_sqrt7_man = 7'd38;
			7'h0d: pip2_sqrt7_man = 7'd36;
			7'h0e: pip2_sqrt7_man = 7'd35;
			7'h0f: pip2_sqrt7_man = 7'd34;
			7'h10: pip2_sqrt7_man = 7'd33;
			7'h11: pip2_sqrt7_man = 7'd32;
			7'h12: pip2_sqrt7_man = 7'd31;
			7'h13: pip2_sqrt7_man = 7'd30;
			7'h14: pip2_sqrt7_man = 7'd30;
			7'h15: pip2_sqrt7_man = 7'd29;
			7'h16: pip2_sqrt7_man = 7'd28;
			7'h17: pip2_sqrt7_man = 7'd27;
			7'h18: pip2_sqrt7_man = 7'd26;
			7'h19: pip2_sqrt7_man = 7'd25;
			7'h1a: pip2_sqrt7_man = 7'd24;
			7'h1b: pip2_sqrt7_man = 7'd23;
			7'h1c: pip2_sqrt7_man = 7'd23;
			7'h1d: pip2_sqrt7_man = 7'd22;
			7'h1e: pip2_sqrt7_man = 7'd21;
			7'h1f: pip2_sqrt7_man = 7'd20;
			7'h20: pip2_sqrt7_man = 7'd19;
			7'h21: pip2_sqrt7_man = 7'd19;
			7'h22: pip2_sqrt7_man = 7'd18;
			7'h23: pip2_sqrt7_man = 7'd17;
			7'h24: pip2_sqrt7_man = 7'd16;
			7'h25: pip2_sqrt7_man = 7'd16;
			7'h26: pip2_sqrt7_man = 7'd15;
			7'h27: pip2_sqrt7_man = 7'd14;
			7'h28: pip2_sqrt7_man = 7'd14;
			7'h29: pip2_sqrt7_man = 7'd13;
			7'h2a: pip2_sqrt7_man = 7'd12;
			7'h2b: pip2_sqrt7_man = 7'd12;
			7'h2c: pip2_sqrt7_man = 7'd11;
			7'h2d: pip2_sqrt7_man = 7'd10;
			7'h2e: pip2_sqrt7_man = 7'd10;
			7'h2f: pip2_sqrt7_man = 7'd9;
			7'h30: pip2_sqrt7_man = 7'd9;
			7'h31: pip2_sqrt7_man = 7'd8;
			7'h32: pip2_sqrt7_man = 7'd7;
			7'h33: pip2_sqrt7_man = 7'd7;
			7'h34: pip2_sqrt7_man = 7'd6;
			7'h35: pip2_sqrt7_man = 7'd6;
			7'h36: pip2_sqrt7_man = 7'd5;
			7'h37: pip2_sqrt7_man = 7'd4;
			7'h38: pip2_sqrt7_man = 7'd4;
			7'h39: pip2_sqrt7_man = 7'd3;
			7'h3a: pip2_sqrt7_man = 7'd3;
			7'h3b: pip2_sqrt7_man = 7'd2;
			7'h3c: pip2_sqrt7_man = 7'd2;
			7'h3d: pip2_sqrt7_man = 7'd1;
			7'h3e: pip2_sqrt7_man = 7'd1;
			7'h40: pip2_sqrt7_man = 7'd127;
			7'h41: pip2_sqrt7_man = 7'd125;
			7'h42: pip2_sqrt7_man = 7'd123;
			7'h43: pip2_sqrt7_man = 7'd121;
			7'h44: pip2_sqrt7_man = 7'd119;
			7'h45: pip2_sqrt7_man = 7'd118;
			7'h46: pip2_sqrt7_man = 7'd116;
			7'h47: pip2_sqrt7_man = 7'd114;
			7'h48: pip2_sqrt7_man = 7'd113;
			7'h49: pip2_sqrt7_man = 7'd111;
			7'h4a: pip2_sqrt7_man = 7'd109;
			7'h4b: pip2_sqrt7_man = 7'd108;
			7'h4c: pip2_sqrt7_man = 7'd106;
			7'h4d: pip2_sqrt7_man = 7'd105;
			7'h4e: pip2_sqrt7_man = 7'd103;
			7'h4f: pip2_sqrt7_man = 7'd102;
			7'h50: pip2_sqrt7_man = 7'd100;
			7'h51: pip2_sqrt7_man = 7'd99;
			7'h52: pip2_sqrt7_man = 7'd97;
			7'h53: pip2_sqrt7_man = 7'd96;
			7'h54: pip2_sqrt7_man = 7'd95;
			7'h55: pip2_sqrt7_man = 7'd93;
			7'h56: pip2_sqrt7_man = 7'd92;
			7'h57: pip2_sqrt7_man = 7'd91;
			7'h58: pip2_sqrt7_man = 7'd90;
			7'h59: pip2_sqrt7_man = 7'd88;
			7'h5a: pip2_sqrt7_man = 7'd87;
			7'h5b: pip2_sqrt7_man = 7'd86;
			7'h5c: pip2_sqrt7_man = 7'd85;
			7'h5d: pip2_sqrt7_man = 7'd84;
			7'h5e: pip2_sqrt7_man = 7'd83;
			7'h5f: pip2_sqrt7_man = 7'd82;
			7'h60: pip2_sqrt7_man = 7'd80;
			7'h61: pip2_sqrt7_man = 7'd79;
			7'h62: pip2_sqrt7_man = 7'd78;
			7'h63: pip2_sqrt7_man = 7'd77;
			7'h64: pip2_sqrt7_man = 7'd76;
			7'h65: pip2_sqrt7_man = 7'd75;
			7'h66: pip2_sqrt7_man = 7'd74;
			7'h67: pip2_sqrt7_man = 7'd73;
			7'h68: pip2_sqrt7_man = 7'd72;
			7'h69: pip2_sqrt7_man = 7'd71;
			7'h6a: pip2_sqrt7_man = 7'd70;
			7'h6b: pip2_sqrt7_man = 7'd70;
			7'h6c: pip2_sqrt7_man = 7'd69;
			7'h6d: pip2_sqrt7_man = 7'd68;
			7'h6e: pip2_sqrt7_man = 7'd67;
			7'h6f: pip2_sqrt7_man = 7'd66;
			7'h70: pip2_sqrt7_man = 7'd65;
			7'h71: pip2_sqrt7_man = 7'd64;
			7'h72: pip2_sqrt7_man = 7'd63;
			7'h73: pip2_sqrt7_man = 7'd63;
			7'h74: pip2_sqrt7_man = 7'd62;
			7'h75: pip2_sqrt7_man = 7'd61;
			7'h76: pip2_sqrt7_man = 7'd60;
			7'h77: pip2_sqrt7_man = 7'd59;
			7'h78: pip2_sqrt7_man = 7'd59;
			7'h79: pip2_sqrt7_man = 7'd58;
			7'h7a: pip2_sqrt7_man = 7'd57;
			7'h7b: pip2_sqrt7_man = 7'd56;
			7'h7c: pip2_sqrt7_man = 7'd56;
			7'h7d: pip2_sqrt7_man = 7'd55;
			7'h7e: pip2_sqrt7_man = 7'd54;
			7'h7f: pip2_sqrt7_man = 7'd53;
			default: pip2_sqrt7_man = 7'd0;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		case (pip2_man_index)
			7'd0: pip2_rec7_man = 7'd127;
			7'd1: pip2_rec7_man = 7'd125;
			7'd2: pip2_rec7_man = 7'd123;
			7'd3: pip2_rec7_man = 7'd121;
			7'd4: pip2_rec7_man = 7'd119;
			7'd5: pip2_rec7_man = 7'd117;
			7'd6: pip2_rec7_man = 7'd116;
			7'd7: pip2_rec7_man = 7'd114;
			7'd8: pip2_rec7_man = 7'd112;
			7'd9: pip2_rec7_man = 7'd110;
			7'd10: pip2_rec7_man = 7'd109;
			7'd11: pip2_rec7_man = 7'd107;
			7'd12: pip2_rec7_man = 7'd105;
			7'd13: pip2_rec7_man = 7'd104;
			7'd14: pip2_rec7_man = 7'd102;
			7'd15: pip2_rec7_man = 7'd100;
			7'd16: pip2_rec7_man = 7'd99;
			7'd17: pip2_rec7_man = 7'd97;
			7'd18: pip2_rec7_man = 7'd96;
			7'd19: pip2_rec7_man = 7'd94;
			7'd20: pip2_rec7_man = 7'd93;
			7'd21: pip2_rec7_man = 7'd91;
			7'd22: pip2_rec7_man = 7'd90;
			7'd23: pip2_rec7_man = 7'd88;
			7'd24: pip2_rec7_man = 7'd87;
			7'd25: pip2_rec7_man = 7'd85;
			7'd26: pip2_rec7_man = 7'd84;
			7'd27: pip2_rec7_man = 7'd83;
			7'd28: pip2_rec7_man = 7'd81;
			7'd29: pip2_rec7_man = 7'd80;
			7'd30: pip2_rec7_man = 7'd79;
			7'd31: pip2_rec7_man = 7'd77;
			7'd32: pip2_rec7_man = 7'd76;
			7'd33: pip2_rec7_man = 7'd75;
			7'd34: pip2_rec7_man = 7'd74;
			7'd35: pip2_rec7_man = 7'd72;
			7'd36: pip2_rec7_man = 7'd71;
			7'd37: pip2_rec7_man = 7'd70;
			7'd38: pip2_rec7_man = 7'd69;
			7'd39: pip2_rec7_man = 7'd68;
			7'd40: pip2_rec7_man = 7'd66;
			7'd41: pip2_rec7_man = 7'd65;
			7'd42: pip2_rec7_man = 7'd64;
			7'd43: pip2_rec7_man = 7'd63;
			7'd44: pip2_rec7_man = 7'd62;
			7'd45: pip2_rec7_man = 7'd61;
			7'd46: pip2_rec7_man = 7'd60;
			7'd47: pip2_rec7_man = 7'd59;
			7'd48: pip2_rec7_man = 7'd58;
			7'd49: pip2_rec7_man = 7'd57;
			7'd50: pip2_rec7_man = 7'd56;
			7'd51: pip2_rec7_man = 7'd55;
			7'd52: pip2_rec7_man = 7'd54;
			7'd53: pip2_rec7_man = 7'd53;
			7'd54: pip2_rec7_man = 7'd52;
			7'd55: pip2_rec7_man = 7'd51;
			7'd56: pip2_rec7_man = 7'd50;
			7'd57: pip2_rec7_man = 7'd49;
			7'd58: pip2_rec7_man = 7'd48;
			7'd59: pip2_rec7_man = 7'd47;
			7'd60: pip2_rec7_man = 7'd46;
			7'd61: pip2_rec7_man = 7'd45;
			7'd62: pip2_rec7_man = 7'd44;
			7'd63: pip2_rec7_man = 7'd43;
			7'd64: pip2_rec7_man = 7'd42;
			7'd65: pip2_rec7_man = 7'd41;
			7'd66: pip2_rec7_man = 7'd40;
			7'd67: pip2_rec7_man = 7'd40;
			7'd68: pip2_rec7_man = 7'd39;
			7'd69: pip2_rec7_man = 7'd38;
			7'd70: pip2_rec7_man = 7'd37;
			7'd71: pip2_rec7_man = 7'd36;
			7'd72: pip2_rec7_man = 7'd35;
			7'd73: pip2_rec7_man = 7'd35;
			7'd74: pip2_rec7_man = 7'd34;
			7'd75: pip2_rec7_man = 7'd33;
			7'd76: pip2_rec7_man = 7'd32;
			7'd77: pip2_rec7_man = 7'd31;
			7'd78: pip2_rec7_man = 7'd31;
			7'd79: pip2_rec7_man = 7'd30;
			7'd80: pip2_rec7_man = 7'd29;
			7'd81: pip2_rec7_man = 7'd28;
			7'd82: pip2_rec7_man = 7'd28;
			7'd83: pip2_rec7_man = 7'd27;
			7'd84: pip2_rec7_man = 7'd26;
			7'd85: pip2_rec7_man = 7'd25;
			7'd86: pip2_rec7_man = 7'd25;
			7'd87: pip2_rec7_man = 7'd24;
			7'd88: pip2_rec7_man = 7'd23;
			7'd89: pip2_rec7_man = 7'd23;
			7'd90: pip2_rec7_man = 7'd22;
			7'd91: pip2_rec7_man = 7'd21;
			7'd92: pip2_rec7_man = 7'd21;
			7'd93: pip2_rec7_man = 7'd20;
			7'd94: pip2_rec7_man = 7'd19;
			7'd95: pip2_rec7_man = 7'd19;
			7'd96: pip2_rec7_man = 7'd18;
			7'd97: pip2_rec7_man = 7'd17;
			7'd98: pip2_rec7_man = 7'd17;
			7'd99: pip2_rec7_man = 7'd16;
			7'd100: pip2_rec7_man = 7'd15;
			7'd101: pip2_rec7_man = 7'd15;
			7'd102: pip2_rec7_man = 7'd14;
			7'd103: pip2_rec7_man = 7'd14;
			7'd104: pip2_rec7_man = 7'd13;
			7'd105: pip2_rec7_man = 7'd12;
			7'd106: pip2_rec7_man = 7'd12;
			7'd107: pip2_rec7_man = 7'd11;
			7'd108: pip2_rec7_man = 7'd11;
			7'd109: pip2_rec7_man = 7'd10;
			7'd110: pip2_rec7_man = 7'd9;
			7'd111: pip2_rec7_man = 7'd9;
			7'd112: pip2_rec7_man = 7'd8;
			7'd113: pip2_rec7_man = 7'd8;
			7'd114: pip2_rec7_man = 7'd7;
			7'd115: pip2_rec7_man = 7'd7;
			7'd116: pip2_rec7_man = 7'd6;
			7'd117: pip2_rec7_man = 7'd5;
			7'd118: pip2_rec7_man = 7'd5;
			7'd119: pip2_rec7_man = 7'd4;
			7'd120: pip2_rec7_man = 7'd4;
			7'd121: pip2_rec7_man = 7'd3;
			7'd122: pip2_rec7_man = 7'd3;
			7'd123: pip2_rec7_man = 7'd2;
			7'd124: pip2_rec7_man = 7'd2;
			7'd125: pip2_rec7_man = 7'd1;
			7'd126: pip2_rec7_man = 7'd1;
			default: pip2_rec7_man = 7'd0;
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
