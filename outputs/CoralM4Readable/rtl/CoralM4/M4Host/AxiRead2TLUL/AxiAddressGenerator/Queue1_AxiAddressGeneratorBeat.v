// Coral M4 · Queue1_AxiAddressGeneratorBeat
// 1 项队列。写入后下一拍可见。满时可同拍取旧换新。
module Queue1_AxiAddressGeneratorBeat (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // enq
  input  wire            io_enq_valid_i,  // 输入 enq 有效
  input  wire [31:0]     io_enq_bits_addr_addr_i,  // 输入 enq 位域 地址 地址
  input  wire [2:0]      io_enq_bits_addr_prot_i,  // 输入 enq 位域 地址 保护属性
  input  wire [5:0]      io_enq_bits_addr_id_i,  // 输入 enq 位域 地址 编号
  input  wire [7:0]      io_enq_bits_addr_len_i,  // 输入 enq 位域 地址 长度
  input  wire [2:0]      io_enq_bits_addr_size_i,  // 输入 enq 位域 地址 长度
  input  wire [1:0]      io_enq_bits_addr_burst_i,  // 输入 enq 位域 地址 突发类型
  input  wire            io_enq_bits_addr_lock_i,  // 输入 enq 位域 地址 锁定
  input  wire [3:0]      io_enq_bits_addr_cache_i,  // 输入 enq 位域 地址 缓存属性
  input  wire [3:0]      io_enq_bits_addr_qos_i,  // 输入 enq 位域 地址 服务质量
  input  wire [3:0]      io_enq_bits_addr_region_i,  // 输入 enq 位域 地址 区域
  input  wire [31:0]     io_enq_bits_wrapMask_i,  // 输入 enq 位域

  // deq
  input  wire            io_deq_ready_i,  // 输入 deq 就绪
  output wire            io_deq_valid_o,  // 输出 deq 有效
  output wire [31:0]     io_deq_bits_addr_addr_o,  // 输出 deq 位域 地址 地址
  output wire [2:0]      io_deq_bits_addr_prot_o,  // 输出 deq 位域 地址 保护属性
  output wire [5:0]      io_deq_bits_addr_id_o,  // 输出 deq 位域 地址 编号
  output wire [7:0]      io_deq_bits_addr_len_o,  // 输出 deq 位域 地址 长度
  output wire [2:0]      io_deq_bits_addr_size_o,  // 输出 deq 位域 地址 长度
  output wire [1:0]      io_deq_bits_addr_burst_o,  // 输出 deq 位域 地址 突发类型
  output wire            io_deq_bits_addr_lock_o,  // 输出 deq 位域 地址 锁定
  output wire [3:0]      io_deq_bits_addr_cache_o,  // 输出 deq 位域 地址 缓存属性
  output wire [3:0]      io_deq_bits_addr_qos_o,  // 输出 deq 位域 地址 服务质量
  output wire [3:0]      io_deq_bits_addr_region_o,  // 输出 deq 位域 地址 区域
  output wire [31:0]     io_deq_bits_wrapMask_o  // 输出 deq 位域
);

  reg full;
  wire empty = ~full;

  // 01 接口握手。push 和 pop 只统计真正进入存储的事务。
  wire accept = ~full | io_deq_ready_i;
  assign io_deq_valid_o = ~empty;
  wire pop  = ~empty & io_deq_ready_i;
  wire push = accept & io_enq_valid_i;

  // 02 控制状态。复位清空队列，不需要复位数据位。
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) full <= 1'b0;
    else full <= push | (full & ~pop);
  end

  // 03 载荷打包。输入与输出字段从高位到低位一一对应。
  wire [98:0] incoming = {
      io_enq_bits_addr_addr_i,
      io_enq_bits_addr_prot_i,
      io_enq_bits_addr_id_i,
      io_enq_bits_addr_len_i,
      io_enq_bits_addr_size_i,
      io_enq_bits_addr_burst_i,
      io_enq_bits_addr_lock_i,
      io_enq_bits_addr_cache_i,
      io_enq_bits_addr_qos_i,
      io_enq_bits_addr_region_i,
      io_enq_bits_wrapMask_i
  };
  reg [98:0] stored;

  always @(posedge clock_i) begin
    if (push) stored <= incoming;
  end

  assign {
      io_deq_bits_addr_addr_o,
      io_deq_bits_addr_prot_o,
      io_deq_bits_addr_id_o,
      io_deq_bits_addr_len_o,
      io_deq_bits_addr_size_o,
      io_deq_bits_addr_burst_o,
      io_deq_bits_addr_lock_o,
      io_deq_bits_addr_cache_o,
      io_deq_bits_addr_qos_o,
      io_deq_bits_addr_region_o,
      io_deq_bits_wrapMask_o
  } = stored;
endmodule
