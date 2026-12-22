// 原始实现  hdl/chisel/src/coralnpu/CoreAxi.scala
// 直接子实例  AxiRead2TLUL ×1   AxiWrite2TLUL ×1   TlulRouter_9 ×2
// Derived from Google CoralNPU · Apache-2.0 · modified for hierarchical Verilog
// 04   入站 AXI · 读写独立译码，出口依次为 ITCM、DTCM、CSR
`default_nettype none
module M4Host(
    input wire [287:0]   control_to_host_i,  // 输入 控制 to host
    output wire [763:0]   host_to_memory_o,  // 输出 host to
    output wire [381:0]   host_to_control_o,  // 输出 host to 控制
    input wire [591:0]   memory_to_host_i,  // 输入 to host
    input wire           bus_clk_i,  // 输入 bus 时钟
    input wire           axi_open_i,  // 输入 AXI 总线 open
    input wire           global_reset_i,  // 输入 复位
    output wire           io_axi_slave_write_addr_ready_o,  // 输出 AXI 总线 slave 写 地址 就绪
    input wire           io_axi_slave_write_addr_valid_i,  // 输入 AXI 总线 slave 写 地址 有效
    input wire [31:0]    io_axi_slave_write_addr_bits_addr_i,  // 输入 AXI 总线 slave 写 地址 位域 地址
    input wire [2:0]     io_axi_slave_write_addr_bits_prot_i,  // 输入 AXI 总线 slave 写 地址 位域 保护属性
    input wire [5:0]     io_axi_slave_write_addr_bits_id_i,  // 输入 AXI 总线 slave 写 地址 位域 编号
    input wire [7:0]     io_axi_slave_write_addr_bits_len_i,  // 输入 AXI 总线 slave 写 地址 位域 长度
    input wire [2:0]     io_axi_slave_write_addr_bits_size_i,  // 输入 AXI 总线 slave 写 地址 位域 长度
    input wire [1:0]     io_axi_slave_write_addr_bits_burst_i,  // 输入 AXI 总线 slave 写 地址 位域 突发类型
    input wire           io_axi_slave_write_addr_bits_lock_i,  // 输入 AXI 总线 slave 写 地址 位域 锁定
    input wire [3:0]     io_axi_slave_write_addr_bits_cache_i,  // 输入 AXI 总线 slave 写 地址 位域 缓存属性
    input wire [3:0]     io_axi_slave_write_addr_bits_qos_i,  // 输入 AXI 总线 slave 写 地址 位域 服务质量
    input wire [3:0]     io_axi_slave_write_addr_bits_region_i,  // 输入 AXI 总线 slave 写 地址 位域 区域
    output wire           io_axi_slave_write_data_ready_o,  // 输出 AXI 总线 slave 写 数据 就绪
    input wire           io_axi_slave_write_data_valid_i,  // 输入 AXI 总线 slave 写 数据 有效
    input wire [127:0]   io_axi_slave_write_data_bits_data_i,  // 输入 AXI 总线 slave 写 数据 位域 数据
    input wire [15:0]    io_axi_slave_write_data_bits_strb_i,  // 输入 AXI 总线 slave 写 数据 位域 字节选通
    input wire           io_axi_slave_write_resp_ready_i,  // 输入 AXI 总线 slave 写 响应 就绪
    output wire           io_axi_slave_write_resp_valid_o,  // 输出 AXI 总线 slave 写 响应 有效
    output wire [5:0]     io_axi_slave_write_resp_bits_id_o,  // 输出 AXI 总线 slave 写 响应 位域 编号
    output wire [1:0]     io_axi_slave_write_resp_bits_resp_o,  // 输出 AXI 总线 slave 写 响应 位域 响应
    output wire           io_axi_slave_read_addr_ready_o,  // 输出 AXI 总线 slave 读 地址 就绪
    input wire           io_axi_slave_read_addr_valid_i,  // 输入 AXI 总线 slave 读 地址 有效
    input wire [31:0]    io_axi_slave_read_addr_bits_addr_i,  // 输入 AXI 总线 slave 读 地址 位域 地址
    input wire [2:0]     io_axi_slave_read_addr_bits_prot_i,  // 输入 AXI 总线 slave 读 地址 位域 保护属性
    input wire [5:0]     io_axi_slave_read_addr_bits_id_i,  // 输入 AXI 总线 slave 读 地址 位域 编号
    input wire [7:0]     io_axi_slave_read_addr_bits_len_i,  // 输入 AXI 总线 slave 读 地址 位域 长度
    input wire [2:0]     io_axi_slave_read_addr_bits_size_i,  // 输入 AXI 总线 slave 读 地址 位域 长度
    input wire [1:0]     io_axi_slave_read_addr_bits_burst_i,  // 输入 AXI 总线 slave 读 地址 位域 突发类型
    input wire           io_axi_slave_read_addr_bits_lock_i,  // 输入 AXI 总线 slave 读 地址 位域 锁定
    input wire [3:0]     io_axi_slave_read_addr_bits_cache_i,  // 输入 AXI 总线 slave 读 地址 位域 缓存属性
    input wire [3:0]     io_axi_slave_read_addr_bits_qos_i,  // 输入 AXI 总线 slave 读 地址 位域 服务质量
    input wire [3:0]     io_axi_slave_read_addr_bits_region_i,  // 输入 AXI 总线 slave 读 地址 位域 区域
    input wire           io_axi_slave_read_data_ready_i,  // 输入 AXI 总线 slave 读 数据 就绪
    output wire           io_axi_slave_read_data_valid_o,  // 输出 AXI 总线 slave 读 数据 有效
    output wire [127:0]   io_axi_slave_read_data_bits_data_o,  // 输出 AXI 总线 slave 读 数据 位域 数据
    output wire [5:0]     io_axi_slave_read_data_bits_id_o,  // 输出 AXI 总线 slave 读 数据 位域 编号
    output wire [1:0]     io_axi_slave_read_data_bits_resp_o,  // 输出 AXI 总线 slave 读 数据 位域 响应
    output wire           io_axi_slave_read_data_bits_last_o  // 输出 AXI 总线 slave 读 数据 位域 末拍
);
  wire           _csrArbiter_io_tl_h_0_a_ready;
  wire           _csrArbiter_io_tl_h_0_d_valid;
  wire [2:0]     _csrArbiter_io_tl_h_0_d_bits_opcode;
  wire [3:0]     _csrArbiter_io_tl_h_0_d_bits_size;
  wire [5:0]     _csrArbiter_io_tl_h_0_d_bits_source;
  wire [127:0]   _csrArbiter_io_tl_h_0_d_bits_data;
  wire           _csrArbiter_io_tl_h_0_d_bits_error;
  wire           _csrArbiter_io_tl_h_1_a_ready;
  wire           _csrArbiter_io_tl_h_1_d_valid;
  wire [2:0]     _csrArbiter_io_tl_h_1_d_bits_opcode;
  wire [3:0]     _csrArbiter_io_tl_h_1_d_bits_size;
  wire [5:0]     _csrArbiter_io_tl_h_1_d_bits_source;
  wire [127:0]   _csrArbiter_io_tl_h_1_d_bits_data;
  wire           _csrArbiter_io_tl_h_1_d_bits_error;
  wire           _axiWriteConv_io_axiWrite_addr_ready;
  wire           _axiWriteConv_io_axiWrite_data_ready;
  wire           _axiWriteConv_io_axiWrite_resp_valid;
  wire           _axiWriteConv_io_tl_a_valid;
  wire [2:0]     _axiWriteConv_io_tl_a_bits_opcode;
  wire [3:0]     _axiWriteConv_io_tl_a_bits_size;
  wire [5:0]     _axiWriteConv_io_tl_a_bits_source;
  wire [31:0]    _axiWriteConv_io_tl_a_bits_address;
  wire [15:0]    _axiWriteConv_io_tl_a_bits_mask;
  wire [127:0]   _axiWriteConv_io_tl_a_bits_data;
  wire           _axiWriteConv_io_tl_d_ready;
  wire           _axiReadConv_io_axiRead_addr_ready;
  wire           _axiReadConv_io_axiRead_data_valid;
  wire           _axiReadConv_io_tl_a_valid;
  wire [3:0]     _axiReadConv_io_tl_a_bits_size;
  wire [5:0]     _axiReadConv_io_tl_a_bits_source;
  wire [31:0]    _axiReadConv_io_tl_a_bits_address;
  wire           _axiReadConv_io_tl_d_ready;
  wire           _writeRouter_io_tl_h_a_ready;
  wire           _writeRouter_io_tl_h_d_valid;
  wire [5:0]     _writeRouter_io_tl_h_d_bits_source;
  wire           _writeRouter_io_tl_h_d_bits_error;
  wire           _writeRouter_io_tl_d_0_a_valid;
  wire [2:0]     _writeRouter_io_tl_d_0_a_bits_opcode;
  wire [3:0]     _writeRouter_io_tl_d_0_a_bits_size;
  wire [5:0]     _writeRouter_io_tl_d_0_a_bits_source;
  wire [31:0]    _writeRouter_io_tl_d_0_a_bits_address;
  wire [15:0]    _writeRouter_io_tl_d_0_a_bits_mask;
  wire [127:0]   _writeRouter_io_tl_d_0_a_bits_data;
  wire           _writeRouter_io_tl_d_0_d_ready;
  wire           _writeRouter_io_tl_d_1_a_valid;
  wire [2:0]     _writeRouter_io_tl_d_1_a_bits_opcode;
  wire [3:0]     _writeRouter_io_tl_d_1_a_bits_size;
  wire [5:0]     _writeRouter_io_tl_d_1_a_bits_source;
  wire [31:0]    _writeRouter_io_tl_d_1_a_bits_address;
  wire [15:0]    _writeRouter_io_tl_d_1_a_bits_mask;
  wire [127:0]   _writeRouter_io_tl_d_1_a_bits_data;
  wire           _writeRouter_io_tl_d_1_d_ready;
  wire           _writeRouter_io_tl_d_2_a_valid;
  wire [2:0]     _writeRouter_io_tl_d_2_a_bits_opcode;
  wire [3:0]     _writeRouter_io_tl_d_2_a_bits_size;
  wire [5:0]     _writeRouter_io_tl_d_2_a_bits_source;
  wire [31:0]    _writeRouter_io_tl_d_2_a_bits_address;
  wire [15:0]    _writeRouter_io_tl_d_2_a_bits_mask;
  wire [127:0]   _writeRouter_io_tl_d_2_a_bits_data;
  wire           _writeRouter_io_tl_d_2_d_ready;
  wire           _readRouter_io_tl_h_a_ready;
  wire           _readRouter_io_tl_h_d_valid;
  wire [5:0]     _readRouter_io_tl_h_d_bits_source;
  wire [127:0]   _readRouter_io_tl_h_d_bits_data;
  wire           _readRouter_io_tl_h_d_bits_error;
  wire           _readRouter_io_tl_d_0_a_valid;
  wire [2:0]     _readRouter_io_tl_d_0_a_bits_opcode;
  wire [3:0]     _readRouter_io_tl_d_0_a_bits_size;
  wire [5:0]     _readRouter_io_tl_d_0_a_bits_source;
  wire [31:0]    _readRouter_io_tl_d_0_a_bits_address;
  wire [15:0]    _readRouter_io_tl_d_0_a_bits_mask;
  wire [127:0]   _readRouter_io_tl_d_0_a_bits_data;
  wire           _readRouter_io_tl_d_0_d_ready;
  wire           _readRouter_io_tl_d_1_a_valid;
  wire [2:0]     _readRouter_io_tl_d_1_a_bits_opcode;
  wire [3:0]     _readRouter_io_tl_d_1_a_bits_size;
  wire [5:0]     _readRouter_io_tl_d_1_a_bits_source;
  wire [31:0]    _readRouter_io_tl_d_1_a_bits_address;
  wire [15:0]    _readRouter_io_tl_d_1_a_bits_mask;
  wire [127:0]   _readRouter_io_tl_d_1_a_bits_data;
  wire           _readRouter_io_tl_d_1_d_ready;
  wire           _readRouter_io_tl_d_2_a_valid;
  wire [2:0]     _readRouter_io_tl_d_2_a_bits_opcode;
  wire [3:0]     _readRouter_io_tl_d_2_a_bits_size;
  wire [5:0]     _readRouter_io_tl_d_2_a_bits_source;
  wire [31:0]    _readRouter_io_tl_d_2_a_bits_address;
  wire [15:0]    _readRouter_io_tl_d_2_a_bits_mask;
  wire [127:0]   _readRouter_io_tl_d_2_a_bits_data;
  wire           _readRouter_io_tl_d_2_d_ready;
  wire           _bankedItcm_io_tl_h_0_a_ready;
  wire           _bankedItcm_io_tl_h_0_d_valid;
  wire [2:0]     _bankedItcm_io_tl_h_0_d_bits_opcode;
  wire [2:0]     _bankedItcm_io_tl_h_0_d_bits_param;
  wire [3:0]     _bankedItcm_io_tl_h_0_d_bits_size;
  wire [5:0]     _bankedItcm_io_tl_h_0_d_bits_source;
  wire           _bankedItcm_io_tl_h_0_d_bits_sink;
  wire [127:0]   _bankedItcm_io_tl_h_0_d_bits_data;
  wire           _bankedItcm_io_tl_h_0_d_bits_error;
  wire           _bankedItcm_io_tl_h_1_a_ready;
  wire           _bankedItcm_io_tl_h_1_d_valid;
  wire [2:0]     _bankedItcm_io_tl_h_1_d_bits_opcode;
  wire [2:0]     _bankedItcm_io_tl_h_1_d_bits_param;
  wire [3:0]     _bankedItcm_io_tl_h_1_d_bits_size;
  wire [5:0]     _bankedItcm_io_tl_h_1_d_bits_source;
  wire           _bankedItcm_io_tl_h_1_d_bits_sink;
  wire [127:0]   _bankedItcm_io_tl_h_1_d_bits_data;
  wire           _bankedItcm_io_tl_h_1_d_bits_error;
  wire           _bankedDtcm_io_tl_h_0_a_ready;
  wire           _bankedDtcm_io_tl_h_0_d_valid;
  wire [2:0]     _bankedDtcm_io_tl_h_0_d_bits_opcode;
  wire [2:0]     _bankedDtcm_io_tl_h_0_d_bits_param;
  wire [3:0]     _bankedDtcm_io_tl_h_0_d_bits_size;
  wire [5:0]     _bankedDtcm_io_tl_h_0_d_bits_source;
  wire           _bankedDtcm_io_tl_h_0_d_bits_sink;
  wire [127:0]   _bankedDtcm_io_tl_h_0_d_bits_data;
  wire           _bankedDtcm_io_tl_h_0_d_bits_error;
  wire           _bankedDtcm_io_tl_h_1_a_ready;
  wire           _bankedDtcm_io_tl_h_1_d_valid;
  wire [2:0]     _bankedDtcm_io_tl_h_1_d_bits_opcode;
  wire [2:0]     _bankedDtcm_io_tl_h_1_d_bits_param;
  wire [3:0]     _bankedDtcm_io_tl_h_1_d_bits_size;
  wire [5:0]     _bankedDtcm_io_tl_h_1_d_bits_source;
  wire           _bankedDtcm_io_tl_h_1_d_bits_sink;
  wire [127:0]   _bankedDtcm_io_tl_h_1_d_bits_data;
  wire           _bankedDtcm_io_tl_h_1_d_bits_error;

  // control → host，从高位到低位
  assign {
      _csrArbiter_io_tl_h_0_a_ready,
      _csrArbiter_io_tl_h_0_d_valid,
      _csrArbiter_io_tl_h_0_d_bits_opcode,
      _csrArbiter_io_tl_h_0_d_bits_size,
      _csrArbiter_io_tl_h_0_d_bits_source,
      _csrArbiter_io_tl_h_0_d_bits_data,
      _csrArbiter_io_tl_h_0_d_bits_error,
      _csrArbiter_io_tl_h_1_a_ready,
      _csrArbiter_io_tl_h_1_d_valid,
      _csrArbiter_io_tl_h_1_d_bits_opcode,
      _csrArbiter_io_tl_h_1_d_bits_size,
      _csrArbiter_io_tl_h_1_d_bits_source,
      _csrArbiter_io_tl_h_1_d_bits_data,
      _csrArbiter_io_tl_h_1_d_bits_error
  } = control_to_host_i;

  // host → memory，从高位到低位
  assign host_to_memory_o = {
      _writeRouter_io_tl_d_0_a_valid,
      _writeRouter_io_tl_d_0_a_bits_opcode,
      _writeRouter_io_tl_d_0_a_bits_size,
      _writeRouter_io_tl_d_0_a_bits_source,
      _writeRouter_io_tl_d_0_a_bits_address,
      _writeRouter_io_tl_d_0_a_bits_mask,
      _writeRouter_io_tl_d_0_a_bits_data,
      _writeRouter_io_tl_d_0_d_ready,
      _writeRouter_io_tl_d_1_a_valid,
      _writeRouter_io_tl_d_1_a_bits_opcode,
      _writeRouter_io_tl_d_1_a_bits_size,
      _writeRouter_io_tl_d_1_a_bits_source,
      _writeRouter_io_tl_d_1_a_bits_address,
      _writeRouter_io_tl_d_1_a_bits_mask,
      _writeRouter_io_tl_d_1_a_bits_data,
      _writeRouter_io_tl_d_1_d_ready,
      _readRouter_io_tl_d_0_a_valid,
      _readRouter_io_tl_d_0_a_bits_opcode,
      _readRouter_io_tl_d_0_a_bits_size,
      _readRouter_io_tl_d_0_a_bits_source,
      _readRouter_io_tl_d_0_a_bits_address,
      _readRouter_io_tl_d_0_a_bits_mask,
      _readRouter_io_tl_d_0_a_bits_data,
      _readRouter_io_tl_d_0_d_ready,
      _readRouter_io_tl_d_1_a_valid,
      _readRouter_io_tl_d_1_a_bits_opcode,
      _readRouter_io_tl_d_1_a_bits_size,
      _readRouter_io_tl_d_1_a_bits_source,
      _readRouter_io_tl_d_1_a_bits_address,
      _readRouter_io_tl_d_1_a_bits_mask,
      _readRouter_io_tl_d_1_a_bits_data,
      _readRouter_io_tl_d_1_d_ready
  };

  // host → control，从高位到低位
  assign host_to_control_o = {
      _writeRouter_io_tl_d_2_a_valid,
      _writeRouter_io_tl_d_2_a_bits_opcode,
      _writeRouter_io_tl_d_2_a_bits_size,
      _writeRouter_io_tl_d_2_a_bits_source,
      _writeRouter_io_tl_d_2_a_bits_address,
      _writeRouter_io_tl_d_2_a_bits_mask,
      _writeRouter_io_tl_d_2_a_bits_data,
      _writeRouter_io_tl_d_2_d_ready,
      _readRouter_io_tl_d_2_a_valid,
      _readRouter_io_tl_d_2_a_bits_opcode,
      _readRouter_io_tl_d_2_a_bits_size,
      _readRouter_io_tl_d_2_a_bits_source,
      _readRouter_io_tl_d_2_a_bits_address,
      _readRouter_io_tl_d_2_a_bits_mask,
      _readRouter_io_tl_d_2_a_bits_data,
      _readRouter_io_tl_d_2_d_ready
  };

  // memory → host，从高位到低位
  assign {
      _bankedItcm_io_tl_h_0_a_ready,
      _bankedItcm_io_tl_h_0_d_valid,
      _bankedItcm_io_tl_h_0_d_bits_opcode,
      _bankedItcm_io_tl_h_0_d_bits_param,
      _bankedItcm_io_tl_h_0_d_bits_size,
      _bankedItcm_io_tl_h_0_d_bits_source,
      _bankedItcm_io_tl_h_0_d_bits_sink,
      _bankedItcm_io_tl_h_0_d_bits_data,
      _bankedItcm_io_tl_h_0_d_bits_error,
      _bankedItcm_io_tl_h_1_a_ready,
      _bankedItcm_io_tl_h_1_d_valid,
      _bankedItcm_io_tl_h_1_d_bits_opcode,
      _bankedItcm_io_tl_h_1_d_bits_param,
      _bankedItcm_io_tl_h_1_d_bits_size,
      _bankedItcm_io_tl_h_1_d_bits_source,
      _bankedItcm_io_tl_h_1_d_bits_sink,
      _bankedItcm_io_tl_h_1_d_bits_data,
      _bankedItcm_io_tl_h_1_d_bits_error,
      _bankedDtcm_io_tl_h_0_a_ready,
      _bankedDtcm_io_tl_h_0_d_valid,
      _bankedDtcm_io_tl_h_0_d_bits_opcode,
      _bankedDtcm_io_tl_h_0_d_bits_param,
      _bankedDtcm_io_tl_h_0_d_bits_size,
      _bankedDtcm_io_tl_h_0_d_bits_source,
      _bankedDtcm_io_tl_h_0_d_bits_sink,
      _bankedDtcm_io_tl_h_0_d_bits_data,
      _bankedDtcm_io_tl_h_0_d_bits_error,
      _bankedDtcm_io_tl_h_1_a_ready,
      _bankedDtcm_io_tl_h_1_d_valid,
      _bankedDtcm_io_tl_h_1_d_bits_opcode,
      _bankedDtcm_io_tl_h_1_d_bits_param,
      _bankedDtcm_io_tl_h_1_d_bits_size,
      _bankedDtcm_io_tl_h_1_d_bits_source,
      _bankedDtcm_io_tl_h_1_d_bits_sink,
      _bankedDtcm_io_tl_h_1_d_bits_data,
      _bankedDtcm_io_tl_h_1_d_bits_error
  } = memory_to_host_i;


  // axiReadConv  |  主机读地址通道转为片内读请求
  AxiRead2TLUL axiReadConv (
    .clock_i                       (bus_clk_i),
    .reset_i                       (global_reset_i),
    .io_axiRead_addr_ready_o       (_axiReadConv_io_axiRead_addr_ready),
    .io_axiRead_addr_valid_i       (io_axi_slave_read_addr_valid_i & axi_open_i),
    .io_axiRead_addr_bits_addr_i   (io_axi_slave_read_addr_bits_addr_i),
    .io_axiRead_addr_bits_prot_i   (io_axi_slave_read_addr_bits_prot_i),
    .io_axiRead_addr_bits_id_i     (io_axi_slave_read_addr_bits_id_i),
    .io_axiRead_addr_bits_len_i    (io_axi_slave_read_addr_bits_len_i),
    .io_axiRead_addr_bits_size_i   (io_axi_slave_read_addr_bits_size_i),
    .io_axiRead_addr_bits_burst_i  (io_axi_slave_read_addr_bits_burst_i),
    .io_axiRead_addr_bits_lock_i   (io_axi_slave_read_addr_bits_lock_i),
    .io_axiRead_addr_bits_cache_i  (io_axi_slave_read_addr_bits_cache_i),
    .io_axiRead_addr_bits_qos_i    (io_axi_slave_read_addr_bits_qos_i),
    .io_axiRead_addr_bits_region_i (io_axi_slave_read_addr_bits_region_i),
    .io_axiRead_data_ready_i       (io_axi_slave_read_data_ready_i & axi_open_i),
    .io_axiRead_data_valid_o       (_axiReadConv_io_axiRead_data_valid),
    .io_axiRead_data_bits_data_o   (io_axi_slave_read_data_bits_data_o),
    .io_axiRead_data_bits_id_o     (io_axi_slave_read_data_bits_id_o),
    .io_axiRead_data_bits_resp_o   (io_axi_slave_read_data_bits_resp_o),
    .io_axiRead_data_bits_last_o   (io_axi_slave_read_data_bits_last_o),
    .io_tl_a_ready_i               (_readRouter_io_tl_h_a_ready),
    .io_tl_a_valid_o               (_axiReadConv_io_tl_a_valid),
    .io_tl_a_bits_size_o           (_axiReadConv_io_tl_a_bits_size),
    .io_tl_a_bits_source_o         (_axiReadConv_io_tl_a_bits_source),
    .io_tl_a_bits_address_o        (_axiReadConv_io_tl_a_bits_address),
    .io_tl_d_ready_o               (_axiReadConv_io_tl_d_ready),
    .io_tl_d_valid_i               (_readRouter_io_tl_h_d_valid),
    .io_tl_d_bits_source_i         (_readRouter_io_tl_h_d_bits_source),
    .io_tl_d_bits_data_i           (_readRouter_io_tl_h_d_bits_data),
    .io_tl_d_bits_error_i          (_readRouter_io_tl_h_d_bits_error)
  );


  // axiWriteConv  |  配对主机写地址和写数据，保留字节使能，等待片内响应后返回写状态
  AxiWrite2TLUL axiWriteConv (
    .clock_i                        (bus_clk_i),
    .reset_i                        (global_reset_i),
    .io_axiWrite_addr_ready_o       (_axiWriteConv_io_axiWrite_addr_ready),
    .io_axiWrite_addr_valid_i       (io_axi_slave_write_addr_valid_i & axi_open_i),
    .io_axiWrite_addr_bits_addr_i   (io_axi_slave_write_addr_bits_addr_i),
    .io_axiWrite_addr_bits_prot_i   (io_axi_slave_write_addr_bits_prot_i),
    .io_axiWrite_addr_bits_id_i     (io_axi_slave_write_addr_bits_id_i),
    .io_axiWrite_addr_bits_len_i    (io_axi_slave_write_addr_bits_len_i),
    .io_axiWrite_addr_bits_size_i   (io_axi_slave_write_addr_bits_size_i),
    .io_axiWrite_addr_bits_burst_i  (io_axi_slave_write_addr_bits_burst_i),
    .io_axiWrite_addr_bits_lock_i   (io_axi_slave_write_addr_bits_lock_i),
    .io_axiWrite_addr_bits_cache_i  (io_axi_slave_write_addr_bits_cache_i),
    .io_axiWrite_addr_bits_qos_i    (io_axi_slave_write_addr_bits_qos_i),
    .io_axiWrite_addr_bits_region_i (io_axi_slave_write_addr_bits_region_i),
    .io_axiWrite_data_ready_o       (_axiWriteConv_io_axiWrite_data_ready),
    .io_axiWrite_data_valid_i       (io_axi_slave_write_data_valid_i & axi_open_i),
    .io_axiWrite_data_bits_data_i   (io_axi_slave_write_data_bits_data_i),
    .io_axiWrite_data_bits_strb_i   (io_axi_slave_write_data_bits_strb_i),
    .io_axiWrite_resp_ready_i       (io_axi_slave_write_resp_ready_i & axi_open_i),
    .io_axiWrite_resp_valid_o       (_axiWriteConv_io_axiWrite_resp_valid),
    .io_axiWrite_resp_bits_id_o     (io_axi_slave_write_resp_bits_id_o),
    .io_axiWrite_resp_bits_resp_o   (io_axi_slave_write_resp_bits_resp_o),
    .io_tl_a_ready_i                (_writeRouter_io_tl_h_a_ready),
    .io_tl_a_valid_o                (_axiWriteConv_io_tl_a_valid),
    .io_tl_a_bits_opcode_o          (_axiWriteConv_io_tl_a_bits_opcode),
    .io_tl_a_bits_size_o            (_axiWriteConv_io_tl_a_bits_size),
    .io_tl_a_bits_source_o          (_axiWriteConv_io_tl_a_bits_source),
    .io_tl_a_bits_address_o         (_axiWriteConv_io_tl_a_bits_address),
    .io_tl_a_bits_mask_o            (_axiWriteConv_io_tl_a_bits_mask),
    .io_tl_a_bits_data_o            (_axiWriteConv_io_tl_a_bits_data),
    .io_tl_d_ready_o                (_axiWriteConv_io_tl_d_ready),
    .io_tl_d_valid_i                (_writeRouter_io_tl_h_d_valid),
    .io_tl_d_bits_source_i          (_writeRouter_io_tl_h_d_bits_source),
    .io_tl_d_bits_error_i           (_writeRouter_io_tl_h_d_bits_error)
  );

  TlulRouter_9 readRouter (
    .clock_i                    (bus_clk_i),
    .reset_i                    (global_reset_i),
    .io_tl_h_a_ready_o          (_readRouter_io_tl_h_a_ready),
    .io_tl_h_a_valid_i          (_axiReadConv_io_tl_a_valid),
    .io_tl_h_a_bits_opcode_i    (3'h4),
    .io_tl_h_a_bits_size_i      (_axiReadConv_io_tl_a_bits_size),
    .io_tl_h_a_bits_source_i    (_axiReadConv_io_tl_a_bits_source),
    .io_tl_h_a_bits_address_i   (_axiReadConv_io_tl_a_bits_address),
    .io_tl_h_a_bits_mask_i      (16'hFFFF),
    .io_tl_h_a_bits_data_i      (128'h0),
    .io_tl_h_d_ready_i          (_axiReadConv_io_tl_d_ready),
    .io_tl_h_d_valid_o          (_readRouter_io_tl_h_d_valid),
    .io_tl_h_d_bits_source_o    (_readRouter_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_data_o      (_readRouter_io_tl_h_d_bits_data),
    .io_tl_h_d_bits_error_o     (_readRouter_io_tl_h_d_bits_error),
    .io_tl_d_0_a_ready_i        (_bankedItcm_io_tl_h_0_a_ready),
    .io_tl_d_0_a_valid_o        (_readRouter_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_opcode_o  (_readRouter_io_tl_d_0_a_bits_opcode),
    .io_tl_d_0_a_bits_size_o    (_readRouter_io_tl_d_0_a_bits_size),
    .io_tl_d_0_a_bits_source_o  (_readRouter_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address_o (_readRouter_io_tl_d_0_a_bits_address),
    .io_tl_d_0_a_bits_mask_o    (_readRouter_io_tl_d_0_a_bits_mask),
    .io_tl_d_0_a_bits_data_o    (_readRouter_io_tl_d_0_a_bits_data),
    .io_tl_d_0_d_ready_o        (_readRouter_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid_i        (_bankedItcm_io_tl_h_0_d_valid),
    .io_tl_d_0_d_bits_opcode_i  (_bankedItcm_io_tl_h_0_d_bits_opcode),
    .io_tl_d_0_d_bits_param_i   (_bankedItcm_io_tl_h_0_d_bits_param),
    .io_tl_d_0_d_bits_size_i    (_bankedItcm_io_tl_h_0_d_bits_size),
    .io_tl_d_0_d_bits_source_i  (_bankedItcm_io_tl_h_0_d_bits_source),
    .io_tl_d_0_d_bits_sink_i    (_bankedItcm_io_tl_h_0_d_bits_sink),
    .io_tl_d_0_d_bits_data_i    (_bankedItcm_io_tl_h_0_d_bits_data),
    .io_tl_d_0_d_bits_error_i   (_bankedItcm_io_tl_h_0_d_bits_error),
    .io_tl_d_1_a_ready_i        (_bankedDtcm_io_tl_h_0_a_ready),
    .io_tl_d_1_a_valid_o        (_readRouter_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_opcode_o  (_readRouter_io_tl_d_1_a_bits_opcode),
    .io_tl_d_1_a_bits_size_o    (_readRouter_io_tl_d_1_a_bits_size),
    .io_tl_d_1_a_bits_source_o  (_readRouter_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address_o (_readRouter_io_tl_d_1_a_bits_address),
    .io_tl_d_1_a_bits_mask_o    (_readRouter_io_tl_d_1_a_bits_mask),
    .io_tl_d_1_a_bits_data_o    (_readRouter_io_tl_d_1_a_bits_data),
    .io_tl_d_1_d_ready_o        (_readRouter_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid_i        (_bankedDtcm_io_tl_h_0_d_valid),
    .io_tl_d_1_d_bits_opcode_i  (_bankedDtcm_io_tl_h_0_d_bits_opcode),
    .io_tl_d_1_d_bits_param_i   (_bankedDtcm_io_tl_h_0_d_bits_param),
    .io_tl_d_1_d_bits_size_i    (_bankedDtcm_io_tl_h_0_d_bits_size),
    .io_tl_d_1_d_bits_source_i  (_bankedDtcm_io_tl_h_0_d_bits_source),
    .io_tl_d_1_d_bits_sink_i    (_bankedDtcm_io_tl_h_0_d_bits_sink),
    .io_tl_d_1_d_bits_data_i    (_bankedDtcm_io_tl_h_0_d_bits_data),
    .io_tl_d_1_d_bits_error_i   (_bankedDtcm_io_tl_h_0_d_bits_error),
    .io_tl_d_2_a_ready_i        (_csrArbiter_io_tl_h_0_a_ready),
    .io_tl_d_2_a_valid_o        (_readRouter_io_tl_d_2_a_valid),
    .io_tl_d_2_a_bits_opcode_o  (_readRouter_io_tl_d_2_a_bits_opcode),
    .io_tl_d_2_a_bits_size_o    (_readRouter_io_tl_d_2_a_bits_size),
    .io_tl_d_2_a_bits_source_o  (_readRouter_io_tl_d_2_a_bits_source),
    .io_tl_d_2_a_bits_address_o (_readRouter_io_tl_d_2_a_bits_address),
    .io_tl_d_2_a_bits_mask_o    (_readRouter_io_tl_d_2_a_bits_mask),
    .io_tl_d_2_a_bits_data_o    (_readRouter_io_tl_d_2_a_bits_data),
    .io_tl_d_2_d_ready_o        (_readRouter_io_tl_d_2_d_ready),
    .io_tl_d_2_d_valid_i        (_csrArbiter_io_tl_h_0_d_valid),
    .io_tl_d_2_d_bits_opcode_i  (_csrArbiter_io_tl_h_0_d_bits_opcode),
    .io_tl_d_2_d_bits_size_i    (_csrArbiter_io_tl_h_0_d_bits_size),
    .io_tl_d_2_d_bits_source_i  (_csrArbiter_io_tl_h_0_d_bits_source),
    .io_tl_d_2_d_bits_data_i    (_csrArbiter_io_tl_h_0_d_bits_data),
    .io_tl_d_2_d_bits_error_i   (_csrArbiter_io_tl_h_0_d_bits_error)
  );

  TlulRouter_9 writeRouter (
    .clock_i                    (bus_clk_i),
    .reset_i                    (global_reset_i),
    .io_tl_h_a_ready_o          (_writeRouter_io_tl_h_a_ready),
    .io_tl_h_a_valid_i          (_axiWriteConv_io_tl_a_valid),
    .io_tl_h_a_bits_opcode_i    (_axiWriteConv_io_tl_a_bits_opcode),
    .io_tl_h_a_bits_size_i      (_axiWriteConv_io_tl_a_bits_size),
    .io_tl_h_a_bits_source_i    (_axiWriteConv_io_tl_a_bits_source),
    .io_tl_h_a_bits_address_i   (_axiWriteConv_io_tl_a_bits_address),
    .io_tl_h_a_bits_mask_i      (_axiWriteConv_io_tl_a_bits_mask),
    .io_tl_h_a_bits_data_i      (_axiWriteConv_io_tl_a_bits_data),
    .io_tl_h_d_ready_i          (_axiWriteConv_io_tl_d_ready),
    .io_tl_h_d_valid_o          (_writeRouter_io_tl_h_d_valid),
    .io_tl_h_d_bits_source_o    (_writeRouter_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_data_o      (/* unused */),
    .io_tl_h_d_bits_error_o     (_writeRouter_io_tl_h_d_bits_error),
    .io_tl_d_0_a_ready_i        (_bankedItcm_io_tl_h_1_a_ready),
    .io_tl_d_0_a_valid_o        (_writeRouter_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_opcode_o  (_writeRouter_io_tl_d_0_a_bits_opcode),
    .io_tl_d_0_a_bits_size_o    (_writeRouter_io_tl_d_0_a_bits_size),
    .io_tl_d_0_a_bits_source_o  (_writeRouter_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address_o (_writeRouter_io_tl_d_0_a_bits_address),
    .io_tl_d_0_a_bits_mask_o    (_writeRouter_io_tl_d_0_a_bits_mask),
    .io_tl_d_0_a_bits_data_o    (_writeRouter_io_tl_d_0_a_bits_data),
    .io_tl_d_0_d_ready_o        (_writeRouter_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid_i        (_bankedItcm_io_tl_h_1_d_valid),
    .io_tl_d_0_d_bits_opcode_i  (_bankedItcm_io_tl_h_1_d_bits_opcode),
    .io_tl_d_0_d_bits_param_i   (_bankedItcm_io_tl_h_1_d_bits_param),
    .io_tl_d_0_d_bits_size_i    (_bankedItcm_io_tl_h_1_d_bits_size),
    .io_tl_d_0_d_bits_source_i  (_bankedItcm_io_tl_h_1_d_bits_source),
    .io_tl_d_0_d_bits_sink_i    (_bankedItcm_io_tl_h_1_d_bits_sink),
    .io_tl_d_0_d_bits_data_i    (_bankedItcm_io_tl_h_1_d_bits_data),
    .io_tl_d_0_d_bits_error_i   (_bankedItcm_io_tl_h_1_d_bits_error),
    .io_tl_d_1_a_ready_i        (_bankedDtcm_io_tl_h_1_a_ready),
    .io_tl_d_1_a_valid_o        (_writeRouter_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_opcode_o  (_writeRouter_io_tl_d_1_a_bits_opcode),
    .io_tl_d_1_a_bits_size_o    (_writeRouter_io_tl_d_1_a_bits_size),
    .io_tl_d_1_a_bits_source_o  (_writeRouter_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address_o (_writeRouter_io_tl_d_1_a_bits_address),
    .io_tl_d_1_a_bits_mask_o    (_writeRouter_io_tl_d_1_a_bits_mask),
    .io_tl_d_1_a_bits_data_o    (_writeRouter_io_tl_d_1_a_bits_data),
    .io_tl_d_1_d_ready_o        (_writeRouter_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid_i        (_bankedDtcm_io_tl_h_1_d_valid),
    .io_tl_d_1_d_bits_opcode_i  (_bankedDtcm_io_tl_h_1_d_bits_opcode),
    .io_tl_d_1_d_bits_param_i   (_bankedDtcm_io_tl_h_1_d_bits_param),
    .io_tl_d_1_d_bits_size_i    (_bankedDtcm_io_tl_h_1_d_bits_size),
    .io_tl_d_1_d_bits_source_i  (_bankedDtcm_io_tl_h_1_d_bits_source),
    .io_tl_d_1_d_bits_sink_i    (_bankedDtcm_io_tl_h_1_d_bits_sink),
    .io_tl_d_1_d_bits_data_i    (_bankedDtcm_io_tl_h_1_d_bits_data),
    .io_tl_d_1_d_bits_error_i   (_bankedDtcm_io_tl_h_1_d_bits_error),
    .io_tl_d_2_a_ready_i        (_csrArbiter_io_tl_h_1_a_ready),
    .io_tl_d_2_a_valid_o        (_writeRouter_io_tl_d_2_a_valid),
    .io_tl_d_2_a_bits_opcode_o  (_writeRouter_io_tl_d_2_a_bits_opcode),
    .io_tl_d_2_a_bits_size_o    (_writeRouter_io_tl_d_2_a_bits_size),
    .io_tl_d_2_a_bits_source_o  (_writeRouter_io_tl_d_2_a_bits_source),
    .io_tl_d_2_a_bits_address_o (_writeRouter_io_tl_d_2_a_bits_address),
    .io_tl_d_2_a_bits_mask_o    (_writeRouter_io_tl_d_2_a_bits_mask),
    .io_tl_d_2_a_bits_data_o    (_writeRouter_io_tl_d_2_a_bits_data),
    .io_tl_d_2_d_ready_o        (_writeRouter_io_tl_d_2_d_ready),
    .io_tl_d_2_d_valid_i        (_csrArbiter_io_tl_h_1_d_valid),
    .io_tl_d_2_d_bits_opcode_i  (_csrArbiter_io_tl_h_1_d_bits_opcode),
    .io_tl_d_2_d_bits_size_i    (_csrArbiter_io_tl_h_1_d_bits_size),
    .io_tl_d_2_d_bits_source_i  (_csrArbiter_io_tl_h_1_d_bits_source),
    .io_tl_d_2_d_bits_data_i    (_csrArbiter_io_tl_h_1_d_bits_data),
    .io_tl_d_2_d_bits_error_i   (_csrArbiter_io_tl_h_1_d_bits_error)
  );
  assign io_axi_slave_write_addr_ready_o = _axiWriteConv_io_axiWrite_addr_ready & axi_open_i;
  assign io_axi_slave_write_data_ready_o = _axiWriteConv_io_axiWrite_data_ready & axi_open_i;
  assign io_axi_slave_write_resp_valid_o = _axiWriteConv_io_axiWrite_resp_valid & axi_open_i;
  assign io_axi_slave_read_addr_ready_o = _axiReadConv_io_axiRead_addr_ready & axi_open_i;
  assign io_axi_slave_read_data_valid_o = _axiReadConv_io_axiRead_data_valid & axi_open_i;
endmodule
`default_nettype wire
