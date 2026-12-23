## Why

A third reading of what the game says against what it does (the pull requests merged since the second, and the whole player's guide again) found nine statements that were not so. Six are words and are put right in `palabra-de-balsero`. In three the words are what a player would expect, and it is the game that says them to the wrong person, or too long, or when they cannot be true:

- **A shark at the boards.** "¡Aleta por la izquierda! ¡Ve pa'llá y mantén pa' espantarla!" is read by everybody. On a board there is nowhere to go: a step further is the water. With friends each on their own board, left and right are those of the one board that the fin circles, so the others were sent to a side with nothing on it. And with three or four boards, a fin on the inner side of the board at either end was out of its own rider's reach: they were told to shoo what they could not.
- **"Dicen que hay otra manera de salir."** The libreta asks the party to look for another way off with their own car afloat beside them, which it never names.
- **"El carro ese lo hundimos, como manda el reglamento."** The guard says so of a car that the party saw go down by itself in a squall, two islands before. The game had a flag for a car at the bottom, and only the guard ever set it; so the car could be offered again, too.

A fourth turned up while testing the join with other work, and it is the sea that broke its own rule:

- **One rock too many.** Two dangers of a crossing never come closer than three seconds. With a squall under way when the party launched, and due behind the reef line, the hazard that comes before every squall fell on top of the reef: up to two seconds before its rocks.

## What Changes

- **Each board has its own fin.** Whoever rides the board it circles reads its side and to stay on the board and hold, and can do it from where they stand, at either end of the row too. Everybody else reads, once, that it is at another board and out of their reach.
- **The shark bites the board it circled.** It took the next board at the strike, so a rock in between sent it to somebody who had read that it was not theirs.
- **The libreta writes the car that brought the party**: it floats by the shore and goes on with a fuel drum. What was given here is not "another way" to look for.
- **What the sea sinks, nobody else sank.** A car that breaks at sea, or gives out at the last shore, is on the bottom for the rest of the run: no island offers it again, the guard does not claim it, and *Devuelto* leaves it there, also in a run closed and gone on with. One that a cutter rammed stays the guard's to tell.
- **A squall behind the reef line adds nothing.** The reef's rocks are the hazard before it. Every other crossing rolls as it did.
- With exactly 1 player, offline: the board's words and its hold, the libreta's line and the car are the same.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crossing`: whose the fin is on boards, what each rider reads of it, and who can shoo it; the squall behind the reef line.
- `libreta`: the car that brought the party.
- `escape-routes`: a car that the sea took.

## Impact

- Code: `crossing.gd`, `crossing_plan.gd`, `crossing_calls.gd`, `crossing_hud.gd`, `crossing_text.gd`, `island_routes.gd`, `way_out.gd`, `route_data.gd`, `island_travel.gd`, `creature_threats.gd`, `scripted_threats.gd`, `run_save_keeper.gd`.
- Data: six lines in `crossing_text.tres`, four lines and a flag's name in `almendron.tres`, one condition in `beat_la_captura.tres`, one flag in `run_save_tuning.tres`.
- No message between players is new and none changes its shape. No number of difficulty changes: on two boards side by side a friend could reach the fin between them, and now its own rider does it alone, from anywhere on the board.
- Archive after `lo-que-dice-la-mar`, `otra-planilla` and `la-ultima-parada`, whose requirements it adds to. (The ways off that Tomás or the lighthouse name, found in the same reading, are written since `se-queda-escrito`.)
