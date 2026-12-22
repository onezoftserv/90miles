## Why

The owner asked for a full pass over the art, "fonts" by name (2026-12-22). The game is read in Press Start 2P, whose every letter is 8 px wide whatever it is, so an "i" takes as much room as an "m": sentences are long bands of black, a line of the item strip holds 41 letters, and item lines, effects, names and crafting rows end in "…". The headings are Pixelify Sans, whose "fi" had to be kept apart by hand and whose thin strokes are hard to read over the sea. And a key is "[E]", three more letters among the others.

## What Changes

- Two fonts of the game's own, drawn by hand: a small one for every line and a big one for the logo, headings, window tabs and large text. Same height as before, each letter as wide as it needs, so the same line is about 40 % shorter.
- Every key and button name between brackets is drawn as a key cap, in every text that has one.
- Windows measure their words in pixels instead of counting letters, so more words show whole and fewer are cut.
- Pixelify Sans leaves the game. Press Start 2P stays only as the fallback for a letter the new fonts lack.

## Impact

- Specs: `ui-shell`, `inventory-hud`, `crossing`, `guardacostas-stealth`, `escape-routes`, `content-data`, `art-pass`, `creatures-ai`.
- Code: `tools/art/letters.py` and `tools/art/letters/` (new), the theme, `hud_style.gd`, `letra.gd` and the windows that counted letters. No text, number or rule of the game changes.
