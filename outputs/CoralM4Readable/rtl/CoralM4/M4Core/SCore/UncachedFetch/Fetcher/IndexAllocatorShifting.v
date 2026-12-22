// Coral M4 · IndexAllocatorShifting
// 原始实现  hdl/chisel/src/common/IndexAllocator.scala
// 空闲编号池。分配取队首，归还放队尾。空池允许直接转交新归还的编号。
module IndexAllocatorShifting (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // alloc
  input  wire            io_alloc_ready_i,  // 输入 alloc 就绪
  output wire            io_alloc_valid_o,  // 输出 alloc 有效
  output wire            io_alloc_bits_o,  // 输出 alloc 位域
  input  wire            io_free_valid_i,  // 输入 free 有效
  input  wire            io_free_bits_i  // 输入 free 位域
);

  localparam DEPTH = 2;
  reg [0:0] ids [0:DEPTH-1];
  reg [1:0] available;
  wire empty = available == 0;
  wire full = available == DEPTH;
  assign io_alloc_valid_o = !empty || io_free_valid_i;
  assign io_alloc_bits_o  = empty ? io_free_bits_i : ids[0];

  wire take = io_alloc_valid_o && io_alloc_ready_i;
  wire give = io_free_valid_i && !full;

  // 池满还归还属于越界输入。保留原电路的优先级，同时分配时仅弹出。
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) available <= DEPTH;
    else if (take && !give) available <= available - 1'b1;
    else if (give && !take) available <= available + 1'b1;
    else if (full && io_free_valid_i) available <= 0;
  end

  // 只取时前移。只还时追加。同时取还时用新编号补回队首，不移动其余项。
  genvar i;
  generate
    for (i=0; i<DEPTH; i=i+1) begin : entry
      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) ids[i] <= i;
        else if (take && !give && available > i+1) ids[i] <= ids[(i+1)%DEPTH];
        else if (!take && give && available == i) ids[i] <= io_free_bits_i;
        else if (take && give && !empty && i == 0) ids[i] <= io_free_bits_i;
      end
    end
  endgenerate
endmodule
