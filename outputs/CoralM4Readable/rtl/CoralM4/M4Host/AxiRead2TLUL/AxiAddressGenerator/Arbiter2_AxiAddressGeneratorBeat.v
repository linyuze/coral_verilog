// Coral M4 · Arbiter2_AxiAddressGeneratorBeat
// 2 路固定优先级仲裁。0 号最高，ready 逆向返回。
module Arbiter2_AxiAddressGeneratorBeat (

  // in_0
  output wire            io_in_0_ready_o,  // 输出 in 就绪
  input  wire            io_in_0_valid_i,  // 输入 in 有效
  input  wire [31:0]     io_in_0_bits_addr_addr_i,  // 输入 in 位域 地址 地址
  input  wire [2:0]      io_in_0_bits_addr_prot_i,  // 输入 in 位域 地址 保护属性
  input  wire [5:0]      io_in_0_bits_addr_id_i,  // 输入 in 位域 地址 编号
  input  wire [7:0]      io_in_0_bits_addr_len_i,  // 输入 in 位域 地址 长度
  input  wire [2:0]      io_in_0_bits_addr_size_i,  // 输入 in 位域 地址 长度
  input  wire [1:0]      io_in_0_bits_addr_burst_i,  // 输入 in 位域 地址 突发类型
  input  wire            io_in_0_bits_addr_lock_i,  // 输入 in 位域 地址 锁定
  input  wire [3:0]      io_in_0_bits_addr_cache_i,  // 输入 in 位域 地址 缓存属性
  input  wire [3:0]      io_in_0_bits_addr_qos_i,  // 输入 in 位域 地址 服务质量
  input  wire [3:0]      io_in_0_bits_addr_region_i,  // 输入 in 位域 地址 区域
  input  wire [31:0]     io_in_0_bits_wrapMask_i,  // 输入 in 位域

  // in_1
  output wire            io_in_1_ready_o,  // 输出 in 就绪
  input  wire            io_in_1_valid_i,  // 输入 in 有效
  input  wire [31:0]     io_in_1_bits_addr_addr_i,  // 输入 in 位域 地址 地址
  input  wire [2:0]      io_in_1_bits_addr_prot_i,  // 输入 in 位域 地址 保护属性
  input  wire [5:0]      io_in_1_bits_addr_id_i,  // 输入 in 位域 地址 编号
  input  wire [7:0]      io_in_1_bits_addr_len_i,  // 输入 in 位域 地址 长度
  input  wire [2:0]      io_in_1_bits_addr_size_i,  // 输入 in 位域 地址 长度
  input  wire [1:0]      io_in_1_bits_addr_burst_i,  // 输入 in 位域 地址 突发类型
  input  wire            io_in_1_bits_addr_lock_i,  // 输入 in 位域 地址 锁定
  input  wire [3:0]      io_in_1_bits_addr_cache_i,  // 输入 in 位域 地址 缓存属性
  input  wire [3:0]      io_in_1_bits_addr_qos_i,  // 输入 in 位域 地址 服务质量
  input  wire [3:0]      io_in_1_bits_addr_region_i,  // 输入 in 位域 地址 区域
  input  wire [31:0]     io_in_1_bits_wrapMask_i,  // 输入 in 位域

  // out
  input  wire            io_out_ready_i,  // 输入 out 就绪
  output wire            io_out_valid_o,  // 输出 out 有效
  output wire [31:0]     io_out_bits_addr_addr_o,  // 输出 out 位域 地址 地址
  output wire [2:0]      io_out_bits_addr_prot_o,  // 输出 out 位域 地址 保护属性
  output wire [5:0]      io_out_bits_addr_id_o,  // 输出 out 位域 地址 编号
  output wire [7:0]      io_out_bits_addr_len_o,  // 输出 out 位域 地址 长度
  output wire [2:0]      io_out_bits_addr_size_o,  // 输出 out 位域 地址 长度
  output wire [1:0]      io_out_bits_addr_burst_o,  // 输出 out 位域 地址 突发类型
  output wire            io_out_bits_addr_lock_o,  // 输出 out 位域 地址 锁定
  output wire [3:0]      io_out_bits_addr_cache_o,  // 输出 out 位域 地址 缓存属性
  output wire [3:0]      io_out_bits_addr_qos_o,  // 输出 out 位域 地址 服务质量
  output wire [3:0]      io_out_bits_addr_region_o,  // 输出 out 位域 地址 区域
  output wire [31:0]     io_out_bits_wrapMask_o  // 输出 out 位域
);

  // 01 自低编号向高编号传递许可。只有排在前面的请求会阻挡本路。
  wire [2:0] eligible;
  assign eligible[0] = 1'b1;
  assign eligible[1] = eligible[0] & ~io_in_0_valid_i;
  assign eligible[2] = eligible[1] & ~io_in_1_valid_i;
  assign io_out_valid_o = ~eligible[2];

  assign io_in_0_ready_o = eligible[0] & io_out_ready_i;
  assign io_in_1_ready_o = eligible[1] & io_out_ready_i;

  // 空闲时沿用末路载荷，此时 valid 为零。
  wire  selected =
      io_in_0_valid_i ? 1'd0 :
                      1'd1;

  // 02 先把各来源补成相同格式，再用一个选择信号切换整笔事务。
  wire [98:0] payload_0 = {
      io_in_0_bits_addr_addr_i,
      io_in_0_bits_addr_prot_i,
      io_in_0_bits_addr_id_i,
      io_in_0_bits_addr_len_i,
      io_in_0_bits_addr_size_i,
      io_in_0_bits_addr_burst_i,
      io_in_0_bits_addr_lock_i,
      io_in_0_bits_addr_cache_i,
      io_in_0_bits_addr_qos_i,
      io_in_0_bits_addr_region_i,
      io_in_0_bits_wrapMask_i
  };
  wire [98:0] payload_1 = {
      io_in_1_bits_addr_addr_i,
      io_in_1_bits_addr_prot_i,
      io_in_1_bits_addr_id_i,
      io_in_1_bits_addr_len_i,
      io_in_1_bits_addr_size_i,
      io_in_1_bits_addr_burst_i,
      io_in_1_bits_addr_lock_i,
      io_in_1_bits_addr_cache_i,
      io_in_1_bits_addr_qos_i,
      io_in_1_bits_addr_region_i,
      io_in_1_bits_wrapMask_i
  };

  assign {
      io_out_bits_addr_addr_o,
      io_out_bits_addr_prot_o,
      io_out_bits_addr_id_o,
      io_out_bits_addr_len_o,
      io_out_bits_addr_size_o,
      io_out_bits_addr_burst_o,
      io_out_bits_addr_lock_o,
      io_out_bits_addr_cache_o,
      io_out_bits_addr_qos_o,
      io_out_bits_addr_region_o,
      io_out_bits_wrapMask_o
  } =
      (selected == 0) ? payload_0 :
                        payload_1;
endmodule
