## Reference games

- **Shattered Pixel Dungeon** (`Level.java`, the locked boss floors), **Brogue CE** (`Movement.c`, `useStairs`, the deepest level) and **DCSS** (`stairs.cc`, the runes that open Zot): the way into the last stretch is the same for everybody, whatever helped on the way there. Borrowed: the car helps up to the door.
- **Don't Starve Together** (the wiki's "Boat"; `docs/REFERENCE_DST.md`): a boat that ends is seen and heard to end. Borrowed: say it.

## Decisions

1. **The flag that exists** (`offered_on_last_island`, made for the swim). `IslandRoutes.grant` already refuses by it, so no code changes for the rule.
2. **Told on the notice row three seconds after landing**, where the fork ahead is told on every other island; the last one has no fork, so the row is free then. The words are the route's data, for any later carrier that beaches.
3. **Only for a car that came whole.** One that sank was seen to sink.

## Difficulty

It closes a short cut that few runs could take: the car has to be found and finished on an island before, and to arrive whole. The last island keeps all of its own routes.

## Solo

The same with 1 player offline; tested through the game's own shell.
