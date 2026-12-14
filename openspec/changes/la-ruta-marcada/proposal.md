# Proposal: la-ruta-marcada

## Why

Since `los-rumbos` the journey forks at islands 3, 4 and 5, and since `el-faro` the lighthouse's top shows every fork left on the run. But both only speak once, on the notice row: a few seconds after landing the row names the next fork, and the lighthouse's line names the rest. The libreta's route, "the map the game has", still marks each stop with its miles alone. `los-rumbos` (D6) and `el-faro` both left this for later ("the libreta's route marks the forks the lighthouse reveals", TASKS.md). A party deciding where to head at island 4 has to remember what the top of the lighthouse said an island ago.

## What Changes

- **The route marks the forks.** On the libreta page, under a fork stop's "Milla n", the route lists every island the stop offers this run by a short name ("Arrecife", "Faro"), one a line, in the order the stop deals them. The island the party stood on at a stop passed, the island it stands on now and the heading at the next stop are in ink; the rest are faded, as the route draws the way ahead.
- **What this peer knows.** The fork of the next stop is told to everyone on landing, so it is always marked, and so is every fork passed. A stop further on is marked once the top of a lookout (the lighthouse) has shown it to this peer's player while they stood on its island; the libreta keeps that for the rest of the run. Nothing is sent: each peer's libreta knows what its own player saw.
- **Short names.** A chain may carry a short name in each language (`ChainData.short_name_es`, `short_name_en`) for the route's narrow column: Arrecife, Manglar, Faro, Piedra, Tormenta, Banco. A chain without one shows its name.
- A stop that is not a fork (the sandbar, the coast cay, the final bar, every stop of a journey that is a line) shows its miles alone, as now.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-shell`: ADDED "The route's forks" (what the libreta's route marks at a fork, what this peer knows of the forks ahead and how long it keeps it).

## Impact

- `game/scenes/shell/libreta_page.gd`: the fork rows (labels under a fork stop), `fork_marks()`, the path and the heading read from the island keeper by name while the page follows the run; `show_state` takes them for tests.
- `game/scripts/run/libreta.gd`: `seen_to` (the farthest stop a lookout showed this peer) and `see_ahead(index)`.
- `game/scripts/run/libreta_keeper.gd`: follows the island's lookouts and keeps what their top showed this peer's player.
- `game/scripts/data/chain_data.gd`: `short_name_es`, `short_name_en`, `short_name(locale)`; the six fork chains' `.tres` carry them.
- Tests: `test_la_ruta_marcada.gd` (the page's marks, the widths in both languages), `test_la_ruta_marcada_solo.gd` (one player through the shell climbs the lighthouse and reads the forks), `test_la_ruta_marcada_net.gd` (a host's climb marks a client's libreta, not one whose player is away).
- No new autoload, no new RPC, no change to the simulation.
