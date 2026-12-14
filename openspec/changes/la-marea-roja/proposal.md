# Proposal: la-marea-roja

## Why

`docs/BESTIARY.md` lists the red tide among the weather events ("Reef, 1 in 5 runs: fish and oysters are 60% poison; the water smells. Eat coconuts, crabs, eggs; wait"). None of the weather events is built, and the reefs' seafood is always safe once cooked. A run whose reefs turn the sea's food against the party asks it to eat from the land instead, which is the bestiary's own answer.

## What changes

- `MareaRoja` (`scripts/world/marea_roja.gd`, numbers in `resources/marea_roja.tres`): on `chance` 0.2 of runs, rolled from the run seed alone (never seed 0, an island as drawn), every island of the REEF family carries the red tide for its stay. As such an island lays its pick-ups the host sets the run flag `marea_roja`; any other island clears it. Run flags already reach every client.
- Seafood reads the flag through its data: oysters, raw fish, cooked fish, lobster and conch get a poison effect (20 health over 30 s, chance 0.6) gated on `FLAG_SET marea_roja`. Crabs, eggs, coconuts and fruit stay safe.
- `MareaWatch` on the HUD: the local player says once "Esto huele a pescao muerto... marea roja. Hoy ni pescao ni ostiones." when the flag turns on (a bubble, or the notice row when they cannot speak).

## Capabilities

### Modified
- `weather-daynight`: "The red tide".

## Impact

New `scripts/world/marea_roja.gd`, `resources/marea_roja.tres`, `scenes/ui/marea_watch.gd`; one call in `SandbarIsland.place_pickups`; the HUD binds the watch; five item files; one HUD line. No new sync: the flag rides the run flags.
