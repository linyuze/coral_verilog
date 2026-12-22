# CoralM4 验证记录

## 目录重排复核

[层次索引](../HIERARCHY.md) 给出当前源码位置。已逐项核对 chip.f 中全部 330 个 Verilog 文件的内容和编译顺序，与上一次完整验证时一致。321 个模块从芯片顶层可达，另外 9 个保留在 library/。

重排后重新执行了整芯片展开、三项单元测试、五项定向检查和 [三个模块的对照](hierarchy_comparison.txt)。此前 97 个模块的逐拍对照、整芯片 Golden、Yosys保留原始结果，原始日志可能显示旧目录名。

## 用什么测试了哪些信号

仿真只用 chip.f 中的设计，加 sim.f 中的 RVVI 观测端。仿真顶层为 CoralM4，编译选项见 [模型脚本](../sim/build.sh)。测试使用本次生成的可执行文件，原 Bazel 缓存提供运行环境、vwmul.elf 和 MPACT 绑定。COCOTB_USE_FRONTDOOR=1 使程序经 AXI 写入设计内的 SRAM。加载耗时与原来直接写仿真内存的记录不同。

原始锁步用例在 tests/cocotb/coralnpu_dv/cosim_test.py 中。用例未改动。独立记分板从 AXI 写入获取两组输入，以带符号 8 位相乘并扩展为 16 位，逐元素比较 32 项。另有 3 笔非输入地址写事务不参与乘积计算。MPACT 对齐 175 条指令和 106 次寄存器写入，原用例跳过 4 次计数器读取，8 次向量写回经内存检查，镜像 2 笔 AXI 写入。

| 用例及原始日志 | 覆盖 |
| --- | --- |
| [vwmul_cosim](vwmul_cosim.txt) | 乘积记分板、MPACT 指令锁步、内存结果 |
| [rvvi_trace](rvvi_trace.txt) | 退休编号连续性及顺序 |
| [smoke_vwmul](smoke_vwmul.txt) | 有符号向量扩宽乘法 |
| [axi_write_read_back](axi_write_read_back.txt) | 并发写、读回、监视器比对 |
| [mtype_retire](vme_rvvi_mtype_retire_test.txt) | 多条矩阵配置指令重叠提交 |
| [v0_writeback](vme_rvvi_v0_writeback_test.txt) | 向量零寄存器内容保持，覆盖丢弃和尾部操作 |
| [INT8](vme_matmul_int8_test.txt) | 矩阵乘加、预装累加值、尾行尾列 |
| [INT16](vme_matmul_int16_test.txt) | 矩阵乘加、操作数符号组合 |
| [BF16](vme_matmul_bf16_test.txt) | BF16 输入和 FP32 累加 |
| [FP32](vme_matmul_fp32_test.txt) | 单精度矩阵计算 |

六个 VME 用例由 [适配脚本](../sim/matrix_adapter.py) 读取仓库 vme_test_bench.py 的测试函数和参考算法，改用本地 ELF 路径和 cocotb 注册。程序由 Clang 20 使用原来的汇编或 C++ 源码编译，使用本包的启动代码和链接脚本。两项汇编用例读取 tohost。矩阵测试沿用原始输入、NumPy 计算和每个元素的位级断言。只有 vwmul_cosim 使用 MPACT 锁步。没有运行 UVM 全套、MobileNet 整图或物理实现流程。

## 可读版新增验证

- [按模块逐拍对照](differential.txt) 覆盖 97 个改写模块，每个模块 4,000 轮随机输入，在上升沿前后比较全部输出。组合模块使用相同的两处采样点。重写的子实例也与基准版分离。FloatCore 和 RvvCoreShim 在模块对照时使用相同随机返回值替代底层运算核，并核对送入底层的所有信号。SCore 对照时向子模块边界施加相同激励，LsuV3 只替换访存槽，另行对照真实访存槽。整芯片回归使用真实子模块。比较使用四态不等运算，两边相同的未知值不会报错。
- [定向测试](directed.txt) 使用独立 Python 整数运算产生 22,264 个测试向量。覆盖 38 种 ALU 操作、8 种除余操作，包括除零、负数溢出和写回停顿。另测取指乱序返回、阻塞、取消与迟到响应，以及 AXI 回绕突发、部分写入、不同 ID 隔离、末拍反压和错误累积。另测 LSU 跨行读写、逆序应答、反压期间请求稳定性和故障地址。四路发射检查 RAW、WAW、退休空间、陷阱阻塞、LSU 反压与队列容量。
- 随机和定向测试没有穷尽所有输入，也没有做全芯片形式等价证明。

## 独立检查

- [单元对照](unit.txt) 覆盖标量乘法、退休行重排、四路向量写口和读口。
- [Verilog 展开](elaboration.txt) 使用 Icarus 11.0。工具忽略了一处网络声明上的属性。
- [Verilator 报告](verilator.txt) 使用 5.052，保留 11 条 UNOPTFLAT 警告。警告涉及组合依赖路径，不能从仿真通过直接推断电路时序已经收敛。
- [仓库检查](style.txt) 三个工具本轮均可用。ShellCheck 报告脚本风格及警告，YAPF 检出排版差异，Verible 提示部分文件需要格式化且某些表达式超出格式化搜索限制。未批量改写源码。
- [Yosys 结构检查](synthesis.txt) 使用 Pyosys 0.72，执行 hierarchy -check、proc、opt_clean、check -assert 和 stat。设计展开和进程转换通过，报告 0 个结构问题。检测到 ClockGate 内用于时钟门控的锁存器。13 条范围告警指向 multi_fifo_1BD41.v 的同一处访问，循环在 j ≥ M 时由 j < M 条件禁止写入。另有存储器展开为寄存器的提示。可查阅[完整压缩日志](yosys.log.gz)。
- [源码校验清单](SHA256SUMS) 可在工程目录用 sha256sum -c reports/SHA256SUMS 核对。

这些结果覆盖 RTL 行为及工艺无关的综合前端。没有工艺库映射、静态时序分析或物理签核结果。
