## Why

Main draws 12 to 23% fewer pictures a second on a slow computer than on December 23, with nothing single to blame. A phone that cannot draw 60 already has a remedy (`telefono-humilde`): what only tells the player something takes turns, half of it in one picture and half in the next. A slow computer has none.

Tried on a laptop held to two slow cores, hosting four, twice with and twice without: the first island goes from 49-53 to 57 pictures a second and the last reef at night from 22 to 26.

## What Changes

- **A computer that draws fewer than 50 pictures a second for 8 seconds in a row of play** looks at what only tells (the sounds, the bars, the clock, a thing lying on the sand) in every other picture, until the game is closed. No time is lost to them.
- One that keeps up is not touched. Its world takes its 60 steps a second on either, and no rule or message changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `phone-play`: "An even pace on every phone" and "A phone at 30 works half as often" now say what a computer keeps.
- `ui-shell`: added "A slow computer is spared" and "Only play tells a slow computer".

## Impact

- `scripts/phone/computer_thrift.gd` (new), `scripts/phone/phone_pace.gd`, `scenes/shell/game_shell.gd`.
- Tests: `tests/unit/test_computadora_que_no_da.gd`.
