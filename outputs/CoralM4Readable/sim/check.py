"""Elaborate the complete chip, lower processes and check the RTL netlist."""
from pathlib import Path
from pyosys import libyosys as ys

design = ys.Design()
files = Path("chip.f").read_text().splitlines()
for command in [
    "read_verilog -DSYNTHESIS -defer " + " ".join(files),
    "hierarchy -check -top CoralM4",
    "proc",
    "opt_clean",
    "check -assert",
    "stat",
]:
    ys.run_pass(command, design)
