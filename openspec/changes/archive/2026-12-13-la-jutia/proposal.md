## Why

`el-lazo` (2026-12-13) set the snare and the net on the sand overnight, but they catch only land crabs. The hutía already lives in the scrub of the *monte* set piece, its raw meat is its loot, and its own hint says the snare takes it in hand. TASKS.md has asked since content-batch-4 for the hutía to join the snare's `trap_catches`. So a player who knows where the hutías sleep can set a noose there for the night and find meat at dawn without running one down.

## What Changes

- **The snare catches hutías.** The snare's `trap_catches` lists the hutía after the land crab. A hutía that came within 8 tiles of a set snare during the night can be the dawn's catch, on the same odds, wear and hold as a crab. A snare that noted both a crab and a hutía catches one of the two, by the dawn's second roll.
- **Not the net.** A net laid flat on the sand still catches only crabs. It is a cast net, not a noose.
- **The catch is practice.** Taking raw hutía out of a trap is Pesca practice for a trap's catch, as a crab is. A hutía caught by hand drops its meat with no hold, so that is still not practice.
- **Its hint says so.** The hutía's album hint adds that a snare set at night by its scrub catches it too.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crafting-inventory`: a new requirement, "A snare catches a hutía", beside `el-lazo`'s trap requirements.

## Impact

- Data only: `items/snare.tres` (`trap_catches`), `practica_tuning.tres` (`trap_catches`), `creatures/hutia.tres` (the hint). No script changes.
- Tests: `test_la_jutia.gd` (1 player, offline, a real reef).
- The run bot never sets a trap, so its bands don't move.

## Solo

One offline player sets the snare in the scrub, and a hutía stands near it through the night. At dawn there is raw hutía beside the snare, and taking it is Pesca practice. Nothing needs a teammate.
