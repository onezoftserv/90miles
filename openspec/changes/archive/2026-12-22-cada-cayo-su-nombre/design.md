# Design: cada-cayo-su-nombre

## Decisions

**D1. The name is the shape's.** The shape is already dealt without a repeat in a run, so a name on it is never met twice either. It costs a row of text.

**D2. The line says the shape and points at the raft.** The shape, because it is the one thing a player on the sand cannot see and the map page confirms. The raft, because it is the reef's best find and out of the picture on landing. The way is one of the eight that the other landing lines use, true on every seed.

**D3. What happened to its people is not said.** The line says a raft with nobody on it. The place itself says the rest.

**D4. On the layout's meta, not in its text.** The family's id goes where the variant's goes, after the island is made, so every reef keeps its hash and an island loaded from its text on a client is named by the client's own draw.

**D5. The fork keeps "El cayo del arrecife".** A name of its own there would tell the plain reef from the hole before the crossing, and the hole is a surprise.

**D6. No card is kept for an island the run has not.** A run deals the shape that fits the fewest later stages first, so that a small island's shape is not wasted. The conch fits every stage from the fifth island on and so always waited. The count now stops at the last stage where the journey may hold a reef, and the three shapes of the fifth island are dealt alike.

## Reference games

- **Shattered Pixel Dungeon** (`levels/Level.java` `Feeling`, told by `scenes/GameScene.java` on entering): a floor may have a feeling, one line that says what sort of floor it is, and the rest say nothing. Borrowed: the line on entering, for every plain reef.
- **DCSS** (`dgn-overview.cc`, `overview_description_string`): the overview lists the places worth going back to, by name, and a plain floor is a number. Rejected: here the plain island is the one that needs a name, since three of them are the run.
- **Brogue CE** (`RogueMain.c`, `startLevel`, `levelFeelings`): two depths of forty speak on entering, both at the end. Rejected as too few.
- **Don't Starve Together** (wiki, *Biome*): biomes are known by their ground, and the character comments on what is examined. Borrowed: the character is who says it.

## Risks

- A tall reef's shape is not seen until the map page has filled in. The line is a promise that the map keeps.
