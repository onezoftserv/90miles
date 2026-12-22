# Design

## Decisions

- **D1 The rules keep their deck; the picture outgrows it.** The deck is 4×2 tiles in the crossing's rules: seats, hold cells, lanes and hits are counted on it. So the picture has that deck in its very middle and reaches past it: 10 px to each side, a few px north and 16 px south, where the drums stand in the water. Rejected: a longer deck, which would move the lanes a rock hits; and a scaled sprite, which breaks the one pixel grid.
- **D2 How far it reaches north.** Two things meet there: a swimmer north of the deck is drawn under it and must still be seen, and their head is 22 to 38 px over the deck's middle. So no deck is drawn above 30 px in the columns where swimmers hold on. South is free, so that is where the raft grows.
- **D3 Bow to the north.** Every crossing scrolls south, so the vessel sails up the screen. The boats were drawn pointing east. Now the bow is north, its inside is seen from above and its stern faces the viewer, with the outboard and the hole where the sea comes in.
- **D4 What is where.** The raft is read by three strong things and not by twenty small ones: the four black tubes at the corners, the turquoise door in the middle, the two coloured drums at the stern. Each state changes one of the three: whole has all; worn has a tube gone flat, a board missing and the door faded; breaking has the door hanging, one drum and the frame bare. Water shows wherever wood is missing, since a hole in the picture is the sea.
- **D5 The sail in two pieces.** A sail as wide as the deck would hide the crew if it were drawn over them, and look painted on the boards if it were drawn under. The mast stands on the deck, before it; the yard and cloth hang behind the deck and behind any swimmer at its edge. The awning and the stuffed tube go behind too. Fittings and the mast stay under the riders, as before.
- **D6 On the beach the raft is underfoot.** A deck of planks is walked on. The raft, its site and the other balseros' raft are drawn over the sand and under everybody, so nobody disappears behind a raft that lies flat.
- **D7 Each deck says where it meets the sea.** The wake used to run round the 64×32 rect. The frames' `.tres` now holds `metadata/hull` (what touches the water), `metadata/water_row` (how high the sea comes up) and, for a round bow, `metadata/bow_px` (how wide the ripple before it is). A deck that says none is drawn as before. Data, not code: a new vessel edits no script.
- **D8 A rock stands on its line.** Rocks and debris are as wide as the lane they hit, and taller than they were. They were centred on their beat; now their waterline is half a tile south of it, where it already was for the old 16 px pictures, whatever their height.
- **D9 Painted by code, no packs.** `rafts.py`, `vessels.py` and `title_raft.py` paint every one of these pictures from a brush box and hand-set stamps, the same bytes each run. The structure builder copies them whole, and can now build one named sheet, so nobody needs the packs for it. The eleven hand sources that were glued together before are gone.
- **D10 The title.** The old one was a flat black silhouette. The raft is seen from the side, at dusk, with the light behind the sail: its patches show through, one lamp is lit on the mast, and the four are one at the steering oar, a woman sitting on a crate, one looking ahead and an old man fishing. Two frames on the swell, as before.
- **D11 What stays.** The coast guard's launch, the lagoon's car and the vessels ashore belong to the change that takes boats. Until then the launch's picture (94×37 px) is as wide as the raft's and lower than it, so the spec compares it with the raft's deck.

## Reference games

The clones in `reference/` are not on this machine; what follows is from the project's own notes and the public descriptions of those games, and only ideas are taken.

- **Don't Starve Together** (wiki pages "Boat", "Leak", "Boat Patch", "Mast"; `docs/REFERENCE_DST.md`): borrowed, that a boat is a deck big enough to walk on, drawn under its crew and carrying what is built on it as separate pieces, so a vessel tells its own story; and that its damage is seen on the boards as water. Rejected: the round deck with no bow, and a mast that hides whoever stands behind it.
- **Shattered Pixel Dungeon**: borrowed, that one thing is told from another by its silhouette before its colour, which is why each state of the raft loses a big shape.
- **Brogue CE**: borrowed, that a danger is drawn on the cell it acts on. A rock's foot stands on the line it hits.
- **DCSS**: its tiles stack a thing's equipment as layers over the same body. The fittings and the sail are layers over one deck, as they were. Rejected: a frame for each combination.
