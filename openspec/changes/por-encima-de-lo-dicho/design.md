## Context

These came out of watching whole runs, not out of one feature. Each was made by two merges that never met: the bubbles got a plate, the floats got a longer life; the red tide gave the sea's food a second poison, the row over the bag learned to name poisons.

## Reference games

- **Shattered Pixel Dungeon**: `effects/FloatingText.java` (`push`) keeps the texts of one spot in a stack and moves the older ones up so none covers another. Borrowed: what floats makes room. Ours moves over the bubble too, because there the hero never talks. `Game.java` (`update`) counts at most 200 ms a frame. Rejected as the cure for the spring: at 200 ms ours would still blow up.
- **Brogue CE**: `Items.c` (`itemDetails`) describes an item by what it would do to this player now, with their own numbers. Borrowed: the line about the fish depends on who holds it and where.
- **DCSS**: nothing taken; its messages go to a log under the map, where nothing floats.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, the wiki's "Health" and "Hunger"): the meters flash and no number leaves the body, so there is nothing to keep apart.

## Decisions

1. **The floats move, not the bubble.** A line lasts seconds and is being read; a float has not been seen yet. They start over the highest thing in their column, found again each frame, because a line may start under them.
2. **With no room above, they stay on the body.** A number out of the picture tells less than one over a word.
3. **The risk is asked with the same conditions the host uses** (`ConditionCheck.all_hold`), so the line can't promise what the roll won't do. An item with nobody holding it (no actor) names every risk it has.
4. **The dark gets the plate and the tail apart.** The shader draws the tail as the triangle it is. Leaving the tail dark would have been simpler, but over a speaker far from any light the plate would hang loose.
5. **The spring in steps of a sixtieth.** Stiffness and damping are data and stay as they are; at 60 frames a second nothing changes. After a whole second it is at rest, so a frozen window does not pay for a thousand steps.
6. **The tide's last step is still told to who it carries off.** They were on the bar when it came; the line is why they are at sea.
7. **The landing's line uses `lo-justo`'s even rows.** The ending's pages, set to the left in their own window, keep theirs.

## Risks

- A float further from the body could be taken for somebody else's. It only moves while a line or a prompt stands over that same body, and it keeps their middle.
