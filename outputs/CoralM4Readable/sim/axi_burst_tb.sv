// WRAP 四拍越过 64 字节边界。先让第二个 ID 完成，再核验第一个 ID 的错误累积。
module axi_burst_tb;
  reg clock = 0, reset = 1;
  reg aw = 0, w = 0, b_ready = 0, a_ready = 0, d = 0, err = 0;
  reg [5:0] id = 6'd7, source = 0;
  reg [7:0] len = 3;
  reg [31:0] addr = 32'h1030;
  reg [15:0] mask = 16'h00ff;
  wire aw_ready, w_ready, b, a, d_ready;
  wire [31:0] tl_addr;
  wire [5:0] tl_id, b_id;
  wire [2:0] opcode;
  wire [1:0] resp;
  wire [15:0] tl_mask;

  AxiWrite2TLUL dut (
    .clock(clock), .reset(reset),
    .io_axiWrite_addr_valid(aw), .io_axiWrite_addr_ready(aw_ready),
    .io_axiWrite_addr_bits_addr(addr), .io_axiWrite_addr_bits_id(id),
    .io_axiWrite_addr_bits_size(3'd4), .io_axiWrite_addr_bits_len(len),
    .io_axiWrite_addr_bits_prot(3'd0), .io_axiWrite_addr_bits_burst(2'd2),
    .io_axiWrite_addr_bits_lock(1'b0), .io_axiWrite_addr_bits_cache(4'd0),
    .io_axiWrite_addr_bits_qos(4'd0), .io_axiWrite_addr_bits_region(4'd0),
    .io_axiWrite_data_ready(w_ready), .io_axiWrite_data_valid(w),
    .io_axiWrite_data_bits_data(128'h1234), .io_axiWrite_data_bits_strb(mask),
    .io_axiWrite_resp_ready(b_ready), .io_axiWrite_resp_valid(b),
    .io_axiWrite_resp_bits_id(b_id), .io_axiWrite_resp_bits_resp(resp),
    .io_tl_a_ready(a_ready), .io_tl_a_valid(a), .io_tl_a_bits_address(tl_addr),
    .io_tl_a_bits_source(tl_id), .io_tl_a_bits_opcode(opcode), .io_tl_a_bits_mask(tl_mask),
    .io_tl_d_valid(d), .io_tl_d_ready(d_ready),
    .io_tl_d_bits_source(source), .io_tl_d_bits_error(err)
  );

  task tick;
    begin
      #2 clock = 1;
      #2 clock = 0;
      #2;
    end
  endtask

  task beat(input [31:0] expected);
    begin
      #1;
      if ({a,w_ready,tl_id,tl_addr,tl_mask} !== {2'b11,id,expected,mask})
        $fatal(1,"Bad write beat at %h, expected %h",tl_addr,expected);
      if (opcode !== (mask == 16'hffff ? 3'd0 : 3'd1)) $fatal(1,"Bad mask opcode");
      tick;
    end
  endtask

  initial begin
    tick;
    reset = 0;
    aw = 1;
    w = 1;
    tick;
    if (aw_ready !== 0 || w_ready !== 0) $fatal(1,"Request advanced during stall");
    a_ready = 1;
    beat(32'h1030);
    aw = 0;
    mask = 16'hffff;
    beat(32'h1000);
    beat(32'h1010);
    beat(32'h1020);
    if (aw_ready !== 0) $fatal(1,"Reused an outstanding ID");
    id = 9;
    len = 0;
    aw = 1;
    addr = 32'h2000;
    beat(32'h2000);
    aw = 0;
    w = 0;
    source = 7;
    d = 1;
    err = 1;
    #1;
    if (b !== 0 || d_ready !== 1) $fatal(1,"Premature write response");
    tick;
    err = 0;
    source = 9;
    b_ready = 1;
    #1;
    if ({b,b_id,resp} !== {1'b1,6'd9,2'b00}) $fatal(1,"ID 9 inherited error");
    tick;
    source = 7;
    b_ready = 0;
    repeat (2) begin
      #1;
      if (b !== 0 || d_ready !== 1) $fatal(1,"Intermediate beat blocked");
      tick;
    end
    repeat (2) begin
      if ({b,b_id,resp,d_ready} !== {1'b1,6'd7,2'b10,1'b0})
        $fatal(1,"Last response lost accumulated error");
      tick;
    end
    b_ready = 1;
    tick;
    d = 0;
    id = 7;
    w = 1; aw = 1;
    #1;
    if (aw_ready !== 1) $fatal(1,"ID 7 was not released");
    $display("PASS AXI WRAP, partial writes, ID isolation, response stalls and error accumulation");
    $finish;
  end
endmodule
