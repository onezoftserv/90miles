# Proposal: el-polvo

## Why

The owner asked for Don't Starve Together's animation patterns. A finished build swaps the site for the structure in one frame: after a long hold the reward is a cut. In DST a finished structure appears in a puff of dust and settles into place.

## What Changes

- Where a build finishes, a ring of eight sand-coloured dust puffs opens and fades over 0.55 s (`BuildPuff`).
- The new structure's look lands squashed (a spring kick of 0.3, `BodyBounce`) and springs back to its own size. Only the look is scaled; the structure and its collision never are.
- Taking a structure apart (desbaratar) ends in a dust puff on every peer (the session's death puff), and what does not fit in the bag is thrown 10 px out of the wreck on loot-fling's spiral, drawn flying there, instead of appearing under it.
- On the host and solo always; on a client only when it saw the work under way (some progress before the build), so a late joiner told of an old build gets no puff.

## Solo

The solo build path (no session) runs it; `test_el_polvo.gd` has exactly one player's build, offline.

## Calls made without the owner

1. Dust, not sparkles: a raft of driftwood and a fire of sticks rise out of sand, and the puff matches the death puff's look.
2. No sound of its own yet: the work sounds already end the build.

## Impact

Drawing only. Nothing in the simulation changes and nothing new is synced.
