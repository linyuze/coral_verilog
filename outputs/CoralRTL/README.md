# CoralNPU 读图版 RTL

从 [芯片顶层](rtl/RvvCoreMiniAxi.v) 开始。沿图中的名字打开同名接线文件，再看 [乘法流水线](rtl/Mlu.v)。

本版按 coralnpu a53eaab1 的 hdl/chisel/src/coralnpu/prod/BUILD 中 RvvCoreMiniAxi 参数调用本地缓存的 EmitCore。RV32，四个指令通道，RVV 128 位，ITCM 8 KiB，DTCM 32 KiB。启用浮点及向量 BF16，关闭 DMA、VME 和 AXI 外部取指。完整参数在 generated 目录。

## 先看请求往哪里走

| 发起者 | 通路 | 目标 |
| --- | --- | --- |
| 外部 AXI 主机 | [读写转换与译码](rtl/links/host.vh) | ITCM、DTCM、[CSR](rtl/links/control.vh) |
| 内核取指 | [取指桥](rtl/links/fetch.vh) | ITCM |
| 内核读写 | [LSU 桥与路由](rtl/links/data.vh) | DTCM、只读 ITCM、外部 AXI |
| 调试器 | [请求仲裁和回复队列](rtl/links/debug.vh) | 内核寄存器、ITCM、DTCM、外部 AXI |

例如跟踪一次 LSU 读 ITCM。打开 [compute](rtl/links/compute.vh)，找到 io_tlul_lsu_a_valid。进入 data 文件，经过 lsuBridge 和 tlulRouter 的出口 1，再到 [memory](rtl/links/memory.vh) 的 ITCM 入口 3。A 通道传请求，D 通道返回数据和错误。每条通道都在 valid 和 ready 同时为高时完成一次传输。沿同一个 source 跟踪返回。外部访问改走出口 2，经 [外部仲裁](rtl/links/external.vh) 与调试请求共享主端口。

顶层使用 Verilog 的 include 分组，21 个实例保持原层次，便于对照波形。只有 [六个控制寄存器](rtl/links/registers.vh) 在顶层保存状态。总线时钟采样中断，内核停钟时仍可响应唤醒。调试模式从 1 变为 0 时，上一拍的 was_debugging 使恢复确认持续一拍。

## 再看一条乘法

实际路径为 RvvCoreMiniAxi → core → score → mlu。对应源文件为 CoreAxi.scala、Core.scala、scalar/SCore.scala、scalar/Mlu.scala。

| 时刻 | 指令 A | 指令 B |
| --- | --- | --- |
| 上升沿 N 前 | 通道 1 与 3 同时有效，1 获胜 | 通道 3 等待 |
| N 到 N+1 | 用锁存的通道 1 取两个操作数并相乘 | 假设只有通道 3 继续请求，3 获胜 |
| N+1 后 | 结果和地址有效 | 用通道 3 的操作数相乘 |
| N+2 后 | 已离开流水线 | 结果和地址有效 |

例子中若 A 为 MULHSU，左数为 0xffffffff，右数为 2，左数扩展成有符号的 −1，右数补零。乘积为 −2，写回高 32 位 0xffffffff。换成 MULHU 后左数按无符号解释，高 32 位变成 1。

两个单项队列在本配置中能每拍前进。只复位有效位，空拍保持载荷。没有另加状态机。若以后改变写回优先级或恢复反压，需要重新核对 ready 接口。

## 复跑验证

在本目录运行 make check。依赖 Icarus Verilog、Yosys 和 Verilator 5。优先使用原工程的 Bazel 缓存，独立运行时使用 PATH 中的工具。

- make compare 以 test/reference.v 中的原版乘法器为基准，检查每拍 ready 和 valid，以及有效拍的地址和数据。20,000 拍、18,687 次写回一致。测试保持源寄存器 valid 为高。
- make synth 分别综合真实 Mlu 和顶层控制逻辑。test/interfaces.v 仅供顶层隔离综合，21 个实例在此步骤视作黑盒。两次 check -assert 均通过。
- make lint 按 chip.f 接入真实子模块，执行整芯片 Verilator 展开检查。生成的 SystemVerilog 存在位宽、case 覆盖等告警，日志在 work/lint.log。仓库格式检查因缺少 verible-verilog-format 未通过。

## 集成边界

综合文件清单只用 chip.f，保留 rtl 头文件搜索目录。手写部分为 Verilog-2005。generated/children.sv 保留其余原生成模块，移除了已替换的顶层、Mlu 及其专用仲裁器和队列，并更新乘法断言绑定。不要同时加入原版整芯片文件或 test 目录。整芯片需要支持 SystemVerilog 的前端。尚未完成全芯片工艺综合、时序收敛、软件启动仿真或形式等价证明。
