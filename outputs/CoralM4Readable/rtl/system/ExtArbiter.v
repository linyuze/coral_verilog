// Coral M4 · ExtArbiter
// 原始实现  hdl/chisel/src/coralnpu/CoreAxi.scala
// 三路共享片外总线。请求合流时编码来源，应答按来源回送。
module ExtArbiter (

  // hosts_0_a
  output wire            io_hosts_0_a_ready,
  input  wire            io_hosts_0_a_valid,
  input  wire [2:0]      io_hosts_0_a_bits_opcode,
  input  wire [3:0]      io_hosts_0_a_bits_size,
  input  wire [5:0]      io_hosts_0_a_bits_source,
  input  wire [31:0]     io_hosts_0_a_bits_address,
  input  wire [15:0]     io_hosts_0_a_bits_mask,
  input  wire [127:0]    io_hosts_0_a_bits_data,

  // hosts_0_d
  input  wire            io_hosts_0_d_ready,
  output wire            io_hosts_0_d_valid,
  output wire [2:0]      io_hosts_0_d_bits_opcode,
  output wire [2:0]      io_hosts_0_d_bits_param,
  output wire [3:0]      io_hosts_0_d_bits_size,
  output wire [5:0]      io_hosts_0_d_bits_source,
  output wire            io_hosts_0_d_bits_sink,
  output wire [127:0]    io_hosts_0_d_bits_data,
  output wire            io_hosts_0_d_bits_error,

  // hosts_1_a
  output wire            io_hosts_1_a_ready,
  input  wire            io_hosts_1_a_valid,
  input  wire [2:0]      io_hosts_1_a_bits_opcode,
  input  wire [2:0]      io_hosts_1_a_bits_param,
  input  wire [3:0]      io_hosts_1_a_bits_size,
  input  wire [5:0]      io_hosts_1_a_bits_source,
  input  wire [31:0]     io_hosts_1_a_bits_address,
  input  wire [15:0]     io_hosts_1_a_bits_mask,
  input  wire [127:0]    io_hosts_1_a_bits_data,

  // hosts_1_d
  input  wire            io_hosts_1_d_ready,
  output wire            io_hosts_1_d_valid,
  output wire [2:0]      io_hosts_1_d_bits_opcode,
  output wire [2:0]      io_hosts_1_d_bits_param,
  output wire [3:0]      io_hosts_1_d_bits_size,
  output wire [5:0]      io_hosts_1_d_bits_source,
  output wire            io_hosts_1_d_bits_sink,
  output wire [127:0]    io_hosts_1_d_bits_data,
  output wire            io_hosts_1_d_bits_error,

  // hosts_2_a
  output wire            io_hosts_2_a_ready,
  input  wire            io_hosts_2_a_valid,
  input  wire [5:0]      io_hosts_2_a_bits_source,
  input  wire [31:0]     io_hosts_2_a_bits_address,

  // hosts_2_d
  input  wire            io_hosts_2_d_ready,
  output wire            io_hosts_2_d_valid,
  output wire [2:0]      io_hosts_2_d_bits_opcode,
  output wire [2:0]      io_hosts_2_d_bits_param,
  output wire [3:0]      io_hosts_2_d_bits_size,
  output wire [5:0]      io_hosts_2_d_bits_source,
  output wire            io_hosts_2_d_bits_sink,
  output wire [127:0]    io_hosts_2_d_bits_data,
  output wire            io_hosts_2_d_bits_error,

  // out_a
  input  wire            io_out_a_ready,
  output wire            io_out_a_valid,
  output wire [2:0]      io_out_a_bits_opcode,
  output wire [2:0]      io_out_a_bits_param,
  output wire [3:0]      io_out_a_bits_size,
  output wire [5:0]      io_out_a_bits_source,
  output wire [31:0]     io_out_a_bits_address,
  output wire [15:0]     io_out_a_bits_mask,
  output wire [127:0]    io_out_a_bits_data,
  output wire [3:0]      io_out_a_bits_user_instr_type,

  // out_d
  output wire            io_out_d_ready,
  input  wire            io_out_d_valid,
  input  wire [2:0]      io_out_d_bits_opcode,
  input  wire [2:0]      io_out_d_bits_param,
  input  wire [3:0]      io_out_d_bits_size,
  input  wire [5:0]      io_out_d_bits_source,
  input  wire            io_out_d_bits_sink,
  input  wire [127:0]    io_out_d_bits_data,
  input  wire            io_out_d_bits_error
);

  wire [1:0]     owner;
  wire [3:0]     txid;

  // ① 外部标签高两位为主机号，低四位为主机内事务号。
  Arbiter3_TileLink_A_Channel arb (
    .io_in_0_ready              (io_hosts_0_a_ready),
    .io_in_0_valid              (io_hosts_0_a_valid),
    .io_in_0_bits_opcode        (io_hosts_0_a_bits_opcode),
    .io_in_0_bits_size          (io_hosts_0_a_bits_size),
    .io_in_0_bits_source        (io_hosts_0_a_bits_source[3:0]),
    .io_in_0_bits_address       (io_hosts_0_a_bits_address),
    .io_in_0_bits_mask          (io_hosts_0_a_bits_mask),
    .io_in_0_bits_data          (io_hosts_0_a_bits_data),
    .io_in_1_ready              (io_hosts_1_a_ready),
    .io_in_1_valid              (io_hosts_1_a_valid),
    .io_in_1_bits_opcode        (io_hosts_1_a_bits_opcode),
    .io_in_1_bits_param         (io_hosts_1_a_bits_param),
    .io_in_1_bits_size          (io_hosts_1_a_bits_size),
    .io_in_1_bits_source        (io_hosts_1_a_bits_source[3:0]),
    .io_in_1_bits_address       (io_hosts_1_a_bits_address),
    .io_in_1_bits_mask          (io_hosts_1_a_bits_mask),
    .io_in_1_bits_data          (io_hosts_1_a_bits_data),
    .io_in_2_ready              (io_hosts_2_a_ready),
    .io_in_2_valid              (io_hosts_2_a_valid),
    .io_in_2_bits_source        (io_hosts_2_a_bits_source[3:0]),
    .io_in_2_bits_address       (io_hosts_2_a_bits_address),
    .io_out_ready               (io_out_a_ready),
    .io_out_valid               (io_out_a_valid),
    .io_out_bits_opcode         (io_out_a_bits_opcode),
    .io_out_bits_param          (io_out_a_bits_param),
    .io_out_bits_size           (io_out_a_bits_size),
    .io_out_bits_source         (txid),
    .io_out_bits_address        (io_out_a_bits_address),
    .io_out_bits_mask           (io_out_a_bits_mask),
    .io_out_bits_data           (io_out_a_bits_data),
    .io_chosen                  (owner)
  );

  assign io_out_a_bits_source = {owner, txid};
  assign io_out_a_bits_user_instr_type = owner == 2 ? 4'h6 : 4'h9;

  // ② 应答载荷广播。只有标签命中的主机看到 valid 并能施加反压。
  wire [1:0] destination = io_out_d_bits_source[5:4];
  assign io_hosts_0_d_valid = io_out_d_valid && destination == 0;
  assign io_hosts_0_d_bits_opcode = io_out_d_bits_opcode;
  assign io_hosts_0_d_bits_param = io_out_d_bits_param;
  assign io_hosts_0_d_bits_size = io_out_d_bits_size;
  assign io_hosts_0_d_bits_source = {2'b0, io_out_d_bits_source[3:0]};
  assign io_hosts_0_d_bits_sink = io_out_d_bits_sink;
  assign io_hosts_0_d_bits_data = io_out_d_bits_data;
  assign io_hosts_0_d_bits_error = io_out_d_bits_error;

  assign io_hosts_1_d_valid = io_out_d_valid && destination == 1;
  assign io_hosts_1_d_bits_opcode = io_out_d_bits_opcode;
  assign io_hosts_1_d_bits_param = io_out_d_bits_param;
  assign io_hosts_1_d_bits_size = io_out_d_bits_size;
  assign io_hosts_1_d_bits_source = {2'b0, io_out_d_bits_source[3:0]};
  assign io_hosts_1_d_bits_sink = io_out_d_bits_sink;
  assign io_hosts_1_d_bits_data = io_out_d_bits_data;
  assign io_hosts_1_d_bits_error = io_out_d_bits_error;

  assign io_hosts_2_d_valid = io_out_d_valid && destination == 2;
  assign io_hosts_2_d_bits_opcode = io_out_d_bits_opcode;
  assign io_hosts_2_d_bits_param = io_out_d_bits_param;
  assign io_hosts_2_d_bits_size = io_out_d_bits_size;
  assign io_hosts_2_d_bits_source = {2'b0, io_out_d_bits_source[3:0]};
  assign io_hosts_2_d_bits_sink = io_out_d_bits_sink;
  assign io_hosts_2_d_bits_data = io_out_d_bits_data;
  assign io_hosts_2_d_bits_error = io_out_d_bits_error;

  assign io_out_d_ready = destination == 0 ? io_hosts_0_d_ready :
                          destination == 1 ? io_hosts_1_d_ready :
                          destination == 2 && io_hosts_2_d_ready;
endmodule
