# Design: la-orilla-del-mapa

## References
- **Brogue CE** (`Movement.c` `playerMoves`, `Rogue.h` `coordinatesAreInMap`), **Shattered Pixel Dungeon** (`Level.insideMap`) and **DCSS** (`coord.h` `in_bounds`): no step may leave the map, and the outermost cells are always solid. Borrowed: the hard stop. Rejected: the visible wall around it, since our edge is open sea and the picture ends there too.
- **Don't Starve Together**: its wiki was searched for what a boat meets at the end of the ocean and gave no clear answer, so nothing is taken from it.

## Decisions
1. **The body asks, not the ground.** The room is set with the camera's limits, in one call, so the two cannot differ again.
2. **Half a tile in.** Every cell's middle can still be reached, so nothing lying on an outer cell is lost, and the swimmer's head stays in the picture.
3. **A stop, not a death or a push back.** Swimming out already costs energy and draws the guard; the bug was not being able to see oneself.
4. **Not for a captive.** The boat that hauls them drives off the map on purpose.
