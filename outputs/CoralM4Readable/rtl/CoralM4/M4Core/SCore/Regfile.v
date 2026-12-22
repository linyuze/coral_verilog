// Coral M4 · Regfile
// 原始实现  hdl/chisel/src/coralnpu/scalar/Regfile.scala
// 整数寄存器堆 · 六路写回 → 31 个可写字和常零 x0 → 四组双读口。
// 分两条路径追踪同拍读写。stored 为当前值，forwarded 为旁路后的值。
module Regfile (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位
  input  wire            io_readAddr_0_valid_i,  // 输入 有效
  input  wire [4:0]      io_readAddr_0_addr_i,  // 输入 地址
  input  wire            io_readAddr_1_valid_i,  // 输入 有效
  input  wire [4:0]      io_readAddr_1_addr_i,  // 输入 地址
  input  wire            io_readAddr_2_valid_i,  // 输入 有效
  input  wire [4:0]      io_readAddr_2_addr_i,  // 输入 地址
  input  wire            io_readAddr_3_valid_i,  // 输入 有效
  input  wire [4:0]      io_readAddr_3_addr_i,  // 输入 地址
  input  wire            io_readAddr_4_valid_i,  // 输入 有效
  input  wire [4:0]      io_readAddr_4_addr_i,  // 输入 地址
  input  wire            io_readAddr_5_valid_i,  // 输入 有效
  input  wire [4:0]      io_readAddr_5_addr_i,  // 输入 地址
  input  wire            io_readAddr_6_valid_i,  // 输入 有效
  input  wire [4:0]      io_readAddr_6_addr_i,  // 输入 地址
  input  wire            io_readAddr_7_valid_i,  // 输入 有效
  input  wire [4:0]      io_readAddr_7_addr_i,  // 输入 地址
  input  wire            io_readSet_0_valid_i,  // 输入 有效
  input  wire [31:0]     io_readSet_0_value_i,  // 输入 value
  input  wire            io_readSet_1_valid_i,  // 输入 有效
  input  wire [31:0]     io_readSet_1_value_i,  // 输入 value
  input  wire            io_readSet_2_valid_i,  // 输入 有效
  input  wire [31:0]     io_readSet_2_value_i,  // 输入 value
  input  wire            io_readSet_3_valid_i,  // 输入 有效
  input  wire [31:0]     io_readSet_3_value_i,  // 输入 value
  input  wire            io_readSet_4_valid_i,  // 输入 有效
  input  wire [31:0]     io_readSet_4_value_i,  // 输入 value
  input  wire            io_readSet_5_valid_i,  // 输入 有效
  input  wire [31:0]     io_readSet_5_value_i,  // 输入 value
  input  wire            io_readSet_6_valid_i,  // 输入 有效
  input  wire [31:0]     io_readSet_6_value_i,  // 输入 value
  input  wire            io_readSet_7_valid_i,  // 输入 有效
  input  wire [31:0]     io_readSet_7_value_i,  // 输入 value
  input  wire            io_writeAddr_0_valid_i,  // 输入 有效
  input  wire [4:0]      io_writeAddr_0_addr_i,  // 输入 地址
  input  wire            io_writeAddr_1_valid_i,  // 输入 有效
  input  wire [4:0]      io_writeAddr_1_addr_i,  // 输入 地址
  input  wire            io_writeAddr_2_valid_i,  // 输入 有效
  input  wire [4:0]      io_writeAddr_2_addr_i,  // 输入 地址
  input  wire            io_writeAddr_3_valid_i,  // 输入 有效
  input  wire [4:0]      io_writeAddr_3_addr_i,  // 输入 地址
  input  wire [31:0]     io_busAddr_0_immed_i,  // 输入 immed
  input  wire [31:0]     io_busAddr_1_immed_i,  // 输入 immed
  input  wire [31:0]     io_busAddr_2_immed_i,  // 输入 immed
  input  wire [31:0]     io_busAddr_3_immed_i,  // 输入 immed
  output wire [31:0]     io_target_0_data_o,  // 输出 数据
  output wire [31:0]     io_target_1_data_o,  // 输出 数据
  output wire [31:0]     io_target_2_data_o,  // 输出 数据
  output wire [31:0]     io_target_3_data_o,  // 输出 数据

  // busPort
  output wire [31:0]     io_busPort_addr_0_o,  // 输出 地址
  output wire [31:0]     io_busPort_addr_1_o,  // 输出 地址
  output wire [31:0]     io_busPort_addr_2_o,  // 输出 地址
  output wire [31:0]     io_busPort_addr_3_o,  // 输出 地址
  output wire [31:0]     io_busPort_data_0_o,  // 输出 数据
  output wire [31:0]     io_busPort_data_1_o,  // 输出 数据
  output wire [31:0]     io_busPort_data_2_o,  // 输出 数据
  output wire [31:0]     io_busPort_data_3_o,  // 输出 数据
  input  wire [4:0]      io_debugBusPort_idx_i,  // 输入 索引
  output wire [31:0]     io_debugBusPort_data_o,  // 输出 数据
  input  wire            io_debugWriteValid_i,  // 输入 debugWriteValid
  output wire            io_readData_0_valid_o,  // 输出 有效
  output wire [31:0]     io_readData_0_data_o,  // 输出 数据
  output wire            io_readData_1_valid_o,  // 输出 有效
  output wire [31:0]     io_readData_1_data_o,  // 输出 数据
  output wire            io_readData_2_valid_o,  // 输出 有效
  output wire [31:0]     io_readData_2_data_o,  // 输出 数据
  output wire            io_readData_3_valid_o,  // 输出 有效
  output wire [31:0]     io_readData_3_data_o,  // 输出 数据
  output wire            io_readData_4_valid_o,  // 输出 有效
  output wire [31:0]     io_readData_4_data_o,  // 输出 数据
  output wire            io_readData_5_valid_o,  // 输出 有效
  output wire [31:0]     io_readData_5_data_o,  // 输出 数据
  output wire            io_readData_6_valid_o,  // 输出 有效
  output wire [31:0]     io_readData_6_data_o,  // 输出 数据
  output wire            io_readData_7_valid_o,  // 输出 有效
  output wire [31:0]     io_readData_7_data_o,  // 输出 数据

  // writeData_0
  input  wire            io_writeData_0_valid_i,  // 输入 有效
  input  wire [4:0]      io_writeData_0_bits_addr_i,  // 输入 位域 地址
  input  wire [31:0]     io_writeData_0_bits_data_i,  // 输入 位域 数据

  // writeData_1
  input  wire            io_writeData_1_valid_i,  // 输入 有效
  input  wire [4:0]      io_writeData_1_bits_addr_i,  // 输入 位域 地址
  input  wire [31:0]     io_writeData_1_bits_data_i,  // 输入 位域 数据

  // writeData_2
  input  wire            io_writeData_2_valid_i,  // 输入 有效
  input  wire [4:0]      io_writeData_2_bits_addr_i,  // 输入 位域 地址
  input  wire [31:0]     io_writeData_2_bits_data_i,  // 输入 位域 数据

  // writeData_3
  input  wire            io_writeData_3_valid_i,  // 输入 有效
  input  wire [4:0]      io_writeData_3_bits_addr_i,  // 输入 位域 地址
  input  wire [31:0]     io_writeData_3_bits_data_i,  // 输入 位域 数据

  // writeData_4
  input  wire            io_writeData_4_valid_i,  // 输入 有效
  input  wire [4:0]      io_writeData_4_bits_addr_i,  // 输入 位域 地址
  input  wire [31:0]     io_writeData_4_bits_data_i,  // 输入 位域 数据

  // writeData_5
  input  wire            io_writeData_5_valid_i,  // 输入 有效
  input  wire [4:0]      io_writeData_5_bits_addr_i,  // 输入 位域 地址
  input  wire [31:0]     io_writeData_5_bits_data_i,  // 输入 位域 数据
  input  wire            io_writeMask_1_valid_i,  // 输入 有效
  input  wire            io_writeMask_2_valid_i,  // 输入 有效
  input  wire            io_writeMask_3_valid_i,  // 输入 有效
  input  wire            io_writeMask_5_valid_i,  // 输入 有效
  input  wire            io_pipelineFlush_i,  // 输入 pipelineFlush
  output wire [31:0]     io_scoreboard_regd_o,  // 输出 regd
  output wire [31:0]     io_scoreboard_comb_o  // 输出 comb
);

  // ① 六路写回。即使写入被屏蔽，完成通知仍会清记分牌。
  wire [31:0] completed [0:5];
  wire [31:0] update [0:5];
  assign completed[0] = io_writeData_0_valid_i ? 32'd1 << io_writeData_0_bits_addr_i : 0;
  assign update[0] = completed[0];
  assign completed[1] = io_writeData_1_valid_i ? 32'd1 << io_writeData_1_bits_addr_i : 0;
  assign update[1] = io_writeMask_1_valid_i ? 0 : completed[1];
  assign completed[2] = io_writeData_2_valid_i ? 32'd1 << io_writeData_2_bits_addr_i : 0;
  assign update[2] = io_writeMask_2_valid_i ? 0 : completed[2];
  assign completed[3] = io_writeData_3_valid_i ? 32'd1 << io_writeData_3_bits_addr_i : 0;
  assign update[3] = io_writeMask_3_valid_i ? 0 : completed[3];
  assign completed[4] = io_writeData_4_valid_i ? 32'd1 << io_writeData_4_bits_addr_i : 0;
  assign update[4] = completed[4];
  assign completed[5] = io_writeData_5_valid_i ? 32'd1 << io_writeData_5_bits_addr_i : 0;
  assign update[5] = io_writeMask_5_valid_i ? 0 : completed[5];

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
          (update[0][r] ? io_writeData_0_bits_data_i : 32'd0) |
          (update[1][r] ? io_writeData_1_bits_data_i : 32'd0) |
          (update[2][r] ? io_writeData_2_bits_data_i : 32'd0) |
          (update[3][r] ? io_writeData_3_bits_data_i : 32'd0) |
          (update[4][r] ? io_writeData_4_bits_data_i : 32'd0) |
          (update[5][r] ? io_writeData_5_bits_data_i : 32'd0);
      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) value <= 0;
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
      (io_writeAddr_0_valid_i ? 32'd1 << io_writeAddr_0_addr_i : 0) |
      (io_writeAddr_1_valid_i ? 32'd1 << io_writeAddr_1_addr_i : 0) |
      (io_writeAddr_2_valid_i ? 32'd1 << io_writeAddr_2_addr_i : 0) |
      (io_writeAddr_3_valid_i ? 32'd1 << io_writeAddr_3_addr_i : 0);
  assign io_scoreboard_regd_o = busy;
  assign io_scoreboard_comb_o = busy & ~release_mask;
  wire [31:0] remaining = io_pipelineFlush_i ? 0 : io_scoreboard_comb_o;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) busy <= 0;
    else busy <= (remaining | reserve_mask) & 32'hffff_fffe;
  end


  // ④ 地址计算和调试端直接看旧值。执行端下一拍可见旁路，立即数覆盖读口。
  assign io_debugBusPort_data_o = stored[io_debugBusPort_idx_i];

  // 发射通道 0 · 偶数口供基址，奇数口供存储数据。
  assign io_busPort_addr_0_o = stored[io_readAddr_0_addr_i] + io_busAddr_0_immed_i;
  assign io_target_0_data_o  = io_busPort_addr_0_o;
  assign io_busPort_data_0_o = stored[io_readAddr_1_addr_i];

  reg valid_0;
  reg [31:0] operand_0;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) valid_0 <= 0;
    else valid_0 <= io_readAddr_0_valid_i || io_readSet_0_valid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) operand_0 <= 0;
    else if (io_readSet_0_valid_i) operand_0 <= io_readSet_0_value_i;
    else if (io_readAddr_0_valid_i) operand_0 <= forwarded[io_readAddr_0_addr_i];
  end
  assign io_readData_0_valid_o = valid_0;
  assign io_readData_0_data_o  = operand_0;

  reg valid_1;
  reg [31:0] operand_1;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) valid_1 <= 0;
    else valid_1 <= io_readAddr_1_valid_i || io_readSet_1_valid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) operand_1 <= 0;
    else if (io_readSet_1_valid_i) operand_1 <= io_readSet_1_value_i;
    else if (io_readAddr_1_valid_i) operand_1 <= forwarded[io_readAddr_1_addr_i];
  end
  assign io_readData_1_valid_o = valid_1;
  assign io_readData_1_data_o  = operand_1;

  // 发射通道 1 · 偶数口供基址，奇数口供存储数据。
  assign io_busPort_addr_1_o = stored[io_readAddr_2_addr_i] + io_busAddr_1_immed_i;
  assign io_target_1_data_o  = io_busPort_addr_1_o;
  assign io_busPort_data_1_o = stored[io_readAddr_3_addr_i];

  reg valid_2;
  reg [31:0] operand_2;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) valid_2 <= 0;
    else valid_2 <= io_readAddr_2_valid_i || io_readSet_2_valid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) operand_2 <= 0;
    else if (io_readSet_2_valid_i) operand_2 <= io_readSet_2_value_i;
    else if (io_readAddr_2_valid_i) operand_2 <= forwarded[io_readAddr_2_addr_i];
  end
  assign io_readData_2_valid_o = valid_2;
  assign io_readData_2_data_o  = operand_2;

  reg valid_3;
  reg [31:0] operand_3;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) valid_3 <= 0;
    else valid_3 <= io_readAddr_3_valid_i || io_readSet_3_valid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) operand_3 <= 0;
    else if (io_readSet_3_valid_i) operand_3 <= io_readSet_3_value_i;
    else if (io_readAddr_3_valid_i) operand_3 <= forwarded[io_readAddr_3_addr_i];
  end
  assign io_readData_3_valid_o = valid_3;
  assign io_readData_3_data_o  = operand_3;

  // 发射通道 2 · 偶数口供基址，奇数口供存储数据。
  assign io_busPort_addr_2_o = stored[io_readAddr_4_addr_i] + io_busAddr_2_immed_i;
  assign io_target_2_data_o  = io_busPort_addr_2_o;
  assign io_busPort_data_2_o = stored[io_readAddr_5_addr_i];

  reg valid_4;
  reg [31:0] operand_4;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) valid_4 <= 0;
    else valid_4 <= io_readAddr_4_valid_i || io_readSet_4_valid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) operand_4 <= 0;
    else if (io_readSet_4_valid_i) operand_4 <= io_readSet_4_value_i;
    else if (io_readAddr_4_valid_i) operand_4 <= forwarded[io_readAddr_4_addr_i];
  end
  assign io_readData_4_valid_o = valid_4;
  assign io_readData_4_data_o  = operand_4;

  reg valid_5;
  reg [31:0] operand_5;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) valid_5 <= 0;
    else valid_5 <= io_readAddr_5_valid_i || io_readSet_5_valid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) operand_5 <= 0;
    else if (io_readSet_5_valid_i) operand_5 <= io_readSet_5_value_i;
    else if (io_readAddr_5_valid_i) operand_5 <= forwarded[io_readAddr_5_addr_i];
  end
  assign io_readData_5_valid_o = valid_5;
  assign io_readData_5_data_o  = operand_5;

  // 发射通道 3 · 偶数口供基址，奇数口供存储数据。
  assign io_busPort_addr_3_o = stored[io_readAddr_6_addr_i] + io_busAddr_3_immed_i;
  assign io_target_3_data_o  = io_busPort_addr_3_o;
  assign io_busPort_data_3_o = stored[io_readAddr_7_addr_i];

  reg valid_6;
  reg [31:0] operand_6;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) valid_6 <= 0;
    else valid_6 <= io_readAddr_6_valid_i || io_readSet_6_valid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) operand_6 <= 0;
    else if (io_readSet_6_valid_i) operand_6 <= io_readSet_6_value_i;
    else if (io_readAddr_6_valid_i) operand_6 <= forwarded[io_readAddr_6_addr_i];
  end
  assign io_readData_6_valid_o = valid_6;
  assign io_readData_6_data_o  = operand_6;

  reg valid_7;
  reg [31:0] operand_7;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) valid_7 <= 0;
    else valid_7 <= io_readAddr_7_valid_i || io_readSet_7_valid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) operand_7 <= 0;
    else if (io_readSet_7_valid_i) operand_7 <= io_readSet_7_value_i;
    else if (io_readAddr_7_valid_i) operand_7 <= forwarded[io_readAddr_7_addr_i];
  end
  assign io_readData_7_valid_o = valid_7;
  assign io_readData_7_data_o  = operand_7;
endmodule
