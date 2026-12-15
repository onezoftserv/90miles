# Proposal: la-marca

## Why

TASKS (wave 3, open) asks for sprites for the tide band, the cave chamber and the posts. The band has been drawn as the island's own ground since mareas (beach tiles at low tide, with their shore foam). The chamber and the tide mark were still plain rectangles drawn in `TideKeeper._draw`: "simple drawn shapes in the master palette until the tide has art".

## What changes

- Two own-work sheets, drawn by hand in `tools/art/fixes/structures/` and built by `tools/art/structures.py`:
  - `structures/tide_mark.png` (16x16): a notched stone post on a rock foot.
  - `structures/tide_chamber.png` (two 16x16 frames): the chamber's floor dry, then flooded.
- `StructureArtData.tide_mark` and `tide_chamber`, set in `structure_art.tres`. `TideKeeper` draws them in place of the rectangles. The waterline, the warning ticks, the rising water as the turn comes and the band's wet specks are still drawn over them.

## Capabilities

### Modified
- `weather-daynight`: the tide's drawing (the mark and the chamber have art).

## Impact

Drawing only: art is client-side and never changes the simulation. Two pngs, two recipe entries, licence blocks in both `License.txt`, two exports.
