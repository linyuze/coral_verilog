// 浮点指令先进入队列，再由运算核执行。结果按目的寄存器类型返回。
// 原始实现  hdl/chisel/src/coralnpu/float/FloatCore.scala
// 直接子实例  Queue1_FloatInstruction ×1   FloatCoreWrapper ×1   Queue2_RegfileWriteDataIO ×1
module FloatCore (
	clock,
	reset,
	io_inst_ready,
	io_inst_valid,
	io_inst_bits_opcode,
	io_inst_bits_funct5,
	io_inst_bits_src_fmt,
	io_inst_bits_dst_fmt,
	io_inst_bits_rs3,
	io_inst_bits_rs2,
	io_inst_bits_rs1,
	io_inst_bits_rm,
	io_inst_bits_inst,
	io_inst_bits_pc,
	io_inst_bits_scalar_rd,
	io_inst_bits_scalar_rs1,
	io_inst_bits_float_rs1,
	io_inst_bits_rd,
	io_inst_bits_uses_rs3,
	io_inst_bits_uses_rs2,
	io_read_ports_0_valid,
	io_read_ports_0_addr,
	io_read_ports_0_data_mantissa,
	io_read_ports_0_data_exponent,
	io_read_ports_0_data_sign,
	io_read_ports_1_valid,
	io_read_ports_1_addr,
	io_read_ports_1_data_mantissa,
	io_read_ports_1_data_exponent,
	io_read_ports_1_data_sign,
	io_read_ports_2_valid,
	io_read_ports_2_addr,
	io_read_ports_2_data_mantissa,
	io_read_ports_2_data_exponent,
	io_read_ports_2_data_sign,
	io_write_ports_0_valid,
	io_write_ports_0_addr,
	io_write_ports_0_data_mantissa,
	io_write_ports_0_data_exponent,
	io_write_ports_0_data_sign,
	io_write_ports_1_valid,
	io_write_ports_1_addr,
	io_write_ports_1_data_mantissa,
	io_write_ports_1_data_exponent,
	io_write_ports_1_data_sign,
	io_rs1_data,
	io_scalar_rd_ready,
	io_scalar_rd_valid,
	io_scalar_rd_bits_addr,
	io_scalar_rd_bits_data,
	io_csr_in_fflags_valid,
	io_csr_in_fflags_bits,
	io_csr_out_frm,
	io_lsu_rd_valid,
	io_lsu_rd_bits_addr,
	io_lsu_rd_bits_data
);
	input clock;
	input reset;
	output wire io_inst_ready;
	input io_inst_valid;
	input [2:0] io_inst_bits_opcode;
	input [4:0] io_inst_bits_funct5;
	input [2:0] io_inst_bits_src_fmt;
	input [2:0] io_inst_bits_dst_fmt;
	input [4:0] io_inst_bits_rs3;
	input [4:0] io_inst_bits_rs2;
	input [4:0] io_inst_bits_rs1;
	input [2:0] io_inst_bits_rm;
	input [31:0] io_inst_bits_inst;
	input [31:0] io_inst_bits_pc;
	input io_inst_bits_scalar_rd;
	input io_inst_bits_scalar_rs1;
	input io_inst_bits_float_rs1;
	input [4:0] io_inst_bits_rd;
	input io_inst_bits_uses_rs3;
	input io_inst_bits_uses_rs2;
	output wire io_read_ports_0_valid;
	output wire [4:0] io_read_ports_0_addr;
	input [22:0] io_read_ports_0_data_mantissa;
	input [7:0] io_read_ports_0_data_exponent;
	input io_read_ports_0_data_sign;
	output wire io_read_ports_1_valid;
	output wire [4:0] io_read_ports_1_addr;
	input [22:0] io_read_ports_1_data_mantissa;
	input [7:0] io_read_ports_1_data_exponent;
	input io_read_ports_1_data_sign;
	output wire io_read_ports_2_valid;
	output wire [4:0] io_read_ports_2_addr;
	input [22:0] io_read_ports_2_data_mantissa;
	input [7:0] io_read_ports_2_data_exponent;
	input io_read_ports_2_data_sign;
	output wire io_write_ports_0_valid;
	output wire [4:0] io_write_ports_0_addr;
	output wire [22:0] io_write_ports_0_data_mantissa;
	output wire [7:0] io_write_ports_0_data_exponent;
	output wire io_write_ports_0_data_sign;
	output wire io_write_ports_1_valid;
	output wire [4:0] io_write_ports_1_addr;
	output wire [22:0] io_write_ports_1_data_mantissa;
	output wire [7:0] io_write_ports_1_data_exponent;
	output wire io_write_ports_1_data_sign;
	input [31:0] io_rs1_data;
	input io_scalar_rd_ready;
	output wire io_scalar_rd_valid;
	output wire [4:0] io_scalar_rd_bits_addr;
	output wire [31:0] io_scalar_rd_bits_data;
	output wire io_csr_in_fflags_valid;
	output wire [4:0] io_csr_in_fflags_bits;
	input [2:0] io_csr_out_frm;
	input io_lsu_rd_valid;
	input [4:0] io_lsu_rd_bits_addr;
	input [31:0] io_lsu_rd_bits_data;
	wire instQueue_io_deq_ready;
	wire _floatCoreWrapper_io_out_ready_i_T_4;
	wire _floatCoreWrapper_io_in_valid_i_T_4;
	wire _scalar_rd_pipe_q_io_enq_ready;
	wire _floatCoreWrapper_in_ready_o;
	wire _floatCoreWrapper_out_valid_o;
	wire [31:0] _floatCoreWrapper_result_o;
	wire _floatCoreWrapper_status_o_0;
	wire _floatCoreWrapper_status_o_1;
	wire _floatCoreWrapper_status_o_2;
	wire _floatCoreWrapper_status_o_3;
	wire _floatCoreWrapper_status_o_4;
	wire _instQueue_io_deq_valid;
	wire [2:0] _instQueue_io_deq_bits_opcode;
	wire [4:0] _instQueue_io_deq_bits_funct5;
	wire [2:0] _instQueue_io_deq_bits_src_fmt;
	wire [2:0] _instQueue_io_deq_bits_dst_fmt;
	wire [4:0] _instQueue_io_deq_bits_rs3;
	wire [4:0] _instQueue_io_deq_bits_rs2;
	wire [4:0] _instQueue_io_deq_bits_rs1;
	wire [2:0] _instQueue_io_deq_bits_rm;
	wire [31:0] _instQueue_io_deq_bits_inst;
	wire _instQueue_io_deq_bits_scalar_rd;
	wire [4:0] _instQueue_io_deq_bits_rd;
	wire _instQueue_io_count;
	wire _opfp_mod_T_6 = _instQueue_io_deq_bits_funct5 == 5'h04;
	wire _opfp_mod_T_8 = _instQueue_io_deq_bits_funct5 == 5'h18;
	wire _fmv_to_gpr_T = _instQueue_io_deq_bits_funct5 == 5'h1c;
	wire _opfp_mod_T_10 = _instQueue_io_deq_bits_funct5 == 5'h1a;
	wire [3:0] opfp_operation = (_instQueue_io_deq_bits_funct5 == (5'h08) ? 4'ha : (_opfp_mod_T_10 ? 4'hc : (_fmv_to_gpr_T ? 4'h9 : (_instQueue_io_deq_bits_funct5 == (5'h14) ? 4'h8 : (_opfp_mod_T_8 ? 4'hb : {1'h0, (_instQueue_io_deq_bits_funct5 == (5'h05) ? 3'h7 : (_opfp_mod_T_6 ? 3'h6 : (_instQueue_io_deq_bits_funct5 == (5'h0b) ? 3'h5 : (_instQueue_io_deq_bits_funct5 == (5'h03) ? 3'h4 : {2'h1, _instQueue_io_deq_bits_funct5 == 5'h02}))))})))));
	wire [31:0] _GEN = {20'h21100, opfp_operation, 8'hf2};
	wire [3:0] op_i = _GEN[_instQueue_io_deq_bits_opcode * 4+:4];
	wire _read_port_2_valid_T = op_i == 4'h0;
	wire _read_port_2_valid_T_1 = op_i == 4'h1;
	wire _is_32b_int_conv_T = _instQueue_io_deq_bits_opcode == 3'h2;
	wire _floatCoreWrapper_io_operands_i_0_T_1 = opfp_operation == 4'hc;
	wire is_fmt_bf16 = _instQueue_io_deq_bits_inst[26:25] == 2'h2;
	wire _fmv_to_fpr_T = _instQueue_io_deq_bits_funct5 == 5'h1e;
	wire fmv = (((_instQueue_io_deq_valid & _is_32b_int_conv_T) & (_fmv_to_gpr_T | _fmv_to_fpr_T)) & (_instQueue_io_deq_bits_rm == 3'h0)) & ((_instQueue_io_deq_bits_inst[26:25] == 2'h0) | is_fmt_bf16);
	wire fmv_to_gpr = fmv & _fmv_to_gpr_T;
	wire fmv_to_fpr = fmv & _fmv_to_fpr_T;
	wire _op2_addr_T = op_i == 4'h2;
	wire inst_rm_valid = (((((_instQueue_io_deq_bits_rm == 3'h0) | (_instQueue_io_deq_bits_rm == 3'h1)) | (_instQueue_io_deq_bits_rm == 3'h2)) | (_instQueue_io_deq_bits_rm == 3'h3)) | (_instQueue_io_deq_bits_rm == 3'h4)) | &_instQueue_io_deq_bits_rm;
	wire csr_rm_valid = (((((io_csr_out_frm == 3'h0) | (io_csr_out_frm == 3'h1)) | (io_csr_out_frm == 3'h2)) | (io_csr_out_frm == 3'h3)) | (io_csr_out_frm == 3'h4)) | &io_csr_out_frm;
	reg fpuActive;
	wire _io_csr_in_fflags_valid_T = instQueue_io_deq_ready & _instQueue_io_deq_valid;
	wire _instQueue_io_deq_ready_T = _floatCoreWrapper_io_in_valid_i_T_4 & _floatCoreWrapper_in_ready_o;
	assign _floatCoreWrapper_io_in_valid_i_T_4 = (((_instQueue_io_deq_valid & ~fmv) & ~fpuActive) & inst_rm_valid) & (~(&_instQueue_io_deq_bits_rm) | (~(~csr_rm_valid | (csr_rm_valid & (&io_csr_out_frm))) & csr_rm_valid));
	wire [31:0] _io_write_ports_0_data_T_1 = (fmv_to_fpr ? (is_fmt_bf16 ? {16'hffff, io_rs1_data[15:0]} : io_rs1_data) : _floatCoreWrapper_result_o);
	assign _floatCoreWrapper_io_out_ready_i_T_4 = ((_instQueue_io_deq_valid & _instQueue_io_deq_bits_scalar_rd) & _scalar_rd_pipe_q_io_enq_ready) | (_instQueue_io_deq_valid & ~_instQueue_io_deq_bits_scalar_rd);
	assign instQueue_io_deq_ready = (((_instQueue_io_deq_ready_T | fpuActive) & _floatCoreWrapper_io_out_ready_i_T_4) & _floatCoreWrapper_out_valid_o) | fmv;
	always @(posedge clock or posedge reset)
		if (reset)
			fpuActive <= 1'h0;
		else
			fpuActive <= ~_io_csr_in_fflags_valid_T & (_instQueue_io_deq_ready_T | fpuActive);
	Queue1_FloatInstruction instQueue(
		.clock(clock),
		.reset(reset),
		.io_enq_valid(io_inst_valid),
		.io_enq_bits_opcode(io_inst_bits_opcode),
		.io_enq_bits_funct5(io_inst_bits_funct5),
		.io_enq_bits_src_fmt(io_inst_bits_src_fmt),
		.io_enq_bits_dst_fmt(io_inst_bits_dst_fmt),
		.io_enq_bits_rs3(io_inst_bits_rs3),
		.io_enq_bits_rs2(io_inst_bits_rs2),
		.io_enq_bits_rs1(io_inst_bits_rs1),
		.io_enq_bits_rm(io_inst_bits_rm),
		.io_enq_bits_inst(io_inst_bits_inst),
		.io_enq_bits_pc(io_inst_bits_pc),
		.io_enq_bits_scalar_rd(io_inst_bits_scalar_rd),
		.io_enq_bits_scalar_rs1(io_inst_bits_scalar_rs1),
		.io_enq_bits_float_rs1(io_inst_bits_float_rs1),
		.io_enq_bits_rd(io_inst_bits_rd),
		.io_enq_bits_uses_rs3(io_inst_bits_uses_rs3),
		.io_enq_bits_uses_rs2(io_inst_bits_uses_rs2),
		.io_deq_ready(instQueue_io_deq_ready),
		.io_deq_valid(_instQueue_io_deq_valid),
		.io_deq_bits_opcode(_instQueue_io_deq_bits_opcode),
		.io_deq_bits_funct5(_instQueue_io_deq_bits_funct5),
		.io_deq_bits_src_fmt(_instQueue_io_deq_bits_src_fmt),
		.io_deq_bits_dst_fmt(_instQueue_io_deq_bits_dst_fmt),
		.io_deq_bits_rs3(_instQueue_io_deq_bits_rs3),
		.io_deq_bits_rs2(_instQueue_io_deq_bits_rs2),
		.io_deq_bits_rs1(_instQueue_io_deq_bits_rs1),
		.io_deq_bits_rm(_instQueue_io_deq_bits_rm),
		.io_deq_bits_inst(_instQueue_io_deq_bits_inst),
		.io_deq_bits_scalar_rd(_instQueue_io_deq_bits_scalar_rd),
		.io_deq_bits_rd(_instQueue_io_deq_bits_rd),
		.io_count(_instQueue_io_count)
	);
	FloatCoreWrapper floatCoreWrapper(
		.clk_i(clock),
		.rst_ni(~reset),
		.in_valid_i(_floatCoreWrapper_io_in_valid_i_T_4),
		.in_ready_o(_floatCoreWrapper_in_ready_o),
		.operands_i_0((_is_32b_int_conv_T & _floatCoreWrapper_io_operands_i_0_T_1 ? io_rs1_data : {io_read_ports_0_data_sign, io_read_ports_0_data_exponent, io_read_ports_0_data_mantissa})),
		.operands_i_1({io_read_ports_1_data_sign, io_read_ports_1_data_exponent, io_read_ports_1_data_mantissa}),
		.operands_i_2({io_read_ports_2_data_sign, io_read_ports_2_data_exponent, io_read_ports_2_data_mantissa}),
		.op_i(op_i),
		.op_mod_i((_instQueue_io_deq_bits_opcode != 3'h6) & (((_instQueue_io_deq_bits_opcode == 3'h5) | (_instQueue_io_deq_bits_opcode == 3'h4)) | (((_instQueue_io_deq_bits_opcode != 3'h3) & (_instQueue_io_deq_bits_opcode == 3'h2)) & (_opfp_mod_T_10 | _opfp_mod_T_8 ? _instQueue_io_deq_bits_rs2[0] : _opfp_mod_T_6 | (_instQueue_io_deq_bits_funct5 == 5'h01))))),
		.rnd_mode_i((inst_rm_valid & (&_instQueue_io_deq_bits_rm) ? io_csr_out_frm : _instQueue_io_deq_bits_rm)),
		.src_fmt_i(_instQueue_io_deq_bits_src_fmt),
		.dst_fmt_i(_instQueue_io_deq_bits_dst_fmt),
		.int_fmt_i({1'h1, _instQueue_io_deq_bits_rs2[1]}),
		.flush_i(1'h0),
		.out_valid_o(_floatCoreWrapper_out_valid_o),
		.out_ready_i(_floatCoreWrapper_io_out_ready_i_T_4),
		.result_o(_floatCoreWrapper_result_o),
		.status_o_0(_floatCoreWrapper_status_o_0),
		.status_o_1(_floatCoreWrapper_status_o_1),
		.status_o_2(_floatCoreWrapper_status_o_2),
		.status_o_3(_floatCoreWrapper_status_o_3),
		.status_o_4(_floatCoreWrapper_status_o_4),
		.busy_o(),
		.early_valid_o()
	);
	Queue2_RegfileWriteDataIO scalar_rd_pipe_q(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(_scalar_rd_pipe_q_io_enq_ready),
		.io_enq_valid(((((_instQueue_io_deq_ready_T | fpuActive) & _floatCoreWrapper_out_valid_o) & _floatCoreWrapper_io_out_ready_i_T_4) & _instQueue_io_deq_bits_scalar_rd) | fmv_to_gpr),
		.io_enq_bits_addr(_instQueue_io_deq_bits_rd),
		.io_enq_bits_data((fmv_to_gpr ? (is_fmt_bf16 ? {{16 {io_read_ports_0_data_mantissa[15]}}, io_read_ports_0_data_mantissa[15:0]} : {io_read_ports_0_data_sign, io_read_ports_0_data_exponent, io_read_ports_0_data_mantissa}) : _floatCoreWrapper_result_o)),
		.io_deq_ready(io_scalar_rd_ready),
		.io_deq_valid(io_scalar_rd_valid),
		.io_deq_bits_addr(io_scalar_rd_bits_addr),
		.io_deq_bits_data(io_scalar_rd_bits_data)
	);
	assign io_inst_ready = ~_instQueue_io_count;
	assign io_read_ports_0_valid = ((op_i != 4'h2) & _instQueue_io_deq_valid) & (~fpuActive | fmv);
	assign io_read_ports_0_addr = _instQueue_io_deq_bits_rs1;
	assign io_read_ports_1_valid = ((|{_read_port_2_valid_T_1, _read_port_2_valid_T} | (_is_32b_int_conv_T & ({opfp_operation == 4'ha, _floatCoreWrapper_io_operands_i_0_T_1, opfp_operation == 4'hb, opfp_operation == 4'h9, opfp_operation == 4'h5} == 5'h00))) & _instQueue_io_deq_valid) & (~fpuActive | fmv);
	assign io_read_ports_1_addr = (_op2_addr_T ? _instQueue_io_deq_bits_rs1 : _instQueue_io_deq_bits_rs2);
	assign io_read_ports_2_valid = ((|{_read_port_2_valid_T_1, _read_port_2_valid_T} | (_is_32b_int_conv_T & (opfp_operation == 4'h2))) & _instQueue_io_deq_valid) & (~fpuActive | fmv);
	assign io_read_ports_2_addr = (_op2_addr_T ? _instQueue_io_deq_bits_rs2 : _instQueue_io_deq_bits_rs3);
	assign io_write_ports_0_valid = (((_floatCoreWrapper_out_valid_o & _io_csr_in_fflags_valid_T) & ~_instQueue_io_deq_bits_scalar_rd) | fmv_to_fpr) & ~(_instQueue_io_deq_valid & (_instQueue_io_deq_bits_opcode == 3'h1));
	assign io_write_ports_0_addr = _instQueue_io_deq_bits_rd;
	assign io_write_ports_0_data_mantissa = _io_write_ports_0_data_T_1[22:0];
	assign io_write_ports_0_data_exponent = _io_write_ports_0_data_T_1[30:23];
	assign io_write_ports_0_data_sign = _io_write_ports_0_data_T_1[31];
	assign io_write_ports_1_valid = io_lsu_rd_valid;
	assign io_write_ports_1_addr = io_lsu_rd_bits_addr;
	assign io_write_ports_1_data_mantissa = io_lsu_rd_bits_data[22:0];
	assign io_write_ports_1_data_exponent = io_lsu_rd_bits_data[30:23];
	assign io_write_ports_1_data_sign = io_lsu_rd_bits_data[31];
	assign io_csr_in_fflags_valid = (_floatCoreWrapper_out_valid_o & _io_csr_in_fflags_valid_T) & ~fmv;
	assign io_csr_in_fflags_bits = {_floatCoreWrapper_status_o_4, _floatCoreWrapper_status_o_3, _floatCoreWrapper_status_o_2, _floatCoreWrapper_status_o_1, _floatCoreWrapper_status_o_0};
endmodule
