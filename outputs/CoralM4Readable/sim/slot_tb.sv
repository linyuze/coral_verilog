// 单独检查访存槽。跨行访问先返回第二行，确认不会在首行到达前写回。
module slot_tb;
  reg           clock_i = 0;
  reg           reset_i = 0;
  wire          io_uop_ready_o;
  reg           io_uop_valid_i = 0;
  reg           io_uop_bits_store_i = 0;
  reg [4:0]     io_uop_bits_rd_i = 0;
  reg [4:0]     io_uop_bits_op_i = 0;
  reg [31:0]    io_uop_bits_pc_i = 0;
  reg [31:0]    io_uop_bits_addr_i = 0;
  reg [31:0]    io_uop_bits_data_i = 0;
  reg [2:0]     io_uop_bits_elemWidth_i = 0;
  reg [2:0]     io_uop_bits_sew_i = 0;
  reg [2:0]     io_uop_bits_emul_data_i = 0;
  reg [2:0]     io_uop_bits_emul_data_orig_i = 0;
  reg [2:0]     io_uop_bits_nfields_i = 0;
  reg           io_uop_bits_strict_i = 0;
  reg           io_uop_bits_masked_i = 0;
  reg           io_uop_bits_faultOnlyFirst_i = 0;
  reg [7:0]     io_uop_bits_startCell_i = 0;
  reg [7:0]     io_uop_bits_endCell_i = 0;
  reg [7:0]     io_uop_bits_unreachableCell_i = 0;
  reg           io_uop_bits_initAsConstStride_i = 0;
  reg [5:0]     io_uop_bits_bytesPerSegment_i = 0;
  reg           io_vectorData_valid_i = 0;
  reg           io_vectorData_bits_idx_valid_i = 0;
  reg [127:0]   io_vectorData_bits_idx_bits_data_i = 0;
  reg           io_vectorData_bits_vregfile_valid_i = 0;
  reg [127:0]   io_vectorData_bits_vregfile_bits_data_i = 0;
  reg           io_vectorData_bits_mask_valid_i = 0;
  reg [15:0]    io_vectorData_bits_mask_bits_i = 0;
  reg           io_busReq_ready_i = 0;
  wire          io_busReq_valid_o;
  wire [2:0]    io_busReq_bits_txid_o;
  wire [27:0]   io_busReq_bits_req_rowAddr_o;
  wire          io_busReq_bits_req_write_o;
  wire [127:0]  io_busReq_bits_req_wdata_o;
  wire [15:0]   io_busReq_bits_req_wmask_o;
  reg           io_busResp_valid_i = 0;
  reg [2:0]     io_busResp_bits_txid_i = 0;
  reg [127:0]   io_busResp_bits_rdata_i = 0;
  reg           io_busResp_bits_fault_i = 0;
  wire          io_intWriteback_valid_o;
  wire [4:0]    io_intWriteback_bits_addr_o;
  wire [31:0]   io_intWriteback_bits_data_o;
  reg           io_vectorWriteback_ready_i = 0;
  reg           io_vmeData_valid_i = 0;
  reg [127:0]   io_vmeData_bits_data_i = 0;
  reg           io_vmeWriteback_ready_i = 0;
  wire          io_active_o;
  wire          io_storeComplete_o;
  wire          io_fault_valid_o;
  wire [31:0]   io_fault_bits_addr_o;
  wire [31:0]   io_fault_bits_epc_o;
  LsuSuperSlot dut (.*);
  wire  io_vectorData_ready_o;
  wire [3:0] io_busReq_bits_req_offset_o;
  wire [4:0] io_busReq_bits_req_size_o;
  wire  io_floatWriteback_valid_o;
  wire [4:0] io_floatWriteback_bits_addr_o;
  wire [31:0] io_floatWriteback_bits_data_o;
  wire  io_vectorWriteback_valid_o;
  wire [4:0] io_vectorWriteback_bits_addr_o;
  wire [127:0] io_vectorWriteback_bits_data_o;
  wire  io_vectorWriteback_bits_last_o;
  wire [4:0] io_vectorWriteback_bits_ff_tail_index_o;
  wire  io_vmeData_ready_o;
  wire  io_vmeWriteback_valid_o;
  wire [127:0] io_vmeWriteback_bits_data_o;
  wire [31:0] io_pc_o;
  wire  io_fault_bits_write_o;
  wire  io_fault_bits_vstart_valid_o;
  wire [6:0] io_fault_bits_vstart_bits_o;
  wire  io_vlUpdate_valid_o;
  wire [7:0] io_vlUpdate_bits_o;
  wire  io_ffActive_o;

  reg [2:0] first, second;
  task tick;
    begin
      #2 clock_i = 1;
      #2 clock_i = 0;
      #2;
    end
  endtask

  task issue;
    input store;
    input [31:0] addr;
    begin
      if (io_uop_ready_o !== 1) $fatal(1,"slot busy");
      io_uop_bits_op_i = store ? 7 : 2;
      io_uop_bits_store_i = store;
      io_uop_bits_pc_i = 32'h180;
      io_uop_bits_rd_i = 9;
      io_uop_bits_addr_i = addr;
      io_uop_bits_data_i = 32'h44332211;
      io_uop_bits_endCell_i = 4;
      io_uop_bits_unreachableCell_i = 4;
      io_uop_valid_i = 1;
      tick;
      io_uop_valid_i = 0;
    end
  endtask

  task accept_row;
    input [27:0] expected;
    input [15:0] mask;
    input [127:0] data;
    output [2:0] id;
    integer beat;
    begin
      id = io_busReq_bits_txid_o;
      for (beat=0; beat<3; beat=beat+1) begin
        if (io_busReq_valid_o !== 1 || io_busReq_bits_txid_o !== id ||
            io_busReq_bits_req_rowAddr_o !== expected ||
            io_busReq_bits_req_write_o !== io_uop_bits_store_i)
          $fatal(1,"request changed under stall, row %h",io_busReq_bits_req_rowAddr_o);
        if (io_uop_bits_store_i && (io_busReq_bits_req_wmask_o !== mask ||
            io_busReq_bits_req_wdata_o !== data)) $fatal(1,"store byte lanes");
        io_busReq_ready_i = beat == 2;
        tick;
      end
      io_busReq_ready_i = 0;
    end
  endtask

  task reply;
    input [2:0] id;
    input [127:0] data;
    begin
      io_busResp_valid_i = 1;
      io_busResp_bits_txid_i = id;
      io_busResp_bits_rdata_i = data;
      tick;
      io_busResp_valid_i = 0;
      #1;
    end
  endtask

  initial begin
    reset_i = 1;
    tick;
    reset_i = 0;
    issue(0,32'h100e);
    accept_row(28'h100,0,0,first);
    accept_row(28'h101,0,0,second);
    if (first === second) $fatal(1,"duplicate id");
    reply(second,128'h4433);
    if (io_intWriteback_valid_o !== 0) $fatal(1,"early writeback");
    reply(first,{16'h2211,112'b0});
    if (io_intWriteback_valid_o !== 1 || io_intWriteback_bits_addr_o !== 9 ||
        io_intWriteback_bits_data_o !== 32'h44332211) $fatal(1,"load assembly");
    tick;
    issue(1,32'h200e);
    accept_row(28'h200,16'hc000,{16'h2211,112'b0},first);
    accept_row(28'h201,16'h0003,128'h4433,second);
    reply(first,0);
    if (io_storeComplete_o !== 0) $fatal(1,"early store completion");
    io_busResp_valid_i = 1;
    io_busResp_bits_txid_i = second;
    #1;
    if (io_storeComplete_o !== 1) $fatal(1,"store completion");
    tick;
    io_busResp_valid_i = 0;
    issue(0,32'h3004);
    accept_row(28'h300,0,0,first);
    io_busResp_bits_txid_i = first;
    io_busResp_bits_fault_i = 1;
    io_busResp_valid_i = 1;
    #1;
    if (io_fault_valid_o !== 1 || io_fault_bits_epc_o !== 32'h180 ||
        io_fault_bits_addr_o !== 32'h3004) $fatal(1,"fault attribution");
    $display("PASS LSU split load/store, reversed replies, stalls and fault address");
    $finish;
  end
endmodule
