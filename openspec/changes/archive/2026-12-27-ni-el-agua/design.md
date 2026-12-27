# Design: ni-el-agua

## Decisions

**D1. The shallows have the pattern, not the deep.** Waves over the deep water were tried first. They ended in a square where the island's grid ends, in the middle of a sea that goes on to the frame, and they were what one saw first on the whole page. The shallows are a band round the land: the same strokes there draw the coast, which is what a paper chart does with a shoal. They also answer the question a player has, which is where one can stand.

**D2. One pattern for all the water.** The brackish water of the mangrove is swum like the deep, so it is plain like it. The reef's flat is ground one walks on at any tide, so it is plain too, and the shallows beside it are not.

**D3. The tide's dots are darker, not hollow.** They are 3 pixels high, with no room for a middle. The rule asks for one or the other.

**D4. The ring is shown by whoever shows the row.** `MenuLook.follow_ring` did it already for the lists of Recuerdos and of the keys. The libreta's notes ask for it one by one as they are written. It counts the edge of the list too: Enter brought a note back from below one pixel short.

## Reference games
- **Brogue CE** (from the notes of `mareas` and `empapao`; `reference/` is not in this checkout): deep water makes the swimmer drop things, so which water is deep has to be seen before one steps in. Taken: the map says it with more than a shade.
- **Don't Starve Together** (community wiki, our notes in `docs/REFERENCE_DST.md`, "Map and fog of war" and the single-player expansion's islands): each island has a ring of shallows with the deep outside it. Ours are built so too, and the ring is what the map draws.
- **Shattered Pixel Dungeon** and **DCSS**: nothing taken for this; our notes say nothing of how their maps tell water.
