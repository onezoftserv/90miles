# Proposal: las-plumas

## Why

`docs/ISLANDS.md` §5 gives the rocky key's bird colony three things: "Eggs ×40, feathers, gull swarms". `la-piedra` built the eggs and the gulls, and the key's "Not yet" line and `TASKS.md` still list the feathers.

The feathers also fill a gap the key has had since it was built. The rocky key is bare rock: no palm, no plant, no grass. Dry grass is the only tinder in the game, and it grows on the sandbar, the coast cay and the reef's scrub, never on the rock. A party that lands without grass cannot make any fire there: no fogatica to distil seawater, no fire to roast the fish or the iguana, and no beacon on the cliff, which `la-candela-del-farallon` just made the surest way to call the fishing boat. Gull feathers are dry, light and burn fast, so the colony can be the rock's own tinder.

## What Changes

- **Gull feathers.** A new material, `plumas` ("Plumas de gaviota", "Gull feathers"):
  - It carries the tinder tag, so one feather lights a fogata, a fogatica or the raft's stove, as one dry grass does.
  - It stacks to 10 and weighs 0.1. It has no use of its own and no hold to take.
  - Its text jokes about the burnt-feather stink.
  - It has its own hand-drawn 16×16 icon.
- **Where they lie.** The bird colony lays 4 feathers among its nests, on cliff top or rock within 4 tiles of the colony, one unit to a cell. They come back each dawn, like the eggs. The quarry has no birds, so it has no feathers.
- **Laid last.** The feathers are laid after every other pick-up of the island, with the pick-ups' own dice, so every rocky key keeps every POI, egg, driftwood stick, rain cup and route it had on every run seed. Only the feathers are new.
  - The creature posts, which keep clear of pick-ups, do move: on a given seed the gulls and iguanas stand elsewhere.
  - This needs one new field on a spawn row, `laid_last`: a POI's loot row marked with it is laid after the island's ambient rows and starters.
  - Such a row lays as many units as fit and never costs the island an attempt.
- **The run bot.** No new rule. It already picks up the nearest tinder when it needs a fire, so on the rocky key it may now take a feather.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crafting-inventory`: ADDED "Gull feathers" (the item: a tinder, its numbers, its icon, its text).
- `island-generation`: ADDED "The bird colony's feathers" (4 on the colony's cliff top or rock, back each dawn, laid last so nothing else on the key moves, none on the quarry).
- `content-data`: ADDED "A loot row laid last" (the spawn row's `laid_last` field and how the generator lays such a row).

## Impact

- **Code:** `SpawnEntryData.laid_last`; `PoiPlacer`, which keeps such rows and lays them (`place_last`) with the pick-ups' dice; and `IslandGenerator.attempt_island`, which calls it after the starters.
- **Data:**
  - New `items/plumas.tres`.
  - A second loot row on `pois/colonia_de_aves.tres`.
- **Art:**
  - New `tools/art/fixes/items/plumas.png`, drawn by hand.
  - Its entry in `tools/art/item_icons.json`.
  - The built `game/assets/art/items/plumas.png`.
  - A licence block in both licence files.
  - The icon count in `tools/art/test_items.py`, re-pinned with a dated comment.
- **Tests:**
  - New `test_las_plumas.gd`: the item and its tag, the colony's row, the late row on rocky keys over many seeds (nothing else moves, the quarry has none), and a feather lighting a fogatica.
  - New `test_las_plumas_solo.gd`: one offline player on a rocky key picks feathers at the colony and lights a fogatica with one, holding no grass.
  - Updated: any test that pins a rocky key's island text or hash.
- **Docs:** `docs/ISLANDS.md` §5, `docs/ITEMS.md` (Materials), `TASKS.md`.
- No new autoload, no sound, nothing in `backend/`.
