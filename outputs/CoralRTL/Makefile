.PHONY: check compare synth lint
check: compare synth lint

work:
	mkdir -p work

compare: | work
	iverilog -g2012 -s compare -o work/sim rtl/Mlu.v test/reference.v test/compare.sv
	vvp work/sim

synth: | work
	yosys -p 'read_verilog rtl/Mlu.v; synth -top Mlu; check -assert' >work/mlu.log
	yosys -p 'read_verilog test/interfaces.v; read_verilog -Irtl rtl/RvvCoreMiniAxi.v; synth -top RvvCoreMiniAxi; check -assert' >work/top.log

CACHED := $(firstword $(wildcard ../bazel-out/k8-opt-exec/bin/external/*verilator/verilator_bin))
ifneq ($(CACHED),)
export VERILATOR_ROOT := $(realpath $(wildcard ../bazel-coralnpu/external/*verilator))
endif
VERILATOR ?= $(if $(CACHED),$(CACHED),verilator)
lint: | work
	$(VERILATOR) --lint-only --top-module RvvCoreMiniAxi -Wno-fatal -f chip.f >work/lint.log 2>&1 || { tail -30 work/lint.log; exit 1; }
	tail -3 work/lint.log
