# Tasks

Rebuild: `python -I tools/art/structures.py` (with the packs; without them, a recipe holding only the fifteen hand sheets builds the same files), then `godot --headless --path game --import` twice, the smoke run and GUT.

## 1. Frames

- [x] 1.1 Draw the fifteen hand sheets in `tools/art/fixes/structures/` and add them to `structure_sheets.json` (design D1).
- [x] 1.2 Build them, write their `_frames.tres` (one still frame per look) and the licence blocks.

## 2. Drawing

- [x] 2.1 `PropLook` (`scripts/art/prop_look.gd`): draw a look's frame on whole pixels, its ground row `foot_px` below the object (design D3).
- [x] 2.2 Each object draws its frame from `_draw()` and names its look from its state; colour and rectangle constants removed (design D2, D4, D5).

## 3. Tests

- [x] 3.1 `test_art_objetos.gd`: one frame per look on each object's own sheet, the look each state picks, the anchor, the four-piece room on the rack and the cloth, and a 1-player offline test.
- [x] 3.2 Import twice, smoke, the art checks and the tests of every redrawn object pass; CI runs the full suite.

## 4. Shots

- [x] 4.1 The gallery draws the flat objects above its fallback floor and the states the old drawing could not show apart; before (from `origin/main`) and after shots and a before/after sheet in the project files under `art-review/`.
