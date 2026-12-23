# Design: la-flecha-aparte

**D1. It is the post that moves, not the button.** Two ways were open. The press could be refused to whoever is aboard, but the post would still be drawn through the deck on 5 reefs of 28, and whoever stands beside something that says nothing learns nothing. Moved, there is no rule to explain. `cada-cosa-a-mano` D1 stays as it is: what stands beside the raft has the button of whoever stands at it, and now nothing that the game itself puts up for good stands so near.

**D2. Two cells.** A press reaches a tile and a half (`InteractionPicker.REACH_PX`, 24 px). From the middle of a cell the post one cell off, or one cell off across the corner (22.6 px), is within it, and one two cells off (32 px) is not.

**D3. The bed is read off the ground, as the raft's picture is.** `RaftBed.under` says which cells she is drawn over from the ground the island was built with, never the tide's, so every peer has the post on the same cell whenever they arrived.

**D4. No room, no change.** On a spit she covers whole the post stands on the nearest cell three from the site, as before: a post in her way is better than a fork nobody can choose at.

## Solo

It is the same rule for one offline player and for four; the test runs with exactly one.

## Measure

42 islands (14 seeds, islands 2 to 4), by `RumboKeeper.cell_on`:

| | before | after |
|---|---|---|
| the post on the raft's deck | 5 | 0 |
| the post off the raft but within a press of her | 32 | 0 |
| cells from the raft's site | 3 | 3 to 4 |

48 islands compared thing by thing before and after (5,957 lines: items, sites, animals, people, everything that answers the button): besides the post, eleven camps stand a little apart (their mates and piles, and the talker of three) and so does Yoyo three times, all of them beside the raft.

## Reference games

From our notes (`docs/REFERENCE_DST.md`) and earlier changes' readings; ideas only.

- **Brogue CE** (`Architect.c`, the space a machine's features claim, read for `cada-cosa-a-mano`): a feature claims the cells round it and gives them up when there is no room. Borrowed whole, D2 and D4.
- **Shattered Pixel Dungeon** (`Level.java`, where a drop may lie; read for `con-quien-hablas`): what is placed later keeps off what is there. The raft is drawn later than the post, but her place is known from the start.
- **Don't Starve Together** (our notes, "Building placement"): nothing may be built where a thing already stands. Rejected here: the raft's site is the island's, not the player's.
