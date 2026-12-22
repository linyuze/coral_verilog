// Copyright 2026 Google LLC
// SPDX-License-Identifier: Apache-2.0
// 改写自 CoreAxi.scala | RV32 · 四发射 · RVV 128 · 无 DMA
//
//  请求从左向右流动，返回数据沿原路逆行。方括号对应 links/ 下的接线文件。
//
//  AXI slave ──[host]────┬──► [memory] ITCM / DTCM ◄──┐
//                       └──► [control] CSR            │
//                               │                     │
//  DM 请求 ─────[debug]◄─────────┘                     │
//                  │                                  │
//                  ├──► [compute] ──取指──► [fetch] ────┤ ITCM
//                  │       └───────访存──┐             │
//                  └───调试访存──────────► [data] ───────┘
//                                         └──► [external] ──► AXI master
//
//  [clock] 总线域持续运行。计算域可休眠，IRQ 或调试暂停请求会唤醒它。
`default_nettype none
module RvvCoreMiniAxi (
  `include "links/ports.vh"
);
  `include "links/nets.vh"

  // 01 复位与唤醒 | 测试模式直接采用引脚复位，跳过同步释放。
  wire global_reset = ~(io_te ? io_aresetn : sync_reset_n);
  wire soft_reset_req = _csr_io_reset | _dm_io_ndmreset;
  wire bridge_reset = soft_reset_req & ~io_te;

  reg irq_reg, timer_irq_reg, software_irq_reg;
  wire wake_irq = irq_reg | timer_irq_reg | software_irq_reg;
  wire run_core = wake_irq | _dm_io_haltreq_0 | (~_csr_io_cg & ~_core_io_wfi);
  wire bridge_clk_en = run_core | io_te;

  // 02 调试返回 | 一次只允许一笔在途。来源位与响应同时出队。
  reg was_debugging;
  wire response_pending = _dm_io_ext_rsp_valid & _inflight_io_deq_valid;
  assign dm_io_ext_rsp_ready = _inflight_io_deq_valid &
      (_inflight_io_deq_bits ? _csr_io_debug_rsp_ready : io_dm_rsp_ready);

  // 03 总线域寄存器 | 先接收中断，再驱动门控。退出调试的下降沿产生 resumeack。
  reg axi_open, dm_open;
  `include "links/registers.vh"

  // 04 实例地图 | 每个文件直接实例化原设计模块，不增加时钟周期。
  `include "links/clock.vh"     // RstSync → ClockGate
  `include "links/control.vh"   // CSR 仲裁 → 启动地址、复位、时钟控制
  `include "links/debug.vh"     // 请求仲裁 → 来源队列 + DebugModule
  `include "links/compute.vh"   // RvvCoreMini → SCore → Mlu
  `include "links/fetch.vh"     // 取指桥 → ITCM
  `include "links/data.vh"      // LSU 桥与调试端各自译码
  `include "links/host.vh"      // AXI 从端 → 读写转换 → 两套路由
  `include "links/memory.vh"    // BankedItcm + BankedDtcm
  `include "links/external.vh"  // ExtArbiter → TLUL2Axi
  `include "links/outputs.vh"   // AXI 握手、内核状态、调试响应
endmodule
`default_nettype wire
