// Coral M4 · ExtArbiter
// 原始实现  hdl/chisel/src/coralnpu/CoreAxi.scala
// 三路共享片外总线。请求合流时编码来源，应答按来源回送。
module ExtArbiter (

  // hosts_0_a
  output wire            io_hosts_0_a_ready_o,  // 输出 hosts a 就绪
  input  wire            io_hosts_0_a_valid_i,  // 输入 hosts a 有效
  input  wire [2:0]      io_hosts_0_a_bits_opcode_i,  // 输入 hosts a 位域 操作码
  input  wire [3:0]      io_hosts_0_a_bits_size_i,  // 输入 hosts a 位域 长度
  input  wire [5:0]      io_hosts_0_a_bits_source_i,  // 输入 hosts a 位域 源
  input  wire [31:0]     io_hosts_0_a_bits_address_i,  // 输入 hosts a 位域 地址
  input  wire [15:0]     io_hosts_0_a_bits_mask_i,  // 输入 hosts a 位域 掩码
  input  wire [127:0]    io_hosts_0_a_bits_data_i,  // 输入 hosts a 位域 数据

  // hosts_0_d
  input  wire            io_hosts_0_d_ready_i,  // 输入 hosts d 就绪
  output wire            io_hosts_0_d_valid_o,  // 输出 hosts d 有效
  output wire [2:0]      io_hosts_0_d_bits_opcode_o,  // 输出 hosts d 位域 操作码
  output wire [2:0]      io_hosts_0_d_bits_param_o,  // 输出 hosts d 位域 param
  output wire [3:0]      io_hosts_0_d_bits_size_o,  // 输出 hosts d 位域 长度
  output wire [5:0]      io_hosts_0_d_bits_source_o,  // 输出 hosts d 位域 源
  output wire            io_hosts_0_d_bits_sink_o,  // 输出 hosts d 位域 sink
  output wire [127:0]    io_hosts_0_d_bits_data_o,  // 输出 hosts d 位域 数据
  output wire            io_hosts_0_d_bits_error_o,  // 输出 hosts d 位域 错误

  // hosts_1_a
  output wire            io_hosts_1_a_ready_o,  // 输出 hosts a 就绪
  input  wire            io_hosts_1_a_valid_i,  // 输入 hosts a 有效
  input  wire [2:0]      io_hosts_1_a_bits_opcode_i,  // 输入 hosts a 位域 操作码
  input  wire [2:0]      io_hosts_1_a_bits_param_i,  // 输入 hosts a 位域 param
  input  wire [3:0]      io_hosts_1_a_bits_size_i,  // 输入 hosts a 位域 长度
  input  wire [5:0]      io_hosts_1_a_bits_source_i,  // 输入 hosts a 位域 源
  input  wire [31:0]     io_hosts_1_a_bits_address_i,  // 输入 hosts a 位域 地址
  input  wire [15:0]     io_hosts_1_a_bits_mask_i,  // 输入 hosts a 位域 掩码
  input  wire [127:0]    io_hosts_1_a_bits_data_i,  // 输入 hosts a 位域 数据

  // hosts_1_d
  input  wire            io_hosts_1_d_ready_i,  // 输入 hosts d 就绪
  output wire            io_hosts_1_d_valid_o,  // 输出 hosts d 有效
  output wire [2:0]      io_hosts_1_d_bits_opcode_o,  // 输出 hosts d 位域 操作码
  output wire [2:0]      io_hosts_1_d_bits_param_o,  // 输出 hosts d 位域 param
  output wire [3:0]      io_hosts_1_d_bits_size_o,  // 输出 hosts d 位域 长度
  output wire [5:0]      io_hosts_1_d_bits_source_o,  // 输出 hosts d 位域 源
  output wire            io_hosts_1_d_bits_sink_o,  // 输出 hosts d 位域 sink
  output wire [127:0]    io_hosts_1_d_bits_data_o,  // 输出 hosts d 位域 数据
  output wire            io_hosts_1_d_bits_error_o,  // 输出 hosts d 位域 错误

  // hosts_2_a
  output wire            io_hosts_2_a_ready_o,  // 输出 hosts a 就绪
  input  wire            io_hosts_2_a_valid_i,  // 输入 hosts a 有效
  input  wire [5:0]      io_hosts_2_a_bits_source_i,  // 输入 hosts a 位域 源
  input  wire [31:0]     io_hosts_2_a_bits_address_i,  // 输入 hosts a 位域 地址

  // hosts_2_d
  input  wire            io_hosts_2_d_ready_i,  // 输入 hosts d 就绪
  output wire            io_hosts_2_d_valid_o,  // 输出 hosts d 有效
  output wire [2:0]      io_hosts_2_d_bits_opcode_o,  // 输出 hosts d 位域 操作码
  output wire [2:0]      io_hosts_2_d_bits_param_o,  // 输出 hosts d 位域 param
  output wire [3:0]      io_hosts_2_d_bits_size_o,  // 输出 hosts d 位域 长度
  output wire [5:0]      io_hosts_2_d_bits_source_o,  // 输出 hosts d 位域 源
  output wire            io_hosts_2_d_bits_sink_o,  // 输出 hosts d 位域 sink
  output wire [127:0]    io_hosts_2_d_bits_data_o,  // 输出 hosts d 位域 数据
  output wire            io_hosts_2_d_bits_error_o,  // 输出 hosts d 位域 错误

  // out_a
  input  wire            io_out_a_ready_i,  // 输入 out a 就绪
  output wire            io_out_a_valid_o,  // 输出 out a 有效
  output wire [2:0]      io_out_a_bits_opcode_o,  // 输出 out a 位域 操作码
  output wire [2:0]      io_out_a_bits_param_o,  // 输出 out a 位域 param
  output wire [3:0]      io_out_a_bits_size_o,  // 输出 out a 位域 长度
  output wire [5:0]      io_out_a_bits_source_o,  // 输出 out a 位域 源
  output wire [31:0]     io_out_a_bits_address_o,  // 输出 out a 位域 地址
  output wire [15:0]     io_out_a_bits_mask_o,  // 输出 out a 位域 掩码
  output wire [127:0]    io_out_a_bits_data_o,  // 输出 out a 位域 数据
  output wire [3:0]      io_out_a_bits_user_instr_type_o,  // 输出 out a 位域 user instr type

  // out_d
  output wire            io_out_d_ready_o,  // 输出 out d 就绪
  input  wire            io_out_d_valid_i,  // 输入 out d 有效
  input  wire [2:0]      io_out_d_bits_opcode_i,  // 输入 out d 位域 操作码
  input  wire [2:0]      io_out_d_bits_param_i,  // 输入 out d 位域 param
  input  wire [3:0]      io_out_d_bits_size_i,  // 输入 out d 位域 长度
  input  wire [5:0]      io_out_d_bits_source_i,  // 输入 out d 位域 源
  input  wire            io_out_d_bits_sink_i,  // 输入 out d 位域 sink
  input  wire [127:0]    io_out_d_bits_data_i,  // 输入 out d 位域 数据
  input  wire            io_out_d_bits_error_i  // 输入 out d 位域 错误
);

  wire [1:0]     owner;
  wire [3:0]     txid;

  // ① 外部标签高两位为主机号，低四位为主机内事务号。
  Arbiter3_TileLink_A_Channel arb (
    .io_in_0_ready_o              (io_hosts_0_a_ready_o),
    .io_in_0_valid_i              (io_hosts_0_a_valid_i),
    .io_in_0_bits_opcode_i        (io_hosts_0_a_bits_opcode_i),
    .io_in_0_bits_size_i          (io_hosts_0_a_bits_size_i),
    .io_in_0_bits_source_i        (io_hosts_0_a_bits_source_i[3:0]),
    .io_in_0_bits_address_i       (io_hosts_0_a_bits_address_i),
    .io_in_0_bits_mask_i          (io_hosts_0_a_bits_mask_i),
    .io_in_0_bits_data_i          (io_hosts_0_a_bits_data_i),
    .io_in_1_ready_o              (io_hosts_1_a_ready_o),
    .io_in_1_valid_i              (io_hosts_1_a_valid_i),
    .io_in_1_bits_opcode_i        (io_hosts_1_a_bits_opcode_i),
    .io_in_1_bits_param_i         (io_hosts_1_a_bits_param_i),
    .io_in_1_bits_size_i          (io_hosts_1_a_bits_size_i),
    .io_in_1_bits_source_i        (io_hosts_1_a_bits_source_i[3:0]),
    .io_in_1_bits_address_i       (io_hosts_1_a_bits_address_i),
    .io_in_1_bits_mask_i          (io_hosts_1_a_bits_mask_i),
    .io_in_1_bits_data_i          (io_hosts_1_a_bits_data_i),
    .io_in_2_ready_o              (io_hosts_2_a_ready_o),
    .io_in_2_valid_i              (io_hosts_2_a_valid_i),
    .io_in_2_bits_source_i        (io_hosts_2_a_bits_source_i[3:0]),
    .io_in_2_bits_address_i       (io_hosts_2_a_bits_address_i),
    .io_out_ready_i               (io_out_a_ready_i),
    .io_out_valid_o               (io_out_a_valid_o),
    .io_out_bits_opcode_o         (io_out_a_bits_opcode_o),
    .io_out_bits_param_o          (io_out_a_bits_param_o),
    .io_out_bits_size_o           (io_out_a_bits_size_o),
    .io_out_bits_source_o         (txid),
    .io_out_bits_address_o        (io_out_a_bits_address_o),
    .io_out_bits_mask_o           (io_out_a_bits_mask_o),
    .io_out_bits_data_o           (io_out_a_bits_data_o),
    .io_chosen_o                  (owner)
  );

  assign io_out_a_bits_source_o = {owner, txid};
  assign io_out_a_bits_user_instr_type_o = owner == 2 ? 4'h6 : 4'h9;

  // ② 应答载荷广播。只有标签命中的主机看到 valid 并能施加反压。
  wire [1:0] destination = io_out_d_bits_source_i[5:4];
  assign io_hosts_0_d_valid_o = io_out_d_valid_i && destination == 0;
  assign io_hosts_0_d_bits_opcode_o = io_out_d_bits_opcode_i;
  assign io_hosts_0_d_bits_param_o = io_out_d_bits_param_i;
  assign io_hosts_0_d_bits_size_o = io_out_d_bits_size_i;
  assign io_hosts_0_d_bits_source_o = {2'b0, io_out_d_bits_source_i[3:0]};
  assign io_hosts_0_d_bits_sink_o = io_out_d_bits_sink_i;
  assign io_hosts_0_d_bits_data_o = io_out_d_bits_data_i;
  assign io_hosts_0_d_bits_error_o = io_out_d_bits_error_i;

  assign io_hosts_1_d_valid_o = io_out_d_valid_i && destination == 1;
  assign io_hosts_1_d_bits_opcode_o = io_out_d_bits_opcode_i;
  assign io_hosts_1_d_bits_param_o = io_out_d_bits_param_i;
  assign io_hosts_1_d_bits_size_o = io_out_d_bits_size_i;
  assign io_hosts_1_d_bits_source_o = {2'b0, io_out_d_bits_source_i[3:0]};
  assign io_hosts_1_d_bits_sink_o = io_out_d_bits_sink_i;
  assign io_hosts_1_d_bits_data_o = io_out_d_bits_data_i;
  assign io_hosts_1_d_bits_error_o = io_out_d_bits_error_i;

  assign io_hosts_2_d_valid_o = io_out_d_valid_i && destination == 2;
  assign io_hosts_2_d_bits_opcode_o = io_out_d_bits_opcode_i;
  assign io_hosts_2_d_bits_param_o = io_out_d_bits_param_i;
  assign io_hosts_2_d_bits_size_o = io_out_d_bits_size_i;
  assign io_hosts_2_d_bits_source_o = {2'b0, io_out_d_bits_source_i[3:0]};
  assign io_hosts_2_d_bits_sink_o = io_out_d_bits_sink_i;
  assign io_hosts_2_d_bits_data_o = io_out_d_bits_data_i;
  assign io_hosts_2_d_bits_error_o = io_out_d_bits_error_i;

  assign io_out_d_ready_o = destination == 0 ? io_hosts_0_d_ready_i :
                          destination == 1 ? io_hosts_1_d_ready_i :
                          destination == 2 && io_hosts_2_d_ready_i;
endmodule
