#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
root=$PWD
module=${1:-cosim_test}
testcase=${2:-vwmul_cosim}
export M4_CASE=${3:-$testcase} M4_ROOT=$root
log=$root/work/$M4_CASE.log
export COCOTB_USE_FRONTDOOR=1
run=$(realpath ../bazel-bin/tests/cocotb/coralnpu_dv/cosim_test_vwmul_cosim_cocotb_runner.sh.runfiles)
export RUNFILES_DIR=$run TEST_SRCDIR=$run TEST_WORKSPACE=_main
export TEST_TMPDIR=$root/work/tmp TEST_UNDECLARED_OUTPUTS_DIR=$root/work/results
mkdir -p "$TEST_TMPDIR" "$TEST_UNDECLARED_OUTPUTS_DIR"
cd "$run/_main"
export PYTHONPATH=$root/sim:$root/../tests/cocotb/coralnpu_dv:$PWD/sw/coralnpu_sim:$PWD/tests/cocotb/coralnpu_dv:$PWD:$run
export VERILATOR_ROOT=$PWD/external/+coralnpu_deps_ext+verilator
export PATH=$VERILATOR_ROOT:$PATH
../rules_python++python+python_3_11_6_x86_64-unknown-linux-gnu/bin/python3 rules/cocotb_wrapper \
  --jobs 4 --sim verilator --hdl_library top --hdl_toplevel CoralM4 --hdl_toplevel_lang verilog \
  --testcase="$testcase" --seed 42 --test_module="$module" --model "$root/work/validated/CoralM4" \
  --main_workspace _main >"$log" 2>&1
grep 'PASS:\|TESTS=' "$log"
grep -q 'TESTS=1 PASS=1 FAIL=0' "$log"
