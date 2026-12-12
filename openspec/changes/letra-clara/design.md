# Design: letra-clara

## References

- **Don't Starve Together** (`docs/REFERENCE_DST.md` "Examine lines", from the [Controls](https://dontstarve.wiki.gg/wiki/Controls) and character pages): the character's spoken lines sit overhead, so the space over the head is where the eye already goes. Borrowed: put the prompt there when its own place would cover the body. The Controls page lists only bindings; how DST marks a controller's target is [unverified], so the chevron over the target is our own call, not a borrowing.
- **Shattered Pixel Dungeon** `effects/FloatingText.java` (`update`): a float keeps full alpha for the first half of its one-second life, then fades, rising a tile. Borrowed: hold before fading. Changed: our rise eases out and lasts 1.4 s, since our floats carry words ("+15 Sed"), not just numbers.
- **Brogue CE** and **DCSS**: text lives in the message log, never over the map, so nothing covers the actors. Taken as the principle (text must not hide what moves), not the layout: we keep text in the world.

## Decisions

- D1. The body rect is the drawn head top (`BodyLook.head_y`) to the feet line (+4 px), 7 px either side: the art's figure, not its 32 px frame.
- D2. Every player of the run counts, not only the local one: a prompt over a teammate's face hides their animation the same way.
- D3. The chevron is drawn by the prompt itself (`_draw`, outside its rect), so it hides and shows with it and needs no node of its own.
- D4. The chip's pips shrink from 4 px to 3 px, so eight still leave the bar over two thirds of the row.
