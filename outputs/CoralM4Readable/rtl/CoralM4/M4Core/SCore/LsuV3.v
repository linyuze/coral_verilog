// Coral M4 · LsuV3
// 原始实现  hdl/chisel/src/coralnpu/scalar/Lsu.scala
// 四路请求 → 展开微操作 → 顺序压紧 → 四项队列 → 一个执行槽 → TL-UL。
// 刷新命令与普通访存分开。首错加载计数覆盖队列、执行槽和返回级。
module LsuV3 (
  input  wire            clock,
  input  wire            reset,

  // req_0
  output wire            io_req_0_ready,
  input  wire            io_req_0_valid,
  input  wire            io_req_0_bits_store,
  input  wire [4:0]      io_req_0_bits_addr,
  input  wire [4:0]      io_req_0_bits_op,
  input  wire [31:0]     io_req_0_bits_pc,
  input  wire [2:0]      io_req_0_bits_elemWidth,
  input  wire [2:0]      io_req_0_bits_nfields,
  input  wire [4:0]      io_req_0_bits_bit24To20,
  input  wire            io_req_0_bits_vm,

  // req_1
  output wire            io_req_1_ready,
  input  wire            io_req_1_valid,
  input  wire            io_req_1_bits_store,
  input  wire [4:0]      io_req_1_bits_addr,
  input  wire [4:0]      io_req_1_bits_op,
  input  wire [31:0]     io_req_1_bits_pc,
  input  wire [2:0]      io_req_1_bits_elemWidth,
  input  wire [2:0]      io_req_1_bits_nfields,
  input  wire [4:0]      io_req_1_bits_bit24To20,
  input  wire            io_req_1_bits_vm,
  input  wire            io_req_1_bits_vstartCleared,

  // req_2
  output wire            io_req_2_ready,
  input  wire            io_req_2_valid,
  input  wire            io_req_2_bits_store,
  input  wire [4:0]      io_req_2_bits_addr,
  input  wire [4:0]      io_req_2_bits_op,
  input  wire [31:0]     io_req_2_bits_pc,
  input  wire [2:0]      io_req_2_bits_elemWidth,
  input  wire [2:0]      io_req_2_bits_nfields,
  input  wire [4:0]      io_req_2_bits_bit24To20,
  input  wire            io_req_2_bits_vm,
  input  wire            io_req_2_bits_vstartCleared,

  // req_3
  output wire            io_req_3_ready,
  input  wire            io_req_3_valid,
  input  wire            io_req_3_bits_store,
  input  wire [4:0]      io_req_3_bits_addr,
  input  wire [4:0]      io_req_3_bits_op,
  input  wire [31:0]     io_req_3_bits_pc,
  input  wire [2:0]      io_req_3_bits_elemWidth,
  input  wire [2:0]      io_req_3_bits_nfields,
  input  wire [4:0]      io_req_3_bits_bit24To20,
  input  wire            io_req_3_bits_vm,
  input  wire            io_req_3_bits_vstartCleared,

  // busPort
  input  wire [31:0]     io_busPort_addr_0,
  input  wire [31:0]     io_busPort_addr_1,
  input  wire [31:0]     io_busPort_addr_2,
  input  wire [31:0]     io_busPort_addr_3,
  input  wire [31:0]     io_busPort_data_0,
  input  wire [31:0]     io_busPort_data_1,
  input  wire [31:0]     io_busPort_data_2,
  input  wire [31:0]     io_busPort_data_3,
  input  wire [31:0]     io_busPort_flt_data_0,

  // rd
  output wire            io_rd_valid,
  output wire [4:0]      io_rd_bits_addr,
  output wire [31:0]     io_rd_bits_data,

  // rd_flt
  output wire            io_rd_flt_valid,
  output wire [4:0]      io_rd_flt_bits_addr,
  output wire [31:0]     io_rd_flt_bits_data,

  // tlul_a
  input  wire            io_tlul_a_ready,
  output wire            io_tlul_a_valid,
  output wire [2:0]      io_tlul_a_bits_opcode,
  output wire [3:0]      io_tlul_a_bits_size,
  output wire [5:0]      io_tlul_a_bits_source,
  output wire [31:0]     io_tlul_a_bits_address,
  output wire [15:0]     io_tlul_a_bits_mask,
  output wire [127:0]    io_tlul_a_bits_data,

  // tlul_d
  input  wire            io_tlul_d_valid,
  input  wire [5:0]      io_tlul_d_bits_source,
  input  wire [127:0]    io_tlul_d_bits_data,
  input  wire            io_tlul_d_bits_error,

  // rvv2lsu_0
  output wire            io_rvv2lsu_0_ready,
  input  wire            io_rvv2lsu_0_valid,
  input  wire            io_rvv2lsu_0_bits_idx_valid,
  input  wire [127:0]    io_rvv2lsu_0_bits_idx_bits_data,
  input  wire            io_rvv2lsu_0_bits_vregfile_valid,
  input  wire [127:0]    io_rvv2lsu_0_bits_vregfile_bits_data,
  input  wire            io_rvv2lsu_0_bits_mask_valid,
  input  wire [15:0]     io_rvv2lsu_0_bits_mask_bits,

  // lsu2rvv_0
  input  wire            io_lsu2rvv_0_ready,
  output wire            io_lsu2rvv_0_valid,
  output wire [4:0]      io_lsu2rvv_0_bits_addr,
  output wire [127:0]    io_lsu2rvv_0_bits_data,
  output wire            io_lsu2rvv_0_bits_last,
  output wire [4:0]      io_lsu2rvv_0_bits_ff_tail_index,

  // rvvState
  input  wire [7:0]      io_rvvState_bits_vl,
  input  wire [6:0]      io_rvvState_bits_vstart,
  input  wire [2:0]      io_rvvState_bits_sew,
  input  wire [2:0]      io_rvvState_bits_lmul,
  input  wire [2:0]      io_rvvState_bits_lmul_orig,

  // vme2lsu
  output wire            io_vme2lsu_ready,
  input  wire            io_vme2lsu_valid,
  input  wire [127:0]    io_vme2lsu_bits_data,

  // lsu2vme
  input  wire            io_lsu2vme_ready,
  output wire            io_lsu2vme_valid,
  output wire [127:0]    io_lsu2vme_bits_data,

  // flush
  output wire            io_flush_valid,
  output wire [31:0]     io_flush_pcNext,

  // flush
  input  wire            io_flush_ready,

  // fault
  output wire            io_fault_valid,
  output wire            io_fault_bits_write,
  output wire [31:0]     io_fault_bits_addr,
  output wire [31:0]     io_fault_bits_epc,
  output wire            io_fault_bits_vstart_valid,
  output wire [6:0]      io_fault_bits_vstart_bits,
  output wire            io_vlUpdate_valid,
  output wire [7:0]      io_vlUpdate_bits,
  output wire            io_ffLoadActive,
  output wire [2:0]      io_queueCapacity,
  output wire            io_active,
  output wire            io_storeComplete_valid,
  output wire [31:0]     io_storeComplete_bits,
  input  wire            io_pipelineFlush
);

  // ① 四路请求先按程序顺序预留容量。遇到空通道，后面的请求仍可前移。
  wire [2:0] space, used;
  reg flush_pending;
  wire [2:0] before1 = {2'b0, io_req_0_valid};
  wire [2:0] before2 = before1 + io_req_1_valid;
  wire [2:0] before3 = before2 + io_req_2_valid;
  assign io_req_0_ready = !flush_pending && space != 0;
  assign io_req_1_ready = !flush_pending && space > before1;
  assign io_req_2_ready = !flush_pending && space > before2;
  assign io_req_3_ready = !flush_pending && space > before3;
  assign io_queueCapacity = space;

  // EEW 有指令编码与内部编码两种形式，都归一成每个元素字节数的 log2。
  function [1:0] width_shift;
    input [2:0] encoding;
    begin
      case (encoding)
        1,5: width_shift = 1;
        2,6: width_shift = 2;
        default: width_shift = 0;
      endcase
    end
  endfunction

  // 对普通非索引访存，EMUL = LMUL × EEW / SEW。三位对数编码自然回绕。
  function [2:0] scale_group;
    input [2:0] group_size, eew, sew;
    begin
      case ({eew,sew})
        6'o02: scale_group = group_size - 2;
        6'o01, 6'o52: scale_group = group_size - 1;
        6'o50, 6'o61: scale_group = group_size + 1;
        6'o60: scale_group = group_size + 2;
        default: scale_group = group_size;
      endcase
    end
  endfunction

  wire [3:0] accepted, enqueue, is_ff;
  wire [170:0] operation [0:3];
  wire [4:0] opcode [0:3], detail [0:3];
  wire [2:0] fields [0:3], width [0:3];
  wire [6:0] first_element [0:3];
  wire [31:0] scalar_data [0:3], float_data [0:3], base [0:3], pc [0:3];
  wire [4:0] destination [0:3];
  wire [3:0] store, unmasked;

  // 发射口 0
  assign accepted[0] = io_req_0_ready && io_req_0_valid;
  assign opcode[0] = io_req_0_bits_op;
  assign detail[0] = io_req_0_bits_bit24To20;
  assign fields[0] = io_req_0_bits_nfields;
  assign width[0] = io_req_0_bits_elemWidth;
  assign pc[0] = io_req_0_bits_pc;
  assign destination[0] = io_req_0_bits_addr;
  assign store[0] = io_req_0_bits_store;
  assign unmasked[0] = io_req_0_bits_vm;
  assign base[0] = io_busPort_addr_0;
  assign scalar_data[0] = io_busPort_data_0;
  assign float_data[0] = io_busPort_flt_data_0;
  assign first_element[0] = io_rvvState_bits_vstart;

  // 发射口 1
  assign accepted[1] = io_req_1_ready && io_req_1_valid;
  assign opcode[1] = io_req_1_bits_op;
  assign detail[1] = io_req_1_bits_bit24To20;
  assign fields[1] = io_req_1_bits_nfields;
  assign width[1] = io_req_1_bits_elemWidth;
  assign pc[1] = io_req_1_bits_pc;
  assign destination[1] = io_req_1_bits_addr;
  assign store[1] = io_req_1_bits_store;
  assign unmasked[1] = io_req_1_bits_vm;
  assign base[1] = io_busPort_addr_1;
  assign scalar_data[1] = io_busPort_data_1;
  assign float_data[1] = 0;
  assign first_element[1] = io_req_1_bits_vstartCleared ? 0 : io_rvvState_bits_vstart;

  // 发射口 2
  assign accepted[2] = io_req_2_ready && io_req_2_valid;
  assign opcode[2] = io_req_2_bits_op;
  assign detail[2] = io_req_2_bits_bit24To20;
  assign fields[2] = io_req_2_bits_nfields;
  assign width[2] = io_req_2_bits_elemWidth;
  assign pc[2] = io_req_2_bits_pc;
  assign destination[2] = io_req_2_bits_addr;
  assign store[2] = io_req_2_bits_store;
  assign unmasked[2] = io_req_2_bits_vm;
  assign base[2] = io_busPort_addr_2;
  assign scalar_data[2] = io_busPort_data_2;
  assign float_data[2] = 0;
  assign first_element[2] = io_req_2_bits_vstartCleared ? 0 : io_rvvState_bits_vstart;

  // 发射口 3
  assign accepted[3] = io_req_3_ready && io_req_3_valid;
  assign opcode[3] = io_req_3_bits_op;
  assign detail[3] = io_req_3_bits_bit24To20;
  assign fields[3] = io_req_3_bits_nfields;
  assign width[3] = io_req_3_bits_elemWidth;
  assign pc[3] = io_req_3_bits_pc;
  assign destination[3] = io_req_3_bits_addr;
  assign store[3] = io_req_3_bits_store;
  assign unmasked[3] = io_req_3_bits_vm;
  assign base[3] = io_busPort_addr_3;
  assign scalar_data[3] = io_busPort_data_3;
  assign float_data[3] = 0;
  assign first_element[3] = io_req_3_bits_vstartCleared ? 0 : io_rvvState_bits_vstart;

  // ② 一条指令变成一份 171 位微操作。索引访存的数据宽度由 SEW 决定。
  wire [7:0] vl = io_rvvState_bits_vl;
  wire [2:0] sew = io_rvvState_bits_sew;
  wire [2:0] lmul = io_rvvState_bits_lmul;
  wire [2:0] original_lmul = io_rvvState_bits_lmul_orig;
  wire [4:0] mask_bytes = vl[7:3] + (|vl[2:0]);
  wire [7:0] tile_length = vl < 16 ? vl : 16;
  genvar lane;
  generate
    for (lane=0; lane<4; lane=lane+1) begin : decode
      wire [4:0] op = opcode[lane];
      wire [2:0] nf = fields[lane];
      wire [6:0] start = first_element[lane];
      wire tile = op == 22 || op == 23;
      wire vector_op = op >= 14 && op <= 23;
      wire unit_stride = op == 14 || op == 18;
      wire strided = op == 15 || op == 19;
      wire indexed = op == 16 || op == 17 || op == 20 || op == 21;
      wire mask_op = unit_stride && detail[lane] == 11;
      wire whole = unit_stride && detail[lane] == 8;
      wire special = mask_op || whole || tile;
      wire vector_store = store[lane] && !tile;
      wire [7:0] scalar_bytes = op == 0 || op == 3 || op == 5 ? 1 :
                                 op == 1 || op == 4 || op == 6 || op == 13 ? 2 : 4;
      wire [31:0] data = op == 12 || op == 13 ? float_data[lane] : scalar_data[lane];
      wire [2:0] tile_eew = nf == 2 ? 6 : nf == 1 ? 5 : 0;
      wire [2:0] eew = tile ? tile_eew : width[lane];
      wire [1:0] shift = width_shift(width[lane]);
      wire [1:0] tile_shift = width_shift(tile_eew);
      wire [1:0] data_shift = indexed ? width_shift(sew) : tile ? tile_shift : shift;
      wire [2:0] whole_group = nf == 7 ? 3 : nf == 3 ? 2 : nf == 1 ? 1 : 0;
      wire [7:0] whole_bytes = nf == 0 || whole_group != 0 ? 8'd16 << whole_group : 0;
      wire [2:0] special_group = mask_op ? 0 : whole ? whole_group : {1'b0,tile_shift};
      wire [2:0] emul = special ? special_group :
                        unit_stride || strided ? scale_group(lmul,eew,sew) : lmul;
      wire [2:0] original = special ? special_group :
                            unit_stride || strided ? scale_group(original_lmul,eew,sew) : original_lmul;
      wire [7:0] length = mask_op ? {3'b0,mask_bytes} : whole ? whole_bytes >> shift :
                          tile ? tile_length : vl;
      wire [3:0] raw_count = {1'b0,nf} + 1'b1;
      wire [3:0] count = special ? 1 : raw_count;
      wire [5:0] bytes_per_segment = {2'b0,count} << data_shift;
      wire strict = strided && detail[lane] != 0 && scalar_data[lane] == 0;
      assign is_ff[lane] = op == 14 && detail[lane] == 16;

      // [begin_cell,end_cell) 为有效字节，limit 之外不占用寄存器组。
      wire [7:0] allocation = {4'b0,count} << (4 + (emul[2] ? 0 : emul[1:0]));
      wire [2:0] index_shift = lmul + 3'd4;
      wire [7:0] indexed_bytes = {4'b0,raw_count} << index_shift;
      wire [7:0] vec_begin = mask_op || whole ? {1'b0,start} << shift :
                             tile ? {1'b0,start} << tile_shift : (start * raw_count) << shift;
      wire [7:0] vec_end = mask_op ? {3'b0,mask_bytes} : whole ? whole_bytes :
                           tile ? tile_length << tile_shift : (vl * raw_count) << shift;
      wire [7:0] begin_cell = vector_op && !indexed && !vector_store ? vec_begin : 0;
      wire [7:0] limit = indexed ? indexed_bytes : vector_op ? allocation : scalar_bytes;
      wire [7:0] end_cell = vector_op && !indexed && !vector_store ? vec_end : limit;
      wire skip_tile = tile && {1'b0,start} >= length;
      assign enqueue[lane] = accepted[lane] && op != 11 && !skip_tile;
      assign operation[lane] = {
        store[lane], destination[lane], op, pc[lane], base[lane], data,
        eew, sew, emul, original, special ? 3'b0 : nf, strict, length, start,
        vector_op && !unmasked[lane] && !tile, is_ff[lane],
        begin_cell, end_cell, limit, strided || indexed, bytes_per_segment
      };
    end
  endgenerate

  // ③ 对齐器将有效通道挤到低位，保留原顺序。队列最多四入一出。
  wire [3:0] packed_valid;
  wire [170:0] aligned [0:3];
  Aligner_171_4 alignedOps_aligner (
    .in_0_valid                           (enqueue[0]),
    .in_0_bits                            (operation[0]),
    .out_0_valid                          (packed_valid[0]),
    .out_0_bits                           (aligned[0]),
    .in_1_valid                           (enqueue[1]),
    .in_1_bits                            (operation[1]),
    .out_1_valid                          (packed_valid[1]),
    .out_1_bits                           (aligned[1]),
    .in_2_valid                           (enqueue[2]),
    .in_2_bits                            (operation[2]),
    .out_2_valid                          (packed_valid[2]),
    .out_2_bits                           (aligned[2]),
    .in_3_valid                           (enqueue[3]),
    .in_3_bits                            (operation[3]),
    .out_3_valid                          (packed_valid[3]),
    .out_3_bits                           (aligned[3])
  );

  wire [2:0] pushes = packed_valid[0] + packed_valid[1] + packed_valid[2] + packed_valid[3];
  wire slot_ready, slot_active, slot_fault, slot_ff, vl_change;
  wire [7:0] new_vl;
  reg faulted, flushing;
  wire blocked = faulted || flushing || io_pipelineFlush;
  assign io_fault_valid = slot_fault && !blocked;
  wire clear_queue = io_pipelineFlush || io_fault_valid;
  wire dispatch = used != 0 && !blocked && !clear_queue;
  wire pop = dispatch && slot_ready;
  wire           head_store;
  wire [4:0]     head_rd;
  wire [4:0]     head_op;
  wire [31:0]    head_pc;
  wire [31:0]    head_addr;
  wire [31:0]    head_data;
  wire [2:0]     head_elemWidth;
  wire [2:0]     head_sew;
  wire [2:0]     head_emul_data;
  wire [2:0]     head_emul_data_orig;
  wire [2:0]     head_nfields;
  wire           head_strict;
  wire [7:0]     head_vl;
  wire [6:0]     head_vstart;
  wire           head_masked;
  wire           head_faultOnlyFirst;
  wire [7:0]     head_startCell;
  wire [7:0]     head_endCell;
  wire [7:0]     head_unreachableCell;
  wire           head_initAsConstStride;
  wire [5:0]     head_bytesPerSegment;
  CircularBufferMulti_1 rs (
    .clock                                (clock),
    .reset                                (reset),
    .io_enqValid                          (pushes),
    .io_nSpace                            (space),
    .io_nEnqueued                         (used),
    .io_deqReady                          ({2'b0,pop}),
    .io_flush                             (clear_queue),
    .io_enqData_0_store                   (aligned[0][170:170]),
    .io_dataOut_0_store                   (head_store),
    .io_enqData_0_rd                      (aligned[0][169:165]),
    .io_dataOut_0_rd                      (head_rd),
    .io_enqData_0_op                      (aligned[0][164:160]),
    .io_dataOut_0_op                      (head_op),
    .io_enqData_0_pc                      (aligned[0][159:128]),
    .io_dataOut_0_pc                      (head_pc),
    .io_enqData_0_addr                    (aligned[0][127:96]),
    .io_dataOut_0_addr                    (head_addr),
    .io_enqData_0_data                    (aligned[0][95:64]),
    .io_dataOut_0_data                    (head_data),
    .io_enqData_0_elemWidth               (aligned[0][63:61]),
    .io_dataOut_0_elemWidth               (head_elemWidth),
    .io_enqData_0_sew                     (aligned[0][60:58]),
    .io_dataOut_0_sew                     (head_sew),
    .io_enqData_0_emul_data               (aligned[0][57:55]),
    .io_dataOut_0_emul_data               (head_emul_data),
    .io_enqData_0_emul_data_orig          (aligned[0][54:52]),
    .io_dataOut_0_emul_data_orig          (head_emul_data_orig),
    .io_enqData_0_nfields                 (aligned[0][51:49]),
    .io_dataOut_0_nfields                 (head_nfields),
    .io_enqData_0_strict                  (aligned[0][48:48]),
    .io_dataOut_0_strict                  (head_strict),
    .io_enqData_0_vl                      (aligned[0][47:40]),
    .io_dataOut_0_vl                      (head_vl),
    .io_enqData_0_vstart                  (aligned[0][39:33]),
    .io_dataOut_0_vstart                  (head_vstart),
    .io_enqData_0_masked                  (aligned[0][32:32]),
    .io_dataOut_0_masked                  (head_masked),
    .io_enqData_0_faultOnlyFirst          (aligned[0][31:31]),
    .io_dataOut_0_faultOnlyFirst          (head_faultOnlyFirst),
    .io_enqData_0_startCell               (aligned[0][30:23]),
    .io_dataOut_0_startCell               (head_startCell),
    .io_enqData_0_endCell                 (aligned[0][22:15]),
    .io_dataOut_0_endCell                 (head_endCell),
    .io_enqData_0_unreachableCell         (aligned[0][14:7]),
    .io_dataOut_0_unreachableCell         (head_unreachableCell),
    .io_enqData_0_initAsConstStride       (aligned[0][6:6]),
    .io_dataOut_0_initAsConstStride       (head_initAsConstStride),
    .io_enqData_0_bytesPerSegment         (aligned[0][5:0]),
    .io_dataOut_0_bytesPerSegment         (head_bytesPerSegment),
    .io_enqData_1_store                   (aligned[1][170:170]),
    .io_enqData_1_rd                      (aligned[1][169:165]),
    .io_enqData_1_op                      (aligned[1][164:160]),
    .io_enqData_1_pc                      (aligned[1][159:128]),
    .io_enqData_1_addr                    (aligned[1][127:96]),
    .io_enqData_1_data                    (aligned[1][95:64]),
    .io_enqData_1_elemWidth               (aligned[1][63:61]),
    .io_enqData_1_sew                     (aligned[1][60:58]),
    .io_enqData_1_emul_data               (aligned[1][57:55]),
    .io_enqData_1_emul_data_orig          (aligned[1][54:52]),
    .io_enqData_1_nfields                 (aligned[1][51:49]),
    .io_enqData_1_strict                  (aligned[1][48:48]),
    .io_enqData_1_vl                      (aligned[1][47:40]),
    .io_enqData_1_vstart                  (aligned[1][39:33]),
    .io_enqData_1_masked                  (aligned[1][32:32]),
    .io_enqData_1_faultOnlyFirst          (aligned[1][31:31]),
    .io_enqData_1_startCell               (aligned[1][30:23]),
    .io_enqData_1_endCell                 (aligned[1][22:15]),
    .io_enqData_1_unreachableCell         (aligned[1][14:7]),
    .io_enqData_1_initAsConstStride       (aligned[1][6:6]),
    .io_enqData_1_bytesPerSegment         (aligned[1][5:0]),
    .io_enqData_2_store                   (aligned[2][170:170]),
    .io_enqData_2_rd                      (aligned[2][169:165]),
    .io_enqData_2_op                      (aligned[2][164:160]),
    .io_enqData_2_pc                      (aligned[2][159:128]),
    .io_enqData_2_addr                    (aligned[2][127:96]),
    .io_enqData_2_data                    (aligned[2][95:64]),
    .io_enqData_2_elemWidth               (aligned[2][63:61]),
    .io_enqData_2_sew                     (aligned[2][60:58]),
    .io_enqData_2_emul_data               (aligned[2][57:55]),
    .io_enqData_2_emul_data_orig          (aligned[2][54:52]),
    .io_enqData_2_nfields                 (aligned[2][51:49]),
    .io_enqData_2_strict                  (aligned[2][48:48]),
    .io_enqData_2_vl                      (aligned[2][47:40]),
    .io_enqData_2_vstart                  (aligned[2][39:33]),
    .io_enqData_2_masked                  (aligned[2][32:32]),
    .io_enqData_2_faultOnlyFirst          (aligned[2][31:31]),
    .io_enqData_2_startCell               (aligned[2][30:23]),
    .io_enqData_2_endCell                 (aligned[2][22:15]),
    .io_enqData_2_unreachableCell         (aligned[2][14:7]),
    .io_enqData_2_initAsConstStride       (aligned[2][6:6]),
    .io_enqData_2_bytesPerSegment         (aligned[2][5:0]),
    .io_enqData_3_store                   (aligned[3][170:170]),
    .io_enqData_3_rd                      (aligned[3][169:165]),
    .io_enqData_3_op                      (aligned[3][164:160]),
    .io_enqData_3_pc                      (aligned[3][159:128]),
    .io_enqData_3_addr                    (aligned[3][127:96]),
    .io_enqData_3_data                    (aligned[3][95:64]),
    .io_enqData_3_elemWidth               (aligned[3][63:61]),
    .io_enqData_3_sew                     (aligned[3][60:58]),
    .io_enqData_3_emul_data               (aligned[3][57:55]),
    .io_enqData_3_emul_data_orig          (aligned[3][54:52]),
    .io_enqData_3_nfields                 (aligned[3][51:49]),
    .io_enqData_3_strict                  (aligned[3][48:48]),
    .io_enqData_3_vl                      (aligned[3][47:40]),
    .io_enqData_3_vstart                  (aligned[3][39:33]),
    .io_enqData_3_masked                  (aligned[3][32:32]),
    .io_enqData_3_faultOnlyFirst          (aligned[3][31:31]),
    .io_enqData_3_startCell               (aligned[3][30:23]),
    .io_enqData_3_endCell                 (aligned[3][22:15]),
    .io_enqData_3_unreachableCell         (aligned[3][14:7]),
    .io_enqData_3_initAsConstStride       (aligned[3][6:6]),
    .io_enqData_3_bytesPerSegment         (aligned[3][5:0])
  );

  // ④ 仅报告第一次异常。流水线冲刷后仍须等待在途槽排空才允许重启。
  wire drained = !slot_active && (flushing || io_pipelineFlush);
  always @(posedge clock or posedge reset) begin
    if (reset) faulted <= 0;
    else faulted <= !drained && (faulted || io_fault_valid);
  end

  always @(posedge clock or posedge reset) begin
    if (reset) flushing <= 0;
    else flushing <= !drained && (flushing || io_pipelineFlush);
  end


  // 第 0 路的刷新命令单独保存，阻止后续请求越过刷新边界。
  wire fence = accepted[0] && opcode[0] == 11;
  wire drop_fence = clear_queue || (flush_pending && io_flush_ready);
  reg [31:0] resume_pc;
  assign io_flush_valid = flush_pending;
  assign io_flush_pcNext = resume_pc;
  always @(posedge clock or posedge reset) begin
    if (reset) flush_pending <= 0;
    else flush_pending <= !drop_fence && (fence || flush_pending);
  end

  always @(posedge clock or posedge reset) begin
    if (reset) resume_pc <= 0;
    else if (drop_fence || fence) resume_pc <= drop_fence ? 0 : pc[0] + 4;
  end


  // ⑤ 首错加载从入队到 VL 写回之间一直可见，VL 更新延迟一拍送往向量核。
  wire [3:0] new_ff = enqueue & is_ff;
  wire [2:0] added = new_ff[0] + new_ff[1] + new_ff[2] + new_ff[3];
  wire removed = pop && head_faultOnlyFirst;
  reg [2:0] ff_count;
  reg vl_pending;
  reg [7:0] vl_q;
  wire capture = vl_change && !blocked;
  always @(posedge clock or posedge reset) begin
    if (reset) ff_count <= 0;
    else ff_count <= clear_queue ? 3'd0 : ff_count + added - removed;
  end

  always @(posedge clock or posedge reset) begin
    if (reset) vl_pending <= 0;
    else vl_pending <= capture;
  end

  always @(posedge clock) begin
    if (capture) vl_q <= new_vl;
  end


  assign io_vlUpdate_valid = vl_pending && !flushing && !io_pipelineFlush;
  assign io_vlUpdate_bits = vl_q;
  assign io_ffLoadActive = ff_count != 0 || slot_ff || vl_pending;
  assign io_active = used != 0 || slot_active || flush_pending || faulted || flushing;

  // ⑥ 执行槽返回字节数，TL-UL 需要其二进制对数。source 低三位带回事务号。
  wire [2:0] txid;
  wire [27:0] row;
  wire [3:0] offset;
  wire [4:0] bytes;
  wire write_request;
  assign io_tlul_a_bits_opcode = write_request ? 1 : 4;
  assign io_tlul_a_bits_source = {3'b0, txid};
  assign io_tlul_a_bits_address = {row, offset};
  assign io_tlul_a_bits_size = bytes[0] ? 0 : bytes[1] ? 1 : bytes[2] ? 2 :
                               bytes[3] ? 3 : bytes[4] ? 4 : 5;
  LsuSuperSlot slot (
    .clock                                (clock),
    .reset                                (reset),
    .io_uop_ready                         (slot_ready),
    .io_uop_valid                         (dispatch),
    .io_uop_bits_store                    (head_store),
    .io_uop_bits_rd                       (head_rd),
    .io_uop_bits_op                       (head_op),
    .io_uop_bits_pc                       (head_pc),
    .io_uop_bits_addr                     (head_addr),
    .io_uop_bits_data                     (head_data),
    .io_uop_bits_elemWidth                (head_elemWidth),
    .io_uop_bits_sew                      (head_sew),
    .io_uop_bits_emul_data                (head_emul_data),
    .io_uop_bits_emul_data_orig           (head_emul_data_orig),
    .io_uop_bits_nfields                  (head_nfields),
    .io_uop_bits_strict                   (head_strict),
    .io_uop_bits_masked                   (head_masked),
    .io_uop_bits_faultOnlyFirst           (head_faultOnlyFirst),
    .io_uop_bits_startCell                (head_startCell),
    .io_uop_bits_endCell                  (head_endCell),
    .io_uop_bits_unreachableCell          (head_unreachableCell),
    .io_uop_bits_initAsConstStride        (head_initAsConstStride),
    .io_uop_bits_bytesPerSegment          (head_bytesPerSegment),
    .io_vectorData_ready                  (io_rvv2lsu_0_ready),
    .io_vectorData_valid                  (io_rvv2lsu_0_valid),
    .io_vectorData_bits_idx_valid         (io_rvv2lsu_0_bits_idx_valid),
    .io_vectorData_bits_idx_bits_data     (io_rvv2lsu_0_bits_idx_bits_data),
    .io_vectorData_bits_vregfile_valid    (io_rvv2lsu_0_bits_vregfile_valid),
    .io_vectorData_bits_vregfile_bits_data (io_rvv2lsu_0_bits_vregfile_bits_data),
    .io_vectorData_bits_mask_valid        (io_rvv2lsu_0_bits_mask_valid),
    .io_vectorData_bits_mask_bits         (io_rvv2lsu_0_bits_mask_bits),
    .io_busReq_ready                      (io_tlul_a_ready),
    .io_busReq_valid                      (io_tlul_a_valid),
    .io_busReq_bits_txid                  (txid),
    .io_busReq_bits_req_rowAddr           (row),
    .io_busReq_bits_req_offset            (offset),
    .io_busReq_bits_req_size              (bytes),
    .io_busReq_bits_req_write             (write_request),
    .io_busReq_bits_req_wdata             (io_tlul_a_bits_data),
    .io_busReq_bits_req_wmask             (io_tlul_a_bits_mask),
    .io_busResp_valid                     (io_tlul_d_valid & ~(io_tlul_d_bits_source[3])),
    .io_busResp_bits_txid                 (io_tlul_d_bits_source[2:0]),
    .io_busResp_bits_rdata                (io_tlul_d_bits_data),
    .io_busResp_bits_fault                (io_tlul_d_bits_error),
    .io_intWriteback_valid                (io_rd_valid),
    .io_intWriteback_bits_addr            (io_rd_bits_addr),
    .io_intWriteback_bits_data            (io_rd_bits_data),
    .io_floatWriteback_valid              (io_rd_flt_valid),
    .io_floatWriteback_bits_addr          (io_rd_flt_bits_addr),
    .io_floatWriteback_bits_data          (io_rd_flt_bits_data),
    .io_vectorWriteback_ready             (io_lsu2rvv_0_ready),
    .io_vectorWriteback_valid             (io_lsu2rvv_0_valid),
    .io_vectorWriteback_bits_addr         (io_lsu2rvv_0_bits_addr),
    .io_vectorWriteback_bits_data         (io_lsu2rvv_0_bits_data),
    .io_vectorWriteback_bits_last         (io_lsu2rvv_0_bits_last),
    .io_vectorWriteback_bits_ff_tail_index (io_lsu2rvv_0_bits_ff_tail_index),
    .io_vmeData_ready                     (io_vme2lsu_ready),
    .io_vmeData_valid                     (io_vme2lsu_valid),
    .io_vmeData_bits_data                 (io_vme2lsu_bits_data),
    .io_vmeWriteback_ready                (io_lsu2vme_ready),
    .io_vmeWriteback_valid                (io_lsu2vme_valid),
    .io_vmeWriteback_bits_data            (io_lsu2vme_bits_data),
    .io_pc                                (io_storeComplete_bits),
    .io_active                            (slot_active),
    .io_storeComplete                     (io_storeComplete_valid),
    .io_fault_valid                       (slot_fault),
    .io_fault_bits_write                  (io_fault_bits_write),
    .io_fault_bits_addr                   (io_fault_bits_addr),
    .io_fault_bits_epc                    (io_fault_bits_epc),
    .io_fault_bits_vstart_valid           (io_fault_bits_vstart_valid),
    .io_fault_bits_vstart_bits            (io_fault_bits_vstart_bits),
    .io_vlUpdate_valid                    (vl_change),
    .io_vlUpdate_bits                     (new_vl),
    .io_ffActive                          (slot_ff)
  );
endmodule
