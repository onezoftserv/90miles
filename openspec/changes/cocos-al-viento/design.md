# Design: cocos-al-viento

## Shape

- `CocoDropTuning` (`game/scripts/world/coco_drop_tuning.gd`, a plain `Resource`; not a content-model class) holds every number; `game/resources/coco_drops.tres` is the only place they live.
- `CocoDrops` (`game/scripts/world/coco_drops.gd`, a `Node2D`) is the island's keeper. `SandbarIsland.furnish` adds it to the session at the same path on every peer, beside `PalmSync`, with the palms, their cells, the grid and the island's number. It lays nothing when made. It acts only when `is_host()` (a connected or offline peer that is the server, as `LightKeeper` checks), so a client that runs `furnish` before it is connected does nothing.
- Host, `step(delta)`: the coconuts in the air count down and land; on the rising edge of `gusting()` (the sky's warned or current weather is the tuning's) the squall's count starts over and the dice are seeded from the run seed and the island's number; while it gusts a countdown picks the next drop. `shake()` picks among the palms that hold a coconut, have none in the air, have a dry walkable cell beside them and a living player within reach, then tells every client in the run (`receive_drop(palm_index, at, lands_in_s)`, reliable, host to clients).
- Landing: one coconut comes off `Palm.coconuts` (which `PalmSync` already sends), every standing player within the knock radius is harmed through `SurvivalMeters.harm` by `knock_for(health)`, and `CoopSession.spawn_pickup` lays the item. A palm climbed bare while the coconut fell lands nothing.
- Every peer draws from its own list of drops: the keeper (z −1, flat on the ground) draws the shadow as stacked 1 px rows in `shadow_steps` sizes; its `Falls` child (z 4) draws the item's own icon coming down. Each peer plays the landing cue (`work_wood`, 4 dB down) when its own player is within earshot.

## Decisions

1. **A keeper in the session, not code in `Palm`.** The palm stays a climbable thing; the wind is one place that can be stepped by a test.
2. **Host-laid at landing time, never in `furnish`.** The pick-up goes through `spawn_pickup`, whose spawner shows it to clients and joiners.
3. **The shadow is a message, the count is not.** `PalmSync` already carries the count; the keeper sends only where and when.
4. **Dry cells beside the palm** (below, the two diagonals below, left, right): the trunk's own cell and the cell behind the crown are never used, so the shadow is always seen in front of the palm.
5. **The cue is an existing one.** `work_wood` reads as a thud; a coconut sound of its own is left for the sound pass.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's own notes (`docs/REFERENCE_DST.md`, the DST study). No code, data table, number, name or text is copied from any game.

- **Don't Starve Together** (wiki pages by name, in our own words):
  - *Earthquake*: underground, a tremor makes things fall from the ceiling; each one is announced by a shadow on the ground that grows until it lands, it hurts who stands under it, and what falls can be picked up afterwards. Borrowed: the growing shadow as the tell, the choice it gives (step aside, then collect), and loot that is an ordinary item. Changed: ours is tied to a squall's gusts and to palms that hold coconuts, drops one thing a few times, and its knock is small with a floor. Rejected: damage that can kill, and falling things that are not the island's own stock.
  - *Rain/DST*: the squall as the occasion. Nothing else is used.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: the project's notes record telegraphed hazards one turn ahead (a marked cell before a trap or a boss attack lands) in SPD and DCSS. Borrowed in spirit only: the cell is marked before the effect. Checking their sources is open (tasks.md 4.2).

## Risks

- A coconut on the ground is a pick-up the run bot will take without climbing. The island's total is unchanged, so only the climb's energy is saved; the bot's pinned seed is run in tasks.md 3.3.
- Three coconuts per squall can strip a small island's palms of what a gull's nest guards. If that reads badly, lower `max_per_squall`.
