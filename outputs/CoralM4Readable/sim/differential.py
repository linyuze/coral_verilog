"""Compare rewritten M4 units with the original RTL under ../m4."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import re
import subprocess
import sys

ref = Path('../m4')
work = Path('work/compare_rtl')
work.mkdir(parents=True, exist_ok=True)
files = [Path(line) for line in Path('chip.f').read_text().splitlines()]
targets = {p.stem: p for p in files if p.read_text().startswith('// Coral M4 · ')}
libs = [arg for folder in sorted({p.parent for p in files}) for arg in ['-y', str(folder)]]
# Rename both definitions and child instances. Shared native primitives keep their names.
rename = re.compile(r'\b(' + '|'.join(targets) + r')\b')
reference_files = {Path(p).stem: ref / p for p in (ref / 'chip.f').read_text().splitlines()}
for name, path in targets.items():
    original = reference_files[name].read_text()
    (work / (name + '_ref.v')).write_text(rename.sub(r'\1_ref', original))


# Exercise the adapter boundary without simulating two entire vector cores.
# Drive each wrapper output identically, compare every input to the wrapper.
boundaries = {
    'FloatCore': ('FloatCoreWrapper', 'floatCoreWrapper'),
    'RvvCoreShim': ('RvvCoreWrapper', 'rvvCoreWrapper'),
}


def boundary(name, declarations, drive, checks):
    module, instance = boundaries[name]
    source = next(p for p in files if p.stem == module).read_text()
    fields = re.findall(r'^\t(input|output) (?:wire |reg )?(?:\[(\d+):0\] )?(\w+);',
                        source, re.M)
    ports, body = [], []
    for direction, top, pin in fields:
        width = f'[{top}:0]' if top else ''
        path = f'{instance}.{pin}'
        if direction == 'input':
            ports.append(f'input wire {width} {pin}')
            checks.append(f'if (dut.{path} !== orig.{path}) begin '
                          f'$display("FAIL {name} cycle=%d {pin}", cycle); $finish; end')
        else:
            ports.append(f'output wire {width} {pin}')
            declarations.append(f'reg {width} stub_{pin};')
            words = int(top or 0) // 32 + 1
            drive.append('stub_' + pin + ' = {' + ','.join(['$random'] * words) + '};')
            body.append(f'assign {pin} = tb.stub_{pin};')
    return f'module {module}(' + ','.join(ports) + ');' + ' '.join(body) + ' endmodule'


def compare(name):
    if name in ("SCore", "LsuV3"):
        return subprocess.check_output([sys.executable, "sim/score_check.py", name], text=True).strip()
    header = targets[name].read_text().split(');', 1)[0]
    ports = re.findall(r'^  (input|output)\s+wire\s+(\[\d+:0\])?\s*(\w+)', header, re.M)
    assert ports and len(ports) == header.count(' wire '), name
    declarations, dut, old, drive, clocks, checks = [], [], [], [], [], []
    for direction, width, signal in ports:
        dut.append(f'.{signal}({signal})')
        if direction == 'input':
            old.append(dut[-1])
            declarations.append(f'reg {width} {signal};')
            if signal == 'clock' or signal.endswith('_clk'):
                clocks.append(signal)
            elif signal == 'reset':
                drive.append('reset = (cycle%113 < 2);')
            else:
                words = int(width[1:-3]) // 32 + 1 if width else 1
                value = '{' + ','.join(['$random'] * words) + '}'
                drive.append(f'{signal} = {value};')
        else:
            declarations.append(f'wire {width} {signal}, ref_{signal};')
            old.append(f'.{signal}(ref_{signal})')
            checks.append(f'if ({signal} !== ref_{signal}) begin '
                          f'$display("FAIL {name} cycle=%d {signal} got=%h expected=%h",'
                          f'cycle,{signal},ref_{signal}); $finish; end')

    stub = boundary(name, declarations, drive, checks) if name in boundaries else ''
    # Bias decode fields so valid MMIO and abstract commands occur frequently.
    if name == 'DebugModule':
        drive.extend([
            'case (cycle%8) 0: io_ext_req_bits_address=4; 1: io_ext_req_bits_address=5; '
            '2: io_ext_req_bits_address=16; 3: io_ext_req_bits_address=22; '
            'default: io_ext_req_bits_address=23; endcase',
            'if (cycle%3) io_ext_req_bits_op=2;',
            'if (io_ext_req_bits_address==23) io_ext_req_bits_data[31:24] = (cycle%5==0) ? 2 : 0;',
            'if (cycle%4) io_ext_req_bits_data[15:6]=64;'])
    if name == 'Csr':
        # Walk the map under all four RMW opcodes, including repeated reads.
        addrs = ('001 002 003 008 009 00a 300 301 304 305 310 340 341 342 343 344 '
                 '7a1 7a2 7a4 7b0 7b1 7b2 7b3 7c0 7c1 7c2 7c3 7c4 7c5 7c6 7c7 '
                 '7e0 7e1 b00 b02 b80 b82 c20 c21 c22 c23 f11 fc4 fc8 fcc fd0 fd4').split()
        drive.extend(['if (cycle < 3200) begin',
                      'io_req_valid = 1; io_req_bits_op = (cycle / 2) % 4;',
                      f'case ((cycle / 8) % {len(addrs)})'])
        drive.extend(f"{i}: io_req_bits_index = 12'h{addr};" for i, addr in enumerate(addrs))
        drive.extend(['endcase', 'end'])
    if name == 'FloatCore':
        drive.extend(['if (cycle % 7 == 0) begin',
                      'io_inst_bits_opcode=2; io_inst_bits_rm=0;',
                      "io_inst_bits_funct5=(cycle%2) ? 5'h1e : 5'h1c;",
                      'io_inst_bits_inst[26:25]=(cycle%3) ? 2 : 0; end'])
    if name in ('AxiRead2TLUL', 'AxiWrite2TLUL'):
        prefix = 'io_axiRead' if name.startswith('AxiRead') else 'io_axiWrite'
        drive.extend(['if (cycle<2000) begin', f'{prefix}_addr_bits_id[5:2]=0;',
                      f'{prefix}_addr_bits_len[7:2]=0;', 'io_tl_d_bits_source[5:2]=0; end'])
    if name == 'CoreTlulCSR':
        drive.extend([
            'case (cycle%4) 0: io_tl_a_bits_address[11:4]=0; '
            '1: io_tl_a_bits_address[11:4]=128; 2: io_tl_a_bits_address[11:4]=129; '
            'default: io_tl_a_bits_address[11:4]=16; endcase',
            'if (cycle%5) io_tl_a_bits_address[1:0]=0;',
            'if (cycle%3) io_tl_a_bits_opcode=0; if (cycle%7==0) io_tl_a_bits_address[3:0]=8;'])
    low = ' '.join(x + '=0;' for x in clocks)
    high = ' '.join(x + '=1;' for x in clocks)
    bench = work / (name + '_tb.v')
    out = work / name
    bench.write_text(f"""
{stub}
module tb;
integer cycle;
{' '.join(declarations)}
{name} dut({','.join(dut)});
{name}_ref orig({','.join(old)});
task check_outputs;
begin
{' '.join(checks)}
end
endtask
initial begin
  {low}
  for (cycle=0; cycle<4000; cycle=cycle+1) begin
    {' '.join(drive)}
    #2; check_outputs;
    #2; {high}
    #2; check_outputs;
    #2; {low}
  end
  $display("PASS {name}");
  $finish;
end
endmodule
""")
    subprocess.run(['iverilog', '-g2005', '-s', 'tb', '-o', out, bench,
                    '-y', work, *libs], check=True)
    return subprocess.check_output(['vvp', out], text=True).strip()


with ThreadPoolExecutor(4) as pool:
    logs = list(pool.map(compare, sys.argv[1:] or sorted(targets)))
print(*logs, sep='\n')
sys.exit(any(not line.startswith('PASS ') for line in logs))
