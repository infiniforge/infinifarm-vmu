# InfiniFarm Micro

A 48 × 32 living ant farm for the Dreamcast VMU. Load a built `colony-bNN.vms` in a standalone VMU emulator, or build a fresh ROM from source. The executable includes a splash screen, a four-farm menu, and reserved flash pages for snapshots.

## Play

The splash lasts about five seconds or until a button is pressed. Choose one of four farms with Up/Down. Release A before the eight-frame hold threshold to start that farm; hold A for eight menu frames to clear its saved slot. After about five seconds without menu input, the highlighted farm starts automatically. The menu marks a farm SAVED when it finds a valid snapshot. Starting a farm restores its newest valid snapshot, or creates a fresh colony if neither copy validates.

Tap a direction, A or B while watching to select a random worker; a ring marks it. The eight D-pad directions steer the selected ant, including digging through blocking soil. With no directional input it holds position. A alone moves it forward along its stored body direction and digs when blocked. Excavation retains the normal once-per-four-colony-ticks limit. Autonomous target selection and chamber digging pause for the selected worker; other workers continue autonomously. A fresh B press returns to watching. Selection expires after 100 colony ticks without input.

Hold B for eight normal simulation frames to mute; a later fresh button press unmutes. During a cave-in, ant movement, aging, births and selection/mute controls pause. Held input still updates the random seed. Buried ant pixels appear light against dark soil.

## Build

Use [Waterbear 0.26.0](https://github.com/wtetzner/waterbear/releases/tag/v0.26.0) from this directory:

    ./build.sh

The script increments `BUILD_NUMBER` after a successful assembly and writes the next ROM as `colony-bNN.vms`. It refuses to overwrite an existing numbered ROM. Farm generation happens only after choosing a farm.

## Implementation

- The LCD bitmap is the terrain map. Each simulation frame removes the ant and selection overlays with XOR, updates terrain, then restores the overlays. Timer 0 is polled, targeting roughly 10 normal ticks per second and 30 cave-in row ticks per second. The P3 controller interrupt is serviced. The CPU uses the fast RC oscillator at 1/6.
- Bank 1 holds up to 21 four-byte ant records at `$40–$93`. Three bytes pack position, age, the heading field, tail direction and fractional-step phase; the fourth stores a coarse target X/Y point. Autonomous workers derive a 16-way bearing from a persistent target. They prefer an open target-directed X step, then an open Y step; if neither is available, they try the direct bearing and excavate blocking soil. Odd headings alternate adjacent directions with a 2:3 cadence.
- Within one pixel of a target on both axes, an autonomous worker clears a 3 × 2 chamber spanning its own row and the row above, then chooses another target outside that arrival range. Movement through open cells is available every colony tick. Each ant may excavate at most one cell every four colony ticks, staggered by record position. Targets wrap horizontally and their coarse Y coordinates span rows 10–31; targets inside soil are allowed. The shared ground starts from the generated terrain and is recalculated from the deepest topmost soil point across the 48 columns after each moving collapse sweep or surface pass. Empty columns and bottom-row-only columns do not lower it. The value is derived again after loading a saved farm, so snapshots need no format change.
- Fresh terrain fills rows 10–31, then opens a shaft at X=24, rows 10–18, and a starter chamber at X=23–25, rows 19–20. This leaves 1,041 soil pixels. One worker starts at (24,16). Ant movement can use all on-screen rows.
- Every fourth colony tick probes a random worker's neighborhood. A fully open, horizontally wrapped 4 × 4 room starts a cave-in with its exclusive floor one row below the room's lowest empty row. Otherwise, an open 3 × 3 room has a one-in-four chance to spawn a worker if there is capacity, both body cells are free, and timing permits. A late frame suspends births until 32 on-time normal frames have elapsed. Workers age with roughly 1/256 probability per colony tick; the final worker does not age out.
- Each successful excavation moves one soil pixel to a randomly chosen open top-row column, falling to the first support or the bottom of the screen. Landing cells occupied by ants or matching the excavation source are rejected. Every 48 normal colony ticks, a surface pass visits each column's topmost soil cell, settling it vertically or rolling it one cell toward the already-visited side when space permits. It repeats full-width sweeps in alternating directions until no soil moves. If the top row is completely full, excavation requests a cave-in centered on the column with the most empty cells in rows 10–31, with exclusive floor 31. The first sweep starts after the ant update returns.
- Cave-ins process one source row per frame, scanning upward inside a fixed inverted triangle. Twelve scratch bytes cache the source and destination rows; six more hold the destination cone mask. Straight falls run before randomized diagonal falls. Source row 31 is skipped because it has no on-screen destination, including when a bottom-edge room sets the exclusive floor to 32. Later sweeps skip settled lower rows and continue until a complete sweep moves nothing. Autonomous buried workers then try to dig free. Loading an in-progress slide restarts its sweep from the saved floor.

## Saves and sound

Each farm has two alternating three-page snapshots in 24 reserved 128-byte flash pages beginning at `$4000`. Each snapshot stores 192 terrain bytes, all 84 ant bytes and 18 simulation fields. Page 0 contains a four-byte header and 124 terrain bytes; page 1 contains the remaining 68 terrain bytes and the first 60 ant bytes; page 2 contains 24 ant bytes, the simulation fields and a checksum trailer.

The farm autosaves every 100 simulation frames, including cave-in frames, and on the VMU exit request handled by the live simulation. Selecting any farm resets its autosave countdown. Newest-copy selection uses the wrapped sequence difference, including rollover from 255 to 0. Writes go to the inactive copy, verify each page, and commit page 0 last. If a write fails, the active copy remains selected. Exiting through an external process termination does not run this save path.

The BIOS parameters at `$7c–$7f` and staging buffer at `$80–$ff` overlap the final ant records in bank 1. Snapshot operations preserve all ant bytes in bank-0 RAM at `$10–$63`, below the BIOS write flag and stack. Saves serialize ants from this shadow; loads preserve restored ants while repainting terrain. BIOS wrappers disable interrupts during calls and restore the oscillator, table pointer and RAM bank afterward.

Soil drops, births and deaths use short Timer 1 tone patterns; death descends through three notes. Ordinary movement and cave-ins are silent. Muting stops the current pattern and clears queued sound. Emulator snapshot behavior is tested below; physical VMU flash persistence, BIOS compatibility and audio remain unverified.

## Regression tests

The focused tests assemble the current source and link against a locally built [VeMUlator](https://github.com/libretro/vemulator-libretro) core. They require Waterbear, Python 3, a C++ compiler and the emulator's object files:

    git clone --depth 1 https://github.com/libretro/vemulator-libretro
    make -C vemulator-libretro
    python3 tests/collapse.py "$PWD/vemulator-libretro"
    python3 tests/collapse.py "$PWD/vemulator-libretro" --fixture tests/controller.cpp
    python3 tests/snapshots.py "$PWD/vemulator-libretro"

The harnesses depend on the emulator's internal interfaces and RAM layout. These three suites passed for build 70 using the local VeMUlator core; other core revisions may require harness changes.

- **Collapse:** 550 deterministic cases across different densities, cone depths, horizontal seams and the LCD bank boundary, including 48 cases with exclusive floor 32. Ground-surface regressions cover rising and falling profiles, empty columns, an entirely empty world, and a bottom-row-only column. Two cases exercise real ant-update and habitat collapse triggers. Checks cover soil conservation, row-pair and cone bounds, shortened sweeps, termination and the absence of legal falls after settling.
- **Controller:** selected workers hold without input, follow all eight D-pad directions, use their own facing direction for A and resume autonomy after deselection. Also checks held-input seed updates, input sampling during slides, release handling and selection timeout.
- **Snapshots:** 24 round trips across all four slots with all 21 ant records populated, alternating copies, sequence rollover and 14 sequence-boundary cases, exact ant/metadata offsets and fresh emulator instances loaded only from saved flash. Also checks sampled payload/trailer corruption, fallback after an invalid commit, 96 injected write failures, live-ant preservation and clearing both copies. This exercises VeMUlator's BIOS emulation, not a physical VMU BIOS.

The older `runtest` / `test.cpp` full-simulation harness is not current. It expects `colony.vms`, treats splash/menu frame changes as colony frames, assumes 1,056 soil pixels and expects unshortened collapse sweeps. Update those assumptions before using it to assess the current simulation. Full startup-to-gameplay and InfiniPlay integration checks remain outstanding.
