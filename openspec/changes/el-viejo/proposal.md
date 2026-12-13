# Proposal: el-viejo

## Why

TASKS.md lists "Bosses: old crocodile nest" as the last creature boss not built (the tiger shark is `el-tigre`, the cutter `el-guardacostas`). BESTIARY's "Old crocodile (mangrove boss)": 80 damage, needs 6 hits, guards the repairable boat, leaves the nest at dusk to hunt (90 s to work the nest), or a pile of 5 cooked crabs puts it to sleep for a night; one tuning for every party size.

## What changes

- **El Viejo** (`resources/creatures/el_viejo.tres`), a bodied boss with a boss bar, on the mangrove chain (`mangrove_maze`) beside the stranded skiff POI (`esquife_varado`), once a run.
- **`NestGuard` brain** (`CreatureData.Behavior.NEST_GUARD`): GUARD sunk by the nest; RISE (a 1.2 s tell) at anyone within 2 tiles, creeping or not; LUNGE for 80 and bleeding if they stayed; SINK for its retreat; HUNT away from the nest for 90 s once each dusk, then RETURN; six landed hits while it is up DRIVE it OFF for 120 s; five cooked crabs (an ITEM_FED counter, CALM, count 5) and it sleeps 360 s, a full night.
- **The spawner** honours two rule fields that existed but were never read: `chain_ids` (the travel's chain id) and `poi_ids` (spots on the rule's terrain nearest each named POI's anchor, within 6 tiles; a layout's route starts that name a POI count, which is how the mangrove marks its skiff).
- Art (`el_viejo.png`, eight 48×24 frames), an apunte, two feat lines (driven off, killed).

## Capabilities

- `creatures-ai`: ADDED "The old crocodile guards its nest".

## Solo

Same numbers alone: the lunge, the six hits, the dusk hunt and the five crabs are all reachable by one player. `test_el_viejo.gd` runs every rule with exactly 1 player, offline.

## Impact

The mangrove island, its skiff POI and the chain id come from the island types thread. The content validator fails until they are on main, so this change merges after the mangrove.
