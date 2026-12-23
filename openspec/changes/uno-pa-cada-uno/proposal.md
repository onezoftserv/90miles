# Proposal: uno-pa-cada-uno

## Why
A reading of `de-a-dos` (#655) against the game found four things that were not so:

- With two friends on the ground, the same player was sent for both, the first by number and not the one with less time left. The other player on their feet was told nothing.
- Whoever was dead or caught read the wrong name for who had the missing piece, or "Otros" of a single friend.
- A friend who dropped and came back got a new number, and both errands swapped in the middle of the work.
- A guest whose clock ran more than a second ahead was never told that the hurricane had taken the raft.

## What Changes
- Each fallen friend gets a different rescuer while there are enough, the least time left first.
- The one friend with the rest is counted without the viewer.
- A friend who comes back takes their own place again.
- What the hurricane took is counted from the moment things break on that screen.

## Impact
- Code: `objective.gd`, `build_site.gd`, `hurricane_keeper.gd`, `storm_toll.gd`. Nothing new travels and no difficulty number changes. Alone the rows are as they were.
