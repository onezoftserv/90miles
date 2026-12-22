# Design

The row uses `IslandRoutes.loose`, the same rule as the prompt's "Won't even reach the corner." (under 50), so the two never disagree. It comes before the wait for the dark, since the day is when there is time to mend. Resting until dark does not read the row (`Objective.raft_waits`) and works as before.

A raft between 50 and its maximum launches with no warning, so the row says to set off. The list still opens on the mend there, because that is what most people open it for.

Rejected:
- Pointing the arrow at the bench. The raft is mended at the raft, and the arrow already points there.
- A mend straight from the launch prompt. One key would do two things in one place.

## Reference games
- Shattered Pixel Dungeon, `Hunger.act` and its `onhungry` line: it names the problem and leaves the cure to you. Rejected here, because the cure is one row in a list nobody has opened yet.
- Brogue CE, the status bars of `printMonsterInfo` (`IO.c`), such as "Weakened": the state is always on show. Ours is too, in the raft chip. It was read, and still said nothing about what to do.
- DCSS, `hints_healing_check` (`hints.cc`): the hints mode speaks up when you are hurt and says how to heal. Borrowed: one line, the most urgent thing.
- Don't Starve Together (wiki: Boats, Boat Patch): a leaking boat is patched with one item where it leaks. Same idea: the fix is where the damage is.
