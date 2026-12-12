# Tasks

Rebuild: `python -I tools/art/structures.py`, `python -I tools/art/items.py` (with the packs; without them, recipes holding only the new sheets and the nine hand icons build the same files) and `python -I tools/art/ui.py`, then `godot --headless --path game --import` twice, the smoke run and GUT.

## 1. Art

- [x] 1.1 Draw the raft fittings and tarp sail sheets in `tools/art/fixes/structures/`, add them to `structure_sheets.json`, build them and write their `_frames.tres` (design D1, D3).
- [x] 1.2 Redraw the nine icons and the ripe sea grapes in `tools/art/fixes/items/` inside the 14x14 box with closed outlines and rebuild them (design D5).
- [x] 1.3 Add the `title_raft` piece to `ui_kit.json` and build it (design D4).
- [x] 1.4 Licence blocks for the structures, items and UI folders and their hand sources.

## 2. Drawing

- [x] 2.1 `RaftFittingsLook` draws each fitting's frame, the right fender mirrored (design D2).
- [x] 2.2 `SailPoint` draws the frame for its sail's state through `PropLook`; its colour and length constants go (design D3).
- [x] 2.3 The title screen's `Raft` node bobs between its two frames on its own copy of the window (design D4).

## 3. Tests

- [x] 3.1 `test_art_balsa.gd`: one still frame per fitting and sail look, the fittings drawn from their sheet with the right fender mirrored, the sail's look per state, the title raft's frames and placement, and a 1-player offline crossing with fittings and sail.
- [x] 3.2 `tools/art/test_ui.py` counts the new piece; import twice, smoke, the art checks and the fittings, sail, title and item tests pass; CI runs the full suite.

## 4. Shots

- [x] 4.1 `tests/manual/capture_art_balsa.tscn` frames the title, the beached raft and the sail's states; before (from `origin/main`) and after shots and a before/after sheet in the project files under `art-review/`.
