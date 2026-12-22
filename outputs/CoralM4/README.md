# Coral M4 · 分层 Verilog

先打开 [离线导航](index.html)，点 **core → score → mlu** 看标量乘法。点 **rvv_backend → vme** 看矩阵计算。导航内嵌源码快照，点击实例进入下一级，点击上一级可回到调用处所在模块。源文件以 [rtl/CoralM4.v](rtl/CoralM4.v) 为唯一设计入口。

## 设计范围

依据本机 coralnpu 仓库 a53eaab1 的 M4 golden DUT（VmeCoreMiniVerificationAxi）组织。边界包含主机 AXI 从口、外部 AXI 主口、调试、时钟复位、CSR、ITCM、DTCM、标量、浮点、RVV 和 Zvt。外接内存和 AXI 主机由系统提供。FPGA 评估板的引脚、DDR 控制器、ISP 和其他外设在该边界之外。

| 配置项 | 本版配置 |
| --- | --- |
| 指令与向量 | RV32，4 个发射通道，VLEN 128，Zvt 矩阵扩展 |
| 数值类型 | 浮点、向量 BF16、矩阵 INT8 / INT16 / BF16 / FP32 |
| 片内存储 | 8 KiB ITCM，32 KiB DTCM，128 位数据、16 位字节使能 |
| 主机通路 | 128 位 AXI，外部 AXI 取指开启，DMA 关闭 |
| 时钟和复位 | io_aclk，低有效 io_aresetn，功能模式 io_te 置零 |

参考参数见 [原始配置](reports/VVmeCoreMiniVerificationAxi_parameters.h)。顶层改名为 CoralM4，保留原功能引脚，省去原验证专用 io_debug_* 观测输出。外部调试请求和响应 io_dm_* 仍可用。测试模式在标量核内部保留 RVVI 只读探针。

## 第一层 · 七个实例

| 实例 | 从这里进入 | 追踪重点 |
| --- | --- | --- |
| control | [时钟、复位、CSR](rtl/system/M4Control.v) | bus_clk 持续运行，core_clk 受门控，IRQ 和调试请求可以唤醒内核 |
| debug | [调试](rtl/system/M4Debug.v) | DMI 与 CSR 共享请求队列，响应按来源位返回 |
| core | [计算核心](rtl/core/M4Core.v) | score 和 rvvCore 通过指令、访存和完成信息交互 |
| host | [主机入口](rtl/system/M4Host.v) | AXI 读写分别转换并译码 |
| fabric | [片上路由](rtl/system/M4Fabric.v) | 取指、数据、调试各走独立路由 |
| memory | [片内存储](rtl/system/M4Memory.v) | 两组存储体仲裁各自的请求 |
| external | [片外出口](rtl/system/M4External.v) | 合并三路请求，按来源分发返回数据 |

每根 a_to_b 总线只沿一个方向传输。发送方的 assign 拼接顺序与接收方的拆包顺序相同。总线只负责布线，没有新增寄存器。TL-UL 的 A 通道发送请求，D 通道返回响应。每个通道在 valid 和 ready 同时为高时传输。

| 路由器 | 出口 0 | 出口 1 | 出口 2 |
| --- | --- | --- | --- |
| 主机读写 | ITCM | DTCM | CSR |
| 取指 | ITCM | 外部 | 无 |
| LSU | DTCM | ITCM 只读 | 外部 |
| 调试访存 | ITCM | DTCM | 外部 |

## 第二层及以下 · 三条阅读路线

1. **标量**　[SCore](rtl/core/scalar/SCore.v) → [取指](rtl/core/scalar/UncachedFetch.v) → [发射](rtl/core/scalar/DispatchV2.v) → [乘法器](rtl/core/scalar/Mlu.v) → [提交](rtl/core/scalar/RetirementBuffer.v)。通道号在 S1 锁存，S2 使用前一拍选中的通道取操作数，S3 选择结果高低半字。两组寄存器之间允许每拍进入一条新指令。
2. **向量**　[适配层](rtl/core/vector/RvvCoreShim.v) → [端口打包](rtl/core/vector/RvvCoreWrapper.v) → [向量核心](rtl/core/vector/RvvCore_AE56B.v) → [后端](rtl/core/vector/rvv_backend.v)。向量后端并行执行，ROB 记录完成状态，提交端更新体系结构状态。
3. **矩阵**　[Zvt](rtl/core/matrix/zvt.v) → [控制](rtl/core/matrix/zvt_ctrl.v) → [计算阵列](rtl/core/matrix/zvt_pe_array.v) → [计算块](rtl/core/matrix/zvt_pe_block.v)。[矩阵寄存器](rtl/core/matrix/zvt_mt.v) 保存结果。[退休重排](rtl/core/matrix/M4TileRetire.v) 按组和行号选出 64 行数据，每行 128 位。

## 编译与复跑

设计清单 [chip.f](chip.f) 只包含 Verilog。使用当前目录作为工作目录，顶层选 CoralM4，综合定义 SYNTHESIS。无需原始 Scala、合并后的 SystemVerilog 或原版顶层。不要把 sim 目录的测试文件加入综合清单。

在 WSL 的 ~/npu/coral/coralnpu/m4 运行以下目标。

| 命令 | 用途 |
| --- | --- |
| make elaborate | Icarus Verilog 11，按 Verilog-2005 展开完整设计 |
| make unit | 标量乘法、矩阵退休重排及向量寄存器堆对照 |
| make golden | 重新构建本版 Verilator 模型，执行原版 vwmul_cosim |
| make regress | 同一模型执行全部 10 项回归 |
| make synth | 用 Pyosys 0.72 或本地 Yosys 执行层次检查、进程转换、清理及结构检查 |

完整回归依赖同级原工程的 Bazel 缓存、原测试程序、cocotb、MPACT 绑定、Verilator 5.052 和 Clang/LLD 20。换机器时把本目录放在 coralnpu/m4，先在父目录构建 //tests/cocotb/coralnpu_dv:cosim_test_vwmul_cosim 对应的测试依赖。独立设计展开和三个单元测试只需 Icarus、Make 和常规 shell。

## 转换方式和限制

从本地 Chisel 输出提取模块，展开综合条件；对 RVV、浮点和 Zvt 等 SystemVerilog 使用 sv2v，并处理常量函数、打包数组、过程赋值和位选择。按功能分目录，每个模块一个文件。顶层不使用 include。层次索引按源代码例化位置统计，生成循环只列一次。清单包含原库中此配置未用到的辅助定义。

顶层、系统接线、控制寄存器、标量乘法、向量寄存器堆、异常优先级和矩阵退休数据选择经过专门整理。其他叶模块保留自动转换的表达式、部分临时名和多寄存器 always 块。原始文件路径和中文说明供追踪。完整回归限定在 [验证记录](reports/RESULTS.md) 所列范围，没有执行全指令形式等价、板级验证或布局布线。
