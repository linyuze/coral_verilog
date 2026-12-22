// Coral M4 · InstructionBuffer
// 原始实现  hdl/chisel/src/common/InstructionBuffer.scala
// 前端一次送入 0～4 条 → 八槽指令窗口 → 四路顺序发射。
module InstructionBuffer (
  input  wire            clock,
  input  wire            reset,
  output wire [2:0]      io_feedIn_nReady,
  input  wire [2:0]      io_feedIn_nValid,

  // feedIn
  input  wire [31:0]     io_feedIn_bits_0_addr,
  input  wire [31:0]     io_feedIn_bits_0_inst,
  input  wire            io_feedIn_bits_0_brchFwd,
  input  wire [31:0]     io_feedIn_bits_1_addr,
  input  wire [31:0]     io_feedIn_bits_1_inst,
  input  wire            io_feedIn_bits_1_brchFwd,
  input  wire [31:0]     io_feedIn_bits_2_addr,
  input  wire [31:0]     io_feedIn_bits_2_inst,
  input  wire            io_feedIn_bits_2_brchFwd,
  input  wire [31:0]     io_feedIn_bits_3_addr,
  input  wire [31:0]     io_feedIn_bits_3_inst,
  input  wire            io_feedIn_bits_3_brchFwd,

  // out_0
  input  wire            io_out_0_ready,
  output wire            io_out_0_valid,
  output wire [31:0]     io_out_0_bits_addr,
  output wire [31:0]     io_out_0_bits_inst,
  output wire            io_out_0_bits_brchFwd,

  // out_1
  input  wire            io_out_1_ready,
  output wire            io_out_1_valid,
  output wire [31:0]     io_out_1_bits_addr,
  output wire [31:0]     io_out_1_bits_inst,
  output wire            io_out_1_bits_brchFwd,

  // out_2
  input  wire            io_out_2_ready,
  output wire            io_out_2_valid,
  output wire [31:0]     io_out_2_bits_addr,
  output wire [31:0]     io_out_2_bits_inst,
  output wire            io_out_2_bits_brchFwd,

  // out_3
  input  wire            io_out_3_ready,
  output wire            io_out_3_valid,
  output wire [31:0]     io_out_3_bits_addr,
  output wire [31:0]     io_out_3_bits_inst,
  output wire            io_out_3_bits_brchFwd,
  input  wire            io_flush,
  output wire [3:0]      io_nEnqueued,
  output wire [3:0]      io_nSpace
);

  // 前端最多一次送四条，后端只允许按顺序取走连续的前缀。
  assign io_feedIn_nReady = io_nSpace < 4 ? io_nSpace[2:0] : 3'd4;
  wire [3:0] accepted;
  assign io_out_0_valid = !io_flush && io_nEnqueued > 0;
  assign accepted[0] = io_out_0_valid && io_out_0_ready;
  assign io_out_1_valid = !io_flush && io_nEnqueued > 1;
  assign accepted[1] = io_out_1_valid && io_out_1_ready;
  assign io_out_2_valid = !io_flush && io_nEnqueued > 2;
  assign accepted[2] = io_out_2_valid && io_out_2_ready;
  assign io_out_3_valid = !io_flush && io_nEnqueued > 3;
  assign accepted[3] = io_out_3_valid && io_out_3_ready;
  wire [2:0] pop_count = accepted[0] + accepted[1] + accepted[2] + accepted[3];

  // 环形队列只处理条数，握手在本层转换。
  CircularBufferMulti circularBuffer (
    .clock                      (clock),
    .reset                      (reset),
    .io_enqValid                (io_feedIn_nValid),
    .io_enqData_0_addr          (io_feedIn_bits_0_addr),
    .io_enqData_0_inst          (io_feedIn_bits_0_inst),
    .io_enqData_0_brchFwd       (io_feedIn_bits_0_brchFwd),
    .io_enqData_1_addr          (io_feedIn_bits_1_addr),
    .io_enqData_1_inst          (io_feedIn_bits_1_inst),
    .io_enqData_1_brchFwd       (io_feedIn_bits_1_brchFwd),
    .io_enqData_2_addr          (io_feedIn_bits_2_addr),
    .io_enqData_2_inst          (io_feedIn_bits_2_inst),
    .io_enqData_2_brchFwd       (io_feedIn_bits_2_brchFwd),
    .io_enqData_3_addr          (io_feedIn_bits_3_addr),
    .io_enqData_3_inst          (io_feedIn_bits_3_inst),
    .io_enqData_3_brchFwd       (io_feedIn_bits_3_brchFwd),
    .io_nEnqueued               (io_nEnqueued),
    .io_nSpace                  (io_nSpace),
    .io_dataOut_0_addr          (io_out_0_bits_addr),
    .io_dataOut_0_inst          (io_out_0_bits_inst),
    .io_dataOut_0_brchFwd       (io_out_0_bits_brchFwd),
    .io_dataOut_1_addr          (io_out_1_bits_addr),
    .io_dataOut_1_inst          (io_out_1_bits_inst),
    .io_dataOut_1_brchFwd       (io_out_1_bits_brchFwd),
    .io_dataOut_2_addr          (io_out_2_bits_addr),
    .io_dataOut_2_inst          (io_out_2_bits_inst),
    .io_dataOut_2_brchFwd       (io_out_2_bits_brchFwd),
    .io_dataOut_3_addr          (io_out_3_bits_addr),
    .io_dataOut_3_inst          (io_out_3_bits_inst),
    .io_dataOut_3_brchFwd       (io_out_3_bits_brchFwd),
    .io_deqReady                (pop_count),
    .io_flush                   (io_flush)
  );
endmodule
