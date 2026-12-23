# Design: la-flecha-aparte

**D1. It is the post that moves, not the button.** Two ways were open. The press could be refused to whoever is aboard, but the post would still be drawn through the deck on 5 reefs of 28, and whoever stands beside something that says nothing learns nothing. Moved, there is no rule to explain. `cada-cosa-a-mano` D1 stays as it is: what stands beside the raft has the button of whoever stands at it, and now nothing that the game itself puts up for good stands so near.

**D2. Two cells.** A press reaches a tile and a half (`InteractionPicker.REACH_PX`, 24 px). From the middle of a cell the post one cell off, or one cell off across the corner (22.6 px), is within it, and one two cells off (32 px) is not.

**D3. The bed is read off the ground, as the raft's picture is.** `RaftBed.under` says which cells she is drawn over from the ground the island was built with, never the tide's, so every peer has the post on the same cell whenever they arrived.

**D4. No room, no change.** On a spit she covers whole the post stands on the nearest cell three from the site, as before: a post in her way is better than a fork nobody can choose at.

**D5. Off the water's edge.** A way off the island floats on the nearest shore water clear of the raft's ground, so the nearest dry cell clear of the raft can be the one bit of beach in front of it: on seed 17's fourth island every dry spot from which the fishing boat could be hailed was nearer the post. A cell with water on one of its four sides is taken only when nothing else is clear of the raft.

**D6. What is fixed gives way, after its draws.** The old cells were so near the site that nothing else was ever drawn there. The new ones are not: a heavy find lay under the post on seed 30's fourth island, the shore's rite point on seed 24's third, and 2 of the 88 draws of the soaked manual's stand on the coast cay. `cell_near_site` cannot ask about them (they are drawn later, from other dice), so they ask it, as the buried caches did since `al-pie-de-la-flecha`: `RumboKeeper.off_post` puts one drawn there on the nearest cell its own rule allows, once everything is drawn, so nothing else of the run moves. The caches use it now too, which keeps a moved one as clear of the rest as the others. The manual's pieces wait behind anything else within reach, so they keep off the cells round the post as well.

## Solo

It is the same rule for one offline player and for four; the test runs with exactly one.

## Measure

42 islands (14 seeds, islands 2 to 4), by `RumboKeeper.cell_on`:

| | before | after |
|---|---|---|
| the post on the raft's deck | 5 | 0 |
| the post off the raft but within a press of her | 32 | 0 |
| cells from the raft's site | 3 | 3 to 4 |

After the review (D5, D6), 144 islands (48 seeds, islands 2 to 4), everything within four cells of the post: nothing shares its cell, none stands by the water, none is within a press of the raft, and every other thing keeps dry ground of its own that is nearer to it than to the post.

48 islands compared thing by thing before and after (5,957 lines: items, sites, animals, people, everything that answers the button): besides the post, eleven camps stand a little apart (their mates and piles, and the talker of three) and so does Yoyo three times, all of them beside the raft.

## Reference games

From our notes (`docs/REFERENCE_DST.md`) and earlier changes' readings; ideas only.

- **Brogue CE** (`Architect.c`, the space a machine's features claim, read for `cada-cosa-a-mano`): a feature claims the cells round it and gives them up when there is no room. Borrowed whole, D2 and D4.
- **Shattered Pixel Dungeon** (`Level.java`, where a drop may lie; read for `con-quien-hablas`): what is placed later keeps off what is there. The raft is drawn later than the post, but her place is known from the start.
- **Don't Starve Together** (our notes, "Building placement"): nothing may be built where a thing already stands. Rejected here: the raft's site is the island's, not the player's.
