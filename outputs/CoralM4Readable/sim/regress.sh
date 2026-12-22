#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
bash sim/programs.sh
bash sim/golden.sh
bash sim/golden.sh cosim_test rvvi_trace
bash sim/golden.sh smoke_test smoke_vwmul
bash sim/golden.sh axi_agent_test axi_write_read_back
for case_name in vme_rvvi_mtype_retire_test vme_rvvi_v0_writeback_test vme_matmul_int8_test vme_matmul_int16_test vme_matmul_bf16_test vme_matmul_fp32_test; do
    echo "$case_name"
    bash sim/golden.sh matrix_adapter matrix "$case_name"
done
