// 原始实现  hdl/chisel/src/coralnpu/CoreAxi.scala
// 直接子实例  ExtArbiter ×1   TLUL2Axi ×1
// Derived from Google CoralNPU · Apache-2.0 · modified for hierarchical Verilog
// 07   出站 AXI · LSU、调试和取指共用主口，source 标识返回路径
`default_nettype none
module M4External(
    output wire [443:0]   external_to_fabric_o,  // 输出 to
    input wire [424:0]   fabric_to_external_i,  // 输入 to
    input wire           bus_clk_i,  // 输入 bus 时钟
    input wire           axi_open_i,  // 输入 AXI 总线 open
    input wire           global_reset_i,  // 输入 复位
    input wire           io_axi_master_write_addr_ready_i,  // 输入 AXI 总线 写 地址 就绪
    output wire           io_axi_master_write_addr_valid_o,  // 输出 AXI 总线 写 地址 有效
    output wire [31:0]    io_axi_master_write_addr_bits_addr_o,  // 输出 AXI 总线 写 地址 位域 地址
    output wire [2:0]     io_axi_master_write_addr_bits_prot_o,  // 输出 AXI 总线 写 地址 位域 保护属性
    output wire [5:0]     io_axi_master_write_addr_bits_id_o,  // 输出 AXI 总线 写 地址 位域 编号
    output wire [7:0]     io_axi_master_write_addr_bits_len_o,  // 输出 AXI 总线 写 地址 位域 长度
    output wire [2:0]     io_axi_master_write_addr_bits_size_o,  // 输出 AXI 总线 写 地址 位域 长度
    output wire [1:0]     io_axi_master_write_addr_bits_burst_o,  // 输出 AXI 总线 写 地址 位域 突发类型
    output wire           io_axi_master_write_addr_bits_lock_o,  // 输出 AXI 总线 写 地址 位域 锁定
    output wire [3:0]     io_axi_master_write_addr_bits_cache_o,  // 输出 AXI 总线 写 地址 位域 缓存属性
    output wire [3:0]     io_axi_master_write_addr_bits_qos_o,  // 输出 AXI 总线 写 地址 位域 服务质量
    output wire [3:0]     io_axi_master_write_addr_bits_region_o,  // 输出 AXI 总线 写 地址 位域 区域
    input wire           io_axi_master_write_data_ready_i,  // 输入 AXI 总线 写 数据 就绪
    output wire           io_axi_master_write_data_valid_o,  // 输出 AXI 总线 写 数据 有效
    output wire [127:0]   io_axi_master_write_data_bits_data_o,  // 输出 AXI 总线 写 数据 位域 数据
    output wire           io_axi_master_write_data_bits_last_o,  // 输出 AXI 总线 写 数据 位域 末拍
    output wire [15:0]    io_axi_master_write_data_bits_strb_o,  // 输出 AXI 总线 写 数据 位域 字节选通
    output wire           io_axi_master_write_resp_ready_o,  // 输出 AXI 总线 写 响应 就绪
    input wire           io_axi_master_write_resp_valid_i,  // 输入 AXI 总线 写 响应 有效
    input wire [5:0]     io_axi_master_write_resp_bits_id_i,  // 输入 AXI 总线 写 响应 位域 编号
    input wire [1:0]     io_axi_master_write_resp_bits_resp_i,  // 输入 AXI 总线 写 响应 位域 响应
    input wire           io_axi_master_read_addr_ready_i,  // 输入 AXI 总线 读 地址 就绪
    output wire           io_axi_master_read_addr_valid_o,  // 输出 AXI 总线 读 地址 有效
    output wire [31:0]    io_axi_master_read_addr_bits_addr_o,  // 输出 AXI 总线 读 地址 位域 地址
    output wire [2:0]     io_axi_master_read_addr_bits_prot_o,  // 输出 AXI 总线 读 地址 位域 保护属性
    output wire [5:0]     io_axi_master_read_addr_bits_id_o,  // 输出 AXI 总线 读 地址 位域 编号
    output wire [7:0]     io_axi_master_read_addr_bits_len_o,  // 输出 AXI 总线 读 地址 位域 长度
    output wire [2:0]     io_axi_master_read_addr_bits_size_o,  // 输出 AXI 总线 读 地址 位域 长度
    output wire [1:0]     io_axi_master_read_addr_bits_burst_o,  // 输出 AXI 总线 读 地址 位域 突发类型
    output wire           io_axi_master_read_addr_bits_lock_o,  // 输出 AXI 总线 读 地址 位域 锁定
    output wire [3:0]     io_axi_master_read_addr_bits_cache_o,  // 输出 AXI 总线 读 地址 位域 缓存属性
    output wire [3:0]     io_axi_master_read_addr_bits_qos_o,  // 输出 AXI 总线 读 地址 位域 服务质量
    output wire [3:0]     io_axi_master_read_addr_bits_region_o,  // 输出 AXI 总线 读 地址 位域 区域
    output wire           io_axi_master_read_data_ready_o,  // 输出 AXI 总线 读 数据 就绪
    input wire           io_axi_master_read_data_valid_i,  // 输入 AXI 总线 读 数据 有效
    input wire [127:0]   io_axi_master_read_data_bits_data_i,  // 输入 AXI 总线 读 数据 位域 数据
    input wire [5:0]     io_axi_master_read_data_bits_id_i,  // 输入 AXI 总线 读 数据 位域 编号
    input wire [1:0]     io_axi_master_read_data_bits_resp_i  // 输入 AXI 总线 读 数据 位域 响应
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
  wire           _extArbiter_io_out_a_valid;
  wire [2:0]     _extArbiter_io_out_a_bits_opcode;
  wire [2:0]     _extArbiter_io_out_a_bits_param;
  wire [3:0]     _extArbiter_io_out_a_bits_size;
  wire [5:0]     _extArbiter_io_out_a_bits_source;
  wire [31:0]    _extArbiter_io_out_a_bits_address;
  wire [15:0]    _extArbiter_io_out_a_bits_mask;
  wire [127:0]   _extArbiter_io_out_a_bits_data;
  wire [3:0]     _extArbiter_io_out_a_bits_user_instr_type;
  wire           _extArbiter_io_out_d_ready;
  wire           _tlul2Axi_io_tl_a_ready;
  wire           _tlul2Axi_io_tl_d_valid;
  wire [2:0]     _tlul2Axi_io_tl_d_bits_opcode;
  wire [2:0]     _tlul2Axi_io_tl_d_bits_param;
  wire [3:0]     _tlul2Axi_io_tl_d_bits_size;
  wire [5:0]     _tlul2Axi_io_tl_d_bits_source;
  wire           _tlul2Axi_io_tl_d_bits_sink;
  wire [127:0]   _tlul2Axi_io_tl_d_bits_data;
  wire           _tlul2Axi_io_tl_d_bits_error;
  wire           _tlul2Axi_io_axi_write_addr_valid;
  wire           _tlul2Axi_io_axi_write_data_valid;
  wire           _tlul2Axi_io_axi_write_resp_ready;
  wire           _tlul2Axi_io_axi_read_addr_valid;
  wire           _tlul2Axi_io_axi_read_data_ready;
  wire           _dmRouter_io_tl_d_2_a_valid;
  wire [2:0]     _dmRouter_io_tl_d_2_a_bits_opcode;
  wire [2:0]     _dmRouter_io_tl_d_2_a_bits_param;
  wire [3:0]     _dmRouter_io_tl_d_2_a_bits_size;
  wire [5:0]     _dmRouter_io_tl_d_2_a_bits_source;
  wire [31:0]    _dmRouter_io_tl_d_2_a_bits_address;
  wire [15:0]    _dmRouter_io_tl_d_2_a_bits_mask;
  wire [127:0]   _dmRouter_io_tl_d_2_a_bits_data;
  wire           _dmRouter_io_tl_d_2_d_ready;
  wire           _tlulRouter_io_tl_d_2_a_valid;
  wire [2:0]     _tlulRouter_io_tl_d_2_a_bits_opcode;
  wire [3:0]     _tlulRouter_io_tl_d_2_a_bits_size;
  wire [5:0]     _tlulRouter_io_tl_d_2_a_bits_source;
  wire [31:0]    _tlulRouter_io_tl_d_2_a_bits_address;
  wire [15:0]    _tlulRouter_io_tl_d_2_a_bits_mask;
  wire [127:0]   _tlulRouter_io_tl_d_2_a_bits_data;
  wire           _tlulRouter_io_tl_d_2_d_ready;
  wire           _fetchRouter_io_tl_d_1_a_valid;
  wire [5:0]     _fetchRouter_io_tl_d_1_a_bits_source;
  wire [31:0]    _fetchRouter_io_tl_d_1_a_bits_address;
  wire           _fetchRouter_io_tl_d_1_d_ready;

  // external → fabric，从高位到低位
  assign external_to_fabric_o = {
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
  };

  // fabric → external，从高位到低位
  assign {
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
  } = fabric_to_external_i;


  // extArbiter  |  三个主机依次为 LSU、调试和取指
  ExtArbiter extArbiter (
    .io_hosts_0_a_ready_o            (_extArbiter_io_hosts_0_a_ready),
    .io_hosts_0_a_valid_i            (_tlulRouter_io_tl_d_2_a_valid),
    .io_hosts_0_a_bits_opcode_i      (_tlulRouter_io_tl_d_2_a_bits_opcode),
    .io_hosts_0_a_bits_size_i        (_tlulRouter_io_tl_d_2_a_bits_size),
    .io_hosts_0_a_bits_source_i      (_tlulRouter_io_tl_d_2_a_bits_source),
    .io_hosts_0_a_bits_address_i     (_tlulRouter_io_tl_d_2_a_bits_address),
    .io_hosts_0_a_bits_mask_i        (_tlulRouter_io_tl_d_2_a_bits_mask),
    .io_hosts_0_a_bits_data_i        (_tlulRouter_io_tl_d_2_a_bits_data),
    .io_hosts_0_d_ready_i            (_tlulRouter_io_tl_d_2_d_ready),
    .io_hosts_0_d_valid_o            (_extArbiter_io_hosts_0_d_valid),
    .io_hosts_0_d_bits_opcode_o      (_extArbiter_io_hosts_0_d_bits_opcode),
    .io_hosts_0_d_bits_param_o       (_extArbiter_io_hosts_0_d_bits_param),
    .io_hosts_0_d_bits_size_o        (_extArbiter_io_hosts_0_d_bits_size),
    .io_hosts_0_d_bits_source_o      (_extArbiter_io_hosts_0_d_bits_source),
    .io_hosts_0_d_bits_sink_o        (_extArbiter_io_hosts_0_d_bits_sink),
    .io_hosts_0_d_bits_data_o        (_extArbiter_io_hosts_0_d_bits_data),
    .io_hosts_0_d_bits_error_o       (_extArbiter_io_hosts_0_d_bits_error),
    .io_hosts_1_a_ready_o            (_extArbiter_io_hosts_1_a_ready),
    .io_hosts_1_a_valid_i            (_dmRouter_io_tl_d_2_a_valid),
    .io_hosts_1_a_bits_opcode_i      (_dmRouter_io_tl_d_2_a_bits_opcode),
    .io_hosts_1_a_bits_param_i       (_dmRouter_io_tl_d_2_a_bits_param),
    .io_hosts_1_a_bits_size_i        (_dmRouter_io_tl_d_2_a_bits_size),
    .io_hosts_1_a_bits_source_i      (_dmRouter_io_tl_d_2_a_bits_source),
    .io_hosts_1_a_bits_address_i     (_dmRouter_io_tl_d_2_a_bits_address),
    .io_hosts_1_a_bits_mask_i        (_dmRouter_io_tl_d_2_a_bits_mask),
    .io_hosts_1_a_bits_data_i        (_dmRouter_io_tl_d_2_a_bits_data),
    .io_hosts_1_d_ready_i            (_dmRouter_io_tl_d_2_d_ready),
    .io_hosts_1_d_valid_o            (_extArbiter_io_hosts_1_d_valid),
    .io_hosts_1_d_bits_opcode_o      (_extArbiter_io_hosts_1_d_bits_opcode),
    .io_hosts_1_d_bits_param_o       (_extArbiter_io_hosts_1_d_bits_param),
    .io_hosts_1_d_bits_size_o        (_extArbiter_io_hosts_1_d_bits_size),
    .io_hosts_1_d_bits_source_o      (_extArbiter_io_hosts_1_d_bits_source),
    .io_hosts_1_d_bits_sink_o        (_extArbiter_io_hosts_1_d_bits_sink),
    .io_hosts_1_d_bits_data_o        (_extArbiter_io_hosts_1_d_bits_data),
    .io_hosts_1_d_bits_error_o       (_extArbiter_io_hosts_1_d_bits_error),
    .io_hosts_2_a_ready_o            (_extArbiter_io_hosts_2_a_ready),
    .io_hosts_2_a_valid_i            (_fetchRouter_io_tl_d_1_a_valid),
    .io_hosts_2_a_bits_source_i      (_fetchRouter_io_tl_d_1_a_bits_source),
    .io_hosts_2_a_bits_address_i     (_fetchRouter_io_tl_d_1_a_bits_address),
    .io_hosts_2_d_ready_i            (_fetchRouter_io_tl_d_1_d_ready),
    .io_hosts_2_d_valid_o            (_extArbiter_io_hosts_2_d_valid),
    .io_hosts_2_d_bits_opcode_o      (_extArbiter_io_hosts_2_d_bits_opcode),
    .io_hosts_2_d_bits_param_o       (_extArbiter_io_hosts_2_d_bits_param),
    .io_hosts_2_d_bits_size_o        (_extArbiter_io_hosts_2_d_bits_size),
    .io_hosts_2_d_bits_source_o      (_extArbiter_io_hosts_2_d_bits_source),
    .io_hosts_2_d_bits_sink_o        (_extArbiter_io_hosts_2_d_bits_sink),
    .io_hosts_2_d_bits_data_o        (_extArbiter_io_hosts_2_d_bits_data),
    .io_hosts_2_d_bits_error_o       (_extArbiter_io_hosts_2_d_bits_error),
    .io_out_a_ready_i                (_tlul2Axi_io_tl_a_ready),
    .io_out_a_valid_o                (_extArbiter_io_out_a_valid),
    .io_out_a_bits_opcode_o          (_extArbiter_io_out_a_bits_opcode),
    .io_out_a_bits_param_o           (_extArbiter_io_out_a_bits_param),
    .io_out_a_bits_size_o            (_extArbiter_io_out_a_bits_size),
    .io_out_a_bits_source_o          (_extArbiter_io_out_a_bits_source),
    .io_out_a_bits_address_o         (_extArbiter_io_out_a_bits_address),
    .io_out_a_bits_mask_o            (_extArbiter_io_out_a_bits_mask),
    .io_out_a_bits_data_o            (_extArbiter_io_out_a_bits_data),
    .io_out_a_bits_user_instr_type_o (_extArbiter_io_out_a_bits_user_instr_type),
    .io_out_d_ready_o                (_extArbiter_io_out_d_ready),
    .io_out_d_valid_i                (_tlul2Axi_io_tl_d_valid),
    .io_out_d_bits_opcode_i          (_tlul2Axi_io_tl_d_bits_opcode),
    .io_out_d_bits_param_i           (_tlul2Axi_io_tl_d_bits_param),
    .io_out_d_bits_size_i            (_tlul2Axi_io_tl_d_bits_size),
    .io_out_d_bits_source_i          (_tlul2Axi_io_tl_d_bits_source),
    .io_out_d_bits_sink_i            (_tlul2Axi_io_tl_d_bits_sink),
    .io_out_d_bits_data_i            (_tlul2Axi_io_tl_d_bits_data),
    .io_out_d_bits_error_i           (_tlul2Axi_io_tl_d_bits_error)
  );


  // tlul2Axi  |  片内请求转为对外 AXI 事务
  TLUL2Axi tlul2Axi (
    .clock_i                        (bus_clk_i),
    .reset_i                        (global_reset_i),
    .io_tl_a_ready_o                (_tlul2Axi_io_tl_a_ready),
    .io_tl_a_valid_i                (_extArbiter_io_out_a_valid),
    .io_tl_a_bits_opcode_i          (_extArbiter_io_out_a_bits_opcode),
    .io_tl_a_bits_param_i           (_extArbiter_io_out_a_bits_param),
    .io_tl_a_bits_size_i            (_extArbiter_io_out_a_bits_size),
    .io_tl_a_bits_source_i          (_extArbiter_io_out_a_bits_source),
    .io_tl_a_bits_address_i         (_extArbiter_io_out_a_bits_address),
    .io_tl_a_bits_mask_i            (_extArbiter_io_out_a_bits_mask),
    .io_tl_a_bits_data_i            (_extArbiter_io_out_a_bits_data),
    .io_tl_a_bits_user_instr_type_i (_extArbiter_io_out_a_bits_user_instr_type),
    .io_tl_d_ready_i                (_extArbiter_io_out_d_ready),
    .io_tl_d_valid_o                (_tlul2Axi_io_tl_d_valid),
    .io_tl_d_bits_opcode_o          (_tlul2Axi_io_tl_d_bits_opcode),
    .io_tl_d_bits_param_o           (_tlul2Axi_io_tl_d_bits_param),
    .io_tl_d_bits_size_o            (_tlul2Axi_io_tl_d_bits_size),
    .io_tl_d_bits_source_o          (_tlul2Axi_io_tl_d_bits_source),
    .io_tl_d_bits_sink_o            (_tlul2Axi_io_tl_d_bits_sink),
    .io_tl_d_bits_data_o            (_tlul2Axi_io_tl_d_bits_data),
    .io_tl_d_bits_error_o           (_tlul2Axi_io_tl_d_bits_error),
    .io_axi_write_addr_ready_i      (io_axi_master_write_addr_ready_i & axi_open_i),
    .io_axi_write_addr_valid_o      (_tlul2Axi_io_axi_write_addr_valid),
    .io_axi_write_addr_bits_addr_o  (io_axi_master_write_addr_bits_addr_o),
    .io_axi_write_addr_bits_prot_o  (io_axi_master_write_addr_bits_prot_o),
    .io_axi_write_addr_bits_id_o    (io_axi_master_write_addr_bits_id_o),
    .io_axi_write_addr_bits_len_o   (io_axi_master_write_addr_bits_len_o),
    .io_axi_write_addr_bits_size_o  (io_axi_master_write_addr_bits_size_o),
    .io_axi_write_addr_bits_burst_o (io_axi_master_write_addr_bits_burst_o),
    .io_axi_write_data_ready_i      (io_axi_master_write_data_ready_i & axi_open_i),
    .io_axi_write_data_valid_o      (_tlul2Axi_io_axi_write_data_valid),
    .io_axi_write_data_bits_data_o  (io_axi_master_write_data_bits_data_o),
    .io_axi_write_data_bits_last_o  (io_axi_master_write_data_bits_last_o),
    .io_axi_write_data_bits_strb_o  (io_axi_master_write_data_bits_strb_o),
    .io_axi_write_resp_ready_o      (_tlul2Axi_io_axi_write_resp_ready),
    .io_axi_write_resp_valid_i      (io_axi_master_write_resp_valid_i & axi_open_i),
    .io_axi_write_resp_bits_id_i    (io_axi_master_write_resp_bits_id_i),
    .io_axi_write_resp_bits_resp_i  (io_axi_master_write_resp_bits_resp_i),
    .io_axi_read_addr_ready_i       (io_axi_master_read_addr_ready_i & axi_open_i),
    .io_axi_read_addr_valid_o       (_tlul2Axi_io_axi_read_addr_valid),
    .io_axi_read_addr_bits_addr_o   (io_axi_master_read_addr_bits_addr_o),
    .io_axi_read_addr_bits_prot_o   (io_axi_master_read_addr_bits_prot_o),
    .io_axi_read_addr_bits_id_o     (io_axi_master_read_addr_bits_id_o),
    .io_axi_read_addr_bits_size_o   (io_axi_master_read_addr_bits_size_o),
    .io_axi_read_data_ready_o       (_tlul2Axi_io_axi_read_data_ready),
    .io_axi_read_data_valid_i       (io_axi_master_read_data_valid_i & axi_open_i),
    .io_axi_read_data_bits_data_i   (io_axi_master_read_data_bits_data_i),
    .io_axi_read_data_bits_id_i     (io_axi_master_read_data_bits_id_i),
    .io_axi_read_data_bits_resp_i   (io_axi_master_read_data_bits_resp_i)
  );
  assign io_axi_master_write_addr_valid_o = _tlul2Axi_io_axi_write_addr_valid & axi_open_i;
  assign io_axi_master_write_addr_bits_lock_o = 1'h0;
  assign io_axi_master_write_addr_bits_cache_o = 4'h0;
  assign io_axi_master_write_addr_bits_qos_o = 4'h0;
  assign io_axi_master_write_addr_bits_region_o = 4'h0;
  assign io_axi_master_write_data_valid_o = _tlul2Axi_io_axi_write_data_valid & axi_open_i;
  assign io_axi_master_write_resp_ready_o = _tlul2Axi_io_axi_write_resp_ready & axi_open_i;
  assign io_axi_master_read_addr_valid_o = _tlul2Axi_io_axi_read_addr_valid & axi_open_i;
  assign io_axi_master_read_addr_bits_len_o = 8'h0;
  assign io_axi_master_read_addr_bits_burst_o = 2'h1;
  assign io_axi_master_read_addr_bits_lock_o = 1'h0;
  assign io_axi_master_read_addr_bits_cache_o = 4'h0;
  assign io_axi_master_read_addr_bits_qos_o = 4'h0;
  assign io_axi_master_read_addr_bits_region_o = 4'h0;
  assign io_axi_master_read_data_ready_o = _tlul2Axi_io_axi_read_data_ready & axi_open_i;
endmodule
`default_nettype wire
