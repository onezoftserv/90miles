## Why

Until now a run had been read on one screen. With two friends every text has two readers, and many were written for the one who did the thing: "Te tocó. Dos vasos de los de abajo" ("Your turn came") reaches the friend at the other end of the cay, who stood in no line; "Desarmá. Las cámaras salieron enteras" ("Taken apart") does not say what. "Los que faltan" ("the ones who are missing") speaks of several when one friend is missing. Under the dead friend's name the survivor reads "El pollo eras tú" ("You were the chicken"). And a friend who had died reads "Devuelto" ("Sent back") over the summary of a run that the guard ended for the others.

## What Changes

- `two_screens.tscn` plays whole runs of two friends in two real games, one language each, and writes down every text of both screens in the order it shows. `tools/text/two_screens.py` starts both and joins the two diaries on one page, second by second.
- What every screen shows says what it speaks of (the suitcase, the time capsule, the living-room raft, the drowned man, the captain's chest) and says "tú" only of what holds for each of its readers. About forty texts in the two languages: the set pieces, the line for water, the plane, the drone and the six o'clock launch, the fork of the route, the fog from the lookout, the crabs' feast, three favours a friend already did, and the captured party's second time.
- The endings speak of whoever is missing in words that hold for one and for several.
- The two lines of the summary about the red crabs' raid name nobody as "tú".
- A friend who had died before the guard ended the run reads "Fin del viaje" over the summary, as they do in every other run.

All the texts, with what they replace, are in `lines.md`, which is also the table of `a-bordo-con-nombre`, `la-gente-distingue`, `quien-fue`, `que-cuadre` and `al-caido-lo-suyo`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: what every screen shows holds for each of its readers.
- `endings-progression`: whoever is missing, one or several; the heading of a dead player's summary.

## Impact

- Data: words in `game/resources/dialogue/`, `game/resources/set_pieces/`, `hud_text.tres`, `lancha_turistica.tres` and the tunings of the swell, the arrivals, the stern line and what goes overboard.
- Code: one condition in `SummaryScreen.heading_for`. Tests' helpers and one manual scene; nothing of the tool is in the game.
- A player alone reads the same facts; no rule, number or chance changes.
