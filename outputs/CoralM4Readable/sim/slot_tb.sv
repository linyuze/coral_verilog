// 单独检查访存槽。跨行访问先返回第二行，确认不会在首行到达前写回。
module slot_tb;
  reg           clock = 0;
  reg           reset = 0;
  wire          io_uop_ready;
  reg           io_uop_valid = 0;
  reg           io_uop_bits_store = 0;
  reg [4:0]     io_uop_bits_rd = 0;
  reg [4:0]     io_uop_bits_op = 0;
  reg [31:0]    io_uop_bits_pc = 0;
  reg [31:0]    io_uop_bits_addr = 0;
  reg [31:0]    io_uop_bits_data = 0;
  reg [2:0]     io_uop_bits_elemWidth = 0;
  reg [2:0]     io_uop_bits_sew = 0;
  reg [2:0]     io_uop_bits_emul_data = 0;
  reg [2:0]     io_uop_bits_emul_data_orig = 0;
  reg [2:0]     io_uop_bits_nfields = 0;
  reg           io_uop_bits_strict = 0;
  reg           io_uop_bits_masked = 0;
  reg           io_uop_bits_faultOnlyFirst = 0;
  reg [7:0]     io_uop_bits_startCell = 0;
  reg [7:0]     io_uop_bits_endCell = 0;
  reg [7:0]     io_uop_bits_unreachableCell = 0;
  reg           io_uop_bits_initAsConstStride = 0;
  reg [5:0]     io_uop_bits_bytesPerSegment = 0;
  reg           io_vectorData_valid = 0;
  reg           io_vectorData_bits_idx_valid = 0;
  reg [127:0]   io_vectorData_bits_idx_bits_data = 0;
  reg           io_vectorData_bits_vregfile_valid = 0;
  reg [127:0]   io_vectorData_bits_vregfile_bits_data = 0;
  reg           io_vectorData_bits_mask_valid = 0;
  reg [15:0]    io_vectorData_bits_mask_bits = 0;
  reg           io_busReq_ready = 0;
  wire          io_busReq_valid;
  wire [2:0]    io_busReq_bits_txid;
  wire [27:0]   io_busReq_bits_req_rowAddr;
  wire          io_busReq_bits_req_write;
  wire [127:0]  io_busReq_bits_req_wdata;
  wire [15:0]   io_busReq_bits_req_wmask;
  reg           io_busResp_valid = 0;
  reg [2:0]     io_busResp_bits_txid = 0;
  reg [127:0]   io_busResp_bits_rdata = 0;
  reg           io_busResp_bits_fault = 0;
  wire          io_intWriteback_valid;
  wire [4:0]    io_intWriteback_bits_addr;
  wire [31:0]   io_intWriteback_bits_data;
  reg           io_vectorWriteback_ready = 0;
  reg           io_vmeData_valid = 0;
  reg [127:0]   io_vmeData_bits_data = 0;
  reg           io_vmeWriteback_ready = 0;
  wire          io_active;
  wire          io_storeComplete;
  wire          io_fault_valid;
  wire [31:0]   io_fault_bits_addr;
  wire [31:0]   io_fault_bits_epc;
  LsuSuperSlot dut (.*);
  wire  io_vectorData_ready;
  wire [3:0] io_busReq_bits_req_offset;
  wire [4:0] io_busReq_bits_req_size;
  wire  io_floatWriteback_valid;
  wire [4:0] io_floatWriteback_bits_addr;
  wire [31:0] io_floatWriteback_bits_data;
  wire  io_vectorWriteback_valid;
  wire [4:0] io_vectorWriteback_bits_addr;
  wire [127:0] io_vectorWriteback_bits_data;
  wire  io_vectorWriteback_bits_last;
  wire [4:0] io_vectorWriteback_bits_ff_tail_index;
  wire  io_vmeData_ready;
  wire  io_vmeWriteback_valid;
  wire [127:0] io_vmeWriteback_bits_data;
  wire [31:0] io_pc;
  wire  io_fault_bits_write;
  wire  io_fault_bits_vstart_valid;
  wire [6:0] io_fault_bits_vstart_bits;
  wire  io_vlUpdate_valid;
  wire [7:0] io_vlUpdate_bits;
  wire  io_ffActive;

  reg [2:0] first, second;
  task tick;
    begin
      #2 clock = 1;
      #2 clock = 0;
      #2;
    end
  endtask

  task issue;
    input store;
    input [31:0] addr;
    begin
      if (io_uop_ready !== 1) $fatal(1,"slot busy");
      io_uop_bits_op = store ? 7 : 2;
      io_uop_bits_store = store;
      io_uop_bits_pc = 32'h180;
      io_uop_bits_rd = 9;
      io_uop_bits_addr = addr;
      io_uop_bits_data = 32'h44332211;
      io_uop_bits_endCell = 4;
      io_uop_bits_unreachableCell = 4;
      io_uop_valid = 1;
      tick;
      io_uop_valid = 0;
    end
  endtask

  task accept_row;
    input [27:0] expected;
    input [15:0] mask;
    input [127:0] data;
    output [2:0] id;
    integer beat;
    begin
      id = io_busReq_bits_txid;
      for (beat=0; beat<3; beat=beat+1) begin
        if (io_busReq_valid !== 1 || io_busReq_bits_txid !== id ||
            io_busReq_bits_req_rowAddr !== expected ||
            io_busReq_bits_req_write !== io_uop_bits_store)
          $fatal(1,"request changed under stall, row %h",io_busReq_bits_req_rowAddr);
        if (io_uop_bits_store && (io_busReq_bits_req_wmask !== mask ||
            io_busReq_bits_req_wdata !== data)) $fatal(1,"store byte lanes");
        io_busReq_ready = beat == 2;
        tick;
      end
      io_busReq_ready = 0;
    end
  endtask

  task reply;
    input [2:0] id;
    input [127:0] data;
    begin
      io_busResp_valid = 1;
      io_busResp_bits_txid = id;
      io_busResp_bits_rdata = data;
      tick;
      io_busResp_valid = 0;
      #1;
    end
  endtask

  initial begin
    reset = 1;
    tick;
    reset = 0;
    issue(0,32'h100e);
    accept_row(28'h100,0,0,first);
    accept_row(28'h101,0,0,second);
    if (first === second) $fatal(1,"duplicate id");
    reply(second,128'h4433);
    if (io_intWriteback_valid !== 0) $fatal(1,"early writeback");
    reply(first,{16'h2211,112'b0});
    if (io_intWriteback_valid !== 1 || io_intWriteback_bits_addr !== 9 ||
        io_intWriteback_bits_data !== 32'h44332211) $fatal(1,"load assembly");
    tick;
    issue(1,32'h200e);
    accept_row(28'h200,16'hc000,{16'h2211,112'b0},first);
    accept_row(28'h201,16'h0003,128'h4433,second);
    reply(first,0);
    if (io_storeComplete !== 0) $fatal(1,"early store completion");
    io_busResp_valid = 1;
    io_busResp_bits_txid = second;
    #1;
    if (io_storeComplete !== 1) $fatal(1,"store completion");
    tick;
    io_busResp_valid = 0;
    issue(0,32'h3004);
    accept_row(28'h300,0,0,first);
    io_busResp_bits_txid = first;
    io_busResp_bits_fault = 1;
    io_busResp_valid = 1;
    #1;
    if (io_fault_valid !== 1 || io_fault_bits_epc !== 32'h180 ||
        io_fault_bits_addr !== 32'h3004) $fatal(1,"fault attribution");
    $display("PASS LSU split load/store, reversed replies, stalls and fault address");
    $finish;
  end
endmodule
