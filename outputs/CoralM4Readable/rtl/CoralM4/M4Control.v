// 原始实现  hdl/chisel/src/coralnpu/CoreAxi.scala
// 直接子实例  RstSync ×1   ClockGate ×1   TlulArbiter_3 ×1   CoreTlulCSR ×1
// Derived from Google CoralNPU · Apache-2.0 · modified for hierarchical Verilog
// 01   时钟和复位 · 采样中断，控制内核休眠，CSR 决定启动地址
`default_nettype none
module M4Control(
    output wire [287:0]   control_to_host_o,  // 输出 控制 to host
    input wire [381:0]   host_to_control_i,  // 输入 host to 控制
    input wire [290:0]   core_to_control_i,  // 输入 core to 控制
    input wire [37:0]    debug_to_control_i,  // 输入 调试 to 控制
    output wire [36:0]    control_to_core_o,  // 输出 控制 to core
    output wire [69:0]    control_to_debug_o,  // 输出 控制 to 调试
    output wire [1:0]     control_to_fabric_o,  // 输出 控制 to
    input wire           debug_mode_i,  // 输入 调试 模式
    input wire           halt_request_i,  // 输入 halt 请求
    output wire           bus_clk_o,  // 输出 bus 时钟
    output reg           axi_open_o,  // 输出 AXI 总线 open
    output wire           global_reset_o,  // 输出 复位
    input wire           io_aclk_i,  // 输入 aclk
    input wire           io_aresetn_i,  // 输入 复位
    output wire           io_halted_o,  // 输出 halted
    output wire           io_fault_o,  // 输出 fault
    output wire           io_wfi_o,  // 输出 wfi
    input wire           io_irq_i,  // 输入 中断
    input wire [31:0]    io_boot_addr_i,  // 输入 boot 地址
    input wire           io_timer_irq_i,  // 输入 timer 中断
    input wire           io_software_irq_i,  // 输入 中断
    input wire           io_te_i  // 输入 测试使能
);
  wire           _csrArbiter_io_tl_h_0_a_ready;
  wire           _csrArbiter_io_tl_h_0_d_valid;
  wire [2:0]     _csrArbiter_io_tl_h_0_d_bits_opcode;
  wire [3:0]     _csrArbiter_io_tl_h_0_d_bits_size;
  wire [5:0]     _csrArbiter_io_tl_h_0_d_bits_source;
  wire [127:0]   _csrArbiter_io_tl_h_0_d_bits_data;
  wire           _csrArbiter_io_tl_h_0_d_bits_error;
  wire           _csrArbiter_io_tl_h_1_a_ready;
  wire           _csrArbiter_io_tl_h_1_d_valid;
  wire [2:0]     _csrArbiter_io_tl_h_1_d_bits_opcode;
  wire [3:0]     _csrArbiter_io_tl_h_1_d_bits_size;
  wire [5:0]     _csrArbiter_io_tl_h_1_d_bits_source;
  wire [127:0]   _csrArbiter_io_tl_h_1_d_bits_data;
  wire           _csrArbiter_io_tl_h_1_d_bits_error;
  wire           _csrArbiter_io_tl_d_a_valid;
  wire [2:0]     _csrArbiter_io_tl_d_a_bits_opcode;
  wire [3:0]     _csrArbiter_io_tl_d_a_bits_size;
  wire [6:0]     _csrArbiter_io_tl_d_a_bits_source;
  wire [31:0]    _csrArbiter_io_tl_d_a_bits_address;
  wire [15:0]    _csrArbiter_io_tl_d_a_bits_mask;
  wire [127:0]   _csrArbiter_io_tl_d_a_bits_data;
  wire           _csrArbiter_io_tl_d_d_ready;
  wire           _writeRouter_io_tl_d_2_a_valid;
  wire [2:0]     _writeRouter_io_tl_d_2_a_bits_opcode;
  wire [3:0]     _writeRouter_io_tl_d_2_a_bits_size;
  wire [5:0]     _writeRouter_io_tl_d_2_a_bits_source;
  wire [31:0]    _writeRouter_io_tl_d_2_a_bits_address;
  wire [15:0]    _writeRouter_io_tl_d_2_a_bits_mask;
  wire [127:0]   _writeRouter_io_tl_d_2_a_bits_data;
  wire           _writeRouter_io_tl_d_2_d_ready;
  wire           _readRouter_io_tl_d_2_a_valid;
  wire [2:0]     _readRouter_io_tl_d_2_a_bits_opcode;
  wire [3:0]     _readRouter_io_tl_d_2_a_bits_size;
  wire [5:0]     _readRouter_io_tl_d_2_a_bits_source;
  wire [31:0]    _readRouter_io_tl_d_2_a_bits_address;
  wire [15:0]    _readRouter_io_tl_d_2_a_bits_mask;
  wire [127:0]   _readRouter_io_tl_d_2_a_bits_data;
  wire           _readRouter_io_tl_d_2_d_ready;
  wire [31:0]    _core_io_csr_out_value_0;
  wire [31:0]    _core_io_csr_out_value_1;
  wire [31:0]    _core_io_csr_out_value_2;
  wire [31:0]    _core_io_csr_out_value_3;
  wire [31:0]    _core_io_csr_out_value_4;
  wire [31:0]    _core_io_csr_out_value_5;
  wire [31:0]    _core_io_csr_out_value_6;
  wire [31:0]    _core_io_csr_out_value_7;
  wire [31:0]    _core_io_csr_out_value_8;
  wire           _core_io_halted;
  wire           _core_io_fault;
  wire           _core_io_wfi;
  wire           _inflight_io_deq_bits;
  wire           _dmReqArbiter_io_in_1_ready;
  wire [31:0]    _dm_io_ext_rsp_bits_data;
  wire [1:0]     _dm_io_ext_rsp_bits_op;
  wire           _dm_io_ndmreset;
  wire           core_clk;
  wire           _csr_io_tl_a_ready;
  wire           _csr_io_tl_d_valid;
  wire [2:0]     _csr_io_tl_d_bits_opcode;
  wire [3:0]     _csr_io_tl_d_bits_size;
  wire [6:0]     _csr_io_tl_d_bits_source;
  wire [127:0]   _csr_io_tl_d_bits_data;
  wire           _csr_io_tl_d_bits_error;
  wire           _csr_io_reset;
  wire           _csr_io_cg;
  wire [31:0]    _csr_io_pcStart;
  wire           _csr_io_debug_req_valid;
  wire [31:0]    _csr_io_debug_req_bits_address;
  wire [31:0]    _csr_io_debug_req_bits_data;
  wire [1:0]     _csr_io_debug_req_bits_op;
  wire           _csr_io_debug_rsp_ready;
  wire           sync_reset_n;
  reg            dm_open;
  reg            irq_reg;
  reg            timer_irq_reg;
  reg            software_irq_reg;
  reg            was_debugging;
  wire           bridge_clk_en;
  wire           bridge_reset;
  wire           soft_reset_req;
  wire           run_core;
  wire           response_pending;

  // control → host，从高位到低位
  assign control_to_host_o = {
      _csrArbiter_io_tl_h_0_a_ready,
      _csrArbiter_io_tl_h_0_d_valid,
      _csrArbiter_io_tl_h_0_d_bits_opcode,
      _csrArbiter_io_tl_h_0_d_bits_size,
      _csrArbiter_io_tl_h_0_d_bits_source,
      _csrArbiter_io_tl_h_0_d_bits_data,
      _csrArbiter_io_tl_h_0_d_bits_error,
      _csrArbiter_io_tl_h_1_a_ready,
      _csrArbiter_io_tl_h_1_d_valid,
      _csrArbiter_io_tl_h_1_d_bits_opcode,
      _csrArbiter_io_tl_h_1_d_bits_size,
      _csrArbiter_io_tl_h_1_d_bits_source,
      _csrArbiter_io_tl_h_1_d_bits_data,
      _csrArbiter_io_tl_h_1_d_bits_error
  };

  // host → control，从高位到低位
  assign {
      _writeRouter_io_tl_d_2_a_valid,
      _writeRouter_io_tl_d_2_a_bits_opcode,
      _writeRouter_io_tl_d_2_a_bits_size,
      _writeRouter_io_tl_d_2_a_bits_source,
      _writeRouter_io_tl_d_2_a_bits_address,
      _writeRouter_io_tl_d_2_a_bits_mask,
      _writeRouter_io_tl_d_2_a_bits_data,
      _writeRouter_io_tl_d_2_d_ready,
      _readRouter_io_tl_d_2_a_valid,
      _readRouter_io_tl_d_2_a_bits_opcode,
      _readRouter_io_tl_d_2_a_bits_size,
      _readRouter_io_tl_d_2_a_bits_source,
      _readRouter_io_tl_d_2_a_bits_address,
      _readRouter_io_tl_d_2_a_bits_mask,
      _readRouter_io_tl_d_2_a_bits_data,
      _readRouter_io_tl_d_2_d_ready
  } = host_to_control_i;

  // core → control，从高位到低位
  assign {
      _core_io_csr_out_value_0,
      _core_io_csr_out_value_1,
      _core_io_csr_out_value_2,
      _core_io_csr_out_value_3,
      _core_io_csr_out_value_4,
      _core_io_csr_out_value_5,
      _core_io_csr_out_value_6,
      _core_io_csr_out_value_7,
      _core_io_csr_out_value_8,
      _core_io_halted,
      _core_io_fault,
      _core_io_wfi
  } = core_to_control_i;

  // debug → control，从高位到低位
  assign {
      _inflight_io_deq_bits,
      _dmReqArbiter_io_in_1_ready,
      _dm_io_ext_rsp_bits_data,
      _dm_io_ext_rsp_bits_op,
      _dm_io_ndmreset,
      response_pending
  } = debug_to_control_i;

  // control → core，从高位到低位
  assign control_to_core_o = {
      core_clk,
      _csr_io_pcStart,
      irq_reg,
      timer_irq_reg,
      software_irq_reg,
      soft_reset_req
  };

  // control → debug，从高位到低位
  assign control_to_debug_o = {
      _csr_io_debug_req_valid,
      _csr_io_debug_req_bits_address,
      _csr_io_debug_req_bits_data,
      _csr_io_debug_req_bits_op,
      _csr_io_debug_rsp_ready,
      dm_open,
      was_debugging
  };

  // control → fabric，从高位到低位
  assign control_to_fabric_o = {
      bridge_clk_en,
      bridge_reset
  };


  // rst_sync  |  低有效复位异步拉低
  RstSync rst_sync (
    .clk_i  (io_aclk_i),
    .rstn_i (io_aresetn_i),
    .clk_en_i (1'h1),
    .te_i     (io_te_i),
    .clk_o  (bus_clk_o),
    .rstn_o (sync_reset_n)
  );


  // cg  |  时钟低电平时锁存使能，高电平时保持，避免产生窄脉冲
  ClockGate cg (
    .clk_i  (bus_clk_o),
    .enable_i (run_core),
    .te_i     (io_te_i),
    .clk_o  (core_clk)
  );

  TlulArbiter_3 csrArbiter (
    .clock_i                    (bus_clk_o),
    .reset_i                    (global_reset_o),
    .io_tl_h_0_a_ready_o        (_csrArbiter_io_tl_h_0_a_ready),
    .io_tl_h_0_a_valid_i        (_readRouter_io_tl_d_2_a_valid),
    .io_tl_h_0_a_bits_opcode_i  (_readRouter_io_tl_d_2_a_bits_opcode),
    .io_tl_h_0_a_bits_size_i    (_readRouter_io_tl_d_2_a_bits_size),
    .io_tl_h_0_a_bits_source_i  (_readRouter_io_tl_d_2_a_bits_source),
    .io_tl_h_0_a_bits_address_i (_readRouter_io_tl_d_2_a_bits_address),
    .io_tl_h_0_a_bits_mask_i    (_readRouter_io_tl_d_2_a_bits_mask),
    .io_tl_h_0_a_bits_data_i    (_readRouter_io_tl_d_2_a_bits_data),
    .io_tl_h_0_d_ready_i        (_readRouter_io_tl_d_2_d_ready),
    .io_tl_h_0_d_valid_o        (_csrArbiter_io_tl_h_0_d_valid),
    .io_tl_h_0_d_bits_opcode_o  (_csrArbiter_io_tl_h_0_d_bits_opcode),
    .io_tl_h_0_d_bits_size_o    (_csrArbiter_io_tl_h_0_d_bits_size),
    .io_tl_h_0_d_bits_source_o  (_csrArbiter_io_tl_h_0_d_bits_source),
    .io_tl_h_0_d_bits_data_o    (_csrArbiter_io_tl_h_0_d_bits_data),
    .io_tl_h_0_d_bits_error_o   (_csrArbiter_io_tl_h_0_d_bits_error),
    .io_tl_h_1_a_ready_o        (_csrArbiter_io_tl_h_1_a_ready),
    .io_tl_h_1_a_valid_i        (_writeRouter_io_tl_d_2_a_valid),
    .io_tl_h_1_a_bits_opcode_i  (_writeRouter_io_tl_d_2_a_bits_opcode),
    .io_tl_h_1_a_bits_size_i    (_writeRouter_io_tl_d_2_a_bits_size),
    .io_tl_h_1_a_bits_source_i  (_writeRouter_io_tl_d_2_a_bits_source),
    .io_tl_h_1_a_bits_address_i (_writeRouter_io_tl_d_2_a_bits_address),
    .io_tl_h_1_a_bits_mask_i    (_writeRouter_io_tl_d_2_a_bits_mask),
    .io_tl_h_1_a_bits_data_i    (_writeRouter_io_tl_d_2_a_bits_data),
    .io_tl_h_1_d_ready_i        (_writeRouter_io_tl_d_2_d_ready),
    .io_tl_h_1_d_valid_o        (_csrArbiter_io_tl_h_1_d_valid),
    .io_tl_h_1_d_bits_opcode_o  (_csrArbiter_io_tl_h_1_d_bits_opcode),
    .io_tl_h_1_d_bits_size_o    (_csrArbiter_io_tl_h_1_d_bits_size),
    .io_tl_h_1_d_bits_source_o  (_csrArbiter_io_tl_h_1_d_bits_source),
    .io_tl_h_1_d_bits_data_o    (_csrArbiter_io_tl_h_1_d_bits_data),
    .io_tl_h_1_d_bits_error_o   (_csrArbiter_io_tl_h_1_d_bits_error),
    .io_tl_d_a_ready_i          (_csr_io_tl_a_ready),
    .io_tl_d_a_valid_o          (_csrArbiter_io_tl_d_a_valid),
    .io_tl_d_a_bits_opcode_o    (_csrArbiter_io_tl_d_a_bits_opcode),
    .io_tl_d_a_bits_size_o      (_csrArbiter_io_tl_d_a_bits_size),
    .io_tl_d_a_bits_source_o    (_csrArbiter_io_tl_d_a_bits_source),
    .io_tl_d_a_bits_address_o   (_csrArbiter_io_tl_d_a_bits_address),
    .io_tl_d_a_bits_mask_o      (_csrArbiter_io_tl_d_a_bits_mask),
    .io_tl_d_a_bits_data_o      (_csrArbiter_io_tl_d_a_bits_data),
    .io_tl_d_d_ready_o          (_csrArbiter_io_tl_d_d_ready),
    .io_tl_d_d_valid_i          (_csr_io_tl_d_valid),
    .io_tl_d_d_bits_opcode_i    (_csr_io_tl_d_bits_opcode),
    .io_tl_d_d_bits_size_i      (_csr_io_tl_d_bits_size),
    .io_tl_d_d_bits_source_i    (_csr_io_tl_d_bits_source),
    .io_tl_d_d_bits_data_i      (_csr_io_tl_d_bits_data),
    .io_tl_d_d_bits_error_i     (_csr_io_tl_d_bits_error)
  );

  CoreTlulCSR csr (
    .clock_i                     (bus_clk_o),
    .reset_i                     (global_reset_o),
    .io_tl_a_ready_o             (_csr_io_tl_a_ready),
    .io_tl_a_valid_i             (_csrArbiter_io_tl_d_a_valid),
    .io_tl_a_bits_opcode_i       (_csrArbiter_io_tl_d_a_bits_opcode),
    .io_tl_a_bits_size_i         (_csrArbiter_io_tl_d_a_bits_size),
    .io_tl_a_bits_source_i       (_csrArbiter_io_tl_d_a_bits_source),
    .io_tl_a_bits_address_i      (_csrArbiter_io_tl_d_a_bits_address[11:0]),
    .io_tl_a_bits_mask_i         (_csrArbiter_io_tl_d_a_bits_mask),
    .io_tl_a_bits_data_i         (_csrArbiter_io_tl_d_a_bits_data),
    .io_tl_d_ready_i             (_csrArbiter_io_tl_d_d_ready),
    .io_tl_d_valid_o             (_csr_io_tl_d_valid),
    .io_tl_d_bits_opcode_o       (_csr_io_tl_d_bits_opcode),
    .io_tl_d_bits_size_o         (_csr_io_tl_d_bits_size),
    .io_tl_d_bits_source_o       (_csr_io_tl_d_bits_source),
    .io_tl_d_bits_data_o         (_csr_io_tl_d_bits_data),
    .io_tl_d_bits_error_o        (_csr_io_tl_d_bits_error),
    .io_reset_o                  (_csr_io_reset),
    .io_cg_o                     (_csr_io_cg),
    .io_pcStart_o                (_csr_io_pcStart),
    .io_bootAddr_i               (io_boot_addr_i),
    .io_halted_i                 (_core_io_halted),
    .io_fault_i                  (_core_io_fault),
    .io_coralnpu_csr_value_0_i   (_core_io_csr_out_value_0),
    .io_coralnpu_csr_value_1_i   (_core_io_csr_out_value_1),
    .io_coralnpu_csr_value_2_i   (_core_io_csr_out_value_2),
    .io_coralnpu_csr_value_3_i   (_core_io_csr_out_value_3),
    .io_coralnpu_csr_value_4_i   (_core_io_csr_out_value_4),
    .io_coralnpu_csr_value_5_i   (_core_io_csr_out_value_5),
    .io_coralnpu_csr_value_6_i   (_core_io_csr_out_value_6),
    .io_coralnpu_csr_value_7_i   (_core_io_csr_out_value_7),
    .io_coralnpu_csr_value_8_i   (_core_io_csr_out_value_8),
    .io_debug_req_ready_i        (_dmReqArbiter_io_in_1_ready & dm_open),
    .io_debug_req_valid_o        (_csr_io_debug_req_valid),
    .io_debug_req_bits_address_o (_csr_io_debug_req_bits_address),
    .io_debug_req_bits_data_o    (_csr_io_debug_req_bits_data),
    .io_debug_req_bits_op_o      (_csr_io_debug_req_bits_op),
    .io_debug_rsp_ready_o        (_csr_io_debug_rsp_ready),
    .io_debug_rsp_valid_i        (response_pending & _inflight_io_deq_bits),
    .io_debug_rsp_bits_data_i    (_dm_io_ext_rsp_bits_data),
    .io_debug_rsp_bits_op_i      (_dm_io_ext_rsp_bits_op)
  );

  // 测试时使用外部复位。系统域运行时，计算域可独立软复位。
  assign global_reset_o = ~(io_te_i ? io_aresetn_i : sync_reset_n);
  assign soft_reset_req = _csr_io_reset | _dm_io_ndmreset;
  assign bridge_reset = ~io_te_i & soft_reset_req;

  // 门控只作用于内核。任意中断或调试暂停请求都能唤醒它。
  assign run_core = irq_reg | timer_irq_reg | software_irq_reg
                         | (~_csr_io_cg & ~_core_io_wfi) | halt_request_i;
  assign bridge_clk_en = run_core | io_te_i;

  always @(posedge bus_clk_o or posedge global_reset_o)
    if (global_reset_o) dm_open <= 1'b0;
    else dm_open <= 1'h1;

  always @(posedge bus_clk_o or posedge global_reset_o)
    if (global_reset_o) irq_reg <= 1'b0;
    else irq_reg <= io_irq_i;

  always @(posedge bus_clk_o or posedge global_reset_o)
    if (global_reset_o) timer_irq_reg <= 1'b0;
    else timer_irq_reg <= io_timer_irq_i;

  always @(posedge bus_clk_o or posedge global_reset_o)
    if (global_reset_o) software_irq_reg <= 1'b0;
    else software_irq_reg <= io_software_irq_i;

  always @(posedge bus_clk_o or posedge global_reset_o)
    if (global_reset_o) was_debugging <= 1'b0;
    else was_debugging <= debug_mode_i;

  always @(posedge bus_clk_o or posedge global_reset_o)
    if (global_reset_o) axi_open_o <= 1'b0;
    else axi_open_o <= 1'h1;

  assign io_halted_o = _core_io_halted;
  assign io_fault_o = _core_io_fault;
  assign io_wfi_o = _core_io_wfi;
endmodule
`default_nettype wire
