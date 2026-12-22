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
  input          io_aclk_i,  // 输入 aclk
                 io_aresetn_i,  // 输入 复位
  output         io_axi_slave_write_addr_ready_o,  // 输出 AXI 总线 slave 写 地址 就绪
  input          io_axi_slave_write_addr_valid_i,  // 输入 AXI 总线 slave 写 地址 有效
  input  [31:0]  io_axi_slave_write_addr_bits_addr_i,  // 输入 AXI 总线 slave 写 地址 位域 地址
  input  [2:0]   io_axi_slave_write_addr_bits_prot_i,  // 输入 AXI 总线 slave 写 地址 位域 保护属性
  input  [5:0]   io_axi_slave_write_addr_bits_id_i,  // 输入 AXI 总线 slave 写 地址 位域 编号
  input  [7:0]   io_axi_slave_write_addr_bits_len_i,  // 输入 AXI 总线 slave 写 地址 位域 长度
  input  [2:0]   io_axi_slave_write_addr_bits_size_i,  // 输入 AXI 总线 slave 写 地址 位域 长度
  input  [1:0]   io_axi_slave_write_addr_bits_burst_i,  // 输入 AXI 总线 slave 写 地址 位域 突发类型
  input          io_axi_slave_write_addr_bits_lock_i,  // 输入 AXI 总线 slave 写 地址 位域 锁定
  input  [3:0]   io_axi_slave_write_addr_bits_cache_i,  // 输入 AXI 总线 slave 写 地址 位域 缓存属性
                 io_axi_slave_write_addr_bits_qos_i,  // 输入 AXI 总线 slave 写 地址 位域 服务质量
                 io_axi_slave_write_addr_bits_region_i,  // 输入 AXI 总线 slave 写 地址 位域 区域
  output         io_axi_slave_write_data_ready_o,  // 输出 AXI 总线 slave 写 数据 就绪
  input          io_axi_slave_write_data_valid_i,  // 输入 AXI 总线 slave 写 数据 有效
  input  [127:0] io_axi_slave_write_data_bits_data_i,  // 输入 AXI 总线 slave 写 数据 位域 数据
  input          io_axi_slave_write_data_bits_last_i,  // 输入 AXI 总线 slave 写 数据 位域 末拍
  input  [15:0]  io_axi_slave_write_data_bits_strb_i,  // 输入 AXI 总线 slave 写 数据 位域 字节选通
  input          io_axi_slave_write_resp_ready_i,  // 输入 AXI 总线 slave 写 响应 就绪
  output         io_axi_slave_write_resp_valid_o,  // 输出 AXI 总线 slave 写 响应 有效
  output [5:0]   io_axi_slave_write_resp_bits_id_o,  // 输出 AXI 总线 slave 写 响应 位域 编号
  output [1:0]   io_axi_slave_write_resp_bits_resp_o,  // 输出 AXI 总线 slave 写 响应 位域 响应
  output         io_axi_slave_read_addr_ready_o,  // 输出 AXI 总线 slave 读 地址 就绪
  input          io_axi_slave_read_addr_valid_i,  // 输入 AXI 总线 slave 读 地址 有效
  input  [31:0]  io_axi_slave_read_addr_bits_addr_i,  // 输入 AXI 总线 slave 读 地址 位域 地址
  input  [2:0]   io_axi_slave_read_addr_bits_prot_i,  // 输入 AXI 总线 slave 读 地址 位域 保护属性
  input  [5:0]   io_axi_slave_read_addr_bits_id_i,  // 输入 AXI 总线 slave 读 地址 位域 编号
  input  [7:0]   io_axi_slave_read_addr_bits_len_i,  // 输入 AXI 总线 slave 读 地址 位域 长度
  input  [2:0]   io_axi_slave_read_addr_bits_size_i,  // 输入 AXI 总线 slave 读 地址 位域 长度
  input  [1:0]   io_axi_slave_read_addr_bits_burst_i,  // 输入 AXI 总线 slave 读 地址 位域 突发类型
  input          io_axi_slave_read_addr_bits_lock_i,  // 输入 AXI 总线 slave 读 地址 位域 锁定
  input  [3:0]   io_axi_slave_read_addr_bits_cache_i,  // 输入 AXI 总线 slave 读 地址 位域 缓存属性
                 io_axi_slave_read_addr_bits_qos_i,  // 输入 AXI 总线 slave 读 地址 位域 服务质量
                 io_axi_slave_read_addr_bits_region_i,  // 输入 AXI 总线 slave 读 地址 位域 区域
  input          io_axi_slave_read_data_ready_i,  // 输入 AXI 总线 slave 读 数据 就绪
  output         io_axi_slave_read_data_valid_o,  // 输出 AXI 总线 slave 读 数据 有效
  output [127:0] io_axi_slave_read_data_bits_data_o,  // 输出 AXI 总线 slave 读 数据 位域 数据
  output [5:0]   io_axi_slave_read_data_bits_id_o,  // 输出 AXI 总线 slave 读 数据 位域 编号
  output [1:0]   io_axi_slave_read_data_bits_resp_o,  // 输出 AXI 总线 slave 读 数据 位域 响应
  output         io_axi_slave_read_data_bits_last_o,  // 输出 AXI 总线 slave 读 数据 位域 末拍
  input          io_axi_master_write_addr_ready_i,  // 输入 AXI 总线 写 地址 就绪
  output         io_axi_master_write_addr_valid_o,  // 输出 AXI 总线 写 地址 有效
  output [31:0]  io_axi_master_write_addr_bits_addr_o,  // 输出 AXI 总线 写 地址 位域 地址
  output [2:0]   io_axi_master_write_addr_bits_prot_o,  // 输出 AXI 总线 写 地址 位域 保护属性
  output [5:0]   io_axi_master_write_addr_bits_id_o,  // 输出 AXI 总线 写 地址 位域 编号
  output [7:0]   io_axi_master_write_addr_bits_len_o,  // 输出 AXI 总线 写 地址 位域 长度
  output [2:0]   io_axi_master_write_addr_bits_size_o,  // 输出 AXI 总线 写 地址 位域 长度
  output [1:0]   io_axi_master_write_addr_bits_burst_o,  // 输出 AXI 总线 写 地址 位域 突发类型
  output         io_axi_master_write_addr_bits_lock_o,  // 输出 AXI 总线 写 地址 位域 锁定
  output [3:0]   io_axi_master_write_addr_bits_cache_o,  // 输出 AXI 总线 写 地址 位域 缓存属性
                 io_axi_master_write_addr_bits_qos_o,  // 输出 AXI 总线 写 地址 位域 服务质量
                 io_axi_master_write_addr_bits_region_o,  // 输出 AXI 总线 写 地址 位域 区域
  input          io_axi_master_write_data_ready_i,  // 输入 AXI 总线 写 数据 就绪
  output         io_axi_master_write_data_valid_o,  // 输出 AXI 总线 写 数据 有效
  output [127:0] io_axi_master_write_data_bits_data_o,  // 输出 AXI 总线 写 数据 位域 数据
  output         io_axi_master_write_data_bits_last_o,  // 输出 AXI 总线 写 数据 位域 末拍
  output [15:0]  io_axi_master_write_data_bits_strb_o,  // 输出 AXI 总线 写 数据 位域 字节选通
  output         io_axi_master_write_resp_ready_o,  // 输出 AXI 总线 写 响应 就绪
  input          io_axi_master_write_resp_valid_i,  // 输入 AXI 总线 写 响应 有效
  input  [5:0]   io_axi_master_write_resp_bits_id_i,  // 输入 AXI 总线 写 响应 位域 编号
  input  [1:0]   io_axi_master_write_resp_bits_resp_i,  // 输入 AXI 总线 写 响应 位域 响应
  input          io_axi_master_read_addr_ready_i,  // 输入 AXI 总线 读 地址 就绪
  output         io_axi_master_read_addr_valid_o,  // 输出 AXI 总线 读 地址 有效
  output [31:0]  io_axi_master_read_addr_bits_addr_o,  // 输出 AXI 总线 读 地址 位域 地址
  output [2:0]   io_axi_master_read_addr_bits_prot_o,  // 输出 AXI 总线 读 地址 位域 保护属性
  output [5:0]   io_axi_master_read_addr_bits_id_o,  // 输出 AXI 总线 读 地址 位域 编号
  output [7:0]   io_axi_master_read_addr_bits_len_o,  // 输出 AXI 总线 读 地址 位域 长度
  output [2:0]   io_axi_master_read_addr_bits_size_o,  // 输出 AXI 总线 读 地址 位域 长度
  output [1:0]   io_axi_master_read_addr_bits_burst_o,  // 输出 AXI 总线 读 地址 位域 突发类型
  output         io_axi_master_read_addr_bits_lock_o,  // 输出 AXI 总线 读 地址 位域 锁定
  output [3:0]   io_axi_master_read_addr_bits_cache_o,  // 输出 AXI 总线 读 地址 位域 缓存属性
                 io_axi_master_read_addr_bits_qos_o,  // 输出 AXI 总线 读 地址 位域 服务质量
                 io_axi_master_read_addr_bits_region_o,  // 输出 AXI 总线 读 地址 位域 区域
  output         io_axi_master_read_data_ready_o,  // 输出 AXI 总线 读 数据 就绪
  input          io_axi_master_read_data_valid_i,  // 输入 AXI 总线 读 数据 有效
  input  [127:0] io_axi_master_read_data_bits_data_i,  // 输入 AXI 总线 读 数据 位域 数据
  input  [5:0]   io_axi_master_read_data_bits_id_i,  // 输入 AXI 总线 读 数据 位域 编号
  input  [1:0]   io_axi_master_read_data_bits_resp_i,  // 输入 AXI 总线 读 数据 位域 响应
  input          io_axi_master_read_data_bits_last_i,  // 输入 AXI 总线 读 数据 位域 末拍
  output         io_halted_o,  // 输出 halted
                 io_fault_o,  // 输出 fault
                 io_wfi_o,  // 输出 wfi
  input          io_irq_i,  // 输入 中断
  input  [31:0]  io_boot_addr_i,  // 输入 boot 地址
  input          io_timer_irq_i,  // 输入 timer 中断
                 io_software_irq_i,  // 输入 中断
  output         io_dm_req_ready_o,  // 输出 调试模块 请求 就绪
  input          io_dm_req_valid_i,  // 输入 调试模块 请求 有效
  input  [31:0]  io_dm_req_bits_address_i,  // 输入 调试模块 请求 位域 地址
                 io_dm_req_bits_data_i,  // 输入 调试模块 请求 位域 数据
  input  [1:0]   io_dm_req_bits_op_i,  // 输入 调试模块 请求 位域 操作码
  input          io_dm_rsp_ready_i,  // 输入 调试模块 rsp 就绪
  output         io_dm_rsp_valid_o,  // 输出 调试模块 rsp 有效
  output [31:0]  io_dm_rsp_bits_data_o,  // 输出 调试模块 rsp 位域 数据
  output [1:0]   io_dm_rsp_bits_op_o,  // 输出 调试模块 rsp 位域 操作码
  input          io_te_i  // 输入 测试使能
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
    .control_to_host_o (control_to_host),
    .host_to_control_i (host_to_control),
    .core_to_control_i (core_to_control),
    .debug_to_control_i (debug_to_control),
    .control_to_core_o (control_to_core),
    .control_to_debug_o (control_to_debug),
    .control_to_fabric_o (control_to_fabric),
    .debug_mode_i (debug_mode),
    .halt_request_i (halt_request),
    .bus_clk_o (bus_clk),
    .axi_open_o (axi_open),
    .global_reset_o (global_reset),
    .io_aclk_i (io_aclk_i),
    .io_aresetn_i (io_aresetn_i),
    .io_halted_o (io_halted_o),
    .io_fault_o (io_fault_o),
    .io_wfi_o (io_wfi_o),
    .io_irq_i (io_irq_i),
    .io_boot_addr_i (io_boot_addr_i),
    .io_timer_irq_i (io_timer_irq_i),
    .io_software_irq_i (io_software_irq_i),
    .io_te_i (io_te_i)
  );

  // 02   调试 · 轮询外部与 CSR 请求，单项队列记录响应归属
  M4Debug debug (
    .fabric_to_debug_i (fabric_to_debug),
    .core_to_debug_i (core_to_debug),
    .debug_to_control_o (debug_to_control),
    .debug_to_core_o (debug_to_core),
    .debug_to_fabric_o (debug_to_fabric),
    .control_to_debug_i (control_to_debug),
    .debug_mode_i (debug_mode),
    .halt_request_o (halt_request),
    .bus_clk_i (bus_clk),
    .global_reset_i (global_reset),
    .io_dm_req_ready_o (io_dm_req_ready_o),
    .io_dm_req_valid_i (io_dm_req_valid_i),
    .io_dm_req_bits_address_i (io_dm_req_bits_address_i),
    .io_dm_req_bits_data_i (io_dm_req_bits_data_i),
    .io_dm_req_bits_op_i (io_dm_req_bits_op_i),
    .io_dm_rsp_ready_i (io_dm_rsp_ready_i),
    .io_dm_rsp_valid_o (io_dm_rsp_valid_o),
    .io_dm_rsp_bits_data_o (io_dm_rsp_bits_data_o),
    .io_dm_rsp_bits_op_o (io_dm_rsp_bits_op_o)
  );

  // 03   执行 · 取指与访存走两座独立的桥，标量核向向量核派发运算
  M4Core core (
    .fabric_to_core_i (fabric_to_core),
    .core_to_control_o (core_to_control),
    .core_to_debug_o (core_to_debug),
    .core_to_fabric_o (core_to_fabric),
    .debug_to_core_i (debug_to_core),
    .control_to_core_i (control_to_core),
    .debug_mode_o (debug_mode),
    .halt_request_i (halt_request),
    .io_aresetn_i (io_aresetn_i),
    .io_te_i (io_te_i)
  );

  // 04   入站 AXI · 读写独立译码，出口依次为 ITCM、DTCM、CSR
  M4Host host (
    .control_to_host_i (control_to_host),
    .host_to_memory_o (host_to_memory),
    .host_to_control_o (host_to_control),
    .memory_to_host_i (memory_to_host),
    .bus_clk_i (bus_clk),
    .axi_open_i (axi_open),
    .global_reset_i (global_reset),
    .io_axi_slave_write_addr_ready_o (io_axi_slave_write_addr_ready_o),
    .io_axi_slave_write_addr_valid_i (io_axi_slave_write_addr_valid_i),
    .io_axi_slave_write_addr_bits_addr_i (io_axi_slave_write_addr_bits_addr_i),
    .io_axi_slave_write_addr_bits_prot_i (io_axi_slave_write_addr_bits_prot_i),
    .io_axi_slave_write_addr_bits_id_i (io_axi_slave_write_addr_bits_id_i),
    .io_axi_slave_write_addr_bits_len_i (io_axi_slave_write_addr_bits_len_i),
    .io_axi_slave_write_addr_bits_size_i (io_axi_slave_write_addr_bits_size_i),
    .io_axi_slave_write_addr_bits_burst_i (io_axi_slave_write_addr_bits_burst_i),
    .io_axi_slave_write_addr_bits_lock_i (io_axi_slave_write_addr_bits_lock_i),
    .io_axi_slave_write_addr_bits_cache_i (io_axi_slave_write_addr_bits_cache_i),
    .io_axi_slave_write_addr_bits_qos_i (io_axi_slave_write_addr_bits_qos_i),
    .io_axi_slave_write_addr_bits_region_i (io_axi_slave_write_addr_bits_region_i),
    .io_axi_slave_write_data_ready_o (io_axi_slave_write_data_ready_o),
    .io_axi_slave_write_data_valid_i (io_axi_slave_write_data_valid_i),
    .io_axi_slave_write_data_bits_data_i (io_axi_slave_write_data_bits_data_i),
    .io_axi_slave_write_data_bits_strb_i (io_axi_slave_write_data_bits_strb_i),
    .io_axi_slave_write_resp_ready_i (io_axi_slave_write_resp_ready_i),
    .io_axi_slave_write_resp_valid_o (io_axi_slave_write_resp_valid_o),
    .io_axi_slave_write_resp_bits_id_o (io_axi_slave_write_resp_bits_id_o),
    .io_axi_slave_write_resp_bits_resp_o (io_axi_slave_write_resp_bits_resp_o),
    .io_axi_slave_read_addr_ready_o (io_axi_slave_read_addr_ready_o),
    .io_axi_slave_read_addr_valid_i (io_axi_slave_read_addr_valid_i),
    .io_axi_slave_read_addr_bits_addr_i (io_axi_slave_read_addr_bits_addr_i),
    .io_axi_slave_read_addr_bits_prot_i (io_axi_slave_read_addr_bits_prot_i),
    .io_axi_slave_read_addr_bits_id_i (io_axi_slave_read_addr_bits_id_i),
    .io_axi_slave_read_addr_bits_len_i (io_axi_slave_read_addr_bits_len_i),
    .io_axi_slave_read_addr_bits_size_i (io_axi_slave_read_addr_bits_size_i),
    .io_axi_slave_read_addr_bits_burst_i (io_axi_slave_read_addr_bits_burst_i),
    .io_axi_slave_read_addr_bits_lock_i (io_axi_slave_read_addr_bits_lock_i),
    .io_axi_slave_read_addr_bits_cache_i (io_axi_slave_read_addr_bits_cache_i),
    .io_axi_slave_read_addr_bits_qos_i (io_axi_slave_read_addr_bits_qos_i),
    .io_axi_slave_read_addr_bits_region_i (io_axi_slave_read_addr_bits_region_i),
    .io_axi_slave_read_data_ready_i (io_axi_slave_read_data_ready_i),
    .io_axi_slave_read_data_valid_o (io_axi_slave_read_data_valid_o),
    .io_axi_slave_read_data_bits_data_o (io_axi_slave_read_data_bits_data_o),
    .io_axi_slave_read_data_bits_id_o (io_axi_slave_read_data_bits_id_o),
    .io_axi_slave_read_data_bits_resp_o (io_axi_slave_read_data_bits_resp_o),
    .io_axi_slave_read_data_bits_last_o (io_axi_slave_read_data_bits_last_o)
  );

  // 05   片上互连 · 取指、LSU 和调试三路独立译码
  M4Fabric fabric (
    .external_to_fabric_i (external_to_fabric),
    .fabric_to_debug_o (fabric_to_debug),
    .fabric_to_memory_o (fabric_to_memory),
    .fabric_to_external_o (fabric_to_external),
    .fabric_to_core_o (fabric_to_core),
    .memory_to_fabric_i (memory_to_fabric),
    .core_to_fabric_i (core_to_fabric),
    .debug_to_fabric_i (debug_to_fabric),
    .control_to_fabric_i (control_to_fabric),
    .bus_clk_i (bus_clk),
    .global_reset_i (global_reset)
  );

  // 06   片内存储 · 指令 8 KiB，数据 32 KiB，按来源仲裁
  M4Memory memory (
    .fabric_to_memory_i (fabric_to_memory),
    .host_to_memory_i (host_to_memory),
    .memory_to_host_o (memory_to_host),
    .memory_to_fabric_o (memory_to_fabric),
    .bus_clk_i (bus_clk),
    .global_reset_i (global_reset)
  );

  // 07   出站 AXI · LSU、调试和取指共用主口，source 标识返回路径
  M4External external (
    .external_to_fabric_o (external_to_fabric),
    .fabric_to_external_i (fabric_to_external),
    .bus_clk_i (bus_clk),
    .axi_open_i (axi_open),
    .global_reset_i (global_reset),
    .io_axi_master_write_addr_ready_i (io_axi_master_write_addr_ready_i),
    .io_axi_master_write_addr_valid_o (io_axi_master_write_addr_valid_o),
    .io_axi_master_write_addr_bits_addr_o (io_axi_master_write_addr_bits_addr_o),
    .io_axi_master_write_addr_bits_prot_o (io_axi_master_write_addr_bits_prot_o),
    .io_axi_master_write_addr_bits_id_o (io_axi_master_write_addr_bits_id_o),
    .io_axi_master_write_addr_bits_len_o (io_axi_master_write_addr_bits_len_o),
    .io_axi_master_write_addr_bits_size_o (io_axi_master_write_addr_bits_size_o),
    .io_axi_master_write_addr_bits_burst_o (io_axi_master_write_addr_bits_burst_o),
    .io_axi_master_write_addr_bits_lock_o (io_axi_master_write_addr_bits_lock_o),
    .io_axi_master_write_addr_bits_cache_o (io_axi_master_write_addr_bits_cache_o),
    .io_axi_master_write_addr_bits_qos_o (io_axi_master_write_addr_bits_qos_o),
    .io_axi_master_write_addr_bits_region_o (io_axi_master_write_addr_bits_region_o),
    .io_axi_master_write_data_ready_i (io_axi_master_write_data_ready_i),
    .io_axi_master_write_data_valid_o (io_axi_master_write_data_valid_o),
    .io_axi_master_write_data_bits_data_o (io_axi_master_write_data_bits_data_o),
    .io_axi_master_write_data_bits_last_o (io_axi_master_write_data_bits_last_o),
    .io_axi_master_write_data_bits_strb_o (io_axi_master_write_data_bits_strb_o),
    .io_axi_master_write_resp_ready_o (io_axi_master_write_resp_ready_o),
    .io_axi_master_write_resp_valid_i (io_axi_master_write_resp_valid_i),
    .io_axi_master_write_resp_bits_id_i (io_axi_master_write_resp_bits_id_i),
    .io_axi_master_write_resp_bits_resp_i (io_axi_master_write_resp_bits_resp_i),
    .io_axi_master_read_addr_ready_i (io_axi_master_read_addr_ready_i),
    .io_axi_master_read_addr_valid_o (io_axi_master_read_addr_valid_o),
    .io_axi_master_read_addr_bits_addr_o (io_axi_master_read_addr_bits_addr_o),
    .io_axi_master_read_addr_bits_prot_o (io_axi_master_read_addr_bits_prot_o),
    .io_axi_master_read_addr_bits_id_o (io_axi_master_read_addr_bits_id_o),
    .io_axi_master_read_addr_bits_len_o (io_axi_master_read_addr_bits_len_o),
    .io_axi_master_read_addr_bits_size_o (io_axi_master_read_addr_bits_size_o),
    .io_axi_master_read_addr_bits_burst_o (io_axi_master_read_addr_bits_burst_o),
    .io_axi_master_read_addr_bits_lock_o (io_axi_master_read_addr_bits_lock_o),
    .io_axi_master_read_addr_bits_cache_o (io_axi_master_read_addr_bits_cache_o),
    .io_axi_master_read_addr_bits_qos_o (io_axi_master_read_addr_bits_qos_o),
    .io_axi_master_read_addr_bits_region_o (io_axi_master_read_addr_bits_region_o),
    .io_axi_master_read_data_ready_o (io_axi_master_read_data_ready_o),
    .io_axi_master_read_data_valid_i (io_axi_master_read_data_valid_i),
    .io_axi_master_read_data_bits_data_i (io_axi_master_read_data_bits_data_i),
    .io_axi_master_read_data_bits_id_i (io_axi_master_read_data_bits_id_i),
    .io_axi_master_read_data_bits_resp_i (io_axi_master_read_data_bits_resp_i)
  );
endmodule
`default_nettype wire
