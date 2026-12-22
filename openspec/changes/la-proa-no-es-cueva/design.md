# Design: la-proa-no-es-cueva

## Decisions

**D1. The chain says it, not the ground.** `TideKeeper.furnish` already gets the island's chain. A chain with a ship (`ChainData.hull`) has no cave, so the keeper asks for no chamber. Rejected: telling the camp from a cave by its ground (bulkheads near the shade), which a later ship's plan could break without anybody noticing; and moving the camp's shade off rock, which would change its sun, its look and every generated island's text.

**D2. No chamber elsewhere instead.** The crevice could have gone to the hold or the shore. The ship is already the richest place of the far islands and asks for minutes the norte counts; a third thing to search beside her adds nothing.

**D3. The test keeps the reason.** It holds the three seeds where the pit was worst, asserts that the camp still reads as a cave to `TideBand` (or the test would prove nothing), and walks the dry way from the catwalk to the raft with the high tide in.

## Reference games

- **Brogue CE** (`Architect.c`, `designLakes`, `lakeDisruptsPassability`): a lake is laid only where it cuts no way through the level. Borrowed as the rule the test checks: the sea never closes the ship.
- **Shattered Pixel Dungeon** (`levels/rooms/Room.java`, `canPlaceWater`): each room says whether water may be painted in it. Borrowed: the place answers, not the painter; ours answers for the whole ship.
- **DCSS** (`dungeon.cc`, `_mask_vault` with `MMT_NO_POOL`): a hand-made place is masked from the pools the level grows. The same idea.
- **Don't Starve Together** (wiki, *Oasis*, *Pond*): its water never moves onto a base's ground; nothing close to a tide that floods a room. Nothing borrowed.

## Risks

- A later island whose ship lies by a real cave would lose the cave's chamber. None does; it would want a per-place answer then.
