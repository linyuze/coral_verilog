#!/bin/bash
# Run from a shell with the normal Design Compiler environment already active.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${M4_DB:?Set M4_DB to an absolute path to a technology library}"
test -r "$M4_DB"
command -v dc_shell >/dev/null
mkdir -p work/dc reports/dc
if [[ -e reports/dc/complete.tsv ]]; then
    echo 'Archive reports/dc before starting another run.' >&2
    exit 1
fi
dc_shell -f dc/run.tcl 2>&1 | tee work/dc/compile.log
test -s reports/dc/complete.tsv
grep -q '^CORAL_M4_DC_DONE' work/dc/compile.log
