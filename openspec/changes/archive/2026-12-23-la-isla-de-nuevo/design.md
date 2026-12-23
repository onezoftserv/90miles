# Design

## Decisions

- **D1 The base stays.** 640×360 at whole-number scales, 16 px tiles, people of 16×28 in 32×32 frames and 16×16 icons were looked at first, since everything hangs from them. 640×360 lands on 720p, 1080p, 1440p and 4K without a bar or a blur; at 480×270 the HUD and its text no longer fit, and at 960×540 every sheet would be drawn again for a picture that reads smaller on a phone. What was wrong was never the grid. It was what was drawn on it, and the size of buildings, trees and boats beside a person, which the next change takes.
- **D2 The world picks the ground's pixel.** A tile cannot be free of its own grid: four variants of a 16 px tile still read as wallpaper across a beach. So a tile says *where* a ground is, with a flat key colour, and `ground.gdshader` says *what* is there, from a 64×64 fill laid from the island's origin. Neighbours always agree and no variant is picked. Rejected: a big hand-drawn picture per island (islands are generated), and more variants (the seams stay).
- **D3 Two looks and patches.** Each ground's second look (drier grass, darker sand, wet rock) comes in where a low noise passes a cut, with a few cells' width of grain, so patches have ragged edges.
- **D4 The edge line is the shape's.** Rims, lips and faces are drawn in the tiles by corner mask, in real colours, and the shader leaves every colour that is not a key alone.
- **D5 The sea's bands.** The edge that matters, where a swimmer starts to tire, still comes from the depth mask alone. A second mask, distance to land and to the shallows, feeds two bands that are looks: the lagoon and the drop. It is worked out with the rest of the terrain's paint, so an island costs no extra frame.
- **D6 Calm patches.** Two drifting layers over the whole sea read as a regular net. In broad patches only one shows, and the patches drift at a different pace from the water. On a crossing the scroll wraps every 64 px, where the water repeats and the patches do not, so the crossing's sea counts the wraps and hands them to the shader.
- **D7 The painter has no packs.** `ground.py` draws every source from code and a few hand-set stamps, in the master palette's letters, and gives the same bytes each run. Anyone can rebuild the ground from the repository.
- **D8 Palette.** Eleven sea blues that differed by a step or two leave for a ramp per band. The limits the tests hold (land against water, the fin and the swimmer against every band) moved only where the new colours are measured: the beach and the shallows keep 1.45:1 with the wet lip and the foam between them.

## Reference games

The clones in `reference/` are not on this machine; what follows is from the project's own notes and the public descriptions of those games, and only ideas are taken.

- **Don't Starve Together** (wiki pages "Turfs", "World", "Ocean"; `docs/REFERENCE_DST.md`): borrowed, that a ground is a texture painted over the world whose edge frays into its neighbour, so a biome is read at a glance; and that the sea has named depths told apart by colour. Rejected: its hand-inked look and its angle.
- **Shattered Pixel Dungeon**: borrowed, that a level's water is one moving texture under the tiles and the tiles hold the edge. It is what this game already did for the sea; now the ground works the same way.
- **Brogue CE**: borrowed, that the ground's colour varies softly from cell to cell by noise, so a room never looks tiled. Rejected: colour that dances over time on land.
- **DCSS**: its floor tiles pick from variants by a hash of the cell, which is what this game did until now. Dropped for D2.
