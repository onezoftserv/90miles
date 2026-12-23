## Why

Measured in a real window on a Windows laptop, whole and held to two slow cores (as an old computer), one frame each:

| | whole | two slow cores | what stood on the screen |
| --- | --- | --- | --- |
| A new run | 1.1 to 1.3 s | 2.2 to 2.7 s | the title, its button pressed |
| The next island | 0.2 to 0.6 s | 0.4 to 1.6 s | the raft, stopped dead at sea |
| A launch | 0.04 s | 0.07 s | the beach |

A phone covers the first with a line (`un-momentico`); a computer was left out for being fast. The second happened before the fade to black had begun to darken anything.

## What Changes

- **The game covers its loads on a computer too**: a run asked for, new or kept, alone or hosted, is loaded behind "Un momentico, que la isla se está peinando...".
- **The next island is built once the host's screen is dark**, 0.4 s after the crossing ends. The riders wait out of play meanwhile, as they do for the rest of a party. A press that skips the fade skips the wait, and a stuck fade is waited for 1 s at most.
- Nothing is made faster here: the same pause, where nobody sees a frozen picture.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-shell`: added "A load stands still in the dark"; "Screen fade" and "Fade around travel" now say that the game never waits more than 1 s for a fade, where they said never. What the rule was for, that a stuck fade can never hold a run, still holds.

`phone-play` is not archived yet, so its "No wait without a word", no longer only for a phone, is corrected where it stands (`un-momentico`).

## Impact

- `scenes/shell/game_shell.gd`, `scripts/levels/island_travel.gd`.
- Off with no window and for a shell that is not the running game (every test's), where all happens in the same call as before.
- Tests: `tests/unit/test_a_oscuras_se_carga.gd`.
