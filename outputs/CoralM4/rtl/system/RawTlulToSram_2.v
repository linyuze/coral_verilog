// 原始实现  hdl/chisel/src/bus/RawTlulToSram.scala
// 直接子实例  Queue1_TileLink_D_ChannelBase_2 ×1
// CoralNPU M4 | RawTlulToSram_2 | Chisel
module RawTlulToSram_2(
  input          clock,
                 reset,
  output         io_tl_a_ready,
  input          io_tl_a_valid,
  input  [2:0]   io_tl_a_bits_opcode,
  input  [3:0]   io_tl_a_bits_size,
  input  [8:0]   io_tl_a_bits_source,
  input  [31:0]  io_tl_a_bits_address,
  input  [15:0]  io_tl_a_bits_mask,
  input  [127:0] io_tl_a_bits_data,
  input          io_tl_d_ready,
  output         io_tl_d_valid,
  output [2:0]   io_tl_d_bits_opcode,
                 io_tl_d_bits_param,
  output [3:0]   io_tl_d_bits_size,
  output [8:0]   io_tl_d_bits_source,
  output         io_tl_d_bits_sink,
  output [127:0] io_tl_d_bits_data,
  output         io_tl_d_bits_error,
                 io_sram_enable,
                 io_sram_write,
  output [8:0]   io_sram_addr,
  output [127:0] io_sram_wdata,
  output [15:0]  io_sram_wmask,
  input  [127:0] io_sram_rdata,
  input          io_sram_rvalid
);

  wire       a_ready;
  wire       _d_q_io_enq_ready;
  wire       _d_q_io_deq_valid;
  wire       _d_q_io_count;
  wire       _metadata_pipe_T = a_ready & io_tl_a_valid;
  reg        metadata_pipe_pipe_v;
  reg  [8:0] metadata_pipe_pipe_b_source;
  reg  [3:0] metadata_pipe_pipe_b_size;
  reg  [2:0] metadata_pipe_pipe_b_opcode;
  assign a_ready =
    io_tl_d_ready & _d_q_io_deq_valid | ~metadata_pipe_pipe_v & ~_d_q_io_count;
  always @(posedge clock or posedge reset) begin
    if (reset)
      metadata_pipe_pipe_v <= 1'h0;
    else
      metadata_pipe_pipe_v <= _metadata_pipe_T;
  end // always @(posedge, posedge)
  always @(posedge clock) begin
    if (_metadata_pipe_T) begin
      metadata_pipe_pipe_b_source <= io_tl_a_bits_source;
      metadata_pipe_pipe_b_size <= io_tl_a_bits_size;
      metadata_pipe_pipe_b_opcode <= io_tl_a_bits_opcode;
    end
  end // always @(posedge)

 // ENABLE_INITIAL_REG_
  Queue1_TileLink_D_ChannelBase_2 d_q (
    .clock              (clock),
    .reset              (reset),
    .io_enq_ready       (_d_q_io_enq_ready),
    .io_enq_valid       (metadata_pipe_pipe_v & io_sram_rvalid),
    .io_enq_bits_opcode ({2'h0, metadata_pipe_pipe_b_opcode == 3'h4}),
    .io_enq_bits_size   (metadata_pipe_pipe_b_size),
    .io_enq_bits_source (metadata_pipe_pipe_b_source),
    .io_enq_bits_data   (io_sram_rdata),
    .io_deq_ready       (io_tl_d_ready),
    .io_deq_valid       (_d_q_io_deq_valid),
    .io_deq_bits_opcode (io_tl_d_bits_opcode),
    .io_deq_bits_param  (io_tl_d_bits_param),
    .io_deq_bits_size   (io_tl_d_bits_size),
    .io_deq_bits_source (io_tl_d_bits_source),
    .io_deq_bits_sink   (io_tl_d_bits_sink),
    .io_deq_bits_data   (io_tl_d_bits_data),
    .io_deq_bits_error  (io_tl_d_bits_error),
    .io_count           (_d_q_io_count)
  );
  assign io_tl_a_ready = a_ready;
  assign io_tl_d_valid = _d_q_io_deq_valid;
  assign io_sram_enable = io_tl_a_valid & a_ready;
  assign io_sram_write = io_tl_a_bits_opcode == 3'h0 | io_tl_a_bits_opcode == 3'h1;
  assign io_sram_addr = io_tl_a_bits_address[12:4];
  assign io_sram_wdata = io_tl_a_bits_data;
  assign io_sram_wmask = io_tl_a_bits_mask;
endmodule
