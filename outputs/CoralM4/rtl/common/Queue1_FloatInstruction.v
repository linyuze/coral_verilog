// CoralNPU M4 | Queue1_FloatInstruction | Chisel
module Queue1_FloatInstruction(
  input         clock,
                reset,
                io_enq_valid,
  input  [2:0]  io_enq_bits_opcode,
  input  [4:0]  io_enq_bits_funct5,
  input  [2:0]  io_enq_bits_src_fmt,
                io_enq_bits_dst_fmt,
  input  [4:0]  io_enq_bits_rs3,
                io_enq_bits_rs2,
                io_enq_bits_rs1,
  input  [2:0]  io_enq_bits_rm,
  input  [31:0] io_enq_bits_inst,
                io_enq_bits_pc,
  input         io_enq_bits_scalar_rd,
                io_enq_bits_scalar_rs1,
                io_enq_bits_float_rs1,
  input  [4:0]  io_enq_bits_rd,
  input         io_enq_bits_uses_rs3,
                io_enq_bits_uses_rs2,
                io_deq_ready,
  output        io_deq_valid,
  output [2:0]  io_deq_bits_opcode,
  output [4:0]  io_deq_bits_funct5,
  output [2:0]  io_deq_bits_src_fmt,
                io_deq_bits_dst_fmt,
  output [4:0]  io_deq_bits_rs3,
                io_deq_bits_rs2,
                io_deq_bits_rs1,
  output [2:0]  io_deq_bits_rm,
  output [31:0] io_deq_bits_inst,
  output        io_deq_bits_scalar_rd,
  output [4:0]  io_deq_bits_rd,
  output        io_count
);

  reg  [105:0] ram;
  wire         io_enq_ready;
  reg          full;
  wire         do_enq = io_enq_ready & io_enq_valid;
  assign io_enq_ready = ~full;
  always @(posedge clock or posedge reset) begin
    if (reset)
      full <= 1'h0;
    else if (~(do_enq == (io_deq_ready & full)))
      full <= do_enq;
  end // always @(posedge, posedge)
  always @(posedge clock) begin
    if (do_enq)
      ram <=
        {io_enq_bits_opcode,
         io_enq_bits_funct5,
         io_enq_bits_src_fmt,
         io_enq_bits_dst_fmt,
         io_enq_bits_rs3,
         io_enq_bits_rs2,
         io_enq_bits_rs1,
         io_enq_bits_rm,
         io_enq_bits_inst,
         io_enq_bits_pc,
         io_enq_bits_scalar_rd,
         io_enq_bits_scalar_rs1,
         io_enq_bits_float_rs1,
         io_enq_bits_rd,
         io_enq_bits_uses_rs3,
         io_enq_bits_uses_rs2};
  end // always @(posedge)

 // ENABLE_INITIAL_REG_
  assign io_deq_valid = full;
  assign io_deq_bits_opcode = ram[105:103];
  assign io_deq_bits_funct5 = ram[102:98];
  assign io_deq_bits_src_fmt = ram[97:95];
  assign io_deq_bits_dst_fmt = ram[94:92];
  assign io_deq_bits_rs3 = ram[91:87];
  assign io_deq_bits_rs2 = ram[86:82];
  assign io_deq_bits_rs1 = ram[81:77];
  assign io_deq_bits_rm = ram[76:74];
  assign io_deq_bits_inst = ram[73:42];
  assign io_deq_bits_scalar_rd = ram[9];
  assign io_deq_bits_rd = ram[6:2];
  assign io_count = full;
endmodule
