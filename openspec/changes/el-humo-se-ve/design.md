## Reference games

Only a mark of the interface is drawn again; no rule is touched.

- **Shattered Pixel Dungeon** points at a goal out of view with a compass (`ui/Compass.java`), and **Brogue CE** and **DCSS** have the whole map in view: none has a sign in the world's own terms for "somebody is over there". Rejected: an arrow with a head on it, which would say who.
- **Don't Starve Together**: other people's fires are seen by their light, near. Ours are seen from afar by their smoke, by day too.

## Decisions

1. **A sheet and not circles.** The palette, the light from the top left and the dark edge are the same as in every other drawing (`docs/ART_RULES.md`), and a test compares the file with the tool.
2. **The fire is seen.** Smoke alone, at a view's edge, over surf, is a cloud. Two sticks and a flame tell what it comes from.
3. **Four puffs, a quarter of the climb each loop**, so eight cells are enough for a smoke that never repeats on the spot.
4. 26×40 px, where it was 18×40: a puff that leans needs the room.
