## Why

The coast guard is the voice of every run: its boat comes on every island, several times, and the cutter closes the first act and waits at the last crossing. It says the same few sentences each time. Smoke has one line, a swimmer one, giving up one, a soldier who sees you one, leaving one. On the tenth run the player has read "Sector sin novedad" more often than anything else in the game. It is also the voice the game laughs at, and an office that takes itself this seriously has far more to say.

## What Changes

- The patrol boat has three to six ways to call each thing it answers (someone in sight, a swimmer, a launch, smoke, noise, a flare, a search of the shore), to give up and to say that the watch has grown. Its soldiers have five or six to land, to shout at a player and to leave.
- The jet ski, whose two men talk like anybody on the street, has six and five. The six o'clock launch has five reports to its base.
- The cutter has nine hails for its sweep, and the American one eight; both have three ways to close in, to take you aboard and to end a pass, the last in the riders' own words.
- The plain line of before is still the first one a player reads. After it comes one they have not read, in this run or an earlier one, and then the one read longest ago.
- A boat that goes on its way with a teammate it has just caught no longer calls that the sector is clear or that nobody was found: it has four lines of its own for that, and the jet ski three.
- 96 lines in Spanish and English, formal over the loudhailer, because that is the joke.
- The line for the second level of the watch loses three words: it took four rows in a window that holds three.

## Capabilities

### New Capabilities

### Modified Capabilities
- `guardacostas-stealth`: "The loudhailer in other words" added; "Telling the player the watch has tightened" modified.
- `crossing`: "The cutter in other words" added.

## Impact

`patrol_boat.tres`, `jet_ski.tres`, `lancha_de_las_seis.tres`, `cutter_tuning.tres`, `cutter_us_tuning.tres`; `patrol_data.gd`, `cutter_tuning.gd`, `crossing_cutter.gd`, `patrol_look.gd`, `squad_look.gd`, `coop_session.gd` (which way to show), `recuerdos_keeper.gd` (the memory) and the content check. `patrol_route.gd` tells what the last call is about when somebody is aboard, in the cause every peer already gets. Words only: what the coast guard sees, does and takes does not change, and nothing more is sent.
