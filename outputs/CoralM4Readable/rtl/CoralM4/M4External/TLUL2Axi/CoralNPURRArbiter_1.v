// Coral M4 · CoralNPURRArbiter_1
// 原始实现  hdl/chisel/src/common/CoralNPUArbiter.scala
// 双路轮询仲裁。
module CoralNPURRArbiter_1 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // in_0
  output wire            io_in_0_ready_o,  // 输出 in 就绪
  input  wire            io_in_0_valid_i,  // 输入 in 有效
  input  wire [3:0]      io_in_0_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_0_bits_source_i,  // 输入 in 位域 源
  input  wire [127:0]    io_in_0_bits_data_i,  // 输入 in 位域 数据
  input  wire            io_in_0_bits_error_i,  // 输入 in 位域 错误

  // in_1
  output wire            io_in_1_ready_o,  // 输出 in 就绪
  input  wire            io_in_1_valid_i,  // 输入 in 有效
  input  wire [3:0]      io_in_1_bits_size_i,  // 输入 in 位域 长度
  input  wire [5:0]      io_in_1_bits_source_i,  // 输入 in 位域 源
  input  wire            io_in_1_bits_error_i,  // 输入 in 位域 错误

  // out
  input  wire            io_out_ready_i,  // 输入 out 就绪
  output wire            io_out_valid_o,  // 输出 out 有效
  output wire [2:0]      io_out_bits_opcode_o,  // 输出 out 位域 操作码
  output wire [3:0]      io_out_bits_size_o,  // 输出 out 位域 长度
  output wire [5:0]      io_out_bits_source_o,  // 输出 out 位域 源
  output wire [127:0]    io_out_bits_data_o,  // 输出 out 位域 数据
  output wire            io_out_bits_error_o  // 输出 out 位域 错误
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


  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [141:0] payload_0 = {
      3'd1,
      io_in_0_bits_size_i,
      io_in_0_bits_source_i,
      io_in_0_bits_data_i,
      io_in_0_bits_error_i
  };
  wire [141:0] payload_1 = {
      3'd0,
      io_in_1_bits_size_i,
      io_in_1_bits_source_i,
      128'd0,
      io_in_1_bits_error_i
  };

  assign {
      io_out_bits_opcode_o,
      io_out_bits_size_o,
      io_out_bits_source_o,
      io_out_bits_data_o,
      io_out_bits_error_o
  } =
      (choose_one == 0) ? payload_0 :
                        payload_1;
endmodule
