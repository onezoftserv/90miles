# Design: jaba-amarra

## Shape

- `InventorySlot.bundle: Array[InventorySlot]` holds the stacks tied up inside a slot. `Inventory` gains `add_bundle`, `open_bundle`, `bundle_room` (a dry run on a copy, for the refusal), `take_stack`, and counts bundle contents in `weight`, `spoil` (at `bundle_spoil_factor`), `take_capability` and `hand_unit`. `count_id`, `count_tag`, `remove_id`, `take_tag` and `held_food` deliberately do not look inside: that is what sealed means.
- On the wire (`to_net` / `from_net`) a bundle's entry carries a fourth element, the list of the stacks inside in the same `[id, count, uses, (freshness %)]` form. A reader takes at most `BUNDLE_NET_MAX` (8) of them, drops a malformed one, and never reads a bundle inside a bundle.
- `JabaTuning` (`game/resources/jaba_tuning.tres`) holds the ids and numbers; `Jaba` (`game/scripts/crafting/jaba.gd`) is the pure rules (`packable`, `opens`, `open`, `contents_line`).
- `JabaAbierta` (`game/scenes/structures/jaba_abierta.tscn`) is the open bundle: a ground-craft structure like the rack, with a `FoodPoint` (put, then tie), a synced `count`, and desbaratar's take-down point while it is empty. Tying calls `Inventory.add_bundle` and frees the structure on the host.
- Opening is an item use: `ItemUseData.UseAction.OPEN` (appended), which `ItemUser.check` and `ItemUser.use` answer through `Jaba`. The strip's hold, ring and request are the ordinary use path; a bundle nothing can come out of reads "No te cabe na' de lo que hay en la jaba."
- `ItemCardText` adds one row listing the contents.

## Decisions

1. **Contents live in the slot.** A separate container store would need its own replication and its own rules for every thief; a slot that the existing rules cannot see into gets "sealed" for free.
2. **Whole stacks, from the hand.** One press per stack, no panel, no split.
3. **Freshness keeps running (factor 1).** Decided and stated in the proposal; one number changes it.
4. **Opening needs room.** Stacks that fit come out; the rest stays tied, so nothing is ever dropped or lost by opening with a full inventory.
5. **The rope is the price.** The cloth comes back, the rope does not.
6. **Floating is the `kept_overboard` flag.** `lo-que-se-lleva-el-mar` drops only the item in the falling rider's hand and already honours that flag; a bundle adrift would also have needed its contents carried through that change's wire format. Kept in hand is the same promise with no cross-change edit.
7. **A capture opens it.** `take_capability` reaches inside, so a lighter does not survive a capture in a bundle.

## Reference games

`reference/` is not cloned in this checkout; nothing was read from the three roguelikes' sources, and no code, data, name or text of any game is used.

- **Don't Starve Together** (wiki page *Bundling Wrap*, in our own words): a consumable wrap turns up to four stacks into one item that is opened later and gives the wrap's paper back. Borrowed: four stacks in one slot, a consumable cost, getting part of the cost back on opening. Rejected: stopping spoilage inside (ours keeps running: preserving is `salpreso`'s job), a crafting station and a panel to fill it (ours is the ground and the hand), and bundles as gifts with a random opener.
- **Don't Starve Together** (*Drowning*, via `docs/REFERENCE_DST.md` "Falling overboard"): a fall costs carried things. Borrowed as the reason a bundle matters at sea.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: the project's notes record nothing about bundles or sealed containers from these three; nothing is borrowed or rejected here.

## Risks

- A bundle hides what is inside from every rule that reads slots, including ones written later (an inspector's contraband search, a trader's count). Capture is covered; an inspector is not, and a bundle may become the way to carry contraband past a checkpoint. That may be a feature; it needs the owner's call.
- What lies on an open bundle is left behind if the party sails, like fish on a rack.
- `Crafter._finish` restores an inventory from `to_net()` when an output does not fit; freshness inside a bundle then rounds to a whole percent.
