# Design: otro-cartel

## Decisions

**D1. The scene may come back, its words may not.** The reefs deal each scene to one island (`una-vez-por-viaje`), because each is a landmark. Here the scenes also hold the first islands' rag, nails and tubes, and a deal of three between two islands would take a third of that kit from a newcomer's first two stays. A second camp is not odd; a second camp by the same people is.

**D2. The next island takes the next line.** The run seed rolls the first line once a run and the island's place in the journey is added to it. Two islands in a row differ with two lines or more, no island needs to know what another one laid, and nothing is sent.

**D3. Three lines, though two would do.** A run reads at most two, so the third is for the next run: two runs in three open with a sign the last one did not show.

**D4. The sale stays true.** The raft for sale holds two tubes, driftwood and rope. Its other signs swap it for an apartment in Vedado and rent it by the hour, and all three name what lies there.

## What other games do

- **DCSS** (`dat/database/graffiti.txt`, `database.cc`): a wall's words are drawn from a weighted list apart from the wall. Borrowed: words listed apart from the scene. Rejected: a free draw, which repeats.
- **Shattered Pixel Dungeon** (`items/journal/RegionLorePage.java`, `levels/RegularLevel.java`): lore pages come in order and each is found once. Borrowed: the next place takes the next line.
- **Brogue CE** (`Architect.c`, `blueprintQualifies`): a machine may come again on another depth and reads well, since it carries no words. That is why the scenes stay.
- **Don't Starve Together** (wiki, *Set Piece/DST*): set pieces repeat within a world and nearly none has text; the few skeletons with a story differ only in what lies round them. Rejected: we have the words, so the words should differ.

## Solo

The same with one player, offline: the signs are read by whoever finds them. Tested by dressing both islands of six runs.
