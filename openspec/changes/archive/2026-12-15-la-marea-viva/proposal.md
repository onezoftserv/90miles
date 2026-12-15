# Proposal: la-marea-viva

## Why

`docs/BESTIARY.md` lists the king tide among the weather events ("Sandbar, full moon: the whole cay floods for a half day; stashes wash away. Hang everything in the palms; climb"). The sandbar's tide (`mareas`) only covers and uncovers a one-tile band, so nothing on the island ever threatens what the party leaves on the sand. A king tide makes where you put things matter on the first island, and it is the one weather event that is all about the sandbar.

## What changes

- `MareaViva` (`scripts/world/marea_viva.gd`, numbers in `resources/marea_viva.tres`): on `chance` 0.25 of runs, rolled from the run seed alone (never seed 0, an island as drawn), the islands of `layout_ids` (the sandbar) are under a full moon for the stay. As such an island lays its pick-ups the host sets the run flag `marea_viva`; any other island clears it.
- The island's `TideKeeper` reads the flag and the clock: each day from `from_s` 270 to `until_s` 630 seconds after dawn (half of the 720 s day: the midday high water and the low that never comes) every sand, dune or scrub cell farther than `keep_tiles` 1 from a palm, the hut, the bench, the raft's site, the chest, a drinking spot or a tide pool reads as shallows on every peer, and the band stays covered. When it goes out the ground is as built again.
- Host: as it comes in, the pick-ups lying on flooded cells wash away, and a pit (`Hueco`) on one loses its stash (`Hueco.wash_away`).
- `MareaWatch`: the local player says once, 45 s before each king tide, "Luna llena y el agua subiendo... ¡marea viva! Lo que esté en la arena se lo lleva: to' pa' las matas."

## Capabilities

### Modified
- `weather-daynight`: "The king tide".

## Impact

New `scripts/world/marea_viva.gd`, `resources/marea_viva.tres`; `TideKeeper` paints the flood and washes the ground; `Hueco.wash_away`; one call in `SandbarIsland.place_pickups`; `MareaWatch` gains the warning; one HUD line. No new sync: the flag rides the run flags, the clock is shared, the pick-ups' removal and the pit's state already replicate.
