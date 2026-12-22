# Tasks

## 1. The ship in the ground

- [x] 1.1 `HullPlanData`, `hull_carguero.tres`, `ChainData.hull`; the terrain kinds `ROTTEN_DECK` and `BULKHEAD` in every list that names ground (walkable, glyphs, map ink, terrain art, content checks); verify: the plan's own checks, `test_data_classes`
- [x] 1.2 `FreighterPainter` (D2), its row in `IslandGenerator.PAINTERS`; the grid and shares of `wreck_freighter.tres`; verify: 40 seeds, no fallback, the cells match the plan, both ends open
- [x] 1.3 `SpawnEntryData.room`, the painter's anchors and rooms in `PoiPlacer` (D6); the freighter's loot; verify: every row in its room, nothing else aboard

## 2. Walls

- [x] 2.1 `PlayerBody._move` against bulkheads (D3); verify: stop, slide, a long step, out of a wall, every other ground as before
- [x] 2.2 `CreatureNav`, the companions' walk, anything thrown or dropped; verify: a path by the door, nothing rests in a wall
- [x] 2.3 The rats aboard; verify: six seeds

## 3. Rotten plates

- [x] 3.1 `DeckTuning`, `DeckKeeper` (D4, D5), furnished by `SandbarIsland`; the line and the creak; verify: walk, run, crouch, two plates, three, who breaks nothing, the hole's ground and grids
- [x] 3.2 The sign at the passage, the nail plates' place; verify: both on the plan's spots

## 4. The drawing

- [x] 4.1 The ship's sheets and `HullLook`; verify: the pieces follow the plan, captures looked at

## 5. Solo, co-op and the bot

- [x] 5.1 `test_el_casco_por_dentro_solo.gd` (1 player, offline)
- [x] 5.2 `test_el_casco_por_dentro_net.gd` (host, client, joiner)
- [x] 5.3 The run bot crouches over rotten plates; bands heading the shipwreck, before and after

## 6. Docs and checks

- [x] 6.1 `docs/ISLANDS.md` §8, `docs/ASSETS.md`, `TASKS.md`
- [x] 6.2 Import twice clean, smoke, the four Python tool suites, the full suite, `openspec validate`
