// Coral M4 · RvvCoreShim
// 原始实现  hdl/chisel/src/coralnpu/rvv/RvvCore.scala
// 标量核 ⇄ 向量指令、源操作数、访存和写回 ⇄ RvvCoreWrapper。
// 本层维护向量 CSR 并拆分矩阵退休数据，计算单元位于子模块内。
module RvvCoreShim (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // inst_0
  output wire            io_inst_0_ready_o,  // 输出 指令 就绪
  input  wire            io_inst_0_valid_i,  // 输入 指令 有效
  input  wire [31:0]     io_inst_0_bits_pc_i,  // 输入 指令 位域 程序计数
  input  wire [1:0]      io_inst_0_bits_opcode_i,  // 输入 指令 位域 操作码
  input  wire [24:0]     io_inst_0_bits_bits_i,  // 输入 指令 位域 位域
  input  wire [3:0]      io_inst_0_bits_rob_tag_i,  // 输入 指令 位域 rob 标签

  // inst_1
  output wire            io_inst_1_ready_o,  // 输出 指令 就绪
  input  wire            io_inst_1_valid_i,  // 输入 指令 有效
  input  wire [31:0]     io_inst_1_bits_pc_i,  // 输入 指令 位域 程序计数
  input  wire [1:0]      io_inst_1_bits_opcode_i,  // 输入 指令 位域 操作码
  input  wire [24:0]     io_inst_1_bits_bits_i,  // 输入 指令 位域 位域
  input  wire [3:0]      io_inst_1_bits_rob_tag_i,  // 输入 指令 位域 rob 标签

  // inst_2
  output wire            io_inst_2_ready_o,  // 输出 指令 就绪
  input  wire            io_inst_2_valid_i,  // 输入 指令 有效
  input  wire [31:0]     io_inst_2_bits_pc_i,  // 输入 指令 位域 程序计数
  input  wire [1:0]      io_inst_2_bits_opcode_i,  // 输入 指令 位域 操作码
  input  wire [24:0]     io_inst_2_bits_bits_i,  // 输入 指令 位域 位域
  input  wire [3:0]      io_inst_2_bits_rob_tag_i,  // 输入 指令 位域 rob 标签

  // inst_3
  output wire            io_inst_3_ready_o,  // 输出 指令 就绪
  input  wire            io_inst_3_valid_i,  // 输入 指令 有效
  input  wire [31:0]     io_inst_3_bits_pc_i,  // 输入 指令 位域 程序计数
  input  wire [1:0]      io_inst_3_bits_opcode_i,  // 输入 指令 位域 操作码
  input  wire [24:0]     io_inst_3_bits_bits_i,  // 输入 指令 位域 位域
  input  wire [3:0]      io_inst_3_bits_rob_tag_i,  // 输入 指令 位域 rob 标签
  input  wire            io_rs_0_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs_0_data_i,  // 输入 rs 数据
  input  wire            io_rs_1_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs_1_data_i,  // 输入 rs 数据
  input  wire            io_rs_2_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs_2_data_i,  // 输入 rs 数据
  input  wire            io_rs_3_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs_3_data_i,  // 输入 rs 数据
  input  wire            io_rs_4_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs_4_data_i,  // 输入 rs 数据
  input  wire            io_rs_5_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs_5_data_i,  // 输入 rs 数据
  input  wire            io_rs_6_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs_6_data_i,  // 输入 rs 数据
  input  wire            io_rs_7_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs_7_data_i,  // 输入 rs 数据

  // rd_0
  output wire            io_rd_0_valid_o,  // 输出 读 有效
  output wire [4:0]      io_rd_0_bits_addr_o,  // 输出 读 位域 地址
  output wire [31:0]     io_rd_0_bits_data_o,  // 输出 读 位域 数据

  // rd_1
  output wire            io_rd_1_valid_o,  // 输出 读 有效
  output wire [4:0]      io_rd_1_bits_addr_o,  // 输出 读 位域 地址
  output wire [31:0]     io_rd_1_bits_data_o,  // 输出 读 位域 数据

  // rd_2
  output wire            io_rd_2_valid_o,  // 输出 读 有效
  output wire [4:0]      io_rd_2_bits_addr_o,  // 输出 读 位域 地址
  output wire [31:0]     io_rd_2_bits_data_o,  // 输出 读 位域 数据

  // rd_3
  output wire            io_rd_3_valid_o,  // 输出 读 有效
  output wire [4:0]      io_rd_3_bits_addr_o,  // 输出 读 位域 地址
  output wire [31:0]     io_rd_3_bits_data_o,  // 输出 读 位域 数据
  input  wire [31:0]     io_frs_0_i,  // 输入 frs
  input  wire [31:0]     io_frs_1_i,  // 输入 frs
  input  wire [31:0]     io_frs_2_i,  // 输入 frs
  input  wire [31:0]     io_frs_3_i,  // 输入 frs

  // rvv2lsu_0
  input  wire            io_rvv2lsu_0_ready_i,  // 输入 rvv 访存单元 就绪
  output wire            io_rvv2lsu_0_valid_o,  // 输出 rvv 访存单元 有效
  output wire            io_rvv2lsu_0_bits_idx_valid_o,  // 输出 rvv 访存单元 位域 索引 有效
  output wire [127:0]    io_rvv2lsu_0_bits_idx_bits_data_o,  // 输出 rvv 访存单元 位域 索引 位域 数据
  output wire            io_rvv2lsu_0_bits_vregfile_valid_o,  // 输出 rvv 访存单元 位域 有效
  output wire [127:0]    io_rvv2lsu_0_bits_vregfile_bits_data_o,  // 输出 rvv 访存单元 位域 位域 数据
  output wire            io_rvv2lsu_0_bits_mask_valid_o,  // 输出 rvv 访存单元 位域 掩码 有效
  output wire [15:0]     io_rvv2lsu_0_bits_mask_bits_o,  // 输出 rvv 访存单元 位域 掩码 位域

  // lsu2rvv_0
  output wire            io_lsu2rvv_0_ready_o,  // 输出 访存单元 rvv 就绪
  input  wire            io_lsu2rvv_0_valid_i,  // 输入 访存单元 rvv 有效
  input  wire [4:0]      io_lsu2rvv_0_bits_addr_i,  // 输入 访存单元 rvv 位域 地址
  input  wire [127:0]    io_lsu2rvv_0_bits_data_i,  // 输入 访存单元 rvv 位域 数据
  input  wire            io_lsu2rvv_0_bits_last_i,  // 输入 访存单元 rvv 位域 末拍
  input  wire [4:0]      io_lsu2rvv_0_bits_ff_tail_index_i,  // 输入 访存单元 rvv 位域 ff tail 索引

  // vme2lsu
  input  wire            io_vme2lsu_ready_i,  // 输入 矩阵单元 访存单元 就绪
  output wire            io_vme2lsu_valid_o,  // 输出 矩阵单元 访存单元 有效
  output wire [127:0]    io_vme2lsu_bits_data_o,  // 输出 矩阵单元 访存单元 位域 数据

  // lsu2vme
  output wire            io_lsu2vme_ready_o,  // 输出 访存单元 矩阵单元 就绪
  input  wire            io_lsu2vme_valid_i,  // 输入 访存单元 矩阵单元 有效
  input  wire [127:0]    io_lsu2vme_bits_data_i,  // 输入 访存单元 矩阵单元 位域 数据

  // configState
  output wire            io_configState_valid_o,  // 输出 有效
  output wire [7:0]      io_configState_bits_vl_o,  // 输出 位域 vl
  output wire [6:0]      io_configState_bits_vstart_o,  // 输出 位域
  output wire            io_configState_bits_ma_o,  // 输出 位域 ma
  output wire            io_configState_bits_ta_o,  // 输出 位域 ta
  output wire [2:0]      io_configState_bits_sew_o,  // 输出 位域 sew
  output wire [2:0]      io_configState_bits_lmul_o,  // 输出 位域 lmul
  output wire [2:0]      io_configState_bits_lmul_orig_o,  // 输出 位域 lmul orig
  output wire            io_configState_bits_vill_o,  // 输出 位域 vill
  output wire            io_configState_bits_altfmt_o,  // 输出 位域
  output wire [31:0]     io_configState_bits_mtype_o,  // 输出 位域 mtype
  output wire [1:0]      io_configState_bits_mtwiden_o,  // 输出 位域

  // async_rd
  input  wire            io_async_rd_ready_i,  // 输入 async 读 就绪
  output wire            io_async_rd_valid_o,  // 输出 async 读 有效
  output wire [4:0]      io_async_rd_bits_addr_o,  // 输出 async 读 位域 地址
  output wire [31:0]     io_async_rd_bits_data_o,  // 输出 async 读 位域 数据

  // async_frd
  input  wire            io_async_frd_ready_i,  // 输入 async frd 就绪
  output wire            io_async_frd_valid_o,  // 输出 async frd 有效
  output wire [4:0]      io_async_frd_bits_addr_o,  // 输出 async frd 位域 地址
  output wire [31:0]     io_async_frd_bits_data_o,  // 输出 async frd 位域 数据

  // trap
  output wire            io_trap_valid_o,  // 输出 陷阱 有效
  output wire [31:0]     io_trap_bits_pc_o,  // 输出 陷阱 位域 程序计数
  output wire [1:0]      io_trap_bits_opcode_o,  // 输出 陷阱 位域 操作码
  output wire [24:0]     io_trap_bits_bits_o,  // 输出 陷阱 位域 位域
  output wire [3:0]      io_trap_bits_rob_tag_o,  // 输出 陷阱 位域 rob 标签
  output wire [6:0]      io_csr_vstart_o,  // 输出 控制状态寄存器
  output wire [1:0]      io_csr_vxrm_o,  // 输出 控制状态寄存器 vxrm
  output wire            io_csr_vxsat_o,  // 输出 控制状态寄存器 vxsat
  input  wire [2:0]      io_csr_frm_i,  // 输入 控制状态寄存器 frm
  input  wire            io_csr_vstart_write_valid_i,  // 输入 控制状态寄存器 写 有效
  input  wire [6:0]      io_csr_vstart_write_bits_i,  // 输入 控制状态寄存器 写 位域
  input  wire            io_csr_vxrm_write_valid_i,  // 输入 控制状态寄存器 vxrm 写 有效
  input  wire [1:0]      io_csr_vxrm_write_bits_i,  // 输入 控制状态寄存器 vxrm 写 位域
  input  wire            io_csr_vxsat_write_valid_i,  // 输入 控制状态寄存器 vxsat 写 有效
  input  wire            io_csr_vxsat_write_bits_i,  // 输入 控制状态寄存器 vxsat 写 位域
  output wire            io_csr_fflags_valid_o,  // 输出 控制状态寄存器 有效
  output wire [4:0]      io_csr_fflags_bits_o,  // 输出 控制状态寄存器 位域
  output wire            io_rvv_idle_o,  // 输出 rvv idle
  output wire [3:0]      io_queue_capacity_o,  // 输出 队列
  input  wire            io_flush_i,  // 输入 冲刷
  input  wire            io_clear_vstart_i,  // 输入 清除
  input  wire            io_vl_update_valid_i,  // 输入 vl 有效
  input  wire [7:0]      io_vl_update_bits_i,  // 输入 vl 位域

  // rd_rob2rt_o_0
  output wire            io_rd_rob2rt_o_0_valid_o,  // 输出 读 rob rt o 有效

  // rd_rob2rt_o_0_w
  output wire            io_rd_rob2rt_o_0_w_valid_o,  // 输出 读 rob rt o w 有效
  output wire [4:0]      io_rd_rob2rt_o_0_w_index_o,  // 输出 读 rob rt o w 索引

  // rd_rob2rt_o_0_w
  output wire [127:0]    io_rd_rob2rt_o_0_w_data_o,  // 输出 读 rob rt o w 数据
  output wire            io_rd_rob2rt_o_0_last_uop_valid_o,  // 输出 读 rob rt o 末拍 uop 有效
  output wire [3:0]      io_rd_rob2rt_o_0_rob_tag_o,  // 输出 读 rob rt o rob 标签

  // rd_rob2rt_o_1
  output wire            io_rd_rob2rt_o_1_valid_o,  // 输出 读 rob rt o 有效

  // rd_rob2rt_o_1_w
  output wire            io_rd_rob2rt_o_1_w_valid_o,  // 输出 读 rob rt o w 有效
  output wire [4:0]      io_rd_rob2rt_o_1_w_index_o,  // 输出 读 rob rt o w 索引

  // rd_rob2rt_o_1_w
  output wire [127:0]    io_rd_rob2rt_o_1_w_data_o,  // 输出 读 rob rt o w 数据
  output wire            io_rd_rob2rt_o_1_last_uop_valid_o,  // 输出 读 rob rt o 末拍 uop 有效
  output wire [3:0]      io_rd_rob2rt_o_1_rob_tag_o,  // 输出 读 rob rt o rob 标签

  // rd_rob2rt_o_2
  output wire            io_rd_rob2rt_o_2_valid_o,  // 输出 读 rob rt o 有效

  // rd_rob2rt_o_2_w
  output wire            io_rd_rob2rt_o_2_w_valid_o,  // 输出 读 rob rt o w 有效
  output wire [4:0]      io_rd_rob2rt_o_2_w_index_o,  // 输出 读 rob rt o w 索引

  // rd_rob2rt_o_2_w
  output wire [127:0]    io_rd_rob2rt_o_2_w_data_o,  // 输出 读 rob rt o w 数据
  output wire            io_rd_rob2rt_o_2_last_uop_valid_o,  // 输出 读 rob rt o 末拍 uop 有效
  output wire [3:0]      io_rd_rob2rt_o_2_rob_tag_o,  // 输出 读 rob rt o rob 标签

  // rd_rob2rt_o_3
  output wire            io_rd_rob2rt_o_3_valid_o,  // 输出 读 rob rt o 有效

  // rd_rob2rt_o_3_w
  output wire            io_rd_rob2rt_o_3_w_valid_o,  // 输出 读 rob rt o w 有效
  output wire [4:0]      io_rd_rob2rt_o_3_w_index_o,  // 输出 读 rob rt o w 索引

  // rd_rob2rt_o_3_w
  output wire [127:0]    io_rd_rob2rt_o_3_w_data_o,  // 输出 读 rob rt o w 数据
  output wire            io_rd_rob2rt_o_3_last_uop_valid_o,  // 输出 读 rob rt o 末拍 uop 有效
  output wire [3:0]      io_rd_rob2rt_o_3_rob_tag_o,  // 输出 读 rob rt o rob 标签

  // rd_rob2rt_o_4
  output wire            io_rd_rob2rt_o_4_valid_o,  // 输出 读 rob rt o 有效

  // rd_rob2rt_o_4_w
  output wire            io_rd_rob2rt_o_4_w_valid_o,  // 输出 读 rob rt o w 有效
  output wire [4:0]      io_rd_rob2rt_o_4_w_index_o,  // 输出 读 rob rt o w 索引

  // rd_rob2rt_o_4_w
  output wire [127:0]    io_rd_rob2rt_o_4_w_data_o,  // 输出 读 rob rt o w 数据
  output wire            io_rd_rob2rt_o_4_last_uop_valid_o,  // 输出 读 rob rt o 末拍 uop 有效
  output wire [3:0]      io_rd_rob2rt_o_4_rob_tag_o,  // 输出 读 rob rt o rob 标签

  // rd_rob2rt_o_5
  output wire            io_rd_rob2rt_o_5_valid_o,  // 输出 读 rob rt o 有效

  // rd_rob2rt_o_5_w
  output wire            io_rd_rob2rt_o_5_w_valid_o,  // 输出 读 rob rt o w 有效
  output wire [4:0]      io_rd_rob2rt_o_5_w_index_o,  // 输出 读 rob rt o w 索引

  // rd_rob2rt_o_5_w
  output wire [127:0]    io_rd_rob2rt_o_5_w_data_o,  // 输出 读 rob rt o w 数据
  output wire            io_rd_rob2rt_o_5_last_uop_valid_o,  // 输出 读 rob rt o 末拍 uop 有效
  output wire [3:0]      io_rd_rob2rt_o_5_rob_tag_o,  // 输出 读 rob rt o rob 标签

  // vmeRt
  output wire            io_vmeRt_valid_o,  // 输出 vmeRt 有效
  output wire [3:0]      io_vmeRt_bits_rob_tag_o,  // 输出 vmeRt 位域 rob 标签
  output wire            io_vmeRt_bits_is_store_o,  // 输出 vmeRt 位域 is store
  output wire [3:0]      io_vmeRt_bits_mask_o,  // 输出 vmeRt 位域 掩码
  output wire [3:0]      io_vmeRt_bits_idx_o,  // 输出 vmeRt 位域 索引
  output wire [127:0]    io_vmeRt_bits_data_0_0_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_1_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_2_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_3_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_4_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_5_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_6_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_7_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_8_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_9_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_10_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_11_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_12_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_13_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_14_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_0_15_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_0_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_1_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_2_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_3_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_4_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_5_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_6_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_7_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_8_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_9_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_10_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_11_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_12_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_13_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_14_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_1_15_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_0_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_1_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_2_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_3_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_4_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_5_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_6_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_7_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_8_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_9_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_10_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_11_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_12_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_13_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_14_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_2_15_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_0_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_1_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_2_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_3_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_4_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_5_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_6_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_7_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_8_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_9_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_10_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_11_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_12_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_13_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_14_o,  // 输出 vmeRt 位域 数据
  output wire [127:0]    io_vmeRt_bits_data_3_15_o,  // 输出 vmeRt 位域 数据

  // vmeMtypeWb_0
  output wire            io_vmeMtypeWb_0_valid_o,  // 输出 有效
  output wire [3:0]      io_vmeMtypeWb_0_bits_rob_tag_o,  // 输出 位域 rob 标签
  output wire [31:0]     io_vmeMtypeWb_0_bits_data_o,  // 输出 位域 数据

  // vmeMtypeWb_1
  output wire            io_vmeMtypeWb_1_valid_o,  // 输出 有效
  output wire [3:0]      io_vmeMtypeWb_1_bits_rob_tag_o,  // 输出 位域 rob 标签
  output wire [31:0]     io_vmeMtypeWb_1_bits_data_o,  // 输出 位域 数据

  // vmeMtypeWb_2
  output wire            io_vmeMtypeWb_2_valid_o,  // 输出 有效
  output wire [3:0]      io_vmeMtypeWb_2_bits_rob_tag_o,  // 输出 位域 rob 标签
  output wire [31:0]     io_vmeMtypeWb_2_bits_data_o,  // 输出 位域 数据

  // vmeMtypeWb_3
  output wire            io_vmeMtypeWb_3_valid_o,  // 输出 有效
  output wire [3:0]      io_vmeMtypeWb_3_bits_rob_tag_o,  // 输出 位域 rob 标签
  output wire [31:0]     io_vmeMtypeWb_3_bits_data_o  // 输出 位域 数据
);

  // ① 向量控制寄存器。标量 CSR 写优先于向量核回写。饱和位会累积。
  reg [6:0] vstart;
  reg [1:0] vxrm;
  reg vxsat;
  wire vector_update, vector_sat, sat_valid, sat_event;
  wire [6:0] vector_start;
  wire [1:0] vector_rm;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) vstart <= 0;
    else if (io_csr_vstart_write_valid_i) vstart <= io_csr_vstart_write_bits_i;
    else if (vector_update) vstart <= vector_start;
    else if (io_clear_vstart_i) vstart <= 0;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) vxrm <= 0;
    else if (io_csr_vxrm_write_valid_i) vxrm <= io_csr_vxrm_write_bits_i;
    else if (vector_update) vxrm <= vector_rm;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) vxsat <= 0;
    else if (io_csr_vxsat_write_valid_i) vxsat <= io_csr_vxsat_write_bits_i;
    else if (sat_valid) vxsat <= vxsat || sat_event;
    else if (vector_update) vxsat <= vector_sat;
  end
  assign io_csr_vstart_o = vstart;
  assign io_csr_vxrm_o = vxrm;
  assign io_csr_vxsat_o = vxsat;

  // ② 同拍旁路。配置变更时抑制旧快照，直到新状态稳定。
  wire [6:0] current_start = io_csr_vstart_write_valid_i ? io_csr_vstart_write_bits_i :
                             vector_update ? vector_start : vstart;
  wire [1:0] current_rm = io_csr_vxrm_write_valid_i ? io_csr_vxrm_write_bits_i : vxrm;
  wire current_sat = io_csr_vxsat_write_valid_i ? io_csr_vxsat_write_bits_i : vxsat;
  wire start_changed = io_csr_vstart_write_valid_i || vector_update;
  wire config_valid;
  wire [31:0] matrix_type;
  assign io_configState_valid_o = config_valid && !start_changed && !io_vl_update_valid_i &&
                                !io_csr_vxrm_write_valid_i && !io_csr_vxsat_write_valid_i;
  assign io_configState_bits_mtype_o = matrix_type;
  assign io_configState_bits_mtwiden_o = matrix_type[1:0];

  // ③ 每组 2048 位按 16 行解包，每行 128 位。第 0 行位于最低有效位。
  wire [2047:0] tile [0:3];
  assign {
      io_vmeRt_bits_data_0_15_o, io_vmeRt_bits_data_0_14_o,
      io_vmeRt_bits_data_0_13_o, io_vmeRt_bits_data_0_12_o,
      io_vmeRt_bits_data_0_11_o, io_vmeRt_bits_data_0_10_o,
      io_vmeRt_bits_data_0_9_o, io_vmeRt_bits_data_0_8_o,
      io_vmeRt_bits_data_0_7_o, io_vmeRt_bits_data_0_6_o,
      io_vmeRt_bits_data_0_5_o, io_vmeRt_bits_data_0_4_o,
      io_vmeRt_bits_data_0_3_o, io_vmeRt_bits_data_0_2_o,
      io_vmeRt_bits_data_0_1_o, io_vmeRt_bits_data_0_0_o
  } = tile[0];
  assign {
      io_vmeRt_bits_data_1_15_o, io_vmeRt_bits_data_1_14_o,
      io_vmeRt_bits_data_1_13_o, io_vmeRt_bits_data_1_12_o,
      io_vmeRt_bits_data_1_11_o, io_vmeRt_bits_data_1_10_o,
      io_vmeRt_bits_data_1_9_o, io_vmeRt_bits_data_1_8_o,
      io_vmeRt_bits_data_1_7_o, io_vmeRt_bits_data_1_6_o,
      io_vmeRt_bits_data_1_5_o, io_vmeRt_bits_data_1_4_o,
      io_vmeRt_bits_data_1_3_o, io_vmeRt_bits_data_1_2_o,
      io_vmeRt_bits_data_1_1_o, io_vmeRt_bits_data_1_0_o
  } = tile[1];
  assign {
      io_vmeRt_bits_data_2_15_o, io_vmeRt_bits_data_2_14_o,
      io_vmeRt_bits_data_2_13_o, io_vmeRt_bits_data_2_12_o,
      io_vmeRt_bits_data_2_11_o, io_vmeRt_bits_data_2_10_o,
      io_vmeRt_bits_data_2_9_o, io_vmeRt_bits_data_2_8_o,
      io_vmeRt_bits_data_2_7_o, io_vmeRt_bits_data_2_6_o,
      io_vmeRt_bits_data_2_5_o, io_vmeRt_bits_data_2_4_o,
      io_vmeRt_bits_data_2_3_o, io_vmeRt_bits_data_2_2_o,
      io_vmeRt_bits_data_2_1_o, io_vmeRt_bits_data_2_0_o
  } = tile[2];
  assign {
      io_vmeRt_bits_data_3_15_o, io_vmeRt_bits_data_3_14_o,
      io_vmeRt_bits_data_3_13_o, io_vmeRt_bits_data_3_12_o,
      io_vmeRt_bits_data_3_11_o, io_vmeRt_bits_data_3_10_o,
      io_vmeRt_bits_data_3_9_o, io_vmeRt_bits_data_3_8_o,
      io_vmeRt_bits_data_3_7_o, io_vmeRt_bits_data_3_6_o,
      io_vmeRt_bits_data_3_5_o, io_vmeRt_bits_data_3_4_o,
      io_vmeRt_bits_data_3_3_o, io_vmeRt_bits_data_3_2_o,
      io_vmeRt_bits_data_3_1_o, io_vmeRt_bits_data_3_0_o
  } = tile[3];

  // ④ 数据端口按功能分组。
  RvvCoreWrapper rvvCoreWrapper (
    // 时钟、配置及控制
    .clk_i                                 (clock_i),
    .rstn_i                                (!reset_i),
    .vstart_i                              (current_start),
    .vstart_valid_i                        (start_changed),
    .vxrm_i                                (current_rm),
    .vxsat_i                               (current_sat),
    .frm_i                                 (io_csr_frm_i),
    .flush_i                               (io_flush_i),
    .lsu_vl_update_valid_i                 (io_vl_update_valid_i),
    .lsu_vl_update_data_i                  (io_vl_update_bits_i),
    .frs_0_i                               (io_frs_0_i),
    .frs_1_i                               (io_frs_1_i),
    .frs_2_i                               (io_frs_2_i),
    .frs_3_i                               (io_frs_3_i),
    .rvv_idle_o                            (io_rvv_idle_o),
    .queue_capacity_o                      (io_queue_capacity_o),

    // 四路发射
    .inst_0_valid_i                        (io_inst_0_valid_i),
    .inst_0_bits_pc_i                      (io_inst_0_bits_pc_i),
    .inst_0_bits_opcode_i                  (io_inst_0_bits_opcode_i),
    .inst_0_bits_bits_i                    (io_inst_0_bits_bits_i),
    .inst_0_bits_rob_tag_i                 (io_inst_0_bits_rob_tag_i),
    .inst_1_valid_i                        (io_inst_1_valid_i),
    .inst_1_bits_pc_i                      (io_inst_1_bits_pc_i),
    .inst_1_bits_opcode_i                  (io_inst_1_bits_opcode_i),
    .inst_1_bits_bits_i                    (io_inst_1_bits_bits_i),
    .inst_1_bits_rob_tag_i                 (io_inst_1_bits_rob_tag_i),
    .inst_2_valid_i                        (io_inst_2_valid_i),
    .inst_2_bits_pc_i                      (io_inst_2_bits_pc_i),
    .inst_2_bits_opcode_i                  (io_inst_2_bits_opcode_i),
    .inst_2_bits_bits_i                    (io_inst_2_bits_bits_i),
    .inst_2_bits_rob_tag_i                 (io_inst_2_bits_rob_tag_i),
    .inst_3_valid_i                        (io_inst_3_valid_i),
    .inst_3_bits_pc_i                      (io_inst_3_bits_pc_i),
    .inst_3_bits_opcode_i                  (io_inst_3_bits_opcode_i),
    .inst_3_bits_bits_i                    (io_inst_3_bits_bits_i),
    .inst_3_bits_rob_tag_i                 (io_inst_3_bits_rob_tag_i),
    .inst_0_ready_o                        (io_inst_0_ready_o),
    .inst_1_ready_o                        (io_inst_1_ready_o),
    .inst_2_ready_o                        (io_inst_2_ready_o),
    .inst_3_ready_o                        (io_inst_3_ready_o),

    // 标量源操作数
    .rs_0_valid_i                          (io_rs_0_valid_i),
    .rs_0_data_i                           (io_rs_0_data_i),
    .rs_1_valid_i                          (io_rs_1_valid_i),
    .rs_1_data_i                           (io_rs_1_data_i),
    .rs_2_valid_i                          (io_rs_2_valid_i),
    .rs_2_data_i                           (io_rs_2_data_i),
    .rs_3_valid_i                          (io_rs_3_valid_i),
    .rs_3_data_i                           (io_rs_3_data_i),
    .rs_4_valid_i                          (io_rs_4_valid_i),
    .rs_4_data_i                           (io_rs_4_data_i),
    .rs_5_valid_i                          (io_rs_5_valid_i),
    .rs_5_data_i                           (io_rs_5_data_i),
    .rs_6_valid_i                          (io_rs_6_valid_i),
    .rs_6_data_i                           (io_rs_6_data_i),
    .rs_7_valid_i                          (io_rs_7_valid_i),
    .rs_7_data_i                           (io_rs_7_data_i),

    // 标量写回
    .rd_0_valid_o                          (io_rd_0_valid_o),
    .rd_0_bits_addr_o                      (io_rd_0_bits_addr_o),
    .rd_0_bits_data_o                      (io_rd_0_bits_data_o),
    .rd_1_valid_o                          (io_rd_1_valid_o),
    .rd_1_bits_addr_o                      (io_rd_1_bits_addr_o),
    .rd_1_bits_data_o                      (io_rd_1_bits_data_o),
    .rd_2_valid_o                          (io_rd_2_valid_o),
    .rd_2_bits_addr_o                      (io_rd_2_bits_addr_o),
    .rd_2_bits_data_o                      (io_rd_2_bits_data_o),
    .rd_3_valid_o                          (io_rd_3_valid_o),
    .rd_3_bits_addr_o                      (io_rd_3_bits_addr_o),
    .rd_3_bits_data_o                      (io_rd_3_bits_data_o),

    // 异步完成
    .async_rd_valid_o                      (io_async_rd_valid_o),
    .async_rd_bits_addr_o                  (io_async_rd_bits_addr_o),
    .async_rd_bits_data_o                  (io_async_rd_bits_data_o),
    .async_rd_ready_i                      (io_async_rd_ready_i),
    .async_frd_valid_o                     (io_async_frd_valid_o),
    .async_frd_bits_addr_o                 (io_async_frd_bits_addr_o),
    .async_frd_bits_data_o                 (io_async_frd_bits_data_o),
    .async_frd_ready_i                     (io_async_frd_ready_i),

    // 送往访存，第二路停用
    .rvv2lsu_0_valid_o                     (io_rvv2lsu_0_valid_o),
    .rvv2lsu_0_bits_idx_valid_o            (io_rvv2lsu_0_bits_idx_valid_o),
    .rvv2lsu_0_bits_idx_bits_data_o        (io_rvv2lsu_0_bits_idx_bits_data_o),
    .rvv2lsu_0_bits_vregfile_valid_o       (io_rvv2lsu_0_bits_vregfile_valid_o),
    .rvv2lsu_0_bits_vregfile_bits_data_o   (io_rvv2lsu_0_bits_vregfile_bits_data_o),
    .rvv2lsu_0_bits_mask_valid_o           (io_rvv2lsu_0_bits_mask_valid_o),
    .rvv2lsu_0_bits_mask_bits_o            (io_rvv2lsu_0_bits_mask_bits_o),
    .rvv2lsu_0_ready_i                     (io_rvv2lsu_0_ready_i),
    .rvv2lsu_1_ready_i                     (1'b0),

    // 访存返回，第二路停用
    .lsu2rvv_0_valid_i                     (io_lsu2rvv_0_valid_i),
    .lsu2rvv_0_bits_addr_i                 (io_lsu2rvv_0_bits_addr_i),
    .lsu2rvv_0_bits_data_i                 (io_lsu2rvv_0_bits_data_i),
    .lsu2rvv_0_bits_last_i                 (io_lsu2rvv_0_bits_last_i),
    .lsu2rvv_0_bits_ff_tail_index_i        (io_lsu2rvv_0_bits_ff_tail_index_i),
    .lsu2rvv_0_ready_o                     (io_lsu2rvv_0_ready_o),
    .lsu2rvv_1_valid_i                     (1'b0),
    .lsu2rvv_1_bits_addr_i                 (5'b0),
    .lsu2rvv_1_bits_data_i                 (128'b0),
    .lsu2rvv_1_bits_last_i                 (1'b0),
    .lsu2rvv_1_bits_ff_tail_index_i        (5'b0),
    .lsu2vme_valid_i                       (io_lsu2vme_valid_i),
    .lsu2vme_bits_data_i                   (io_lsu2vme_bits_data_i),
    .lsu2vme_ready_o                       (io_lsu2vme_ready_o),

    // 矩阵结果
    .vme2lsu_valid_o                       (io_vme2lsu_valid_o),
    .vme2lsu_bits_data_o                   (io_vme2lsu_bits_data_o),
    .vme2lsu_ready_i                       (io_vme2lsu_ready_i),
    .vmeMtypeWb_0_valid_o                  (io_vmeMtypeWb_0_valid_o),
    .vmeMtypeWb_0_bits_data_o              (io_vmeMtypeWb_0_bits_data_o),
    .vmeMtypeWb_0_bits_rob_tag_o           (io_vmeMtypeWb_0_bits_rob_tag_o),
    .vmeMtypeWb_1_valid_o                  (io_vmeMtypeWb_1_valid_o),
    .vmeMtypeWb_1_bits_data_o              (io_vmeMtypeWb_1_bits_data_o),
    .vmeMtypeWb_1_bits_rob_tag_o           (io_vmeMtypeWb_1_bits_rob_tag_o),
    .vmeMtypeWb_2_valid_o                  (io_vmeMtypeWb_2_valid_o),
    .vmeMtypeWb_2_bits_data_o              (io_vmeMtypeWb_2_bits_data_o),
    .vmeMtypeWb_2_bits_rob_tag_o           (io_vmeMtypeWb_2_bits_rob_tag_o),
    .vmeMtypeWb_3_valid_o                  (io_vmeMtypeWb_3_valid_o),
    .vmeMtypeWb_3_bits_data_o              (io_vmeMtypeWb_3_bits_data_o),
    .vmeMtypeWb_3_bits_rob_tag_o           (io_vmeMtypeWb_3_bits_rob_tag_o),
    .vmeRt_valid_o                         (io_vmeRt_valid_o),
    .vmeRt_rob_tag_o                       (io_vmeRt_bits_rob_tag_o),
    .vmeRt_is_store_o                      (io_vmeRt_bits_is_store_o),
    .vmeRt_mask_o                          (io_vmeRt_bits_mask_o),
    .vmeRt_idx_o                           (io_vmeRt_bits_idx_o),
    .vmeRt_data_0_o                        (tile[0]),
    .vmeRt_data_1_o                        (tile[1]),
    .vmeRt_data_2_o                        (tile[2]),
    .vmeRt_data_3_o                        (tile[3]),

    // 向量状态回写
    .vcsr_valid_o                          (vector_update),
    .vcsr_vstart_o                         (vector_start),
    .vcsr_xrm_o                            (vector_rm),
    .vcsr_vxsat_o                          (vector_sat),
    .vcsr_ready_i                          (1'b1),

    // 配置快照
    .configStateValid_o                    (config_valid),
    .configVl_o                            (io_configState_bits_vl_o),
    .configVstart_o                        (io_configState_bits_vstart_o),
    .configMa_o                            (io_configState_bits_ma_o),
    .configTa_o                            (io_configState_bits_ta_o),
    .configSew_o                           (io_configState_bits_sew_o),
    .configLmul_o                          (io_configState_bits_lmul_o),
    .configLmulOrig_o                      (io_configState_bits_lmul_orig_o),
    .configVill_o                          (io_configState_bits_vill_o),
    .configAltfmt_o                        (io_configState_bits_altfmt_o),
    .configMtype_o                         (matrix_type),

    // 退休信息，未消费的输出省略
    .rd_rob2rt_o_0_valid_o                 (io_rd_rob2rt_o_0_valid_o),
    .rd_rob2rt_o_0_w_valid_o               (io_rd_rob2rt_o_0_w_valid_o),
    .rd_rob2rt_o_0_w_index_o               (io_rd_rob2rt_o_0_w_index_o),
    .rd_rob2rt_o_0_w_data_o                (io_rd_rob2rt_o_0_w_data_o),
    .rd_rob2rt_o_0_last_uop_valid_o        (io_rd_rob2rt_o_0_last_uop_valid_o),
    .rd_rob2rt_o_0_rob_tag_o               (io_rd_rob2rt_o_0_rob_tag_o),
    .rd_rob2rt_o_1_valid_o                 (io_rd_rob2rt_o_1_valid_o),
    .rd_rob2rt_o_1_w_valid_o               (io_rd_rob2rt_o_1_w_valid_o),
    .rd_rob2rt_o_1_w_index_o               (io_rd_rob2rt_o_1_w_index_o),
    .rd_rob2rt_o_1_w_data_o                (io_rd_rob2rt_o_1_w_data_o),
    .rd_rob2rt_o_1_last_uop_valid_o        (io_rd_rob2rt_o_1_last_uop_valid_o),
    .rd_rob2rt_o_1_rob_tag_o               (io_rd_rob2rt_o_1_rob_tag_o),
    .rd_rob2rt_o_2_valid_o                 (io_rd_rob2rt_o_2_valid_o),
    .rd_rob2rt_o_2_w_valid_o               (io_rd_rob2rt_o_2_w_valid_o),
    .rd_rob2rt_o_2_w_index_o               (io_rd_rob2rt_o_2_w_index_o),
    .rd_rob2rt_o_2_w_data_o                (io_rd_rob2rt_o_2_w_data_o),
    .rd_rob2rt_o_2_last_uop_valid_o        (io_rd_rob2rt_o_2_last_uop_valid_o),
    .rd_rob2rt_o_2_rob_tag_o               (io_rd_rob2rt_o_2_rob_tag_o),
    .rd_rob2rt_o_3_valid_o                 (io_rd_rob2rt_o_3_valid_o),
    .rd_rob2rt_o_3_w_valid_o               (io_rd_rob2rt_o_3_w_valid_o),
    .rd_rob2rt_o_3_w_index_o               (io_rd_rob2rt_o_3_w_index_o),
    .rd_rob2rt_o_3_w_data_o                (io_rd_rob2rt_o_3_w_data_o),
    .rd_rob2rt_o_3_last_uop_valid_o        (io_rd_rob2rt_o_3_last_uop_valid_o),
    .rd_rob2rt_o_3_rob_tag_o               (io_rd_rob2rt_o_3_rob_tag_o),
    .rd_rob2rt_o_4_valid_o                 (io_rd_rob2rt_o_4_valid_o),
    .rd_rob2rt_o_4_w_valid_o               (io_rd_rob2rt_o_4_w_valid_o),
    .rd_rob2rt_o_4_w_index_o               (io_rd_rob2rt_o_4_w_index_o),
    .rd_rob2rt_o_4_w_data_o                (io_rd_rob2rt_o_4_w_data_o),
    .rd_rob2rt_o_4_last_uop_valid_o        (io_rd_rob2rt_o_4_last_uop_valid_o),
    .rd_rob2rt_o_4_rob_tag_o               (io_rd_rob2rt_o_4_rob_tag_o),
    .rd_rob2rt_o_5_valid_o                 (io_rd_rob2rt_o_5_valid_o),
    .rd_rob2rt_o_5_w_valid_o               (io_rd_rob2rt_o_5_w_valid_o),
    .rd_rob2rt_o_5_w_index_o               (io_rd_rob2rt_o_5_w_index_o),
    .rd_rob2rt_o_5_w_data_o                (io_rd_rob2rt_o_5_w_data_o),
    .rd_rob2rt_o_5_last_uop_valid_o        (io_rd_rob2rt_o_5_last_uop_valid_o),
    .rd_rob2rt_o_5_rob_tag_o               (io_rd_rob2rt_o_5_rob_tag_o),

    // 陷阱
    .trap_valid_o                          (io_trap_valid_o),
    .trap_bits_pc_o                        (io_trap_bits_pc_o),
    .trap_bits_opcode_o                    (io_trap_bits_opcode_o),
    .trap_bits_bits_o                      (io_trap_bits_bits_o),
    .trap_bits_rob_tag_o                   (io_trap_bits_rob_tag_o),

    // 饱和与浮点标志
    .wr_vxsat_valid_o                    (sat_valid),
    .wr_vxsat_o                          (sat_event),
    .wr_fflags_valid_o                   (io_csr_fflags_valid_o),
    .wr_fflags_o                         (io_csr_fflags_bits_o)
  );
endmodule
