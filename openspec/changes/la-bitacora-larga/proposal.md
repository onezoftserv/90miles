## Why

Version 2 brings the daily run and its records (`docs/v2/daily-seeds-challenges.md`). To compare a player with themself it needs to know what they did before: when, with which oficio, how many they were, at which level, how long it took and how far they got. The profile's log keeps eight runs, and of each only its number, islands, days and end. What is not written in version 1 can never be recovered. The kept run has the same hole: nothing says which build drew the island under it.

## What Changes

- Each entry of the run log also keeps when the run ended, the game's version, the oficio, the size of the party, the Experiencia level, how long it lasted and the furthest mile.
- The log keeps the last 100 runs instead of 8. The Recuerdos page still shows 4, and nothing on screen changes.
- The kept run, solo and co-op, says the game's version that wrote it.

## Impact

- Specs: `endings-progression`.
- Code: `perfil.gd`, `recuerdos_keeper.gd`, `run_save.gd`. The profile's version number does not move: an old file reads as before.
