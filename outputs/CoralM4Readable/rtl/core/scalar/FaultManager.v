// Coral M4 · FaultManager
// 原始实现  hdl/chisel/src/coralnpu/scalar/FaultManager.scala
// 按指令年龄挑出最早的译码异常，再按访存、向量、译码、取指的优先级选取陷阱信息。
module FaultManager (
  input  wire            io_in_fault_0_csr,
  input  wire            io_in_fault_0_jal,
  input  wire            io_in_fault_0_jalr,
  input  wire            io_in_fault_0_undef,
  input  wire            io_in_fault_0_rvv,
  input  wire            io_in_fault_1_jal,
  input  wire            io_in_fault_1_jalr,
  input  wire            io_in_fault_2_jal,
  input  wire            io_in_fault_2_jalr,
  input  wire            io_in_fault_3_jal,
  input  wire            io_in_fault_3_jalr,
  input  wire [31:0]     io_in_pc_0_pc,
  input  wire [31:0]     io_in_pc_1_pc,
  input  wire [31:0]     io_in_pc_2_pc,
  input  wire [31:0]     io_in_pc_3_pc,

  // in_memory_fault
  input  wire            io_in_memory_fault_valid,
  input  wire            io_in_memory_fault_bits_write,
  input  wire [31:0]     io_in_memory_fault_bits_addr,
  input  wire [31:0]     io_in_memory_fault_bits_epc,
  input  wire            io_in_memory_fault_bits_vstart_valid,
  input  wire [6:0]      io_in_memory_fault_bits_vstart_bits,

  // in_rvv_fault
  input  wire            io_in_rvv_fault_valid,
  input  wire [31:0]     io_in_rvv_fault_bits_mepc,
  input  wire [31:0]     io_in_rvv_fault_bits_mtval,
  input  wire [3:0]      io_in_rvv_fault_bits_rob_tag,
  input  wire [31:0]     io_in_undef_0_inst,
  input  wire [31:0]     io_in_undef_1_inst,
  input  wire [31:0]     io_in_undef_2_inst,
  input  wire [31:0]     io_in_undef_3_inst,
  input  wire [31:0]     io_in_jal_0_target,
  input  wire [31:0]     io_in_jal_1_target,
  input  wire [31:0]     io_in_jal_2_target,
  input  wire [31:0]     io_in_jal_3_target,
  input  wire [31:0]     io_in_jalr_0_target,
  input  wire [31:0]     io_in_jalr_1_target,
  input  wire [31:0]     io_in_jalr_2_target,
  input  wire [31:0]     io_in_jalr_3_target,
  input  wire            io_in_fetchFault_valid,
  input  wire [31:0]     io_in_fetchFault_bits,

  // out
  output wire            io_out_valid,
  output wire [31:0]     io_out_bits_mepc,
  output wire [31:0]     io_out_bits_mtval,
  output wire [31:0]     io_out_bits_mcause,
  output wire            io_out_bits_decode,
  output wire            io_out_bits_is_rvv,
  output wire [3:0]      io_out_bits_rob_tag,
  output wire            io_out_bits_vstart_valid,
  output wire [6:0]      io_out_bits_vstart_bits
);

  // ① 每个位置可能有跳转对齐错误。只有第 0 路还有 CSR、非法指令和向量译码错误。
  wire [3:0] jal  = {io_in_fault_3_jal, io_in_fault_2_jal, io_in_fault_1_jal, io_in_fault_0_jal};
  wire [3:0] jalr = {io_in_fault_3_jalr, io_in_fault_2_jalr, io_in_fault_1_jalr, io_in_fault_0_jalr};
  wire illegal = io_in_fault_0_undef || io_in_fault_0_rvv;
  wire [3:0] faults = jal | jalr | {3'b0, illegal || io_in_fault_0_csr};
  wire [1:0] first = faults[0] ? 0 : faults[1] ? 1 : faults[2] ? 2 : 3;
  wire decode = |faults;
  wire memory = io_in_memory_fault_valid;
  wire vector_fault = io_in_rvv_fault_valid;

  // ② 选择同一条指令的 PC 和跳转目标，避免混用相邻通道。
  wire [31:0] pc [0:3];
  wire [31:0] direct [0:3];
  wire [31:0] indirect [0:3];
  assign pc[0] = io_in_pc_0_pc;
  assign direct[0] = io_in_jal_0_target;
  assign indirect[0] = io_in_jalr_0_target;
  assign pc[1] = io_in_pc_1_pc;
  assign direct[1] = io_in_jal_1_target;
  assign indirect[1] = io_in_jalr_1_target;
  assign pc[2] = io_in_pc_2_pc;
  assign direct[2] = io_in_jal_2_target;
  assign indirect[2] = io_in_jalr_2_target;
  assign pc[3] = io_in_pc_3_pc;
  assign direct[3] = io_in_jal_3_target;
  assign indirect[3] = io_in_jalr_3_target;

  wire [31:0] detail = io_in_fault_0_csr ? io_in_undef_0_inst :
                       jal[first] ? direct[first] :
                       jalr[first] ? indirect[first] & 32'hffff_fffe :
                       illegal ? io_in_undef_0_inst : 0;

  // ③ mcause 依次为读/写访问错误、非法指令、跳转未对齐、取指访问错误。
  assign io_out_valid = memory || vector_fault || decode || io_in_fetchFault_valid;
  assign io_out_bits_mcause =
      memory ? (io_in_memory_fault_bits_write ? 32'd7 : 32'd5) :
      vector_fault || io_in_fault_0_csr ? 32'd2 :
      jal[first] || jalr[first] ? 0 :
      illegal ? 32'd2 : {31'b0, io_in_fetchFault_valid};
  assign io_out_bits_mepc = memory ? io_in_memory_fault_bits_epc :
                            vector_fault ? io_in_rvv_fault_bits_mepc :
                            decode ? pc[first] :
                            io_in_fetchFault_valid ? io_in_fetchFault_bits : 0;
  assign io_out_bits_mtval = memory ? io_in_memory_fault_bits_addr :
                             vector_fault ? io_in_rvv_fault_bits_mtval : detail;

  // 来源标志独立传送，上层依据 valid 和原因选择对应的附加信息。
  assign io_out_bits_decode = decode;
  assign io_out_bits_is_rvv = vector_fault;
  assign io_out_bits_rob_tag = io_in_rvv_fault_bits_rob_tag;
  assign io_out_bits_vstart_valid = io_in_memory_fault_bits_vstart_valid;
  assign io_out_bits_vstart_bits = io_in_memory_fault_bits_vstart_bits;
endmodule
