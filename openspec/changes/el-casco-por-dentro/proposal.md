# Proposal

## Why

The shipwreck reef's freighter is promised as a dungeon (ISLANDS §8: decks, holds, "falling through rotten decks"). What shipped with `el-carguero` is a sprite three tiles wide with its loot lying round it on the rock. A player walks past it in ten seconds.

## What Changes

- **The ship is real ground.** Half a freighter, 24 tiles long and 11 wide, lies across the reef's east end: her broken bow open on the rock, her stern torn open in deep water. Inside: the balseros' camp, the galley, the captain's cabin, a passage, the hold and the flooded engine room.
- **Walls.** Bulkheads and the hull's sides stop players, companions and creatures. They are the first walls in the game.
- **Rotten decks.** Some plates are rusted through. They hold anyone crouching, and a step or two of anyone upright; more than 0.6 s upright on them and the plate underfoot gives. The player falls into the flooded hold: 10 health and a cut that bleeds. The hole stays, and can be swum across.
- **The loot moves indoors:** nails, cans, the pot and the sugar to the galley, cloth and rope to the camp, the binoculars to the captain's cabin. The amounts do not change.
- **A warning** scrawled at the mouth of the passage says to go on all fours.
- **Two ways aft:** the rotten passage, or a swim round to the open stern, where the sharks are.
- **Solo:** nothing needs a second player, and every rule is tested with one, offline.

Later changes put the captain's chest in the cabin, the dives in the engine room and El ahogado by the bow. The yacht graveyard variant is not built here, but the ship is a data file, so it can bring its own.

## Capabilities

### Modified Capabilities

- `island-generation`: the freighter's hull, loot laid in a ship's rooms, the shipwreck reef's contents.
- `player-movement`: bulkheads stop a step; rotten deck plates.
- `coop-networking`: broken plates on every peer.
- `creatures-ai`: creatures and bulkheads.
- `art-pass`: the ship drawn.

## Impact

New: `HullPlanData`, `FreighterPainter`, `DeckKeeper`, `DeckTuning`, `HullLook`, `resources/hull_carguero.tres`, `resources/deck_tuning.tres`, the ship's sheets. Changed: the terrain list (two kinds appended), `PoiPlacer`, `PlayerBody._move`, `CreatureNav`, `wreck_freighter.tres`, `casco_carguero.tres`, `creature_posts.tres`, the run bot. Tests: `test_el_casco_por_dentro*.gd`.

**Seeds.** Every shipwreck reef changes on every seed. No other island does.
