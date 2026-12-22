// Coral M4 · FRegfile
// 原始实现  hdl/chisel/src/coralnpu/scalar/FRegfile.scala
// 浮点寄存器堆 · 两个写口 → 32 个字 → 四个读口和一个总线读口。
// 调试标志只用于原版内部断言，保留接口。
module FRegfile (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // read_ports_0
  input  wire            io_read_ports_0_valid_i,  // 输入 读 ports 有效
  input  wire [4:0]      io_read_ports_0_addr_i,  // 输入 读 ports 地址
  output wire [22:0]     io_read_ports_0_data_mantissa_o,  // 输出 读 ports 数据 尾数
  output wire [7:0]      io_read_ports_0_data_exponent_o,  // 输出 读 ports 数据
  output wire            io_read_ports_0_data_sign_o,  // 输出 读 ports 数据 符号

  // read_ports_1
  input  wire            io_read_ports_1_valid_i,  // 输入 读 ports 有效
  input  wire [4:0]      io_read_ports_1_addr_i,  // 输入 读 ports 地址
  output wire [22:0]     io_read_ports_1_data_mantissa_o,  // 输出 读 ports 数据 尾数
  output wire [7:0]      io_read_ports_1_data_exponent_o,  // 输出 读 ports 数据
  output wire            io_read_ports_1_data_sign_o,  // 输出 读 ports 数据 符号

  // read_ports_2
  input  wire            io_read_ports_2_valid_i,  // 输入 读 ports 有效
  input  wire [4:0]      io_read_ports_2_addr_i,  // 输入 读 ports 地址
  output wire [22:0]     io_read_ports_2_data_mantissa_o,  // 输出 读 ports 数据 尾数
  output wire [7:0]      io_read_ports_2_data_exponent_o,  // 输出 读 ports 数据
  output wire            io_read_ports_2_data_sign_o,  // 输出 读 ports 数据 符号

  // read_ports_3
  input  wire            io_read_ports_3_valid_i,  // 输入 读 ports 有效
  input  wire [4:0]      io_read_ports_3_addr_i,  // 输入 读 ports 地址
  output wire [22:0]     io_read_ports_3_data_mantissa_o,  // 输出 读 ports 数据 尾数
  output wire [7:0]      io_read_ports_3_data_exponent_o,  // 输出 读 ports 数据
  output wire            io_read_ports_3_data_sign_o,  // 输出 读 ports 数据 符号

  // write_ports_0
  input  wire            io_write_ports_0_valid_i,  // 输入 写 ports 有效
  input  wire [4:0]      io_write_ports_0_addr_i,  // 输入 写 ports 地址
  input  wire [22:0]     io_write_ports_0_data_mantissa_i,  // 输入 写 ports 数据 尾数
  input  wire [7:0]      io_write_ports_0_data_exponent_i,  // 输入 写 ports 数据
  input  wire            io_write_ports_0_data_sign_i,  // 输入 写 ports 数据 符号

  // write_ports_1
  input  wire            io_write_ports_1_valid_i,  // 输入 写 ports 有效
  input  wire [4:0]      io_write_ports_1_addr_i,  // 输入 写 ports 地址
  input  wire [22:0]     io_write_ports_1_data_mantissa_i,  // 输入 写 ports 数据 尾数
  input  wire [7:0]      io_write_ports_1_data_exponent_i,  // 输入 写 ports 数据
  input  wire            io_write_ports_1_data_sign_i,  // 输入 写 ports 数据 符号
  input  wire            io_dm_write_valid_i,  // 输入 调试模块 写 有效
  input  wire            io_pipelineFlush_i,  // 输入 pipelineFlush
  input  wire [31:0]     io_scoreboard_set_i,  // 输入 置位
  output wire [31:0]     io_scoreboard_o,  // 输出 scoreboard
  output wire [31:0]     io_busPort_data_0_o,  // 输出 数据
  input  wire [4:0]      io_busPortAddr_i  // 输入 busPortAddr
);

  // ① 每个浮点字按 IEEE 字段打包。f0 与其他寄存器一样可写。
  reg [31:0] words [0:31];
  wire [31:0] data_0 = {io_write_ports_0_data_sign_i,
                         io_write_ports_0_data_exponent_i,
                         io_write_ports_0_data_mantissa_i};
  wire [31:0] write_0 = io_write_ports_0_valid_i ? 32'd1 << io_write_ports_0_addr_i : 0;
  wire [31:0] data_1 = {io_write_ports_1_data_sign_i,
                         io_write_ports_1_data_exponent_i,
                         io_write_ports_1_data_mantissa_i};
  wire [31:0] write_1 = io_write_ports_1_valid_i ? 32'd1 << io_write_ports_1_addr_i : 0;

  // 同址冲突由端口 0 优先，两个不同地址可以同拍更新。
  genvar r;
  generate
    for (r=0; r<32; r=r+1) begin : fp_word
      always @(posedge clock_i or posedge reset_i) begin
        if (reset_i) words[r] <= 0;
        else if (write_0[r]) words[r] <= data_0;
        else if (write_1[r]) words[r] <= data_1;
      end
    end
  endgenerate

  // ② 记分牌按目的寄存器置位。清流水不影响同拍新发射的预订。
  reg [31:0] busy;
  wire [31:0] completed = write_0 | write_1;
  wire [31:0] remaining = io_pipelineFlush_i ? 0 : busy & ~completed;
  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) busy <= 0;
    else busy <= remaining | io_scoreboard_set_i;
  end


  assign io_scoreboard_o = busy;

  // ③ 四个组合读口无效时返回零，总线端口始终可读。
  assign io_busPort_data_0_o = words[io_busPortAddr_i];
  assign {io_read_ports_0_data_sign_o,
           io_read_ports_0_data_exponent_o,
           io_read_ports_0_data_mantissa_o} = io_read_ports_0_valid_i ? words[io_read_ports_0_addr_i] : 0;
  assign {io_read_ports_1_data_sign_o,
           io_read_ports_1_data_exponent_o,
           io_read_ports_1_data_mantissa_o} = io_read_ports_1_valid_i ? words[io_read_ports_1_addr_i] : 0;
  assign {io_read_ports_2_data_sign_o,
           io_read_ports_2_data_exponent_o,
           io_read_ports_2_data_mantissa_o} = io_read_ports_2_valid_i ? words[io_read_ports_2_addr_i] : 0;
  assign {io_read_ports_3_data_sign_o,
           io_read_ports_3_data_exponent_o,
           io_read_ports_3_data_mantissa_o} = io_read_ports_3_valid_i ? words[io_read_ports_3_addr_i] : 0;
endmodule
