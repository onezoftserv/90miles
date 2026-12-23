## Why

"¡Más lejos que nunca! Antes: 35." is the best line a losing player gets, and it goes silent for good at the first landing: "Milla 90 de 90. Se acabó el mar." In a career of nine runs (second look, 2026-12-23) eight landed, and four of them were each the fastest so far: 42:34, 40:19, 32:40, 35:21, 30:08, 27:11, 35:55 and 40:16. All eight said the same. The time stood alone on the page, with nothing to compare it to. A group reads "que ya sabe llegar" on trips 5 and 6 alike.

## What Changes

- **A landing after the first is measured**, in the same place and shape: "¡Primera vez con gente de los cayos!", then "¡Tu viaje más rápido! Antes: 32:40.", else "Tu viaje más rápido: 27:11." The first landing keeps "Se acabó el mar."
- **People before the clock**: landing with somebody picked up on a cay for the first time goes first, however long it took.
- **The group's lobby counts its landings**: "Viaje 6 de este grupo. Ya llegaron 2 veces."

## Impact

- Specs: `endings-progression` "How far the run got"; `ui-shell` "What the group has behind it".
- Code: `journey_strip.gd`, `perfil.gd` (two questions to what it already keeps), `run_summary.gd`, `recuerdos_keeper.gd`, `lobby_screen.gd`, `game_shell.gd`, `coop_session.gd` (one more number for the lobby).
- No new saved field, no table, no prize, no difficulty number.
