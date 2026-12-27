## Why

The third look at what is read between two runs (2026-12-23: two careers of eight and nine runs on the newest game, in both languages, and an evening of two friends; four readers, then every find checked against the code) found that the big things hold. What is left are words:

- **Not so.** After a run given up the summary promised, word for word as the time before, that the next one "viene más suave". The level had not moved. A guest whose host saved the run read "sigues con lo tuyo", when what was found on that island is gone. A group on its third trip read "Viaje 2" once a saved trip was over.
- **Half said.** The goal over the buttons sent the player to a cay that no page of theirs places, or to "another way off" with no word on which, when the game has a riddle written for each. It never said what the prize was for.
- **Nobody knows who.** On land, "llegaste por los dos" answered a promise read two hours before, with no heading and no name.
- **Again and again.** The same joke after the count of cays three runs in a row, the same nickname twice.
- **Lost in English.** "Son cassette", "there was a meeting", "You left it here", a raft's name offered as a joke in Spanish.

## What Changes

- The level's line says "igual de suave" when it did not move.
- The goal's plate says more where it fits: what the keepsake does, or the way off's own riddle. Hints that name a cay give its mile.
- What one run names and wins before it closes for good gives its turn to the next, so winning it is never why the next run names the same again.
- The answer to the promise is headed "Lo prometido", and every one of them says who it is about. A run given up reads what it left promised, like a death.
- A guest of a saved run is told they start on the shore, and finds "Unirse" under their hand on the title. One who had died is told that they go in to watch, and when they come back.
- On a phone the note under the summary's heading takes two rows where one is too narrow.
- The file of a run left for later keeps the group's count of trips.
- Two more sentences for each of the last two thirds of the cays, one more nickname for coconuts, five better lines in English, "Falta: Papo" for one friend.

## Impact

- Specs: `endings-progression`, `libreta`, `ui-shell`.
- Text: `libreta_lines.tres`, `ending_se_quedaron.tres`, three keepsakes, `el_recomendado.tres`, `nombretes.tres`, `tools/text/en_menus.json`. Ids stay as they are.
- Code: `Recuerdos.closest` (the goal with its longer words), `HudStyle.rows_in`, `RunPrize`, `LibretaKeeper.close_run`, `PartySaveKeeper` (one more field, which older files do without). Nothing in the simulation, no difficulty number and no network message changes.
