// 原始实现  hdl/chisel/src/coralnpu/CoreAxi.scala
// 直接子实例  AxiRead2TLUL ×1   AxiWrite2TLUL ×1   TlulRouter_9 ×2
// Derived from Google CoralNPU · Apache-2.0 · modified for hierarchical Verilog
// 04   入站 AXI · 读写独立译码，出口依次为 ITCM、DTCM、CSR
`default_nettype none
module M4Host(
    input wire [287:0]   control_to_host,
    output wire [763:0]   host_to_memory,
    output wire [381:0]   host_to_control,
    input wire [591:0]   memory_to_host,
    input wire           bus_clk,
    input wire           axi_open,
    input wire           global_reset,
    output wire           io_axi_slave_write_addr_ready,
    input wire           io_axi_slave_write_addr_valid,
    input wire [31:0]    io_axi_slave_write_addr_bits_addr,
    input wire [2:0]     io_axi_slave_write_addr_bits_prot,
    input wire [5:0]     io_axi_slave_write_addr_bits_id,
    input wire [7:0]     io_axi_slave_write_addr_bits_len,
    input wire [2:0]     io_axi_slave_write_addr_bits_size,
    input wire [1:0]     io_axi_slave_write_addr_bits_burst,
    input wire           io_axi_slave_write_addr_bits_lock,
    input wire [3:0]     io_axi_slave_write_addr_bits_cache,
    input wire [3:0]     io_axi_slave_write_addr_bits_qos,
    input wire [3:0]     io_axi_slave_write_addr_bits_region,
    output wire           io_axi_slave_write_data_ready,
    input wire           io_axi_slave_write_data_valid,
    input wire [127:0]   io_axi_slave_write_data_bits_data,
    input wire [15:0]    io_axi_slave_write_data_bits_strb,
    input wire           io_axi_slave_write_resp_ready,
    output wire           io_axi_slave_write_resp_valid,
    output wire [5:0]     io_axi_slave_write_resp_bits_id,
    output wire [1:0]     io_axi_slave_write_resp_bits_resp,
    output wire           io_axi_slave_read_addr_ready,
    input wire           io_axi_slave_read_addr_valid,
    input wire [31:0]    io_axi_slave_read_addr_bits_addr,
    input wire [2:0]     io_axi_slave_read_addr_bits_prot,
    input wire [5:0]     io_axi_slave_read_addr_bits_id,
    input wire [7:0]     io_axi_slave_read_addr_bits_len,
    input wire [2:0]     io_axi_slave_read_addr_bits_size,
    input wire [1:0]     io_axi_slave_read_addr_bits_burst,
    input wire           io_axi_slave_read_addr_bits_lock,
    input wire [3:0]     io_axi_slave_read_addr_bits_cache,
    input wire [3:0]     io_axi_slave_read_addr_bits_qos,
    input wire [3:0]     io_axi_slave_read_addr_bits_region,
    input wire           io_axi_slave_read_data_ready,
    output wire           io_axi_slave_read_data_valid,
    output wire [127:0]   io_axi_slave_read_data_bits_data,
    output wire [5:0]     io_axi_slave_read_data_bits_id,
    output wire [1:0]     io_axi_slave_read_data_bits_resp,
    output wire           io_axi_slave_read_data_bits_last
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
  } = control_to_host;

  // host → memory，从高位到低位
  assign host_to_memory = {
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
  assign host_to_control = {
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
  } = memory_to_host;


  // axiReadConv  |  主机读地址通道转为片内读请求
  AxiRead2TLUL axiReadConv (
    .clock                       (bus_clk),
    .reset                       (global_reset),
    .io_axiRead_addr_ready       (_axiReadConv_io_axiRead_addr_ready),
    .io_axiRead_addr_valid       (io_axi_slave_read_addr_valid & axi_open),
    .io_axiRead_addr_bits_addr   (io_axi_slave_read_addr_bits_addr),
    .io_axiRead_addr_bits_prot   (io_axi_slave_read_addr_bits_prot),
    .io_axiRead_addr_bits_id     (io_axi_slave_read_addr_bits_id),
    .io_axiRead_addr_bits_len    (io_axi_slave_read_addr_bits_len),
    .io_axiRead_addr_bits_size   (io_axi_slave_read_addr_bits_size),
    .io_axiRead_addr_bits_burst  (io_axi_slave_read_addr_bits_burst),
    .io_axiRead_addr_bits_lock   (io_axi_slave_read_addr_bits_lock),
    .io_axiRead_addr_bits_cache  (io_axi_slave_read_addr_bits_cache),
    .io_axiRead_addr_bits_qos    (io_axi_slave_read_addr_bits_qos),
    .io_axiRead_addr_bits_region (io_axi_slave_read_addr_bits_region),
    .io_axiRead_data_ready       (io_axi_slave_read_data_ready & axi_open),
    .io_axiRead_data_valid       (_axiReadConv_io_axiRead_data_valid),
    .io_axiRead_data_bits_data   (io_axi_slave_read_data_bits_data),
    .io_axiRead_data_bits_id     (io_axi_slave_read_data_bits_id),
    .io_axiRead_data_bits_resp   (io_axi_slave_read_data_bits_resp),
    .io_axiRead_data_bits_last   (io_axi_slave_read_data_bits_last),
    .io_tl_a_ready               (_readRouter_io_tl_h_a_ready),
    .io_tl_a_valid               (_axiReadConv_io_tl_a_valid),
    .io_tl_a_bits_size           (_axiReadConv_io_tl_a_bits_size),
    .io_tl_a_bits_source         (_axiReadConv_io_tl_a_bits_source),
    .io_tl_a_bits_address        (_axiReadConv_io_tl_a_bits_address),
    .io_tl_d_ready               (_axiReadConv_io_tl_d_ready),
    .io_tl_d_valid               (_readRouter_io_tl_h_d_valid),
    .io_tl_d_bits_source         (_readRouter_io_tl_h_d_bits_source),
    .io_tl_d_bits_data           (_readRouter_io_tl_h_d_bits_data),
    .io_tl_d_bits_error          (_readRouter_io_tl_h_d_bits_error)
  );


  // axiWriteConv  |  配对主机写地址和写数据，保留字节使能，等待片内响应后返回写状态
  AxiWrite2TLUL axiWriteConv (
    .clock                        (bus_clk),
    .reset                        (global_reset),
    .io_axiWrite_addr_ready       (_axiWriteConv_io_axiWrite_addr_ready),
    .io_axiWrite_addr_valid       (io_axi_slave_write_addr_valid & axi_open),
    .io_axiWrite_addr_bits_addr   (io_axi_slave_write_addr_bits_addr),
    .io_axiWrite_addr_bits_prot   (io_axi_slave_write_addr_bits_prot),
    .io_axiWrite_addr_bits_id     (io_axi_slave_write_addr_bits_id),
    .io_axiWrite_addr_bits_len    (io_axi_slave_write_addr_bits_len),
    .io_axiWrite_addr_bits_size   (io_axi_slave_write_addr_bits_size),
    .io_axiWrite_addr_bits_burst  (io_axi_slave_write_addr_bits_burst),
    .io_axiWrite_addr_bits_lock   (io_axi_slave_write_addr_bits_lock),
    .io_axiWrite_addr_bits_cache  (io_axi_slave_write_addr_bits_cache),
    .io_axiWrite_addr_bits_qos    (io_axi_slave_write_addr_bits_qos),
    .io_axiWrite_addr_bits_region (io_axi_slave_write_addr_bits_region),
    .io_axiWrite_data_ready       (_axiWriteConv_io_axiWrite_data_ready),
    .io_axiWrite_data_valid       (io_axi_slave_write_data_valid & axi_open),
    .io_axiWrite_data_bits_data   (io_axi_slave_write_data_bits_data),
    .io_axiWrite_data_bits_strb   (io_axi_slave_write_data_bits_strb),
    .io_axiWrite_resp_ready       (io_axi_slave_write_resp_ready & axi_open),
    .io_axiWrite_resp_valid       (_axiWriteConv_io_axiWrite_resp_valid),
    .io_axiWrite_resp_bits_id     (io_axi_slave_write_resp_bits_id),
    .io_axiWrite_resp_bits_resp   (io_axi_slave_write_resp_bits_resp),
    .io_tl_a_ready                (_writeRouter_io_tl_h_a_ready),
    .io_tl_a_valid                (_axiWriteConv_io_tl_a_valid),
    .io_tl_a_bits_opcode          (_axiWriteConv_io_tl_a_bits_opcode),
    .io_tl_a_bits_size            (_axiWriteConv_io_tl_a_bits_size),
    .io_tl_a_bits_source          (_axiWriteConv_io_tl_a_bits_source),
    .io_tl_a_bits_address         (_axiWriteConv_io_tl_a_bits_address),
    .io_tl_a_bits_mask            (_axiWriteConv_io_tl_a_bits_mask),
    .io_tl_a_bits_data            (_axiWriteConv_io_tl_a_bits_data),
    .io_tl_d_ready                (_axiWriteConv_io_tl_d_ready),
    .io_tl_d_valid                (_writeRouter_io_tl_h_d_valid),
    .io_tl_d_bits_source          (_writeRouter_io_tl_h_d_bits_source),
    .io_tl_d_bits_error           (_writeRouter_io_tl_h_d_bits_error)
  );

  TlulRouter_9 readRouter (
    .clock                    (bus_clk),
    .reset                    (global_reset),
    .io_tl_h_a_ready          (_readRouter_io_tl_h_a_ready),
    .io_tl_h_a_valid          (_axiReadConv_io_tl_a_valid),
    .io_tl_h_a_bits_opcode    (3'h4),
    .io_tl_h_a_bits_size      (_axiReadConv_io_tl_a_bits_size),
    .io_tl_h_a_bits_source    (_axiReadConv_io_tl_a_bits_source),
    .io_tl_h_a_bits_address   (_axiReadConv_io_tl_a_bits_address),
    .io_tl_h_a_bits_mask      (16'hFFFF),
    .io_tl_h_a_bits_data      (128'h0),
    .io_tl_h_d_ready          (_axiReadConv_io_tl_d_ready),
    .io_tl_h_d_valid          (_readRouter_io_tl_h_d_valid),
    .io_tl_h_d_bits_source    (_readRouter_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_data      (_readRouter_io_tl_h_d_bits_data),
    .io_tl_h_d_bits_error     (_readRouter_io_tl_h_d_bits_error),
    .io_tl_d_0_a_ready        (_bankedItcm_io_tl_h_0_a_ready),
    .io_tl_d_0_a_valid        (_readRouter_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_opcode  (_readRouter_io_tl_d_0_a_bits_opcode),
    .io_tl_d_0_a_bits_size    (_readRouter_io_tl_d_0_a_bits_size),
    .io_tl_d_0_a_bits_source  (_readRouter_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address (_readRouter_io_tl_d_0_a_bits_address),
    .io_tl_d_0_a_bits_mask    (_readRouter_io_tl_d_0_a_bits_mask),
    .io_tl_d_0_a_bits_data    (_readRouter_io_tl_d_0_a_bits_data),
    .io_tl_d_0_d_ready        (_readRouter_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid        (_bankedItcm_io_tl_h_0_d_valid),
    .io_tl_d_0_d_bits_opcode  (_bankedItcm_io_tl_h_0_d_bits_opcode),
    .io_tl_d_0_d_bits_param   (_bankedItcm_io_tl_h_0_d_bits_param),
    .io_tl_d_0_d_bits_size    (_bankedItcm_io_tl_h_0_d_bits_size),
    .io_tl_d_0_d_bits_source  (_bankedItcm_io_tl_h_0_d_bits_source),
    .io_tl_d_0_d_bits_sink    (_bankedItcm_io_tl_h_0_d_bits_sink),
    .io_tl_d_0_d_bits_data    (_bankedItcm_io_tl_h_0_d_bits_data),
    .io_tl_d_0_d_bits_error   (_bankedItcm_io_tl_h_0_d_bits_error),
    .io_tl_d_1_a_ready        (_bankedDtcm_io_tl_h_0_a_ready),
    .io_tl_d_1_a_valid        (_readRouter_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_opcode  (_readRouter_io_tl_d_1_a_bits_opcode),
    .io_tl_d_1_a_bits_size    (_readRouter_io_tl_d_1_a_bits_size),
    .io_tl_d_1_a_bits_source  (_readRouter_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address (_readRouter_io_tl_d_1_a_bits_address),
    .io_tl_d_1_a_bits_mask    (_readRouter_io_tl_d_1_a_bits_mask),
    .io_tl_d_1_a_bits_data    (_readRouter_io_tl_d_1_a_bits_data),
    .io_tl_d_1_d_ready        (_readRouter_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid        (_bankedDtcm_io_tl_h_0_d_valid),
    .io_tl_d_1_d_bits_opcode  (_bankedDtcm_io_tl_h_0_d_bits_opcode),
    .io_tl_d_1_d_bits_param   (_bankedDtcm_io_tl_h_0_d_bits_param),
    .io_tl_d_1_d_bits_size    (_bankedDtcm_io_tl_h_0_d_bits_size),
    .io_tl_d_1_d_bits_source  (_bankedDtcm_io_tl_h_0_d_bits_source),
    .io_tl_d_1_d_bits_sink    (_bankedDtcm_io_tl_h_0_d_bits_sink),
    .io_tl_d_1_d_bits_data    (_bankedDtcm_io_tl_h_0_d_bits_data),
    .io_tl_d_1_d_bits_error   (_bankedDtcm_io_tl_h_0_d_bits_error),
    .io_tl_d_2_a_ready        (_csrArbiter_io_tl_h_0_a_ready),
    .io_tl_d_2_a_valid        (_readRouter_io_tl_d_2_a_valid),
    .io_tl_d_2_a_bits_opcode  (_readRouter_io_tl_d_2_a_bits_opcode),
    .io_tl_d_2_a_bits_size    (_readRouter_io_tl_d_2_a_bits_size),
    .io_tl_d_2_a_bits_source  (_readRouter_io_tl_d_2_a_bits_source),
    .io_tl_d_2_a_bits_address (_readRouter_io_tl_d_2_a_bits_address),
    .io_tl_d_2_a_bits_mask    (_readRouter_io_tl_d_2_a_bits_mask),
    .io_tl_d_2_a_bits_data    (_readRouter_io_tl_d_2_a_bits_data),
    .io_tl_d_2_d_ready        (_readRouter_io_tl_d_2_d_ready),
    .io_tl_d_2_d_valid        (_csrArbiter_io_tl_h_0_d_valid),
    .io_tl_d_2_d_bits_opcode  (_csrArbiter_io_tl_h_0_d_bits_opcode),
    .io_tl_d_2_d_bits_size    (_csrArbiter_io_tl_h_0_d_bits_size),
    .io_tl_d_2_d_bits_source  (_csrArbiter_io_tl_h_0_d_bits_source),
    .io_tl_d_2_d_bits_data    (_csrArbiter_io_tl_h_0_d_bits_data),
    .io_tl_d_2_d_bits_error   (_csrArbiter_io_tl_h_0_d_bits_error)
  );

  TlulRouter_9 writeRouter (
    .clock                    (bus_clk),
    .reset                    (global_reset),
    .io_tl_h_a_ready          (_writeRouter_io_tl_h_a_ready),
    .io_tl_h_a_valid          (_axiWriteConv_io_tl_a_valid),
    .io_tl_h_a_bits_opcode    (_axiWriteConv_io_tl_a_bits_opcode),
    .io_tl_h_a_bits_size      (_axiWriteConv_io_tl_a_bits_size),
    .io_tl_h_a_bits_source    (_axiWriteConv_io_tl_a_bits_source),
    .io_tl_h_a_bits_address   (_axiWriteConv_io_tl_a_bits_address),
    .io_tl_h_a_bits_mask      (_axiWriteConv_io_tl_a_bits_mask),
    .io_tl_h_a_bits_data      (_axiWriteConv_io_tl_a_bits_data),
    .io_tl_h_d_ready          (_axiWriteConv_io_tl_d_ready),
    .io_tl_h_d_valid          (_writeRouter_io_tl_h_d_valid),
    .io_tl_h_d_bits_source    (_writeRouter_io_tl_h_d_bits_source),
    .io_tl_h_d_bits_data      (/* unused */),
    .io_tl_h_d_bits_error     (_writeRouter_io_tl_h_d_bits_error),
    .io_tl_d_0_a_ready        (_bankedItcm_io_tl_h_1_a_ready),
    .io_tl_d_0_a_valid        (_writeRouter_io_tl_d_0_a_valid),
    .io_tl_d_0_a_bits_opcode  (_writeRouter_io_tl_d_0_a_bits_opcode),
    .io_tl_d_0_a_bits_size    (_writeRouter_io_tl_d_0_a_bits_size),
    .io_tl_d_0_a_bits_source  (_writeRouter_io_tl_d_0_a_bits_source),
    .io_tl_d_0_a_bits_address (_writeRouter_io_tl_d_0_a_bits_address),
    .io_tl_d_0_a_bits_mask    (_writeRouter_io_tl_d_0_a_bits_mask),
    .io_tl_d_0_a_bits_data    (_writeRouter_io_tl_d_0_a_bits_data),
    .io_tl_d_0_d_ready        (_writeRouter_io_tl_d_0_d_ready),
    .io_tl_d_0_d_valid        (_bankedItcm_io_tl_h_1_d_valid),
    .io_tl_d_0_d_bits_opcode  (_bankedItcm_io_tl_h_1_d_bits_opcode),
    .io_tl_d_0_d_bits_param   (_bankedItcm_io_tl_h_1_d_bits_param),
    .io_tl_d_0_d_bits_size    (_bankedItcm_io_tl_h_1_d_bits_size),
    .io_tl_d_0_d_bits_source  (_bankedItcm_io_tl_h_1_d_bits_source),
    .io_tl_d_0_d_bits_sink    (_bankedItcm_io_tl_h_1_d_bits_sink),
    .io_tl_d_0_d_bits_data    (_bankedItcm_io_tl_h_1_d_bits_data),
    .io_tl_d_0_d_bits_error   (_bankedItcm_io_tl_h_1_d_bits_error),
    .io_tl_d_1_a_ready        (_bankedDtcm_io_tl_h_1_a_ready),
    .io_tl_d_1_a_valid        (_writeRouter_io_tl_d_1_a_valid),
    .io_tl_d_1_a_bits_opcode  (_writeRouter_io_tl_d_1_a_bits_opcode),
    .io_tl_d_1_a_bits_size    (_writeRouter_io_tl_d_1_a_bits_size),
    .io_tl_d_1_a_bits_source  (_writeRouter_io_tl_d_1_a_bits_source),
    .io_tl_d_1_a_bits_address (_writeRouter_io_tl_d_1_a_bits_address),
    .io_tl_d_1_a_bits_mask    (_writeRouter_io_tl_d_1_a_bits_mask),
    .io_tl_d_1_a_bits_data    (_writeRouter_io_tl_d_1_a_bits_data),
    .io_tl_d_1_d_ready        (_writeRouter_io_tl_d_1_d_ready),
    .io_tl_d_1_d_valid        (_bankedDtcm_io_tl_h_1_d_valid),
    .io_tl_d_1_d_bits_opcode  (_bankedDtcm_io_tl_h_1_d_bits_opcode),
    .io_tl_d_1_d_bits_param   (_bankedDtcm_io_tl_h_1_d_bits_param),
    .io_tl_d_1_d_bits_size    (_bankedDtcm_io_tl_h_1_d_bits_size),
    .io_tl_d_1_d_bits_source  (_bankedDtcm_io_tl_h_1_d_bits_source),
    .io_tl_d_1_d_bits_sink    (_bankedDtcm_io_tl_h_1_d_bits_sink),
    .io_tl_d_1_d_bits_data    (_bankedDtcm_io_tl_h_1_d_bits_data),
    .io_tl_d_1_d_bits_error   (_bankedDtcm_io_tl_h_1_d_bits_error),
    .io_tl_d_2_a_ready        (_csrArbiter_io_tl_h_1_a_ready),
    .io_tl_d_2_a_valid        (_writeRouter_io_tl_d_2_a_valid),
    .io_tl_d_2_a_bits_opcode  (_writeRouter_io_tl_d_2_a_bits_opcode),
    .io_tl_d_2_a_bits_size    (_writeRouter_io_tl_d_2_a_bits_size),
    .io_tl_d_2_a_bits_source  (_writeRouter_io_tl_d_2_a_bits_source),
    .io_tl_d_2_a_bits_address (_writeRouter_io_tl_d_2_a_bits_address),
    .io_tl_d_2_a_bits_mask    (_writeRouter_io_tl_d_2_a_bits_mask),
    .io_tl_d_2_a_bits_data    (_writeRouter_io_tl_d_2_a_bits_data),
    .io_tl_d_2_d_ready        (_writeRouter_io_tl_d_2_d_ready),
    .io_tl_d_2_d_valid        (_csrArbiter_io_tl_h_1_d_valid),
    .io_tl_d_2_d_bits_opcode  (_csrArbiter_io_tl_h_1_d_bits_opcode),
    .io_tl_d_2_d_bits_size    (_csrArbiter_io_tl_h_1_d_bits_size),
    .io_tl_d_2_d_bits_source  (_csrArbiter_io_tl_h_1_d_bits_source),
    .io_tl_d_2_d_bits_data    (_csrArbiter_io_tl_h_1_d_bits_data),
    .io_tl_d_2_d_bits_error   (_csrArbiter_io_tl_h_1_d_bits_error)
  );
  assign io_axi_slave_write_addr_ready = _axiWriteConv_io_axiWrite_addr_ready & axi_open;
  assign io_axi_slave_write_data_ready = _axiWriteConv_io_axiWrite_data_ready & axi_open;
  assign io_axi_slave_write_resp_valid = _axiWriteConv_io_axiWrite_resp_valid & axi_open;
  assign io_axi_slave_read_addr_ready = _axiReadConv_io_axiRead_addr_ready & axi_open;
  assign io_axi_slave_read_data_valid = _axiReadConv_io_axiRead_data_valid & axi_open;
endmodule
`default_nettype wire
