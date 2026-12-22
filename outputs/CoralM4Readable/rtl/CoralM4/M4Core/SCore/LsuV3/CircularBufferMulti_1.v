// Coral M4 · CircularBufferMulti_1
// 原始实现  hdl/chisel/src/common/CircularBufferMulti.scala
// 4 槽环形缓冲区 · 4 路写入 → tail → 存储阵列 → head → 4 路读出。
// enqValid 和 deqReady 都表示本拍条数，调用方负责容量检查。
module CircularBufferMulti_1 (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位
  input  wire [2:0]      io_enqValid_i,  // 输入 enqValid
  input  wire            io_enqData_0_store_i,  // 输入 store
  input  wire [4:0]      io_enqData_0_rd_i,  // 输入 读
  input  wire [4:0]      io_enqData_0_op_i,  // 输入 操作码
  input  wire [31:0]     io_enqData_0_pc_i,  // 输入 程序计数

  // enqData_0
  input  wire [31:0]     io_enqData_0_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_0_data_i,  // 输入 数据
  input  wire [2:0]      io_enqData_0_elemWidth_i,  // 输入 enqData_0_elemWidth
  input  wire [2:0]      io_enqData_0_sew_i,  // 输入 sew
  input  wire [2:0]      io_enqData_0_emul_data_i,  // 输入 emul 数据
  input  wire [2:0]      io_enqData_0_emul_data_orig_i,  // 输入 emul 数据 orig
  input  wire [2:0]      io_enqData_0_nfields_i,  // 输入 enqData_0_nfields
  input  wire            io_enqData_0_strict_i,  // 输入 enqData_0_strict
  input  wire [7:0]      io_enqData_0_vl_i,  // 输入 vl
  input  wire [6:0]      io_enqData_0_vstart_i,  // 输入 enqData_0_vstart
  input  wire            io_enqData_0_masked_i,  // 输入 enqData_0_masked
  input  wire            io_enqData_0_faultOnlyFirst_i,  // 输入 enqData_0_faultOnlyFirst
  input  wire [7:0]      io_enqData_0_startCell_i,  // 输入 enqData_0_startCell
  input  wire [7:0]      io_enqData_0_endCell_i,  // 输入 enqData_0_endCell
  input  wire [7:0]      io_enqData_0_unreachableCell_i,  // 输入 enqData_0_unreachableCell
  input  wire            io_enqData_0_initAsConstStride_i,  // 输入 enqData_0_initAsConstStride
  input  wire [5:0]      io_enqData_0_bytesPerSegment_i,  // 输入 enqData_0_bytesPerSegment
  input  wire            io_enqData_1_store_i,  // 输入 store
  input  wire [4:0]      io_enqData_1_rd_i,  // 输入 读
  input  wire [4:0]      io_enqData_1_op_i,  // 输入 操作码
  input  wire [31:0]     io_enqData_1_pc_i,  // 输入 程序计数

  // enqData_1
  input  wire [31:0]     io_enqData_1_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_1_data_i,  // 输入 数据
  input  wire [2:0]      io_enqData_1_elemWidth_i,  // 输入 enqData_1_elemWidth
  input  wire [2:0]      io_enqData_1_sew_i,  // 输入 sew
  input  wire [2:0]      io_enqData_1_emul_data_i,  // 输入 emul 数据
  input  wire [2:0]      io_enqData_1_emul_data_orig_i,  // 输入 emul 数据 orig
  input  wire [2:0]      io_enqData_1_nfields_i,  // 输入 enqData_1_nfields
  input  wire            io_enqData_1_strict_i,  // 输入 enqData_1_strict
  input  wire [7:0]      io_enqData_1_vl_i,  // 输入 vl
  input  wire [6:0]      io_enqData_1_vstart_i,  // 输入 enqData_1_vstart
  input  wire            io_enqData_1_masked_i,  // 输入 enqData_1_masked
  input  wire            io_enqData_1_faultOnlyFirst_i,  // 输入 enqData_1_faultOnlyFirst
  input  wire [7:0]      io_enqData_1_startCell_i,  // 输入 enqData_1_startCell
  input  wire [7:0]      io_enqData_1_endCell_i,  // 输入 enqData_1_endCell
  input  wire [7:0]      io_enqData_1_unreachableCell_i,  // 输入 enqData_1_unreachableCell
  input  wire            io_enqData_1_initAsConstStride_i,  // 输入 enqData_1_initAsConstStride
  input  wire [5:0]      io_enqData_1_bytesPerSegment_i,  // 输入 enqData_1_bytesPerSegment
  input  wire            io_enqData_2_store_i,  // 输入 store
  input  wire [4:0]      io_enqData_2_rd_i,  // 输入 读
  input  wire [4:0]      io_enqData_2_op_i,  // 输入 操作码
  input  wire [31:0]     io_enqData_2_pc_i,  // 输入 程序计数

  // enqData_2
  input  wire [31:0]     io_enqData_2_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_2_data_i,  // 输入 数据
  input  wire [2:0]      io_enqData_2_elemWidth_i,  // 输入 enqData_2_elemWidth
  input  wire [2:0]      io_enqData_2_sew_i,  // 输入 sew
  input  wire [2:0]      io_enqData_2_emul_data_i,  // 输入 emul 数据
  input  wire [2:0]      io_enqData_2_emul_data_orig_i,  // 输入 emul 数据 orig
  input  wire [2:0]      io_enqData_2_nfields_i,  // 输入 enqData_2_nfields
  input  wire            io_enqData_2_strict_i,  // 输入 enqData_2_strict
  input  wire [7:0]      io_enqData_2_vl_i,  // 输入 vl
  input  wire [6:0]      io_enqData_2_vstart_i,  // 输入 enqData_2_vstart
  input  wire            io_enqData_2_masked_i,  // 输入 enqData_2_masked
  input  wire            io_enqData_2_faultOnlyFirst_i,  // 输入 enqData_2_faultOnlyFirst
  input  wire [7:0]      io_enqData_2_startCell_i,  // 输入 enqData_2_startCell
  input  wire [7:0]      io_enqData_2_endCell_i,  // 输入 enqData_2_endCell
  input  wire [7:0]      io_enqData_2_unreachableCell_i,  // 输入 enqData_2_unreachableCell
  input  wire            io_enqData_2_initAsConstStride_i,  // 输入 enqData_2_initAsConstStride
  input  wire [5:0]      io_enqData_2_bytesPerSegment_i,  // 输入 enqData_2_bytesPerSegment
  input  wire            io_enqData_3_store_i,  // 输入 store
  input  wire [4:0]      io_enqData_3_rd_i,  // 输入 读
  input  wire [4:0]      io_enqData_3_op_i,  // 输入 操作码
  input  wire [31:0]     io_enqData_3_pc_i,  // 输入 程序计数

  // enqData_3
  input  wire [31:0]     io_enqData_3_addr_i,  // 输入 地址
  input  wire [31:0]     io_enqData_3_data_i,  // 输入 数据
  input  wire [2:0]      io_enqData_3_elemWidth_i,  // 输入 enqData_3_elemWidth
  input  wire [2:0]      io_enqData_3_sew_i,  // 输入 sew
  input  wire [2:0]      io_enqData_3_emul_data_i,  // 输入 emul 数据
  input  wire [2:0]      io_enqData_3_emul_data_orig_i,  // 输入 emul 数据 orig
  input  wire [2:0]      io_enqData_3_nfields_i,  // 输入 enqData_3_nfields
  input  wire            io_enqData_3_strict_i,  // 输入 enqData_3_strict
  input  wire [7:0]      io_enqData_3_vl_i,  // 输入 vl
  input  wire [6:0]      io_enqData_3_vstart_i,  // 输入 enqData_3_vstart
  input  wire            io_enqData_3_masked_i,  // 输入 enqData_3_masked
  input  wire            io_enqData_3_faultOnlyFirst_i,  // 输入 enqData_3_faultOnlyFirst
  input  wire [7:0]      io_enqData_3_startCell_i,  // 输入 enqData_3_startCell
  input  wire [7:0]      io_enqData_3_endCell_i,  // 输入 enqData_3_endCell
  input  wire [7:0]      io_enqData_3_unreachableCell_i,  // 输入 enqData_3_unreachableCell
  input  wire            io_enqData_3_initAsConstStride_i,  // 输入 enqData_3_initAsConstStride
  input  wire [5:0]      io_enqData_3_bytesPerSegment_i,  // 输入 enqData_3_bytesPerSegment
  output wire [2:0]      io_nEnqueued_o,  // 输出 nEnqueued
  output wire [2:0]      io_nSpace_o,  // 输出 nSpace
  output wire            io_dataOut_0_store_o,  // 输出 store
  output wire [4:0]      io_dataOut_0_rd_o,  // 输出 读
  output wire [4:0]      io_dataOut_0_op_o,  // 输出 操作码
  output wire [31:0]     io_dataOut_0_pc_o,  // 输出 程序计数

  // dataOut_0
  output wire [31:0]     io_dataOut_0_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_0_data_o,  // 输出 数据
  output wire [2:0]      io_dataOut_0_elemWidth_o,  // 输出 dataOut_0_elemWidth
  output wire [2:0]      io_dataOut_0_sew_o,  // 输出 sew
  output wire [2:0]      io_dataOut_0_emul_data_o,  // 输出 emul 数据
  output wire [2:0]      io_dataOut_0_emul_data_orig_o,  // 输出 emul 数据 orig
  output wire [2:0]      io_dataOut_0_nfields_o,  // 输出 dataOut_0_nfields
  output wire            io_dataOut_0_strict_o,  // 输出 dataOut_0_strict
  output wire [7:0]      io_dataOut_0_vl_o,  // 输出 vl
  output wire [6:0]      io_dataOut_0_vstart_o,  // 输出 dataOut_0_vstart
  output wire            io_dataOut_0_masked_o,  // 输出 dataOut_0_masked
  output wire            io_dataOut_0_faultOnlyFirst_o,  // 输出 dataOut_0_faultOnlyFirst
  output wire [7:0]      io_dataOut_0_startCell_o,  // 输出 dataOut_0_startCell
  output wire [7:0]      io_dataOut_0_endCell_o,  // 输出 dataOut_0_endCell
  output wire [7:0]      io_dataOut_0_unreachableCell_o,  // 输出 dataOut_0_unreachableCell
  output wire            io_dataOut_0_initAsConstStride_o,  // 输出 dataOut_0_initAsConstStride
  output wire [5:0]      io_dataOut_0_bytesPerSegment_o,  // 输出 dataOut_0_bytesPerSegment
  output wire            io_dataOut_1_store_o,  // 输出 store
  output wire [4:0]      io_dataOut_1_rd_o,  // 输出 读
  output wire [4:0]      io_dataOut_1_op_o,  // 输出 操作码
  output wire [31:0]     io_dataOut_1_pc_o,  // 输出 程序计数

  // dataOut_1
  output wire [31:0]     io_dataOut_1_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_1_data_o,  // 输出 数据
  output wire [2:0]      io_dataOut_1_elemWidth_o,  // 输出 dataOut_1_elemWidth
  output wire [2:0]      io_dataOut_1_sew_o,  // 输出 sew
  output wire [2:0]      io_dataOut_1_emul_data_o,  // 输出 emul 数据
  output wire [2:0]      io_dataOut_1_emul_data_orig_o,  // 输出 emul 数据 orig
  output wire [2:0]      io_dataOut_1_nfields_o,  // 输出 dataOut_1_nfields
  output wire            io_dataOut_1_strict_o,  // 输出 dataOut_1_strict
  output wire [7:0]      io_dataOut_1_vl_o,  // 输出 vl
  output wire [6:0]      io_dataOut_1_vstart_o,  // 输出 dataOut_1_vstart
  output wire            io_dataOut_1_masked_o,  // 输出 dataOut_1_masked
  output wire            io_dataOut_1_faultOnlyFirst_o,  // 输出 dataOut_1_faultOnlyFirst
  output wire [7:0]      io_dataOut_1_startCell_o,  // 输出 dataOut_1_startCell
  output wire [7:0]      io_dataOut_1_endCell_o,  // 输出 dataOut_1_endCell
  output wire [7:0]      io_dataOut_1_unreachableCell_o,  // 输出 dataOut_1_unreachableCell
  output wire            io_dataOut_1_initAsConstStride_o,  // 输出 dataOut_1_initAsConstStride
  output wire [5:0]      io_dataOut_1_bytesPerSegment_o,  // 输出 dataOut_1_bytesPerSegment
  output wire            io_dataOut_2_store_o,  // 输出 store
  output wire [4:0]      io_dataOut_2_rd_o,  // 输出 读
  output wire [4:0]      io_dataOut_2_op_o,  // 输出 操作码
  output wire [31:0]     io_dataOut_2_pc_o,  // 输出 程序计数

  // dataOut_2
  output wire [31:0]     io_dataOut_2_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_2_data_o,  // 输出 数据
  output wire [2:0]      io_dataOut_2_elemWidth_o,  // 输出 dataOut_2_elemWidth
  output wire [2:0]      io_dataOut_2_sew_o,  // 输出 sew
  output wire [2:0]      io_dataOut_2_emul_data_o,  // 输出 emul 数据
  output wire [2:0]      io_dataOut_2_emul_data_orig_o,  // 输出 emul 数据 orig
  output wire [2:0]      io_dataOut_2_nfields_o,  // 输出 dataOut_2_nfields
  output wire            io_dataOut_2_strict_o,  // 输出 dataOut_2_strict
  output wire [7:0]      io_dataOut_2_vl_o,  // 输出 vl
  output wire [6:0]      io_dataOut_2_vstart_o,  // 输出 dataOut_2_vstart
  output wire            io_dataOut_2_masked_o,  // 输出 dataOut_2_masked
  output wire            io_dataOut_2_faultOnlyFirst_o,  // 输出 dataOut_2_faultOnlyFirst
  output wire [7:0]      io_dataOut_2_startCell_o,  // 输出 dataOut_2_startCell
  output wire [7:0]      io_dataOut_2_endCell_o,  // 输出 dataOut_2_endCell
  output wire [7:0]      io_dataOut_2_unreachableCell_o,  // 输出 dataOut_2_unreachableCell
  output wire            io_dataOut_2_initAsConstStride_o,  // 输出 dataOut_2_initAsConstStride
  output wire [5:0]      io_dataOut_2_bytesPerSegment_o,  // 输出 dataOut_2_bytesPerSegment
  output wire            io_dataOut_3_store_o,  // 输出 store
  output wire [4:0]      io_dataOut_3_rd_o,  // 输出 读
  output wire [4:0]      io_dataOut_3_op_o,  // 输出 操作码
  output wire [31:0]     io_dataOut_3_pc_o,  // 输出 程序计数

  // dataOut_3
  output wire [31:0]     io_dataOut_3_addr_o,  // 输出 地址
  output wire [31:0]     io_dataOut_3_data_o,  // 输出 数据
  output wire [2:0]      io_dataOut_3_elemWidth_o,  // 输出 dataOut_3_elemWidth
  output wire [2:0]      io_dataOut_3_sew_o,  // 输出 sew
  output wire [2:0]      io_dataOut_3_emul_data_o,  // 输出 emul 数据
  output wire [2:0]      io_dataOut_3_emul_data_orig_o,  // 输出 emul 数据 orig
  output wire [2:0]      io_dataOut_3_nfields_o,  // 输出 dataOut_3_nfields
  output wire            io_dataOut_3_strict_o,  // 输出 dataOut_3_strict
  output wire [7:0]      io_dataOut_3_vl_o,  // 输出 vl
  output wire [6:0]      io_dataOut_3_vstart_o,  // 输出 dataOut_3_vstart
  output wire            io_dataOut_3_masked_o,  // 输出 dataOut_3_masked
  output wire            io_dataOut_3_faultOnlyFirst_o,  // 输出 dataOut_3_faultOnlyFirst
  output wire [7:0]      io_dataOut_3_startCell_o,  // 输出 dataOut_3_startCell
  output wire [7:0]      io_dataOut_3_endCell_o,  // 输出 dataOut_3_endCell
  output wire [7:0]      io_dataOut_3_unreachableCell_o,  // 输出 dataOut_3_unreachableCell
  output wire            io_dataOut_3_initAsConstStride_o,  // 输出 dataOut_3_initAsConstStride
  output wire [5:0]      io_dataOut_3_bytesPerSegment_o,  // 输出 dataOut_3_bytesPerSegment
  input  wire [2:0]      io_deqReady_i,  // 输入 deqReady
  input  wire            io_flush_i  // 输入 冲刷
);

  // ① 占用数比指针宽一位，以区分满和空。指针自然溢出完成回绕。
  localparam DEPTH = 4;
  localparam WIDTH = 171;
  reg [1:0] head, tail;
  reg [2:0] used;
  assign io_nEnqueued_o = used;
  assign io_nSpace_o = 3'd4 - used;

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
      io_enqData_0_store_i,
      io_enqData_0_rd_i,
      io_enqData_0_op_i,
      io_enqData_0_pc_i,
      io_enqData_0_addr_i,
      io_enqData_0_data_i,
      io_enqData_0_elemWidth_i,
      io_enqData_0_sew_i,
      io_enqData_0_emul_data_i,
      io_enqData_0_emul_data_orig_i,
      io_enqData_0_nfields_i,
      io_enqData_0_strict_i,
      io_enqData_0_vl_i,
      io_enqData_0_vstart_i,
      io_enqData_0_masked_i,
      io_enqData_0_faultOnlyFirst_i,
      io_enqData_0_startCell_i,
      io_enqData_0_endCell_i,
      io_enqData_0_unreachableCell_i,
      io_enqData_0_initAsConstStride_i,
      io_enqData_0_bytesPerSegment_i
  };
  assign incoming[1] = {
      io_enqData_1_store_i,
      io_enqData_1_rd_i,
      io_enqData_1_op_i,
      io_enqData_1_pc_i,
      io_enqData_1_addr_i,
      io_enqData_1_data_i,
      io_enqData_1_elemWidth_i,
      io_enqData_1_sew_i,
      io_enqData_1_emul_data_i,
      io_enqData_1_emul_data_orig_i,
      io_enqData_1_nfields_i,
      io_enqData_1_strict_i,
      io_enqData_1_vl_i,
      io_enqData_1_vstart_i,
      io_enqData_1_masked_i,
      io_enqData_1_faultOnlyFirst_i,
      io_enqData_1_startCell_i,
      io_enqData_1_endCell_i,
      io_enqData_1_unreachableCell_i,
      io_enqData_1_initAsConstStride_i,
      io_enqData_1_bytesPerSegment_i
  };
  assign incoming[2] = {
      io_enqData_2_store_i,
      io_enqData_2_rd_i,
      io_enqData_2_op_i,
      io_enqData_2_pc_i,
      io_enqData_2_addr_i,
      io_enqData_2_data_i,
      io_enqData_2_elemWidth_i,
      io_enqData_2_sew_i,
      io_enqData_2_emul_data_i,
      io_enqData_2_emul_data_orig_i,
      io_enqData_2_nfields_i,
      io_enqData_2_strict_i,
      io_enqData_2_vl_i,
      io_enqData_2_vstart_i,
      io_enqData_2_masked_i,
      io_enqData_2_faultOnlyFirst_i,
      io_enqData_2_startCell_i,
      io_enqData_2_endCell_i,
      io_enqData_2_unreachableCell_i,
      io_enqData_2_initAsConstStride_i,
      io_enqData_2_bytesPerSegment_i
  };
  assign incoming[3] = {
      io_enqData_3_store_i,
      io_enqData_3_rd_i,
      io_enqData_3_op_i,
      io_enqData_3_pc_i,
      io_enqData_3_addr_i,
      io_enqData_3_data_i,
      io_enqData_3_elemWidth_i,
      io_enqData_3_sew_i,
      io_enqData_3_emul_data_i,
      io_enqData_3_emul_data_orig_i,
      io_enqData_3_nfields_i,
      io_enqData_3_strict_i,
      io_enqData_3_vl_i,
      io_enqData_3_vstart_i,
      io_enqData_3_masked_i,
      io_enqData_3_faultOnlyFirst_i,
      io_enqData_3_startCell_i,
      io_enqData_3_endCell_i,
      io_enqData_3_unreachableCell_i,
      io_enqData_3_initAsConstStride_i,
      io_enqData_3_bytesPerSegment_i
  };

  // ③ 槽号减尾指针得到输入通道号。只有前 enqValid 个通道有数据。
  // flush 清空逻辑占用数，物理槽保留原写入时序。
  reg [WIDTH-1:0] slot [0:DEPTH-1];
  genvar s;
  generate
    for (s=0; s<DEPTH; s=s+1) begin : write_slot
      wire [1:0] lane = s - tail;
      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) slot[s] <= 0;
        else if (lane < 4 && lane < io_enqValid_i)
          slot[s] <= incoming[lane];
      end
    end
  endgenerate

  // ④ 组合读窗口。第 0 路是最老记录，由上层根据 used 判断有效范围。
  wire [1:0] read_0 = head + 2'd0;
  assign {
      io_dataOut_0_store_o,
      io_dataOut_0_rd_o,
      io_dataOut_0_op_o,
      io_dataOut_0_pc_o,
      io_dataOut_0_addr_o,
      io_dataOut_0_data_o,
      io_dataOut_0_elemWidth_o,
      io_dataOut_0_sew_o,
      io_dataOut_0_emul_data_o,
      io_dataOut_0_emul_data_orig_o,
      io_dataOut_0_nfields_o,
      io_dataOut_0_strict_o,
      io_dataOut_0_vl_o,
      io_dataOut_0_vstart_o,
      io_dataOut_0_masked_o,
      io_dataOut_0_faultOnlyFirst_o,
      io_dataOut_0_startCell_o,
      io_dataOut_0_endCell_o,
      io_dataOut_0_unreachableCell_o,
      io_dataOut_0_initAsConstStride_o,
      io_dataOut_0_bytesPerSegment_o
  } = slot[read_0];
  wire [1:0] read_1 = head + 2'd1;
  assign {
      io_dataOut_1_store_o,
      io_dataOut_1_rd_o,
      io_dataOut_1_op_o,
      io_dataOut_1_pc_o,
      io_dataOut_1_addr_o,
      io_dataOut_1_data_o,
      io_dataOut_1_elemWidth_o,
      io_dataOut_1_sew_o,
      io_dataOut_1_emul_data_o,
      io_dataOut_1_emul_data_orig_o,
      io_dataOut_1_nfields_o,
      io_dataOut_1_strict_o,
      io_dataOut_1_vl_o,
      io_dataOut_1_vstart_o,
      io_dataOut_1_masked_o,
      io_dataOut_1_faultOnlyFirst_o,
      io_dataOut_1_startCell_o,
      io_dataOut_1_endCell_o,
      io_dataOut_1_unreachableCell_o,
      io_dataOut_1_initAsConstStride_o,
      io_dataOut_1_bytesPerSegment_o
  } = slot[read_1];
  wire [1:0] read_2 = head + 2'd2;
  assign {
      io_dataOut_2_store_o,
      io_dataOut_2_rd_o,
      io_dataOut_2_op_o,
      io_dataOut_2_pc_o,
      io_dataOut_2_addr_o,
      io_dataOut_2_data_o,
      io_dataOut_2_elemWidth_o,
      io_dataOut_2_sew_o,
      io_dataOut_2_emul_data_o,
      io_dataOut_2_emul_data_orig_o,
      io_dataOut_2_nfields_o,
      io_dataOut_2_strict_o,
      io_dataOut_2_vl_o,
      io_dataOut_2_vstart_o,
      io_dataOut_2_masked_o,
      io_dataOut_2_faultOnlyFirst_o,
      io_dataOut_2_startCell_o,
      io_dataOut_2_endCell_o,
      io_dataOut_2_unreachableCell_o,
      io_dataOut_2_initAsConstStride_o,
      io_dataOut_2_bytesPerSegment_o
  } = slot[read_2];
  wire [1:0] read_3 = head + 2'd3;
  assign {
      io_dataOut_3_store_o,
      io_dataOut_3_rd_o,
      io_dataOut_3_op_o,
      io_dataOut_3_pc_o,
      io_dataOut_3_addr_o,
      io_dataOut_3_data_o,
      io_dataOut_3_elemWidth_o,
      io_dataOut_3_sew_o,
      io_dataOut_3_emul_data_o,
      io_dataOut_3_emul_data_orig_o,
      io_dataOut_3_nfields_o,
      io_dataOut_3_strict_o,
      io_dataOut_3_vl_o,
      io_dataOut_3_vstart_o,
      io_dataOut_3_masked_o,
      io_dataOut_3_faultOnlyFirst_o,
      io_dataOut_3_startCell_o,
      io_dataOut_3_endCell_o,
      io_dataOut_3_unreachableCell_o,
      io_dataOut_3_initAsConstStride_o,
      io_dataOut_3_bytesPerSegment_o
  } = slot[read_3];
endmodule
