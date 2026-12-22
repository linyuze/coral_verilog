// 逐字节参考模型。每三拍强制四个提交口指向同一行，包含重叠字节写入。
module vrf_tb;
  reg clk = 0;
  reg rst_n = 1;
  reg [29:0] index;
  reg [4:0] pmt;
  reg [3:0] valid;
  reg [723:0] records;
  wire [4095:0] contents;
  wire [767:0] reads;
  wire [127:0] mask, permute;
  reg [4095:0] golden, touched, written;
  integer n, k, j, offset;
  rvv_backend_vrf dut(clk, rst_n, index, reads, mask, pmt, permute, valid, records, contents);

  initial begin
    #1 rst_n = 0;
    #1 rst_n = 1;
    golden = 0;
    for (n = 0; n < 1000; n = n + 1) begin
      valid = $random;
      index = $random;
      pmt = $random;
      for (k = 0; k < 23; k = k + 1)
        records[k*32 +: 32] = $random;
      touched = 0;
      written = 0;
      for (k = 0; k < 4; k = k + 1) begin
        if (n % 3 == 0) records[k*181+144 +: 5] = n % 32;
        for (j = 0; j < 16; j = j + 1)
          if (valid[k] && records[k*181+j]) begin
            offset = 128 * records[k*181+144 +: 5] + j*8;
            touched[offset +: 8] = 8'hff;
            written[offset +: 8] = written[offset +: 8] | records[k*181+16+j*8 +: 8];
          end
      end
      golden = (golden & ~touched) | written;
      #2 clk = 1;
      #2;
      if (contents !== golden || mask !== golden[127:0] ||
          permute !== golden[128*pmt +: 128]) $fatal(1, "VRF mismatch %0d", n);
      for (j = 0; j < 6; j = j + 1)
        if (reads[j*128 +: 128] !== golden[128*index[j*5 +: 5] +: 128])
          $fatal(1, "VRF read mismatch %0d", n);
      clk = 0;
    end
    $display("PASS: 1000 VRF cycles, four commit ports and all read paths");
  end
endmodule
