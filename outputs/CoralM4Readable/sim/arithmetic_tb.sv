module arithmetic_tb;
  reg clock = 0, reset = 1;
  reg issue_alu = 0, issue_div = 0, ready = 0;
  reg [5:0] op;
  reg [31:0] a, b, expected;
  wire [31:0] result_alu, result_div;
  wire [4:0] addr_alu, addr_div;
  wire valid_alu, valid_div, free_div;
  integer fd, kind, delay_cycles, status, tested = 0;

  Alu alu(clock, reset, issue_alu, 5'd11, op, 1'b1, a, 1'b1, b,
          valid_alu, addr_alu, result_alu);
  Dvu div_unit(clock, reset, free_div, issue_div, 5'd17, op[2:0], a, b,
               ready, valid_div, addr_div, result_div);

  task tick;
    begin
      #2 clock = 1;
      #2 clock = 0;
      #2;
    end
  endtask

  initial begin
    tick;
    reset = 0;
    fd = $fopen("work/arithmetic.hex", "r");
    if (!fd) $fatal(1,"Missing vectors");
    while (!$feof(fd)) begin
      status = $fscanf(fd,"%d %d %h %h %h",kind,op,a,b,expected);
      if (status == 5) begin
        if (kind == 0) begin
          issue_alu = 1;
          tick;
          issue_alu = 0;
          if ({valid_alu,addr_alu,result_alu} !== {1'b1,5'd11,expected})
            $fatal(1,"ALU op=%d a=%h b=%h got=%h expected=%h",op,a,b,result_alu,expected);
        end else begin
          if (free_div !== 1) $fatal(1,"Divider unexpectedly busy");
          issue_div = 1;
          tick;
          issue_div = 0;
          delay_cycles = 0;
          while (valid_div !== 1 && delay_cycles < 35) begin
            tick;
            delay_cycles = delay_cycles + 1;
          end
          // 写回端停顿两拍，目的编号与结果都必须保持。
          repeat (3) begin
            if ({valid_div,addr_div,result_div} !== {1'b1,5'd17,expected})
              $fatal(1,"DIV op=%d a=%h b=%h got=%h expected=%h",op,a,b,result_div,expected);
            tick;
          end
          ready = 1;
          tick;
          ready = 0;
        end
        tested = tested + 1;
      end
    end
    if (tested != 22264) $fatal(1,"Incorrect vector count");
    $display("PASS %0d arithmetic vectors including divide by zero and signed overflow", tested);
    $finish;
  end
endmodule
