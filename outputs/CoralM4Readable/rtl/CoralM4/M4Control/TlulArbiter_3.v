// Coral M4 · TlulArbiter_3
// 原始实现  hdl/chisel/src/bus/TlulArbiter.scala
// 2 个主机共享一个设备。source = 原始编号 6 位 + 主机编号 1 位。
module TlulArbiter_3 (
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
  output wire [3:0]      io_tl_h_0_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_0_d_bits_source_o,  // 输出 tl h d 位域 源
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
  output wire [3:0]      io_tl_h_1_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_1_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire [127:0]    io_tl_h_1_d_bits_data_o,  // 输出 tl h d 位域 数据
  output wire            io_tl_h_1_d_bits_error_o,  // 输出 tl h d 位域 错误

  // tl_d_a
  input  wire            io_tl_d_a_ready_i,  // 输入 tl d a 就绪
  output wire            io_tl_d_a_valid_o,  // 输出 tl d a 有效
  output wire [2:0]      io_tl_d_a_bits_opcode_o,  // 输出 tl d a 位域 操作码
  output wire [3:0]      io_tl_d_a_bits_size_o,  // 输出 tl d a 位域 长度
  output wire [6:0]      io_tl_d_a_bits_source_o,  // 输出 tl d a 位域 源
  output wire [31:0]     io_tl_d_a_bits_address_o,  // 输出 tl d a 位域 地址
  output wire [15:0]     io_tl_d_a_bits_mask_o,  // 输出 tl d a 位域 掩码
  output wire [127:0]    io_tl_d_a_bits_data_o,  // 输出 tl d a 位域 数据

  // tl_d_d
  output wire            io_tl_d_d_ready_o,  // 输出 tl d d 就绪
  input  wire            io_tl_d_d_valid_i,  // 输入 tl d d 有效
  input  wire [2:0]      io_tl_d_d_bits_opcode_i,  // 输入 tl d d 位域 操作码
  input  wire [3:0]      io_tl_d_d_bits_size_i,  // 输入 tl d d 位域 长度
  input  wire [6:0]      io_tl_d_d_bits_source_i,  // 输入 tl d d 位域 源
  input  wire [127:0]    io_tl_d_d_bits_data_i,  // 输入 tl d d 位域 数据
  input  wire            io_tl_d_d_bits_error_i  // 输入 tl d d 位域 错误
);

  wire           owner;
  wire [5:0]     request_id;
  wire [6:0]     reply_id_0;
  wire [6:0]     reply_id_1;

  // ① 选出请求，低位附加主机号。
  Arbiter2_TileLink_A_Channel a_arb (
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
  Router_14 d_router (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_in_ready_o                (io_tl_d_d_ready_o),
    .io_in_valid_i                (io_tl_d_d_valid_i),
    .io_in_bits_opcode_i          (io_tl_d_d_bits_opcode_i),
    .io_in_bits_size_i            (io_tl_d_d_bits_size_i),
    .io_in_bits_source_i          (io_tl_d_d_bits_source_i),
    .io_in_bits_data_i            (io_tl_d_d_bits_data_i),
    .io_in_bits_error_i           (io_tl_d_d_bits_error_i),
    .io_out_0_ready_i             (io_tl_h_0_d_ready_i),
    .io_out_0_valid_o             (io_tl_h_0_d_valid_o),
    .io_out_0_bits_opcode_o       (io_tl_h_0_d_bits_opcode_o),
    .io_out_0_bits_size_o         (io_tl_h_0_d_bits_size_o),
    .io_out_0_bits_source_o       (reply_id_0),
    .io_out_0_bits_data_o         (io_tl_h_0_d_bits_data_o),
    .io_out_0_bits_error_o        (io_tl_h_0_d_bits_error_o),
    .io_out_1_ready_i             (io_tl_h_1_d_ready_i),
    .io_out_1_valid_o             (io_tl_h_1_d_valid_o),
    .io_out_1_bits_opcode_o       (io_tl_h_1_d_bits_opcode_o),
    .io_out_1_bits_size_o         (io_tl_h_1_d_bits_size_o),
    .io_out_1_bits_source_o       (reply_id_1),
    .io_out_1_bits_data_o         (io_tl_h_1_d_bits_data_o),
    .io_out_1_bits_error_o        (io_tl_h_1_d_bits_error_o)
  );
  assign io_tl_h_0_d_bits_source_o = reply_id_0[6:1];
  assign io_tl_h_1_d_bits_source_o = reply_id_1[6:1];
endmodule
