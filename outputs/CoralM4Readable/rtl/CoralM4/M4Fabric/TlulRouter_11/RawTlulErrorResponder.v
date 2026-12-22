// Coral M4 · RawTlulErrorResponder
// 原始实现  hdl/chisel/src/bus/RawTlulErrorResponder.scala
// 地址未命中 → 保存请求标签 → 返回错误。一次只服务一个请求。
module RawTlulErrorResponder (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // tl_h_a
  output wire            io_tl_h_a_ready_o,  // 输出 tl h a 就绪
  input  wire            io_tl_h_a_valid_i,  // 输入 tl h a 有效
  input  wire [2:0]      io_tl_h_a_bits_opcode_i,  // 输入 tl h a 位域 操作码
  input  wire [3:0]      io_tl_h_a_bits_size_i,  // 输入 tl h a 位域 长度
  input  wire [5:0]      io_tl_h_a_bits_source_i,  // 输入 tl h a 位域 源

  // tl_h_d
  input  wire            io_tl_h_d_ready_i,  // 输入 tl h d 就绪
  output wire            io_tl_h_d_valid_o,  // 输出 tl h d 有效
  output wire [2:0]      io_tl_h_d_bits_opcode_o,  // 输出 tl h d 位域 操作码
  output wire [3:0]      io_tl_h_d_bits_size_o,  // 输出 tl h d 位域 长度
  output wire [5:0]      io_tl_h_d_bits_source_o,  // 输出 tl h d 位域 源
  output wire            io_tl_h_d_bits_error_o  // 输出 tl h d 位域 错误
);

  reg pending, error, read_request;
  reg [3:0] size;
  reg [5:0] source;
  assign io_tl_h_a_ready_o = !pending;
  wire accept = io_tl_h_a_valid_i && io_tl_h_a_ready_o;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) pending <= 0;
    else pending <= accept || (pending && !io_tl_h_d_ready_i);
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) error <= 0;
    else error <= 1'b1;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) read_request <= 0;
    else if (accept) read_request <= io_tl_h_a_bits_opcode_i == 3'd4;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) size <= 0;
    else if (accept) size <= io_tl_h_a_bits_size_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) source <= 0;
    else if (accept) source <= io_tl_h_a_bits_source_i;
  end


  // 读请求仍需 AccessAckData 操作码，错误由独立 error 位表示。
  assign io_tl_h_d_valid_o       = pending;
  assign io_tl_h_d_bits_error_o  = error;
  assign io_tl_h_d_bits_size_o   = size;
  assign io_tl_h_d_bits_source_o = source;
  assign io_tl_h_d_bits_opcode_o = {2'b0, read_request};
endmodule
