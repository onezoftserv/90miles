## Context

The hut is a lean-to drawn on the north edge of its shaded cells, its roof over the row behind. The raft leans 24 px from its cell toward the land, so its far end is 56 px away, and a hand reaches 24.

## Decisions

- **D1, shade behind the hut is layout data.** `roof_back_rows` (1 on the sandbar, its twin bars and the hidden cay) shades the land behind the shelter's top row through `GridTerrain.structure_shade`, which is already "shade and cover, but open to the rain". It is not taken from the art data: art never changes the simulation. Rejected: more hut cells, which would move the drawing, the spawns and the NPCs who stand by them.
- **D2, distance to a line.** `Interactable.distance_from` measures to the nearest spot of the line the parent gives (`reach_span`), else to the point as before. The picker, the hold, the host's deposit and the work all ask it, so the prompt and the host agree. The line is worked out from the terrain each time, as the drawing's lean is.
- **D3, the launch keeps its cell.** The finished raft has two points, work and launch, told apart by which is nearer. Only the work point grows, away from the launch.

### Reference games

- Shattered Pixel Dungeon and Brogue CE put one thing on one tile (`Level.map`, `pmap`), so what is drawn is what counts. That is the rule kept here for things larger than a tile.
- DCSS the same (`env.grid`). Nothing borrowed beyond the rule.
- Don't Starve Together (wiki: Boats, Shelter): shade is a radius round the trunk or roof the player can see. Borrowed: standing by what looks like cover is cover. Rejected: a radius, since our shade is by cell.

## Risks

- One more shaded row hides a player from the patrol by day. They are already drawn under the roof there.
