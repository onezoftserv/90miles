## Why

Since `uno-se-apura` a friend who has done nothing at all for 90 s reads "En la luna" (daydreaming) on the others' screens, and since `seguir-sin` those who wait on the next shore may go on without them. The hurricane blows for 240 s and the goal says "Aguanta aquí a que pase". From the second minute on, everybody waiting under the family's roof read "En la luna" to everybody else, for doing what the game told them.

At sea, and hidden while the guard or a raid is about, `seguir-sin` already sees to it.

## What Changes

- Under a roof or in a dry pit while the hurricane blows, the time does not count.
- Whoever just stands there still reads "En la luna" after 90 s, out in the hurricane too, and under the roof while it is only on its way.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: a new requirement beside "Teammate state word", "Waiting out the hurricane is no daydream".

## Impact

- `game/scripts/net/idle_watch.gd` (`waits_out_the_storm`), `game/scenes/net/coop_session.gd`.
- Tests: `test_cada_uno_en_su_puesto.gd`; alone there are no rows, which `test_en_la_luna.gd` checks.
