## Why

The game is called 90 Millas, and a player who dies 20 miles from Florida reads "Islas: 6", with no "of what". A run that went further than every run before it gets the same card as the worst one. In 40 bot runs played in a row on four profiles, no record was told. "So close" and "further than ever" are the strongest reasons to press "Otra vez", and the game knows both and says neither.

## What Changes

- The run summary opens with the run's mile out of 90, in words and on a strip drawn to scale: a little raft sails from Cuba to the mile the run got to, and a flag stands at the best run before it. A run that beats it takes the flag along.
- The words weigh the run against that best one: further than ever, how many miles short of it, or how near land it ended.
- The profile keeps the furthest mile, miles sailed on an unfinished crossing included. The Recuerdos page shows it in place of the furthest island.
- `tests/manual/career.tscn`: plays a player's runs in a row on one profile and prints, or photographs, what the game says between them.

## Impact

- Specs: `endings-progression`.
- Code: `journey_strip.gd` (new), `summary_screen.gd`, `game_shell.gd`, `run_summary.gd`, `libreta_keeper.gd`, `perfil.gd`, `perfil_merge.gd`, `recuerdos_screen.gd`, `island_travel.gd`, `crossing.gd`. No difficulty number changes.
