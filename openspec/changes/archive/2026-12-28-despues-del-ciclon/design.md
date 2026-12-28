## Context

A second reader took each promise of `lo-que-el-ciclon-se-lleva` and followed the code.

## Reference games

- **Shattered Pixel Dungeon** (`GameScene.examineCell`, `Heap.seen`) and **Brogue CE** (`Movement.c`, `describeLocation`): a thing on the ground is told of only once the player has seen it. Borrowed: that, for a find the sea is drawn over. **DCSS** (`map_knowledge`) goes on naming what lay on a cell when it was last seen; here nothing was seen yet. **Don't Starve Together** (wiki, "Ghost"): one who has died goes about with a view of their own. Borrowed: that view counts.

## Decisions

- **D1. One question.** `WorldItem.is_seen` already answers for the prompt; the mark asks it too, and what opens signs and palms asks `under_sea`, for a find in the air may well be behind a palm.
- **D2. What a player looks from** is `Cangrejos.figure_of`: their crab, else their body. The camera's limits are the island's, the same for both.
- **D3. The knocks.** A finished work is heard by its puff, and a boat tied, mended or lost has its own sound. The puff on the boat is the dust alone (`BuildPuff.half`). Rejected: writing the knocks into the rule, since the rope would be heard under a hammer nobody holds.
- **D4. Ahead of the wind.** `WindStance` takes out of a figure's way as much as the wind has blown. A figure seen over the network goes on for `SnapshotInterpolator.CARRY_ON_S` past the last word of it, so in a long frame it is ahead of that by so much: this is taken out too, and owed back as it waits. Not for whoever is known to press a way: what they go over the wind is their own step. Rejected: a wider doubt about what a walk is, since a friend who walks slowly would slide.
