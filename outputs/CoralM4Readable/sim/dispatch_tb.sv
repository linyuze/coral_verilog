// 四条指令分别占用一个位置。检查接收前缀，尤其是中间指令受阻时不能越过它。
module dispatch_tb;
  reg clock = 0;
  reg reset = 1;
  reg [31:0] first, second;
  reg [4:0] space;
  reg trap;
  reg lsuReady;
  reg [2:0] lsuSpace;
  wire [3:0] accepted;
  wire loadValid;

  DispatchV2 dut (
    .clock(clock),
    .reset(reset),
    .io_halted(1'd0),
    .io_lsuActive(1'd0),
    .io_scoreboard_regd(32'd0),
    .io_scoreboard_comb(32'd0),
    .io_fscoreboard(32'd0),
    .io_branchTaken(1'd0),
    .io_jalrTarget_0_data(32'd0),
    .io_jalrTarget_1_data(32'd0),
    .io_jalrTarget_2_data(32'd0),
    .io_jalrTarget_3_data(32'd0),
    .io_interlock(1'd0),
    .io_inst_0_ready(accepted[0]),
    .io_inst_0_valid(1'b1),
    .io_inst_0_bits_addr(32'd0),
    .io_inst_0_bits_inst(first),
    .io_inst_0_bits_brchFwd(1'd0),
    .io_inst_1_ready(accepted[1]),
    .io_inst_1_valid(1'b1),
    .io_inst_1_bits_addr(32'd0),
    .io_inst_1_bits_inst(second),
    .io_inst_1_bits_brchFwd(1'd0),
    .io_inst_2_ready(accepted[2]),
    .io_inst_2_valid(1'b1),
    .io_inst_2_bits_addr(32'd0),
    .io_inst_2_bits_inst(32'h00300193),
    .io_inst_2_bits_brchFwd(1'd0),
    .io_inst_3_ready(accepted[3]),
    .io_inst_3_valid(1'b1),
    .io_inst_3_bits_addr(32'd0),
    .io_inst_3_bits_inst(32'h00400213),
    .io_inst_3_bits_brchFwd(1'd0),
    .io_lsu_0_ready(lsuReady),
    .io_lsu_0_valid(loadValid),
    .io_lsu_1_ready(1'd0),
    .io_lsu_2_ready(1'd0),
    .io_lsu_3_ready(1'd0),
    .io_lsuQueueCapacity(lsuSpace),
    .io_mlu_1_ready(1'd0),
    .io_mlu_2_ready(1'd0),
    .io_mlu_3_ready(1'd0),
    .io_dvu_0_ready(1'd0),
    .io_rvv_0_ready(1'd0),
    .io_rvv_1_ready(1'd0),
    .io_rvv_2_ready(1'd0),
    .io_rvv_3_ready(1'd0),
    .io_rvvState_valid(1'd0),
    .io_rvvState_bits_vstart(7'd0),
    .io_rvvState_bits_sew(3'd0),
    .io_rvvState_bits_lmul_orig(3'd0),
    .io_rvvState_bits_vill(1'd0),
    .io_rvvState_bits_altfmt(1'd0),
    .io_rvvState_bits_mtwiden(2'd0),
    .io_rvvIdle(1'd0),
    .io_rvvQueueCapacity(4'd0),
    .io_lsuFfLoadActive(1'd0),
    .io_mstatusMs(2'd0),
    .io_float_ready(1'd0),
    .io_csrFrm(3'd0),
    .io_retirement_buffer_nSpace(space),
    .io_retirement_buffer_empty(1'b1),
    .io_retirement_buffer_trap_pending(trap),
    .io_single_step(1'd0)
  );

  task check_prefix;
    input [3:0] expected;
    begin
      #2;
      if (accepted !== expected)
        $fatal(1,"PC slots expected %b got %b for %h %h",expected,accepted,first,second);
    end
  endtask

  initial begin
    space = 16;
    lsuSpace = 4;
    trap = 0;
    lsuReady = 1;
    first = 32'h00100093;    // addi x1,x0,1
    second = 32'h00200113;   // addi x2,x0,2
    #1 clock = 1;
    #1 clock = 0;
    reset = 0;
    check_prefix(4'b1111);
    second = 32'h00208113;   // addi x2,x1,2，读前一路刚写的 x1
    check_prefix(4'b0001);
    second = 32'h00200093;   // addi x1,x0,2，写同一个目的
    check_prefix(4'b0001);
    second = 32'h00200113;
    space = 2;
    check_prefix(4'b0011);
    space = 0;
    check_prefix(4'b0000);
    space = 16;
    trap = 1;
    check_prefix(4'b0000);
    trap = 0;
    first = 32'h00002083;    // lw x1,0(x0)
    lsuReady = 0;
    check_prefix(4'b0000);
    if (loadValid !== 1) $fatal(1,"load valid must survive backpressure");
    lsuReady = 1;
    lsuSpace = 0;
    check_prefix(4'b0000);
    if (loadValid !== 0) $fatal(1,"queue full");
    lsuSpace = 4;
    check_prefix(4'b1111);
    $display("PASS dispatch prefix, RAW, WAW, ROB space, trap and LSU stalls");
    $finish;
  end
endmodule
