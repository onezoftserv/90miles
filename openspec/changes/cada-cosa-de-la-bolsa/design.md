# Design

## Decisions

- **D1 Each icon was judged alone, then in a crowd.** At 8× to see the drawing, then at its real 16 px on the sand and in the bag's dark slot, beside a person of the game. An icon that needed its name, had two tones, or read as another item was drawn again. 72 of 74 were. The patrol's logbook page and the dry-grass sheaf were tried again too, and the old ones were better, so they stay.
- **D2 One picture for the ground, the hands and the bag stays.** Two sizes were thought of, a bigger one for the bag. The slot shows 16 px at the same whole-number scale as the world, and a player learns an item by finding on the ground the picture they know from the bag.
- **D3 Fill the box.** An icon has 14×14 px and the old ones used about half of it: a can 6 px wide, a flare 3. The new ones use the whole height or the whole width. On average an icon went from 72 to 93 coloured pixels and from 5 to 8 colours, and the icon with most outline went from 69 % of it to 48 %.
- **D4 The size is the bag's, not the world's.** A coconut and a jerrycan fill the same box, though one is five times the other. Everything a player can pick up has to be seen on a beach at 1×, so items are signs. They stay under half a person's height.
- **D5 One telling detail.** Each drawing carries the one thing nothing else has: a rocket on Yunior's notebook, an anchor on the captain's diary, a cow's head on the tin of meat, a cassette in the tape player's window. No letters: at this size they are noise, and the specs of the can, the page and the dominoes ask for none.
- **D6 Families by build, members by colour and state.** What is one kind of thing shares its build and its materials: the glass of water, the jerrycan, the rolled chart, the blue rag. The member is told by what is in it or by what happened to it. The glass is the one of the second half (`cada-cosa-que-queda`), 7 px wide, so the boiled and the swimming-pool water stand beside the rain, the sea and the still as one set; the boiled one is lower, to leave its steam room. The broken bottle is the neck of a rum bottle, as its text says, so it is amber like the rum and no longer green; green glass is the bottle of papers alone. Two books never share an outline either (a dog-ear, a swollen log, a ribbon), since the silhouette rule holds for every pair.
- **D7 Raw and cooked.** Raw keeps the live colours, cooked is brown and orange with grill marks. The crab, the fish and the iguana keep their pose, since their raw colour (red, blue, green) says it all. The hutía changes it, because a brown animal and the same animal roasted are one picture at 16 px: it becomes a leg on its bone.
- **D8 A thin line may be only black.** The outline of 1 px round a 1 px wire makes it 3 px thick, a cable and not a wire. So a wire, a string or a wisp of steam in the clear is one bare black line. A short one, like the steam, joins its pixels side to side: joined only at the corners they are specks. It is still black on the master palette and still counts as outline in the half-outline limit, which every icon passes.
- **D9 Rows of letters, one tool.** The drawings live in `tools/art/bag_icons.py` as rows of palette letters, as heads and flasks already do for the figures, so a pixel is changed in a text editor and seen in a review. The tool adds the outline, sets every icon on one line and refuses a shape too big, a colour off the palette, an icon mostly outline or two with one silhouette. It writes the hand sources that `items.py` already builds from, so the recipe did not change.
- **D10 No new colours.** The master palette is full. The drawings use its ramps for wood, metal, cloth, leaves, skin and glass.

- **D11 Looked at again by somebody else.** A second pair of eyes that did not know the names read all 72. 16 of them failed and were drawn again, the hard ones in three to nine rounds, and a last look over the whole set changed seven more (the pool water, the broken bottle, the broken compass, the tin of meat, the fish with the mushroom, the conch and grandfather's knife). What it taught:
  - *Two things in one picture stand on a diagonal with ground between them.* The flint right under the steel closed into an hourglass; the steel is now up on the right and the stone down on the left.
  - *A ring reads by its hole.* The truck's tube had a slot of 4×1 px and was a curling stone; it has 6×3 now, and its valve back.
  - *An animal reads by what breaks its outline*: the hutía's ear and tail, the iguana's four feet.
  - *A thing taken away is drawn as gone.* The jug with no cap had the cap hanging beside it, a scribble; now it has only its open mouth and a dent.
- **D12 The iguana from above, not from the side.** The notes asked for a low, long iguana side-on. Drawn three times that way it was a frog or an otter: 12 px do not hold a head, a dewlap, four legs and a long tail in a row. From above the same 12 px give a head, four bent legs, the crest as a yellow line and a tail that curls, which is a lizard at 1×, and the roasted one already lay so.
- **D13 The bottle of papers stands up.** Lying down it had 6 px of height for a body, a neck and two papers and read as a mug or a tube of paste. Upright it has 12, so there is a neck, a cork and two rolls with green glass between them.

## Solo

Icons are drawing only, on each machine. One offline player sees the same picture on the ground, over the hands and in the strip, and the test runs with exactly one.

## Reference games

The clones in `reference/` are not on this machine; what follows is from the project's own notes (`docs/REFERENCE_DST.md`, the designs of `art-pass` and `art-objetos`) and the public descriptions of those games, and only ideas are taken.

- **Don't Starve Together** (wiki pages "Inventory", "Items", "Food", "Crock Pot"): borrowed, that the thing in the slot is the thing that lay on the ground, and that a cooked food keeps something of the raw one so the pair is learned once. Rejected: its hand-inked look, and big pictures with fine line, which need far more than 16 px.
- **Shattered Pixel Dungeon** (`ItemSpriteSheet.java` and `ItemSprite.java`, as noted in `art-pass`): borrowed, one silhouette per kind with the member told by colour, as its potions and scrolls are, and a shadow sized by the item. Rejected: colours dealt anew each run, since here a colour is what the thing is.
- **DCSS** (`tiles_creation.txt`, as noted in `art-pass`): borrowed, that a tile is judged small and on the real floor, not on white, and that light falls one way on all of them. Rejected: badges over an icon to say its state; ours draws the state.
- **Brogue CE**: items are letters of one colour by class. Borrowed, only the question it answers: what class of thing is this, from far away. Rejected: the letters.
