#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p work
ulimit -c 0
if [[ -d work/py/pyosys ]]; then
  export PYTHONPATH="$PWD/work/py:${PYTHONPATH:-}"
fi
if python3 -c 'import pyosys.libyosys' 2>/dev/null; then
  python3 sim/check.py >work/check.log 2>&1
else
  {
    echo "read_verilog -DSYNTHESIS -defer $(paste -sd' ' chip.f)"
    echo 'hierarchy -check -top CoralM4'
    echo 'proc'
    echo 'opt_clean'
    echo 'check -assert'
    echo 'stat'
  } >work/check.ys
  "${YOSYS:-yosys}" -s work/check.ys >work/check.log 2>&1
fi
tail -8 work/check.log
