## Why

Read while going through what a player says of each creature (2026-12-23). The first shark anybody ever sees is greeted with "Tiburón. Tranquilo, que no sangro... todavía." A reef shark goes for whoever bleeds, and a ray, an urchin or a moray on the way in is what makes a newcomer bleed. So the one player it is about to bite says, once in their life, that they are not bleeding.

## What Changes

- Whoever is bleeding when they see their first reef shark says that: "Un tiburón, y yo sangrando. ¡Qué momento escogí! Lejos del agua."
- Everybody else says what they said.
- The shark, its bite and what bleeding costs stay as they are.

## Capabilities

### New Capabilities

### Modified Capabilities
- `libreta`: a new requirement beside "El álbum", "A sight line for whoever bleeds".

## Impact

- `game/scripts/data/creature_data.gd` (`bleeding_sight_line_es`, `bleeding_sight_line_en`), `game/scripts/run/album_keeper.gd`, `game/resources/creatures/reef_shark.tres`.
- Tests: `test_un_tiburon_y_sangrando_solo.gd` (one player, offline).
