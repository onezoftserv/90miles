## Why

With friends, the game could stop for good, sound and all, until the window was killed. It happened on the screen of whoever watched a teammate swim ashore and throw the fishing line at once. The teammate is drawn a moment late, so on that screen they were still over deep water when the line went out. The search for where the float falls takes the way to the nearest deep water and goes on along it; from a cell that is deep itself that way has no length, so the search never got anywhere and never ended.

Found on 2026-12-27 by two players who press keys at random over a real line; in the game since the line is drawn (#577). Alone it could not be reached: nobody throws the line out of their depth, and one player is drawn where they are.

## What Changes

- The float falls where the thrower's own game has it fall: it is measured from where the line was thrown, which the host already says, not from where the thrower is drawn on this screen.
- The search always goes some way, whatever cell it starts from, so it always ends.

Nothing else changes: when a line can be thrown, how long it takes and what bites stay as they are.

## Capabilities

### New Capabilities

### Modified Capabilities
- `art-pass`: a new requirement beside "Fishing is seen", "A float falls where its thrower stands".

## Impact

- `game/scenes/art/fishing_look.gd` (`line_water`).
- Tests: `test_las_manos_en_la_obra_solo.gd` (one player, offline), `test_las_manos_en_la_obra_net.gd`.
