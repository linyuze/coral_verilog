// Coral M4 · TLUL2Axi
// 原始实现  hdl/chisel/src/bus/TLUL2Axi.scala
// 片内 A → 请求队列 ┬ 读地址 AR ──────────→ 读数据 R ┐
//                  └ 写地址 AW + 写数据 W → 写响应 B ┴ 轮询 → 片内 D
module TLUL2Axi (
  input  wire            clock,
  input  wire            reset,

  // tl_a
  output wire            io_tl_a_ready,
  input  wire            io_tl_a_valid,
  input  wire [2:0]      io_tl_a_bits_opcode,
  input  wire [2:0]      io_tl_a_bits_param,
  input  wire [3:0]      io_tl_a_bits_size,
  input  wire [5:0]      io_tl_a_bits_source,
  input  wire [31:0]     io_tl_a_bits_address,
  input  wire [15:0]     io_tl_a_bits_mask,
  input  wire [127:0]    io_tl_a_bits_data,
  input  wire [3:0]      io_tl_a_bits_user_instr_type,

  // tl_d
  input  wire            io_tl_d_ready,
  output wire            io_tl_d_valid,
  output wire [2:0]      io_tl_d_bits_opcode,
  output wire [2:0]      io_tl_d_bits_param,
  output wire [3:0]      io_tl_d_bits_size,
  output wire [5:0]      io_tl_d_bits_source,
  output wire            io_tl_d_bits_sink,
  output wire [127:0]    io_tl_d_bits_data,
  output wire            io_tl_d_bits_error,

  // axi_write
  input  wire            io_axi_write_addr_ready,
  output wire            io_axi_write_addr_valid,
  output wire [31:0]     io_axi_write_addr_bits_addr,
  output wire [2:0]      io_axi_write_addr_bits_prot,
  output wire [5:0]      io_axi_write_addr_bits_id,
  output wire [7:0]      io_axi_write_addr_bits_len,
  output wire [2:0]      io_axi_write_addr_bits_size,
  output wire [1:0]      io_axi_write_addr_bits_burst,
  input  wire            io_axi_write_data_ready,
  output wire            io_axi_write_data_valid,
  output wire [127:0]    io_axi_write_data_bits_data,
  output wire            io_axi_write_data_bits_last,
  output wire [15:0]     io_axi_write_data_bits_strb,

  // axi_write_resp
  output wire            io_axi_write_resp_ready,
  input  wire            io_axi_write_resp_valid,
  input  wire [5:0]      io_axi_write_resp_bits_id,
  input  wire [1:0]      io_axi_write_resp_bits_resp,

  // axi_read
  input  wire            io_axi_read_addr_ready,
  output wire            io_axi_read_addr_valid,
  output wire [31:0]     io_axi_read_addr_bits_addr,
  output wire [2:0]      io_axi_read_addr_bits_prot,
  output wire [5:0]      io_axi_read_addr_bits_id,
  output wire [2:0]      io_axi_read_addr_bits_size,
  output wire            io_axi_read_data_ready,
  input  wire            io_axi_read_data_valid,
  input  wire [127:0]    io_axi_read_data_bits_data,
  input  wire [5:0]      io_axi_read_data_bits_id,
  input  wire [1:0]      io_axi_read_data_bits_resp
);

  // ① A 队列吸收片内请求。取指类型 6 映射到 AXI PROT 的指令位。
  wire req_ready, req_valid;
  wire [2:0] req_bits_opcode;
  wire [3:0] req_bits_size, req_bits_user_instr_type;
  wire [5:0] req_bits_source;
  wire [31:0] req_bits_address;
  wire [15:0] req_bits_mask;
  wire [127:0] req_bits_data;
  wire [2:0] protection = {req_bits_user_instr_type == 4'd6, 2'b0};
  wire is_read = req_bits_opcode == 4;
  wire is_write = req_bits_opcode == 0 || req_bits_opcode == 1;
  wire read_request = req_valid && is_read;
  wire write_request = req_valid && is_write;
  wire read_space, write_space, aw_space, w_space;
  assign req_ready = (is_read && io_axi_read_addr_ready && read_space) ||
                     (is_write && aw_space && w_space && write_space);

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
    .io_deq_ready                (req_ready),
    .io_deq_valid                (req_valid),
    .io_deq_bits_opcode          (req_bits_opcode),
    .io_deq_bits_size            (req_bits_size),
    .io_deq_bits_source          (req_bits_source),
    .io_deq_bits_address         (req_bits_address),
    .io_deq_bits_mask            (req_bits_mask),
    .io_deq_bits_data            (req_bits_data),
    .io_deq_bits_user_instr_type (req_bits_user_instr_type)
  );

  // ② 读地址成交时同步保存访问宽度，直到对应 R 响应被选中。
  assign io_axi_read_addr_valid = read_request && read_space;
  assign io_axi_read_addr_bits_addr = req_bits_address;
  assign io_axi_read_addr_bits_id = req_bits_source;
  assign io_axi_read_addr_bits_size = req_bits_size[2:0];
  assign io_axi_read_addr_bits_prot = protection;

  wire read_pending, write_pending;
  wire [3:0] read_size, write_size;
  Queue8_TxInfo read_tx_info_q (
    .clock                       (clock),
    .reset                       (reset),
    .io_enq_ready                (read_space),
    .io_enq_valid                (read_request && io_axi_read_addr_ready),
    .io_enq_bits_size            (req_bits_size),
    .io_deq_ready                (io_axi_read_data_valid && io_axi_read_data_ready),
    .io_deq_valid                (read_pending),
    .io_deq_bits_size            (read_size)
  );


  // ③ AW、W 和访问宽度必须同时入队。各自的 valid 只看另外两个队列的空间。
  // 入队后 AW 与 W 独立出队，允许外部设备在不同周期接收它们。
  Queue8_TxInfo write_tx_info_q (
    .clock                       (clock),
    .reset                       (reset),
    .io_enq_ready                (write_space),
    .io_enq_valid                (write_request && aw_space && w_space),
    .io_enq_bits_size            (req_bits_size),
    .io_deq_ready                (io_axi_write_resp_valid && io_axi_write_resp_ready),
    .io_deq_valid                (write_pending),
    .io_deq_bits_size            (write_size)
  );

  Queue1_AxiAddress aw_q (
    .clock                       (clock),
    .reset                       (reset),
    .io_enq_ready                (aw_space),
    .io_enq_valid                (write_request && w_space && write_space),
    .io_enq_bits_addr            (req_bits_address),
    .io_enq_bits_prot            (protection),
    .io_enq_bits_id              (req_bits_source),
    .io_enq_bits_size            (req_bits_size[2:0]),
    .io_deq_ready                (io_axi_write_addr_ready),
    .io_deq_valid                (io_axi_write_addr_valid),
    .io_deq_bits_addr            (io_axi_write_addr_bits_addr),
    .io_deq_bits_prot            (io_axi_write_addr_bits_prot),
    .io_deq_bits_id              (io_axi_write_addr_bits_id),
    .io_deq_bits_len             (io_axi_write_addr_bits_len),
    .io_deq_bits_size            (io_axi_write_addr_bits_size),
    .io_deq_bits_burst           (io_axi_write_addr_bits_burst)
  );

  Queue1_AxiWriteData w_q (
    .clock                       (clock),
    .reset                       (reset),
    .io_enq_ready                (w_space),
    .io_enq_valid                (write_request && aw_space && write_space),
    .io_enq_bits_data            (req_bits_data),
    .io_enq_bits_strb            (req_bits_mask),
    .io_deq_ready                (io_axi_write_data_ready),
    .io_deq_valid                (io_axi_write_data_valid),
    .io_deq_bits_data            (io_axi_write_data_bits_data),
    .io_deq_bits_last            (io_axi_write_data_bits_last),
    .io_deq_bits_strb            (io_axi_write_data_bits_strb)
  );

  // ④ 按读写各自的返回顺序取出宽度。事务编号直接取自返回的 AXI ID。
  // 读写同时返回时轮询仲裁，D 队列负责下游阻塞。
  wire reply_ready, reply_valid, reply_bits_error;
  wire [2:0] reply_bits_opcode;
  wire [3:0] reply_bits_size;
  wire [5:0] reply_bits_source;
  wire [127:0] reply_bits_data;
  CoralNPURRArbiter_1 d_channel_arb (
    .clock                       (clock),
    .reset                       (reset),
    .io_in_0_ready               (io_axi_read_data_ready),
    .io_in_0_valid               (io_axi_read_data_valid && read_pending),
    .io_in_0_bits_size           (read_size),
    .io_in_0_bits_source         (io_axi_read_data_bits_id),
    .io_in_0_bits_data           (io_axi_read_data_bits_data),
    .io_in_0_bits_error          (|io_axi_read_data_bits_resp),
    .io_in_1_ready               (io_axi_write_resp_ready),
    .io_in_1_valid               (io_axi_write_resp_valid && write_pending),
    .io_in_1_bits_size           (write_size),
    .io_in_1_bits_source         (io_axi_write_resp_bits_id),
    .io_in_1_bits_error          (|io_axi_write_resp_bits_resp),
    .io_out_ready                (reply_ready),
    .io_out_valid                (reply_valid),
    .io_out_bits_opcode          (reply_bits_opcode),
    .io_out_bits_size            (reply_bits_size),
    .io_out_bits_source          (reply_bits_source),
    .io_out_bits_data            (reply_bits_data),
    .io_out_bits_error           (reply_bits_error)
  );

  Queue2_TileLink_D_ChannelBase io_tl_d_q (
    .clock                       (clock),
    .reset                       (reset),
    .io_enq_ready                (reply_ready),
    .io_enq_valid                (reply_valid),
    .io_enq_bits_opcode          (reply_bits_opcode),
    .io_enq_bits_size            (reply_bits_size),
    .io_enq_bits_source          (reply_bits_source),
    .io_enq_bits_data            (reply_bits_data),
    .io_enq_bits_error           (reply_bits_error),
    .io_deq_ready                (io_tl_d_ready),
    .io_deq_valid                (io_tl_d_valid),
    .io_deq_bits_opcode          (io_tl_d_bits_opcode),
    .io_deq_bits_param           (io_tl_d_bits_param),
    .io_deq_bits_size            (io_tl_d_bits_size),
    .io_deq_bits_source          (io_tl_d_bits_source),
    .io_deq_bits_sink            (io_tl_d_bits_sink),
    .io_deq_bits_data            (io_tl_d_bits_data),
    .io_deq_bits_error           (io_tl_d_bits_error)
  );
endmodule
