# Design

## Decisions

- **D1 Write beside, then rename.** The rename replaces the file in one step. Where a system removes the old file first and the game dies in between, the new one is whole as `.tmp` and is read from there when the file itself is missing.
- **D2 One backup.** A rename can still leave an empty file after a power cut, so the last readable file is copied to `.bak` first. A broken file never replaces the backup.
- **D3 Set aside, not migrated.** A newer build's profile holds things this build can't read. It is copied to `.aparte`, untouched, and this build starts its own.
- **D4 A missing file is a fresh start.** The backup is read only when the file is there and broken, so a player who deletes the profile to start over gets what they asked for.

## Reference games

A technical fix with no mechanic, so Shattered Pixel Dungeon, Brogue CE, DCSS and Don't Starve Together were not consulted.
