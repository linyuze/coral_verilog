"""Create a wiring-only snapshot. Keep port aliases and omit processes in this reporting copy only."""
from pyosys import libyosys as ys

d=ys.Design()
for s in ['read_rtlil work/tree/design.il','delete */p:*','write_json work/tree/net.json']:
    ys.run_pass(s,d)
