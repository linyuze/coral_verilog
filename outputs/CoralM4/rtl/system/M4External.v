// 原始实现  hdl/chisel/src/coralnpu/CoreAxi.scala
// 直接子实例  ExtArbiter ×1   TLUL2Axi ×1
// Derived from Google CoralNPU · Apache-2.0 · modified for hierarchical Verilog
// 07   出站 AXI · LSU、调试和取指共用主口，source 标识返回路径
`default_nettype none
module M4External(
    output wire [443:0]   external_to_fabric,
    input wire [424:0]   fabric_to_external,
    input wire           bus_clk,
    input wire           axi_open,
    input wire           global_reset,
    input wire           io_axi_master_write_addr_ready,
    output wire           io_axi_master_write_addr_valid,
    output wire [31:0]    io_axi_master_write_addr_bits_addr,
    output wire [2:0]     io_axi_master_write_addr_bits_prot,
    output wire [5:0]     io_axi_master_write_addr_bits_id,
    output wire [7:0]     io_axi_master_write_addr_bits_len,
    output wire [2:0]     io_axi_master_write_addr_bits_size,
    output wire [1:0]     io_axi_master_write_addr_bits_burst,
    output wire           io_axi_master_write_addr_bits_lock,
    output wire [3:0]     io_axi_master_write_addr_bits_cache,
    output wire [3:0]     io_axi_master_write_addr_bits_qos,
    output wire [3:0]     io_axi_master_write_addr_bits_region,
    input wire           io_axi_master_write_data_ready,
    output wire           io_axi_master_write_data_valid,
    output wire [127:0]   io_axi_master_write_data_bits_data,
    output wire           io_axi_master_write_data_bits_last,
    output wire [15:0]    io_axi_master_write_data_bits_strb,
    output wire           io_axi_master_write_resp_ready,
    input wire           io_axi_master_write_resp_valid,
    input wire [5:0]     io_axi_master_write_resp_bits_id,
    input wire [1:0]     io_axi_master_write_resp_bits_resp,
    input wire           io_axi_master_read_addr_ready,
    output wire           io_axi_master_read_addr_valid,
    output wire [31:0]    io_axi_master_read_addr_bits_addr,
    output wire [2:0]     io_axi_master_read_addr_bits_prot,
    output wire [5:0]     io_axi_master_read_addr_bits_id,
    output wire [7:0]     io_axi_master_read_addr_bits_len,
    output wire [2:0]     io_axi_master_read_addr_bits_size,
    output wire [1:0]     io_axi_master_read_addr_bits_burst,
    output wire           io_axi_master_read_addr_bits_lock,
    output wire [3:0]     io_axi_master_read_addr_bits_cache,
    output wire [3:0]     io_axi_master_read_addr_bits_qos,
    output wire [3:0]     io_axi_master_read_addr_bits_region,
    output wire           io_axi_master_read_data_ready,
    input wire           io_axi_master_read_data_valid,
    input wire [127:0]   io_axi_master_read_data_bits_data,
    input wire [5:0]     io_axi_master_read_data_bits_id,
    input wire [1:0]     io_axi_master_read_data_bits_resp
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
  assign external_to_fabric = {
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
  } = fabric_to_external;


  // extArbiter  |  三个主机依次为 LSU、调试和取指
  ExtArbiter extArbiter (
    .io_hosts_0_a_ready            (_extArbiter_io_hosts_0_a_ready),
    .io_hosts_0_a_valid            (_tlulRouter_io_tl_d_2_a_valid),
    .io_hosts_0_a_bits_opcode      (_tlulRouter_io_tl_d_2_a_bits_opcode),
    .io_hosts_0_a_bits_size        (_tlulRouter_io_tl_d_2_a_bits_size),
    .io_hosts_0_a_bits_source      (_tlulRouter_io_tl_d_2_a_bits_source),
    .io_hosts_0_a_bits_address     (_tlulRouter_io_tl_d_2_a_bits_address),
    .io_hosts_0_a_bits_mask        (_tlulRouter_io_tl_d_2_a_bits_mask),
    .io_hosts_0_a_bits_data        (_tlulRouter_io_tl_d_2_a_bits_data),
    .io_hosts_0_d_ready            (_tlulRouter_io_tl_d_2_d_ready),
    .io_hosts_0_d_valid            (_extArbiter_io_hosts_0_d_valid),
    .io_hosts_0_d_bits_opcode      (_extArbiter_io_hosts_0_d_bits_opcode),
    .io_hosts_0_d_bits_param       (_extArbiter_io_hosts_0_d_bits_param),
    .io_hosts_0_d_bits_size        (_extArbiter_io_hosts_0_d_bits_size),
    .io_hosts_0_d_bits_source      (_extArbiter_io_hosts_0_d_bits_source),
    .io_hosts_0_d_bits_sink        (_extArbiter_io_hosts_0_d_bits_sink),
    .io_hosts_0_d_bits_data        (_extArbiter_io_hosts_0_d_bits_data),
    .io_hosts_0_d_bits_error       (_extArbiter_io_hosts_0_d_bits_error),
    .io_hosts_1_a_ready            (_extArbiter_io_hosts_1_a_ready),
    .io_hosts_1_a_valid            (_dmRouter_io_tl_d_2_a_valid),
    .io_hosts_1_a_bits_opcode      (_dmRouter_io_tl_d_2_a_bits_opcode),
    .io_hosts_1_a_bits_param       (_dmRouter_io_tl_d_2_a_bits_param),
    .io_hosts_1_a_bits_size        (_dmRouter_io_tl_d_2_a_bits_size),
    .io_hosts_1_a_bits_source      (_dmRouter_io_tl_d_2_a_bits_source),
    .io_hosts_1_a_bits_address     (_dmRouter_io_tl_d_2_a_bits_address),
    .io_hosts_1_a_bits_mask        (_dmRouter_io_tl_d_2_a_bits_mask),
    .io_hosts_1_a_bits_data        (_dmRouter_io_tl_d_2_a_bits_data),
    .io_hosts_1_d_ready            (_dmRouter_io_tl_d_2_d_ready),
    .io_hosts_1_d_valid            (_extArbiter_io_hosts_1_d_valid),
    .io_hosts_1_d_bits_opcode      (_extArbiter_io_hosts_1_d_bits_opcode),
    .io_hosts_1_d_bits_param       (_extArbiter_io_hosts_1_d_bits_param),
    .io_hosts_1_d_bits_size        (_extArbiter_io_hosts_1_d_bits_size),
    .io_hosts_1_d_bits_source      (_extArbiter_io_hosts_1_d_bits_source),
    .io_hosts_1_d_bits_sink        (_extArbiter_io_hosts_1_d_bits_sink),
    .io_hosts_1_d_bits_data        (_extArbiter_io_hosts_1_d_bits_data),
    .io_hosts_1_d_bits_error       (_extArbiter_io_hosts_1_d_bits_error),
    .io_hosts_2_a_ready            (_extArbiter_io_hosts_2_a_ready),
    .io_hosts_2_a_valid            (_fetchRouter_io_tl_d_1_a_valid),
    .io_hosts_2_a_bits_source      (_fetchRouter_io_tl_d_1_a_bits_source),
    .io_hosts_2_a_bits_address     (_fetchRouter_io_tl_d_1_a_bits_address),
    .io_hosts_2_d_ready            (_fetchRouter_io_tl_d_1_d_ready),
    .io_hosts_2_d_valid            (_extArbiter_io_hosts_2_d_valid),
    .io_hosts_2_d_bits_opcode      (_extArbiter_io_hosts_2_d_bits_opcode),
    .io_hosts_2_d_bits_param       (_extArbiter_io_hosts_2_d_bits_param),
    .io_hosts_2_d_bits_size        (_extArbiter_io_hosts_2_d_bits_size),
    .io_hosts_2_d_bits_source      (_extArbiter_io_hosts_2_d_bits_source),
    .io_hosts_2_d_bits_sink        (_extArbiter_io_hosts_2_d_bits_sink),
    .io_hosts_2_d_bits_data        (_extArbiter_io_hosts_2_d_bits_data),
    .io_hosts_2_d_bits_error       (_extArbiter_io_hosts_2_d_bits_error),
    .io_out_a_ready                (_tlul2Axi_io_tl_a_ready),
    .io_out_a_valid                (_extArbiter_io_out_a_valid),
    .io_out_a_bits_opcode          (_extArbiter_io_out_a_bits_opcode),
    .io_out_a_bits_param           (_extArbiter_io_out_a_bits_param),
    .io_out_a_bits_size            (_extArbiter_io_out_a_bits_size),
    .io_out_a_bits_source          (_extArbiter_io_out_a_bits_source),
    .io_out_a_bits_address         (_extArbiter_io_out_a_bits_address),
    .io_out_a_bits_mask            (_extArbiter_io_out_a_bits_mask),
    .io_out_a_bits_data            (_extArbiter_io_out_a_bits_data),
    .io_out_a_bits_user_instr_type (_extArbiter_io_out_a_bits_user_instr_type),
    .io_out_d_ready                (_extArbiter_io_out_d_ready),
    .io_out_d_valid                (_tlul2Axi_io_tl_d_valid),
    .io_out_d_bits_opcode          (_tlul2Axi_io_tl_d_bits_opcode),
    .io_out_d_bits_param           (_tlul2Axi_io_tl_d_bits_param),
    .io_out_d_bits_size            (_tlul2Axi_io_tl_d_bits_size),
    .io_out_d_bits_source          (_tlul2Axi_io_tl_d_bits_source),
    .io_out_d_bits_sink            (_tlul2Axi_io_tl_d_bits_sink),
    .io_out_d_bits_data            (_tlul2Axi_io_tl_d_bits_data),
    .io_out_d_bits_error           (_tlul2Axi_io_tl_d_bits_error)
  );


  // tlul2Axi  |  片内请求转为对外 AXI 事务
  TLUL2Axi tlul2Axi (
    .clock                        (bus_clk),
    .reset                        (global_reset),
    .io_tl_a_ready                (_tlul2Axi_io_tl_a_ready),
    .io_tl_a_valid                (_extArbiter_io_out_a_valid),
    .io_tl_a_bits_opcode          (_extArbiter_io_out_a_bits_opcode),
    .io_tl_a_bits_param           (_extArbiter_io_out_a_bits_param),
    .io_tl_a_bits_size            (_extArbiter_io_out_a_bits_size),
    .io_tl_a_bits_source          (_extArbiter_io_out_a_bits_source),
    .io_tl_a_bits_address         (_extArbiter_io_out_a_bits_address),
    .io_tl_a_bits_mask            (_extArbiter_io_out_a_bits_mask),
    .io_tl_a_bits_data            (_extArbiter_io_out_a_bits_data),
    .io_tl_a_bits_user_instr_type (_extArbiter_io_out_a_bits_user_instr_type),
    .io_tl_d_ready                (_extArbiter_io_out_d_ready),
    .io_tl_d_valid                (_tlul2Axi_io_tl_d_valid),
    .io_tl_d_bits_opcode          (_tlul2Axi_io_tl_d_bits_opcode),
    .io_tl_d_bits_param           (_tlul2Axi_io_tl_d_bits_param),
    .io_tl_d_bits_size            (_tlul2Axi_io_tl_d_bits_size),
    .io_tl_d_bits_source          (_tlul2Axi_io_tl_d_bits_source),
    .io_tl_d_bits_sink            (_tlul2Axi_io_tl_d_bits_sink),
    .io_tl_d_bits_data            (_tlul2Axi_io_tl_d_bits_data),
    .io_tl_d_bits_error           (_tlul2Axi_io_tl_d_bits_error),
    .io_axi_write_addr_ready      (io_axi_master_write_addr_ready & axi_open),
    .io_axi_write_addr_valid      (_tlul2Axi_io_axi_write_addr_valid),
    .io_axi_write_addr_bits_addr  (io_axi_master_write_addr_bits_addr),
    .io_axi_write_addr_bits_prot  (io_axi_master_write_addr_bits_prot),
    .io_axi_write_addr_bits_id    (io_axi_master_write_addr_bits_id),
    .io_axi_write_addr_bits_len   (io_axi_master_write_addr_bits_len),
    .io_axi_write_addr_bits_size  (io_axi_master_write_addr_bits_size),
    .io_axi_write_addr_bits_burst (io_axi_master_write_addr_bits_burst),
    .io_axi_write_data_ready      (io_axi_master_write_data_ready & axi_open),
    .io_axi_write_data_valid      (_tlul2Axi_io_axi_write_data_valid),
    .io_axi_write_data_bits_data  (io_axi_master_write_data_bits_data),
    .io_axi_write_data_bits_last  (io_axi_master_write_data_bits_last),
    .io_axi_write_data_bits_strb  (io_axi_master_write_data_bits_strb),
    .io_axi_write_resp_ready      (_tlul2Axi_io_axi_write_resp_ready),
    .io_axi_write_resp_valid      (io_axi_master_write_resp_valid & axi_open),
    .io_axi_write_resp_bits_id    (io_axi_master_write_resp_bits_id),
    .io_axi_write_resp_bits_resp  (io_axi_master_write_resp_bits_resp),
    .io_axi_read_addr_ready       (io_axi_master_read_addr_ready & axi_open),
    .io_axi_read_addr_valid       (_tlul2Axi_io_axi_read_addr_valid),
    .io_axi_read_addr_bits_addr   (io_axi_master_read_addr_bits_addr),
    .io_axi_read_addr_bits_prot   (io_axi_master_read_addr_bits_prot),
    .io_axi_read_addr_bits_id     (io_axi_master_read_addr_bits_id),
    .io_axi_read_addr_bits_size   (io_axi_master_read_addr_bits_size),
    .io_axi_read_data_ready       (_tlul2Axi_io_axi_read_data_ready),
    .io_axi_read_data_valid       (io_axi_master_read_data_valid & axi_open),
    .io_axi_read_data_bits_data   (io_axi_master_read_data_bits_data),
    .io_axi_read_data_bits_id     (io_axi_master_read_data_bits_id),
    .io_axi_read_data_bits_resp   (io_axi_master_read_data_bits_resp)
  );
  assign io_axi_master_write_addr_valid = _tlul2Axi_io_axi_write_addr_valid & axi_open;
  assign io_axi_master_write_addr_bits_lock = 1'h0;
  assign io_axi_master_write_addr_bits_cache = 4'h0;
  assign io_axi_master_write_addr_bits_qos = 4'h0;
  assign io_axi_master_write_addr_bits_region = 4'h0;
  assign io_axi_master_write_data_valid = _tlul2Axi_io_axi_write_data_valid & axi_open;
  assign io_axi_master_write_resp_ready = _tlul2Axi_io_axi_write_resp_ready & axi_open;
  assign io_axi_master_read_addr_valid = _tlul2Axi_io_axi_read_addr_valid & axi_open;
  assign io_axi_master_read_addr_bits_len = 8'h0;
  assign io_axi_master_read_addr_bits_burst = 2'h1;
  assign io_axi_master_read_addr_bits_lock = 1'h0;
  assign io_axi_master_read_addr_bits_cache = 4'h0;
  assign io_axi_master_read_addr_bits_qos = 4'h0;
  assign io_axi_master_read_addr_bits_region = 4'h0;
  assign io_axi_master_read_data_ready = _tlul2Axi_io_axi_read_data_ready & axi_open;
endmodule
`default_nettype wire
