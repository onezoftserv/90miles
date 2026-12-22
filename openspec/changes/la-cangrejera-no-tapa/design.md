# Design: la-cangrejera-no-tapa

## Decisions

**D1. The nest's rank, not the loot's place.** `CreatureBrain.interact_priority` gives every creature 1 because an animal moves, bites and leaves. A mound of sand does none of it. Rejected: keeping two tiles clear round every nest at generation (it would shift every pick-up of every seed).

**D2. Only the nest.** The other creatures with an interaction are animals, or sit on the player (the remora), and keep their rank.

## Reference games

- **Shattered Pixel Dungeon** (`Hero.handle`): a character on the cell wins over the heap, and only a character does. Borrowed: rank is for the living.
- **Brogue CE** (`Items.c`, `pickUpItemAt`): what lies on the player's own cell is theirs by stepping there. Borrowed: standing on it counts most.
- **DCSS** (`items.cc`, `pickup`): the pickup command only ever asks about the player's square. Rejected: our button reaches a tile and a half.
- **Don't Starve Together** (wiki, *Controls*, *Spider Den*): the action button goes to the nearest, and the den is a structure like any other. Borrowed.

## Risks

- A press meant for a rope kicked the nest; now a press meant for the nest may take a rope. That costs a press and gives a rope.
