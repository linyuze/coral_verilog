// Coral M4 · LsuSuperSlot
// 原始实现  hdl/chisel/src/coralnpu/scalar/Lsu.scala
// Lsu.scala · 访存槽。一个微操作占一个槽，128 个字节状态机共享 16 B 总线。
// 微操作 → 地址及分段 → 16 字节窗口 → 请求暂存 → 事务表 → 按字节接收 → 写回。
module LsuSuperSlot (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // uop
  output wire            io_uop_ready_o,  // 输出 uop 就绪
  input  wire            io_uop_valid_i,  // 输入 uop 有效
  input  wire            io_uop_bits_store_i,  // 输入 uop 位域 store
  input  wire [4:0]      io_uop_bits_rd_i,  // 输入 uop 位域 读
  input  wire [4:0]      io_uop_bits_op_i,  // 输入 uop 位域 操作码
  input  wire [31:0]     io_uop_bits_pc_i,  // 输入 uop 位域 程序计数
  input  wire [31:0]     io_uop_bits_addr_i,  // 输入 uop 位域 地址
  input  wire [31:0]     io_uop_bits_data_i,  // 输入 uop 位域 数据
  input  wire [2:0]      io_uop_bits_elemWidth_i,  // 输入 uop 位域
  input  wire [2:0]      io_uop_bits_sew_i,  // 输入 uop 位域 sew
  input  wire [2:0]      io_uop_bits_emul_data_i,  // 输入 uop 位域 emul 数据
  input  wire [2:0]      io_uop_bits_emul_data_orig_i,  // 输入 uop 位域 emul 数据 orig
  input  wire [2:0]      io_uop_bits_nfields_i,  // 输入 uop 位域
  input  wire            io_uop_bits_strict_i,  // 输入 uop 位域
  input  wire            io_uop_bits_masked_i,  // 输入 uop 位域
  input  wire            io_uop_bits_faultOnlyFirst_i,  // 输入 uop 位域
  input  wire [7:0]      io_uop_bits_startCell_i,  // 输入 uop 位域
  input  wire [7:0]      io_uop_bits_endCell_i,  // 输入 uop 位域
  input  wire [7:0]      io_uop_bits_unreachableCell_i,  // 输入 uop 位域
  input  wire            io_uop_bits_initAsConstStride_i,  // 输入 uop 位域
  input  wire [5:0]      io_uop_bits_bytesPerSegment_i,  // 输入 uop 位域

  // vectorData
  output wire            io_vectorData_ready_o,  // 输出 就绪
  input  wire            io_vectorData_valid_i,  // 输入 有效
  input  wire            io_vectorData_bits_idx_valid_i,  // 输入 位域 索引 有效
  input  wire [127:0]    io_vectorData_bits_idx_bits_data_i,  // 输入 位域 索引 位域 数据
  input  wire            io_vectorData_bits_vregfile_valid_i,  // 输入 位域 有效
  input  wire [127:0]    io_vectorData_bits_vregfile_bits_data_i,  // 输入 位域 位域 数据
  input  wire            io_vectorData_bits_mask_valid_i,  // 输入 位域 掩码 有效
  input  wire [15:0]     io_vectorData_bits_mask_bits_i,  // 输入 位域 掩码 位域

  // busReq
  input  wire            io_busReq_ready_i,  // 输入 就绪
  output wire            io_busReq_valid_o,  // 输出 有效
  output wire [2:0]      io_busReq_bits_txid_o,  // 输出 位域 txid
  output wire [27:0]     io_busReq_bits_req_rowAddr_o,  // 输出 位域 请求
  output wire [3:0]      io_busReq_bits_req_offset_o,  // 输出 位域 请求
  output wire [4:0]      io_busReq_bits_req_size_o,  // 输出 位域 请求 长度
  output wire            io_busReq_bits_req_write_o,  // 输出 位域 请求 写
  output wire [127:0]    io_busReq_bits_req_wdata_o,  // 输出 位域 请求 wdata
  output wire [15:0]     io_busReq_bits_req_wmask_o,  // 输出 位域 请求 wmask

  // busResp
  input  wire            io_busResp_valid_i,  // 输入 有效
  input  wire [2:0]      io_busResp_bits_txid_i,  // 输入 位域 txid
  input  wire [127:0]    io_busResp_bits_rdata_i,  // 输入 位域 rdata
  input  wire            io_busResp_bits_fault_i,  // 输入 位域 fault

  // intWriteback
  output wire            io_intWriteback_valid_o,  // 输出 有效
  output wire [4:0]      io_intWriteback_bits_addr_o,  // 输出 位域 地址
  output wire [31:0]     io_intWriteback_bits_data_o,  // 输出 位域 数据

  // floatWriteback
  output wire            io_floatWriteback_valid_o,  // 输出 有效
  output wire [4:0]      io_floatWriteback_bits_addr_o,  // 输出 位域 地址
  output wire [31:0]     io_floatWriteback_bits_data_o,  // 输出 位域 数据

  // vectorWriteback
  input  wire            io_vectorWriteback_ready_i,  // 输入 就绪
  output wire            io_vectorWriteback_valid_o,  // 输出 有效
  output wire [4:0]      io_vectorWriteback_bits_addr_o,  // 输出 位域 地址
  output wire [127:0]    io_vectorWriteback_bits_data_o,  // 输出 位域 数据
  output wire            io_vectorWriteback_bits_last_o,  // 输出 位域 末拍
  output wire [4:0]      io_vectorWriteback_bits_ff_tail_index_o,  // 输出 位域 ff tail 索引

  // vmeData
  output wire            io_vmeData_ready_o,  // 输出 就绪
  input  wire            io_vmeData_valid_i,  // 输入 有效
  input  wire [127:0]    io_vmeData_bits_data_i,  // 输入 位域 数据

  // vmeWriteback
  input  wire            io_vmeWriteback_ready_i,  // 输入 就绪
  output wire            io_vmeWriteback_valid_o,  // 输出 有效
  output wire [127:0]    io_vmeWriteback_bits_data_o,  // 输出 位域 数据
  output wire [31:0]     io_pc_o,  // 输出 程序计数
  output wire            io_active_o,  // 输出 active
  output wire            io_storeComplete_o,  // 输出 storeComplete

  // fault
  output wire            io_fault_valid_o,  // 输出 fault 有效
  output wire            io_fault_bits_write_o,  // 输出 fault 位域 写
  output wire [31:0]     io_fault_bits_addr_o,  // 输出 fault 位域 地址
  output wire [31:0]     io_fault_bits_epc_o,  // 输出 fault 位域 epc
  output wire            io_fault_bits_vstart_valid_o,  // 输出 fault 位域 有效
  output wire [6:0]      io_fault_bits_vstart_bits_o,  // 输出 fault 位域 位域
  output wire            io_vlUpdate_valid_o,  // 输出 有效
  output wire [7:0]      io_vlUpdate_bits_o,  // 输出 位域
  output wire            io_ffActive_o  // 输出 ffActive
);

  wire allReleased;
  wire _faultQueue_io_deq_valid;
  wire [2:0] _faultQueue_io_deq_bits;
  wire _txidAllocator_io_alloc_valid;
  wire [2:0] _txidAllocator_io_alloc_bits;
  reg [31:0] state_pc;
  reg state_write;
  reg state_faulted;
  reg state_strictMode;
  reg [4:0] state_rd;
  reg state_skipWriteback;
  reg [2:0] state_scalarWritebackMode;
  reg [4:0] state_tx1Size;
  reg [4:0] state_tx2Size;
  reg state_float_writeback;
  reg vec_isVme;
  reg vec_faultOnlyFirst;
  reg vec_indexSliceSel_e8_ei8;
  reg vec_indexSliceSel_e8_ei16;
  reg vec_indexSliceSel_e8_ei32;
  reg vec_indexSliceSel_e16_ei8_0;
  reg vec_indexSliceSel_e16_ei8_1;
  reg vec_indexSliceSel_e16_ei16;
  reg vec_indexSliceSel_e16_ei32;
  reg vec_indexSliceSel_e32_ei8_0;
  reg vec_indexSliceSel_e32_ei8_1;
  reg vec_indexSliceSel_e32_ei8_2;
  reg vec_indexSliceSel_e32_ei8_3;
  reg vec_indexSliceSel_e32_ei16_0;
  reg vec_indexSliceSel_e32_ei16_1;
  reg vec_indexSliceSel_e32_ei32;
  reg [2:0] vec_segmentStep;
  reg [6:0] vec_emulStep;
  reg [2:0] vec_vectorsPerSegMinusOneOrig;
  reg [7:0] vec_endCell;
  reg [7:0] vec_faultingCell;
  reg [1:0] vec_dataSubvector_curr;
  reg [1:0] vec_dataSubvector_max;
  reg [1:0] vec_dataSubvectorTheoretical;
  reg [2:0] vec_dataSegment_curr;
  reg [2:0] vec_dataSegment_max;
  reg [2:0] vec_dataEmul_curr;
  reg [2:0] vec_dataEmul_max;
  reg [6:0] vec_dataActiveCells_0;
  reg [6:0] vec_dataActiveCells_1;
  reg [6:0] vec_dataActiveCells_2;
  reg [6:0] vec_dataActiveCells_3;
  reg [6:0] vec_dataActiveCells_4;
  reg [6:0] vec_dataActiveCells_5;
  reg [6:0] vec_dataActiveCells_6;
  reg [6:0] vec_dataActiveCells_7;
  reg [6:0] vec_dataActiveCells_8;
  reg [6:0] vec_dataActiveCells_9;
  reg [6:0] vec_dataActiveCells_10;
  reg [6:0] vec_dataActiveCells_11;
  reg [6:0] vec_dataActiveCells_12;
  reg [6:0] vec_dataActiveCells_13;
  reg [6:0] vec_dataActiveCells_14;
  reg [6:0] vec_dataActiveCells_15;
  reg [2:0] vec_writebackSegment_curr;
  reg [2:0] vec_writebackSegment_max;
  reg [2:0] vec_writebackEmul_curr;
  reg [2:0] vec_writebackEmul_max;
  reg vec_writebackActiveCells_valid;
  reg [6:0] vec_writebackActiveCells_bits_0;
  reg [6:0] vec_writebackActiveCells_bits_1;
  reg [6:0] vec_writebackActiveCells_bits_2;
  reg [6:0] vec_writebackActiveCells_bits_3;
  reg [6:0] vec_writebackActiveCells_bits_4;
  reg [6:0] vec_writebackActiveCells_bits_5;
  reg [6:0] vec_writebackActiveCells_bits_6;
  reg [6:0] vec_writebackActiveCells_bits_7;
  reg [6:0] vec_writebackActiveCells_bits_8;
  reg [6:0] vec_writebackActiveCells_bits_9;
  reg [6:0] vec_writebackActiveCells_bits_10;
  reg [6:0] vec_writebackActiveCells_bits_11;
  reg [6:0] vec_writebackActiveCells_bits_12;
  reg [6:0] vec_writebackActiveCells_bits_13;
  reg [6:0] vec_writebackActiveCells_bits_14;
  reg [6:0] vec_writebackActiveCells_bits_15;

  reg [6:0] state_leadIndex;
  reg [27:0] state_rowAddr;
  reg state_isDone;
  wire newFault = io_busResp_valid_i & io_busResp_bits_fault_i;

  // 1  每个单元跟踪一个字节。行号指向 16 B 总线行，mask 标记该字节在行内的位置。
  //    首先看下方的 byte_engine，再看窗口如何打包请求。所有单元同时看见响应。
  localparam [2:0] EMPTY = 0, WAIT_OPERAND = 1, READY = 2, SENT = 3, COMPLETE = 4;
  reg  [2:0]  phase [0:127];
  reg  [7:0]  payload [0:127];
  reg  [27:0] row [0:127];
  reg  [15:0] byteMask [0:127];
  wire [127:0] idle, waiting, canStart, responseHit, emptyAfterAction;
  wire isFirstTx = phase[0] == READY;
  wire scalar8Valid = phase[0] == COMPLETE;

  // 2  取队首连续 16 个字节。多读一行地址，窗口全部消耗时直接作为下一行候选。
  // 七级固定距离的移位选择。每级只看队首编号的一位，移出槽的部分自动补零。
  // 每个 56 位记录依次为可启动、状态、数据、行号和掩码。
  wire [2:0] windowPhase [0:16];
  wire [7:0] windowData [0:16];
  wire [27:0] windowRow [0:16];
  wire [15:0] windowMask [0:16];
  wire [16:0] windowReady;
  wire [128*56-1:0] view [0:7];
  genvar w;
  generate
    for (w=0; w<128; w=w+1) begin : pack_window
      assign view[0][w*56 +: 56] = {canStart[w], phase[w], payload[w], row[w], byteMask[w]};
    end
    for (w=0; w<7; w=w+1) begin : shift_window
      assign view[w+1] = state_leadIndex[6-w] ? (view[w] >> (56*(64>>w))) : view[w];
    end
    for (w=0; w<17; w=w+1) begin : read_window
      assign {windowReady[w],windowPhase[w],windowData[w],windowRow[w],windowMask[w]}
           = view[7][w*56 +: 56];
    end
  endgenerate

  // 3  合并同一行的请求。普通模式允许同一行的单元共同发送，严格模式按顺序截断。
  wire [7:0] entry_cellIndex = {1'b0,state_leadIndex};
  reg reqValid;
  reg [15:0] strictMember;
  reg [15:0] wMask;
  reg [127:0] wData;
  reg [16:0] moveLeadOH;
  reg [15:0] previous;
  reg [15:0] memberMask;
  integer slot, lane;
  reg [15:0] stopHere;
  always @* begin
    // 后面还有未收到的操作数时等一拍，以便把更多字节合并到同一请求。
    reqValid = windowPhase[0] == READY;
    for (slot=1; slot<16; slot=slot+1)
      reqValid = reqValid & (windowPhase[slot] != WAIT_OPERAND);

    // 普通模式同一字节取最早的写入者。严格模式遇到第一个冲突就停止。
    previous = 0;
    strictMember = 1;
    wMask = 0;
    wData = 0;
    moveLeadOH = 17'h10000;
    for (slot=0; slot<16; slot=slot+1) begin
      if (slot>0) strictMember[slot] = strictMember[slot-1] & windowReady[slot]
                                        & ~(|(previous & windowMask[slot]));
      previous = previous | windowMask[slot];
      memberMask = (state_strictMode ? strictMember[slot] : windowReady[slot])
                 ? windowMask[slot] : 16'd0;
      for (lane=0; lane<16; lane=lane+1)
        if (memberMask[lane] && !wMask[lane]) wData[8*lane +: 8] = windowData[slot];
      wMask = wMask | memberMask;
      stopHere[slot] = (windowPhase[slot] == WAIT_OPERAND) |
                       ((windowPhase[slot] == READY) & (~reqValid |
                       (state_strictMode ? ~strictMember[slot] : windowRow[slot] != state_rowAddr)));
    end
    for (slot=15; slot>=0; slot=slot-1)
      moveLeadOH = stopHere[slot] ? (17'd1 << slot) : moveLeadOH;
  end
  wire [127:0] started;
  wire [27:0] updatedRow [0:127];
  wire [27:0] rowCandidate [0:16];
  wire [6:0] activeCell [0:15];
  assign activeCell[0] = vec_dataActiveCells_0;
  assign activeCell[1] = vec_dataActiveCells_1;
  assign activeCell[2] = vec_dataActiveCells_2;
  assign activeCell[3] = vec_dataActiveCells_3;
  assign activeCell[4] = vec_dataActiveCells_4;
  assign activeCell[5] = vec_dataActiveCells_5;
  assign activeCell[6] = vec_dataActiveCells_6;
  assign activeCell[7] = vec_dataActiveCells_7;
  assign activeCell[8] = vec_dataActiveCells_8;
  assign activeCell[9] = vec_dataActiveCells_9;
  assign activeCell[10] = vec_dataActiveCells_10;
  assign activeCell[11] = vec_dataActiveCells_11;
  assign activeCell[12] = vec_dataActiveCells_12;
  assign activeCell[13] = vec_dataActiveCells_13;
  assign activeCell[14] = vec_dataActiveCells_14;
  assign activeCell[15] = vec_dataActiveCells_15;
  genvar candidate;
  generate
    for (candidate=0; candidate<17; candidate=candidate+1) begin : advance
      wire [7:0] pointer = entry_cellIndex + candidate;
      // 同拍到达的向量索引直接旁路到下一请求，避免读取尚未更新的行地址。
      reg [31:0] delta;
      reg hit;
      reg matchLane;
      integer port;
      always @* begin
        hit = 0;
        delta = 0;
        for (port=0; port<16; port=port+1) begin
          matchLane = step_vectorIndexValid & ~pointer[7] & step_enableLane[port]
                    & (pointer[6:0] == activeCell[port]) & (windowPhase[candidate] == WAIT_OPERAND);
          hit = hit | matchLane;
          delta = delta | (matchLane ? indexValue[port] : 32'b0);
        end
      end
      wire [15:0] fitsRow = 16'hffff >> delta[3:0];
      wire carry = |(windowMask[candidate] & ~fitsRow);
      assign rowCandidate[candidate] = hit ? windowRow[candidate] + delta[31:4] + {27'b0,carry}
                                           : windowRow[candidate];
    end
  endgenerate
  wire [4:0] txSize = (isFirstTx ? state_tx1Size : state_tx2Size);
  wire [6:0] _txOffset_T_1 = byteMask[0][15:9] | byteMask[0][7:1];
  wire [2:0] _txOffset_T_3 = _txOffset_T_1[6:4] | _txOffset_T_1[2:0];
  wire [3:0] txOffset = (isFirstTx ? ~(state_tx1Size[3:0] - 4'h1) & {|byteMask[0][15:8],
      |_txOffset_T_1[6:3], |_txOffset_T_3[2:1], _txOffset_T_3[2] | _txOffset_T_3[0]} : 4'h0);
  reg txPending_valid;
  reg [2:0] txPending_bits_txid;
  reg [27:0] txPending_bits_req_rowAddr;
  reg [3:0] txPending_bits_req_offset;
  reg [4:0] txPending_bits_req_size;
  reg txPending_bits_req_write;
  reg [127:0] txPending_bits_req_wdata;
  reg [15:0] txPending_bits_req_wmask;
  wire txOutgoing_valid = (txPending_valid ? txPending_valid : reqValid & _txidAllocator_io_alloc_valid);
  wire [2:0] txOutgoing_bits_txid = (txPending_valid ? txPending_bits_txid : _txidAllocator_io_alloc_bits);
  wire [27:0] txOutgoing_bits_req_rowAddr = (txPending_valid ? txPending_bits_req_rowAddr : state_rowAddr);
  wire [3:0] txOutgoing_bits_req_offset = (txPending_valid ? txPending_bits_req_offset : txOffset);
  wire txOutgoing_bits_req_write = (txPending_valid ? txPending_bits_req_write : state_write);
  wire isFault = state_faulted | newFault;
  wire txFire = txOutgoing_valid & (io_busReq_ready_i | isFault);
  wire io_busReq_out_valid = ~isFault & txOutgoing_valid;
  wire [2:0] io_busReq_out_bits_txid = (isFault ? 3'h0 : txOutgoing_bits_txid);
  wire [27:0] io_busReq_out_bits_req_rowAddr = (isFault ? 28'h0000000 : txOutgoing_bits_req_rowAddr);
  wire [3:0] io_busReq_out_bits_req_offset = (isFault ? 4'h0 : txOutgoing_bits_req_offset);
  wire [4:0] io_busReq_out_bits_req_size = (isFault ? 5'h00 : (txPending_valid ? txPending_bits_req_size :
      txSize));
  wire io_busReq_out_bits_req_write = ~isFault & txOutgoing_bits_req_write;
  wire [127:0] io_busReq_out_bits_req_wdata = (isFault ? 128'h00000000000000000000000000000000 :
      (txPending_valid ? txPending_bits_req_wdata : wData));
  wire [15:0] io_busReq_out_bits_req_wmask = (isFault ? 16'h0000 : (txPending_valid ?
      txPending_bits_req_wmask : wMask));
  reg io_busReq_prevPending;
  reg [2:0] io_busReq_prevBits_txid;
  reg [27:0] io_busReq_prevBits_req_rowAddr;
  reg [3:0] io_busReq_prevBits_req_offset;
  reg [4:0] io_busReq_prevBits_req_size;
  reg io_busReq_prevBits_req_write;
  reg [127:0] io_busReq_prevBits_req_wdata;
  reg [15:0] io_busReq_prevBits_req_wmask;
  reg io_busReq_prevPending_1;
  reg [2:0] io_busReq_prevBits_1_txid;
  reg [27:0] io_busReq_prevBits_1_req_rowAddr;
  reg [3:0] io_busReq_prevBits_1_req_offset;
  reg [4:0] io_busReq_prevBits_1_req_size;
  reg io_busReq_prevBits_1_req_write;
  reg [127:0] io_busReq_prevBits_1_req_wdata;
  reg [15:0] io_busReq_prevBits_1_req_wmask;
  wire _decode_isTile_T = io_uop_bits_op_i == 5'h16;
  wire _decode_isTile_T_1 = io_uop_bits_op_i == 5'h17;
  wire _decode_isOrderedIndexed_T = io_uop_bits_op_i == 5'h10;
  wire _decode_isIndexed_T_1 = io_uop_bits_op_i == 5'h11;
  wire _decode_isOrderedIndexed_T_1 = io_uop_bits_op_i == 5'h14;
  wire _decode_isIndexed_T_3 = io_uop_bits_op_i == 5'h15;
  wire [9:0] vectorOpcodes = {_decode_isIndexed_T_3, _decode_isOrderedIndexed_T_1, io_uop_bits_op_i == 5'h13,
      io_uop_bits_op_i == 5'h12, _decode_isIndexed_T_1, _decode_isOrderedIndexed_T, io_uop_bits_op_i == 5'h0f,
      io_uop_bits_op_i == 5'h0e, _decode_isTile_T_1, _decode_isTile_T};
  wire _decode_is4Byte_T_2 = io_uop_bits_op_i == 5'h0c;
  wire _decode_is2Byte_T_3 = io_uop_bits_op_i == 5'h0d;
  wire [1:0] _decode_isFloat_T_2 = {_decode_is2Byte_T_3, _decode_is4Byte_T_2};
  wire decode_isScalar = ~(|vectorOpcodes) & ~(|_decode_isFloat_T_2);
  wire decode_isScalarStore = |{decode_isScalar, _decode_is2Byte_T_3, _decode_is4Byte_T_2} & io_uop_bits_store_i;
  wire _decode_is1Byte_T_1 = io_uop_bits_op_i == 5'h03;
  wire _decode_is1Byte_T_2 = io_uop_bits_op_i == 5'h05;
  wire [2:0] _decode_is1Byte_T_3 = {_decode_is1Byte_T_2, _decode_is1Byte_T_1, ~(|io_uop_bits_op_i)};
  wire _decode_is2Byte_T = io_uop_bits_op_i == 5'h01;
  wire _decode_is2Byte_T_1 = io_uop_bits_op_i == 5'h04;
  wire _decode_is2Byte_T_2 = io_uop_bits_op_i == 5'h06;
  wire [3:0] _decode_is2Byte_T_4 = {_decode_is2Byte_T_3, _decode_is2Byte_T_2, _decode_is2Byte_T_1,
      _decode_is2Byte_T};
  wire _decode_is4Byte_T = io_uop_bits_op_i == 5'h02;
  wire _decode_is4Byte_T_1 = io_uop_bits_op_i == 5'h07;
  wire [2:0] _decode_is4Byte_T_3 = {_decode_is4Byte_T_2, _decode_is4Byte_T_1, _decode_is4Byte_T};
  reg [31:0] bookkeeping_0_addr;
  reg [127:0] bookkeeping_0_mask;
  reg [7:0] bookkeeping_0_cellIndex;
  reg [31:0] bookkeeping_1_addr;
  reg [127:0] bookkeeping_1_mask;
  reg [7:0] bookkeeping_1_cellIndex;
  reg [31:0] bookkeeping_2_addr;
  reg [127:0] bookkeeping_2_mask;
  reg [7:0] bookkeeping_2_cellIndex;
  reg [31:0] bookkeeping_3_addr;
  reg [127:0] bookkeeping_3_mask;
  reg [7:0] bookkeeping_3_cellIndex;
  reg [31:0] bookkeeping_4_addr;
  reg [127:0] bookkeeping_4_mask;
  reg [7:0] bookkeeping_4_cellIndex;
  reg [31:0] bookkeeping_5_addr;
  reg [127:0] bookkeeping_5_mask;
  reg [7:0] bookkeeping_5_cellIndex;
  reg [31:0] bookkeeping_6_addr;
  reg [127:0] bookkeeping_6_mask;
  reg [7:0] bookkeeping_6_cellIndex;
  reg [31:0] bookkeeping_7_addr;
  reg [127:0] bookkeeping_7_mask;
  reg [7:0] bookkeeping_7_cellIndex;
  wire respValid = io_busResp_valid_i | _faultQueue_io_deq_valid;
  wire [2:0] respTxid = (io_busResp_valid_i ? io_busResp_bits_txid_i : _faultQueue_io_deq_bits);
  wire [255:0] transactionAddresses = {bookkeeping_7_addr, bookkeeping_6_addr, bookkeeping_5_addr,
      bookkeeping_4_addr, bookkeeping_3_addr, bookkeeping_2_addr, bookkeeping_1_addr, bookkeeping_0_addr};
  wire [1023:0] transactionMasks = {bookkeeping_7_mask, bookkeeping_6_mask, bookkeeping_5_mask,
      bookkeeping_4_mask, bookkeeping_3_mask, bookkeeping_2_mask, bookkeeping_1_mask, bookkeeping_0_mask};
  wire [63:0] transactionCells = {bookkeeping_7_cellIndex, bookkeeping_6_cellIndex, bookkeeping_5_cellIndex,
      bookkeeping_4_cellIndex, bookkeeping_3_cellIndex, bookkeeping_2_cellIndex, bookkeeping_1_cellIndex,
      bookkeeping_0_cellIndex};
  wire [63:0] faultElements = {3'h0, transactionCells[(respTxid * 8) + 7-:5], transactionCells[respTxid *
      8+:8] / 8'h07, transactionCells[respTxid * 8+:8] / 8'h06, transactionCells[respTxid * 8+:8] / 8'h05,
      2'h0, transactionCells[(respTxid * 8) + 7-:6], transactionCells[respTxid * 8+:8] / 8'h03, 1'h0,
      transactionCells[(respTxid * 8) + 7-:7], transactionCells[respTxid * 8+:8]};
  wire [7:0] faultElemAndCell_divByNf = faultElements[vec_dataSegment_max * 8+:8];
  wire _faultElemAndCell_elemBytesOffset_T_4 = vec_segmentStep == 3'h2;
  wire _faultElemAndCell_elemBytesOffset_T_6 = vec_segmentStep == 3'h4;
  wire [7:0] faultElemAndCell_1 = (_faultElemAndCell_elemBytesOffset_T_6 ? {2'h0,
      faultElemAndCell_divByNf[7:2]} : (_faultElemAndCell_elemBytesOffset_T_4 ? {1'h0,
      faultElemAndCell_divByNf[7:1]} : faultElemAndCell_divByNf));
  wire [7:0] faultElemAndCell_2 = (vec_faultOnlyFirst ? (_faultElemAndCell_elemBytesOffset_T_6 ?
      {faultElemAndCell_1[5:0], 2'h0} : (_faultElemAndCell_elemBytesOffset_T_4 ? {faultElemAndCell_1[6:0],
      1'h0} : faultElemAndCell_1)) * {4'h0, {1'h0, vec_dataSegment_max} + 4'h1} : transactionCells[respTxid
      * 8+:8]);

  wire scalar16Valid = (phase[0] == 3'h4) & (phase[1] == 3'h4);
  wire scalarReq_valid = (state_scalarWritebackMode == (3'h6) ? scalar16Valid : (state_scalarWritebackMode
      == (3'h5) ? (((phase[0] == 3'h4) & (phase[1] == 3'h4)) & (phase[2] == 3'h4)) & (phase[3] == 3'h4) :
      ((state_scalarWritebackMode == 3'h4) | (state_scalarWritebackMode == 3'h3) ? scalar16Valid :
      ((state_scalarWritebackMode == 3'h2) | (state_scalarWritebackMode == 3'h1)) & scalar8Valid)));
  wire [255:0] scalarFormats = {48'h00000000ffff, payload[1], payload[0], payload[3], payload[2],
      payload[1], payload[0], {16 {payload[1][7]}}, payload[1], payload[0], 16'h0000, payload[1],
      payload[0], {24 {payload[0][7]}}, payload[0], 24'h000000, payload[0], 32'h00000000};
  wire [31:0] scalarReq_bits = scalarFormats[state_scalarWritebackMode * 32+:32];

  wire req_y_valid = ~state_float_writeback & scalarReq_valid;
  wire writebackReq_float_valid = state_float_writeback & scalarReq_valid;


  // 写回端每拍取 16 个字节。普通加载只等当前组，首错加载必须先知道整个槽是否有错。
  wire [127:0] settled;
  wire [15:0] groupReady;
  wire [127:0] vectorWbData;
  wire [6:0] wbIndex [0:15];
  wire [127:0] selectedBytes [0:15];
  genvar r;
  generate
    for (r=0; r<128; r=r+1) begin : completion
      assign settled[r] = idle[r] | (phase[r] == COMPLETE);
    end
    for (r=0; r<16; r=r+1) begin : gather
      assign groupReady[r] = settled[wbIndex[r]];
      assign vectorWbData[8*r +: 8] = payload[wbIndex[r]];
      assign selectedBytes[r] = 128'd1 << wbIndex[r];
    end
  endgenerate
  wire vectorWritebackValid = vec_writebackActiveCells_valid & (&groupReady)
                            & (~vec_faultOnlyFirst | (&settled));
  wire [127:0] vectorWritebacks =
      selectedBytes[0] | selectedBytes[1] | selectedBytes[2] | selectedBytes[3] | selectedBytes[4] |
          selectedBytes[5] | selectedBytes[6] | selectedBytes[7] | selectedBytes[8] | selectedBytes[9] |
          selectedBytes[10] | selectedBytes[11] | selectedBytes[12] | selectedBytes[13] | selectedBytes[14]
          | selectedBytes[15];
  assign wbIndex[0] = vec_writebackActiveCells_bits_0;
  assign wbIndex[1] = vec_writebackActiveCells_bits_1;
  assign wbIndex[2] = vec_writebackActiveCells_bits_2;
  assign wbIndex[3] = vec_writebackActiveCells_bits_3;
  assign wbIndex[4] = vec_writebackActiveCells_bits_4;
  assign wbIndex[5] = vec_writebackActiveCells_bits_5;
  assign wbIndex[6] = vec_writebackActiveCells_bits_6;
  assign wbIndex[7] = vec_writebackActiveCells_bits_7;
  assign wbIndex[8] = vec_writebackActiveCells_bits_8;
  assign wbIndex[9] = vec_writebackActiveCells_bits_9;
  assign wbIndex[10] = vec_writebackActiveCells_bits_10;
  assign wbIndex[11] = vec_writebackActiveCells_bits_11;
  assign wbIndex[12] = vec_writebackActiveCells_bits_12;
  assign wbIndex[13] = vec_writebackActiveCells_bits_13;
  assign wbIndex[14] = vec_writebackActiveCells_bits_14;
  assign wbIndex[15] = vec_writebackActiveCells_bits_15;
  wire io_vectorWriteback_valid_0 = vectorWritebackValid & ~vec_isVme;
  wire [7:0] validLimit_1 = (isFault ? (state_faulted ? vec_faultingCell : faultElemAndCell_2) : vec_endCell);
  wire io_vmeWriteback_valid_0 = vectorWritebackValid & vec_isVme;
  wire [127:0] effectiveStarts = (txFire & reqValid ? started : 128'h00000000000000000000000000000000);
  wire allocate = allReleased & io_uop_valid_i;

  wire writebackFire = req_y_valid | writebackReq_float_valid
                     | (io_vectorWriteback_ready_i & io_vectorWriteback_valid_0)
                     | (io_vmeWriteback_ready_i & io_vmeWriteback_valid_0);
  wire [3:0] scalarCompleted = {phase[3]==COMPLETE, phase[2]==COMPLETE, phase[1]==COMPLETE, scalar8Valid};
  wire [127:0] scalarReleased = (|state_scalarWritebackMode) ? {124'd0,scalarCompleted} : 128'd0;
  wire [127:0] vectorReleased = vec_writebackActiveCells_valid ? vectorWritebacks : 128'd0;
  wire [127:0] released = writebackFire ? (scalarReleased | vectorReleased) : 128'd0;

  wire [7:0] step_vectorDataBytes_0 = (vec_isVme ? io_vmeData_bits_data_i[7:0] :
      io_vectorData_bits_vregfile_bits_data_i[7:0]);
  wire [7:0] step_vectorDataBytes_1 = (vec_isVme ? io_vmeData_bits_data_i[15:8] :
      io_vectorData_bits_vregfile_bits_data_i[15:8]);
  wire [7:0] step_vectorDataBytes_2 = (vec_isVme ? io_vmeData_bits_data_i[23:16] :
      io_vectorData_bits_vregfile_bits_data_i[23:16]);
  wire [7:0] step_vectorDataBytes_3 = (vec_isVme ? io_vmeData_bits_data_i[31:24] :
      io_vectorData_bits_vregfile_bits_data_i[31:24]);
  wire [7:0] step_vectorDataBytes_4 = (vec_isVme ? io_vmeData_bits_data_i[39:32] :
      io_vectorData_bits_vregfile_bits_data_i[39:32]);
  wire [7:0] step_vectorDataBytes_5 = (vec_isVme ? io_vmeData_bits_data_i[47:40] :
      io_vectorData_bits_vregfile_bits_data_i[47:40]);
  wire [7:0] step_vectorDataBytes_6 = (vec_isVme ? io_vmeData_bits_data_i[55:48] :
      io_vectorData_bits_vregfile_bits_data_i[55:48]);
  wire [7:0] step_vectorDataBytes_7 = (vec_isVme ? io_vmeData_bits_data_i[63:56] :
      io_vectorData_bits_vregfile_bits_data_i[63:56]);
  wire [7:0] step_vectorDataBytes_8 = (vec_isVme ? io_vmeData_bits_data_i[71:64] :
      io_vectorData_bits_vregfile_bits_data_i[71:64]);
  wire [7:0] step_vectorDataBytes_9 = (vec_isVme ? io_vmeData_bits_data_i[79:72] :
      io_vectorData_bits_vregfile_bits_data_i[79:72]);
  wire [7:0] step_vectorDataBytes_10 = (vec_isVme ? io_vmeData_bits_data_i[87:80] :
      io_vectorData_bits_vregfile_bits_data_i[87:80]);
  wire [7:0] step_vectorDataBytes_11 = (vec_isVme ? io_vmeData_bits_data_i[95:88] :
      io_vectorData_bits_vregfile_bits_data_i[95:88]);
  wire [7:0] step_vectorDataBytes_12 = (vec_isVme ? io_vmeData_bits_data_i[103:96] :
      io_vectorData_bits_vregfile_bits_data_i[103:96]);
  wire [7:0] step_vectorDataBytes_13 = (vec_isVme ? io_vmeData_bits_data_i[111:104] :
      io_vectorData_bits_vregfile_bits_data_i[111:104]);
  wire [7:0] step_vectorDataBytes_14 = (vec_isVme ? io_vmeData_bits_data_i[119:112] :
      io_vectorData_bits_vregfile_bits_data_i[119:112]);
  wire [7:0] step_vectorDataBytes_15 = (vec_isVme ? io_vmeData_bits_data_i[127:120] :
      io_vectorData_bits_vregfile_bits_data_i[127:120]);
  wire step_vectorDataValid = (vec_isVme ? io_vmeData_valid_i : io_vectorData_valid_i);
  wire step_vectorDataPayloadValid = (vec_isVme ? io_vmeData_valid_i : io_vectorData_valid_i &
      io_vectorData_bits_vregfile_valid_i);
  wire step_vectorMaskValid = (vec_isVme ? io_vmeData_valid_i : io_vectorData_valid_i &
      io_vectorData_bits_mask_valid_i);
  wire step_vectorIndexValid = (~vec_isVme & io_vectorData_valid_i) & io_vectorData_bits_idx_valid_i;
  wire [3:0] _step_enableLane_T = {vec_dataSubvector_curr, vec_dataSubvectorTheoretical};
  wire [15:0] step_enableLane = (&_step_enableLane_T ? 16'hf000 : (_step_enableLane_T == (4'hb) ? 16'h0f00 :
      (_step_enableLane_T == (4'h7) ? 16'h00f0 : (_step_enableLane_T == (4'h3) ? 16'h000f :
      (_step_enableLane_T == (4'h5) ? 16'hff00 : (_step_enableLane_T == (4'h1) ? 16'h00ff : 16'hffff))))));
  wire [127:0] step_vectorDataActive_0 = (step_enableLane[0] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_0 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_1 = (step_enableLane[1] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_1 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_2 = (step_enableLane[2] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_2 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_3 = (step_enableLane[3] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_3 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_4 = (step_enableLane[4] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_4 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_5 = (step_enableLane[5] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_5 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_6 = (step_enableLane[6] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_6 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_7 = (step_enableLane[7] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_7 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_8 = (step_enableLane[8] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_8 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_9 = (step_enableLane[9] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_9 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_10 = (step_enableLane[10] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_10 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_11 = (step_enableLane[11] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_11 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_12 = (step_enableLane[12] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_12 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_13 = (step_enableLane[13] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_13 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_14 = (step_enableLane[14] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_14 : 128'h00000000000000000000000000000000);
  wire [127:0] step_vectorDataActive_15 = (step_enableLane[15] ? 128'h00000000000000000000000000000001 <<
      vec_dataActiveCells_15 : 128'h00000000000000000000000000000000);

  // 索引向量按元素宽度切片。一个 32 位数据元素的四个字节共享一个索引。
  // 索引较窄时同一向量可供多个子组使用，较宽时从相应的分片取值。
  wire [31:0] indexValue [0:15];
  wire [127:0] indices = io_vectorData_bits_idx_bits_data_i;
  genvar v;
  generate
    for (v=0; v<16; v=v+1) begin : index_slice
      wire [31:0] offset8 =
        (vec_indexSliceSel_e8_ei8 ? {24'd0,indices[8*(v) +: 8]} : 32'd0) |
        (vec_indexSliceSel_e8_ei16 ? {16'd0,indices[16*(v%8) +: 16]} : 32'd0) |
        (vec_indexSliceSel_e8_ei32 ? indices[32*(v%4) +: 32] : 32'd0);
      wire [31:0] offset16 =
        (vec_indexSliceSel_e16_ei8_0 ? {24'd0,indices[8*(v/2) +: 8]} : 32'd0) |
        (vec_indexSliceSel_e16_ei8_1 ? {24'd0,indices[8*(8+v/2) +: 8]} : 32'd0) |
        (vec_indexSliceSel_e16_ei16 ? {16'd0,indices[16*(v/2) +: 16]} : 32'd0) |
        (vec_indexSliceSel_e16_ei32 ? indices[32*((v/2)%4) +: 32] : 32'd0);
      wire [31:0] offset32 =
        (vec_indexSliceSel_e32_ei8_0 ? {24'd0,indices[8*(v/4) +: 8]} : 32'd0) |
        (vec_indexSliceSel_e32_ei8_1 ? {24'd0,indices[8*(4+v/4) +: 8]} : 32'd0) |
        (vec_indexSliceSel_e32_ei8_2 ? {24'd0,indices[8*(8+v/4) +: 8]} : 32'd0) |
        (vec_indexSliceSel_e32_ei8_3 ? {24'd0,indices[8*(12+v/4) +: 8]} : 32'd0) |
        (vec_indexSliceSel_e32_ei16_0 ? {16'd0,indices[16*(v/4) +: 16]} : 32'd0) |
        (vec_indexSliceSel_e32_ei16_1 ? {16'd0,indices[16*(4+v/4) +: 16]} : 32'd0) |
        (vec_indexSliceSel_e32_ei32 ? indices[32*(v/4) +: 32] : 32'd0);
      assign indexValue[v] = offset8 | offset16 | offset32;
    end
  endgenerate

  // 4  单元间共有的控制。跳过写回时，收到应答的字节直接释放。
  wire [127:0] releaseMask = state_skipWriteback ? responseHit : released;
  assign allReleased = &(idle | releaseMask);
  assign io_active_o = ~(&idle);
  assign io_storeComplete_o = state_write & io_active_o & (&emptyAfterAction);
  assign io_vmeData_ready_o = vec_isVme & (|waiting);

  // 5  下一窗口地址、段计数、故障定位。首错加载遇到非首元素错误时缩短 vl。
  wire isNewFault = newFault & ~state_faulted;
  wire isFfNonZeroFault = (isNewFault & vec_faultOnlyFirst) & |faultElemAndCell_1;
  wire [4:0] _GEN_24 = {1'h0, io_uop_bits_addr_i[3:0]};
  wire [4:0] _decode_bytesInRow1_T_1 = 5'h10 - _GEN_24;
  wire [4:0] _decode_bytesInRow2_T = 5'h02 - _decode_bytesInRow1_T_1;
  wire [2:0] _decode_tx1SizeSameRow_T = ~io_uop_bits_addr_i[2:0];
  wire [4:0] _decode_bytesInRow2_T_1 = 5'h04 - _decode_bytesInRow1_T_1;
  wire [9:0] _GEN_71 = {_decode_is1Byte_T_2, _decode_is1Byte_T_1, ~(|io_uop_bits_op_i), _decode_is2Byte_T_3,
      _decode_is2Byte_T_2, _decode_is2Byte_T_1, _decode_is2Byte_T, _decode_is4Byte_T_2, _decode_is4Byte_T_1,
      _decode_is4Byte_T};
  wire [4:0] _GEN_72 = {4'h0, |_decode_is1Byte_T_3};
  wire _decode_dataElemBytesShift_T_8 = io_uop_bits_elemWidth_i == 3'h5;
  wire _decode_dataElemBytesShift_T_10 = io_uop_bits_elemWidth_i == 3'h6;
  wire [1:0] decode_elemWidthEnum = (_decode_dataElemBytesShift_T_10 ? 2'h2 : {1'h0,
      _decode_dataElemBytesShift_T_8});
  wire _decode_dataElemBytesShift_T_2 = io_uop_bits_sew_i == 3'h1;
  wire _decode_dataElemBytesShift_T_4 = io_uop_bits_sew_i == 3'h2;
  wire [5:0] decode_subvectors_hi = {io_uop_bits_sew_i, io_uop_bits_elemWidth_i};
  wire [8:0] _decode_subvectors_T = {io_uop_bits_sew_i, io_uop_bits_elemWidth_i, io_uop_bits_emul_data_i};
  wire [3:0] _decode_maxVectorPerSegment_T_2 = 4'h1 << io_uop_bits_emul_data_i[1:0];
  wire [2:0] decode_ret_vector_dataEmul_ret_max = (~(|vectorOpcodes) | io_uop_bits_emul_data_i[2] ? 3'h0 :
      _decode_maxVectorPerSegment_T_2[2:0] - 3'h1);
  wire [3:0] _decode_maxVectorPerSegmentOrig_T_2 = 4'h1 << io_uop_bits_emul_data_orig_i[1:0];
  wire [6:0] _GEN_80 = {4'h0, vec_segmentStep};
  wire [1:0] _decode_isTile_T_2 = {_decode_isTile_T_1, _decode_isTile_T};
  wire [3:0] _decode_isIndexed_T_4 = {_decode_isIndexed_T_3, _decode_isOrderedIndexed_T_1,
      _decode_isIndexed_T_1, _decode_isOrderedIndexed_T};
  wire [2:0] preservedPhase = (|vectorOpcodes & io_uop_bits_masked_i ? 3'h1 : 3'h4);
  wire [1:0] decode_activeState = (((io_uop_bits_store_i | (|_decode_isIndexed_T_4)) | io_uop_bits_masked_i) &
      |vectorOpcodes ? 2'h1 : 2'h2);
  wire [6:0] _step_moveLead_T_3 = moveLeadOH[15:9] | moveLeadOH[7:1];
  wire [2:0] _step_moveLead_T_5 = _step_moveLead_T_3[6:4] | _step_moveLead_T_3[2:0];
  wire canMoveLead = ~state_isDone & (~reqValid | txFire);
  wire _step_nextDataSegment_T = vec_dataSubvector_curr == vec_dataSubvector_max;
  wire step_nextDataSegment = step_vectorDataValid & _step_nextDataSegment_T;
  wire _step_ret_vector_dataSegment_T = vec_dataSegment_curr == vec_dataSegment_max;
  wire step_nextDataEmul = step_nextDataSegment & _step_ret_vector_dataSegment_T;
  wire _step_ret_vector_dataEmul_T = vec_dataEmul_curr == vec_dataEmul_max;
  wire step_nextWriteback = vec_writebackActiveCells_valid & |released;
  wire _step_ret_vector_writebackSegment_T = vec_writebackSegment_curr == vec_writebackSegment_max;
  wire step_nextWritebackEmul = step_nextWriteback & _step_ret_vector_writebackSegment_T;
  wire _step_ret_vector_writebackEmul_T = vec_writebackEmul_curr == vec_writebackEmul_max;
  wire [31:0] decode_effStride = (|_decode_isIndexed_T_4 ? 32'h00000000 : io_uop_bits_data_i);
  wire [2:0] decode_nfields = (|_decode_isTile_T_2 ? 3'h0 : io_uop_bits_nfields_i);
  wire [1:0] decode_dataElemBytesShift = (|_decode_isIndexed_T_4 ? (_decode_dataElemBytesShift_T_4 ? 2'h2 :
      {1'h0, _decode_dataElemBytesShift_T_2}) : (_decode_dataElemBytesShift_T_10 ? 2'h2 : {1'h0,
      _decode_dataElemBytesShift_T_8}));
  wire [1:0] _decode_ret_vector_indexSliceSel_T = (|_decode_isIndexed_T_4 ? (_decode_dataElemBytesShift_T_4
      ? 2'h2 : {1'h0, _decode_dataElemBytesShift_T_2}) : decode_elemWidthEnum);
  wire [1:0] _decode_ret_vector_indexSliceSel_T_1 = (|_decode_isIndexed_T_4 ? decode_elemWidthEnum : 2'h0);
  wire decode_ret_vector_indexSliceSel_is_e8 = _decode_ret_vector_indexSliceSel_T == 2'h0;
  wire decode_ret_vector_indexSliceSel_is_e16 = _decode_ret_vector_indexSliceSel_T == 2'h1;
  wire decode_ret_vector_indexSliceSel_is_e32 = _decode_ret_vector_indexSliceSel_T == 2'h2;
  wire decode_ret_vector_indexSliceSel_is_ei8 = _decode_ret_vector_indexSliceSel_T_1 == 2'h0;
  wire decode_ret_vector_indexSliceSel_is_ei16 = _decode_ret_vector_indexSliceSel_T_1 == 2'h1;
  wire decode_ret_vector_indexSliceSel_is_ei32 = _decode_ret_vector_indexSliceSel_T_1 == 2'h2;
  wire [6:0] _GEN_82 = {4'h0, decode_nfields};
  wire [6:0] _decode_startingActiveCells_retE8_T_45 = _GEN_82 * 7'h0f;
  wire [6:0] _decode_startingActiveCells_retE8_T_42 = _GEN_82 * 7'h0e;
  wire [6:0] _decode_startingActiveCells_retE8_T_36 = _GEN_82 * 7'h0c;
  wire _decode_startingActiveCells_T_2 = decode_dataElemBytesShift == 2'h1;
  wire _decode_startingActiveCells_T_4 = decode_dataElemBytesShift == 2'h2;
  wire [2:0] decode_ret_vector_dataSegment_ret_max = (~(|vectorOpcodes) | (|_decode_isTile_T_2) ? 3'h0 :
      io_uop_bits_nfields_i);
  wire [3:0] _GEN_83 = {1'h0, decode_nfields};
  wire [4:0] _GEN_84 = {1'h0, decode_nfields, 1'h0};
  wire [4:0] _decode_startingActiveCells_retE32_T_60 = {2'h0, decode_nfields} * 5'h03;
  wire [5:0] _GEN_85 = {3'h0, decode_nfields};
  wire [5:0] _GEN_86 = {1'h0, decode_nfields, 2'h0};
  wire [5:0] _decode_startingActiveCells_retE16_T_44 = _GEN_85 * 6'h05;
  wire [5:0] _decode_startingActiveCells_retE16_T_52 = _GEN_85 * 6'h06;
  wire [5:0] _decode_startingActiveCells_retE16_T_60 = _GEN_85 * 6'h07;
  wire [6:0] decode_startingActiveCells_1 = (_decode_startingActiveCells_T_4 |
      _decode_startingActiveCells_T_2 ? 7'h01 : {3'h0, _GEN_83 + 4'h1});
  wire [6:0] decode_startingActiveCells_2 = (_decode_startingActiveCells_T_4 ? 7'h02 : {2'h0,
      (_decode_startingActiveCells_T_2 ? {_GEN_83 + 4'h1, 1'h0} : _GEN_84 + 5'h02)});
  wire [6:0] decode_startingActiveCells_3 = (_decode_startingActiveCells_T_4 ? 7'h03 : {2'h0,
      (_decode_startingActiveCells_T_2 ? {_GEN_83 + 4'h1, 1'h1} : _decode_startingActiveCells_retE32_T_60 +
      5'h03)});
  wire [6:0] decode_startingActiveCells_4 = {1'h0, (_decode_startingActiveCells_T_4 ? {_GEN_83 + 4'h1, 2'h0}
      : (_decode_startingActiveCells_T_2 ? {_GEN_84 + 5'h02, 1'h0} : _GEN_86 + 6'h04))};
  wire [6:0] decode_startingActiveCells_5 = {1'h0, (_decode_startingActiveCells_T_4 ? {_GEN_83 + 4'h1, 2'h1}
      : (_decode_startingActiveCells_T_2 ? {_GEN_84 + 5'h02, 1'h1} : _decode_startingActiveCells_retE16_T_44
      + 6'h05))};
  wire [6:0] decode_startingActiveCells_6 = {1'h0, (_decode_startingActiveCells_T_4 ? {_GEN_83 + 4'h1, 2'h2}
      : (_decode_startingActiveCells_T_2 ? {_decode_startingActiveCells_retE32_T_60 + 5'h03, 1'h0} :
      _decode_startingActiveCells_retE16_T_52 + 6'h06))};
  wire [6:0] decode_startingActiveCells_7 = {1'h0, (_decode_startingActiveCells_T_4 ? {_GEN_83 + 4'h1, 2'h3}
      : (_decode_startingActiveCells_T_2 ? {_decode_startingActiveCells_retE32_T_60 + 5'h03, 1'h1} :
      _decode_startingActiveCells_retE16_T_60 + 6'h07))};
  wire [6:0] decode_startingActiveCells_8 = (_decode_startingActiveCells_T_4 ? {_GEN_84 + 5'h02, 2'h0} :
      (_decode_startingActiveCells_T_2 ? {_GEN_86 + 6'h04, 1'h0} : {1'h0, decode_nfields, 3'h0} + 7'h08));
  wire [6:0] decode_startingActiveCells_9 = (_decode_startingActiveCells_T_4 ? {_GEN_84 + 5'h02, 2'h1} :
      (_decode_startingActiveCells_T_2 ? {_GEN_86 + 6'h04, 1'h1} : (_GEN_82 * 7'h09) + 7'h09));
  wire [6:0] decode_startingActiveCells_10 = (_decode_startingActiveCells_T_4 ? {_GEN_84 + 5'h02, 2'h2} :
      (_decode_startingActiveCells_T_2 ? {_decode_startingActiveCells_retE16_T_44 + 6'h05, 1'h0} : (_GEN_82
      * 7'h0a) + 7'h0a));
  wire [6:0] decode_startingActiveCells_11 = (_decode_startingActiveCells_T_4 ? {_GEN_84 + 5'h02, 2'h3} :
      (_decode_startingActiveCells_T_2 ? {_decode_startingActiveCells_retE16_T_44 + 6'h05, 1'h1} : (_GEN_82
      * 7'h0b) + 7'h0b));
  wire [6:0] decode_startingActiveCells_12 = (_decode_startingActiveCells_T_4 ?
      {_decode_startingActiveCells_retE32_T_60 + 5'h03, 2'h0} : (_decode_startingActiveCells_T_2 ?
      {_decode_startingActiveCells_retE16_T_52 + 6'h06, 1'h0} : _decode_startingActiveCells_retE8_T_36 +
      7'h0c));
  wire [6:0] decode_startingActiveCells_13 = (_decode_startingActiveCells_T_4 ?
      {_decode_startingActiveCells_retE32_T_60 + 5'h03, 2'h1} : (_decode_startingActiveCells_T_2 ?
      {_decode_startingActiveCells_retE16_T_52 + 6'h06, 1'h1} : (_GEN_82 * 7'h0d) + 7'h0d));
  wire [6:0] decode_startingActiveCells_14 = (_decode_startingActiveCells_T_4 ?
      {_decode_startingActiveCells_retE32_T_60 + 5'h03, 2'h2} : (_decode_startingActiveCells_T_2 ?
      {_decode_startingActiveCells_retE16_T_60 + 6'h07, 1'h0} : _decode_startingActiveCells_retE8_T_42 +
      7'h0e));
  wire [6:0] decode_startingActiveCells_15 = (_decode_startingActiveCells_T_4 ?
      {_decode_startingActiveCells_retE32_T_60 + 5'h03, 2'h3} : (_decode_startingActiveCells_T_2 ?
      {_decode_startingActiveCells_retE16_T_60 + 6'h07, 1'h1} : _decode_startingActiveCells_retE8_T_45 +
      7'h0f));
  wire [3:0] _decode_ret_vector_segmentStep_T = 4'h1 << decode_dataElemBytesShift;
  wire [27:0] _GEN_87 = {7'h00, _decode_startingActiveCells_retE8_T_36 + 7'h10,
      _decode_startingActiveCells_retE8_T_42 + 7'h10, _decode_startingActiveCells_retE8_T_45 + 7'h10};

  // 6  16 路向量输入按目的字节分发。多路命中时用掩码或，保持硬件并行选择语义。
  wire [127:0] destination [0:15];
  wire [7:0] storeValue [0:15];
  assign destination[0] = step_vectorDataActive_0;
  assign storeValue[0] = step_vectorDataBytes_0;
  assign destination[1] = step_vectorDataActive_1;
  assign storeValue[1] = step_vectorDataBytes_1;
  assign destination[2] = step_vectorDataActive_2;
  assign storeValue[2] = step_vectorDataBytes_2;
  assign destination[3] = step_vectorDataActive_3;
  assign storeValue[3] = step_vectorDataBytes_3;
  assign destination[4] = step_vectorDataActive_4;
  assign storeValue[4] = step_vectorDataBytes_4;
  assign destination[5] = step_vectorDataActive_5;
  assign storeValue[5] = step_vectorDataBytes_5;
  assign destination[6] = step_vectorDataActive_6;
  assign storeValue[6] = step_vectorDataBytes_6;
  assign destination[7] = step_vectorDataActive_7;
  assign storeValue[7] = step_vectorDataBytes_7;
  assign destination[8] = step_vectorDataActive_8;
  assign storeValue[8] = step_vectorDataBytes_8;
  assign destination[9] = step_vectorDataActive_9;
  assign storeValue[9] = step_vectorDataBytes_9;
  assign destination[10] = step_vectorDataActive_10;
  assign storeValue[10] = step_vectorDataBytes_10;
  assign destination[11] = step_vectorDataActive_11;
  assign storeValue[11] = step_vectorDataBytes_11;
  assign destination[12] = step_vectorDataActive_12;
  assign storeValue[12] = step_vectorDataBytes_12;
  assign destination[13] = step_vectorDataActive_13;
  assign storeValue[13] = step_vectorDataBytes_13;
  assign destination[14] = step_vectorDataActive_14;
  assign storeValue[14] = step_vectorDataBytes_14;
  assign destination[15] = step_vectorDataActive_15;
  assign storeValue[15] = step_vectorDataBytes_15;

  wire [31:0] replyAddress = transactionAddresses[respTxid*32 +: 32];
  wire [127:0] replyMembers = transactionMasks[respTxid*128 +: 128];
  genvar b;
  generate
    for (b=0; b<128; b=b+1) begin : byte_engine
      // A. 新指令分配。startCell 之前和 endCell 开始的尾部字节需要保留旧值。
      wire reachable = b < io_uop_bits_unreachableCell_i;
      wire beforeStart = b < io_uop_bits_startCell_i;
      wire tailByte = reachable & (b >= io_uop_bits_endCell_i);
      wire selected = reachable & ~beforeStart & ~tailByte;
      wire preserve = (beforeStart | tailByte) & ~(|_decode_isTile_T_2);
      wire [2:0] initialPhase = (preserve ? preservedPhase : EMPTY)
                              | (selected ? {1'b0,decode_activeState} : EMPTY);

      // 段号和段内偏移都由常数计算。综合后每项只是选择常量，无运行时除法器。
      reg [6:0] segmentNumber;
      reg [4:0] segmentOffset;
      always @* begin
        case (io_uop_bits_bytesPerSegment_i)
          6'd1  : begin segmentNumber = b/1; segmentOffset = b%1; end
          6'd2  : begin segmentNumber = b/2; segmentOffset = b%2; end
          6'd3  : begin segmentNumber = b/3; segmentOffset = b%3; end
          6'd4  : begin segmentNumber = b/4; segmentOffset = b%4; end
          6'd5  : begin segmentNumber = b/5; segmentOffset = b%5; end
          6'd6  : begin segmentNumber = b/6; segmentOffset = b%6; end
          6'd7  : begin segmentNumber = b/7; segmentOffset = b%7; end
          6'd8  : begin segmentNumber = b/8; segmentOffset = b%8; end
          6'd10 : begin segmentNumber = b/10; segmentOffset = b%10; end
          6'd12 : begin segmentNumber = b/12; segmentOffset = b%12; end
          6'd14 : begin segmentNumber = b/14; segmentOffset = b%14; end
          6'd16 : begin segmentNumber = b/16; segmentOffset = b%16; end
          6'd20 : begin segmentNumber = b/20; segmentOffset = b%20; end
          6'd24 : begin segmentNumber = b/24; segmentOffset = b%24; end
          6'd28 : begin segmentNumber = b/28; segmentOffset = b%28; end
          6'd32 : begin segmentNumber = b/32; segmentOffset = b%32; end

          default: begin segmentNumber = 0; segmentOffset = 0; end
        endcase
      end
      wire [31:0] strideAddr = io_uop_bits_addr_i + segmentNumber * decode_effStride
                             + {27'd0,segmentOffset};
      wire [31:0] firstAddr = io_uop_bits_initAsConstStride_i ? strideAddr : io_uop_bits_addr_i + b;

      wire [7:0] distance = b - entry_cellIndex;
      assign started[b] = state_strictMode ? (distance < 16 && strictMember[distance[3:0]])
                         : canStart[b] & (~state_write | (|(byteMask[b] & wMask)));

      // B. 向量输入。地址索引、写数据和掩码共用同一组目的端口。
      assign idle[b] = phase[b] == EMPTY;
      assign waiting[b] = phase[b] == WAIT_OPERAND;
      wire readyToSend = phase[b] == READY;
      wire inFlight = phase[b] == SENT;
      assign canStart[b] = readyToSend & (row[b] == state_rowAddr);
      reg [31:0] indexDelta;
      reg [7:0] storeByte;
      reg [7:0] loadByte;
      reg laneHit, maskBit;
      // C. 普通读可以共享返回的整行。写与严格访问只认事务表记录的成员。
      assign responseHit[b] = respValid & ((state_strictMode | state_write) ? replyMembers[b]
                              : (row[b] == replyAddress[31:4]) & (inFlight | readyToSend));
      wire releaseByte = releaseMask[b];
      wire launch = effectiveStarts[b] & ~responseHit[b];
      wire finish = responseHit[b] & ~releaseByte;

      wire takeReply = ~state_write & finish;
      wire [15:0] replyMask = takeReply ? byteMask[b] : 16'd0;
      integer j;
      always @* begin
        indexDelta = 0;
        storeByte = 0;
        loadByte = 0;
        laneHit = 0;
        maskBit = 0;
        for (j=0; j<16; j=j+1) begin
          laneHit = laneHit | destination[j][b];
          maskBit = maskBit | (destination[j][b] & (vec_isVme | io_vectorData_bits_mask_bits_i[j]));
          indexDelta = indexDelta | ((destination[j][b] & waiting[b] & step_vectorIndexValid) ?
              indexValue[j] : 32'd0);
          storeByte = storeByte | ((destination[j][b] & waiting[b] & step_vectorDataPayloadValid) ?
              storeValue[j] : 8'd0);
          loadByte = loadByte | (replyMask[j] ? io_busResp_bits_rdata_i[8*j +: 8] : 8'd0);
        end
      end
      wire acceptLane = waiting[b] & laneHit;
      wire hasIndex = acceptLane & step_vectorIndexValid;
      wire hasStore = acceptLane & step_vectorDataPayloadValid;
      wire hasMask = acceptLane & step_vectorMaskValid;
      wire discard = hasMask & ~maskBit;
      wire operand = hasMask & maskBit;

      // D. 非法并发事件清空单元。直接写回的 store 允许从 READY 或 SENT 释放。
      wire [2:0] eventCount = {2'b0,discard} + {2'b0,operand} + {2'b0,launch} + {2'b0,finish} +
          {2'b0,releaseByte};
      wire legal = (eventCount < 2)
                 & (~launch | readyToSend)
                 & (~finish | inFlight | readyToSend)
                 & (~releaseByte | idle[b] | (phase[b] == COMPLETE) | (state_write & (inFlight | readyToSend)))
                 & (state_write | ~responseHit[b] | ~releaseByte)
                 & (~allocate | idle[b] | releaseByte)
                 & (~hasIndex | discard | operand) & (~hasStore | (state_write & (discard | operand)))
                 & (~hasMask | discard | operand) & (~discard | waiting[b]) & (~operand | waiting[b])
                 & (~state_write | ~operand | hasStore);
      wire [2:0] actionPhase = (discard ? COMPLETE : EMPTY) | (operand ? READY : EMPTY)
                             | (launch ? SENT : EMPTY) | (finish ? COMPLETE : EMPTY);
      wire [2:0] nextPhase = legal ? actionPhase |
           ((discard | operand | launch | finish | releaseByte) ? EMPTY : phase[b]) : EMPTY;
      assign emptyAfterAction[b] = nextPhase == EMPTY;
      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) phase[b] <= EMPTY;
        else phase[b] <= allocate ? initialPhase : nextPhase;
      end

      // E. 索引低四位旋转行内掩码。移出最高位表示地址跨行，行号再加一。
      wire [31:0] shifted = {16'b0,byteMask[b]} << indexDelta[3:0];
      assign updatedRow[b] = hasIndex ? row[b] + indexDelta[31:4] + {27'd0,|shifted[31:16]} : row[b];
      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) row[b] <= 0;
        else if (allocate) begin
          if (selected) row[b] <= firstAddr[31:4];
        end else if (legal) begin
          if (hasIndex) row[b] <= updatedRow[b];
        end else row[b] <= 0;
      end
      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) byteMask[b] <= 0;
        else if (allocate) begin
          if (selected) byteMask[b] <= 16'h1 << firstAddr[3:0];
        end else if (legal) begin
          if (hasIndex) byteMask[b] <= shifted[15:0] | shifted[31:16];
        end else byteMask[b] <= 0;
      end

      // F. 标量写入只占最前面四个单元。加载返回的字节优先于新操作数。
      wire [7:0] firstByte = selected & decode_isScalarStore
                           ? io_uop_bits_data_i[(b%4)*8 +: 8] : payload[b];
      wire [7:0] fromStore = (state_write & operand) ? storeByte : payload[b];
      wire [7:0] fromIssue = (b<4 && allocate) ? firstByte : fromStore;
      wire [7:0] nextByte = loadByte | (takeReply ? 8'd0 : fromIssue);
      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) payload[b] <= 0;
        else payload[b] <= legal ? nextByte : 8'd0;
      end
    end
  endgenerate

  // 7  槽级寄存器。分配时装入描述符，后续由各自的握手信号推进。
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_pc <= 32'h00000000;
    end else begin
      if (allocate) begin
        state_pc <= io_uop_bits_pc_i;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_write <= 1'h0;
    end else begin
      if (allocate) begin
        state_write <= io_uop_bits_store_i;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_faulted <= 1'h0;
    end else begin
      state_faulted <= ~allocate & isFault;
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_strictMode <= 1'h0;
    end else begin
      if (allocate) begin
        state_strictMode <= |{_decode_isOrderedIndexed_T_1, _decode_isOrderedIndexed_T} | io_uop_bits_strict_i;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_rd <= 5'h00;
    end else begin
      if (allocate) begin
        state_rd <= io_uop_bits_rd_i;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_skipWriteback <= 1'h0;
    end else begin
      if (allocate) begin
        state_skipWriteback <= io_uop_bits_store_i & |{decode_isScalar, _decode_is2Byte_T_3,
            _decode_is4Byte_T_2, _decode_isTile_T_1, _decode_isTile_T};
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_scalarWritebackMode <= 3'h0;
    end else begin
      if (allocate) begin
        state_scalarWritebackMode <= (io_uop_bits_op_i == (5'h0d) ? (io_uop_bits_store_i ? 3'h0 : 3'h6) :
            (io_uop_bits_op_i == (5'h0c) ? (io_uop_bits_store_i ? 3'h0 : 3'h5) : (io_uop_bits_op_i == (5'h02) ?
            3'h5 : (io_uop_bits_op_i == (5'h04) ? 3'h3 : (io_uop_bits_op_i == (5'h01) ? 3'h4 : {1'h0,
            (io_uop_bits_op_i == (5'h03) ? 2'h1 : {~(|io_uop_bits_op_i), 1'h0})})))));
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_tx1Size <= 5'h00;
    end else begin
      if (allocate) begin
        state_tx1Size <= ((_GEN_72 | (|_decode_is2Byte_T_4 ? (&io_uop_bits_addr_i[3:0] ?
            (_decode_bytesInRow1_T_1 == (5'h03) ? 5'h04 : _decode_bytesInRow1_T_1) : 5'h02 <<
            (_decode_tx1SizeSameRow_T[0] ? 2'h0 : (_decode_tx1SizeSameRow_T[1] ? 2'h1 : {1'h1,
            ~_decode_tx1SizeSameRow_T[2]}))) : 5'h00)) | (|_decode_is4Byte_T_3 ? (io_uop_bits_addr_i[3:0] >
            (4'hc) ? (_decode_bytesInRow1_T_1 == (5'h03) ? 5'h04 : _decode_bytesInRow1_T_1) :
            (io_uop_bits_addr_i[1:0] == (2'h0) ? 5'h04 : 5'h08 << io_uop_bits_addr_i[2])) : 5'h00)) | {_GEN_71
            == 10'h000, 4'h0};
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_tx2Size <= 5'h00;
    end else begin
      if (allocate) begin
        state_tx2Size <= ((_GEN_72 | (|_decode_is2Byte_T_4 ? (_decode_bytesInRow2_T == (5'h03) ? 5'h04 :
            _decode_bytesInRow2_T) : 5'h00)) | (|_decode_is4Byte_T_3 ? (_decode_bytesInRow2_T_1 == (5'h03) ?
            5'h04 : _decode_bytesInRow2_T_1) : 5'h00)) | {_GEN_71 == 10'h000, 4'h0};
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_float_writeback <= 1'h0;
    end else begin
      if (allocate) begin
        state_float_writeback <= |_decode_isFloat_T_2 & ~io_uop_bits_store_i;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_isVme <= 1'h0;
    end else begin
      if (allocate) begin
        vec_isVme <= |_decode_isTile_T_2;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_faultOnlyFirst <= 1'h0;
    end else begin
      if (allocate) begin
        vec_faultOnlyFirst <= io_uop_bits_faultOnlyFirst_i;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e8_ei8 <= 1'h0;
    end else begin
      if (allocate) begin
        vec_indexSliceSel_e8_ei8 <= decode_ret_vector_indexSliceSel_is_e8 &
            decode_ret_vector_indexSliceSel_is_ei8;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e8_ei16 <= 1'h0;
    end else begin
      if (allocate) begin
        vec_indexSliceSel_e8_ei16 <= decode_ret_vector_indexSliceSel_is_e8 &
            decode_ret_vector_indexSliceSel_is_ei16;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e8_ei32 <= 1'h0;
    end else begin
      if (allocate) begin
        vec_indexSliceSel_e8_ei32 <= decode_ret_vector_indexSliceSel_is_e8 &
            decode_ret_vector_indexSliceSel_is_ei32;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e16_ei8_0 <= 1'h0;
    end else begin
      if (allocate) begin
        vec_indexSliceSel_e16_ei8_0 <= decode_ret_vector_indexSliceSel_is_e16 &
            decode_ret_vector_indexSliceSel_is_ei8;
      end else begin
        if (step_nextDataEmul) begin
          vec_indexSliceSel_e16_ei8_0 <= (_step_ret_vector_dataEmul_T & vec_indexSliceSel_e16_ei8_0) |
              vec_indexSliceSel_e16_ei8_1;
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e16_ei8_1 <= 1'h0;
    end else begin
      vec_indexSliceSel_e16_ei8_1 <= ~allocate & (step_nextDataEmul ? ~_step_ret_vector_dataEmul_T &
          vec_indexSliceSel_e16_ei8_0 : vec_indexSliceSel_e16_ei8_1);
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e16_ei16 <= 1'h0;
    end else begin
      if (allocate) begin
        vec_indexSliceSel_e16_ei16 <= decode_ret_vector_indexSliceSel_is_e16 &
            decode_ret_vector_indexSliceSel_is_ei16;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e16_ei32 <= 1'h0;
    end else begin
      if (allocate) begin
        vec_indexSliceSel_e16_ei32 <= decode_ret_vector_indexSliceSel_is_e16 &
            decode_ret_vector_indexSliceSel_is_ei32;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e32_ei8_0 <= 1'h0;
    end else begin
      if (allocate) begin
        vec_indexSliceSel_e32_ei8_0 <= decode_ret_vector_indexSliceSel_is_e32 &
            decode_ret_vector_indexSliceSel_is_ei8;
      end else begin
        if (step_nextDataEmul) begin
          vec_indexSliceSel_e32_ei8_0 <= (_step_ret_vector_dataEmul_T & ((vec_indexSliceSel_e32_ei8_0 |
              vec_indexSliceSel_e32_ei8_1) | vec_indexSliceSel_e32_ei8_2)) | vec_indexSliceSel_e32_ei8_3;
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e32_ei8_1 <= 1'h0;
    end else begin
      vec_indexSliceSel_e32_ei8_1 <= ~allocate & (step_nextDataEmul ? ~_step_ret_vector_dataEmul_T &
          vec_indexSliceSel_e32_ei8_0 : vec_indexSliceSel_e32_ei8_1);
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e32_ei8_2 <= 1'h0;
    end else begin
      vec_indexSliceSel_e32_ei8_2 <= ~allocate & (step_nextDataEmul ? ~_step_ret_vector_dataEmul_T &
          vec_indexSliceSel_e32_ei8_1 : vec_indexSliceSel_e32_ei8_2);
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e32_ei8_3 <= 1'h0;
    end else begin
      vec_indexSliceSel_e32_ei8_3 <= ~allocate & (step_nextDataEmul ? ~_step_ret_vector_dataEmul_T &
          vec_indexSliceSel_e32_ei8_2 : vec_indexSliceSel_e32_ei8_3);
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e32_ei16_0 <= 1'h0;
    end else begin
      if (allocate) begin
        vec_indexSliceSel_e32_ei16_0 <= decode_ret_vector_indexSliceSel_is_e32 &
            decode_ret_vector_indexSliceSel_is_ei16;
      end else begin
        if (step_nextDataEmul) begin
          vec_indexSliceSel_e32_ei16_0 <= (_step_ret_vector_dataEmul_T & vec_indexSliceSel_e32_ei16_0) |
              vec_indexSliceSel_e32_ei16_1;
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e32_ei16_1 <= 1'h0;
    end else begin
      vec_indexSliceSel_e32_ei16_1 <= ~allocate & (step_nextDataEmul ? ~_step_ret_vector_dataEmul_T &
          vec_indexSliceSel_e32_ei16_0 : vec_indexSliceSel_e32_ei16_1);
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_indexSliceSel_e32_ei32 <= 1'h0;
    end else begin
      if (allocate) begin
        vec_indexSliceSel_e32_ei32 <= decode_ret_vector_indexSliceSel_is_e32 &
            decode_ret_vector_indexSliceSel_is_ei32;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_segmentStep <= 3'h0;
    end else begin
      if (allocate) begin
        vec_segmentStep <= (|vectorOpcodes ? _decode_ret_vector_segmentStep_T[2:0] : 3'h0);
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_emulStep <= 7'h00;
    end else begin
      if (allocate) begin
        vec_emulStep <= (|vectorOpcodes ? _GEN_87[decode_dataElemBytesShift * 7+:7] : 7'h00);
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_vectorsPerSegMinusOneOrig <= 3'h0;
    end else begin
      if (allocate) begin
        vec_vectorsPerSegMinusOneOrig <= (~(|vectorOpcodes) | io_uop_bits_emul_data_orig_i[2] ? 3'h0 :
            _decode_maxVectorPerSegmentOrig_T_2[2:0] - 3'h1);
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_endCell <= 8'h00;
    end else begin
      if (allocate) begin
        vec_endCell <= (|vectorOpcodes ? io_uop_bits_endCell_i : 8'h00);
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_faultingCell <= 8'h80;
    end else begin
      if (allocate) begin
        vec_faultingCell <= 8'h80;
      end else begin
        if (newFault & ~state_faulted) begin
          vec_faultingCell <= faultElemAndCell_2;
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataSubvector_curr <= 2'h0;
    end else begin
      if (allocate) begin
        vec_dataSubvector_curr <= 2'h0;
      end else begin
        if (step_vectorDataValid) begin
          vec_dataSubvector_curr <= (_step_nextDataSegment_T ? 2'h0 : vec_dataSubvector_curr + 2'h1);
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataSubvector_max <= 2'h0;
    end else begin
      if (allocate) begin
        vec_dataSubvector_max <= (|_decode_isIndexed_T_4 ? ((_decode_subvectors_T == 9'h031) |
            (_decode_subvectors_T == 9'h030) ? 2'h3 : {1'h0, ((((((_decode_subvectors_T == 9'h037) |
            (_decode_subvectors_T == 9'h072)) | (_decode_subvectors_T == 9'h071)) | (_decode_subvectors_T ==
            9'h070)) | (_decode_subvectors_T == 9'h02a)) | (_decode_subvectors_T == 9'h029)) |
            (_decode_subvectors_T == 9'h028)}) : 2'h0);
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataSubvectorTheoretical <= 2'h0;
    end else begin
      if (allocate) begin
        vec_dataSubvectorTheoretical <= (|_decode_isIndexed_T_4 ? (decode_subvectors_hi == (6'h06) ? 2'h3 :
            {1'h0, (decode_subvectors_hi == 6'h0e) | (decode_subvectors_hi == 6'h05)}) : 2'h0);
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataSegment_curr <= 3'h0;
    end else begin
      if (allocate) begin
        vec_dataSegment_curr <= 3'h0;
      end else begin
        if (step_nextDataSegment) begin
          vec_dataSegment_curr <= (_step_ret_vector_dataSegment_T ? 3'h0 : vec_dataSegment_curr + 3'h1);
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataSegment_max <= 3'h0;
    end else begin
      if (allocate) begin
        vec_dataSegment_max <= decode_ret_vector_dataSegment_ret_max;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataEmul_curr <= 3'h0;
    end else begin
      if (allocate) begin
        vec_dataEmul_curr <= 3'h0;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataEmul_curr <= (_step_ret_vector_dataEmul_T ? 3'h0 : vec_dataEmul_curr + 3'h1);
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataEmul_max <= 3'h0;
    end else begin
      if (allocate) begin
        vec_dataEmul_max <= decode_ret_vector_dataEmul_ret_max;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_0 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_0 <= 7'h00;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_0 <= vec_dataActiveCells_0 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_0 <= vec_dataActiveCells_0 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_1 <= 7'h01;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_1 <= decode_startingActiveCells_1;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_1 <= vec_dataActiveCells_1 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_1 <= vec_dataActiveCells_1 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_2 <= 7'h02;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_2 <= decode_startingActiveCells_2;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_2 <= vec_dataActiveCells_2 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_2 <= vec_dataActiveCells_2 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_3 <= 7'h03;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_3 <= decode_startingActiveCells_3;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_3 <= vec_dataActiveCells_3 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_3 <= vec_dataActiveCells_3 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_4 <= 7'h04;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_4 <= decode_startingActiveCells_4;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_4 <= vec_dataActiveCells_4 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_4 <= vec_dataActiveCells_4 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_5 <= 7'h05;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_5 <= decode_startingActiveCells_5;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_5 <= vec_dataActiveCells_5 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_5 <= vec_dataActiveCells_5 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_6 <= 7'h06;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_6 <= decode_startingActiveCells_6;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_6 <= vec_dataActiveCells_6 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_6 <= vec_dataActiveCells_6 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_7 <= 7'h07;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_7 <= decode_startingActiveCells_7;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_7 <= vec_dataActiveCells_7 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_7 <= vec_dataActiveCells_7 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_8 <= 7'h08;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_8 <= decode_startingActiveCells_8;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_8 <= vec_dataActiveCells_8 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_8 <= vec_dataActiveCells_8 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_9 <= 7'h09;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_9 <= decode_startingActiveCells_9;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_9 <= vec_dataActiveCells_9 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_9 <= vec_dataActiveCells_9 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_10 <= 7'h0a;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_10 <= decode_startingActiveCells_10;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_10 <= vec_dataActiveCells_10 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_10 <= vec_dataActiveCells_10 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_11 <= 7'h0b;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_11 <= decode_startingActiveCells_11;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_11 <= vec_dataActiveCells_11 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_11 <= vec_dataActiveCells_11 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_12 <= 7'h0c;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_12 <= decode_startingActiveCells_12;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_12 <= vec_dataActiveCells_12 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_12 <= vec_dataActiveCells_12 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_13 <= 7'h0d;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_13 <= decode_startingActiveCells_13;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_13 <= vec_dataActiveCells_13 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_13 <= vec_dataActiveCells_13 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_14 <= 7'h0e;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_14 <= decode_startingActiveCells_14;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_14 <= vec_dataActiveCells_14 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_14 <= vec_dataActiveCells_14 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_dataActiveCells_15 <= 7'h0f;
    end else begin
      if (allocate) begin
        vec_dataActiveCells_15 <= decode_startingActiveCells_15;
      end else begin
        if (step_nextDataEmul) begin
          vec_dataActiveCells_15 <= vec_dataActiveCells_15 + vec_emulStep;
        end else begin
          if (step_nextDataSegment) begin
            vec_dataActiveCells_15 <= vec_dataActiveCells_15 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackSegment_curr <= 3'h0;
    end else begin
      if (allocate) begin
        vec_writebackSegment_curr <= 3'h0;
      end else begin
        if (step_nextWriteback) begin
          vec_writebackSegment_curr <= (_step_ret_vector_writebackSegment_T ? 3'h0 :
              vec_writebackSegment_curr + 3'h1);
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackSegment_max <= 3'h0;
    end else begin
      if (allocate) begin
        vec_writebackSegment_max <= decode_ret_vector_dataSegment_ret_max;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackEmul_curr <= 3'h0;
    end else begin
      if (allocate) begin
        vec_writebackEmul_curr <= 3'h0;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackEmul_curr <= (_step_ret_vector_writebackEmul_T ? 3'h0 : vec_writebackEmul_curr + 3'h1);
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackEmul_max <= 3'h0;
    end else begin
      if (allocate) begin
        vec_writebackEmul_max <= decode_ret_vector_dataEmul_ret_max;
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_valid <= 1'h0;
    end else begin
      vec_writebackActiveCells_valid <= (allocate ? |vectorOpcodes & (~io_uop_bits_store_i |
          ~(|_decode_isTile_T_2)) : (vec_writebackActiveCells_valid & ~(step_nextWritebackEmul &
          _step_ret_vector_writebackEmul_T)) & ~allReleased);
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_0 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_0 <= 7'h00;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_0 <= vec_writebackActiveCells_bits_0 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_0 <= vec_writebackActiveCells_bits_0 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_1 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_1 <= decode_startingActiveCells_1;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_1 <= vec_writebackActiveCells_bits_1 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_1 <= vec_writebackActiveCells_bits_1 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_2 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_2 <= decode_startingActiveCells_2;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_2 <= vec_writebackActiveCells_bits_2 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_2 <= vec_writebackActiveCells_bits_2 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_3 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_3 <= decode_startingActiveCells_3;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_3 <= vec_writebackActiveCells_bits_3 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_3 <= vec_writebackActiveCells_bits_3 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_4 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_4 <= decode_startingActiveCells_4;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_4 <= vec_writebackActiveCells_bits_4 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_4 <= vec_writebackActiveCells_bits_4 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_5 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_5 <= decode_startingActiveCells_5;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_5 <= vec_writebackActiveCells_bits_5 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_5 <= vec_writebackActiveCells_bits_5 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_6 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_6 <= decode_startingActiveCells_6;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_6 <= vec_writebackActiveCells_bits_6 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_6 <= vec_writebackActiveCells_bits_6 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_7 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_7 <= decode_startingActiveCells_7;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_7 <= vec_writebackActiveCells_bits_7 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_7 <= vec_writebackActiveCells_bits_7 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_8 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_8 <= decode_startingActiveCells_8;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_8 <= vec_writebackActiveCells_bits_8 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_8 <= vec_writebackActiveCells_bits_8 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_9 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_9 <= decode_startingActiveCells_9;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_9 <= vec_writebackActiveCells_bits_9 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_9 <= vec_writebackActiveCells_bits_9 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_10 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_10 <= decode_startingActiveCells_10;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_10 <= vec_writebackActiveCells_bits_10 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_10 <= vec_writebackActiveCells_bits_10 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_11 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_11 <= decode_startingActiveCells_11;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_11 <= vec_writebackActiveCells_bits_11 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_11 <= vec_writebackActiveCells_bits_11 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_12 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_12 <= decode_startingActiveCells_12;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_12 <= vec_writebackActiveCells_bits_12 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_12 <= vec_writebackActiveCells_bits_12 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_13 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_13 <= decode_startingActiveCells_13;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_13 <= vec_writebackActiveCells_bits_13 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_13 <= vec_writebackActiveCells_bits_13 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_14 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_14 <= decode_startingActiveCells_14;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_14 <= vec_writebackActiveCells_bits_14 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_14 <= vec_writebackActiveCells_bits_14 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      vec_writebackActiveCells_bits_15 <= 7'h00;
    end else begin
      if (allocate) begin
        vec_writebackActiveCells_bits_15 <= decode_startingActiveCells_15;
      end else begin
        if (step_nextWritebackEmul) begin
          vec_writebackActiveCells_bits_15 <= vec_writebackActiveCells_bits_15 + vec_emulStep;
        end else begin
          if (step_nextWriteback) begin
            vec_writebackActiveCells_bits_15 <= vec_writebackActiveCells_bits_15 + _GEN_80;
          end
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_leadIndex <= 7'h00;
    end else begin
      if (allocate) begin
        state_leadIndex <= 7'h00;
      end else begin
        if (canMoveLead) begin
          state_leadIndex <= {2'h0, moveLeadOH[16], |moveLeadOH[15:8], |_step_moveLead_T_3[6:3],
              |_step_moveLead_T_5[2:1], _step_moveLead_T_5[2] | _step_moveLead_T_5[0]} + state_leadIndex;
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_rowAddr <= 28'h0000000;
    end else begin
      state_rowAddr <= (allocate ? io_uop_bits_addr_i[31:4] : (canMoveLead ? ((((((((((((((((moveLeadOH[0] ?
          rowCandidate[0] : 28'h0000000) | (moveLeadOH[1] ? rowCandidate[1] : 28'h0000000)) | (moveLeadOH[2]
          ? rowCandidate[2] : 28'h0000000)) | (moveLeadOH[3] ? rowCandidate[3] : 28'h0000000)) |
          (moveLeadOH[4] ? rowCandidate[4] : 28'h0000000)) | (moveLeadOH[5] ? rowCandidate[5] :
          28'h0000000)) | (moveLeadOH[6] ? rowCandidate[6] : 28'h0000000)) | (moveLeadOH[7] ?
          rowCandidate[7] : 28'h0000000)) | (moveLeadOH[8] ? rowCandidate[8] : 28'h0000000)) |
          (moveLeadOH[9] ? rowCandidate[9] : 28'h0000000)) | (moveLeadOH[10] ? rowCandidate[10] :
          28'h0000000)) | (moveLeadOH[11] ? rowCandidate[11] : 28'h0000000)) | (moveLeadOH[12] ?
          rowCandidate[12] : 28'h0000000)) | (moveLeadOH[13] ? rowCandidate[13] : 28'h0000000)) |
          (moveLeadOH[14] ? rowCandidate[14] : 28'h0000000)) | (moveLeadOH[15] ? rowCandidate[15] :
          28'h0000000)) | (moveLeadOH[16] ? rowCandidate[16] : 28'h0000000) : rowCandidate[0]));
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      state_isDone <= 1'h1;
    end else begin
      state_isDone <= ~allocate & allReleased;
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      txPending_valid <= 1'h0;
    end else begin
      txPending_valid <= ~txFire & txOutgoing_valid;
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      txPending_bits_txid <= 3'h0;
    end else begin
      if (txFire) begin
        txPending_bits_txid <= 3'h0;
      end else begin
        if (txPending_valid) begin
          // 反压时保持本笔请求。
        end else begin
          txPending_bits_txid <= _txidAllocator_io_alloc_bits;
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      txPending_bits_req_rowAddr <= 28'h0000000;
    end else begin
      if (txFire) begin
        txPending_bits_req_rowAddr <= 28'h0000000;
      end else begin
        if (txPending_valid) begin
          // 反压时保持本笔请求。
        end else begin
          txPending_bits_req_rowAddr <= state_rowAddr;
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      txPending_bits_req_offset <= 4'h0;
    end else begin
      if (txFire) begin
        txPending_bits_req_offset <= 4'h0;
      end else begin
        if (txPending_valid) begin
          // 反压时保持本笔请求。
        end else begin
          txPending_bits_req_offset <= txOffset;
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      txPending_bits_req_size <= 5'h00;
    end else begin
      if (txFire) begin
        txPending_bits_req_size <= 5'h00;
      end else begin
        if (txPending_valid) begin
          // 反压时保持本笔请求。
        end else begin
          txPending_bits_req_size <= txSize;
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      txPending_bits_req_write <= 1'h0;
    end else begin
      txPending_bits_req_write <= ~txFire & txOutgoing_bits_req_write;
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      txPending_bits_req_wdata <= 128'h00000000000000000000000000000000;
    end else begin
      if (txFire) begin
        txPending_bits_req_wdata <= 128'h00000000000000000000000000000000;
      end else begin
        if (txPending_valid) begin
          // 反压时保持本笔请求。
        end else begin
          txPending_bits_req_wdata <= wData;
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      txPending_bits_req_wmask <= 16'h0000;
    end else begin
      if (txFire) begin
        txPending_bits_req_wmask <= 16'h0000;
      end else begin
        if (txPending_valid) begin
          // 反压时保持本笔请求。
        end else begin
          txPending_bits_req_wmask <= wMask;
        end
      end
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      io_busReq_prevPending <= 1'h0;
    end else begin
      io_busReq_prevPending <= io_busReq_out_valid & ~io_busReq_ready_i;
    end
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) begin
      io_busReq_prevPending_1 <= 1'h0;
    end else begin
      io_busReq_prevPending_1 <= io_busReq_out_valid & ~io_busReq_ready_i;
    end
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_txid <= io_busReq_out_bits_txid;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_req_rowAddr <= io_busReq_out_bits_req_rowAddr;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_req_offset <= io_busReq_out_bits_req_offset;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_req_size <= io_busReq_out_bits_req_size;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_req_write <= io_busReq_out_bits_req_write;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_req_wdata <= io_busReq_out_bits_req_wdata;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_req_wmask <= io_busReq_out_bits_req_wmask;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_1_txid <= io_busReq_out_bits_txid;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_1_req_rowAddr <= io_busReq_out_bits_req_rowAddr;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_1_req_offset <= io_busReq_out_bits_req_offset;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_1_req_size <= io_busReq_out_bits_req_size;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_1_req_write <= io_busReq_out_bits_req_write;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_1_req_wdata <= io_busReq_out_bits_req_wdata;
  end

  always @(posedge clock_i) begin
    io_busReq_prevBits_1_req_wmask <= io_busReq_out_bits_req_wmask;
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h0)) begin
      bookkeeping_0_addr <= entry_y;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h0)) begin
      bookkeeping_0_mask <= starts;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h0)) begin
      bookkeeping_0_cellIndex <= entry_cellIndex;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h1)) begin
      bookkeeping_1_addr <= entry_y;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h1)) begin
      bookkeeping_1_mask <= starts;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h1)) begin
      bookkeeping_1_cellIndex <= entry_cellIndex;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h2)) begin
      bookkeeping_2_addr <= entry_y;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h2)) begin
      bookkeeping_2_mask <= starts;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h2)) begin
      bookkeeping_2_cellIndex <= entry_cellIndex;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h3)) begin
      bookkeeping_3_addr <= entry_y;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h3)) begin
      bookkeeping_3_mask <= starts;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h3)) begin
      bookkeeping_3_cellIndex <= entry_cellIndex;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h4)) begin
      bookkeeping_4_addr <= entry_y;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h4)) begin
      bookkeeping_4_mask <= starts;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h4)) begin
      bookkeeping_4_cellIndex <= entry_cellIndex;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h5)) begin
      bookkeeping_5_addr <= entry_y;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h5)) begin
      bookkeeping_5_mask <= starts;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h5)) begin
      bookkeeping_5_cellIndex <= entry_cellIndex;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h6)) begin
      bookkeeping_6_addr <= entry_y;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h6)) begin
      bookkeeping_6_mask <= starts;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (txOutgoing_bits_txid == 3'h6)) begin
      bookkeeping_6_cellIndex <= entry_cellIndex;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (&txOutgoing_bits_txid)) begin
      bookkeeping_7_addr <= entry_y;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (&txOutgoing_bits_txid)) begin
      bookkeeping_7_mask <= starts;
    end
  end

  always @(posedge clock_i) begin
    if (txFire & (&txOutgoing_bits_txid)) begin
      bookkeeping_7_cellIndex <= entry_cellIndex;
    end
  end

  wire [127:0] starts = (reqValid ? started : 128'h00000000000000000000000000000000);
  wire [31:0] entry_y = {txOutgoing_bits_req_rowAddr, txOutgoing_bits_req_offset};
  IndexAllocatorShifting_1 txidAllocator(
    .clock_i(clock_i),
    .reset_i(reset_i),
    .io_alloc_ready_i(txFire),
    .io_alloc_valid_o(_txidAllocator_io_alloc_valid),
    .io_alloc_bits_o(_txidAllocator_io_alloc_bits),
    .io_free_valid_i(respValid),
    .io_free_bits_i(respTxid)
  );
  Queue1_UInt3 faultQueue(
    .clock_i(clock_i),
    .reset_i(reset_i),
    .io_enq_valid_i(txOutgoing_valid & isFault),
    .io_enq_bits_i(txOutgoing_bits_txid),
    .io_deq_ready_i(~io_busResp_valid_i),
    .io_deq_valid_o(_faultQueue_io_deq_valid),
    .io_deq_bits_o(_faultQueue_io_deq_bits)
  );
  assign io_uop_ready_o = allReleased;
  assign io_vectorData_ready_o = (|waiting) & ~vec_isVme;
  assign io_busReq_valid_o = io_busReq_out_valid;
  assign io_busReq_bits_txid_o = io_busReq_out_bits_txid;
  assign io_busReq_bits_req_rowAddr_o = io_busReq_out_bits_req_rowAddr;
  assign io_busReq_bits_req_offset_o = io_busReq_out_bits_req_offset;
  assign io_busReq_bits_req_size_o = io_busReq_out_bits_req_size;
  assign io_busReq_bits_req_write_o = io_busReq_out_bits_req_write;
  assign io_busReq_bits_req_wdata_o = io_busReq_out_bits_req_wdata;
  assign io_busReq_bits_req_wmask_o = io_busReq_out_bits_req_wmask;
  assign io_intWriteback_valid_o = req_y_valid;
  assign io_intWriteback_bits_addr_o = state_rd;
  assign io_intWriteback_bits_data_o = (state_float_writeback ? 32'h00000000 : scalarReq_bits);
  assign io_floatWriteback_valid_o = writebackReq_float_valid;
  assign io_floatWriteback_bits_addr_o = state_rd;
  assign io_floatWriteback_bits_data_o = (state_float_writeback ? scalarReq_bits : 32'h00000000);
  assign io_vectorWriteback_valid_o = io_vectorWriteback_valid_0;
  assign io_vectorWriteback_bits_addr_o = (state_rd + ({2'h0, vec_writebackSegment_curr} * {1'h0, {1'h0,
      vec_vectorsPerSegMinusOneOrig} + 4'h1})) + {2'h0, vec_writebackEmul_curr};
  assign io_vectorWriteback_bits_data_o = vectorWbData;
  assign io_vectorWriteback_bits_last_o = state_write;
  assign io_vectorWriteback_bits_ff_tail_index_o = {1'h0, {1'h0, {1'h0, {1'h0, {1'h0,
      vec_writebackActiveCells_bits_0} < validLimit_1} + {1'h0, {1'h0, vec_writebackActiveCells_bits_1} <
      validLimit_1}} + {1'h0, {1'h0, {1'h0, vec_writebackActiveCells_bits_2} < validLimit_1} + {1'h0, {1'h0,
      vec_writebackActiveCells_bits_3} < validLimit_1}}} + {1'h0, {1'h0, {1'h0, {1'h0,
      vec_writebackActiveCells_bits_4} < validLimit_1} + {1'h0, {1'h0, vec_writebackActiveCells_bits_5} <
      validLimit_1}} + {1'h0, {1'h0, {1'h0, vec_writebackActiveCells_bits_6} < validLimit_1} + {1'h0, {1'h0,
      vec_writebackActiveCells_bits_7} < validLimit_1}}}} + {1'h0, {1'h0, {1'h0, {1'h0, {1'h0,
      vec_writebackActiveCells_bits_8} < validLimit_1} + {1'h0, {1'h0, vec_writebackActiveCells_bits_9} <
      validLimit_1}} + {1'h0, {1'h0, {1'h0, vec_writebackActiveCells_bits_10} < validLimit_1} + {1'h0,
      {1'h0, vec_writebackActiveCells_bits_11} < validLimit_1}}} + {1'h0, {1'h0, {1'h0, {1'h0,
      vec_writebackActiveCells_bits_12} < validLimit_1} + {1'h0, {1'h0, vec_writebackActiveCells_bits_13} <
      validLimit_1}} + {1'h0, {1'h0, {1'h0, vec_writebackActiveCells_bits_14} < validLimit_1} + {1'h0,
      {1'h0, vec_writebackActiveCells_bits_15} < validLimit_1}}}};
  assign io_vmeWriteback_valid_o = io_vmeWriteback_valid_0;
  assign io_vmeWriteback_bits_data_o = vectorWbData;
  assign io_pc_o = state_pc;
  assign io_fault_valid_o = isNewFault & ~isFfNonZeroFault;
  assign io_fault_bits_write_o = state_write;
  assign io_fault_bits_addr_o = transactionAddresses[respTxid * 32+:32];
  assign io_fault_bits_epc_o = state_pc;
  assign io_fault_bits_vstart_valid_o = (|vec_segmentStep & isNewFault) & ~isFfNonZeroFault;
  assign io_fault_bits_vstart_bits_o = faultElemAndCell_1[6:0];
  assign io_vlUpdate_valid_o = isFfNonZeroFault;
  assign io_vlUpdate_bits_o = faultElemAndCell_1;
  assign io_ffActive_o = vec_faultOnlyFirst & ~state_isDone;
endmodule
