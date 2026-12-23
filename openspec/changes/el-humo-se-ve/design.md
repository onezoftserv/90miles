## Reference games

Only a mark of the interface is drawn again; no rule is touched.

- **Shattered Pixel Dungeon** points at a goal out of view with a compass (`ui/Compass.java`), and **Brogue CE** and **DCSS** have the whole map in view: none has a sign in the world's own terms for "somebody is over there". Rejected: an arrow with a head on it, which would say who.
- **Don't Starve Together**: other people's fires are seen by their light, near. Ours are seen from afar by their smoke, by day too.

## Decisions

1. **A sheet and not circles.** The palette, the light from the top left and the dark edge are the same as in every other drawing (`docs/ART_RULES.md`), and a test compares the file with the tool.
2. **The fire is seen.** Smoke alone, at a view's edge, over surf, is a cloud. Two sticks and a flame tell what it comes from.
3. **Three puffs, a third of the climb each loop**, so eight cells are enough for a smoke that never repeats on the spot.
4. **In a window, with an arrow.** On an island the view's edge is sand as often as sea. Played as a beginner, the bare smoke stood over a fuel drum as if it burned, and slid along the beach with the walk. The HUD's small window and the raft's arrow say that it is a sign, and where to go.
5. 24×30 px in its window, where it was 18×40 with none: a puff that leans needs the room.
