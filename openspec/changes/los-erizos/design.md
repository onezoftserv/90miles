# Design: los-erizos

## Context

- Brains are found by behaviour name (`CreatureBrain.for_behavior`: `STATIC_HAZARD` → `scripts/ai/static_hazard.gd`), so a new behaviour is one script and its data.
- `CreatureWorld.strike` is the shark's and the moray's harm: damage and bleeding. `CreatureWorld.carries_negator` reads ITEM_CARRIED → NEGATE (the gull feather); nothing read ITEM_WORN.
- `Inventory` marks worn slots (`InventorySlot.worn`, equipment); slotted gear works only worn.
- The reef generator lays no `REEF_FLAT` terrain; the man o' war and the moray live in `SHALLOWS`.

## Decisions

### D1. One creature is a field
A creature is a cluster of three urchins drawn in one 16×16 cell, touched within 0.55 tile of its centre. Rejected: one creature per urchin (6 to 10 creatures per field would crowd the creature sync for a thing that never moves).

### D2. A prick, then a bristle per player
A player within reach, on foot or wading and alive, is pricked (`strike`: 5 damage and bleeding). The field then bristles `retreat_time_s` (3 s), and every player it has touched or spared in that bristle is left alone until it ends. So standing in it hurts every 3 s, not every frame, and walking through costs one prick. Swimming over it (SWIM, DIVE) never pricks.

### D3. The immunity is the creature's
The urchins carry `ITEM_WORN → NEGATE` for `sandals`. `CreatureWorld.wears_negator` checks worn slots only (item ids or tags), so sandals in the bag do nothing, as gloves and the hat. A spared touch counts in the bristle like a prick, so a shielded player is not re-checked every frame.

### D4. In the shallows, 2 to 3 an island
The bestiary says reef flats; the generator has none, so the rule asks `SHALLOWS` on the reef family, 2 to 3 fields and one more from stage 4. They are visible and named on first sight (their sight line), so the cost is a detour or a pair of sandals, never a surprise.

### D5. Sandals: tire and rope at the bench, the tire from Ramón
`chancletas`: tire + rope, CRAFT_BLADE, 12 s. The tire had no source; Ramón (sandbar, coast cay) sells one, value 2. Rejected: tire in the crossing's flotsam table or a paraje, which would move the crossing's and the islands' seeded rolls that tests pin.

### D6. Art from a hand sheet
Three dark purple urchins with spines (master palette: #222034 body, #3f3f74 and #76428a light, #45283c spines, #847e87 bristled tips), rimmed black by the creature builder. `idle` sways the spines over two frames; `prick` bristles them (the `BRISTLE` state). The bristle plays the shell hit (`hit_shell`).

## Reference games

- **Shattered Pixel Dungeon:** `GrippingTrap.activate` (levels/traps/GrippingTrap.java) hurts and bleeds whoever stands on its cell, fired from `Level.pressCell`. Borrowed: a floor hazard that fires on whoever steps on it, with bleeding. Rejected: hidden traps; the urchins are always visible.
- **Brogue CE:** traps are terrain with `T_IS_DF_TRAP` (Globals.c) shown in the sidebar once seen. Borrowed: a hazard you route around once you know it is there.
- **DCSS:** `bush.yaml` (dat/mons): a stationary "monster" that is really part of the map and can be cut down. Borrowed: the hazard is a creature that never moves and can be broken.
- **DST:** wiki page *Beekeeper Hat*: a worn item that stops a creature's harm. Borrowed: immunity from worn gear, written on the creature's side. No names, numbers, text or art from DST.

## Risks / Trade-offs

- The run bot does not route around urchins, so a reef stay can cost it a prick or two; `test_run_bot` (seed 14) still passes.
- A field that lands on the only wading path to a reef's landing makes the player swim round it; swimming over is always allowed.
