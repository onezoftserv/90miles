# Design: el-parte-del-ciclon

## Decisions

**D1. The watches stand still while the picture is covered.** `RunHud.screen_covered` asks the shell's fade; the two watches take no frame until it is clear. A moment that passes meanwhile is told as it stands afterwards, so a player whose eyes were closed when the storm came in hears that it is here, never the warning. Rejected: a longer line (the black lasts 2 s with a page of the libreta and 0.6 s without; the replacing was the worse half), and telling it from the keeper on landing by a delay (the same bug with another number).

**D2. The storm first, the island after.** The variant's line waits while the player's own bubble is up, whatever it says. The smoke's remark already did. The hurricane waits for nobody: it is the one with a clock.

**D3. The line says the way.** `{rumbo}` stands for the longer side of the way from the landing to the signature POI: norte, sur, este, oeste. Four words, because a player walks that way and sees the roof long before the corner matters. Rejected: an arrow (the raft site has the only one, and finding the hotel is the island's first walk).

**D4. Only the hotel's line has it.** The others name what is in sight of the landing, or hold on every seed already (the freighter lies east).

## Reference games

- **Brogue CE** (`IO.c` `message` with `REQUIRE_ACKNOWLEDGMENT`): a message that matters is not replaced until it was read. Borrowed: the next line waits; rejected: asking for a key.
- **DCSS** (`message.cc`, `force_more_message`): chosen warnings stop the message flow. Borrowed: only the storm goes first, not every line.
- **Shattered Pixel Dungeon** (`GameScene.create`): what a floor has to say is said once the scene has faded in. Borrowed.
- **Don't Starve Together** (wiki, *Character quotes*, *Hound*): the character warns of the attack out loud while there is time to act. Borrowed: their own voice, with what to do in it.

## Risks

- The hotel's line now comes about 8 s after the landing instead of 1.5 s. The way to the hotel is news for two and a half minutes, and the storm's warning says "busca techo" first.
