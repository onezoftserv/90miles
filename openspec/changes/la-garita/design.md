# Design: la-garita

## Decisions

1. **A sign that exists, not a new one.** The post already holds the radio and two slogans, and the post is where the coast guard's absence is the joke. Rewriting the second slogan's line keeps the layout, its four-sign count and every reach test as they are. A new sign by the raft site would warn closer to the launch, but it means a layout cell, a count change in the spec and new reach checks for one line.
2. **Satire on top, advice underneath.** The slogan keeps formal Spanish (official text is the joke, per CLAUDE.md "Writing and dialogue"). The scratched note under it is in Cuban speech ("pa'l", "pegao") and is the useful part.
3. **Both answers, nothing more.** The note names the two moves a rider can make before the beam comes, tie down or reach the dark side. It names no numbers and no timing, so the crossing's own warnings ("Ojo: saliendo de la costa…", "¡La lancha, por la izquierda!…") stay the precise cue.
4. **Eight lines.** The sign note holds at most 8 wrapped lines (`SignNote.MAX_LINES`, held for every sign by `test_sign_note.gd`). The first draft wrapped to 10 lines in Spanish, so it was cut to fit.

## Reference games

Ideas only; no code, data or text from any game.

- **Shattered Pixel Dungeon** (`journal/Document.java`, `ADVENTURERS_GUIDE` and its pages such as `GUIDE_SURPRISE_ATKS`): guide pages lie in the first levels and teach a rule just before it matters. Borrowed: a found text on the last island before the threat teaches the answer to it. Rejected: a journal page the player collects, because our signs are read in place.
- **DCSS** (`tutorial.cc`, `hints.cc`): hints fire on the first encounter with a mechanic. Rejected: a pop-up hint out of the world. The game already warns at the crossing's start, and this line belongs to the island.
- **Brogue CE**: no in-world signs; it teaches through item and monster descriptions. Nothing borrowed.
- **Don't Starve Together** (wiki page "Sign"): players write signs for each other. Rejected: player-written text. Our signs are handwritten content.
