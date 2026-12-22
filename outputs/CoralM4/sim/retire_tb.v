// 以原始 Zvt 循环为参照，比较所有 8192 位，包括无效行和多端口冲突。
module retire_tb;
  reg valid;
  reg [17239:0] info;
  reg [8191:0] expected;
  wire [8191:0] actual;
  integer n, i, j, h, p, word;
  M4TileRetire dut(valid, info, actual);

  initial begin
    for (n = 0; n < 200; n = n + 1) begin
      valid = (n % 17 != 0);
      for (word = 0; word < 539; word = word + 1)
        info[word*32 +: 32] = $random;
      if (n == 1) info = {17240{1'b1}};
      if (n == 2) info = 0;
      expected = {8192{1'bx}};
      for (i = 0; i < 4; i = i + 1)
        for (j = 0; j < 4; j = j + 1)
          for (h = 0; h < 8; h = h + 1) begin
            p = 8*i+h;
            if (valid && info[j*4310 + 4224+p])
              expected[(16*i + info[j*4310+4096+p*4 +: 4])*128 +: 128] =
                  info[j*4310+p*128 +: 128];
          end
      #1;
      if (expected !== actual) $fatal(1, "retire mismatch %0d",n);
    end
    $display("PASS: 200 retirement packets, 8192 bits each");
  end
endmodule
