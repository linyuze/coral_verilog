// 选择待处理的异常，向控制路径返回异常地址和重启信息。
// 原始实现  hdl/chisel/src/coralnpu/scalar/FaultManager.scala
module FaultManager (
	io_in_fault_0_csr,
	io_in_fault_0_jal,
	io_in_fault_0_jalr,
	io_in_fault_0_undef,
	io_in_fault_0_rvv,
	io_in_fault_1_jal,
	io_in_fault_1_jalr,
	io_in_fault_2_jal,
	io_in_fault_2_jalr,
	io_in_fault_3_jal,
	io_in_fault_3_jalr,
	io_in_pc_0_pc,
	io_in_pc_1_pc,
	io_in_pc_2_pc,
	io_in_pc_3_pc,
	io_in_memory_fault_valid,
	io_in_memory_fault_bits_write,
	io_in_memory_fault_bits_addr,
	io_in_memory_fault_bits_epc,
	io_in_memory_fault_bits_vstart_valid,
	io_in_memory_fault_bits_vstart_bits,
	io_in_rvv_fault_valid,
	io_in_rvv_fault_bits_mepc,
	io_in_rvv_fault_bits_mtval,
	io_in_rvv_fault_bits_rob_tag,
	io_in_undef_0_inst,
	io_in_undef_1_inst,
	io_in_undef_2_inst,
	io_in_undef_3_inst,
	io_in_jal_0_target,
	io_in_jal_1_target,
	io_in_jal_2_target,
	io_in_jal_3_target,
	io_in_jalr_0_target,
	io_in_jalr_1_target,
	io_in_jalr_2_target,
	io_in_jalr_3_target,
	io_in_fetchFault_valid,
	io_in_fetchFault_bits,
	io_out_valid,
	io_out_bits_mepc,
	io_out_bits_mtval,
	io_out_bits_mcause,
	io_out_bits_decode,
	io_out_bits_is_rvv,
	io_out_bits_rob_tag,
	io_out_bits_vstart_valid,
	io_out_bits_vstart_bits
);
	input io_in_fault_0_csr;
	input io_in_fault_0_jal;
	input io_in_fault_0_jalr;
	input io_in_fault_0_undef;
	input io_in_fault_0_rvv;
	input io_in_fault_1_jal;
	input io_in_fault_1_jalr;
	input io_in_fault_2_jal;
	input io_in_fault_2_jalr;
	input io_in_fault_3_jal;
	input io_in_fault_3_jalr;
	input [31:0] io_in_pc_0_pc;
	input [31:0] io_in_pc_1_pc;
	input [31:0] io_in_pc_2_pc;
	input [31:0] io_in_pc_3_pc;
	input io_in_memory_fault_valid;
	input io_in_memory_fault_bits_write;
	input [31:0] io_in_memory_fault_bits_addr;
	input [31:0] io_in_memory_fault_bits_epc;
	input io_in_memory_fault_bits_vstart_valid;
	input [6:0] io_in_memory_fault_bits_vstart_bits;
	input io_in_rvv_fault_valid;
	input [31:0] io_in_rvv_fault_bits_mepc;
	input [31:0] io_in_rvv_fault_bits_mtval;
	input [3:0] io_in_rvv_fault_bits_rob_tag;
	input [31:0] io_in_undef_0_inst;
	input [31:0] io_in_undef_1_inst;
	input [31:0] io_in_undef_2_inst;
	input [31:0] io_in_undef_3_inst;
	input [31:0] io_in_jal_0_target;
	input [31:0] io_in_jal_1_target;
	input [31:0] io_in_jal_2_target;
	input [31:0] io_in_jal_3_target;
	input [31:0] io_in_jalr_0_target;
	input [31:0] io_in_jalr_1_target;
	input [31:0] io_in_jalr_2_target;
	input [31:0] io_in_jalr_3_target;
	input io_in_fetchFault_valid;
	input [31:0] io_in_fetchFault_bits;
	output wire io_out_valid;
	output wire [31:0] io_out_bits_mepc;
	output wire [31:0] io_out_bits_mtval;
	output wire [31:0] io_out_bits_mcause;
	output wire io_out_bits_decode;
	output wire io_out_bits_is_rvv;
	output wire [3:0] io_out_bits_rob_tag;
	output wire io_out_bits_vstart_valid;
	output wire [6:0] io_out_bits_vstart_bits;
	wire faults_0 = (((io_in_fault_0_csr | io_in_fault_0_jal) | io_in_fault_0_jalr) | io_in_fault_0_undef) | io_in_fault_0_rvv;
	wire faults_1 = io_in_fault_1_jal | io_in_fault_1_jalr;
	wire faults_2 = io_in_fault_2_jal | io_in_fault_2_jalr;
	wire fault = (((faults_0 | faults_1) | faults_2) | io_in_fault_3_jal) | io_in_fault_3_jalr;
	wire [1:0] first_fault = (faults_0 ? 2'h0 : (faults_1 ? 2'h1 : {1'h1, ~faults_2}));
	wire [1:0] undef_fault_idx = (io_in_fault_0_undef ? 2'h0 : 2'h3);
	wire [1:0] csr_fault_idx = (io_in_fault_0_csr ? 2'h0 : 2'h3);
	wire [1:0] jal_fault_idx = (io_in_fault_0_jal ? 2'h0 : (io_in_fault_1_jal ? 2'h1 : {1'h1, ~io_in_fault_2_jal}));
	wire [1:0] jalr_fault_idx = (io_in_fault_0_jalr ? 2'h0 : (io_in_fault_1_jalr ? 2'h1 : {1'h1, ~io_in_fault_2_jalr}));
	wire [1:0] rvv_dispatch_fault_idx = (io_in_fault_0_rvv ? 2'h0 : 2'h3);
	wire load_fault = io_in_memory_fault_valid & ~io_in_memory_fault_bits_write;
	wire store_fault = io_in_memory_fault_valid & io_in_memory_fault_bits_write;
	wire [127:0] _GEN = {io_in_pc_3_pc, io_in_pc_2_pc, io_in_pc_1_pc, io_in_pc_0_pc};
	wire _GEN_0 = load_fault | store_fault;
	wire first_fault_is_csr = io_in_fault_0_csr & (csr_fault_idx == first_fault);
	wire first_fault_is_jal = (((io_in_fault_0_jal | io_in_fault_1_jal) | io_in_fault_2_jal) | io_in_fault_3_jal) & (jal_fault_idx == first_fault);
	wire first_fault_is_jalr = (((io_in_fault_0_jalr | io_in_fault_1_jalr) | io_in_fault_2_jalr) | io_in_fault_3_jalr) & (jalr_fault_idx == first_fault);
	wire first_fault_is_undef = io_in_fault_0_undef & (undef_fault_idx == first_fault);
	wire first_fault_is_rvv_dispatch = io_in_fault_0_rvv & (rvv_dispatch_fault_idx == first_fault);
	wire [127:0] _GEN_1 = {io_in_jalr_3_target, io_in_jalr_2_target, io_in_jalr_1_target, io_in_jalr_0_target};
	wire [127:0] _GEN_2 = {io_in_undef_3_inst, io_in_undef_2_inst, io_in_undef_1_inst, io_in_undef_0_inst};
	wire [127:0] _GEN_3 = {io_in_jal_3_target, io_in_jal_2_target, io_in_jal_1_target, io_in_jal_0_target};
	assign io_out_valid = (((fault | io_in_fetchFault_valid) | load_fault) | store_fault) | io_in_rvv_fault_valid;
	assign io_out_bits_mepc = (_GEN_0 ? io_in_memory_fault_bits_epc : (io_in_rvv_fault_valid ? io_in_rvv_fault_bits_mepc : (fault ? _GEN[first_fault * 32+:32] : (io_in_fetchFault_valid ? io_in_fetchFault_bits : 32'h00000000))));
	assign io_out_bits_mtval = (_GEN_0 ? io_in_memory_fault_bits_addr : (io_in_rvv_fault_valid ? io_in_rvv_fault_bits_mtval : (first_fault_is_csr ? _GEN_2[csr_fault_idx * 32+:32] : (first_fault_is_jal ? _GEN_3[jal_fault_idx * 32+:32] : (first_fault_is_jalr ? _GEN_1[jalr_fault_idx * 32+:32] & 32'hfffffffe : (first_fault_is_undef ? _GEN_2[undef_fault_idx * 32+:32] : (first_fault_is_rvv_dispatch ? _GEN_2[rvv_dispatch_fault_idx * 32+:32] : 32'h00000000)))))));
	assign io_out_bits_mcause = (load_fault ? 32'h00000005 : (store_fault ? 32'h00000007 : (io_in_rvv_fault_valid | first_fault_is_csr ? 32'h00000002 : (first_fault_is_jal | first_fault_is_jalr ? 32'h00000000 : (first_fault_is_undef | first_fault_is_rvv_dispatch ? 32'h00000002 : {31'h00000000, io_in_fetchFault_valid})))));
	assign io_out_bits_decode = (((first_fault_is_csr | first_fault_is_jal) | first_fault_is_jalr) | first_fault_is_undef) | first_fault_is_rvv_dispatch;
	assign io_out_bits_is_rvv = io_in_rvv_fault_valid;
	assign io_out_bits_rob_tag = io_in_rvv_fault_bits_rob_tag;
	assign io_out_bits_vstart_valid = io_in_memory_fault_bits_vstart_valid;
	assign io_out_bits_vstart_bits = io_in_memory_fault_bits_vstart_bits;
endmodule
