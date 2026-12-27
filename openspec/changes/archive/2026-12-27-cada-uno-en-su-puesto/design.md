## Context

`IdleWatch` is the host's count of each player's silence. Its design took 90 s so that a lookout may stand still, and nobody had tried it in the hurricane, which lasts longer.

## Reference games

- **DCSS**: borrowed. A delay (`delay.cc`) is something the player is doing though they press nothing: whoever rests, waits or reads has an activity with a name. Here too, waiting has a reason and the reason is asked.
- **Shattered Pixel Dungeon** and **Brogue CE**: nothing to borrow. Resting there is a key held or a command, and nobody else is watching.
- **Don't Starve Together** (wiki: Caves, player list): rejected as it is. Its list says who is there and never what they are up to; ours says it because the raft waits for everybody.

## Decisions

1. **Asked of the moment, not of the clock.** A longer time than 90 s would cover the hurricane and make the word useless for whoever really left the keyboard.
2. **The reason is the game's own.** The roof is the hurricane's own test (`GridTerrain.is_sheltered`), the one that decides the harm.
3. **While the hurricane is only warned it counts as before.** There is a raft to tie down then.
4. **Solo**: there are no rows, and the count changes nothing of the run.
