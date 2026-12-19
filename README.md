# InfiniFarm Micro
A 48 × 32 living ant farm for the Dreamcast VMU. Load a built colony-bNN.vms directly in a standalone VMU emulator, or build a fresh ROM from source. The executable includes the splash and farm menu, four saved farms, and reserved flash pages for snapshots.

## Play
The splash stays up for five seconds or until a button is pressed. Choose one of four farms with Up/Down. Release A before the eight-frame hold threshold to start that farm; hold A for eight menu frames to clear its saved slot. After five idle seconds, the highlighted farm starts automatically. A selected farm starts a fresh simulation immediately; the first autosave occurs after 100 simulation frames. Snapshot restoration is currently disabled while the flash-read path is repaired, so menu labels show EMPTY. The eight D-pad directions steer the selected ant while its autonomous movement can head in 16 directions. Tap a direction, A or B to select a random worker; the ring marks it. Hold A to force excavation in the current or requested direction. B returns to watching when a worker is selected. Hold B for eight simulation frames to mute; a fresh button press unmutes. Selection expires after 100 idle colony ticks. During a slide the controls and life cycle pause. Buried ants appear light against dark soil.

## Build
Use [Waterbear 0.26.0](https://github.com/wtetzner/waterbear/releases/tag/v0.26.0) from this directory. The splash appears before farm setup; farm generation starts only after selecting a farm.

    ./build.sh

The script increments `BUILD_NUMBER` after a successful assembly and writes the next ROM as `colony-bNN.vms`. The counter was initialized to 43, so its first numbered output was build 44.

## Implementation
- The LCD is the map. Each frame removes the ring and ant pixels via XOR, updates terrain, then XORs the overlays back. The P3 controller interrupt is serviced; Timer 0 is polled, targeting roughly 10 normal ticks per second. Cave-ins target roughly 30 row ticks per second; overlays are restored after each row. The CPU uses the fast RC oscillator at 1/6; Timer 0 cadence depends on its prescaler.
- Bank 1 holds the ant array at 0x40–0x93. Each worker uses four bytes: three packed bytes for position, age, brain mode, tail direction and movement phase; the fourth stores a coarse target X/Y point. Ants keep a target and derive a 16-way bearing from their position to that target. They follow an open X-axis step toward the target, then an open Y-axis step. If neither is open, they keep the direct target bearing and excavate any blocking dirt; the old dig/follow mode is ignored. Near any target, ants excavate a 3 × 2 chamber and choose a new target. Target arrival triggers a 3 × 2 chamber, after which the ant chooses another target. Odd headings use a 2:3 adjacent-step cadence. Fresh controller input also perturbs the simulation LFSR. A missed tick suspends births for 32 on-time ticks. Age advances with roughly 1/256 probability per tick. Age advances only when at least two complete worker records remain, so the final ant cannot age out.
- Every fourth colony tick samples a random worker's neighborhood. An open 3 × 3 chamber can spawn another worker if both body cells are free. Any habitat probe that finds a fully open wrapped 4 × 4 area starts a cave-in immediately from the area’s lowest empty row. Ants walk through open cells each tick and excavate at most one cell every four ticks, staggered by ant. The initial dirt begins at row 10; ants may move through any on-screen row. Targets clamp to rows 10–31, and dirt targets are valid.
- Each excavated pixel is replaced by a grain released at a random open column along the top of the screen and falling to the first support. If no open top-row column is available, the cave-in starts at row 31 in the column with the most missing cells below ground. A fully open wrapped 4 × 4 area found by a habitat probe always starts a cave-in at its lowest empty row; sparse-column fallback is reserved for a completely full top row. Sparse fallback scans all columns and does not reserve a vertical gap.
- Cave-ins process exactly one source row per tick in successive bottom-up passes with straight and randomized diagonal falls inside an inverted triangle. Landing checks reject off-screen rows so bottom-edge grains cannot wrap to the top row. All ants freeze until a whole pass moves nothing. Buried workers then excavate themselves.

## Saves and sound
Each farm has two alternating three-page flash snapshots. A checksum and commit marker protect writes. Terrain, ant records, random seed, and collapse state are written on farm start, every 100 simulation frames, and when leaving the application. Snapshot restoration is currently disabled because the flash-read path has not passed runtime verification. Flash persistence and Timer 1 sound still need VMU/emulator verification. Sand drops, births and deaths use short procedural notes; ant digging and forward movement are silent. Flash writes briefly disable interrupts, select the BIOS write mode, then restore the RC oscillator at 1/6, table pointer, and RAM bank after BIOS calls; each page is verified before a snapshot is committed. Timer 1 pulse widths are halved for a softer, narrower rectangular pulse. Timer 1 does not produce a true sine wave; a sine-like envelope would need cycle-by-cycle modulation. Death descends through three notes; cave-ins are silent.

## Regression test
On Linux, use a clean build of [VeMUlator](https://github.com/libretro/vemulator-libretro) with its object files present. From this directory run

    git clone --depth 1 https://github.com/libretro/vemulator-libretro
    make -C vemulator-libretro
    bash runtest "$PWD/vemulator-libretro"

The test links the emulator directly and depends on its internal RAM layout. It drives the controls, checks body bounds and overlap, checks frozen colony ticks during slides, removes overlays independently and counts soil on every completed frame. The original v1 reference run reached 3,600 frames, nine workers at peak and nine slides. The original v1 run retained 1,233 soil pixels; the current ten-row surface starts with 1,056 soil pixels. Timing and counts may vary across core revisions. Physical VMU behavior and Infiniplay integration remain unverified.

The current source and emulator regression have not been run through VeMUlator. The regression checks row progression and that no terrain changes outside the current source/destination row pair; its fixture now decodes the four-byte ant records, but has not been run.
