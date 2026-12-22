## Decisions

1. **One counter, already in the player's hands.** The blow already rips a sail left set. The bolt gives the same job a second reason and a visible one, and closes a gap: a sail raised again inside the blow cost nothing.
2. **The same loss once.** A bolt that burns the sail uses the blow's own rip (10 integrity, the fitting gone). The first bolt falls as the blow lands, so a careless crew loses one sail and one 10, never two. What is new is the 20 health at the mast.
3. **No sail, no harm.** The bestiary lists "you" as a tall thing too. At sea the squall already throws in whoever is not tied on a route that dumps; a second blow for the same mistake would punish the raft with no sail, the one that chose the slower trip. Rejected.
4. **Low is crouched or tied down.** Ashore it is crouched or diving. A rider in the water is not struck.
5. **The keeper of the storm key, not a second one.** `SeaLightning` changes when, where and what; the marks, bolts, flash ("Reducir destellos" too), thunder and messages are `LightningKeeper`'s and `LightningView`'s. It is a child of the crossing, which has the same path on every peer.
6. **The host aims, clients draw.** The mark is sent, since a client may hear of a lowered sail a moment late.
7. **"Cayó cerquita" is said aboard only**, once a crossing: "get down" means nothing to a swimmer.

## Reference games

- **Don't Starve Together** (wiki: Lightning, Rain/DST; `docs/REFERENCE_DST.md`, "Lightning"): lightning only in heavy rain, and a tall rod nearby takes the strike. Borrowed: the storm brings it and the tall thing draws it. Ours: the rod is the player's own mast, to be lowered, not built.
- **DCSS** (`beam.cc`, `spl-damage.cc`), **Brogue CE** (lightning in `Items.c`) and **Shattered Pixel Dungeon**: lightning is a spell or an item that somebody aims. Nothing borrowed; the 1.5 s mark before a bolt is `los-rayos`'s.
