# Proposal: el-trato

## Why

Rodríguez's *El trato del capitán* is the last of the three NPC quests the endings were waiting for (TASKS.md "Ramón, Caridad, Rodríguez quests and ending flags"). docs/CHARACTERS.md has it in one line: on a later island, if Caridad's letter is in your inventory, he recognizes the handwriting and lets you pass once. Caridad's letter (`carta_de_caridad`, la-farera) and the capture scene (`la_captura`) are both built, so the quest is data on the scene plus one line in each ending.

Building it turned up a hole the favour would fall into: a release on the journey's last island ends the run "as leaving that island does", but the code ends it off the chain, with no landing and so no ending card. A plea, Marisol or the letter that frees the party on the last island would end its run with no ending at all.

## What Changes

- `la_captura` gains two plea entries (data only, `beat_la_captura.tres`):
  - **The favour**: a captured, standing player who carries Caridad's letter has it seen. Rodríguez reads the envelope, knows the hand from the margins of the navigation textbook on his bridge, the carrier answers, and he hands the letter back and lets the party go on as a passed plea does (everything kept, his off-to-port line, a formal acta line). Once a run: run flag `captura_trato`. It closes the scene by itself, like Marisol's entry. Marisol's release still comes first, and a Maestro or Médico plea that would pass is shown instead, so the favour is kept for a capture where nobody can plead.
  - **Spent**: a later capture of a party with the letter, when nobody can plead, hears him say the favour is paid ("Una vez es una vez"); the outcome is decided as without it.
- **A release with no island ahead** (the journey's last island) sets the party down on that island's landing cells keeping everything, with the patrol standing off and the visit's acta set, as el-acta's stay does. Before, the run ended with no landing. This holds for the plea's, Marisol's and the letter's release. **BREAKING** for the guardacostas-stealth scenario "Released from the last island".
- The five ending scenes gain one line each, gated on `captura_trato`, after the other epilogue lines and before the credits: in the four landings, Rodríguez draws a little star in the margin of Caridad's book that night; in *Devuelto*, no handwriting helps on the boat that takes the party back.
- Docs: docs/CHARACTERS.md (Rodríguez), TASKS.md.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: adds *El trato del capitán* (the letter's favour in `la_captura`, once a run, its precedence and the spent line).
- `guardacostas-stealth`: "Release at the next island" no longer ends the run when no island follows; the party is set down where it was caught.
- `endings-progression`: adds the favour's line in the five ending cards.

## Impact

- Data: `game/resources/dialogue/beat_la_captura.tres` (two plea entries, their lines, conditions and effects); `ending_todos.tres`, `ending_los_que_llegamos.tres`, `ending_solo.tres`, `ending_el_nino.tres`, `ending_devuelto.tres` (one line each).
- Code: `CaptureScene` (`has_next_island` seam, `goes_on`, `_finish` staying when no island is ahead); `IslandTravel` sets the seam where it sets `in_final_crossing`.
- Tests: new `test_el_trato.gd`, `test_el_trato_solo.gd`, `test_el_trato_net.gd`; re-pins in `test_capture_data.gd` (five plea entries), `test_los_finales.gd` (four epilogue lines), `test_capture_scene.gd` and `test_capture_travel_solo.gd` ("Released from the last island").
- No new autoload, no new item, no art, no sound. Run flags already mirror to clients (los-finales).
