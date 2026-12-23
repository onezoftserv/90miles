## Why

Measured on a Windows laptop in a real window:

- A run being played is saved every 3 seconds (`la-pausa-larga`). One save held the game for 14 ms, on top of a frame of 5 to 7: one or two late frames every 3 seconds, on every island and at sea. Half of it was Windows creating the file.
- The first run to end after the game is opened froze it for 0.7 s. The list of heads to win (`pelos-ganados`) reads every part of every look, all at once, the first time anybody asks for it; the parts went from 34 to 71 on 2026-12-22 and the freeze from 0.25 s. "Tu pinta" opened with the same wait.

## What Changes

- **A run saves behind the game.** What goes in the file is still gathered at once, as text; a thread does the disk's part. Leaving, ending, reading or reporting a run waits for the save on its way, so the last word is always the last.
- **The heads to win are read one part a frame** while the title, a menu or the summary shows. Whoever asks sooner gets the rest read at once, as before.
- **Solo and co-op** alike: the solo run's file and the host's party file. Nothing goes over the net, and no rule, file format or picture changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-shell`: added "Saving a run does not hold the game".
- `endings-progression`: added "The heads to win are read ahead".

## Impact

- `scripts/run/{safe_config,run_save,run_save_keeper,party_save_keeper}.gd`, `scripts/art/pinta.gd`, `scenes/shell/{game_shell,report_screen}.gd`.
- Tests: `tests/unit/test_guardar_sin_tirones.gd`. `tests/manual/screen_probe.tscn` measures the game in a real window.
