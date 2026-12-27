## Context

`IdleWatch` is the host's count of each player's silence. `uno-se-apura`'s design knew that a lookout may well stand still and took 90 s for it; a crossing lasts longer than that, and nobody had tried it in the hurricane.

## Reference games

- **DCSS**: borrowed. A delay (`delay.cc`) is something the player is doing though they press nothing: whoever rests, waits or reads has an activity with a name. Here too, waiting has a reason and the reason is asked.
- **Shattered Pixel Dungeon** and **Brogue CE**: nothing to borrow. Resting there is a key held or a command, and nobody else is watching.
- **Don't Starve Together** (wiki: Caves, player list): rejected as it is. Its list says who is there and never what they are up to; ours says it because the raft waits for everybody.

## Decisions

1. **Asked of the moment, not of the clock.** A longer time than 90 s would cover the hurricane and make the word useless for whoever really left the keyboard.
2. **The reasons are the game's own.** The roof is the hurricane's own test (`GridTerrain.is_sheltered`), the green is the guard's own (`MovementStep.Stealth.HIDDEN` while crouched), the watch is the crossing's own (whoever it counts at a bow, the lookout or not). None is guessed anew.
3. **The crossing tells the session** (`keeps_watch`) as a phrase or a pointed spot does, so the count knows nothing of rafts.
4. **While the hurricane is only warned it counts as before.** There is a raft to tie down then.
5. **Solo**: there are no rows, and the count changes nothing of the run.
