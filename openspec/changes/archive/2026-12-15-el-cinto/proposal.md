# Proposal: el-cinto

## Why

The military belt says "Dos huecos más pa' cargar" and carries an INVENTORY_SLOTS +2 modifier, but the strip always had twelve slots and nothing in a run gave the belt (`test_item_sources.gd` WAITS_ON: "the inventory-slots reader and the Ex-militar's starting kit"). `equipment` left it out because it needs a strip that changes size.

## What Changes

- **Worn gear adds slots.** `Inventory.capacity()` is the base twelve plus every INVENTORY_SLOTS ADD modifier of an item in effect (one per item id, at most four more). The slots grow and shrink to it whenever the inventory changes, before any listener sees the change.
- **The belt comes off only when it can.** Taking it off is refused while its two pockets hold stacks that fit nowhere else in the bag: "Lo que llevas en el cinto no cabe en otro lao." Otherwise the pockets' stacks move into empty slots. A worn belt that leaves the bag another way (given, lost) moves what it can and lays the rest at the player's feet (the remainder-drop path).
- **Clients follow.** A replicated inventory takes the host's slot count (up to the cap), so the strip, which already rebuilds when the count changes, shows 14 on every peer.
- **The Ex-militar starts with it on.** His kit is the machete and the belt, and a wearable in a kit starts worn.

## Capabilities

### Modified Capabilities
- `crafting-inventory`: ADDED "Gear that adds slots".

## Impact

- Code: `Inventory.capacity`, `_refit`, `pockets_full`, `from_net` slot count, the take-off check in `wear`; `ItemUser.check` (full pockets: nothing to do); `InventoryStrip.refusal_line` (`pockets_full`); `Oficio._hand_kit` (kit wearables start worn).
- Data: `backgrounds/ex_militar.tres` (the belt); `hud_text.tres` (`pockets_full`).
- Tests: `test_el_cinto.gd`, `test_el_cinto_solo.gd` (1 player, offline, through the shell); re-pinned kits in `test_oficio_cierto.gd`, `test_oficio_cierto_solo.gd`; `test_item_sources.gd`.

## Out of scope

- Number keys for slots 13 and 14 (the strip's next and previous keys and the pointer reach them).
