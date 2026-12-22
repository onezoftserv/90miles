> v2. Seventh of the daily's ten changes (`docs/v2/README.md` has the order). Needs `que-viaje-es` and `la-serie`. It mends one thing players see today (a kept trip forgets how far it had sailed); the rest is the ground for the daily's results. Written on 2026-12-22 against main `5f42786b`; check the file names again before starting.

## Why

"Yo llegué a la milla 52." "Y yo, pero me sobró un día." To settle that, the game has to know **when** each mile was reached, and today it does not: the furthest mile is worked out once, at the end, and nobody looks at the clock. In a group it is worse: each player's own game works out its own, and they can differ.

It also forgets. Drown at mile 27, going on with a trip that was put down once: the summary says mile 20, because the miles sailed live in a variable that goes with the program.

## What Changes

- **The furthest mile has an hour.** Every time the trip gets further, the mile and the world's clock are written down together, at sea too.
- **It is kept with the trip that is put down.** The summary of any run says the furthest mile it ever got to.
- **A trip has a count:** one whole number that orders trips as a line does, and twelve small ones that say how it was. First, how far. Among those who landed, how many people came ashore. Among equals, who got there earlier by the world's clock, where a pause costs nothing and a sleep does.
- **In a group the host counts, once, for everybody.** Whoever started is on the list; the size is the most who were aboard at once.
- **Nobody sees the number.** People see «Milla 52, día 4», «Llegó, día 6, con 2 más», «Se quedó en el cayo, milla 52».
- **Solo:** the lone player is the host. Offline.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: ADDED "The furthest mile has an hour", "The count of a trip", "How a trip is said in a row".
- `coop-networking`: ADDED "The host counts the trip".
- `core-services`: ADDED "A kept run remembers how far it got".

## Impact

- New: `game/scripts/run/run_score.gd`, `game/scripts/run/run_mark.gd`.
- Changed: `scenes/shell/game_shell.gd` (`_furthest_mile` and `sea_mile` move to `RunMark`; the count at the end), `scenes/net/coop_session.gd` (`receive_score`, `mile` in the world's state), `scripts/levels/island_travel.gd`, `scripts/run/run_save.gd` and `run_save_keeper.gd` (four fields in `about`), `scripts/run/run_snapshot.gd` (for `RunMark`, an empty row in `KEPT`, since its four numbers go in `about`, and its variables in `LEFT`), `tools/text/en_menus.json`, `locale/en.po`.
- About 680 lines: 250 of code, 320 of tests, 110 of documents. A normal run changes only in the mile it says after going on.
