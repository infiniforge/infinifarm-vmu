# Version 2 status

The source now includes the splash page, four-farm menu, 16-way autonomous movement with eight-way player steering, procedural event audio/muting, alternating flash snapshots, and 100-frame autosaves. Farm selection now starts a fresh colony directly, and autosaves every 100 frames. Temporary 16-tick diagnostic pings have been removed. Flash writes now use the BIOS completion mode, reset the table pointer and RAM bank after BIOS calls, and verify each page before committing; runtime verification remains pending.

## Build and verification
- Build with `waterbear assemble colony.s -o colony.vms`.
- The current regression fixture has been updated for three-byte ant records, but it has not been run.
- Verify BIOS flash reads/writes and persistence across restart in VeMUlator and on a VMU. The app reserves 24 pages beginning at ROM offset `$4000`; compatibility with flash allocation and BIOS variants remains to be confirmed.
- Verify Timer 1 pitch and mute behavior on hardware. The emulator may not produce audible PWM.
- Verify splash/menu timing, farm switching, D-pad mapping, 16-way cadence, and seam collision behavior.
