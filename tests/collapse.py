#!/usr/bin/env python3
"""Run the real collapse assembly in a built VeMUlator core (no BIOS needed)."""
import argparse
from pathlib import Path
import subprocess
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('core', type=Path, help='VeMUlator checkout with compiled .o files')
parser.add_argument('--source', type=Path, default=Path(__file__).resolve().parents[1] / 'colony.s')
parser.add_argument('--fixture', type=Path, default=Path(__file__).with_name('collapse.cpp'))
args = parser.parse_args()
core = args.core.resolve()
objects = sorted(str(p) for p in core.rglob('*.o') if p.name != 'main.o')
if not objects:
    parser.error('Build the VeMUlator core first')
source = args.source.read_text().replace(' jmpf boot', ' jmpf collapse_test', 1)
# Hook rendering only to return after the real colony checkend path.
source = source.replace('render:\n', 'render:\n jmpf collapse_test_complete\n', 1)
# The tested routines and lookup tables remain unmodified.
source = source.replace('.org $4000', '''.org $3300
collapse_test:
 mov #2,psw
 mov #$7f,sp
 mov #0,ie
 mov #0,trl
 mov #$30,trh
collapse_test_loop:
 ld page
 be #3,collapse_test_ant
 be #4,collapse_test_habitat
 be #5,collapse_test_advance
 be #6,collapse_test_control
 be #7,collapse_test_sample
 be #8,collapse_test_ground
 be #9,collapse_test_ground_set
 bne #2,collapse_test_loop
 callf sand
collapse_test_ground:
 callf ground_recalc
 mov #0,psw
 ld ground
 mov #2,psw
 st byteval
 br collapse_test_complete
collapse_test_ground_set:
 ld pageidx
 mov #0,psw
 st ground
 mov #2,psw
 br collapse_test_complete
collapse_test_complete:
 mov #1,page
 br collapse_test_loop
collapse_test_ant:
 mov #ants,ptr
 callf unpack
 jmpf alive
collapse_test_habitat:
 callf habitat
 br collapse_test_complete
collapse_test_advance:
 mov #ants,ptr
 callf unpack
 callf advance
 callf pack
 br collapse_test_complete
collapse_test_control:
 callf sample_controls
 callf control
 br collapse_test_complete
collapse_test_sample:
 callf sample_controls
 br collapse_test_complete
.org $4000''', 1)
with tempfile.TemporaryDirectory(prefix='infini-collapse-') as tmp:
    work = Path(tmp)
    assembly = work / 'collapse.s'
    rom = work / 'collapse.vms'
    executable = work / 'check'
    assembly.write_text(source)
    subprocess.run(['waterbear', 'assemble', str(assembly), '-o', str(rom)], check=True)
    subprocess.run(['g++', '-std=c++11', '-O2', '-I' + str(core),
                    '-I' + str(core / 'libretro-common/include'),
                    str(args.fixture.resolve()), *objects,
                    '-o', str(executable)], check=True)
    subprocess.run([str(executable), str(rom)], check=True)
