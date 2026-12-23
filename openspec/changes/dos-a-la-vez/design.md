## Reference games

- **Shattered Pixel Dungeon** (`effects/FloatingText.java`, the `stacks` it keeps by place): texts of one place push each other up, and the older ones do the moving. Rejected here before and still: a line being read should not move, so the newer one gives way. Its stack has no ceiling; ours does, the HUD.
- **Brogue CE** (`Rogue.h`, `MESSAGE_LINES`) and **DCSS** (`message.cc`): what is said has rows of its own that nothing else is drawn on. We say it over the heads because who says it matters with four players; borrowed as the rule that nothing is drawn over it.
- **Don't Starve Together** (the wiki's "Characters" quotes; `docs/REFERENCE_DST.md`): speech floats over each head and overlaps when friends stand close. Rejected: the owner wants each line readable.

## Decisions

1. **The other side, not another height.** Over the speakers there is one place between the heads and the strip, and the first line has it. Under them there is the sea between the raft and the libreta card.
2. **The order of tries.** Where it usually stands, up clear of the older ones, and only when that ends under a window or off the picture, the other side and then the same side stepped aside. With no room anywhere it stays where it was pushed: half a line beats two on top of each other.
3. **Below the prompt.** The prompt at sea hangs under the rider by its own rule (what comes, comes from ahead) and is drawn by the HUD, so over any bubble. It is one row; the line goes on right below it with its tail up.
4. **Wider before hidden.** At sea there is little height and all the width: five rows under the strip lose the first one, the same words in three rows do not. Only when the usual rows have no room anywhere, and once; the words do not wrap back while they are read.
5. **It does not jump back.** A line that hangs under its speaker for a quarter of a second stays there when the other line ends (que-se-lea's own rule).
6. **The notes' marks at the name tags' height (20)**: over the weather (10), under what is said (21).

## Solo

With 1 player the same holds for the player's line and a companion's, a sign's or a loudhailer's; the tests are played alone with a second speaker.
