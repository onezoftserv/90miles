## Reference games

- **DCSS** (`hints_death_screen` in `hints.cc`; `NOTE_LOSE_GOD`, `NOTE_GOD_GIFT` in `notes.h`): advice only for a death, and a log in which what went wrong on the way is written like the rest. Borrowed: a setback is an entry of its own in the notes. Rejected: advice kept for deaths alone; the run that ends in handcuffs is the one its player least understands.
- **Shattered Pixel Dungeon** (`Ghost.Quest` in `actors/mobs/npcs/Ghost.java`, `Rankings.java`): somebody asks you for something on the way, and if you die first nobody mentions it again: the ranking keeps the gear and the depth. That is the silence this change ends.
- **Brogue CE** (`gameOver` in `RogueMain.c`): the killer and the depth. Nothing taken.
- **Don't Starve Together** (wiki page "Ghost Characters"): whoever dies stays about, and the others have a use for them. Nothing taken here; the shore that goes on without you is ours.

## Decisions

- **For a death only.** Being taken home and staying with the family have their own endings, which say how things turned out; a run cut short may still go on. In co-op a dead player reads it although their friends landed: their own promise is still to be kept.
- **First in the libreta, not on the player's row.** The row already has the fate, a nickname, a joke and a tip, and the page's worst fault was its length. The libreta is where the promise was made, so its first page is where it is looked for.
- **Under "Pendiente", with no day or mile.** The other pages were written on the trip. This one is news from the shore.
- **It is not the page the sea gives back.** The next run finds the last thing its player wrote, as before.
- **It laughs at the thing, never at the wait.** A child waiting for somebody who drowned is not a joke. So the girl adds a horse to the list, the mother gives a promotion in a job that never was, the mother-in-law sells a warranty. Where the promise was a need (the grandfather's pills), the line says it was met another way. A second reader went over each one for this.
- **Two tips for the cutter, from what the cutter does.** `CrossingCutter.shows`: a raft whose living riders are all tied down is not seen, so the first says everybody. `step`: once seen, the dark within `chase_s` loses it, so the second says there is still time. Neither has a number to keep up with.
- **"Otra vez la misma piedra" for being taken home twice in a row**, as for any death: the log has the ending's name.
- **The arrest is written when the scene ends**, not when it starts, because the scene covers the card. The page lasts eight seconds and the fade to the island less than two, so it is still there to read. The lines say what the guard said and nothing about where the party goes: one of its outcomes lets it go on. Nor do they speak of a form or of who fills it in: in some outcomes it got wet or there was no paper left.
- **The American cutter has its own lines** (`captured_us`). Its officer is a woman, Rodríguez signs for the party and nobody there wants to leave with them, so the guard's jokes would be false. That scene always sends the party back, so these may say it.
- **The page of a capture at sea has the mile of the cay behind it**, not the one where the cutter came alongside: when the scene ends the crossing is gone. It is off by a few miles in one header; carrying the mile across the scene took a value that a friend's next note in co-op could pick up. Left.
- **In other words each time**, across runs too (`LibretaKeeper.note_fresh`, from `otra-vez-en-la-libreta`).
- **Solo**: every test has exactly one player offline.
