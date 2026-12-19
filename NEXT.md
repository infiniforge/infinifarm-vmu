# Version 2 status

The source now includes the splash page, four-farm menu, 16-way autonomous movement with eight-way player steering, procedural event audio/muting, alternating flash snapshots, and 100-frame autosaves. Farm selection now starts a fresh colony directly, and autosaves every 100 frames. Temporary 16-tick diagnostic pings have been removed. Flash writes now use the BIOS completion mode, reset the table pointer and RAM bank after BIOS calls, and verify each page before committing; runtime verification remains pending.

## Build and verification
- Build with `waterbear assemble colony.s -o colony.vms`.
- The regression fixture decodes four-byte ant records, but it has not been run.
- Verify BIOS flash reads/writes and persistence across restart in VeMUlator and on a VMU. The app reserves 24 pages beginning at ROM offset `$4000`; compatibility with flash allocation and BIOS variants remains to be confirmed.
- Verify Timer 1 pitch and mute behavior on hardware. The emulator may not produce audible PWM.
- Verify splash/menu timing, farm switching, D-pad mapping, 16-way cadence, and seam collision behavior.

## Target-driven ant behavior

- Ant records now use four bytes; the packed target point shares no space with the body vector or age.
- Autonomous workers choose between following tunnels and digging toward a persistent target. They derive a 16-way bearing from each target. Any blocking dirt is excavated, and reaching a target opens a 3 × 2 chamber before choosing a new, distant target. The deprecated movement mode no longer gates digging.
- Flash snapshots now serialize all 84 ant bytes; page 2 carries the remaining 24 ant bytes and 18 state bytes before the checksum trailer.
- The emulator regression fixture uses the new four-byte stride; run it before relying on runtime behavior.


## Latest behavior update

- Near-target excavation now clears a 3 × 2 room and selects the next target.
- Workers prefer an open target-directed X step, then Y; if neither is open, they dig along the direct bearing.


## Falling excavated soil

- Each excavation releases its removed pixel at a random open top-row column; it falls until supported. If the entire top row is occupied, the least-filled column is selected as the cave-in center.
- If no top-row X is available, the non-entrance column with the most missing pixels becomes the center at row 31. Every habitat probe that finds a fully open 5 × 5 area starts a collapse


## Deeper surface

- Farm terrain now begins at row 10; the open entry shaft and starter chamber move down with it. Target rows and collapse scans use the same boundary.

- Ground row 10 is used only when generating terrain; ant movement may use all screen rows. Target Y is clamped to rows 10–31, and targets inside dirt remain valid.
