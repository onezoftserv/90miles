## Why

An evening of six runs in a row by the same three friends (2026-12-22, real games over the network) says the same jokes again two runs later. The run seed picks them, and the seed knows nothing of what anybody has read: with six lines for drowning and two friends drowned a run, the third run is likely to repeat the first. Alone this was mended by `la-misma-piedra`; with friends it was left as it was, because everybody has to read the same line.

The same evening showed two sentences that speak to the wrong person. A friend's row on my screen said "Pa' que no te pase otra vez", about something that had never happened to me. And a player who drowned on the last crossing, while the others landed, was told "Primera llegada de Pescador".

## What Changes

- The host tells its run which of the summary's jokes its player has read. Every screen passes those over and says the same others, so friends who play an evening together hear each joke once while there are others left. A lone player's jokes are chosen by the same rule.
- Everything a summary says is remembered by whoever read it: the friends' jokes too, not only the reader's own.
- 16 more jokes where they repeat most: four for thirst, four for drowning, two for hunger, four for the raft and two for whoever swims in after losing it.
- The tip on a friend's row opens with "Pa' que no te pase a ti: " and is one the reader has not read.
- The prize for a first landing with an oficio says so to whoever died before the others landed ("Primer viaje de Pescador que llega.", the words of `cada-oficio-cumple`). It counts for them as before.

## Impact

- Specs: `endings-progression` "One-liner picked by the run seed", "Survivor one-liners", "What to do next time", "What the next run sets out with".
- Code: `run_summary.gd` (`joke`, `jokes_in`, `speak_anew`), `death_lines.gd`, `coop_session.gd` (one more key of the world state, at most as long as the profile's list), `game_shell.gd`, `libreta_keeper.gd`, `recuerdos_keeper.gd`, `run_prize.gd`, `perfil.gd` (room for more lines among the ones read), `summary_row.gd`, `summary_screen.gd`; the two dialogue files.
- One more list of short ids goes with the state a player gets on joining. Nothing in the simulation reads it. Exactly 1 player offline sends nothing.
