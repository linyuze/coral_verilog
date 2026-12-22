# coral_verilog

Readable Verilog/SystemVerilog for CoralNPU, converted from the original Coral repository, together with the verification scripts and recorded results.

## Contents

```
outputs/
  CoralM4/          baseline converted netlist (rtl/, sim/, reports/, generated files)
  CoralM4Readable/  readable rewrite (rtl/, sim/, reports/, AXI.md)
  CoralRTL/         hand-written hand-off RTL (rtl/, test/, generated/)
  work/             scratch directory
tools/
  install_tools.sh  install shellcheck / yapf3 / verible with the pinned upstream versions
```

Each `outputs/<project>/sim/` holds the build and regression scripts (`build.sh`, `golden.sh`, `regress.sh`, `synth.sh`, `check.py`, `matrix_adapter.py`, ...). Each `outputs/<project>/reports/` holds the raw logs and `RESULTS.md`.

## Verification status (from the recorded logs)

| Check | Result |
| --- | --- |
| cocotb regression (10 cases per project) | `TESTS=1 PASS=1 FAIL=0 SKIP=0` for every case |
| 97-module cycle-by-cycle comparison | 97 PASS / 0 FAIL (4,000 random cycles per module) |
| Directed tests | 5 PASS / 0 FAIL, 22,264 vectors |
| Unit comparison | 3 PASS / 0 FAIL |
| Yosys `hierarchy -check` + `check -assert` | 0 problems |
| Icarus elaboration | pass (one discarded net-declaration attribute) |
| Verilator | 0 errors, 11 UNOPTFLAT warnings |
| Source integrity | `sha256sum -c reports/SHA256SUMS` — all OK |

Scope: RTL behaviour plus synthesis front-end. No UVM full suite, no MobileNet full graph, no timing/physical sign-off, no formal full-chip equivalence. The 11 UNOPTFLAT warnings mean passing simulation does not prove timing convergence.

See `outputs/CoralM4/reports/RESULTS.md` and `outputs/CoralM4Readable/reports/RESULTS.md` for details.

## Format checks

The upstream repo enforces `verible-verilog-format --verify --inplace` on `*.sv`/`*.v`. Most generated files use tab indentation and therefore do not match verible's default 2-space canonical style; this is a style difference, not a functional defect. Auto-formatting can destroy hand-designed signal alignment, so apply it selectively.

To install the three external check tools:

```bash
bash tools/install_tools.sh
```

To reproduce the format check without modifying files:

```bash
find outputs -type f \( -name '*.sv' -o -name '*.v' \) -print0 \
  | xargs -0 -n 1 verible-verilog-format --verify
```
