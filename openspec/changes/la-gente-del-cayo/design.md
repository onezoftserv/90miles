## Context

Standing NPCs, one-item favours and choices at the end of a talk exist (`first-voices`, `la-farera`). What was missing is a chance for someone who is no companion, and a favour paid in knowledge of the island.

## Decisions

1. **She is paid in stories, and each is told once by the party.** The sheet says "sells water for stories" and "a story about where you are from". Three subjects (my barrio, why I leave, who stays) are three choices, each hidden by its own run flag once told. Four players do not multiply the water: three cups (25 Sed each) an island. Her answers never guess what the player said.
2. **The two women are Yamilé and Suset.** The sheet's label for them never appears in the game: people take them for that at first sight and nobody asks, and that is Yamilé's line. Suset taught physics. The satire is of the wages and the hotel, not of them.
3. **Guiding is the map and the ways out, not an escort.** An escort needs a walker through roots, another kind of companion. What a guide gives a player is knowing the channels: the key is charted (as with the charts, on this chain only, by a run flag every peer has) and every route it still hides is found. The route part is `REVEAL_ROUTES`, read so far only by the piece of map; both now use `IslandRoutes.reveal_hidden`.
4. **A tarp is a real price.** Two lie on the boat beside them, but a sail, a toldo or a rain catcher wants each.
5. **The tourist's phone does one small thing.** Calling for rescue would be a route; the sheet calls him useless. A minute with someone at home is 12 Ánimo for everyone, once a run, for a coconut.
6. **They may stand on the edge of the roots.** The wreck lies off the mangrove and the nearest beach was 22 tiles away in the test's key, so their rule names beach, roots and hammock.
7. **Not at the river mouth.** That look of the key has another wreck; its variant leaves the three out.
8. **The chance is a draw from the run seed, the NPC and the island number**, so an island loading anew keeps its people. Older rules keep `chance` as documentation, so nothing that ships moves; the GUT hook holds rolled people off unless a test pins them.

## Reference games

- **Shattered Pixel Dungeon** (`actors/mobs/npcs/Wandmaker.java`: `Quest.spawnRoom`, `Quest.given`; `items/scrolls/ScrollOfMagicMapping.java`). *Borrowed*: a quest giver who appears by a seeded chance, asks for one thing and pays once; a map as a reward. *Rejected*: guaranteeing him by a last floor: a run without her is fine.
- **Brogue CE** (`Items.c`, `readScroll`, `SCROLL_MAGIC_MAPPING`). *Borrowed*: what is mapped by knowledge is drawn apart from what was seen (our charted cells). *Rejected*: it as a random scroll: here somebody tells you.
- **DCSS** (`item-use.cc`, `SCR_REVELATION`, through `magic_mapping`). *Rejected*: mapping that also shows items: our map never shows a pick-up.
- **Don't Starve Together** (wiki: Pig King; `docs/REFERENCE_DST.md` "A barter NPC in a village"). *Borrowed*: a fixed person who takes one kind of thing and pays in another. *Rejected*: unlimited trade.
