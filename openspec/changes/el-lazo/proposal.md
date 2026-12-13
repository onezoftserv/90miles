# Proposal: el-lazo

## Why

The snare and the cast net were drawn in content-batch-4 with the `TRAP` capability and a list of the creatures they catch (`trap_catches`: the land crab), and their own words say what they are for: "Se deja de noche y se reza pa' que amanezca algo dentro" (the snare), "de noche se deja pa' los cangrejos" (the net). ITEMS.md lists the snare as "Catches hutía, crabs overnight". Nothing ever read `trap_catches` ("Only stored here", ItemData): a snare can be pressed on a cornered hutía (the tool verb `catch`), but neither tool can be left anywhere, so the overnight half of TASKS.md's `fishing-traps` was never built. The owner listed fishing and traps among the big v1 pieces still missing (2026-12-13). The fishing half shipped as `la-pesquera`; this is the traps half.

## What Changes

- **Set it on the sand.** With an item that traps (the `TRAP` capability and at least one creature in `trap_catches`) in hand, standing on beach, dune or scrub, interact is a 1.5 s hold ("Armar trampa con" + the item's name). The item leaves the hand with the uses it has and lies where the player stood as an ordinary pick-up: anyone takes it back with a press, uses and all. The net keeps its first verbs: thrown at a thief in range, cast in the shallows; it is set only on the sand.
- **The night fills it.** The host counts the night each set trap lies there and notes the creatures of its list that came within 8 tiles of it during that night (the land crabs that come out of the sand). At the step from night to dawn, a trap that lay through at least 60 s of night and was visited by one of them catches it on half the dawns, times the Pesca luck of whoever set it (la-nasa's rule). A catch is that creature's loot (a land crab: one raw crab), thrown out beside the trap, taken with a 1 s hold; taking a catch out of a trap is Pesca practice like the lobster's. Each catch wears the trap once; a trap worn to nothing is gone, its catch still there.
- **No crabs, no catch.** A trap on an island where none of its creatures came near that night catches nothing; nothing is invented. Taking the trap back before dawn ends its night.

## Capabilities

### Modified Capabilities
- `crafting-inventory`: ADDED "Setting a trap", "The net is set only on the sand", "A set trap is a pick-up", "The night a trap counts", "The dawn's catch", "A catch wears the trap", "A trap's catch is practice".

## Impact

- Data: `food_tuning.tres` (group "Traps overnight": terrains, holds, the night needed, the visit reach, the chance, the wear); `practica_tuning.tres` (`trap_catches` gains `crab_raw`); `hud_text.tres` prompt verb `trap_set`.
- Code: `HandWork` gains the verb SET (what the hand does, the hold, the host's work); a new `TrapKeeper` node, child of the session on the host, made when the first trap is set, counts the nights and settles the dawns; `FoodTuning` fields.
- Tests: `test_el_lazo.gd` (exactly 1 player, offline, on a real reef), `test_el_lazo_net.gd` (host and client).
- Docs: ITEMS.md (snare, net), TASKS.md (`fishing-traps` done).

## Solo

One player sets a trap, waits out the night (or sleeps it off) and empties it alone. No bench, no teammate, no second peer. Tests run with exactly 1 player, offline (`test_el_lazo.gd`).
