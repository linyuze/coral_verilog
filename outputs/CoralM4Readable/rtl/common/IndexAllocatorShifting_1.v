// Coral M4 · IndexAllocatorShifting_1
// 原始实现  hdl/chisel/src/common/IndexAllocator.scala
// 8 个总线事务号。队首分配，队尾回收。空池允许刚回收的编号直通。
module IndexAllocatorShifting_1 (
  input  wire            clock,
  input  wire            reset,

  // alloc
  input  wire            io_alloc_ready,
  output wire            io_alloc_valid,
  output wire [2:0]      io_alloc_bits,
  input  wire            io_free_valid,
  input  wire [2:0]      io_free_bits
);

  reg [2:0] ids [0:7];
  reg [3:0] available;
  reg nonEmpty;
  assign io_alloc_valid = nonEmpty | io_free_valid;
  assign io_alloc_bits = nonEmpty ? ids[0] : io_free_bits;

  // 请求互斥编码。满池多还一个编号会清空池，同时取走一个时仍允许弹出。
  wire full = available[3];
  wire take = io_alloc_valid & io_alloc_ready;
  wire give = io_free_valid & ~full;
  wire pop = take & ~give;
  wire push = give & ~take;
  wire swap = take & give & nonEmpty;
  wire hold = ~(pop | push | swap | (full & io_free_valid));
  wire shift = pop & nonEmpty & (available < 9);
  wire appendId = push & ~full;
  wire replaceHead = swap & ~full;

  // 各路数据先用独立使能屏蔽再合并，保留未初始化总线应答在四态仿真中的传播。
  always @(posedge clock or posedge reset) begin
    if (reset) available <= 8;
    else available <= (shift ? available - 1'b1 : 4'd0)
                    | (appendId ? available + 1'b1 : 4'd0)
                    | (replaceHead ? available : 4'd0)
                    | (hold ? available : 4'd0);
  end
  always @(posedge clock or posedge reset) begin
    if (reset) nonEmpty <= 1;
    else nonEmpty <= (shift & (|available[3:1])) | appendId
                   | (replaceHead & nonEmpty) | (hold & nonEmpty);
  end

  genvar i;
  generate
    for (i=0; i<8; i=i+1) begin : entry
      wire hasNext = (i==0) ? |available[3:1] :
                     (i==2) ? |available[3:2] :
                     (i==6) ? full : (i<7 && available>i+1);
      wire [2:0] shifted = hasNext ? ids[(i+1)%8] : ids[i];
      wire [2:0] appended = available[2:0] == i ? io_free_bits : ids[i];
      wire [2:0] exchanged = i == 0 ? io_free_bits : ids[i];
      always @(posedge clock or posedge reset) begin
        if (reset) ids[i] <= i;
        else ids[i] <= (shift ? shifted : 3'd0) | (appendId ? appended : 3'd0)
                     | (replaceHead ? exchanged : 3'd0) | (hold ? ids[i] : 3'd0);
      end
    end
  endgenerate
endmodule
