"""Elaborate actual parameters, widths and generate instances before extracting the tree."""
from pathlib import Path
from pyosys import libyosys as ys

design = ys.Design()
Path('work/tree').mkdir(parents=True, exist_ok=True)
for command in ['read_verilog -DSYNTHESIS -defer ' + ' '.join(Path('chip.f').read_text().splitlines()),
                'hierarchy -check -top CoralM4','write_rtlil work/tree/design.il']:
    ys.run_pass(command, design)
