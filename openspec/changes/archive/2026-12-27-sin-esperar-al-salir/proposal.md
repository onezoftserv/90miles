## Why

Leaving the lobby of a co-op run kept for later could stand still for seconds. A run that ended waited for the islands it had asked to have made ahead (`en-un-dos-por-tres`), which are low-priority tasks. Godot gives those three threads in ten, one on a computer of four, so the wait was also for the kept run's own island, queued before them. The same wait met whoever left a run right after a landing; `en-un-dos-por-tres` had written that down as left over.

Measured on a Windows laptop, headless, leaving that lobby at once:

| Worker threads | Before | Now |
|---|---|---|
| 4 (one slot for islands) | 1753 ms | 18 ms |
| all 20 | 644 ms | 21 ms |

A slower computer takes longer to make an island, so it waited longer. It is also the likely reason `test_a_co_op_run_kept_for_later_waits_in_its_lobby` failed now and then.

## What Changes

- **A run that ends in the game waits for no island.** What is under way goes on being made and is kept, so going on with the same run at once finds it made or under way.
- **Closing the game** stops whatever is under way, as before.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-shell`: "Nothing else waits for a kept run's island" now covers the next island of the run that is left.

## Impact

- `scripts/levels/island_travel.gd`, `scenes/shell/game_shell.gd`. No data, no message to other players.
- Tests: `tests/unit/test_en_un_dos_por_tres.gd`.
