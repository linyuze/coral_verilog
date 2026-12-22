.PHONY: all unit model golden regress synth
all: unit model
	bash sim/regress.sh
unit:
	mkdir -p work
	iverilog -g2012 -s compare -o work/compare rtl/core/scalar/Mlu.v sim/reference.v sim/compare.sv
	vvp work/compare
	iverilog -g2012 -s retire_tb -o work/retire rtl/core/matrix/M4TileRetire.v sim/retire_tb.v
	vvp work/retire
	iverilog -g2012 -s vrf_tb -o work/vrf rtl/core/vector/rvv_backend_vrf*.v rtl/common/edff_24E3B.v sim/vrf_tb.v
	vvp work/vrf
model:
	bash sim/build.sh
golden: model
	bash sim/golden.sh
regress: model
	bash sim/regress.sh
synth:
	bash sim/synth.sh
.PHONY: elaborate
elaborate:
	iverilog -g2005 -DSYNTHESIS -tnull -s CoralM4 -f chip.f
