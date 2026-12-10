# Design: mareas

## Shape

- **`Tide`** (`game/scripts/world/tide.gd`), pure: `is_low(tuning, time_s)`, `next_turn_in_s`, `warn_step`, `stretch_fraction`. **`TideTuning`** and **`TideLoot`** hold every number (`game/resources/tide_tuning.tres`); `problems()` reports an odd or unordered list of turns.
- **`TideBand`** (`tide_band.gd`), pure: `cells(built, tiles)` (breadth-first from the beach over shallows, skipping cells with a pick-up, a drinking spot or a tide pool), `cave_cells` (the layout's shaded cells that lie on rock), `chamber(built, tuning, seed)` and `mark_cell`. The seed is the layout's rows and the journey index, as the buried caches do, so every peer agrees with nothing sent.
- **`TideKeeper`** (`tide_keeper.gd`), a Node2D named `Tide` that `SandbarIsland.furnish` adds to the session on every peer. It makes `live`, a `GridTerrain` copy of the built terrain, and hands it to the session, the island (`terrain`) and the bodies already landed. Each frame it reads the session's climate clock; on a turn it rewrites the band (BEACH or SHALLOWS) and the chamber (ROCK or DEEP) in `live`, enables the cache, and on the host pushes the cells to the creatures' grids, moves stranded creatures and charges players caught in the chamber. It also draws the band, the chamber and the mark.
- **`CaveCache`** (`cave_cache.gd`), an `Interactable`: enabled only while dry and unsearched. The host rolls its contents from the island's seed and tells clients it is open (`receive_cache_open`, and again to a joiner on `join_state_sent`), the pattern of `BuriedCaches`.
- **`CreatureNav.set_tide_cell` and `kind_at`** (additive): the land, dry and cached water grids take one cell's new kind; grids built later read it too.
- **`TideMark`** (`game/scenes/ui/tide_mark.gd`), a drawn Control the HUD's `refresh` places left of the clock window.

## Decisions

1. **A reading of the clock, not a state that is sent.** The clock is already the host's and already resynced; a second message could only disagree with it. "Host-side, synced like the weather" is met by deriving from what the weather sync carries.
2. **A live copy of the ground, never the built layout.** Buried caches, food spots, heavy finds, NPC cells, creature spawns and the run bot all read `built.terrain` on every peer at different moments; if the tide changed it, two peers that furnish a second apart would place things differently. Only the players' ground (`session.terrain`, `body.terrain`, `island.terrain`) and the creatures' world read `live`.
3. **Exposed band cells are BEACH**, not a new terrain: every table keyed by terrain (art, costs, noise, placement) keeps working.
4. **The chamber floods to DEEP.** "Swim out" is then the ordinary swimmer, with no new state. The chamber lies 2 to 4 tiles from the cave's shade so the cell an NPC or a found page takes beside the cave (the nearest dry one) is never in it; a pick-up another keeper happens to lay there is under water at high tide and can be swum to.
5. **The cave is found from the layout**: shaded cells on rock. The generator is untouched and no POI list is needed on clients. The journey's first reef (island 3) is too small for the cave, so it has no chamber.
6. **The swept item is left floating in the chamber**, not destroyed: the cost is a swim back for it or a wait for the next low.
7. **Creatures are moved, not killed.** A stranded creature goes to the nearest cell its domains allow (at most 8 tiles) and forgets its path. Stranding as a mechanic (the man o' war) is later work.
8. **The HUD mark stands outside the clock window.** The window's row is full (the phase words are up to 72 px wide), so the mark takes the 16 px gap between the meters window and the clock window; a test pins that it touches neither.
9. **The keeper never names `SandbarIsland`, `CreatureSpawner` or `Creature`.** The HUD reads the keeper, and the island preloads scenes that read the HUD; naming them made a load cycle ("Busy" on `palm.tscn`). The spawner is asked by node name and property.
10. **The run bot waits out raids past the band** (`run_bot.gd`, dated comment): raid crabs follow dry sand, so the nearest shallows at low tide is no refuge.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's notes (`docs/REFERENCE_DST.md`, the DST study) and general knowledge of the games' structure, in our own words. No code, data table, number, name or text is copied from any game.

- **Don't Starve Together** (wiki pages):
  - *Clock* and *Moon Cycle/DST*: a second, slower cycle shown as a small icon beside the day clock, read at a glance. Borrowed: a mark beside the clock for a cycle that is not the day's phase, with the time to its next change. Rejected: a many-day cycle; ours turns four times a day so one island stay sees it.
  - *Moon Stone*: a place whose event can only be done in a window of that cycle and which shows the window closing. Borrowed: a place open only at one state of the cycle, with visible steps before it shuts. Rejected: waves of enemies and a repair cost.
  - Our note in `docs/REFERENCE_DST.md` ("Borrow a moon icon and a short cycle ... tied to tides") is where the mark was first proposed.
- **DCSS**: the Shoals branch has water that rises and falls over time and changes which cells can be walked (to verify in `reference/` when cloned: the shoals tide code under `crawl-ref/source`). Borrowed: terrain that changes on a timer every creature must path around again. Rejected: tide that kills what it covers.
- **Brogue CE**: deep water makes the swimmer drop things, which float off. Borrowed: being in deep water with your hands full costs an item, recoverable. Rejected: losing it from the pack; ours takes only what is in hand, by a data chance.
- **Shattered Pixel Dungeon**: no tides; its hidden rooms behind a condition are the nearest idea and nothing was taken.
- Open task: read the three sources once `reference/` is cloned and name files and functions here (tasks.md 5.2).

## Risks

- A structure placed on an uncovered band cell (a fire, a trap) stands in shallows at the next high tide; `SitePlacer` reads the live ground and nothing stops it. Left for a playtest.
- The band is one tile: readable but slight. `band_tiles` is data.
- Client and host turn the tide within one clock resync of each other; a player on the band at the turn may be corrected by a step.
- The drawn band and chamber are plain shapes in the master palette, not kit tiles.
