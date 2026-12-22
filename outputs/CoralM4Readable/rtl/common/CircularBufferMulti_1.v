// Coral M4 · CircularBufferMulti_1
// 原始实现  hdl/chisel/src/common/CircularBufferMulti.scala
// 4 槽环形缓冲区 · 4 路写入 → tail → 存储阵列 → head → 4 路读出。
// enqValid 和 deqReady 都表示本拍条数，调用方负责容量检查。
module CircularBufferMulti_1 (
  input  wire            clock,
  input  wire            reset,
  input  wire [2:0]      io_enqValid,
  input  wire            io_enqData_0_store,
  input  wire [4:0]      io_enqData_0_rd,
  input  wire [4:0]      io_enqData_0_op,
  input  wire [31:0]     io_enqData_0_pc,

  // enqData_0
  input  wire [31:0]     io_enqData_0_addr,
  input  wire [31:0]     io_enqData_0_data,
  input  wire [2:0]      io_enqData_0_elemWidth,
  input  wire [2:0]      io_enqData_0_sew,
  input  wire [2:0]      io_enqData_0_emul_data,
  input  wire [2:0]      io_enqData_0_emul_data_orig,
  input  wire [2:0]      io_enqData_0_nfields,
  input  wire            io_enqData_0_strict,
  input  wire [7:0]      io_enqData_0_vl,
  input  wire [6:0]      io_enqData_0_vstart,
  input  wire            io_enqData_0_masked,
  input  wire            io_enqData_0_faultOnlyFirst,
  input  wire [7:0]      io_enqData_0_startCell,
  input  wire [7:0]      io_enqData_0_endCell,
  input  wire [7:0]      io_enqData_0_unreachableCell,
  input  wire            io_enqData_0_initAsConstStride,
  input  wire [5:0]      io_enqData_0_bytesPerSegment,
  input  wire            io_enqData_1_store,
  input  wire [4:0]      io_enqData_1_rd,
  input  wire [4:0]      io_enqData_1_op,
  input  wire [31:0]     io_enqData_1_pc,

  // enqData_1
  input  wire [31:0]     io_enqData_1_addr,
  input  wire [31:0]     io_enqData_1_data,
  input  wire [2:0]      io_enqData_1_elemWidth,
  input  wire [2:0]      io_enqData_1_sew,
  input  wire [2:0]      io_enqData_1_emul_data,
  input  wire [2:0]      io_enqData_1_emul_data_orig,
  input  wire [2:0]      io_enqData_1_nfields,
  input  wire            io_enqData_1_strict,
  input  wire [7:0]      io_enqData_1_vl,
  input  wire [6:0]      io_enqData_1_vstart,
  input  wire            io_enqData_1_masked,
  input  wire            io_enqData_1_faultOnlyFirst,
  input  wire [7:0]      io_enqData_1_startCell,
  input  wire [7:0]      io_enqData_1_endCell,
  input  wire [7:0]      io_enqData_1_unreachableCell,
  input  wire            io_enqData_1_initAsConstStride,
  input  wire [5:0]      io_enqData_1_bytesPerSegment,
  input  wire            io_enqData_2_store,
  input  wire [4:0]      io_enqData_2_rd,
  input  wire [4:0]      io_enqData_2_op,
  input  wire [31:0]     io_enqData_2_pc,

  // enqData_2
  input  wire [31:0]     io_enqData_2_addr,
  input  wire [31:0]     io_enqData_2_data,
  input  wire [2:0]      io_enqData_2_elemWidth,
  input  wire [2:0]      io_enqData_2_sew,
  input  wire [2:0]      io_enqData_2_emul_data,
  input  wire [2:0]      io_enqData_2_emul_data_orig,
  input  wire [2:0]      io_enqData_2_nfields,
  input  wire            io_enqData_2_strict,
  input  wire [7:0]      io_enqData_2_vl,
  input  wire [6:0]      io_enqData_2_vstart,
  input  wire            io_enqData_2_masked,
  input  wire            io_enqData_2_faultOnlyFirst,
  input  wire [7:0]      io_enqData_2_startCell,
  input  wire [7:0]      io_enqData_2_endCell,
  input  wire [7:0]      io_enqData_2_unreachableCell,
  input  wire            io_enqData_2_initAsConstStride,
  input  wire [5:0]      io_enqData_2_bytesPerSegment,
  input  wire            io_enqData_3_store,
  input  wire [4:0]      io_enqData_3_rd,
  input  wire [4:0]      io_enqData_3_op,
  input  wire [31:0]     io_enqData_3_pc,

  // enqData_3
  input  wire [31:0]     io_enqData_3_addr,
  input  wire [31:0]     io_enqData_3_data,
  input  wire [2:0]      io_enqData_3_elemWidth,
  input  wire [2:0]      io_enqData_3_sew,
  input  wire [2:0]      io_enqData_3_emul_data,
  input  wire [2:0]      io_enqData_3_emul_data_orig,
  input  wire [2:0]      io_enqData_3_nfields,
  input  wire            io_enqData_3_strict,
  input  wire [7:0]      io_enqData_3_vl,
  input  wire [6:0]      io_enqData_3_vstart,
  input  wire            io_enqData_3_masked,
  input  wire            io_enqData_3_faultOnlyFirst,
  input  wire [7:0]      io_enqData_3_startCell,
  input  wire [7:0]      io_enqData_3_endCell,
  input  wire [7:0]      io_enqData_3_unreachableCell,
  input  wire            io_enqData_3_initAsConstStride,
  input  wire [5:0]      io_enqData_3_bytesPerSegment,
  output wire [2:0]      io_nEnqueued,
  output wire [2:0]      io_nSpace,
  output wire            io_dataOut_0_store,
  output wire [4:0]      io_dataOut_0_rd,
  output wire [4:0]      io_dataOut_0_op,
  output wire [31:0]     io_dataOut_0_pc,

  // dataOut_0
  output wire [31:0]     io_dataOut_0_addr,
  output wire [31:0]     io_dataOut_0_data,
  output wire [2:0]      io_dataOut_0_elemWidth,
  output wire [2:0]      io_dataOut_0_sew,
  output wire [2:0]      io_dataOut_0_emul_data,
  output wire [2:0]      io_dataOut_0_emul_data_orig,
  output wire [2:0]      io_dataOut_0_nfields,
  output wire            io_dataOut_0_strict,
  output wire [7:0]      io_dataOut_0_vl,
  output wire [6:0]      io_dataOut_0_vstart,
  output wire            io_dataOut_0_masked,
  output wire            io_dataOut_0_faultOnlyFirst,
  output wire [7:0]      io_dataOut_0_startCell,
  output wire [7:0]      io_dataOut_0_endCell,
  output wire [7:0]      io_dataOut_0_unreachableCell,
  output wire            io_dataOut_0_initAsConstStride,
  output wire [5:0]      io_dataOut_0_bytesPerSegment,
  output wire            io_dataOut_1_store,
  output wire [4:0]      io_dataOut_1_rd,
  output wire [4:0]      io_dataOut_1_op,
  output wire [31:0]     io_dataOut_1_pc,

  // dataOut_1
  output wire [31:0]     io_dataOut_1_addr,
  output wire [31:0]     io_dataOut_1_data,
  output wire [2:0]      io_dataOut_1_elemWidth,
  output wire [2:0]      io_dataOut_1_sew,
  output wire [2:0]      io_dataOut_1_emul_data,
  output wire [2:0]      io_dataOut_1_emul_data_orig,
  output wire [2:0]      io_dataOut_1_nfields,
  output wire            io_dataOut_1_strict,
  output wire [7:0]      io_dataOut_1_vl,
  output wire [6:0]      io_dataOut_1_vstart,
  output wire            io_dataOut_1_masked,
  output wire            io_dataOut_1_faultOnlyFirst,
  output wire [7:0]      io_dataOut_1_startCell,
  output wire [7:0]      io_dataOut_1_endCell,
  output wire [7:0]      io_dataOut_1_unreachableCell,
  output wire            io_dataOut_1_initAsConstStride,
  output wire [5:0]      io_dataOut_1_bytesPerSegment,
  output wire            io_dataOut_2_store,
  output wire [4:0]      io_dataOut_2_rd,
  output wire [4:0]      io_dataOut_2_op,
  output wire [31:0]     io_dataOut_2_pc,

  // dataOut_2
  output wire [31:0]     io_dataOut_2_addr,
  output wire [31:0]     io_dataOut_2_data,
  output wire [2:0]      io_dataOut_2_elemWidth,
  output wire [2:0]      io_dataOut_2_sew,
  output wire [2:0]      io_dataOut_2_emul_data,
  output wire [2:0]      io_dataOut_2_emul_data_orig,
  output wire [2:0]      io_dataOut_2_nfields,
  output wire            io_dataOut_2_strict,
  output wire [7:0]      io_dataOut_2_vl,
  output wire [6:0]      io_dataOut_2_vstart,
  output wire            io_dataOut_2_masked,
  output wire            io_dataOut_2_faultOnlyFirst,
  output wire [7:0]      io_dataOut_2_startCell,
  output wire [7:0]      io_dataOut_2_endCell,
  output wire [7:0]      io_dataOut_2_unreachableCell,
  output wire            io_dataOut_2_initAsConstStride,
  output wire [5:0]      io_dataOut_2_bytesPerSegment,
  output wire            io_dataOut_3_store,
  output wire [4:0]      io_dataOut_3_rd,
  output wire [4:0]      io_dataOut_3_op,
  output wire [31:0]     io_dataOut_3_pc,

  // dataOut_3
  output wire [31:0]     io_dataOut_3_addr,
  output wire [31:0]     io_dataOut_3_data,
  output wire [2:0]      io_dataOut_3_elemWidth,
  output wire [2:0]      io_dataOut_3_sew,
  output wire [2:0]      io_dataOut_3_emul_data,
  output wire [2:0]      io_dataOut_3_emul_data_orig,
  output wire [2:0]      io_dataOut_3_nfields,
  output wire            io_dataOut_3_strict,
  output wire [7:0]      io_dataOut_3_vl,
  output wire [6:0]      io_dataOut_3_vstart,
  output wire            io_dataOut_3_masked,
  output wire            io_dataOut_3_faultOnlyFirst,
  output wire [7:0]      io_dataOut_3_startCell,
  output wire [7:0]      io_dataOut_3_endCell,
  output wire [7:0]      io_dataOut_3_unreachableCell,
  output wire            io_dataOut_3_initAsConstStride,
  output wire [5:0]      io_dataOut_3_bytesPerSegment,
  input  wire [2:0]      io_deqReady,
  input  wire            io_flush
);

  // ① 占用数比指针宽一位，以区分满和空。指针自然溢出完成回绕。
  localparam DEPTH = 4;
  localparam WIDTH = 171;
  reg [1:0] head, tail;
  reg [2:0] used;
  assign io_nEnqueued = used;
  assign io_nSpace = 3'd4 - used;

  always @(posedge clock or posedge reset) begin
    if (reset) head <= 0;
    else head <= io_flush ? 0 : head + io_deqReady;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) tail <= 0;
    else tail <= io_flush ? 0 : tail + io_enqValid;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) used <= 0;
    else used <= io_flush ? 0 : used + io_enqValid - io_deqReady;
  end

  // ② 每条记录一次打包，同一个槽内的所有字段一起更新。
  wire [WIDTH-1:0] incoming [0:3];
  assign incoming[0] = {
      io_enqData_0_store,
      io_enqData_0_rd,
      io_enqData_0_op,
      io_enqData_0_pc,
      io_enqData_0_addr,
      io_enqData_0_data,
      io_enqData_0_elemWidth,
      io_enqData_0_sew,
      io_enqData_0_emul_data,
      io_enqData_0_emul_data_orig,
      io_enqData_0_nfields,
      io_enqData_0_strict,
      io_enqData_0_vl,
      io_enqData_0_vstart,
      io_enqData_0_masked,
      io_enqData_0_faultOnlyFirst,
      io_enqData_0_startCell,
      io_enqData_0_endCell,
      io_enqData_0_unreachableCell,
      io_enqData_0_initAsConstStride,
      io_enqData_0_bytesPerSegment
  };
  assign incoming[1] = {
      io_enqData_1_store,
      io_enqData_1_rd,
      io_enqData_1_op,
      io_enqData_1_pc,
      io_enqData_1_addr,
      io_enqData_1_data,
      io_enqData_1_elemWidth,
      io_enqData_1_sew,
      io_enqData_1_emul_data,
      io_enqData_1_emul_data_orig,
      io_enqData_1_nfields,
      io_enqData_1_strict,
      io_enqData_1_vl,
      io_enqData_1_vstart,
      io_enqData_1_masked,
      io_enqData_1_faultOnlyFirst,
      io_enqData_1_startCell,
      io_enqData_1_endCell,
      io_enqData_1_unreachableCell,
      io_enqData_1_initAsConstStride,
      io_enqData_1_bytesPerSegment
  };
  assign incoming[2] = {
      io_enqData_2_store,
      io_enqData_2_rd,
      io_enqData_2_op,
      io_enqData_2_pc,
      io_enqData_2_addr,
      io_enqData_2_data,
      io_enqData_2_elemWidth,
      io_enqData_2_sew,
      io_enqData_2_emul_data,
      io_enqData_2_emul_data_orig,
      io_enqData_2_nfields,
      io_enqData_2_strict,
      io_enqData_2_vl,
      io_enqData_2_vstart,
      io_enqData_2_masked,
      io_enqData_2_faultOnlyFirst,
      io_enqData_2_startCell,
      io_enqData_2_endCell,
      io_enqData_2_unreachableCell,
      io_enqData_2_initAsConstStride,
      io_enqData_2_bytesPerSegment
  };
  assign incoming[3] = {
      io_enqData_3_store,
      io_enqData_3_rd,
      io_enqData_3_op,
      io_enqData_3_pc,
      io_enqData_3_addr,
      io_enqData_3_data,
      io_enqData_3_elemWidth,
      io_enqData_3_sew,
      io_enqData_3_emul_data,
      io_enqData_3_emul_data_orig,
      io_enqData_3_nfields,
      io_enqData_3_strict,
      io_enqData_3_vl,
      io_enqData_3_vstart,
      io_enqData_3_masked,
      io_enqData_3_faultOnlyFirst,
      io_enqData_3_startCell,
      io_enqData_3_endCell,
      io_enqData_3_unreachableCell,
      io_enqData_3_initAsConstStride,
      io_enqData_3_bytesPerSegment
  };

  // ③ 槽号减尾指针得到输入通道号。只有前 enqValid 个通道有数据。
  // flush 清空逻辑占用数，物理槽保留原写入时序。
  reg [WIDTH-1:0] slot [0:DEPTH-1];
  genvar s;
  generate
    for (s=0; s<DEPTH; s=s+1) begin : write_slot
      wire [1:0] lane = s - tail;
      always @(posedge clock or posedge reset) begin
        if (reset) slot[s] <= 0;
        else if (lane < 4 && lane < io_enqValid)
          slot[s] <= incoming[lane];
      end
    end
  endgenerate

  // ④ 组合读窗口。第 0 路是最老记录，由上层根据 used 判断有效范围。
  wire [1:0] read_0 = head + 2'd0;
  assign {
      io_dataOut_0_store,
      io_dataOut_0_rd,
      io_dataOut_0_op,
      io_dataOut_0_pc,
      io_dataOut_0_addr,
      io_dataOut_0_data,
      io_dataOut_0_elemWidth,
      io_dataOut_0_sew,
      io_dataOut_0_emul_data,
      io_dataOut_0_emul_data_orig,
      io_dataOut_0_nfields,
      io_dataOut_0_strict,
      io_dataOut_0_vl,
      io_dataOut_0_vstart,
      io_dataOut_0_masked,
      io_dataOut_0_faultOnlyFirst,
      io_dataOut_0_startCell,
      io_dataOut_0_endCell,
      io_dataOut_0_unreachableCell,
      io_dataOut_0_initAsConstStride,
      io_dataOut_0_bytesPerSegment
  } = slot[read_0];
  wire [1:0] read_1 = head + 2'd1;
  assign {
      io_dataOut_1_store,
      io_dataOut_1_rd,
      io_dataOut_1_op,
      io_dataOut_1_pc,
      io_dataOut_1_addr,
      io_dataOut_1_data,
      io_dataOut_1_elemWidth,
      io_dataOut_1_sew,
      io_dataOut_1_emul_data,
      io_dataOut_1_emul_data_orig,
      io_dataOut_1_nfields,
      io_dataOut_1_strict,
      io_dataOut_1_vl,
      io_dataOut_1_vstart,
      io_dataOut_1_masked,
      io_dataOut_1_faultOnlyFirst,
      io_dataOut_1_startCell,
      io_dataOut_1_endCell,
      io_dataOut_1_unreachableCell,
      io_dataOut_1_initAsConstStride,
      io_dataOut_1_bytesPerSegment
  } = slot[read_1];
  wire [1:0] read_2 = head + 2'd2;
  assign {
      io_dataOut_2_store,
      io_dataOut_2_rd,
      io_dataOut_2_op,
      io_dataOut_2_pc,
      io_dataOut_2_addr,
      io_dataOut_2_data,
      io_dataOut_2_elemWidth,
      io_dataOut_2_sew,
      io_dataOut_2_emul_data,
      io_dataOut_2_emul_data_orig,
      io_dataOut_2_nfields,
      io_dataOut_2_strict,
      io_dataOut_2_vl,
      io_dataOut_2_vstart,
      io_dataOut_2_masked,
      io_dataOut_2_faultOnlyFirst,
      io_dataOut_2_startCell,
      io_dataOut_2_endCell,
      io_dataOut_2_unreachableCell,
      io_dataOut_2_initAsConstStride,
      io_dataOut_2_bytesPerSegment
  } = slot[read_2];
  wire [1:0] read_3 = head + 2'd3;
  assign {
      io_dataOut_3_store,
      io_dataOut_3_rd,
      io_dataOut_3_op,
      io_dataOut_3_pc,
      io_dataOut_3_addr,
      io_dataOut_3_data,
      io_dataOut_3_elemWidth,
      io_dataOut_3_sew,
      io_dataOut_3_emul_data,
      io_dataOut_3_emul_data_orig,
      io_dataOut_3_nfields,
      io_dataOut_3_strict,
      io_dataOut_3_vl,
      io_dataOut_3_vstart,
      io_dataOut_3_masked,
      io_dataOut_3_faultOnlyFirst,
      io_dataOut_3_startCell,
      io_dataOut_3_endCell,
      io_dataOut_3_unreachableCell,
      io_dataOut_3_initAsConstStride,
      io_dataOut_3_bytesPerSegment
  } = slot[read_3];
endmodule
