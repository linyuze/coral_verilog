// Coral M4 · ram_2x135
// 2 项 × 135 位。同步写入，异步读出。R0_clk_i 仅保留接口兼容性。
module ram_2x135 (
  input  wire            R0_addr_i,  // 输入 R 地址
  input  wire            R0_en_i,  // 输入 R 使能
  input  wire            R0_clk_i,  // 输入 R 时钟
  output wire [134:0]    R0_data_o,  // 输出 R 数据
  input  wire            W0_addr_i,  // 输入 W 地址
  input  wire            W0_en_i,  // 输入 W 使能
  input  wire            W0_clk_i,  // 输入 W 时钟
  input  wire [134:0]    W0_data_i  // 输入 W 数据
);

  reg [134:0] words [0:1];

  // 读地址由队列读指针直接给出，不额外延迟一拍。
  assign R0_data_o = R0_en_i ? words[R0_addr_i] : 135'bx;

  always @(posedge W0_clk_i)
    if (W0_en_i) words[W0_addr_i] <= W0_data_i;
endmodule
