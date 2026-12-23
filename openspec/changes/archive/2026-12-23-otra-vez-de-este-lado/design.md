## Reference games

- **Shattered Pixel Dungeon** (`scenes/AmuletScene.java`, `scenes/SurfaceScene.java`; `Rankings.java` keeps the wins): the win has a short scene, the same each time, and one button past it. Borrowed: the way past. Rejected: that it never knows you have been there.
- **Brogue CE** (`RogueMain.c`, `victory`): the end is a tally with one key to go on. Borrowed: whoever has seen it is one key from the next game.
- **DCSS** (`end.cc`, `end_game`): prints the end and waits for one key.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, wiki page "Quotes"): the character comments dryly on what they already know. Borrowed: the player's own voice says it, and not the narrator.

## Decisions

- **A line of the player's own, after the shared scene.** In co-op everybody reads the same ending and each has landed a different number of times, so the scene stays as it is and the libreta says it.
- **By the count of landings**, which the profile has, less the ones the party made without this player: the log keeps what ended them. Numbered up to the sixth, because the joke is that the place gets used to you; then a pool with no number, so nothing runs out.
- **Fun, and never about who did not make it.** The line speaks of the phone, the coffee, the queue and Mami's shopping list.
- **Esc only on a scene already read.** A first reading cannot be lost by a stray press. The summary has the whole libreta, so nothing is missed by leaving.
- **The half second against a held button** counts for this press too.
- **Solo**: this is the case it was made for, and every test has exactly one player offline.
