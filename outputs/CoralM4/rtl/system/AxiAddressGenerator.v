// 原始实现  hdl/chisel/src/bus/AxiAddressGenerator.scala
// 直接子实例  Queue1_AxiAddressGeneratorBeat ×1   Arbiter2_AxiAddressGeneratorBeat ×1
// CoralNPU M4 | AxiAddressGenerator | Chisel
module AxiAddressGenerator(
  input         clock,
                reset,
  output        io_in_ready,
  input         io_in_valid,
  input  [31:0] io_in_bits_addr,
  input  [2:0]  io_in_bits_prot,
  input  [5:0]  io_in_bits_id,
  input  [7:0]  io_in_bits_len,
  input  [2:0]  io_in_bits_size,
  input  [1:0]  io_in_bits_burst,
  input         io_in_bits_lock,
  input  [3:0]  io_in_bits_cache,
                io_in_bits_qos,
                io_in_bits_region,
  input         io_out_ready,
  output        io_out_valid,
  output [31:0] io_out_bits_addr,
  output [5:0]  io_out_bits_id,
  output [2:0]  io_out_bits_size
);

  wire        _arb_io_in_0_ready;
  wire        _arb_io_out_valid;
  wire [31:0] _arb_io_out_bits_addr_addr;
  wire [2:0]  _arb_io_out_bits_addr_prot;
  wire [5:0]  _arb_io_out_bits_addr_id;
  wire [7:0]  _arb_io_out_bits_addr_len;
  wire [2:0]  _arb_io_out_bits_addr_size;
  wire [1:0]  _arb_io_out_bits_addr_burst;
  wire        _arb_io_out_bits_addr_lock;
  wire [3:0]  _arb_io_out_bits_addr_cache;
  wire [3:0]  _arb_io_out_bits_addr_qos;
  wire [3:0]  _arb_io_out_bits_addr_region;
  wire [31:0] _arb_io_out_bits_wrapMask;
  wire        _queue_io_deq_valid;
  wire [31:0] _queue_io_deq_bits_addr_addr;
  wire [2:0]  _queue_io_deq_bits_addr_prot;
  wire [5:0]  _queue_io_deq_bits_addr_id;
  wire [7:0]  _queue_io_deq_bits_addr_len;
  wire [2:0]  _queue_io_deq_bits_addr_size;
  wire [1:0]  _queue_io_deq_bits_addr_burst;
  wire        _queue_io_deq_bits_addr_lock;
  wire [3:0]  _queue_io_deq_bits_addr_cache;
  wire [3:0]  _queue_io_deq_bits_addr_qos;
  wire [3:0]  _queue_io_deq_bits_addr_region;
  wire [31:0] _queue_io_deq_bits_wrapMask;
  wire [14:0] _inBeat_wrapMask_T_1 = {7'h0, io_in_bits_len} << io_in_bits_size;
  wire [31:0] _queue_io_enq_bits_addr_incrAddr_T =
    _arb_io_out_bits_addr_addr + {24'h0, 8'h1 << _arb_io_out_bits_addr_size};
  Queue1_AxiAddressGeneratorBeat queue (
    .clock                   (clock),
    .reset                   (reset),
    .io_enq_valid
      (io_out_ready & _arb_io_out_valid & (|_arb_io_out_bits_addr_len)),
    .io_enq_bits_addr_addr
      (_arb_io_out_bits_addr_burst == (2'h2)
         ? _arb_io_out_bits_addr_addr & ~_arb_io_out_bits_wrapMask
           | _queue_io_enq_bits_addr_incrAddr_T & _arb_io_out_bits_wrapMask
         : _arb_io_out_bits_addr_burst == (2'h1)
             ? _queue_io_enq_bits_addr_incrAddr_T
             : _arb_io_out_bits_addr_addr),
    .io_enq_bits_addr_prot   (_arb_io_out_bits_addr_prot),
    .io_enq_bits_addr_id     (_arb_io_out_bits_addr_id),
    .io_enq_bits_addr_len    (_arb_io_out_bits_addr_len - 8'h1),
    .io_enq_bits_addr_size   (_arb_io_out_bits_addr_size),
    .io_enq_bits_addr_burst  (_arb_io_out_bits_addr_burst),
    .io_enq_bits_addr_lock   (_arb_io_out_bits_addr_lock),
    .io_enq_bits_addr_cache  (_arb_io_out_bits_addr_cache),
    .io_enq_bits_addr_qos    (_arb_io_out_bits_addr_qos),
    .io_enq_bits_addr_region (_arb_io_out_bits_addr_region),
    .io_enq_bits_wrapMask    (_arb_io_out_bits_wrapMask),
    .io_deq_ready            (_arb_io_in_0_ready),
    .io_deq_valid            (_queue_io_deq_valid),
    .io_deq_bits_addr_addr   (_queue_io_deq_bits_addr_addr),
    .io_deq_bits_addr_prot   (_queue_io_deq_bits_addr_prot),
    .io_deq_bits_addr_id     (_queue_io_deq_bits_addr_id),
    .io_deq_bits_addr_len    (_queue_io_deq_bits_addr_len),
    .io_deq_bits_addr_size   (_queue_io_deq_bits_addr_size),
    .io_deq_bits_addr_burst  (_queue_io_deq_bits_addr_burst),
    .io_deq_bits_addr_lock   (_queue_io_deq_bits_addr_lock),
    .io_deq_bits_addr_cache  (_queue_io_deq_bits_addr_cache),
    .io_deq_bits_addr_qos    (_queue_io_deq_bits_addr_qos),
    .io_deq_bits_addr_region (_queue_io_deq_bits_addr_region),
    .io_deq_bits_wrapMask    (_queue_io_deq_bits_wrapMask)
  );
  Arbiter2_AxiAddressGeneratorBeat arb (
    .io_in_0_ready            (_arb_io_in_0_ready),
    .io_in_0_valid            (_queue_io_deq_valid),
    .io_in_0_bits_addr_addr   (_queue_io_deq_bits_addr_addr),
    .io_in_0_bits_addr_prot   (_queue_io_deq_bits_addr_prot),
    .io_in_0_bits_addr_id     (_queue_io_deq_bits_addr_id),
    .io_in_0_bits_addr_len    (_queue_io_deq_bits_addr_len),
    .io_in_0_bits_addr_size   (_queue_io_deq_bits_addr_size),
    .io_in_0_bits_addr_burst  (_queue_io_deq_bits_addr_burst),
    .io_in_0_bits_addr_lock   (_queue_io_deq_bits_addr_lock),
    .io_in_0_bits_addr_cache  (_queue_io_deq_bits_addr_cache),
    .io_in_0_bits_addr_qos    (_queue_io_deq_bits_addr_qos),
    .io_in_0_bits_addr_region (_queue_io_deq_bits_addr_region),
    .io_in_0_bits_wrapMask    (_queue_io_deq_bits_wrapMask),
    .io_in_1_ready            (io_in_ready),
    .io_in_1_valid            (io_in_valid),
    .io_in_1_bits_addr_addr   (io_in_bits_addr),
    .io_in_1_bits_addr_prot   (io_in_bits_prot),
    .io_in_1_bits_addr_id     (io_in_bits_id),
    .io_in_1_bits_addr_len    (io_in_bits_len),
    .io_in_1_bits_addr_size   (io_in_bits_size),
    .io_in_1_bits_addr_burst  (io_in_bits_burst),
    .io_in_1_bits_addr_lock   (io_in_bits_lock),
    .io_in_1_bits_addr_cache  (io_in_bits_cache),
    .io_in_1_bits_addr_qos    (io_in_bits_qos),
    .io_in_1_bits_addr_region (io_in_bits_region),
    .io_in_1_bits_wrapMask
      (io_in_bits_burst == (2'h2)
         ? {17'h0,
            _inBeat_wrapMask_T_1[14:8],
            _inBeat_wrapMask_T_1[7:0] | (8'h1 << io_in_bits_size) - 8'h1}
         : 32'h0),
    .io_out_ready             (io_out_ready),
    .io_out_valid             (_arb_io_out_valid),
    .io_out_bits_addr_addr    (_arb_io_out_bits_addr_addr),
    .io_out_bits_addr_prot    (_arb_io_out_bits_addr_prot),
    .io_out_bits_addr_id      (_arb_io_out_bits_addr_id),
    .io_out_bits_addr_len     (_arb_io_out_bits_addr_len),
    .io_out_bits_addr_size    (_arb_io_out_bits_addr_size),
    .io_out_bits_addr_burst   (_arb_io_out_bits_addr_burst),
    .io_out_bits_addr_lock    (_arb_io_out_bits_addr_lock),
    .io_out_bits_addr_cache   (_arb_io_out_bits_addr_cache),
    .io_out_bits_addr_qos     (_arb_io_out_bits_addr_qos),
    .io_out_bits_addr_region  (_arb_io_out_bits_addr_region),
    .io_out_bits_wrapMask     (_arb_io_out_bits_wrapMask)
  );
  assign io_out_valid = _arb_io_out_valid;
  assign io_out_bits_addr = _arb_io_out_bits_addr_addr;
  assign io_out_bits_id = _arb_io_out_bits_addr_id;
  assign io_out_bits_size = _arb_io_out_bits_addr_size;
endmodule
