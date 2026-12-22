// 在可门控内核域和持续运行总线域之间跟踪未完成请求。停钟时要保留未消费的返回数据。
// 原始实现  hdl/chisel/src/coralnpu/CoreDomainTlulBridge.scala
// 直接子实例  Queue2_TileLink_D_Channel ×1
// CoralNPU M4 | CoreDomainTlulBridge_1 | Chisel
module CoreDomainTlulBridge_1(
  input          clock,
                 reset,
  output         io_tl_h_a_ready,
  input          io_tl_h_a_valid,
  input  [2:0]   io_tl_h_a_bits_opcode,
  input  [3:0]   io_tl_h_a_bits_size,
  input  [5:0]   io_tl_h_a_bits_source,
  input  [31:0]  io_tl_h_a_bits_address,
  input  [15:0]  io_tl_h_a_bits_mask,
  input  [127:0] io_tl_h_a_bits_data,
  output         io_tl_h_d_valid,
  output [5:0]   io_tl_h_d_bits_source,
  output [127:0] io_tl_h_d_bits_data,
  output         io_tl_h_d_bits_error,
  input          io_tl_d_a_ready,
  output         io_tl_d_a_valid,
  output [2:0]   io_tl_d_a_bits_opcode,
  output [3:0]   io_tl_d_a_bits_size,
  output [5:0]   io_tl_d_a_bits_source,
  output [31:0]  io_tl_d_a_bits_address,
  output [15:0]  io_tl_d_a_bits_mask,
  output [127:0] io_tl_d_a_bits_data,
  output         io_tl_d_d_ready,
  input          io_tl_d_d_valid,
  input  [2:0]   io_tl_d_d_bits_opcode,
                 io_tl_d_d_bits_param,
  input  [3:0]   io_tl_d_d_bits_size,
  input  [5:0]   io_tl_d_d_bits_source,
  input          io_tl_d_d_bits_sink,
  input  [127:0] io_tl_d_d_bits_data,
  input          io_tl_d_d_bits_error,
                 io_coreClkEn,
                 io_coreReset
);

  wire       _d_q_io_enq_ready;
  wire       _d_q_io_deq_valid;
  reg  [3:0] outstanding;
  reg  [3:0] orphaned;
  wire       canIssueA = io_coreClkEn & ~io_coreReset & orphaned == 4'h0;
  wire       io_tl_d_a_valid_0 = io_tl_h_a_valid & canIssueA;
  wire       dropResp = io_coreReset | (|orphaned);
  wire       io_tl_d_d_ready_0 = dropResp | _d_q_io_enq_ready;
  wire       canDeliverD = io_coreClkEn & ~io_coreReset;
  wire       aFire = io_tl_d_a_ready & io_tl_d_a_valid_0;
  wire       dFire = io_tl_d_d_ready_0 & io_tl_d_d_valid;
  wire       _outstandingNext_T_1 = aFire & ~dFire;
  wire [3:0] _outstandingNext_T_2 = outstanding + 4'h1;
  wire       _outstandingNext_T_5 = ~aFire & dFire;
  wire [3:0] _outstandingNext_T_6 = outstanding - 4'h1;
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      outstanding <= 4'h0;
      orphaned <= 4'h0;
    end
    else begin
      if (_outstandingNext_T_1)
        outstanding <= _outstandingNext_T_2;
      else if (_outstandingNext_T_5)
        outstanding <= _outstandingNext_T_6;
      if (io_coreReset)
        orphaned <=
          _outstandingNext_T_1
            ? _outstandingNext_T_2
            : _outstandingNext_T_5 ? _outstandingNext_T_6 : outstanding;
      else if (dFire & (|orphaned))
        orphaned <= orphaned - 4'h1;
    end
  end // always @(posedge, posedge)

 // ENABLE_INITIAL_REG_
  Queue2_TileLink_D_Channel d_q (
    .clock              (clock),
    .reset              (reset),
    .io_enq_ready       (_d_q_io_enq_ready),
    .io_enq_valid       (io_tl_d_d_valid & ~dropResp),
    .io_enq_bits_opcode (io_tl_d_d_bits_opcode),
    .io_enq_bits_param  (io_tl_d_d_bits_param),
    .io_enq_bits_size   (io_tl_d_d_bits_size),
    .io_enq_bits_source (io_tl_d_d_bits_source),
    .io_enq_bits_sink   (io_tl_d_d_bits_sink),
    .io_enq_bits_data   (io_tl_d_d_bits_data),
    .io_enq_bits_error  (io_tl_d_d_bits_error),
    .io_deq_ready       (canDeliverD),
    .io_deq_valid       (_d_q_io_deq_valid),
    .io_deq_bits_source (io_tl_h_d_bits_source),
    .io_deq_bits_data   (io_tl_h_d_bits_data),
    .io_deq_bits_error  (io_tl_h_d_bits_error),
    .io_flush           (io_coreReset)
  );
  assign io_tl_h_a_ready = io_tl_d_a_ready & canIssueA;
  assign io_tl_h_d_valid = _d_q_io_deq_valid & canDeliverD;
  assign io_tl_d_a_valid = io_tl_d_a_valid_0;
  assign io_tl_d_a_bits_opcode = io_tl_h_a_bits_opcode;
  assign io_tl_d_a_bits_size = io_tl_h_a_bits_size;
  assign io_tl_d_a_bits_source = io_tl_h_a_bits_source;
  assign io_tl_d_a_bits_address = io_tl_h_a_bits_address;
  assign io_tl_d_a_bits_mask = io_tl_h_a_bits_mask;
  assign io_tl_d_a_bits_data = io_tl_h_a_bits_data;
  assign io_tl_d_d_ready = io_tl_d_d_ready_0;
endmodule
