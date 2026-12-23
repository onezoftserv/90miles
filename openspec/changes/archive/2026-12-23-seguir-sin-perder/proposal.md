## Why

A review of going on with a kept run found nine ways it takes something the player still had, gives back something they used up, or moves the weather. A heavy find beside the raft is fixed in `el-rumbo-puesto`; this change fixes the other eight.

## What Changes

- **Kept:** the cajón's load laid round a raft that came apart, raw food on the rack or the sticks, a set pot with what is in it, and whatever does not fit the bag (laid at the player's feet).
- **Not given back:** a stew eaten since landing, and a car that left the shore.
- **As it was:** the squall's build-up, the hurricane's time left, a passed hurricane, a downed teammate's seconds, and the downed seconds a returning friend bought.
- **Older saves** load: a missing key means what the old code did.
- **Solo:** every rule is the same for one player offline. A teammate's seconds need two.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `core-services`: ADDED "Going on puts things back where they were" and "Going on gives back nothing gone".
- `weather-daynight`: ADDED "Going on is not a restart".
- `coop-networking`: ADDED "A part taken back is whole".

## Impact

- `scripts/run/{run_save,run_save_keeper,party_save_keeper,run_snapshot}.gd`, `scripts/levels/island_travel.gd`, `scripts/world/hurricane_keeper.gd`.
- Tests: `tests/unit/test_seguir_sin_perder.gd`.
