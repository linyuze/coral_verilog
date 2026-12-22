// Coral M4 · ram_2x37
// 2 项 × 37 位。同步写入，异步读出。R0_clk 仅保留接口兼容性。
module ram_2x37 (
  input  wire            R0_addr,
  input  wire            R0_en,
  input  wire            R0_clk,
  output wire [36:0]     R0_data,
  input  wire            W0_addr,
  input  wire            W0_en,
  input  wire            W0_clk,
  input  wire [36:0]     W0_data
);

  reg [36:0] words [0:1];

  // 读地址由队列读指针直接给出，不额外延迟一拍。
  assign R0_data = R0_en ? words[R0_addr] : 37'bx;

  always @(posedge W0_clk)
    if (W0_en) words[W0_addr] <= W0_data;
endmodule
