# Design

## Decisions

- **D1 A piece may be wider than its lane.** What floats is drawn centred on its beat and only what is as narrow as a lane gets the ring of foam (that rule was there already for the other balseros' raft). A man in a tube is 30 px across: he overhangs his 16 px lane, and the place to grab him stays the middle of it.
- **D2 The creatures' pictures, not a second turtle.** The turtle and the dolphins are cut from the first frame of the creatures' own sheets by `drift.py`, whose test fails when a sheet is redrawn and this is not run again.
- **D3 The castaway is one of us.** He is composed from the players' body and one of the tracked beards, so he is exactly as big as whoever pulls him in.
- **D4 Fifteen looks from five shapes.** The game of not knowing a plant rests on one shape a kind; better shapes keep that rule, so each look is the same rows of tones in other colours.

## Reference games

- **Don't Starve Together** (wiki pages "Kelp Fronds", "Sea Weed"; `docs/REFERENCE_DST.md`): borrowed, that floating weed is lit in clumps and dark below, so it reads as something with a thickness. Rejected: nothing else applies.
- **Shattered Pixel Dungeon** (unknown potions and scrolls, `items/potions/Potion.java`): borrowed long ago and kept, one shape with many colours for what is not yet known.
- **Brogue CE, DCSS**: the same rule in letters. Nothing more to borrow.
