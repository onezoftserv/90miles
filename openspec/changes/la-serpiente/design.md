# Design: la-serpiente

## Decisions

- **The moray's brain, not a new one.** The bestiary gives it `hidden_ambush` in coral, which is exactly the moray. Only the bite differs, so the data's `contact_effects` (already read by the static hazards for the ants' venom) now also replace the bite's bleeding. A creature with no contact effects bites as before.
- **Far reefs = islands 4 and 5.** The island spawner reads `island_indices` (el-tigre), not distance bands; islands 4 and 5 are the far reefs of every run shape (island 6 is the final bar). CORAL only, where the bestiary puts it, so it is met wading the reef's edge, not on the beach.
- **The antidote.** The bestiary says "aloe + noni". Noni alone already clears POISON; aloe treats burns and cuts. A brewed antidote recipe would be a second cure for the same status, so the call is: noni is the antidote, the hint and the field note say so, and aloe does not touch it. "Médico identifies" is left out: the field note and the album already name it, and the background system has no creature identification.
- **A light bite, a long venom.** 3 damage, then 25 over 60 s, so the bite looks like nothing and the meter tells the story. 30 s in the hole after a bite, longer than the moray's 20, so it is one bite per pass.
- **Art.** The moray's frames recoloured into bands (rough first, by the art direction's kitbash rule), in master palette colours.

## Reference games

- DCSS: the sea snake and water moccasin are poisonous water creatures (`mon-data.h` rows, `AF_POISON` attack flavour). Borrowed: a poison bite as the creature's danger, with poison as a status that drains.
- Brogue CE: eels that only strike from deep water and submerge (`MONST_SUBMERGES`). Borrowed (already, through the moray): strike from hiding, then sink.
- Shattered Pixel Dungeon: poison as a damage-over-time status cured by a specific item (`Poison`, potion of healing cures it). Borrowed: one item that clears it.
- Don't Starve Together (wiki page "Poison", from Shipwrecked): snakes whose bite poisons until an antidote is used. Borrowed only as the idea of a venomous bite that a carried cure ends; nothing else.
