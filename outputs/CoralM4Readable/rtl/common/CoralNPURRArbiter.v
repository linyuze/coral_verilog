// Coral M4 · CoralNPURRArbiter
// 原始实现  hdl/chisel/src/common/CoralNPUArbiter.scala
// 双路轮询仲裁。
module CoralNPURRArbiter (
  input  wire            clock,
  input  wire            reset,

  // in_0
  output wire            io_in_0_ready,
  input  wire            io_in_0_valid,
  input  wire [31:0]     io_in_0_bits_address,
  input  wire [31:0]     io_in_0_bits_data,
  input  wire [1:0]      io_in_0_bits_op,

  // in_1
  output wire            io_in_1_ready,
  input  wire            io_in_1_valid,
  input  wire [31:0]     io_in_1_bits_address,
  input  wire [31:0]     io_in_1_bits_data,
  input  wire [1:0]      io_in_1_bits_op,

  // out
  input  wire            io_out_ready,
  output wire            io_out_valid,
  output wire [31:0]     io_out_bits_address,
  output wire [31:0]     io_out_bits_data,
  output wire [1:0]      io_out_bits_op,
  output wire            io_chosen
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

  assign io_chosen = choose_one;

  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [65:0] payload_0 = {
      io_in_0_bits_address,
      io_in_0_bits_data,
      io_in_0_bits_op
  };
  wire [65:0] payload_1 = {
      io_in_1_bits_address,
      io_in_1_bits_data,
      io_in_1_bits_op
  };

  assign {
      io_out_bits_address,
      io_out_bits_data,
      io_out_bits_op
  } =
      (choose_one == 0) ? payload_0 :
                        payload_1;
endmodule
