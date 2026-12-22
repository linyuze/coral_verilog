// Coral M4 · TlulArbiter_2
// 原始实现  hdl/chisel/src/bus/TlulArbiter.scala
// 5 个主机共享一个设备。source = 原始编号 6 位 + 主机编号 3 位。
module TlulArbiter_2 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // tl_h_0_a
  output wire            io_tl_h_0_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_0_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_0_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [3:0]      io_tl_h_0_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_0_a_bits_source_i,  // 输入 tl h a 位域 源
  input  wire [31:0]     io_tl_h_0_a_bits_address_i,  // 输入 tl h a 位域 地址
  input  wire [15:0]     io_tl_h_0_a_bits_mask_i,  // 输入 tl h a 位域 掩码
  input  wire [127:0]    io_tl_h_0_a_bits_data_i,  // 输入 tl h a 位域 数据

  // tl_h_0_d
  input  wire            io_tl_h_0_d_ready_i,  // 输入 tl h d 就绪
  output wire            io_tl_h_0_d_valid_o,  // 输出 tl h d 有效
  output wire [2:0]      io_tl_h_0_d_bits_opcode_o,  // 输出 tl h d 位域 操作码
  output wire [2:0]      io_tl_h_0_d_bits_param_o,  // 输出 tl h d 位域 param
  output wire [3:0]      io_tl_h_0_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_0_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire            io_tl_h_0_d_bits_sink_o,  // 输出 tl h d 位域 sink
  output wire [127:0]    io_tl_h_0_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_0_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_h_1_a
  output wire            io_tl_h_1_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_1_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_1_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [3:0]      io_tl_h_1_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_1_a_bits_source_i,  // 输入 tl h a 位域 源
  input  wire [31:0]     io_tl_h_1_a_bits_address_i,  // 输入 tl h a 位域 地址
  input  wire [15:0]     io_tl_h_1_a_bits_mask_i,  // 输入 tl h a 位域 掩码
  input  wire [127:0]    io_tl_h_1_a_bits_data_i,  // 输入 tl h a 位域 数据

  // tl_h_1_d
  input  wire            io_tl_h_1_d_ready_i,  // 输入 tl h d 就绪
  output wire            io_tl_h_1_d_valid_o,  // 输出 tl h d 有效
  output wire [2:0]      io_tl_h_1_d_bits_opcode_o,  // 输出 tl h d 位域 操作码
  output wire [2:0]      io_tl_h_1_d_bits_param_o,  // 输出 tl h d 位域 param
  output wire [3:0]      io_tl_h_1_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_1_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire            io_tl_h_1_d_bits_sink_o,  // 输出 tl h d 位域 sink
  output wire [127:0]    io_tl_h_1_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_1_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_h_2_a
  output wire            io_tl_h_2_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_2_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_2_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [3:0]      io_tl_h_2_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_2_a_bits_source_i,  // 输入 tl h a 位域 源
  input  wire [31:0]     io_tl_h_2_a_bits_address_i,  // 输入 tl h a 位域 地址
  input  wire [15:0]     io_tl_h_2_a_bits_mask_i,  // 输入 tl h a 位域 掩码
  input  wire [127:0]    io_tl_h_2_a_bits_data_i,  // 输入 tl h a 位域 数据

  // tl_h_2_d
  input  wire            io_tl_h_2_d_ready_i,  // 输入 tl h d 就绪
  output wire            io_tl_h_2_d_valid_o,  // 输出 tl h d 有效
  output wire [2:0]      io_tl_h_2_d_bits_opcode_o,  // 输出 tl h d 位域 操作码
  output wire [2:0]      io_tl_h_2_d_bits_param_o,  // 输出 tl h d 位域 param
  output wire [3:0]      io_tl_h_2_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_2_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire            io_tl_h_2_d_bits_sink_o,  // 输出 tl h d 位域 sink
  output wire [127:0]    io_tl_h_2_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_2_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_h_3_a
  output wire            io_tl_h_3_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_3_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_3_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [3:0]      io_tl_h_3_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_3_a_bits_source_i,  // 输入 tl h a 位域 源
  input  wire [31:0]     io_tl_h_3_a_bits_address_i,  // 输入 tl h a 位域 地址
  input  wire [15:0]     io_tl_h_3_a_bits_mask_i,  // 输入 tl h a 位域 掩码
  input  wire [127:0]    io_tl_h_3_a_bits_data_i,  // 输入 tl h a 位域 数据

  // tl_h_3_d
  input  wire            io_tl_h_3_d_ready_i,  // 输入 tl h d 就绪
  output wire            io_tl_h_3_d_valid_o,  // 输出 tl h d 有效
  output wire [2:0]      io_tl_h_3_d_bits_opcode_o,  // 输出 tl h d 位域 操作码
  output wire [2:0]      io_tl_h_3_d_bits_param_o,  // 输出 tl h d 位域 param
  output wire [3:0]      io_tl_h_3_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_3_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire            io_tl_h_3_d_bits_sink_o,  // 输出 tl h d 位域 sink
  output wire [127:0]    io_tl_h_3_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_3_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_h_4_a
  output wire            io_tl_h_4_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_4_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_4_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [3:0]      io_tl_h_4_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_4_a_bits_source_i,  // 输入 tl h a 位域 源
  input  wire [31:0]     io_tl_h_4_a_bits_address_i,  // 输入 tl h a 位域 地址
  input  wire [15:0]     io_tl_h_4_a_bits_mask_i,  // 输入 tl h a 位域 掩码
  input  wire [127:0]    io_tl_h_4_a_bits_data_i,  // 输入 tl h a 位域 数据

  // tl_h_4_d
  input  wire            io_tl_h_4_d_ready_i,  // 输入 tl h d 就绪
  output wire            io_tl_h_4_d_valid_o,  // 输出 tl h d 有效
  output wire [2:0]      io_tl_h_4_d_bits_opcode_o,  // 输出 tl h d 位域 操作码
  output wire [2:0]      io_tl_h_4_d_bits_param_o,  // 输出 tl h d 位域 param
  output wire [3:0]      io_tl_h_4_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_4_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire            io_tl_h_4_d_bits_sink_o,  // 输出 tl h d 位域 sink
  output wire [127:0]    io_tl_h_4_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_4_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_d_a
  input  wire            io_tl_d_a_ready_i,  // 输入 tl d a 就绪
  output wire            io_tl_d_a_valid_o,  // 输出 tl d a 有效
  output wire [2:0]      io_tl_d_a_bits_opcode_o,  // 输出 tl d a 位域 操作码
  output wire [3:0]      io_tl_d_a_bits_size_o,  // 输出 tl d a 位域 长度
  output wire [8:0]      io_tl_d_a_bits_source_o,  // 输出 tl d a 位域 源
  output wire [31:0]     io_tl_d_a_bits_address_o,  // 输出 tl d a 位域 地址
  output wire [15:0]     io_tl_d_a_bits_mask_o,  // 输出 tl d a 位域 掩码
  output wire [127:0]    io_tl_d_a_bits_data_o,  // 输出 tl d a 位域 数据

  // tl_d_d
  output wire            io_tl_d_d_ready_o,  // 输出 tl d d 就绪
  input  wire            io_tl_d_d_valid_i,  // 输入 tl d d 有效
  input  wire [2:0]      io_tl_d_d_bits_opcode_i,  // 输入 tl d d 位域 操作码
  input  wire [2:0]      io_tl_d_d_bits_param_i,  // 输入 tl d d 位域 param
  input  wire [3:0]      io_tl_d_d_bits_size_i,  // 输入 tl d d 位域 长度
  input  wire [8:0]      io_tl_d_d_bits_source_i,  // 输入 tl d d 位域 源
  input  wire            io_tl_d_d_bits_sink_i,  // 输入 tl d d 位域 sink
  input  wire [127:0]    io_tl_d_d_bits_data_i,  // 输入 tl d d 位域 数据
  input  wire            io_tl_d_d_bits_error_i  // 输入 tl d d 位域 错误
);

  wire [2:0]     owner;
  wire [5:0]     request_id;
  wire [8:0]     reply_id_0;
  wire [8:0]     reply_id_1;
  wire [8:0]     reply_id_2;
  wire [8:0]     reply_id_3;
  wire [8:0]     reply_id_4;

  // ① 选出请求，低位附加主机号。
  Arbiter5_TileLink_A_Channel a_arb (
    .io_in_0_ready_o              (io_tl_h_0_a_ready_o),
    .io_in_0_valid_i              (io_tl_h_0_a_valid_i),
    .io_in_0_bits_opcode_i        (io_tl_h_0_a_bits_opcode_i),
    .io_in_0_bits_size_i          (io_tl_h_0_a_bits_size_i),
    .io_in_0_bits_source_i        (io_tl_h_0_a_bits_source_i),
    .io_in_0_bits_address_i       (io_tl_h_0_a_bits_address_i),
    .io_in_0_bits_mask_i          (io_tl_h_0_a_bits_mask_i),
    .io_in_0_bits_data_i          (io_tl_h_0_a_bits_data_i),
    .io_in_1_ready_o              (io_tl_h_1_a_ready_o),
    .io_in_1_valid_i              (io_tl_h_1_a_valid_i),
    .io_in_1_bits_opcode_i        (io_tl_h_1_a_bits_opcode_i),
    .io_in_1_bits_size_i          (io_tl_h_1_a_bits_size_i),
    .io_in_1_bits_source_i        (io_tl_h_1_a_bits_source_i),
    .io_in_1_bits_address_i       (io_tl_h_1_a_bits_address_i),
    .io_in_1_bits_mask_i          (io_tl_h_1_a_bits_mask_i),
    .io_in_1_bits_data_i          (io_tl_h_1_a_bits_data_i),
    .io_in_2_ready_o              (io_tl_h_2_a_ready_o),
    .io_in_2_valid_i              (io_tl_h_2_a_valid_i),
    .io_in_2_bits_opcode_i        (io_tl_h_2_a_bits_opcode_i),
    .io_in_2_bits_size_i          (io_tl_h_2_a_bits_size_i),
    .io_in_2_bits_source_i        (io_tl_h_2_a_bits_source_i),
    .io_in_2_bits_address_i       (io_tl_h_2_a_bits_address_i),
    .io_in_2_bits_mask_i          (io_tl_h_2_a_bits_mask_i),
    .io_in_2_bits_data_i          (io_tl_h_2_a_bits_data_i),
    .io_in_3_ready_o              (io_tl_h_3_a_ready_o),
    .io_in_3_valid_i              (io_tl_h_3_a_valid_i),
    .io_in_3_bits_opcode_i        (io_tl_h_3_a_bits_opcode_i),
    .io_in_3_bits_size_i          (io_tl_h_3_a_bits_size_i),
    .io_in_3_bits_source_i        (io_tl_h_3_a_bits_source_i),
    .io_in_3_bits_address_i       (io_tl_h_3_a_bits_address_i),
    .io_in_3_bits_mask_i          (io_tl_h_3_a_bits_mask_i),
    .io_in_3_bits_data_i          (io_tl_h_3_a_bits_data_i),
    .io_in_4_ready_o              (io_tl_h_4_a_ready_o),
    .io_in_4_valid_i              (io_tl_h_4_a_valid_i),
    .io_in_4_bits_opcode_i        (io_tl_h_4_a_bits_opcode_i),
    .io_in_4_bits_size_i          (io_tl_h_4_a_bits_size_i),
    .io_in_4_bits_source_i        (io_tl_h_4_a_bits_source_i),
    .io_in_4_bits_address_i       (io_tl_h_4_a_bits_address_i),
    .io_in_4_bits_mask_i          (io_tl_h_4_a_bits_mask_i),
    .io_in_4_bits_data_i          (io_tl_h_4_a_bits_data_i),
    .io_out_ready_i               (io_tl_d_a_ready_i),
    .io_out_valid_o               (io_tl_d_a_valid_o),
    .io_out_bits_opcode_o         (io_tl_d_a_bits_opcode_o),
    .io_out_bits_size_o           (io_tl_d_a_bits_size_o),
    .io_out_bits_source_o         (request_id),
    .io_out_bits_address_o        (io_tl_d_a_bits_address_o),
    .io_out_bits_mask_o           (io_tl_d_a_bits_mask_o),
    .io_out_bits_data_o           (io_tl_d_a_bits_data_o),
    .io_chosen_o                  (owner)
  );
  assign io_tl_d_a_bits_source_o = {request_id, owner};

  // ② 根据返回标签路由，交回主机前去掉附加位。
  Router_11 d_router (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_in_ready_o                (io_tl_d_d_ready_o),
    .io_in_valid_i                (io_tl_d_d_valid_i),
    .io_in_bits_opcode_i          (io_tl_d_d_bits_opcode_i),
    .io_in_bits_param_i           (io_tl_d_d_bits_param_i),
    .io_in_bits_size_i            (io_tl_d_d_bits_size_i),
    .io_in_bits_source_i          (io_tl_d_d_bits_source_i),
    .io_in_bits_sink_i            (io_tl_d_d_bits_sink_i),
    .io_in_bits_data_i            (io_tl_d_d_bits_data_i),
    .io_in_bits_error_i           (io_tl_d_d_bits_error_i),
    .io_out_0_ready_i             (io_tl_h_0_d_ready_i),
    .io_out_0_valid_o             (io_tl_h_0_d_valid_o),
    .io_out_0_bits_opcode_o       (io_tl_h_0_d_bits_opcode_o),
    .io_out_0_bits_param_o        (io_tl_h_0_d_bits_param_o),
    .io_out_0_bits_size_o         (io_tl_h_0_d_bits_size_o),
    .io_out_0_bits_source_o       (reply_id_0),
    .io_out_0_bits_sink_o         (io_tl_h_0_d_bits_sink_o),
    .io_out_0_bits_data_o         (io_tl_h_0_d_bits_data_o),
    .io_out_0_bits_error_o        (io_tl_h_0_d_bits_error_o),
    .io_out_1_ready_i             (io_tl_h_1_d_ready_i),
    .io_out_1_valid_o             (io_tl_h_1_d_valid_o),
    .io_out_1_bits_opcode_o       (io_tl_h_1_d_bits_opcode_o),
    .io_out_1_bits_param_o        (io_tl_h_1_d_bits_param_o),
    .io_out_1_bits_size_o         (io_tl_h_1_d_bits_size_o),
    .io_out_1_bits_source_o       (reply_id_1),
    .io_out_1_bits_sink_o         (io_tl_h_1_d_bits_sink_o),
    .io_out_1_bits_data_o         (io_tl_h_1_d_bits_data_o),
    .io_out_1_bits_error_o        (io_tl_h_1_d_bits_error_o),
    .io_out_2_ready_i             (io_tl_h_2_d_ready_i),
    .io_out_2_valid_o             (io_tl_h_2_d_valid_o),
    .io_out_2_bits_opcode_o       (io_tl_h_2_d_bits_opcode_o),
    .io_out_2_bits_param_o        (io_tl_h_2_d_bits_param_o),
    .io_out_2_bits_size_o         (io_tl_h_2_d_bits_size_o),
    .io_out_2_bits_source_o       (reply_id_2),
    .io_out_2_bits_sink_o         (io_tl_h_2_d_bits_sink_o),
    .io_out_2_bits_data_o         (io_tl_h_2_d_bits_data_o),
    .io_out_2_bits_error_o        (io_tl_h_2_d_bits_error_o),
    .io_out_3_ready_i             (io_tl_h_3_d_ready_i),
    .io_out_3_valid_o             (io_tl_h_3_d_valid_o),
    .io_out_3_bits_opcode_o       (io_tl_h_3_d_bits_opcode_o),
    .io_out_3_bits_param_o        (io_tl_h_3_d_bits_param_o),
    .io_out_3_bits_size_o         (io_tl_h_3_d_bits_size_o),
    .io_out_3_bits_source_o       (reply_id_3),
    .io_out_3_bits_sink_o         (io_tl_h_3_d_bits_sink_o),
    .io_out_3_bits_data_o         (io_tl_h_3_d_bits_data_o),
    .io_out_3_bits_error_o        (io_tl_h_3_d_bits_error_o),
    .io_out_4_ready_i             (io_tl_h_4_d_ready_i),
    .io_out_4_valid_o             (io_tl_h_4_d_valid_o),
    .io_out_4_bits_opcode_o       (io_tl_h_4_d_bits_opcode_o),
    .io_out_4_bits_param_o        (io_tl_h_4_d_bits_param_o),
    .io_out_4_bits_size_o         (io_tl_h_4_d_bits_size_o),
    .io_out_4_bits_source_o       (reply_id_4),
    .io_out_4_bits_sink_o         (io_tl_h_4_d_bits_sink_o),
    .io_out_4_bits_data_o         (io_tl_h_4_d_bits_data_o),
    .io_out_4_bits_error_o        (io_tl_h_4_d_bits_error_o)
  );
  assign io_tl_h_0_d_bits_source_o = reply_id_0[8:3];
  assign io_tl_h_1_d_bits_source_o = reply_id_1[8:3];
  assign io_tl_h_2_d_bits_source_o = reply_id_2[8:3];
  assign io_tl_h_3_d_bits_source_o = reply_id_3[8:3];
  assign io_tl_h_4_d_bits_source_o = reply_id_4[8:3];
endmodule
