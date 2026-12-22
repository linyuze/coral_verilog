// 原始实现  hdl/verilog/rvv/design/rvv_backend_fdiv_wrapper.sv
// 直接子实例  cdffr ×1   edff_8D3DA ×1   fpnew_divsqrt_th_64_multi ×1
// CoralNPU M4 | rvv_backend_fdiv_wrapper | SV → Verilog
module rvv_backend_fdiv_wrapper (
	clk,
	rst_n,
	fdiv_uop_valid,
	fdiv_uop,
	fdiv_uop_ready,
	result_valid,
	result,
	result_ready,
	trap_flush_rvv
);
	reg _sv2v_0;
	input wire clk;
	input wire rst_n;
	input wire fdiv_uop_valid;
	input wire [315:0] fdiv_uop;
	output wire fdiv_uop_ready;
	output wire result_valid;
	output wire [260:0] result;
	input wire result_ready;
	input wire trap_flush_rvv;
	localparam [31:0] fpnew_pkg_OP_BITS = 4;
	reg [3:0] op_type;
	reg [127:0] src2;
	reg [127:0] src1;
	wire fdiv_busy_e;
	wire fdiv_busy;
	wire [35:0] uop_info;
	wire [35:0] uop_info_d1;
	reg [2:0] frm;
	wire [3:0] fdiv_ready32;
	wire [127:0] sub_result;
	wire [3:0] sub_result_vld;
	wire [19:0] sub_fpexp;
	genvar _gv_i_42;
	localparam OPFVV = 3'b001;
	localparam VFDIV = 6'b100000;
	localparam VFRDIV = 6'b100001;
	localparam VFUNARY1 = 6'b010011;
	function automatic [3:0] sv2v_cast_4CD2E;
		input reg [3:0] inp;
		sv2v_cast_4CD2E = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		op_type = sv2v_cast_4CD2E(4);
		src2 = 'b0;
		src1 = 'b0;
		case (fdiv_uop[279-:6])
			VFDIV: begin
				op_type = sv2v_cast_4CD2E(4);
				src2 = fdiv_uop[139-:128];
				if (fdiv_uop[273-:3] == OPFVV)
					src1 = fdiv_uop[269-:128];
				else
					src1 = {4 {fdiv_uop[173:142]}};
			end
			VFRDIV: begin
				op_type = sv2v_cast_4CD2E(4);
				src2 = {4 {fdiv_uop[173:142]}};
				src1 = fdiv_uop[139-:128];
			end
			VFUNARY1: begin
				op_type = sv2v_cast_4CD2E(5);
				src2 = fdiv_uop[139-:128];
			end
		endcase
	end
	assign fdiv_uop_ready = !fdiv_busy || (result_valid & result_ready);
	assign fdiv_busy_e = (fdiv_busy ? result_valid & result_ready : fdiv_uop_valid);
	cdffr is_busy(
		.clk(clk),
		.rst_n(rst_n),
		.e(fdiv_busy_e),
		.c(trap_flush_rvv),
		.d(fdiv_busy_e & fdiv_uop_valid),
		.q(fdiv_busy)
	);
	assign uop_info[35-:32] = fdiv_uop[315-:32];
	assign uop_info[3-:4] = fdiv_uop[283-:4];
	edff_8D3DA uop_information(
		.clk(clk),
		.rst_n(rst_n),
		.e(fdiv_uop_valid & fdiv_uop_ready),
		.d(uop_info),
		.q(uop_info_d1)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		case (fdiv_uop[7-:3])
			3'd0: frm = 3'b000;
			3'd1: frm = 3'b001;
			3'd2: frm = 3'b010;
			3'd3: frm = 3'b011;
			3'd4: frm = 3'b100;
			default: frm = 3'b111;
		endcase
	end
	localparam [31:0] fpnew_pkg_NUM_FP_FORMATS = 5;
	localparam [31:0] fpnew_pkg_FP_FORMAT_BITS = 3;
	function automatic [2:0] sv2v_cast_5D882;
		input reg [2:0] inp;
		sv2v_cast_5D882 = inp;
	endfunction
	generate
		for (_gv_i_42 = 0; _gv_i_42 < 4; _gv_i_42 = _gv_i_42 + 1) begin : fdiv
			localparam i = _gv_i_42;
			localparam [31:0] sv2v_uu_fdiv_fpnew_pkg_NUM_FP_FORMATS = 5;
			localparam [31:0] sv2v_uu_fdiv_NUM_FORMATS = sv2v_uu_fdiv_fpnew_pkg_NUM_FP_FORMATS;
			localparam [9:0] sv2v_uu_fdiv_ext_is_boxed_i_1 = 1'sb1;
			localparam [0:0] sv2v_uu_fdiv_ext_tag_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_fdiv_ext_mask_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_fdiv_ext_aux_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_fdiv_ext_vectorial_op_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_fdiv_ext_simd_synch_done_i_0 = 1'sb0;
			localparam [0:0] sv2v_uu_fdiv_ext_simd_synch_rdy_i_0 = 1'sb0;
			localparam [31:0] sv2v_uu_fdiv_NumPipeRegs = 1;
			localparam [31:0] sv2v_uu_fdiv_ExtRegEnaWidth = sv2v_uu_fdiv_NumPipeRegs;
			localparam [0:0] sv2v_uu_fdiv_ext_reg_ena_i_0 = 1'sb0;
			fpnew_divsqrt_th_64_multi #(
				.FpFmtConfig(5'b10000),
				.NumPipeRegs(1),
				.PipeConfig(2'd0)
			) fdiv(
				.clk_i(clk),
				.rst_ni(rst_n),
				.operands_i({src1[i * 32+:32], src2[i * 32+:32]}),
				.is_boxed_i(sv2v_uu_fdiv_ext_is_boxed_i_1),
				.rnd_mode_i(frm),
				.op_i(op_type),
				.dst_fmt_i(sv2v_cast_5D882('d0)),
				.tag_i(sv2v_uu_fdiv_ext_tag_i_0),
				.mask_i(sv2v_uu_fdiv_ext_mask_i_0),
				.aux_i(sv2v_uu_fdiv_ext_aux_i_0),
				.vectorial_op_i(sv2v_uu_fdiv_ext_vectorial_op_i_0),
				.in_valid_i(fdiv_uop_valid & fdiv_uop_ready),
				.in_ready_o(),
				.divsqrt_done_o(),
				.simd_synch_done_i(sv2v_uu_fdiv_ext_simd_synch_done_i_0),
				.divsqrt_ready_o(),
				.simd_synch_rdy_i(sv2v_uu_fdiv_ext_simd_synch_rdy_i_0),
				.flush_i(trap_flush_rvv),
				.result_o(sub_result[i * 32+:32]),
				.status_o(sub_fpexp[i * 5+:5]),
				.extension_bit_o(),
				.tag_o(),
				.mask_o(),
				.aux_o(),
				.out_valid_o(sub_result_vld[i]),
				.out_ready_i(result_valid & result_ready),
				.busy_o(),
				.reg_ena_i(sv2v_uu_fdiv_ext_reg_ena_i_0),
				.early_out_valid_o()
			);
			assign result[0 + (5 * (i * 4))+:20] = {4 {sub_fpexp[i * 5+:5]}};
		end
	endgenerate
	assign result_valid = &sub_result_vld;
	assign result[260-:32] = uop_info_d1[35-:32];
	assign result[228-:4] = uop_info_d1[3-:4];
	assign result[224-:128] = sub_result;
	assign result[96] = 'b1;
	assign result[95-:16] = 'b0;
	initial _sv2v_0 = 0;
endmodule
