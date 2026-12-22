## Context

`CreatureWorld.players()` on an island left out only `left_island`, which a rider at sea does not have until the landing. `_on_crossing_ended` covered the screen without looking at the flow.

## Decisions

- **D1. Riders leave `players()` on an island.** `HiddenAmbush._hold` then lets go by its existing check, for the crocodile and the boa alike, and so do the other brains that read `players()` or `prey()`. A crossing's `CreatureWorld` has its own branch and still finds its riders. Rejected: refusing the launch of a gripped player, which changes the routes' rules.
- **D2. The fade asks for `Flow.RUN`.** Rejected: freeing the crossings in `_check_run_over`, which changes what runs behind the summary.
- **D3. The patrol boat is not changed.** A chase already under way keeps its own reference (`PatrolRoute._tick_chase`) and does not read `players()`. Left open in `tasks/el-cocodrilo-se-queda.md`.

## References

- None: this only restores rules already decided (creatures-ai "Grab and rescue", ui-shell "Fade at the run's end"), so no reference game was studied.
