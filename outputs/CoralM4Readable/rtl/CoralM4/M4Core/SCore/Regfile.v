// Coral M4 · Regfile
// 原始实现  hdl/chisel/src/coralnpu/scalar/Regfile.scala
// 整数寄存器堆 · 六路写回 → 31 个可写字和常零 x0 → 四组双读口。
// 分两条路径追踪同拍读写。stored 为当前值，forwarded 为旁路后的值。
module Regfile (
  input  wire            clock,
  input  wire            reset,
  input  wire            io_readAddr_0_valid,
  input  wire [4:0]      io_readAddr_0_addr,
  input  wire            io_readAddr_1_valid,
  input  wire [4:0]      io_readAddr_1_addr,
  input  wire            io_readAddr_2_valid,
  input  wire [4:0]      io_readAddr_2_addr,
  input  wire            io_readAddr_3_valid,
  input  wire [4:0]      io_readAddr_3_addr,
  input  wire            io_readAddr_4_valid,
  input  wire [4:0]      io_readAddr_4_addr,
  input  wire            io_readAddr_5_valid,
  input  wire [4:0]      io_readAddr_5_addr,
  input  wire            io_readAddr_6_valid,
  input  wire [4:0]      io_readAddr_6_addr,
  input  wire            io_readAddr_7_valid,
  input  wire [4:0]      io_readAddr_7_addr,
  input  wire            io_readSet_0_valid,
  input  wire [31:0]     io_readSet_0_value,
  input  wire            io_readSet_1_valid,
  input  wire [31:0]     io_readSet_1_value,
  input  wire            io_readSet_2_valid,
  input  wire [31:0]     io_readSet_2_value,
  input  wire            io_readSet_3_valid,
  input  wire [31:0]     io_readSet_3_value,
  input  wire            io_readSet_4_valid,
  input  wire [31:0]     io_readSet_4_value,
  input  wire            io_readSet_5_valid,
  input  wire [31:0]     io_readSet_5_value,
  input  wire            io_readSet_6_valid,
  input  wire [31:0]     io_readSet_6_value,
  input  wire            io_readSet_7_valid,
  input  wire [31:0]     io_readSet_7_value,
  input  wire            io_writeAddr_0_valid,
  input  wire [4:0]      io_writeAddr_0_addr,
  input  wire            io_writeAddr_1_valid,
  input  wire [4:0]      io_writeAddr_1_addr,
  input  wire            io_writeAddr_2_valid,
  input  wire [4:0]      io_writeAddr_2_addr,
  input  wire            io_writeAddr_3_valid,
  input  wire [4:0]      io_writeAddr_3_addr,
  input  wire [31:0]     io_busAddr_0_immed,
  input  wire [31:0]     io_busAddr_1_immed,
  input  wire [31:0]     io_busAddr_2_immed,
  input  wire [31:0]     io_busAddr_3_immed,
  output wire [31:0]     io_target_0_data,
  output wire [31:0]     io_target_1_data,
  output wire [31:0]     io_target_2_data,
  output wire [31:0]     io_target_3_data,

  // busPort
  output wire [31:0]     io_busPort_addr_0,
  output wire [31:0]     io_busPort_addr_1,
  output wire [31:0]     io_busPort_addr_2,
  output wire [31:0]     io_busPort_addr_3,
  output wire [31:0]     io_busPort_data_0,
  output wire [31:0]     io_busPort_data_1,
  output wire [31:0]     io_busPort_data_2,
  output wire [31:0]     io_busPort_data_3,
  input  wire [4:0]      io_debugBusPort_idx,
  output wire [31:0]     io_debugBusPort_data,
  input  wire            io_debugWriteValid,
  output wire            io_readData_0_valid,
  output wire [31:0]     io_readData_0_data,
  output wire            io_readData_1_valid,
  output wire [31:0]     io_readData_1_data,
  output wire            io_readData_2_valid,
  output wire [31:0]     io_readData_2_data,
  output wire            io_readData_3_valid,
  output wire [31:0]     io_readData_3_data,
  output wire            io_readData_4_valid,
  output wire [31:0]     io_readData_4_data,
  output wire            io_readData_5_valid,
  output wire [31:0]     io_readData_5_data,
  output wire            io_readData_6_valid,
  output wire [31:0]     io_readData_6_data,
  output wire            io_readData_7_valid,
  output wire [31:0]     io_readData_7_data,

  // writeData_0
  input  wire            io_writeData_0_valid,
  input  wire [4:0]      io_writeData_0_bits_addr,
  input  wire [31:0]     io_writeData_0_bits_data,

  // writeData_1
  input  wire            io_writeData_1_valid,
  input  wire [4:0]      io_writeData_1_bits_addr,
  input  wire [31:0]     io_writeData_1_bits_data,

  // writeData_2
  input  wire            io_writeData_2_valid,
  input  wire [4:0]      io_writeData_2_bits_addr,
  input  wire [31:0]     io_writeData_2_bits_data,

  // writeData_3
  input  wire            io_writeData_3_valid,
  input  wire [4:0]      io_writeData_3_bits_addr,
  input  wire [31:0]     io_writeData_3_bits_data,

  // writeData_4
  input  wire            io_writeData_4_valid,
  input  wire [4:0]      io_writeData_4_bits_addr,
  input  wire [31:0]     io_writeData_4_bits_data,

  // writeData_5
  input  wire            io_writeData_5_valid,
  input  wire [4:0]      io_writeData_5_bits_addr,
  input  wire [31:0]     io_writeData_5_bits_data,
  input  wire            io_writeMask_1_valid,
  input  wire            io_writeMask_2_valid,
  input  wire            io_writeMask_3_valid,
  input  wire            io_writeMask_5_valid,
  input  wire            io_pipelineFlush,
  output wire [31:0]     io_scoreboard_regd,
  output wire [31:0]     io_scoreboard_comb
);

  // ① 六路写回。即使写入被屏蔽，完成通知仍会清记分牌。
  wire [31:0] completed [0:5];
  wire [31:0] update [0:5];
  assign completed[0] = io_writeData_0_valid ? 32'd1 << io_writeData_0_bits_addr : 0;
  assign update[0] = completed[0];
  assign completed[1] = io_writeData_1_valid ? 32'd1 << io_writeData_1_bits_addr : 0;
  assign update[1] = io_writeMask_1_valid ? 0 : completed[1];
  assign completed[2] = io_writeData_2_valid ? 32'd1 << io_writeData_2_bits_addr : 0;
  assign update[2] = io_writeMask_2_valid ? 0 : completed[2];
  assign completed[3] = io_writeData_3_valid ? 32'd1 << io_writeData_3_bits_addr : 0;
  assign update[3] = io_writeMask_3_valid ? 0 : completed[3];
  assign completed[4] = io_writeData_4_valid ? 32'd1 << io_writeData_4_bits_addr : 0;
  assign update[4] = completed[4];
  assign completed[5] = io_writeData_5_valid ? 32'd1 << io_writeData_5_bits_addr : 0;
  assign update[5] = io_writeMask_5_valid ? 0 : completed[5];

  // ② 每行产生一个写使能和一份写数据。按独热协议对所有命中数据做按位或。
  wire [31:0] stored [0:31];
  wire [31:0] forwarded [0:31];
  assign stored[0] = 0;
  assign forwarded[0] = 0;
  genvar r;
  generate
    for (r=1; r<32; r=r+1) begin : integer_word
      reg [31:0] value;
      wire hit = update[0][r] || update[1][r] || update[2][r] ||
                 update[3][r] || update[4][r] || update[5][r];
      wire [31:0] incoming =
          (update[0][r] ? io_writeData_0_bits_data : 32'd0) |
          (update[1][r] ? io_writeData_1_bits_data : 32'd0) |
          (update[2][r] ? io_writeData_2_bits_data : 32'd0) |
          (update[3][r] ? io_writeData_3_bits_data : 32'd0) |
          (update[4][r] ? io_writeData_4_bits_data : 32'd0) |
          (update[5][r] ? io_writeData_5_bits_data : 32'd0);
      always @(posedge clock or posedge reset) begin
        if (reset) value <= 0;
        else if (hit) value <= incoming;
      end
      assign stored[r] = value;
      assign forwarded[r] = hit ? incoming : value;
    end
  endgenerate

  // ③ 四路新目的寄存器置忙。组合查询先扣除本拍完成项，寄存查询看当前状态。
  reg [31:0] busy;
  wire [31:0] release_mask = completed[0] | completed[1] | completed[2] |
                             completed[3] | completed[4] | completed[5];
  wire [31:0] reserve_mask =
      (io_writeAddr_0_valid ? 32'd1 << io_writeAddr_0_addr : 0) |
      (io_writeAddr_1_valid ? 32'd1 << io_writeAddr_1_addr : 0) |
      (io_writeAddr_2_valid ? 32'd1 << io_writeAddr_2_addr : 0) |
      (io_writeAddr_3_valid ? 32'd1 << io_writeAddr_3_addr : 0);
  assign io_scoreboard_regd = busy;
  assign io_scoreboard_comb = busy & ~release_mask;
  wire [31:0] remaining = io_pipelineFlush ? 0 : io_scoreboard_comb;
  always @(posedge clock or posedge reset) begin
    if (reset) busy <= 0;
    else busy <= (remaining | reserve_mask) & 32'hffff_fffe;
  end


  // ④ 地址计算和调试端直接看旧值。执行端下一拍可见旁路，立即数覆盖读口。
  assign io_debugBusPort_data = stored[io_debugBusPort_idx];

  // 发射通道 0 · 偶数口供基址，奇数口供存储数据。
  assign io_busPort_addr_0 = stored[io_readAddr_0_addr] + io_busAddr_0_immed;
  assign io_target_0_data  = io_busPort_addr_0;
  assign io_busPort_data_0 = stored[io_readAddr_1_addr];

  reg valid_0;
  reg [31:0] operand_0;
  always @(posedge clock or posedge reset) begin
    if (reset) valid_0 <= 0;
    else valid_0 <= io_readAddr_0_valid || io_readSet_0_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) operand_0 <= 0;
    else if (io_readSet_0_valid) operand_0 <= io_readSet_0_value;
    else if (io_readAddr_0_valid) operand_0 <= forwarded[io_readAddr_0_addr];
  end
  assign io_readData_0_valid = valid_0;
  assign io_readData_0_data  = operand_0;

  reg valid_1;
  reg [31:0] operand_1;
  always @(posedge clock or posedge reset) begin
    if (reset) valid_1 <= 0;
    else valid_1 <= io_readAddr_1_valid || io_readSet_1_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) operand_1 <= 0;
    else if (io_readSet_1_valid) operand_1 <= io_readSet_1_value;
    else if (io_readAddr_1_valid) operand_1 <= forwarded[io_readAddr_1_addr];
  end
  assign io_readData_1_valid = valid_1;
  assign io_readData_1_data  = operand_1;

  // 发射通道 1 · 偶数口供基址，奇数口供存储数据。
  assign io_busPort_addr_1 = stored[io_readAddr_2_addr] + io_busAddr_1_immed;
  assign io_target_1_data  = io_busPort_addr_1;
  assign io_busPort_data_1 = stored[io_readAddr_3_addr];

  reg valid_2;
  reg [31:0] operand_2;
  always @(posedge clock or posedge reset) begin
    if (reset) valid_2 <= 0;
    else valid_2 <= io_readAddr_2_valid || io_readSet_2_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) operand_2 <= 0;
    else if (io_readSet_2_valid) operand_2 <= io_readSet_2_value;
    else if (io_readAddr_2_valid) operand_2 <= forwarded[io_readAddr_2_addr];
  end
  assign io_readData_2_valid = valid_2;
  assign io_readData_2_data  = operand_2;

  reg valid_3;
  reg [31:0] operand_3;
  always @(posedge clock or posedge reset) begin
    if (reset) valid_3 <= 0;
    else valid_3 <= io_readAddr_3_valid || io_readSet_3_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) operand_3 <= 0;
    else if (io_readSet_3_valid) operand_3 <= io_readSet_3_value;
    else if (io_readAddr_3_valid) operand_3 <= forwarded[io_readAddr_3_addr];
  end
  assign io_readData_3_valid = valid_3;
  assign io_readData_3_data  = operand_3;

  // 发射通道 2 · 偶数口供基址，奇数口供存储数据。
  assign io_busPort_addr_2 = stored[io_readAddr_4_addr] + io_busAddr_2_immed;
  assign io_target_2_data  = io_busPort_addr_2;
  assign io_busPort_data_2 = stored[io_readAddr_5_addr];

  reg valid_4;
  reg [31:0] operand_4;
  always @(posedge clock or posedge reset) begin
    if (reset) valid_4 <= 0;
    else valid_4 <= io_readAddr_4_valid || io_readSet_4_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) operand_4 <= 0;
    else if (io_readSet_4_valid) operand_4 <= io_readSet_4_value;
    else if (io_readAddr_4_valid) operand_4 <= forwarded[io_readAddr_4_addr];
  end
  assign io_readData_4_valid = valid_4;
  assign io_readData_4_data  = operand_4;

  reg valid_5;
  reg [31:0] operand_5;
  always @(posedge clock or posedge reset) begin
    if (reset) valid_5 <= 0;
    else valid_5 <= io_readAddr_5_valid || io_readSet_5_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) operand_5 <= 0;
    else if (io_readSet_5_valid) operand_5 <= io_readSet_5_value;
    else if (io_readAddr_5_valid) operand_5 <= forwarded[io_readAddr_5_addr];
  end
  assign io_readData_5_valid = valid_5;
  assign io_readData_5_data  = operand_5;

  // 发射通道 3 · 偶数口供基址，奇数口供存储数据。
  assign io_busPort_addr_3 = stored[io_readAddr_6_addr] + io_busAddr_3_immed;
  assign io_target_3_data  = io_busPort_addr_3;
  assign io_busPort_data_3 = stored[io_readAddr_7_addr];

  reg valid_6;
  reg [31:0] operand_6;
  always @(posedge clock or posedge reset) begin
    if (reset) valid_6 <= 0;
    else valid_6 <= io_readAddr_6_valid || io_readSet_6_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) operand_6 <= 0;
    else if (io_readSet_6_valid) operand_6 <= io_readSet_6_value;
    else if (io_readAddr_6_valid) operand_6 <= forwarded[io_readAddr_6_addr];
  end
  assign io_readData_6_valid = valid_6;
  assign io_readData_6_data  = operand_6;

  reg valid_7;
  reg [31:0] operand_7;
  always @(posedge clock or posedge reset) begin
    if (reset) valid_7 <= 0;
    else valid_7 <= io_readAddr_7_valid || io_readSet_7_valid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) operand_7 <= 0;
    else if (io_readSet_7_valid) operand_7 <= io_readSet_7_value;
    else if (io_readAddr_7_valid) operand_7 <= forwarded[io_readAddr_7_addr];
  end
  assign io_readData_7_valid = valid_7;
  assign io_readData_7_data  = operand_7;
endmodule
