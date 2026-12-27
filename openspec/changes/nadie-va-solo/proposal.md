## Why

Read on 2026-12-27 in a whole run drawn picture by picture, with every rare thing of the sea made to appear:

- The player pulls a man out of the water at night. The line says "¡Ya 'tá arriba!", and the libreta writes on the next cay that he got off there. In between nobody is on the deck but the player, and the word beside Ánimo goes on saying "soledad".
- Behind it stands an older fault. A companion ashore keeps the player company at night, by the aura their data names. When they board, their body leaves the island and the aura goes with it, though since `a-bordo` they are drawn sitting two steps from the player and since `se-habla-a-bordo` they talk. So a lone player lost Ánimo "alone", at 5 a minute, with Marisol or Papo beside them on the same raft, and since the bars say why they move (`why-meters-move`) the screen said so too.

## What Changes

- Whoever rides the same vessel keeps the riders company as a friend does: +2 a minute within five tiles of the deck, and the night takes nothing for being alone.
- The castaway stays aboard till the crossing ends: he sits among the companions, in the shirt he was waving, and does what they do there (turns to a swell, holds on, reaches out to a rider in the water, swims with the party if the deck breaks).
- Whoever does not climb aboard (the turtle, the dolphins, the other raft) rides with nobody, as before.

No number of the game moves: the company is the row there already is. What changes is that it holds at sea.

## Capabilities

### New Capabilities

### Modified Capabilities
- `survival-meters`: a new requirement beside "Ánimo auras", "Company aboard".
- `crossing`: a new requirement beside "Encounters at sea", "The castaway rides to land".
- `art-pass`: a new requirement beside "Companions aboard live", "The castaway aboard is seen".

## Impact

- `game/scenes/crossing/crossing.gd` (`passengers()`), `game/scenes/crossing/crossing_companions_look.gd`, `game/scripts/animo/animo_auras.gd`, `game/scripts/crossing/encounter_tuning.gd` (`rides_as`), `game/resources/encounter_naufrago.tres`, `game/scenes/npc/looks/naufrago.tres`.
- Tests: `test_nadie_va_solo_solo.gd` (one player, offline).
