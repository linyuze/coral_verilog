// 两个读请求反序返回，先观察提交顺序，再观察清流水后的迟到响应。
module fetch_order_tb;
  reg clock = 0, reset = 1, flush = 0;
  reg issue = 0, txid = 0, response = 0, response_id = 0, consume = 0;
  reg [31:0] pc;
  reg [127:0] line;
  wire ready, valid, fault, release_valid, released;
  wire [31:0] commit_pc;
  wire [127:0] commit_line;

  FetchReorderBuffer dut(
    clock, reset, ready, issue, txid, pc,
    response, response_id, line, 1'b0,
    consume, valid, commit_pc, commit_line, fault,
    release_valid, released, flush
  );

  task tick;
    begin
      #2 clock = 1;
      #2 clock = 0;
      #2;
    end
  endtask

  task send_pair;
    begin
      issue = 1;
      txid = 0;
      pc = 32'h100;
      #1;
      if (ready !== 1) $fatal(1,"First request blocked");
      tick;
      txid = 1;
      pc = 32'h110;
      #1;
      if (ready !== 1) $fatal(1,"Second request blocked");
      tick;
      issue = 0;
      response = 1;
      response_id = 1;
      line = 128'hbb;
      tick;
      response = 0;
      #1;
      if (valid !== 0 || ready !== 0) $fatal(1,"Second request overtook head");
    end
  endtask

  initial begin
    tick;
    reset = 0;
    send_pair;
    response = 1;
    response_id = 0;
    line = 128'haa;
    tick;
    response = 0;
    #1;
    repeat (3) begin
      if ({valid,commit_pc,commit_line,fault} !== {1'b1,32'h100,128'haa,1'b0})
        $fatal(1,"Head changed during stall");
      tick;
    end
    consume = 1;
    #1;
    if ({release_valid,released} !== 2'b10) $fatal(1,"Expected id 0");
    tick;
    if ({valid,commit_pc,commit_line,release_valid,released} !==
        {1'b1,32'h110,128'hbb,2'b11}) $fatal(1,"Expected second line and id 1");
    tick;
    consume = 0;

    // 此时第二项已返回，第一项尚未到达。刷新只立即回收第二项。
    send_pair;
    flush = 1;
    #1;
    if ({release_valid,released} !== 2'b11) $fatal(1,"Expected discarded id 1");
    tick;
    flush = 0;
    response = 1;
    response_id = 0;
    #1;
    if ({valid,release_valid,released} !== 3'b010) $fatal(1,"Late response mishandled");
    tick;
    response = 0;
    #1;
    if ({valid,release_valid,ready} !== 3'b001) $fatal(1,"Queue did not drain");
    $display("PASS fetch ordering, backpressure, cancellation and late response");
    $finish;
  end
endmodule
