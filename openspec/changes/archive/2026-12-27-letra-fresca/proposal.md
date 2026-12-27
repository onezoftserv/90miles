## Why

Forty whole runs were written down screen by screen and read in order. What people say stays fresh from run to run; what is written does not. The first board, the coast cay's four papers and the Virgin say the same words in every run, sixteen of sixteen for the board. The bottle, the diary and Ramón's notebook have four pages each and nobody ever read the second: every run starts at the first. After a capture the party sets foot on a cay again and nobody says a word, the run after a first landing opens as if it had not happened, and the best scene with the captain, the one where he lets everybody go, is not in the notebook. And the last page of a won run told its closing joke twice.

## What Changes

- A found text that opens a page at a time goes on, for each reader, where the runs before left it.
- One way for every sign to have more than one text: boards and walls of an island, camps, POI signs, and the shrines and wrecks to look at. Each reader gets the one they have not read; what is painted, and what the sign teaches, does not change. Eighteen new texts.
- Only the first slogan of a run explains who paints under them.
- The notebook has a note for landing again on the same cay, one for being let go by the coast guard, and a page more on the run after a landing.
- The station's breakfast, the cook and the three keepsakes that say they helped have three ways each.
- Reworded: the last page of the endings (the papers, the gull), the landing's first line, the first promise's answer, the cross on a buoy, the bottle's brother, "una langosta pintao", and the notes about companions that did not say whose they were.

## Capabilities

### Modified Capabilities

- `npcs-dialogue`: the next unread page looks at the runs before.
- `island-generation`: what a sign says next time; the slogans' short tail.
- `libreta`: back on the same cay, let go, the page after a landing; a line for each cay of a fork.
- `endings-progression`: the landing's line, the keepsakes' ways.
- `guardacostas-stealth`: the station's kitchen in other words.

## Impact

- Code: `Lectura.pages_for`, a new `Letreros`, `SignNote.opening`, `RecuerdosKeeper.sign_way`, `ConsignaKeeper`, `Libreta`, `LibretaKeeper.note_landing`, `Recuerdos.acted_text`, `SinGasolinaTuning`, three calls in `RunHud`.
- Data: `more_texts` and `text_id` on an island's sign, `more_signs` on a POI, `more_descriptions` on a set piece, `acted_more` on a keepsake, and the texts in `lines.md`.
- Kept with a run: `RecuerdosKeeper.signs_read`, `Libreta.landings_before`.
- Nothing is sent, the islands' text and hash are what they were, and no rule, chance or time changes.
