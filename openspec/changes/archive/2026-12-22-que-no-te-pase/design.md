## Reference games

- **DCSS** (`hints_death_screen` in `hints.cc`): a death in hints mode ends with advice, chosen by how the character was played, else at random. Borrowed: advice on the death screen. Rejected: a random one, and only in a teaching mode; here the cause is known, so the advice is about it, for everybody.
- **Shattered Pixel Dungeon** (`GameScene.java`, `GUIDE_DIEING`): after a first death the next run flashes the guide's page on dying. Rejected: a page to open, when the one moment the player asks "what could I have done?" is the summary.
- **Brogue CE** (`gameOver` in `RogueMain.c`): names the killer and the depth, no advice. The row already does that.
- **Don't Starve Together** (wiki: *Death/DST*): names the killer and leaves the lesson to the players. Rejected for the same reason.

## Decisions

- **D1, short tips over long hints.** The counter texts of seven creatures run past two rows (the bull shark's has 279 characters). Those get a tip of their own; the rest stand in as they are, so a new creature needs no second text.
- **D2, once a cause.** Four players dead of thirst do not need the same sentence four times.
- **D3, none for a disconnect or an unknown cause.** There is nothing to do about them.
- **D4, "Pa' que no te pase otra vez", not "Pa' la próxima".** The libreta's lines on the same card use the second for the next goal.
- **Solo.** The first test dies alone and offline.
