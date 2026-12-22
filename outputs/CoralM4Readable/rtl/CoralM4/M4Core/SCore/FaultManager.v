// Coral M4 · FaultManager
// 原始实现  hdl/chisel/src/coralnpu/scalar/FaultManager.scala
// 按指令年龄挑出最早的译码异常，再按访存、向量、译码、取指的优先级选取陷阱信息。
module FaultManager (
  input  wire            io_in_fault_0_csr_i,  // 输入 in fault 控制状态寄存器
  input  wire            io_in_fault_0_jal_i,  // 输入 in fault jal
  input  wire            io_in_fault_0_jalr_i,  // 输入 in fault jalr
  input  wire            io_in_fault_0_undef_i,  // 输入 in fault undef
  input  wire            io_in_fault_0_rvv_i,  // 输入 in fault rvv
  input  wire            io_in_fault_1_jal_i,  // 输入 in fault jal
  input  wire            io_in_fault_1_jalr_i,  // 输入 in fault jalr
  input  wire            io_in_fault_2_jal_i,  // 输入 in fault jal
  input  wire            io_in_fault_2_jalr_i,  // 输入 in fault jalr
  input  wire            io_in_fault_3_jal_i,  // 输入 in fault jal
  input  wire            io_in_fault_3_jalr_i,  // 输入 in fault jalr
  input  wire [31:0]     io_in_pc_0_pc_i,  // 输入 in 程序计数 程序计数
  input  wire [31:0]     io_in_pc_1_pc_i,  // 输入 in 程序计数 程序计数
  input  wire [31:0]     io_in_pc_2_pc_i,  // 输入 in 程序计数 程序计数
  input  wire [31:0]     io_in_pc_3_pc_i,  // 输入 in 程序计数 程序计数

  // in_memory_fault
  input  wire            io_in_memory_fault_valid_i,  // 输入 in fault 有效
  input  wire            io_in_memory_fault_bits_write_i,  // 输入 in fault 位域 写
  input  wire [31:0]     io_in_memory_fault_bits_addr_i,  // 输入 in fault 位域 地址
  input  wire [31:0]     io_in_memory_fault_bits_epc_i,  // 输入 in fault 位域 epc
  input  wire            io_in_memory_fault_bits_vstart_valid_i,  // 输入 in fault 位域 有效
  input  wire [6:0]      io_in_memory_fault_bits_vstart_bits_i,  // 输入 in fault 位域 位域

  // in_rvv_fault
  input  wire            io_in_rvv_fault_valid_i,  // 输入 in rvv fault 有效
  input  wire [31:0]     io_in_rvv_fault_bits_mepc_i,  // 输入 in rvv fault 位域 mepc
  input  wire [31:0]     io_in_rvv_fault_bits_mtval_i,  // 输入 in rvv fault 位域 mtval
  input  wire [3:0]      io_in_rvv_fault_bits_rob_tag_i,  // 输入 in rvv fault 位域 rob 标签
  input  wire [31:0]     io_in_undef_0_inst_i,  // 输入 in undef 指令
  input  wire [31:0]     io_in_undef_1_inst_i,  // 输入 in undef 指令
  input  wire [31:0]     io_in_undef_2_inst_i,  // 输入 in undef 指令
  input  wire [31:0]     io_in_undef_3_inst_i,  // 输入 in undef 指令
  input  wire [31:0]     io_in_jal_0_target_i,  // 输入 in jal
  input  wire [31:0]     io_in_jal_1_target_i,  // 输入 in jal
  input  wire [31:0]     io_in_jal_2_target_i,  // 输入 in jal
  input  wire [31:0]     io_in_jal_3_target_i,  // 输入 in jal
  input  wire [31:0]     io_in_jalr_0_target_i,  // 输入 in jalr
  input  wire [31:0]     io_in_jalr_1_target_i,  // 输入 in jalr
  input  wire [31:0]     io_in_jalr_2_target_i,  // 输入 in jalr
  input  wire [31:0]     io_in_jalr_3_target_i,  // 输入 in jalr
  input  wire            io_in_fetchFault_valid_i,  // 输入 in 有效
  input  wire [31:0]     io_in_fetchFault_bits_i,  // 输入 in 位域

  // out
  output wire            io_out_valid_o,  // 输出 out 有效
  output wire [31:0]     io_out_bits_mepc_o,  // 输出 out 位域 mepc
  output wire [31:0]     io_out_bits_mtval_o,  // 输出 out 位域 mtval
  output wire [31:0]     io_out_bits_mcause_o,  // 输出 out 位域
  output wire            io_out_bits_decode_o,  // 输出 out 位域 译码
  output wire            io_out_bits_is_rvv_o,  // 输出 out 位域 is rvv
  output wire [3:0]      io_out_bits_rob_tag_o,  // 输出 out 位域 rob 标签
  output wire            io_out_bits_vstart_valid_o,  // 输出 out 位域 有效
  output wire [6:0]      io_out_bits_vstart_bits_o  // 输出 out 位域 位域
);

  // ① 每个位置可能有跳转对齐错误。只有第 0 路还有 CSR、非法指令和向量译码错误。
  wire [3:0] jal  = {io_in_fault_3_jal_i, io_in_fault_2_jal_i, io_in_fault_1_jal_i, io_in_fault_0_jal_i};
  wire [3:0] jalr = {io_in_fault_3_jalr_i, io_in_fault_2_jalr_i, io_in_fault_1_jalr_i, io_in_fault_0_jalr_i};
  wire illegal = io_in_fault_0_undef_i || io_in_fault_0_rvv_i;
  wire [3:0] faults = jal | jalr | {3'b0, illegal || io_in_fault_0_csr_i};
  wire [1:0] first = faults[0] ? 0 : faults[1] ? 1 : faults[2] ? 2 : 3;
  wire decode = |faults;
  wire memory = io_in_memory_fault_valid_i;
  wire vector_fault = io_in_rvv_fault_valid_i;

  // ② 选择同一条指令的 PC 和跳转目标，避免混用相邻通道。
  wire [31:0] pc [0:3];
  wire [31:0] direct [0:3];
  wire [31:0] indirect [0:3];
  assign pc[0] = io_in_pc_0_pc_i;
  assign direct[0] = io_in_jal_0_target_i;
  assign indirect[0] = io_in_jalr_0_target_i;
  assign pc[1] = io_in_pc_1_pc_i;
  assign direct[1] = io_in_jal_1_target_i;
  assign indirect[1] = io_in_jalr_1_target_i;
  assign pc[2] = io_in_pc_2_pc_i;
  assign direct[2] = io_in_jal_2_target_i;
  assign indirect[2] = io_in_jalr_2_target_i;
  assign pc[3] = io_in_pc_3_pc_i;
  assign direct[3] = io_in_jal_3_target_i;
  assign indirect[3] = io_in_jalr_3_target_i;

  wire [31:0] detail = io_in_fault_0_csr_i ? io_in_undef_0_inst_i :
                       jal[first] ? direct[first] :
                       jalr[first] ? indirect[first] & 32'hffff_fffe :
                       illegal ? io_in_undef_0_inst_i : 0;

  // ③ mcause 依次为读/写访问错误、非法指令、跳转未对齐、取指访问错误。
  assign io_out_valid_o = memory || vector_fault || decode || io_in_fetchFault_valid_i;
  assign io_out_bits_mcause_o =
      memory ? (io_in_memory_fault_bits_write_i ? 32'd7 : 32'd5) :
      vector_fault || io_in_fault_0_csr_i ? 32'd2 :
      jal[first] || jalr[first] ? 0 :
      illegal ? 32'd2 : {31'b0, io_in_fetchFault_valid_i};
  assign io_out_bits_mepc_o = memory ? io_in_memory_fault_bits_epc_i :
                            vector_fault ? io_in_rvv_fault_bits_mepc_i :
                            decode ? pc[first] :
                            io_in_fetchFault_valid_i ? io_in_fetchFault_bits_i : 0;
  assign io_out_bits_mtval_o = memory ? io_in_memory_fault_bits_addr_i :
                             vector_fault ? io_in_rvv_fault_bits_mtval_i : detail;

  // 来源标志独立传送，上层依据 valid 和原因选择对应的附加信息。
  assign io_out_bits_decode_o = decode;
  assign io_out_bits_is_rvv_o = vector_fault;
  assign io_out_bits_rob_tag_o = io_in_rvv_fault_bits_rob_tag_i;
  assign io_out_bits_vstart_valid_o = io_in_memory_fault_bits_vstart_valid_i;
  assign io_out_bits_vstart_bits_o = io_in_memory_fault_bits_vstart_bits_i;
endmodule
