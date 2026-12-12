# Tasks

Rebuild: a recipe holding only the still's sheet, `python3 -I tools/art/structures.py --recipe <it>` (the packs are not needed for hand sheets), then `godot --headless --path game --import` twice, the smoke run and GUT.

## 1. Frames

- [x] 1.1 Draw `tools/art/fixes/structures/destilador.png` (five 16x13 frames) and add its sheet to `structure_sheets.json`.
- [x] 1.2 Build it, write `destilador_frames.tres` (one still frame per look) and its licence block.

## 2. Drawing

- [x] 2.1 `SolarStill.look()` from `cups` and `dripping` (design D1); `_draw()` draws it with `PropLook` at `ART_FOOT_PX` (D3); the colour constants go; the class comment says daylight.

## 3. Tests

- [x] 3.1 `test_art_destilador.gd`: one frame per look on its own sheet, the look each state picks, the anchor, and a 1-player offline test.
- [x] 3.2 Import twice, smoke, the art tool tests, the still's tests (`test_agua_dulce_solo`, `test_art_destilador`) and `test_art_sim_invariance` pass; CI runs the full suite.
