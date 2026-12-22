// 原始实现  hdl/verilog/rvv/design/rvv_backend_fdiv_unit.sv
// 直接子实例  cdffr ×1   edff_8D3DA ×1   fpnew_divsqrt_th_64_multi ×1
// CoralNPU M4 | rvv_backend_fdiv_unit | SV → Verilog
module rvv_backend_fdiv_unit (
	clk_i,
	rst_n_i,
	fdiv_uop_valid_i,
	fdiv_uop_i,
	fdiv_uop_ready_o,
	result_valid_o,
	result_o,
	result_ready_i,
	trap_flush_rvv_i
);
	reg _sv2v_0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire fdiv_uop_valid_i;  // 输入 浮点除法 uop 有效
	input wire [315:0] fdiv_uop_i;  // 输入 浮点除法 uop
	output wire fdiv_uop_ready_o;  // 输出 浮点除法 uop 就绪
	output wire result_valid_o;  // 输出 有效
	output wire [260:0] result_o;  // 输出 result
	input wire result_ready_i;  // 输入 就绪
	input wire trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	localparam [31:0] fpnew_pkg_OP_BITS = 4;
	reg [3:0] op_type;
	reg [127:0] src2;
	reg [127:0] src1;
	wire fdiv_busy;
	wire fdiv_busy_c;
	wire fdiv_valid;
	wire [3:0] fdiv_ready;
	wire [35:0] uop_info;
	wire [35:0] uop_info_q;
	wire [127:0] sub_result;
	wire [3:0] sub_result_vld;
	wire [19:0] sub_fpexp;
	localparam OPFVV = 3'b001;
	localparam VFDIV = 6'b100000;
	localparam VFRDIV = 6'b100001;
	localparam VFUNARY1 = 6'b010011;
	function automatic [3:0] sv2v_cast_4CD2E;
		input reg [3:0] inp;  // 输入 inp
		sv2v_cast_4CD2E = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		op_type = sv2v_cast_4CD2E(4);
		src2 = 'b0;
		src1 = 'b0;
		case (fdiv_uop_i[279-:6])
			VFDIV: begin
				op_type = sv2v_cast_4CD2E(4);
				src2 = fdiv_uop_i[139-:128];
				if (fdiv_uop_i[273-:3] == OPFVV)
					src1 = fdiv_uop_i[269-:128];
				else
					src1 = {4 {fdiv_uop_i[173:142]}};
			end
			VFRDIV: begin
				op_type = sv2v_cast_4CD2E(4);
				src2 = {4 {fdiv_uop_i[173:142]}};
				src1 = fdiv_uop_i[139-:128];
			end
			VFUNARY1: begin
				op_type = sv2v_cast_4CD2E(5);
				src2 = fdiv_uop_i[139-:128];
			end
		endcase
	end
	assign fdiv_busy_c = (result_valid_o && result_ready_i) || trap_flush_rvv_i;
	assign fdiv_valid = (!fdiv_busy && fdiv_uop_valid_i) && &fdiv_ready;
	assign fdiv_uop_ready_o = fdiv_valid;
	cdffr busy(
		.q_o(fdiv_busy),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.c_i(fdiv_busy_c),
		.e_i(fdiv_valid),
		.d_i(1'b1)
	);
	assign uop_info[35-:32] = fdiv_uop_i[315-:32];
	assign uop_info[3-:4] = fdiv_uop_i[283-:4];
	edff_8D3DA uop_information(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(fdiv_uop_valid_i & fdiv_uop_ready_o),
		.d_i(uop_info),
		.q_o(uop_info_q)
	);
	genvar _gv_i_41;
	localparam [31:0] fpnew_pkg_NUM_FP_FORMATS = 5;
	localparam [31:0] fpnew_pkg_FP_FORMAT_BITS = 3;
	function automatic [2:0] sv2v_cast_5D882;
		input reg [2:0] inp;  // 输入 inp
		sv2v_cast_5D882 = inp;
	endfunction
	generate
		for (_gv_i_41 = 0; _gv_i_41 < 4; _gv_i_41 = _gv_i_41 + 1) begin : fdiv
			localparam i = _gv_i_41;
			localparam [31:0] sv2v_uu_fdiv_fpnew_pkg_NUM_FP_FORMATS = 5;
			localparam [31:0] sv2v_uu_fdiv_NUM_FORMATS = sv2v_uu_fdiv_fpnew_pkg_NUM_FP_FORMATS;
			localparam [9:0] sv2v_uu_fdiv_ext_is_boxed_i_1 = 1'sb1;
			localparam [0:0] sv2v_uu_fdiv_ext_tag_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_fdiv_ext_mask_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_fdiv_ext_aux_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_fdiv_ext_vectorial_op_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_fdiv_ext_simd_synch_done_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_fdiv_ext_simd_synch_rdy_i_0 = 1'sb0;
			localparam [31:0] sv2v_uu_fdiv_NumPipeRegs = 32'd1;
			localparam [31:0] sv2v_uu_fdiv_ExtRegEnaWidth = sv2v_uu_fdiv_NumPipeRegs;
			localparam [0:0] sv2v_uu_fdiv_ext_reg_ena_i_0 = 1'sb0;
			fpnew_divsqrt_th_64_multi #(
				.FpFmtConfig(5'b10000),
				.NumPipeRegs(32'd1),
				.PipeConfig(2'd0)
			) fdiv(
				.clk_i(clk_i),
				.rst_ni_i(rst_n_i),
				.operands_i({src1[i * 32+:32], src2[i * 32+:32]}),
				.is_boxed_i(sv2v_uu_fdiv_ext_is_boxed_i_1),
				.rnd_mode_i(fdiv_uop_i[7-:3]),
				.op_i(op_type),
				.dst_fmt_i(sv2v_cast_5D882('d0)),
				.tag_i(sv2v_uu_fdiv_ext_tag_i_0),
				.mask_i(sv2v_uu_fdiv_ext_mask_i_0),
				.aux_i(sv2v_uu_fdiv_ext_aux_i_0),
				.vectorial_op_i(sv2v_uu_fdiv_ext_vectorial_op_i_0),
				.in_valid_i(fdiv_valid),
				.in_ready_o(fdiv_ready[i]),
				.divsqrt_done_o(),
				.simd_synch_done_i(sv2v_uu_fdiv_ext_simd_synch_done_i_0),
				.divsqrt_ready_o(),
				.simd_synch_rdy_i(sv2v_uu_fdiv_ext_simd_synch_rdy_i_0),
				.flush_i(trap_flush_rvv_i),
				.result_o(sub_result[i * 32+:32]),
				.status_o(sub_fpexp[i * 5+:5]),
				.extension_bit_o(),
				.tag_o(),
				.mask_o(),
				.aux_o(),
				.out_valid_o(sub_result_vld[i]),
				.out_ready_i(result_valid_o & result_ready_i),
				.busy_o(),
				.reg_ena_i(sv2v_uu_fdiv_ext_reg_ena_i_0),
				.early_out_valid_o()
			);
			assign result_o[0 + (5 * (i * 4))+:20] = {4 {sub_fpexp[i * 5+:5]}};
		end
	endgenerate
	assign result_valid_o = &sub_result_vld;
	assign result_o[260-:32] = uop_info_q[35-:32];
	assign result_o[228-:4] = uop_info_q[3-:4];
	assign result_o[224-:128] = sub_result;
	assign result_o[96] = 'b1;
	assign result_o[95-:16] = 'b0;
	initial _sv2v_0 = 0;
endmodule
