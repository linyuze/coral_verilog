"""Compare SCore glue with reference by independently stimulating every child output."""
from pathlib import Path
import re
import subprocess
import sys

top = sys.argv[1] if len(sys.argv)>1 else "SCore"

work = Path('work') / (top + '_boundary')
work.mkdir(exist_ok=True, parents=True)
files = {Path(p).stem: Path(p) for p in Path('chip.f').read_text().splitlines()}
current = files[top].read_text()
ref = Path('../m4')
original = {Path(p).stem: ref / p for p in (ref / 'chip.f').read_text().splitlines()}
old = original[top].read_text().replace('module '+top+'(', 'module '+top+'_ref(')
modules = {}
decl, init, drive, check, args = [], [], [], [], []


def signature(name):
    code = re.sub(r'//[^\n]*', '', files[name].read_text())
    header, body = code.split(');', 1)
    fields = header.split('(', 1)[1]
    if 'input' not in fields:
        fields = ','.join(re.findall(r'^\s*((?:input|output)\b[^;]+);', body, re.M))
    for item in fields.split(','):
        match = re.fullmatch(r'(input|output)\s+(?:wire\s+|reg\s+)?(\[\d+:0\])?\s*(\w+)', item.strip())
        if match:
            direction, width, pin = match.groups()
            width = width or ''
        else:
            pin = item.strip()
        assert re.fullmatch(r'\w+', pin), pin
        yield direction, width, pin


def random_word(width):
    words = int(width[1:-3]) // 32 + 1 if width else 1
    return '{' + ','.join(['$random'] * words) + '}'


def compare(path, reference):
    check.append(f'if ({path} !== {reference}) begin '
                 f'$display("FAIL %d {path} %h %h", k, {path}, {reference}); $fatal; end')


for direction, width, pin in signature(top):
    args.append(f'.{pin}({pin})')
    if direction == 'input':
        decl.append(f'reg {width} {pin};')
        if pin not in ('clock', 'reset'):
            drive.append(f'{pin} = {random_word(width)};')
    else:
        decl.append(f'wire {width} {pin}, ref_{pin};')
        compare(pin, 'ref_' + pin)
other = [a if d == 'input' else f'.{p}(ref_{p})'
         for a, (d, w, p) in zip(args, signature(top))]
for module, instance in re.findall(r'^  (\w+) (\w+) \($', current, re.M):
    if instance == 'rvvi' or (top == 'LsuV3' and instance != 'slot'):
        continue
    pins = []
    for direction, width, pin in signature(module):
        path = instance + '.' + pin
        if direction == 'input':
            pins.append(f'input wire {width} {pin}')
            compare('dut.' + path, 'orig.' + path)
        else:
            pins.append(f'output reg {width} {pin}')
            if not pin.startswith('io_debug_inst_'):
                drive.append(f'dut.{path} = {random_word(width)}; orig.{path} = dut.{path};')
    modules[module] = f'module {module}(' + ','.join(pins) + '); endmodule'
bench = work / 'bench.v'
bench.write_text(old + '\n' + '\n'.join(modules.values()) + f"""
module tb;
integer k;
{' '.join(decl)}
{top} dut({','.join(args)});
{top}_ref orig({','.join(other)});
task verify; begin
{' '.join(check)}
end endtask
initial begin
  clock=0;
  for(k=0; k<4000; k=k+1) begin
    reset=(k%113<2);
    {' '.join(drive)}
    #2; verify; #2; clock=1; #2; verify; #2; clock=0;
  end
  $display("PASS {top}");
  $finish;
end
endmodule
""")
libs = [arg for folder in sorted({p.parent for p in files.values()}) for arg in ['-y', str(folder)]]
subprocess.run(['iverilog', '-g2005', '-s', 'tb', '-o', work/'run', bench, files[top], *libs], check=True)
subprocess.run(['vvp', work/'run'], check=True)
