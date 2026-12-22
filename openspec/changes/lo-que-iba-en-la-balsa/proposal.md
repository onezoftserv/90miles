## Why

Going on with a kept run still lost two things that came with a raft. The cajón's bundles came back opened, but without what opening them leaves: the jaba's cloth and the empty cooler. What the hurricane's smash leaves of a raft did not lie there again, and was counted as the player's, so it could bring back an item already used up.

## What Changes

- **Kept:** the cloth and the empty cooler of a bundle opened out of a raft's cajón, whether the landing or the storm took the raft apart or the player opened it by hand.
- **Laid again:** what a smashed raft left that nobody has picked up. It is not the player's until picked up.
- **Older saves** load: a run with no record of leftovers lays none.
- **Solo:** every rule is the same for one player offline.
- **Unchanged:** closing the game at sea still costs the raft and what was on it (la-pausa-larga design D4).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `core-services`: ADDED "Going on keeps what came with a raft".

## Impact

- `scripts/run/{run_save,run_save_keeper}.gd`, `scenes/levels/sandbar_island.gd`.
- Tests: `tests/unit/test_lo_que_iba_en_la_balsa.gd`.
