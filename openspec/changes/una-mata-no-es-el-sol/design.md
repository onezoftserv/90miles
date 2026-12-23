## What was wrong

The guao, the manchineel's drip and the noon sun all start the same status (`SUNBURN`, "Quemao" in the meters window), and `MeterVoices` picks its lines by status.

## Reference games

- **Shattered Pixel Dungeon** (`plants/Firebloom.java`, `actors/buffs/Burning.java`): one burning for every cause, and what started it is told by the plant that opens on the spot. Rejected: our guao is picked up or brushed, and nothing shows.
- **Brogue CE** (`Time.c`, `exposeCreatureToFire`; the lichen's own message in the monster catalog): the message goes with what did it. Borrowed.
- **DCSS** (`ouch.cc`, `kill_method_type`): the same harm carries its cause, for the words only. Borrowed: the cause changes the words and nothing else.
- **Don't Starve Together** (wiki, "Overheating", "Fire"): the character has different lines for the heat of the season and for being on fire. Borrowed, the same idea.

## Decisions

1. **Told apart by the time left.** A sun burn starts with a whole day (720 s) and is kept at that while the sun lasts; a plant's starts with 10 or 20 s. That time already reaches every peer, so a friend's line is right on every screen with nothing new to send. Half a day is the line between them.
2. **A plant touched by somebody already sunburnt says nothing,** as before: the burn is one, and it goes on.
3. **The lines do not name the plant** (`fruta-roja`: nobody is told what the party has not found out) and do not send anybody into the shade.
4. **With sábila in the bag the line names it,** for either burn, as before.

## Solo

The test is one player, offline.
