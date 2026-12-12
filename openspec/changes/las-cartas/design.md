# Design: las-cartas

## Decisions

1. **Capabilities, not ids.** `Inventory.capability_slot` already answers "carries something that can". The drift asks it once per capability in `navigator_capabilities`, and the route uses the condition kind made for it (`HAS_CAPABILITY`). Item ids stay where an item itself is meant: what the island lays (`island_finds`) and the tide's loot.
2. **Both capabilities, each from any item.** One item with both counts as well as two items. Today that changes nothing, because only the compass steers and only the charts read the stream.
3. **The secret pieces stay out by data.** The broken compass (POINT_TO_SECRET) and the map without north (no capability) carry neither STEER nor NAVIGATE_STREAM, so the rule "they never count" holds without naming them. A test keeps it so.
4. **REVEAL_LAYOUT waits.** The charts' third capability means "island layouts for the chain" (`docs/ITEMS.md`). The game has no view of an island's places to reveal them on (the Experiencia "map knowledge" is unbuilt too). Both belong to the change that builds that view.
5. **A refused stream names the tool.** rutas-claras (#205) words a refused start from the first condition that fails, and it had no line for HAS_CAPABILITY. The stream's capability conditions would have read "Ahora no se puede." where its item ids read "Te falta: brújula." `RouteRefusal.TOOL` names the tool by what it does, with the same tool phrases the item card and the inventory strip use: "Te falta con qué llevar el timón."

## Reference games

Ideas only; no code, data or text from any game.

- **DCSS** (`artefact-prop-type.h`, artefact properties such as `ARTP_SEE_INVISIBLE`; `item-prop.cc`): what an item lets you do is a property you look up on the item, so new items gain an ability by data. Borrowed: rules ask "does anything carried do X", never "is it item Y".
- **Shattered Pixel Dungeon** (`items/Item.java`, `Item.isSimilar`; `Belongings.getItem(Class)`): checks look an item up by class, which ties a rule to one item. Rejected: an id or class lookup for a capability several items could share.
- **Brogue CE** (`Items.c`, `itemMagicPolarity` and the item tables' flags): behaviour comes from item kinds and flags. Borrowed as above: flags over names.
- **Don't Starve Together** (wiki page "Compass"): the compass is equipped in the hand and shows north on the HUD. Rejected: an equip slot and a north needle. Our compass works carried, as every non-wearable tool does (`equipment`).
