// Coral M4 · CoralNPURRArbiter
// 原始实现  hdl/chisel/src/common/CoralNPUArbiter.scala
// 双路轮询仲裁。
module CoralNPURRArbiter (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // in_0
  output wire            io_in_0_ready_o,  // 输出 in 就绪
  input  wire            io_in_0_valid_i,  // 输入 in 有效
  input  wire [31:0]     io_in_0_bits_address_i,  // 输入 in 位域 地址
  input  wire [31:0]     io_in_0_bits_data_i,  // 输入 in 位域 数据
  input  wire [1:0]      io_in_0_bits_op_i,  // 输入 in 位域 操作码

  // in_1
  output wire            io_in_1_ready_o,  // 输出 in 就绪
  input  wire            io_in_1_valid_i,  // 输入 in 有效
  input  wire [31:0]     io_in_1_bits_address_i,  // 输入 in 位域 地址
  input  wire [31:0]     io_in_1_bits_data_i,  // 输入 in 位域 数据
  input  wire [1:0]      io_in_1_bits_op_i,  // 输入 in 位域 操作码

  // out
  input  wire            io_out_ready_i,  // 输入 out 就绪
  output wire            io_out_valid_o,  // 输出 out 有效
  output wire [31:0]     io_out_bits_address_o,  // 输出 out 位域 地址
  output wire [31:0]     io_out_bits_data_o,  // 输出 out 位域 数据
  output wire [1:0]      io_out_bits_op_o,  // 输出 out 位域 操作码
  output wire            io_chosen_o  // 输出 chosen
);

  // 同时请求时，优先服务上次未获准的一方。下游暂停时不轮转。
  reg previous;
  wire favor_one = io_in_1_valid_i & ~previous;
  wire choose_one = favor_one | ~io_in_0_valid_i;
  assign io_out_valid_o = choose_one ? io_in_1_valid_i : io_in_0_valid_i;
  assign io_in_0_ready_o = io_out_ready_i & ~favor_one;
  assign io_in_1_ready_o = io_out_ready_i & (~previous | ~io_in_0_valid_i);

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) previous <= 1'b0;
    else if (io_out_ready_i & io_out_valid_o) previous <= choose_one;
  end

  assign io_chosen_o = choose_one;

  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [65:0] payload_0 = {
      io_in_0_bits_address_i,
      io_in_0_bits_data_i,
      io_in_0_bits_op_i
  };
  wire [65:0] payload_1 = {
      io_in_1_bits_address_i,
      io_in_1_bits_data_i,
      io_in_1_bits_op_i
  };

  assign {
      io_out_bits_address_o,
      io_out_bits_data_o,
      io_out_bits_op_o
  } =
      (choose_one == 0) ? payload_0 :
                        payload_1;
endmodule
