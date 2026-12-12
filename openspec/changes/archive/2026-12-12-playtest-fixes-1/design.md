# Design: playtest-fixes-1

- **D1. Redraw the ground, do not paint over it.** The band's cells already change in the live grid (`TideKeeper._apply`); only the view did not follow, because `TerrainView` rebuilt when the grid object or its cell count changed and the tide rewrites cells in place. `GridTerrain.revision` is raised by the keeper; the view rebuilds when it differs. A rebuild is the same work as the island's first draw, four times a day. Rejected: art for the band in the keeper (a second copy of the shore rules); a tile set of "wet sand" squares (still squares against the island's rounded shore).
- **D2. The turn's warning on the band is gone.** The stepped water creeping over the band was drawn with the same squares. The tide mark on the rocks, the clock row's tide mark and the HUD's notice still warn. A drawn warning on the band can come back with art.
- **D3. Under the target, two lines at most.** While working, the lines that tell what is missing or which stage it is are not needed: the player is already doing it. The first line keeps the ring; the bar keeps the progress. 14 px under the target's origin clears the built thing and the work marks, which are drawn over it. Over a player (a revive, a give) the prompt stays above the head as before. At the HUD's edges the prompt's bounds still win.
- **D4. The plate.** The old bubble was Pixelify Sans 8 px with a 2 px black outline, in the world, with nothing behind it: thin strokes swallowed by their own outline over sand. The HUD's panels are already readable over every ground and at night, so the bubble uses their font and colours. It stays in the world (it follows the speaker), so the night tint still falls on it; the plate keeps the contrast.
- **D5. Time to read.** 2.5 s fits "¡Dale!" and not a sentence. A line stays the longer of the time it was given and 1.5 s + 0.07 s a glyph (a 46-glyph line: 4.7 s).

## Reference games

`reference/` is not cloned in this checkout, so no file of the three roguelikes was read for this change; none of it is a game rule. Don't Starve Together (wiki page "Controls", section on action prompts, read earlier for `tool-verbs`): its action text sits beside the cursor, away from the thing acted on; the idea kept is only that a prompt should not hide what it names. Nothing copied.

## Tests

`test_playtest_fixes_1.gd`, three cases, each with one player offline. Written after the code and not seen failing first. The look itself was checked in captures (`tests/manual/capture_shore.tscn`, new).
