## Why

Three careers of forty runs each, played in a row on one profile (2026-12-23: one player who keeps losing, one who learns, one in English), read page by page by four readers. The pull holds for twelve to sixteen runs. From there on the pages wear out, and some of that is ours to mend:

- **Things that came round too soon.** The libreta's lines about the night and about a battered raft took the place of every other line even when all of them had been read, so they came back every eight or nine runs while lines of the stops were never read once. The raft's joke, the line on land and the line of landing again had eight, eight and four sentences, so the three came round together. Every landing lowered the sea's help with the same sentence, eleven times in forty runs.
- **Things never said.** The goal named the first way off each cay and no other: eight of the fourteen were never named to anybody. Whoever died with the medal in the bag did not know if it had done anything.
- **Things not so, or said crosswise.** "A ver si con esto" stood over advice read three deaths before. The page dared the player with one oficio while the goal asked for another. "Pa' la próxima: Casete de son" did not say what a Casete de son is.
- **Rows that looked the same.** Seven landings, seven equal rows in the Bitácora.
- **Small things.** "Tu viaje más rápido: 27:11" under a slower trip read as if that was the trip; four lines spoke for a crew to somebody alone; five lines read badly in English.

## What Changes

- The night's and the raft's lines wait their turn: they are written only while they were read no later than the line of the stop.
- One more line on land (nine), one more for whoever has landed often (five), and lines of their own up to the tenth landing. The pools that turn together share no factor.
- Seven sentences for a landing that lowers the help, one after another.
- The goal names any way off never used, on any cay the player knows where it stands. The oficio the page dares is the one the goal asks for, while it asks for one.
- The row of whoever died says that the medal had already got them up once.
- Advice read before says so: "Te lo dije una vez y te lo digo otra".
- A landing's row in the Bitácora ends with how long it took, where the row has room for it; "Tu viaje más rápido sigue siendo el de 27:11."; "Pa' la próxima, un recuerdo: …".
- Words for one person alone, and six better lines in English.

## Impact

- Specs: `endings-progression`, `libreta`; one quote of `ui-shell`.
- Text: `libreta_lines.tres`, `experiencia_tuning.tres` (words only), `death_tips.tres`, `otros_balseros_libreta.tres`, `nombretes.tres`, `raft_wares.tres`, `survivor_one_liners.tres`, two oficios, `tools/text/en_menus.json`.
- Code: `Libreta.write_arrival`, `Recuerdos` (the goal of a way off, the other oficio), `RunSummary`, `SummaryRow`, `SummaryScreen`, `JourneyStrip`, `RecuerdosScreen`, `LibretaKeeper`. Nothing in the simulation, no difficulty number, no save field and no network message changes.
- The run bot puts something down to take what the raft lacks: six of the 120 runs had stopped for ever beside a plank, with a full bag. Only the bot did that.
