// CoralNPU M4 | ram_size_8x4 | Chisel
module ram_size_8x4(
  input  [2:0] R0_addr,
  input        R0_en,
               R0_clk,
  output [3:0] R0_data,
  input  [2:0] W0_addr,
  input        W0_en,
               W0_clk,
  input  [3:0] W0_data
);

  reg [3:0] Memory[0:7];
  always @(posedge W0_clk) begin
    if (W0_en & 1'h1)
      Memory[W0_addr] <= W0_data;
  end // always @(posedge)

 // ENABLE_INITIAL_MEM_
  assign R0_data = R0_en ? Memory[R0_addr] : 4'bx;
endmodule
