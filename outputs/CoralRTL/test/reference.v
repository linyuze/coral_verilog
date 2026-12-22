module MluRef(
  input         clock,
                reset,
                io_req_0_valid,
  input  [4:0]  io_req_0_bits_addr,
  input  [2:0]  io_req_0_bits_op,
  output        io_req_1_ready,
  input         io_req_1_valid,
  input  [4:0]  io_req_1_bits_addr,
  input  [2:0]  io_req_1_bits_op,
  output        io_req_2_ready,
  input         io_req_2_valid,
  input  [4:0]  io_req_2_bits_addr,
  input  [2:0]  io_req_2_bits_op,
  output        io_req_3_ready,
  input         io_req_3_valid,
  input  [4:0]  io_req_3_bits_addr,
  input  [2:0]  io_req_3_bits_op,
  input         io_rs1_0_valid,
  input  [31:0] io_rs1_0_data,
  input         io_rs1_1_valid,
  input  [31:0] io_rs1_1_data,
  input         io_rs1_2_valid,
  input  [31:0] io_rs1_2_data,
  input         io_rs1_3_valid,
  input  [31:0] io_rs1_3_data,
  input         io_rs2_0_valid,
  input  [31:0] io_rs2_0_data,
  input         io_rs2_1_valid,
  input  [31:0] io_rs2_1_data,
  input         io_rs2_2_valid,
  input  [31:0] io_rs2_2_data,
  input         io_rs2_3_valid,
  input  [31:0] io_rs2_3_data,
  output        io_rd_valid,
  output [4:0]  io_rd_bits_addr,
  output [31:0] io_rd_bits_data
);

  wire [2:0]  _stage3Input_q_io_deq_bits_op;
  wire [65:0] _stage3Input_q_io_deq_bits_prod;
  wire        _stage2Input_q_io_deq_valid;
  wire [4:0]  _stage2Input_q_io_deq_bits_rd;
  wire [2:0]  _stage2Input_q_io_deq_bits_op;
  wire [3:0]  _stage2Input_q_io_deq_bits_sel;
  wire        _arb_io_out_valid;
  wire [4:0]  _arb_io_out_bits_addr;
  wire [2:0]  _arb_io_out_bits_op;
  wire [1:0]  _arb_io_chosen;
  wire [31:0] rs1 =
    (_stage2Input_q_io_deq_valid & _stage2Input_q_io_deq_bits_sel[0]
       ? io_rs1_0_data
       : 32'h0)
    | (_stage2Input_q_io_deq_valid & _stage2Input_q_io_deq_bits_sel[1]
         ? io_rs1_1_data
         : 32'h0)
    | (_stage2Input_q_io_deq_valid & _stage2Input_q_io_deq_bits_sel[2]
         ? io_rs1_2_data
         : 32'h0)
    | (_stage2Input_q_io_deq_valid & _stage2Input_q_io_deq_bits_sel[3]
         ? io_rs1_3_data
         : 32'h0);
  wire [31:0] rs2 =
    (_stage2Input_q_io_deq_valid & _stage2Input_q_io_deq_bits_sel[0]
       ? io_rs2_0_data
       : 32'h0)
    | (_stage2Input_q_io_deq_valid & _stage2Input_q_io_deq_bits_sel[1]
         ? io_rs2_1_data
         : 32'h0)
    | (_stage2Input_q_io_deq_valid & _stage2Input_q_io_deq_bits_sel[2]
         ? io_rs2_2_data
         : 32'h0)
    | (_stage2Input_q_io_deq_valid & _stage2Input_q_io_deq_bits_sel[3]
         ? io_rs2_3_data
         : 32'h0);
  wire        rs2signed = _stage2Input_q_io_deq_bits_op == 3'h1;
  Arbiter4_MluCmd arb (
    .io_in_0_valid     (io_req_0_valid),
    .io_in_0_bits_addr (io_req_0_bits_addr),
    .io_in_0_bits_op   (io_req_0_bits_op),
    .io_in_1_ready     (io_req_1_ready),
    .io_in_1_valid     (io_req_1_valid),
    .io_in_1_bits_addr (io_req_1_bits_addr),
    .io_in_1_bits_op   (io_req_1_bits_op),
    .io_in_2_ready     (io_req_2_ready),
    .io_in_2_valid     (io_req_2_valid),
    .io_in_2_bits_addr (io_req_2_bits_addr),
    .io_in_2_bits_op   (io_req_2_bits_op),
    .io_in_3_ready     (io_req_3_ready),
    .io_in_3_valid     (io_req_3_valid),
    .io_in_3_bits_addr (io_req_3_bits_addr),
    .io_in_3_bits_op   (io_req_3_bits_op),
    .io_out_valid      (_arb_io_out_valid),
    .io_out_bits_addr  (_arb_io_out_bits_addr),
    .io_out_bits_op    (_arb_io_out_bits_op),
    .io_chosen         (_arb_io_chosen)
  );
  Queue1_MluStage1 stage2Input_q (
    .clock           (clock),
    .reset           (reset),
    .io_enq_valid    (_arb_io_out_valid),
    .io_enq_bits_rd  (_arb_io_out_bits_addr),
    .io_enq_bits_op  (_arb_io_out_bits_op),
    .io_enq_bits_sel (4'h1 << _arb_io_chosen),
    .io_deq_valid    (_stage2Input_q_io_deq_valid),
    .io_deq_bits_rd  (_stage2Input_q_io_deq_bits_rd),
    .io_deq_bits_op  (_stage2Input_q_io_deq_bits_op),
    .io_deq_bits_sel (_stage2Input_q_io_deq_bits_sel)
  );
  Queue1_MluStage2 stage3Input_q (
    .clock            (clock),
    .reset            (reset),
    .io_enq_valid     (_stage2Input_q_io_deq_valid),
    .io_enq_bits_rd   (_stage2Input_q_io_deq_bits_rd),
    .io_enq_bits_op   (_stage2Input_q_io_deq_bits_op),
    .io_enq_bits_prod
      ({{34{(_stage2Input_q_io_deq_bits_op == 3'h2 | rs2signed) & rs1[31]}}, rs1}
       * {{34{rs2signed & rs2[31]}}, rs2}),
    .io_deq_valid     (io_rd_valid),
    .io_deq_bits_rd   (io_rd_bits_addr),
    .io_deq_bits_op   (_stage3Input_q_io_deq_bits_op),
    .io_deq_bits_prod (_stage3Input_q_io_deq_bits_prod)
  );
  assign io_rd_bits_data =
    _stage3Input_q_io_deq_bits_op == 3'h4 | _stage3Input_q_io_deq_bits_op == 3'h0
      ? _stage3Input_q_io_deq_bits_prod[31:0]
      : _stage3Input_q_io_deq_bits_prod[63:32];
endmodule
module Arbiter4_MluCmd(
  input        io_in_0_valid,
  input  [4:0] io_in_0_bits_addr,
  input  [2:0] io_in_0_bits_op,
  output       io_in_1_ready,
  input        io_in_1_valid,
  input  [4:0] io_in_1_bits_addr,
  input  [2:0] io_in_1_bits_op,
  output       io_in_2_ready,
  input        io_in_2_valid,
  input  [4:0] io_in_2_bits_addr,
  input  [2:0] io_in_2_bits_op,
  output       io_in_3_ready,
  input        io_in_3_valid,
  input  [4:0] io_in_3_bits_addr,
  input  [2:0] io_in_3_bits_op,
  output       io_out_valid,
  output [4:0] io_out_bits_addr,
  output [2:0] io_out_bits_op,
  output [1:0] io_chosen
);

  wire _grant_T = io_in_0_valid | io_in_1_valid;
  wire _io_out_valid_T = _grant_T | io_in_2_valid;
  assign io_in_1_ready = ~io_in_0_valid;
  assign io_in_2_ready = ~_grant_T;
  assign io_in_3_ready = ~_io_out_valid_T;
  assign io_out_valid = _io_out_valid_T | io_in_3_valid;
  assign io_out_bits_addr =
    io_in_0_valid
      ? io_in_0_bits_addr
      : io_in_1_valid
          ? io_in_1_bits_addr
          : io_in_2_valid ? io_in_2_bits_addr : io_in_3_bits_addr;
  assign io_out_bits_op =
    io_in_0_valid
      ? io_in_0_bits_op
      : io_in_1_valid
          ? io_in_1_bits_op
          : io_in_2_valid ? io_in_2_bits_op : io_in_3_bits_op;
  assign io_chosen = io_in_0_valid ? 2'h0 : io_in_1_valid ? 2'h1 : {1'h1, ~io_in_2_valid};
endmodule
module Queue1_MluStage1(
  input        clock,
               reset,
               io_enq_valid,
  input  [4:0] io_enq_bits_rd,
  input  [2:0] io_enq_bits_op,
  input  [3:0] io_enq_bits_sel,
  output       io_deq_valid,
  output [4:0] io_deq_bits_rd,
  output [2:0] io_deq_bits_op,
  output [3:0] io_deq_bits_sel
);

  reg [11:0] ram;
  reg        full;
  always @(posedge clock or posedge reset) begin
    if (reset)
      full <= 1'h0;
    else if (~(io_enq_valid == full))
      full <= io_enq_valid;
  end // always @(posedge, posedge)
  always @(posedge clock) begin
    if (io_enq_valid)
      ram <= {io_enq_bits_rd, io_enq_bits_op, io_enq_bits_sel};
  end // always @(posedge)
  `ifdef ENABLE_INITIAL_REG_
    `ifdef FIRRTL_BEFORE_INITIAL
      `FIRRTL_BEFORE_INITIAL
    `endif // FIRRTL_BEFORE_INITIAL
    logic [31:0] _RANDOM[0:0];
    initial begin
      `ifdef INIT_RANDOM_PROLOG_
        `INIT_RANDOM_PROLOG_
      `endif // INIT_RANDOM_PROLOG_
      `ifdef RANDOMIZE_REG_INIT
        _RANDOM[/*Zero width*/ 1'b0] = `RANDOM;
        full = _RANDOM[/*Zero width*/ 1'b0][0];
        ram = _RANDOM[/*Zero width*/ 1'b0][12:1];
      `endif // RANDOMIZE_REG_INIT
      if (reset)
        full = 1'h0;
    end // initial
    `ifdef FIRRTL_AFTER_INITIAL
      `FIRRTL_AFTER_INITIAL
    `endif // FIRRTL_AFTER_INITIAL
  `endif // ENABLE_INITIAL_REG_
  assign io_deq_valid = full;
  assign io_deq_bits_rd = ram[11:7];
  assign io_deq_bits_op = ram[6:4];
  assign io_deq_bits_sel = ram[3:0];
endmodule
module Queue1_MluStage2(
  input         clock,
                reset,
                io_enq_valid,
  input  [4:0]  io_enq_bits_rd,
  input  [2:0]  io_enq_bits_op,
  input  [65:0] io_enq_bits_prod,
  output        io_deq_valid,
  output [4:0]  io_deq_bits_rd,
  output [2:0]  io_deq_bits_op,
  output [65:0] io_deq_bits_prod
);

  reg [73:0] ram;
  reg        full;
  always @(posedge clock or posedge reset) begin
    if (reset)
      full <= 1'h0;
    else if (~(io_enq_valid == full))
      full <= io_enq_valid;
  end // always @(posedge, posedge)
  always @(posedge clock) begin
    if (io_enq_valid)
      ram <= {io_enq_bits_rd, io_enq_bits_op, io_enq_bits_prod};
  end // always @(posedge)
  `ifdef ENABLE_INITIAL_REG_
    `ifdef FIRRTL_BEFORE_INITIAL
      `FIRRTL_BEFORE_INITIAL
    `endif // FIRRTL_BEFORE_INITIAL
    logic [31:0] _RANDOM[0:2];
    initial begin
      `ifdef INIT_RANDOM_PROLOG_
        `INIT_RANDOM_PROLOG_
      `endif // INIT_RANDOM_PROLOG_
      `ifdef RANDOMIZE_REG_INIT
        for (logic [1:0] i = 2'h0; i < 2'h3; i += 2'h1) begin
          _RANDOM[i] = `RANDOM;
        end
        full = _RANDOM[2'h0][0];
        ram = {_RANDOM[2'h0][31:1], _RANDOM[2'h1], _RANDOM[2'h2][10:0]};
      `endif // RANDOMIZE_REG_INIT
      if (reset)
        full = 1'h0;
    end // initial
    `ifdef FIRRTL_AFTER_INITIAL
      `FIRRTL_AFTER_INITIAL
    `endif // FIRRTL_AFTER_INITIAL
  `endif // ENABLE_INITIAL_REG_
  assign io_deq_valid = full;
  assign io_deq_bits_rd = ram[73:69];
  assign io_deq_bits_op = ram[68:66];
  assign io_deq_bits_prod = ram[65:0];
endmodule
