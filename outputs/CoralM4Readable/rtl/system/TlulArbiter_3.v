// Coral M4 · TlulArbiter_3
// 原始实现  hdl/chisel/src/bus/TlulArbiter.scala
// 2 个主机共享一个设备。source = 原始编号 6 位 + 主机编号 1 位。
module TlulArbiter_3 (
  input  wire            clock,
  input  wire            reset,

  // tl_h_0_a
  output wire            io_tl_h_0_a_ready,
  input  wire            io_tl_h_0_a_valid,
  input  wire [2:0]      io_tl_h_0_a_bits_opcode,
  input  wire [3:0]      io_tl_h_0_a_bits_size,
  input  wire [5:0]      io_tl_h_0_a_bits_source,
  input  wire [31:0]     io_tl_h_0_a_bits_address,
  input  wire [15:0]     io_tl_h_0_a_bits_mask,
  input  wire [127:0]    io_tl_h_0_a_bits_data,

  // tl_h_0_d
  input  wire            io_tl_h_0_d_ready,
  output wire            io_tl_h_0_d_valid,
  output wire [2:0]      io_tl_h_0_d_bits_opcode,
  output wire [3:0]      io_tl_h_0_d_bits_size,
  output wire [5:0]      io_tl_h_0_d_bits_source,
  output wire [127:0]    io_tl_h_0_d_bits_data,
  output wire            io_tl_h_0_d_bits_error,

  // tl_h_1_a
  output wire            io_tl_h_1_a_ready,
  input  wire            io_tl_h_1_a_valid,
  input  wire [2:0]      io_tl_h_1_a_bits_opcode,
  input  wire [3:0]      io_tl_h_1_a_bits_size,
  input  wire [5:0]      io_tl_h_1_a_bits_source,
  input  wire [31:0]     io_tl_h_1_a_bits_address,
  input  wire [15:0]     io_tl_h_1_a_bits_mask,
  input  wire [127:0]    io_tl_h_1_a_bits_data,

  // tl_h_1_d
  input  wire            io_tl_h_1_d_ready,
  output wire            io_tl_h_1_d_valid,
  output wire [2:0]      io_tl_h_1_d_bits_opcode,
  output wire [3:0]      io_tl_h_1_d_bits_size,
  output wire [5:0]      io_tl_h_1_d_bits_source,
  output wire [127:0]    io_tl_h_1_d_bits_data,
  output wire            io_tl_h_1_d_bits_error,

  // tl_d_a
  input  wire            io_tl_d_a_ready,
  output wire            io_tl_d_a_valid,
  output wire [2:0]      io_tl_d_a_bits_opcode,
  output wire [3:0]      io_tl_d_a_bits_size,
  output wire [6:0]      io_tl_d_a_bits_source,
  output wire [31:0]     io_tl_d_a_bits_address,
  output wire [15:0]     io_tl_d_a_bits_mask,
  output wire [127:0]    io_tl_d_a_bits_data,

  // tl_d_d
  output wire            io_tl_d_d_ready,
  input  wire            io_tl_d_d_valid,
  input  wire [2:0]      io_tl_d_d_bits_opcode,
  input  wire [3:0]      io_tl_d_d_bits_size,
  input  wire [6:0]      io_tl_d_d_bits_source,
  input  wire [127:0]    io_tl_d_d_bits_data,
  input  wire            io_tl_d_d_bits_error
);

  wire           owner;
  wire [5:0]     request_id;
  wire [6:0]     reply_id_0;
  wire [6:0]     reply_id_1;

  // ① 选出请求，低位附加主机号。
  Arbiter2_TileLink_A_Channel a_arb (
    .io_in_0_ready              (io_tl_h_0_a_ready),
    .io_in_0_valid              (io_tl_h_0_a_valid),
    .io_in_0_bits_opcode        (io_tl_h_0_a_bits_opcode),
    .io_in_0_bits_size          (io_tl_h_0_a_bits_size),
    .io_in_0_bits_source        (io_tl_h_0_a_bits_source),
    .io_in_0_bits_address       (io_tl_h_0_a_bits_address),
    .io_in_0_bits_mask          (io_tl_h_0_a_bits_mask),
    .io_in_0_bits_data          (io_tl_h_0_a_bits_data),
    .io_in_1_ready              (io_tl_h_1_a_ready),
    .io_in_1_valid              (io_tl_h_1_a_valid),
    .io_in_1_bits_opcode        (io_tl_h_1_a_bits_opcode),
    .io_in_1_bits_size          (io_tl_h_1_a_bits_size),
    .io_in_1_bits_source        (io_tl_h_1_a_bits_source),
    .io_in_1_bits_address       (io_tl_h_1_a_bits_address),
    .io_in_1_bits_mask          (io_tl_h_1_a_bits_mask),
    .io_in_1_bits_data          (io_tl_h_1_a_bits_data),
    .io_out_ready               (io_tl_d_a_ready),
    .io_out_valid               (io_tl_d_a_valid),
    .io_out_bits_opcode         (io_tl_d_a_bits_opcode),
    .io_out_bits_size           (io_tl_d_a_bits_size),
    .io_out_bits_source         (request_id),
    .io_out_bits_address        (io_tl_d_a_bits_address),
    .io_out_bits_mask           (io_tl_d_a_bits_mask),
    .io_out_bits_data           (io_tl_d_a_bits_data),
    .io_chosen                  (owner)
  );
  assign io_tl_d_a_bits_source = {request_id, owner};

  // ② 根据返回标签路由，交回主机前去掉附加位。
  Router_14 d_router (
    .clock                      (clock),
    .reset                      (reset),
    .io_in_ready                (io_tl_d_d_ready),
    .io_in_valid                (io_tl_d_d_valid),
    .io_in_bits_opcode          (io_tl_d_d_bits_opcode),
    .io_in_bits_size            (io_tl_d_d_bits_size),
    .io_in_bits_source          (io_tl_d_d_bits_source),
    .io_in_bits_data            (io_tl_d_d_bits_data),
    .io_in_bits_error           (io_tl_d_d_bits_error),
    .io_out_0_ready             (io_tl_h_0_d_ready),
    .io_out_0_valid             (io_tl_h_0_d_valid),
    .io_out_0_bits_opcode       (io_tl_h_0_d_bits_opcode),
    .io_out_0_bits_size         (io_tl_h_0_d_bits_size),
    .io_out_0_bits_source       (reply_id_0),
    .io_out_0_bits_data         (io_tl_h_0_d_bits_data),
    .io_out_0_bits_error        (io_tl_h_0_d_bits_error),
    .io_out_1_ready             (io_tl_h_1_d_ready),
    .io_out_1_valid             (io_tl_h_1_d_valid),
    .io_out_1_bits_opcode       (io_tl_h_1_d_bits_opcode),
    .io_out_1_bits_size         (io_tl_h_1_d_bits_size),
    .io_out_1_bits_source       (reply_id_1),
    .io_out_1_bits_data         (io_tl_h_1_d_bits_data),
    .io_out_1_bits_error        (io_tl_h_1_d_bits_error)
  );
  assign io_tl_h_0_d_bits_source = reply_id_0[6:1];
  assign io_tl_h_1_d_bits_source = reply_id_1[6:1];
endmodule
