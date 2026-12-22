// Coral M4 · Alu
// 原始实现  hdl/chisel/src/coralnpu/scalar/Alu.scala
// 指令口 → 锁存操作码和目的编号 → 下一拍用寄存器堆返回的 A、B 计算 → 写回。
// 每拍可接收一条指令。气泡只撤销 valid，地址和操作码保持。
module Alu (
  input  wire            clock_i,  // 输入 时钟
  input  wire            reset_i,  // 输入 复位

  // req
  input  wire            io_req_valid_i,  // 输入 请求 有效
  input  wire [4:0]      io_req_bits_addr_i,  // 输入 请求 位域 地址
  input  wire [5:0]      io_req_bits_op_i,  // 输入 请求 位域 操作码
  input  wire            io_rs1_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs1_data_i,  // 输入 rs 数据
  input  wire            io_rs2_valid_i,  // 输入 rs 有效
  input  wire [31:0]     io_rs2_data_i,  // 输入 rs 数据

  // rd
  output wire            io_rd_valid_o,  // 输出 读 有效
  output wire [4:0]      io_rd_bits_addr_o,  // 输出 读 位域 地址
  output wire [31:0]     io_rd_bits_data_o  // 输出 读 位域 数据
);

  // ① 编码与发射端一致。M4 数据通路宽 32 位，W 变体复用同一运算。
  localparam [5:0] OP_ADD    = 6'd0;
  localparam [5:0] OP_SUB    = 6'd1;
  localparam [5:0] OP_SLT    = 6'd2;
  localparam [5:0] OP_SLTU   = 6'd3;
  localparam [5:0] OP_XOR    = 6'd4;
  localparam [5:0] OP_OR     = 6'd5;
  localparam [5:0] OP_AND    = 6'd6;
  localparam [5:0] OP_SLL    = 6'd7;
  localparam [5:0] OP_SRL    = 6'd8;
  localparam [5:0] OP_SRA    = 6'd9;
  localparam [5:0] OP_LUI    = 6'd10;
  localparam [5:0] OP_ADDW   = 6'd11;
  localparam [5:0] OP_SUBW   = 6'd12;
  localparam [5:0] OP_SLLW   = 6'd13;
  localparam [5:0] OP_SRLW   = 6'd14;
  localparam [5:0] OP_SRAW   = 6'd15;
  localparam [5:0] OP_ANDN   = 6'd16;
  localparam [5:0] OP_ORN    = 6'd17;
  localparam [5:0] OP_XNOR   = 6'd18;
  localparam [5:0] OP_CLZ    = 6'd19;
  localparam [5:0] OP_CTZ    = 6'd20;
  localparam [5:0] OP_CPOP   = 6'd21;
  localparam [5:0] OP_MAX    = 6'd22;
  localparam [5:0] OP_MAXU   = 6'd23;
  localparam [5:0] OP_MIN    = 6'd24;
  localparam [5:0] OP_MINU   = 6'd25;
  localparam [5:0] OP_SEXTB  = 6'd26;
  localparam [5:0] OP_SEXTH  = 6'd27;
  localparam [5:0] OP_ROL    = 6'd28;
  localparam [5:0] OP_ROR    = 6'd29;
  localparam [5:0] OP_ORCB   = 6'd30;
  localparam [5:0] OP_REV8   = 6'd31;
  localparam [5:0] OP_ZEXTH  = 6'd32;
  localparam [5:0] OP_CLZW   = 6'd33;
  localparam [5:0] OP_CTZW   = 6'd34;
  localparam [5:0] OP_CPOPW  = 6'd35;
  localparam [5:0] OP_ROLW   = 6'd36;
  localparam [5:0] OP_RORW   = 6'd37;

  reg valid;
  reg [4:0] destination;
  reg [5:0] operation;

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) valid <= 0;
    else valid <= io_req_valid_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) destination <= 0;
    else if (io_req_valid_i) destination <= io_req_bits_addr_i;
  end

  always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) operation <= 0;
    else if (io_req_valid_i) operation <= io_req_bits_op_i;
  end


  // ② 操作数来自本拍读口。若在这里再打一拍，结果就会落到后一条指令。
  wire [31:0] a = io_rs1_data_i;
  wire [31:0] b = io_rs2_data_i;
  wire [4:0] shamt = b[4:0];
  wire less_signed = $signed(a) < $signed(b);
  wire less_unsigned = a < b;

  // 拼两份数据，移位后截取中间连续的 32 位。移位量为零时也成立。
  wire [63:0] rotate_left  = {a,a} << shamt;
  wire [63:0] rotate_right = {a,a} >> shamt;

  // 统计位数。循环中后一次命中覆盖前一次，因此从低到高扫描得到最高位的 1。
  function [5:0] leading_zeros;
    input [31:0] value;  // 输入 value
    integer i;
    begin
      leading_zeros = 32;
      for (i=0; i<32; i=i+1)
        if (value[i]) leading_zeros = 31-i;
    end
  endfunction

  function [5:0] trailing_zeros;
    input [31:0] value;  // 输入 value
    integer i;
    begin
      trailing_zeros = 32;
      for (i=31; i>=0; i=i-1)
        if (value[i]) trailing_zeros = i;
    end
  endfunction

  function [5:0] population;
    input [31:0] value;  // 输入 value
    integer i;
    begin
      population = 0;
      for (i=0; i<32; i=i+1) population = population + value[i];
    end
  endfunction

  // ③ 结果选择。所有分支均组合输出，未定义的操作码返回零。
  reg [31:0] result;
  always @* begin
    case (operation)
      OP_ADD, OP_ADDW: result = a + b;
      OP_SUB, OP_SUBW: result = a - b;
      OP_LUI:          result = b;
      OP_SLT:          result = {31'b0, less_signed};
      OP_SLTU:         result = {31'b0, less_unsigned};
      OP_MIN:          result = less_signed   ? a : b;
      OP_MAX:          result = less_signed   ? b : a;
      OP_MINU:         result = less_unsigned ? a : b;
      OP_MAXU:         result = less_unsigned ? b : a;

      OP_XOR:  result = a ^ b;
      OP_OR:   result = a | b;
      OP_AND:  result = a & b;
      OP_ANDN: result = a & ~b;
      OP_ORN:  result = a | ~b;
      OP_XNOR: result = ~(a ^ b);

      OP_SLL, OP_SLLW: result = a << shamt;
      OP_SRL, OP_SRLW: result = a >> shamt;
      OP_SRA, OP_SRAW: result = $signed(a) >>> shamt;
      OP_ROL, OP_ROLW: result = rotate_left[63:32];
      OP_ROR, OP_RORW: result = rotate_right[31:0];

      OP_CLZ,  OP_CLZW:  result = {26'b0, leading_zeros(a)};
      OP_CTZ,  OP_CTZW:  result = {26'b0, trailing_zeros(a)};
      OP_CPOP, OP_CPOPW: result = {26'b0, population(a)};
      OP_SEXTB: result = {{24{a[7]}}, a[7:0]};
      OP_SEXTH: result = {{16{a[15]}}, a[15:0]};
      OP_ZEXTH: result = {16'd0, a[15:0]};
      OP_REV8:  result = {a[7:0], a[15:8], a[23:16], a[31:24]};
      OP_ORCB:  result = {{8{|a[31:24]}}, {8{|a[23:16]}}, {8{|a[15:8]}}, {8{|a[7:0]}}};
      default:  result = 32'd0;
    endcase
  end

  assign io_rd_valid_o     = valid;
  assign io_rd_bits_addr_o = destination;
  assign io_rd_bits_data_o = result;
endmodule
