## Why

Read in a whole run played out in pictures (2026-12-23, seed 7102, island 2): standing between two houses of the fishing village, the player says "Bajó la marea y se secó el fondo de la cueva. Hay una grieta en la piedra." There is no cave on that island.

The tide opens its chamber beside whatever shades rock. On the reef and on El Loco's key that is a cave. On the coast cay it is the guard post, in the fishing village its three houses, and on some lighthouse keys the keeper's house. The find itself is right there: a hollow in the rocks that the low tide dries, with its painted staff and its crevice. Only the words are about something else.

Counted over 60 seeds: every coast cay has the chamber, in both its shapes, so every run's second island told of a cave that is not there. The lighthouse key had it in 9 of 40.

## What Changes

- Where there is no cave, the player tells of a hollow in the rocks: that it is full of water and opens at low tide, or that it is dry with a crack at the bottom. Two other ways of saying each, as the cave's have.
- On the reef and on El Loco's key nothing changes.
- The hollow, its find, its water and its times stay as they are on every island. Measured too: the high tide cuts no ground off on any of them.

## Capabilities

### New Capabilities

### Modified Capabilities
- `weather-daynight`: a new requirement beside "The cave's tide is told", "A hollow with no cave is told as one".

## Impact

- `game/scripts/world/tide_keeper.gd` (`in_cave`), `game/scenes/ui/marea_watch.gd`, `game/assets/art/structures/shelter_art.tres` (`caves` gains El Loco's key), two lines in `game/resources/hud_text.tres` and four in `game/resources/dialogue/voz_propia.tres`.
- Tests: `test_hueco_entre_piedras_solo.gd` (one player, offline).
