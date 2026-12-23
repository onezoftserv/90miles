## Why

The game got most of its sounds in two days, and there are more than 550 files now. The bank held each of them, so opening the bank read them all, and the first screen waited. On the owner's PC the bank's part of the start went from 0.06 s to between 0.34 and 0.39 s in the packed game, and the whole start of the game from source took 1.3 s longer than the day before. More sounds are on their way, and a phone reads files slower than a PC.

## What Changes

- The bank says the name of each file and holds none. Opening it reads one file.
- While the title shows, the rest are read on a thread of their own: first the title's tune, then the buttons' sounds, then everything a run plays, and the endings last. The game's own thread only takes over what is ready.
- A sound asked for before its turn is read at that moment, one small file, and heard at once. Nothing is skipped and nothing is late.
- By the time a run starts every file is in memory, as before, unless somebody joins a friend straight from the launch line; and then what is missing is read as it is asked for.
- The first screen may still wait for one file, the title's own tune, because it plays in the first frame.

## Capabilities

### New Capabilities

### Modified Capabilities
- `audio`: "The first screen does not wait for the sounds" added.

## Impact

`sound_data.gd` (`file` and `take_files` instead of `stream` and `takes`, which are still there to be read), `sound_warmer.gd` (new), `audio_manager.gd`, every entry of `sound_bank.tres` rewritten by a script with the same values, and the two tools that read the bank's text (`mix.py`, `run_mix.py`). No sound, level or caption changes, and nothing in the simulation.
