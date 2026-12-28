## Context

`ChangeFloats` asks two things of the HUD: `avoid`, its windows, and `pointing`, the arrows to the friends. The bubbles and the prompt it finds by their groups. `CallWindows` is none of these: its windows are not the HUD's panels, and `ningun-nombre-tapao` had already found that the names over the heads did not know them either.

## Reference games

- **Shattered Pixel Dungeon** (`effects/FloatingText.java`, `push()`): a number that floats knows only the other numbers. Rejected: there nobody speaks over the map; here a companion shouts just when something happens, which is when something changes too.
- **Brogue CE** (`brogue/IO.c`, `flashMessage()`) and **DCSS** (`message.cc`): what is said has a place of its own, and what changes is read on the side bar. Rejected for the same reason as before: who says it is where it is said.
- **Don't Starve Together** (wiki, "Sanity"; `docs/REFERENCE_DST.md`): a change is told by the badge that beats and by what the character says about it, never by both in one place. That is the rule kept here: two texts, two places.

## Decisions

- **D1. A call is words, not a window.** It goes with the bubbles: a line goes up past it first, and only then under the feet or beside. Past a window it would try the feet at once.
- **D1b. A friend's plate is a call.** What a name gives way to and what a line gives way to are one list now (`RunHud.called_rects`): the calls and the plates. Alone there are no plates.
- **D2. Every mark at the edge.** `pointing` hands out places and no longer arrows, so the raft's, the smoke and the rag come in with no case of their own (`RunHud.edge_rects`).
- **D3. The line gives way, not the call.** A call lasts three seconds or more and has whoever says it to stand by; a line lasts 1.4 and can be anywhere near the body.
- **Solo.** The same with one player offline: a companion, a guard or the boat calls, and the raft's arrow is theirs. All the new tests are of one player.
