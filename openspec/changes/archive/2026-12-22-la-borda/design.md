# Design

`DeckEdge.leaves` answers for a rider aboard an intact vessel, in the crossing's own rider step. Past the edge by no more than one step of a run (10 px), a body is put back on the planks and its outward push is timed. Farther out than that, nobody walked there, so they are in the sea as before.

A client predicts its own player, and the host's answer comes a moment later. So each client also puts its own rider back while the host has them aboard, and nothing jitters at the edge. Nothing new is sent.

A broken raft has no edge, and a swimmers' route no deck: both keep the old rule.

Rejected:
- A rail nobody can cross. Jumping in for a barrel, or for a friend, is part of the game.
- A key to jump. One more key to learn, for something the feet already say.
- Moving the paddle inward. The raft is three tiles wide; every place on it is a step from the edge.

## Reference games
- Shattered Pixel Dungeon, `Chasm.heroJump`: it asks before the jump. Borrowed: leaving solid ground needs a second yes. A question is rejected, because the sea does not stop.
- Brogue CE, `playerMoves` (`Movement.c`): "Dive into the depths?" and "Risk stumbling into lava?". Same.
- DCSS, `check_moveto_terrain` (`player.cc`): the same yes for deep water and lava.
- Don't Starve Together (wiki: Boats, Drowning): walking stops at a boat's edge, and it takes a deliberate hop to leave. Borrowed: the edge holds a walk.
