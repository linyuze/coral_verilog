// CoralNPU M4 | ram_2x146 | Chisel
module ram_2x146(
  input          R0_addr,
                 R0_en,
                 R0_clk,
  output [145:0] R0_data,
  input          W0_addr,
                 W0_en,
                 W0_clk,
  input  [145:0] W0_data
);

  reg [145:0] Memory[0:1];
  always @(posedge W0_clk) begin
    if (W0_en & 1'h1)
      Memory[W0_addr] <= W0_data;
  end // always @(posedge)

 // ENABLE_INITIAL_MEM_
  assign R0_data = R0_en ? Memory[R0_addr] : 146'bx;
endmodule
