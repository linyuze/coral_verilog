#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
src=../tests/cocotb/vme_test
mkdir -p work/programs
flags=(--target=riscv32-unknown-elf -march=rv32imf_zve32f_zvl128b -mabi=ilp32 -nostdlib -fuse-ld=lld -Wl,-T,sim/m4.ld -Wl,--no-relax)
for s in "$src"/vme_rvvi*.S; do
    clang-20 "${flags[@]}" "$s" -o "work/programs/$(basename "$s" .S).elf"
done
echo '#include <stdint.h>' >work/programs/cstdint
clang++-20 "${flags[@]}" -Iwork/programs -Wno-unknown-attributes -fno-exceptions -fno-rtti -Os -fno-vectorize -fno-slp-vectorize -fno-builtin -ffunction-sections -Wl,--gc-sections sim/start.S "$src/vme_matmul_test.cc" -o work/programs/vme_matmul_test.elf
