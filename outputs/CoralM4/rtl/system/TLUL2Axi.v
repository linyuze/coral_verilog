// 片内请求转为对外 AXI 事务。独立处理读地址与读响应、写地址与写数据及写响应。
// 原始实现  hdl/chisel/src/bus/TLUL2Axi.scala
// 直接子实例  7 个，按下方实例名查找
// CoralNPU M4 | TLUL2Axi | Chisel
module TLUL2Axi(
  input          clock,
                 reset,
  output         io_tl_a_ready,
  input          io_tl_a_valid,
  input  [2:0]   io_tl_a_bits_opcode,
                 io_tl_a_bits_param,
  input  [3:0]   io_tl_a_bits_size,
  input  [5:0]   io_tl_a_bits_source,
  input  [31:0]  io_tl_a_bits_address,
  input  [15:0]  io_tl_a_bits_mask,
  input  [127:0] io_tl_a_bits_data,
  input  [3:0]   io_tl_a_bits_user_instr_type,
  input          io_tl_d_ready,
  output         io_tl_d_valid,
  output [2:0]   io_tl_d_bits_opcode,
                 io_tl_d_bits_param,
  output [3:0]   io_tl_d_bits_size,
  output [5:0]   io_tl_d_bits_source,
  output         io_tl_d_bits_sink,
  output [127:0] io_tl_d_bits_data,
  output         io_tl_d_bits_error,
  input          io_axi_write_addr_ready,
  output         io_axi_write_addr_valid,
  output [31:0]  io_axi_write_addr_bits_addr,
  output [2:0]   io_axi_write_addr_bits_prot,
  output [5:0]   io_axi_write_addr_bits_id,
  output [7:0]   io_axi_write_addr_bits_len,
  output [2:0]   io_axi_write_addr_bits_size,
  output [1:0]   io_axi_write_addr_bits_burst,
  input          io_axi_write_data_ready,
  output         io_axi_write_data_valid,
  output [127:0] io_axi_write_data_bits_data,
  output         io_axi_write_data_bits_last,
  output [15:0]  io_axi_write_data_bits_strb,
  output         io_axi_write_resp_ready,
  input          io_axi_write_resp_valid,
  input  [5:0]   io_axi_write_resp_bits_id,
  input  [1:0]   io_axi_write_resp_bits_resp,
  input          io_axi_read_addr_ready,
  output         io_axi_read_addr_valid,
  output [31:0]  io_axi_read_addr_bits_addr,
  output [2:0]   io_axi_read_addr_bits_prot,
  output [5:0]   io_axi_read_addr_bits_id,
  output [2:0]   io_axi_read_addr_bits_size,
  output         io_axi_read_data_ready,
  input          io_axi_read_data_valid,
  input  [127:0] io_axi_read_data_bits_data,
  input  [5:0]   io_axi_read_data_bits_id,
  input  [1:0]   io_axi_read_data_bits_resp
);

  wire         _w_q_io_enq_ready;
  wire         _aw_q_io_enq_ready;
  wire         _write_tx_info_q_io_enq_ready;
  wire         _write_tx_info_q_io_deq_valid;
  wire [3:0]   _write_tx_info_q_io_deq_bits_size;
  wire         _read_tx_info_q_io_enq_ready;
  wire         _read_tx_info_q_io_deq_valid;
  wire [3:0]   _read_tx_info_q_io_deq_bits_size;
  wire         _io_tl_d_q_io_enq_ready;
  wire         _d_channel_arb_io_in_0_ready;
  wire         _d_channel_arb_io_in_1_ready;
  wire         _d_channel_arb_io_out_valid;
  wire [2:0]   _d_channel_arb_io_out_bits_opcode;
  wire [3:0]   _d_channel_arb_io_out_bits_size;
  wire [5:0]   _d_channel_arb_io_out_bits_source;
  wire [127:0] _d_channel_arb_io_out_bits_data;
  wire         _d_channel_arb_io_out_bits_error;
  wire         _tl_a_q_io_deq_valid;
  wire [2:0]   _tl_a_q_io_deq_bits_opcode;
  wire [3:0]   _tl_a_q_io_deq_bits_size;
  wire [5:0]   _tl_a_q_io_deq_bits_source;
  wire [31:0]  _tl_a_q_io_deq_bits_address;
  wire [15:0]  _tl_a_q_io_deq_bits_mask;
  wire [127:0] _tl_a_q_io_deq_bits_data;
  wire [3:0]   _tl_a_q_io_deq_bits_user_instr_type;
  wire         is_get = _tl_a_q_io_deq_bits_opcode == 3'h4;
  wire         is_put =
    _tl_a_q_io_deq_bits_opcode == 3'h0 | _tl_a_q_io_deq_bits_opcode == 3'h1;
  wire [2:0]   a_prot = {_tl_a_q_io_deq_bits_user_instr_type == 4'h6, 2'h0};
  wire         _write_tx_info_q_io_enq_valid_T = _tl_a_q_io_deq_valid & is_put;
  wire         _read_tx_info_q_io_enq_valid_T = _tl_a_q_io_deq_valid & is_get;
  Queue2_TileLink_A_ChannelBase tl_a_q (
    .clock                       (clock),
    .reset                       (reset),
    .io_enq_ready                (io_tl_a_ready),
    .io_enq_valid                (io_tl_a_valid),
    .io_enq_bits_opcode          (io_tl_a_bits_opcode),
    .io_enq_bits_param           (io_tl_a_bits_param),
    .io_enq_bits_size            (io_tl_a_bits_size),
    .io_enq_bits_source          (io_tl_a_bits_source),
    .io_enq_bits_address         (io_tl_a_bits_address),
    .io_enq_bits_mask            (io_tl_a_bits_mask),
    .io_enq_bits_data            (io_tl_a_bits_data),
    .io_enq_bits_user_instr_type (io_tl_a_bits_user_instr_type),
    .io_deq_ready
      (is_get & io_axi_read_addr_ready & _read_tx_info_q_io_enq_ready | is_put
       & _aw_q_io_enq_ready & _w_q_io_enq_ready & _write_tx_info_q_io_enq_ready),
    .io_deq_valid                (_tl_a_q_io_deq_valid),
    .io_deq_bits_opcode          (_tl_a_q_io_deq_bits_opcode),
    .io_deq_bits_size            (_tl_a_q_io_deq_bits_size),
    .io_deq_bits_source          (_tl_a_q_io_deq_bits_source),
    .io_deq_bits_address         (_tl_a_q_io_deq_bits_address),
    .io_deq_bits_mask            (_tl_a_q_io_deq_bits_mask),
    .io_deq_bits_data            (_tl_a_q_io_deq_bits_data),
    .io_deq_bits_user_instr_type (_tl_a_q_io_deq_bits_user_instr_type)
  );
  CoralNPURRArbiter_1 d_channel_arb (
    .clock               (clock),
    .reset               (reset),
    .io_in_0_ready       (_d_channel_arb_io_in_0_ready),
    .io_in_0_valid       (io_axi_read_data_valid & _read_tx_info_q_io_deq_valid),
    .io_in_0_bits_size   (_read_tx_info_q_io_deq_bits_size),
    .io_in_0_bits_source (io_axi_read_data_bits_id),
    .io_in_0_bits_data   (io_axi_read_data_bits_data),
    .io_in_0_bits_error  (|io_axi_read_data_bits_resp),
    .io_in_1_ready       (_d_channel_arb_io_in_1_ready),
    .io_in_1_valid       (io_axi_write_resp_valid & _write_tx_info_q_io_deq_valid),
    .io_in_1_bits_size   (_write_tx_info_q_io_deq_bits_size),
    .io_in_1_bits_source (io_axi_write_resp_bits_id),
    .io_in_1_bits_error  (|io_axi_write_resp_bits_resp),
    .io_out_ready        (_io_tl_d_q_io_enq_ready),
    .io_out_valid        (_d_channel_arb_io_out_valid),
    .io_out_bits_opcode  (_d_channel_arb_io_out_bits_opcode),
    .io_out_bits_size    (_d_channel_arb_io_out_bits_size),
    .io_out_bits_source  (_d_channel_arb_io_out_bits_source),
    .io_out_bits_data    (_d_channel_arb_io_out_bits_data),
    .io_out_bits_error   (_d_channel_arb_io_out_bits_error)
  );
  Queue2_TileLink_D_ChannelBase io_tl_d_q (
    .clock              (clock),
    .reset              (reset),
    .io_enq_ready       (_io_tl_d_q_io_enq_ready),
    .io_enq_valid       (_d_channel_arb_io_out_valid),
    .io_enq_bits_opcode (_d_channel_arb_io_out_bits_opcode),
    .io_enq_bits_size   (_d_channel_arb_io_out_bits_size),
    .io_enq_bits_source (_d_channel_arb_io_out_bits_source),
    .io_enq_bits_data   (_d_channel_arb_io_out_bits_data),
    .io_enq_bits_error  (_d_channel_arb_io_out_bits_error),
    .io_deq_ready       (io_tl_d_ready),
    .io_deq_valid       (io_tl_d_valid),
    .io_deq_bits_opcode (io_tl_d_bits_opcode),
    .io_deq_bits_param  (io_tl_d_bits_param),
    .io_deq_bits_size   (io_tl_d_bits_size),
    .io_deq_bits_source (io_tl_d_bits_source),
    .io_deq_bits_sink   (io_tl_d_bits_sink),
    .io_deq_bits_data   (io_tl_d_bits_data),
    .io_deq_bits_error  (io_tl_d_bits_error)
  );
  Queue8_TxInfo read_tx_info_q (
    .clock            (clock),
    .reset            (reset),
    .io_enq_ready     (_read_tx_info_q_io_enq_ready),
    .io_enq_valid     (_read_tx_info_q_io_enq_valid_T & io_axi_read_addr_ready),
    .io_enq_bits_size (_tl_a_q_io_deq_bits_size),
    .io_deq_ready     (io_axi_read_data_valid & _d_channel_arb_io_in_0_ready),
    .io_deq_valid     (_read_tx_info_q_io_deq_valid),
    .io_deq_bits_size (_read_tx_info_q_io_deq_bits_size)
  );
  Queue8_TxInfo write_tx_info_q (
    .clock            (clock),
    .reset            (reset),
    .io_enq_ready     (_write_tx_info_q_io_enq_ready),
    .io_enq_valid
      (_write_tx_info_q_io_enq_valid_T & _aw_q_io_enq_ready & _w_q_io_enq_ready),
    .io_enq_bits_size (_tl_a_q_io_deq_bits_size),
    .io_deq_ready     (_d_channel_arb_io_in_1_ready & io_axi_write_resp_valid),
    .io_deq_valid     (_write_tx_info_q_io_deq_valid),
    .io_deq_bits_size (_write_tx_info_q_io_deq_bits_size)
  );
  Queue1_AxiAddress aw_q (
    .clock             (clock),
    .reset             (reset),
    .io_enq_ready      (_aw_q_io_enq_ready),
    .io_enq_valid
      (_write_tx_info_q_io_enq_valid_T & _w_q_io_enq_ready
       & _write_tx_info_q_io_enq_ready),
    .io_enq_bits_addr  (_tl_a_q_io_deq_bits_address),
    .io_enq_bits_prot  (a_prot),
    .io_enq_bits_id    (_tl_a_q_io_deq_bits_source),
    .io_enq_bits_size  (_tl_a_q_io_deq_bits_size[2:0]),
    .io_deq_ready      (io_axi_write_addr_ready),
    .io_deq_valid      (io_axi_write_addr_valid),
    .io_deq_bits_addr  (io_axi_write_addr_bits_addr),
    .io_deq_bits_prot  (io_axi_write_addr_bits_prot),
    .io_deq_bits_id    (io_axi_write_addr_bits_id),
    .io_deq_bits_len   (io_axi_write_addr_bits_len),
    .io_deq_bits_size  (io_axi_write_addr_bits_size),
    .io_deq_bits_burst (io_axi_write_addr_bits_burst)
  );
  Queue1_AxiWriteData w_q (
    .clock            (clock),
    .reset            (reset),
    .io_enq_ready     (_w_q_io_enq_ready),
    .io_enq_valid
      (_write_tx_info_q_io_enq_valid_T & _aw_q_io_enq_ready
       & _write_tx_info_q_io_enq_ready),
    .io_enq_bits_data (_tl_a_q_io_deq_bits_data),
    .io_enq_bits_strb (_tl_a_q_io_deq_bits_mask),
    .io_deq_ready     (io_axi_write_data_ready),
    .io_deq_valid     (io_axi_write_data_valid),
    .io_deq_bits_data (io_axi_write_data_bits_data),
    .io_deq_bits_last (io_axi_write_data_bits_last),
    .io_deq_bits_strb (io_axi_write_data_bits_strb)
  );
  assign io_axi_write_resp_ready = _d_channel_arb_io_in_1_ready;
  assign io_axi_read_addr_valid =
    _read_tx_info_q_io_enq_valid_T & _read_tx_info_q_io_enq_ready;
  assign io_axi_read_addr_bits_addr = _tl_a_q_io_deq_bits_address;
  assign io_axi_read_addr_bits_prot = a_prot;
  assign io_axi_read_addr_bits_id = _tl_a_q_io_deq_bits_source;
  assign io_axi_read_addr_bits_size = _tl_a_q_io_deq_bits_size[2:0];
  assign io_axi_read_data_ready = _d_channel_arb_io_in_0_ready;
endmodule
