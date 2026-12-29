## Why

A four-player bot run (careful policy, seed 9895) ends at the two-hour limit after 28 captures. Its rocky key has neither scrub nor mangrove, the only hiding the bot knows, so the four stand still on the beach in the patrol's light, do not run from the squad that lands there, and are sent back to island 2 four times.

## What Changes

- **With no bushes to walk to, the bot hides as the patrol's hints say:** in the shade, or out of the light's reach and away from the soldiers. It moves on when they come near again.
- Nothing in the game changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `build-verification`: a new requirement for the run bot.

## Impact

- `tests/helpers/run_bot.gd`; `tests/unit/test_donde_no_hay_monte.gd`.
- Win tables can still be compared; tables of captures for four players cannot. Careful policy, main e00985424, same seeds with the old and the new rule: four players, seeds 1-30: 15 and 16 wins, 7 runs differ, 122 and 77 captures. One player, seeds 1-40: 30 and 31 wins, 2 runs differ, 9 captures both ways.
