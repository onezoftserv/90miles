# Tasks

Rebuild: `python -I tools/art/creatures.py` (with the packs; without them, a recipe holding only the eight hand sheets builds the same files), then `godot --headless --path game --import` twice, the smoke run and GUT.

## 1. Review

- [x] 1.1 Capture every creature, object, screen and icon in play (`tests/manual/capture_art_review.tscn` and the existing capture scenes under Xvfb) and rank what looks bad; write `docs/art-pass/review-2026-12-12/README.md`.

## 2. Frames

- [x] 2.1 Draw the hutía, stray dog, tied dog, gull colony, moray, man o' war, picúa and El Tigre sheets in `tools/art/fixes/creatures/` and add them to `creature_sheets.json`.
- [x] 2.2 Build them, write their `_frames.tres`, add their art entries (design D2) and licence blocks.
- [x] 2.3 Set `sprite_frames` on the seven creatures and point El Tigre at its own frames.

## 3. Look

- [x] 3.1 `CreatureLook.animation_key()`: `sleep` while asleep, the stir step for a creature without a brain (design D4).

## 4. Tests

- [x] 4.1 `test_art_bestiario.gd`: frames and entries for all eight, El Tigre's own frames, each state's pick, sleep and stir, the shape fallback, and a 1-player offline test.
- [x] 4.2 `test_noisy_nests.gd` and `test_perro_flaco.gd`: the colony and the dog draw no shape now.
- [x] 4.3 Import twice, smoke, the art checks and the creature tests pass; CI runs the full suite.

## 5. Shots

- [x] 5.1 After captures with the gallery, before/after sheets in the project files under `art-review/`.
