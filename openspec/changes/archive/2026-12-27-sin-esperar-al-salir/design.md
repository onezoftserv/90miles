## Decisions

1. **Nobody waits; the source collects later.** `IslandSource` already takes what its threads finished the next time an island is asked for, and `GameShell` already stops and collects all of them as it leaves (`IslandSource.give_up`). So the wait at a run's end protected nothing in the game.
2. **Only where somebody sees to the threads.** The shell sets `IslandTravel.leaves_threads`. The dev scenes and the tests that build a run without a shell still wait, because Godot never finishes closing while a thread is making an island.
3. **The island is not called off.** Stopping it would free the slot sooner, but the player who leaves and goes on again wants exactly that island, and a stopped one would have to be made again from the start. What is lost: a kept run's islands may queue behind it, which "Seguir" waits for behind its line, as for any other.

## Reference games

Shattered Pixel Dungeon makes one floor at a time on a thread behind its loading picture, and its back button does nothing until the floor is there (`InterlevelScene.java`: `create`, `onBackPressed`), so a floor half made is never left. Rejected: a player here may leave at any moment. Brogue CE makes its levels with no thread, and `en-un-dos-por-tres` found the same need for nothing in DCSS. Nothing borrowed.
