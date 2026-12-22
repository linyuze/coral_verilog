// Derived from Google CoralNPU · Apache-2.0 · modified for hierarchical Verilog
// Coral M4   |   RV32 + RVV128 + Zvt   |   AXI 128 bit
//
//   AXI slave --> host -------+----> memory (ITCM / DTCM)
//                             |         ^
//                             v         |
//   DMI -------> debug <--> control     |
//                  |           |        |
//                  |           v        |
//                  +------> core ----> fabric ----> external --> AXI master
//                  +--------------------^
//
//   control 管理时钟、复位、启动和中断。core 内部的 score 驱动 RVV 与矩阵单元。
//   a_to_b 是从 a 到 b 的信号集合，反向握手走 b_to_a。分组不增加延迟。
//   各模块文件顶部解开输入总线，并按相同位序拼接返回信号。
//   子系统顺序   1 控制   2 调试   3 内核   4 主机入口   5 路由   6 存储   7 外部出口
`default_nettype none
module CoralM4(
  input          io_aclk,
                 io_aresetn,
  output         io_axi_slave_write_addr_ready,
  input          io_axi_slave_write_addr_valid,
  input  [31:0]  io_axi_slave_write_addr_bits_addr,
  input  [2:0]   io_axi_slave_write_addr_bits_prot,
  input  [5:0]   io_axi_slave_write_addr_bits_id,
  input  [7:0]   io_axi_slave_write_addr_bits_len,
  input  [2:0]   io_axi_slave_write_addr_bits_size,
  input  [1:0]   io_axi_slave_write_addr_bits_burst,
  input          io_axi_slave_write_addr_bits_lock,
  input  [3:0]   io_axi_slave_write_addr_bits_cache,
                 io_axi_slave_write_addr_bits_qos,
                 io_axi_slave_write_addr_bits_region,
  output         io_axi_slave_write_data_ready,
  input          io_axi_slave_write_data_valid,
  input  [127:0] io_axi_slave_write_data_bits_data,
  input          io_axi_slave_write_data_bits_last,
  input  [15:0]  io_axi_slave_write_data_bits_strb,
  input          io_axi_slave_write_resp_ready,
  output         io_axi_slave_write_resp_valid,
  output [5:0]   io_axi_slave_write_resp_bits_id,
  output [1:0]   io_axi_slave_write_resp_bits_resp,
  output         io_axi_slave_read_addr_ready,
  input          io_axi_slave_read_addr_valid,
  input  [31:0]  io_axi_slave_read_addr_bits_addr,
  input  [2:0]   io_axi_slave_read_addr_bits_prot,
  input  [5:0]   io_axi_slave_read_addr_bits_id,
  input  [7:0]   io_axi_slave_read_addr_bits_len,
  input  [2:0]   io_axi_slave_read_addr_bits_size,
  input  [1:0]   io_axi_slave_read_addr_bits_burst,
  input          io_axi_slave_read_addr_bits_lock,
  input  [3:0]   io_axi_slave_read_addr_bits_cache,
                 io_axi_slave_read_addr_bits_qos,
                 io_axi_slave_read_addr_bits_region,
  input          io_axi_slave_read_data_ready,
  output         io_axi_slave_read_data_valid,
  output [127:0] io_axi_slave_read_data_bits_data,
  output [5:0]   io_axi_slave_read_data_bits_id,
  output [1:0]   io_axi_slave_read_data_bits_resp,
  output         io_axi_slave_read_data_bits_last,
  input          io_axi_master_write_addr_ready,
  output         io_axi_master_write_addr_valid,
  output [31:0]  io_axi_master_write_addr_bits_addr,
  output [2:0]   io_axi_master_write_addr_bits_prot,
  output [5:0]   io_axi_master_write_addr_bits_id,
  output [7:0]   io_axi_master_write_addr_bits_len,
  output [2:0]   io_axi_master_write_addr_bits_size,
  output [1:0]   io_axi_master_write_addr_bits_burst,
  output         io_axi_master_write_addr_bits_lock,
  output [3:0]   io_axi_master_write_addr_bits_cache,
                 io_axi_master_write_addr_bits_qos,
                 io_axi_master_write_addr_bits_region,
  input          io_axi_master_write_data_ready,
  output         io_axi_master_write_data_valid,
  output [127:0] io_axi_master_write_data_bits_data,
  output         io_axi_master_write_data_bits_last,
  output [15:0]  io_axi_master_write_data_bits_strb,
  output         io_axi_master_write_resp_ready,
  input          io_axi_master_write_resp_valid,
  input  [5:0]   io_axi_master_write_resp_bits_id,
  input  [1:0]   io_axi_master_write_resp_bits_resp,
  input          io_axi_master_read_addr_ready,
  output         io_axi_master_read_addr_valid,
  output [31:0]  io_axi_master_read_addr_bits_addr,
  output [2:0]   io_axi_master_read_addr_bits_prot,
  output [5:0]   io_axi_master_read_addr_bits_id,
  output [7:0]   io_axi_master_read_addr_bits_len,
  output [2:0]   io_axi_master_read_addr_bits_size,
  output [1:0]   io_axi_master_read_addr_bits_burst,
  output         io_axi_master_read_addr_bits_lock,
  output [3:0]   io_axi_master_read_addr_bits_cache,
                 io_axi_master_read_addr_bits_qos,
                 io_axi_master_read_addr_bits_region,
  output         io_axi_master_read_data_ready,
  input          io_axi_master_read_data_valid,
  input  [127:0] io_axi_master_read_data_bits_data,
  input  [5:0]   io_axi_master_read_data_bits_id,
  input  [1:0]   io_axi_master_read_data_bits_resp,
  input          io_axi_master_read_data_bits_last,
  output         io_halted,
                 io_fault,
                 io_wfi,
  input          io_irq,
  input  [31:0]  io_boot_addr,
  input          io_timer_irq,
                 io_software_irq,
  output         io_dm_req_ready,
  input          io_dm_req_valid,
  input  [31:0]  io_dm_req_bits_address,
                 io_dm_req_bits_data,
  input  [1:0]   io_dm_req_bits_op,
  input          io_dm_rsp_ready,
  output         io_dm_rsp_valid,
  output [31:0]  io_dm_rsp_bits_data,
  output [1:0]   io_dm_rsp_bits_op,
  input          io_te
);

  wire [443:0]   external_to_fabric;
  wire [147:0]   fabric_to_debug;
  wire [803:0]   fabric_to_memory;
  wire [424:0]   fabric_to_external;
  wire [273:0]   fabric_to_core;
  wire [287:0]   control_to_host;
  wire [763:0]   host_to_memory;
  wire [381:0]   host_to_control;
  wire [591:0]   memory_to_host;
  wire [739:0]   memory_to_fabric;
  wire [290:0]   core_to_control;
  wire [97:0]    core_to_debug;
  wire [228:0]   core_to_fabric;
  wire [37:0]    debug_to_control;
  wire [144:0]   debug_to_core;
  wire [193:0]   debug_to_fabric;
  wire [36:0]    control_to_core;
  wire [69:0]    control_to_debug;
  wire [1:0]     control_to_fabric;

  wire           debug_mode;
  wire           halt_request;
  wire           bus_clk;
  wire           axi_open;
  wire           global_reset;

  // 01   时钟和复位 · 采样中断，控制内核休眠，CSR 决定启动地址
  M4Control control (
    .control_to_host (control_to_host),
    .host_to_control (host_to_control),
    .core_to_control (core_to_control),
    .debug_to_control (debug_to_control),
    .control_to_core (control_to_core),
    .control_to_debug (control_to_debug),
    .control_to_fabric (control_to_fabric),
    .debug_mode (debug_mode),
    .halt_request (halt_request),
    .bus_clk (bus_clk),
    .axi_open (axi_open),
    .global_reset (global_reset),
    .io_aclk (io_aclk),
    .io_aresetn (io_aresetn),
    .io_halted (io_halted),
    .io_fault (io_fault),
    .io_wfi (io_wfi),
    .io_irq (io_irq),
    .io_boot_addr (io_boot_addr),
    .io_timer_irq (io_timer_irq),
    .io_software_irq (io_software_irq),
    .io_te (io_te)
  );

  // 02   调试 · 轮询外部与 CSR 请求，单项队列记录响应归属
  M4Debug debug (
    .fabric_to_debug (fabric_to_debug),
    .core_to_debug (core_to_debug),
    .debug_to_control (debug_to_control),
    .debug_to_core (debug_to_core),
    .debug_to_fabric (debug_to_fabric),
    .control_to_debug (control_to_debug),
    .debug_mode (debug_mode),
    .halt_request (halt_request),
    .bus_clk (bus_clk),
    .global_reset (global_reset),
    .io_dm_req_ready (io_dm_req_ready),
    .io_dm_req_valid (io_dm_req_valid),
    .io_dm_req_bits_address (io_dm_req_bits_address),
    .io_dm_req_bits_data (io_dm_req_bits_data),
    .io_dm_req_bits_op (io_dm_req_bits_op),
    .io_dm_rsp_ready (io_dm_rsp_ready),
    .io_dm_rsp_valid (io_dm_rsp_valid),
    .io_dm_rsp_bits_data (io_dm_rsp_bits_data),
    .io_dm_rsp_bits_op (io_dm_rsp_bits_op)
  );

  // 03   执行 · 取指与访存走两座独立的桥，标量核向向量核派发运算
  M4Core core (
    .fabric_to_core (fabric_to_core),
    .core_to_control (core_to_control),
    .core_to_debug (core_to_debug),
    .core_to_fabric (core_to_fabric),
    .debug_to_core (debug_to_core),
    .control_to_core (control_to_core),
    .debug_mode (debug_mode),
    .halt_request (halt_request),
    .io_aresetn (io_aresetn),
    .io_te (io_te)
  );

  // 04   入站 AXI · 读写独立译码，出口依次为 ITCM、DTCM、CSR
  M4Host host (
    .control_to_host (control_to_host),
    .host_to_memory (host_to_memory),
    .host_to_control (host_to_control),
    .memory_to_host (memory_to_host),
    .bus_clk (bus_clk),
    .axi_open (axi_open),
    .global_reset (global_reset),
    .io_axi_slave_write_addr_ready (io_axi_slave_write_addr_ready),
    .io_axi_slave_write_addr_valid (io_axi_slave_write_addr_valid),
    .io_axi_slave_write_addr_bits_addr (io_axi_slave_write_addr_bits_addr),
    .io_axi_slave_write_addr_bits_prot (io_axi_slave_write_addr_bits_prot),
    .io_axi_slave_write_addr_bits_id (io_axi_slave_write_addr_bits_id),
    .io_axi_slave_write_addr_bits_len (io_axi_slave_write_addr_bits_len),
    .io_axi_slave_write_addr_bits_size (io_axi_slave_write_addr_bits_size),
    .io_axi_slave_write_addr_bits_burst (io_axi_slave_write_addr_bits_burst),
    .io_axi_slave_write_addr_bits_lock (io_axi_slave_write_addr_bits_lock),
    .io_axi_slave_write_addr_bits_cache (io_axi_slave_write_addr_bits_cache),
    .io_axi_slave_write_addr_bits_qos (io_axi_slave_write_addr_bits_qos),
    .io_axi_slave_write_addr_bits_region (io_axi_slave_write_addr_bits_region),
    .io_axi_slave_write_data_ready (io_axi_slave_write_data_ready),
    .io_axi_slave_write_data_valid (io_axi_slave_write_data_valid),
    .io_axi_slave_write_data_bits_data (io_axi_slave_write_data_bits_data),
    .io_axi_slave_write_data_bits_strb (io_axi_slave_write_data_bits_strb),
    .io_axi_slave_write_resp_ready (io_axi_slave_write_resp_ready),
    .io_axi_slave_write_resp_valid (io_axi_slave_write_resp_valid),
    .io_axi_slave_write_resp_bits_id (io_axi_slave_write_resp_bits_id),
    .io_axi_slave_write_resp_bits_resp (io_axi_slave_write_resp_bits_resp),
    .io_axi_slave_read_addr_ready (io_axi_slave_read_addr_ready),
    .io_axi_slave_read_addr_valid (io_axi_slave_read_addr_valid),
    .io_axi_slave_read_addr_bits_addr (io_axi_slave_read_addr_bits_addr),
    .io_axi_slave_read_addr_bits_prot (io_axi_slave_read_addr_bits_prot),
    .io_axi_slave_read_addr_bits_id (io_axi_slave_read_addr_bits_id),
    .io_axi_slave_read_addr_bits_len (io_axi_slave_read_addr_bits_len),
    .io_axi_slave_read_addr_bits_size (io_axi_slave_read_addr_bits_size),
    .io_axi_slave_read_addr_bits_burst (io_axi_slave_read_addr_bits_burst),
    .io_axi_slave_read_addr_bits_lock (io_axi_slave_read_addr_bits_lock),
    .io_axi_slave_read_addr_bits_cache (io_axi_slave_read_addr_bits_cache),
    .io_axi_slave_read_addr_bits_qos (io_axi_slave_read_addr_bits_qos),
    .io_axi_slave_read_addr_bits_region (io_axi_slave_read_addr_bits_region),
    .io_axi_slave_read_data_ready (io_axi_slave_read_data_ready),
    .io_axi_slave_read_data_valid (io_axi_slave_read_data_valid),
    .io_axi_slave_read_data_bits_data (io_axi_slave_read_data_bits_data),
    .io_axi_slave_read_data_bits_id (io_axi_slave_read_data_bits_id),
    .io_axi_slave_read_data_bits_resp (io_axi_slave_read_data_bits_resp),
    .io_axi_slave_read_data_bits_last (io_axi_slave_read_data_bits_last)
  );

  // 05   片上互连 · 取指、LSU 和调试三路独立译码
  M4Fabric fabric (
    .external_to_fabric (external_to_fabric),
    .fabric_to_debug (fabric_to_debug),
    .fabric_to_memory (fabric_to_memory),
    .fabric_to_external (fabric_to_external),
    .fabric_to_core (fabric_to_core),
    .memory_to_fabric (memory_to_fabric),
    .core_to_fabric (core_to_fabric),
    .debug_to_fabric (debug_to_fabric),
    .control_to_fabric (control_to_fabric),
    .bus_clk (bus_clk),
    .global_reset (global_reset)
  );

  // 06   片内存储 · 指令 8 KiB，数据 32 KiB，按来源仲裁
  M4Memory memory (
    .fabric_to_memory (fabric_to_memory),
    .host_to_memory (host_to_memory),
    .memory_to_host (memory_to_host),
    .memory_to_fabric (memory_to_fabric),
    .bus_clk (bus_clk),
    .global_reset (global_reset)
  );

  // 07   出站 AXI · LSU、调试和取指共用主口，source 标识返回路径
  M4External external (
    .external_to_fabric (external_to_fabric),
    .fabric_to_external (fabric_to_external),
    .bus_clk (bus_clk),
    .axi_open (axi_open),
    .global_reset (global_reset),
    .io_axi_master_write_addr_ready (io_axi_master_write_addr_ready),
    .io_axi_master_write_addr_valid (io_axi_master_write_addr_valid),
    .io_axi_master_write_addr_bits_addr (io_axi_master_write_addr_bits_addr),
    .io_axi_master_write_addr_bits_prot (io_axi_master_write_addr_bits_prot),
    .io_axi_master_write_addr_bits_id (io_axi_master_write_addr_bits_id),
    .io_axi_master_write_addr_bits_len (io_axi_master_write_addr_bits_len),
    .io_axi_master_write_addr_bits_size (io_axi_master_write_addr_bits_size),
    .io_axi_master_write_addr_bits_burst (io_axi_master_write_addr_bits_burst),
    .io_axi_master_write_addr_bits_lock (io_axi_master_write_addr_bits_lock),
    .io_axi_master_write_addr_bits_cache (io_axi_master_write_addr_bits_cache),
    .io_axi_master_write_addr_bits_qos (io_axi_master_write_addr_bits_qos),
    .io_axi_master_write_addr_bits_region (io_axi_master_write_addr_bits_region),
    .io_axi_master_write_data_ready (io_axi_master_write_data_ready),
    .io_axi_master_write_data_valid (io_axi_master_write_data_valid),
    .io_axi_master_write_data_bits_data (io_axi_master_write_data_bits_data),
    .io_axi_master_write_data_bits_last (io_axi_master_write_data_bits_last),
    .io_axi_master_write_data_bits_strb (io_axi_master_write_data_bits_strb),
    .io_axi_master_write_resp_ready (io_axi_master_write_resp_ready),
    .io_axi_master_write_resp_valid (io_axi_master_write_resp_valid),
    .io_axi_master_write_resp_bits_id (io_axi_master_write_resp_bits_id),
    .io_axi_master_write_resp_bits_resp (io_axi_master_write_resp_bits_resp),
    .io_axi_master_read_addr_ready (io_axi_master_read_addr_ready),
    .io_axi_master_read_addr_valid (io_axi_master_read_addr_valid),
    .io_axi_master_read_addr_bits_addr (io_axi_master_read_addr_bits_addr),
    .io_axi_master_read_addr_bits_prot (io_axi_master_read_addr_bits_prot),
    .io_axi_master_read_addr_bits_id (io_axi_master_read_addr_bits_id),
    .io_axi_master_read_addr_bits_len (io_axi_master_read_addr_bits_len),
    .io_axi_master_read_addr_bits_size (io_axi_master_read_addr_bits_size),
    .io_axi_master_read_addr_bits_burst (io_axi_master_read_addr_bits_burst),
    .io_axi_master_read_addr_bits_lock (io_axi_master_read_addr_bits_lock),
    .io_axi_master_read_addr_bits_cache (io_axi_master_read_addr_bits_cache),
    .io_axi_master_read_addr_bits_qos (io_axi_master_read_addr_bits_qos),
    .io_axi_master_read_addr_bits_region (io_axi_master_read_addr_bits_region),
    .io_axi_master_read_data_ready (io_axi_master_read_data_ready),
    .io_axi_master_read_data_valid (io_axi_master_read_data_valid),
    .io_axi_master_read_data_bits_data (io_axi_master_read_data_bits_data),
    .io_axi_master_read_data_bits_id (io_axi_master_read_data_bits_id),
    .io_axi_master_read_data_bits_resp (io_axi_master_read_data_bits_resp)
  );
endmodule
`default_nettype wire
