// Coral M4 · CircularBufferMulti
// 原始实现  hdl/chisel/src/common/CircularBufferMulti.scala
// 8 槽环形缓冲区 · 4 路写入 → tail → 存储阵列 → head → 4 路读出。
// enqValid 和 deqReady 都表示本拍条数，调用方负责容量检查。
module CircularBufferMulti (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位
  input  wire [2:0]      io_enqValid_i,  // 输入 enqValid

  // enqData_0
  input  wire [31:0]     io_enqData_0_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_0_inst_i,  // 输入 指令
  input  wire            io_enqData_0_brchFwd_i,  // 输入 enqData_0_brchFwd

  // enqData_1
  input  wire [31:0]     io_enqData_1_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_1_inst_i,  // 输入 指令
  input  wire            io_enqData_1_brchFwd_i,  // 输入 enqData_1_brchFwd

  // enqData_2
  input  wire [31:0]     io_enqData_2_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_2_inst_i,  // 输入 指令
  input  wire            io_enqData_2_brchFwd_i,  // 输入 enqData_2_brchFwd

  // enqData_3
  input  wire [31:0]     io_enqData_3_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_3_inst_i,  // 输入 指令
  input  wire            io_enqData_3_brchFwd_i,  // 输入 enqData_3_brchFwd
  output wire [3:0]      io_nEnqueued_o,  // 输出 nEnqueued
  output wire [3:0]      io_nSpace_o,  // 输出 nSpace

  // dataOut_0
  output wire [31:0]     io_dataOut_0_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_0_inst_o,  // 输出 指令
  output wire            io_dataOut_0_brchFwd_o,  // 输出 dataOut_0_brchFwd

  // dataOut_1
  output wire [31:0]     io_dataOut_1_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_1_inst_o,  // 输出 指令
  output wire            io_dataOut_1_brchFwd_o,  // 输出 dataOut_1_brchFwd

  // dataOut_2
  output wire [31:0]     io_dataOut_2_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_2_inst_o,  // 输出 指令
  output wire            io_dataOut_2_brchFwd_o,  // 输出 dataOut_2_brchFwd

  // dataOut_3
  output wire [31:0]     io_dataOut_3_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_3_inst_o,  // 输出 指令
  output wire            io_dataOut_3_brchFwd_o,  // 输出 dataOut_3_brchFwd
  input  wire [2:0]      io_deqReady_i,  // 输入 deqReady
  input  wire            io_flush_i  // 输入 冲刷
);

  // ① 占用数比指针宽一位，以区分满和空。指针自然溢出完成回绕。
  localparam DEPTH = 8;
  localparam WIDTH = 65;
  reg [2:0] head, tail;
  reg [3:0] used;
  assign io_nEnqueued_o = used;
  assign io_nSpace_o = 4'd8 - used;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) head <= 0;
    else head <= io_flush_i ? 0 : head + io_deqReady_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) tail <= 0;
    else tail <= io_flush_i ? 0 : tail + io_enqValid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) used <= 0;
    else used <= io_flush_i ? 0 : used + io_enqValid_i - io_deqReady_i;
  end

  // ② 每条记录一次打包，同一个槽内的所有字段一起更新。
  wire [WIDTH-1:0] incoming [0:3];
  assign incoming[0] = {
      io_enqData_0_addr_i,
      io_enqData_0_inst_i,
      io_enqData_0_brchFwd_i
  };
  assign incoming[1] = {
      io_enqData_1_addr_i,
      io_enqData_1_inst_i,
      io_enqData_1_brchFwd_i
  };
  assign incoming[2] = {
      io_enqData_2_addr_i,
      io_enqData_2_inst_i,
      io_enqData_2_brchFwd_i
  };
  assign incoming[3] = {
      io_enqData_3_addr_i,
      io_enqData_3_inst_i,
      io_enqData_3_brchFwd_i
  };

  // ③ 槽号减尾指针得到输入通道号。只有前 enqValid 个通道有数据。
  // flush 清空逻辑占用数，物理槽保留原写入时序。
  reg [WIDTH-1:0] slot [0:DEPTH-1];
  genvar s;
  generate
    for (s=0; s<DEPTH; s=s+1) begin : write_slot
      wire [2:0] lane = s - tail;
      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) slot[s] <= 0;
        else if (lane < 4 && lane < io_enqValid_i)
          slot[s] <= incoming[lane];
      end
    end
  endgenerate

  // ④ 组合读窗口。第 0 路是最老记录，由上层根据 used 判断有效范围。
  wire [2:0] read_0 = head + 3'd0;
  assign {
      io_dataOut_0_addr_o,
      io_dataOut_0_inst_o,
      io_dataOut_0_brchFwd_o
  } = slot[read_0];
  wire [2:0] read_1 = head + 3'd1;
  assign {
      io_dataOut_1_addr_o,
      io_dataOut_1_inst_o,
      io_dataOut_1_brchFwd_o
  } = slot[read_1];
  wire [2:0] read_2 = head + 3'd2;
  assign {
      io_dataOut_2_addr_o,
      io_dataOut_2_inst_o,
      io_dataOut_2_brchFwd_o
  } = slot[read_2];
  wire [2:0] read_3 = head + 3'd3;
  assign {
      io_dataOut_3_addr_o,
      io_dataOut_3_inst_o,
      io_dataOut_3_brchFwd_o
  } = slot[read_3];
endmodule
