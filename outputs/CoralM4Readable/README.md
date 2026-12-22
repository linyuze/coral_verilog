# Coral M4 · 可读版 Verilog

[![CoralM4.v 三级嵌套框图，箭头标有端口数和总位宽](reports/hierarchy.svg)](reports/frame.html)

[放大框图](reports/frame.html)　·　[逐层端口明细](reports/connections.html)　·　[连接表 CSV](reports/connections.csv)　·　[完整文件树](reports/hierarchy.html)　·　[逐路径统计](reports/hierarchy.csv)　·　[综合状态](reports/DC.md)

浅蓝色外框代表一级顶层 `CoralM4.v`，七个浅金色框代表二级功能模块，浅绿色框代表各模块内的三级实例。框内分列整个模块的输入和输出位宽。**每条箭头只代表一个方向**，从发送端指向接收端。箭头标注这一方向直连的端口数和 bit 数，包含握手、时钟和复位。同一实例对内重复连接的位只计一次。

这三层共有 24 对直连，其中 16 对双向、8 对单向，共 40 条箭头。点击放大版中的箭头，可直接定位该方向的端口明细。

| 发送端 | 接收端 | 直连端口数 | 单向位宽 |
| --- | --- | ---: | ---: |
| SCore | RvvCoreShim | 62 | 948 bit |
| RvvCoreShim | SCore | 174 | 9,981 bit |
| M4Control | M4Memory | 2 | 2 bit |

`RvvCoreShim` 的完整输入是 950 bit，其中 948 bit 来自 `SCore`，另有父模块提供的时钟和复位各 1 bit。它的输出为 9,981 bit。控制模块向片上存储提供时钟和复位，这两个模块之间没有反向直连。

330 份设计文件合计 **97,405 行**，其中 321 份从顶层可达。每个框只统计本文件的物理行数，包含注释和空行。

**DC 尚未运行成功。** 面积、建立与保持违例栏中的“—”表示未取得数据。既有日志记录了 11 条组合依赖告警和同一 FIFO 访问的 13 条范围告警，详情见上方问题定位。

[按来源查看全部设计](ORIGINS.md)　·　[本次验证记录](reports/RESULTS.md)

原 Chisel 来源的 97 个文件均已重构。92 个来自前期功能重写或模板展开，本轮完成其余 5 个。保留基准接口、部分接线、指令编码和复杂组合条件，具体见来源索引。


先打开 [离线导航](index.html)，点 **core → score → mlu** 看标量乘法。点 **rvv_backend → vme** 看矩阵计算。导航内嵌源码快照，点击实例进入下一级，点击上一级可回到调用处所在模块。源文件以 [rtl/CoralM4.v](rtl/CoralM4.v) 为唯一设计入口。

## 按例化关系打开目录

从 [CoralM4.v](rtl/CoralM4.v) 开始，进入旁边的 CoralM4 文件夹，里面的七个 .v 文件就是顶层直接例化的七个子模块。沿同名文件夹逐层进入，叶模块没有下一级。路径较深时，目录名省去重复前缀，完整对照见 [层次索引](HIERARCHY.md)。

```text
rtl/
├── CoralM4.v
└── CoralM4/
    ├── M4Control.v   → M4Control/
    ├── M4Debug.v     → M4Debug/
    ├── M4Core.v      → M4Core/
    │                   ├── SCore.v       → SCore/
    │                   │                   ├── DispatchV2.v
    │                   │                   ├── LsuV3.v → LsuV3/LsuSuperSlot.v
    │                   │                   └── ……
    │                   └── RvvCoreShim.v → RvvCoreShim/
    ├── M4Host.v      → M4Host/
    ├── M4Fabric.v    → M4Fabric/
    ├── M4Memory.v    → M4Memory/
    └── M4External.v  → M4External/
```

同一个父模块多次例化同一种模块时只列一个文件。共享模块只保存一份 .v，其余位置用同名 .html 打开离线导航中的对应模块。当前顶层可达 321 个模块，另外 9 个未接入的模块保留在 library/。编译仍使用 chip.f，包含全部 330 份源码，顺序保持不变。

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
| control | [时钟、复位、CSR](rtl/CoralM4/M4Control.v) | bus_clk 持续运行，core_clk 受门控，IRQ 和调试请求可以唤醒内核 |
| debug | [调试](rtl/CoralM4/M4Debug.v) | DMI 与 CSR 共享请求队列，响应按来源位返回 |
| core | [计算核心](rtl/CoralM4/M4Core.v) | score 和 rvvCore 通过指令、访存和完成信息交互 |
| host | [主机入口](rtl/CoralM4/M4Host.v) | AXI 读写分别转换并译码 |
| fabric | [片上路由](rtl/CoralM4/M4Fabric.v) | 取指、数据、调试各走独立路由 |
| memory | [片内存储](rtl/CoralM4/M4Memory.v) | 两组存储体仲裁各自的请求 |
| external | [片外出口](rtl/CoralM4/M4External.v) | 合并三路请求，按来源分发返回数据 |

每根 a_to_b 总线只沿一个方向传输。发送方的 assign 拼接顺序与接收方的拆包顺序相同。总线只负责布线，没有新增寄存器。TL-UL 的 A 通道发送请求，D 通道返回响应。每个通道在 valid 和 ready 同时为高时传输。

| 路由器 | 出口 0 | 出口 1 | 出口 2 |
| --- | --- | --- | --- |
| 主机读写 | ITCM | DTCM | CSR |
| 取指 | ITCM | 外部 | 无 |
| LSU | DTCM | ITCM 只读 | 外部 |
| 调试访存 | ITCM | DTCM | 外部 |

## 第二层及以下 · 三条阅读路线

1. **标量**　[SCore](rtl/CoralM4/M4Core/SCore.v) → [取指](rtl/CoralM4/M4Core/SCore/UncachedFetch.v) → [发射](rtl/CoralM4/M4Core/SCore/DispatchV2.v) → [乘法器](rtl/CoralM4/M4Core/SCore/Mlu.v) → [提交](rtl/CoralM4/M4Core/SCore/RetirementBuffer.v)。通道号在 S1 锁存，S2 使用前一拍选中的通道取操作数，S3 选择结果高低半字。两组寄存器之间允许每拍进入一条新指令。
2. **向量**　[适配层](rtl/CoralM4/M4Core/RvvCoreShim.v) → [端口打包](rtl/CoralM4/M4Core/RvvCoreShim/RvvCoreWrapper.v) → [向量核心](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RvvCore_AE56B.v) → [后端](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/rvv_backend.v)。向量后端并行执行，ROB 记录完成状态，提交端更新体系结构状态。
3. **矩阵**　[Zvt](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt.v) → [控制](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/zvt_ctrl.v) → [计算阵列](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/zvt_pe_array.v) → [计算块](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/array/zvt_pe_block.v)。[矩阵寄存器](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/zvt_mt.v) 保存结果。[退休重排](rtl/CoralM4/M4Core/RvvCoreShim/RVVWrap/RVV/backend/zvt/M4TileRetire.v) 按组和行号选出 64 行数据，每行 128 位。

## 编译与复跑

设计清单 [chip.f](chip.f) 只包含 Verilog。使用当前目录作为工作目录，顶层选 CoralM4，综合定义 SYNTHESIS。无需原始 Scala、合并后的 SystemVerilog 或原版顶层。不要把 sim 目录的测试文件加入综合清单。

在 WSL 的 ~/npu/coral/coralnpu/m4_readable 运行以下目标。

| 命令 | 用途 |
| --- | --- |
| make directed | 整数运算边界、除法写回停顿、取指重排、AXI 回绕写、跨行访存及四路发射 |
| make differential | 逐模块与相邻 m4 目录的基准版对照 |
| make elaborate | Icarus Verilog 11，按 Verilog-2005 展开完整设计 |
| make unit | 标量乘法、矩阵退休重排及向量寄存器堆对照 |
| make golden | 重新构建本版 Verilator 模型，执行原版 vwmul_cosim |
| make regress | 同一模型执行全部 10 项回归 |
| make synth | 用 Pyosys 0.72 或本地 Yosys 执行层次检查、进程转换、清理及结构检查 |

完整回归依赖同级原工程的 Bazel 缓存、原测试程序、cocotb、MPACT 绑定、Verilator 5.052 和 Clang/LLD 20。换机器时把本目录放在 coralnpu/m4_readable，先在父目录构建 //tests/cocotb/coralnpu_dv:cosim_test_vwmul_cosim 对应的测试依赖。独立设计展开和三个单元测试只需 Icarus、Make 和常规 shell。


## 怎么读这一版

- [取指入口](rtl/CoralM4/M4Core/SCore/UncachedFetch.v) 分开列出请求、返回和入队三组线。沿 request 看发起，沿 returned 看应答，沿 feed 看指令如何进入窗口。
- [FetchControl](rtl/CoralM4/M4Core/SCore/UncachedFetch/FetchControl.v) 从返回的一行中选出第一条指令，再逐条预测跳转。看 jump、count、next_pc 和 held_address 就能跟踪一次停顿或跳转。
- [FetchReorderBuffer](rtl/CoralM4/M4Core/SCore/UncachedFetch/Fetcher/FetchReorderBuffer.v) 的五步在同拍内依次计算。first、second 保存两项，used 和 cancelled 记录队列长度与已取消前缀。
- [整数寄存器堆](rtl/CoralM4/M4Core/SCore/Regfile.v) 中 stored 给地址计算和调试，forwarded 供下一拍执行端取数。x0 恒零。记分牌清除和实际写回有不同的屏蔽规则。
- [Alu](rtl/CoralM4/M4Core/SCore/Alu.v) 每拍接受新操作，操作码与地址打一拍后直接使用读口。[Dvu](rtl/CoralM4/M4Core/SCore/Dvu.v) 的迭代器由一条指令占用多拍。[Mlu](rtl/CoralM4/M4Core/SCore/Mlu.v) 的三级可以同时容纳不同指令。
- [ITCM 交叉开关](rtl/CoralM4/M4Memory/BankedItcm/TlulLocalXbar_1.v) 的第 2 路固定整行读取。内部请求从主机所在行送至目标列，应答沿相同编号返回。

### 外设和控制通路
 
[跟随一个四拍写突发逐拍阅读](reports/AXI.md)　·　从字节掩码、地址回绕到跨 ID 的应答和反压。

| 问题 | 建议阅读顺序 |
| --- | --- |
| 主机四拍写入如何只产生一次响应 | [AxiWrite2TLUL](rtl/CoralM4/M4Host/AxiWrite2TLUL.v) 中先看 beat_ready，再看 last 和 error_seen。用 [axi_burst_tb](sim/axi_burst_tb.sv) 跟踪 ID 7 的回绕写和 ID 9 的插队返回。 |
| 主机读响应如何标记最后一拍 | [AxiRead2TLUL](rtl/CoralM4/M4Host/AxiRead2TLUL.v) 的 left 按 ID 独立扣减。返回前 left 为零时拉高 last。 |
| 片外写地址与写数据为何不会错配 | [TLUL2Axi](rtl/CoralM4/M4External/TLUL2Axi.v) 中 AW、W、访问宽度须同时入队，出队时允许独立握手。 |
| 主机如何发起调试访问 | [CoreTlulCSR](rtl/CoralM4/M4Control/CoreTlulCSR.v) 负责字节地址译码和响应邮箱。[DebugModule](rtl/CoralM4/M4Debug/DebugModule.v) 使用 DMI 寄存器编号解析命令。 |
| CSR 读出来的是哪个值 | [Csr](rtl/CoralM4/M4Core/SCore/Csr.v) 的 old_value 返回 rd，updated 决定各目标寄存器的写入值，异常与硬件更新有各自的优先级。 |
| 浮点指令如何返回整数寄存器 | [FloatCore](rtl/CoralM4/M4Core/SCore/FloatCore.v) 中 to_integer 走搬运旁路，普通运算等待 complete，结果从 scalar_rd_pipe_q 交给整数写回端。 |
| 谁负责向量状态 | [RvvCoreShim](rtl/CoralM4/M4Core/RvvCoreShim.v) 的前三个时序块维护 vstart、vxrm、vxsat，再向向量核旁路同拍写入值。 |

## 范围和复核

[发射测试](sim/dispatch_tb.sv) 覆盖四路独立发射、同拍依赖、写冲突、陷阱、退休空间和访存反压。

手写电路模板复用相同结构的不同宽度、深度和端口数量。模块名、扁平端口和位宽依据基准版。无需 Chisel 即可编译 chip.f。保留原生 SV 转换的 220 份文件及 3 个内嵌 SV 实现。原先仅用于内部断言、无可见输出的部分诊断寄存器没有移植。

在原工作区运行 `python3 sim/differential.py`，使用相邻的 `../m4` 作为独立基准。可以追加模块名，例如 `python3 sim/differential.py Alu Dvu`。运行本机综合检查可使用 `PYTHONPATH=../m4/work/py make synth`。

### 沿一条指令阅读最后五个模块

[整芯片](rtl/CoralM4.v) → [计算核心](rtl/CoralM4/M4Core.v) → [标量核心](rtl/CoralM4/M4Core/SCore.v)。在离线导航中点击“跳过端口”，再用信号按钮定位定义和使用处。

1. 在 SCore 沿 fetch_inst、dispatch_alu、alu_0_rd 找到取指、发射和写回。仅仿真使用的 RVVI 接线由 M4_RVVI 控制。
2. [DispatchV2](rtl/CoralM4/M4Core/SCore/DispatchV2.v) 的 eligible 汇总五类检查。accepted0 允许 issue1，同拍继续向后传递。四路代表四个指令位置，整条选择链在一个周期内完成。
3. [LsuV3](rtl/CoralM4/M4Core/SCore/LsuV3.v) 经过对齐、排队、槽分配后把访存请求交给总线。跟踪 enqueue、slot_ready、drained 可观察冲刷和反压。
4. [LsuSuperSlot](rtl/CoralM4/M4Core/SCore/LsuV3/LsuSuperSlot.v) 内部有 128 个字节单元。先读 byte_engine 的状态转换，再看 16 字节窗口如何形成请求。加载可由同一行应答完成多个字节。严格模式按事务成员接收。用 [跨行测试](sim/slot_tb.sv) 观察 0x100e 的四字节读如何在两行逆序返回后拼成 0x44332211。
5. [RetirementBuffer](rtl/CoralM4/M4Core/SCore/RetirementBuffer.v) 按物理标签积累向量和矩阵结果，按指令年龄检查 complete。retire 从队首逐项延伸，遇到陷阱就停止年轻指令退休。

### 用一笔加载串起数据路径

```text
DispatchV2       LsuV3             LsuSuperSlot                 RetirementBuffer
  issue0 ──→ accepted / enqueue ──→ allocate
               请求队列              │
                                  READY ──→ SENT ──→ COMPLETE ──→ complete[i]
                                    │        ↑                        │
                                   txFire   responseHit[b]       retire[0..7]
                                    ↓        │
                                  总线请求 ──→ 应答
```

箭头表示因果关系。发射互锁是组合逻辑，队列等待和总线返回会改变实际延迟。访存槽的 READY 表示某个字节已经具备发送条件，和上游接口的 ready 分属不同层级。

| 字节状态 | 何时进入 | 下一步 |
| --- | --- | --- |
| EMPTY | 复位或写回释放 | 等待新请求 |
| WAIT_OPERAND | 需要掩码、索引或存储数据 | 收到有效操作数后进入 READY，被掩掉时进入 COMPLETE |
| READY | 地址和操作数齐全 | 与同行字节打包，普通加载还可共享同行应答 |
| SENT | 请求已经握手 | 等待事务返回 |
| COMPLETE | 数据就绪或该字节应保留 | 写回后释放，允许同拍重新分配 |

离线导航中的连线用于解释数据路径。端口方向和实际握手以对应 RTL 为准。源文件保留了原工程的扁平接口，便于和原测试平台逐线对照。
