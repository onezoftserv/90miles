# Design: la-marca

## Decisions

- **Structures' pipeline.** Both pieces are scenery with an outline, so they go through `structures.py`: hand pixels in master palette colours, rimmed in the dark tones. The chamber's rim is the dark edge the rectangles already drew.
- **Code still draws what moves.** The waterline climbing the stone, the red ticks of the warning and the water rising in the chamber come from the tide's clock every frame, so they stay drawn shapes over the art. The stone's face is left plain where the waterline goes.
- **The band keeps the terrain's art.** The band has been real beach on the island's TerrainView since mareas, so it needs no sprite. The wet specks on it are a few pixels each; an outlined sprite would rim them black, so they stay drawn.
- **Read from the structures' art data,** like every other structure, so the art check finds the files used and the keeper names no texture path.

## Reference games

Art only, no mechanic. Don't Starve Together's tide pools and marsh were not consulted for pixels (nothing of its art is used); Brogue CE, Shattered Pixel Dungeon and DCSS have no tide marks. Own work throughout.
