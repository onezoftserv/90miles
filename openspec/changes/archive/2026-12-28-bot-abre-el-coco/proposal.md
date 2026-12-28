## Why

A replay with notes of a four-player bot run on a Windows laptop shows a bot kneeling beside a friend on the ground with a closed coconut and no blade. It offered the coconut every two seconds until the friend died, and tried nothing else. A person borrows a teammate's knife.

## What Changes

- **The bot stands a friend up only with what it can open.** A closed coconut without a blade is passed over for the next thing it carries.
- **It borrows the blade.** With nothing else that revives, it takes a teammate's blade by the game's own hand-over, as it does when thirsty, and then opens the coconut.
- Nothing in the game changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `build-verification`: a new requirement for the run bot.

## Impact

- `tests/helpers/run_bot.gd`; `tests/unit/test_el_coco_cerrado.gd`. Runs with one player play as before.
- Balance tables: hardly moved. The careful policy with four players, seeds 1-30, old and new: 9 runs differ, 19 wins both ways, 78 and 83 players alive at the end.
