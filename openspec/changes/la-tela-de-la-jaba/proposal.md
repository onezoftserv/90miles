## Why

Going on with a kept run lost the jaba's cloth, or the empty cooler, of a bundle the player had brought in the bag and opened by hand. `lo-que-iba-en-la-balsa` gave them back for a raft's cajón only. Reproduced with one player, offline.

## What Changes

- **Kept:** the cloth and the empty cooler of a bundle opened out of the bag, under the same rule as the cajón: only as many as are still about.
- **Party:** they go to the one whose bag held the bundle, a guest who came back included. A bundle still sealed gives none.
- **Solo:** the rule is the same for one player offline.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `core-services`: ADDED "Going on keeps what a bundle of the bag left".

## Impact

- `scripts/run/{run_save,party_save}.gd`.
- Tests: `tests/unit/test_la_tela_de_la_jaba.gd`.
