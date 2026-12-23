## Reference games

- **Shattered Pixel Dungeon** (`scenes/GameScene.java`, `create`): every level adds its layers in one fixed order, the ground, the heaps, the mobs, and only then the raised walls. Borrowed: the order is the same on every level, never the order in which things happened to be made.
- **Brogue CE** (`IO.c`, `getCellAppearance`): a creature wins its cell over whatever stands there. Borrowed for a tie.
- **DCSS** (`tilepick.cc`): a monster's tile is laid over its feature's. Borrowed the same way.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`): sorts by where a thing's foot is, as this game does. A tie there is as free as it was here.

## Decisions

1. **At the source, not in the see-through rule.** A picture could open round somebody on its own row (boats do, `en-la-misma-fila`), but on the first island that person is drawn over it, and would stand before a hole. With one order everywhere there is no hole to cut.
2. **Not by moving anybody.** A fraction of a pixel on each person would settle the tie and change every distance the host measures.
3. **What lies on the ground follows the same order**, as on the first island: a find on a place's own row is drawn over it.

## Solo

The test is one offline player on the rocky key, with El Loco at his cave.
