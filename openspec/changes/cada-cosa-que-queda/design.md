# Design

## Decisions

- **D1 The name test.** Each icon was looked at alone at 8 times its size with its name covered, then at its real size on sand and in the bag's slot. An icon that needed its name was drawn again; one that did not was left alone, even if plain. Eight stayed: mango, newspaper, jug, wristwatch, grapefruit, the three-generation envelope and the two straw hats. New versions of the envelope and the hats were drawn and thrown away, because the old ones read better.
- **D2 One telling detail.** Sixteen pixels hold one idea. The lighter is lit, the spoon lure has its hook, the ration book has half its boxes stamped, the note has a smile, the battery shows its plus and its minus. Where an old icon had two ideas, one went.
- **D3 Families share a body.** The four glasses are the same glass, painted from one set of rows, with what is in it and one small thing beside it: a drop for rain, a small fish for the sea, a sun for the still, and for the milordo a sugar lump, its water gone cloudy. A player learns the glass once and reads the rest. The three stews share a bowl; the salted one shows its food with a drift of salt beside it, so it is never taken for the salt itself, and the ruined one is the same bowl running over. The well's water is in a bucket, since that is where it comes from.
- **D4 A pair must differ at a glance.** Raw and roasted eggs, one feather and two, clean ball and dirty ball, empty cooler and full, whole net and tangled: each pair keeps the family and changes the silhouette.
- **D5 Icons as rows of letters.** `things.py` holds each icon as 14 rows of 14 letters of `paint.py`'s palette, the box an icon may fill. The black line is grown round them, so it can never be open, and a row of the wrong length is refused. It is the way `ground.py` and `houses.py` already work, and a change to an icon reads as a change in a diff.
- **D6 Ink.** Hooks, claws and legs are strokes one pixel wide. They are laid in black after the outline ("#"), and are kept few: an icon is never more than half black.
- **D7 The endings' things follow the people.** The picture is seen once a run, doubled. A chair is 18×21 beside a person of 28: a cheap plastic chair, no wider than who sits in it, its arms apart from its seat, with the top of the back and both arms round the 16 px thing left on it. The phone is 24×38: its hood is over the caller's head and its handset just above their hair, and they stand 10 px from its foot, so they can reach it. The deck is 336 wide, more than the picture's 320, so the cutter is bigger than what we see of it. What stands on it keeps clear of the party and the guards.
- **D8 Where the chairs go.** The row starts nearer the party and steps 19 px, one more than a chair, so sand shows between neighbours. Ten chairs fit in the picture, one more than there are companions. Their feet stay at 105, over the highest the caption reaches (116) and in front of whatever the party landed in.
- **D9 No real marks.** The officers wear plain caps and boards, the deck has no number and no flag, the internet card and the phone have no maker, and the writing on labels is strokes that read nothing.
- **D10 A second look.** Another pair of eyes read the finished icons without their names, and 14 were drawn again, with 14 more found on the way. What went wrong is worth keeping: two things in one icon lose both (the key and its car); two heads that touch become one waistband (the nails); a hole as wide as its cord is a check cloth, not a net; a dome with a line sticking out under it is a head in a cap (the motor), and only a long leg with its plate under a square cowl makes it a motor; two dark holes side by side are eyes (the knot). A long thing with parts in an order (the spark plug, the tied tarp, the machete) goes on the diagonal, which gives it half as much length again.
- **D11 The lobster is a Cuban one.** The langosta has no claws. It has two long feelers that sweep back past its legs, and that is what tells it from the crab.
- **D12 A medicine's cross is green.** The red cross is an emblem protected by law, so the pills, the prescription and the suero carry a green one. It is why the expired pills were drawn again after all.
- **D13 The cutter's deck is steel, not stone.** Plates laid like bricks, each with a lit edge, read as a quay. Now it is one painted floor with two long welds and tread plates where people walk.

## Open

- The endings' pictures are drawn at 320×180 and doubled, so their pixels are twice the game's. It is how they were built, and it suits a still picture, but it breaks "one pixel grid". Changing it means composing six pictures again at 640×360.

## Reference games

The clones in `reference/` are not on this machine. What follows is from `docs/REFERENCE_DST.md` and the public descriptions of those games. Only ideas are taken.

- **Shattered Pixel Dungeon**: borrowed, that potions share one bottle and scrolls one sheet, and only the inside changes, so a kind is known before the item is. That is D3. Its unknown potions hide which is which; ours never do, since water you cannot tell apart is not a choice.
- **Brogue CE**: rejected, one letter a category with the colour doing the rest. It is clear, but it needs the name line, which is what this change takes away.
- **DCSS**: borrowed, that an item's tile is a silhouette first and that artefacts are the plain item with one mark on it (our signed ball, Ramón's trap). Rejected: tiles that fill the whole cell, because ours also lie on the sand and need air round them.
- **Don't Starve Together** (wiki pages "Crock Pot", "Spoilage", "Inventory"; `docs/REFERENCE_DST.md`): borrowed, that a dish shows its ingredients on top, and that a cooked food is the raw one changed and not a new thing. Rejected: its ink outline of uneven width; one pixel is all we have.
