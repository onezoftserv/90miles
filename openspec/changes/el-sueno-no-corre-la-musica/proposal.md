## Why

While the whole party rests the world runs six times faster, and with it every frame's `delta`. The music counted its seconds with that `delta`: a night song of 65 seconds stopped after 11, and its rests, the radio's programmes, the fades and the pauses between an animal's calls all shrank the same way. A review of the rests found it (2026-12-22).

## What Changes

- What is heard is timed by the listener's clock (`EarClock`): tunes, rests, radio programmes, fades, thunder, and the gaps between calls last the same asleep and awake.
- What follows something seen keeps the world's clock: the letters of a line, and the bar of a hold.

## Impact

- Specs: `audio`.
- Code: `game/scripts/audio/ear_clock.gd` (new, one division), and the `_process` of the AudioManager and of the seven that time sounds. Nothing in the simulation changes.
