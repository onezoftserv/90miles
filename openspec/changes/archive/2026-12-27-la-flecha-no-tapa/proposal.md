## Why

`la-pantalla-responde` put a red flag with three walking chevrons at the end of the crossing's row, on the side to row, and promised that it covers no word. It keeps that promise with the letters as they come. With "Letra: Grande" it does not: the flag still asks how wide the words are in small letters, finds room that is not there, and lies over the words. A whole run played with large letters showed it over the waterspout's call, "¡Una tromba por la izquierda! ¡Vete pa' la derecha y rema!", which is the one line on the crossing that has to be read at once.

## What Changes

- The flag measures the words in the letters they are written in.
- With large letters a line that carries the flag is broken into rows that leave the flag its place, so it stands beside the words and stays clear of the raft's window.
- With the letters as they come nothing changes, and a line without a flag keeps the whole row in both sizes.

## Capabilities

### New Capabilities

### Modified Capabilities
- `crossing`: a new requirement beside "A called danger is marked", "The danger's flag beside large letters".

## Impact

- `game/scenes/crossing/crossing_hud.gd` (`line_width`, `line_rows`, `_answer`), `game/scripts/ui/danger_mark.gd` (`flag_px`).
- Tests: `test_la_pantalla_responde_solo.gd`. Drawing only: no danger, time or side changes.
