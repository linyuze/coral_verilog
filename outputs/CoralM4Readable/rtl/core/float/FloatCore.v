// Coral M4 · FloatCore
// 原始实现  hdl/chisel/src/coralnpu/float/FloatCore.scala
// 指令队列 → 操作译码 → 三个读口 → 浮点运算或位搬运 → 整数 / 浮点写回。
// 运算耗时随指令变化，active 标记已经送入运算核但尚未交付的指令。
module FloatCore (
  input  wire            clock,
  input  wire            reset,

  // inst
  output wire            io_inst_ready,
  input  wire            io_inst_valid,
  input  wire [2:0]      io_inst_bits_opcode,
  input  wire [4:0]      io_inst_bits_funct5,
  input  wire [2:0]      io_inst_bits_src_fmt,
  input  wire [2:0]      io_inst_bits_dst_fmt,
  input  wire [4:0]      io_inst_bits_rs3,
  input  wire [4:0]      io_inst_bits_rs2,
  input  wire [4:0]      io_inst_bits_rs1,
  input  wire [2:0]      io_inst_bits_rm,
  input  wire [31:0]     io_inst_bits_inst,
  input  wire [31:0]     io_inst_bits_pc,
  input  wire            io_inst_bits_scalar_rd,
  input  wire            io_inst_bits_scalar_rs1,
  input  wire            io_inst_bits_float_rs1,
  input  wire [4:0]      io_inst_bits_rd,
  input  wire            io_inst_bits_uses_rs3,
  input  wire            io_inst_bits_uses_rs2,

  // read_ports_0
  output wire            io_read_ports_0_valid,
  output wire [4:0]      io_read_ports_0_addr,
  input  wire [22:0]     io_read_ports_0_data_mantissa,
  input  wire [7:0]      io_read_ports_0_data_exponent,
  input  wire            io_read_ports_0_data_sign,

  // read_ports_1
  output wire            io_read_ports_1_valid,
  output wire [4:0]      io_read_ports_1_addr,
  input  wire [22:0]     io_read_ports_1_data_mantissa,
  input  wire [7:0]      io_read_ports_1_data_exponent,
  input  wire            io_read_ports_1_data_sign,

  // read_ports_2
  output wire            io_read_ports_2_valid,
  output wire [4:0]      io_read_ports_2_addr,
  input  wire [22:0]     io_read_ports_2_data_mantissa,
  input  wire [7:0]      io_read_ports_2_data_exponent,
  input  wire            io_read_ports_2_data_sign,

  // write_ports_0
  output wire            io_write_ports_0_valid,
  output wire [4:0]      io_write_ports_0_addr,
  output wire [22:0]     io_write_ports_0_data_mantissa,
  output wire [7:0]      io_write_ports_0_data_exponent,
  output wire            io_write_ports_0_data_sign,

  // write_ports_1
  output wire            io_write_ports_1_valid,
  output wire [4:0]      io_write_ports_1_addr,
  output wire [22:0]     io_write_ports_1_data_mantissa,
  output wire [7:0]      io_write_ports_1_data_exponent,
  output wire            io_write_ports_1_data_sign,
  input  wire [31:0]     io_rs1_data,

  // scalar_rd
  input  wire            io_scalar_rd_ready,
  output wire            io_scalar_rd_valid,
  output wire [4:0]      io_scalar_rd_bits_addr,
  output wire [31:0]     io_scalar_rd_bits_data,
  output wire            io_csr_in_fflags_valid,
  output wire [4:0]      io_csr_in_fflags_bits,
  input  wire [2:0]      io_csr_out_frm,

  // lsu_rd
  input  wire            io_lsu_rd_valid,
  input  wire [4:0]      io_lsu_rd_bits_addr,
  input  wire [31:0]     io_lsu_rd_bits_data
);

  // ① 单项队列。正在执行的指令留在队首，直到下游可以接收结果。
  wire valid, retire, occupied, scalar_rd;
  wire [2:0] opcode, src_fmt, dst_fmt, rm;
  wire [4:0] funct5, rs1, rs2, rs3, rd;
  wire [31:0] inst;
  assign io_inst_ready = !occupied;
  Queue1_FloatInstruction instQueue (
    .clock                       (clock),
    .reset                       (reset),
    .io_enq_valid                (io_inst_valid),
    .io_enq_bits_opcode          (io_inst_bits_opcode),
    .io_enq_bits_funct5          (io_inst_bits_funct5),
    .io_enq_bits_src_fmt         (io_inst_bits_src_fmt),
    .io_enq_bits_dst_fmt         (io_inst_bits_dst_fmt),
    .io_enq_bits_rs3             (io_inst_bits_rs3),
    .io_enq_bits_rs2             (io_inst_bits_rs2),
    .io_enq_bits_rs1             (io_inst_bits_rs1),
    .io_enq_bits_rm              (io_inst_bits_rm),
    .io_enq_bits_inst            (io_inst_bits_inst),
    .io_enq_bits_pc              (io_inst_bits_pc),
    .io_enq_bits_scalar_rd       (io_inst_bits_scalar_rd),
    .io_enq_bits_scalar_rs1      (io_inst_bits_scalar_rs1),
    .io_enq_bits_float_rs1       (io_inst_bits_float_rs1),
    .io_enq_bits_rd              (io_inst_bits_rd),
    .io_enq_bits_uses_rs3        (io_inst_bits_uses_rs3),
    .io_enq_bits_uses_rs2        (io_inst_bits_uses_rs2),
    .io_deq_ready                (retire),
    .io_deq_valid                (valid),
    .io_deq_bits_opcode          (opcode),
    .io_deq_bits_funct5          (funct5),
    .io_deq_bits_src_fmt         (src_fmt),
    .io_deq_bits_dst_fmt         (dst_fmt),
    .io_deq_bits_rs3             (rs3),
    .io_deq_bits_rs2             (rs2),
    .io_deq_bits_rs1             (rs1),
    .io_deq_bits_rm              (rm),
    .io_deq_bits_inst            (inst),
    .io_deq_bits_scalar_rd       (scalar_rd),
    .io_deq_bits_rd              (rd),
    .io_count                    (occupied)
  );

  // ② 两级译码。先解 OP-FP 的 funct5，再按指令大类选择浮点核操作。
  localparam [3:0] FMADD=0, FNMSUB=1, ADD=2, MUL=3, DIV=4, SQRT=5,
                   SGNJ=6, MINMAX=7, CMP=8, CLASSIFY=9, F2F=10, F2I=11, I2F=12;
  reg [3:0] decoded, operation;
  always @* begin
    case (funct5)
      5'h02: decoded = MUL;
      5'h03: decoded = DIV;
      5'h04: decoded = SGNJ;
      5'h05: decoded = MINMAX;
      5'h08: decoded = F2F;
      5'h0b: decoded = SQRT;
      5'h14: decoded = CMP;
      5'h18: decoded = F2I;
      5'h1a: decoded = I2F;
      5'h1c: decoded = CLASSIFY;
      default: decoded = ADD;
    endcase
  end

  always @* begin
    case (opcode)
      0, 7: operation = ADD;
      1:    operation = 4'hf;
      2:    operation = decoded;
      3, 4: operation = FMADD;
      5, 6: operation = FNMSUB;
      default: operation = ADD;
    endcase
  end
  wire op_fp = opcode == 2;
  wire convert_integer = decoded == I2F || decoded == F2I;
  wire modify = opcode == 4 || opcode == 5 ||
                (op_fp && (convert_integer ? rs2[0] : funct5 == 4 || funct5 == 1));
  wire [2:0] rounding = rm == 7 ? io_csr_out_frm : rm;
  wire rounding_ok = rounding <= 4;

  // ③ 位搬运绕过运算核。BF16 写整数时符号扩展，写浮点时高 16 位填 1。
  wire bf16 = inst[26:25] == 2;
  wire move = valid && op_fp && (funct5 == 5'h1c || funct5 == 5'h1e) &&
              rm == 0 && (bf16 || inst[26:25] == 0);
  wire to_integer = move && funct5 == 5'h1c;
  wire to_float = move && funct5 == 5'h1e;
  wire [31:0] moved_float = bf16 ? {16'hffff, io_rs1_data[15:0]} : io_rs1_data;

  // ④ 加法复用乘加器后两个读口，乘加读三个口，单目运算关闭多余读口。
  reg active;
  wire fetch = valid && (!active || move);
  wire fused = operation == FMADD || operation == FNMSUB;
  wire unary = decoded == F2F || convert_integer || decoded == CLASSIFY || decoded == SQRT;
  assign io_read_ports_0_valid = fetch && operation != ADD;
  assign io_read_ports_1_valid = fetch && (fused || (op_fp && !unary));
  assign io_read_ports_2_valid = fetch && (fused || (op_fp && decoded == ADD));
  assign io_read_ports_0_addr = rs1;
  assign io_read_ports_1_addr = operation == ADD ? rs1 : rs2;
  assign io_read_ports_2_addr = operation == ADD ? rs2 : rs3;
  wire [31:0] arg0 = {io_read_ports_0_data_sign, io_read_ports_0_data_exponent,
                      io_read_ports_0_data_mantissa};
  wire [31:0] arg1 = {io_read_ports_1_data_sign, io_read_ports_1_data_exponent,
                      io_read_ports_1_data_mantissa};
  wire [31:0] arg2 = {io_read_ports_2_data_sign, io_read_ports_2_data_exponent,
                      io_read_ports_2_data_mantissa};

  // ⑤ 运算核握手。允许输入和结果在同拍成交，等待期间禁止重复启动。
  wire scalar_space, ready, result_valid;
  wire [31:0] result;
  wire [4:0] flags;
  wire issue = valid && !move && !active && rounding_ok;
  wire start = issue && ready;
  wire accept = valid && (!scalar_rd || scalar_space);
  wire complete = (active || start) && accept && result_valid;
  assign retire = complete || move;

  always @(posedge clock or posedge reset) begin
    if (reset) active <= 0;
    else active <= (active || start) && !(valid && retire);
  end


  FloatCoreWrapper floatCoreWrapper (
    .clk_i(clock), .rst_ni(!reset), .flush_i(1'b0),
    .in_valid_i(issue), .in_ready_o(ready),
    .operands_i_0(op_fp && decoded == I2F ? io_rs1_data : arg0),
    .operands_i_1(arg1), .operands_i_2(arg2),
    .op_i(operation), .op_mod_i(modify), .rnd_mode_i(rounding),
    .src_fmt_i(src_fmt), .dst_fmt_i(dst_fmt), .int_fmt_i({1'b1, rs2[1]}),
    .out_valid_o(result_valid), .out_ready_i(accept), .result_o(result),
    .status_o_0(flags[0]), .status_o_1(flags[1]), .status_o_2(flags[2]),
    .status_o_3(flags[3]), .status_o_4(flags[4]),
    .busy_o(), .early_valid_o()
  );

  // ⑥ 整数结果入队，浮点结果直接用 0 号写口，访存返回占用 1 号写口。
  wire [31:0] moved_int = bf16 ? {{16{arg0[15]}}, arg0[15:0]} : arg0;
  Queue2_RegfileWriteDataIO scalar_rd_pipe_q (
    .clock                       (clock),
    .reset                       (reset),
    .io_enq_ready                (scalar_space),
    .io_enq_valid                ((complete && scalar_rd) || to_integer),
    .io_enq_bits_addr            (rd),
    .io_enq_bits_data            (to_integer ? moved_int : result),
    .io_deq_ready                (io_scalar_rd_ready),
    .io_deq_valid                (io_scalar_rd_valid),
    .io_deq_bits_addr            (io_scalar_rd_bits_addr),
    .io_deq_bits_data            (io_scalar_rd_bits_data)
  );

  wire writeback = valid && retire && result_valid;
  assign io_write_ports_0_valid = ((writeback && !scalar_rd) || to_float) && opcode != 1;
  assign io_write_ports_0_addr = rd;
  assign {io_write_ports_0_data_sign, io_write_ports_0_data_exponent,
          io_write_ports_0_data_mantissa} = to_float ? moved_float : result;
  assign io_write_ports_1_valid = io_lsu_rd_valid;
  assign io_write_ports_1_addr = io_lsu_rd_bits_addr;
  assign {io_write_ports_1_data_sign, io_write_ports_1_data_exponent,
          io_write_ports_1_data_mantissa} = io_lsu_rd_bits_data;
  assign io_csr_in_fflags_valid = writeback && !move;
  assign io_csr_in_fflags_bits = flags;
endmodule
