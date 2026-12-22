// score 处理标量指令和访存。rvvCore 接收向量指令并返回完成信息。二者共用门控时钟和软复位。
// 原始实现  hdl/chisel/src/coralnpu/Core.scala
// 直接子实例  SCore ×1   RvvCoreShim ×1
// Derived from Google CoralNPU · Apache-2.0 · modified for hierarchical Verilog
// 03   执行 · 取指与访存走两座独立的桥，标量核向向量核派发运算
`default_nettype none
module M4Core(
    input wire [273:0]   fabric_to_core_i,  // 输入 to core
    output wire [290:0]   core_to_control_o,  // 输出 core to 控制
    output wire [97:0]    core_to_debug_o,  // 输出 core to 调试
    output wire [228:0]   core_to_fabric_o,  // 输出 core to
    input wire [144:0]   debug_to_core_i,  // 输入 调试 to core
    input wire [36:0]    control_to_core_i,  // 输入 控制 to core
    output wire           debug_mode_o,  // 输出 调试 模式
    input wire           halt_request_i,  // 输入 halt 请求
    input wire           io_aresetn_i,  // 输入 复位
    input wire           io_te_i  // 输入 测试使能
);
  wire           _lsuBridge_io_tl_h_a_ready;
  wire           _lsuBridge_io_tl_h_d_valid;
  wire [5:0]     _lsuBridge_io_tl_h_d_bits_source;
  wire [127:0]   _lsuBridge_io_tl_h_d_bits_data;
  wire           _lsuBridge_io_tl_h_d_bits_error;
  wire           _fetchBridge_io_tl_h_a_ready;
  wire           _fetchBridge_io_tl_h_d_valid;
  wire [5:0]     _fetchBridge_io_tl_h_d_bits_source;
  wire [127:0]   _fetchBridge_io_tl_h_d_bits_data;
  wire           _fetchBridge_io_tl_h_d_bits_error;
  wire [31:0]    _core_io_csr_out_value_0;
  wire [31:0]    _core_io_csr_out_value_1;
  wire [31:0]    _core_io_csr_out_value_2;
  wire [31:0]    _core_io_csr_out_value_3;
  wire [31:0]    _core_io_csr_out_value_4;
  wire [31:0]    _core_io_csr_out_value_5;
  wire [31:0]    _core_io_csr_out_value_6;
  wire [31:0]    _core_io_csr_out_value_7;
  wire [31:0]    _core_io_csr_out_value_8;
  wire           _core_io_halted;
  wire           _core_io_fault;
  wire           _core_io_wfi;
  wire           _core_io_dm_csr_rd_valid;
  wire [31:0]    _core_io_dm_csr_rd_bits;
  wire           _core_io_dm_scalar_rd_ready;
  wire [31:0]    _core_io_dm_scalar_rs_data;
  wire [22:0]    _core_io_dm_float_rs_data_mantissa;
  wire [7:0]     _core_io_dm_float_rs_data_exponent;
  wire           _core_io_dm_float_rs_data_sign;
  wire           _core_io_tlul_fetch_a_valid;
  wire [5:0]     _core_io_tlul_fetch_a_bits_source;
  wire [31:0]    _core_io_tlul_fetch_a_bits_address;
  wire           _core_io_tlul_lsu_a_valid;
  wire [2:0]     _core_io_tlul_lsu_a_bits_opcode;
  wire [3:0]     _core_io_tlul_lsu_a_bits_size;
  wire [5:0]     _core_io_tlul_lsu_a_bits_source;
  wire [31:0]    _core_io_tlul_lsu_a_bits_address;
  wire [15:0]    _core_io_tlul_lsu_a_bits_mask;
  wire [127:0]   _core_io_tlul_lsu_a_bits_data;
  wire           _dm_io_csr_valid;
  wire [4:0]     _dm_io_csr_bits_addr;
  wire [11:0]    _dm_io_csr_bits_index;
  wire [4:0]     _dm_io_csr_bits_rs1;
  wire [1:0]     _dm_io_csr_bits_op;
  wire [31:0]    _dm_io_csr_rs1;
  wire           _dm_io_scalar_rd_valid;
  wire [4:0]     _dm_io_scalar_rd_bits_addr;
  wire [31:0]    _dm_io_scalar_rd_bits_data;
  wire [4:0]     _dm_io_scalar_rs_idx;
  wire           _dm_io_float_rd_valid;
  wire [4:0]     _dm_io_float_rd_addr;
  wire [22:0]    _dm_io_float_rd_data_mantissa;
  wire [7:0]     _dm_io_float_rd_data_exponent;
  wire           _dm_io_float_rd_data_sign;
  wire           _dm_io_float_rs_valid;
  wire [4:0]     _dm_io_float_rs_addr;
  wire           _dm_io_resumereq_0;
  wire           core_clk;
  wire [31:0]    _csr_io_pcStart;
  wire           irq_reg;
  wire           timer_irq_reg;
  wire           software_irq_reg;
  wire           soft_reset_req;

  // fabric → core，从高位到低位
  assign {
      _lsuBridge_io_tl_h_a_ready,
      _lsuBridge_io_tl_h_d_valid,
      _lsuBridge_io_tl_h_d_bits_source,
      _lsuBridge_io_tl_h_d_bits_data,
      _lsuBridge_io_tl_h_d_bits_error,
      _fetchBridge_io_tl_h_a_ready,
      _fetchBridge_io_tl_h_d_valid,
      _fetchBridge_io_tl_h_d_bits_source,
      _fetchBridge_io_tl_h_d_bits_data,
      _fetchBridge_io_tl_h_d_bits_error
  } = fabric_to_core_i;

  // core → control，从高位到低位
  assign core_to_control_o = {
      _core_io_csr_out_value_0,
      _core_io_csr_out_value_1,
      _core_io_csr_out_value_2,
      _core_io_csr_out_value_3,
      _core_io_csr_out_value_4,
      _core_io_csr_out_value_5,
      _core_io_csr_out_value_6,
      _core_io_csr_out_value_7,
      _core_io_csr_out_value_8,
      _core_io_halted,
      _core_io_fault,
      _core_io_wfi
  };

  // core → debug，从高位到低位
  assign core_to_debug_o = {
      _core_io_dm_csr_rd_valid,
      _core_io_dm_csr_rd_bits,
      _core_io_dm_scalar_rd_ready,
      _core_io_dm_scalar_rs_data,
      _core_io_dm_float_rs_data_mantissa,
      _core_io_dm_float_rs_data_exponent,
      _core_io_dm_float_rs_data_sign
  };

  // core → fabric，从高位到低位
  assign core_to_fabric_o = {
      _core_io_tlul_fetch_a_valid,
      _core_io_tlul_fetch_a_bits_source,
      _core_io_tlul_fetch_a_bits_address,
      _core_io_tlul_lsu_a_valid,
      _core_io_tlul_lsu_a_bits_opcode,
      _core_io_tlul_lsu_a_bits_size,
      _core_io_tlul_lsu_a_bits_source,
      _core_io_tlul_lsu_a_bits_address,
      _core_io_tlul_lsu_a_bits_mask,
      _core_io_tlul_lsu_a_bits_data
  };

  // debug → core，从高位到低位
  assign {
      _dm_io_csr_valid,
      _dm_io_csr_bits_addr,
      _dm_io_csr_bits_index,
      _dm_io_csr_bits_rs1,
      _dm_io_csr_bits_op,
      _dm_io_csr_rs1,
      _dm_io_scalar_rd_valid,
      _dm_io_scalar_rd_bits_addr,
      _dm_io_scalar_rd_bits_data,
      _dm_io_scalar_rs_idx,
      _dm_io_float_rd_valid,
      _dm_io_float_rd_addr,
      _dm_io_float_rd_data_mantissa,
      _dm_io_float_rd_data_exponent,
      _dm_io_float_rd_data_sign,
      _dm_io_float_rs_valid,
      _dm_io_float_rs_addr,
      _dm_io_resumereq_0
  } = debug_to_core_i;

  // control → core，从高位到低位
  assign {
      core_clk,
      _csr_io_pcStart,
      irq_reg,
      timer_irq_reg,
      software_irq_reg,
      soft_reset_req
  } = control_to_core_i;

  // 信号按原 Core.scala 的端口顺序连接。
  wire           clock;
  wire           reset;
  wire [31:0]    io_csr_in_value_0;
  wire [31:0]    io_csr_out_value_0;
  wire [31:0]    io_csr_out_value_1;
  wire [31:0]    io_csr_out_value_2;
  wire [31:0]    io_csr_out_value_3;
  wire [31:0]    io_csr_out_value_4;
  wire [31:0]    io_csr_out_value_5;
  wire [31:0]    io_csr_out_value_6;
  wire [31:0]    io_csr_out_value_7;
  wire [31:0]    io_csr_out_value_8;
  wire           io_halted;
  wire           io_fault;
  wire           io_wfi;
  wire           io_irq;
  wire           io_timer_irq;
  wire           io_software_irq;
  wire           io_dm_debug_req;
  wire           io_dm_resume_req;
  wire           io_dm_csr_valid;
  wire [4:0]     io_dm_csr_bits_addr;
  wire [11:0]    io_dm_csr_bits_index;
  wire [4:0]     io_dm_csr_bits_rs1;
  wire [1:0]     io_dm_csr_bits_op;
  wire [31:0]    io_dm_csr_rs1;
  wire           io_dm_csr_rd_valid;
  wire [31:0]    io_dm_csr_rd_bits;
  wire           io_dm_scalar_rd_ready;
  wire           io_dm_scalar_rd_valid;
  wire [4:0]     io_dm_scalar_rd_bits_addr;
  wire [31:0]    io_dm_scalar_rd_bits_data;
  wire [4:0]     io_dm_scalar_rs_idx;
  wire [31:0]    io_dm_scalar_rs_data;
  wire           io_dm_float_rd_valid;
  wire [4:0]     io_dm_float_rd_addr;
  wire [22:0]    io_dm_float_rd_data_mantissa;
  wire [7:0]     io_dm_float_rd_data_exponent;
  wire           io_dm_float_rd_data_sign;
  wire           io_dm_float_rs_valid;
  wire [4:0]     io_dm_float_rs_addr;
  wire [22:0]    io_dm_float_rs_data_mantissa;
  wire [7:0]     io_dm_float_rs_data_exponent;
  wire           io_dm_float_rs_data_sign;
  wire           io_dm_debug_mode;
  wire           io_tlul_fetch_a_ready;
  wire           io_tlul_fetch_a_valid;
  wire [5:0]     io_tlul_fetch_a_bits_source;
  wire [31:0]    io_tlul_fetch_a_bits_address;
  wire           io_tlul_fetch_d_valid;
  wire [5:0]     io_tlul_fetch_d_bits_source;
  wire [127:0]   io_tlul_fetch_d_bits_data;
  wire           io_tlul_fetch_d_bits_error;
  wire           io_tlul_lsu_a_ready;
  wire           io_tlul_lsu_a_valid;
  wire [2:0]     io_tlul_lsu_a_bits_opcode;
  wire [3:0]     io_tlul_lsu_a_bits_size;
  wire [5:0]     io_tlul_lsu_a_bits_source;
  wire [31:0]    io_tlul_lsu_a_bits_address;
  wire [15:0]    io_tlul_lsu_a_bits_mask;
  wire [127:0]   io_tlul_lsu_a_bits_data;
  wire           io_tlul_lsu_d_valid;
  wire [5:0]     io_tlul_lsu_d_bits_source;
  wire [127:0]   io_tlul_lsu_d_bits_data;
  wire           io_tlul_lsu_d_bits_error;
  assign clock = core_clk;
  assign reset = io_te_i ? ~io_aresetn_i : soft_reset_req;
  assign io_csr_in_value_0 = _csr_io_pcStart;
  assign _core_io_csr_out_value_0 = io_csr_out_value_0;
  assign _core_io_csr_out_value_1 = io_csr_out_value_1;
  assign _core_io_csr_out_value_2 = io_csr_out_value_2;
  assign _core_io_csr_out_value_3 = io_csr_out_value_3;
  assign _core_io_csr_out_value_4 = io_csr_out_value_4;
  assign _core_io_csr_out_value_5 = io_csr_out_value_5;
  assign _core_io_csr_out_value_6 = io_csr_out_value_6;
  assign _core_io_csr_out_value_7 = io_csr_out_value_7;
  assign _core_io_csr_out_value_8 = io_csr_out_value_8;
  assign _core_io_halted = io_halted;
  assign _core_io_fault = io_fault;
  assign _core_io_wfi = io_wfi;
  assign io_irq = irq_reg | halt_request_i;
  assign io_timer_irq = timer_irq_reg;
  assign io_software_irq = software_irq_reg;
  assign io_dm_debug_req = halt_request_i;
  assign io_dm_resume_req = _dm_io_resumereq_0;
  assign io_dm_csr_valid = _dm_io_csr_valid;
  assign io_dm_csr_bits_addr = _dm_io_csr_bits_addr;
  assign io_dm_csr_bits_index = _dm_io_csr_bits_index;
  assign io_dm_csr_bits_rs1 = _dm_io_csr_bits_rs1;
  assign io_dm_csr_bits_op = _dm_io_csr_bits_op;
  assign io_dm_csr_rs1 = _dm_io_csr_rs1;
  assign _core_io_dm_csr_rd_valid = io_dm_csr_rd_valid;
  assign _core_io_dm_csr_rd_bits = io_dm_csr_rd_bits;
  assign _core_io_dm_scalar_rd_ready = io_dm_scalar_rd_ready;
  assign io_dm_scalar_rd_valid = _dm_io_scalar_rd_valid;
  assign io_dm_scalar_rd_bits_addr = _dm_io_scalar_rd_bits_addr;
  assign io_dm_scalar_rd_bits_data = _dm_io_scalar_rd_bits_data;
  assign io_dm_scalar_rs_idx = _dm_io_scalar_rs_idx;
  assign _core_io_dm_scalar_rs_data = io_dm_scalar_rs_data;
  assign io_dm_float_rd_valid = _dm_io_float_rd_valid;
  assign io_dm_float_rd_addr = _dm_io_float_rd_addr;
  assign io_dm_float_rd_data_mantissa = _dm_io_float_rd_data_mantissa;
  assign io_dm_float_rd_data_exponent = _dm_io_float_rd_data_exponent;
  assign io_dm_float_rd_data_sign = _dm_io_float_rd_data_sign;
  assign io_dm_float_rs_valid = _dm_io_float_rs_valid;
  assign io_dm_float_rs_addr = _dm_io_float_rs_addr;
  assign _core_io_dm_float_rs_data_mantissa = io_dm_float_rs_data_mantissa;
  assign _core_io_dm_float_rs_data_exponent = io_dm_float_rs_data_exponent;
  assign _core_io_dm_float_rs_data_sign = io_dm_float_rs_data_sign;
  assign debug_mode_o = io_dm_debug_mode;
  assign io_tlul_fetch_a_ready = _fetchBridge_io_tl_h_a_ready;
  assign _core_io_tlul_fetch_a_valid = io_tlul_fetch_a_valid;
  assign _core_io_tlul_fetch_a_bits_source = io_tlul_fetch_a_bits_source;
  assign _core_io_tlul_fetch_a_bits_address = io_tlul_fetch_a_bits_address;
  assign io_tlul_fetch_d_valid = _fetchBridge_io_tl_h_d_valid;
  assign io_tlul_fetch_d_bits_source = _fetchBridge_io_tl_h_d_bits_source;
  assign io_tlul_fetch_d_bits_data = _fetchBridge_io_tl_h_d_bits_data;
  assign io_tlul_fetch_d_bits_error = _fetchBridge_io_tl_h_d_bits_error;
  assign io_tlul_lsu_a_ready = _lsuBridge_io_tl_h_a_ready;
  assign _core_io_tlul_lsu_a_valid = io_tlul_lsu_a_valid;
  assign _core_io_tlul_lsu_a_bits_opcode = io_tlul_lsu_a_bits_opcode;
  assign _core_io_tlul_lsu_a_bits_size = io_tlul_lsu_a_bits_size;
  assign _core_io_tlul_lsu_a_bits_source = io_tlul_lsu_a_bits_source;
  assign _core_io_tlul_lsu_a_bits_address = io_tlul_lsu_a_bits_address;
  assign _core_io_tlul_lsu_a_bits_mask = io_tlul_lsu_a_bits_mask;
  assign _core_io_tlul_lsu_a_bits_data = io_tlul_lsu_a_bits_data;
  assign io_tlul_lsu_d_valid = _lsuBridge_io_tl_h_d_valid;
  assign io_tlul_lsu_d_bits_source = _lsuBridge_io_tl_h_d_bits_source;
  assign io_tlul_lsu_d_bits_data = _lsuBridge_io_tl_h_d_bits_data;
  assign io_tlul_lsu_d_bits_error = _lsuBridge_io_tl_h_d_bits_error;


  wire         _rvvCore_io_inst_0_ready;
  wire         _rvvCore_io_inst_1_ready;
  wire         _rvvCore_io_inst_2_ready;
  wire         _rvvCore_io_inst_3_ready;
  wire         _rvvCore_io_rd_0_valid;
  wire [4:0]   _rvvCore_io_rd_0_bits_addr;
  wire [31:0]  _rvvCore_io_rd_0_bits_data;
  wire         _rvvCore_io_rd_1_valid;
  wire [4:0]   _rvvCore_io_rd_1_bits_addr;
  wire [31:0]  _rvvCore_io_rd_1_bits_data;
  wire         _rvvCore_io_rd_2_valid;
  wire [4:0]   _rvvCore_io_rd_2_bits_addr;
  wire [31:0]  _rvvCore_io_rd_2_bits_data;
  wire         _rvvCore_io_rd_3_valid;
  wire [4:0]   _rvvCore_io_rd_3_bits_addr;
  wire [31:0]  _rvvCore_io_rd_3_bits_data;
  wire         _rvvCore_io_rvv2lsu_0_valid;
  wire         _rvvCore_io_rvv2lsu_0_bits_idx_valid;
  wire [127:0] _rvvCore_io_rvv2lsu_0_bits_idx_bits_data;
  wire         _rvvCore_io_rvv2lsu_0_bits_vregfile_valid;
  wire [127:0] _rvvCore_io_rvv2lsu_0_bits_vregfile_bits_data;
  wire         _rvvCore_io_rvv2lsu_0_bits_mask_valid;
  wire [15:0]  _rvvCore_io_rvv2lsu_0_bits_mask_bits;
  wire         _rvvCore_io_lsu2rvv_0_ready;
  wire         _rvvCore_io_vme2lsu_valid;
  wire [127:0] _rvvCore_io_vme2lsu_bits_data;
  wire         _rvvCore_io_lsu2vme_ready;
  wire         _rvvCore_io_configState_valid;
  wire [7:0]   _rvvCore_io_configState_bits_vl;
  wire [6:0]   _rvvCore_io_configState_bits_vstart;
  wire         _rvvCore_io_configState_bits_ma;
  wire         _rvvCore_io_configState_bits_ta;
  wire [2:0]   _rvvCore_io_configState_bits_sew;
  wire [2:0]   _rvvCore_io_configState_bits_lmul;
  wire [2:0]   _rvvCore_io_configState_bits_lmul_orig;
  wire         _rvvCore_io_configState_bits_vill;
  wire         _rvvCore_io_configState_bits_altfmt;
  wire [31:0]  _rvvCore_io_configState_bits_mtype;
  wire [1:0]   _rvvCore_io_configState_bits_mtwiden;
  wire         _rvvCore_io_async_rd_valid;
  wire [4:0]   _rvvCore_io_async_rd_bits_addr;
  wire [31:0]  _rvvCore_io_async_rd_bits_data;
  wire         _rvvCore_io_async_frd_valid;
  wire [4:0]   _rvvCore_io_async_frd_bits_addr;
  wire [31:0]  _rvvCore_io_async_frd_bits_data;
  wire         _rvvCore_io_trap_valid;
  wire [31:0]  _rvvCore_io_trap_bits_pc;
  wire [1:0]   _rvvCore_io_trap_bits_opcode;
  wire [24:0]  _rvvCore_io_trap_bits_bits;
  wire [3:0]   _rvvCore_io_trap_bits_rob_tag;
  wire [6:0]   _rvvCore_io_csr_vstart;
  wire [1:0]   _rvvCore_io_csr_vxrm;
  wire         _rvvCore_io_csr_vxsat;
  wire         _rvvCore_io_csr_fflags_valid;
  wire [4:0]   _rvvCore_io_csr_fflags_bits;
  wire         _rvvCore_io_rvv_idle;
  wire [3:0]   _rvvCore_io_queue_capacity;
  wire         _rvvCore_io_rd_rob2rt_o_0_valid;
  wire         _rvvCore_io_rd_rob2rt_o_0_w_valid;
  wire [4:0]   _rvvCore_io_rd_rob2rt_o_0_w_index;
  wire [127:0] _rvvCore_io_rd_rob2rt_o_0_w_data;
  wire         _rvvCore_io_rd_rob2rt_o_0_last_uop_valid;
  wire [3:0]   _rvvCore_io_rd_rob2rt_o_0_rob_tag;
  wire         _rvvCore_io_rd_rob2rt_o_1_valid;
  wire         _rvvCore_io_rd_rob2rt_o_1_w_valid;
  wire [4:0]   _rvvCore_io_rd_rob2rt_o_1_w_index;
  wire [127:0] _rvvCore_io_rd_rob2rt_o_1_w_data;
  wire         _rvvCore_io_rd_rob2rt_o_1_last_uop_valid;
  wire [3:0]   _rvvCore_io_rd_rob2rt_o_1_rob_tag;
  wire         _rvvCore_io_rd_rob2rt_o_2_valid;
  wire         _rvvCore_io_rd_rob2rt_o_2_w_valid;
  wire [4:0]   _rvvCore_io_rd_rob2rt_o_2_w_index;
  wire [127:0] _rvvCore_io_rd_rob2rt_o_2_w_data;
  wire         _rvvCore_io_rd_rob2rt_o_2_last_uop_valid;
  wire [3:0]   _rvvCore_io_rd_rob2rt_o_2_rob_tag;
  wire         _rvvCore_io_rd_rob2rt_o_3_valid;
  wire         _rvvCore_io_rd_rob2rt_o_3_w_valid;
  wire [4:0]   _rvvCore_io_rd_rob2rt_o_3_w_index;
  wire [127:0] _rvvCore_io_rd_rob2rt_o_3_w_data;
  wire         _rvvCore_io_rd_rob2rt_o_3_last_uop_valid;
  wire [3:0]   _rvvCore_io_rd_rob2rt_o_3_rob_tag;
  wire         _rvvCore_io_rd_rob2rt_o_4_valid;
  wire         _rvvCore_io_rd_rob2rt_o_4_w_valid;
  wire [4:0]   _rvvCore_io_rd_rob2rt_o_4_w_index;
  wire [127:0] _rvvCore_io_rd_rob2rt_o_4_w_data;
  wire         _rvvCore_io_rd_rob2rt_o_4_last_uop_valid;
  wire [3:0]   _rvvCore_io_rd_rob2rt_o_4_rob_tag;
  wire         _rvvCore_io_rd_rob2rt_o_5_valid;
  wire         _rvvCore_io_rd_rob2rt_o_5_w_valid;
  wire [4:0]   _rvvCore_io_rd_rob2rt_o_5_w_index;
  wire [127:0] _rvvCore_io_rd_rob2rt_o_5_w_data;
  wire         _rvvCore_io_rd_rob2rt_o_5_last_uop_valid;
  wire [3:0]   _rvvCore_io_rd_rob2rt_o_5_rob_tag;
  wire         _rvvCore_io_vmeRt_valid;
  wire [3:0]   _rvvCore_io_vmeRt_bits_rob_tag;
  wire         _rvvCore_io_vmeRt_bits_is_store;
  wire [3:0]   _rvvCore_io_vmeRt_bits_mask;
  wire [3:0]   _rvvCore_io_vmeRt_bits_idx;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_0;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_1;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_2;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_3;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_4;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_5;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_6;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_7;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_8;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_9;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_10;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_11;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_12;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_13;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_14;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_0_15;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_0;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_1;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_2;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_3;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_4;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_5;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_6;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_7;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_8;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_9;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_10;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_11;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_12;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_13;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_14;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_1_15;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_0;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_1;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_2;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_3;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_4;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_5;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_6;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_7;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_8;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_9;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_10;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_11;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_12;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_13;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_14;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_2_15;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_0;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_1;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_2;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_3;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_4;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_5;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_6;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_7;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_8;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_9;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_10;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_11;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_12;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_13;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_14;
  wire [127:0] _rvvCore_io_vmeRt_bits_data_3_15;
  wire         _rvvCore_io_vmeMtypeWb_0_valid;
  wire [3:0]   _rvvCore_io_vmeMtypeWb_0_bits_rob_tag;
  wire [31:0]  _rvvCore_io_vmeMtypeWb_0_bits_data;
  wire         _rvvCore_io_vmeMtypeWb_1_valid;
  wire [3:0]   _rvvCore_io_vmeMtypeWb_1_bits_rob_tag;
  wire [31:0]  _rvvCore_io_vmeMtypeWb_1_bits_data;
  wire         _rvvCore_io_vmeMtypeWb_2_valid;
  wire [3:0]   _rvvCore_io_vmeMtypeWb_2_bits_rob_tag;
  wire [31:0]  _rvvCore_io_vmeMtypeWb_2_bits_data;
  wire         _rvvCore_io_vmeMtypeWb_3_valid;
  wire [3:0]   _rvvCore_io_vmeMtypeWb_3_bits_rob_tag;
  wire [31:0]  _rvvCore_io_vmeMtypeWb_3_bits_data;
  wire         _score_io_rvvcore_inst_0_valid;
  wire [31:0]  _score_io_rvvcore_inst_0_bits_pc;
  wire [1:0]   _score_io_rvvcore_inst_0_bits_opcode;
  wire [24:0]  _score_io_rvvcore_inst_0_bits_bits;
  wire [3:0]   _score_io_rvvcore_inst_0_bits_rob_tag;
  wire         _score_io_rvvcore_inst_1_valid;
  wire [31:0]  _score_io_rvvcore_inst_1_bits_pc;
  wire [1:0]   _score_io_rvvcore_inst_1_bits_opcode;
  wire [24:0]  _score_io_rvvcore_inst_1_bits_bits;
  wire [3:0]   _score_io_rvvcore_inst_1_bits_rob_tag;
  wire         _score_io_rvvcore_inst_2_valid;
  wire [31:0]  _score_io_rvvcore_inst_2_bits_pc;
  wire [1:0]   _score_io_rvvcore_inst_2_bits_opcode;
  wire [24:0]  _score_io_rvvcore_inst_2_bits_bits;
  wire [3:0]   _score_io_rvvcore_inst_2_bits_rob_tag;
  wire         _score_io_rvvcore_inst_3_valid;
  wire [31:0]  _score_io_rvvcore_inst_3_bits_pc;
  wire [1:0]   _score_io_rvvcore_inst_3_bits_opcode;
  wire [24:0]  _score_io_rvvcore_inst_3_bits_bits;
  wire [3:0]   _score_io_rvvcore_inst_3_bits_rob_tag;
  wire         _score_io_rvvcore_rs_0_valid;
  wire [31:0]  _score_io_rvvcore_rs_0_data;
  wire         _score_io_rvvcore_rs_1_valid;
  wire [31:0]  _score_io_rvvcore_rs_1_data;
  wire         _score_io_rvvcore_rs_2_valid;
  wire [31:0]  _score_io_rvvcore_rs_2_data;
  wire         _score_io_rvvcore_rs_3_valid;
  wire [31:0]  _score_io_rvvcore_rs_3_data;
  wire         _score_io_rvvcore_rs_4_valid;
  wire [31:0]  _score_io_rvvcore_rs_4_data;
  wire         _score_io_rvvcore_rs_5_valid;
  wire [31:0]  _score_io_rvvcore_rs_5_data;
  wire         _score_io_rvvcore_rs_6_valid;
  wire [31:0]  _score_io_rvvcore_rs_6_data;
  wire         _score_io_rvvcore_rs_7_valid;
  wire [31:0]  _score_io_rvvcore_rs_7_data;
  wire [31:0]  _score_io_rvvcore_frs_0;
  wire [31:0]  _score_io_rvvcore_frs_1;
  wire [31:0]  _score_io_rvvcore_frs_2;
  wire [31:0]  _score_io_rvvcore_frs_3;
  wire         _score_io_rvvcore_rvv2lsu_0_ready;
  wire         _score_io_rvvcore_lsu2rvv_0_valid;
  wire [4:0]   _score_io_rvvcore_lsu2rvv_0_bits_addr;
  wire [127:0] _score_io_rvvcore_lsu2rvv_0_bits_data;
  wire         _score_io_rvvcore_lsu2rvv_0_bits_last;
  wire [4:0]   _score_io_rvvcore_lsu2rvv_0_bits_ff_tail_index;
  wire         _score_io_rvvcore_vme2lsu_ready;
  wire         _score_io_rvvcore_lsu2vme_valid;
  wire [127:0] _score_io_rvvcore_lsu2vme_bits_data;
  wire         _score_io_rvvcore_async_rd_ready;
  wire         _score_io_rvvcore_async_frd_ready;
  wire [2:0]   _score_io_rvvcore_csr_frm;
  wire         _score_io_rvvcore_csr_vstart_write_valid;
  wire [6:0]   _score_io_rvvcore_csr_vstart_write_bits;
  wire         _score_io_rvvcore_csr_vxrm_write_valid;
  wire [1:0]   _score_io_rvvcore_csr_vxrm_write_bits;
  wire         _score_io_rvvcore_csr_vxsat_write_valid;
  wire         _score_io_rvvcore_csr_vxsat_write_bits;
  wire         _score_io_rvvcore_flush;
  wire         _score_io_rvvcore_clear_vstart;
  wire         _score_io_rvvcore_vl_update_valid;
  wire [7:0]   _score_io_rvvcore_vl_update_bits;
  // 01 标量发射、整数与浮点执行、访存、提交。

  // score  |  取指 fetch → 发射 dispatch → 执行 → retirement_buffer
  SCore score (
    .clock_i                                             (clock),
    .reset_i                                             (reset),
    .io_csr_in_value_0_i                                 (io_csr_in_value_0),
    .io_csr_out_value_0_o                                (io_csr_out_value_0),
    .io_csr_out_value_1_o                                (io_csr_out_value_1),
    .io_csr_out_value_2_o                                (io_csr_out_value_2),
    .io_csr_out_value_3_o                                (io_csr_out_value_3),
    .io_csr_out_value_4_o                                (io_csr_out_value_4),
    .io_csr_out_value_5_o                                (io_csr_out_value_5),
    .io_csr_out_value_6_o                                (io_csr_out_value_6),
    .io_csr_out_value_7_o                                (io_csr_out_value_7),
    .io_csr_out_value_8_o                                (io_csr_out_value_8),
    .io_halted_o                                         (io_halted),
    .io_fault_o                                          (io_fault),
    .io_wfi_o                                            (io_wfi),
    .io_irq_i                                            (io_irq),
    .io_dm_debug_req_i                                   (io_dm_debug_req),
    .io_dm_resume_req_i                                  (io_dm_resume_req),
    .io_dm_csr_valid_i                                   (io_dm_csr_valid),
    .io_dm_csr_bits_addr_i                               (io_dm_csr_bits_addr),
    .io_dm_csr_bits_index_i                              (io_dm_csr_bits_index),
    .io_dm_csr_bits_rs1_i                                (io_dm_csr_bits_rs1),
    .io_dm_csr_bits_op_i                                 (io_dm_csr_bits_op),
    .io_dm_csr_rs1_i                                     (io_dm_csr_rs1),
    .io_dm_csr_rd_valid_o                                (io_dm_csr_rd_valid),
    .io_dm_csr_rd_bits_o                                 (io_dm_csr_rd_bits),
    .io_dm_scalar_rd_ready_o                             (io_dm_scalar_rd_ready),
    .io_dm_scalar_rd_valid_i                             (io_dm_scalar_rd_valid),
    .io_dm_scalar_rd_bits_addr_i                         (io_dm_scalar_rd_bits_addr),
    .io_dm_scalar_rd_bits_data_i                         (io_dm_scalar_rd_bits_data),
    .io_dm_scalar_rs_idx_i                               (io_dm_scalar_rs_idx),
    .io_dm_scalar_rs_data_o                              (io_dm_scalar_rs_data),
    .io_dm_float_rd_valid_i                              (io_dm_float_rd_valid),
    .io_dm_float_rd_addr_i                               (io_dm_float_rd_addr),
    .io_dm_float_rd_data_mantissa_i                      (io_dm_float_rd_data_mantissa),
    .io_dm_float_rd_data_exponent_i                      (io_dm_float_rd_data_exponent),
    .io_dm_float_rd_data_sign_i                          (io_dm_float_rd_data_sign),
    .io_dm_float_rs_valid_i                              (io_dm_float_rs_valid),
    .io_dm_float_rs_addr_i                               (io_dm_float_rs_addr),
    .io_dm_float_rs_data_mantissa_o                      (io_dm_float_rs_data_mantissa),
    .io_dm_float_rs_data_exponent_o                      (io_dm_float_rs_data_exponent),
    .io_dm_float_rs_data_sign_o                          (io_dm_float_rs_data_sign),
    .io_dm_debug_mode_o                                  (io_dm_debug_mode),
    .io_timer_irq_i                                      (io_timer_irq),
    .io_software_irq_i                                   (io_software_irq),
    .io_tlul_fetch_a_ready_i                             (io_tlul_fetch_a_ready),
    .io_tlul_fetch_a_valid_o                             (io_tlul_fetch_a_valid),
    .io_tlul_fetch_a_bits_source_o                       (io_tlul_fetch_a_bits_source),
    .io_tlul_fetch_a_bits_address_o                      (io_tlul_fetch_a_bits_address),
    .io_tlul_fetch_d_valid_i                             (io_tlul_fetch_d_valid),
    .io_tlul_fetch_d_bits_source_i                       (io_tlul_fetch_d_bits_source),
    .io_tlul_fetch_d_bits_data_i                         (io_tlul_fetch_d_bits_data),
    .io_tlul_fetch_d_bits_error_i                        (io_tlul_fetch_d_bits_error),
    .io_tlul_lsu_a_ready_i                               (io_tlul_lsu_a_ready),
    .io_tlul_lsu_a_valid_o                               (io_tlul_lsu_a_valid),
    .io_tlul_lsu_a_bits_opcode_o                         (io_tlul_lsu_a_bits_opcode),
    .io_tlul_lsu_a_bits_size_o                           (io_tlul_lsu_a_bits_size),
    .io_tlul_lsu_a_bits_source_o                         (io_tlul_lsu_a_bits_source),
    .io_tlul_lsu_a_bits_address_o                        (io_tlul_lsu_a_bits_address),
    .io_tlul_lsu_a_bits_mask_o                           (io_tlul_lsu_a_bits_mask),
    .io_tlul_lsu_a_bits_data_o                           (io_tlul_lsu_a_bits_data),
    .io_tlul_lsu_d_valid_i                               (io_tlul_lsu_d_valid),
    .io_tlul_lsu_d_bits_source_i                         (io_tlul_lsu_d_bits_source),
    .io_tlul_lsu_d_bits_data_i                           (io_tlul_lsu_d_bits_data),
    .io_tlul_lsu_d_bits_error_i                          (io_tlul_lsu_d_bits_error),
    .io_rvvcore_inst_0_ready_i                           (_rvvCore_io_inst_0_ready),
    .io_rvvcore_inst_0_valid_o                           (_score_io_rvvcore_inst_0_valid),
    .io_rvvcore_inst_0_bits_pc_o                         (_score_io_rvvcore_inst_0_bits_pc),
    .io_rvvcore_inst_0_bits_opcode_o
      (_score_io_rvvcore_inst_0_bits_opcode),
    .io_rvvcore_inst_0_bits_bits_o
      (_score_io_rvvcore_inst_0_bits_bits),
    .io_rvvcore_inst_0_bits_rob_tag_o
      (_score_io_rvvcore_inst_0_bits_rob_tag),
    .io_rvvcore_inst_1_ready_i                           (_rvvCore_io_inst_1_ready),
    .io_rvvcore_inst_1_valid_o                           (_score_io_rvvcore_inst_1_valid),
    .io_rvvcore_inst_1_bits_pc_o                         (_score_io_rvvcore_inst_1_bits_pc),
    .io_rvvcore_inst_1_bits_opcode_o
      (_score_io_rvvcore_inst_1_bits_opcode),
    .io_rvvcore_inst_1_bits_bits_o
      (_score_io_rvvcore_inst_1_bits_bits),
    .io_rvvcore_inst_1_bits_rob_tag_o
      (_score_io_rvvcore_inst_1_bits_rob_tag),
    .io_rvvcore_inst_2_ready_i                           (_rvvCore_io_inst_2_ready),
    .io_rvvcore_inst_2_valid_o                           (_score_io_rvvcore_inst_2_valid),
    .io_rvvcore_inst_2_bits_pc_o                         (_score_io_rvvcore_inst_2_bits_pc),
    .io_rvvcore_inst_2_bits_opcode_o
      (_score_io_rvvcore_inst_2_bits_opcode),
    .io_rvvcore_inst_2_bits_bits_o
      (_score_io_rvvcore_inst_2_bits_bits),
    .io_rvvcore_inst_2_bits_rob_tag_o
      (_score_io_rvvcore_inst_2_bits_rob_tag),
    .io_rvvcore_inst_3_ready_i                           (_rvvCore_io_inst_3_ready),
    .io_rvvcore_inst_3_valid_o                           (_score_io_rvvcore_inst_3_valid),
    .io_rvvcore_inst_3_bits_pc_o                         (_score_io_rvvcore_inst_3_bits_pc),
    .io_rvvcore_inst_3_bits_opcode_o
      (_score_io_rvvcore_inst_3_bits_opcode),
    .io_rvvcore_inst_3_bits_bits_o
      (_score_io_rvvcore_inst_3_bits_bits),
    .io_rvvcore_inst_3_bits_rob_tag_o
      (_score_io_rvvcore_inst_3_bits_rob_tag),
    .io_rvvcore_rs_0_valid_o                             (_score_io_rvvcore_rs_0_valid),
    .io_rvvcore_rs_0_data_o                              (_score_io_rvvcore_rs_0_data),
    .io_rvvcore_rs_1_valid_o                             (_score_io_rvvcore_rs_1_valid),
    .io_rvvcore_rs_1_data_o                              (_score_io_rvvcore_rs_1_data),
    .io_rvvcore_rs_2_valid_o                             (_score_io_rvvcore_rs_2_valid),
    .io_rvvcore_rs_2_data_o                              (_score_io_rvvcore_rs_2_data),
    .io_rvvcore_rs_3_valid_o                             (_score_io_rvvcore_rs_3_valid),
    .io_rvvcore_rs_3_data_o                              (_score_io_rvvcore_rs_3_data),
    .io_rvvcore_rs_4_valid_o                             (_score_io_rvvcore_rs_4_valid),
    .io_rvvcore_rs_4_data_o                              (_score_io_rvvcore_rs_4_data),
    .io_rvvcore_rs_5_valid_o                             (_score_io_rvvcore_rs_5_valid),
    .io_rvvcore_rs_5_data_o                              (_score_io_rvvcore_rs_5_data),
    .io_rvvcore_rs_6_valid_o                             (_score_io_rvvcore_rs_6_valid),
    .io_rvvcore_rs_6_data_o                              (_score_io_rvvcore_rs_6_data),
    .io_rvvcore_rs_7_valid_o                             (_score_io_rvvcore_rs_7_valid),
    .io_rvvcore_rs_7_data_o                              (_score_io_rvvcore_rs_7_data),
    .io_rvvcore_rd_0_valid_i                             (_rvvCore_io_rd_0_valid),
    .io_rvvcore_rd_0_bits_addr_i                         (_rvvCore_io_rd_0_bits_addr),
    .io_rvvcore_rd_0_bits_data_i                         (_rvvCore_io_rd_0_bits_data),
    .io_rvvcore_rd_1_valid_i                             (_rvvCore_io_rd_1_valid),
    .io_rvvcore_rd_1_bits_addr_i                         (_rvvCore_io_rd_1_bits_addr),
    .io_rvvcore_rd_1_bits_data_i                         (_rvvCore_io_rd_1_bits_data),
    .io_rvvcore_rd_2_valid_i                             (_rvvCore_io_rd_2_valid),
    .io_rvvcore_rd_2_bits_addr_i                         (_rvvCore_io_rd_2_bits_addr),
    .io_rvvcore_rd_2_bits_data_i                         (_rvvCore_io_rd_2_bits_data),
    .io_rvvcore_rd_3_valid_i                             (_rvvCore_io_rd_3_valid),
    .io_rvvcore_rd_3_bits_addr_i                         (_rvvCore_io_rd_3_bits_addr),
    .io_rvvcore_rd_3_bits_data_i                         (_rvvCore_io_rd_3_bits_data),
    .io_rvvcore_frs_0_o                                  (_score_io_rvvcore_frs_0),
    .io_rvvcore_frs_1_o                                  (_score_io_rvvcore_frs_1),
    .io_rvvcore_frs_2_o                                  (_score_io_rvvcore_frs_2),
    .io_rvvcore_frs_3_o                                  (_score_io_rvvcore_frs_3),
    .io_rvvcore_rvv2lsu_0_ready_o
      (_score_io_rvvcore_rvv2lsu_0_ready),
    .io_rvvcore_rvv2lsu_0_valid_i                        (_rvvCore_io_rvv2lsu_0_valid),
    .io_rvvcore_rvv2lsu_0_bits_idx_valid_i
      (_rvvCore_io_rvv2lsu_0_bits_idx_valid),
    .io_rvvcore_rvv2lsu_0_bits_idx_bits_data_i
      (_rvvCore_io_rvv2lsu_0_bits_idx_bits_data),
    .io_rvvcore_rvv2lsu_0_bits_vregfile_valid_i
      (_rvvCore_io_rvv2lsu_0_bits_vregfile_valid),
    .io_rvvcore_rvv2lsu_0_bits_vregfile_bits_data_i
      (_rvvCore_io_rvv2lsu_0_bits_vregfile_bits_data),
    .io_rvvcore_rvv2lsu_0_bits_mask_valid_i
      (_rvvCore_io_rvv2lsu_0_bits_mask_valid),
    .io_rvvcore_rvv2lsu_0_bits_mask_bits_i
      (_rvvCore_io_rvv2lsu_0_bits_mask_bits),
    .io_rvvcore_lsu2rvv_0_ready_i                        (_rvvCore_io_lsu2rvv_0_ready),
    .io_rvvcore_lsu2rvv_0_valid_o
      (_score_io_rvvcore_lsu2rvv_0_valid),
    .io_rvvcore_lsu2rvv_0_bits_addr_o
      (_score_io_rvvcore_lsu2rvv_0_bits_addr),
    .io_rvvcore_lsu2rvv_0_bits_data_o
      (_score_io_rvvcore_lsu2rvv_0_bits_data),
    .io_rvvcore_lsu2rvv_0_bits_last_o
      (_score_io_rvvcore_lsu2rvv_0_bits_last),
    .io_rvvcore_lsu2rvv_0_bits_ff_tail_index_o
      (_score_io_rvvcore_lsu2rvv_0_bits_ff_tail_index),
    .io_rvvcore_vme2lsu_ready_o                          (_score_io_rvvcore_vme2lsu_ready),
    .io_rvvcore_vme2lsu_valid_i                          (_rvvCore_io_vme2lsu_valid),
    .io_rvvcore_vme2lsu_bits_data_i                      (_rvvCore_io_vme2lsu_bits_data),
    .io_rvvcore_lsu2vme_ready_i                          (_rvvCore_io_lsu2vme_ready),
    .io_rvvcore_lsu2vme_valid_o                          (_score_io_rvvcore_lsu2vme_valid),
    .io_rvvcore_lsu2vme_bits_data_o
      (_score_io_rvvcore_lsu2vme_bits_data),
    .io_rvvcore_configState_valid_i                      (_rvvCore_io_configState_valid),
    .io_rvvcore_configState_bits_vl_i                    (_rvvCore_io_configState_bits_vl),
    .io_rvvcore_configState_bits_vstart_i
      (_rvvCore_io_configState_bits_vstart),
    .io_rvvcore_configState_bits_ma_i                    (_rvvCore_io_configState_bits_ma),
    .io_rvvcore_configState_bits_ta_i                    (_rvvCore_io_configState_bits_ta),
    .io_rvvcore_configState_bits_sew_i                   (_rvvCore_io_configState_bits_sew),
    .io_rvvcore_configState_bits_lmul_i
      (_rvvCore_io_configState_bits_lmul),
    .io_rvvcore_configState_bits_lmul_orig_i
      (_rvvCore_io_configState_bits_lmul_orig),
    .io_rvvcore_configState_bits_vill_i
      (_rvvCore_io_configState_bits_vill),
    .io_rvvcore_configState_bits_altfmt_i
      (_rvvCore_io_configState_bits_altfmt),
    .io_rvvcore_configState_bits_mtype_i
      (_rvvCore_io_configState_bits_mtype),
    .io_rvvcore_configState_bits_mtwiden_i
      (_rvvCore_io_configState_bits_mtwiden),
    .io_rvvcore_async_rd_ready_o                         (_score_io_rvvcore_async_rd_ready),
    .io_rvvcore_async_rd_valid_i                         (_rvvCore_io_async_rd_valid),
    .io_rvvcore_async_rd_bits_addr_i                     (_rvvCore_io_async_rd_bits_addr),
    .io_rvvcore_async_rd_bits_data_i                     (_rvvCore_io_async_rd_bits_data),
    .io_rvvcore_async_frd_ready_o
      (_score_io_rvvcore_async_frd_ready),
    .io_rvvcore_async_frd_valid_i                        (_rvvCore_io_async_frd_valid),
    .io_rvvcore_async_frd_bits_addr_i                    (_rvvCore_io_async_frd_bits_addr),
    .io_rvvcore_async_frd_bits_data_i                    (_rvvCore_io_async_frd_bits_data),
    .io_rvvcore_trap_valid_i                             (_rvvCore_io_trap_valid),
    .io_rvvcore_trap_bits_pc_i                           (_rvvCore_io_trap_bits_pc),
    .io_rvvcore_trap_bits_opcode_i                       (_rvvCore_io_trap_bits_opcode),
    .io_rvvcore_trap_bits_bits_i                         (_rvvCore_io_trap_bits_bits),
    .io_rvvcore_trap_bits_rob_tag_i                      (_rvvCore_io_trap_bits_rob_tag),
    .io_rvvcore_csr_vstart_i                             (_rvvCore_io_csr_vstart),
    .io_rvvcore_csr_vxrm_i                               (_rvvCore_io_csr_vxrm),
    .io_rvvcore_csr_vxsat_i                              (_rvvCore_io_csr_vxsat),
    .io_rvvcore_csr_frm_o                                (_score_io_rvvcore_csr_frm),
    .io_rvvcore_csr_vstart_write_valid_o
      (_score_io_rvvcore_csr_vstart_write_valid),
    .io_rvvcore_csr_vstart_write_bits_o
      (_score_io_rvvcore_csr_vstart_write_bits),
    .io_rvvcore_csr_vxrm_write_valid_o
      (_score_io_rvvcore_csr_vxrm_write_valid),
    .io_rvvcore_csr_vxrm_write_bits_o
      (_score_io_rvvcore_csr_vxrm_write_bits),
    .io_rvvcore_csr_vxsat_write_valid_o
      (_score_io_rvvcore_csr_vxsat_write_valid),
    .io_rvvcore_csr_vxsat_write_bits_o
      (_score_io_rvvcore_csr_vxsat_write_bits),
    .io_rvvcore_csr_fflags_valid_i                       (_rvvCore_io_csr_fflags_valid),
    .io_rvvcore_csr_fflags_bits_i                        (_rvvCore_io_csr_fflags_bits),
    .io_rvvcore_rvv_idle_i                               (_rvvCore_io_rvv_idle),
    .io_rvvcore_queue_capacity_i                         (_rvvCore_io_queue_capacity),
    .io_rvvcore_flush_o                                  (_score_io_rvvcore_flush),
    .io_rvvcore_clear_vstart_o                           (_score_io_rvvcore_clear_vstart),
    .io_rvvcore_vl_update_valid_o
      (_score_io_rvvcore_vl_update_valid),
    .io_rvvcore_vl_update_bits_o                         (_score_io_rvvcore_vl_update_bits),
    .io_rvvcore_rd_rob2rt_o_0_valid_i                    (_rvvCore_io_rd_rob2rt_o_0_valid),
    .io_rvvcore_rd_rob2rt_o_0_w_valid_i
      (_rvvCore_io_rd_rob2rt_o_0_w_valid),
    .io_rvvcore_rd_rob2rt_o_0_w_index_i
      (_rvvCore_io_rd_rob2rt_o_0_w_index),
    .io_rvvcore_rd_rob2rt_o_0_w_data_i                   (_rvvCore_io_rd_rob2rt_o_0_w_data),
    .io_rvvcore_rd_rob2rt_o_0_last_uop_valid_i
      (_rvvCore_io_rd_rob2rt_o_0_last_uop_valid),
    .io_rvvcore_rd_rob2rt_o_0_rob_tag_i
      (_rvvCore_io_rd_rob2rt_o_0_rob_tag),
    .io_rvvcore_rd_rob2rt_o_1_valid_i                    (_rvvCore_io_rd_rob2rt_o_1_valid),
    .io_rvvcore_rd_rob2rt_o_1_w_valid_i
      (_rvvCore_io_rd_rob2rt_o_1_w_valid),
    .io_rvvcore_rd_rob2rt_o_1_w_index_i
      (_rvvCore_io_rd_rob2rt_o_1_w_index),
    .io_rvvcore_rd_rob2rt_o_1_w_data_i                   (_rvvCore_io_rd_rob2rt_o_1_w_data),
    .io_rvvcore_rd_rob2rt_o_1_last_uop_valid_i
      (_rvvCore_io_rd_rob2rt_o_1_last_uop_valid),
    .io_rvvcore_rd_rob2rt_o_1_rob_tag_i
      (_rvvCore_io_rd_rob2rt_o_1_rob_tag),
    .io_rvvcore_rd_rob2rt_o_2_valid_i                    (_rvvCore_io_rd_rob2rt_o_2_valid),
    .io_rvvcore_rd_rob2rt_o_2_w_valid_i
      (_rvvCore_io_rd_rob2rt_o_2_w_valid),
    .io_rvvcore_rd_rob2rt_o_2_w_index_i
      (_rvvCore_io_rd_rob2rt_o_2_w_index),
    .io_rvvcore_rd_rob2rt_o_2_w_data_i                   (_rvvCore_io_rd_rob2rt_o_2_w_data),
    .io_rvvcore_rd_rob2rt_o_2_last_uop_valid_i
      (_rvvCore_io_rd_rob2rt_o_2_last_uop_valid),
    .io_rvvcore_rd_rob2rt_o_2_rob_tag_i
      (_rvvCore_io_rd_rob2rt_o_2_rob_tag),
    .io_rvvcore_rd_rob2rt_o_3_valid_i                    (_rvvCore_io_rd_rob2rt_o_3_valid),
    .io_rvvcore_rd_rob2rt_o_3_w_valid_i
      (_rvvCore_io_rd_rob2rt_o_3_w_valid),
    .io_rvvcore_rd_rob2rt_o_3_w_index_i
      (_rvvCore_io_rd_rob2rt_o_3_w_index),
    .io_rvvcore_rd_rob2rt_o_3_w_data_i                   (_rvvCore_io_rd_rob2rt_o_3_w_data),
    .io_rvvcore_rd_rob2rt_o_3_last_uop_valid_i
      (_rvvCore_io_rd_rob2rt_o_3_last_uop_valid),
    .io_rvvcore_rd_rob2rt_o_3_rob_tag_i
      (_rvvCore_io_rd_rob2rt_o_3_rob_tag),
    .io_rvvcore_rd_rob2rt_o_4_valid_i                    (_rvvCore_io_rd_rob2rt_o_4_valid),
    .io_rvvcore_rd_rob2rt_o_4_w_valid_i
      (_rvvCore_io_rd_rob2rt_o_4_w_valid),
    .io_rvvcore_rd_rob2rt_o_4_w_index_i
      (_rvvCore_io_rd_rob2rt_o_4_w_index),
    .io_rvvcore_rd_rob2rt_o_4_w_data_i                   (_rvvCore_io_rd_rob2rt_o_4_w_data),
    .io_rvvcore_rd_rob2rt_o_4_last_uop_valid_i
      (_rvvCore_io_rd_rob2rt_o_4_last_uop_valid),
    .io_rvvcore_rd_rob2rt_o_4_rob_tag_i
      (_rvvCore_io_rd_rob2rt_o_4_rob_tag),
    .io_rvvcore_rd_rob2rt_o_5_valid_i                    (_rvvCore_io_rd_rob2rt_o_5_valid),
    .io_rvvcore_rd_rob2rt_o_5_w_valid_i
      (_rvvCore_io_rd_rob2rt_o_5_w_valid),
    .io_rvvcore_rd_rob2rt_o_5_w_index_i
      (_rvvCore_io_rd_rob2rt_o_5_w_index),
    .io_rvvcore_rd_rob2rt_o_5_w_data_i                   (_rvvCore_io_rd_rob2rt_o_5_w_data),
    .io_rvvcore_rd_rob2rt_o_5_last_uop_valid_i
      (_rvvCore_io_rd_rob2rt_o_5_last_uop_valid),
    .io_rvvcore_rd_rob2rt_o_5_rob_tag_i
      (_rvvCore_io_rd_rob2rt_o_5_rob_tag),
    .io_rvvcore_vmeRt_valid_i                            (_rvvCore_io_vmeRt_valid),
    .io_rvvcore_vmeRt_bits_rob_tag_i                     (_rvvCore_io_vmeRt_bits_rob_tag),
    .io_rvvcore_vmeRt_bits_is_store_i                    (_rvvCore_io_vmeRt_bits_is_store),
    .io_rvvcore_vmeRt_bits_mask_i                        (_rvvCore_io_vmeRt_bits_mask),
    .io_rvvcore_vmeRt_bits_idx_i                         (_rvvCore_io_vmeRt_bits_idx),
    .io_rvvcore_vmeRt_bits_data_0_0_i                    (_rvvCore_io_vmeRt_bits_data_0_0),
    .io_rvvcore_vmeRt_bits_data_0_1_i                    (_rvvCore_io_vmeRt_bits_data_0_1),
    .io_rvvcore_vmeRt_bits_data_0_2_i                    (_rvvCore_io_vmeRt_bits_data_0_2),
    .io_rvvcore_vmeRt_bits_data_0_3_i                    (_rvvCore_io_vmeRt_bits_data_0_3),
    .io_rvvcore_vmeRt_bits_data_0_4_i                    (_rvvCore_io_vmeRt_bits_data_0_4),
    .io_rvvcore_vmeRt_bits_data_0_5_i                    (_rvvCore_io_vmeRt_bits_data_0_5),
    .io_rvvcore_vmeRt_bits_data_0_6_i                    (_rvvCore_io_vmeRt_bits_data_0_6),
    .io_rvvcore_vmeRt_bits_data_0_7_i                    (_rvvCore_io_vmeRt_bits_data_0_7),
    .io_rvvcore_vmeRt_bits_data_0_8_i                    (_rvvCore_io_vmeRt_bits_data_0_8),
    .io_rvvcore_vmeRt_bits_data_0_9_i                    (_rvvCore_io_vmeRt_bits_data_0_9),
    .io_rvvcore_vmeRt_bits_data_0_10_i                   (_rvvCore_io_vmeRt_bits_data_0_10),
    .io_rvvcore_vmeRt_bits_data_0_11_i                   (_rvvCore_io_vmeRt_bits_data_0_11),
    .io_rvvcore_vmeRt_bits_data_0_12_i                   (_rvvCore_io_vmeRt_bits_data_0_12),
    .io_rvvcore_vmeRt_bits_data_0_13_i                   (_rvvCore_io_vmeRt_bits_data_0_13),
    .io_rvvcore_vmeRt_bits_data_0_14_i                   (_rvvCore_io_vmeRt_bits_data_0_14),
    .io_rvvcore_vmeRt_bits_data_0_15_i                   (_rvvCore_io_vmeRt_bits_data_0_15),
    .io_rvvcore_vmeRt_bits_data_1_0_i                    (_rvvCore_io_vmeRt_bits_data_1_0),
    .io_rvvcore_vmeRt_bits_data_1_1_i                    (_rvvCore_io_vmeRt_bits_data_1_1),
    .io_rvvcore_vmeRt_bits_data_1_2_i                    (_rvvCore_io_vmeRt_bits_data_1_2),
    .io_rvvcore_vmeRt_bits_data_1_3_i                    (_rvvCore_io_vmeRt_bits_data_1_3),
    .io_rvvcore_vmeRt_bits_data_1_4_i                    (_rvvCore_io_vmeRt_bits_data_1_4),
    .io_rvvcore_vmeRt_bits_data_1_5_i                    (_rvvCore_io_vmeRt_bits_data_1_5),
    .io_rvvcore_vmeRt_bits_data_1_6_i                    (_rvvCore_io_vmeRt_bits_data_1_6),
    .io_rvvcore_vmeRt_bits_data_1_7_i                    (_rvvCore_io_vmeRt_bits_data_1_7),
    .io_rvvcore_vmeRt_bits_data_1_8_i                    (_rvvCore_io_vmeRt_bits_data_1_8),
    .io_rvvcore_vmeRt_bits_data_1_9_i                    (_rvvCore_io_vmeRt_bits_data_1_9),
    .io_rvvcore_vmeRt_bits_data_1_10_i                   (_rvvCore_io_vmeRt_bits_data_1_10),
    .io_rvvcore_vmeRt_bits_data_1_11_i                   (_rvvCore_io_vmeRt_bits_data_1_11),
    .io_rvvcore_vmeRt_bits_data_1_12_i                   (_rvvCore_io_vmeRt_bits_data_1_12),
    .io_rvvcore_vmeRt_bits_data_1_13_i                   (_rvvCore_io_vmeRt_bits_data_1_13),
    .io_rvvcore_vmeRt_bits_data_1_14_i                   (_rvvCore_io_vmeRt_bits_data_1_14),
    .io_rvvcore_vmeRt_bits_data_1_15_i                   (_rvvCore_io_vmeRt_bits_data_1_15),
    .io_rvvcore_vmeRt_bits_data_2_0_i                    (_rvvCore_io_vmeRt_bits_data_2_0),
    .io_rvvcore_vmeRt_bits_data_2_1_i                    (_rvvCore_io_vmeRt_bits_data_2_1),
    .io_rvvcore_vmeRt_bits_data_2_2_i                    (_rvvCore_io_vmeRt_bits_data_2_2),
    .io_rvvcore_vmeRt_bits_data_2_3_i                    (_rvvCore_io_vmeRt_bits_data_2_3),
    .io_rvvcore_vmeRt_bits_data_2_4_i                    (_rvvCore_io_vmeRt_bits_data_2_4),
    .io_rvvcore_vmeRt_bits_data_2_5_i                    (_rvvCore_io_vmeRt_bits_data_2_5),
    .io_rvvcore_vmeRt_bits_data_2_6_i                    (_rvvCore_io_vmeRt_bits_data_2_6),
    .io_rvvcore_vmeRt_bits_data_2_7_i                    (_rvvCore_io_vmeRt_bits_data_2_7),
    .io_rvvcore_vmeRt_bits_data_2_8_i                    (_rvvCore_io_vmeRt_bits_data_2_8),
    .io_rvvcore_vmeRt_bits_data_2_9_i                    (_rvvCore_io_vmeRt_bits_data_2_9),
    .io_rvvcore_vmeRt_bits_data_2_10_i                   (_rvvCore_io_vmeRt_bits_data_2_10),
    .io_rvvcore_vmeRt_bits_data_2_11_i                   (_rvvCore_io_vmeRt_bits_data_2_11),
    .io_rvvcore_vmeRt_bits_data_2_12_i                   (_rvvCore_io_vmeRt_bits_data_2_12),
    .io_rvvcore_vmeRt_bits_data_2_13_i                   (_rvvCore_io_vmeRt_bits_data_2_13),
    .io_rvvcore_vmeRt_bits_data_2_14_i                   (_rvvCore_io_vmeRt_bits_data_2_14),
    .io_rvvcore_vmeRt_bits_data_2_15_i                   (_rvvCore_io_vmeRt_bits_data_2_15),
    .io_rvvcore_vmeRt_bits_data_3_0_i                    (_rvvCore_io_vmeRt_bits_data_3_0),
    .io_rvvcore_vmeRt_bits_data_3_1_i                    (_rvvCore_io_vmeRt_bits_data_3_1),
    .io_rvvcore_vmeRt_bits_data_3_2_i                    (_rvvCore_io_vmeRt_bits_data_3_2),
    .io_rvvcore_vmeRt_bits_data_3_3_i                    (_rvvCore_io_vmeRt_bits_data_3_3),
    .io_rvvcore_vmeRt_bits_data_3_4_i                    (_rvvCore_io_vmeRt_bits_data_3_4),
    .io_rvvcore_vmeRt_bits_data_3_5_i                    (_rvvCore_io_vmeRt_bits_data_3_5),
    .io_rvvcore_vmeRt_bits_data_3_6_i                    (_rvvCore_io_vmeRt_bits_data_3_6),
    .io_rvvcore_vmeRt_bits_data_3_7_i                    (_rvvCore_io_vmeRt_bits_data_3_7),
    .io_rvvcore_vmeRt_bits_data_3_8_i                    (_rvvCore_io_vmeRt_bits_data_3_8),
    .io_rvvcore_vmeRt_bits_data_3_9_i                    (_rvvCore_io_vmeRt_bits_data_3_9),
    .io_rvvcore_vmeRt_bits_data_3_10_i                   (_rvvCore_io_vmeRt_bits_data_3_10),
    .io_rvvcore_vmeRt_bits_data_3_11_i                   (_rvvCore_io_vmeRt_bits_data_3_11),
    .io_rvvcore_vmeRt_bits_data_3_12_i                   (_rvvCore_io_vmeRt_bits_data_3_12),
    .io_rvvcore_vmeRt_bits_data_3_13_i                   (_rvvCore_io_vmeRt_bits_data_3_13),
    .io_rvvcore_vmeRt_bits_data_3_14_i                   (_rvvCore_io_vmeRt_bits_data_3_14),
    .io_rvvcore_vmeRt_bits_data_3_15_i                   (_rvvCore_io_vmeRt_bits_data_3_15),
    .io_rvvcore_vmeMtypeWb_0_valid_i                     (_rvvCore_io_vmeMtypeWb_0_valid),
    .io_rvvcore_vmeMtypeWb_0_bits_rob_tag_i
      (_rvvCore_io_vmeMtypeWb_0_bits_rob_tag),
    .io_rvvcore_vmeMtypeWb_0_bits_data_i
      (_rvvCore_io_vmeMtypeWb_0_bits_data),
    .io_rvvcore_vmeMtypeWb_1_valid_i                     (_rvvCore_io_vmeMtypeWb_1_valid),
    .io_rvvcore_vmeMtypeWb_1_bits_rob_tag_i
      (_rvvCore_io_vmeMtypeWb_1_bits_rob_tag),
    .io_rvvcore_vmeMtypeWb_1_bits_data_i
      (_rvvCore_io_vmeMtypeWb_1_bits_data),
    .io_rvvcore_vmeMtypeWb_2_valid_i                     (_rvvCore_io_vmeMtypeWb_2_valid),
    .io_rvvcore_vmeMtypeWb_2_bits_rob_tag_i
      (_rvvCore_io_vmeMtypeWb_2_bits_rob_tag),
    .io_rvvcore_vmeMtypeWb_2_bits_data_i
      (_rvvCore_io_vmeMtypeWb_2_bits_data),
    .io_rvvcore_vmeMtypeWb_3_valid_i                     (_rvvCore_io_vmeMtypeWb_3_valid),
    .io_rvvcore_vmeMtypeWb_3_bits_rob_tag_i
      (_rvvCore_io_vmeMtypeWb_3_bits_rob_tag),
    .io_rvvcore_vmeMtypeWb_3_bits_data_i
      (_rvvCore_io_vmeMtypeWb_3_bits_data)
  );
  // 02 向量与矩阵执行，经 ROB 标签向标量侧回报完成。

  // rvvCore  |  标量侧和 RVV 侧的端口适配
  RvvCoreShim rvvCore (
    .clock_i                                (clock),
    .reset_i                                (reset),
    .io_inst_0_ready_o                      (_rvvCore_io_inst_0_ready),
    .io_inst_0_valid_i                      (_score_io_rvvcore_inst_0_valid),
    .io_inst_0_bits_pc_i                    (_score_io_rvvcore_inst_0_bits_pc),
    .io_inst_0_bits_opcode_i                (_score_io_rvvcore_inst_0_bits_opcode),
    .io_inst_0_bits_bits_i                  (_score_io_rvvcore_inst_0_bits_bits),
    .io_inst_0_bits_rob_tag_i               (_score_io_rvvcore_inst_0_bits_rob_tag),
    .io_inst_1_ready_o                      (_rvvCore_io_inst_1_ready),
    .io_inst_1_valid_i                      (_score_io_rvvcore_inst_1_valid),
    .io_inst_1_bits_pc_i                    (_score_io_rvvcore_inst_1_bits_pc),
    .io_inst_1_bits_opcode_i                (_score_io_rvvcore_inst_1_bits_opcode),
    .io_inst_1_bits_bits_i                  (_score_io_rvvcore_inst_1_bits_bits),
    .io_inst_1_bits_rob_tag_i               (_score_io_rvvcore_inst_1_bits_rob_tag),
    .io_inst_2_ready_o                      (_rvvCore_io_inst_2_ready),
    .io_inst_2_valid_i                      (_score_io_rvvcore_inst_2_valid),
    .io_inst_2_bits_pc_i                    (_score_io_rvvcore_inst_2_bits_pc),
    .io_inst_2_bits_opcode_i                (_score_io_rvvcore_inst_2_bits_opcode),
    .io_inst_2_bits_bits_i                  (_score_io_rvvcore_inst_2_bits_bits),
    .io_inst_2_bits_rob_tag_i               (_score_io_rvvcore_inst_2_bits_rob_tag),
    .io_inst_3_ready_o                      (_rvvCore_io_inst_3_ready),
    .io_inst_3_valid_i                      (_score_io_rvvcore_inst_3_valid),
    .io_inst_3_bits_pc_i                    (_score_io_rvvcore_inst_3_bits_pc),
    .io_inst_3_bits_opcode_i                (_score_io_rvvcore_inst_3_bits_opcode),
    .io_inst_3_bits_bits_i                  (_score_io_rvvcore_inst_3_bits_bits),
    .io_inst_3_bits_rob_tag_i               (_score_io_rvvcore_inst_3_bits_rob_tag),
    .io_rs_0_valid_i                        (_score_io_rvvcore_rs_0_valid),
    .io_rs_0_data_i                         (_score_io_rvvcore_rs_0_data),
    .io_rs_1_valid_i                        (_score_io_rvvcore_rs_1_valid),
    .io_rs_1_data_i                         (_score_io_rvvcore_rs_1_data),
    .io_rs_2_valid_i                        (_score_io_rvvcore_rs_2_valid),
    .io_rs_2_data_i                         (_score_io_rvvcore_rs_2_data),
    .io_rs_3_valid_i                        (_score_io_rvvcore_rs_3_valid),
    .io_rs_3_data_i                         (_score_io_rvvcore_rs_3_data),
    .io_rs_4_valid_i                        (_score_io_rvvcore_rs_4_valid),
    .io_rs_4_data_i                         (_score_io_rvvcore_rs_4_data),
    .io_rs_5_valid_i                        (_score_io_rvvcore_rs_5_valid),
    .io_rs_5_data_i                         (_score_io_rvvcore_rs_5_data),
    .io_rs_6_valid_i                        (_score_io_rvvcore_rs_6_valid),
    .io_rs_6_data_i                         (_score_io_rvvcore_rs_6_data),
    .io_rs_7_valid_i                        (_score_io_rvvcore_rs_7_valid),
    .io_rs_7_data_i                         (_score_io_rvvcore_rs_7_data),
    .io_rd_0_valid_o                        (_rvvCore_io_rd_0_valid),
    .io_rd_0_bits_addr_o                    (_rvvCore_io_rd_0_bits_addr),
    .io_rd_0_bits_data_o                    (_rvvCore_io_rd_0_bits_data),
    .io_rd_1_valid_o                        (_rvvCore_io_rd_1_valid),
    .io_rd_1_bits_addr_o                    (_rvvCore_io_rd_1_bits_addr),
    .io_rd_1_bits_data_o                    (_rvvCore_io_rd_1_bits_data),
    .io_rd_2_valid_o                        (_rvvCore_io_rd_2_valid),
    .io_rd_2_bits_addr_o                    (_rvvCore_io_rd_2_bits_addr),
    .io_rd_2_bits_data_o                    (_rvvCore_io_rd_2_bits_data),
    .io_rd_3_valid_o                        (_rvvCore_io_rd_3_valid),
    .io_rd_3_bits_addr_o                    (_rvvCore_io_rd_3_bits_addr),
    .io_rd_3_bits_data_o                    (_rvvCore_io_rd_3_bits_data),
    .io_frs_0_i                             (_score_io_rvvcore_frs_0),
    .io_frs_1_i                             (_score_io_rvvcore_frs_1),
    .io_frs_2_i                             (_score_io_rvvcore_frs_2),
    .io_frs_3_i                             (_score_io_rvvcore_frs_3),
    .io_rvv2lsu_0_ready_i                   (_score_io_rvvcore_rvv2lsu_0_ready),
    .io_rvv2lsu_0_valid_o                   (_rvvCore_io_rvv2lsu_0_valid),
    .io_rvv2lsu_0_bits_idx_valid_o          (_rvvCore_io_rvv2lsu_0_bits_idx_valid),
    .io_rvv2lsu_0_bits_idx_bits_data_o      (_rvvCore_io_rvv2lsu_0_bits_idx_bits_data),
    .io_rvv2lsu_0_bits_vregfile_valid_o     (_rvvCore_io_rvv2lsu_0_bits_vregfile_valid),
    .io_rvv2lsu_0_bits_vregfile_bits_data_o (_rvvCore_io_rvv2lsu_0_bits_vregfile_bits_data),
    .io_rvv2lsu_0_bits_mask_valid_o         (_rvvCore_io_rvv2lsu_0_bits_mask_valid),
    .io_rvv2lsu_0_bits_mask_bits_o          (_rvvCore_io_rvv2lsu_0_bits_mask_bits),
    .io_lsu2rvv_0_ready_o                   (_rvvCore_io_lsu2rvv_0_ready),
    .io_lsu2rvv_0_valid_i                   (_score_io_rvvcore_lsu2rvv_0_valid),
    .io_lsu2rvv_0_bits_addr_i               (_score_io_rvvcore_lsu2rvv_0_bits_addr),
    .io_lsu2rvv_0_bits_data_i               (_score_io_rvvcore_lsu2rvv_0_bits_data),
    .io_lsu2rvv_0_bits_last_i               (_score_io_rvvcore_lsu2rvv_0_bits_last),
    .io_lsu2rvv_0_bits_ff_tail_index_i
      (_score_io_rvvcore_lsu2rvv_0_bits_ff_tail_index),
    .io_vme2lsu_ready_i                     (_score_io_rvvcore_vme2lsu_ready),
    .io_vme2lsu_valid_o                     (_rvvCore_io_vme2lsu_valid),
    .io_vme2lsu_bits_data_o                 (_rvvCore_io_vme2lsu_bits_data),
    .io_lsu2vme_ready_o                     (_rvvCore_io_lsu2vme_ready),
    .io_lsu2vme_valid_i                     (_score_io_rvvcore_lsu2vme_valid),
    .io_lsu2vme_bits_data_i                 (_score_io_rvvcore_lsu2vme_bits_data),
    .io_configState_valid_o                 (_rvvCore_io_configState_valid),
    .io_configState_bits_vl_o               (_rvvCore_io_configState_bits_vl),
    .io_configState_bits_vstart_o           (_rvvCore_io_configState_bits_vstart),
    .io_configState_bits_ma_o               (_rvvCore_io_configState_bits_ma),
    .io_configState_bits_ta_o               (_rvvCore_io_configState_bits_ta),
    .io_configState_bits_sew_o              (_rvvCore_io_configState_bits_sew),
    .io_configState_bits_lmul_o             (_rvvCore_io_configState_bits_lmul),
    .io_configState_bits_lmul_orig_o        (_rvvCore_io_configState_bits_lmul_orig),
    .io_configState_bits_vill_o             (_rvvCore_io_configState_bits_vill),
    .io_configState_bits_altfmt_o           (_rvvCore_io_configState_bits_altfmt),
    .io_configState_bits_mtype_o            (_rvvCore_io_configState_bits_mtype),
    .io_configState_bits_mtwiden_o          (_rvvCore_io_configState_bits_mtwiden),
    .io_async_rd_ready_i                    (_score_io_rvvcore_async_rd_ready),
    .io_async_rd_valid_o                    (_rvvCore_io_async_rd_valid),
    .io_async_rd_bits_addr_o                (_rvvCore_io_async_rd_bits_addr),
    .io_async_rd_bits_data_o                (_rvvCore_io_async_rd_bits_data),
    .io_async_frd_ready_i                   (_score_io_rvvcore_async_frd_ready),
    .io_async_frd_valid_o                   (_rvvCore_io_async_frd_valid),
    .io_async_frd_bits_addr_o               (_rvvCore_io_async_frd_bits_addr),
    .io_async_frd_bits_data_o               (_rvvCore_io_async_frd_bits_data),
    .io_trap_valid_o                        (_rvvCore_io_trap_valid),
    .io_trap_bits_pc_o                      (_rvvCore_io_trap_bits_pc),
    .io_trap_bits_opcode_o                  (_rvvCore_io_trap_bits_opcode),
    .io_trap_bits_bits_o                    (_rvvCore_io_trap_bits_bits),
    .io_trap_bits_rob_tag_o                 (_rvvCore_io_trap_bits_rob_tag),
    .io_csr_vstart_o                        (_rvvCore_io_csr_vstart),
    .io_csr_vxrm_o                          (_rvvCore_io_csr_vxrm),
    .io_csr_vxsat_o                         (_rvvCore_io_csr_vxsat),
    .io_csr_frm_i                           (_score_io_rvvcore_csr_frm),
    .io_csr_vstart_write_valid_i            (_score_io_rvvcore_csr_vstart_write_valid),
    .io_csr_vstart_write_bits_i             (_score_io_rvvcore_csr_vstart_write_bits),
    .io_csr_vxrm_write_valid_i              (_score_io_rvvcore_csr_vxrm_write_valid),
    .io_csr_vxrm_write_bits_i               (_score_io_rvvcore_csr_vxrm_write_bits),
    .io_csr_vxsat_write_valid_i             (_score_io_rvvcore_csr_vxsat_write_valid),
    .io_csr_vxsat_write_bits_i              (_score_io_rvvcore_csr_vxsat_write_bits),
    .io_csr_fflags_valid_o                  (_rvvCore_io_csr_fflags_valid),
    .io_csr_fflags_bits_o                   (_rvvCore_io_csr_fflags_bits),
    .io_rvv_idle_o                          (_rvvCore_io_rvv_idle),
    .io_queue_capacity_o                    (_rvvCore_io_queue_capacity),
    .io_flush_i                             (_score_io_rvvcore_flush),
    .io_clear_vstart_i                      (_score_io_rvvcore_clear_vstart),
    .io_vl_update_valid_i                   (_score_io_rvvcore_vl_update_valid),
    .io_vl_update_bits_i                    (_score_io_rvvcore_vl_update_bits),
    .io_rd_rob2rt_o_0_valid_o               (_rvvCore_io_rd_rob2rt_o_0_valid),
    .io_rd_rob2rt_o_0_w_valid_o             (_rvvCore_io_rd_rob2rt_o_0_w_valid),
    .io_rd_rob2rt_o_0_w_index_o             (_rvvCore_io_rd_rob2rt_o_0_w_index),
    .io_rd_rob2rt_o_0_w_data_o              (_rvvCore_io_rd_rob2rt_o_0_w_data),
    .io_rd_rob2rt_o_0_last_uop_valid_o      (_rvvCore_io_rd_rob2rt_o_0_last_uop_valid),
    .io_rd_rob2rt_o_0_rob_tag_o             (_rvvCore_io_rd_rob2rt_o_0_rob_tag),
    .io_rd_rob2rt_o_1_valid_o               (_rvvCore_io_rd_rob2rt_o_1_valid),
    .io_rd_rob2rt_o_1_w_valid_o             (_rvvCore_io_rd_rob2rt_o_1_w_valid),
    .io_rd_rob2rt_o_1_w_index_o             (_rvvCore_io_rd_rob2rt_o_1_w_index),
    .io_rd_rob2rt_o_1_w_data_o              (_rvvCore_io_rd_rob2rt_o_1_w_data),
    .io_rd_rob2rt_o_1_last_uop_valid_o      (_rvvCore_io_rd_rob2rt_o_1_last_uop_valid),
    .io_rd_rob2rt_o_1_rob_tag_o             (_rvvCore_io_rd_rob2rt_o_1_rob_tag),
    .io_rd_rob2rt_o_2_valid_o               (_rvvCore_io_rd_rob2rt_o_2_valid),
    .io_rd_rob2rt_o_2_w_valid_o             (_rvvCore_io_rd_rob2rt_o_2_w_valid),
    .io_rd_rob2rt_o_2_w_index_o             (_rvvCore_io_rd_rob2rt_o_2_w_index),
    .io_rd_rob2rt_o_2_w_data_o              (_rvvCore_io_rd_rob2rt_o_2_w_data),
    .io_rd_rob2rt_o_2_last_uop_valid_o      (_rvvCore_io_rd_rob2rt_o_2_last_uop_valid),
    .io_rd_rob2rt_o_2_rob_tag_o             (_rvvCore_io_rd_rob2rt_o_2_rob_tag),
    .io_rd_rob2rt_o_3_valid_o               (_rvvCore_io_rd_rob2rt_o_3_valid),
    .io_rd_rob2rt_o_3_w_valid_o             (_rvvCore_io_rd_rob2rt_o_3_w_valid),
    .io_rd_rob2rt_o_3_w_index_o             (_rvvCore_io_rd_rob2rt_o_3_w_index),
    .io_rd_rob2rt_o_3_w_data_o              (_rvvCore_io_rd_rob2rt_o_3_w_data),
    .io_rd_rob2rt_o_3_last_uop_valid_o      (_rvvCore_io_rd_rob2rt_o_3_last_uop_valid),
    .io_rd_rob2rt_o_3_rob_tag_o             (_rvvCore_io_rd_rob2rt_o_3_rob_tag),
    .io_rd_rob2rt_o_4_valid_o               (_rvvCore_io_rd_rob2rt_o_4_valid),
    .io_rd_rob2rt_o_4_w_valid_o             (_rvvCore_io_rd_rob2rt_o_4_w_valid),
    .io_rd_rob2rt_o_4_w_index_o             (_rvvCore_io_rd_rob2rt_o_4_w_index),
    .io_rd_rob2rt_o_4_w_data_o              (_rvvCore_io_rd_rob2rt_o_4_w_data),
    .io_rd_rob2rt_o_4_last_uop_valid_o      (_rvvCore_io_rd_rob2rt_o_4_last_uop_valid),
    .io_rd_rob2rt_o_4_rob_tag_o             (_rvvCore_io_rd_rob2rt_o_4_rob_tag),
    .io_rd_rob2rt_o_5_valid_o               (_rvvCore_io_rd_rob2rt_o_5_valid),
    .io_rd_rob2rt_o_5_w_valid_o             (_rvvCore_io_rd_rob2rt_o_5_w_valid),
    .io_rd_rob2rt_o_5_w_index_o             (_rvvCore_io_rd_rob2rt_o_5_w_index),
    .io_rd_rob2rt_o_5_w_data_o              (_rvvCore_io_rd_rob2rt_o_5_w_data),
    .io_rd_rob2rt_o_5_last_uop_valid_o      (_rvvCore_io_rd_rob2rt_o_5_last_uop_valid),
    .io_rd_rob2rt_o_5_rob_tag_o             (_rvvCore_io_rd_rob2rt_o_5_rob_tag),
    .io_vmeRt_valid_o                       (_rvvCore_io_vmeRt_valid),
    .io_vmeRt_bits_rob_tag_o                (_rvvCore_io_vmeRt_bits_rob_tag),
    .io_vmeRt_bits_is_store_o               (_rvvCore_io_vmeRt_bits_is_store),
    .io_vmeRt_bits_mask_o                   (_rvvCore_io_vmeRt_bits_mask),
    .io_vmeRt_bits_idx_o                    (_rvvCore_io_vmeRt_bits_idx),
    .io_vmeRt_bits_data_0_0_o               (_rvvCore_io_vmeRt_bits_data_0_0),
    .io_vmeRt_bits_data_0_1_o               (_rvvCore_io_vmeRt_bits_data_0_1),
    .io_vmeRt_bits_data_0_2_o               (_rvvCore_io_vmeRt_bits_data_0_2),
    .io_vmeRt_bits_data_0_3_o               (_rvvCore_io_vmeRt_bits_data_0_3),
    .io_vmeRt_bits_data_0_4_o               (_rvvCore_io_vmeRt_bits_data_0_4),
    .io_vmeRt_bits_data_0_5_o               (_rvvCore_io_vmeRt_bits_data_0_5),
    .io_vmeRt_bits_data_0_6_o               (_rvvCore_io_vmeRt_bits_data_0_6),
    .io_vmeRt_bits_data_0_7_o               (_rvvCore_io_vmeRt_bits_data_0_7),
    .io_vmeRt_bits_data_0_8_o               (_rvvCore_io_vmeRt_bits_data_0_8),
    .io_vmeRt_bits_data_0_9_o               (_rvvCore_io_vmeRt_bits_data_0_9),
    .io_vmeRt_bits_data_0_10_o              (_rvvCore_io_vmeRt_bits_data_0_10),
    .io_vmeRt_bits_data_0_11_o              (_rvvCore_io_vmeRt_bits_data_0_11),
    .io_vmeRt_bits_data_0_12_o              (_rvvCore_io_vmeRt_bits_data_0_12),
    .io_vmeRt_bits_data_0_13_o              (_rvvCore_io_vmeRt_bits_data_0_13),
    .io_vmeRt_bits_data_0_14_o              (_rvvCore_io_vmeRt_bits_data_0_14),
    .io_vmeRt_bits_data_0_15_o              (_rvvCore_io_vmeRt_bits_data_0_15),
    .io_vmeRt_bits_data_1_0_o               (_rvvCore_io_vmeRt_bits_data_1_0),
    .io_vmeRt_bits_data_1_1_o               (_rvvCore_io_vmeRt_bits_data_1_1),
    .io_vmeRt_bits_data_1_2_o               (_rvvCore_io_vmeRt_bits_data_1_2),
    .io_vmeRt_bits_data_1_3_o               (_rvvCore_io_vmeRt_bits_data_1_3),
    .io_vmeRt_bits_data_1_4_o               (_rvvCore_io_vmeRt_bits_data_1_4),
    .io_vmeRt_bits_data_1_5_o               (_rvvCore_io_vmeRt_bits_data_1_5),
    .io_vmeRt_bits_data_1_6_o               (_rvvCore_io_vmeRt_bits_data_1_6),
    .io_vmeRt_bits_data_1_7_o               (_rvvCore_io_vmeRt_bits_data_1_7),
    .io_vmeRt_bits_data_1_8_o               (_rvvCore_io_vmeRt_bits_data_1_8),
    .io_vmeRt_bits_data_1_9_o               (_rvvCore_io_vmeRt_bits_data_1_9),
    .io_vmeRt_bits_data_1_10_o              (_rvvCore_io_vmeRt_bits_data_1_10),
    .io_vmeRt_bits_data_1_11_o              (_rvvCore_io_vmeRt_bits_data_1_11),
    .io_vmeRt_bits_data_1_12_o              (_rvvCore_io_vmeRt_bits_data_1_12),
    .io_vmeRt_bits_data_1_13_o              (_rvvCore_io_vmeRt_bits_data_1_13),
    .io_vmeRt_bits_data_1_14_o              (_rvvCore_io_vmeRt_bits_data_1_14),
    .io_vmeRt_bits_data_1_15_o              (_rvvCore_io_vmeRt_bits_data_1_15),
    .io_vmeRt_bits_data_2_0_o               (_rvvCore_io_vmeRt_bits_data_2_0),
    .io_vmeRt_bits_data_2_1_o               (_rvvCore_io_vmeRt_bits_data_2_1),
    .io_vmeRt_bits_data_2_2_o               (_rvvCore_io_vmeRt_bits_data_2_2),
    .io_vmeRt_bits_data_2_3_o               (_rvvCore_io_vmeRt_bits_data_2_3),
    .io_vmeRt_bits_data_2_4_o               (_rvvCore_io_vmeRt_bits_data_2_4),
    .io_vmeRt_bits_data_2_5_o               (_rvvCore_io_vmeRt_bits_data_2_5),
    .io_vmeRt_bits_data_2_6_o               (_rvvCore_io_vmeRt_bits_data_2_6),
    .io_vmeRt_bits_data_2_7_o               (_rvvCore_io_vmeRt_bits_data_2_7),
    .io_vmeRt_bits_data_2_8_o               (_rvvCore_io_vmeRt_bits_data_2_8),
    .io_vmeRt_bits_data_2_9_o               (_rvvCore_io_vmeRt_bits_data_2_9),
    .io_vmeRt_bits_data_2_10_o              (_rvvCore_io_vmeRt_bits_data_2_10),
    .io_vmeRt_bits_data_2_11_o              (_rvvCore_io_vmeRt_bits_data_2_11),
    .io_vmeRt_bits_data_2_12_o              (_rvvCore_io_vmeRt_bits_data_2_12),
    .io_vmeRt_bits_data_2_13_o              (_rvvCore_io_vmeRt_bits_data_2_13),
    .io_vmeRt_bits_data_2_14_o              (_rvvCore_io_vmeRt_bits_data_2_14),
    .io_vmeRt_bits_data_2_15_o              (_rvvCore_io_vmeRt_bits_data_2_15),
    .io_vmeRt_bits_data_3_0_o               (_rvvCore_io_vmeRt_bits_data_3_0),
    .io_vmeRt_bits_data_3_1_o               (_rvvCore_io_vmeRt_bits_data_3_1),
    .io_vmeRt_bits_data_3_2_o               (_rvvCore_io_vmeRt_bits_data_3_2),
    .io_vmeRt_bits_data_3_3_o               (_rvvCore_io_vmeRt_bits_data_3_3),
    .io_vmeRt_bits_data_3_4_o               (_rvvCore_io_vmeRt_bits_data_3_4),
    .io_vmeRt_bits_data_3_5_o               (_rvvCore_io_vmeRt_bits_data_3_5),
    .io_vmeRt_bits_data_3_6_o               (_rvvCore_io_vmeRt_bits_data_3_6),
    .io_vmeRt_bits_data_3_7_o               (_rvvCore_io_vmeRt_bits_data_3_7),
    .io_vmeRt_bits_data_3_8_o               (_rvvCore_io_vmeRt_bits_data_3_8),
    .io_vmeRt_bits_data_3_9_o               (_rvvCore_io_vmeRt_bits_data_3_9),
    .io_vmeRt_bits_data_3_10_o              (_rvvCore_io_vmeRt_bits_data_3_10),
    .io_vmeRt_bits_data_3_11_o              (_rvvCore_io_vmeRt_bits_data_3_11),
    .io_vmeRt_bits_data_3_12_o              (_rvvCore_io_vmeRt_bits_data_3_12),
    .io_vmeRt_bits_data_3_13_o              (_rvvCore_io_vmeRt_bits_data_3_13),
    .io_vmeRt_bits_data_3_14_o              (_rvvCore_io_vmeRt_bits_data_3_14),
    .io_vmeRt_bits_data_3_15_o              (_rvvCore_io_vmeRt_bits_data_3_15),
    .io_vmeMtypeWb_0_valid_o                (_rvvCore_io_vmeMtypeWb_0_valid),
    .io_vmeMtypeWb_0_bits_rob_tag_o         (_rvvCore_io_vmeMtypeWb_0_bits_rob_tag),
    .io_vmeMtypeWb_0_bits_data_o            (_rvvCore_io_vmeMtypeWb_0_bits_data),
    .io_vmeMtypeWb_1_valid_o                (_rvvCore_io_vmeMtypeWb_1_valid),
    .io_vmeMtypeWb_1_bits_rob_tag_o         (_rvvCore_io_vmeMtypeWb_1_bits_rob_tag),
    .io_vmeMtypeWb_1_bits_data_o            (_rvvCore_io_vmeMtypeWb_1_bits_data),
    .io_vmeMtypeWb_2_valid_o                (_rvvCore_io_vmeMtypeWb_2_valid),
    .io_vmeMtypeWb_2_bits_rob_tag_o         (_rvvCore_io_vmeMtypeWb_2_bits_rob_tag),
    .io_vmeMtypeWb_2_bits_data_o            (_rvvCore_io_vmeMtypeWb_2_bits_data),
    .io_vmeMtypeWb_3_valid_o                (_rvvCore_io_vmeMtypeWb_3_valid),
    .io_vmeMtypeWb_3_bits_rob_tag_o         (_rvvCore_io_vmeMtypeWb_3_bits_rob_tag),
    .io_vmeMtypeWb_3_bits_data_o            (_rvvCore_io_vmeMtypeWb_3_bits_data)
  );
endmodule

`default_nettype wire
