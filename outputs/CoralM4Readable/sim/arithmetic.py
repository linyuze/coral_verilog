"""Generate directed vectors from integer arithmetic, independent of old RTL."""
from pathlib import Path
import subprocess

work = Path("work")
work.mkdir(exist_ok=True)
mask = (1 << 32) - 1
values = [0, 1, 2, 3, 7, 15, 16, 31, 32, 63, 127, 128, 255, 0x8000, 0xffff,
          0x7fffffff, 0x80000000, 0x80000001, 0xaaaaaaaa, 0x55555555, mask-1, mask]


def signed(x, width=32):
    high = 1 << (width-1)
    return (x & (high-1)) - (x & high)


def alu(a, b):
    x, y, s = signed(a), signed(b), b % 32
    clz = 32 - a.bit_length()
    ctz = (a & -a).bit_length()-1 if a else 32
    pop = bin(a).count('1')
    rol = (a << s) | (a >> (32-s))
    ror = (a >> s) | (a << (32-s))
    fill = sum(255 << k for k in range(0, 32, 8) if (a >> k) & 255)
    reverse = int.from_bytes(a.to_bytes(4, 'little'), 'big')
    return [a+b, a-b, x<y, a<b, a^b, a|b, a&b, a<<s, a>>s, x>>s, b,
            a+b, a-b, a<<s, a>>s, x>>s, a&~b, a|~b, ~(a^b), clz, ctz, pop,
            max(x,y), max(a,b), min(x,y), min(a,b), signed(a,8), signed(a,16),
            rol, ror, fill, reverse, a & 65535, clz, ctz, pop, rol, ror]


def divide(a, b):
    x, y = signed(a), signed(b)
    if not b:
        return [mask, mask, a, a] * 2
    q = abs(x) // abs(y)
    if (x < 0) != (y < 0):
        q = -q
    return [q, a // b, x-q*y, a % b] * 2


with (work / 'arithmetic.hex').open('w') as stream:
    for a in values:
        for b in values:
            for kind, model in enumerate((alu, divide)):
                for op, result in enumerate(model(a, b)):
                    print(f'{kind} {op} {a:x} {b:x} {result & mask:x}', file=stream)

subprocess.run(['iverilog', '-g2012', '-s', 'arithmetic_tb', '-o', 'work/arith',
                'rtl/CoralM4/M4Core/SCore/Alu.v', 'rtl/CoralM4/M4Core/SCore/Dvu.v', 'sim/arithmetic_tb.sv'],
               check=True)
subprocess.run(['vvp', 'work/arith'], check=True)
