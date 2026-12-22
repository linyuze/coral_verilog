// Coral M4 · FRegfile
// 原始实现  hdl/chisel/src/coralnpu/scalar/FRegfile.scala
// 浮点寄存器堆 · 两个写口 → 32 个字 → 四个读口和一个总线读口。
// 调试标志只用于原版内部断言，保留接口。
module FRegfile (
  input  wire            clock,
  input  wire            reset,

  // read_ports_0
  input  wire            io_read_ports_0_valid,
  input  wire [4:0]      io_read_ports_0_addr,
  output wire [22:0]     io_read_ports_0_data_mantissa,
  output wire [7:0]      io_read_ports_0_data_exponent,
  output wire            io_read_ports_0_data_sign,

  // read_ports_1
  input  wire            io_read_ports_1_valid,
  input  wire [4:0]      io_read_ports_1_addr,
  output wire [22:0]     io_read_ports_1_data_mantissa,
  output wire [7:0]      io_read_ports_1_data_exponent,
  output wire            io_read_ports_1_data_sign,

  // read_ports_2
  input  wire            io_read_ports_2_valid,
  input  wire [4:0]      io_read_ports_2_addr,
  output wire [22:0]     io_read_ports_2_data_mantissa,
  output wire [7:0]      io_read_ports_2_data_exponent,
  output wire            io_read_ports_2_data_sign,

  // read_ports_3
  input  wire            io_read_ports_3_valid,
  input  wire [4:0]      io_read_ports_3_addr,
  output wire [22:0]     io_read_ports_3_data_mantissa,
  output wire [7:0]      io_read_ports_3_data_exponent,
  output wire            io_read_ports_3_data_sign,

  // write_ports_0
  input  wire            io_write_ports_0_valid,
  input  wire [4:0]      io_write_ports_0_addr,
  input  wire [22:0]     io_write_ports_0_data_mantissa,
  input  wire [7:0]      io_write_ports_0_data_exponent,
  input  wire            io_write_ports_0_data_sign,

  // write_ports_1
  input  wire            io_write_ports_1_valid,
  input  wire [4:0]      io_write_ports_1_addr,
  input  wire [22:0]     io_write_ports_1_data_mantissa,
  input  wire [7:0]      io_write_ports_1_data_exponent,
  input  wire            io_write_ports_1_data_sign,
  input  wire            io_dm_write_valid,
  input  wire            io_pipelineFlush,
  input  wire [31:0]     io_scoreboard_set,
  output wire [31:0]     io_scoreboard,
  output wire [31:0]     io_busPort_data_0,
  input  wire [4:0]      io_busPortAddr
);

  // ① 每个浮点字按 IEEE 字段打包。f0 与其他寄存器一样可写。
  reg [31:0] words [0:31];
  wire [31:0] data_0 = {io_write_ports_0_data_sign,
                         io_write_ports_0_data_exponent,
                         io_write_ports_0_data_mantissa};
  wire [31:0] write_0 = io_write_ports_0_valid ? 32'd1 << io_write_ports_0_addr : 0;
  wire [31:0] data_1 = {io_write_ports_1_data_sign,
                         io_write_ports_1_data_exponent,
                         io_write_ports_1_data_mantissa};
  wire [31:0] write_1 = io_write_ports_1_valid ? 32'd1 << io_write_ports_1_addr : 0;

  // 同址冲突由端口 0 优先，两个不同地址可以同拍更新。
  genvar r;
  generate
    for (r=0; r<32; r=r+1) begin : fp_word
      always @(posedge clock or posedge reset) begin
        if (reset) words[r] <= 0;
        else if (write_0[r]) words[r] <= data_0;
        else if (write_1[r]) words[r] <= data_1;
      end
    end
  endgenerate

  // ② 记分牌按目的寄存器置位。清流水不影响同拍新发射的预订。
  reg [31:0] busy;
  wire [31:0] completed = write_0 | write_1;
  wire [31:0] remaining = io_pipelineFlush ? 0 : busy & ~completed;
  always @(posedge clock or posedge reset) begin
    if (reset) busy <= 0;
    else busy <= remaining | io_scoreboard_set;
  end


  assign io_scoreboard = busy;

  // ③ 四个组合读口无效时返回零，总线端口始终可读。
  assign io_busPort_data_0 = words[io_busPortAddr];
  assign {io_read_ports_0_data_sign,
           io_read_ports_0_data_exponent,
           io_read_ports_0_data_mantissa} = io_read_ports_0_valid ? words[io_read_ports_0_addr] : 0;
  assign {io_read_ports_1_data_sign,
           io_read_ports_1_data_exponent,
           io_read_ports_1_data_mantissa} = io_read_ports_1_valid ? words[io_read_ports_1_addr] : 0;
  assign {io_read_ports_2_data_sign,
           io_read_ports_2_data_exponent,
           io_read_ports_2_data_mantissa} = io_read_ports_2_valid ? words[io_read_ports_2_addr] : 0;
  assign {io_read_ports_3_data_sign,
           io_read_ports_3_data_exponent,
           io_read_ports_3_data_mantissa} = io_read_ports_3_valid ? words[io_read_ports_3_addr] : 0;
endmodule
