// Coral M4 · CoralNPURRArbiter_1
// 原始实现  hdl/chisel/src/common/CoralNPUArbiter.scala
// 双路轮询仲裁。
module CoralNPURRArbiter_1 (
  input  wire            clock,
  input  wire            reset,

  // in_0
  output wire            io_in_0_ready,
  input  wire            io_in_0_valid,
  input  wire [3:0]      io_in_0_bits_size,
  input  wire [5:0]      io_in_0_bits_source,
  input  wire [127:0]    io_in_0_bits_data,
  input  wire            io_in_0_bits_error,

  // in_1
  output wire            io_in_1_ready,
  input  wire            io_in_1_valid,
  input  wire [3:0]      io_in_1_bits_size,
  input  wire [5:0]      io_in_1_bits_source,
  input  wire            io_in_1_bits_error,

  // out
  input  wire            io_out_ready,
  output wire            io_out_valid,
  output wire [2:0]      io_out_bits_opcode,
  output wire [3:0]      io_out_bits_size,
  output wire [5:0]      io_out_bits_source,
  output wire [127:0]    io_out_bits_data,
  output wire            io_out_bits_error
);

  // 同时请求时，优先服务上次未获准的一方。下游暂停时不轮转。
  reg previous;
  wire favor_one = io_in_1_valid & ~previous;
  wire choose_one = favor_one | ~io_in_0_valid;
  assign io_out_valid = choose_one ? io_in_1_valid : io_in_0_valid;
  assign io_in_0_ready = io_out_ready & ~favor_one;
  assign io_in_1_ready = io_out_ready & (~previous | ~io_in_0_valid);

  always @(posedge clock or posedge reset) begin
    if (reset) previous <= 1'b0;
    else if (io_out_ready & io_out_valid) previous <= choose_one;
  end


  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [141:0] payload_0 = {
      3'd1,
      io_in_0_bits_size,
      io_in_0_bits_source,
      io_in_0_bits_data,
      io_in_0_bits_error
  };
  wire [141:0] payload_1 = {
      3'd0,
      io_in_1_bits_size,
      io_in_1_bits_source,
      128'd0,
      io_in_1_bits_error
  };

  assign {
      io_out_bits_opcode,
      io_out_bits_size,
      io_out_bits_source,
      io_out_bits_data,
      io_out_bits_error
  } =
      (choose_one == 0) ? payload_0 :
                        payload_1;
endmodule
