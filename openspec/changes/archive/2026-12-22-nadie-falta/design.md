## Context

`EndingScene.slot_lines` turns a slot line into the lines of every NPC whose `ending_roles` hold for its fate. The companions were built one at a time, each with its *Todos* line and its empty chair, and nobody went back over the other four endings.

## Reference games

- **Shattered Pixel Dungeon** (`Rankings.java`, `Badges.java`): the end of a run is a record of numbers and gear. Rejected as the model: who was with you is the part a player retells.
- **Brogue CE** (`gameOver` and `victory` in `RogueMain.c`) lists what was carried out; allies are not mentioned. **DCSS** (`hiscores.cc`) writes one line of how it ended. The same gap, so nothing borrowed but the brevity: one page a person.
- **Don't Starve Together** (wiki: *Obituaries*, *Skeleton*): the dead are remembered at the place where the survivors pass. Borrowed: *Solo*'s memory comes by a thing met on the way (a car that won't start, a card for the internet), not by a list of the dead.

## Decisions

- **D1, data only.** Roles and lines on the NPCs; the picker, the slots' reading and the card are untouched.
- **D2, a page a person, 160 characters.** Four companions add four pages at most, and the card turns by itself.
- **D3, *Solo*'s slot comes after the call home**, before the epilogue lines, so Tania's and Yunior's `last_wall` stays the last page. They keep it and get no second one.
- **D4, `alone` is for any loss.** Dead or left behind, the survivor has the same memory; the chair of *Los que llegamos* keeps the difference where one was written.
- **D5, *Devuelto* reads `companion_<id>_alive`,** as Ramón's role did: the run has not ended for them, so no fate is set.
- **D6, *El Niño*'s lines speak of the boy** where the companion has something to do with him (Dayana, El Chino, Alfredo); the rest reuse their beach or credits line.
- **Solo.** One offline player gets the same pages; two tests play their summary.
