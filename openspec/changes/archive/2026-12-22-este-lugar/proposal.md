## Why

Twenty-four landmarks (the broken freighter, the half-built hotel, the quarry, the blue hole, the lighthouse's tower) have a few written lines in both languages, and the game shows them nowhere. A player walks past the most particular thing on an island and it is only a drawing.

## What Changes

- The first time ever that a player comes near a standing place, the libreta's card shows its name over its words.
- It is kept in the profile, as the creature album is, so each place is told once and not every run.
- The words of five places are cut to fit the card whole.

## Impact

- Specs: `island-generation`.
- Code: `lugares_keeper.gd` (new), `libreta_keeper.gd`, `perfil.gd`, `perfil_merge.gd`, `poi_data.gd`, five `resources/pois/*.tres` (text only). Nothing in the simulation changes.
