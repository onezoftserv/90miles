# Design: sin-fiarse-del-color

## How it was looked at
Every sign of the game was listed by reading what draws it, five parts at a time: the screen's windows, the world, the bag, the pages, and sizes. Each pair of colours that means something was measured with CIEDE2000 through the matrices of Machado, Oliveira and Fernandes (2009) for the three whole deficiencies, and screenshots of the running game were drawn through them. A pair under 15 with no second cue went on the list; about 120 signs came out well and are left alone. The partial deficiencies, which are far more common, see more than this, never less.

## Decisions

**D1. A mark, not a mode.** There is no "colour-blind mode" that swaps the palette. Whoever needs one often does not know it, has to find it, and it would double every picture to keep. A shape helps everybody, also in the rain, at night and far from the screen, and it makes the store page true as it is.

**D2. The four fruits keep one outline.** The look of an unknown plant is dealt each run, so the outline must not say more than "a fruit". A mark inside does not say what it does either. The green one stays plain, because "the plain green one" is what a player learns; the orange one, its double, gets the ribs. Red against green is told by how light they are (24 apart), and the yellow one is the lightest of all.

**D3. The test asks for pixels and lines.** `sights.unlike` counts the pixels two pictures of one outline show in two clearly different colours, and the lines inside one that the other lacks, since a rib or a vein is seen whatever its colour. Under 20 they are one picture. Before this change the orange and the green fruit had 0, the berries 4, the leaves 14. It runs over every picture of the bag, so a new one that repeats an old one in another colour does not get in.

**D4. The map's patterns are ink on light ground and paper on dark ground.** The page picks by how light the ground is, so the strokes hold 3:1 against it for whoever sees no colour at all, also where only the charts showed the ground. They are drawn in runs of cells, cut from one picture that repeats, so a walk across the island costs a few dozen pieces and not a thousand. Only the grounds that change what a player does have one: brush (hides), trees (shade, dry ground in the mangrove), a cliff (a fall). Sand, dune and rock stay plain, or the map would be all pattern. The pattern is laid on the chart's pixels, so a bush of one cell can fall between two of its dots: a clump that would show no stroke gets one of its own in its middle.

**D5. A shape for a friend on the map only.** The crew list's square is 6 px with a cream line; at that size a disc and a square are one thing, and the name is beside it. On the map the marks are 8 to 11 px and stand alone.

**D6. The arrow carries a picture, not a friend's name.** A lone friend's arrow stays without a name ("Whose arrow it is"), and the raft's says what it is with the picture of the raft that the HUD already uses. Where the goal leads elsewhere, to a roof or to another way off, it carries the little flag that stands beside the goal's words: one picture that says "what you are after" serves every goal there may be. Where a window pushes the picture away, the lone friend's name takes its turn.

**D7. The focus ring's dark line is outside the ring.** Yellow between two dark lines stands out on paper and on the dark windows alike. It takes one more pixel, which every list that scrolls now keeps in sight (`MenuLook.RING_PX`).

## Reference games
- **Don't Starve Together** (wiki, and our notes in `docs/REFERENCE_DST.md`): the meters are told by their picture and by an arrow that says up or down, not by colour alone, which ours already follow. Its map draws each ground with a texture of its own, the idea taken here.
- **Brogue CE, DCSS and Shattered Pixel Dungeon** (`reference/` is not in this checkout, so from our earlier notes): the first two write each thing as a letter, so shape comes first and colour second, and their unknown potions are told by a named colour. Ours have the name of the colour too ("Fruta verde"), and it is the picture that failed.

## What is left as it is
- The steps of a meter (cream, orange, red): the number, the bar's length and the pulse say it.
- The four friends' clothes and names in the world: hair, name and place tell them (`cual-es-cual`).
- The arrow on "worn" and the cross on "cures" in a slot differ in shape, small as they are: sizes come in the next change.
