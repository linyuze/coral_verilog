// 原始实现  hdl/verilog/rvv/design/rvv_backend_freduction.sv
// 直接子实例  fpnew_fma_multi_463D9 ×1   fpnew_noncomp_7A6DD ×1
// CoralNPU M4 | rvv_backend_freduction | SV → Verilog
module rvv_backend_freduction (
	clk,
	rst_n,
	uop_valid,
	uop_ready,
	uop,
	result_valid,
	result,
	result_ready,
	trap_flush_rvv
);
	reg _sv2v_0;
	localparam IDLE = 1'b0;
	localparam MATH = 1'b1;
	localparam PipeLine = 3;
	localparam CTRW = 2;
	input wire clk;
	input wire rst_n;
	input wire uop_valid;
	output wire uop_ready;
	input wire [542:0] uop;
	output reg result_valid;
	output reg [260:0] result;
	input wire result_ready;
	input wire trap_flush_rvv;
	reg set_busy;
	reg clear_busy;
	reg next_state;
	wire [36:0] tag_i;
	wire [36:0] rdtadd_tag_o;
	wire [36:0] rdtcmp_tag_o;
	reg sub_result_vld;
	wire sub_result_rdy;
	reg [31:0] sub_result;
	reg [31:0] sub_vs1;
	reg [31:0] sub_vs2;
	wire [31:0] vs2_data_sel;
	reg result_last_uop;
	wire [4:0] sub_fexcp;
	wire [4:0] unused_fexcp;
	reg [4:0] sub_status;
	wire sub_rdtadd_in_vld;
	wire sub_rdtadd_in_rdy;
	wire sub_rdtadd_result_vld;
	wire [31:0] sub_rdtadd_result;
	wire [4:0] sub_rdtadd_status;
	wire sub_rdtcmp_in_vld;
	wire sub_rdtcmp_in_rdy;
	wire sub_rdtcmp_result_vld;
	wire [31:0] sub_rdtcmp_result;
	reg sub_busy;
	reg [2:0] sub_add_rnd;
	wire [2:0] sub_cmp_rnd;
	reg [2:0] sub_rnd_reg;
	wire [2:0] sub_rnd;
	wire [2:0] sub_rnd_in;
	wire [4:0] sub_rdtcmp_status;
	reg [1:0] vld_ctr;
	reg busy;
	reg state;
	reg add_in_vld_reg;
	reg cmp_in_vld_reg;
	reg [31:0] vs1_reg;
	reg [127:0] vs2_reg;
	reg [36:0] tag_reg;
	reg [7:0] vs2_type_reg;
	reg [4:0] fpexp_reg;
	wire sub_in_accept;
	wire mask_cur;
	reg mask_cur_reg;
	reg [36:0] mask_tag_reg;
	reg [31:0] vs1_in_reg;
	assign uop_ready = (!busy || ((busy && !sub_busy) && (vld_ctr == {2 {1'sb0}}))) || ((((busy && sub_busy) && sub_result_vld) && sub_result_rdy) && (vld_ctr == {2 {1'sb0}}));
	assign sub_result_rdy = ((vld_ctr == {2 {1'sb0}}) && result_last_uop ? result_ready : 1'b1);
	assign sub_cmp_rnd = (uop[497] ? 3'b001 : 3'b000);
	assign sub_rdtadd_in_vld = ((((uop_valid && !uop[498]) && (uop[53+:2] == 2'b11)) && !(add_in_vld_reg | cmp_in_vld_reg)) && sub_rdtadd_in_rdy) || ((add_in_vld_reg && (vs2_type_reg[vld_ctr * 2+:2] == 2'b11)) && sub_rdtadd_in_rdy);
	assign sub_rdtcmp_in_vld = ((((uop_valid && uop[498]) && (uop[53+:2] == 2'b11)) && !(add_in_vld_reg | cmp_in_vld_reg)) && sub_rdtcmp_in_rdy) || ((cmp_in_vld_reg && (vs2_type_reg[vld_ctr * 2+:2] == 2'b11)) && sub_rdtcmp_in_rdy);
	assign sub_rnd = (uop[498] ? sub_cmp_rnd : sub_add_rnd);
	assign sub_rnd_in = (uop_valid && uop_ready ? sub_rnd : sub_rnd_reg);
	assign mask_cur = ((uop_valid && (uop[53+:2] != 2'b11)) && !(add_in_vld_reg | cmp_in_vld_reg)) || ((add_in_vld_reg | cmp_in_vld_reg) && (vs2_type_reg[vld_ctr * 2+:2] != 2'b11));
	assign sub_rdtadd_in_rdy = (sub_busy ? sub_result_vld && sub_result_rdy : 1'b1);
	assign sub_rdtcmp_in_rdy = (sub_busy ? sub_result_vld && sub_result_rdy : 1'b1);
	assign sub_in_accept = (((sub_rdtadd_in_vld && sub_rdtadd_in_rdy) && !trap_flush_rvv) || ((sub_rdtcmp_in_vld && sub_rdtcmp_in_rdy) && !trap_flush_rvv)) || ((mask_cur && (!sub_busy || ((sub_busy && sub_result_vld) && sub_result_rdy))) && !trap_flush_rvv);
	assign tag_i = (uop_valid && uop_ready ? {uop[6], uop[542-:32], uop[510-:4]} : tag_reg);
	always @(*) begin
		if (_sv2v_0)
			;
		sub_result_vld = (sub_rdtcmp_result_vld || sub_rdtadd_result_vld) || mask_cur_reg;
		result[95-:16] = 1'sb0;
		result[79-:80] = {{15 {unused_fexcp}}, sub_fexcp};
		if (mask_cur_reg) begin
			sub_result = vs1_in_reg;
			sub_status = 1'sb0;
			result[260-:32] = mask_tag_reg[4+:32];
			result_last_uop = mask_tag_reg[36];
			result[228-:4] = mask_tag_reg[0+:4];
			result[224-:128] = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, vs1_in_reg};
		end
		else begin
			sub_result = (sub_rdtcmp_result_vld ? sub_rdtcmp_result : sub_rdtadd_result);
			sub_status = (sub_rdtcmp_result_vld ? sub_rdtcmp_status : sub_rdtadd_status);
			result[260-:32] = (sub_rdtcmp_result_vld ? rdtcmp_tag_o[4+:32] : rdtadd_tag_o[4+:32]);
			result_last_uop = (sub_rdtcmp_result_vld ? rdtcmp_tag_o[36] : rdtadd_tag_o[36]);
			result[228-:4] = (sub_rdtcmp_result_vld ? rdtcmp_tag_o[0+:4] : rdtadd_tag_o[0+:4]);
			result[224-:128] = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, sub_result};
		end
		result_valid = (result_last_uop && sub_result_vld) && (vld_ctr == {2 {1'sb0}});
		result[96] = result_valid;
	end
	assign unused_fexcp = 1'sb0;
	assign sub_fexcp[4] = sub_status[4] | fpexp_reg[4];
	assign sub_fexcp[3] = sub_status[3] | fpexp_reg[3];
	assign sub_fexcp[2] = sub_status[2] | fpexp_reg[2];
	assign sub_fexcp[1] = sub_status[1] | fpexp_reg[1];
	assign sub_fexcp[0] = sub_status[0] | fpexp_reg[0];
	assign vs2_data_sel = vs2_reg[vld_ctr * 32+:32];
	always @(*) begin
		if (_sv2v_0)
			;
		case (uop[2-:3])
			3'd0: sub_add_rnd = 3'b000;
			3'd1: sub_add_rnd = 3'b001;
			3'd2: sub_add_rnd = 3'b010;
			3'd3: sub_add_rnd = 3'b011;
			3'd4: sub_add_rnd = 3'b100;
			default: sub_add_rnd = 3'b111;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		set_busy = 1'sb0;
		clear_busy = 1'sb0;
		next_state = state;
		sub_vs1 = sub_result;
		sub_vs2 = vs2_data_sel;
		case (state)
			MATH:
				if (trap_flush_rvv) begin
					clear_busy = 1'b1;
					next_state = IDLE;
				end
				else if (sub_result_vld && sub_result_rdy) begin
					if (vld_ctr == {2 {1'sb0}}) begin
						if (uop_valid && !trap_flush_rvv) begin
							sub_vs2 = uop[116:85];
							if (result_last_uop)
								sub_vs1 = uop[248:217];
						end
						else if (result_last_uop) begin
							clear_busy = 1'b1;
							next_state = IDLE;
						end
					end
				end
				else begin
					sub_vs1 = vs1_reg;
					if (uop_valid && (vld_ctr == {2 {1'sb0}}))
						sub_vs2 = uop[116:85];
				end
			default:
				if ((uop_valid && uop_ready) && !trap_flush_rvv) begin
					set_busy = 1'b1;
					next_state = MATH;
					sub_vs1 = uop[248:217];
					sub_vs2 = uop[116:85];
				end
		endcase
	end
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			vld_ctr <= 1'sb0;
			busy <= 1'sb0;
			state <= IDLE;
			add_in_vld_reg <= 1'sb0;
			cmp_in_vld_reg <= 1'sb0;
			vs1_reg <= 1'sb0;
			vs2_reg <= 1'sb0;
			tag_reg <= 1'sb0;
			vs2_type_reg <= {4 {2'b00}};
			fpexp_reg <= 1'sb0;
			sub_rnd_reg <= 3'b000;
			mask_cur_reg <= 1'sb0;
			mask_tag_reg <= 1'sb0;
			vs1_in_reg <= 1'sb0;
			sub_busy <= 1'sb0;
		end
		else begin
			state <= next_state;
			if (set_busy)
				busy <= 1'b1;
			else if (clear_busy)
				busy <= 1'b0;
			if (trap_flush_rvv) begin
				add_in_vld_reg <= 1'b0;
				cmp_in_vld_reg <= 1'b0;
			end
			else if (uop_valid && uop_ready) begin
				add_in_vld_reg <= !uop[498];
				cmp_in_vld_reg <= uop[498];
				sub_rnd_reg <= sub_rnd;
			end
			else if (sub_in_accept && (vld_ctr == {2 {1'sb1}})) begin
				add_in_vld_reg <= 1'b0;
				cmp_in_vld_reg <= 1'b0;
			end
			if (trap_flush_rvv) begin
				vs1_reg <= 1'sb0;
				fpexp_reg <= 1'sb0;
			end
			else if (sub_result_vld && sub_result_rdy) begin
				vs1_reg <= sub_result;
				if ((vld_ctr == {2 {1'sb0}}) && result_last_uop)
					fpexp_reg <= 1'sb0;
				else
					fpexp_reg <= sub_status | fpexp_reg;
			end
			if ((uop_valid && uop_ready) && !trap_flush_rvv) begin
				vs2_reg <= uop[212-:128];
				begin : sv2v_autoblock_1
					reg signed [31:0] i;
					for (i = 0; i < 4; i = i + 1)
						vs2_type_reg[i * 2+:2] <= uop[53 + ((i * 4) * 2)+:2];
				end
				tag_reg <= {uop[6], uop[542-:32], uop[510-:4]};
			end
			if (trap_flush_rvv) begin
				vld_ctr <= 1'sb0;
				mask_cur_reg <= 1'b0;
				sub_busy <= 1'b0;
			end
			else if (sub_in_accept) begin
				vld_ctr <= vld_ctr + 'b1;
				mask_cur_reg <= mask_cur;
				sub_busy <= 1'b1;
			end
			else if (sub_result_vld && sub_result_rdy) begin
				mask_cur_reg <= 1'b0;
				sub_busy <= 1'b0;
			end
			if (mask_cur && !trap_flush_rvv) begin
				mask_tag_reg <= tag_i;
				vs1_in_reg <= sub_vs1;
			end
		end
	localparam [31:0] fpnew_pkg_OP_BITS = 4;
	localparam [31:0] fpnew_pkg_NUM_FP_FORMATS = 5;
	localparam [31:0] fpnew_pkg_FP_FORMAT_BITS = 3;
	function automatic [3:0] sv2v_cast_4CD2E;
		input reg [3:0] inp;
		sv2v_cast_4CD2E = inp;
	endfunction
	function automatic [2:0] sv2v_cast_5D882;
		input reg [2:0] inp;
		sv2v_cast_5D882 = inp;
	endfunction
	localparam [31:0] sv2v_uu_rdtadd_fpnew_pkg_NUM_FP_FORMATS = 5;
	localparam [31:0] sv2v_uu_rdtadd_NUM_FORMATS = sv2v_uu_rdtadd_fpnew_pkg_NUM_FP_FORMATS;
	localparam [14:0] sv2v_uu_rdtadd_ext_is_boxed_i_1 = 1'sb1;
	localparam [0:0] sv2v_uu_rdtadd_ext_mask_i_0 = 1'sb0;
	localparam [0:0] sv2v_uu_rdtadd_ext_aux_i_0 = 1'sb0;
	localparam [31:0] sv2v_uu_rdtadd_NumPipeRegs = PipeLine;
	localparam [31:0] sv2v_uu_rdtadd_ExtRegEnaWidth = sv2v_uu_rdtadd_NumPipeRegs;
	localparam [2:0] sv2v_uu_rdtadd_ext_reg_ena_i_0 = 1'sb0;
	fpnew_fma_multi_463D9 #(
		.FpFmtConfig(5'b10000),
		.NumPipeRegs(PipeLine),
		.PipeConfig(2'd3)
	) rdtadd(
		.clk_i(clk),
		.rst_ni(rst_n),
		.operands_i({sub_vs1, sub_vs2, 32'b00000000000000000000000000000000}),
		.is_boxed_i(sv2v_uu_rdtadd_ext_is_boxed_i_1),
		.rnd_mode_i(sub_rnd_in),
		.op_i(sv2v_cast_4CD2E(2)),
		.op_mod_i(1'b0),
		.src_fmt_i(sv2v_cast_5D882('d0)),
		.src2_fmt_i(sv2v_cast_5D882('d0)),
		.dst_fmt_i(sv2v_cast_5D882('d0)),
		.tag_i(tag_i),
		.mask_i(sv2v_uu_rdtadd_ext_mask_i_0),
		.aux_i(sv2v_uu_rdtadd_ext_aux_i_0),
		.in_valid_i(sub_rdtadd_in_vld),
		.in_ready_o(),
		.flush_i(trap_flush_rvv),
		.result_o(sub_rdtadd_result),
		.status_o(sub_rdtadd_status),
		.extension_bit_o(),
		.tag_o(rdtadd_tag_o),
		.mask_o(),
		.aux_o(),
		.out_valid_o(sub_rdtadd_result_vld),
		.out_ready_i(sub_result_rdy),
		.busy_o(),
		.reg_ena_i(sv2v_uu_rdtadd_ext_reg_ena_i_0),
		.early_out_valid_o()
	);
	localparam [1:0] sv2v_uu_rdtcmp_ext_is_boxed_i_1 = 1'sb1;
	localparam [0:0] sv2v_uu_rdtcmp_ext_mask_i_0 = 1'sb0;
	localparam [0:0] sv2v_uu_rdtcmp_ext_aux_i_0 = 1'sb0;
	localparam [31:0] sv2v_uu_rdtcmp_NumPipeRegs = PipeLine;
	localparam [31:0] sv2v_uu_rdtcmp_ExtRegEnaWidth = sv2v_uu_rdtcmp_NumPipeRegs;
	localparam [2:0] sv2v_uu_rdtcmp_ext_reg_ena_i_0 = 1'sb0;
	fpnew_noncomp_7A6DD #(
		.FpFormat(sv2v_cast_5D882('d0)),
		.NumPipeRegs(PipeLine),
		.PipeConfig(2'd3)
	) rdtcmp(
		.clk_i(clk),
		.rst_ni(rst_n),
		.operands_i({sub_vs2, sub_vs1}),
		.is_boxed_i(sv2v_uu_rdtcmp_ext_is_boxed_i_1),
		.rnd_mode_i(sub_rnd_in),
		.op_i(sv2v_cast_4CD2E(7)),
		.op_mod_i(1'b0),
		.tag_i(tag_i),
		.mask_i(sv2v_uu_rdtcmp_ext_mask_i_0),
		.aux_i(sv2v_uu_rdtcmp_ext_aux_i_0),
		.in_valid_i(sub_rdtcmp_in_vld),
		.in_ready_o(),
		.flush_i(trap_flush_rvv),
		.result_o(sub_rdtcmp_result),
		.status_o(sub_rdtcmp_status),
		.extension_bit_o(),
		.class_mask_o(),
		.is_class_o(),
		.tag_o(rdtcmp_tag_o),
		.mask_o(),
		.aux_o(),
		.out_valid_o(sub_rdtcmp_result_vld),
		.out_ready_i(sub_result_rdy),
		.busy_o(),
		.reg_ena_i(sv2v_uu_rdtcmp_ext_reg_ena_i_0),
		.early_out_valid_o()
	);
	initial _sv2v_0 = 0;
endmodule
