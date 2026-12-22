// 原始实现  hdl/verilog/rvv/design/rvv_backend_pmtrdt_unit_permutation.sv
// 直接子实例  7 个，按下方实例名查找
// CoralNPU M4 | rvv_backend_pmtrdt_unit_permutation | SV → Verilog
module rvv_backend_pmtrdt_unit_permutation (
	clk_i,
	rst_n_i,
	pmt_uop_valid_i,
	pmt_uop_i,
	pmt_uop_ready_o,
	pmt_res_valid_o,
	pmt_res_o,
	pmt_res_ready_i,
	rd_index_pmt2vrf_o,
	rd_data_vrf2pmt_i,
	rob_rptr_i,
	trap_flush_rvv_i
);
	reg _sv2v_0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input pmt_uop_valid_i;  // 输入 pmt uop 有效
	input wire [542:0] pmt_uop_i;  // 输入 pmt uop
	output wire pmt_uop_ready_o;  // 输出 pmt uop 就绪
	output wire pmt_res_valid_o;  // 输出 pmt res 有效
	output reg [260:0] pmt_res_o;  // 输出 pmt res
	input pmt_res_ready_i;  // 输入 pmt res 就绪
	output wire [4:0] rd_index_pmt2vrf_o;  // 输出 读 索引 pmt vrf
	input wire [127:0] rd_data_vrf2pmt_i;  // 输入 读 数据 vrf pmt
	input wire [3:0] rob_rptr_i;  // 输入 rob rptr
	input trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	localparam VLENB_WIDTH = 4;
	wire [70:0] pmt_ctrl_t0;
	wire [70:0] pmt_ctrl_t1;
	wire [70:0] pmt_ctrl_t2;
	reg [191:0] pmt_info_t0;
	wire [191:0] pmt_info_t1;
	reg [15:0] pmt_info_valid;
	wire pmt_info_ready;
	reg [143:0] pmt_data_t1;
	wire [143:0] pmt_data_t2;
	wire [15:0] pmt_t0_valid;
	wire [15:0] pmt_t1_valid;
	wire [15:0] pmt_t2_valid;
	wire [15:0] pmt_t0_ready;
	wire [15:0] pmt_t1_ready;
	wire [15:0] pmt_t2_ready;
	wire pmt_go;
	reg [191:0] slideup_info_t0;
	reg [191:0] slidedown_info_t0;
	reg [191:0] rgather_info_t0;
	reg [191:0] compress_info_t0;
	reg [543:0] slideup_offset;
	reg [15:0] slideup_overflow;
	reg [15:0] slideup_scalar_valid;
	reg [559:0] slidedown_offset;
	reg [15:0] slidedown_overflow;
	reg [15:0] slidedown_scalar_valid;
	reg [511:0] rgather_vs1;
	wire [255:0] double_vs1_data;
	reg [559:0] rgather_offset;
	reg [15:0] rgather_overflow;
	wire [127:0] compress_vs1;
	wire [127:0] compress_vs1_d;
	wire [127:0] compress_vs1_q;
	wire [127:0] compress_vmsof;
	reg [7:0] compress_vfirst;
	wire compress_overflow;
	reg [111:0] compress_offset;
	reg [15:0] compress_info_enable;
	reg [3:0] compress_cnt_d;
	wire [3:0] compress_cnt_q;
	wire compress_cnt_en;
	wire [6:0] last_element_index;
	wire [15:0] data_valid;
	wire [15:0] data_valid_zsof;
	reg [3:0] data_valid_zfirst;
	wire [15:0] data_write_enable;
	wire data_clear;
	genvar _gv_i_46;
	localparam OPFVF = 3'b101;
	localparam OPMVX = 3'b110;
	always @(*) begin
		if (_sv2v_0)
			;
		if (pmt_uop_i[7] & ((pmt_uop_i[495-:3] == OPMVX) || (pmt_uop_i[495-:3] == OPFVF)))
			case (pmt_uop_i[215-:3])
				3'd4: slideup_scalar_valid = {{12 {1'h0}}, 4'hf};
				3'd3: slideup_scalar_valid = {{14 {1'h0}}, 2'h3};
				default: slideup_scalar_valid = {{15 {1'h0}}, 1'h1};
			endcase
		else
			slideup_scalar_valid = 1'sb0;
	end
	localparam VSLIDE1UP = 6'b001110;
	localparam VSLIDEUP_RGATHEREI16 = 6'b001110;
	generate
		for (_gv_i_46 = 0; _gv_i_46 < 16; _gv_i_46 = _gv_i_46 + 1) begin : gen_slideup_info_t0
			localparam i = _gv_i_46;
			always @(*) begin
				if (_sv2v_0)
					;
				if ((pmt_uop_i[495-:3] == OPMVX) || (pmt_uop_i[495-:3] == OPFVF))
					case (pmt_uop_i[215-:3])
						3'd4: slideup_offset[i * 34+:34] = ((16 * pmt_uop_i[5-:3]) - ({{33 {1'b0}}, 1'b1} << 2)) + i;
						3'd3: slideup_offset[i * 34+:34] = ((16 * pmt_uop_i[5-:3]) - ({{33 {1'b0}}, 1'b1} << 1)) + i;
						default: slideup_offset[i * 34+:34] = ((16 * pmt_uop_i[5-:3]) - {{33 {1'b0}}, 1'b1}) + i;
					endcase
				else
					case (pmt_uop_i[215-:3])
						3'd4: slideup_offset[i * 34+:34] = ((16 * pmt_uop_i[5-:3]) - ({2'h0, pmt_uop_i[39-:32]} << 2)) + i;
						3'd3: slideup_offset[i * 34+:34] = ((16 * pmt_uop_i[5-:3]) - ({2'h0, pmt_uop_i[39-:32]} << 1)) + i;
						default: slideup_offset[i * 34+:34] = ((16 * pmt_uop_i[5-:3]) - {2'h0, pmt_uop_i[39-:32]}) + i;
					endcase
			end
			always @(*) begin
				if (_sv2v_0)
					;
				case (pmt_uop_i[215-:3])
					3'd4: slideup_overflow[i] = |slideup_offset[(i * 34) + 33-:24] | (slideup_offset[(i * 34) + 9-:10] >= ({2'h0, pmt_uop_i[483-:8]} << 2));
					3'd3: slideup_overflow[i] = |slideup_offset[(i * 34) + 33-:25] | (slideup_offset[(i * 34) + 8-:9] >= ({1'b0, pmt_uop_i[483-:8]} << 1));
					default: slideup_overflow[i] = |slideup_offset[(i * 34) + 33-:26] | (slideup_offset[(i * 34) + 7-:8] >= pmt_uop_i[483-:8]);
				endcase
			end
			always @(*) begin
				if (_sv2v_0)
					;
				slideup_info_t0[(i * 12) + 11] = 1'sb0;
				slideup_info_t0[(i * 12) + 10] = slideup_scalar_valid[i];
				slideup_info_t0[(i * 12) + 9-:5] = (slideup_overflow[i] ? pmt_uop_i[44-:5] : pmt_uop_i[52-:5] + slideup_offset[(i * 34) + VLENB_WIDTH+:3]);
				slideup_info_t0[(i * 12) + 4-:4] = (slideup_overflow[i] ? i[0+:VLENB_WIDTH] : slideup_offset[i * 34+:VLENB_WIDTH]);
				slideup_info_t0[i * 12] = ~slideup_info_t0[(i * 12) + 10] & ((pmt_uop_i[501-:6] == VSLIDEUP_RGATHEREI16) | (pmt_uop_i[501-:6] == VSLIDE1UP));
			end
		end
	endgenerate
	assign last_element_index = pmt_uop_i[492-:8] - 'h1;
	always @(*) begin
		if (_sv2v_0)
			;
		if ((pmt_uop_i[495-:3] == OPMVX) || (pmt_uop_i[495-:3] == OPFVF))
			case (pmt_uop_i[215-:3])
				3'd4: slidedown_scalar_valid = (last_element_index[4:2] == pmt_uop_i[5-:3] ? {{12 {1'b0}}, 4'hf} << (4 * last_element_index[1:0]) : {16 {1'sb0}});
				3'd3: slidedown_scalar_valid = (last_element_index[5:3] == pmt_uop_i[5-:3] ? {{14 {1'b0}}, 2'h3} << (2 * last_element_index[2:0]) : {16 {1'sb0}});
				default: slidedown_scalar_valid = (last_element_index[6:VLENB_WIDTH] == pmt_uop_i[5-:3] ? {{15 {1'b0}}, 1'h1} << last_element_index[3:0] : {16 {1'sb0}});
			endcase
		else
			slidedown_scalar_valid = 1'sb0;
	end
	localparam VSLIDE1DOWN = 6'b001111;
	localparam VSLIDEDOWN = 6'b001111;
	generate
		for (_gv_i_46 = 0; _gv_i_46 < 16; _gv_i_46 = _gv_i_46 + 1) begin : gen_slidedown_info_t0
			localparam i = _gv_i_46;
			always @(*) begin
				if (_sv2v_0)
					;
				if ((pmt_uop_i[495-:3] == OPMVX) || (pmt_uop_i[495-:3] == OPFVF))
					case (pmt_uop_i[215-:3])
						3'd4: slidedown_offset[i * 35+:35] = ((16 * pmt_uop_i[5-:3]) + ({{34 {1'b0}}, 1'b1} << 2)) + i;
						3'd3: slidedown_offset[i * 35+:35] = ((16 * pmt_uop_i[5-:3]) + ({{34 {1'b0}}, 1'b1} << 1)) + i;
						default: slidedown_offset[i * 35+:35] = ((16 * pmt_uop_i[5-:3]) + {{34 {1'b0}}, 1'b1}) + i;
					endcase
				else
					case (pmt_uop_i[215-:3])
						3'd4: slidedown_offset[i * 35+:35] = ((16 * pmt_uop_i[5-:3]) + ({3'h0, pmt_uop_i[39-:32]} << 2)) + i;
						3'd3: slidedown_offset[i * 35+:35] = ((16 * pmt_uop_i[5-:3]) + ({3'h0, pmt_uop_i[39-:32]} << 1)) + i;
						default: slidedown_offset[i * 35+:35] = ((16 * pmt_uop_i[5-:3]) + {3'h0, pmt_uop_i[39-:32]}) + i;
					endcase
			end
			always @(*) begin
				if (_sv2v_0)
					;
				case (pmt_uop_i[215-:3])
					3'd4: slidedown_overflow[i] = |slidedown_offset[(i * 35) + 34-:25] | (slidedown_offset[(i * 35) + 9-:10] >= ({2'h0, pmt_uop_i[483-:8]} << 2));
					3'd3: slidedown_overflow[i] = |slidedown_offset[(i * 35) + 34-:26] | (slidedown_offset[(i * 35) + 8-:9] >= ({1'b0, pmt_uop_i[483-:8]} << 1));
					default: slidedown_overflow[i] = |slidedown_offset[(i * 35) + 34-:27] | (slidedown_offset[(i * 35) + 7-:8] >= pmt_uop_i[483-:8]);
				endcase
			end
			always @(*) begin
				if (_sv2v_0)
					;
				slidedown_info_t0[(i * 12) + 11] = slidedown_overflow[i];
				slidedown_info_t0[(i * 12) + 10] = slidedown_scalar_valid[i];
				slidedown_info_t0[(i * 12) + 9-:5] = pmt_uop_i[52-:5] + slidedown_offset[(i * 35) + VLENB_WIDTH+:3];
				slidedown_info_t0[(i * 12) + 4-:4] = slidedown_offset[i * 35+:VLENB_WIDTH];
				slidedown_info_t0[i * 12] = (~slidedown_scalar_valid[i] & ~slidedown_overflow[i]) & ((pmt_uop_i[501-:6] == VSLIDEDOWN) | (pmt_uop_i[501-:6] == VSLIDE1DOWN));
			end
		end
	endgenerate
	assign double_vs1_data = {2 {pmt_uop_i[344-:128]}};
	localparam OPIVI = 3'b011;
	localparam OPIVX = 3'b100;
	generate
		for (_gv_i_46 = 0; _gv_i_46 < 16; _gv_i_46 = _gv_i_46 + 1) begin : gen_rgather_info_t0
			localparam i = _gv_i_46;
			always @(*) begin
				if (_sv2v_0)
					;
				if (pmt_uop_i[501-:6] == VSLIDEUP_RGATHEREI16)
					case (pmt_uop_i[215-:3])
						3'd4: rgather_vs1[i * 32+:32] = {{16 {1'b0}}, (pmt_uop_i[3] ? pmt_uop_i[217 + (((i / 4) + 4) * 16)+:16] : pmt_uop_i[217 + ((i / 4) * 16)+:16])};
						3'd3: rgather_vs1[i * 32+:32] = {{16 {1'b0}}, pmt_uop_i[217 + ((i / 2) * 16)+:16]};
						default: rgather_vs1[i * 32+:32] = {{16 {1'b0}}, double_vs1_data[i * 16+:16]};
					endcase
				else
					case (pmt_uop_i[215-:3])
						3'd4: rgather_vs1[i * 32+:32] = {pmt_uop_i[217 + ((i / 4) * 32)+:32]};
						3'd3: rgather_vs1[i * 32+:32] = {{16 {1'b0}}, pmt_uop_i[217 + ((i / 2) * 16)+:16]};
						default: rgather_vs1[i * 32+:32] = {{24 {1'b0}}, pmt_uop_i[217 + (i * 8)+:8]};
					endcase
			end
			always @(*) begin
				if (_sv2v_0)
					;
				case (pmt_uop_i[495-:3])
					OPIVX, OPIVI:
						case (pmt_uop_i[215-:3])
							3'd4: rgather_offset[i * 35+:35] = ({3'b000, pmt_uop_i[39-:32]} << 2) + (i % 4);
							3'd3: rgather_offset[i * 35+:35] = ({3'b000, pmt_uop_i[39-:32]} << 1) + (i % 2);
							default: rgather_offset[i * 35+:35] = {3'b000, pmt_uop_i[39-:32]} + 0;
						endcase
					default:
						case (pmt_uop_i[215-:3])
							3'd4: rgather_offset[i * 35+:35] = ({3'b000, rgather_vs1[i * 32+:32]} << 2) + (i % 4);
							3'd3: rgather_offset[i * 35+:35] = ({3'b000, rgather_vs1[i * 32+:32]} << 1) + (i % 2);
							default: rgather_offset[i * 35+:35] = {3'b000, rgather_vs1[i * 32+:32]} + 0;
						endcase
				endcase
			end
			always @(*) begin
				if (_sv2v_0)
					;
				case (pmt_uop_i[215-:3])
					3'd4: rgather_overflow[i] = |rgather_offset[(i * 35) + 34-:25] | (rgather_offset[(i * 35) + 9-:10] >= ({2'h0, pmt_uop_i[483-:8]} << 2));
					3'd3: rgather_overflow[i] = |rgather_offset[(i * 35) + 34-:26] | (rgather_offset[(i * 35) + 8-:9] >= ({1'b0, pmt_uop_i[483-:8]} << 1));
					default: rgather_overflow[i] = |rgather_offset[(i * 35) + 34-:27] | (rgather_offset[(i * 35) + 7-:8] >= pmt_uop_i[483-:8]);
				endcase
			end
			always @(*) begin
				if (_sv2v_0)
					;
				rgather_info_t0[(i * 12) + 11] = rgather_overflow[i];
				rgather_info_t0[(i * 12) + 10] = 1'sb0;
				rgather_info_t0[(i * 12) + 9-:5] = pmt_uop_i[52-:5] + rgather_offset[(i * 35) + VLENB_WIDTH+:3];
				rgather_info_t0[(i * 12) + 4-:4] = rgather_offset[i * 35+:VLENB_WIDTH];
				rgather_info_t0[i * 12] = ~rgather_overflow[i];
			end
		end
	endgenerate
	assign compress_vs1 = (pmt_uop_i[7] & (compress_cnt_q == {4 {1'sb0}}) ? pmt_uop_i[344-:128] : compress_vs1_q);
	assign compress_vmsof = compress_vs1 & ~(compress_vs1 - 'b1);
	always @(*) begin
		if (_sv2v_0)
			;
		compress_vfirst = 128;
		begin : sv2v_autoblock_1
			reg signed [31:0] j;
			for (j = 0; j < 128; j = j + 1)
				if (compress_vmsof[j] == 1'b1)
					compress_vfirst = j[0+:8];
		end
	end
	assign compress_overflow = compress_vfirst >= pmt_uop_i[492-:8];
	assign compress_vs1_d = compress_vs1 & ~compress_vmsof;
	localparam VCOMPRESS_VTMVTV = 6'b010111;
	edff_0A9DE compress_vs1_reg(
		.q_o(compress_vs1_q),
		.d_i(compress_vs1_d),
		.e_i((pmt_uop_i[501-:6] == VCOMPRESS_VTMVTV) & |(pmt_t0_valid & pmt_t0_ready)),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		if (compress_overflow)
			compress_cnt_d = 1'sb0;
		else
			case (pmt_uop_i[215-:3])
				3'd4: compress_cnt_d = compress_cnt_q + 'h4;
				3'd3: compress_cnt_d = compress_cnt_q + 'h2;
				default: compress_cnt_d = compress_cnt_q + 'b1;
			endcase
	end
	assign compress_cnt_en = compress_overflow | ((pmt_uop_i[501-:6] == VCOMPRESS_VTMVTV) & |(pmt_t0_valid & pmt_t0_ready));
	edff_A0ABF compress_cnt_reg(
		.q_o(compress_cnt_q),
		.d_i(compress_cnt_d),
		.e_i(compress_cnt_en),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	generate
		for (_gv_i_46 = 0; _gv_i_46 < 16; _gv_i_46 = _gv_i_46 + 1) begin : gen_compress_info_t0
			localparam i = _gv_i_46;
			always @(*) begin
				if (_sv2v_0)
					;
				if (compress_overflow)
					compress_info_enable[i] = i >= compress_cnt_q;
				else
					case (pmt_uop_i[215-:3])
						3'd4: compress_info_enable[i] = i[3:2] == compress_cnt_q[3:2];
						3'd3: compress_info_enable[i] = i[3:1] == compress_cnt_q[3:1];
						default: compress_info_enable[i] = i[3:0] == compress_cnt_q[3:0];
					endcase
			end
			always @(*) begin
				if (_sv2v_0)
					;
				case (pmt_uop_i[215-:3])
					3'd4: compress_offset[i * 7+:7] = (compress_vfirst[6:0] << 2) + (i % 4);
					3'd3: compress_offset[i * 7+:7] = (compress_vfirst[6:0] << 1) + (i % 2);
					default: compress_offset[i * 7+:7] = compress_vfirst[6:0] + 0;
				endcase
			end
			always @(*) begin
				if (_sv2v_0)
					;
				compress_info_t0[(i * 12) + 11] = 1'sb0;
				compress_info_t0[(i * 12) + 10] = 1'sb0;
				compress_info_t0[(i * 12) + 9-:5] = (compress_overflow ? pmt_uop_i[44-:5] : pmt_uop_i[52-:5] + compress_offset[(i * 7) + VLENB_WIDTH+:3]);
				compress_info_t0[(i * 12) + 4-:4] = (compress_overflow ? i[0+:VLENB_WIDTH] : compress_offset[i * 7+:VLENB_WIDTH]);
				compress_info_t0[i * 12] = pmt_uop_i[501-:6] == VCOMPRESS_VTMVTV;
			end
		end
	endgenerate
	assign pmt_info_ready = &(data_write_enable | data_valid) & ~(&data_valid);
	localparam OPIVV = 3'b000;
	localparam VRGATHER = 6'b001100;
	generate
		for (_gv_i_46 = 0; _gv_i_46 < 16; _gv_i_46 = _gv_i_46 + 1) begin : gen_pmt_info
			localparam i = _gv_i_46;
			always @(*) begin
				if (_sv2v_0)
					;
				case (pmt_uop_i[501-:6])
					VSLIDEUP_RGATHEREI16: pmt_info_t0[i * 12+:12] = (pmt_uop_i[495-:3] == OPIVV ? rgather_info_t0[i * 12+:12] : slideup_info_t0[i * 12+:12]);
					VSLIDEDOWN: pmt_info_t0[i * 12+:12] = slidedown_info_t0[i * 12+:12];
					VRGATHER: pmt_info_t0[i * 12+:12] = rgather_info_t0[i * 12+:12];
					default: pmt_info_t0[i * 12+:12] = compress_info_t0[i * 12+:12];
				endcase
			end
			always @(*) begin
				if (_sv2v_0)
					;
				case (pmt_uop_i[501-:6])
					VCOMPRESS_VTMVTV: pmt_info_valid[i] = compress_info_enable[i] & pmt_go;
					default: pmt_info_valid[i] = pmt_go;
				endcase
			end
			assign pmt_t0_valid[i] = pmt_uop_valid_i & pmt_info_valid[i];
			handshake_ff_E3ED5 pmt_info_reg(
				.outdata_o(pmt_info_t1[i * 12+:12]),
				.outvalid_o(pmt_t1_valid[i]),
				.outready_i(pmt_info_ready),
				.indata_i(pmt_info_t0[i * 12+:12]),
				.invalid_i(pmt_t0_valid[i]),
				.inready_o(pmt_t0_ready[i]),
				.c_i(trap_flush_rvv_i),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
		end
	endgenerate
	assign pmt_ctrl_t0[70-:32] = pmt_uop_i[542-:32];
	assign pmt_ctrl_t0[38-:4] = pmt_uop_i[510-:4];
	assign pmt_ctrl_t0[31-:32] = pmt_uop_i[39-:32];
	assign pmt_ctrl_t0[34-:3] = pmt_uop_i[215-:3];
	edff_3A5D8 pmt_ctrl_t0_reg(
		.q_o(pmt_ctrl_t1),
		.d_i(pmt_ctrl_t0),
		.e_i(pmt_t0_valid[0] & pmt_t0_ready[0]),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	generate
		for (_gv_i_46 = 0; _gv_i_46 < 16; _gv_i_46 = _gv_i_46 + 1) begin : genblk6
			localparam i = _gv_i_46;
			assign data_valid[i] = pmt_data_t2[i * 9];
		end
	endgenerate
	assign data_valid_zsof = ~data_valid & ~(~data_valid - 'b1);
	always @(*) begin
		if (_sv2v_0)
			;
		data_valid_zfirst = 1'sb0;
		begin : sv2v_autoblock_2
			reg signed [31:0] j;
			for (j = 0; j < 16; j = j + 1)
				if (data_valid_zsof[j] == 1'b1)
					data_valid_zfirst = j;
		end
	end
	assign rd_index_pmt2vrf_o = pmt_info_t1[(data_valid_zfirst * 12) + 9-:5];
	generate
		for (_gv_i_46 = 0; _gv_i_46 < 16; _gv_i_46 = _gv_i_46 + 1) begin : genblk7
			localparam i = _gv_i_46;
			assign data_write_enable[i] = ~pmt_data_t2[i * 9] & ((pmt_info_t1[(i * 12) + 11] | pmt_info_t1[(i * 12) + 10]) | (pmt_info_t1[i * 12] & (pmt_info_t1[(i * 12) + 9-:5] == rd_index_pmt2vrf_o)));
		end
	endgenerate
	assign data_clear = pmt_res_valid_o & pmt_res_ready_i;
	generate
		for (_gv_i_46 = 0; _gv_i_46 < 16; _gv_i_46 = _gv_i_46 + 1) begin : gen_pmt_data
			localparam i = _gv_i_46;
			always @(*) begin
				if (_sv2v_0)
					;
				if (pmt_info_t1[(i * 12) + 10])
					case (pmt_ctrl_t1[34-:3])
						3'd4: pmt_data_t1[(i * 9) + 8-:8] = pmt_ctrl_t1[0 + ((i % 4) * 8)+:8];
						3'd3: pmt_data_t1[(i * 9) + 8-:8] = pmt_ctrl_t1[0 + ((i % 2) * 8)+:8];
						default: pmt_data_t1[(i * 9) + 8-:8] = pmt_ctrl_t1[0+:8];
					endcase
				else if (pmt_info_t1[i * 12])
					pmt_data_t1[(i * 9) + 8-:8] = rd_data_vrf2pmt_i[pmt_info_t1[(i * 12) + 4-:4] * 8+:8];
				else
					pmt_data_t1[(i * 9) + 8-:8] = 1'sb0;
				if (data_clear)
					pmt_data_t1[i * 9] = 1'b0;
				else
					pmt_data_t1[i * 9] = (pmt_info_t1[(i * 12) + 10] | pmt_info_t1[i * 12]) | pmt_info_t1[(i * 12) + 11];
			end
			handshake_ff_08A7A pmt_data_value_reg(
				.outdata_o(pmt_data_t2[(i * 9) + 8-:8]),
				.outvalid_o(pmt_t2_valid[i]),
				.outready_i(pmt_t2_ready[i]),
				.indata_i(pmt_data_t1[(i * 9) + 8-:8]),
				.invalid_i(pmt_t1_valid[i] & data_write_enable[i]),
				.inready_o(pmt_t1_ready[i]),
				.c_i(trap_flush_rvv_i),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
			edff_D401E pmt_data_valid_reg(
				.q_o(pmt_data_t2[i * 9]),
				.d_i(pmt_data_t1[i * 9]),
				.e_i(data_clear | ((pmt_t1_valid[i] & data_write_enable[i]) & pmt_t1_ready[i])),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
			assign pmt_t2_ready[i] = pmt_res_ready_i;
		end
	endgenerate
	edff_3A5D8 pmt_ctrl_t1_reg(
		.q_o(pmt_ctrl_t2),
		.d_i(pmt_ctrl_t1),
		.e_i(pmt_t1_valid[0] & pmt_t1_ready[0]),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	assign pmt_go = (rob_rptr_i == pmt_uop_i[510-:4]) | ~pmt_uop_i[7];
	assign pmt_uop_ready_o = (pmt_uop_i[501-:6] == VCOMPRESS_VTMVTV ? ((compress_cnt_d == {4 {1'sb0}}) & pmt_t0_ready[15]) & pmt_go : &pmt_t0_ready & pmt_go);
	always @(*) begin
		if (_sv2v_0)
			;
		pmt_res_o[260-:32] = pmt_ctrl_t2[70-:32];
		pmt_res_o[228-:4] = pmt_ctrl_t2[38-:4];
		begin : sv2v_autoblock_3
			reg signed [31:0] j;
			for (j = 0; j < 16; j = j + 1)
				pmt_res_o[97 + (j * 8)+:8] = pmt_data_t2[(j * 9) + 8-:8];
		end
		pmt_res_o[96] = &data_valid;
		pmt_res_o[95-:16] = 1'sb0;
		pmt_res_o[79-:80] = 1'sb0;
	end
	assign pmt_res_valid_o = &pmt_t2_valid;
	initial _sv2v_0 = 0;
endmodule
