// 原始实现  hdl/chisel/src/coralnpu/CoreAxi.scala
// 直接子实例  CoralNPURRArbiter ×1   Queue1_UInt1 ×1   DebugModule ×1
// Derived from Google CoralNPU · Apache-2.0 · modified for hierarchical Verilog
// 02   调试 · 轮询外部与 CSR 请求，单项队列记录响应归属
`default_nettype none
module M4Debug(
    input wire [147:0]   fabric_to_debug,
    input wire [97:0]    core_to_debug,
    output wire [37:0]    debug_to_control,
    output wire [144:0]   debug_to_core,
    output wire [193:0]   debug_to_fabric,
    input wire [69:0]    control_to_debug,
    input wire           debug_mode,
    output wire           halt_request,
    input wire           bus_clk,
    input wire           global_reset,
    output wire           io_dm_req_ready,
    input wire           io_dm_req_valid,
    input wire [31:0]    io_dm_req_bits_address,
    input wire [31:0]    io_dm_req_bits_data,
    input wire [1:0]     io_dm_req_bits_op,
    input wire           io_dm_rsp_ready,
    output wire           io_dm_rsp_valid,
    output wire [31:0]    io_dm_rsp_bits_data,
    output wire [1:0]     io_dm_rsp_bits_op
);
  wire           dm_io_ext_rsp_ready;
  wire           _dmRouter_io_tl_h_a_ready;
  wire           _dmRouter_io_tl_h_d_valid;
  wire [2:0]     _dmRouter_io_tl_h_d_bits_opcode;
  wire [2:0]     _dmRouter_io_tl_h_d_bits_param;
  wire [3:0]     _dmRouter_io_tl_h_d_bits_size;
  wire [5:0]     _dmRouter_io_tl_h_d_bits_source;
  wire           _dmRouter_io_tl_h_d_bits_sink;
  wire [127:0]   _dmRouter_io_tl_h_d_bits_data;
  wire           _dmRouter_io_tl_h_d_bits_error;
  wire           _core_io_dm_csr_rd_valid;
  wire [31:0]    _core_io_dm_csr_rd_bits;
  wire           _core_io_dm_scalar_rd_ready;
  wire [31:0]    _core_io_dm_scalar_rs_data;
  wire [22:0]    _core_io_dm_float_rs_data_mantissa;
  wire [7:0]     _core_io_dm_float_rs_data_exponent;
  wire           _core_io_dm_float_rs_data_sign;
  wire           _inflight_io_enq_ready;
  wire           _inflight_io_deq_valid;
  wire           _inflight_io_deq_bits;
  wire           _dmReqArbiter_io_in_0_ready;
  wire           _dmReqArbiter_io_in_1_ready;
  wire           _dmReqArbiter_io_out_valid;
  wire [31:0]    _dmReqArbiter_io_out_bits_address;
  wire [31:0]    _dmReqArbiter_io_out_bits_data;
  wire [1:0]     _dmReqArbiter_io_out_bits_op;
  wire           _dmReqArbiter_io_chosen;
  wire           _dm_io_ext_req_ready;
  wire           _dm_io_ext_rsp_valid;
  wire [31:0]    _dm_io_ext_rsp_bits_data;
  wire [1:0]     _dm_io_ext_rsp_bits_op;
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
  wire           _dm_io_tlul_a_valid;
  wire [2:0]     _dm_io_tlul_a_bits_opcode;
  wire [2:0]     _dm_io_tlul_a_bits_param;
  wire [3:0]     _dm_io_tlul_a_bits_size;
  wire [5:0]     _dm_io_tlul_a_bits_source;
  wire [31:0]    _dm_io_tlul_a_bits_address;
  wire [15:0]    _dm_io_tlul_a_bits_mask;
  wire [127:0]   _dm_io_tlul_a_bits_data;
  wire           _dm_io_tlul_d_ready;
  wire           _dm_io_resumereq_0;
  wire           _dm_io_ndmreset;
  wire           _csr_io_debug_req_valid;
  wire [31:0]    _csr_io_debug_req_bits_address;
  wire [31:0]    _csr_io_debug_req_bits_data;
  wire [1:0]     _csr_io_debug_req_bits_op;
  wire           _csr_io_debug_rsp_ready;
  wire           dm_open;
  wire           was_debugging;
  wire           response_pending;

  // fabric → debug，从高位到低位
  assign {
      _dmRouter_io_tl_h_a_ready,
      _dmRouter_io_tl_h_d_valid,
      _dmRouter_io_tl_h_d_bits_opcode,
      _dmRouter_io_tl_h_d_bits_param,
      _dmRouter_io_tl_h_d_bits_size,
      _dmRouter_io_tl_h_d_bits_source,
      _dmRouter_io_tl_h_d_bits_sink,
      _dmRouter_io_tl_h_d_bits_data,
      _dmRouter_io_tl_h_d_bits_error
  } = fabric_to_debug;

  // core → debug，从高位到低位
  assign {
      _core_io_dm_csr_rd_valid,
      _core_io_dm_csr_rd_bits,
      _core_io_dm_scalar_rd_ready,
      _core_io_dm_scalar_rs_data,
      _core_io_dm_float_rs_data_mantissa,
      _core_io_dm_float_rs_data_exponent,
      _core_io_dm_float_rs_data_sign
  } = core_to_debug;

  // debug → control，从高位到低位
  assign debug_to_control = {
      _inflight_io_deq_bits,
      _dmReqArbiter_io_in_1_ready,
      _dm_io_ext_rsp_bits_data,
      _dm_io_ext_rsp_bits_op,
      _dm_io_ndmreset,
      response_pending
  };

  // debug → core，从高位到低位
  assign debug_to_core = {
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
  };

  // debug → fabric，从高位到低位
  assign debug_to_fabric = {
      _dm_io_tlul_a_valid,
      _dm_io_tlul_a_bits_opcode,
      _dm_io_tlul_a_bits_param,
      _dm_io_tlul_a_bits_size,
      _dm_io_tlul_a_bits_source,
      _dm_io_tlul_a_bits_address,
      _dm_io_tlul_a_bits_mask,
      _dm_io_tlul_a_bits_data,
      _dm_io_tlul_d_ready
  };

  // control → debug，从高位到低位
  assign {
      _csr_io_debug_req_valid,
      _csr_io_debug_req_bits_address,
      _csr_io_debug_req_bits_data,
      _csr_io_debug_req_bits_op,
      _csr_io_debug_rsp_ready,
      dm_open,
      was_debugging
  } = control_to_debug;

  CoralNPURRArbiter dmReqArbiter (
    .clock                (bus_clk),
    .reset                (global_reset),
    .io_in_0_ready        (_dmReqArbiter_io_in_0_ready),
    .io_in_0_valid        (io_dm_req_valid & dm_open),
    .io_in_0_bits_address (io_dm_req_bits_address),
    .io_in_0_bits_data    (io_dm_req_bits_data),
    .io_in_0_bits_op      (io_dm_req_bits_op),
    .io_in_1_ready        (_dmReqArbiter_io_in_1_ready),
    .io_in_1_valid        (_csr_io_debug_req_valid & dm_open),
    .io_in_1_bits_address (_csr_io_debug_req_bits_address),
    .io_in_1_bits_data    (_csr_io_debug_req_bits_data),
    .io_in_1_bits_op      (_csr_io_debug_req_bits_op),
    .io_out_ready         (_dm_io_ext_req_ready & _inflight_io_enq_ready),
    .io_out_valid         (_dmReqArbiter_io_out_valid),
    .io_out_bits_address  (_dmReqArbiter_io_out_bits_address),
    .io_out_bits_data     (_dmReqArbiter_io_out_bits_data),
    .io_out_bits_op       (_dmReqArbiter_io_out_bits_op),
    .io_chosen            (_dmReqArbiter_io_chosen)
  );

  Queue1_UInt1 inflight (
    .clock        (bus_clk),
    .reset        (global_reset),
    .io_enq_ready (_inflight_io_enq_ready),
    .io_enq_valid (_dmReqArbiter_io_out_valid & _dm_io_ext_req_ready),
    .io_enq_bits  (_dmReqArbiter_io_chosen),
    .io_deq_ready (dm_io_ext_rsp_ready & _dm_io_ext_rsp_valid),
    .io_deq_valid (_inflight_io_deq_valid),
    .io_deq_bits  (_inflight_io_deq_bits)
  );

  DebugModule dm (
    .clock                     (bus_clk),
    .reset                     (global_reset),
    .io_ext_req_ready          (_dm_io_ext_req_ready),
    .io_ext_req_valid          (_dmReqArbiter_io_out_valid & _inflight_io_enq_ready),
    .io_ext_req_bits_address   (_dmReqArbiter_io_out_bits_address),
    .io_ext_req_bits_data      (_dmReqArbiter_io_out_bits_data),
    .io_ext_req_bits_op        (_dmReqArbiter_io_out_bits_op),
    .io_ext_rsp_ready          (dm_io_ext_rsp_ready),
    .io_ext_rsp_valid          (_dm_io_ext_rsp_valid),
    .io_ext_rsp_bits_data      (_dm_io_ext_rsp_bits_data),
    .io_ext_rsp_bits_op        (_dm_io_ext_rsp_bits_op),
    .io_csr_valid              (_dm_io_csr_valid),
    .io_csr_bits_addr          (_dm_io_csr_bits_addr),
    .io_csr_bits_index         (_dm_io_csr_bits_index),
    .io_csr_bits_rs1           (_dm_io_csr_bits_rs1),
    .io_csr_bits_op            (_dm_io_csr_bits_op),
    .io_csr_rs1                (_dm_io_csr_rs1),
    .io_csr_rd_valid           (_core_io_dm_csr_rd_valid),
    .io_csr_rd_bits            (_core_io_dm_csr_rd_bits),
    .io_scalar_rd_ready        (_core_io_dm_scalar_rd_ready),
    .io_scalar_rd_valid        (_dm_io_scalar_rd_valid),
    .io_scalar_rd_bits_addr    (_dm_io_scalar_rd_bits_addr),
    .io_scalar_rd_bits_data    (_dm_io_scalar_rd_bits_data),
    .io_scalar_rs_idx          (_dm_io_scalar_rs_idx),
    .io_scalar_rs_data         (_core_io_dm_scalar_rs_data),
    .io_float_rd_valid         (_dm_io_float_rd_valid),
    .io_float_rd_addr          (_dm_io_float_rd_addr),
    .io_float_rd_data_mantissa (_dm_io_float_rd_data_mantissa),
    .io_float_rd_data_exponent (_dm_io_float_rd_data_exponent),
    .io_float_rd_data_sign     (_dm_io_float_rd_data_sign),
    .io_float_rs_valid         (_dm_io_float_rs_valid),
    .io_float_rs_addr          (_dm_io_float_rs_addr),
    .io_float_rs_data_mantissa (_core_io_dm_float_rs_data_mantissa),
    .io_float_rs_data_exponent (_core_io_dm_float_rs_data_exponent),
    .io_float_rs_data_sign     (_core_io_dm_float_rs_data_sign),
    .io_tlul_a_ready           (_dmRouter_io_tl_h_a_ready),
    .io_tlul_a_valid           (_dm_io_tlul_a_valid),
    .io_tlul_a_bits_opcode     (_dm_io_tlul_a_bits_opcode),
    .io_tlul_a_bits_param      (_dm_io_tlul_a_bits_param),
    .io_tlul_a_bits_size       (_dm_io_tlul_a_bits_size),
    .io_tlul_a_bits_source     (_dm_io_tlul_a_bits_source),
    .io_tlul_a_bits_address    (_dm_io_tlul_a_bits_address),
    .io_tlul_a_bits_mask       (_dm_io_tlul_a_bits_mask),
    .io_tlul_a_bits_data       (_dm_io_tlul_a_bits_data),
    .io_tlul_d_ready           (_dm_io_tlul_d_ready),
    .io_tlul_d_valid           (_dmRouter_io_tl_h_d_valid),
    .io_tlul_d_bits_opcode     (_dmRouter_io_tl_h_d_bits_opcode),
    .io_tlul_d_bits_param      (_dmRouter_io_tl_h_d_bits_param),
    .io_tlul_d_bits_size       (_dmRouter_io_tl_h_d_bits_size),
    .io_tlul_d_bits_source     (_dmRouter_io_tl_h_d_bits_source),
    .io_tlul_d_bits_sink       (_dmRouter_io_tl_h_d_bits_sink),
    .io_tlul_d_bits_data       (_dmRouter_io_tl_h_d_bits_data),
    .io_tlul_d_bits_error      (_dmRouter_io_tl_h_d_bits_error),
    .io_haltreq_0              (halt_request),
    .io_resumereq_0            (_dm_io_resumereq_0),
    .io_resumeack_0            (~debug_mode & was_debugging),
    .io_ndmreset               (_dm_io_ndmreset),
    .io_halted_0               (debug_mode),
    .io_running_0              (~debug_mode),
    .io_havereset_0            (1'h0)
  );
  // 响应只交给记录的发起人。位 0 选外部，位 1 选 CSR。
  assign response_pending = _dm_io_ext_rsp_valid & _inflight_io_deq_valid;
  assign dm_io_ext_rsp_ready = _inflight_io_deq_valid &
      (_inflight_io_deq_bits ? _csr_io_debug_rsp_ready : io_dm_rsp_ready);

  assign io_dm_req_ready = _dmReqArbiter_io_in_0_ready & dm_open;
  assign io_dm_rsp_valid = response_pending & ~_inflight_io_deq_bits;
  assign io_dm_rsp_bits_data = _dm_io_ext_rsp_bits_data;
  assign io_dm_rsp_bits_op = _dm_io_ext_rsp_bits_op;
endmodule
`default_nettype wire
