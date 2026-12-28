## Context

`InteractPrompt` has three places where it lays its plate: over a thing, over a player (`prompt_player`), and over what only waits. The first looks for bodies and for what cooks, the second for neither, the third for bodies. Since `se-te-ve-en-el-cuerpo` whoever is dragged trails a tile and a half behind, so over their name is right where the puller stands.

## Reference games

- **Shattered Pixel Dungeon** (`ui/AttackIndicator.java`, `ui/ActionIndicator.java`): what can be done to somebody is a button at the picture's edge, never over the map. Rejected: here the words name one of several things within reach and stand by it.
- **Brogue CE** (`brogue/IO.c`, `printMonsterDetails()`): the box about a creature goes to the side of the map where the creature is not. The idea is borrowed: the words about somebody go to the side where nobody stands.
- **DCSS** (`directn.cc`): what is pointed at is described in the message rows. Rejected for the same reason as the first.
- **Don't Starve Together** (wiki, "Controls"; `docs/REFERENCE_DST.md`): what a character says has no plate, so whoever stands behind it is always seen. Borrowed in part: the plate thins out, and only then.

## Decisions

- **D1. Under the friend, not over the puller's head.** Over the puller it would be two tiles from the friend it names. Under them nobody stands while they are pulled up, and pulled down the beach over them is free.
- **D2. A little room before it goes back** (`PANEL_GAP`), as with whoever swims astern: at the edge it would hop at every step.
- **D3. The words thin out, they do not move.** A bubble that walks off its speaker to spare the reader would hang over nobody. The strength and the steps are the hunt's (`THIN`).
- **D4. A friend's words only.** One's own hang over one's own head and never lie on the figure for long; what the people of the island say is a talk one stands in on purpose.
- **Solo.** With one player offline no friend lies down and none speaks. The empty rack gives way the same.
