# Design: el-cinto

## Context

- `Inventory.slots` was sized once from `CraftingTuning.slot_count` (12). Everything that walks it reads `slots.size()`; `ToolVerbs.held_slot`, `request_hold` and the strip's selection are bounds-checked.
- `InventoryStrip.refresh` already rebuilds its views when `slots.size()` differs, and clamps the selection.
- `Inventory.in_effect(i)`: a slotted item counts only worn (equipment). The belt's modifier is `INVENTORY_SLOTS`, ADD, 2, ALWAYS.

## Decisions

### D1. The inventory sizes itself on every change
`_refit` is the first listener of the inventory's own `changed`: it computes `capacity()` and, if it differs, grows or shrinks the slots and emits `changed` once more (guarded). So any path that changes what is worn, on the host or from a replicated state, sizes the slots before the strip, the meters or the net sync read them. Rejected: resizing only in `wear`, which misses a worn belt that leaves the bag by a give, a drop or a capture.

### D2. Shrinking keeps what it can
The slots that go are emptied into the first empty slots that stay, worn flags and all; only what finds no room overflows (the player lays it at their feet on the host, as a remainder). Taking the belt off is refused before that can happen (`_fits_without`: the stacks past the smaller count against the empty slots before it).

### D3. Capped and once per id
At most four extra slots whatever the data says (`MAX_EXTRA_SLOTS`), and an item id counts once, as every other modifier (two pliers build no faster). The client reads up to the base plus the cap from a message and then refits from the worn flags it was sent, so a long or forged message cannot grow it.

### D4. Kit wearables start worn
`Oficio._hand_kit` puts on each wearable of the kit whose place is free. Only the Ex-militar's belt is such an item today; a background's kit is what that person wears, as his description says (tres años de servicio).

### D5. The refusal names the pockets
"Lo que llevas en el cinto no cabe en otro lao." (Cuban speech) through the strip's NOTHING_TO_DO line, so a refused Quitarse is never the generic "Ahora no se puede."

## Reference games

- **Shattered Pixel Dungeon:** `VelvetPouch` and the other bags (items/bags/Bag.java) add carrying room that holds only while the bag is owned; losing the bag drops what does not fit. Borrowed: room that belongs to an item, and its contents spilling when it goes. Rejected: a separate sub-inventory; here the pockets are plain slots on the strip.
- **DCSS:** `ENDOFPACK` (52 letters) is a fixed pack; items never add room. Rejected for the belt (the item's whole point), kept as the idea of a hard cap (D3).
- **Brogue CE:** a fixed 26-slot pack (`MAX_PACK_ITEMS`, Rogue.h). Same lesson: a cap that no data can lift.
- **DST:** wiki pages *Backpack* and *Piggyback*: worn on the body, they add inventory slots, and taking one off with things inside drops it with them. Borrowed: worn gear adds slots. Rejected: the pockets' contents going with the item; ours stay with the player or refuse. No names, numbers, text or art from DST.

## Risks / Trade-offs

- Code that cached `slots.size()` across a change would read the old count; nothing in the game does (checked: every reader asks per call).
- Slots 13 and 14 have no number key; the next and previous keys and the mouse reach them.
