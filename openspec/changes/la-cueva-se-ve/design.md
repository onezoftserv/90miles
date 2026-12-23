# Design

## Reference games

- **Shattered Pixel Dungeon**, `tiles/CustomTilemap.java`: a picture larger than a tile laid over cells whose rules do not change. Borrowed: the cave is a picture over shade that was already there; nobody is blocked by it.
- **Brogue CE**, `describeLocation` in `Movement.c`, and **DCSS**, `feature_description_at` in `directn.cc`: whatever the rules know of a cell can be read by looking at it. That is the rule broken here. They tell it in words, one cell at a time; a game in real time has to draw it. Rejected: a signpost at the cave.
- **Don't Starve Together** (wiki pages "Caves" and "Sinkhole"): the way down is a landmark that is seen from far off, and bats belong to it. Borrowed: a landmark as tall as a house, and the bats, drawn only.

## D1. A building's picture, by the rules buildings have

`ShelterArtData` already puts a picture over an island's shade by its chain. The cave takes that road: origin on the back edge of the shade, 96 x 72, see-through round who stands behind it, no solid cell. `NpcPlacement.hidden_cells` counts the ground behind any roof as hidden, so nobody was ever stood there.

A reef may have other shade: the car run aground, a stall. `ShelterArtData.caves` names the chains whose picture is a cave, and for those the picture stands over `TideBand.cave_roof` only: the shaded cells on rock that are no route's starter, and the shaded ones joined to them. The blue hole has no cave and gets none.

Rejected: `stands = true` on the POI, as the radio cave has. It changes the island's text, and every reef of every seed would be dealt again.

## D2. The hollow is in sight

`TideBand.chamber` picked among all the rock 2 to 4 tiles from the shade. The picture now hides part of it: four rows up from the back of the roof and a cell past each side. Those cells are left for when there is no other room. The same goes for the tide mark. This holds for the radio cave too, whose picture is as big.

## D3. Nothing grows over it

The plants are laid from the island as it was generated, which does not know the hollow. `GrowthView.LAID_GROUP` already clears what grows under a raft set ashore later; the tide's keeper joins it and says its ground with `laid_on`. Drawing only.

## With one player

All of it is the same with exactly 1 player, offline: the picture, the hollow and the plants are worked out on that player's own machine.
