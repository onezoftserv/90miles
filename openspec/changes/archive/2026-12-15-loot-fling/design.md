# Design: loot-fling

## References

- **Don't Starve Together** (wiki "Loot"; mirror `components/lootdropper.lua` `SpawnLootPrefab` and `FlingItem`): each drop gets a random angle and a small speed out of the body, and lands round it. Borrowed: pieces thrown round the body, drawn in flight. Rejected: physics and random speeds (the host decides the spot and peers only draw it).
- **Shattered Pixel Dungeon** `items/Heap.java` and `sprites/ItemSprite.java` `drop()`: a dropped item hops up and falls in a short arc. Borrowed: the hop.
- **Brogue CE** `Items.c` `getQualifyingLocNear`: drops go to the nearest free cell. Rejected: our pick-ups share tiles, so a short spiral is enough.
- **DCSS** `items.cc` `move_item_to_grid`: items stack on a square. Rejected: a stack hides how much fell.

## Decisions

- The spot is decided once by the host and sent as the spawn position, so every peer agrees where the loot lies; the flight is drawn from `from` by each peer on its own.
- The golden angle spreads any number of pieces without overlap; the name-based turn keeps two kills from dropping alike.
