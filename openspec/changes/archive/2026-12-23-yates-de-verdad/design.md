# Design

## Decisions

- **D1 The hulls are the boats' own.** `yachts.py` takes its hulls, decks, rails and masts from `boats.py`, so a wreck and a boat that sails are drawn by the same hand, and adds what only a pleasure boat has: moulded cabins, smoked glass, pulpit rails, awnings.
- **D2 Each lies its own way.** Two moves over whole rows and columns, heeling and trimming by the stern, are made before the outline is drawn, so the line stays one clean pixel. No two of the six lie alike: on her side, down by the stern, bow to the sky, nearly level.
- **D3 One frame size for six boats.** 112×96 holds the longest hull and the tallest mast. The berths are at least six tiles (96 px) apart, so two neighbours can touch at most at a bowsprit.
- **D4 The dive's reach follows the picture.** It was 1.5 tiles from the middle of a hull 40 px long: the whole hull. The same rule on a hull of 90 px is 2.5 tiles. Kept at 1.5, a player working beside the bow would hear nothing and not know why. Two and a half tiles is still less than half of the way to the next berth.
- **D5 A bank of sand with a mast in it, and no cross.** The first drawing had a crosstree on the stump, and out of a mound of sand it was a grave. A rag of sail flies from it instead.

## Reference games

- **Don't Starve Together** (wiki pages "Shipwrecked: Wreck", "Sunken Chest"; `docs/REFERENCE_DST.md`): borrowed, that a wreck stands out of the water so that it is found by its silhouette. Rejected: hiding what it holds until it is opened.
- **Brogue CE** (item library, as `los-yates` records): what each vault holds is in plain sight before choosing. That is what the size is for.
- **Shattered Pixel Dungeon, DCSS**: one cell a thing. Nothing to borrow.
