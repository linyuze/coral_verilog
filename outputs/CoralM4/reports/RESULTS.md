# CoralM4 验证记录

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

## 独立检查

- [单元对照](unit.txt) 覆盖标量乘法、退休行重排、四路向量写口和读口。
- [Verilog 展开](elaboration.txt) 使用 Icarus 11.0。工具忽略了一处网络声明上的属性。
- [Verilator 报告](verilator.txt) 使用 5.052，保留 11 条 UNOPTFLAT 警告。警告涉及组合依赖路径，不能从仿真通过直接推断电路时序已经收敛。
- [仓库检查](style.txt) 环境缺少 shellcheck、verible-verilog-format、yapf3，格式检查未通过。
- [Yosys 结构检查](synthesis.txt) 使用 Pyosys 0.72，执行 hierarchy -check、proc、opt_clean、check -assert 和 stat。设计展开和进程转换通过，报告 0 个结构问题。两处锁存均对应 ClockGate。13 条范围告警指向 multi_fifo_1BD41.v 的同一处访问，循环在 j ≥ M 时由 j < M 条件禁止写入。另有存储器展开为寄存器的提示。可查阅[完整压缩日志](yosys.log.gz)。
- [源码校验清单](SHA256SUMS) 可在工程目录用 sha256sum -c reports/SHA256SUMS 核对。

这些结果覆盖 RTL 行为及工艺无关的综合前端。没有工艺库映射、静态时序分析或物理签核结果。
