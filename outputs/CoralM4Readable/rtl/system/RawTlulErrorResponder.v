// Coral M4 · RawTlulErrorResponder
// 原始实现  hdl/chisel/src/bus/RawTlulErrorResponder.scala
// 地址未命中 → 保存请求标签 → 返回错误。一次只服务一个请求。
module RawTlulErrorResponder (
  input  wire            clock,
  input  wire            reset,

  // tl_h_a
  output wire            io_tl_h_a_ready,
  input  wire            io_tl_h_a_valid,
  input  wire [2:0]      io_tl_h_a_bits_opcode,
  input  wire [3:0]      io_tl_h_a_bits_size,
  input  wire [5:0]      io_tl_h_a_bits_source,

  // tl_h_d
  input  wire            io_tl_h_d_ready,
  output wire            io_tl_h_d_valid,
  output wire [2:0]      io_tl_h_d_bits_opcode,
  output wire [3:0]      io_tl_h_d_bits_size,
  output wire [5:0]      io_tl_h_d_bits_source,
  output wire            io_tl_h_d_bits_error
);

  reg pending, error, read_request;
  reg [3:0] size;
  reg [5:0] source;
  assign io_tl_h_a_ready = !pending;
  wire accept = io_tl_h_a_valid && io_tl_h_a_ready;

  always @(posedge clock or posedge reset) begin
    if (reset) pending <= 0;
    else pending <= accept || (pending && !io_tl_h_d_ready);
  end

  always @(posedge clock or posedge reset) begin
    if (reset) error <= 0;
    else error <= 1'b1;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) read_request <= 0;
    else if (accept) read_request <= io_tl_h_a_bits_opcode == 3'd4;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) size <= 0;
    else if (accept) size <= io_tl_h_a_bits_size;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) source <= 0;
    else if (accept) source <= io_tl_h_a_bits_source;
  end


  // 读请求仍需 AccessAckData 操作码，错误由独立 error 位表示。
  assign io_tl_h_d_valid       = pending;
  assign io_tl_h_d_bits_error  = error;
  assign io_tl_h_d_bits_size   = size;
  assign io_tl_h_d_bits_source = source;
  assign io_tl_h_d_bits_opcode = {2'b0, read_request};
endmodule
