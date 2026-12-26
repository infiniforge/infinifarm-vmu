# Status and remaining verification

Current behavior and build instructions are maintained in [README.md](README.md).

## Implemented

- Splash screen and four-farm menu with idle start, saved-slot indicators and hold-A clearing.
- Up to 21 workers with persistent targets, autonomous 16-way movement, eight-way player steering and 3 × 2 target chambers.
- Terrain beginning at row 10, soil-preserving excavation and exclusive cave-in sweeps with shortened subsequent passes.
- A full-width surface settling pass every 48 colony ticks. It alternates scan direction and repeats until no topsoil moves.
- Procedural event tones, B-hold muting and held-input random-seed updates.
- Alternating three-page snapshots, 100-simulation-frame autosaves and saving on the live simulation's VMU exit path.
- Preservation of ant records across BIOS staging and correct newest-copy selection across sequence rollover.

## Verified in the emulator

The focused suites passed for build 70 against the local VeMUlator core. Build 80 includes the later periodic surface settling pass and assembled successfully; the focused suites have not been rerun against build 80.

- 550 collapse cases, including bottom-edge rooms and both collapse trigger paths.
- Controller movement, selected-worker idle behavior, A-facing movement, autonomous resumption, seed updates and selection timeout.
- 24 snapshot round trips across all four slots, all 84 ant bytes and 18 simulation fields, alternating copies, sequence rollover and 14 sequence-boundary cases, flash-only restarts, corruption rejection, prior-copy fallback, 96 injected write failures and clearing both copies.

These fixtures drive selected assembly entry points; they do not establish complete startup-to-gameplay behavior or physical VMU BIOS behavior.

## Remaining work

- Update the legacy `runtest` / `test.cpp` full-simulation harness for the splash/menu, numbered ROMs, initial soil count and shortened collapse sweeps, then run it against the current source.
- Verify splash/menu timing, saved-status display, farm switching and hold-A clearing through the normal application flow.
- Verify flash persistence and reserved-page allocation on a physical VMU, including BIOS variants and interrupted writes.
- Verify Timer 1 pitch, volume and mute behavior on hardware.
- Verify InfiniPlay launch, input and save persistence with the released ROM.
