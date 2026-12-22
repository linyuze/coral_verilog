// Coral M4 · IndexAllocatorShifting
// 原始实现  hdl/chisel/src/common/IndexAllocator.scala
// 空闲编号池。分配取队首，归还放队尾。空池允许直接转交新归还的编号。
module IndexAllocatorShifting (
  input  wire            clock,
  input  wire            reset,

  // alloc
  input  wire            io_alloc_ready,
  output wire            io_alloc_valid,
  output wire            io_alloc_bits,
  input  wire            io_free_valid,
  input  wire            io_free_bits
);

  localparam DEPTH = 2;
  reg [0:0] ids [0:DEPTH-1];
  reg [1:0] available;
  wire empty = available == 0;
  wire full = available == DEPTH;
  assign io_alloc_valid = !empty || io_free_valid;
  assign io_alloc_bits  = empty ? io_free_bits : ids[0];

  wire take = io_alloc_valid && io_alloc_ready;
  wire give = io_free_valid && !full;

  // 池满还归还属于越界输入。保留原电路的优先级，同时分配时仅弹出。
  always @(posedge clock or posedge reset) begin
    if (reset) available <= DEPTH;
    else if (take && !give) available <= available - 1'b1;
    else if (give && !take) available <= available + 1'b1;
    else if (full && io_free_valid) available <= 0;
  end

  // 只取时前移。只还时追加。同时取还时用新编号补回队首，不移动其余项。
  genvar i;
  generate
    for (i=0; i<DEPTH; i=i+1) begin : entry
      always @(posedge clock or posedge reset) begin
        if (reset) ids[i] <= i;
        else if (take && !give && available > i+1) ids[i] <= ids[(i+1)%DEPTH];
        else if (!take && give && available == i) ids[i] <= io_free_bits;
        else if (take && give && !empty && i == 0) ids[i] <= io_free_bits;
      end
    end
  endgenerate
endmodule
