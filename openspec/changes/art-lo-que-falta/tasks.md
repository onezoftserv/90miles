# Tasks

Rebuild: `python -I tools/art/mood.py`, then `godot --headless --path game --import` twice, the smoke run and GUT.

## 1. Frames

- [x] 1.1 Draw the hand sheets: the six effects in `tools/art/fixes/mood/`; add them to `mood_fx.json` (design D1). The chamber and post sheets were taken out for `la-marca`'s (2026-12-15).
- [x] 1.2 Build them, write their `_frames.tres` (one still frame per look) and the licence blocks.

## 2. Drawing

- [x] 2.1 Tracks, flare and flame, glint and compass draw their frames from `_draw()`; colour and shape constants removed, except the ones other code uses (design D2 to D4).

## 3. Tests

- [x] 3.1 `test_art_lo_que_falta.gd`: one frame per look on each sheet, the facing and needle rounding, the glint's step and a 1-player offline test.
- [x] 3.2 Import twice, smoke, the art checks and the tests of every redrawn node pass; CI runs the full suite.
