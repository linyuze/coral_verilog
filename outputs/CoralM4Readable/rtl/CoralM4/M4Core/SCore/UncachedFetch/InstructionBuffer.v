// Coral M4 · InstructionBuffer
// 原始实现  hdl/chisel/src/common/InstructionBuffer.scala
// 前端一次送入 0～4 条 → 八槽指令窗口 → 四路顺序发射。
module InstructionBuffer (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位
  output wire [2:0]      io_feedIn_nReady_o,  // 输出 feedIn_nReady
  input  wire [2:0]      io_feedIn_nValid_i,  // 输入 feedIn_nValid

  // feedIn
  input  wire [31:0]     io_feedIn_bits_0_addr_i,  // 输入 位域 地址
  input  wire [31:0]     io_feedIn_bits_0_inst_i,  // 输入 位域 指令
  input  wire            io_feedIn_bits_0_brchFwd_i,  // 输入 位域
  input  wire [31:0]     io_feedIn_bits_1_addr_i,  // 输入 位域 地址
  input  wire [31:0]     io_feedIn_bits_1_inst_i,  // 输入 位域 指令
  input  wire            io_feedIn_bits_1_brchFwd_i,  // 输入 位域
  input  wire [31:0]     io_feedIn_bits_2_addr_i,  // 输入 位域 地址
  input  wire [31:0]     io_feedIn_bits_2_inst_i,  // 输入 位域 指令
  input  wire            io_feedIn_bits_2_brchFwd_i,  // 输入 位域
  input  wire [31:0]     io_feedIn_bits_3_addr_i,  // 输入 位域 地址
  input  wire [31:0]     io_feedIn_bits_3_inst_i,  // 输入 位域 指令
  input  wire            io_feedIn_bits_3_brchFwd_i,  // 输入 位域

  // out_0
  input  wire            io_out_0_ready_i,  // 输入 out 就绪
  output wire            io_out_0_valid_o,  // 输出 out 有效
  output wire [31:0]     io_out_0_bits_addr_o,  // 输出 out 位域 地址
  output wire [31:0]     io_out_0_bits_inst_o,  // 输出 out 位域 指令
  output wire            io_out_0_bits_brchFwd_o,  // 输出 out 位域

  // out_1
  input  wire            io_out_1_ready_i,  // 输入 out 就绪
  output wire            io_out_1_valid_o,  // 输出 out 有效
  output wire [31:0]     io_out_1_bits_addr_o,  // 输出 out 位域 地址
  output wire [31:0]     io_out_1_bits_inst_o,  // 输出 out 位域 指令
  output wire            io_out_1_bits_brchFwd_o,  // 输出 out 位域

  // out_2
  input  wire            io_out_2_ready_i,  // 输入 out 就绪
  output wire            io_out_2_valid_o,  // 输出 out 有效
  output wire [31:0]     io_out_2_bits_addr_o,  // 输出 out 位域 地址
  output wire [31:0]     io_out_2_bits_inst_o,  // 输出 out 位域 指令
  output wire            io_out_2_bits_brchFwd_o,  // 输出 out 位域

  // out_3
  input  wire            io_out_3_ready_i,  // 输入 out 就绪
  output wire            io_out_3_valid_o,  // 输出 out 有效
  output wire [31:0]     io_out_3_bits_addr_o,  // 输出 out 位域 地址
  output wire [31:0]     io_out_3_bits_inst_o,  // 输出 out 位域 指令
  output wire            io_out_3_bits_brchFwd_o,  // 输出 out 位域
  input  wire            io_flush_i,  // 输入 冲刷
  output wire [3:0]      io_nEnqueued_o,  // 输出 nEnqueued
  output wire [3:0]      io_nSpace_o  // 输出 nSpace
);

  // 前端最多一次送四条，后端只允许按顺序取走连续的前缀。
  assign io_feedIn_nReady_o = io_nSpace_o < 4 ? io_nSpace_o[2:0] : 3'd4;
  wire [3:0] accepted;
  assign io_out_0_valid_o = !io_flush_i && io_nEnqueued_o > 0;
  assign accepted[0] = io_out_0_valid_o && io_out_0_ready_i;
  assign io_out_1_valid_o = !io_flush_i && io_nEnqueued_o > 1;
  assign accepted[1] = io_out_1_valid_o && io_out_1_ready_i;
  assign io_out_2_valid_o = !io_flush_i && io_nEnqueued_o > 2;
  assign accepted[2] = io_out_2_valid_o && io_out_2_ready_i;
  assign io_out_3_valid_o = !io_flush_i && io_nEnqueued_o > 3;
  assign accepted[3] = io_out_3_valid_o && io_out_3_ready_i;
  wire [2:0] pop_count = accepted[0] + accepted[1] + accepted[2] + accepted[3];

  // 环形队列只处理条数，握手在本层转换。
  CircularBufferMulti circularBuffer (
    .clock_i                      (clock_i),
    .reset_i                      (reset_i),
    .io_enqValid_i                (io_feedIn_nValid_i),
    .io_enqData_0_addr_i          (io_feedIn_bits_0_addr_i),
    .io_enqData_0_inst_i          (io_feedIn_bits_0_inst_i),
    .io_enqData_0_brchFwd_i       (io_feedIn_bits_0_brchFwd_i),
    .io_enqData_1_addr_i          (io_feedIn_bits_1_addr_i),
    .io_enqData_1_inst_i          (io_feedIn_bits_1_inst_i),
    .io_enqData_1_brchFwd_i       (io_feedIn_bits_1_brchFwd_i),
    .io_enqData_2_addr_i          (io_feedIn_bits_2_addr_i),
    .io_enqData_2_inst_i          (io_feedIn_bits_2_inst_i),
    .io_enqData_2_brchFwd_i       (io_feedIn_bits_2_brchFwd_i),
    .io_enqData_3_addr_i          (io_feedIn_bits_3_addr_i),
    .io_enqData_3_inst_i          (io_feedIn_bits_3_inst_i),
    .io_enqData_3_brchFwd_i       (io_feedIn_bits_3_brchFwd_i),
    .io_nEnqueued_o               (io_nEnqueued_o),
    .io_nSpace_o                  (io_nSpace_o),
    .io_dataOut_0_addr_o          (io_out_0_bits_addr_o),
    .io_dataOut_0_inst_o          (io_out_0_bits_inst_o),
    .io_dataOut_0_brchFwd_o       (io_out_0_bits_brchFwd_o),
    .io_dataOut_1_addr_o          (io_out_1_bits_addr_o),
    .io_dataOut_1_inst_o          (io_out_1_bits_inst_o),
    .io_dataOut_1_brchFwd_o       (io_out_1_bits_brchFwd_o),
    .io_dataOut_2_addr_o          (io_out_2_bits_addr_o),
    .io_dataOut_2_inst_o          (io_out_2_bits_inst_o),
    .io_dataOut_2_brchFwd_o       (io_out_2_bits_brchFwd_o),
    .io_dataOut_3_addr_o          (io_out_3_bits_addr_o),
    .io_dataOut_3_inst_o          (io_out_3_bits_inst_o),
    .io_dataOut_3_brchFwd_o       (io_out_3_bits_brchFwd_o),
    .io_deqReady_i                (pop_count),
    .io_flush_i                   (io_flush_i)
  );
endmodule
