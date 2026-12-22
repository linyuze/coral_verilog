// Coral M4 · DispatchV2
// 原始实现  hdl/chisel/src/coralnpu/scalar/Decode.scala
// Decode.scala · 四路按序发射。
// 取指包 → 并行译码 → 依赖 / 容量 / 例外检查 → 执行端口 → 接收反馈。
// 除两项跨拍保护外，以上均为同一拍内的组合路径。
module DispatchV2 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位
  input  wire            io_halted_i,  // 输入 halted
  input  wire            io_lsuActive_i,  // 输入 lsuActive
  input  wire [31:0]     io_scoreboard_regd_i,  // 输入 regd
  input  wire [31:0]     io_scoreboard_comb_i,  // 输入 comb
  input  wire [31:0]     io_fscoreboard_i,  // 输入 fscoreboard
  input  wire            io_branchTaken_i,  // 输入 branchTaken
  output wire            io_csrFault_0_o,  // 输出 csrFault_0
  output wire            io_jalFault_0_o,  // 输出 jalFault_0
  output wire            io_jalFault_1_o,  // 输出 jalFault_1
  output wire            io_jalFault_2_o,  // 输出 jalFault_2
  output wire            io_jalFault_3_o,  // 输出 jalFault_3
  output wire            io_jalrFault_0_o,  // 输出 jalrFault_0
  output wire            io_jalrFault_1_o,  // 输出 jalrFault_1
  output wire            io_jalrFault_2_o,  // 输出 jalrFault_2
  output wire            io_jalrFault_3_o,  // 输出 jalrFault_3
  output wire            io_undefFault_0_o,  // 输出 undefFault_0
  output wire            io_rvvFault_0_o,  // 输出 rvvFault_0
  output wire [31:0]     io_bruTarget_0_o,  // 输出 bruTarget_0
  output wire [31:0]     io_bruTarget_1_o,  // 输出 bruTarget_1
  output wire [31:0]     io_bruTarget_2_o,  // 输出 bruTarget_2
  output wire [31:0]     io_bruTarget_3_o,  // 输出 bruTarget_3
  input  wire [31:0]     io_jalrTarget_0_data_i,  // 输入 数据
  input  wire [31:0]     io_jalrTarget_1_data_i,  // 输入 数据
  input  wire [31:0]     io_jalrTarget_2_data_i,  // 输入 数据
  input  wire [31:0]     io_jalrTarget_3_data_i,  // 输入 数据
  input  wire            io_interlock_i,  // 输入 interlock

  // inst_0
  output wire            io_inst_0_ready_o,  // 输出 指令 就绪
  input  wire            io_inst_0_valid_i,  // 输入 指令 有效
  input  wire [31:0]     io_inst_0_bits_addr_i,  // 输入 指令 位域 地址
  input  wire [31:0]     io_inst_0_bits_inst_i,  // 输入 指令 位域 指令
  input  wire            io_inst_0_bits_brchFwd_i,  // 输入 指令 位域

  // inst_1
  output wire            io_inst_1_ready_o,  // 输出 指令 就绪
  input  wire            io_inst_1_valid_i,  // 输入 指令 有效
  input  wire [31:0]     io_inst_1_bits_addr_i,  // 输入 指令 位域 地址
  input  wire [31:0]     io_inst_1_bits_inst_i,  // 输入 指令 位域 指令
  input  wire            io_inst_1_bits_brchFwd_i,  // 输入 指令 位域

  // inst_2
  output wire            io_inst_2_ready_o,  // 输出 指令 就绪
  input  wire            io_inst_2_valid_i,  // 输入 指令 有效
  input  wire [31:0]     io_inst_2_bits_addr_i,  // 输入 指令 位域 地址
  input  wire [31:0]     io_inst_2_bits_inst_i,  // 输入 指令 位域 指令
  input  wire            io_inst_2_bits_brchFwd_i,  // 输入 指令 位域

  // inst_3
  output wire            io_inst_3_ready_o,  // 输出 指令 就绪
  input  wire            io_inst_3_valid_i,  // 输入 指令 有效
  input  wire [31:0]     io_inst_3_bits_addr_i,  // 输入 指令 位域 地址
  input  wire [31:0]     io_inst_3_bits_inst_i,  // 输入 指令 位域 指令
  input  wire            io_inst_3_bits_brchFwd_i,  // 输入 指令 位域
  output wire            io_rs1Read_0_valid_o,  // 输出 rs 读 有效
  output wire [4:0]      io_rs1Read_0_addr_o,  // 输出 rs 读 地址
  output wire            io_rs1Read_1_valid_o,  // 输出 rs 读 有效
  output wire [4:0]      io_rs1Read_1_addr_o,  // 输出 rs 读 地址
  output wire            io_rs1Read_2_valid_o,  // 输出 rs 读 有效
  output wire [4:0]      io_rs1Read_2_addr_o,  // 输出 rs 读 地址
  output wire            io_rs1Read_3_valid_o,  // 输出 rs 读 有效
  output wire [4:0]      io_rs1Read_3_addr_o,  // 输出 rs 读 地址
  output wire            io_rs1Set_0_valid_o,  // 输出 rs 置位 有效
  output wire [31:0]     io_rs1Set_0_value_o,  // 输出 rs 置位 value
  output wire            io_rs1Set_1_valid_o,  // 输出 rs 置位 有效
  output wire [31:0]     io_rs1Set_1_value_o,  // 输出 rs 置位 value
  output wire            io_rs1Set_2_valid_o,  // 输出 rs 置位 有效
  output wire [31:0]     io_rs1Set_2_value_o,  // 输出 rs 置位 value
  output wire            io_rs1Set_3_valid_o,  // 输出 rs 置位 有效
  output wire [31:0]     io_rs1Set_3_value_o,  // 输出 rs 置位 value
  output wire            io_rs2Read_0_valid_o,  // 输出 rs 读 有效
  output wire [4:0]      io_rs2Read_0_addr_o,  // 输出 rs 读 地址
  output wire            io_rs2Read_1_valid_o,  // 输出 rs 读 有效
  output wire [4:0]      io_rs2Read_1_addr_o,  // 输出 rs 读 地址
  output wire            io_rs2Read_2_valid_o,  // 输出 rs 读 有效
  output wire [4:0]      io_rs2Read_2_addr_o,  // 输出 rs 读 地址
  output wire            io_rs2Read_3_valid_o,  // 输出 rs 读 有效
  output wire [4:0]      io_rs2Read_3_addr_o,  // 输出 rs 读 地址
  output wire            io_rs2Set_0_valid_o,  // 输出 rs 置位 有效
  output wire [31:0]     io_rs2Set_0_value_o,  // 输出 rs 置位 value
  output wire            io_rs2Set_1_valid_o,  // 输出 rs 置位 有效
  output wire [31:0]     io_rs2Set_1_value_o,  // 输出 rs 置位 value
  output wire            io_rs2Set_2_valid_o,  // 输出 rs 置位 有效
  output wire [31:0]     io_rs2Set_2_value_o,  // 输出 rs 置位 value
  output wire            io_rs2Set_3_valid_o,  // 输出 rs 置位 有效
  output wire [31:0]     io_rs2Set_3_value_o,  // 输出 rs 置位 value
  output wire            io_rdMark_0_valid_o,  // 输出 有效
  output wire [4:0]      io_rdMark_0_addr_o,  // 输出 地址
  output wire            io_rdMark_1_valid_o,  // 输出 有效
  output wire [4:0]      io_rdMark_1_addr_o,  // 输出 地址
  output wire            io_rdMark_2_valid_o,  // 输出 有效
  output wire [4:0]      io_rdMark_2_addr_o,  // 输出 地址
  output wire            io_rdMark_3_valid_o,  // 输出 有效
  output wire [4:0]      io_rdMark_3_addr_o,  // 输出 地址
  output wire [31:0]     io_busRead_0_immed_o,  // 输出 immed
  output wire [31:0]     io_busRead_1_immed_o,  // 输出 immed
  output wire [31:0]     io_busRead_2_immed_o,  // 输出 immed
  output wire [31:0]     io_busRead_3_immed_o,  // 输出 immed
  output wire            io_rdMark_flt_valid_o,  // 输出 flt 有效
  output wire [4:0]      io_rdMark_flt_addr_o,  // 输出 flt 地址
  output wire            io_rvvRdMark_0_valid_o,  // 输出 有效
  output wire [4:0]      io_rvvRdMark_0_addr_o,  // 输出 地址
  output wire            io_rvvRdMark_1_valid_o,  // 输出 有效
  output wire [4:0]      io_rvvRdMark_1_addr_o,  // 输出 地址
  output wire            io_rvvRdMark_2_valid_o,  // 输出 有效
  output wire [4:0]      io_rvvRdMark_2_addr_o,  // 输出 地址
  output wire            io_rvvRdMark_3_valid_o,  // 输出 有效
  output wire [4:0]      io_rvvRdMark_3_addr_o,  // 输出 地址
  output wire            io_isVector_0_o,  // 输出 isVector_0
  output wire            io_isVector_1_o,  // 输出 isVector_1
  output wire            io_isVector_2_o,  // 输出 isVector_2
  output wire            io_isVector_3_o,  // 输出 isVector_3
  output wire            io_isTile_0_o,  // 输出 isTile_0
  output wire            io_isTile_1_o,  // 输出 isTile_1
  output wire            io_isTile_2_o,  // 输出 isTile_2
  output wire            io_isTile_3_o,  // 输出 isTile_3
  output wire            io_frs1Read_0_valid_o,  // 输出 frs 读 有效
  output wire [4:0]      io_frs1Read_0_addr_o,  // 输出 frs 读 地址
  output wire            io_frs1Read_1_valid_o,  // 输出 frs 读 有效
  output wire            io_frs1Read_2_valid_o,  // 输出 frs 读 有效
  output wire            io_frs1Read_3_valid_o,  // 输出 frs 读 有效

  // alu_0
  output wire            io_alu_0_valid_o,  // 输出 算术逻辑单元 有效
  output wire [4:0]      io_alu_0_bits_addr_o,  // 输出 算术逻辑单元 位域 地址
  output wire [5:0]      io_alu_0_bits_op_o,  // 输出 算术逻辑单元 位域 操作码

  // alu_1
  output wire            io_alu_1_valid_o,  // 输出 算术逻辑单元 有效
  output wire [4:0]      io_alu_1_bits_addr_o,  // 输出 算术逻辑单元 位域 地址
  output wire [5:0]      io_alu_1_bits_op_o,  // 输出 算术逻辑单元 位域 操作码

  // alu_2
  output wire            io_alu_2_valid_o,  // 输出 算术逻辑单元 有效
  output wire [4:0]      io_alu_2_bits_addr_o,  // 输出 算术逻辑单元 位域 地址
  output wire [5:0]      io_alu_2_bits_op_o,  // 输出 算术逻辑单元 位域 操作码

  // alu_3
  output wire            io_alu_3_valid_o,  // 输出 算术逻辑单元 有效
  output wire [4:0]      io_alu_3_bits_addr_o,  // 输出 算术逻辑单元 位域 地址
  output wire [5:0]      io_alu_3_bits_op_o,  // 输出 算术逻辑单元 位域 操作码

  // bru_0
  output wire            io_bru_0_valid_o,  // 输出 分支单元 有效
  output wire            io_bru_0_bits_fwd_o,  // 输出 分支单元 位域 fwd
  output wire [3:0]      io_bru_0_bits_op_o,  // 输出 分支单元 位域 操作码
  output wire [31:0]     io_bru_0_bits_pc_o,  // 输出 分支单元 位域 程序计数
  output wire [31:0]     io_bru_0_bits_target_o,  // 输出 分支单元 位域
  output wire [4:0]      io_bru_0_bits_link_o,  // 输出 分支单元 位域 link

  // bru_1
  output wire            io_bru_1_valid_o,  // 输出 分支单元 有效
  output wire            io_bru_1_bits_fwd_o,  // 输出 分支单元 位域 fwd
  output wire [3:0]      io_bru_1_bits_op_o,  // 输出 分支单元 位域 操作码
  output wire [31:0]     io_bru_1_bits_pc_o,  // 输出 分支单元 位域 程序计数
  output wire [31:0]     io_bru_1_bits_target_o,  // 输出 分支单元 位域
  output wire [4:0]      io_bru_1_bits_link_o,  // 输出 分支单元 位域 link

  // bru_2
  output wire            io_bru_2_valid_o,  // 输出 分支单元 有效
  output wire            io_bru_2_bits_fwd_o,  // 输出 分支单元 位域 fwd
  output wire [3:0]      io_bru_2_bits_op_o,  // 输出 分支单元 位域 操作码
  output wire [31:0]     io_bru_2_bits_pc_o,  // 输出 分支单元 位域 程序计数
  output wire [31:0]     io_bru_2_bits_target_o,  // 输出 分支单元 位域
  output wire [4:0]      io_bru_2_bits_link_o,  // 输出 分支单元 位域 link

  // bru_3
  output wire            io_bru_3_valid_o,  // 输出 分支单元 有效
  output wire            io_bru_3_bits_fwd_o,  // 输出 分支单元 位域 fwd
  output wire [3:0]      io_bru_3_bits_op_o,  // 输出 分支单元 位域 操作码
  output wire [31:0]     io_bru_3_bits_pc_o,  // 输出 分支单元 位域 程序计数
  output wire [31:0]     io_bru_3_bits_target_o,  // 输出 分支单元 位域
  output wire [4:0]      io_bru_3_bits_link_o,  // 输出 分支单元 位域 link

  // csr
  output wire            io_csr_valid_o,  // 输出 控制状态寄存器 有效
  output wire [4:0]      io_csr_bits_addr_o,  // 输出 控制状态寄存器 位域 地址
  output wire [11:0]     io_csr_bits_index_o,  // 输出 控制状态寄存器 位域 索引
  output wire [4:0]      io_csr_bits_rs1_o,  // 输出 控制状态寄存器 位域 rs
  output wire [1:0]      io_csr_bits_op_o,  // 输出 控制状态寄存器 位域 操作码

  // lsu_0
  input  wire            io_lsu_0_ready_i,  // 输入 访存单元 就绪
  output wire            io_lsu_0_valid_o,  // 输出 访存单元 有效
  output wire            io_lsu_0_bits_store_o,  // 输出 访存单元 位域 store
  output wire [4:0]      io_lsu_0_bits_addr_o,  // 输出 访存单元 位域 地址
  output wire [4:0]      io_lsu_0_bits_op_o,  // 输出 访存单元 位域 操作码
  output wire [31:0]     io_lsu_0_bits_pc_o,  // 输出 访存单元 位域 程序计数
  output wire [2:0]      io_lsu_0_bits_elemWidth_o,  // 输出 访存单元 位域
  output wire [2:0]      io_lsu_0_bits_nfields_o,  // 输出 访存单元 位域
  output wire [4:0]      io_lsu_0_bits_bit24To20_o,  // 输出 访存单元 位域 位 To
  output wire            io_lsu_0_bits_vm_o,  // 输出 访存单元 位域 vm

  // lsu_1
  input  wire            io_lsu_1_ready_i,  // 输入 访存单元 就绪
  output wire            io_lsu_1_valid_o,  // 输出 访存单元 有效
  output wire            io_lsu_1_bits_store_o,  // 输出 访存单元 位域 store
  output wire [4:0]      io_lsu_1_bits_addr_o,  // 输出 访存单元 位域 地址
  output wire [4:0]      io_lsu_1_bits_op_o,  // 输出 访存单元 位域 操作码
  output wire [31:0]     io_lsu_1_bits_pc_o,  // 输出 访存单元 位域 程序计数
  output wire [2:0]      io_lsu_1_bits_elemWidth_o,  // 输出 访存单元 位域
  output wire [2:0]      io_lsu_1_bits_nfields_o,  // 输出 访存单元 位域
  output wire [4:0]      io_lsu_1_bits_bit24To20_o,  // 输出 访存单元 位域 位 To
  output wire            io_lsu_1_bits_vm_o,  // 输出 访存单元 位域 vm
  output wire            io_lsu_1_bits_vstartCleared_o,  // 输出 访存单元 位域

  // lsu_2
  input  wire            io_lsu_2_ready_i,  // 输入 访存单元 就绪
  output wire            io_lsu_2_valid_o,  // 输出 访存单元 有效
  output wire            io_lsu_2_bits_store_o,  // 输出 访存单元 位域 store
  output wire [4:0]      io_lsu_2_bits_addr_o,  // 输出 访存单元 位域 地址
  output wire [4:0]      io_lsu_2_bits_op_o,  // 输出 访存单元 位域 操作码
  output wire [31:0]     io_lsu_2_bits_pc_o,  // 输出 访存单元 位域 程序计数
  output wire [2:0]      io_lsu_2_bits_elemWidth_o,  // 输出 访存单元 位域
  output wire [2:0]      io_lsu_2_bits_nfields_o,  // 输出 访存单元 位域
  output wire [4:0]      io_lsu_2_bits_bit24To20_o,  // 输出 访存单元 位域 位 To
  output wire            io_lsu_2_bits_vm_o,  // 输出 访存单元 位域 vm
  output wire            io_lsu_2_bits_vstartCleared_o,  // 输出 访存单元 位域

  // lsu_3
  input  wire            io_lsu_3_ready_i,  // 输入 访存单元 就绪
  output wire            io_lsu_3_valid_o,  // 输出 访存单元 有效
  output wire            io_lsu_3_bits_store_o,  // 输出 访存单元 位域 store
  output wire [4:0]      io_lsu_3_bits_addr_o,  // 输出 访存单元 位域 地址
  output wire [4:0]      io_lsu_3_bits_op_o,  // 输出 访存单元 位域 操作码
  output wire [31:0]     io_lsu_3_bits_pc_o,  // 输出 访存单元 位域 程序计数
  output wire [2:0]      io_lsu_3_bits_elemWidth_o,  // 输出 访存单元 位域
  output wire [2:0]      io_lsu_3_bits_nfields_o,  // 输出 访存单元 位域
  output wire [4:0]      io_lsu_3_bits_bit24To20_o,  // 输出 访存单元 位域 位 To
  output wire            io_lsu_3_bits_vm_o,  // 输出 访存单元 位域 vm
  output wire            io_lsu_3_bits_vstartCleared_o,  // 输出 访存单元 位域
  input  wire [2:0]      io_lsuQueueCapacity_i,  // 输入 lsuQueueCapacity

  // mlu_0
  output wire            io_mlu_0_valid_o,  // 输出 mlu 有效
  output wire [4:0]      io_mlu_0_bits_addr_o,  // 输出 mlu 位域 地址
  output wire [2:0]      io_mlu_0_bits_op_o,  // 输出 mlu 位域 操作码

  // mlu_1
  input  wire            io_mlu_1_ready_i,  // 输入 mlu 就绪
  output wire            io_mlu_1_valid_o,  // 输出 mlu 有效
  output wire [4:0]      io_mlu_1_bits_addr_o,  // 输出 mlu 位域 地址
  output wire [2:0]      io_mlu_1_bits_op_o,  // 输出 mlu 位域 操作码

  // mlu_2
  input  wire            io_mlu_2_ready_i,  // 输入 mlu 就绪
  output wire            io_mlu_2_valid_o,  // 输出 mlu 有效
  output wire [4:0]      io_mlu_2_bits_addr_o,  // 输出 mlu 位域 地址
  output wire [2:0]      io_mlu_2_bits_op_o,  // 输出 mlu 位域 操作码

  // mlu_3
  input  wire            io_mlu_3_ready_i,  // 输入 mlu 就绪
  output wire            io_mlu_3_valid_o,  // 输出 mlu 有效
  output wire [4:0]      io_mlu_3_bits_addr_o,  // 输出 mlu 位域 地址
  output wire [2:0]      io_mlu_3_bits_op_o,  // 输出 mlu 位域 操作码

  // dvu_0
  input  wire            io_dvu_0_ready_i,  // 输入 dvu 就绪
  output wire            io_dvu_0_valid_o,  // 输出 dvu 有效
  output wire [4:0]      io_dvu_0_bits_addr_o,  // 输出 dvu 位域 地址
  output wire [2:0]      io_dvu_0_bits_op_o,  // 输出 dvu 位域 操作码

  // rvv_0
  input  wire            io_rvv_0_ready_i,  // 输入 rvv 就绪
  output wire            io_rvv_0_valid_o,  // 输出 rvv 有效
  output wire [31:0]     io_rvv_0_bits_pc_o,  // 输出 rvv 位域 程序计数
  output wire [1:0]      io_rvv_0_bits_opcode_o,  // 输出 rvv 位域 操作码
  output wire [24:0]     io_rvv_0_bits_bits_o,  // 输出 rvv 位域 位域

  // rvv_1
  input  wire            io_rvv_1_ready_i,  // 输入 rvv 就绪
  output wire            io_rvv_1_valid_o,  // 输出 rvv 有效
  output wire [31:0]     io_rvv_1_bits_pc_o,  // 输出 rvv 位域 程序计数
  output wire [1:0]      io_rvv_1_bits_opcode_o,  // 输出 rvv 位域 操作码
  output wire [24:0]     io_rvv_1_bits_bits_o,  // 输出 rvv 位域 位域

  // rvv_2
  input  wire            io_rvv_2_ready_i,  // 输入 rvv 就绪
  output wire            io_rvv_2_valid_o,  // 输出 rvv 有效
  output wire [31:0]     io_rvv_2_bits_pc_o,  // 输出 rvv 位域 程序计数
  output wire [1:0]      io_rvv_2_bits_opcode_o,  // 输出 rvv 位域 操作码
  output wire [24:0]     io_rvv_2_bits_bits_o,  // 输出 rvv 位域 位域

  // rvv_3
  input  wire            io_rvv_3_ready_i,  // 输入 rvv 就绪
  output wire            io_rvv_3_valid_o,  // 输出 rvv 有效
  output wire [31:0]     io_rvv_3_bits_pc_o,  // 输出 rvv 位域 程序计数
  output wire [1:0]      io_rvv_3_bits_opcode_o,  // 输出 rvv 位域 操作码
  output wire [24:0]     io_rvv_3_bits_bits_o,  // 输出 rvv 位域 位域

  // rvvState
  input  wire            io_rvvState_valid_i,  // 输入 有效
  input  wire [6:0]      io_rvvState_bits_vstart_i,  // 输入 位域
  input  wire [2:0]      io_rvvState_bits_sew_i,  // 输入 位域 sew
  input  wire [2:0]      io_rvvState_bits_lmul_orig_i,  // 输入 位域 lmul orig
  input  wire            io_rvvState_bits_vill_i,  // 输入 位域 vill
  input  wire            io_rvvState_bits_altfmt_i,  // 输入 位域
  input  wire [1:0]      io_rvvState_bits_mtwiden_i,  // 输入 位域
  input  wire            io_rvvIdle_i,  // 输入 rvvIdle
  input  wire [3:0]      io_rvvQueueCapacity_i,  // 输入 rvvQueueCapacity
  input  wire            io_lsuFfLoadActive_i,  // 输入 lsuFfLoadActive
  input  wire [1:0]      io_mstatusMs_i,  // 输入 mstatusMs
  output wire            io_vmeDiscard_o,  // 输出 vmeDiscard
  output wire            io_vmeMsDirty_o,  // 输出 vmeMsDirty
  output wire            io_vmeVsDirty_o,  // 输出 vmeVsDirty
  output wire            io_vmeFpDirty_o,  // 输出 vmeFpDirty

  // float
  input  wire            io_float_ready_i,  // 输入 浮点 就绪
  output wire            io_float_valid_o,  // 输出 浮点 有效
  output wire [2:0]      io_float_bits_opcode_o,  // 输出 浮点 位域 操作码
  output wire [4:0]      io_float_bits_funct5_o,  // 输出 浮点 位域 funct
  output wire [2:0]      io_float_bits_src_fmt_o,  // 输出 浮点 位域 源 fmt
  output wire [2:0]      io_float_bits_dst_fmt_o,  // 输出 浮点 位域 目的 fmt
  output wire [4:0]      io_float_bits_rs3_o,  // 输出 浮点 位域 rs
  output wire [4:0]      io_float_bits_rs2_o,  // 输出 浮点 位域 rs
  output wire [4:0]      io_float_bits_rs1_o,  // 输出 浮点 位域 rs
  output wire [2:0]      io_float_bits_rm_o,  // 输出 浮点 位域 rm
  output wire [31:0]     io_float_bits_inst_o,  // 输出 浮点 位域 指令
  output wire [31:0]     io_float_bits_pc_o,  // 输出 浮点 位域 程序计数
  output wire            io_float_bits_scalar_rd_o,  // 输出 浮点 位域 标量 读
  output wire            io_float_bits_scalar_rs1_o,  // 输出 浮点 位域 标量 rs
  output wire            io_float_bits_float_rs1_o,  // 输出 浮点 位域 浮点 rs
  output wire [4:0]      io_float_bits_rd_o,  // 输出 浮点 位域 读
  output wire            io_float_bits_uses_rs3_o,  // 输出 浮点 位域 uses rs
  output wire            io_float_bits_uses_rs2_o,  // 输出 浮点 位域 uses rs
  input  wire [2:0]      io_csrFrm_i,  // 输入 csrFrm
  output wire [4:0]      io_fbusPortAddr_o,  // 输出 fbusPortAddr
  input  wire [4:0]      io_retirement_buffer_nSpace_i,  // 输入 retirement_buffer_nSpace
  input  wire            io_retirement_buffer_empty_i,  // 输入 空
  input  wire            io_retirement_buffer_trap_pending_i,  // 输入 陷阱
  input  wire            io_single_step_i,  // 输入 step
  output wire            io_branch_0_o,  // 输出 branch_0
  output wire            io_branch_1_o,  // 输出 branch_1
  output wire            io_branch_2_o,  // 输出 branch_2
  output wire            io_branch_3_o,  // 输出 branch_3
  output wire            io_jump_0_o,  // 输出 jump
  output wire            io_jump_1_o,  // 输出 jump
  output wire            io_jump_2_o,  // 输出 jump
  output wire            io_jump_3_o  // 输出 jump
);

  // 1  发射总览。四路从左到右按程序顺序尝试，前一路握手成功才允许后一路发射。
  //    control 检查跳转与串行指令，registers 检查 RAW/WAW，vector 检查向量配置，
  //    capacity 检查执行队列，retire 检查 ROB 空位、陷阱和单步限制。
  wire [3:0] present, controlOK, registersOK, vectorOK, capacityOK, retireOK;
  wire running = ~io_halted_i & ~io_interlock_i;
  wire [3:0] eligible = present & controlOK & registersOK & vectorOK & capacityOK & retireOK;
  wire issue0 = running & eligible[0];
  wire issue1 = running & eligible[1] & accepted0;
  wire issue2 = running & eligible[2] & accepted1;
  wire issue3 = running & eligible[3] & accepted2;

  // 2  仅两项跨拍状态。配置更新和 CSR 发射各产生一拍保护。
  reg csrInFlight;
  reg vtypeMtwidenInFlight;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) csrInFlight <= 1'b0;
    else csrInFlight <= io_csr_valid_0;
  end

  wire [3:0] configAccepted;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) vtypeMtwidenInFlight <= 1'b0;
    else vtypeMtwidenInFlight <= |configAccepted;
  end

  assign present[0] = io_inst_0_valid_i;
  assign configAccepted[0] = io_rvv_0_ready_i & io_rvv_0_valid_0 & lane_changesConfig_0[0];
  assign present[1] = io_inst_1_valid_i;
  assign configAccepted[1] = io_rvv_1_ready_i & io_rvv_1_valid_0 & lane_changesConfig_0[1];
  assign present[2] = io_inst_2_valid_i;
  assign configAccepted[2] = io_rvv_2_ready_i & io_rvv_2_valid_0 & lane_changesConfig_0[2];
  assign present[3] = io_inst_3_valid_i;
  assign configAccepted[3] = io_rvv_3_ready_i & io_rvv_3_valid_0 & lane_changesConfig_0[3];

  // 3  四路共享同一份组合译码。regCode 拼接 funct7、funct3 和 opcode。
  //    编码常量和向量合法性谓词沿用基准 RTL，避免手抄保留编码时引入差异。
  wire  inst_ready [0:3];
  assign inst_ready[0] = io_inst_0_ready_o;
  wire  inst_valid [0:3];
  assign inst_valid[0] = io_inst_0_valid_i;
  wire [31:0] inst_bits_addr [0:3];
  assign inst_bits_addr[0] = io_inst_0_bits_addr_i;
  wire [31:0] inst_bits_inst [0:3];
  assign inst_bits_inst[0] = io_inst_0_bits_inst_i;
  wire  inst_bits_brchFwd [0:3];
  assign inst_bits_brchFwd[0] = io_inst_0_bits_brchFwd_i;
  assign inst_ready[1] = io_inst_1_ready_o;
  assign inst_valid[1] = io_inst_1_valid_i;
  assign inst_bits_addr[1] = io_inst_1_bits_addr_i;
  assign inst_bits_inst[1] = io_inst_1_bits_inst_i;
  assign inst_bits_brchFwd[1] = io_inst_1_bits_brchFwd_i;
  assign inst_ready[2] = io_inst_2_ready_o;
  assign inst_valid[2] = io_inst_2_valid_i;
  assign inst_bits_addr[2] = io_inst_2_bits_addr_i;
  assign inst_bits_inst[2] = io_inst_2_bits_inst_i;
  assign inst_bits_brchFwd[2] = io_inst_2_bits_brchFwd_i;
  assign inst_ready[3] = io_inst_3_ready_o;
  assign inst_valid[3] = io_inst_3_valid_i;
  assign inst_bits_addr[3] = io_inst_3_bits_addr_i;
  assign inst_bits_inst[3] = io_inst_3_bits_inst_i;
  assign inst_bits_brchFwd[3] = io_inst_3_bits_brchFwd_i;
  wire [19:0] decodedInsts_d_imm12_1 [0:3];
  wire [16:0] regCode [0:3];
  wire is_rori [0:3];
  wire [21:0] GEN_0 [0:3];
  wire is_zexth [0:3];
  wire is_rev8 [0:3];
  wire is_orcb [0:3];
  wire is_ror [0:3];
  wire is_rol [0:3];
  wire is_sexth [0:3];
  wire is_sextb [0:3];
  wire is_minu [0:3];
  wire is_min [0:3];
  wire is_maxu [0:3];
  wire is_max [0:3];
  wire is_cpop [0:3];
  wire is_ctz [0:3];
  wire is_clz [0:3];
  wire is_xnor [0:3];
  wire is_orn [0:3];
  wire is_andn [0:3];
  wire is_mulhu [0:3];
  wire is_mulhsu [0:3];
  wire is_mulh [0:3];
  wire is_mul [0:3];
  wire is_sra [0:3];
  wire is_srl [0:3];
  wire is_sll [0:3];
  wire is_and [0:3];
  wire is_or [0:3];
  wire is_xor [0:3];
  wire is_sltu [0:3];
  wire is_slt [0:3];
  wire is_sub [0:3];
  wire is_add [0:3];
  wire is_srai [0:3];
  wire is_srli [0:3];
  wire is_slli [0:3];
  wire [9:0] immCode [0:3];
  wire is_andi [0:3];
  wire is_ori [0:3];
  wire is_xori [0:3];
  wire is_sltiu [0:3];
  wire is_slti [0:3];
  wire is_addi [0:3];
  wire is_sw [0:3];
  wire is_sh [0:3];
  wire is_sb [0:3];
  wire is_lhu [0:3];
  wire is_lbu [0:3];
  wire is_lw [0:3];
  wire is_lh [0:3];
  wire is_lb [0:3];
  wire is_bgeu [0:3];
  wire is_bltu [0:3];
  wire is_bge [0:3];
  wire is_blt [0:3];
  wire is_bne [0:3];
  wire is_beq [0:3];
  wire is_jalr [0:3];
  wire is_jal [0:3];
  wire is_auipc [0:3];
  wire is_lui [0:3];
  wire dec_d_rvv_isLoad [0:3];
  wire dec_d_rvv_isStore [0:3];
  wire [5:0] maskAndRd [0:3];
  wire decodedInsts_d_rvv_unitStrideLegal_23 [0:3];
  wire [5:0] maskAndRs1 [0:3];
  wire dec_d_rvv_staticAluOk_vvxMaskOk [0:3];
  wire dec_d_rvv_staticAluOk_vvvMaskOk [0:3];
  wire dec_d_rvv_staticAluOk_vvSrcMaskOk [0:3];
  wire decodedInsts_d_rvv_staticAluOk_opmvvValid_47 [0:3];
  wire decodedInsts_d_rvv_staticAluOk_opmvvValid_76 [0:3];
  wire dec_d_rvv_staticAluOk_widenNoEqVv [0:3];
  wire dec_d_rvv_staticAluOk_widenNoEqVx [0:3];
  wire reservedFields [0:3];
  wire dec_d_rvv_staticAluOk_opiMaskOk [0:3];
  wire dec_d_rvv_staticAluOk_opiSrcMask [0:3];
  wire decodedInsts_d_rvv_staticAluOk_opmvvValid_78 [0:3];
  wire decodedInsts_d_rvv_staticAluOk_opfvfValid_27 [0:3];
  wire decodedInsts_d_rvv_staticAluOk_opfvvValid_49 [0:3];
  wire decodedInsts_d_rvv_staticAluOk_opfvfValid_32 [0:3];
  wire dec_d_rvv_staticAluOk_opiValid [0:3];
  wire [3:0] vectorMode [0:3];
  wire decodedInsts_d_rvv_staticAluOk_opfvfValid_24 [0:3];
  wire decodedInsts_d_rvv_staticAluOk_opfvfValid_50 [0:3];
  wire [7:0] vectorPatterns [0:3];
  wire decodedInsts_d_rvv_new_opcode_12 [0:3];
  wire decodedInsts_d_rvv_new_opcode_14 [0:3];
  wire lane_vectorValid [0:3];
  wire [1:0] vector_bits_opcode [0:3];
  wire io_rs2Read_valid_1 [0:3];
  wire io_rs2Read_valid_32 [0:3];
  wire lane_vectorOp [0:3];
  wire [31:0] rdIndex [0:3];
  wire [31:0] lane_rdScoreboard_rdOneHot_1 [0:3];
  wire rdMark_valid_5 [0:3];
  wire io_vmeVsDirty_56 [0:3];
  wire io_vmeVsDirty_44 [0:3];
  wire io_rs2Read_valid_6 [0:3];
  wire io_rs2Read_valid_24 [0:3];
  wire io_rs2Read_valid_42 [0:3];
  wire [31:0] rs1Index [0:3];
  wire [31:0] rs2Index [0:3];
  wire io_rs2Set_valid_6 [0:3];
  wire io_rs2Set_valid_21 [0:3];
  wire [4:0] lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2 [0:3];
  wire [4:0] rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55 [0:3];
  wire alu_213 [0:3];
  wire alu_215 [0:3];
  wire alu_216 [0:3];
  wire alu_217 [0:3];
  wire alu_218 [0:3];
  wire alu_219 [0:3];
  wire alu_220 [0:3];
  wire alu_221 [0:3];
  wire alu_222 [0:3];
  wire [31:0] bru_target_2 [0:3];
  wire lane_lsu_isVme [0:3];
  wire lane_lsu_isRvvLoad [0:3];
  wire lane_lsu_isRvvStore [0:3];
  wire lsu_15 [0:3];
  wire lsu_160 [0:3];
  wire lsu_17 [0:3];
  wire lsu_161 [0:3];
  wire lsu_19 [0:3];
  wire lsu_162 [0:3];
  wire lsu_163 [0:3];
  wire lsu_164 [0:3];
  wire lsu_165 [0:3];
  wire lsu_166 [0:3];
  wire lsu_167 [0:3];
  wire lane_lsu_isVmeLoad [0:3];
  wire lane_lsu_isVmeStore [0:3];
  wire lane_changesConfig_0 [0:3];
  wire retire_3 [0:3];
  genvar p;
  generate
    for (p=0; p<4; p=p+1) begin : decode_lane
      assign decodedInsts_d_imm12_1[p] = {20{inst_bits_inst[p][31]}};
      assign regCode[p] = {inst_bits_inst[p][31:25], inst_bits_inst[p][14:12], inst_bits_inst[p][6:0]};
      assign is_rori[p] = regCode[p] == 17'hc293;
      assign GEN_0[p] = {inst_bits_inst[p][31:20], inst_bits_inst[p][14:12], inst_bits_inst[p][6:0]};
      assign is_zexth[p] = GEN_0[p] == 22'h20233;
      assign is_rev8[p] = GEN_0[p] == 22'h1a6293;
      assign is_orcb[p] = GEN_0[p] == 22'ha1e93;
      assign is_ror[p] = regCode[p] == 17'hc2b3;
      assign is_rol[p] = regCode[p] == 17'hc0b3;
      assign is_sexth[p] = GEN_0[p] == 22'h181493;
      assign is_sextb[p] = GEN_0[p] == 22'h181093;
      assign is_minu[p] = regCode[p] == 17'h16b3;
      assign is_min[p] = regCode[p] == 17'h1633;
      assign is_maxu[p] = regCode[p] == 17'h17b3;
      assign is_max[p] = regCode[p] == 17'h1733;
      assign is_cpop[p] = GEN_0[p] == 22'h180893;
      assign is_ctz[p] = GEN_0[p] == 22'h180493;
      assign is_clz[p] = GEN_0[p] == 22'h180093;
      assign is_xnor[p] = regCode[p] == 17'h8233;
      assign is_orn[p] = regCode[p] == 17'h8333;
      assign is_andn[p] = regCode[p] == 17'h83b3;
      assign is_mulhu[p] = regCode[p] == 17'h5b3;
      assign is_mulhsu[p] = regCode[p] == 17'h533;
      assign is_mulh[p] = regCode[p] == 17'h4b3;
      assign is_mul[p] = regCode[p] == 17'h433;
      assign is_sra[p] = regCode[p] == 17'h82b3;
      assign is_srl[p] = regCode[p] == 17'h2b3;
      assign is_sll[p] = regCode[p] == 17'hb3;
      assign is_and[p] = regCode[p] == 17'h3b3;
      assign is_or[p] = regCode[p] == 17'h333;
      assign is_xor[p] = regCode[p] == 17'h233;
      assign is_sltu[p] = regCode[p] == 17'h1b3;
      assign is_slt[p] = regCode[p] == 17'h133;
      assign is_sub[p] = regCode[p] == 17'h8033;
      assign is_add[p] = regCode[p] == 17'h33;
      assign is_srai[p] = regCode[p] == 17'h8293;
      assign is_srli[p] = regCode[p] == 17'h293;
      assign is_slli[p] = regCode[p] == 17'h93;
      assign immCode[p] = {inst_bits_inst[p][14:12], inst_bits_inst[p][6:0]};
      assign is_andi[p] = immCode[p] == 10'h393;
      assign is_ori[p] = immCode[p] == 10'h313;
      assign is_xori[p] = immCode[p] == 10'h213;
      assign is_sltiu[p] = immCode[p] == 10'h193;
      assign is_slti[p] = immCode[p] == 10'h113;
      assign is_addi[p] = immCode[p] == 10'h13;
      assign is_sw[p] = immCode[p] == 10'h123;
      assign is_sh[p] = immCode[p] == 10'ha3;
      assign is_sb[p] = immCode[p] == 10'h23;
      assign is_lhu[p] = immCode[p] == 10'h283;
      assign is_lbu[p] = immCode[p] == 10'h203;
      assign is_lw[p] = immCode[p] == 10'h103;
      assign is_lh[p] = immCode[p] == 10'h83;
      assign is_lb[p] = immCode[p] == 10'h3;
      assign is_bgeu[p] = immCode[p] == 10'h3e3;
      assign is_bltu[p] = immCode[p] == 10'h363;
      assign is_bge[p] = immCode[p] == 10'h2e3;
      assign is_blt[p] = immCode[p] == 10'h263;
      assign is_bne[p] = immCode[p] == 10'he3;
      assign is_beq[p] = immCode[p] == 10'h63;
      assign is_jalr[p] = immCode[p] == 10'h67;
      assign is_jal[p] = inst_bits_inst[p][6:0] == 7'h6f;
      assign is_auipc[p] = inst_bits_inst[p][6:0] == 7'h17;
      assign is_lui[p] = inst_bits_inst[p][6:0] == 7'h37;
      assign dec_d_rvv_isLoad[p] = inst_bits_inst[p][6:0] == 7'h7;
      assign dec_d_rvv_isStore[p] = inst_bits_inst[p][6:0] == 7'h27;
      assign maskAndRd[p] = {inst_bits_inst[p][25], inst_bits_inst[p][11:7]};
      assign decodedInsts_d_rvv_unitStrideLegal_23[p] = inst_bits_inst[p][31:29] == 3'h0;
      assign maskAndRs1[p] = {inst_bits_inst[p][25], inst_bits_inst[p][19:15]};
      assign dec_d_rvv_staticAluOk_vvxMaskOk[p] = (|maskAndRd[p]) & (|(inst_bits_inst[p][25:20]));
      assign dec_d_rvv_staticAluOk_vvvMaskOk[p] = dec_d_rvv_staticAluOk_vvxMaskOk[p] & (|maskAndRs1[p]);
      assign dec_d_rvv_staticAluOk_vvSrcMaskOk[p] = (|(inst_bits_inst[p][25:20])) & (|maskAndRs1[p]);
      assign decodedInsts_d_rvv_staticAluOk_opmvvValid_47[p] = inst_bits_inst[p][11:7] !=
          inst_bits_inst[p][24:20];
      assign decodedInsts_d_rvv_staticAluOk_opmvvValid_76[p] = inst_bits_inst[p][11:7] !=
          inst_bits_inst[p][19:15];
      assign dec_d_rvv_staticAluOk_widenNoEqVv[p] = decodedInsts_d_rvv_staticAluOk_opmvvValid_47[p] &
          decodedInsts_d_rvv_staticAluOk_opmvvValid_76[p] & dec_d_rvv_staticAluOk_vvvMaskOk[p];
      assign dec_d_rvv_staticAluOk_widenNoEqVx[p] = decodedInsts_d_rvv_staticAluOk_opmvvValid_47[p] &
          dec_d_rvv_staticAluOk_vvxMaskOk[p];
      assign reservedFields[p] = (|(inst_bits_inst[p][14:12])) | (|maskAndRs1[p]);
      assign dec_d_rvv_staticAluOk_opiMaskOk[p] = reservedFields[p] &
          dec_d_rvv_staticAluOk_vvxMaskOk[p];
      assign dec_d_rvv_staticAluOk_opiSrcMask[p] = reservedFields[p] & (|(inst_bits_inst[p][25:20]));
      assign decodedInsts_d_rvv_staticAluOk_opmvvValid_78[p] = inst_bits_inst[p][19:15] !=
          inst_bits_inst[p][24:20];
      assign decodedInsts_d_rvv_staticAluOk_opfvfValid_27[p] = inst_bits_inst[p][31:26] == 6'h10;
      assign decodedInsts_d_rvv_staticAluOk_opfvvValid_49[p] = inst_bits_inst[p][31:26] == 6'h12;
      assign decodedInsts_d_rvv_staticAluOk_opfvfValid_32[p] = inst_bits_inst[p][31:26] == 6'h17;
      assign dec_d_rvv_staticAluOk_opiValid[p] = (inst_bits_inst[p][31:26] == 6'h0 |
          inst_bits_inst[p][31:26] == 6'h9 | inst_bits_inst[p][31:27] == 5'h5 | inst_bits_inst[p][31:27]
          == 5'h10 | inst_bits_inst[p][31:26] == 6'h25 | inst_bits_inst[p][31:28] == 4'ha) &
          dec_d_rvv_staticAluOk_opiMaskOk[p] | ~(inst_bits_inst[p][12]) & (inst_bits_inst[p][31:26] ==
          6'h2 | inst_bits_inst[p][31:28] == 4'h1 | inst_bits_inst[p][31:27] == 5'h11 |
          inst_bits_inst[p][31:26] == 6'h27) & dec_d_rvv_staticAluOk_opiMaskOk[p] |
          (|(inst_bits_inst[p][14:12])) & (inst_bits_inst[p][31:26] == 6'h3 | inst_bits_inst[p][31:26]
          == 6'hf | inst_bits_inst[p][31:28] == 4'hb) & dec_d_rvv_staticAluOk_vvxMaskOk[p] |
          ~(|(inst_bits_inst[p][14:12])) & inst_bits_inst[p][31:28] == 4'hb &
          decodedInsts_d_rvv_staticAluOk_opmvvValid_78[p] & dec_d_rvv_staticAluOk_vvvMaskOk[p] |
          (inst_bits_inst[p][31:26] == 6'hc | inst_bits_inst[p][31:26] == 6'he) &
          ((|(inst_bits_inst[p][14:12])) ? dec_d_rvv_staticAluOk_widenNoEqVx[p] :
          dec_d_rvv_staticAluOk_widenNoEqVv[p]) | (decodedInsts_d_rvv_staticAluOk_opfvfValid_27[p] |
          ~(inst_bits_inst[p][12]) & decodedInsts_d_rvv_staticAluOk_opfvvValid_49[p]) &
          ~(inst_bits_inst[p][25]) & (|(inst_bits_inst[p][11:7])) & dec_d_rvv_staticAluOk_opiSrcMask[p]
          | (inst_bits_inst[p][31:26] == 6'h11 | inst_bits_inst[p][31:27] == 5'hc |
          inst_bits_inst[p][31:27] == 5'he) & dec_d_rvv_staticAluOk_opiSrcMask[p] |
          (~(inst_bits_inst[p][12]) & (inst_bits_inst[p][31:26] == 6'h13 | inst_bits_inst[p][31:27] ==
          5'hd) | (|(inst_bits_inst[p][14:12])) & inst_bits_inst[p][31:27] == 5'hf) &
          dec_d_rvv_staticAluOk_opiSrcMask[p] | decodedInsts_d_rvv_staticAluOk_opfvfValid_32[p] &
          (~(inst_bits_inst[p][25]) & (|(inst_bits_inst[p][11:7])) & dec_d_rvv_staticAluOk_opiSrcMask[p]
          | inst_bits_inst[p][25] & ~(|(inst_bits_inst[p][24:20]))) | ~(|(inst_bits_inst[p][14:12])) &
          inst_bits_inst[p][31:27] == 5'h18 & decodedInsts_d_rvv_staticAluOk_opmvvValid_78[p] &
          dec_d_rvv_staticAluOk_vvSrcMaskOk[p] | inst_bits_inst[p][12] & inst_bits_inst[p][31:26] ==
          6'h27 & inst_bits_inst[p][25] & (~(|(inst_bits_inst[p][19:15])) | inst_bits_inst[p][19:15] ==
          5'h1 | inst_bits_inst[p][19:15] == 5'h3 | inst_bits_inst[p][19:15] == 5'h7) &
          ((inst_bits_inst[p][11:7] | inst_bits_inst[p][24:20]) & inst_bits_inst[p][19:15]) == 5'h0;
      assign vectorMode[p] = {inst_bits_inst[p][31:29], inst_bits_inst[p][26]};
      assign decodedInsts_d_rvv_staticAluOk_opfvfValid_24[p] = inst_bits_inst[p][31:26] == 6'he;
      assign decodedInsts_d_rvv_staticAluOk_opfvfValid_50[p] = inst_bits_inst[p][31:26] == 6'h3b;
      // RVV 各功能组的匹配向量。每一位对应一组允许的编码。
      assign vectorPatterns[p] = {{~(inst_bits_inst[p][31]) | (&(inst_bits_inst[p][31:30])) |
          inst_bits_inst[p][31:25] == 7'h40 | inst_bits_inst[p][31:25] == 7'h42 &
          ~(|(inst_bits_inst[p][11:7])) | inst_bits_inst[p][31:25] == 7'h44 & (inst_bits_inst[p][24:21]
          == 4'h0 | inst_bits_inst[p][24:20] == 5'h2) | inst_bits_inst[p][31:29] == 3'h4 &
          inst_bits_inst[p][27:25] == 3'h4 & inst_bits_inst[p][22:20] == 3'h4 & inst_bits_inst[p][19:17]
          == 3'h0 & ~(|(inst_bits_inst[p][11:7]))}, {(inst_bits_inst[p][31:28] == 4'h2 |
          inst_bits_inst[p][31:26] == 6'hf | inst_bits_inst[p][31:29] == 3'h4 | vectorMode[p] == 4'hb |
          inst_bits_inst[p][31:28] == 4'hd) & dec_d_rvv_staticAluOk_vvxMaskOk[p] |
          decodedInsts_d_rvv_staticAluOk_opfvfValid_24[p] & dec_d_rvv_staticAluOk_widenNoEqVx[p] |
          decodedInsts_d_rvv_staticAluOk_opfvfValid_27[p] & inst_bits_inst[p][25] &
          (~(|(inst_bits_inst[p][24:20])) | inst_bits_inst[p][24:20] == 5'h1c &
          ~(|(inst_bits_inst[p][19:15])) & ~(|(inst_bits_inst[p][11:7])) | inst_bits_inst[p][24:20] ==
          5'h1e & ~(|(inst_bits_inst[p][19:15])) & ~(inst_bits_inst[p][7]) |
          (&(inst_bits_inst[p][24:20]))) | decodedInsts_d_rvv_staticAluOk_opfvfValid_32[p] &
          inst_bits_inst[p][25] & ~(|(inst_bits_inst[p][11:7])) | (inst_bits_inst[p][31:28] == 4'hc |
          inst_bits_inst[p][31:26] == 6'h38 | inst_bits_inst[p][31:27] == 5'h1d |
          (&(inst_bits_inst[p][31:28]))) & dec_d_rvv_staticAluOk_widenNoEqVx[p]}, {(~(|vectorMode[p]) |
          inst_bits_inst[p][31:27] == 5'h4 | inst_bits_inst[p][31:26] == 6'ha | inst_bits_inst[p][31:26]
          == 6'hf | inst_bits_inst[p][31:27] == 5'h10 | inst_bits_inst[p][31:26] == 6'h24 |
          inst_bits_inst[p][31:26] == 6'h27 | inst_bits_inst[p][31:29] == 3'h5) &
          dec_d_rvv_staticAluOk_vvxMaskOk[p] | decodedInsts_d_rvv_staticAluOk_opfvfValid_24[p] &
          dec_d_rvv_staticAluOk_widenNoEqVx[p] | decodedInsts_d_rvv_staticAluOk_opfvfValid_27[p] &
          inst_bits_inst[p][25] & ~(|(inst_bits_inst[p][24:20])) |
          decodedInsts_d_rvv_staticAluOk_opfvfValid_32[p] & (~(inst_bits_inst[p][25]) &
          (|(inst_bits_inst[p][11:7])) & (|(inst_bits_inst[p][25:20])) | inst_bits_inst[p][25] &
          ~(|(inst_bits_inst[p][24:20]))) | (inst_bits_inst[p][31:27] == 5'hc | inst_bits_inst[p][31:26]
          == 6'h1b | inst_bits_inst[p][31:27] == 5'he | inst_bits_inst[p][31:26] == 6'h1f) &
          (|(inst_bits_inst[p][25:20])) | decodedInsts_d_rvv_staticAluOk_opfvfValid_50[p] &
          dec_d_rvv_staticAluOk_widenNoEqVx[p]}, {dec_d_rvv_staticAluOk_opiValid[p]},
          {dec_d_rvv_staticAluOk_opiValid[p]}, {inst_bits_inst[p][31:29] == 3'h0 &
          dec_d_rvv_staticAluOk_vvSrcMaskOk[p] | (inst_bits_inst[p][31:28] == 4'h2 |
          inst_bits_inst[p][31:29] == 3'h4 | vectorMode[p] == 4'hb) & dec_d_rvv_staticAluOk_vvvMaskOk[p]
          | decodedInsts_d_rvv_staticAluOk_opfvfValid_27[p] & (inst_bits_inst[p][25] &
          ~(|(inst_bits_inst[p][19:15])) | inst_bits_inst[p][19:16] == 4'h8) |
          decodedInsts_d_rvv_staticAluOk_opfvvValid_49[p] & inst_bits_inst[p][19:17] == 3'h1 &
          dec_d_rvv_staticAluOk_widenNoEqVx[p] | inst_bits_inst[p][31:26] == 6'h14 & (|maskAndRd[p]) &
          ((inst_bits_inst[p][19:15] == 5'h1 | inst_bits_inst[p][19:16] == 4'h1 |
          inst_bits_inst[p][19:15] == 5'h10) & decodedInsts_d_rvv_staticAluOk_opmvvValid_47[p] |
          inst_bits_inst[p][19:15] == 5'h11 & ~(|(inst_bits_inst[p][24:20]))) |
          decodedInsts_d_rvv_staticAluOk_opfvfValid_32[p] & inst_bits_inst[p][25] &
          decodedInsts_d_rvv_staticAluOk_opmvvValid_47[p] &
          decodedInsts_d_rvv_staticAluOk_opmvvValid_76[p] &
          decodedInsts_d_rvv_staticAluOk_opmvvValid_78[p] | inst_bits_inst[p][31:29] == 3'h3 &
          inst_bits_inst[p][25] | (inst_bits_inst[p][31:28] == 4'hc | inst_bits_inst[p][31:26] == 6'h38
          | inst_bits_inst[p][31:27] == 5'h1d | inst_bits_inst[p][31:27] == 5'h1e |
          (&(inst_bits_inst[p][31:26]))) & dec_d_rvv_staticAluOk_widenNoEqVv[p] |
          inst_bits_inst[p][31:28] == 4'hd & decodedInsts_d_rvv_staticAluOk_opmvvValid_76[p] &
          decodedInsts_d_rvv_staticAluOk_opmvvValid_78[p] & dec_d_rvv_staticAluOk_vvvMaskOk[p]},
          {(~(|vectorMode[p]) | inst_bits_inst[p][31:27] == 5'h4 | inst_bits_inst[p][31:26] == 6'ha |
          inst_bits_inst[p][31:26] == 6'h20 | inst_bits_inst[p][31:26] == 6'h24 |
          inst_bits_inst[p][31:29] == 3'h5) & dec_d_rvv_staticAluOk_vvvMaskOk[p] | (vectorMode[p] ==
          4'h1 | inst_bits_inst[p][31:27] == 5'hc | inst_bits_inst[p][31:26] == 6'h1b |
          inst_bits_inst[p][31:26] == 6'h1c) & dec_d_rvv_staticAluOk_vvSrcMaskOk[p] |
          decodedInsts_d_rvv_staticAluOk_opfvfValid_27[p] & inst_bits_inst[p][25] &
          ~(|(inst_bits_inst[p][19:15])) | inst_bits_inst[p][31:26] == 6'h13 &
          (~(|(inst_bits_inst[p][19:15])) | inst_bits_inst[p][19:16] == 4'h2 | inst_bits_inst[p][19:15]
          == 5'h10) & dec_d_rvv_staticAluOk_vvxMaskOk[p] |
          decodedInsts_d_rvv_staticAluOk_opfvvValid_49[p] & ((inst_bits_inst[p][19:17] == 3'h0 |
          inst_bits_inst[p][19:16] == 4'h3 | inst_bits_inst[p][19:16] == 4'h8 | inst_bits_inst[p][19:16]
          == 4'hb | inst_bits_inst[p][19:15] == 5'h1d) & dec_d_rvv_staticAluOk_vvxMaskOk[p] |
          (inst_bits_inst[p][19:16] == 4'h5 | inst_bits_inst[p][19:15] == 5'hd) &
          dec_d_rvv_staticAluOk_widenNoEqVx[p]) | decodedInsts_d_rvv_staticAluOk_opfvfValid_50[p] &
          dec_d_rvv_staticAluOk_widenNoEqVv[p]}, {dec_d_rvv_staticAluOk_opiValid[p]}};
      assign decodedInsts_d_rvv_new_opcode_12[p] = inst_bits_inst[p][6:0] == 7'h57;
      assign decodedInsts_d_rvv_new_opcode_14[p] = inst_bits_inst[p][6:0] == 7'h77;
      assign lane_vectorValid[p] = decodedInsts_d_rvv_new_opcode_14[p] ? inst_bits_inst[p][6:0] == 7'h77
          & inst_bits_inst[p][31:26] == 6'h3c & inst_bits_inst[p][25] & inst_bits_inst[p][9:8] == 2'h0 &
          (~(|(inst_bits_inst[p][14:12])) & ~(inst_bits_inst[p][17]) & ~(inst_bits_inst[p][22]) |
          inst_bits_inst[p][14:12] == 3'h1 & ~(inst_bits_inst[p][15]) & ~(inst_bits_inst[p][20])) :
          decodedInsts_d_rvv_new_opcode_12[p] ? ~((inst_bits_inst[p][14:12] == 3'h1 |
          inst_bits_inst[p][14:12] == 3'h5) & (inst_bits_inst[p][31:29] == 3'h6 |
          inst_bits_inst[p][31:26] == 6'h38 | inst_bits_inst[p][31:26] == 6'h3c |
          inst_bits_inst[p][31:26] == 6'h3d | inst_bits_inst[p][31:26] == 6'h3e |
          (&(inst_bits_inst[p][31:26])))) & vectorPatterns[p][inst_bits_inst[p][14:12]] :
          (dec_d_rvv_isStore[p] | dec_d_rvv_isLoad[p]) & (~(inst_bits_inst[p][28]) &
          (~(|(inst_bits_inst[p][14:12])) | inst_bits_inst[p][14:12] == 3'h5 | inst_bits_inst[p][14:12]
          == 3'h6) & (inst_bits_inst[p][26] ? (|maskAndRd[p]) & (|(inst_bits_inst[p][25:20])) &
          (~(dec_d_rvv_isLoad[p] & (|(inst_bits_inst[p][31:29]))) | inst_bits_inst[p][11:7] !=
          inst_bits_inst[p][24:20]) : inst_bits_inst[p][27] ? (|maskAndRd[p]) : inst_bits_inst[p][24:20]
          == (5'h10) ? dec_d_rvv_isLoad[p] & (|maskAndRd[p]) : inst_bits_inst[p][24:20] == (5'hb) ?
          inst_bits_inst[p][25] & ~(|(inst_bits_inst[p][14:12])) &
          decodedInsts_d_rvv_unitStrideLegal_23[p] : inst_bits_inst[p][24:20] == (5'h8) ?
          inst_bits_inst[p][25] & (dec_d_rvv_isLoad[p] | dec_d_rvv_isStore[p] &
          ~(|(inst_bits_inst[p][14:12]))) & (decodedInsts_d_rvv_unitStrideLegal_23[p] |
          inst_bits_inst[p][31:29] == 3'h1 & ~(inst_bits_inst[p][7]) | inst_bits_inst[p][31:29] == 3'h3
          & inst_bits_inst[p][8:7] == 2'h0 | (&(inst_bits_inst[p][31:29])) & inst_bits_inst[p][9:7] ==
          3'h0) : ~(|(inst_bits_inst[p][24:20])) & (|maskAndRd[p])) | inst_bits_inst[p][28] &
          (&(inst_bits_inst[p][14:12])) & ~(|(inst_bits_inst[p][11:7])) & inst_bits_inst[p][25] &
          inst_bits_inst[p][27:26] == 2'h0 & (inst_bits_inst[p][31:30] == 2'h0 |
          inst_bits_inst[p][31:29] == 3'h2));
      assign vector_bits_opcode[p] = decodedInsts_d_rvv_new_opcode_14[p] |
          decodedInsts_d_rvv_new_opcode_12[p] ? 2'h2 : {1'h0, dec_d_rvv_isStore[p]};
      assign io_rs2Read_valid_1[p] = is_beq[p] | is_bne[p];
      assign io_rs2Read_valid_32[p] = is_sb[p] | is_sh[p];
      assign lane_vectorOp[p] = vector_bits_opcode[p] == 2'h2;
      assign rdIndex[p] = {27'h0, inst_bits_inst[p][11:7]};
      assign lane_rdScoreboard_rdOneHot_1[p] = 32'h1 << rdIndex[p];
      assign rdMark_valid_5[p] = is_lb[p] | is_lh[p];
      assign io_vmeVsDirty_56[p] = vector_bits_opcode[p] == 2'h0;
      assign io_vmeVsDirty_44[p] = vector_bits_opcode[p] == 2'h1;
      assign io_rs2Read_valid_6[p] = is_add[p] | is_sub[p];
      assign io_rs2Read_valid_24[p] = is_min[p] | is_minu[p];
      assign io_rs2Read_valid_42[p] = is_mul[p] | is_mulh[p];
      assign rs1Index[p] = {27'h0, inst_bits_inst[p][19:15]};
      assign rs2Index[p] = {27'h0, inst_bits_inst[p][24:20]};
      assign io_rs2Set_valid_6[p] = is_addi[p] | is_slti[p];
      assign io_rs2Set_valid_21[p] = is_clz[p] | is_ctz[p];
      assign lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[p] = inst_bits_inst[p][14:12] == (3'h6) ?
          5'h2 : {4'h0, inst_bits_inst[p][14:12] == 3'h5};
      assign rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[p] = inst_bits_inst[p][11:7] ^
          inst_bits_inst[p][24:20];
      assign alu_213[p] = is_auipc[p] | is_addi[p] | is_add[p];
      assign alu_215[p] = is_slti[p] | is_slt[p];
      assign alu_216[p] = is_sltiu[p] | is_sltu[p];
      assign alu_217[p] = is_xori[p] | is_xor[p];
      assign alu_218[p] = is_ori[p] | is_or[p];
      assign alu_219[p] = is_andi[p] | is_and[p];
      assign alu_220[p] = is_slli[p] | is_sll[p];
      assign alu_221[p] = is_srli[p] | is_srl[p];
      assign alu_222[p] = is_srai[p] | is_sra[p];
      assign bru_target_2[p] = inst_bits_addr[p] + {{12{inst_bits_inst[p][31]}}, inst_bits_inst[p][2] ?
          {inst_bits_inst[p][19:12], inst_bits_inst[p][20], inst_bits_inst[p][30:21]} :
          {{8{inst_bits_inst[p][31]}}, inst_bits_inst[p][7], inst_bits_inst[p][30:25],
          inst_bits_inst[p][11:8]}, 1'h0};
      assign lane_lsu_isVme[p] = (|{io_vmeVsDirty_44[p], io_vmeVsDirty_56[p]}) &
          inst_bits_inst[p][28:25] == 4'h9 & (&(inst_bits_inst[p][14:12])) &
          ~(|(inst_bits_inst[p][11:7]));
      assign lane_lsu_isRvvLoad[p] = lane_vectorValid[p] & io_vmeVsDirty_56[p] & ~lane_lsu_isVme[p];
      assign lane_lsu_isRvvStore[p] = lane_vectorValid[p] & io_vmeVsDirty_44[p] & ~lane_lsu_isVme[p];
      assign lsu_15[p] = inst_bits_inst[p][27:26] == 2'h0;
      assign lsu_160[p] = lane_lsu_isRvvLoad[p] & lsu_15[p];
      assign lsu_17[p] = inst_bits_inst[p][27:26] == 2'h1;
      assign lsu_161[p] = lane_lsu_isRvvLoad[p] & lsu_17[p];
      assign lsu_19[p] = inst_bits_inst[p][27:26] == 2'h2;
      assign lsu_162[p] = lane_lsu_isRvvLoad[p] & lsu_19[p];
      assign lsu_163[p] = lane_lsu_isRvvLoad[p] & (&(inst_bits_inst[p][27:26]));
      assign lsu_164[p] = lane_lsu_isRvvStore[p] & lsu_15[p];
      assign lsu_165[p] = lane_lsu_isRvvStore[p] & lsu_17[p];
      assign lsu_166[p] = lane_lsu_isRvvStore[p] & lsu_19[p];
      assign lsu_167[p] = lane_lsu_isRvvStore[p] & (&(inst_bits_inst[p][27:26]));
      assign lane_lsu_isVmeLoad[p] = lane_vectorValid[p] & io_vmeVsDirty_56[p] & (|{io_vmeVsDirty_44[p],
          io_vmeVsDirty_56[p]}) & inst_bits_inst[p][28:25] == 4'h9 & (&(inst_bits_inst[p][14:12])) &
          ~(|(inst_bits_inst[p][11:7]));
      assign lane_lsu_isVmeStore[p] = lane_vectorValid[p] & io_vmeVsDirty_44[p] &
          (|{io_vmeVsDirty_44[p], io_vmeVsDirty_56[p]}) & inst_bits_inst[p][28:25] == 4'h9 &
          (&(inst_bits_inst[p][14:12])) & ~(|(inst_bits_inst[p][11:7]));
      assign lane_changesConfig_0[p] = lane_vectorOp[p] & (&inst_bits_inst[p][14:12]) &
          ~((inst_bits_inst[p][31:25] == 7'h44) & ((inst_bits_inst[p][24:20] == 0) |
          (inst_bits_inst[p][24:20] == 1) | (inst_bits_inst[p][24:20] == 2)));
      assign retire_3[p] = (~((io_rs2Read_valid_1[p] | is_blt[p] | is_bge[p] | is_bltu[p] | is_bgeu[p])
          & inst_bits_inst[p][8]) | io_retirement_buffer_empty_i);
    end
  endgenerate

  // 4  按序握手。ready 与 valid 同时成立才算接收。
  wire sent_rvv_0 = io_rvv_0_ready_i & io_rvv_0_valid_0;
  wire sent_rvv_1 = io_rvv_1_ready_i & io_rvv_1_valid_0;
  wire sent_rvv_2 = io_rvv_2_ready_i & io_rvv_2_valid_0;
  wire sent_rvv_3 = io_rvv_3_ready_i & io_rvv_3_valid_0;
  wire sent_dvu_0 = io_dvu_0_ready_i & io_dvu_0_valid_0;
  wire sent_lsu_0 = io_lsu_0_ready_i & io_lsu_0_valid_0;
  wire sent_float = io_float_ready_i & io_float_valid_0;
  wire accepted0 = io_alu_0_valid_0 | io_bru_0_valid_0 | io_mlu_0_valid_0 | sent_dvu_0 | sent_lsu_0 |
      io_csr_valid_0 | issue0 & (dec_0_fence | dec_0_fencetso) | sent_rvv_0 | sent_float;
  wire sent_mlu_1 = io_mlu_1_ready_i & io_mlu_1_valid_0;
  wire sent_lsu_1 = io_lsu_1_ready_i & io_lsu_1_valid_0;
  wire accepted1 = io_alu_1_valid_0 | io_bru_1_valid_0 | sent_mlu_1 | sent_lsu_1 | sent_rvv_1;
  wire sent_mlu_2 = io_mlu_2_ready_i & io_mlu_2_valid_0;
  wire sent_lsu_2 = io_lsu_2_ready_i & io_lsu_2_valid_0;
  wire accepted2 = io_alu_2_valid_0 | io_bru_2_valid_0 | sent_mlu_2 | sent_lsu_2 | sent_rvv_2;
  wire sent_mlu_3 = io_mlu_3_ready_i & io_mlu_3_valid_0;
  wire sent_lsu_3 = io_lsu_3_ready_i & io_lsu_3_valid_0;
  wire accepted3 = io_alu_3_valid_0 | io_bru_3_valid_0 | sent_mlu_3 | sent_lsu_3 | sent_rvv_3;

  // 5  互锁条件。每一项为 1 表示允许通过。后续通道额外计入前面通道的占用。

  // 通道 0 可执行 CSR、除法、浮点和系统指令。
  wire memoryIdleOK0 = ~((_slot0Interlock_T_208 | dec_0_wfi | dec_0_mpause) & io_lsuActive_i);
  assign controlOK[0] = memoryIdleOK0;

  wire integerReadOK0 = integerBusy == 64'h0;
  wire integerWriteOK0 = (rdScoreboard_rdOneHot & io_scoreboard_comb_i[31:1]) == 31'h0;
  wire fpReadOK0 = (((dec_floatValid & dec_float_float_rs1 | lane_vectorValid[0] & lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == (3'h5) ? 32'h1 << rs1Index[0] : 32'h0) | (dec_floatValid &
      dec_float_uses_rs2 ? 32'h1 << rs2Index[0] : 32'h0) | (dec_floatValid &
      (|_decodedInsts_float_uses_rs3_T_4) ? 32'h1 << io_inst_0_bits_inst_i[31:27] : 32'h0)) &
      io_fscoreboard_i) == 32'h0;
  wire fpWriteOK0 = (floatRdScoreboard_0 & io_fscoreboard_i) == 32'h0;
  assign registersOK[0] = integerReadOK0 & integerWriteOK0 & fpReadOK0 & fpWriteOK0;

  wire configOK0 = (~lane_vectorValid[0] | {io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]} == 2'h0 |
      io_rvvState_valid_i & ((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) & ~(io_inst_0_bits_inst_i[28]) &
      ~(|(io_inst_0_bits_inst_i[27:26])) & io_inst_0_bits_inst_i[24:20] == 5'h8 | io_rvvState_valid_i));
  wire ffLoadOK0 = ~(lane_vectorValid[0] & io_lsuFfLoadActive_i);
  wire csrFfOK0 = ~((_io_rs2Set_0_valid_T_1 | dec_0_csrrc) & io_lsuFfLoadActive_i);
  wire vstartOK0 = ~(lane_vectorValid[0] & lane_vectorOp[0] & (io_inst_0_bits_inst_i[14:12] == 3'h2 &
      (io_inst_0_bits_inst_i[31:26] == 6'h31 | io_inst_0_bits_inst_i[31:26] == 6'h30 |
      io_inst_0_bits_inst_i[31:26] == 6'h17 | (io_inst_0_bits_inst_i[31:26] == (6'h14) ?
      io_inst_0_bits_inst_i[19:15] == 5'h10 | io_inst_0_bits_inst_i[19:15] == 5'h3 |
      io_inst_0_bits_inst_i[19:15] == 5'h2 | io_inst_0_bits_inst_i[19:15] == 5'h1 :
      io_inst_0_bits_inst_i[31:26] == (6'h10) ? io_inst_0_bits_inst_i[19:15] == 5'h11 |
      io_inst_0_bits_inst_i[19:15] == 5'h10 : io_inst_0_bits_inst_i[31:26] == 6'h7 |
      io_inst_0_bits_inst_i[31:26] == 6'h6 | io_inst_0_bits_inst_i[31:26] == 6'h5 |
      io_inst_0_bits_inst_i[31:26] == 6'h4 | io_inst_0_bits_inst_i[31:26] == 6'h3 |
      io_inst_0_bits_inst_i[31:26] == 6'h2 | io_inst_0_bits_inst_i[31:26] == 6'h1 |
      ~(|(io_inst_0_bits_inst_i[31:26])))) | io_inst_0_bits_inst_i[14:12] == 3'h1 &
      (io_inst_0_bits_inst_i[31:26] == 6'h7 | io_inst_0_bits_inst_i[31:26] == 6'h5 |
      io_inst_0_bits_inst_i[31:26] == 6'h3 | io_inst_0_bits_inst_i[31:26] == 6'h1) |
      ~(|(io_inst_0_bits_inst_i[14:12])) & (io_inst_0_bits_inst_i[31:26] == 6'h30 |
      io_inst_0_bits_inst_i[31:26] == 6'h31) | lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h3c &
      io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12])) | io_inst_0_bits_inst_i[14:12] == 3'h1))
      & (|{~io_rvvState_valid_i, io_rvvState_bits_vstart_i}));
  wire dynamicOK0 = rvvDynamicInterlock_0;
  wire matrixStateOK0 = ~(lane_vectorValid[0] & ((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) &
      io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_44[0] | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25]
      & (&(io_inst_0_bits_inst_i[24:20])) | lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h3c &
      io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12])) | io_inst_0_bits_inst_i[14:12] == 3'h1)
      | (|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_0_bits_inst_i[14:12])) & ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_56[0] |
      lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] &
      (~(|(io_inst_0_bits_inst_i[14:12])) | io_inst_0_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25]
      & io_inst_0_bits_inst_i[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst_i[19:15])) | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h17 & io_inst_0_bits_inst_i[25]
      & ~(|(io_inst_0_bits_inst_i[11:7])) | lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h10 &
      io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_0_bits_inst_i[19:15])) & ~(|(io_inst_0_bits_inst_i[11:7]))) & vmeMsOffInterlock_msOff);
  wire discardOK0 = ~(lane_vectorValid[0] & lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h10 &
      io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_0_bits_inst_i[19:15])) & ~(|(io_inst_0_bits_inst_i[11:7])) & (~io_rvvState_valid_i |
      io_rvvState_bits_vill_i | ~io_retirement_buffer_empty_i | ~io_rvvIdle_i | io_lsuActive_i));
  wire drainOK0 = (~lane_vectorValid[0] | ~io_rvvState_bits_vill_i | io_retirement_buffer_empty_i);
  assign vectorOK[0] = configOK0 & ffLoadOK0 & csrFfOK0 & vstartOK0 & dynamicOK0 & matrixStateOK0 &
      discardOK0 & drainOK0;

  wire lsuSpaceOK0 = {3'h0, isLsu_0} <= lsuCapacity;
  wire rvvSpaceOK0 = {3'h0, lane_vectorValid[0]} <= io_rvvQueueCapacity_i;
  assign capacityOK[0] = lsuSpaceOK0 & rvvSpaceOK0;

  wire robSpaceOK0 = (|io_retirement_buffer_nSpace_i);
  wire noTrapOK0 = ~io_retirement_buffer_trap_pending_i;
  wire csrOrderOK0 = (~(_io_rs2Set_0_valid_T_1 | dec_0_csrrc) | io_retirement_buffer_empty_i);
  wire stepOK0 = singleStepInterlock_0;
  wire pauseOK0 = (~dec_0_mpause | coreIdle);
  assign retireOK[0] = robSpaceOK0 & noTrapOK0 & csrOrderOK0 & retire_3[0] & stepOK0 & pauseOK0;


  // 通道 1 必须等待通道 0 成功接收。
  wire jumpOK1 = ~isJump_0;
  wire branchOK1 = ~isBranch_0;
  wire slotZeroOK1 = ~(_slot0Interlock_T_208 | dec_0_wfi | dec_0_mpause | _io_rs2Set_0_valid_T_1 |
      dec_0_csrrc | dec_floatValid | lane_vectorValid[0] & lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12]
      == 3'h5 | lane_vectorValid[0] & lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h1 &
      io_inst_0_bits_inst_i[31:26] == 6'h10 | lane_vectorValid[0] & lane_vectorOp[0] &
      io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[14:12] == 3'h6
      & io_inst_0_bits_inst_i[24:20] == 5'h1c & ~(|(io_inst_0_bits_inst_i[19:15])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) | (io_rs2Read_valid_1[0] | is_blt[0] | is_bge[0] | is_bltu[0] |
      is_bgeu[0]) & io_inst_0_bits_inst_i[8]);
  wire serialOK1 = ~(lane_vectorValid[1] & lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h5 |
      lane_vectorValid[1] & lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h1 &
      io_inst_1_bits_inst_i[31:26] == 6'h10 | lane_vectorValid[1] & lane_vectorOp[1] &
      io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25] & io_inst_1_bits_inst_i[14:12] == 3'h6
      & io_inst_1_bits_inst_i[24:20] == 5'h1c & ~(|(io_inst_1_bits_inst_i[19:15])) &
      ~(|(io_inst_1_bits_inst_i[11:7])) | (io_rs2Read_valid_1[1] | is_blt[1] | is_bge[1] | is_bltu[1] |
      is_bgeu[1]) & io_inst_1_bits_inst_i[8]);
  assign controlOK[1] = jumpOK1 & branchOK1 & slotZeroOK1 & serialOK1;

  wire integerReadOK1 = {(((is_jalr[1] | rdMark_valid_5[1] | is_lw[1] | is_lbu[1] | is_lhu[1] |
      io_rs2Read_valid_32[1] | is_sw[1] | lane_vectorValid[1] & (|{io_vmeVsDirty_44[1],
      io_vmeVsDirty_56[1]})) & (|(io_inst_1_bits_inst_i[19:15])) ? 32'h1 << rs1Index[1] : 32'h0) |
      ((rdMark_valid_5[1] | is_lw[1] | is_lbu[1] | is_lhu[1] | io_rs2Read_valid_32[1] | is_sw[1] |
      lane_vectorValid[1] & (|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]})) & (io_rs2Read_valid_1[1] |
      is_blt[1] | is_bge[1] | is_bltu[1] | is_bgeu[1] | io_rs2Read_valid_6[1] | is_slt[1] | is_sltu[1] |
      is_xor[1] | is_or[1] | is_and[1] | is_xnor[1] | is_orn[1] | is_andn[1] | is_sll[1] | is_srl[1] |
      is_sra[1] | io_rs2Read_valid_24[1] | is_max[1] | is_maxu[1] | is_rol[1] | is_ror[1] |
      io_rs2Read_valid_32[1] | is_sw[1] | io_rs2Read_valid_42[1] | is_mulhsu[1] | is_mulhu[1] |
      lane_vectorValid[1] & ((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) & io_inst_1_bits_inst_i[27:26]
      == 2'h2 | (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h40 | lane_vectorOp[1]
      & (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_1_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      io_inst_1_bits_inst_i[28:25] == 4'h9 & (&(io_inst_1_bits_inst_i[14:12])) &
      ~(|(io_inst_1_bits_inst_i[11:7])))) & (|(io_inst_1_bits_inst_i[24:20])) ? 32'h1 << rs2Index[1] :
      32'h0)) & (rdScoreboard_0 | io_scoreboard_regd_i), (((io_rs2Read_valid_1[1] | is_blt[1] | is_bge[1]
      | is_bltu[1] | is_bgeu[1] | io_rs2Read_valid_6[1] | is_slt[1] | is_sltu[1] | is_xor[1] | is_or[1]
      | is_and[1] | is_xnor[1] | is_orn[1] | is_andn[1] | is_sll[1] | is_srl[1] | is_sra[1] |
      io_rs2Set_valid_6[1] | is_sltiu[1] | is_xori[1] | is_ori[1] | is_andi[1] | is_slli[1] | is_srli[1]
      | is_srai[1] | is_rori[1] | io_rs2Set_valid_21[1] | is_cpop[1] | is_sextb[1] | is_sexth[1] |
      is_zexth[1] | is_orcb[1] | is_rev8[1] | io_rs2Read_valid_24[1] | is_max[1] | is_maxu[1] |
      is_rol[1] | is_ror[1] | io_rs2Read_valid_42[1] | is_mulhsu[1] | is_mulhu[1] | is_jalr[1] |
      lane_vectorValid[1] & ((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) | io_inst_1_bits_inst_i[14:12]
      == 3'h4 | io_inst_1_bits_inst_i[14:12] == 3'h6 | (&(io_inst_1_bits_inst_i[14:12])) &
      ~(&(io_inst_1_bits_inst_i[31:30])) & ~(lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:29] == 3'h4 & io_inst_1_bits_inst_i[27:25] == 3'h4 &
      io_inst_1_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_1_bits_inst_i[19:17])) &
      ~(|(io_inst_1_bits_inst_i[11:7]))) | lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_1_bits_inst_i[11:7])) | lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h44 &
      ~(|(io_inst_1_bits_inst_i[24:20])) | lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:25] == 7'h44 & io_inst_1_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h44 & io_inst_1_bits_inst_i[24:20]
      == 5'h2)) & (|(io_inst_1_bits_inst_i[19:15])) ? 32'h1 << rs1Index[1] : 32'h0) |
      ((io_rs2Read_valid_1[1] | is_blt[1] | is_bge[1] | is_bltu[1] | is_bgeu[1] | io_rs2Read_valid_6[1]
      | is_slt[1] | is_sltu[1] | is_xor[1] | is_or[1] | is_and[1] | is_xnor[1] | is_orn[1] | is_andn[1]
      | is_sll[1] | is_srl[1] | is_sra[1] | io_rs2Read_valid_24[1] | is_max[1] | is_maxu[1] | is_rol[1]
      | is_ror[1] | io_rs2Read_valid_32[1] | is_sw[1] | io_rs2Read_valid_42[1] | is_mulhsu[1] |
      is_mulhu[1] | lane_vectorValid[1] & ((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      io_inst_1_bits_inst_i[27:26] == 2'h2 | (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25]
      == 7'h40 | lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] ==
      7'h42 & ~(|(io_inst_1_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      io_inst_1_bits_inst_i[28:25] == 4'h9 & (&(io_inst_1_bits_inst_i[14:12])) &
      ~(|(io_inst_1_bits_inst_i[11:7])))) & (|(io_inst_1_bits_inst_i[24:20])) ? 32'h1 << rs2Index[1] :
      32'h0)) & comb_1} == 64'h0;
  wire integerWriteOK1 = (rdScoreboard_rdOneHot_1 & comb_1[31:1]) == 31'h0;
  wire fpReadOK1 = ((lane_vectorValid[1] & lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == (3'h5) ?
      32'h1 << rs1Index[1] : 32'h0) & fcomb_1) == 32'h0;
  wire fpWriteOK1 = (floatRdScoreboard_1 & fcomb_1) == 32'h0;
  assign registersOK[1] = integerReadOK1 & integerWriteOK1 & fpReadOK1 & fpWriteOK1;

  wire configOK1 = (~lane_vectorValid[1] | {io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]} == 2'h0 |
      ~lane_vectorValid[0] & io_rvvState_valid_i & ((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      ~(io_inst_1_bits_inst_i[28]) & ~(|(io_inst_1_bits_inst_i[27:26])) & io_inst_1_bits_inst_i[24:20] == 5'h8
      | ~configInvalid_1));
  wire ffLoadOK1 = ~(lane_vectorValid[1] & rvvConfigInterlock_ffPending_1);
  wire vstartOK1 = ~(lane_vectorValid[1] & lane_vectorOp[1] & (io_inst_1_bits_inst_i[14:12] == 3'h2 &
      (io_inst_1_bits_inst_i[31:26] == 6'h31 | io_inst_1_bits_inst_i[31:26] == 6'h30 |
      io_inst_1_bits_inst_i[31:26] == 6'h17 | (io_inst_1_bits_inst_i[31:26] == (6'h14) ?
      io_inst_1_bits_inst_i[19:15] == 5'h10 | io_inst_1_bits_inst_i[19:15] == 5'h3 |
      io_inst_1_bits_inst_i[19:15] == 5'h2 | io_inst_1_bits_inst_i[19:15] == 5'h1 :
      io_inst_1_bits_inst_i[31:26] == (6'h10) ? io_inst_1_bits_inst_i[19:15] == 5'h11 |
      io_inst_1_bits_inst_i[19:15] == 5'h10 : io_inst_1_bits_inst_i[31:26] == 6'h7 |
      io_inst_1_bits_inst_i[31:26] == 6'h6 | io_inst_1_bits_inst_i[31:26] == 6'h5 |
      io_inst_1_bits_inst_i[31:26] == 6'h4 | io_inst_1_bits_inst_i[31:26] == 6'h3 |
      io_inst_1_bits_inst_i[31:26] == 6'h2 | io_inst_1_bits_inst_i[31:26] == 6'h1 |
      io_inst_1_bits_inst_i[31:26] == 6'h0)) | io_inst_1_bits_inst_i[14:12] == 3'h1 &
      (io_inst_1_bits_inst_i[31:26] == 6'h7 | io_inst_1_bits_inst_i[31:26] == 6'h5 |
      io_inst_1_bits_inst_i[31:26] == 6'h3 | io_inst_1_bits_inst_i[31:26] == 6'h1) |
      ~(|(io_inst_1_bits_inst_i[14:12])) & (io_inst_1_bits_inst_i[31:26] == 6'h30 |
      io_inst_1_bits_inst_i[31:26] == 6'h31) | lane_vectorOp[1] & io_inst_1_bits_inst_i[31:26] == 6'h3c &
      io_inst_1_bits_inst_i[25] & (~(|(io_inst_1_bits_inst_i[14:12])) | io_inst_1_bits_inst_i[14:12] == 3'h1))
      & (|{configInvalid_1, io_rvvState_bits_vstart_i}));
  wire vectorTypeOK1 = ~(lane_vectorValid[1] & (lane_vectorOp[1] ? ~(lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12]))) & ~(lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h3 &
      io_inst_1_bits_inst_i[31:26] == 6'h27 & io_inst_1_bits_inst_i[25] & io_inst_1_bits_inst_i[19:18] ==
      2'h0) | lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h44 &
      io_inst_1_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:25] == 7'h44 & io_inst_1_bits_inst_i[24:20] == 5'h2 :
      ~((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) & ~(io_inst_1_bits_inst_i[28]) &
      ~(|(io_inst_1_bits_inst_i[27:26])) & io_inst_1_bits_inst_i[24:20] == 5'h8)) & (vtypeMtwidenInvalid_1 |
      io_rvvState_bits_vill_i));
  wire vectorShapeOK1 = ~(lane_vectorValid[1] & (((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      io_inst_1_bits_inst_i[28:25] == 4'h9 & (&(io_inst_1_bits_inst_i[14:12])) &
      ~(|(io_inst_1_bits_inst_i[11:7])) & io_vmeVsDirty_44[1] | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[14:12] == 3'h6 & io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25]
      & (&(io_inst_1_bits_inst_i[24:20])) | lane_vectorOp[1] & io_inst_1_bits_inst_i[31:26] == 6'h3c &
      io_inst_1_bits_inst_i[25] & (~(|(io_inst_1_bits_inst_i[14:12])) | io_inst_1_bits_inst_i[14:12] == 3'h1)
      | (|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) & io_inst_1_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_1_bits_inst_i[14:12])) & ~(|(io_inst_1_bits_inst_i[11:7])) & io_vmeVsDirty_56[1] |
      lane_vectorOp[1] & io_inst_1_bits_inst_i[31:26] == 6'h3c & io_inst_1_bits_inst_i[25] &
      (~(|(io_inst_1_bits_inst_i[14:12])) | io_inst_1_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[14:12] == 3'h6 & io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25]
      & io_inst_1_bits_inst_i[24:20] == 5'h1e & ~(|(io_inst_1_bits_inst_i[19:15])) | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[14:12] == 3'h6 & io_inst_1_bits_inst_i[31:26] == 6'h17 & io_inst_1_bits_inst_i[25]
      & ~(|(io_inst_1_bits_inst_i[11:7])) | lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:25] == 7'h44 & io_inst_1_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h44 & io_inst_1_bits_inst_i[24:20]
      == 5'h2) & (vtypeMtwidenInvalid_1 | ~(|io_rvvState_bits_mtwiden_i)) | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[31:26] == 6'h3c & io_inst_1_bits_inst_i[25] & (~(|(io_inst_1_bits_inst_i[14:12]))
      | io_inst_1_bits_inst_i[14:12] == 3'h1) & io_inst_1_bits_inst_i[14:12] == 3'h1 & csrInFlight |
      ~(~(lane_vectorOp[1] & io_inst_1_bits_inst_i[31:26] == 6'h3c & io_inst_1_bits_inst_i[25] &
      (~(|(io_inst_1_bits_inst_i[14:12])) | io_inst_1_bits_inst_i[14:12] == 3'h1)) |
      io_inst_1_bits_inst_i[9:8] == 2'h0 & ((|(io_inst_1_bits_inst_i[14:12])) ?
      _rvvDynamicInterlock_isVtxmmLegal_fpAllowed_T_6 & (_rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_36 &
      _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_37 & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_39 &
      ~io_rvvState_bits_altfmt_i & io_inst_1_bits_inst_i[16:15] == 2'h0 & io_inst_1_bits_inst_i[21:20] == 2'h0
      | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51 & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52 &
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54 & io_rvvState_bits_altfmt_i &
      ~(io_inst_1_bits_inst_i[17]) & ~(io_inst_1_bits_inst_i[15]) & ~(io_inst_1_bits_inst_i[22]) &
      ~(io_inst_1_bits_inst_i[20])) : _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_30 &
      _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_31 & (&io_rvvState_bits_mtwiden_i) &
      io_inst_1_bits_inst_i[17:16] == 2'h0 & io_inst_1_bits_inst_i[22:21] == 2'h0 |
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51 & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52 &
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54 & ~(io_inst_1_bits_inst_i[17]) &
      ~(io_inst_1_bits_inst_i[15]) & ~(io_inst_1_bits_inst_i[22]) & ~(io_inst_1_bits_inst_i[20])))));
  wire matrixShapeOK1 = ~(lane_vectorValid[1] & (|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      ~configInvalid_1 & ~((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) & ~(io_inst_1_bits_inst_i[28]) &
      ~(|(io_inst_1_bits_inst_i[27:26])) & io_inst_1_bits_inst_i[24:20] == 5'h8 | ((|{io_vmeVsDirty_44[1],
      io_vmeVsDirty_56[1]}) & io_inst_1_bits_inst_i[28:25] == 4'h9 & (&(io_inst_1_bits_inst_i[14:12])) &
      ~(|(io_inst_1_bits_inst_i[11:7])) ? ~io_rvvState_bits_vill_i & (|io_rvvState_bits_mtwiden_i) :
      ((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) & ~(io_inst_1_bits_inst_i[28]) &
      ~(|(io_inst_1_bits_inst_i[27:26])) & io_inst_1_bits_inst_i[24:20] == 5'hb |
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8) > -5'sh3 &
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8) < 5'sh4 &
      rvvDynamicInterlock_isLsuLegal_totalRegs_1 < 9'h9 & {5'h0, io_inst_1_bits_inst_i[11:7]} + {1'h0,
      rvvDynamicInterlock_isLsuLegal_totalRegs_1} < 10'h21 & (io_inst_1_bits_inst_i[9:7] &
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135[2:0] - 3'h1) == 3'h0 &
      (~(io_inst_1_bits_inst_i[26]) | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8) > -5'sh3 &
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8) < 5'sh4 & (io_inst_1_bits_inst_i[22:20] &
      _rvvDynamicInterlock_isLsuLegal_T_65[2:0] - 3'h1) == 3'h0 & ((|vector_bits_opcode[1]) ?
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[1] == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_3
      | rvvDynamicInterlock_isLsuLegal_segNoOverlap_1 : (|(io_inst_1_bits_inst_i[31:29])) ?
      rvvDynamicInterlock_isLsuLegal_segNoOverlap_1 :
      $signed(lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[1]) >
      $signed(_rvvDynamicInterlock_isLsuLegal_sewLog2_T_3) ?
      (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[1] & {2'h3,
      ~(_rvvDynamicInterlock_isLsuLegal_T_65[2:0] - 3'h1)})) | (io_inst_1_bits_inst_i[9:7] &
      _rvvDynamicInterlock_isLsuLegal_T_65[2:0] - 3'h1) == 3'h0 :
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[1] + 5'h1 ==
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_3 ? (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[1]
      & {2'h3, ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135[2:0] - 3'h1)})) |
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8) > -5'sh1 & (io_inst_1_bits_inst_i[22:20] &
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135[2:0] - 3'h1) ==
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_125[2:0] :
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[1] + 5'h2 !=
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_3 | (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[1]
      & {2'h3, ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135[2:0] - 3'h1)})) |
      rvvDynamicInterlock_isLsuLegal_shiftData_1 == 2'h2 & (&(io_inst_1_bits_inst_i[21:20])) |
      (&rvvDynamicInterlock_isLsuLegal_shiftData_1) & io_inst_1_bits_inst_i[22:20] == 3'h6))) &
      ~io_rvvState_bits_vill_i)));
  wire matrixStateOK1 = ~(lane_vectorValid[1] & ((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      io_inst_1_bits_inst_i[28:25] == 4'h9 & (&(io_inst_1_bits_inst_i[14:12])) &
      ~(|(io_inst_1_bits_inst_i[11:7])) & io_vmeVsDirty_44[1] | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[14:12] == 3'h6 & io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25]
      & (&(io_inst_1_bits_inst_i[24:20])) | lane_vectorOp[1] & io_inst_1_bits_inst_i[31:26] == 6'h3c &
      io_inst_1_bits_inst_i[25] & (~(|(io_inst_1_bits_inst_i[14:12])) | io_inst_1_bits_inst_i[14:12] == 3'h1)
      | (|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) & io_inst_1_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_1_bits_inst_i[14:12])) & ~(|(io_inst_1_bits_inst_i[11:7])) & io_vmeVsDirty_56[1] |
      lane_vectorOp[1] & io_inst_1_bits_inst_i[31:26] == 6'h3c & io_inst_1_bits_inst_i[25] &
      (~(|(io_inst_1_bits_inst_i[14:12])) | io_inst_1_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[14:12] == 3'h6 & io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25]
      & io_inst_1_bits_inst_i[24:20] == 5'h1e & ~(|(io_inst_1_bits_inst_i[19:15])) | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[14:12] == 3'h6 & io_inst_1_bits_inst_i[31:26] == 6'h17 & io_inst_1_bits_inst_i[25]
      & ~(|(io_inst_1_bits_inst_i[11:7])) | lane_vectorOp[1] & io_inst_1_bits_inst_i[31:26] == 6'h10 &
      io_inst_1_bits_inst_i[25] & io_inst_1_bits_inst_i[14:12] == 3'h6 & io_inst_1_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_1_bits_inst_i[19:15])) & ~(|(io_inst_1_bits_inst_i[11:7]))) & vmeMsOffInterlock_msOff);
  wire discardOK1 = ~(lane_vectorValid[1] & lane_vectorOp[1] & io_inst_1_bits_inst_i[31:26] == 6'h10 &
      io_inst_1_bits_inst_i[25] & io_inst_1_bits_inst_i[14:12] == 3'h6 & io_inst_1_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_1_bits_inst_i[19:15])) & ~(|(io_inst_1_bits_inst_i[11:7])) & (configInvalid_1 |
      io_rvvState_bits_vill_i | ~io_retirement_buffer_empty_i | ~io_rvvIdle_i | io_lsuActive_i));
  wire drainOK1 = (~lane_vectorValid[1] | ~io_rvvState_bits_vill_i);
  assign vectorOK[1] = configOK1 & ffLoadOK1 & vstartOK1 & vectorTypeOK1 & vectorShapeOK1 &
      matrixShapeOK1 & matrixStateOK1 & discardOK1 & drainOK1;

  wire lsuSpaceOK1 = _isLsuCount_T_1 <= lsuCapacity;
  wire rvvSpaceOK1 = _rvvInterlock_isRvvCount_T_1 <= io_rvvQueueCapacity_i;
  wire definedOK1 = (|{is_lui[1], is_auipc[1], is_jal[1], is_jalr[1], is_beq[1], is_bne[1], is_blt[1],
      is_bge[1], is_bltu[1], is_bgeu[1], is_lb[1], is_lh[1], is_lw[1], is_lbu[1], is_lhu[1], is_sb[1],
      is_sh[1], is_sw[1], is_addi[1], is_slti[1], is_sltiu[1], is_xori[1], is_ori[1], is_andi[1],
      is_slli[1], is_srli[1], is_srai[1], is_add[1], is_sub[1], is_slt[1], is_sltu[1], is_xor[1],
      is_or[1], is_and[1], is_sll[1], is_srl[1], is_sra[1], is_mul[1], is_mulh[1], is_mulhsu[1],
      is_mulhu[1], is_andn[1], is_orn[1], is_xnor[1], is_clz[1], is_ctz[1], is_cpop[1], is_max[1],
      is_maxu[1], is_min[1], is_minu[1], is_sextb[1], is_sexth[1], is_rol[1], is_ror[1], is_orcb[1],
      is_rev8[1], is_zexth[1], is_rori[1], lane_vectorValid[1]});
  assign capacityOK[1] = lsuSpaceOK1 & rvvSpaceOK1 & definedOK1;

  wire robSpaceOK1 = (|(io_retirement_buffer_nSpace_i[4:1]));
  wire noTrapOK1 = ~io_retirement_buffer_trap_pending_i;
  wire stepOK1 = ~io_single_step_i;
  assign retireOK[1] = robSpaceOK1 & noTrapOK1 & retire_3[1] & stepOK1;


  // 通道 2 必须等待通道 1 成功接收。
  wire jumpOK2 = ~jumped_2;
  wire branchOK2 = ~branched_2;
  wire slotZeroOK2 = ~(_slot0Interlock_T_208 | dec_0_wfi | dec_0_mpause | _io_rs2Set_0_valid_T_1 |
      dec_0_csrrc | dec_floatValid | lane_vectorValid[0] & lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12]
      == 3'h5 | lane_vectorValid[0] & lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h1 &
      io_inst_0_bits_inst_i[31:26] == 6'h10 | lane_vectorValid[0] & lane_vectorOp[0] &
      io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[14:12] == 3'h6
      & io_inst_0_bits_inst_i[24:20] == 5'h1c & ~(|(io_inst_0_bits_inst_i[19:15])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) | (io_rs2Read_valid_1[0] | is_blt[0] | is_bge[0] | is_bltu[0] |
      is_bgeu[0]) & io_inst_0_bits_inst_i[8]);
  wire serialOK2 = ~(lane_vectorValid[2] & lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h5 |
      lane_vectorValid[2] & lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h1 &
      io_inst_2_bits_inst_i[31:26] == 6'h10 | lane_vectorValid[2] & lane_vectorOp[2] &
      io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25] & io_inst_2_bits_inst_i[14:12] == 3'h6
      & io_inst_2_bits_inst_i[24:20] == 5'h1c & ~(|(io_inst_2_bits_inst_i[19:15])) &
      ~(|(io_inst_2_bits_inst_i[11:7])) | (io_rs2Read_valid_1[2] | is_blt[2] | is_bge[2] | is_bltu[2] |
      is_bgeu[2]) & io_inst_2_bits_inst_i[8]);
  assign controlOK[2] = jumpOK2 & branchOK2 & slotZeroOK2 & serialOK2;

  wire integerReadOK2 = {(((is_jalr[2] | rdMark_valid_5[2] | is_lw[2] | is_lbu[2] | is_lhu[2] |
      io_rs2Read_valid_32[2] | is_sw[2] | lane_vectorValid[2] & (|{io_vmeVsDirty_44[2],
      io_vmeVsDirty_56[2]})) & (|(io_inst_2_bits_inst_i[19:15])) ? 32'h1 << rs1Index[2] : 32'h0) |
      ((rdMark_valid_5[2] | is_lw[2] | is_lbu[2] | is_lhu[2] | io_rs2Read_valid_32[2] | is_sw[2] |
      lane_vectorValid[2] & (|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]})) & (io_rs2Read_valid_1[2] |
      is_blt[2] | is_bge[2] | is_bltu[2] | is_bgeu[2] | io_rs2Read_valid_6[2] | is_slt[2] | is_sltu[2] |
      is_xor[2] | is_or[2] | is_and[2] | is_xnor[2] | is_orn[2] | is_andn[2] | is_sll[2] | is_srl[2] |
      is_sra[2] | io_rs2Read_valid_24[2] | is_max[2] | is_maxu[2] | is_rol[2] | is_ror[2] |
      io_rs2Read_valid_32[2] | is_sw[2] | io_rs2Read_valid_42[2] | is_mulhsu[2] | is_mulhu[2] |
      lane_vectorValid[2] & ((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) & io_inst_2_bits_inst_i[27:26]
      == 2'h2 | (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h40 | lane_vectorOp[2]
      & (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_2_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) &
      io_inst_2_bits_inst_i[28:25] == 4'h9 & (&(io_inst_2_bits_inst_i[14:12])) &
      ~(|(io_inst_2_bits_inst_i[11:7])))) & (|(io_inst_2_bits_inst_i[24:20])) ? 32'h1 << rs2Index[2] :
      32'h0)) & (scoreboardScan_2 | io_scoreboard_regd_i), (((io_rs2Read_valid_1[2] | is_blt[2] |
      is_bge[2] | is_bltu[2] | is_bgeu[2] | io_rs2Read_valid_6[2] | is_slt[2] | is_sltu[2] | is_xor[2] |
      is_or[2] | is_and[2] | is_xnor[2] | is_orn[2] | is_andn[2] | is_sll[2] | is_srl[2] | is_sra[2] |
      io_rs2Set_valid_6[2] | is_sltiu[2] | is_xori[2] | is_ori[2] | is_andi[2] | is_slli[2] | is_srli[2]
      | is_srai[2] | is_rori[2] | io_rs2Set_valid_21[2] | is_cpop[2] | is_sextb[2] | is_sexth[2] |
      is_zexth[2] | is_orcb[2] | is_rev8[2] | io_rs2Read_valid_24[2] | is_max[2] | is_maxu[2] |
      is_rol[2] | is_ror[2] | io_rs2Read_valid_42[2] | is_mulhsu[2] | is_mulhu[2] | is_jalr[2] |
      lane_vectorValid[2] & ((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) | io_inst_2_bits_inst_i[14:12]
      == 3'h4 | io_inst_2_bits_inst_i[14:12] == 3'h6 | (&(io_inst_2_bits_inst_i[14:12])) &
      ~(&(io_inst_2_bits_inst_i[31:30])) & ~(lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:29] == 3'h4 & io_inst_2_bits_inst_i[27:25] == 3'h4 &
      io_inst_2_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_2_bits_inst_i[19:17])) &
      ~(|(io_inst_2_bits_inst_i[11:7]))) | lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_2_bits_inst_i[11:7])) | lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h44 &
      ~(|(io_inst_2_bits_inst_i[24:20])) | lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:25] == 7'h44 & io_inst_2_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h44 & io_inst_2_bits_inst_i[24:20]
      == 5'h2)) & (|(io_inst_2_bits_inst_i[19:15])) ? 32'h1 << rs1Index[2] : 32'h0) |
      ((io_rs2Read_valid_1[2] | is_blt[2] | is_bge[2] | is_bltu[2] | is_bgeu[2] | io_rs2Read_valid_6[2]
      | is_slt[2] | is_sltu[2] | is_xor[2] | is_or[2] | is_and[2] | is_xnor[2] | is_orn[2] | is_andn[2]
      | is_sll[2] | is_srl[2] | is_sra[2] | io_rs2Read_valid_24[2] | is_max[2] | is_maxu[2] | is_rol[2]
      | is_ror[2] | io_rs2Read_valid_32[2] | is_sw[2] | io_rs2Read_valid_42[2] | is_mulhsu[2] |
      is_mulhu[2] | lane_vectorValid[2] & ((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) &
      io_inst_2_bits_inst_i[27:26] == 2'h2 | (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25]
      == 7'h40 | lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] ==
      7'h42 & ~(|(io_inst_2_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) &
      io_inst_2_bits_inst_i[28:25] == 4'h9 & (&(io_inst_2_bits_inst_i[14:12])) &
      ~(|(io_inst_2_bits_inst_i[11:7])))) & (|(io_inst_2_bits_inst_i[24:20])) ? 32'h1 << rs2Index[2] :
      32'h0)) & comb_2} == 64'h0;
  wire integerWriteOK2 = (rdScoreboard_rdOneHot_2 & comb_2[31:1]) == 31'h0;
  wire fpReadOK2 = ((lane_vectorValid[2] & lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == (3'h5) ?
      32'h1 << rs1Index[2] : 32'h0) & fcomb_2) == 32'h0;
  wire fpWriteOK2 = (floatRdScoreboard_2 & fcomb_2) == 32'h0;
  assign registersOK[2] = integerReadOK2 & integerWriteOK2 & fpReadOK2 & fpWriteOK2;

  wire configOK2 = (~lane_vectorValid[2] | {io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]} == 2'h0 |
      ~rvvVstartCleared_2 & io_rvvState_valid_i & ((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) &
      ~(io_inst_2_bits_inst_i[28]) & ~(|(io_inst_2_bits_inst_i[27:26])) & io_inst_2_bits_inst_i[24:20] == 5'h8
      | ~configInvalid_2));
  wire ffLoadOK2 = ~(lane_vectorValid[2] & rvvConfigInterlock_ffPending_2);
  wire vstartOK2 = ~(lane_vectorValid[2] & lane_vectorOp[2] & (io_inst_2_bits_inst_i[14:12] == 3'h2 &
      (io_inst_2_bits_inst_i[31:26] == 6'h31 | io_inst_2_bits_inst_i[31:26] == 6'h30 |
      io_inst_2_bits_inst_i[31:26] == 6'h17 | (io_inst_2_bits_inst_i[31:26] == (6'h14) ?
      io_inst_2_bits_inst_i[19:15] == 5'h10 | io_inst_2_bits_inst_i[19:15] == 5'h3 |
      io_inst_2_bits_inst_i[19:15] == 5'h2 | io_inst_2_bits_inst_i[19:15] == 5'h1 :
      io_inst_2_bits_inst_i[31:26] == (6'h10) ? io_inst_2_bits_inst_i[19:15] == 5'h11 |
      io_inst_2_bits_inst_i[19:15] == 5'h10 : io_inst_2_bits_inst_i[31:26] == 6'h7 |
      io_inst_2_bits_inst_i[31:26] == 6'h6 | io_inst_2_bits_inst_i[31:26] == 6'h5 |
      io_inst_2_bits_inst_i[31:26] == 6'h4 | io_inst_2_bits_inst_i[31:26] == 6'h3 |
      io_inst_2_bits_inst_i[31:26] == 6'h2 | io_inst_2_bits_inst_i[31:26] == 6'h1 |
      io_inst_2_bits_inst_i[31:26] == 6'h0)) | io_inst_2_bits_inst_i[14:12] == 3'h1 &
      (io_inst_2_bits_inst_i[31:26] == 6'h7 | io_inst_2_bits_inst_i[31:26] == 6'h5 |
      io_inst_2_bits_inst_i[31:26] == 6'h3 | io_inst_2_bits_inst_i[31:26] == 6'h1) |
      ~(|(io_inst_2_bits_inst_i[14:12])) & (io_inst_2_bits_inst_i[31:26] == 6'h30 |
      io_inst_2_bits_inst_i[31:26] == 6'h31) | lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h3c &
      io_inst_2_bits_inst_i[25] & (~(|(io_inst_2_bits_inst_i[14:12])) | io_inst_2_bits_inst_i[14:12] == 3'h1))
      & (|{configInvalid_2, io_rvvState_bits_vstart_i}));
  wire vectorTypeOK2 = ~(lane_vectorValid[2] & (lane_vectorOp[2] ? ~(lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12]))) & ~(lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h3 &
      io_inst_2_bits_inst_i[31:26] == 6'h27 & io_inst_2_bits_inst_i[25] & io_inst_2_bits_inst_i[19:18] ==
      2'h0) | lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h44 &
      io_inst_2_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:25] == 7'h44 & io_inst_2_bits_inst_i[24:20] == 5'h2 :
      ~((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) & ~(io_inst_2_bits_inst_i[28]) &
      ~(|(io_inst_2_bits_inst_i[27:26])) & io_inst_2_bits_inst_i[24:20] == 5'h8)) & (vtypeMtwidenInvalid_2 |
      io_rvvState_bits_vill_i));
  wire vectorShapeOK2 = ~(lane_vectorValid[2] & (((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) &
      io_inst_2_bits_inst_i[28:25] == 4'h9 & (&(io_inst_2_bits_inst_i[14:12])) &
      ~(|(io_inst_2_bits_inst_i[11:7])) & io_vmeVsDirty_44[2] | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25]
      & (&(io_inst_2_bits_inst_i[24:20])) | lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h3c &
      io_inst_2_bits_inst_i[25] & (~(|(io_inst_2_bits_inst_i[14:12])) | io_inst_2_bits_inst_i[14:12] == 3'h1)
      | (|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) & io_inst_2_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_2_bits_inst_i[14:12])) & ~(|(io_inst_2_bits_inst_i[11:7])) & io_vmeVsDirty_56[2] |
      lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h3c & io_inst_2_bits_inst_i[25] &
      (~(|(io_inst_2_bits_inst_i[14:12])) | io_inst_2_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25]
      & io_inst_2_bits_inst_i[24:20] == 5'h1e & ~(|(io_inst_2_bits_inst_i[19:15])) | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[31:26] == 6'h17 & io_inst_2_bits_inst_i[25]
      & ~(|(io_inst_2_bits_inst_i[11:7])) | lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:25] == 7'h44 & io_inst_2_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h44 & io_inst_2_bits_inst_i[24:20]
      == 5'h2) & (vtypeMtwidenInvalid_2 | ~(|io_rvvState_bits_mtwiden_i)) | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[31:26] == 6'h3c & io_inst_2_bits_inst_i[25] & (~(|(io_inst_2_bits_inst_i[14:12]))
      | io_inst_2_bits_inst_i[14:12] == 3'h1) & io_inst_2_bits_inst_i[14:12] == 3'h1 & csrInFlight |
      ~(~(lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h3c & io_inst_2_bits_inst_i[25] &
      (~(|(io_inst_2_bits_inst_i[14:12])) | io_inst_2_bits_inst_i[14:12] == 3'h1)) |
      io_inst_2_bits_inst_i[9:8] == 2'h0 & ((|(io_inst_2_bits_inst_i[14:12])) ?
      _rvvDynamicInterlock_isVtxmmLegal_fpAllowed_T_6 & (_rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_36 &
      _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_37 & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_39 &
      ~io_rvvState_bits_altfmt_i & io_inst_2_bits_inst_i[16:15] == 2'h0 & io_inst_2_bits_inst_i[21:20] == 2'h0
      | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51 & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52 &
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54 & io_rvvState_bits_altfmt_i &
      ~(io_inst_2_bits_inst_i[17]) & ~(io_inst_2_bits_inst_i[15]) & ~(io_inst_2_bits_inst_i[22]) &
      ~(io_inst_2_bits_inst_i[20])) : _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_30 &
      _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_31 & (&io_rvvState_bits_mtwiden_i) &
      io_inst_2_bits_inst_i[17:16] == 2'h0 & io_inst_2_bits_inst_i[22:21] == 2'h0 |
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51 & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52 &
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54 & ~(io_inst_2_bits_inst_i[17]) &
      ~(io_inst_2_bits_inst_i[15]) & ~(io_inst_2_bits_inst_i[22]) & ~(io_inst_2_bits_inst_i[20])))));
  wire matrixShapeOK2 = ~(lane_vectorValid[2] & (|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) &
      ~configInvalid_2 & ~((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) & ~(io_inst_2_bits_inst_i[28]) &
      ~(|(io_inst_2_bits_inst_i[27:26])) & io_inst_2_bits_inst_i[24:20] == 5'h8 | ((|{io_vmeVsDirty_44[2],
      io_vmeVsDirty_56[2]}) & io_inst_2_bits_inst_i[28:25] == 4'h9 & (&(io_inst_2_bits_inst_i[14:12])) &
      ~(|(io_inst_2_bits_inst_i[11:7])) ? ~io_rvvState_bits_vill_i & (|io_rvvState_bits_mtwiden_i) :
      ((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) & ~(io_inst_2_bits_inst_i[28]) &
      ~(|(io_inst_2_bits_inst_i[27:26])) & io_inst_2_bits_inst_i[24:20] == 5'hb |
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13) > -5'sh3 &
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13) < 5'sh4 &
      rvvDynamicInterlock_isLsuLegal_totalRegs_2 < 9'h9 & {5'h0, io_inst_2_bits_inst_i[11:7]} + {1'h0,
      rvvDynamicInterlock_isLsuLegal_totalRegs_2} < 10'h21 & (io_inst_2_bits_inst_i[9:7] &
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214[2:0] - 3'h1) == 3'h0 &
      (~(io_inst_2_bits_inst_i[26]) | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13) > -5'sh3 &
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13) < 5'sh4 & (io_inst_2_bits_inst_i[22:20] &
      _rvvDynamicInterlock_isLsuLegal_T_125[2:0] - 3'h1) == 3'h0 & ((|vector_bits_opcode[2]) ?
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[2] == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_5
      | rvvDynamicInterlock_isLsuLegal_segNoOverlap_2 : (|(io_inst_2_bits_inst_i[31:29])) ?
      rvvDynamicInterlock_isLsuLegal_segNoOverlap_2 :
      $signed(lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[2]) >
      $signed(_rvvDynamicInterlock_isLsuLegal_sewLog2_T_5) ?
      (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[2] & {2'h3,
      ~(_rvvDynamicInterlock_isLsuLegal_T_125[2:0] - 3'h1)})) | (io_inst_2_bits_inst_i[9:7] &
      _rvvDynamicInterlock_isLsuLegal_T_125[2:0] - 3'h1) == 3'h0 :
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[2] + 5'h1 ==
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_5 ? (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[2]
      & {2'h3, ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214[2:0] - 3'h1)})) |
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13) > -5'sh1 & (io_inst_2_bits_inst_i[22:20] &
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214[2:0] - 3'h1) ==
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_204[2:0] :
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[2] + 5'h2 !=
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_5 | (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[2]
      & {2'h3, ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214[2:0] - 3'h1)})) |
      rvvDynamicInterlock_isLsuLegal_shiftData_2 == 2'h2 & (&(io_inst_2_bits_inst_i[21:20])) |
      (&rvvDynamicInterlock_isLsuLegal_shiftData_2) & io_inst_2_bits_inst_i[22:20] == 3'h6))) &
      ~io_rvvState_bits_vill_i)));
  wire matrixStateOK2 = ~(lane_vectorValid[2] & ((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) &
      io_inst_2_bits_inst_i[28:25] == 4'h9 & (&(io_inst_2_bits_inst_i[14:12])) &
      ~(|(io_inst_2_bits_inst_i[11:7])) & io_vmeVsDirty_44[2] | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25]
      & (&(io_inst_2_bits_inst_i[24:20])) | lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h3c &
      io_inst_2_bits_inst_i[25] & (~(|(io_inst_2_bits_inst_i[14:12])) | io_inst_2_bits_inst_i[14:12] == 3'h1)
      | (|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) & io_inst_2_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_2_bits_inst_i[14:12])) & ~(|(io_inst_2_bits_inst_i[11:7])) & io_vmeVsDirty_56[2] |
      lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h3c & io_inst_2_bits_inst_i[25] &
      (~(|(io_inst_2_bits_inst_i[14:12])) | io_inst_2_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25]
      & io_inst_2_bits_inst_i[24:20] == 5'h1e & ~(|(io_inst_2_bits_inst_i[19:15])) | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[31:26] == 6'h17 & io_inst_2_bits_inst_i[25]
      & ~(|(io_inst_2_bits_inst_i[11:7])) | lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h10 &
      io_inst_2_bits_inst_i[25] & io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_2_bits_inst_i[19:15])) & ~(|(io_inst_2_bits_inst_i[11:7]))) & vmeMsOffInterlock_msOff);
  wire discardOK2 = ~(lane_vectorValid[2] & lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h10 &
      io_inst_2_bits_inst_i[25] & io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_2_bits_inst_i[19:15])) & ~(|(io_inst_2_bits_inst_i[11:7])) & (configInvalid_2 |
      io_rvvState_bits_vill_i | ~io_retirement_buffer_empty_i | ~io_rvvIdle_i | io_lsuActive_i));
  wire drainOK2 = (~lane_vectorValid[2] | ~io_rvvState_bits_vill_i);
  assign vectorOK[2] = configOK2 & ffLoadOK2 & vstartOK2 & vectorTypeOK2 & vectorShapeOK2 &
      matrixShapeOK2 & matrixStateOK2 & discardOK2 & drainOK2;

  wire lsuSpaceOK2 = _isLsuCount_T_2 <= lsuCapacity;
  wire rvvSpaceOK2 = _rvvInterlock_isRvvCount_T_2 <= io_rvvQueueCapacity_i;
  wire definedOK2 = (|{is_lui[2], is_auipc[2], is_jal[2], is_jalr[2], is_beq[2], is_bne[2], is_blt[2],
      is_bge[2], is_bltu[2], is_bgeu[2], is_lb[2], is_lh[2], is_lw[2], is_lbu[2], is_lhu[2], is_sb[2],
      is_sh[2], is_sw[2], is_addi[2], is_slti[2], is_sltiu[2], is_xori[2], is_ori[2], is_andi[2],
      is_slli[2], is_srli[2], is_srai[2], is_add[2], is_sub[2], is_slt[2], is_sltu[2], is_xor[2],
      is_or[2], is_and[2], is_sll[2], is_srl[2], is_sra[2], is_mul[2], is_mulh[2], is_mulhsu[2],
      is_mulhu[2], is_andn[2], is_orn[2], is_xnor[2], is_clz[2], is_ctz[2], is_cpop[2], is_max[2],
      is_maxu[2], is_min[2], is_minu[2], is_sextb[2], is_sexth[2], is_rol[2], is_ror[2], is_orcb[2],
      is_rev8[2], is_zexth[2], is_rori[2], lane_vectorValid[2]});
  assign capacityOK[2] = lsuSpaceOK2 & rvvSpaceOK2 & definedOK2;

  wire robSpaceOK2 = io_retirement_buffer_nSpace_i > 5'h2;
  wire noTrapOK2 = ~io_retirement_buffer_trap_pending_i;
  wire stepOK2 = ~io_single_step_i;
  assign retireOK[2] = robSpaceOK2 & noTrapOK2 & retire_3[2] & stepOK2;


  // 通道 3 必须等待通道 2 成功接收。
  wire jumpOK3 = ~(jumped_2 | isJump_2);
  wire branchOK3 = ~(branched_2 | isBranch_2);
  wire slotZeroOK3 = ~(_slot0Interlock_T_208 | dec_0_wfi | dec_0_mpause | _io_rs2Set_0_valid_T_1 |
      dec_0_csrrc | dec_floatValid | lane_vectorValid[0] & lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12]
      == 3'h5 | lane_vectorValid[0] & lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h1 &
      io_inst_0_bits_inst_i[31:26] == 6'h10 | lane_vectorValid[0] & lane_vectorOp[0] &
      io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[14:12] == 3'h6
      & io_inst_0_bits_inst_i[24:20] == 5'h1c & ~(|(io_inst_0_bits_inst_i[19:15])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) | (io_rs2Read_valid_1[0] | is_blt[0] | is_bge[0] | is_bltu[0] |
      is_bgeu[0]) & io_inst_0_bits_inst_i[8]);
  wire serialOK3 = ~(lane_vectorValid[3] & lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h5 |
      lane_vectorValid[3] & lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h1 &
      io_inst_3_bits_inst_i[31:26] == 6'h10 | lane_vectorValid[3] & lane_vectorOp[3] &
      io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25] & io_inst_3_bits_inst_i[14:12] == 3'h6
      & io_inst_3_bits_inst_i[24:20] == 5'h1c & ~(|(io_inst_3_bits_inst_i[19:15])) &
      ~(|(io_inst_3_bits_inst_i[11:7])) | (io_rs2Read_valid_1[3] | is_blt[3] | is_bge[3] | is_bltu[3] |
      is_bgeu[3]) & io_inst_3_bits_inst_i[8]);
  assign controlOK[3] = jumpOK3 & branchOK3 & slotZeroOK3 & serialOK3;

  wire integerReadOK3 = {(((is_jalr[3] | rdMark_valid_5[3] | is_lw[3] | is_lbu[3] | is_lhu[3] |
      io_rs2Read_valid_32[3] | is_sw[3] | lane_vectorValid[3] & (|{io_vmeVsDirty_44[3],
      io_vmeVsDirty_56[3]})) & (|(io_inst_3_bits_inst_i[19:15])) ? 32'h1 << rs1Index[3] : 32'h0) |
      ((rdMark_valid_5[3] | is_lw[3] | is_lbu[3] | is_lhu[3] | io_rs2Read_valid_32[3] | is_sw[3] |
      lane_vectorValid[3] & (|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]})) & (io_rs2Read_valid_1[3] |
      is_blt[3] | is_bge[3] | is_bltu[3] | is_bgeu[3] | io_rs2Read_valid_6[3] | is_slt[3] | is_sltu[3] |
      is_xor[3] | is_or[3] | is_and[3] | is_xnor[3] | is_orn[3] | is_andn[3] | is_sll[3] | is_srl[3] |
      is_sra[3] | io_rs2Read_valid_24[3] | is_max[3] | is_maxu[3] | is_rol[3] | is_ror[3] |
      io_rs2Read_valid_32[3] | is_sw[3] | io_rs2Read_valid_42[3] | is_mulhsu[3] | is_mulhu[3] |
      lane_vectorValid[3] & ((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) & io_inst_3_bits_inst_i[27:26]
      == 2'h2 | (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h40 | lane_vectorOp[3]
      & (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_3_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      io_inst_3_bits_inst_i[28:25] == 4'h9 & (&(io_inst_3_bits_inst_i[14:12])) &
      ~(|(io_inst_3_bits_inst_i[11:7])))) & (|(io_inst_3_bits_inst_i[24:20])) ? 32'h1 << rs2Index[3] :
      32'h0)) & (scoreboardScan_3 | io_scoreboard_regd_i), (((io_rs2Read_valid_1[3] | is_blt[3] |
      is_bge[3] | is_bltu[3] | is_bgeu[3] | io_rs2Read_valid_6[3] | is_slt[3] | is_sltu[3] | is_xor[3] |
      is_or[3] | is_and[3] | is_xnor[3] | is_orn[3] | is_andn[3] | is_sll[3] | is_srl[3] | is_sra[3] |
      io_rs2Set_valid_6[3] | is_sltiu[3] | is_xori[3] | is_ori[3] | is_andi[3] | is_slli[3] | is_srli[3]
      | is_srai[3] | is_rori[3] | io_rs2Set_valid_21[3] | is_cpop[3] | is_sextb[3] | is_sexth[3] |
      is_zexth[3] | is_orcb[3] | is_rev8[3] | io_rs2Read_valid_24[3] | is_max[3] | is_maxu[3] |
      is_rol[3] | is_ror[3] | io_rs2Read_valid_42[3] | is_mulhsu[3] | is_mulhu[3] | is_jalr[3] |
      lane_vectorValid[3] & ((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) | io_inst_3_bits_inst_i[14:12]
      == 3'h4 | io_inst_3_bits_inst_i[14:12] == 3'h6 | (&(io_inst_3_bits_inst_i[14:12])) &
      ~(&(io_inst_3_bits_inst_i[31:30])) & ~(lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:29] == 3'h4 & io_inst_3_bits_inst_i[27:25] == 3'h4 &
      io_inst_3_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_3_bits_inst_i[19:17])) &
      ~(|(io_inst_3_bits_inst_i[11:7]))) | lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_3_bits_inst_i[11:7])) | lane_vectorOp[3] &
      (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h44 &
      ~(|(io_inst_3_bits_inst_i[24:20])) | lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:25] == 7'h44 & io_inst_3_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[3] &
      (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h44 & io_inst_3_bits_inst_i[24:20]
      == 5'h2)) & (|(io_inst_3_bits_inst_i[19:15])) ? 32'h1 << rs1Index[3] : 32'h0) |
      ((io_rs2Read_valid_1[3] | is_blt[3] | is_bge[3] | is_bltu[3] | is_bgeu[3] | io_rs2Read_valid_6[3]
      | is_slt[3] | is_sltu[3] | is_xor[3] | is_or[3] | is_and[3] | is_xnor[3] | is_orn[3] | is_andn[3]
      | is_sll[3] | is_srl[3] | is_sra[3] | io_rs2Read_valid_24[3] | is_max[3] | is_maxu[3] | is_rol[3]
      | is_ror[3] | io_rs2Read_valid_32[3] | is_sw[3] | io_rs2Read_valid_42[3] | is_mulhsu[3] |
      is_mulhu[3] | lane_vectorValid[3] & ((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      io_inst_3_bits_inst_i[27:26] == 2'h2 | (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25]
      == 7'h40 | lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] ==
      7'h42 & ~(|(io_inst_3_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      io_inst_3_bits_inst_i[28:25] == 4'h9 & (&(io_inst_3_bits_inst_i[14:12])) &
      ~(|(io_inst_3_bits_inst_i[11:7])))) & (|(io_inst_3_bits_inst_i[24:20])) ? 32'h1 << rs2Index[3] :
      32'h0)) & comb_3} == 64'h0;
  wire integerWriteOK3 = ((~lane_vectorValid[3] & ~(io_rs2Read_valid_32[3] | is_sw[3]) &
      ~(io_rs2Read_valid_1[3] | is_blt[3] | is_bge[3] | is_bltu[3] | is_bgeu[3]) | lane_vectorValid[3] &
      (lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) & ~(lane_vectorOp[3] &
      (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_3_bits_inst_i[11:7]))) & ~(lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:29] == 3'h4 & io_inst_3_bits_inst_i[27:25] == 3'h4 &
      io_inst_3_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_3_bits_inst_i[19:17])) &
      ~(|(io_inst_3_bits_inst_i[11:7]))) | lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h2 &
      io_inst_3_bits_inst_i[31:26] == 6'h10) ? lane_rdScoreboard_rdOneHot_1[3][31:1] : 31'h0) &
      comb_3[31:1]) == 31'h0;
  wire fpReadOK3 = ((lane_vectorValid[3] & lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == (3'h5) ?
      32'h1 << rs1Index[3] : 32'h0) & fcomb_3) == 32'h0;
  wire fpWriteOK3 = ((lane_vectorValid[3] & lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h1 &
      io_inst_3_bits_inst_i[31:26] == (6'h10) ? 32'h1 << rdIndex[3] : 32'h0) & fcomb_3) == 32'h0;
  assign registersOK[3] = integerReadOK3 & integerWriteOK3 & fpReadOK3 & fpWriteOK3;

  wire configOK3 = (~lane_vectorValid[3] | {io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]} == 2'h0 |
      ~rvvVstartCleared_3 & io_rvvState_valid_i & ((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      ~(io_inst_3_bits_inst_i[28]) & ~(|(io_inst_3_bits_inst_i[27:26])) & io_inst_3_bits_inst_i[24:20] == 5'h8
      | ~configInvalid_3));
  wire ffLoadOK3 = ~(lane_vectorValid[3] & (rvvConfigInterlock_ffPending_2 | lane_vectorValid[2] &
      io_vmeVsDirty_56[2] & ~(io_inst_2_bits_inst_i[28]) & ~(|(io_inst_2_bits_inst_i[27:26])) &
      io_inst_2_bits_inst_i[24:20] == 5'h10));
  wire vstartOK3 = ~(lane_vectorValid[3] & lane_vectorOp[3] & (io_inst_3_bits_inst_i[14:12] == 3'h2 &
      (io_inst_3_bits_inst_i[31:26] == 6'h31 | io_inst_3_bits_inst_i[31:26] == 6'h30 |
      io_inst_3_bits_inst_i[31:26] == 6'h17 | (io_inst_3_bits_inst_i[31:26] == (6'h14) ?
      io_inst_3_bits_inst_i[19:15] == 5'h10 | io_inst_3_bits_inst_i[19:15] == 5'h3 |
      io_inst_3_bits_inst_i[19:15] == 5'h2 | io_inst_3_bits_inst_i[19:15] == 5'h1 :
      io_inst_3_bits_inst_i[31:26] == (6'h10) ? io_inst_3_bits_inst_i[19:15] == 5'h11 |
      io_inst_3_bits_inst_i[19:15] == 5'h10 : io_inst_3_bits_inst_i[31:26] == 6'h7 |
      io_inst_3_bits_inst_i[31:26] == 6'h6 | io_inst_3_bits_inst_i[31:26] == 6'h5 |
      io_inst_3_bits_inst_i[31:26] == 6'h4 | io_inst_3_bits_inst_i[31:26] == 6'h3 |
      io_inst_3_bits_inst_i[31:26] == 6'h2 | io_inst_3_bits_inst_i[31:26] == 6'h1 |
      io_inst_3_bits_inst_i[31:26] == 6'h0)) | io_inst_3_bits_inst_i[14:12] == 3'h1 &
      (io_inst_3_bits_inst_i[31:26] == 6'h7 | io_inst_3_bits_inst_i[31:26] == 6'h5 |
      io_inst_3_bits_inst_i[31:26] == 6'h3 | io_inst_3_bits_inst_i[31:26] == 6'h1) |
      ~(|(io_inst_3_bits_inst_i[14:12])) & (io_inst_3_bits_inst_i[31:26] == 6'h30 |
      io_inst_3_bits_inst_i[31:26] == 6'h31) | lane_vectorOp[3] & io_inst_3_bits_inst_i[31:26] == 6'h3c &
      io_inst_3_bits_inst_i[25] & (~(|(io_inst_3_bits_inst_i[14:12])) | io_inst_3_bits_inst_i[14:12] == 3'h1))
      & (|{configInvalid_3, io_rvvState_bits_vstart_i}));
  wire vectorTypeOK3 = ~(lane_vectorValid[3] & (lane_vectorOp[3] ? ~(lane_vectorOp[3] &
      (&(io_inst_3_bits_inst_i[14:12]))) & ~(lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h3 &
      io_inst_3_bits_inst_i[31:26] == 6'h27 & io_inst_3_bits_inst_i[25] & io_inst_3_bits_inst_i[19:18] ==
      2'h0) | lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h44 &
      io_inst_3_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:25] == 7'h44 & io_inst_3_bits_inst_i[24:20] == 5'h2 :
      ~((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) & ~(io_inst_3_bits_inst_i[28]) &
      ~(|(io_inst_3_bits_inst_i[27:26])) & io_inst_3_bits_inst_i[24:20] == 5'h8)) & (vtypeMtwidenInvalid_3 |
      io_rvvState_bits_vill_i));
  wire vectorShapeOK3 = ~(lane_vectorValid[3] & (((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      io_inst_3_bits_inst_i[28:25] == 4'h9 & (&(io_inst_3_bits_inst_i[14:12])) &
      ~(|(io_inst_3_bits_inst_i[11:7])) & io_vmeVsDirty_44[3] | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[14:12] == 3'h6 & io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25]
      & (&(io_inst_3_bits_inst_i[24:20])) | lane_vectorOp[3] & io_inst_3_bits_inst_i[31:26] == 6'h3c &
      io_inst_3_bits_inst_i[25] & (~(|(io_inst_3_bits_inst_i[14:12])) | io_inst_3_bits_inst_i[14:12] == 3'h1)
      | (|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) & io_inst_3_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_3_bits_inst_i[14:12])) & ~(|(io_inst_3_bits_inst_i[11:7])) & io_vmeVsDirty_56[3] |
      lane_vectorOp[3] & io_inst_3_bits_inst_i[31:26] == 6'h3c & io_inst_3_bits_inst_i[25] &
      (~(|(io_inst_3_bits_inst_i[14:12])) | io_inst_3_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[14:12] == 3'h6 & io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25]
      & io_inst_3_bits_inst_i[24:20] == 5'h1e & ~(|(io_inst_3_bits_inst_i[19:15])) | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[14:12] == 3'h6 & io_inst_3_bits_inst_i[31:26] == 6'h17 & io_inst_3_bits_inst_i[25]
      & ~(|(io_inst_3_bits_inst_i[11:7])) | lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:25] == 7'h44 & io_inst_3_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[3] &
      (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h44 & io_inst_3_bits_inst_i[24:20]
      == 5'h2) & (vtypeMtwidenInvalid_3 | ~(|io_rvvState_bits_mtwiden_i)) | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[31:26] == 6'h3c & io_inst_3_bits_inst_i[25] & (~(|(io_inst_3_bits_inst_i[14:12]))
      | io_inst_3_bits_inst_i[14:12] == 3'h1) & io_inst_3_bits_inst_i[14:12] == 3'h1 & csrInFlight |
      ~(~(lane_vectorOp[3] & io_inst_3_bits_inst_i[31:26] == 6'h3c & io_inst_3_bits_inst_i[25] &
      (~(|(io_inst_3_bits_inst_i[14:12])) | io_inst_3_bits_inst_i[14:12] == 3'h1)) |
      io_inst_3_bits_inst_i[9:8] == 2'h0 & ((|(io_inst_3_bits_inst_i[14:12])) ?
      _rvvDynamicInterlock_isVtxmmLegal_fpAllowed_T_6 & (_rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_36 &
      _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_37 & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_39 &
      ~io_rvvState_bits_altfmt_i & io_inst_3_bits_inst_i[16:15] == 2'h0 & io_inst_3_bits_inst_i[21:20] == 2'h0
      | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51 & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52 &
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54 & io_rvvState_bits_altfmt_i &
      ~(io_inst_3_bits_inst_i[17]) & ~(io_inst_3_bits_inst_i[15]) & ~(io_inst_3_bits_inst_i[22]) &
      ~(io_inst_3_bits_inst_i[20])) : _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_30 &
      _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_31 & (&io_rvvState_bits_mtwiden_i) &
      io_inst_3_bits_inst_i[17:16] == 2'h0 & io_inst_3_bits_inst_i[22:21] == 2'h0 |
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51 & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52 &
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54 & ~(io_inst_3_bits_inst_i[17]) &
      ~(io_inst_3_bits_inst_i[15]) & ~(io_inst_3_bits_inst_i[22]) & ~(io_inst_3_bits_inst_i[20])))));
  wire matrixShapeOK3 = ~(lane_vectorValid[3] & (|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      ~configInvalid_3 & ~((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) & ~(io_inst_3_bits_inst_i[28]) &
      ~(|(io_inst_3_bits_inst_i[27:26])) & io_inst_3_bits_inst_i[24:20] == 5'h8 | ((|{io_vmeVsDirty_44[3],
      io_vmeVsDirty_56[3]}) & io_inst_3_bits_inst_i[28:25] == 4'h9 & (&(io_inst_3_bits_inst_i[14:12])) &
      ~(|(io_inst_3_bits_inst_i[11:7])) ? ~io_rvvState_bits_vill_i & (|io_rvvState_bits_mtwiden_i) :
      ((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) & ~(io_inst_3_bits_inst_i[28]) &
      ~(|(io_inst_3_bits_inst_i[27:26])) & io_inst_3_bits_inst_i[24:20] == 5'hb |
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18) > -5'sh3 &
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18) < 5'sh4 &
      rvvDynamicInterlock_isLsuLegal_totalRegs_3 < 9'h9 & {5'h0, io_inst_3_bits_inst_i[11:7]} + {1'h0,
      rvvDynamicInterlock_isLsuLegal_totalRegs_3} < 10'h21 & (io_inst_3_bits_inst_i[9:7] &
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293[2:0] - 3'h1) == 3'h0 &
      (~(io_inst_3_bits_inst_i[26]) | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18) > -5'sh3 &
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18) < 5'sh4 & (io_inst_3_bits_inst_i[22:20] &
      _rvvDynamicInterlock_isLsuLegal_T_185[2:0] - 3'h1) == 3'h0 & ((|vector_bits_opcode[3]) ?
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[3] == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_7
      | rvvDynamicInterlock_isLsuLegal_segNoOverlap_3 : (|(io_inst_3_bits_inst_i[31:29])) ?
      rvvDynamicInterlock_isLsuLegal_segNoOverlap_3 :
      $signed(lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[3]) >
      $signed(_rvvDynamicInterlock_isLsuLegal_sewLog2_T_7) ?
      (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[3] & {2'h3,
      ~(_rvvDynamicInterlock_isLsuLegal_T_185[2:0] - 3'h1)})) | (io_inst_3_bits_inst_i[9:7] &
      _rvvDynamicInterlock_isLsuLegal_T_185[2:0] - 3'h1) == 3'h0 :
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[3] + 5'h1 ==
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_7 ? (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[3]
      & {2'h3, ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293[2:0] - 3'h1)})) |
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18) > -5'sh1 & (io_inst_3_bits_inst_i[22:20] &
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293[2:0] - 3'h1) ==
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_283[2:0] :
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[3] + 5'h2 !=
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_7 | (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[3]
      & {2'h3, ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293[2:0] - 3'h1)})) |
      rvvDynamicInterlock_isLsuLegal_shiftData_3 == 2'h2 & (&(io_inst_3_bits_inst_i[21:20])) |
      (&rvvDynamicInterlock_isLsuLegal_shiftData_3) & io_inst_3_bits_inst_i[22:20] == 3'h6))) &
      ~io_rvvState_bits_vill_i)));
  wire matrixStateOK3 = ~(lane_vectorValid[3] & ((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      io_inst_3_bits_inst_i[28:25] == 4'h9 & (&(io_inst_3_bits_inst_i[14:12])) &
      ~(|(io_inst_3_bits_inst_i[11:7])) & io_vmeVsDirty_44[3] | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[14:12] == 3'h6 & io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25]
      & (&(io_inst_3_bits_inst_i[24:20])) | lane_vectorOp[3] & io_inst_3_bits_inst_i[31:26] == 6'h3c &
      io_inst_3_bits_inst_i[25] & (~(|(io_inst_3_bits_inst_i[14:12])) | io_inst_3_bits_inst_i[14:12] == 3'h1)
      | (|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) & io_inst_3_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_3_bits_inst_i[14:12])) & ~(|(io_inst_3_bits_inst_i[11:7])) & io_vmeVsDirty_56[3] |
      lane_vectorOp[3] & io_inst_3_bits_inst_i[31:26] == 6'h3c & io_inst_3_bits_inst_i[25] &
      (~(|(io_inst_3_bits_inst_i[14:12])) | io_inst_3_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[14:12] == 3'h6 & io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25]
      & io_inst_3_bits_inst_i[24:20] == 5'h1e & ~(|(io_inst_3_bits_inst_i[19:15])) | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[14:12] == 3'h6 & io_inst_3_bits_inst_i[31:26] == 6'h17 & io_inst_3_bits_inst_i[25]
      & ~(|(io_inst_3_bits_inst_i[11:7])) | lane_vectorOp[3] & io_inst_3_bits_inst_i[31:26] == 6'h10 &
      io_inst_3_bits_inst_i[25] & io_inst_3_bits_inst_i[14:12] == 3'h6 & io_inst_3_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_3_bits_inst_i[19:15])) & ~(|(io_inst_3_bits_inst_i[11:7]))) & vmeMsOffInterlock_msOff);
  wire discardOK3 = ~(lane_vectorValid[3] & lane_vectorOp[3] & io_inst_3_bits_inst_i[31:26] == 6'h10 &
      io_inst_3_bits_inst_i[25] & io_inst_3_bits_inst_i[14:12] == 3'h6 & io_inst_3_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_3_bits_inst_i[19:15])) & ~(|(io_inst_3_bits_inst_i[11:7])) & (configInvalid_3 |
      io_rvvState_bits_vill_i | ~io_retirement_buffer_empty_i | ~io_rvvIdle_i | io_lsuActive_i));
  wire drainOK3 = (~lane_vectorValid[3] | ~io_rvvState_bits_vill_i);
  assign vectorOK[3] = configOK3 & ffLoadOK3 & vstartOK3 & vectorTypeOK3 & vectorShapeOK3 &
      matrixShapeOK3 & matrixStateOK3 & discardOK3 & drainOK3;

  wire lsuSpaceOK3 = _isLsuCount_T_2 + {3'h0, rdMark_valid_5[3] | is_lw[3] | is_lbu[3] | is_lhu[3] |
      io_rs2Read_valid_32[3] | is_sw[3] | lane_vectorValid[3] & (|{io_vmeVsDirty_44[3],
      io_vmeVsDirty_56[3]})} <= lsuCapacity;
  wire rvvSpaceOK3 = _rvvInterlock_isRvvCount_T_2 + {3'h0, lane_vectorValid[3]} <= io_rvvQueueCapacity_i;
  wire definedOK3 = (|{is_lui[3], is_auipc[3], is_jal[3], is_jalr[3], is_beq[3], is_bne[3], is_blt[3],
      is_bge[3], is_bltu[3], is_bgeu[3], is_lb[3], is_lh[3], is_lw[3], is_lbu[3], is_lhu[3], is_sb[3],
      is_sh[3], is_sw[3], is_addi[3], is_slti[3], is_sltiu[3], is_xori[3], is_ori[3], is_andi[3],
      is_slli[3], is_srli[3], is_srai[3], is_add[3], is_sub[3], is_slt[3], is_sltu[3], is_xor[3],
      is_or[3], is_and[3], is_sll[3], is_srl[3], is_sra[3], is_mul[3], is_mulh[3], is_mulhsu[3],
      is_mulhu[3], is_andn[3], is_orn[3], is_xnor[3], is_clz[3], is_ctz[3], is_cpop[3], is_max[3],
      is_maxu[3], is_min[3], is_minu[3], is_sextb[3], is_sexth[3], is_rol[3], is_ror[3], is_orcb[3],
      is_rev8[3], is_zexth[3], is_rori[3], lane_vectorValid[3]});
  assign capacityOK[3] = lsuSpaceOK3 & rvvSpaceOK3 & definedOK3;

  wire robSpaceOK3 = (|(io_retirement_buffer_nSpace_i[4:2]));
  wire noTrapOK3 = ~io_retirement_buffer_trap_pending_i;
  wire stepOK3 = ~io_single_step_i;
  assign retireOK[3] = robSpaceOK3 & noTrapOK3 & retire_3[3] & stepOK3;


  // 6  寄存器依赖与指令属性
  wire dec_0_fencetso = io_inst_0_bits_inst_i == 32'h8330000f;
  wire dec_0_fencei = io_inst_0_bits_inst_i == 32'h100f;
  wire dec_0_wfi = io_inst_0_bits_inst_i == 32'h10500073;
  wire dec_0_mret = io_inst_0_bits_inst_i == 32'h30200073;
  wire dec_0_mpause = io_inst_0_bits_inst_i == 32'h8000073;
  wire dec_0_ecall = io_inst_0_bits_inst_i == 32'h73;
  wire dec_0_ebreak = io_inst_0_bits_inst_i == 32'h100073;
  wire dec_0_remu = regCode[0] == 17'h7b3;
  wire dec_0_rem = regCode[0] == 17'h733;
  wire dec_0_divu = regCode[0] == 17'h6b3;
  wire dec_0_div = regCode[0] == 17'h633;
  wire dec_0_fence = {io_inst_0_bits_inst_i[31:28], io_inst_0_bits_inst_i[19:0]} == 24'hf;
  wire [8:0] shortCode0 = {io_inst_0_bits_inst_i[13:12], io_inst_0_bits_inst_i[6:0]};
  wire dec_0_csrrc = shortCode0 == 9'h1f3;
  wire dec_0_csrrs = shortCode0 == 9'h173;
  wire dec_0_csrrw = shortCode0 == 9'hf3;
  wire dec_float_load_store_rm_valid = io_inst_0_bits_inst_i[14:12] == 3'h2 | io_inst_0_bits_inst_i[14:12]
      == 3'h1;
  wire _decodedInsts_float_raw_opcode_T_4 = io_inst_0_bits_inst_i[6:2] == 5'h9;
  wire _decodedInsts_float_raw_opcode_T_6 = io_inst_0_bits_inst_i[6:2] == 5'h14;
  wire _decodedInsts_float_raw_opcode_T_8 = io_inst_0_bits_inst_i[6:2] == 5'h10;
  wire _decodedInsts_float_raw_opcode_T_10 = io_inst_0_bits_inst_i[6:2] == 5'h11;
  wire _decodedInsts_float_raw_opcode_T_12 = io_inst_0_bits_inst_i[6:2] == 5'h12;
  wire _decodedInsts_float_raw_opcode_T_14 = io_inst_0_bits_inst_i[6:2] == 5'h13;
  wire [2:0] dec_float_bits_opcode = _decodedInsts_float_raw_opcode_T_14 ? 3'h5 :
      _decodedInsts_float_raw_opcode_T_12 ? 3'h6 : _decodedInsts_float_raw_opcode_T_10 ? 3'h4 :
      _decodedInsts_float_raw_opcode_T_8 ? 3'h3 : _decodedInsts_float_raw_opcode_T_6 ? 3'h2 : {2'h0,
      _decodedInsts_float_raw_opcode_T_4 & dec_float_load_store_rm_valid};
  wire dec_float_opcode_valid = (&(io_inst_0_bits_inst_i[1:0])) & (_decodedInsts_float_raw_opcode_T_14 |
      _decodedInsts_float_raw_opcode_T_12 | _decodedInsts_float_raw_opcode_T_10 |
      _decodedInsts_float_raw_opcode_T_8 | _decodedInsts_float_raw_opcode_T_6 |
      (_decodedInsts_float_raw_opcode_T_4 | io_inst_0_bits_inst_i[6:2] == 5'h1) &
      dec_float_load_store_rm_valid);
  wire dec_float_is_opfp = dec_float_opcode_valid & dec_float_bits_opcode == 3'h2;
  wire _decodedInsts_float_uses_rs2_T_19 = io_inst_0_bits_inst_i[31:27] == 5'h8;
  wire dec_float_fcvt_s_bf16 = dec_float_is_opfp & _decodedInsts_float_uses_rs2_T_19 &
      io_inst_0_bits_inst_i[24:20] == 5'h6 & ~(|(io_inst_0_bits_inst_i[26:25]));
  wire _decodedInsts_float_fmv_h_T_6 = io_inst_0_bits_inst_i[26:25] == 2'h2;
  wire dec_float_fcvt_bf16_s = dec_float_is_opfp & _decodedInsts_float_uses_rs2_T_19 &
      io_inst_0_bits_inst_i[24:20] == 5'h8 & _decodedInsts_float_fmv_h_T_6;
  wire _decodedInsts_float_uses_rs2_T_13 = io_inst_0_bits_inst_i[31:27] == 5'h1e;
  wire _decodedInsts_float_uses_rs2_T_9 = io_inst_0_bits_inst_i[31:27] == 5'h1c;
  wire dec_float_fcvt_int_rs2_valid = io_inst_0_bits_inst_i[24:21] == 4'h0;
  wire _decodedInsts_float_opfp_fp32_valid_T_8 = io_inst_0_bits_inst_i[14:12] < 3'h3;
  wire _decodedInsts_float_opfp_fp32_valid_T_6 = io_inst_0_bits_inst_i[14:12] < 3'h2;
  wire _decodedInsts_float_uses_rs2_T_17 = io_inst_0_bits_inst_i[31:27] == 5'hb;
  wire _decodedInsts_float_uses_rs2_T_11 = io_inst_0_bits_inst_i[31:27] == 5'h18;
  wire _decodedInsts_float_scalar_rd_T_2 = io_inst_0_bits_inst_i[31:27] == 5'h14;
  wire _decodedInsts_float_uses_rs2_T_15 = io_inst_0_bits_inst_i[31:27] == 5'h1a;
  wire _decodedInsts_float_uses_rs2_T_1 = dec_float_bits_opcode == 3'h3;
  wire _decodedInsts_float_uses_rs2_T_2 = dec_float_bits_opcode == 3'h4;
  wire _decodedInsts_float_uses_rs2_T_4 = dec_float_bits_opcode == 3'h6;
  wire _decodedInsts_float_uses_rs2_T_3 = dec_float_bits_opcode == 3'h5;
  wire dec_float_scalar_rd = (_decodedInsts_float_uses_rs2_T_11 | _decodedInsts_float_uses_rs2_T_9 |
      _decodedInsts_float_scalar_rd_T_2) & dec_float_is_opfp;
  wire dec_float_scalar_rs1 = (_decodedInsts_float_uses_rs2_T_15 | _decodedInsts_float_uses_rs2_T_13) &
      dec_float_is_opfp;
  wire [3:0] _decodedInsts_float_uses_rs3_T_4 = {_decodedInsts_float_uses_rs2_T_4,
      _decodedInsts_float_uses_rs2_T_3, _decodedInsts_float_uses_rs2_T_2,
      _decodedInsts_float_uses_rs2_T_1};
  wire _decodedInsts_float_T_1 = dec_float_bits_opcode == 3'h1;
  wire dec_float_uses_rs2 = (|{_decodedInsts_float_uses_rs2_T_4, _decodedInsts_float_uses_rs2_T_3,
      _decodedInsts_float_uses_rs2_T_2, _decodedInsts_float_uses_rs2_T_1, _decodedInsts_float_T_1}) |
      dec_float_is_opfp & ~(_decodedInsts_float_uses_rs2_T_19 | _decodedInsts_float_uses_rs2_T_17 |
      _decodedInsts_float_uses_rs2_T_15 | _decodedInsts_float_uses_rs2_T_13 |
      _decodedInsts_float_uses_rs2_T_11 | _decodedInsts_float_uses_rs2_T_9) & io_inst_0_bits_inst_i[31:27]
      != 5'h1c;
  wire _decodedInsts_float_T = dec_float_bits_opcode == 3'h0;
  wire dec_float_float_rs1 = {_decodedInsts_float_T, _decodedInsts_float_T_1} == 2'h0 &
      ~dec_float_scalar_rs1;
  wire dec_floatValid = dec_float_opcode_valid & ((|{_decodedInsts_float_T_1, _decodedInsts_float_T}) |
      dec_float_opcode_valid & (|{_decodedInsts_float_uses_rs2_T_3, _decodedInsts_float_uses_rs2_T_4,
      _decodedInsts_float_uses_rs2_T_2, _decodedInsts_float_uses_rs2_T_1}) &
      ~(|(io_inst_0_bits_inst_i[26:25])) | dec_float_is_opfp & ~(|(io_inst_0_bits_inst_i[26:25])) &
      (_decodedInsts_float_uses_rs2_T_13 ? ~(|(io_inst_0_bits_inst_i[24:20])) &
      ~(|(io_inst_0_bits_inst_i[14:12])) : _decodedInsts_float_uses_rs2_T_15 ?
      dec_float_fcvt_int_rs2_valid : _decodedInsts_float_scalar_rd_T_2 ?
      _decodedInsts_float_opfp_fp32_valid_T_8 : _decodedInsts_float_uses_rs2_T_9 ?
      ~(|(io_inst_0_bits_inst_i[24:20])) & _decodedInsts_float_opfp_fp32_valid_T_6 :
      _decodedInsts_float_uses_rs2_T_11 ? dec_float_fcvt_int_rs2_valid : io_inst_0_bits_inst_i[31:27] ==
      (5'h5) ? _decodedInsts_float_opfp_fp32_valid_T_6 : io_inst_0_bits_inst_i[31:27] == (5'h4) ?
      _decodedInsts_float_opfp_fp32_valid_T_8 : _decodedInsts_float_uses_rs2_T_17 ?
      ~(|(io_inst_0_bits_inst_i[24:20])) : io_inst_0_bits_inst_i[31:27] == 5'h3 | io_inst_0_bits_inst_i[31:27]
      == 5'h2 | io_inst_0_bits_inst_i[31:27] == 5'h1 | io_inst_0_bits_inst_i[31:27] == 5'h0) |
      dec_float_fcvt_s_bf16 | dec_float_fcvt_bf16_s | dec_float_is_opfp &
      (_decodedInsts_float_uses_rs2_T_13 | _decodedInsts_float_uses_rs2_T_9) &
      ~(|(io_inst_0_bits_inst_i[24:20])) & _decodedInsts_float_fmv_h_T_6 &
      ~(|(io_inst_0_bits_inst_i[14:12]))) & (~((|{dec_float_bits_opcode == 3'h5, dec_float_bits_opcode ==
      3'h6, dec_float_bits_opcode == 3'h4, dec_float_bits_opcode == 3'h3}) | dec_float_bits_opcode ==
      3'h2 & (io_inst_0_bits_inst_i[31:27] == 5'h0 | io_inst_0_bits_inst_i[31:27] == 5'h1 |
      io_inst_0_bits_inst_i[31:27] == 5'h2 | io_inst_0_bits_inst_i[31:27] == 5'h3 |
      io_inst_0_bits_inst_i[31:27] == 5'hb | io_inst_0_bits_inst_i[31:27] == 5'h8 |
      io_inst_0_bits_inst_i[31:27] == 5'h18 | io_inst_0_bits_inst_i[31:27] == 5'h1a)) |
      io_inst_0_bits_inst_i[14:12] < 3'h5 | (&(io_inst_0_bits_inst_i[14:12])) & io_csrFrm_i < 3'h5);
  wire _bru_defaultSel_T = is_jal[0] | is_jalr[0];
  wire isJump_0 = _bru_defaultSel_T | dec_0_ecall | dec_0_mpause | dec_0_mret | _slot0Interlock_T_208 |
      dec_0_wfi;
  wire isJump_1 = is_jal[1] | is_jalr[1];
  wire isJump_2 = is_jal[2] | is_jalr[2];
  wire jumped_2 = isJump_0 | isJump_1;
  wire isBranch_0 = io_rs2Read_valid_1[0] | is_blt[0] | is_bge[0] | is_bltu[0] | is_bgeu[0];
  wire isBranch_1 = io_rs2Read_valid_1[1] | is_blt[1] | is_bge[1] | is_bltu[1] | is_bgeu[1];
  wire isBranch_2 = io_rs2Read_valid_1[2] | is_blt[2] | is_bge[2] | is_bltu[2] | is_bgeu[2];
  wire branched_2 = isBranch_0 | isBranch_1;
  wire _writesFloatRd_T = dec_floatValid & dec_float_scalar_rd;
  wire [30:0] rdScoreboard_rdOneHot = ~lane_vectorValid[0] & ~(io_rs2Read_valid_32[0] | is_sw[0]) &
      ~(io_rs2Read_valid_1[0] | is_blt[0] | is_bge[0] | is_bltu[0] | is_bgeu[0]) & ~dec_floatValid |
      _writesFloatRd_T | lane_vectorValid[0] & (lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_0_bits_inst_i[11:7]))) & ~(lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:29] == 3'h4 & io_inst_0_bits_inst_i[27:25] == 3'h4 &
      io_inst_0_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_0_bits_inst_i[19:17])) &
      ~(|(io_inst_0_bits_inst_i[11:7]))) | lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h2 &
      io_inst_0_bits_inst_i[31:26] == 6'h10) ? lane_rdScoreboard_rdOneHot_1[0][31:1] : 31'h0;
  wire [31:0] rdScoreboard_0 = {rdScoreboard_rdOneHot, 1'h0};
  wire [30:0] rdScoreboard_rdOneHot_1 = ~lane_vectorValid[1] & ~(io_rs2Read_valid_32[1] | is_sw[1]) &
      ~(io_rs2Read_valid_1[1] | is_blt[1] | is_bge[1] | is_bltu[1] | is_bgeu[1]) | lane_vectorValid[1] &
      (lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) & ~(lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_1_bits_inst_i[11:7]))) & ~(lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:29] == 3'h4 & io_inst_1_bits_inst_i[27:25] == 3'h4 &
      io_inst_1_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_1_bits_inst_i[19:17])) &
      ~(|(io_inst_1_bits_inst_i[11:7]))) | lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h2 &
      io_inst_1_bits_inst_i[31:26] == 6'h10) ? lane_rdScoreboard_rdOneHot_1[1][31:1] : 31'h0;
  wire [30:0] rdScoreboard_rdOneHot_2 = ~lane_vectorValid[2] & ~(io_rs2Read_valid_32[2] | is_sw[2]) &
      ~(io_rs2Read_valid_1[2] | is_blt[2] | is_bge[2] | is_bltu[2] | is_bgeu[2]) | lane_vectorValid[2] &
      (lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) & ~(lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_2_bits_inst_i[11:7]))) & ~(lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:29] == 3'h4 & io_inst_2_bits_inst_i[27:25] == 3'h4 &
      io_inst_2_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_2_bits_inst_i[19:17])) &
      ~(|(io_inst_2_bits_inst_i[11:7]))) | lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h2 &
      io_inst_2_bits_inst_i[31:26] == 6'h10) ? lane_rdScoreboard_rdOneHot_1[2][31:1] : 31'h0;
  wire [31:0] scoreboardScan_2 = rdScoreboard_0 | {rdScoreboard_rdOneHot_1, 1'h0};
  wire [31:0] scoreboardScan_3 = scoreboardScan_2 | {rdScoreboard_rdOneHot_2, 1'h0};
  wire [31:0] comb_1 = rdScoreboard_0 | io_scoreboard_comb_i;
  wire [31:0] comb_2 = scoreboardScan_2 | io_scoreboard_comb_i;
  wire [31:0] comb_3 = scoreboardScan_3 | io_scoreboard_comb_i;
  wire _rdMark_flt_valid_T_4 = dec_float_bits_opcode == 3'h0;
  wire _io_float_valid_T_3 = dec_float_bits_opcode == 3'h1;
  wire _io_rs2Set_0_valid_T_1 = dec_0_csrrw | dec_0_csrrs;
  wire _io_rs2Read_0_valid_T_47 = dec_0_div | dec_0_divu;
  wire _io_rs1Read_0_valid_T_75 = dec_floatValid & dec_float_scalar_rs1;
  wire [63:0] integerBusy = {(((is_jalr[0] | rdMark_valid_5[0] | is_lw[0] | is_lbu[0] | is_lhu[0] |
      io_rs2Read_valid_32[0] | is_sw[0] | dec_floatValid & _rdMark_flt_valid_T_4 | dec_floatValid &
      _io_float_valid_T_3 | lane_vectorValid[0] & (|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]})) &
      (|(io_inst_0_bits_inst_i[19:15])) ? 32'h1 << rs1Index[0] : 32'h0) | ((rdMark_valid_5[0] | is_lw[0] |
      is_lbu[0] | is_lhu[0] | io_rs2Read_valid_32[0] | is_sw[0] | dec_floatValid & _rdMark_flt_valid_T_4
      | dec_floatValid & _io_float_valid_T_3 | lane_vectorValid[0] & (|{io_vmeVsDirty_44[0],
      io_vmeVsDirty_56[0]})) & (io_rs2Read_valid_1[0] | is_blt[0] | is_bge[0] | is_bltu[0] | is_bgeu[0]
      | io_rs2Read_valid_6[0] | is_slt[0] | is_sltu[0] | is_xor[0] | is_or[0] | is_and[0] | is_xnor[0] |
      is_orn[0] | is_andn[0] | is_sll[0] | is_srl[0] | is_sra[0] | io_rs2Read_valid_24[0] | is_max[0] |
      is_maxu[0] | is_rol[0] | is_ror[0] | io_rs2Read_valid_32[0] | is_sw[0] | (_io_rs2Set_0_valid_T_1 |
      dec_0_csrrc) & ~(io_inst_0_bits_inst_i[14]) | io_rs2Read_valid_42[0] | is_mulhsu[0] | is_mulhu[0] |
      _io_rs2Read_0_valid_T_47 | dec_0_rem | dec_0_remu | lane_vectorValid[0] & ((|{io_vmeVsDirty_44[0],
      io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[27:26] == 2'h2 | (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h40 | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_0_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[0],
      io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7])))) & (|(io_inst_0_bits_inst_i[24:20])) ? 32'h1 << rs2Index[0] :
      32'h0)) & io_scoreboard_regd_i, (((io_rs2Read_valid_1[0] | is_blt[0] | is_bge[0] | is_bltu[0] |
      is_bgeu[0] | io_rs2Read_valid_6[0] | is_slt[0] | is_sltu[0] | is_xor[0] | is_or[0] | is_and[0] |
      is_xnor[0] | is_orn[0] | is_andn[0] | is_sll[0] | is_srl[0] | is_sra[0] | io_rs2Set_valid_6[0] |
      is_sltiu[0] | is_xori[0] | is_ori[0] | is_andi[0] | is_slli[0] | is_srli[0] | is_srai[0] |
      is_rori[0] | io_rs2Set_valid_21[0] | is_cpop[0] | is_sextb[0] | is_sexth[0] | is_zexth[0] |
      is_orcb[0] | is_rev8[0] | io_rs2Read_valid_24[0] | is_max[0] | is_maxu[0] | is_rol[0] | is_ror[0]
      | _io_rs2Set_0_valid_T_1 | dec_0_csrrc | io_rs2Read_valid_42[0] | is_mulhsu[0] | is_mulhu[0] |
      _io_rs2Read_0_valid_T_47 | dec_0_rem | dec_0_remu | is_jalr[0] | _io_rs1Read_0_valid_T_75 |
      lane_vectorValid[0] & ((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) | io_inst_0_bits_inst_i[14:12]
      == 3'h4 | io_inst_0_bits_inst_i[14:12] == 3'h6 | (&(io_inst_0_bits_inst_i[14:12])) &
      ~(&(io_inst_0_bits_inst_i[31:30])) & ~(lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:29] == 3'h4 & io_inst_0_bits_inst_i[27:25] == 3'h4 &
      io_inst_0_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_0_bits_inst_i[19:17])) &
      ~(|(io_inst_0_bits_inst_i[11:7]))) | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_0_bits_inst_i[11:7])) | lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h44 &
      ~(|(io_inst_0_bits_inst_i[24:20])) | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h44 & io_inst_0_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h44 & io_inst_0_bits_inst_i[24:20]
      == 5'h2)) & (|(io_inst_0_bits_inst_i[19:15])) ? 32'h1 << rs1Index[0] : 32'h0) |
      ((io_rs2Read_valid_1[0] | is_blt[0] | is_bge[0] | is_bltu[0] | is_bgeu[0] | io_rs2Read_valid_6[0]
      | is_slt[0] | is_sltu[0] | is_xor[0] | is_or[0] | is_and[0] | is_xnor[0] | is_orn[0] | is_andn[0]
      | is_sll[0] | is_srl[0] | is_sra[0] | io_rs2Read_valid_24[0] | is_max[0] | is_maxu[0] | is_rol[0]
      | is_ror[0] | io_rs2Read_valid_32[0] | is_sw[0] | (_io_rs2Set_0_valid_T_1 | dec_0_csrrc) &
      ~(io_inst_0_bits_inst_i[14]) | io_rs2Read_valid_42[0] | is_mulhsu[0] | is_mulhu[0] |
      _io_rs2Read_0_valid_T_47 | dec_0_rem | dec_0_remu | lane_vectorValid[0] & ((|{io_vmeVsDirty_44[0],
      io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[27:26] == 2'h2 | (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h40 | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_0_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[0],
      io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7])))) & (|(io_inst_0_bits_inst_i[24:20])) ? 32'h1 << rs2Index[0] :
      32'h0)) & io_scoreboard_comb_i};
  wire [31:0] floatRdScoreboard_0 = dec_floatValid & ~_writesFloatRd_T | lane_vectorValid[0] &
      lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h1 & io_inst_0_bits_inst_i[31:26] == (6'h10) ?
      32'h1 << rdIndex[0] : 32'h0;
  wire [31:0] floatRdScoreboard_1 = lane_vectorValid[1] & lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12]
      == 3'h1 & io_inst_1_bits_inst_i[31:26] == (6'h10) ? 32'h1 << rdIndex[1] : 32'h0;
  wire [31:0] floatRdScoreboard_2 = lane_vectorValid[2] & lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12]
      == 3'h1 & io_inst_2_bits_inst_i[31:26] == (6'h10) ? 32'h1 << rdIndex[2] : 32'h0;
  wire [31:0] floatScoreboardScan_2 = floatRdScoreboard_0 | floatRdScoreboard_1;
  wire [31:0] fcomb_1 = floatRdScoreboard_0 | io_fscoreboard_i;
  wire [31:0] fcomb_2 = floatScoreboardScan_2 | io_fscoreboard_i;
  wire [31:0] fcomb_3 = floatScoreboardScan_2 | floatRdScoreboard_2 | io_fscoreboard_i;
  wire rvvVstartCleared_2 = lane_vectorValid[0] | lane_vectorValid[1];
  wire rvvVstartCleared_3 = rvvVstartCleared_2 | lane_vectorValid[2];
  wire [4:0] signedLmul = {{2{io_rvvState_bits_lmul_orig_i[2]}}, io_rvvState_bits_lmul_orig_i};
  wire [4:0] sewExtended = {3'h0, io_rvvState_bits_sew_i[1:0]};
  wire matrixLegal = ~(lane_vectorValid[0] & (((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) &
      io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_44[0] | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25]
      & (&(io_inst_0_bits_inst_i[24:20])) | lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h3c &
      io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12])) | io_inst_0_bits_inst_i[14:12] == 3'h1)
      | (|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_0_bits_inst_i[14:12])) & ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_56[0] |
      lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] &
      (~(|(io_inst_0_bits_inst_i[14:12])) | io_inst_0_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25]
      & io_inst_0_bits_inst_i[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst_i[19:15])) | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h17 & io_inst_0_bits_inst_i[25]
      & ~(|(io_inst_0_bits_inst_i[11:7])) | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h44 & io_inst_0_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h44 & io_inst_0_bits_inst_i[24:20]
      == 5'h2) & (vtypeMtwidenInFlight | ~(|io_rvvState_bits_mtwiden_i)) | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12]))
      | io_inst_0_bits_inst_i[14:12] == 3'h1) & io_inst_0_bits_inst_i[14:12] == 3'h1 & csrInFlight |
      ~(~(lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] &
      (~(|(io_inst_0_bits_inst_i[14:12])) | io_inst_0_bits_inst_i[14:12] == 3'h1)) |
      io_inst_0_bits_inst_i[9:8] == 2'h0 & ((|(io_inst_0_bits_inst_i[14:12])) ?
      _rvvDynamicInterlock_isVtxmmLegal_fpAllowed_T_6 & (_rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_36 &
      _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_37 & _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_39 &
      ~io_rvvState_bits_altfmt_i & io_inst_0_bits_inst_i[16:15] == 2'h0 & io_inst_0_bits_inst_i[21:20] == 2'h0
      | _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51 & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52 &
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54 & io_rvvState_bits_altfmt_i &
      ~(io_inst_0_bits_inst_i[17]) & ~(io_inst_0_bits_inst_i[15]) & ~(io_inst_0_bits_inst_i[22]) &
      ~(io_inst_0_bits_inst_i[20])) : _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_30 &
      _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_31 & (&io_rvvState_bits_mtwiden_i) &
      io_inst_0_bits_inst_i[17:16] == 2'h0 & io_inst_0_bits_inst_i[22:21] == 2'h0 |
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51 & _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52 &
      _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54 & ~(io_inst_0_bits_inst_i[17]) &
      ~(io_inst_0_bits_inst_i[15]) & ~(io_inst_0_bits_inst_i[22]) & ~(io_inst_0_bits_inst_i[20]))))) &
      ~(lane_vectorValid[0] & (|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) & io_rvvState_valid_i &
      ~((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) & ~(io_inst_0_bits_inst_i[28]) &
      ~(|(io_inst_0_bits_inst_i[27:26])) & io_inst_0_bits_inst_i[24:20] == 5'h8 | ((|{io_vmeVsDirty_44[0],
      io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) ? ~io_rvvState_bits_vill_i & (|io_rvvState_bits_mtwiden_i) :
      ((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) & ~(io_inst_0_bits_inst_i[28]) &
      ~(|(io_inst_0_bits_inst_i[27:26])) & io_inst_0_bits_inst_i[24:20] == 5'hb |
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3) > -5'sh3 &
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3) < 5'sh4 &
      rvvDynamicInterlock_isLsuLegal_totalRegs < 9'h9 & {5'h0, io_inst_0_bits_inst_i[11:7]} + {1'h0,
      rvvDynamicInterlock_isLsuLegal_totalRegs} < 10'h21 & (io_inst_0_bits_inst_i[9:7] &
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56[2:0] - 3'h1) == 3'h0 &
      (~(io_inst_0_bits_inst_i[26]) | $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3) > -5'sh3 &
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3) < 5'sh4 & (io_inst_0_bits_inst_i[22:20] &
      _rvvDynamicInterlock_isLsuLegal_T_5[2:0] - 3'h1) == 3'h0 & ((|vector_bits_opcode[0]) ?
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[0] == _rvvDynamicInterlock_isLsuLegal_sewLog2_T_1
      | rvvDynamicInterlock_isLsuLegal_segNoOverlap : (|(io_inst_0_bits_inst_i[31:29])) ?
      rvvDynamicInterlock_isLsuLegal_segNoOverlap :
      $signed(lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[0]) >
      $signed(_rvvDynamicInterlock_isLsuLegal_sewLog2_T_1) ?
      (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[0] & {2'h3,
      ~(_rvvDynamicInterlock_isLsuLegal_T_5[2:0] - 3'h1)})) | (io_inst_0_bits_inst_i[9:7] &
      _rvvDynamicInterlock_isLsuLegal_T_5[2:0] - 3'h1) == 3'h0 :
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[0] + 5'h1 ==
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_1 ? (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[0]
      & {2'h3, ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56[2:0] - 3'h1)})) |
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3) > -5'sh1 & (io_inst_0_bits_inst_i[22:20] &
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56[2:0] - 3'h1) ==
      _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_46[2:0] :
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[0] + 5'h2 !=
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_1 | (|(rvvDynamicInterlock_isLsuLegal_idxOverlapOk_55[0]
      & {2'h3, ~(_rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56[2:0] - 3'h1)})) |
      rvvDynamicInterlock_isLsuLegal_shiftData == 2'h2 & (&(io_inst_0_bits_inst_i[21:20])) |
      (&rvvDynamicInterlock_isLsuLegal_shiftData) & io_inst_0_bits_inst_i[22:20] == 3'h6))) &
      ~io_rvvState_bits_vill_i)));
  wire isLsu_0 = rdMark_valid_5[0] | is_lw[0] | is_lbu[0] | is_lhu[0] | io_rs2Read_valid_32[0] |
      is_sw[0] | dec_floatValid & _rdMark_flt_valid_T_4 | dec_floatValid & _io_float_valid_T_3 |
      lane_vectorValid[0] & (|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]});
  wire [3:0] _isLsuCount_T_1 = {3'h0, isLsu_0} + {3'h0, rdMark_valid_5[1] | is_lw[1] | is_lbu[1] |
      is_lhu[1] | io_rs2Read_valid_32[1] | is_sw[1] | lane_vectorValid[1] & (|{io_vmeVsDirty_44[1],
      io_vmeVsDirty_56[1]})};
  wire [3:0] _isLsuCount_T_2 = _isLsuCount_T_1 + {3'h0, rdMark_valid_5[2] | is_lw[2] | is_lbu[2] |
      is_lhu[2] | io_rs2Read_valid_32[2] | is_sw[2] | lane_vectorValid[2] & (|{io_vmeVsDirty_44[2],
      io_vmeVsDirty_56[2]})};
  wire [3:0] lsuCapacity = {1'h0, io_lsuQueueCapacity_i};
  wire coreIdle = io_scoreboard_regd_i == 32'h0 & io_fscoreboard_i == 32'h0 & io_rvvIdle_i & ~io_lsuActive_i;
  wire [3:0] _bru_T_67 = {3'h0, is_jalr[0]} | {2'h0, is_beq[0], 1'h0} | (is_bne[0] ? 4'h3 : 4'h0) |
      {1'h0, is_blt[0], 2'h0} | (is_bge[0] ? 4'h5 : 4'h0) | (is_bltu[0] ? 4'h6 : 4'h0) | (is_bgeu[0] ?
      4'h7 : 4'h0) | {dec_0_ebreak, 3'h0} | (dec_0_ecall ? 4'h9 : 4'h0) | (dec_0_mpause ? 4'ha : 4'h0) |
      (dec_0_mret ? 4'hb : 4'h0) | (dec_0_wfi ? 4'hc : 4'h0);
  wire _io_bru_0_valid_T = issue0 & (is_jal[0] | is_jalr[0] | is_beq[0] | is_bne[0] | is_blt[0] |
      is_bge[0] | is_bltu[0] | is_bgeu[0] | dec_0_ebreak | dec_0_ecall | dec_0_mpause | dec_0_mret |
      dec_0_wfi);
  wire jalFault = _io_bru_0_valid_T & _bru_T_67 == 4'h0 & (|(bru_target_2[0][1:0])) & ~io_branchTaken_i;
  wire jalrFault = _io_bru_0_valid_T & _bru_T_67 == 4'h1 & io_jalrTarget_0_data_i[1] & ~io_branchTaken_i;
  wire _lsu_T_159 = dec_floatValid & _rdMark_flt_valid_T_4 | dec_floatValid & _io_float_valid_T_3;
  wire [1:0] _csr_T_17 = {1'h0, dec_0_csrrs} | {dec_0_csrrc, 1'h0};
  wire csr_valid = dec_0_csrrw | dec_0_csrrs | dec_0_csrrc;
  wire csr_op_valid = (io_inst_0_bits_inst_i[31:20] == 12'h0 | io_inst_0_bits_inst_i[31:20] == 12'h1 |
      io_inst_0_bits_inst_i[31:20] == 12'h2 | io_inst_0_bits_inst_i[31:20] == 12'h3 |
      io_inst_0_bits_inst_i[31:20] == 12'h8 | io_inst_0_bits_inst_i[31:20] == 12'h9 |
      io_inst_0_bits_inst_i[31:20] == 12'ha | io_inst_0_bits_inst_i[31:20] == 12'h300 |
      io_inst_0_bits_inst_i[31:20] == 12'h301 | io_inst_0_bits_inst_i[31:20] == 12'h304 |
      io_inst_0_bits_inst_i[31:20] == 12'h305 | io_inst_0_bits_inst_i[31:20] == 12'h310 |
      io_inst_0_bits_inst_i[31:20] == 12'h340 | io_inst_0_bits_inst_i[31:20] == 12'h341 |
      io_inst_0_bits_inst_i[31:20] == 12'h342 | io_inst_0_bits_inst_i[31:20] == 12'h343 |
      io_inst_0_bits_inst_i[31:20] == 12'h344 | io_inst_0_bits_inst_i[31:20] == 12'h7a0 |
      io_inst_0_bits_inst_i[31:20] == 12'h7a1 | io_inst_0_bits_inst_i[31:20] == 12'h7a2 |
      io_inst_0_bits_inst_i[31:20] == 12'h7a4 | io_inst_0_bits_inst_i[31:20] == 12'h7b0 |
      io_inst_0_bits_inst_i[31:20] == 12'h7b1 | io_inst_0_bits_inst_i[31:20] == 12'h7b2 |
      io_inst_0_bits_inst_i[31:20] == 12'h7b3 | io_inst_0_bits_inst_i[31:20] == 12'h7c0 |
      io_inst_0_bits_inst_i[31:20] == 12'h7c1 | io_inst_0_bits_inst_i[31:20] == 12'h7c2 |
      io_inst_0_bits_inst_i[31:20] == 12'h7c3 | io_inst_0_bits_inst_i[31:20] == 12'h7c4 |
      io_inst_0_bits_inst_i[31:20] == 12'h7c5 | io_inst_0_bits_inst_i[31:20] == 12'h7c6 |
      io_inst_0_bits_inst_i[31:20] == 12'h7c7 | io_inst_0_bits_inst_i[31:20] == 12'h7e0 |
      io_inst_0_bits_inst_i[31:20] == 12'h7e1 | io_inst_0_bits_inst_i[31:20] == 12'hb00 |
      io_inst_0_bits_inst_i[31:20] == 12'hb02 | io_inst_0_bits_inst_i[31:20] == 12'hb80 |
      io_inst_0_bits_inst_i[31:20] == 12'hb82 | io_inst_0_bits_inst_i[31:20] == 12'hc20 |
      io_inst_0_bits_inst_i[31:20] == 12'hc21 | io_inst_0_bits_inst_i[31:20] == 12'hc22 |
      io_inst_0_bits_inst_i[31:20] == 12'hc23 | io_inst_0_bits_inst_i[31:20] == 12'hf11 |
      io_inst_0_bits_inst_i[31:20] == 12'hf12 | io_inst_0_bits_inst_i[31:20] == 12'hf13 |
      io_inst_0_bits_inst_i[31:20] == 12'hf14 | io_inst_0_bits_inst_i[31:20] == 12'hfc0 |
      io_inst_0_bits_inst_i[31:20] == 12'hfc4 | io_inst_0_bits_inst_i[31:20] == 12'hfc8 |
      io_inst_0_bits_inst_i[31:20] == 12'hfcc | io_inst_0_bits_inst_i[31:20] == 12'hfd0 |
      io_inst_0_bits_inst_i[31:20] == 12'hfd4) & ~(~((|{_csr_T_17 == 2'h2, _csr_T_17 == 2'h1}) &
      ~(|(io_inst_0_bits_inst_i[19:15]))) & (&(io_inst_0_bits_inst_i[31:30])));
  wire [3:0] _bru_T_163 = {3'h0, is_jalr[1]} | {2'h0, is_beq[1], 1'h0} | (is_bne[1] ? 4'h3 : 4'h0) |
      {1'h0, is_blt[1], 2'h0} | (is_bge[1] ? 4'h5 : 4'h0) | (is_bltu[1] ? 4'h6 : 4'h0) | (is_bgeu[1] ?
      4'h7 : 4'h0);
  wire _io_bru_1_valid_T = issue1 & (is_jal[1] | is_jalr[1] | is_beq[1] | is_bne[1] | is_blt[1] |
      is_bge[1] | is_bltu[1] | is_bgeu[1]);
  wire jalFault_1 = _io_bru_1_valid_T & _bru_T_163[2:0] == 3'h0 & (|(bru_target_2[1][1:0])) &
      ~io_branchTaken_i;
  wire jalrFault_1 = _io_bru_1_valid_T & _bru_T_163[2:0] == 3'h1 & io_jalrTarget_1_data_i[1] &
      ~io_branchTaken_i;
  wire [3:0] _bru_T_259 = {3'h0, is_jalr[2]} | {2'h0, is_beq[2], 1'h0} | (is_bne[2] ? 4'h3 : 4'h0) |
      {1'h0, is_blt[2], 2'h0} | (is_bge[2] ? 4'h5 : 4'h0) | (is_bltu[2] ? 4'h6 : 4'h0) | (is_bgeu[2] ?
      4'h7 : 4'h0);
  wire _io_bru_2_valid_T = issue2 & (is_jal[2] | is_jalr[2] | is_beq[2] | is_bne[2] | is_blt[2] |
      is_bge[2] | is_bltu[2] | is_bgeu[2]);
  wire jalFault_2 = _io_bru_2_valid_T & _bru_T_259[2:0] == 3'h0 & (|(bru_target_2[2][1:0])) &
      ~io_branchTaken_i;
  wire jalrFault_2 = _io_bru_2_valid_T & _bru_T_259[2:0] == 3'h1 & io_jalrTarget_2_data_i[1] &
      ~io_branchTaken_i;
  wire [3:0] _bru_T_355 = {3'h0, is_jalr[3]} | {2'h0, is_beq[3], 1'h0} | (is_bne[3] ? 4'h3 : 4'h0) |
      {1'h0, is_blt[3], 2'h0} | (is_bge[3] ? 4'h5 : 4'h0) | (is_bltu[3] ? 4'h6 : 4'h0) | (is_bgeu[3] ?
      4'h7 : 4'h0);
  wire _io_bru_3_valid_T = issue3 & (is_jal[3] | is_jalr[3] | is_beq[3] | is_bne[3] | is_blt[3] |
      is_bge[3] | is_bltu[3] | is_bgeu[3]);
  wire jalFault_3 = _io_bru_3_valid_T & _bru_T_355[2:0] == 3'h0 & (|(bru_target_2[3][1:0])) &
      ~io_branchTaken_i;
  wire jalrFault_3 = _io_bru_3_valid_T & _bru_T_355[2:0] == 3'h1 & io_jalrTarget_3_data_i[1] &
      ~io_branchTaken_i;
  wire _io_rvvFault_0_T_10 = lane_vectorValid[0] & lane_vectorOp[0] & (io_inst_0_bits_inst_i[14:12] ==
      3'h2 & (io_inst_0_bits_inst_i[31:26] == 6'h31 | io_inst_0_bits_inst_i[31:26] == 6'h30 |
      io_inst_0_bits_inst_i[31:26] == 6'h17 | (io_inst_0_bits_inst_i[31:26] == (6'h14) ?
      io_inst_0_bits_inst_i[19:15] == 5'h10 | io_inst_0_bits_inst_i[19:15] == 5'h3 |
      io_inst_0_bits_inst_i[19:15] == 5'h2 | io_inst_0_bits_inst_i[19:15] == 5'h1 :
      io_inst_0_bits_inst_i[31:26] == (6'h10) ? io_inst_0_bits_inst_i[19:15] == 5'h11 |
      io_inst_0_bits_inst_i[19:15] == 5'h10 : io_inst_0_bits_inst_i[31:26] == 6'h7 |
      io_inst_0_bits_inst_i[31:26] == 6'h6 | io_inst_0_bits_inst_i[31:26] == 6'h5 |
      io_inst_0_bits_inst_i[31:26] == 6'h4 | io_inst_0_bits_inst_i[31:26] == 6'h3 |
      io_inst_0_bits_inst_i[31:26] == 6'h2 | io_inst_0_bits_inst_i[31:26] == 6'h1 |
      ~(|(io_inst_0_bits_inst_i[31:26])))) | io_inst_0_bits_inst_i[14:12] == 3'h1 &
      (io_inst_0_bits_inst_i[31:26] == 6'h7 | io_inst_0_bits_inst_i[31:26] == 6'h5 |
      io_inst_0_bits_inst_i[31:26] == 6'h3 | io_inst_0_bits_inst_i[31:26] == 6'h1) |
      ~(|(io_inst_0_bits_inst_i[14:12])) & (io_inst_0_bits_inst_i[31:26] == 6'h30 |
      io_inst_0_bits_inst_i[31:26] == 6'h31) | lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h3c &
      io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12])) | io_inst_0_bits_inst_i[14:12] == 3'h1))
      & io_rvvState_valid_i & (|io_rvvState_bits_vstart_i) | (lane_vectorValid[0] & (|{io_vmeVsDirty_44[0],
      io_vmeVsDirty_56[0]}) & ~((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) &
      ~(io_inst_0_bits_inst_i[28]) & ~(|(io_inst_0_bits_inst_i[27:26])) & io_inst_0_bits_inst_i[24:20] ==
      5'h8) | lane_vectorValid[0] & (lane_vectorOp[0] ? ~(lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12]))) & ~(lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h3 &
      io_inst_0_bits_inst_i[31:26] == 6'h27 & io_inst_0_bits_inst_i[25] & ~(|(io_inst_0_bits_inst_i[19:18])))
      | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h44 &
      io_inst_0_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h44 & io_inst_0_bits_inst_i[24:20] == 5'h2 :
      ~((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) & ~(io_inst_0_bits_inst_i[28]) &
      ~(|(io_inst_0_bits_inst_i[27:26])) & io_inst_0_bits_inst_i[24:20] == 5'h8))) & io_rvvFault_0_villIsSet
      | lane_vectorValid[0] & ((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) &
      io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_44[0] | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25]
      & (&(io_inst_0_bits_inst_i[24:20])) | lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h3c &
      io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12])) | io_inst_0_bits_inst_i[14:12] == 3'h1)
      | (|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_0_bits_inst_i[14:12])) & ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_56[0] |
      lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] &
      (~(|(io_inst_0_bits_inst_i[14:12])) | io_inst_0_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25]
      & io_inst_0_bits_inst_i[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst_i[19:15])) | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h17 & io_inst_0_bits_inst_i[25]
      & ~(|(io_inst_0_bits_inst_i[11:7])) | lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h10 &
      io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_0_bits_inst_i[19:15])) & ~(|(io_inst_0_bits_inst_i[11:7]))) & vmeMsOffInterlock_msOff |
      lane_vectorValid[0] & lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h10 &
      io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_0_bits_inst_i[19:15])) & ~(|(io_inst_0_bits_inst_i[11:7])) & io_rvvFault_0_villIsSet |
      lane_vectorValid[0] & ((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[28:25]
      == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) & ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_44[0]
      | lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h10 &
      io_inst_0_bits_inst_i[25] & (&(io_inst_0_bits_inst_i[24:20])) | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12]))
      | io_inst_0_bits_inst_i[14:12] == 3'h1) | (|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) &
      io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_56[0] | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12]))
      | io_inst_0_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h6 &
      io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_0_bits_inst_i[19:15])) | lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h6 &
      io_inst_0_bits_inst_i[31:26] == 6'h17 & io_inst_0_bits_inst_i[25] & ~(|(io_inst_0_bits_inst_i[11:7])) |
      lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h44 &
      io_inst_0_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h44 & io_inst_0_bits_inst_i[24:20] == 5'h2) & io_rvvState_valid_i &
      ~(|io_rvvState_bits_mtwiden_i) | ~rvvDynamicInterlock_0 & ~vtypeMtwidenInFlight & ~csrInFlight &
      io_rvvState_valid_i;
  wire _io_vmeFpDirty_T = accepted0 & io_inst_0_valid_i;
  wire _rdMark_valid_T_52 = vector_bits_opcode[0] == 2'h2;
  wire _rdMark_valid_T_124 = vector_bits_opcode[1] == 2'h2;
  wire _rdMark_valid_T_194 = vector_bits_opcode[2] == 2'h2;
  wire _rdMark_valid_T_264 = vector_bits_opcode[3] == 2'h2;
  wire _io_vmeFpDirty_T_18 = accepted1 & io_inst_1_valid_i;
  wire _io_vmeFpDirty_T_36 = accepted2 & io_inst_2_valid_i;
  wire _io_vmeFpDirty_T_54 = accepted3 & io_inst_3_valid_i;
  wire dirtyVsPair01 = _io_vmeFpDirty_T & (lane_vectorValid[0] & ((|{io_vmeVsDirty_44[0],
      io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_44[0] | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25]
      & (&(io_inst_0_bits_inst_i[24:20])) | lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h3c &
      io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12])) | io_inst_0_bits_inst_i[14:12] == 3'h1)
      | (|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_0_bits_inst_i[14:12])) & ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_56[0] |
      lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] &
      (~(|(io_inst_0_bits_inst_i[14:12])) | io_inst_0_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25]
      & io_inst_0_bits_inst_i[24:20] == 5'h1e & ~(|(io_inst_0_bits_inst_i[19:15])) | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[31:26] == 6'h17 & io_inst_0_bits_inst_i[25]
      & ~(|(io_inst_0_bits_inst_i[11:7])) | lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h10 &
      io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_0_bits_inst_i[19:15])) & ~(|(io_inst_0_bits_inst_i[11:7]))) | lane_vectorValid[0] &
      (lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_0_bits_inst_i[11:7])) | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h44 & ~(|(io_inst_0_bits_inst_i[24:20])) | lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h44 & io_inst_0_bits_inst_i[24:20]
      == 5'h1 | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h44
      & io_inst_0_bits_inst_i[24:20] == 5'h2 | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:29] == 3'h4 & io_inst_0_bits_inst_i[27:25] == 3'h4 &
      io_inst_0_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_0_bits_inst_i[19:17])) &
      ~(|(io_inst_0_bits_inst_i[11:7])))) | _io_vmeFpDirty_T_18 & (lane_vectorValid[1] &
      ((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) & io_inst_1_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_1_bits_inst_i[14:12])) & ~(|(io_inst_1_bits_inst_i[11:7])) & io_vmeVsDirty_44[1] |
      lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h6 & io_inst_1_bits_inst_i[31:26] == 6'h10 &
      io_inst_1_bits_inst_i[25] & (&(io_inst_1_bits_inst_i[24:20])) | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[31:26] == 6'h3c & io_inst_1_bits_inst_i[25] & (~(|(io_inst_1_bits_inst_i[14:12]))
      | io_inst_1_bits_inst_i[14:12] == 3'h1) | (|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      io_inst_1_bits_inst_i[28:25] == 4'h9 & (&(io_inst_1_bits_inst_i[14:12])) &
      ~(|(io_inst_1_bits_inst_i[11:7])) & io_vmeVsDirty_56[1] | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[31:26] == 6'h3c & io_inst_1_bits_inst_i[25] & (~(|(io_inst_1_bits_inst_i[14:12]))
      | io_inst_1_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h6 &
      io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25] & io_inst_1_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_1_bits_inst_i[19:15])) | lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h6 &
      io_inst_1_bits_inst_i[31:26] == 6'h17 & io_inst_1_bits_inst_i[25] & ~(|(io_inst_1_bits_inst_i[11:7])) |
      lane_vectorOp[1] & io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25] &
      io_inst_1_bits_inst_i[14:12] == 3'h6 & io_inst_1_bits_inst_i[24:20] == 5'h1c &
      ~(|(io_inst_1_bits_inst_i[19:15])) & ~(|(io_inst_1_bits_inst_i[11:7]))) | lane_vectorValid[1] &
      (lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_1_bits_inst_i[11:7])) | lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:25] == 7'h44 & ~(|(io_inst_1_bits_inst_i[24:20])) | lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h44 & io_inst_1_bits_inst_i[24:20]
      == 5'h1 | lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h44
      & io_inst_1_bits_inst_i[24:20] == 5'h2 | lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:29] == 3'h4 & io_inst_1_bits_inst_i[27:25] == 3'h4 &
      io_inst_1_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_1_bits_inst_i[19:17])) &
      ~(|(io_inst_1_bits_inst_i[11:7]))));
  wire dirtyVsPair23 = _io_vmeFpDirty_T_36 & (lane_vectorValid[2] & ((|{io_vmeVsDirty_44[2],
      io_vmeVsDirty_56[2]}) & io_inst_2_bits_inst_i[28:25] == 4'h9 & (&(io_inst_2_bits_inst_i[14:12])) &
      ~(|(io_inst_2_bits_inst_i[11:7])) & io_vmeVsDirty_44[2] | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25]
      & (&(io_inst_2_bits_inst_i[24:20])) | lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h3c &
      io_inst_2_bits_inst_i[25] & (~(|(io_inst_2_bits_inst_i[14:12])) | io_inst_2_bits_inst_i[14:12] == 3'h1)
      | (|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) & io_inst_2_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_2_bits_inst_i[14:12])) & ~(|(io_inst_2_bits_inst_i[11:7])) & io_vmeVsDirty_56[2] |
      lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h3c & io_inst_2_bits_inst_i[25] &
      (~(|(io_inst_2_bits_inst_i[14:12])) | io_inst_2_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25]
      & io_inst_2_bits_inst_i[24:20] == 5'h1e & ~(|(io_inst_2_bits_inst_i[19:15])) | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[31:26] == 6'h17 & io_inst_2_bits_inst_i[25]
      & ~(|(io_inst_2_bits_inst_i[11:7])) | lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h10 &
      io_inst_2_bits_inst_i[25] & io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[24:20] == 5'h1c
      & ~(|(io_inst_2_bits_inst_i[19:15])) & ~(|(io_inst_2_bits_inst_i[11:7]))) | lane_vectorValid[2] &
      (lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_2_bits_inst_i[11:7])) | lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:25] == 7'h44 & ~(|(io_inst_2_bits_inst_i[24:20])) | lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h44 & io_inst_2_bits_inst_i[24:20]
      == 5'h1 | lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h44
      & io_inst_2_bits_inst_i[24:20] == 5'h2 | lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:29] == 3'h4 & io_inst_2_bits_inst_i[27:25] == 3'h4 &
      io_inst_2_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_2_bits_inst_i[19:17])) &
      ~(|(io_inst_2_bits_inst_i[11:7])))) | _io_vmeFpDirty_T_54 & (lane_vectorValid[3] &
      ((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) & io_inst_3_bits_inst_i[28:25] == 4'h9 &
      (&(io_inst_3_bits_inst_i[14:12])) & ~(|(io_inst_3_bits_inst_i[11:7])) & io_vmeVsDirty_44[3] |
      lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h6 & io_inst_3_bits_inst_i[31:26] == 6'h10 &
      io_inst_3_bits_inst_i[25] & (&(io_inst_3_bits_inst_i[24:20])) | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[31:26] == 6'h3c & io_inst_3_bits_inst_i[25] & (~(|(io_inst_3_bits_inst_i[14:12]))
      | io_inst_3_bits_inst_i[14:12] == 3'h1) | (|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      io_inst_3_bits_inst_i[28:25] == 4'h9 & (&(io_inst_3_bits_inst_i[14:12])) &
      ~(|(io_inst_3_bits_inst_i[11:7])) & io_vmeVsDirty_56[3] | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[31:26] == 6'h3c & io_inst_3_bits_inst_i[25] & (~(|(io_inst_3_bits_inst_i[14:12]))
      | io_inst_3_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h6 &
      io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25] & io_inst_3_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_3_bits_inst_i[19:15])) | lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h6 &
      io_inst_3_bits_inst_i[31:26] == 6'h17 & io_inst_3_bits_inst_i[25] & ~(|(io_inst_3_bits_inst_i[11:7])) |
      lane_vectorOp[3] & io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25] &
      io_inst_3_bits_inst_i[14:12] == 3'h6 & io_inst_3_bits_inst_i[24:20] == 5'h1c &
      ~(|(io_inst_3_bits_inst_i[19:15])) & ~(|(io_inst_3_bits_inst_i[11:7]))) | lane_vectorValid[3] &
      (lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_3_bits_inst_i[11:7])) | lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:25] == 7'h44 & ~(|(io_inst_3_bits_inst_i[24:20])) | lane_vectorOp[3] &
      (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h44 & io_inst_3_bits_inst_i[24:20]
      == 5'h1 | lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h44
      & io_inst_3_bits_inst_i[24:20] == 5'h2 | lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:29] == 3'h4 & io_inst_3_bits_inst_i[27:25] == 3'h4 &
      io_inst_3_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_3_bits_inst_i[19:17])) &
      ~(|(io_inst_3_bits_inst_i[11:7]))));

  // 7  向量动态合法性
  wire _slot0Interlock_T_208 = dec_0_fencei | dec_0_ebreak;
  wire configInvalid_1 = ~io_rvvState_valid_i | lane_vectorValid[0] & lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12]));
  wire configInvalid_2 = configInvalid_1 | lane_vectorValid[1] & lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12]));
  wire configInvalid_3 = configInvalid_2 | lane_vectorValid[2] & lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12]));
  wire rvvConfigInterlock_ffPending_1 = io_lsuFfLoadActive_i | lane_vectorValid[0] & io_vmeVsDirty_56[0] &
      ~(io_inst_0_bits_inst_i[28]) & ~(|(io_inst_0_bits_inst_i[27:26])) & io_inst_0_bits_inst_i[24:20] ==
      5'h10;
  wire rvvConfigInterlock_ffPending_2 = rvvConfigInterlock_ffPending_1 | lane_vectorValid[1] &
      io_vmeVsDirty_56[1] & ~(io_inst_1_bits_inst_i[28]) & ~(|(io_inst_1_bits_inst_i[27:26])) &
      io_inst_1_bits_inst_i[24:20] == 5'h10;
  wire vtypeMtwidenInvalid_1 = vtypeMtwidenInFlight | (lane_vectorValid[0] & lane_changesConfig_0[0]);
  wire vtypeMtwidenInvalid_2 = vtypeMtwidenInvalid_1 | (lane_vectorValid[1] & lane_changesConfig_0[1]);
  wire vtypeMtwidenInvalid_3 = vtypeMtwidenInvalid_2 | (lane_vectorValid[2] & lane_changesConfig_0[2]);
  wire _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_30 = io_rvvState_bits_sew_i == 3'h0;
  wire _rvvDynamicInterlock_isVtxmmLegal_int8Ok_T_31 = io_rvvState_bits_lmul_orig_i == 3'h0;
  wire _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_51 = io_rvvState_bits_sew_i == 3'h1;
  wire _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_52 = io_rvvState_bits_lmul_orig_i == 3'h1;
  wire _rvvDynamicInterlock_isVtxmmLegal_bf16Ok_T_54 = io_rvvState_bits_mtwiden_i == 2'h2;
  wire _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_36 = io_rvvState_bits_sew_i == 3'h2;
  wire _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_37 = io_rvvState_bits_lmul_orig_i == 3'h2;
  wire _rvvDynamicInterlock_isVtxmmLegal_fp32Ok_T_39 = io_rvvState_bits_mtwiden_i == 2'h1;
  wire _rvvDynamicInterlock_isVtxmmLegal_fpAllowed_T_6 = io_csrFrm_i < 3'h5;
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_sewLog2_T_1 = {3'h0, io_rvvState_bits_sew_i[1:0]};
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3 = signedLmul + (io_inst_0_bits_inst_i[26] ?
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_1 : lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[0])
      - sewExtended;
  wire [1:0] rvvDynamicInterlock_isLsuLegal_shiftData =
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3) < (5'sh1) ? 2'h0 :
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3) > (5'sh2) ? 2'h3 :
      _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_3[1:0];
  wire [6:0] _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56 = 7'h1 <<
      rvvDynamicInterlock_isLsuLegal_shiftData;
  wire [8:0] rvvDynamicInterlock_isLsuLegal_totalRegs = {4'h0, {2'h0, io_inst_0_bits_inst_i[31:29]} +
      5'h1} * {5'h0, _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_56[3:0]};
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3 = signedLmul +
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[0] - sewExtended;
  wire [6:0] _rvvDynamicInterlock_isLsuLegal_T_5 = 7'h1 <<
      ($signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3) < (5'sh1) ? 2'h0 :
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3) > (5'sh2) ? 2'h3 :
      _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_3[1:0]);
  wire rvvDynamicInterlock_isLsuLegal_segNoOverlap = {1'h0, io_inst_0_bits_inst_i[24:20]} + {2'h0,
      _rvvDynamicInterlock_isLsuLegal_T_5[3:0]} <= {1'h0, io_inst_0_bits_inst_i[11:7]} | {1'h0,
      io_inst_0_bits_inst_i[24:20]} >= {1'h0, io_inst_0_bits_inst_i[11:7]} +
      rvvDynamicInterlock_isLsuLegal_totalRegs[5:0];
  wire [5:0] _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_46 = 6'h1 <<
      rvvDynamicInterlock_isLsuLegal_shiftData - 2'h1;
  wire rvvDynamicInterlock_0 = ~(lane_vectorValid[0] & (lane_vectorOp[0] ? ~(lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12]))) & ~(lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h3 &
      io_inst_0_bits_inst_i[31:26] == 6'h27 & io_inst_0_bits_inst_i[25] & ~(|(io_inst_0_bits_inst_i[19:18])))
      | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h44 &
      io_inst_0_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h44 & io_inst_0_bits_inst_i[24:20] == 5'h2 :
      ~((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) & ~(io_inst_0_bits_inst_i[28]) &
      ~(|(io_inst_0_bits_inst_i[27:26])) & io_inst_0_bits_inst_i[24:20] == 5'h8)) & (vtypeMtwidenInFlight |
      io_rvvState_bits_vill_i)) & matrixLegal;
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_sewLog2_T_3 = {3'h0, io_rvvState_bits_sew_i[1:0]};
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8 = signedLmul + (io_inst_1_bits_inst_i[26] ?
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_3 : lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[1])
      - sewExtended;
  wire [1:0] rvvDynamicInterlock_isLsuLegal_shiftData_1 =
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8) < (5'sh1) ? 2'h0 :
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8) > (5'sh2) ? 2'h3 :
      _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_8[1:0];
  wire [6:0] _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135 = 7'h1 <<
      rvvDynamicInterlock_isLsuLegal_shiftData_1;
  wire [8:0] rvvDynamicInterlock_isLsuLegal_totalRegs_1 = {4'h0, {2'h0, io_inst_1_bits_inst_i[31:29]} +
      5'h1} * {5'h0, _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_135[3:0]};
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8 = signedLmul +
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[1] - sewExtended;
  wire [6:0] _rvvDynamicInterlock_isLsuLegal_T_65 = 7'h1 <<
      ($signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8) < (5'sh1) ? 2'h0 :
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8) > (5'sh2) ? 2'h3 :
      _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_8[1:0]);
  wire rvvDynamicInterlock_isLsuLegal_segNoOverlap_1 = {1'h0, io_inst_1_bits_inst_i[24:20]} + {2'h0,
      _rvvDynamicInterlock_isLsuLegal_T_65[3:0]} <= {1'h0, io_inst_1_bits_inst_i[11:7]} | {1'h0,
      io_inst_1_bits_inst_i[24:20]} >= {1'h0, io_inst_1_bits_inst_i[11:7]} +
      rvvDynamicInterlock_isLsuLegal_totalRegs_1[5:0];
  wire [5:0] _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_125 = 6'h1 <<
      rvvDynamicInterlock_isLsuLegal_shiftData_1 - 2'h1;
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_sewLog2_T_5 = {3'h0, io_rvvState_bits_sew_i[1:0]};
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13 = signedLmul + (io_inst_2_bits_inst_i[26] ?
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_5 : lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[2])
      - sewExtended;
  wire [1:0] rvvDynamicInterlock_isLsuLegal_shiftData_2 =
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13) < (5'sh1) ? 2'h0 :
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13) > (5'sh2) ? 2'h3 :
      _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_13[1:0];
  wire [6:0] _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214 = 7'h1 <<
      rvvDynamicInterlock_isLsuLegal_shiftData_2;
  wire [8:0] rvvDynamicInterlock_isLsuLegal_totalRegs_2 = {4'h0, {2'h0, io_inst_2_bits_inst_i[31:29]} +
      5'h1} * {5'h0, _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_214[3:0]};
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13 = signedLmul +
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[2] - sewExtended;
  wire [6:0] _rvvDynamicInterlock_isLsuLegal_T_125 = 7'h1 <<
      ($signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13) < (5'sh1) ? 2'h0 :
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13) > (5'sh2) ? 2'h3 :
      _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_13[1:0]);
  wire rvvDynamicInterlock_isLsuLegal_segNoOverlap_2 = {1'h0, io_inst_2_bits_inst_i[24:20]} + {2'h0,
      _rvvDynamicInterlock_isLsuLegal_T_125[3:0]} <= {1'h0, io_inst_2_bits_inst_i[11:7]} | {1'h0,
      io_inst_2_bits_inst_i[24:20]} >= {1'h0, io_inst_2_bits_inst_i[11:7]} +
      rvvDynamicInterlock_isLsuLegal_totalRegs_2[5:0];
  wire [5:0] _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_204 = 6'h1 <<
      rvvDynamicInterlock_isLsuLegal_shiftData_2 - 2'h1;
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_sewLog2_T_7 = {3'h0, io_rvvState_bits_sew_i[1:0]};
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18 = signedLmul + (io_inst_3_bits_inst_i[26] ?
      _rvvDynamicInterlock_isLsuLegal_sewLog2_T_7 : lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[3])
      - sewExtended;
  wire [1:0] rvvDynamicInterlock_isLsuLegal_shiftData_3 =
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18) < (5'sh1) ? 2'h0 :
      $signed(_rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18) > (5'sh2) ? 2'h3 :
      _rvvDynamicInterlock_isLsuLegal_emulDataLog2_T_18[1:0];
  wire [6:0] _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293 = 7'h1 <<
      rvvDynamicInterlock_isLsuLegal_shiftData_3;
  wire [8:0] rvvDynamicInterlock_isLsuLegal_totalRegs_3 = {4'h0, {2'h0, io_inst_3_bits_inst_i[31:29]} +
      5'h1} * {5'h0, _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_293[3:0]};
  wire [4:0] _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18 = signedLmul +
      lane_rvvDynamicInterlock_isLsuLegal_widthEewLog2[3] - sewExtended;
  wire [6:0] _rvvDynamicInterlock_isLsuLegal_T_185 = 7'h1 <<
      ($signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18) < (5'sh1) ? 2'h0 :
      $signed(_rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18) > (5'sh2) ? 2'h3 :
      _rvvDynamicInterlock_isLsuLegal_emulIdxLog2_T_18[1:0]);
  wire rvvDynamicInterlock_isLsuLegal_segNoOverlap_3 = {1'h0, io_inst_3_bits_inst_i[24:20]} + {2'h0,
      _rvvDynamicInterlock_isLsuLegal_T_185[3:0]} <= {1'h0, io_inst_3_bits_inst_i[11:7]} | {1'h0,
      io_inst_3_bits_inst_i[24:20]} >= {1'h0, io_inst_3_bits_inst_i[11:7]} +
      rvvDynamicInterlock_isLsuLegal_totalRegs_3[5:0];
  wire [5:0] _rvvDynamicInterlock_isLsuLegal_idxOverlapOk_T_283 = 6'h1 <<
      rvvDynamicInterlock_isLsuLegal_shiftData_3 - 2'h1;
  wire vmeMsOffInterlock_msOff = io_mstatusMs_i == 2'h0;
  wire [3:0] _rvvInterlock_isRvvCount_T_1 = {3'h0, lane_vectorValid[0]} + {3'h0, lane_vectorValid[1]};
  wire [3:0] _rvvInterlock_isRvvCount_T_2 = _rvvInterlock_isRvvCount_T_1 + {3'h0, lane_vectorValid[2]};
  wire singleStepInterlock_0 = ~io_single_step_i | coreIdle;

  // 8  执行单元选择
  wire io_alu_0_valid_0 = issue0 & (alu_213[0] | is_sub[0] | alu_215[0] | alu_216[0] | alu_217[0] |
      alu_218[0] | alu_219[0] | alu_220[0] | alu_221[0] | alu_222[0] | is_lui[0] | is_andn[0] |
      is_orn[0] | is_xnor[0] | is_clz[0] | is_ctz[0] | is_cpop[0] | is_max[0] | is_maxu[0] | is_min[0] |
      is_minu[0] | is_sextb[0] | is_sexth[0] | is_rol[0] | is_ror[0] | is_orcb[0] | is_rev8[0] |
      is_zexth[0] | is_rori[0]);
  wire io_bru_0_valid_0 = _io_bru_0_valid_T & ~(jalFault | jalrFault);
  wire io_mlu_0_valid_0 = issue0 & (is_mul[0] | is_mulh[0] | is_mulhsu[0] | is_mulhu[0]);
  wire io_dvu_0_valid_0 = issue0 & (dec_0_div | dec_0_divu | dec_0_rem | dec_0_remu);
  wire io_lsu_0_valid_0 = issue0 & (is_lb[0] | is_lh[0] | is_lw[0] | is_lbu[0] | is_lhu[0] | is_sb[0] |
      is_sh[0] | is_sw[0] | dec_0_wfi | dec_0_fencei | _lsu_T_159 | lsu_160[0] | lsu_161[0] | lsu_162[0]
      | lsu_163[0] | lsu_164[0] | lsu_165[0] | lsu_166[0] | lsu_167[0] | lane_lsu_isVmeLoad[0] |
      lane_lsu_isVmeStore[0]);
  wire io_csr_valid_0 = issue0 & csr_valid & csr_op_valid & io_float_ready_i & (io_rvvIdle_i |
      ~(io_inst_0_bits_inst_i[31:20] == 12'h9 | io_inst_0_bits_inst_i[31:20] == 12'hf |
      io_inst_0_bits_inst_i[31:20] == 12'hc23));
  wire io_rvv_0_valid_0 = issue0 & lane_vectorValid[0];
  wire io_float_valid_0 = issue0 & dec_floatValid & ~(dec_floatValid & _rdMark_flt_valid_T_4 |
      dec_floatValid & _io_float_valid_T_3);
  wire io_alu_1_valid_0 = issue1 & (alu_213[1] | is_sub[1] | alu_215[1] | alu_216[1] | alu_217[1] |
      alu_218[1] | alu_219[1] | alu_220[1] | alu_221[1] | alu_222[1] | is_lui[1] | is_andn[1] |
      is_orn[1] | is_xnor[1] | is_clz[1] | is_ctz[1] | is_cpop[1] | is_max[1] | is_maxu[1] | is_min[1] |
      is_minu[1] | is_sextb[1] | is_sexth[1] | is_rol[1] | is_ror[1] | is_orcb[1] | is_rev8[1] |
      is_zexth[1] | is_rori[1]);
  wire io_bru_1_valid_0 = _io_bru_1_valid_T & ~(jalFault_1 | jalrFault_1);
  wire io_mlu_1_valid_0 = issue1 & (is_mul[1] | is_mulh[1] | is_mulhsu[1] | is_mulhu[1]);
  wire io_lsu_1_valid_0 = issue1 & (is_lb[1] | is_lh[1] | is_lw[1] | is_lbu[1] | is_lhu[1] | is_sb[1] |
      is_sh[1] | is_sw[1] | lsu_160[1] | lsu_161[1] | lsu_162[1] | lsu_163[1] | lsu_164[1] | lsu_165[1]
      | lsu_166[1] | lsu_167[1] | lane_lsu_isVmeLoad[1] | lane_lsu_isVmeStore[1]);
  wire io_rvv_1_valid_0 = issue1 & lane_vectorValid[1];
  wire io_alu_2_valid_0 = issue2 & (alu_213[2] | is_sub[2] | alu_215[2] | alu_216[2] | alu_217[2] |
      alu_218[2] | alu_219[2] | alu_220[2] | alu_221[2] | alu_222[2] | is_lui[2] | is_andn[2] |
      is_orn[2] | is_xnor[2] | is_clz[2] | is_ctz[2] | is_cpop[2] | is_max[2] | is_maxu[2] | is_min[2] |
      is_minu[2] | is_sextb[2] | is_sexth[2] | is_rol[2] | is_ror[2] | is_orcb[2] | is_rev8[2] |
      is_zexth[2] | is_rori[2]);
  wire io_bru_2_valid_0 = _io_bru_2_valid_T & ~(jalFault_2 | jalrFault_2);
  wire io_mlu_2_valid_0 = issue2 & (is_mul[2] | is_mulh[2] | is_mulhsu[2] | is_mulhu[2]);
  wire io_lsu_2_valid_0 = issue2 & (is_lb[2] | is_lh[2] | is_lw[2] | is_lbu[2] | is_lhu[2] | is_sb[2] |
      is_sh[2] | is_sw[2] | lsu_160[2] | lsu_161[2] | lsu_162[2] | lsu_163[2] | lsu_164[2] | lsu_165[2]
      | lsu_166[2] | lsu_167[2] | lane_lsu_isVmeLoad[2] | lane_lsu_isVmeStore[2]);
  wire io_rvv_2_valid_0 = issue2 & lane_vectorValid[2];
  wire io_alu_3_valid_0 = issue3 & (alu_213[3] | is_sub[3] | alu_215[3] | alu_216[3] | alu_217[3] |
      alu_218[3] | alu_219[3] | alu_220[3] | alu_221[3] | alu_222[3] | is_lui[3] | is_andn[3] |
      is_orn[3] | is_xnor[3] | is_clz[3] | is_ctz[3] | is_cpop[3] | is_max[3] | is_maxu[3] | is_min[3] |
      is_minu[3] | is_sextb[3] | is_sexth[3] | is_rol[3] | is_ror[3] | is_orcb[3] | is_rev8[3] |
      is_zexth[3] | is_rori[3]);
  wire io_bru_3_valid_0 = _io_bru_3_valid_T & ~(jalFault_3 | jalrFault_3);
  wire io_mlu_3_valid_0 = issue3 & (is_mul[3] | is_mulh[3] | is_mulhsu[3] | is_mulhu[3]);
  wire io_lsu_3_valid_0 = issue3 & (is_lb[3] | is_lh[3] | is_lw[3] | is_lbu[3] | is_lhu[3] | is_sb[3] |
      is_sh[3] | is_sw[3] | lsu_160[3] | lsu_161[3] | lsu_162[3] | lsu_163[3] | lsu_164[3] | lsu_165[3]
      | lsu_166[3] | lsu_167[3] | lane_lsu_isVmeLoad[3] | lane_lsu_isVmeStore[3]);
  wire io_rvv_3_valid_0 = issue3 & lane_vectorValid[3];
  wire io_rvvFault_0_villIsSet = io_rvvState_valid_i & io_rvvState_bits_vill_i;

  // 9  输出 · csrFault
  assign io_csrFault_0_o = csr_valid & ~csr_op_valid & issue0;

  // 10  输出 · jalFault
  assign io_jalFault_0_o = jalFault;
  assign io_jalFault_1_o = jalFault_1;
  assign io_jalFault_2_o = jalFault_2;
  assign io_jalFault_3_o = jalFault_3;

  // 11  输出 · jalrFault
  assign io_jalrFault_0_o = jalrFault;
  assign io_jalrFault_1_o = jalrFault_1;
  assign io_jalrFault_2_o = jalrFault_2;
  assign io_jalrFault_3_o = jalrFault_3;

  // 12  输出 · undefFault
  assign io_undefFault_0_o = issue0 & {is_lui[0], is_auipc[0], is_jal[0], is_jalr[0], is_beq[0],
      is_bne[0], is_blt[0], is_bge[0], is_bltu[0], is_bgeu[0], dec_0_csrrw, dec_0_csrrs, dec_0_csrrc,
      is_lb[0], is_lh[0], is_lw[0], is_lbu[0], is_lhu[0], is_sb[0], is_sh[0], is_sw[0], dec_0_fence,
      is_addi[0], is_slti[0], is_sltiu[0], is_xori[0], is_ori[0], is_andi[0], is_slli[0], is_srli[0],
      is_srai[0], is_add[0], is_sub[0], is_slt[0], is_sltu[0], is_xor[0], is_or[0], is_and[0],
      is_sll[0], is_srl[0], is_sra[0], is_mul[0], is_mulh[0], is_mulhsu[0], is_mulhu[0], dec_0_div,
      dec_0_divu, dec_0_rem, dec_0_remu, is_andn[0], is_orn[0], is_xnor[0], is_clz[0], is_ctz[0],
      is_cpop[0], is_max[0], is_maxu[0], is_min[0], is_minu[0], is_sextb[0], is_sexth[0], is_rol[0],
      is_ror[0], is_orcb[0], is_rev8[0], is_zexth[0], is_rori[0], dec_0_ebreak, dec_0_ecall,
      dec_0_mpause, dec_0_mret, dec_0_wfi, dec_0_fencei, dec_0_fencetso, lane_vectorValid[0],
      dec_floatValid} == 76'h0;

  // 13  输出 · rvvFault
  assign io_rvvFault_0_o = ~io_halted_i & ~io_interlock_i & ~io_branchTaken_i & io_inst_0_valid_i &
      _io_rvvFault_0_T_10 & io_retirement_buffer_empty_i & (|io_retirement_buffer_nSpace_i) &
      ~io_retirement_buffer_trap_pending_i & singleStepInterlock_0;

  // 14  输出 · bruTarget
  assign io_bruTarget_0_o = bru_target_2[0];
  assign io_bruTarget_1_o = bru_target_2[1];
  assign io_bruTarget_2_o = bru_target_2[2];
  assign io_bruTarget_3_o = bru_target_2[3];

  // 15  输出 · inst
  assign io_inst_0_ready_o = accepted0;
  assign io_inst_1_ready_o = accepted1;
  assign io_inst_2_ready_o = accepted2;
  assign io_inst_3_ready_o = accepted3;

  // 16  输出 · rs1Read
  assign io_rs1Read_0_valid_o = _io_vmeFpDirty_T & (io_rs2Read_valid_1[0] | is_blt[0] | is_bge[0] |
      is_bltu[0] | is_bgeu[0] | io_rs2Read_valid_6[0] | is_slt[0] | is_sltu[0] | is_xor[0] | is_or[0] |
      is_and[0] | is_xnor[0] | is_orn[0] | is_andn[0] | is_sll[0] | is_srl[0] | is_sra[0] |
      io_rs2Set_valid_6[0] | is_sltiu[0] | is_xori[0] | is_ori[0] | is_andi[0] | is_slli[0] | is_srli[0]
      | is_srai[0] | is_rori[0] | io_rs2Set_valid_21[0] | is_cpop[0] | is_sextb[0] | is_sexth[0] |
      is_zexth[0] | is_orcb[0] | is_rev8[0] | io_rs2Read_valid_24[0] | is_max[0] | is_maxu[0] |
      is_rol[0] | is_ror[0] | _io_rs2Set_0_valid_T_1 | dec_0_csrrc | io_rs2Read_valid_42[0] |
      is_mulhsu[0] | is_mulhu[0] | _io_rs2Read_0_valid_T_47 | dec_0_rem | dec_0_remu | is_jalr[0] |
      _io_rs1Read_0_valid_T_75 | lane_vectorValid[0] & ((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) |
      io_inst_0_bits_inst_i[14:12] == 3'h4 | io_inst_0_bits_inst_i[14:12] == 3'h6 |
      (&(io_inst_0_bits_inst_i[14:12])) & ~(&(io_inst_0_bits_inst_i[31:30])) & ~(lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:29] == 3'h4 & io_inst_0_bits_inst_i[27:25]
      == 3'h4 & io_inst_0_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_0_bits_inst_i[19:17])) &
      ~(|(io_inst_0_bits_inst_i[11:7]))) | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_0_bits_inst_i[11:7])) | lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h44 &
      ~(|(io_inst_0_bits_inst_i[24:20])) | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h44 & io_inst_0_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h44 & io_inst_0_bits_inst_i[24:20]
      == 5'h2));
  assign io_rs1Read_0_addr_o = io_inst_0_bits_inst_i[0] ? io_inst_0_bits_inst_i[19:15] : {4'h0,
      io_inst_0_bits_inst_i[27]};
  assign io_rs1Read_1_valid_o = _io_vmeFpDirty_T_18 & (io_rs2Read_valid_1[1] | is_blt[1] | is_bge[1] |
      is_bltu[1] | is_bgeu[1] | io_rs2Read_valid_6[1] | is_slt[1] | is_sltu[1] | is_xor[1] | is_or[1] |
      is_and[1] | is_xnor[1] | is_orn[1] | is_andn[1] | is_sll[1] | is_srl[1] | is_sra[1] |
      io_rs2Set_valid_6[1] | is_sltiu[1] | is_xori[1] | is_ori[1] | is_andi[1] | is_slli[1] | is_srli[1]
      | is_srai[1] | is_rori[1] | io_rs2Set_valid_21[1] | is_cpop[1] | is_sextb[1] | is_sexth[1] |
      is_zexth[1] | is_orcb[1] | is_rev8[1] | io_rs2Read_valid_24[1] | is_max[1] | is_maxu[1] |
      is_rol[1] | is_ror[1] | io_rs2Read_valid_42[1] | is_mulhsu[1] | is_mulhu[1] | is_jalr[1] |
      lane_vectorValid[1] & ((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) | io_inst_1_bits_inst_i[14:12]
      == 3'h4 | io_inst_1_bits_inst_i[14:12] == 3'h6 | (&(io_inst_1_bits_inst_i[14:12])) &
      ~(&(io_inst_1_bits_inst_i[31:30])) & ~(lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:29] == 3'h4 & io_inst_1_bits_inst_i[27:25] == 3'h4 &
      io_inst_1_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_1_bits_inst_i[19:17])) &
      ~(|(io_inst_1_bits_inst_i[11:7]))) | lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_1_bits_inst_i[11:7])) | lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h44 &
      ~(|(io_inst_1_bits_inst_i[24:20])) | lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:25] == 7'h44 & io_inst_1_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h44 & io_inst_1_bits_inst_i[24:20]
      == 5'h2));
  assign io_rs1Read_1_addr_o = io_inst_1_bits_inst_i[0] ? io_inst_1_bits_inst_i[19:15] : {4'h0,
      io_inst_1_bits_inst_i[28]};
  assign io_rs1Read_2_valid_o = _io_vmeFpDirty_T_36 & (io_rs2Read_valid_1[2] | is_blt[2] | is_bge[2] |
      is_bltu[2] | is_bgeu[2] | io_rs2Read_valid_6[2] | is_slt[2] | is_sltu[2] | is_xor[2] | is_or[2] |
      is_and[2] | is_xnor[2] | is_orn[2] | is_andn[2] | is_sll[2] | is_srl[2] | is_sra[2] |
      io_rs2Set_valid_6[2] | is_sltiu[2] | is_xori[2] | is_ori[2] | is_andi[2] | is_slli[2] | is_srli[2]
      | is_srai[2] | is_rori[2] | io_rs2Set_valid_21[2] | is_cpop[2] | is_sextb[2] | is_sexth[2] |
      is_zexth[2] | is_orcb[2] | is_rev8[2] | io_rs2Read_valid_24[2] | is_max[2] | is_maxu[2] |
      is_rol[2] | is_ror[2] | io_rs2Read_valid_42[2] | is_mulhsu[2] | is_mulhu[2] | is_jalr[2] |
      lane_vectorValid[2] & ((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) | io_inst_2_bits_inst_i[14:12]
      == 3'h4 | io_inst_2_bits_inst_i[14:12] == 3'h6 | (&(io_inst_2_bits_inst_i[14:12])) &
      ~(&(io_inst_2_bits_inst_i[31:30])) & ~(lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:29] == 3'h4 & io_inst_2_bits_inst_i[27:25] == 3'h4 &
      io_inst_2_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_2_bits_inst_i[19:17])) &
      ~(|(io_inst_2_bits_inst_i[11:7]))) | lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_2_bits_inst_i[11:7])) | lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h44 &
      ~(|(io_inst_2_bits_inst_i[24:20])) | lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:25] == 7'h44 & io_inst_2_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h44 & io_inst_2_bits_inst_i[24:20]
      == 5'h2));
  assign io_rs1Read_2_addr_o = io_inst_2_bits_inst_i[0] ? io_inst_2_bits_inst_i[19:15] : {4'h0,
      io_inst_2_bits_inst_i[29]};
  assign io_rs1Read_3_valid_o = _io_vmeFpDirty_T_54 & (io_rs2Read_valid_1[3] | is_blt[3] | is_bge[3] |
      is_bltu[3] | is_bgeu[3] | io_rs2Read_valid_6[3] | is_slt[3] | is_sltu[3] | is_xor[3] | is_or[3] |
      is_and[3] | is_xnor[3] | is_orn[3] | is_andn[3] | is_sll[3] | is_srl[3] | is_sra[3] |
      io_rs2Set_valid_6[3] | is_sltiu[3] | is_xori[3] | is_ori[3] | is_andi[3] | is_slli[3] | is_srli[3]
      | is_srai[3] | is_rori[3] | io_rs2Set_valid_21[3] | is_cpop[3] | is_sextb[3] | is_sexth[3] |
      is_zexth[3] | is_orcb[3] | is_rev8[3] | io_rs2Read_valid_24[3] | is_max[3] | is_maxu[3] |
      is_rol[3] | is_ror[3] | io_rs2Read_valid_42[3] | is_mulhsu[3] | is_mulhu[3] | is_jalr[3] |
      lane_vectorValid[3] & ((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) | io_inst_3_bits_inst_i[14:12]
      == 3'h4 | io_inst_3_bits_inst_i[14:12] == 3'h6 | (&(io_inst_3_bits_inst_i[14:12])) &
      ~(&(io_inst_3_bits_inst_i[31:30])) & ~(lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:29] == 3'h4 & io_inst_3_bits_inst_i[27:25] == 3'h4 &
      io_inst_3_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_3_bits_inst_i[19:17])) &
      ~(|(io_inst_3_bits_inst_i[11:7]))) | lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_3_bits_inst_i[11:7])) | lane_vectorOp[3] &
      (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h44 &
      ~(|(io_inst_3_bits_inst_i[24:20])) | lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:25] == 7'h44 & io_inst_3_bits_inst_i[24:20] == 5'h1 | lane_vectorOp[3] &
      (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h44 & io_inst_3_bits_inst_i[24:20]
      == 5'h2));
  assign io_rs1Read_3_addr_o = io_inst_3_bits_inst_i[0] ? io_inst_3_bits_inst_i[19:15] : {4'h0,
      io_inst_3_bits_inst_i[30]};

  // 17  输出 · rs1Set
  assign io_rs1Set_0_valid_o = _io_vmeFpDirty_T & (is_auipc[0] | (_io_rs2Set_0_valid_T_1 | dec_0_csrrc) &
      io_inst_0_bits_inst_i[14]);
  assign io_rs1Set_0_value_o = _io_rs2Set_0_valid_T_1 | dec_0_csrrc ? {27'h0, io_inst_0_bits_inst_i[19:15]}
      : io_inst_0_bits_addr_i;
  assign io_rs1Set_1_valid_o = _io_vmeFpDirty_T_18 & is_auipc[1];
  assign io_rs1Set_1_value_o = io_inst_1_bits_addr_i;
  assign io_rs1Set_2_valid_o = _io_vmeFpDirty_T_36 & is_auipc[2];
  assign io_rs1Set_2_value_o = io_inst_2_bits_addr_i;
  assign io_rs1Set_3_valid_o = _io_vmeFpDirty_T_54 & is_auipc[3];
  assign io_rs1Set_3_value_o = io_inst_3_bits_addr_i;

  // 18  输出 · rs2Read
  assign io_rs2Read_0_valid_o = _io_vmeFpDirty_T & (io_rs2Read_valid_1[0] | is_blt[0] | is_bge[0] |
      is_bltu[0] | is_bgeu[0] | io_rs2Read_valid_6[0] | is_slt[0] | is_sltu[0] | is_xor[0] | is_or[0] |
      is_and[0] | is_xnor[0] | is_orn[0] | is_andn[0] | is_sll[0] | is_srl[0] | is_sra[0] |
      io_rs2Read_valid_24[0] | is_max[0] | is_maxu[0] | is_rol[0] | is_ror[0] | io_rs2Read_valid_32[0] |
      is_sw[0] | (_io_rs2Set_0_valid_T_1 | dec_0_csrrc) & ~(io_inst_0_bits_inst_i[14]) |
      io_rs2Read_valid_42[0] | is_mulhsu[0] | is_mulhu[0] | _io_rs2Read_0_valid_T_47 | dec_0_rem |
      dec_0_remu | lane_vectorValid[0] & ((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) &
      io_inst_0_bits_inst_i[27:26] == 2'h2 | (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25]
      == 7'h40 | lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] ==
      7'h42 & ~(|(io_inst_0_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) &
      io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7]))));
  assign io_rs2Read_0_addr_o = io_inst_0_bits_inst_i[24:20];
  assign io_rs2Read_1_valid_o = _io_vmeFpDirty_T_18 & (io_rs2Read_valid_1[1] | is_blt[1] | is_bge[1] |
      is_bltu[1] | is_bgeu[1] | io_rs2Read_valid_6[1] | is_slt[1] | is_sltu[1] | is_xor[1] | is_or[1] |
      is_and[1] | is_xnor[1] | is_orn[1] | is_andn[1] | is_sll[1] | is_srl[1] | is_sra[1] |
      io_rs2Read_valid_24[1] | is_max[1] | is_maxu[1] | is_rol[1] | is_ror[1] | io_rs2Read_valid_32[1] |
      is_sw[1] | io_rs2Read_valid_42[1] | is_mulhsu[1] | is_mulhu[1] | lane_vectorValid[1] &
      ((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) & io_inst_1_bits_inst_i[27:26] == 2'h2 |
      (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h40 | lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_1_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      io_inst_1_bits_inst_i[28:25] == 4'h9 & (&(io_inst_1_bits_inst_i[14:12])) &
      ~(|(io_inst_1_bits_inst_i[11:7]))));
  assign io_rs2Read_1_addr_o = io_inst_1_bits_inst_i[24:20];
  assign io_rs2Read_2_valid_o = _io_vmeFpDirty_T_36 & (io_rs2Read_valid_1[2] | is_blt[2] | is_bge[2] |
      is_bltu[2] | is_bgeu[2] | io_rs2Read_valid_6[2] | is_slt[2] | is_sltu[2] | is_xor[2] | is_or[2] |
      is_and[2] | is_xnor[2] | is_orn[2] | is_andn[2] | is_sll[2] | is_srl[2] | is_sra[2] |
      io_rs2Read_valid_24[2] | is_max[2] | is_maxu[2] | is_rol[2] | is_ror[2] | io_rs2Read_valid_32[2] |
      is_sw[2] | io_rs2Read_valid_42[2] | is_mulhsu[2] | is_mulhu[2] | lane_vectorValid[2] &
      ((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) & io_inst_2_bits_inst_i[27:26] == 2'h2 |
      (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h40 | lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_2_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) &
      io_inst_2_bits_inst_i[28:25] == 4'h9 & (&(io_inst_2_bits_inst_i[14:12])) &
      ~(|(io_inst_2_bits_inst_i[11:7]))));
  assign io_rs2Read_2_addr_o = io_inst_2_bits_inst_i[24:20];
  assign io_rs2Read_3_valid_o = _io_vmeFpDirty_T_54 & (io_rs2Read_valid_1[3] | is_blt[3] | is_bge[3] |
      is_bltu[3] | is_bgeu[3] | io_rs2Read_valid_6[3] | is_slt[3] | is_sltu[3] | is_xor[3] | is_or[3] |
      is_and[3] | is_xnor[3] | is_orn[3] | is_andn[3] | is_sll[3] | is_srl[3] | is_sra[3] |
      io_rs2Read_valid_24[3] | is_max[3] | is_maxu[3] | is_rol[3] | is_ror[3] | io_rs2Read_valid_32[3] |
      is_sw[3] | io_rs2Read_valid_42[3] | is_mulhsu[3] | is_mulhu[3] | lane_vectorValid[3] &
      ((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) & io_inst_3_bits_inst_i[27:26] == 2'h2 |
      (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h40 | lane_vectorOp[3] &
      (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_3_bits_inst_i[11:7])) | (|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      io_inst_3_bits_inst_i[28:25] == 4'h9 & (&(io_inst_3_bits_inst_i[14:12])) &
      ~(|(io_inst_3_bits_inst_i[11:7]))));
  assign io_rs2Read_3_addr_o = io_inst_3_bits_inst_i[24:20];

  // 19  输出 · rs2Set
  assign io_rs2Set_0_valid_o = _io_vmeFpDirty_T & (is_auipc[0] | (_io_rs2Set_0_valid_T_1 | dec_0_csrrc) &
      io_inst_0_bits_inst_i[14] | io_rs2Set_valid_6[0] | is_sltiu[0] | is_xori[0] | is_ori[0] | is_andi[0]
      | is_slli[0] | is_srli[0] | is_srai[0] | is_rori[0] | io_rs2Set_valid_21[0] | is_cpop[0] |
      is_sextb[0] | is_sexth[0] | is_zexth[0] | is_orcb[0] | is_rev8[0] | is_lui[0]);
  assign io_rs2Set_0_value_o = is_auipc[0] | is_lui[0] ? {io_inst_0_bits_inst_i[31:12], 12'h0} :
      {decodedInsts_d_imm12_1[0], io_inst_0_bits_inst_i[31:20]};
  assign io_rs2Set_1_valid_o = _io_vmeFpDirty_T_18 & (is_auipc[1] | io_rs2Set_valid_6[1] | is_sltiu[1] |
      is_xori[1] | is_ori[1] | is_andi[1] | is_slli[1] | is_srli[1] | is_srai[1] | is_rori[1] |
      io_rs2Set_valid_21[1] | is_cpop[1] | is_sextb[1] | is_sexth[1] | is_zexth[1] | is_orcb[1] |
      is_rev8[1] | is_lui[1]);
  assign io_rs2Set_1_value_o = is_auipc[1] | is_lui[1] ? {io_inst_1_bits_inst_i[31:12], 12'h0} :
      {decodedInsts_d_imm12_1[1], io_inst_1_bits_inst_i[31:20]};
  assign io_rs2Set_2_valid_o = _io_vmeFpDirty_T_36 & (is_auipc[2] | io_rs2Set_valid_6[2] | is_sltiu[2] |
      is_xori[2] | is_ori[2] | is_andi[2] | is_slli[2] | is_srli[2] | is_srai[2] | is_rori[2] |
      io_rs2Set_valid_21[2] | is_cpop[2] | is_sextb[2] | is_sexth[2] | is_zexth[2] | is_orcb[2] |
      is_rev8[2] | is_lui[2]);
  assign io_rs2Set_2_value_o = is_auipc[2] | is_lui[2] ? {io_inst_2_bits_inst_i[31:12], 12'h0} :
      {decodedInsts_d_imm12_1[2], io_inst_2_bits_inst_i[31:20]};
  assign io_rs2Set_3_valid_o = _io_vmeFpDirty_T_54 & (is_auipc[3] | io_rs2Set_valid_6[3] | is_sltiu[3] |
      is_xori[3] | is_ori[3] | is_andi[3] | is_slli[3] | is_srli[3] | is_srai[3] | is_rori[3] |
      io_rs2Set_valid_21[3] | is_cpop[3] | is_sextb[3] | is_sexth[3] | is_zexth[3] | is_orcb[3] |
      is_rev8[3] | is_lui[3]);
  assign io_rs2Set_3_value_o = is_auipc[3] | is_lui[3] ? {io_inst_3_bits_inst_i[31:12], 12'h0} :
      {decodedInsts_d_imm12_1[3], io_inst_3_bits_inst_i[31:20]};

  // 20  输出 · rdMark
  assign io_rdMark_0_valid_o = io_alu_0_valid_0 | io_mlu_0_valid_0 | sent_dvu_0 | sent_lsu_0 &
      (rdMark_valid_5[0] | is_lw[0] | is_lbu[0] | is_lhu[0]) | io_csr_valid_0 | sent_rvv_0 &
      (_rdMark_valid_T_52 & (&(io_inst_0_bits_inst_i[14:12])) & ~(_rdMark_valid_T_52 &
      (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_0_bits_inst_i[11:7]))) & ~(_rdMark_valid_T_52 & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:29] == 3'h4 & io_inst_0_bits_inst_i[27:25] == 3'h4 &
      io_inst_0_bits_inst_i[22:20] == 3'h4 & io_inst_0_bits_inst_i[19:17] == 3'h0 &
      ~(|(io_inst_0_bits_inst_i[11:7]))) | _rdMark_valid_T_52 & io_inst_0_bits_inst_i[14:12] == 3'h2 &
      io_inst_0_bits_inst_i[31:26] == 6'h10) | sent_float & dec_float_scalar_rd | io_bru_0_valid_0 &
      (|{_bru_T_67 == 4'h1, _bru_T_67 == 4'h0}) & (|(io_inst_0_bits_inst_i[11:7]));
  assign io_rdMark_0_addr_o = io_inst_0_bits_inst_i[11:7];
  assign io_rdMark_1_valid_o = io_alu_1_valid_0 | sent_mlu_1 | sent_lsu_1 & (rdMark_valid_5[1] | is_lw[1]
      | is_lbu[1] | is_lhu[1]) | sent_rvv_1 & (_rdMark_valid_T_124 & (&(io_inst_1_bits_inst_i[14:12])) &
      ~(_rdMark_valid_T_124 & (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_1_bits_inst_i[11:7]))) & ~(_rdMark_valid_T_124 & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:29] == 3'h4 & io_inst_1_bits_inst_i[27:25] == 3'h4 &
      io_inst_1_bits_inst_i[22:20] == 3'h4 & io_inst_1_bits_inst_i[19:17] == 3'h0 &
      ~(|(io_inst_1_bits_inst_i[11:7]))) | _rdMark_valid_T_124 & io_inst_1_bits_inst_i[14:12] == 3'h2 &
      io_inst_1_bits_inst_i[31:26] == 6'h10) | io_bru_1_valid_0 & (|{_bru_T_163[2:0] == 3'h1,
      _bru_T_163[2:0] == 3'h0}) & (|(io_inst_1_bits_inst_i[11:7]));
  assign io_rdMark_1_addr_o = io_inst_1_bits_inst_i[11:7];
  assign io_rdMark_2_valid_o = io_alu_2_valid_0 | sent_mlu_2 | sent_lsu_2 & (rdMark_valid_5[2] | is_lw[2]
      | is_lbu[2] | is_lhu[2]) | sent_rvv_2 & (_rdMark_valid_T_194 & (&(io_inst_2_bits_inst_i[14:12])) &
      ~(_rdMark_valid_T_194 & (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_2_bits_inst_i[11:7]))) & ~(_rdMark_valid_T_194 & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:29] == 3'h4 & io_inst_2_bits_inst_i[27:25] == 3'h4 &
      io_inst_2_bits_inst_i[22:20] == 3'h4 & io_inst_2_bits_inst_i[19:17] == 3'h0 &
      ~(|(io_inst_2_bits_inst_i[11:7]))) | _rdMark_valid_T_194 & io_inst_2_bits_inst_i[14:12] == 3'h2 &
      io_inst_2_bits_inst_i[31:26] == 6'h10) | io_bru_2_valid_0 & (|{_bru_T_259[2:0] == 3'h1,
      _bru_T_259[2:0] == 3'h0}) & (|(io_inst_2_bits_inst_i[11:7]));
  assign io_rdMark_2_addr_o = io_inst_2_bits_inst_i[11:7];
  assign io_rdMark_3_valid_o = io_alu_3_valid_0 | sent_mlu_3 | sent_lsu_3 & (rdMark_valid_5[3] | is_lw[3]
      | is_lbu[3] | is_lhu[3]) | sent_rvv_3 & (_rdMark_valid_T_264 & (&(io_inst_3_bits_inst_i[14:12])) &
      ~(_rdMark_valid_T_264 & (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:25] == 7'h42 &
      ~(|(io_inst_3_bits_inst_i[11:7]))) & ~(_rdMark_valid_T_264 & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:29] == 3'h4 & io_inst_3_bits_inst_i[27:25] == 3'h4 &
      io_inst_3_bits_inst_i[22:20] == 3'h4 & io_inst_3_bits_inst_i[19:17] == 3'h0 &
      ~(|(io_inst_3_bits_inst_i[11:7]))) | _rdMark_valid_T_264 & io_inst_3_bits_inst_i[14:12] == 3'h2 &
      io_inst_3_bits_inst_i[31:26] == 6'h10) | io_bru_3_valid_0 & (|{_bru_T_355[2:0] == 3'h1,
      _bru_T_355[2:0] == 3'h0}) & (|(io_inst_3_bits_inst_i[11:7]));
  assign io_rdMark_3_addr_o = io_inst_3_bits_inst_i[11:7];
  assign io_rdMark_flt_valid_o = sent_float & ~dec_float_scalar_rd | sent_lsu_0 & dec_floatValid &
      _rdMark_flt_valid_T_4 | sent_rvv_0 & lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h1 &
      io_inst_0_bits_inst_i[31:26] == 6'h10;
  assign io_rdMark_flt_addr_o = io_inst_0_bits_inst_i[11:7];

  // 21  输出 · busRead
  assign io_busRead_0_immed_o = lane_vectorValid[0] ? 32'h0 : {decodedInsts_d_imm12_1[0],
      io_inst_0_bits_inst_i[31:25], io_inst_0_bits_inst_i[6:3] == 4'h4 & (&(io_inst_0_bits_inst_i[1:0])) ?
      io_inst_0_bits_inst_i[11:7] : io_inst_0_bits_inst_i[24:20]};
  assign io_busRead_1_immed_o = lane_vectorValid[1] ? 32'h0 : {decodedInsts_d_imm12_1[1],
      io_inst_1_bits_inst_i[31:25], io_inst_1_bits_inst_i[6:3] == 4'h4 & (&(io_inst_1_bits_inst_i[1:0])) ?
      io_inst_1_bits_inst_i[11:7] : io_inst_1_bits_inst_i[24:20]};
  assign io_busRead_2_immed_o = lane_vectorValid[2] ? 32'h0 : {decodedInsts_d_imm12_1[2],
      io_inst_2_bits_inst_i[31:25], io_inst_2_bits_inst_i[6:3] == 4'h4 & (&(io_inst_2_bits_inst_i[1:0])) ?
      io_inst_2_bits_inst_i[11:7] : io_inst_2_bits_inst_i[24:20]};
  assign io_busRead_3_immed_o = lane_vectorValid[3] ? 32'h0 : {decodedInsts_d_imm12_1[3],
      io_inst_3_bits_inst_i[31:25], io_inst_3_bits_inst_i[6:3] == 4'h4 & (&(io_inst_3_bits_inst_i[1:0])) ?
      io_inst_3_bits_inst_i[11:7] : io_inst_3_bits_inst_i[24:20]};

  // 22  输出 · rvvRdMark
  assign io_rvvRdMark_0_valid_o = sent_rvv_0 & (|{lane_vectorOp[0], io_vmeVsDirty_56[0]}) &
      ~(lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12]))) & ~(lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12])) & ~(lane_vectorOp[0] & (&(io_inst_0_bits_inst_i[14:12])) &
      io_inst_0_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_0_bits_inst_i[11:7]))) & ~(lane_vectorOp[0] &
      (&(io_inst_0_bits_inst_i[14:12])) & io_inst_0_bits_inst_i[31:29] == 3'h4 & io_inst_0_bits_inst_i[27:25]
      == 3'h4 & io_inst_0_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_0_bits_inst_i[19:17])) &
      ~(|(io_inst_0_bits_inst_i[11:7]))) | lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h2 &
      io_inst_0_bits_inst_i[31:26] == 6'h10) & ~(lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h1 &
      io_inst_0_bits_inst_i[31:26] == 6'h10) & ~((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) &
      io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_56[0] | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12]))
      | io_inst_0_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h6 &
      io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_0_bits_inst_i[19:15])) | lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h6 &
      io_inst_0_bits_inst_i[31:26] == 6'h17 & io_inst_0_bits_inst_i[25] & ~(|(io_inst_0_bits_inst_i[11:7]))) &
      ~(lane_vectorOp[0] & io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25] &
      io_inst_0_bits_inst_i[14:12] == 3'h6 & io_inst_0_bits_inst_i[24:20] == 5'h1c &
      ~(|(io_inst_0_bits_inst_i[19:15])) & ~(|(io_inst_0_bits_inst_i[11:7])));
  assign io_rvvRdMark_0_addr_o = io_inst_0_bits_inst_i[11:7];
  assign io_rvvRdMark_1_valid_o = sent_rvv_1 & (|{lane_vectorOp[1], io_vmeVsDirty_56[1]}) &
      ~(lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12]))) & ~(lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12])) & ~(lane_vectorOp[1] & (&(io_inst_1_bits_inst_i[14:12])) &
      io_inst_1_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_1_bits_inst_i[11:7]))) & ~(lane_vectorOp[1] &
      (&(io_inst_1_bits_inst_i[14:12])) & io_inst_1_bits_inst_i[31:29] == 3'h4 & io_inst_1_bits_inst_i[27:25]
      == 3'h4 & io_inst_1_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_1_bits_inst_i[19:17])) &
      ~(|(io_inst_1_bits_inst_i[11:7]))) | lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h2 &
      io_inst_1_bits_inst_i[31:26] == 6'h10) & ~(lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h1 &
      io_inst_1_bits_inst_i[31:26] == 6'h10) & ~((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      io_inst_1_bits_inst_i[28:25] == 4'h9 & (&(io_inst_1_bits_inst_i[14:12])) &
      ~(|(io_inst_1_bits_inst_i[11:7])) & io_vmeVsDirty_56[1] | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[31:26] == 6'h3c & io_inst_1_bits_inst_i[25] & (~(|(io_inst_1_bits_inst_i[14:12]))
      | io_inst_1_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h6 &
      io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25] & io_inst_1_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_1_bits_inst_i[19:15])) | lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h6 &
      io_inst_1_bits_inst_i[31:26] == 6'h17 & io_inst_1_bits_inst_i[25] & ~(|(io_inst_1_bits_inst_i[11:7]))) &
      ~(lane_vectorOp[1] & io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25] &
      io_inst_1_bits_inst_i[14:12] == 3'h6 & io_inst_1_bits_inst_i[24:20] == 5'h1c &
      ~(|(io_inst_1_bits_inst_i[19:15])) & ~(|(io_inst_1_bits_inst_i[11:7])));
  assign io_rvvRdMark_1_addr_o = io_inst_1_bits_inst_i[11:7];
  assign io_rvvRdMark_2_valid_o = sent_rvv_2 & (|{lane_vectorOp[2], io_vmeVsDirty_56[2]}) &
      ~(lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12]))) & ~(lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12])) & ~(lane_vectorOp[2] & (&(io_inst_2_bits_inst_i[14:12])) &
      io_inst_2_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_2_bits_inst_i[11:7]))) & ~(lane_vectorOp[2] &
      (&(io_inst_2_bits_inst_i[14:12])) & io_inst_2_bits_inst_i[31:29] == 3'h4 & io_inst_2_bits_inst_i[27:25]
      == 3'h4 & io_inst_2_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_2_bits_inst_i[19:17])) &
      ~(|(io_inst_2_bits_inst_i[11:7]))) | lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h2 &
      io_inst_2_bits_inst_i[31:26] == 6'h10) & ~(lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h1 &
      io_inst_2_bits_inst_i[31:26] == 6'h10) & ~((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) &
      io_inst_2_bits_inst_i[28:25] == 4'h9 & (&(io_inst_2_bits_inst_i[14:12])) &
      ~(|(io_inst_2_bits_inst_i[11:7])) & io_vmeVsDirty_56[2] | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[31:26] == 6'h3c & io_inst_2_bits_inst_i[25] & (~(|(io_inst_2_bits_inst_i[14:12]))
      | io_inst_2_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h6 &
      io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25] & io_inst_2_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_2_bits_inst_i[19:15])) | lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h6 &
      io_inst_2_bits_inst_i[31:26] == 6'h17 & io_inst_2_bits_inst_i[25] & ~(|(io_inst_2_bits_inst_i[11:7]))) &
      ~(lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25] &
      io_inst_2_bits_inst_i[14:12] == 3'h6 & io_inst_2_bits_inst_i[24:20] == 5'h1c &
      ~(|(io_inst_2_bits_inst_i[19:15])) & ~(|(io_inst_2_bits_inst_i[11:7])));
  assign io_rvvRdMark_2_addr_o = io_inst_2_bits_inst_i[11:7];
  assign io_rvvRdMark_3_valid_o = sent_rvv_3 & (|{lane_vectorOp[3], io_vmeVsDirty_56[3]}) &
      ~(lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12]))) & ~(lane_vectorOp[3] &
      (&(io_inst_3_bits_inst_i[14:12])) & ~(lane_vectorOp[3] & (&(io_inst_3_bits_inst_i[14:12])) &
      io_inst_3_bits_inst_i[31:25] == 7'h42 & ~(|(io_inst_3_bits_inst_i[11:7]))) & ~(lane_vectorOp[3] &
      (&(io_inst_3_bits_inst_i[14:12])) & io_inst_3_bits_inst_i[31:29] == 3'h4 & io_inst_3_bits_inst_i[27:25]
      == 3'h4 & io_inst_3_bits_inst_i[22:20] == 3'h4 & ~(|(io_inst_3_bits_inst_i[19:17])) &
      ~(|(io_inst_3_bits_inst_i[11:7]))) | lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h2 &
      io_inst_3_bits_inst_i[31:26] == 6'h10) & ~(lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h1 &
      io_inst_3_bits_inst_i[31:26] == 6'h10) & ~((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      io_inst_3_bits_inst_i[28:25] == 4'h9 & (&(io_inst_3_bits_inst_i[14:12])) &
      ~(|(io_inst_3_bits_inst_i[11:7])) & io_vmeVsDirty_56[3] | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[31:26] == 6'h3c & io_inst_3_bits_inst_i[25] & (~(|(io_inst_3_bits_inst_i[14:12]))
      | io_inst_3_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h6 &
      io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25] & io_inst_3_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_3_bits_inst_i[19:15])) | lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h6 &
      io_inst_3_bits_inst_i[31:26] == 6'h17 & io_inst_3_bits_inst_i[25] & ~(|(io_inst_3_bits_inst_i[11:7]))) &
      ~(lane_vectorOp[3] & io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25] &
      io_inst_3_bits_inst_i[14:12] == 3'h6 & io_inst_3_bits_inst_i[24:20] == 5'h1c &
      ~(|(io_inst_3_bits_inst_i[19:15])) & ~(|(io_inst_3_bits_inst_i[11:7])));
  assign io_rvvRdMark_3_addr_o = io_inst_3_bits_inst_i[11:7];

  // 23  输出 · isVector
  assign io_isVector_0_o = lane_vectorValid[0];
  assign io_isVector_1_o = lane_vectorValid[1];
  assign io_isVector_2_o = lane_vectorValid[2];
  assign io_isVector_3_o = lane_vectorValid[3];

  // 24  输出 · isTile
  assign io_isTile_0_o = lane_vectorValid[0] & ((|{io_vmeVsDirty_44[0], io_vmeVsDirty_56[0]}) &
      io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_56[0] | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12]))
      | io_inst_0_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h6 &
      io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_0_bits_inst_i[19:15])) | lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h6 &
      io_inst_0_bits_inst_i[31:26] == 6'h17 & io_inst_0_bits_inst_i[25] & ~(|(io_inst_0_bits_inst_i[11:7])));
  assign io_isTile_1_o = lane_vectorValid[1] & ((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      io_inst_1_bits_inst_i[28:25] == 4'h9 & (&(io_inst_1_bits_inst_i[14:12])) &
      ~(|(io_inst_1_bits_inst_i[11:7])) & io_vmeVsDirty_56[1] | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[31:26] == 6'h3c & io_inst_1_bits_inst_i[25] & (~(|(io_inst_1_bits_inst_i[14:12]))
      | io_inst_1_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h6 &
      io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25] & io_inst_1_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_1_bits_inst_i[19:15])) | lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h6 &
      io_inst_1_bits_inst_i[31:26] == 6'h17 & io_inst_1_bits_inst_i[25] & ~(|(io_inst_1_bits_inst_i[11:7])));
  assign io_isTile_2_o = lane_vectorValid[2] & ((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) &
      io_inst_2_bits_inst_i[28:25] == 4'h9 & (&(io_inst_2_bits_inst_i[14:12])) &
      ~(|(io_inst_2_bits_inst_i[11:7])) & io_vmeVsDirty_56[2] | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[31:26] == 6'h3c & io_inst_2_bits_inst_i[25] & (~(|(io_inst_2_bits_inst_i[14:12]))
      | io_inst_2_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h6 &
      io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25] & io_inst_2_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_2_bits_inst_i[19:15])) | lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h6 &
      io_inst_2_bits_inst_i[31:26] == 6'h17 & io_inst_2_bits_inst_i[25] & ~(|(io_inst_2_bits_inst_i[11:7])));
  assign io_isTile_3_o = lane_vectorValid[3] & ((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      io_inst_3_bits_inst_i[28:25] == 4'h9 & (&(io_inst_3_bits_inst_i[14:12])) &
      ~(|(io_inst_3_bits_inst_i[11:7])) & io_vmeVsDirty_56[3] | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[31:26] == 6'h3c & io_inst_3_bits_inst_i[25] & (~(|(io_inst_3_bits_inst_i[14:12]))
      | io_inst_3_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h6 &
      io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25] & io_inst_3_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_3_bits_inst_i[19:15])) | lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h6 &
      io_inst_3_bits_inst_i[31:26] == 6'h17 & io_inst_3_bits_inst_i[25] & ~(|(io_inst_3_bits_inst_i[11:7])));

  // 25  输出 · frs1Read
  assign io_frs1Read_0_valid_o = _io_vmeFpDirty_T & lane_vectorValid[0] & lane_vectorOp[0] &
      io_inst_0_bits_inst_i[14:12] == 3'h5;
  assign io_frs1Read_0_addr_o = io_inst_0_bits_inst_i[19:15];
  assign io_frs1Read_1_valid_o = _io_vmeFpDirty_T_18 & lane_vectorValid[1] & lane_vectorOp[1] &
      io_inst_1_bits_inst_i[14:12] == 3'h5;
  assign io_frs1Read_2_valid_o = _io_vmeFpDirty_T_36 & lane_vectorValid[2] & lane_vectorOp[2] &
      io_inst_2_bits_inst_i[14:12] == 3'h5;
  assign io_frs1Read_3_valid_o = _io_vmeFpDirty_T_54 & lane_vectorValid[3] & lane_vectorOp[3] &
      io_inst_3_bits_inst_i[14:12] == 3'h5;

  // 26  输出 · alu
  assign io_alu_0_valid_o = io_alu_0_valid_0;
  assign io_alu_0_bits_addr_o = io_inst_0_bits_inst_i[11:7];
  assign io_alu_0_bits_op_o = {5'h0, is_sub[0]} | {4'h0, alu_215[0], 1'h0} | (alu_216[0] ? 6'h3 : 6'h0) |
      {3'h0, alu_217[0], 2'h0} | (alu_218[0] ? 6'h5 : 6'h0) | (alu_219[0] ? 6'h6 : 6'h0) | (alu_220[0] ?
      6'h7 : 6'h0) | {2'h0, alu_221[0], 3'h0} | (alu_222[0] ? 6'h9 : 6'h0) | (is_lui[0] ? 6'ha : 6'h0) |
      {1'h0, is_andn[0], 4'h0} | (is_orn[0] ? 6'h11 : 6'h0) | (is_xnor[0] ? 6'h12 : 6'h0) | (is_clz[0] ?
      6'h13 : 6'h0) | (is_ctz[0] ? 6'h14 : 6'h0) | (is_cpop[0] ? 6'h15 : 6'h0) | (is_max[0] ? 6'h16 :
      6'h0) | (is_maxu[0] ? 6'h17 : 6'h0) | (is_min[0] ? 6'h18 : 6'h0) | (is_minu[0] ? 6'h19 : 6'h0) |
      (is_sextb[0] ? 6'h1a : 6'h0) | (is_sexth[0] ? 6'h1b : 6'h0) | (is_rol[0] ? 6'h1c : 6'h0) |
      (is_ror[0] ? 6'h1d : 6'h0) | (is_orcb[0] ? 6'h1e : 6'h0) | (is_rev8[0] ? 6'h1f : 6'h0) |
      {is_zexth[0], 5'h0} | (is_rori[0] ? 6'h1d : 6'h0);
  assign io_alu_1_valid_o = io_alu_1_valid_0;
  assign io_alu_1_bits_addr_o = io_inst_1_bits_inst_i[11:7];
  assign io_alu_1_bits_op_o = {5'h0, is_sub[1]} | {4'h0, alu_215[1], 1'h0} | (alu_216[1] ? 6'h3 : 6'h0) |
      {3'h0, alu_217[1], 2'h0} | (alu_218[1] ? 6'h5 : 6'h0) | (alu_219[1] ? 6'h6 : 6'h0) | (alu_220[1] ?
      6'h7 : 6'h0) | {2'h0, alu_221[1], 3'h0} | (alu_222[1] ? 6'h9 : 6'h0) | (is_lui[1] ? 6'ha : 6'h0) |
      {1'h0, is_andn[1], 4'h0} | (is_orn[1] ? 6'h11 : 6'h0) | (is_xnor[1] ? 6'h12 : 6'h0) | (is_clz[1] ?
      6'h13 : 6'h0) | (is_ctz[1] ? 6'h14 : 6'h0) | (is_cpop[1] ? 6'h15 : 6'h0) | (is_max[1] ? 6'h16 :
      6'h0) | (is_maxu[1] ? 6'h17 : 6'h0) | (is_min[1] ? 6'h18 : 6'h0) | (is_minu[1] ? 6'h19 : 6'h0) |
      (is_sextb[1] ? 6'h1a : 6'h0) | (is_sexth[1] ? 6'h1b : 6'h0) | (is_rol[1] ? 6'h1c : 6'h0) |
      (is_ror[1] ? 6'h1d : 6'h0) | (is_orcb[1] ? 6'h1e : 6'h0) | (is_rev8[1] ? 6'h1f : 6'h0) |
      {is_zexth[1], 5'h0} | (is_rori[1] ? 6'h1d : 6'h0);
  assign io_alu_2_valid_o = io_alu_2_valid_0;
  assign io_alu_2_bits_addr_o = io_inst_2_bits_inst_i[11:7];
  assign io_alu_2_bits_op_o = {5'h0, is_sub[2]} | {4'h0, alu_215[2], 1'h0} | (alu_216[2] ? 6'h3 : 6'h0) |
      {3'h0, alu_217[2], 2'h0} | (alu_218[2] ? 6'h5 : 6'h0) | (alu_219[2] ? 6'h6 : 6'h0) | (alu_220[2] ?
      6'h7 : 6'h0) | {2'h0, alu_221[2], 3'h0} | (alu_222[2] ? 6'h9 : 6'h0) | (is_lui[2] ? 6'ha : 6'h0) |
      {1'h0, is_andn[2], 4'h0} | (is_orn[2] ? 6'h11 : 6'h0) | (is_xnor[2] ? 6'h12 : 6'h0) | (is_clz[2] ?
      6'h13 : 6'h0) | (is_ctz[2] ? 6'h14 : 6'h0) | (is_cpop[2] ? 6'h15 : 6'h0) | (is_max[2] ? 6'h16 :
      6'h0) | (is_maxu[2] ? 6'h17 : 6'h0) | (is_min[2] ? 6'h18 : 6'h0) | (is_minu[2] ? 6'h19 : 6'h0) |
      (is_sextb[2] ? 6'h1a : 6'h0) | (is_sexth[2] ? 6'h1b : 6'h0) | (is_rol[2] ? 6'h1c : 6'h0) |
      (is_ror[2] ? 6'h1d : 6'h0) | (is_orcb[2] ? 6'h1e : 6'h0) | (is_rev8[2] ? 6'h1f : 6'h0) |
      {is_zexth[2], 5'h0} | (is_rori[2] ? 6'h1d : 6'h0);
  assign io_alu_3_valid_o = io_alu_3_valid_0;
  assign io_alu_3_bits_addr_o = io_inst_3_bits_inst_i[11:7];
  assign io_alu_3_bits_op_o = {5'h0, is_sub[3]} | {4'h0, alu_215[3], 1'h0} | (alu_216[3] ? 6'h3 : 6'h0) |
      {3'h0, alu_217[3], 2'h0} | (alu_218[3] ? 6'h5 : 6'h0) | (alu_219[3] ? 6'h6 : 6'h0) | (alu_220[3] ?
      6'h7 : 6'h0) | {2'h0, alu_221[3], 3'h0} | (alu_222[3] ? 6'h9 : 6'h0) | (is_lui[3] ? 6'ha : 6'h0) |
      {1'h0, is_andn[3], 4'h0} | (is_orn[3] ? 6'h11 : 6'h0) | (is_xnor[3] ? 6'h12 : 6'h0) | (is_clz[3] ?
      6'h13 : 6'h0) | (is_ctz[3] ? 6'h14 : 6'h0) | (is_cpop[3] ? 6'h15 : 6'h0) | (is_max[3] ? 6'h16 :
      6'h0) | (is_maxu[3] ? 6'h17 : 6'h0) | (is_min[3] ? 6'h18 : 6'h0) | (is_minu[3] ? 6'h19 : 6'h0) |
      (is_sextb[3] ? 6'h1a : 6'h0) | (is_sexth[3] ? 6'h1b : 6'h0) | (is_rol[3] ? 6'h1c : 6'h0) |
      (is_ror[3] ? 6'h1d : 6'h0) | (is_orcb[3] ? 6'h1e : 6'h0) | (is_rev8[3] ? 6'h1f : 6'h0) |
      {is_zexth[3], 5'h0} | (is_rori[3] ? 6'h1d : 6'h0);

  // 27  输出 · bru
  assign io_bru_0_valid_o = io_bru_0_valid_0;
  assign io_bru_0_bits_fwd_o = io_inst_0_bits_brchFwd_i;
  assign io_bru_0_bits_op_o = _bru_T_67;
  assign io_bru_0_bits_pc_o = io_inst_0_bits_addr_i;
  assign io_bru_0_bits_target_o = bru_target_2[0];
  assign io_bru_0_bits_link_o = io_inst_0_bits_inst_i[11:7];
  assign io_bru_1_valid_o = io_bru_1_valid_0;
  assign io_bru_1_bits_fwd_o = io_inst_1_bits_brchFwd_i;
  assign io_bru_1_bits_op_o = _bru_T_163;
  assign io_bru_1_bits_pc_o = io_inst_1_bits_addr_i;
  assign io_bru_1_bits_target_o = bru_target_2[1];
  assign io_bru_1_bits_link_o = io_inst_1_bits_inst_i[11:7];
  assign io_bru_2_valid_o = io_bru_2_valid_0;
  assign io_bru_2_bits_fwd_o = io_inst_2_bits_brchFwd_i;
  assign io_bru_2_bits_op_o = _bru_T_259;
  assign io_bru_2_bits_pc_o = io_inst_2_bits_addr_i;
  assign io_bru_2_bits_target_o = bru_target_2[2];
  assign io_bru_2_bits_link_o = io_inst_2_bits_inst_i[11:7];
  assign io_bru_3_valid_o = io_bru_3_valid_0;
  assign io_bru_3_bits_fwd_o = io_inst_3_bits_brchFwd_i;
  assign io_bru_3_bits_op_o = _bru_T_355;
  assign io_bru_3_bits_pc_o = io_inst_3_bits_addr_i;
  assign io_bru_3_bits_target_o = bru_target_2[3];
  assign io_bru_3_bits_link_o = io_inst_3_bits_inst_i[11:7];

  // 28  输出 · csr
  assign io_csr_valid_o = io_csr_valid_0;
  assign io_csr_bits_addr_o = io_inst_0_bits_inst_i[11:7];
  assign io_csr_bits_index_o = io_inst_0_bits_inst_i[31:20];
  assign io_csr_bits_rs1_o = io_inst_0_bits_inst_i[19:15];
  assign io_csr_bits_op_o = _csr_T_17;

  // 29  输出 · lsu
  assign io_lsu_0_valid_o = io_lsu_0_valid_0;
  assign io_lsu_0_bits_store_o = io_inst_0_bits_inst_i[5];
  assign io_lsu_0_bits_addr_o = io_inst_0_bits_inst_i[11:7];
  assign io_lsu_0_bits_op_o = {4'h0, is_lh[0]} | {3'h0, is_lw[0], 1'h0} | (is_lbu[0] ? 5'h3 : 5'h0) |
      {2'h0, is_lhu[0], 2'h0} | (is_sb[0] ? 5'h5 : 5'h0) | (is_sh[0] ? 5'h6 : 5'h0) | (is_sw[0] ? 5'h7 :
      5'h0) | (dec_0_wfi ? 5'hb : 5'h0) | (dec_0_fencei ? 5'hb : 5'h0) | (_lsu_T_159 ? {4'h6,
      io_inst_0_bits_inst_i[14:12] == 3'h1} : 5'h0) | (lsu_160[0] ? 5'he : 5'h0) | (lsu_161[0] ? 5'h11 :
      5'h0) | (lsu_162[0] ? 5'hf : 5'h0) | {lsu_163[0], 4'h0} | (lsu_164[0] ? 5'h12 : 5'h0) |
      (lsu_165[0] ? 5'h15 : 5'h0) | (lsu_166[0] ? 5'h13 : 5'h0) | (lsu_167[0] ? 5'h14 : 5'h0) |
      (lane_lsu_isVmeLoad[0] ? 5'h16 : 5'h0) | (lane_lsu_isVmeStore[0] ? 5'h17 : 5'h0);
  assign io_lsu_0_bits_pc_o = io_inst_0_bits_addr_i;
  assign io_lsu_0_bits_elemWidth_o = io_inst_0_bits_inst_i[14:12];
  assign io_lsu_0_bits_nfields_o = io_inst_0_bits_inst_i[31:29];
  assign io_lsu_0_bits_bit24To20_o = io_inst_0_bits_inst_i[24:20];
  assign io_lsu_0_bits_vm_o = io_inst_0_bits_inst_i[25];
  assign io_lsu_1_valid_o = io_lsu_1_valid_0;
  assign io_lsu_1_bits_store_o = io_inst_1_bits_inst_i[5];
  assign io_lsu_1_bits_addr_o = io_inst_1_bits_inst_i[11:7];
  assign io_lsu_1_bits_op_o = {4'h0, is_lh[1]} | {3'h0, is_lw[1], 1'h0} | (is_lbu[1] ? 5'h3 : 5'h0) |
      {2'h0, is_lhu[1], 2'h0} | (is_sb[1] ? 5'h5 : 5'h0) | (is_sh[1] ? 5'h6 : 5'h0) | (is_sw[1] ? 5'h7 :
      5'h0) | (lsu_160[1] ? 5'he : 5'h0) | (lsu_161[1] ? 5'h11 : 5'h0) | (lsu_162[1] ? 5'hf : 5'h0) |
      {lsu_163[1], 4'h0} | (lsu_164[1] ? 5'h12 : 5'h0) | (lsu_165[1] ? 5'h15 : 5'h0) | (lsu_166[1] ?
      5'h13 : 5'h0) | (lsu_167[1] ? 5'h14 : 5'h0) | (lane_lsu_isVmeLoad[1] ? 5'h16 : 5'h0) |
      (lane_lsu_isVmeStore[1] ? 5'h17 : 5'h0);
  assign io_lsu_1_bits_pc_o = io_inst_1_bits_addr_i;
  assign io_lsu_1_bits_elemWidth_o = io_inst_1_bits_inst_i[14:12];
  assign io_lsu_1_bits_nfields_o = io_inst_1_bits_inst_i[31:29];
  assign io_lsu_1_bits_bit24To20_o = io_inst_1_bits_inst_i[24:20];
  assign io_lsu_1_bits_vm_o = io_inst_1_bits_inst_i[25];
  assign io_lsu_1_bits_vstartCleared_o = lane_vectorValid[0];
  assign io_lsu_2_valid_o = io_lsu_2_valid_0;
  assign io_lsu_2_bits_store_o = io_inst_2_bits_inst_i[5];
  assign io_lsu_2_bits_addr_o = io_inst_2_bits_inst_i[11:7];
  assign io_lsu_2_bits_op_o = {4'h0, is_lh[2]} | {3'h0, is_lw[2], 1'h0} | (is_lbu[2] ? 5'h3 : 5'h0) |
      {2'h0, is_lhu[2], 2'h0} | (is_sb[2] ? 5'h5 : 5'h0) | (is_sh[2] ? 5'h6 : 5'h0) | (is_sw[2] ? 5'h7 :
      5'h0) | (lsu_160[2] ? 5'he : 5'h0) | (lsu_161[2] ? 5'h11 : 5'h0) | (lsu_162[2] ? 5'hf : 5'h0) |
      {lsu_163[2], 4'h0} | (lsu_164[2] ? 5'h12 : 5'h0) | (lsu_165[2] ? 5'h15 : 5'h0) | (lsu_166[2] ?
      5'h13 : 5'h0) | (lsu_167[2] ? 5'h14 : 5'h0) | (lane_lsu_isVmeLoad[2] ? 5'h16 : 5'h0) |
      (lane_lsu_isVmeStore[2] ? 5'h17 : 5'h0);
  assign io_lsu_2_bits_pc_o = io_inst_2_bits_addr_i;
  assign io_lsu_2_bits_elemWidth_o = io_inst_2_bits_inst_i[14:12];
  assign io_lsu_2_bits_nfields_o = io_inst_2_bits_inst_i[31:29];
  assign io_lsu_2_bits_bit24To20_o = io_inst_2_bits_inst_i[24:20];
  assign io_lsu_2_bits_vm_o = io_inst_2_bits_inst_i[25];
  assign io_lsu_2_bits_vstartCleared_o = rvvVstartCleared_2;
  assign io_lsu_3_valid_o = io_lsu_3_valid_0;
  assign io_lsu_3_bits_store_o = io_inst_3_bits_inst_i[5];
  assign io_lsu_3_bits_addr_o = io_inst_3_bits_inst_i[11:7];
  assign io_lsu_3_bits_op_o = {4'h0, is_lh[3]} | {3'h0, is_lw[3], 1'h0} | (is_lbu[3] ? 5'h3 : 5'h0) |
      {2'h0, is_lhu[3], 2'h0} | (is_sb[3] ? 5'h5 : 5'h0) | (is_sh[3] ? 5'h6 : 5'h0) | (is_sw[3] ? 5'h7 :
      5'h0) | (lsu_160[3] ? 5'he : 5'h0) | (lsu_161[3] ? 5'h11 : 5'h0) | (lsu_162[3] ? 5'hf : 5'h0) |
      {lsu_163[3], 4'h0} | (lsu_164[3] ? 5'h12 : 5'h0) | (lsu_165[3] ? 5'h15 : 5'h0) | (lsu_166[3] ?
      5'h13 : 5'h0) | (lsu_167[3] ? 5'h14 : 5'h0) | (lane_lsu_isVmeLoad[3] ? 5'h16 : 5'h0) |
      (lane_lsu_isVmeStore[3] ? 5'h17 : 5'h0);
  assign io_lsu_3_bits_pc_o = io_inst_3_bits_addr_i;
  assign io_lsu_3_bits_elemWidth_o = io_inst_3_bits_inst_i[14:12];
  assign io_lsu_3_bits_nfields_o = io_inst_3_bits_inst_i[31:29];
  assign io_lsu_3_bits_bit24To20_o = io_inst_3_bits_inst_i[24:20];
  assign io_lsu_3_bits_vm_o = io_inst_3_bits_inst_i[25];
  assign io_lsu_3_bits_vstartCleared_o = rvvVstartCleared_3;

  // 30  输出 · mlu
  assign io_mlu_0_valid_o = io_mlu_0_valid_0;
  assign io_mlu_0_bits_addr_o = io_inst_0_bits_inst_i[11:7];
  assign io_mlu_0_bits_op_o = {2'h0, is_mulh[0]} | {1'h0, is_mulhsu[0], 1'h0} | (is_mulhu[0] ? 3'h3 :
      3'h0);
  assign io_mlu_1_valid_o = io_mlu_1_valid_0;
  assign io_mlu_1_bits_addr_o = io_inst_1_bits_inst_i[11:7];
  assign io_mlu_1_bits_op_o = {2'h0, is_mulh[1]} | {1'h0, is_mulhsu[1], 1'h0} | (is_mulhu[1] ? 3'h3 :
      3'h0);
  assign io_mlu_2_valid_o = io_mlu_2_valid_0;
  assign io_mlu_2_bits_addr_o = io_inst_2_bits_inst_i[11:7];
  assign io_mlu_2_bits_op_o = {2'h0, is_mulh[2]} | {1'h0, is_mulhsu[2], 1'h0} | (is_mulhu[2] ? 3'h3 :
      3'h0);
  assign io_mlu_3_valid_o = io_mlu_3_valid_0;
  assign io_mlu_3_bits_addr_o = io_inst_3_bits_inst_i[11:7];
  assign io_mlu_3_bits_op_o = {2'h0, is_mulh[3]} | {1'h0, is_mulhsu[3], 1'h0} | (is_mulhu[3] ? 3'h3 :
      3'h0);

  // 31  输出 · dvu
  assign io_dvu_0_valid_o = io_dvu_0_valid_0;
  assign io_dvu_0_bits_addr_o = io_inst_0_bits_inst_i[11:7];
  assign io_dvu_0_bits_op_o = {2'h0, dec_0_divu} | {1'h0, dec_0_rem, 1'h0} | (dec_0_remu ? 3'h3 : 3'h0);

  // 32  输出 · rvv
  assign io_rvv_0_valid_o = io_rvv_0_valid_0;
  assign io_rvv_0_bits_pc_o = io_inst_0_bits_addr_i;
  assign io_rvv_0_bits_opcode_o = vector_bits_opcode[0];
  assign io_rvv_0_bits_bits_o = io_inst_0_bits_inst_i[31:7];
  assign io_rvv_1_valid_o = io_rvv_1_valid_0;
  assign io_rvv_1_bits_pc_o = io_inst_1_bits_addr_i;
  assign io_rvv_1_bits_opcode_o = vector_bits_opcode[1];
  assign io_rvv_1_bits_bits_o = io_inst_1_bits_inst_i[31:7];
  assign io_rvv_2_valid_o = io_rvv_2_valid_0;
  assign io_rvv_2_bits_pc_o = io_inst_2_bits_addr_i;
  assign io_rvv_2_bits_opcode_o = vector_bits_opcode[2];
  assign io_rvv_2_bits_bits_o = io_inst_2_bits_inst_i[31:7];
  assign io_rvv_3_valid_o = io_rvv_3_valid_0;
  assign io_rvv_3_bits_pc_o = io_inst_3_bits_addr_i;
  assign io_rvv_3_bits_opcode_o = vector_bits_opcode[3];
  assign io_rvv_3_bits_bits_o = io_inst_3_bits_inst_i[31:7];

  // 33  输出 · vmeDiscard
  assign io_vmeDiscard_o = _io_vmeFpDirty_T & lane_vectorValid[0] & lane_vectorOp[0] &
      io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[14:12] == 3'h6
      & io_inst_0_bits_inst_i[24:20] == 5'h1c & ~(|(io_inst_0_bits_inst_i[19:15])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) | _io_vmeFpDirty_T_18 & lane_vectorValid[1] & lane_vectorOp[1] &
      io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25] & io_inst_1_bits_inst_i[14:12] == 3'h6
      & io_inst_1_bits_inst_i[24:20] == 5'h1c & ~(|(io_inst_1_bits_inst_i[19:15])) &
      ~(|(io_inst_1_bits_inst_i[11:7])) | _io_vmeFpDirty_T_36 & lane_vectorValid[2] & lane_vectorOp[2] &
      io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25] & io_inst_2_bits_inst_i[14:12] == 3'h6
      & io_inst_2_bits_inst_i[24:20] == 5'h1c & ~(|(io_inst_2_bits_inst_i[19:15])) &
      ~(|(io_inst_2_bits_inst_i[11:7])) | _io_vmeFpDirty_T_54 & lane_vectorValid[3] & lane_vectorOp[3] &
      io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25] & io_inst_3_bits_inst_i[14:12] == 3'h6
      & io_inst_3_bits_inst_i[24:20] == 5'h1c & ~(|(io_inst_3_bits_inst_i[19:15])) &
      ~(|(io_inst_3_bits_inst_i[11:7]));

  // 34  输出 · vmeMsDirty
  assign io_vmeMsDirty_o = _io_vmeFpDirty_T & lane_vectorValid[0] & ((|{io_vmeVsDirty_44[0],
      io_vmeVsDirty_56[0]}) & io_inst_0_bits_inst_i[28:25] == 4'h9 & (&(io_inst_0_bits_inst_i[14:12])) &
      ~(|(io_inst_0_bits_inst_i[11:7])) & io_vmeVsDirty_56[0] | lane_vectorOp[0] &
      io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12]))
      | io_inst_0_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h6 &
      io_inst_0_bits_inst_i[31:26] == 6'h10 & io_inst_0_bits_inst_i[25] & io_inst_0_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_0_bits_inst_i[19:15])) | lane_vectorOp[0] & io_inst_0_bits_inst_i[14:12] == 3'h6 &
      io_inst_0_bits_inst_i[31:26] == 6'h17 & io_inst_0_bits_inst_i[25] & ~(|(io_inst_0_bits_inst_i[11:7]))) |
      _io_vmeFpDirty_T_18 & lane_vectorValid[1] & ((|{io_vmeVsDirty_44[1], io_vmeVsDirty_56[1]}) &
      io_inst_1_bits_inst_i[28:25] == 4'h9 & (&(io_inst_1_bits_inst_i[14:12])) &
      ~(|(io_inst_1_bits_inst_i[11:7])) & io_vmeVsDirty_56[1] | lane_vectorOp[1] &
      io_inst_1_bits_inst_i[31:26] == 6'h3c & io_inst_1_bits_inst_i[25] & (~(|(io_inst_1_bits_inst_i[14:12]))
      | io_inst_1_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h6 &
      io_inst_1_bits_inst_i[31:26] == 6'h10 & io_inst_1_bits_inst_i[25] & io_inst_1_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_1_bits_inst_i[19:15])) | lane_vectorOp[1] & io_inst_1_bits_inst_i[14:12] == 3'h6 &
      io_inst_1_bits_inst_i[31:26] == 6'h17 & io_inst_1_bits_inst_i[25] & ~(|(io_inst_1_bits_inst_i[11:7]))) |
      _io_vmeFpDirty_T_36 & lane_vectorValid[2] & ((|{io_vmeVsDirty_44[2], io_vmeVsDirty_56[2]}) &
      io_inst_2_bits_inst_i[28:25] == 4'h9 & (&(io_inst_2_bits_inst_i[14:12])) &
      ~(|(io_inst_2_bits_inst_i[11:7])) & io_vmeVsDirty_56[2] | lane_vectorOp[2] &
      io_inst_2_bits_inst_i[31:26] == 6'h3c & io_inst_2_bits_inst_i[25] & (~(|(io_inst_2_bits_inst_i[14:12]))
      | io_inst_2_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h6 &
      io_inst_2_bits_inst_i[31:26] == 6'h10 & io_inst_2_bits_inst_i[25] & io_inst_2_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_2_bits_inst_i[19:15])) | lane_vectorOp[2] & io_inst_2_bits_inst_i[14:12] == 3'h6 &
      io_inst_2_bits_inst_i[31:26] == 6'h17 & io_inst_2_bits_inst_i[25] & ~(|(io_inst_2_bits_inst_i[11:7]))) |
      _io_vmeFpDirty_T_54 & lane_vectorValid[3] & ((|{io_vmeVsDirty_44[3], io_vmeVsDirty_56[3]}) &
      io_inst_3_bits_inst_i[28:25] == 4'h9 & (&(io_inst_3_bits_inst_i[14:12])) &
      ~(|(io_inst_3_bits_inst_i[11:7])) & io_vmeVsDirty_56[3] | lane_vectorOp[3] &
      io_inst_3_bits_inst_i[31:26] == 6'h3c & io_inst_3_bits_inst_i[25] & (~(|(io_inst_3_bits_inst_i[14:12]))
      | io_inst_3_bits_inst_i[14:12] == 3'h1) | lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h6 &
      io_inst_3_bits_inst_i[31:26] == 6'h10 & io_inst_3_bits_inst_i[25] & io_inst_3_bits_inst_i[24:20] ==
      5'h1e & ~(|(io_inst_3_bits_inst_i[19:15])) | lane_vectorOp[3] & io_inst_3_bits_inst_i[14:12] == 3'h6 &
      io_inst_3_bits_inst_i[31:26] == 6'h17 & io_inst_3_bits_inst_i[25] & ~(|(io_inst_3_bits_inst_i[11:7])));

  // 35  输出 · vmeVsDirty
  assign io_vmeVsDirty_o = dirtyVsPair01 | dirtyVsPair23;

  // 36  输出 · vmeFpDirty
  assign io_vmeFpDirty_o = _io_vmeFpDirty_T & lane_vectorValid[0] & lane_vectorOp[0] &
      io_inst_0_bits_inst_i[31:26] == 6'h3c & io_inst_0_bits_inst_i[25] & (~(|(io_inst_0_bits_inst_i[14:12]))
      | io_inst_0_bits_inst_i[14:12] == 3'h1) & io_inst_0_bits_inst_i[14:12] == 3'h1 | _io_vmeFpDirty_T_18 &
      lane_vectorValid[1] & lane_vectorOp[1] & io_inst_1_bits_inst_i[31:26] == 6'h3c &
      io_inst_1_bits_inst_i[25] & (~(|(io_inst_1_bits_inst_i[14:12])) | io_inst_1_bits_inst_i[14:12] == 3'h1)
      & io_inst_1_bits_inst_i[14:12] == 3'h1 | _io_vmeFpDirty_T_36 & lane_vectorValid[2] &
      lane_vectorOp[2] & io_inst_2_bits_inst_i[31:26] == 6'h3c & io_inst_2_bits_inst_i[25] &
      (~(|(io_inst_2_bits_inst_i[14:12])) | io_inst_2_bits_inst_i[14:12] == 3'h1) &
      io_inst_2_bits_inst_i[14:12] == 3'h1 | _io_vmeFpDirty_T_54 & lane_vectorValid[3] & lane_vectorOp[3]
      & io_inst_3_bits_inst_i[31:26] == 6'h3c & io_inst_3_bits_inst_i[25] &
      (~(|(io_inst_3_bits_inst_i[14:12])) | io_inst_3_bits_inst_i[14:12] == 3'h1) &
      io_inst_3_bits_inst_i[14:12] == 3'h1;

  // 37  输出 · float
  assign io_float_valid_o = io_float_valid_0;
  assign io_float_bits_opcode_o = dec_float_bits_opcode;
  assign io_float_bits_funct5_o = io_inst_0_bits_inst_i[31:27];
  assign io_float_bits_src_fmt_o = dec_float_fcvt_bf16_s ? 3'h0 : {dec_float_fcvt_s_bf16, 2'h0};
  assign io_float_bits_dst_fmt_o = {dec_float_fcvt_bf16_s, 2'h0};
  assign io_float_bits_rs3_o = io_inst_0_bits_inst_i[31:27];
  assign io_float_bits_rs2_o = io_inst_0_bits_inst_i[24:20];
  assign io_float_bits_rs1_o = io_inst_0_bits_inst_i[19:15];
  assign io_float_bits_rm_o = io_inst_0_bits_inst_i[14:12];
  assign io_float_bits_inst_o = io_inst_0_bits_inst_i;
  assign io_float_bits_pc_o = io_inst_0_bits_addr_i;
  assign io_float_bits_scalar_rd_o = dec_float_scalar_rd;
  assign io_float_bits_scalar_rs1_o = dec_float_scalar_rs1;
  assign io_float_bits_float_rs1_o = dec_float_float_rs1;
  assign io_float_bits_rd_o = io_inst_0_bits_inst_i[11:7];
  assign io_float_bits_uses_rs3_o = |_decodedInsts_float_uses_rs3_T_4;
  assign io_float_bits_uses_rs2_o = dec_float_uses_rs2;

  // 38  输出 · fbusPortAddr
  assign io_fbusPortAddr_o = io_inst_0_bits_inst_i[24:20];

  // 39  输出 · branch
  assign io_branch_0_o = isBranch_0;
  assign io_branch_1_o = isBranch_1;
  assign io_branch_2_o = isBranch_2;
  assign io_branch_3_o = io_rs2Read_valid_1[3] | is_blt[3] | is_bge[3] | is_bltu[3] | is_bgeu[3];

  // 40  输出 · jump
  assign io_jump_0_o = (_bru_defaultSel_T | dec_0_ebreak | dec_0_ecall | dec_0_mpause | dec_0_mret) &
      ~dec_0_ecall & ~dec_0_mret;
  assign io_jump_1_o = isJump_1;
  assign io_jump_2_o = isJump_2;
  assign io_jump_3_o = is_jal[3] | is_jalr[3];
endmodule
