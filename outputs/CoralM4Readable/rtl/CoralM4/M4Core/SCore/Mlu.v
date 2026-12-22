// 原始实现  hdl/chisel/src/coralnpu/scalar/Mlu.scala
// Copyright 2023 Google LLC
// SPDX-License-Identifier: Apache-2.0
// 由 scalar/Mlu.scala 改写，接口与生产配置的 FIRRTL 优化结果一致。
// 时刻       N 上升沿之前       N → N+1                  N+1 上升沿之后
// 指令 A     S1 选通道    ──►   S2 读该通道的源数并乘   ──► S3 写回
// 指令 B                       S1 可同时接收下一条         S2 乘法
// rd.ready 在这里恒为 1，lane 0 总能接收。两个常量端口已被上游消去。
`default_nettype none
module Mlu(
  input         clock_i,  // 输入 时钟
                reset_i,  // 输入 复位
                io_req_0_valid_i,  // 输入 请求 有效
  input  [4:0]  io_req_0_bits_addr_i,  // 输入 请求 位域 地址
  input  [2:0]  io_req_0_bits_op_i,  // 输入 请求 位域 操作码
  output        io_req_1_ready_o,  // 输出 请求 就绪
  input         io_req_1_valid_i,  // 输入 请求 有效
  input  [4:0]  io_req_1_bits_addr_i,  // 输入 请求 位域 地址
  input  [2:0]  io_req_1_bits_op_i,  // 输入 请求 位域 操作码
  output        io_req_2_ready_o,  // 输出 请求 就绪
  input         io_req_2_valid_i,  // 输入 请求 有效
  input  [4:0]  io_req_2_bits_addr_i,  // 输入 请求 位域 地址
  input  [2:0]  io_req_2_bits_op_i,  // 输入 请求 位域 操作码
  output        io_req_3_ready_o,  // 输出 请求 就绪
  input         io_req_3_valid_i,  // 输入 请求 有效
  input  [4:0]  io_req_3_bits_addr_i,  // 输入 请求 位域 地址
  input  [2:0]  io_req_3_bits_op_i,  // 输入 请求 位域 操作码
  input         io_rs1_0_valid_i,  // 输入 rs 有效
  input  [31:0] io_rs1_0_data_i,  // 输入 rs 数据
  input         io_rs1_1_valid_i,  // 输入 rs 有效
  input  [31:0] io_rs1_1_data_i,  // 输入 rs 数据
  input         io_rs1_2_valid_i,  // 输入 rs 有效
  input  [31:0] io_rs1_2_data_i,  // 输入 rs 数据
  input         io_rs1_3_valid_i,  // 输入 rs 有效
  input  [31:0] io_rs1_3_data_i,  // 输入 rs 数据
  input         io_rs2_0_valid_i,  // 输入 rs 有效
  input  [31:0] io_rs2_0_data_i,  // 输入 rs 数据
  input         io_rs2_1_valid_i,  // 输入 rs 有效
  input  [31:0] io_rs2_1_data_i,  // 输入 rs 数据
  input         io_rs2_2_valid_i,  // 输入 rs 有效
  input  [31:0] io_rs2_2_data_i,  // 输入 rs 数据
  input         io_rs2_3_valid_i,  // 输入 rs 有效
  input  [31:0] io_rs2_3_data_i,  // 输入 rs 数据
  output        io_rd_valid_o,  // 输出 读 有效
  output [4:0]  io_rd_bits_addr_o,  // 输出 读 位域 地址
  output [31:0] io_rd_bits_data_o  // 输出 读 位域 数据
);

  localparam [2:0] MUL    = 3'd0,  // 低半部分与符号无关
                   MULH   = 3'd1,  // 有符号 × 有符号
                   MULHSU = 3'd2,  // 有符号 × 无符号
                   MULHU  = 3'd3,  // 无符号 × 无符号
                   MULW   = 3'd4;  // RV32 下与 MUL 相同

  // S1 ── 固定优先级 0 > 1 > 2 > 3。ready 只看排在前面的请求。
  assign io_req_1_ready_o = ~io_req_0_valid_i;
  assign io_req_2_ready_o = io_req_1_ready_o & ~io_req_1_valid_i;
  assign io_req_3_ready_o = io_req_2_ready_o & ~io_req_2_valid_i;

  wire [3:0] grant;
  assign grant[0] = io_req_0_valid_i;
  assign grant[1] = io_req_1_valid_i & io_req_1_ready_o;
  assign grant[2] = io_req_2_valid_i & io_req_2_ready_o;
  assign grant[3] = io_req_3_valid_i & io_req_3_ready_o;

  wire s1_valid = |grant;
  wire [4:0] s1_rd = grant[0] ? io_req_0_bits_addr_i :
                     grant[1] ? io_req_1_bits_addr_i :
                     grant[2] ? io_req_2_bits_addr_i : io_req_3_bits_addr_i;
  wire [2:0] s1_op = grant[0] ? io_req_0_bits_op_i :
                     grant[1] ? io_req_1_bits_op_i :
                     grant[2] ? io_req_2_bits_op_i : io_req_3_bits_op_i;

  // S1 → S2 | 空拍仅清有效位。地址、操作码、通道保持，避免无效翻转。
  reg       s2_valid;
  reg [3:0] s2_lane;
  reg [4:0] s2_rd;
  reg [2:0] s2_op;

  always @(posedge clock_i or posedge reset_i)
    if (reset_i) s2_valid <= 1'b0;
    else       s2_valid <= s1_valid;

  always @(posedge clock_i)
    if (s1_valid) s2_lane <= grant;

  always @(posedge clock_i)
    if (s1_valid) s2_rd <= s1_rd;

  always @(posedge clock_i)
    if (s1_valid) s2_op <= s1_op;

  // S2 ── 寄存器堆比命令晚一拍。必须使用已经锁存的通道号。
  // rs*_valid 供原设计的断言检查，不能用来停顿流水线。
  wire [3:0] pick = s2_lane & {4{s2_valid}};
  wire [31:0] rs1 =
      ({32{pick[0]}} & io_rs1_0_data_i) |
      ({32{pick[1]}} & io_rs1_1_data_i) |
      ({32{pick[2]}} & io_rs1_2_data_i) |
      ({32{pick[3]}} & io_rs1_3_data_i);
  wire [31:0] rs2 =
      ({32{pick[0]}} & io_rs2_0_data_i) |
      ({32{pick[1]}} & io_rs2_1_data_i) |
      ({32{pick[2]}} & io_rs2_2_data_i) |
      ({32{pick[3]}} & io_rs2_3_data_i);
  // 先各扩展一位，统一交给一个有符号乘法器。两个额外高位不写回。
  wire sign_a = (s2_op == MULH) | (s2_op == MULHSU);
  wire sign_b = (s2_op == MULH);
  wire signed [32:0] lhs = {sign_a & rs1[31], rs1};
  wire signed [32:0] rhs = {sign_b & rs2[31], rs2};
  wire signed [65:0] product = lhs * rhs;

  // S2 → S3 | 目的寄存器和乘积始终同行，支持每拍一条。
  reg        s3_valid;
  reg [4:0]  s3_rd;
  reg [2:0]  s3_op;
  reg [65:0] s3_product;

  always @(posedge clock_i or posedge reset_i)
    if (reset_i) s3_valid <= 1'b0;
    else       s3_valid <= s2_valid;

  always @(posedge clock_i)
    if (s2_valid) s3_rd <= s2_rd;

  always @(posedge clock_i)
    if (s2_valid) s3_op <= s2_op;

  always @(posedge clock_i)
    if (s2_valid) s3_product <= product;

  // S3 ── 只在 valid 为 1 时消费地址和数据。高半从 bit 63 开始。
  wire take_low = (s3_op == MUL) | (s3_op == MULW);
  assign io_rd_valid_o     = s3_valid;
  assign io_rd_bits_addr_o = s3_rd;
  assign io_rd_bits_data_o = take_low ? s3_product[31:0] : s3_product[63:32];
endmodule
`default_nettype wire
