# Tasks

Rebuild: `python -I tools/art/mood.py`, `python -I tools/art/structures.py` (with the packs; without them, a recipe holding only the two new hand sheets builds the same files), then `godot --headless --path game --import` twice, the smoke run and GUT.

## 1. Frames

- [x] 1.1 Draw the hand sheets: chamber and post in `tools/art/fixes/structures/`, the seven effects in `tools/art/fixes/mood/`; add them to `structure_sheets.json` and `mood_fx.json` (design D1).
- [x] 1.2 Build them, write their `_frames.tres` (one still frame per look) and the licence blocks.

## 2. Drawing

- [x] 2.1 Tracks, chamber and post, flare and flame, glint and compass draw their frames from `_draw()`; colour and shape constants removed, except the ones other code uses (design D2 to D5).

## 3. Tests

- [x] 3.1 `test_art_lo_que_falta.gd`: one frame per look on each sheet, the facing and needle rounding, the glint's step and a 1-player offline test.
- [x] 3.2 Import twice, smoke, the art checks and the tests of every redrawn node pass; CI runs the full suite.
