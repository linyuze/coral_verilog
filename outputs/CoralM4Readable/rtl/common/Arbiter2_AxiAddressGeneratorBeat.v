// Coral M4 · Arbiter2_AxiAddressGeneratorBeat
// 2 路固定优先级仲裁。0 号最高，ready 逆向返回。
module Arbiter2_AxiAddressGeneratorBeat (

  // in_0
  output wire            io_in_0_ready,
  input  wire            io_in_0_valid,
  input  wire [31:0]     io_in_0_bits_addr_addr,
  input  wire [2:0]      io_in_0_bits_addr_prot,
  input  wire [5:0]      io_in_0_bits_addr_id,
  input  wire [7:0]      io_in_0_bits_addr_len,
  input  wire [2:0]      io_in_0_bits_addr_size,
  input  wire [1:0]      io_in_0_bits_addr_burst,
  input  wire            io_in_0_bits_addr_lock,
  input  wire [3:0]      io_in_0_bits_addr_cache,
  input  wire [3:0]      io_in_0_bits_addr_qos,
  input  wire [3:0]      io_in_0_bits_addr_region,
  input  wire [31:0]     io_in_0_bits_wrapMask,

  // in_1
  output wire            io_in_1_ready,
  input  wire            io_in_1_valid,
  input  wire [31:0]     io_in_1_bits_addr_addr,
  input  wire [2:0]      io_in_1_bits_addr_prot,
  input  wire [5:0]      io_in_1_bits_addr_id,
  input  wire [7:0]      io_in_1_bits_addr_len,
  input  wire [2:0]      io_in_1_bits_addr_size,
  input  wire [1:0]      io_in_1_bits_addr_burst,
  input  wire            io_in_1_bits_addr_lock,
  input  wire [3:0]      io_in_1_bits_addr_cache,
  input  wire [3:0]      io_in_1_bits_addr_qos,
  input  wire [3:0]      io_in_1_bits_addr_region,
  input  wire [31:0]     io_in_1_bits_wrapMask,

  // out
  input  wire            io_out_ready,
  output wire            io_out_valid,
  output wire [31:0]     io_out_bits_addr_addr,
  output wire [2:0]      io_out_bits_addr_prot,
  output wire [5:0]      io_out_bits_addr_id,
  output wire [7:0]      io_out_bits_addr_len,
  output wire [2:0]      io_out_bits_addr_size,
  output wire [1:0]      io_out_bits_addr_burst,
  output wire            io_out_bits_addr_lock,
  output wire [3:0]      io_out_bits_addr_cache,
  output wire [3:0]      io_out_bits_addr_qos,
  output wire [3:0]      io_out_bits_addr_region,
  output wire [31:0]     io_out_bits_wrapMask
);

  // 01 自低编号向高编号传递许可。只有排在前面的请求会阻挡本路。
  wire [2:0] eligible;
  assign eligible[0] = 1'b1;
  assign eligible[1] = eligible[0] & ~io_in_0_valid;
  assign eligible[2] = eligible[1] & ~io_in_1_valid;
  assign io_out_valid = ~eligible[2];

  assign io_in_0_ready = eligible[0] & io_out_ready;
  assign io_in_1_ready = eligible[1] & io_out_ready;

  // 空闲时沿用末路载荷，此时 valid 为零。
  wire  selected =
      io_in_0_valid ? 1'd0 :
                      1'd1;

  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [98:0] payload_0 = {
      io_in_0_bits_addr_addr,
      io_in_0_bits_addr_prot,
      io_in_0_bits_addr_id,
      io_in_0_bits_addr_len,
      io_in_0_bits_addr_size,
      io_in_0_bits_addr_burst,
      io_in_0_bits_addr_lock,
      io_in_0_bits_addr_cache,
      io_in_0_bits_addr_qos,
      io_in_0_bits_addr_region,
      io_in_0_bits_wrapMask
  };
  wire [98:0] payload_1 = {
      io_in_1_bits_addr_addr,
      io_in_1_bits_addr_prot,
      io_in_1_bits_addr_id,
      io_in_1_bits_addr_len,
      io_in_1_bits_addr_size,
      io_in_1_bits_addr_burst,
      io_in_1_bits_addr_lock,
      io_in_1_bits_addr_cache,
      io_in_1_bits_addr_qos,
      io_in_1_bits_addr_region,
      io_in_1_bits_wrapMask
  };

  assign {
      io_out_bits_addr_addr,
      io_out_bits_addr_prot,
      io_out_bits_addr_id,
      io_out_bits_addr_len,
      io_out_bits_addr_size,
      io_out_bits_addr_burst,
      io_out_bits_addr_lock,
      io_out_bits_addr_cache,
      io_out_bits_addr_qos,
      io_out_bits_addr_region,
      io_out_bits_wrapMask
  } =
      (selected == 0) ? payload_0 :
                        payload_1;
endmodule
