"""Use upstream case bodies and assertions with the local, AXI-loaded ELFs."""
import ast
import logging
import os
from pathlib import Path
import cocotb
import numpy as np
from coralnpu_test_utils.sim_backends.verilator_test_fixture import VerilatorTestFixture

root = Path(os.environ['M4_ROOT'])
bench = root.parent / 'tests/cocotb/vme_test/vme_test_bench.py'


class LocalPrograms:
    @staticmethod
    def Rlocation(path):
        return str(root / 'work/programs' / Path(path).name)

    @staticmethod
    def Create():
        return LocalPrograms()


# Keep reference arithmetic, input generators and comparisons intact.
# Replace only CoralFlow registration and Bazel ELF lookup.
tree = ast.parse(bench.read_text())
items = []
for node in tree.body:
    if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
        node.decorator_list = []
        items.append(node)
    elif isinstance(node, ast.Assign):
        items.append(node)
scope = dict(np=np, logging=logging, runfiles=LocalPrograms)
exec(compile(ast.Module(body=items, type_ignores=[]), str(bench), 'exec'), scope)


@cocotb.test()
async def matrix(dut):
    fixture = await VerilatorTestFixture.Create(dut)
    await scope[os.environ['M4_CASE']](fixture)
