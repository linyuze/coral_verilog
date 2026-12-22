#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
b=$(realpath ../bazel-out/k8-opt-exec/bin)
v=$(echo "$b"/external/*verilator/verilator_bin)
export VERILATOR_ROOT=$(echo "$v".runfiles/*verilator)
c=$(realpath ../bazel-coralnpu/external/*pip_deps_cocotb/cocotb)
mkdir -p work/validated
"$v" -cc --exe -Mdir work/validated --top-module CoralM4 --vpi --prefix Vtop -o CoralM4 \
 -LDFLAGS "-rdynamic -Wl,-rpath $c/libs -L$c/libs -lcocotbvpi_verilator -ldl $b/hdl/verilog/libsram_backdoor.a" \
 -Wno-fatal -Wno-WIDTH -Wno-CASEINCOMPLETE -Wno-LATCH -Wno-SIDEEFFECT -Wno-MULTIDRIVEN -Wno-SPLITVAR -Wno-BLKANDNBLK -Wno-CASEX -Wno-ASCRANGE -Wno-UNSIGNED -Wno-PINMISSING \
 "$c/share/lib/verilator/verilator.cpp" sim/rvvi.vlt -f sim.f >work/verilate.log 2>&1
make -j8 -C work/validated -f Vtop.mk OPT_FAST=-O0 OPT_SLOW=-O0 AR=ar CXX=clang++-20 LINK=clang++-20 >work/make.log 2>&1
