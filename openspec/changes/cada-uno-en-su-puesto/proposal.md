## Why

Since `uno-se-apura` a friend who has done nothing at all for 90 s reads "En la luna" (daydreaming) on the others' screens. Together with what else went in that day it blames people for doing the right thing:

- The hurricane blows for 240 s and the goal says "Aguanta aquí a que pase". From the second minute on, everybody waiting under the family's roof reads "En la luna" to everybody else.
- The lookout at the bow keeps watch by standing still, on crossings of up to two and a half minutes. The better the watch, the sooner they are said to be asleep at it.
- Whoever crouches in the green until the patrol's light has gone by reads the same.

## What Changes

- Those three do not count as doing nothing: under a roof or in a dry pit while the hurricane blows, on watch at the bow, crouched out of sight.
- Whoever just stands there still reads "En la luna" after 90 s, out in the hurricane too.
- Nothing else reads the word, so nothing of the run changes.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: a new requirement beside "Teammate state word", "Standing still on purpose".

## Impact

- `game/scripts/net/idle_watch.gd` (`at_a_post`), `game/scenes/net/coop_session.gd` (`count_idle`, `keeps_watch`), `game/scenes/crossing/crossing.gd`.
- Tests: `test_cada_uno_en_su_puesto.gd`; alone there are no rows, which `test_en_la_luna.gd` checks.
