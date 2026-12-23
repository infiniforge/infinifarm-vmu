#!/usr/bin/env python3
"""Exercise real snapshot assembly and VeMUlator's BIOS flash emulation."""
import argparse
from pathlib import Path
import subprocess
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('core', type=Path)
parser.add_argument('--source', type=Path, default=Path(__file__).resolve().parents[1] / 'colony.s')
args = parser.parse_args()
core = args.core.resolve()
objects = sorted(str(p) for p in core.rglob('*.o') if p.name != 'main.o')
if not objects:
    parser.error('Build the VeMUlator core first')
source = args.source.read_text().replace(' jmpf boot', ' jmpf snapshot_test', 1)
# Inject a failed BIOS write on the Nth wrapper entry; normal calls execute
# the original wrapper. The snapshot routines themselves stay unmodified.
source = source.replace('write_flash_page:\n', """write_flash_page:
 ld bhold
 bz snapshot_write_real
 dec bhold
 ld bhold
 bnz snapshot_write_real
 mov #255,acc
 ret
snapshot_write_real:
""", 1)
source = source.replace('.org $4000', '''.org $3300
snapshot_test:
 mov #2,psw
 mov #$7f,sp
 mov #0,ie
 mov #0,trl
 mov #$30,trh
 mov #1,screen
snapshot_test_loop:
 ld screen
 be #2,snapshot_test_save
 be #3,snapshot_test_load
 be #4,snapshot_test_validate
 be #5,snapshot_test_clear
 bne #6,snapshot_test_loop
 callf overlay
 br snapshot_test_complete
snapshot_test_save:
 callf save_slot
 br snapshot_test_complete
snapshot_test_load:
 callf load_slot
 st edge
 br snapshot_test_complete
snapshot_test_validate:
 callf validatecopy
 st edge
 br snapshot_test_complete
snapshot_test_clear:
 callf clear_slot
snapshot_test_complete:
 mov #0,ie
 mov #1,screen
 br snapshot_test_loop
.org $4000''', 1)
with tempfile.TemporaryDirectory(prefix='infini-snapshots-') as tmp:
    work = Path(tmp)
    assembly, rom, executable = (work / name for name in ('snapshots.s', 'snapshots.vms', 'check'))
    assembly.write_text(source)
    subprocess.run(['waterbear', 'assemble', str(assembly), '-o', str(rom)], check=True)
    subprocess.run(['g++', '-std=c++11', '-O2', '-I' + str(core),
                    '-I' + str(core / 'libretro-common/include'),
                    str(Path(__file__).with_suffix('.cpp')), *objects,
                    '-o', str(executable)], check=True)
    subprocess.run([str(executable), str(rom)], check=True)
