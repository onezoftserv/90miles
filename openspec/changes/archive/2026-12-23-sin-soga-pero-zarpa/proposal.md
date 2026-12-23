## Why

The newest pull requests were read against what the game does. What was left on screen that is not so:

- **"Mend the raft" on the last bar, with nothing to mend it.** A raft too worn to leave (under 30) finds a rope there (`la-soga-que-quedaba`). One at 30 to 49 may leave and finds none, on purpose. The goal row told both to mend first, so it stood over the second one until the tide took the sand, and never said to go.
- **A run that waits showed somebody else's.** A solo run that is there while its player looks at another window begins stopped (`mirando-pa-otro-lado`), before its first frame. Its map said "Sin isla a la vista" to somebody standing on one, and behind the menu a run gone on with on day 3 read "Día 1" and mile 0.
- **"Hold [Ctrl] and stay under" to who must not hold it.** Who dives with one press (an option, and any touch screen) comes up again by letting go of what they were told to hold. Who has not the 10 of energy a dive takes was told to press a button that does nothing. And who stayed down until the air ran out was told that they came up too soon.
- **"Hold [E] down" with a fish on the line.** Held through its run the line parts.
- **"Out here every stroke costs", a stroke from the shallows and in the middle of a crossing**, where there is no shore to stay close to.
- **"Cross three times by raft"** did not count a raft under sail, nor one out on the Gulf Stream.
- **"Find people on the cays and land with everyone"**: who lands with Yunior alive reads *El Niño*, not *Todos*, and the hint did not say so.

## What Changes

- **On an island that keeps a rope only for a raft that cannot leave, one that can is told to go**, unless somebody there carries a rope or the cloth for one.
- **A run that begins stopped is brought up to itself first**: its map, its day, its miles and its light.
- **The dive's hints say what works for who reads them**: press once, float first, or go down again right over it.
- **A tap with a fish on says to hold and to ease when it runs.**
- **The first swim is spoken of off an island only, and past the shallows too.**
- **The Nudo del pescador counts every raft.** Whoever had crossed enough by sail or Stream wins it when their next run ends.
- **The hint of *Todos* says "ningún chama".**

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-shell`: when the goal row says to mend.
- `endings-progression`: what counts for the Nudo del pescador.

## Impact

- `game/scripts/ui/objective.gd`, `game/scenes/shell/game_shell.gd`, `game/scenes/ui/dive_watch.gd`, `game/scenes/ui/run_hud.gd`, `game/scenes/ui/meter_voices.gd`, `hud_text.tres`, `nudo_pescador.tres`, `ending_todos.tres`.
- The requirements and the words of `mirando-pa-otro-lado`, `aguanta-abajo` and `siempre-a-la-vista`, not archived yet, are put right in place.
- No message between players and no number of the game's difficulty changes.
