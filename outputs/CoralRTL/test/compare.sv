// 同一组输入同时送给 Chisel 原版和手写版。每个上升沿之后检查。
module compare;
  bit clock, reset;
  reg [3:0] req;
  reg [4:0] rd [0:3];
  reg [2:0] op [0:3];
  reg [31:0] rs1 [0:3], rs2 [0:3];
  wire [3:1] ready, gold_ready;
  wire valid, gold_valid;
  wire [4:0] addr, gold_addr;
  wire [31:0] data, gold_data;
  integer n, i, writes;

  Mlu dut(
      clock,
      reset,
      req[0],
      rd[0],
      op[0],
      ready[1],
      req[1],
      rd[1],
      op[1],
      ready[2],
      req[2],
      rd[2],
      op[2],
      ready[3],
      req[3],
      rd[3],
      op[3],
      1'b1, rs1[0],
      1'b1, rs1[1],
      1'b1, rs1[2],
      1'b1, rs1[3],
      1'b1, rs2[0],
      1'b1, rs2[1],
      1'b1, rs2[2],
      1'b1, rs2[3],
      valid,
      addr,
      data);
  MluRef original(
      clock,
      reset,
      req[0],
      rd[0],
      op[0],
      gold_ready[1],
      req[1],
      rd[1],
      op[1],
      gold_ready[2],
      req[2],
      rd[2],
      op[2],
      gold_ready[3],
      req[3],
      rd[3],
      op[3],
      1'b1, rs1[0],
      1'b1, rs1[1],
      1'b1, rs1[2],
      1'b1, rs1[3],
      1'b1, rs2[0],
      1'b1, rs2[1],
      1'b1, rs2[2],
      1'b1, rs2[3],
      gold_valid,
      gold_addr,
      gold_data);

  initial begin
    writes = 0;
    for (n = 0; n < 20000; n = n + 1) begin
      reset = (n % 401 == 0);
      req = (n < 160) ? n % 16 : $urandom;
      for (i = 0; i < 4; i = i + 1) begin
        rd[i] = $urandom;
        op[i] = (n < 160) ? (n / 16) % 5 : $urandom_range(4,0);
        rs1[i] = (n < 160) ? 32'h80000000 : $urandom;
        rs2[i] = (n < 160) ? 32'hffffffff : $urandom;
      end
      #5 clock = 1;
      #1;
      if ({ready,valid} !== {gold_ready,gold_valid})
        $fatal(1,"handshake mismatch cycle %0d",n);
      if (valid) begin
        writes = writes + 1;
        if ({addr,data} !== {gold_addr,gold_data})
          $fatal(1,"write mismatch cycle %0d",n);
      end
      #4 clock = 0;
    end
    if (writes < 17000) $fatal(1,"insufficient writes");
    $display("PASS 20000 cycles, %0d writes",writes);
  end
endmodule
