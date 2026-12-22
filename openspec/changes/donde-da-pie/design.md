# Design

`TerrainQuery.stands_in` names the water a person stands in: the shallows. `MovementModel.step`, with no energy left, moves a body there by its own stroke at `CRAWL_SPEED`, the speed a spent player has on land, instead of by the current. `PlayerBody` does not wind it there: winded means adrift with strokes ignored, and it is neither. The breath comes back as on land.

It still counts as floating (`Move.FLOAT`) for noise, the patrol and the drawing, so nothing that watches the water changes.

Rejected:
- Refusing to build with little energy. It only moves the surprise.
- A line that warns of the current. The current should not take somebody who is standing.

## Reference games
- Shattered Pixel Dungeon, `Terrain.WATER` and `Terrain.flags`: shallow water is walked through; only chasms take you. Borrowed.
- Brogue CE, `T_IS_DEEP_WATER` (`applyGradualTileEffectsToCreature`): only deep water can take things from the pack. Borrowed: the line between the two waters is the rule.
- DCSS, `feat_is_water` against `DNGN_DEEP_WATER` (`terrain.cc`): shallow water slows and nothing more. Borrowed: slow, not adrift.
- Don't Starve Together (wiki: Drowning): the edge of the land is where you are safe, and falling in needs a step off it. Same aim.
