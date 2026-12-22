// Coral M4 · TLUL2Axi
// 原始实现  hdl/chisel/src/bus/TLUL2Axi.scala
// 片内 A → 请求队列 ┬ 读地址 AR ──────────→ 读数据 R ┐
//                  └ 写地址 AW + 写数据 W → 写响应 B ┴ 轮询 → 片内 D
module TLUL2Axi (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // tl_a
  output wire            io_tl_a_ready_o,  // 输出 tl a 就绪
  input  wire            io_tl_a_valid_i,  // 输入 tl a 有效
  input  wire [2:0]      io_tl_a_bits_opcode_i,  // 输入 tl a 位域 操作码
  input  wire [2:0]      io_tl_a_bits_param_i,  // 输入 tl a 位域 param
  input  wire [3:0]      io_tl_a_bits_size_i,  // 输入 tl a 位域 长度
  input  wire [5:0]      io_tl_a_bits_source_i,  // 输入 tl a 位域 源
  input  wire [31:0]     io_tl_a_bits_address_i,  // 输入 tl a 位域 地址
  input  wire [15:0]     io_tl_a_bits_mask_i,  // 输入 tl a 位域 掩码
  input  wire [127:0]    io_tl_a_bits_data_i,  // 输入 tl a 位域 数据
  input  wire [3:0]      io_tl_a_bits_user_instr_type_i,  // 输入 tl a 位域 user instr type

  // tl_d
  input  wire            io_tl_d_ready_i,  // 输入 tl d 就绪
  output wire            io_tl_d_valid_o,  // 输出 tl d 有效
  output wire [2:0]      io_tl_d_bits_opcode_o,  // 输出 tl d 位域 操作码
  output wire [2:0]      io_tl_d_bits_param_o,  // 输出 tl d 位域 param
  output wire [3:0]      io_tl_d_bits_size_o,  // 输出 tl d 位域 长度
  output wire [5:0]      io_tl_d_bits_source_o,  // 输出 tl d 位域 源
  output wire            io_tl_d_bits_sink_o,  // 输出 tl d 位域 sink
  output wire [127:0]    io_tl_d_bits_data_o,  // 输出 tl d 位域 数据
  output wire            io_tl_d_bits_error_o,  // 输出 tl d 位域 错误

  // axi_write
  input  wire            io_axi_write_addr_ready_i,  // 输入 AXI 总线 写 地址 就绪
  output wire            io_axi_write_addr_valid_o,  // 输出 AXI 总线 写 地址 有效
  output wire [31:0]     io_axi_write_addr_bits_addr_o,  // 输出 AXI 总线 写 地址 位域 地址
  output wire [2:0]      io_axi_write_addr_bits_prot_o,  // 输出 AXI 总线 写 地址 位域 保护属性
  output wire [5:0]      io_axi_write_addr_bits_id_o,  // 输出 AXI 总线 写 地址 位域 编号
  output wire [7:0]      io_axi_write_addr_bits_len_o,  // 输出 AXI 总线 写 地址 位域 长度
  output wire [2:0]      io_axi_write_addr_bits_size_o,  // 输出 AXI 总线 写 地址 位域 长度
  output wire [1:0]      io_axi_write_addr_bits_burst_o,  // 输出 AXI 总线 写 地址 位域 突发类型
  input  wire            io_axi_write_data_ready_i,  // 输入 AXI 总线 写 数据 就绪
  output wire            io_axi_write_data_valid_o,  // 输出 AXI 总线 写 数据 有效
  output wire [127:0]    io_axi_write_data_bits_data_o,  // 输出 AXI 总线 写 数据 位域 数据
  output wire            io_axi_write_data_bits_last_o,  // 输出 AXI 总线 写 数据 位域 末拍
  output wire [15:0]     io_axi_write_data_bits_strb_o,  // 输出 AXI 总线 写 数据 位域 字节选通

  // axi_write_resp
  output wire            io_axi_write_resp_ready_o,  // 输出 AXI 总线 写 响应 就绪
  input  wire            io_axi_write_resp_valid_i,  // 输入 AXI 总线 写 响应 有效
  input  wire [5:0]      io_axi_write_resp_bits_id_i,  // 输入 AXI 总线 写 响应 位域 编号
  input  wire [1:0]      io_axi_write_resp_bits_resp_i,  // 输入 AXI 总线 写 响应 位域 响应

  // axi_read
  input  wire            io_axi_read_addr_ready_i,  // 输入 AXI 总线 读 地址 就绪
  output wire            io_axi_read_addr_valid_o,  // 输出 AXI 总线 读 地址 有效
  output wire [31:0]     io_axi_read_addr_bits_addr_o,  // 输出 AXI 总线 读 地址 位域 地址
  output wire [2:0]      io_axi_read_addr_bits_prot_o,  // 输出 AXI 总线 读 地址 位域 保护属性
  output wire [5:0]      io_axi_read_addr_bits_id_o,  // 输出 AXI 总线 读 地址 位域 编号
  output wire [2:0]      io_axi_read_addr_bits_size_o,  // 输出 AXI 总线 读 地址 位域 长度
  output wire            io_axi_read_data_ready_o,  // 输出 AXI 总线 读 数据 就绪
  input  wire            io_axi_read_data_valid_i,  // 输入 AXI 总线 读 数据 有效
  input  wire [127:0]    io_axi_read_data_bits_data_i,  // 输入 AXI 总线 读 数据 位域 数据
  input  wire [5:0]      io_axi_read_data_bits_id_i,  // 输入 AXI 总线 读 数据 位域 编号
  input  wire [1:0]      io_axi_read_data_bits_resp_i  // 输入 AXI 总线 读 数据 位域 响应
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
  assign req_ready = (is_read && io_axi_read_addr_ready_i && read_space) ||
                     (is_write && aw_space && w_space && write_space);

  Queue2_TileLink_A_ChannelBase tl_a_q (
    .clock_i                       (clock_i),
    .reset_i                       (reset_i),
    .io_enq_ready_o                (io_tl_a_ready_o),
    .io_enq_valid_i                (io_tl_a_valid_i),
    .io_enq_bits_opcode_i          (io_tl_a_bits_opcode_i),
    .io_enq_bits_param_i           (io_tl_a_bits_param_i),
    .io_enq_bits_size_i            (io_tl_a_bits_size_i),
    .io_enq_bits_source_i          (io_tl_a_bits_source_i),
    .io_enq_bits_address_i         (io_tl_a_bits_address_i),
    .io_enq_bits_mask_i            (io_tl_a_bits_mask_i),
    .io_enq_bits_data_i            (io_tl_a_bits_data_i),
    .io_enq_bits_user_instr_type_i (io_tl_a_bits_user_instr_type_i),
    .io_deq_ready_i                (req_ready),
    .io_deq_valid_o                (req_valid),
    .io_deq_bits_opcode_o          (req_bits_opcode),
    .io_deq_bits_size_o            (req_bits_size),
    .io_deq_bits_source_o          (req_bits_source),
    .io_deq_bits_address_o         (req_bits_address),
    .io_deq_bits_mask_o            (req_bits_mask),
    .io_deq_bits_data_o            (req_bits_data),
    .io_deq_bits_user_instr_type_o (req_bits_user_instr_type)
  );

  // ② 读地址成交时同步保存访问宽度，直到对应 R 响应被选中。
  assign io_axi_read_addr_valid_o = read_request && read_space;
  assign io_axi_read_addr_bits_addr_o = req_bits_address;
  assign io_axi_read_addr_bits_id_o = req_bits_source;
  assign io_axi_read_addr_bits_size_o = req_bits_size[2:0];
  assign io_axi_read_addr_bits_prot_o = protection;

  wire read_pending, write_pending;
  wire [3:0] read_size, write_size;
  Queue8_TxInfo read_tx_info_q (
    .clock_i                       (clock_i),
    .reset_i                       (reset_i),
    .io_enq_ready_o                (read_space),
    .io_enq_valid_i                (read_request && io_axi_read_addr_ready_i),
    .io_enq_bits_size_i            (req_bits_size),
    .io_deq_ready_i                (io_axi_read_data_valid_i && io_axi_read_data_ready_o),
    .io_deq_valid_o                (read_pending),
    .io_deq_bits_size_o            (read_size)
  );


  // ③ AW、W 和访问宽度必须同时入队。各自的 valid 只看另外两个队列的空间。
  // 入队后 AW 与 W 独立出队，允许外部设备在不同周期接收它们。
  Queue8_TxInfo write_tx_info_q (
    .clock_i                       (clock_i),
    .reset_i                       (reset_i),
    .io_enq_ready_o                (write_space),
    .io_enq_valid_i                (write_request && aw_space && w_space),
    .io_enq_bits_size_i            (req_bits_size),
    .io_deq_ready_i                (io_axi_write_resp_valid_i && io_axi_write_resp_ready_o),
    .io_deq_valid_o                (write_pending),
    .io_deq_bits_size_o            (write_size)
  );

  Queue1_AxiAddress aw_q (
    .clock_i                       (clock_i),
    .reset_i                       (reset_i),
    .io_enq_ready_o                (aw_space),
    .io_enq_valid_i                (write_request && w_space && write_space),
    .io_enq_bits_addr_i            (req_bits_address),
    .io_enq_bits_prot_i            (protection),
    .io_enq_bits_id_i              (req_bits_source),
    .io_enq_bits_size_i            (req_bits_size[2:0]),
    .io_deq_ready_i                (io_axi_write_addr_ready_i),
    .io_deq_valid_o                (io_axi_write_addr_valid_o),
    .io_deq_bits_addr_o            (io_axi_write_addr_bits_addr_o),
    .io_deq_bits_prot_o            (io_axi_write_addr_bits_prot_o),
    .io_deq_bits_id_o              (io_axi_write_addr_bits_id_o),
    .io_deq_bits_len_o             (io_axi_write_addr_bits_len_o),
    .io_deq_bits_size_o            (io_axi_write_addr_bits_size_o),
    .io_deq_bits_burst_o           (io_axi_write_addr_bits_burst_o)
  );

  Queue1_AxiWriteData w_q (
    .clock_i                       (clock_i),
    .reset_i                       (reset_i),
    .io_enq_ready_o                (w_space),
    .io_enq_valid_i                (write_request && aw_space && write_space),
    .io_enq_bits_data_i            (req_bits_data),
    .io_enq_bits_strb_i            (req_bits_mask),
    .io_deq_ready_i                (io_axi_write_data_ready_i),
    .io_deq_valid_o                (io_axi_write_data_valid_o),
    .io_deq_bits_data_o            (io_axi_write_data_bits_data_o),
    .io_deq_bits_last_o            (io_axi_write_data_bits_last_o),
    .io_deq_bits_strb_o            (io_axi_write_data_bits_strb_o)
  );

  // ④ 按读写各自的返回顺序取出宽度。事务编号直接取自返回的 AXI ID。
  // 读写同时返回时轮询仲裁，D 队列负责下游阻塞。
  wire reply_ready, reply_valid, reply_bits_error;
  wire [2:0] reply_bits_opcode;
  wire [3:0] reply_bits_size;
  wire [5:0] reply_bits_source;
  wire [127:0] reply_bits_data;
  CoralNPURRArbiter_1 d_channel_arb (
    .clock_i                       (clock_i),
    .reset_i                       (reset_i),
    .io_in_0_ready_o               (io_axi_read_data_ready_o),
    .io_in_0_valid_i               (io_axi_read_data_valid_i && read_pending),
    .io_in_0_bits_size_i           (read_size),
    .io_in_0_bits_source_i         (io_axi_read_data_bits_id_i),
    .io_in_0_bits_data_i           (io_axi_read_data_bits_data_i),
    .io_in_0_bits_error_i          (|io_axi_read_data_bits_resp_i),
    .io_in_1_ready_o               (io_axi_write_resp_ready_o),
    .io_in_1_valid_i               (io_axi_write_resp_valid_i && write_pending),
    .io_in_1_bits_size_i           (write_size),
    .io_in_1_bits_source_i         (io_axi_write_resp_bits_id_i),
    .io_in_1_bits_error_i          (|io_axi_write_resp_bits_resp_i),
    .io_out_ready_i                (reply_ready),
    .io_out_valid_o                (reply_valid),
    .io_out_bits_opcode_o          (reply_bits_opcode),
    .io_out_bits_size_o            (reply_bits_size),
    .io_out_bits_source_o          (reply_bits_source),
    .io_out_bits_data_o            (reply_bits_data),
    .io_out_bits_error_o           (reply_bits_error)
  );

  Queue2_TileLink_D_ChannelBase io_tl_d_q (
    .clock_i                       (clock_i),
    .reset_i                       (reset_i),
    .io_enq_ready_o                (reply_ready),
    .io_enq_valid_i                (reply_valid),
    .io_enq_bits_opcode_i          (reply_bits_opcode),
    .io_enq_bits_size_i            (reply_bits_size),
    .io_enq_bits_source_i          (reply_bits_source),
    .io_enq_bits_data_i            (reply_bits_data),
    .io_enq_bits_error_i           (reply_bits_error),
    .io_deq_ready_i                (io_tl_d_ready_i),
    .io_deq_valid_o                (io_tl_d_valid_o),
    .io_deq_bits_opcode_o          (io_tl_d_bits_opcode_o),
    .io_deq_bits_param_o           (io_tl_d_bits_param_o),
    .io_deq_bits_size_o            (io_tl_d_bits_size_o),
    .io_deq_bits_source_o          (io_tl_d_bits_source_o),
    .io_deq_bits_sink_o            (io_tl_d_bits_sink_o),
    .io_deq_bits_data_o            (io_tl_d_bits_data_o),
    .io_deq_bits_error_o           (io_tl_d_bits_error_o)
  );
endmodule
