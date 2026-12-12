# playtest-fixes-1

## Why

The owner played a run by hand on 2026-12-11 (Windows) and reported three things about what is on screen:

1. "the beach looks broken" (screenshot: square sand tiles with a pale edge standing in the water along the shore).
2. "the text while building the raft covers the animation".
3. "the text when the character talks is too hard to read".

## What changes

- **The tide band is the island's own ground.** `mareas` drew the uncovered band as flat squares over the sea until it had art. The island's `TerrainView` now draws the live ground again at each turn of the tide, so the band is beach with the island's own shore foam at low tide and shallows at high tide. The keeper keeps only wet specks on the band.
- **The prompt steps aside while the player works.** While the local player holds a timed interaction or builds at a site, the prompt is its first line (and the progress bar when there is one) and sits under its target instead of over it.
- **Spoken lines can be read.** A speech bubble is the HUD's font in cream on a dark plate with a cream edge, as wide as its words up to 160 px, stays at least 1.5 s plus 0.07 s a glyph, and goes above an interact prompt that lies where it would be drawn.

## Impact

Drawing only, on every peer; nothing in the simulation changes and nothing new is synced. Solo is the same code. `GridTerrain.revision` is new (a counter the tide raises).
