## Context

`screen_diary.tscn` (`habla-claro`) plays a run alone and writes down every text with its second. Read in order it showed what a player alone hears twice or too soon. It cannot show what two screens say at once. Ten runs of two friends were played for this change, in two languages, one of them with a friend who joins on the third cay; then six readers went through the code for the same faults, and each find was checked by another reader against the specs and the tests before anything was changed: 41 held in the code and 27 more in the pages.

## Decisions

- **D1. Two real games, not one that plays both.** What is wrong between two screens is mostly what each peer works out by itself. Both run at full speed and wait for each other each frame (`InStep`, a socket of the test's own), so a run of forty minutes takes ten to twenty.
- **D2. The bot plays; the scene lives.** The run bot moves both players on the host. Between its decisions each player also does what a person does and a bot does not: talks to whoever stands there, chats with companions, reads signs and papers, opens the set piece.
- **D3. Words before code.** Where a fact could be said so that it holds for whoever did it and whoever reads of it, only the words change. Rejected: a second text for whoever is far away from a set piece. That every peer reads the outcome is decided (`la-balsa-en-la-sala` D10), and naming the thing inside the line serves the one who opened it too.
- **D4. "Quien falta" for the ending.** It holds for one and for several, and for a lost companion of a player alone. A named form would need a second set of lines; the summary right after it names them.
- **D5. A favour done by a friend is "tu gente".** "Tus amigos" was false for two.
- **Solo.** With exactly 1 player each of these lines is about the one who reads it, and they still hold. `test_dos_pantallas_solo.gd` and the tests of each piece run with one.

## Reference games

- **Don't Starve Together**: announcements name who and what, in the third person, for everybody. Borrowed: say the thing's name, since the reader may be on the other side of the world.
- **Shattered Pixel Dungeon**, **Brogue CE**, **DCSS**: one player and one log. Their habit of naming the thing in the message log ("the jackal bites you") is the same idea.

From memory: no source or wiki page was read again for this one.

## Risks

- A run in two games takes two cores for its whole length, so it is a tool to run by hand and not a check of the CI.
