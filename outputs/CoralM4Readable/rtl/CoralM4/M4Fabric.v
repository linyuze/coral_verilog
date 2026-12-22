// 原始实现  hdl/chisel/src/coralnpu/CoreAxi.scala
// 直接子实例  CoreDomainTlulBridge ×1   TlulRouter_11 ×1   CoreDomainTlulBridge_1 ×1   TlulRouter_12 ×1   TlulRouter_13 ×1
// Derived from Google CoralNPU · Apache-2.0 · modified for hierarchical Verilog
// 05   片上互连 · 取指、LSU 和调试三路独立译码
`default_nettype none
module M4Fabric(
    input wire [443:0]   external_to_fabric_i,  // 输入 to
    output wire [147:0]   fabric_to_debug_o,  // 输出 to 调试
    output wire [803:0]   fabric_to_memory_o,  // 输出 to
    output wire [424:0]   fabric_to_external_o,  // 输出 to
    output wire [273:0]   fabric_to_core_o,  // 输出 to core
    input wire [739:0]   memory_to_fabric_i,  // 输入 to
    input wire [228:0]   core_to_fabric_i,  // 输入 core to
    input wire [193:0]   debug_to_fabric_i,  // 输入 调试 to
    input wire [1:0]     control_to_fabric_i,  // 输入 控制 to
    input wire           bus_clk_i,  // 输入 bus 时钟
    input wire           global_reset_i  // 输入 复位
);
  wire           _extArbiter_io_hosts_0_a_ready;
  wire           _extArbiter_io_hosts_0_d_valid;
  wire [2:0]     _extArbiter_io_hosts_0_d_bits_opcode;
  wire [2:0]     _extArbiter_io_hosts_0_d_bits_param;
  wire [3:0]     _extArbiter_io_hosts_0_d_bits_size;
  wire [5:0]     _extArbiter_io_hosts_0_d_bits_source;
  wire           _extArbiter_io_hosts_0_d_bits_sink;
  wire [127:0]   _extArbiter_io_hosts_0_d_bits_data;
  wire           _extArbiter_io_hosts_0_d_bits_error;
  wire           _extArbiter_io_hosts_1_a_ready;
  wire           _extArbiter_io_hosts_1_d_valid;
  wire [2:0]     _extArbiter_io_hosts_1_d_bits_opcode;
  wire [2:0]     _extArbiter_io_hosts_1_d_bits_param;
  wire [3:0]     _extArbiter_io_hosts_1_d_bits_size;
  wire [5:0]     _extArbiter_io_hosts_1_d_bits_source;
  wire           _extArbiter_io_hosts_1_d_bits_sink;
  wire [127:0]   _extArbiter_io_hosts_1_d_bits_data;
  wire           _extArbiter_io_hosts_1_d_bits_error;
  wire           _extArbiter_io_hosts_2_a_ready;
  wire           _extArbiter_io_hosts_2_d_valid;
  wire [2:0]     _extArbiter_io_hosts_2_d_bits_opcode;
  wire [2:0]     _extArbiter_io_hosts_2_d_bits_param;
  wire [3:0]     _extArbiter_io_hosts_2_d_bits_size;
  wire [5:0]     _extArbiter_io_hosts_2_d_bits_source;
  wire           _extArbiter_io_hosts_2_d_bits_sink;
  wire [127:0]   _extArbiter_io_hosts_2_d_bits_data;
  wire           _extArbiter_io_hosts_2_d_bits_error;
  wire           _dmRouter_io_tl_h_a_ready;
  wire           _dmRouter_io_tl_h_d_valid;
  wire [2:0]     _dmRouter_io_tl_h_d_bits_opcode;
  wire [2:0]     _dmRouter_io_tl_h_d_bits_param;
  wire [3:0]     _dmRouter_io_tl_h_d_bits_size;
  wire [5:0]     _dmRouter_io_tl_h_d_bits_source;
  wire           _dmRouter_io_tl_h_d_bits_sink;
  wire [127:0]   _dmRouter_io_tl_h_d_bits_data;
  wire           _dmRouter_io_tl_h_d_bits_error;
  wire           _dmRouter_io_tl_d_0_a_valid;
  wire [2:0]     _dmRouter_io_tl_d_0_a_bits_opcode;
  wire [3:0]     _dmRouter_io_tl_d_0_a_bits_size;
  wire [5:0]     _dmRouter_io_tl_d_0_a_bits_source;
  wire [31:0]    _dmRouter_io_tl_d_0_a_bits_address;
  wire [15:0]    _dmRouter_io_tl_d_0_a_bits_mask;
  wire [127:0]   _dmRouter_io_tl_d_0_a_bits_data;
  wire           _dmRouter_io_tl_d_0_d_ready;
  wire           _dmRouter_io_tl_d_1_a_valid;
  wire [2:0]     _dmRouter_io_tl_d_1_a_bits_opcode;
  wire [3:0]     _dmRouter_io_tl_d_1_a_bits_size;
  wire [5:0]     _dmRouter_io_tl_d_1_a_bits_source;
  wire [31:0]    _dmRouter_io_tl_d_1_a_bits_address;
  wire [15:0]    _dmRouter_io_tl_d_1_a_bits_mask;
  wire [127:0]   _dmRouter_io_tl_d_1_a_bits_data;
  wire           _dmRouter_io_tl_d_1_d_ready;
  wire           _dmRouter_io_tl_d_2_a_valid;
  wire [2:0]     _dmRouter_io_tl_d_2_a_bits_opcode;
  wire [2:0]     _dmRouter_io_tl_d_2_a_bits_param;
  wire [3:0]     _dmRouter_io_tl_d_2_a_bits_size;
  wire [5:0]     _dmRouter_io_tl_d_2_a_bits_source;
  wire [31:0]    _dmRouter_io_tl_d_2_a_bits_address;
  wire [15:0]    _dmRouter_io_tl_d_2_a_bits_mask;
  wire [127:0]   _dmRouter_io_tl_d_2_a_bits_data;
  wire           _dmRouter_io_tl_d_2_d_ready;
  wire           _tlulRouter_io_tl_h_a_ready;
  wire           _tlulRouter_io_tl_h_d_valid;
  wire [2:0]     _tlulRouter_io_tl_h_d_bits_opcode;
  wire [2:0]     _tlulRouter_io_tl_h_d_bits_param;
  wire [3:0]     _tlulRouter_io_tl_h_d_bits_size;
  wire [5:0]     _tlulRouter_io_tl_h_d_bits_source;
  wire           _tlulRouter_io_tl_h_d_bits_sink;
  wire [127:0]   _tlulRouter_io_tl_h_d_bits_data;
  wire           _tlulRouter_io_tl_h_d_bits_error;
  wire           _tlulRouter_io_tl_d_0_a_valid;
  wire [2:0]     _tlulRouter_io_tl_d_0_a_bits_opcode;
  wire [3:0]     _tlulRouter_io_tl_d_0_a_bits_size;
  wire [5:0]     _tlulRouter_io_tl_d_0_a_bits_source;
  wire [31:0]    _tlulRouter_io_tl_d_0_a_bits_address;
  wire [15:0]    _tlulRouter_io_tl_d_0_a_bits_mask;
  wire [127:0]   _tlulRouter_io_tl_d_0_a_bits_data;
  wire           _tlulRouter_io_tl_d_0_d_ready;
  wire           _tlulRouter_io_tl_d_1_a_valid;
  wire [2:0]     _tlulRouter_io_tl_d_1_a_bits_opcode;
  wire [3:0]     _tlulRouter_io_tl_d_1_a_bits_size;
  wire [5:0]     _tlulRouter_io_tl_d_1_a_bits_source;
  wire [31:0]    _tlulRouter_io_tl_d_1_a_bits_address;
  wire [15:0]    _tlulRouter_io_tl_d_1_a_bits_mask;
  wire [127:0]   _tlulRouter_io_tl_d_1_a_bits_data;
  wire           _tlulRouter_io_tl_d_1_d_ready;
  wire           _tlulRouter_io_tl_d_2_a_valid;
  wire [2:0]     _tlulRouter_io_tl_d_2_a_bits_opcode;
  wire [3:0]     _tlulRouter_io_tl_d_2_a_bits_size;
  wire [5:0]     _tlulRouter_io_tl_d_2_a_bits_source;
  wire [31:0]    _tlulRouter_io_tl_d_2_a_bits_address;
  wire [15:0]    _tlulRouter_io_tl_d_2_a_bits_mask;
  wire [127:0]   _tlulRouter_io_tl_d_2_a_bits_data;
  wire           _tlulRouter_io_tl_d_2_d_ready;
  wire           _lsuBridge_io_tl_h_a_ready;
  wire           _lsuBridge_io_tl_h_d_valid;
  wire [5:0]     _lsuBridge_io_tl_h_d_bits_source;
  wire [127:0]   _lsuBridge_io_tl_h_d_bits_data;
  wire           _lsuBridge_io_tl_h_d_bits_error;
  wire           _lsuBridge_io_tl_d_a_valid;
  wire [2:0]     _lsuBridge_io_tl_d_a_bits_opcode;
  wire [3:0]     _lsuBridge_io_tl_d_a_bits_size;
  wire [5:0]     _lsuBridge_io_tl_d_a_bits_source;
  wire [31:0]    _lsuBridge_io_tl_d_a_bits_address;
  wire [15:0]    _lsuBridge_io_tl_d_a_bits_mask;
  wire [127:0]   _lsuBridge_io_tl_d_a_bits_data;
  wire           _lsuBridge_io_tl_d_d_ready;
  wire           _fetchRouter_io_tl_h_a_ready;
  wire           _fetchRouter_io_tl_h_d_valid;
  wire [2:0]     _fetchRouter_io_tl_h_d_bits_opcode;
  wire [2:0]     _fetchRouter_io_tl_h_d_bits_param;
  wire [3:0]     _fetchRouter_io_tl_h_d_bits_size;
  wire [5:0]     _fetchRouter_io_tl_h_d_bits_source;
  wire           _fetchRouter_io_tl_h_d_bits_sink;
  wire [127:0]   _fetchRouter_io_tl_h_d_bits_data;
  wire           _fetchRouter_io_tl_h_d_bits_error;
  wire           _fetchRouter_io_tl_d_0_a_valid;
  wire [5:0]     _fetchRouter_io_tl_d_0_a_bits_source;
  wire [31:0]    _fetchRouter_io_tl_d_0_a_bits_address;
  wire           _fetchRouter_io_tl_d_0_d_ready;
  wire           _fetchRouter_io_tl_d_1_a_valid;
  wire [5:0]     _fetchRouter_io_tl_d_1_a_bits_source;
  wire [31:0]    _fetchRouter_io_tl_d_1_a_bits_address;
  wire           _fetchRouter_io_tl_d_1_d_ready;
  wire           _fetchBridge_io_tl_h_a_ready;
  wire           _fetchBridge_io_tl_h_d_valid;
  wire [5:0]     _fetchBridge_io_tl_h_d_bits_source;
  wire [127:0]   _fetchBridge_io_tl_h_d_bits_data;
  wire           _fetchBridge_io_tl_h_d_bits_error;
  wire           _fetchBridge_io_tl_d_a_valid;
  wire [5:0]     _fetchBridge_io_tl_d_a_bits_source;
  wire [31:0]    _fetchBridge_io_tl_d_a_bits_address;
  wire           _fetchBridge_io_tl_d_d_ready;
  wire           _bankedItcm_io_tl_h_2_a_ready;
  wire           _bankedItcm_io_tl_h_2_d_valid;
  wire [2:0]     _bankedItcm_io_tl_h_2_d_bits_opcode;
  wire [2:0]     _bankedItcm_io_tl_h_2_d_bits_param;
  wire [3:0]     _bankedItcm_io_tl_h_2_d_bits_size;
  wire [5:0]     _bankedItcm_io_tl_h_2_d_bits_source;
  wire           _bankedItcm_io_tl_h_2_d_bits_sink;
  wire [127:0]   _bankedItcm_io_tl_h_2_d_bits_data;
  wire           _bankedItcm_io_tl_h_2_d_bits_error;
  wire           _bankedItcm_io_tl_h_3_a_ready;
  wire           _bankedItcm_io_tl_h_3_d_valid;
  wire [2:0]     _bankedItcm_io_tl_h_3_d_bits_opcode;
  wire [2:0]     _bankedItcm_io_tl_h_3_d_bits_param;
  wire [3:0]     _bankedItcm_io_tl_h_3_d_bits_size;
  wire [5:0]     _bankedItcm_io_tl_h_3_d_bits_source;
  wire           _bankedItcm_io_tl_h_3_d_bits_sink;
  wire [127:0]   _bankedItcm_io_tl_h_3_d_bits_data;
  wire           _bankedItcm_io_tl_h_3_d_bits_error;
  wire           _bankedItcm_io_tl_h_4_a_ready;
  wire           _bankedItcm_io_tl_h_4_d_valid;
  wire [2:0]     _bankedItcm_io_tl_h_4_d_bits_opcode;
  wire [2:0]     _bankedItcm_io_tl_h_4_d_bits_param;
  wire [3:0]     _bankedItcm_io_tl_h_4_d_bits_size;
  wire [5:0]     _bankedItcm_io_tl_h_4_d_bits_source;
  wire           _bankedItcm_io_tl_h_4_d_bits_sink;
  wire [127:0]   _bankedItcm_io_tl_h_4_d_bits_data;
  wire           _bankedItcm_io_tl_h_4_d_bits_error;
  wire           _bankedDtcm_io_tl_h_2_a_ready;
  wire           _bankedDtcm_io_tl_h_2_d_valid;
  wire [2:0]     _bankedDtcm_io_tl_h_2_d_bits_opcode;
  wire [2:0]     _bankedDtcm_io_tl_h_2_d_bits_param;
  wire [3:0]     _bankedDtcm_io_tl_h_2_d_bits_size;
  wire [5:0]     _bankedDtcm_io_tl_h_2_d_bits_source;
  wire           _bankedDtcm_io_tl_h_2_d_bits_sink;
  wire [127:0]   _bankedDtcm_io_tl_h_2_d_bits_data;
  wire           _bankedDtcm_io_tl_h_2_d_bits_error;
  wire           _bankedDtcm_io_tl_h_3_a_ready;
  wire           _bankedDtcm_io_tl_h_3_d_valid;
  wire [2:0]     _bankedDtcm_io_tl_h_3_d_bits_opcode;
  wire [2:0]     _bankedDtcm_io_tl_h_3_d_bits_param;
  wire [3:0]     _bankedDtcm_io_tl_h_3_d_bits_size;
  wire [5:0]     _bankedDtcm_io_tl_h_3_d_bits_source;
  wire           _bankedDtcm_io_tl_h_3_d_bits_sink;
  wire [127:0]   _bankedDtcm_io_tl_h_3_d_bits_data;
  wire           _bankedDtcm_io_tl_h_3_d_bits_error;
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
  wire           _dm_io_tlul_a_valid;
  wire [2:0]     _dm_io_tlul_a_bits_opcode;
  wire [2:0]     _dm_io_tlul_a_bits_param;
  wire [3:0]     _dm_io_tlul_a_bits_size;
  wire [5:0]     _dm_io_tlul_a_bits_source;
  wire [31:0]    _dm_io_tlul_a_bits_address;
  wire [15:0]    _dm_io_tlul_a_bits_mask;
  wire [127:0]   _dm_io_tlul_a_bits_data;
  wire           _dm_io_tlul_d_ready;
  wire           bridge_clk_en;
  wire           bridge_reset;

  // external → fabric，从高位到低位
  assign {
      _extArbiter_io_hosts_0_a_ready,
      _extArbiter_io_hosts_0_d_valid,
      _extArbiter_io_hosts_0_d_bits_opcode,
      _extArbiter_io_hosts_0_d_bits_param,
      _extArbiter_io_hosts_0_d_bits_size,
      _extArbiter_io_hosts_0_d_bits_source,
      _extArbiter_io_hosts_0_d_bits_sink,
      _extArbiter_io_hosts_0_d_bits_data,
      _extArbiter_io_hosts_0_d_bits_error,
      _extArbiter_io_hosts_1_a_ready,
      _extArbiter_io_hosts_1_d_valid,
      _extArbiter_io_hosts_1_d_bits_opcode,
      _extArbiter_io_hosts_1_d_bits_param,
      _extArbiter_io_hosts_1_d_bits_size,
      _extArbiter_io_hosts_1_d_bits_source,
      _extArbiter_io_hosts_1_d_bits_sink,
      _extArbiter_io_hosts_1_d_bits_data,
      _extArbiter_io_hosts_1_d_bits_error,
      _extArbiter_io_hosts_2_a_ready,
      _extArbiter_io_hosts_2_d_valid,
      _extArbiter_io_hosts_2_d_bits_opcode,
      _extArbiter_io_hosts_2_d_bits_param,
      _extArbiter_io_hosts_2_d_bits_size,
      _extArbiter_io_hosts_2_d_bits_source,
      _extArbiter_io_hosts_2_d_bits_sink,
      _extArbiter_io_hosts_2_d_bits_data,
      _extArbiter_io_hosts_2_d_bits_error
  } = external_to_fabric_i;

  // fabric → debug，从高位到低位
  assign fabric_to_debug_o = {
      _dmRouter_io_tl_h_a_ready,
      _dmRouter_io_tl_h_d_valid,
      _dmRouter_io_tl_h_d_bits_opcode,
      _dmRouter_io_tl_h_d_bits_param,
      _dmRouter_io_tl_h_d_bits_size,
      _dmRouter_io_tl_h_d_bits_source,
      _dmRouter_io_tl_h_d_bits_sink,
      _dmRouter_io_tl_h_d_bits_data,
      _dmRouter_io_tl_h_d_bits_error
  };

  // fabric → memory，从高位到低位
  assign fabric_to_memory_o = {
      _dmRouter_io_tl_d_0_a_valid,
      _dmRouter_io_tl_d_0_a_bits_opcode,
      _dmRouter_io_tl_d_0_a_bits_size,
      _dmRouter_io_tl_d_0_a_bits_source,
      _dmRouter_io_tl_d_0_a_bits_address,
      _dmRouter_io_tl_d_0_a_bits_mask,
      _dmRouter_io_tl_d_0_a_bits_data,
      _dmRouter_io_tl_d_0_d_ready,
      _dmRouter_io_tl_d_1_a_valid,
      _dmRouter_io_tl_d_1_a_bits_opcode,
      _dmRouter_io_tl_d_1_a_bits_size,
      _dmRouter_io_tl_d_1_a_bits_source,
      _dmRouter_io_tl_d_1_a_bits_address,
      _dmRouter_io_tl_d_1_a_bits_mask,
      _dmRouter_io_tl_d_1_a_bits_data,
      _dmRouter_io_tl_d_1_d_ready,
      _tlulRouter_io_tl_d_0_a_valid,
      _tlulRouter_io_tl_d_0_a_bits_opcode,
      _tlulRouter_io_tl_d_0_a_bits_size,
      _tlulRouter_io_tl_d_0_a_bits_source,
      _tlulRouter_io_tl_d_0_a_bits_address,
      _tlulRouter_io_tl_d_0_a_bits_mask,
      _tlulRouter_io_tl_d_0_a_bits_data,
      _tlulRouter_io_tl_d_0_d_ready,
      _tlulRouter_io_tl_d_1_a_valid,
      _tlulRouter_io_tl_d_1_a_bits_opcode,
      _tlulRouter_io_tl_d_1_a_bits_size,
      _tlulRouter_io_tl_d_1_a_bits_source,
      _tlulRouter_io_tl_d_1_a_bits_address,
      _tlulRouter_io_tl_d_1_a_bits_mask,
      _tlulRouter_io_tl_d_1_a_bits_data,
      _tlulRouter_io_tl_d_1_d_ready,
      _fetchRouter_io_tl_d_0_a_valid,
      _fetchRouter_io_tl_d_0_a_bits_source,
      _fetchRouter_io_tl_d_0_a_bits_address,
      _fetchRouter_io_tl_d_0_d_ready
  };

  // fabric → external，从高位到低位
  assign fabric_to_external_o = {
      _dmRouter_io_tl_d_2_a_valid,
      _dmRouter_io_tl_d_2_a_bits_opcode,
      _dmRouter_io_tl_d_2_a_bits_param,
      _dmRouter_io_tl_d_2_a_bits_size,
      _dmRouter_io_tl_d_2_a_bits_source,
      _dmRouter_io_tl_d_2_a_bits_address,
      _dmRouter_io_tl_d_2_a_bits_mask,
      _dmRouter_io_tl_d_2_a_bits_data,
      _dmRouter_io_tl_d_2_d_ready,
      _tlulRouter_io_tl_d_2_a_valid,
      _tlulRouter_io_tl_d_2_a_bits_opcode,
      _tlulRouter_io_tl_d_2_a_bits_size,
      _tlulRouter_io_tl_d_2_a_bits_source,
      _tlulRouter_io_tl_d_2_a_bits_address,
      _tlulRouter_io_tl_d_2_a_bits_mask,
      _tlulRouter_io_tl_d_2_a_bits_data,
      _tlulRouter_io_tl_d_2_d_ready,
      _fetchRouter_io_tl_d_1_a_valid,
      _fetchRouter_io_tl_d_1_a_bits_source,
      _fetchRouter_io_tl_d_1_a_bits_address,
      _fetchRouter_io_tl_d_1_d_ready
  };

  // fabric → core，从高位到低位
  assign fabric_to_core_o = {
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
  };

  // memory → fabric，从高位到低位
  assign {
      _bankedItcm_io_tl_h_2_a_ready,
      _bankedItcm_io_tl_h_2_d_valid,
      _bankedItcm_io_tl_h_2_d_bits_opcode,
      _bankedItcm_io_tl_h_2_d_bits_param,
      _bankedItcm_io_tl_h_2_d_bits_size,
      _bankedItcm_io_tl_h_2_d_bits_source,
      _bankedItcm_io_tl_h_2_d_bits_sink,
      _bankedItcm_io_tl_h_2_d_bits_data,
      _bankedItcm_io_tl_h_2_d_bits_error,
      _bankedItcm_io_tl_h_3_a_ready,
      _bankedItcm_io_tl_h_3_d_valid,
      _bankedItcm_io_tl_h_3_d_bits_opcode,
      _bankedItcm_io_tl_h_3_d_bits_param,
      _bankedItcm_io_tl_h_3_d_bits_size,
      _bankedItcm_io_tl_h_3_d_bits_source,
      _bankedItcm_io_tl_h_3_d_bits_sink,
      _bankedItcm_io_tl_h_3_d_bits_data,
      _bankedItcm_io_tl_h_3_d_bits_error,
      _bankedItcm_io_tl_h_4_a_ready,
      _bankedItcm_io_tl_h_4_d_valid,
      _bankedItcm_io_tl_h_4_d_bits_opcode,
      _bankedItcm_io_tl_h_4_d_bits_param,
      _bankedItcm_io_tl_h_4_d_bits_size,
      _bankedItcm_io_tl_h_4_d_bits_source,
      _bankedItcm_io_tl_h_4_d_bits_sink,
      _bankedItcm_io_tl_h_4_d_bits_data,
      _bankedItcm_io_tl_h_4_d_bits_error,
      _bankedDtcm_io_tl_h_2_a_ready,
      _bankedDtcm_io_tl_h_2_d_valid,
      _bankedDtcm_io_tl_h_2_d_bits_opcode,
      _bankedDtcm_io_tl_h_2_d_bits_param,
      _bankedDtcm_io_tl_h_2_d_bits_size,
      _bankedDtcm_io_tl_h_2_d_bits_source,
      _bankedDtcm_io_tl_h_2_d_bits_sink,
      _bankedDtcm_io_tl_h_2_d_bits_data,
      _bankedDtcm_io_tl_h_2_d_bits_error,
      _bankedDtcm_io_tl_h_3_a_ready,
      _bankedDtcm_io_tl_h_3_d_valid,
      _bankedDtcm_io_tl_h_3_d_bits_opcode,
      _bankedDtcm_io_tl_h_3_d_bits_param,
      _bankedDtcm_io_tl_h_3_d_bits_size,
      _bankedDtcm_io_tl_h_3_d_bits_source,
      _bankedDtcm_io_tl_h_3_d_bits_sink,
      _bankedDtcm_io_tl_h_3_d_bits_data,
      _bankedDtcm_io_tl_h_3_d_bits_error
  } = memory_to_fabric_i;

  // core → fabric，从高位到低位
  assign {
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
  } = core_to_fabric_i;

  // debug → fabric，从高位到低位
  assign {
      _dm_io_tlul_a_valid,
      _dm_io_tlul_a_bits_opcode,
      _dm_io_tlul_a_bits_param,
      _dm_io_tlul_a_bits_size,
      _dm_io_tlul_a_bits_source,
      _dm_io_tlul_a_bits_address,
      _dm_io_tlul_a_bits_mask,
      _dm_io_tlul_a_bits_data,
      _dm_io_tlul_d_ready
  } = debug_to_fabric_i;

  // control → fabric，从高位到低位
  assign {
      bridge_clk_en,
      bridge_reset
  } = control_to_fabric_i;


  // fetchBridge  |  取指域 → ITCM 或外部
  CoreDomainTlulBridge fetchBridge (
    .clock_i                  (bus_clk_i),
    .reset_i                  (global_reset_i),
    .io_tl_h_a_ready_o        (_fetchBridge_io_tl_h_a_ready),
    .io_tl_h_a_valid_i        (_core_io_tlul_fetch_a_valid),
    .io_tl_h_a_bits_source_i  (_core_io_tlul_fetch_a_bits_source),
    .io_tl_h_a_bits_address_i (_core_io_tlul_fetch_a_bits_address),
    .io_tl_h_d_valid_o        (_fetchBridge_io_tl_h_d_valid),
    .io_tl_h_d_bits_source_o  (_fetchBridge_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_data_o    (_fetchBridge_io_tl_h_d_bits_data),
    .io_tl_h_d_bits_error_o   (_fetchBridge_io_tl_h_d_bits_error),
    .io_tl_d_a_ready_i        (_fetchRouter_io_tl_h_a_ready),
    .io_tl_d_a_valid_o        (_fetchBridge_io_tl_d_a_valid),
    .io_tl_d_a_bits_source_o  (_fetchBridge_io_tl_d_a_bits_source),
    .io_tl_d_a_bits_address_o (_fetchBridge_io_tl_d_a_bits_address),
    .io_tl_d_d_ready_o        (_fetchBridge_io_tl_d_d_ready),
    .io_tl_d_d_valid_i        (_fetchRouter_io_tl_h_d_valid),
    .io_tl_d_d_bits_opcode_i  (_fetchRouter_io_tl_h_d_bits_opcode),
    .io_tl_d_d_bits_param_i   (_fetchRouter_io_tl_h_d_bits_param),
    .io_tl_d_d_bits_size_i    (_fetchRouter_io_tl_h_d_bits_size),
    .io_tl_d_d_bits_source_i  (_fetchRouter_io_tl_h_d_bits_source),
    .io_tl_d_d_bits_sink_i    (_fetchRouter_io_tl_h_d_bits_sink),
    .io_tl_d_d_bits_data_i    (_fetchRouter_io_tl_h_d_bits_data),
    .io_tl_d_d_bits_error_i   (_fetchRouter_io_tl_h_d_bits_error),
    .io_coreClkEn_i           (bridge_clk_en),
    .io_coreReset_i           (bridge_reset)
  );


  // fetchRouter  |  端口 0 是 ITCM，端口 1 是外部 AXI
  TlulRouter_11 fetchRouter (
    .clock_i                    (bus_clk_i),
    .reset_i                    (global_reset_i),
    .io_tl_h_a_ready_o          (_fetchRouter_io_tl_h_a_ready),
    .io_tl_h_a_valid_i          (_fetchBridge_io_tl_d_a_valid),
    .io_tl_h_a_bits_source_i    (_fetchBridge_io_tl_d_a_bits_source),
    .io_tl_h_a_bits_address_i   (_fetchBridge_io_tl_d_a_bits_address),
    .io_tl_h_d_ready_i          (_fetchBridge_io_tl_d_d_ready),
    .io_tl_h_d_valid_o          (_fetchRouter_io_tl_h_d_valid),
    .io_tl_h_d_bits_opcode_o    (_fetchRouter_io_tl_h_d_bits_opcode),
    .io_tl_h_d_bits_param_o     (_fetchRouter_io_tl_h_d_bits_param),
    .io_tl_h_d_bits_size_o      (_fetchRouter_io_tl_h_d_bits_size),
    .io_tl_h_d_bits_source_o    (_fetchRouter_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_sink_o      (_fetchRouter_io_tl_h_d_bits_sink),
    .io_tl_h_d_bits_data_o      (_fetchRouter_io_tl_h_d_bits_data),
    .io_tl_h_d_bits_error_o     (_fetchRouter_io_tl_h_d_bits_error),
    .io_tl_d_0_a_ready_i        (_bankedItcm_io_tl_h_2_a_ready),
    .io_tl_d_0_a_valid_o        (_fetchRouter_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_source_o  (_fetchRouter_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address_o (_fetchRouter_io_tl_d_0_a_bits_address),
    .io_tl_d_0_d_ready_o        (_fetchRouter_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid_i        (_bankedItcm_io_tl_h_2_d_valid),
    .io_tl_d_0_d_bits_opcode_i  (_bankedItcm_io_tl_h_2_d_bits_opcode),
    .io_tl_d_0_d_bits_param_i   (_bankedItcm_io_tl_h_2_d_bits_param),
    .io_tl_d_0_d_bits_size_i    (_bankedItcm_io_tl_h_2_d_bits_size),
    .io_tl_d_0_d_bits_source_i  (_bankedItcm_io_tl_h_2_d_bits_source),
    .io_tl_d_0_d_bits_sink_i    (_bankedItcm_io_tl_h_2_d_bits_sink),
    .io_tl_d_0_d_bits_data_i    (_bankedItcm_io_tl_h_2_d_bits_data),
    .io_tl_d_0_d_bits_error_i   (_bankedItcm_io_tl_h_2_d_bits_error),
    .io_tl_d_1_a_ready_i        (_extArbiter_io_hosts_2_a_ready),
    .io_tl_d_1_a_valid_o        (_fetchRouter_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_source_o  (_fetchRouter_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address_o (_fetchRouter_io_tl_d_1_a_bits_address),
    .io_tl_d_1_d_ready_o        (_fetchRouter_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid_i        (_extArbiter_io_hosts_2_d_valid),
    .io_tl_d_1_d_bits_opcode_i  (_extArbiter_io_hosts_2_d_bits_opcode),
    .io_tl_d_1_d_bits_param_i   (_extArbiter_io_hosts_2_d_bits_param),
    .io_tl_d_1_d_bits_size_i    (_extArbiter_io_hosts_2_d_bits_size),
    .io_tl_d_1_d_bits_source_i  (_extArbiter_io_hosts_2_d_bits_source),
    .io_tl_d_1_d_bits_sink_i    (_extArbiter_io_hosts_2_d_bits_sink),
    .io_tl_d_1_d_bits_data_i    (_extArbiter_io_hosts_2_d_bits_data),
    .io_tl_d_1_d_bits_error_i   (_extArbiter_io_hosts_2_d_bits_error)
  );


  // lsuBridge  |  LSU 域 → 存储或外部
  CoreDomainTlulBridge_1 lsuBridge (
    .clock_i                  (bus_clk_i),
    .reset_i                  (global_reset_i),
    .io_tl_h_a_ready_o        (_lsuBridge_io_tl_h_a_ready),
    .io_tl_h_a_valid_i        (_core_io_tlul_lsu_a_valid),
    .io_tl_h_a_bits_opcode_i  (_core_io_tlul_lsu_a_bits_opcode),
    .io_tl_h_a_bits_size_i    (_core_io_tlul_lsu_a_bits_size),
    .io_tl_h_a_bits_source_i  (_core_io_tlul_lsu_a_bits_source),
    .io_tl_h_a_bits_address_i (_core_io_tlul_lsu_a_bits_address),
    .io_tl_h_a_bits_mask_i    (_core_io_tlul_lsu_a_bits_mask),
    .io_tl_h_a_bits_data_i    (_core_io_tlul_lsu_a_bits_data),
    .io_tl_h_d_valid_o        (_lsuBridge_io_tl_h_d_valid),
    .io_tl_h_d_bits_source_o  (_lsuBridge_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_data_o    (_lsuBridge_io_tl_h_d_bits_data),
    .io_tl_h_d_bits_error_o   (_lsuBridge_io_tl_h_d_bits_error),
    .io_tl_d_a_ready_i        (_tlulRouter_io_tl_h_a_ready),
    .io_tl_d_a_valid_o        (_lsuBridge_io_tl_d_a_valid),
    .io_tl_d_a_bits_opcode_o  (_lsuBridge_io_tl_d_a_bits_opcode),
    .io_tl_d_a_bits_size_o    (_lsuBridge_io_tl_d_a_bits_size),
    .io_tl_d_a_bits_source_o  (_lsuBridge_io_tl_d_a_bits_source),
    .io_tl_d_a_bits_address_o (_lsuBridge_io_tl_d_a_bits_address),
    .io_tl_d_a_bits_mask_o    (_lsuBridge_io_tl_d_a_bits_mask),
    .io_tl_d_a_bits_data_o    (_lsuBridge_io_tl_d_a_bits_data),
    .io_tl_d_d_ready_o        (_lsuBridge_io_tl_d_d_ready),
    .io_tl_d_d_valid_i        (_tlulRouter_io_tl_h_d_valid),
    .io_tl_d_d_bits_opcode_i  (_tlulRouter_io_tl_h_d_bits_opcode),
    .io_tl_d_d_bits_param_i   (_tlulRouter_io_tl_h_d_bits_param),
    .io_tl_d_d_bits_size_i    (_tlulRouter_io_tl_h_d_bits_size),
    .io_tl_d_d_bits_source_i  (_tlulRouter_io_tl_h_d_bits_source),
    .io_tl_d_d_bits_sink_i    (_tlulRouter_io_tl_h_d_bits_sink),
    .io_tl_d_d_bits_data_i    (_tlulRouter_io_tl_h_d_bits_data),
    .io_tl_d_d_bits_error_i   (_tlulRouter_io_tl_h_d_bits_error),
    .io_coreClkEn_i           (bridge_clk_en),
    .io_coreReset_i           (bridge_reset)
  );


  // tlulRouter  |  端口 0 是 DTCM，1 是只读 ITCM，2 是外部
  TlulRouter_12 tlulRouter (
    .clock_i                    (bus_clk_i),
    .reset_i                    (global_reset_i),
    .io_tl_h_a_ready_o          (_tlulRouter_io_tl_h_a_ready),
    .io_tl_h_a_valid_i          (_lsuBridge_io_tl_d_a_valid),
    .io_tl_h_a_bits_opcode_i    (_lsuBridge_io_tl_d_a_bits_opcode),
    .io_tl_h_a_bits_size_i      (_lsuBridge_io_tl_d_a_bits_size),
    .io_tl_h_a_bits_source_i    (_lsuBridge_io_tl_d_a_bits_source),
    .io_tl_h_a_bits_address_i   (_lsuBridge_io_tl_d_a_bits_address),
    .io_tl_h_a_bits_mask_i      (_lsuBridge_io_tl_d_a_bits_mask),
    .io_tl_h_a_bits_data_i      (_lsuBridge_io_tl_d_a_bits_data),
    .io_tl_h_d_ready_i          (_lsuBridge_io_tl_d_d_ready),
    .io_tl_h_d_valid_o          (_tlulRouter_io_tl_h_d_valid),
    .io_tl_h_d_bits_opcode_o    (_tlulRouter_io_tl_h_d_bits_opcode),
    .io_tl_h_d_bits_param_o     (_tlulRouter_io_tl_h_d_bits_param),
    .io_tl_h_d_bits_size_o      (_tlulRouter_io_tl_h_d_bits_size),
    .io_tl_h_d_bits_source_o    (_tlulRouter_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_sink_o      (_tlulRouter_io_tl_h_d_bits_sink),
    .io_tl_h_d_bits_data_o      (_tlulRouter_io_tl_h_d_bits_data),
    .io_tl_h_d_bits_error_o     (_tlulRouter_io_tl_h_d_bits_error),
    .io_tl_d_0_a_ready_i        (_bankedDtcm_io_tl_h_2_a_ready),
    .io_tl_d_0_a_valid_o        (_tlulRouter_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_opcode_o  (_tlulRouter_io_tl_d_0_a_bits_opcode),
    .io_tl_d_0_a_bits_size_o    (_tlulRouter_io_tl_d_0_a_bits_size),
    .io_tl_d_0_a_bits_source_o  (_tlulRouter_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address_o (_tlulRouter_io_tl_d_0_a_bits_address),
    .io_tl_d_0_a_bits_mask_o    (_tlulRouter_io_tl_d_0_a_bits_mask),
    .io_tl_d_0_a_bits_data_o    (_tlulRouter_io_tl_d_0_a_bits_data),
    .io_tl_d_0_d_ready_o        (_tlulRouter_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid_i        (_bankedDtcm_io_tl_h_2_d_valid),
    .io_tl_d_0_d_bits_opcode_i  (_bankedDtcm_io_tl_h_2_d_bits_opcode),
    .io_tl_d_0_d_bits_param_i   (_bankedDtcm_io_tl_h_2_d_bits_param),
    .io_tl_d_0_d_bits_size_i    (_bankedDtcm_io_tl_h_2_d_bits_size),
    .io_tl_d_0_d_bits_source_i  (_bankedDtcm_io_tl_h_2_d_bits_source),
    .io_tl_d_0_d_bits_sink_i    (_bankedDtcm_io_tl_h_2_d_bits_sink),
    .io_tl_d_0_d_bits_data_i    (_bankedDtcm_io_tl_h_2_d_bits_data),
    .io_tl_d_0_d_bits_error_i   (_bankedDtcm_io_tl_h_2_d_bits_error),
    .io_tl_d_1_a_ready_i        (_bankedItcm_io_tl_h_3_a_ready),
    .io_tl_d_1_a_valid_o        (_tlulRouter_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_opcode_o  (_tlulRouter_io_tl_d_1_a_bits_opcode),
    .io_tl_d_1_a_bits_size_o    (_tlulRouter_io_tl_d_1_a_bits_size),
    .io_tl_d_1_a_bits_source_o  (_tlulRouter_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address_o (_tlulRouter_io_tl_d_1_a_bits_address),
    .io_tl_d_1_a_bits_mask_o    (_tlulRouter_io_tl_d_1_a_bits_mask),
    .io_tl_d_1_a_bits_data_o    (_tlulRouter_io_tl_d_1_a_bits_data),
    .io_tl_d_1_d_ready_o        (_tlulRouter_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid_i        (_bankedItcm_io_tl_h_3_d_valid),
    .io_tl_d_1_d_bits_opcode_i  (_bankedItcm_io_tl_h_3_d_bits_opcode),
    .io_tl_d_1_d_bits_param_i   (_bankedItcm_io_tl_h_3_d_bits_param),
    .io_tl_d_1_d_bits_size_i    (_bankedItcm_io_tl_h_3_d_bits_size),
    .io_tl_d_1_d_bits_source_i  (_bankedItcm_io_tl_h_3_d_bits_source),
    .io_tl_d_1_d_bits_sink_i    (_bankedItcm_io_tl_h_3_d_bits_sink),
    .io_tl_d_1_d_bits_data_i    (_bankedItcm_io_tl_h_3_d_bits_data),
    .io_tl_d_1_d_bits_error_i   (_bankedItcm_io_tl_h_3_d_bits_error),
    .io_tl_d_2_a_ready_i        (_extArbiter_io_hosts_0_a_ready),
    .io_tl_d_2_a_valid_o        (_tlulRouter_io_tl_d_2_a_valid),
    .io_tl_d_2_a_bits_opcode_o  (_tlulRouter_io_tl_d_2_a_bits_opcode),
    .io_tl_d_2_a_bits_size_o    (_tlulRouter_io_tl_d_2_a_bits_size),
    .io_tl_d_2_a_bits_source_o  (_tlulRouter_io_tl_d_2_a_bits_source),
    .io_tl_d_2_a_bits_address_o (_tlulRouter_io_tl_d_2_a_bits_address),
    .io_tl_d_2_a_bits_mask_o    (_tlulRouter_io_tl_d_2_a_bits_mask),
    .io_tl_d_2_a_bits_data_o    (_tlulRouter_io_tl_d_2_a_bits_data),
    .io_tl_d_2_d_ready_o        (_tlulRouter_io_tl_d_2_d_ready),
    .io_tl_d_2_d_valid_i        (_extArbiter_io_hosts_0_d_valid),
    .io_tl_d_2_d_bits_opcode_i  (_extArbiter_io_hosts_0_d_bits_opcode),
    .io_tl_d_2_d_bits_param_i   (_extArbiter_io_hosts_0_d_bits_param),
    .io_tl_d_2_d_bits_size_i    (_extArbiter_io_hosts_0_d_bits_size),
    .io_tl_d_2_d_bits_source_i  (_extArbiter_io_hosts_0_d_bits_source),
    .io_tl_d_2_d_bits_sink_i    (_extArbiter_io_hosts_0_d_bits_sink),
    .io_tl_d_2_d_bits_data_i    (_extArbiter_io_hosts_0_d_bits_data),
    .io_tl_d_2_d_bits_error_i   (_extArbiter_io_hosts_0_d_bits_error)
  );


  // dmRouter  |  调试端口 0 是 ITCM，1 是 DTCM，2 是外部
  TlulRouter_13 dmRouter (
    .clock_i                    (bus_clk_i),
    .reset_i                    (global_reset_i),
    .io_tl_h_a_ready_o          (_dmRouter_io_tl_h_a_ready),
    .io_tl_h_a_valid_i          (_dm_io_tlul_a_valid),
    .io_tl_h_a_bits_opcode_i    (_dm_io_tlul_a_bits_opcode),
    .io_tl_h_a_bits_param_i     (_dm_io_tlul_a_bits_param),
    .io_tl_h_a_bits_size_i      (_dm_io_tlul_a_bits_size),
    .io_tl_h_a_bits_source_i    (_dm_io_tlul_a_bits_source),
    .io_tl_h_a_bits_address_i   (_dm_io_tlul_a_bits_address),
    .io_tl_h_a_bits_mask_i      (_dm_io_tlul_a_bits_mask),
    .io_tl_h_a_bits_data_i      (_dm_io_tlul_a_bits_data),
    .io_tl_h_d_ready_i          (_dm_io_tlul_d_ready),
    .io_tl_h_d_valid_o          (_dmRouter_io_tl_h_d_valid),
    .io_tl_h_d_bits_opcode_o    (_dmRouter_io_tl_h_d_bits_opcode),
    .io_tl_h_d_bits_param_o     (_dmRouter_io_tl_h_d_bits_param),
    .io_tl_h_d_bits_size_o      (_dmRouter_io_tl_h_d_bits_size),
    .io_tl_h_d_bits_source_o    (_dmRouter_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_sink_o      (_dmRouter_io_tl_h_d_bits_sink),
    .io_tl_h_d_bits_data_o      (_dmRouter_io_tl_h_d_bits_data),
    .io_tl_h_d_bits_error_o     (_dmRouter_io_tl_h_d_bits_error),
    .io_tl_d_0_a_ready_i        (_bankedItcm_io_tl_h_4_a_ready),
    .io_tl_d_0_a_valid_o        (_dmRouter_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_opcode_o  (_dmRouter_io_tl_d_0_a_bits_opcode),
    .io_tl_d_0_a_bits_size_o    (_dmRouter_io_tl_d_0_a_bits_size),
    .io_tl_d_0_a_bits_source_o  (_dmRouter_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address_o (_dmRouter_io_tl_d_0_a_bits_address),
    .io_tl_d_0_a_bits_mask_o    (_dmRouter_io_tl_d_0_a_bits_mask),
    .io_tl_d_0_a_bits_data_o    (_dmRouter_io_tl_d_0_a_bits_data),
    .io_tl_d_0_d_ready_o        (_dmRouter_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid_i        (_bankedItcm_io_tl_h_4_d_valid),
    .io_tl_d_0_d_bits_opcode_i  (_bankedItcm_io_tl_h_4_d_bits_opcode),
    .io_tl_d_0_d_bits_param_i   (_bankedItcm_io_tl_h_4_d_bits_param),
    .io_tl_d_0_d_bits_size_i    (_bankedItcm_io_tl_h_4_d_bits_size),
    .io_tl_d_0_d_bits_source_i  (_bankedItcm_io_tl_h_4_d_bits_source),
    .io_tl_d_0_d_bits_sink_i    (_bankedItcm_io_tl_h_4_d_bits_sink),
    .io_tl_d_0_d_bits_data_i    (_bankedItcm_io_tl_h_4_d_bits_data),
    .io_tl_d_0_d_bits_error_i   (_bankedItcm_io_tl_h_4_d_bits_error),
    .io_tl_d_1_a_ready_i        (_bankedDtcm_io_tl_h_3_a_ready),
    .io_tl_d_1_a_valid_o        (_dmRouter_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_opcode_o  (_dmRouter_io_tl_d_1_a_bits_opcode),
    .io_tl_d_1_a_bits_size_o    (_dmRouter_io_tl_d_1_a_bits_size),
    .io_tl_d_1_a_bits_source_o  (_dmRouter_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address_o (_dmRouter_io_tl_d_1_a_bits_address),
    .io_tl_d_1_a_bits_mask_o    (_dmRouter_io_tl_d_1_a_bits_mask),
    .io_tl_d_1_a_bits_data_o    (_dmRouter_io_tl_d_1_a_bits_data),
    .io_tl_d_1_d_ready_o        (_dmRouter_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid_i        (_bankedDtcm_io_tl_h_3_d_valid),
    .io_tl_d_1_d_bits_opcode_i  (_bankedDtcm_io_tl_h_3_d_bits_opcode),
    .io_tl_d_1_d_bits_param_i   (_bankedDtcm_io_tl_h_3_d_bits_param),
    .io_tl_d_1_d_bits_size_i    (_bankedDtcm_io_tl_h_3_d_bits_size),
    .io_tl_d_1_d_bits_source_i  (_bankedDtcm_io_tl_h_3_d_bits_source),
    .io_tl_d_1_d_bits_sink_i    (_bankedDtcm_io_tl_h_3_d_bits_sink),
    .io_tl_d_1_d_bits_data_i    (_bankedDtcm_io_tl_h_3_d_bits_data),
    .io_tl_d_1_d_bits_error_i   (_bankedDtcm_io_tl_h_3_d_bits_error),
    .io_tl_d_2_a_ready_i        (_extArbiter_io_hosts_1_a_ready),
    .io_tl_d_2_a_valid_o        (_dmRouter_io_tl_d_2_a_valid),
    .io_tl_d_2_a_bits_opcode_o  (_dmRouter_io_tl_d_2_a_bits_opcode),
    .io_tl_d_2_a_bits_param_o   (_dmRouter_io_tl_d_2_a_bits_param),
    .io_tl_d_2_a_bits_size_o    (_dmRouter_io_tl_d_2_a_bits_size),
    .io_tl_d_2_a_bits_source_o  (_dmRouter_io_tl_d_2_a_bits_source),
    .io_tl_d_2_a_bits_address_o (_dmRouter_io_tl_d_2_a_bits_address),
    .io_tl_d_2_a_bits_mask_o    (_dmRouter_io_tl_d_2_a_bits_mask),
    .io_tl_d_2_a_bits_data_o    (_dmRouter_io_tl_d_2_a_bits_data),
    .io_tl_d_2_d_ready_o        (_dmRouter_io_tl_d_2_d_ready),
    .io_tl_d_2_d_valid_i        (_extArbiter_io_hosts_1_d_valid),
    .io_tl_d_2_d_bits_opcode_i  (_extArbiter_io_hosts_1_d_bits_opcode),
    .io_tl_d_2_d_bits_param_i   (_extArbiter_io_hosts_1_d_bits_param),
    .io_tl_d_2_d_bits_size_i    (_extArbiter_io_hosts_1_d_bits_size),
    .io_tl_d_2_d_bits_source_i  (_extArbiter_io_hosts_1_d_bits_source),
    .io_tl_d_2_d_bits_sink_i    (_extArbiter_io_hosts_1_d_bits_sink),
    .io_tl_d_2_d_bits_data_i    (_extArbiter_io_hosts_1_d_bits_data),
    .io_tl_d_2_d_bits_error_i   (_extArbiter_io_hosts_1_d_bits_error)
  );
endmodule
`default_nettype wire
