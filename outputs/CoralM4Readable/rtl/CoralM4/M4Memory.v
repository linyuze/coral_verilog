// 原始实现  hdl/chisel/src/coralnpu/CoreAxi.scala
// 直接子实例  BankedItcm ×1   BankedDtcm ×1
// Derived from Google CoralNPU · Apache-2.0 · modified for hierarchical Verilog
// 06   片内存储 · 指令 8 KiB，数据 32 KiB，按来源仲裁
`default_nettype none
module M4Memory(
    input wire [803:0]   fabric_to_memory_i,  // 输入 to
    input wire [763:0]   host_to_memory_i,  // 输入 host to
    output wire [591:0]   memory_to_host_o,  // 输出 to host
    output wire [739:0]   memory_to_fabric_o,  // 输出 to
    input wire           bus_clk_i,  // 输入 bus 时钟
    input wire           global_reset_i  // 输入 复位
);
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
  wire           _fetchRouter_io_tl_d_0_a_valid;
  wire [5:0]     _fetchRouter_io_tl_d_0_a_bits_source;
  wire [31:0]    _fetchRouter_io_tl_d_0_a_bits_address;
  wire           _fetchRouter_io_tl_d_0_d_ready;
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

  // fabric → memory，从高位到低位
  assign {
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
  } = fabric_to_memory_i;

  // host → memory，从高位到低位
  assign {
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
  } = host_to_memory_i;

  // memory → host，从高位到低位
  assign memory_to_host_o = {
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
  };

  // memory → fabric，从高位到低位
  assign memory_to_fabric_o = {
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
  };


  // bankedItcm  |  五个入口按编号对应主机读、主机写、取指、LSU、调试
  BankedItcm bankedItcm (
    .clock_i                    (bus_clk_i),
    .reset_i                    (global_reset_i),
    .io_tl_h_0_a_ready_o        (_bankedItcm_io_tl_h_0_a_ready),
    .io_tl_h_0_a_valid_i        (_readRouter_io_tl_d_0_a_valid),
    .io_tl_h_0_a_bits_opcode_i  (_readRouter_io_tl_d_0_a_bits_opcode),
    .io_tl_h_0_a_bits_size_i    (_readRouter_io_tl_d_0_a_bits_size),
    .io_tl_h_0_a_bits_source_i  (_readRouter_io_tl_d_0_a_bits_source),
    .io_tl_h_0_a_bits_address_i (_readRouter_io_tl_d_0_a_bits_address),
    .io_tl_h_0_a_bits_mask_i    (_readRouter_io_tl_d_0_a_bits_mask),
    .io_tl_h_0_a_bits_data_i    (_readRouter_io_tl_d_0_a_bits_data),
    .io_tl_h_0_d_ready_i        (_readRouter_io_tl_d_0_d_ready),
    .io_tl_h_0_d_valid_o        (_bankedItcm_io_tl_h_0_d_valid),
    .io_tl_h_0_d_bits_opcode_o  (_bankedItcm_io_tl_h_0_d_bits_opcode),
    .io_tl_h_0_d_bits_param_o   (_bankedItcm_io_tl_h_0_d_bits_param),
    .io_tl_h_0_d_bits_size_o    (_bankedItcm_io_tl_h_0_d_bits_size),
    .io_tl_h_0_d_bits_source_o  (_bankedItcm_io_tl_h_0_d_bits_source),
    .io_tl_h_0_d_bits_sink_o    (_bankedItcm_io_tl_h_0_d_bits_sink),
    .io_tl_h_0_d_bits_data_o    (_bankedItcm_io_tl_h_0_d_bits_data),
    .io_tl_h_0_d_bits_error_o   (_bankedItcm_io_tl_h_0_d_bits_error),
    .io_tl_h_1_a_ready_o        (_bankedItcm_io_tl_h_1_a_ready),
    .io_tl_h_1_a_valid_i        (_writeRouter_io_tl_d_0_a_valid),
    .io_tl_h_1_a_bits_opcode_i  (_writeRouter_io_tl_d_0_a_bits_opcode),
    .io_tl_h_1_a_bits_size_i    (_writeRouter_io_tl_d_0_a_bits_size),
    .io_tl_h_1_a_bits_source_i  (_writeRouter_io_tl_d_0_a_bits_source),
    .io_tl_h_1_a_bits_address_i (_writeRouter_io_tl_d_0_a_bits_address),
    .io_tl_h_1_a_bits_mask_i    (_writeRouter_io_tl_d_0_a_bits_mask),
    .io_tl_h_1_a_bits_data_i    (_writeRouter_io_tl_d_0_a_bits_data),
    .io_tl_h_1_d_ready_i        (_writeRouter_io_tl_d_0_d_ready),
    .io_tl_h_1_d_valid_o        (_bankedItcm_io_tl_h_1_d_valid),
    .io_tl_h_1_d_bits_opcode_o  (_bankedItcm_io_tl_h_1_d_bits_opcode),
    .io_tl_h_1_d_bits_param_o   (_bankedItcm_io_tl_h_1_d_bits_param),
    .io_tl_h_1_d_bits_size_o    (_bankedItcm_io_tl_h_1_d_bits_size),
    .io_tl_h_1_d_bits_source_o  (_bankedItcm_io_tl_h_1_d_bits_source),
    .io_tl_h_1_d_bits_sink_o    (_bankedItcm_io_tl_h_1_d_bits_sink),
    .io_tl_h_1_d_bits_data_o    (_bankedItcm_io_tl_h_1_d_bits_data),
    .io_tl_h_1_d_bits_error_o   (_bankedItcm_io_tl_h_1_d_bits_error),
    .io_tl_h_2_a_ready_o        (_bankedItcm_io_tl_h_2_a_ready),
    .io_tl_h_2_a_valid_i        (_fetchRouter_io_tl_d_0_a_valid),
    .io_tl_h_2_a_bits_source_i  (_fetchRouter_io_tl_d_0_a_bits_source),
    .io_tl_h_2_a_bits_address_i (_fetchRouter_io_tl_d_0_a_bits_address),
    .io_tl_h_2_d_ready_i        (_fetchRouter_io_tl_d_0_d_ready),
    .io_tl_h_2_d_valid_o        (_bankedItcm_io_tl_h_2_d_valid),
    .io_tl_h_2_d_bits_opcode_o  (_bankedItcm_io_tl_h_2_d_bits_opcode),
    .io_tl_h_2_d_bits_param_o   (_bankedItcm_io_tl_h_2_d_bits_param),
    .io_tl_h_2_d_bits_size_o    (_bankedItcm_io_tl_h_2_d_bits_size),
    .io_tl_h_2_d_bits_source_o  (_bankedItcm_io_tl_h_2_d_bits_source),
    .io_tl_h_2_d_bits_sink_o    (_bankedItcm_io_tl_h_2_d_bits_sink),
    .io_tl_h_2_d_bits_data_o    (_bankedItcm_io_tl_h_2_d_bits_data),
    .io_tl_h_2_d_bits_error_o   (_bankedItcm_io_tl_h_2_d_bits_error),
    .io_tl_h_3_a_ready_o        (_bankedItcm_io_tl_h_3_a_ready),
    .io_tl_h_3_a_valid_i        (_tlulRouter_io_tl_d_1_a_valid),
    .io_tl_h_3_a_bits_opcode_i  (_tlulRouter_io_tl_d_1_a_bits_opcode),
    .io_tl_h_3_a_bits_size_i    (_tlulRouter_io_tl_d_1_a_bits_size),
    .io_tl_h_3_a_bits_source_i  (_tlulRouter_io_tl_d_1_a_bits_source),
    .io_tl_h_3_a_bits_address_i (_tlulRouter_io_tl_d_1_a_bits_address),
    .io_tl_h_3_a_bits_mask_i    (_tlulRouter_io_tl_d_1_a_bits_mask),
    .io_tl_h_3_a_bits_data_i    (_tlulRouter_io_tl_d_1_a_bits_data),
    .io_tl_h_3_d_ready_i        (_tlulRouter_io_tl_d_1_d_ready),
    .io_tl_h_3_d_valid_o        (_bankedItcm_io_tl_h_3_d_valid),
    .io_tl_h_3_d_bits_opcode_o  (_bankedItcm_io_tl_h_3_d_bits_opcode),
    .io_tl_h_3_d_bits_param_o   (_bankedItcm_io_tl_h_3_d_bits_param),
    .io_tl_h_3_d_bits_size_o    (_bankedItcm_io_tl_h_3_d_bits_size),
    .io_tl_h_3_d_bits_source_o  (_bankedItcm_io_tl_h_3_d_bits_source),
    .io_tl_h_3_d_bits_sink_o    (_bankedItcm_io_tl_h_3_d_bits_sink),
    .io_tl_h_3_d_bits_data_o    (_bankedItcm_io_tl_h_3_d_bits_data),
    .io_tl_h_3_d_bits_error_o   (_bankedItcm_io_tl_h_3_d_bits_error),
    .io_tl_h_4_a_ready_o        (_bankedItcm_io_tl_h_4_a_ready),
    .io_tl_h_4_a_valid_i        (_dmRouter_io_tl_d_0_a_valid),
    .io_tl_h_4_a_bits_opcode_i  (_dmRouter_io_tl_d_0_a_bits_opcode),
    .io_tl_h_4_a_bits_size_i    (_dmRouter_io_tl_d_0_a_bits_size),
    .io_tl_h_4_a_bits_source_i  (_dmRouter_io_tl_d_0_a_bits_source),
    .io_tl_h_4_a_bits_address_i (_dmRouter_io_tl_d_0_a_bits_address),
    .io_tl_h_4_a_bits_mask_i    (_dmRouter_io_tl_d_0_a_bits_mask),
    .io_tl_h_4_a_bits_data_i    (_dmRouter_io_tl_d_0_a_bits_data),
    .io_tl_h_4_d_ready_i        (_dmRouter_io_tl_d_0_d_ready),
    .io_tl_h_4_d_valid_o        (_bankedItcm_io_tl_h_4_d_valid),
    .io_tl_h_4_d_bits_opcode_o  (_bankedItcm_io_tl_h_4_d_bits_opcode),
    .io_tl_h_4_d_bits_param_o   (_bankedItcm_io_tl_h_4_d_bits_param),
    .io_tl_h_4_d_bits_size_o    (_bankedItcm_io_tl_h_4_d_bits_size),
    .io_tl_h_4_d_bits_source_o  (_bankedItcm_io_tl_h_4_d_bits_source),
    .io_tl_h_4_d_bits_sink_o    (_bankedItcm_io_tl_h_4_d_bits_sink),
    .io_tl_h_4_d_bits_data_o    (_bankedItcm_io_tl_h_4_d_bits_data),
    .io_tl_h_4_d_bits_error_o   (_bankedItcm_io_tl_h_4_d_bits_error)
  );


  // bankedDtcm  |  四个入口按编号对应主机读、主机写、LSU、调试
  BankedDtcm bankedDtcm (
    .clock_i                    (bus_clk_i),
    .reset_i                    (global_reset_i),
    .io_tl_h_0_a_ready_o        (_bankedDtcm_io_tl_h_0_a_ready),
    .io_tl_h_0_a_valid_i        (_readRouter_io_tl_d_1_a_valid),
    .io_tl_h_0_a_bits_opcode_i  (_readRouter_io_tl_d_1_a_bits_opcode),
    .io_tl_h_0_a_bits_size_i    (_readRouter_io_tl_d_1_a_bits_size),
    .io_tl_h_0_a_bits_source_i  (_readRouter_io_tl_d_1_a_bits_source),
    .io_tl_h_0_a_bits_address_i (_readRouter_io_tl_d_1_a_bits_address),
    .io_tl_h_0_a_bits_mask_i    (_readRouter_io_tl_d_1_a_bits_mask),
    .io_tl_h_0_a_bits_data_i    (_readRouter_io_tl_d_1_a_bits_data),
    .io_tl_h_0_d_ready_i        (_readRouter_io_tl_d_1_d_ready),
    .io_tl_h_0_d_valid_o        (_bankedDtcm_io_tl_h_0_d_valid),
    .io_tl_h_0_d_bits_opcode_o  (_bankedDtcm_io_tl_h_0_d_bits_opcode),
    .io_tl_h_0_d_bits_param_o   (_bankedDtcm_io_tl_h_0_d_bits_param),
    .io_tl_h_0_d_bits_size_o    (_bankedDtcm_io_tl_h_0_d_bits_size),
    .io_tl_h_0_d_bits_source_o  (_bankedDtcm_io_tl_h_0_d_bits_source),
    .io_tl_h_0_d_bits_sink_o    (_bankedDtcm_io_tl_h_0_d_bits_sink),
    .io_tl_h_0_d_bits_data_o    (_bankedDtcm_io_tl_h_0_d_bits_data),
    .io_tl_h_0_d_bits_error_o   (_bankedDtcm_io_tl_h_0_d_bits_error),
    .io_tl_h_1_a_ready_o        (_bankedDtcm_io_tl_h_1_a_ready),
    .io_tl_h_1_a_valid_i        (_writeRouter_io_tl_d_1_a_valid),
    .io_tl_h_1_a_bits_opcode_i  (_writeRouter_io_tl_d_1_a_bits_opcode),
    .io_tl_h_1_a_bits_size_i    (_writeRouter_io_tl_d_1_a_bits_size),
    .io_tl_h_1_a_bits_source_i  (_writeRouter_io_tl_d_1_a_bits_source),
    .io_tl_h_1_a_bits_address_i (_writeRouter_io_tl_d_1_a_bits_address),
    .io_tl_h_1_a_bits_mask_i    (_writeRouter_io_tl_d_1_a_bits_mask),
    .io_tl_h_1_a_bits_data_i    (_writeRouter_io_tl_d_1_a_bits_data),
    .io_tl_h_1_d_ready_i        (_writeRouter_io_tl_d_1_d_ready),
    .io_tl_h_1_d_valid_o        (_bankedDtcm_io_tl_h_1_d_valid),
    .io_tl_h_1_d_bits_opcode_o  (_bankedDtcm_io_tl_h_1_d_bits_opcode),
    .io_tl_h_1_d_bits_param_o   (_bankedDtcm_io_tl_h_1_d_bits_param),
    .io_tl_h_1_d_bits_size_o    (_bankedDtcm_io_tl_h_1_d_bits_size),
    .io_tl_h_1_d_bits_source_o  (_bankedDtcm_io_tl_h_1_d_bits_source),
    .io_tl_h_1_d_bits_sink_o    (_bankedDtcm_io_tl_h_1_d_bits_sink),
    .io_tl_h_1_d_bits_data_o    (_bankedDtcm_io_tl_h_1_d_bits_data),
    .io_tl_h_1_d_bits_error_o   (_bankedDtcm_io_tl_h_1_d_bits_error),
    .io_tl_h_2_a_ready_o        (_bankedDtcm_io_tl_h_2_a_ready),
    .io_tl_h_2_a_valid_i        (_tlulRouter_io_tl_d_0_a_valid),
    .io_tl_h_2_a_bits_opcode_i  (_tlulRouter_io_tl_d_0_a_bits_opcode),
    .io_tl_h_2_a_bits_size_i    (_tlulRouter_io_tl_d_0_a_bits_size),
    .io_tl_h_2_a_bits_source_i  (_tlulRouter_io_tl_d_0_a_bits_source),
    .io_tl_h_2_a_bits_address_i (_tlulRouter_io_tl_d_0_a_bits_address),
    .io_tl_h_2_a_bits_mask_i    (_tlulRouter_io_tl_d_0_a_bits_mask),
    .io_tl_h_2_a_bits_data_i    (_tlulRouter_io_tl_d_0_a_bits_data),
    .io_tl_h_2_d_ready_i        (_tlulRouter_io_tl_d_0_d_ready),
    .io_tl_h_2_d_valid_o        (_bankedDtcm_io_tl_h_2_d_valid),
    .io_tl_h_2_d_bits_opcode_o  (_bankedDtcm_io_tl_h_2_d_bits_opcode),
    .io_tl_h_2_d_bits_param_o   (_bankedDtcm_io_tl_h_2_d_bits_param),
    .io_tl_h_2_d_bits_size_o    (_bankedDtcm_io_tl_h_2_d_bits_size),
    .io_tl_h_2_d_bits_source_o  (_bankedDtcm_io_tl_h_2_d_bits_source),
    .io_tl_h_2_d_bits_sink_o    (_bankedDtcm_io_tl_h_2_d_bits_sink),
    .io_tl_h_2_d_bits_data_o    (_bankedDtcm_io_tl_h_2_d_bits_data),
    .io_tl_h_2_d_bits_error_o   (_bankedDtcm_io_tl_h_2_d_bits_error),
    .io_tl_h_3_a_ready_o        (_bankedDtcm_io_tl_h_3_a_ready),
    .io_tl_h_3_a_valid_i        (_dmRouter_io_tl_d_1_a_valid),
    .io_tl_h_3_a_bits_opcode_i  (_dmRouter_io_tl_d_1_a_bits_opcode),
    .io_tl_h_3_a_bits_size_i    (_dmRouter_io_tl_d_1_a_bits_size),
    .io_tl_h_3_a_bits_source_i  (_dmRouter_io_tl_d_1_a_bits_source),
    .io_tl_h_3_a_bits_address_i (_dmRouter_io_tl_d_1_a_bits_address),
    .io_tl_h_3_a_bits_mask_i    (_dmRouter_io_tl_d_1_a_bits_mask),
    .io_tl_h_3_a_bits_data_i    (_dmRouter_io_tl_d_1_a_bits_data),
    .io_tl_h_3_d_ready_i        (_dmRouter_io_tl_d_1_d_ready),
    .io_tl_h_3_d_valid_o        (_bankedDtcm_io_tl_h_3_d_valid),
    .io_tl_h_3_d_bits_opcode_o  (_bankedDtcm_io_tl_h_3_d_bits_opcode),
    .io_tl_h_3_d_bits_param_o   (_bankedDtcm_io_tl_h_3_d_bits_param),
    .io_tl_h_3_d_bits_size_o    (_bankedDtcm_io_tl_h_3_d_bits_size),
    .io_tl_h_3_d_bits_source_o  (_bankedDtcm_io_tl_h_3_d_bits_source),
    .io_tl_h_3_d_bits_sink_o    (_bankedDtcm_io_tl_h_3_d_bits_sink),
    .io_tl_h_3_d_bits_data_o    (_bankedDtcm_io_tl_h_3_d_bits_data),
    .io_tl_h_3_d_bits_error_o   (_bankedDtcm_io_tl_h_3_d_bits_error)
  );
endmodule
`default_nettype wire
