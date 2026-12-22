// 原始实现  hdl/verilog/rvv/design/rvv_backend_pmtrdt_unit_reduction_alu.sv
// CoralNPU M4 | rvv_backend_pmtrdt_unit_reduction_alu | SV → Verilog
module rvv_backend_pmtrdt_unit_reduction_alu (
	src1_i,
	src2_i,
	ctrl_i,
	dst_o
);
	reg _sv2v_0;
	parameter ALU_WIDTH = 32;
	localparam signed [31:0] ALU_BYTE = ALU_WIDTH / 32'sd8;
	input [(ALU_BYTE * 8) - 1:0] src1_i;  // 输入 源
	input [(ALU_BYTE * 8) - 1:0] src2_i;  // 输入 源
	input wire [50:0] ctrl_i;  // 输入 控制
	output reg [(ALU_BYTE * 8) - 1:0] dst_o;  // 输出 目的
	reg [(ALU_BYTE * 9) - 1:0] src1_tmp;
	reg [(ALU_BYTE * 9) - 1:0] src2_tmp;
	reg [ALU_BYTE - 1:0] cin;
	wire [ALU_BYTE - 1:0] cout;
	wire [(ALU_BYTE * 8) - 1:0] sum_dst;
	wire [(ALU_BYTE * 8) - 1:0] and_dst;
	wire [(ALU_BYTE * 8) - 1:0] or_dst;
	wire [(ALU_BYTE * 8) - 1:0] xor_dst;
	wire [ALU_BYTE - 1:0] lt;
	reg [ALU_BYTE - 1:0] elem_lt;
	reg [ALU_BYTE - 1:0] is_msb_byte;
	reg [ALU_BYTE - 1:0] is_lsb_byte;
	genvar _gv_i_47;
	always @(*) begin
		if (_sv2v_0)
			;
		case (ctrl_i[4-:3])
			3'd5: begin : sv2v_autoblock_1
				reg signed [31:0] b;
				for (b = 0; b < ALU_BYTE; b = b + 1)
					begin : sv2v_autoblock_2
						reg signed [31:0] msb_idx;
						is_msb_byte[b] = (b & 7) == 7;
						is_lsb_byte[b] = (b & 7) == 0;
						msb_idx = b | 7;
						if (msb_idx >= ALU_BYTE)
							msb_idx = ALU_BYTE - 'b1;
						elem_lt[b] = lt[msb_idx];
					end
			end
			3'd4: begin : sv2v_autoblock_3
				reg signed [31:0] b;
				for (b = 0; b < ALU_BYTE; b = b + 1)
					begin : sv2v_autoblock_4
						reg signed [31:0] msb_idx;
						is_msb_byte[b] = (b & 3) == 3;
						is_lsb_byte[b] = (b & 3) == 0;
						msb_idx = b | 3;
						if (msb_idx >= ALU_BYTE)
							msb_idx = ALU_BYTE - 'b1;
						elem_lt[b] = lt[msb_idx];
					end
			end
			3'd3: begin : sv2v_autoblock_5
				reg signed [31:0] b;
				for (b = 0; b < ALU_BYTE; b = b + 1)
					begin : sv2v_autoblock_6
						reg signed [31:0] msb_idx;
						is_msb_byte[b] = (b & 1) == 1;
						is_lsb_byte[b] = (b & 1) == 0;
						msb_idx = b | 1;
						if (msb_idx >= ALU_BYTE)
							msb_idx = ALU_BYTE - 'b1;
						elem_lt[b] = lt[msb_idx];
					end
			end
			default: begin : sv2v_autoblock_7
				reg signed [31:0] b;
				for (b = 0; b < ALU_BYTE; b = b + 1)
					begin
						is_msb_byte[b] = 1'b1;
						is_lsb_byte[b] = 1'b1;
						elem_lt[b] = lt[b];
					end
			end
		endcase
	end
	localparam VREDMAX = 6'b000111;
	localparam VREDMIN = 6'b000101;
	generate
		for (_gv_i_47 = 0; _gv_i_47 < ALU_BYTE; _gv_i_47 = _gv_i_47 + 1) begin : gen_src2_tmp
			localparam i = _gv_i_47;
			always @(*) begin
				if (_sv2v_0)
					;
				case (ctrl_i[13-:6])
					VREDMAX, VREDMIN: src2_tmp[i * 9+:9] = (is_msb_byte[i] ? {src2_i[(i * 8) + 7], src2_i[i * 8+:8]} : {1'b0, src2_i[i * 8+:8]});
					default: src2_tmp[i * 9+:9] = {1'b0, src2_i[i * 8+:8]};
				endcase
			end
		end
	endgenerate
	localparam VREDMAXU = 6'b000110;
	localparam VREDMINU = 6'b000100;
	generate
		for (_gv_i_47 = 0; _gv_i_47 < ALU_BYTE; _gv_i_47 = _gv_i_47 + 1) begin : gen_src1_tmp
			localparam i = _gv_i_47;
			always @(*) begin
				if (_sv2v_0)
					;
				case (ctrl_i[13-:6])
					VREDMAX, VREDMIN: src1_tmp[i * 9+:9] = (is_msb_byte[i] ? ~{src1_i[(i * 8) + 7], src1_i[i * 8+:8]} : ~{1'b0, src1_i[i * 8+:8]});
					VREDMAXU, VREDMINU: src1_tmp[i * 9+:9] = ~{1'b0, src1_i[i * 8+:8]};
					default: src1_tmp[i * 9+:9] = {1'b0, src1_i[i * 8+:8]};
				endcase
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		case (ctrl_i[13-:6])
			VREDMAXU, VREDMAX, VREDMINU, VREDMIN: cin[0] = ~1'b0;
			default: cin[0] = 1'b0;
		endcase
	end
	generate
		for (_gv_i_47 = 1; _gv_i_47 < ALU_BYTE; _gv_i_47 = _gv_i_47 + 1) begin : gen_cin
			localparam i = _gv_i_47;
			always @(*) begin
				if (_sv2v_0)
					;
				case (ctrl_i[13-:6])
					VREDMAXU, VREDMAX, VREDMINU, VREDMIN: cin[i] = (is_lsb_byte[i] ? ~1'b0 : ~cout[i - 1]);
					default: cin[i] = (is_lsb_byte[i] ? 1'b0 : cout[i - 1]);
				endcase
			end
		end
	endgenerate
	localparam VMUNARY0 = 6'b010100;
	localparam VREDAND = 6'b000001;
	localparam VREDOR = 6'b000010;
	localparam VREDSUM = 6'b000000;
	localparam VWREDSUM = 6'b110001;
	localparam VWREDSUMU = 6'b110000;
	localparam VWRXUNARY0 = 6'b010000;
	generate
		for (_gv_i_47 = 0; _gv_i_47 < ALU_BYTE; _gv_i_47 = _gv_i_47 + 1) begin : gen_byte_alu
			localparam i = _gv_i_47;
			assign {cout[i], sum_dst[i * 8+:8]} = (src2_tmp[i * 9+:9] + src1_tmp[i * 9+:9]) + cin[i];
			assign and_dst[i * 8+:8] = src2_i[(i * 8) + 7-:8] & src1_i[(i * 8) + 7-:8];
			assign or_dst[i * 8+:8] = src2_i[(i * 8) + 7-:8] | src1_i[(i * 8) + 7-:8];
			assign xor_dst[i * 8+:8] = src2_i[(i * 8) + 7-:8] ^ src1_i[(i * 8) + 7-:8];
			assign lt[i] = cout[i];
			always @(*) begin
				if (_sv2v_0)
					;
				case (ctrl_i[13-:6])
					VMUNARY0, VWRXUNARY0, VREDSUM, VWREDSUMU, VWREDSUM: dst_o[i * 8+:8] = sum_dst[(i * 8) + 7-:8];
					VREDMAXU, VREDMAX: dst_o[i * 8+:8] = (~elem_lt[i] ? src2_i[(i * 8) + 7-:8] : src1_i[(i * 8) + 7-:8]);
					VREDMINU, VREDMIN: dst_o[i * 8+:8] = (elem_lt[i] ? src2_i[(i * 8) + 7-:8] : src1_i[(i * 8) + 7-:8]);
					VREDAND: dst_o[i * 8+:8] = and_dst[i * 8+:8];
					VREDOR: dst_o[i * 8+:8] = or_dst[i * 8+:8];
					default: dst_o[i * 8+:8] = xor_dst[i * 8+:8];
				endcase
			end
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
