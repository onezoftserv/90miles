# Proposal: el-salvavidas

## Why

The rebalance pass (la-medida, 2026-12-12) found the struggling player's runs end at sea: a novice with the top Experiencia level lost most of its runs to drowning. Traced in the run bot's logs, the pattern is always the same: a rock or squall breaks the raft, every rider is thrown in, and a tired swimmer runs out of energy and drowns before the crossing ends, or wades ashore in a last stand and dies there. A raft in this game is planks lashed on inner tubes (`raft` recipe), so when it breaks the tubes are still floating right there. Grabbing one is what a real balsero would do.

## What Changes

- **A broken raft's tubes float on.** When a raft (not a car, board or other vessel) breaks at sea, the first `wreck_floats` (2) riders in the water who wear no float of their own cling to its tubes for the rest of the crossing.
- **Clinging is a worn inner tube for the water's sake:** keeping up costs half the energy and, with none left, the rider drowns at half the rate (`floats.tres` row `raft_wreck`, same factors as `inner_tube` for sea drain and drowning). Swim speed and board holding are unchanged (row factors 1.0): the swimmer still has to make it.
- A rider who already wears a float keeps their own and takes no tube.
- Data: `CrossingTuning.wreck_floats` and `wreck_float_item` (`crossing_tuning.tres` 2 and `raft_wreck`); 0 turns it off.
- Test tooling, la-huida (no gameplay): the run bot runs for scrub when a shore soldier chases it and, once the chase breaks, the careful bot runs on past the soldier's track reach and hides; a bot in a solo last stand uses its own reviving cup, as the prompt tells a player to. This is how el-rastro's tracking got measured.

## Solo

Works with exactly 1 player, offline: the lone rider takes the first tube. 1-player tests in `test_el_salvavidas.gd` (clings and the water takes half; drowns at half the rate). The four-player test checks only 2 of 4 riders cling.

## Capabilities

- Modified: `crossing` (ADDED "A broken raft's tubes").

## Impact

- `scripts/crossing/crossing_tuning.gd`, `resources/crossing_tuning.tres`, `resources/floats.tres` (new row), `scenes/crossing/crossing.gd` (`_grab_wreck` on break, `clinging(peer)`, `_swim` reads the rider's float row).
- `tests/helpers/run_bot.gd` (slip, hide, self revive).
- Host-only state: clients see the same swimmer; no new message, node or autoload.
