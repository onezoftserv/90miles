# Design

## Decisions

- **D1 The name test.** Each icon was looked at alone at 8 times its size with its name covered, then at its real size on sand and in the bag's slot. An icon that needed its name was drawn again; one that did not was left alone, even if plain. Nine stayed: mango, expired pills, newspaper, jug, wristwatch, grapefruit, the three-generation envelope and the two straw hats. New versions of the envelope and the hats were drawn and thrown away, because the old ones read better.
- **D2 One telling detail.** Sixteen pixels hold one idea. The lighter is lit, the spoon lure has its hook, the ration book has half its boxes stamped, the note has a smile, the battery shows its plus and its minus. Where an old icon had two ideas, one went.
- **D3 Families share a body.** The four glasses are the same glass, painted from one set of rows, with what is in it and one small thing beside it: a drop for rain, a small fish for the sea, a sun for the still, sugar lumps for the milordo. A player learns the glass once and reads the rest. The three stews share a bowl; the ruined one is the same bowl running over. The well's water is in a bucket, since that is where it comes from.
- **D4 A pair must differ at a glance.** Raw and roasted eggs, one feather and two, clean ball and dirty ball, empty cooler and full, whole net and tangled: each pair keeps the family and changes the silhouette.
- **D5 Icons as rows of letters.** `things.py` holds each icon as 14 rows of 14 letters of `paint.py`'s palette, the box an icon may fill. The black line is grown round them, so it can never be open, and a row of the wrong length is refused. It is the way `ground.py` and `houses.py` already work, and a change to an icon reads as a change in a diff.
- **D6 Ink.** Hooks, claws and legs are strokes one pixel wide. They are laid in black after the outline ("#"), and are kept few: an icon is never more than half black.
- **D7 The endings' things follow the people.** The picture is seen once a run, doubled. A chair is 20×26 beside a person of 28, so the 16 px thing on its seat leaves the back and the arms in sight. The phone is 24×48 and stands over the caller's head. The deck is 336 wide, more than the picture's 320, so the cutter is bigger than what we see of it. What stands on it keeps clear of the party and the guards.
- **D8 Where the chairs go.** With wider chairs the row starts nearer the party and steps 19 px, one less than a chair, so neighbours share an outline. Ten chairs fit in the picture, one more than there are companions. Their feet stay at 105, over the highest the caption reaches (116) and in front of whatever the party landed in.
- **D9 No real marks.** The officers wear plain caps and boards, the deck has no number and no flag, the internet card and the phone have no maker, and the writing on labels is strokes that read nothing.

## Open

- The endings' pictures are drawn at 320×180 and doubled, so their pixels are twice the game's. It is how they were built, and it suits a still picture, but it breaks "one pixel grid". Changing it means composing six pictures again at 640×360.

## Reference games

The clones in `reference/` are not on this machine. What follows is from `docs/REFERENCE_DST.md` and the public descriptions of those games. Only ideas are taken.

- **Shattered Pixel Dungeon**: borrowed, that potions share one bottle and scrolls one sheet, and only the inside changes, so a kind is known before the item is. That is D3. Its unknown potions hide which is which; ours never do, since water you cannot tell apart is not a choice.
- **Brogue CE**: rejected, one letter a category with the colour doing the rest. It is clear, but it needs the name line, which is what this change takes away.
- **DCSS**: borrowed, that an item's tile is a silhouette first and that artefacts are the plain item with one mark on it (our signed ball, Ramón's trap). Rejected: tiles that fill the whole cell, because ours also lie on the sand and need air round them.
- **Don't Starve Together** (wiki pages "Crock Pot", "Spoilage", "Inventory"; `docs/REFERENCE_DST.md`): borrowed, that a dish shows its ingredients on top, and that a cooked food is the raw one changed and not a new thing. Rejected: its ink outline of uneven width; one pixel is all we have.
