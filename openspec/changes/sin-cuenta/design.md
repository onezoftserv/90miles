# Design: sin-cuenta

## Decision

The check sits in `Inventory.spend_use`, not in `Crafter`: every caller that spends a capability's use (crafting, refining, tool verbs) then gets the same rule, and a counterless item can be named by any of them.

Decided (TASKS.md's "related" note): `capability_slot` keeps taking the first slot with the capability, so with flint ahead of a lighter in the strip the fire takes the flint's 10 s and spends no lighter use. The strip's order is the player's choice of tool; no change.

## Reference games

- Shattered Pixel Dungeon: weapons and armour carry no charges at all (`Item.isUpgradable`, `Weapon`), only wands and artifacts count charges (`Wand.curCharges`). Borrowed: a tool either counts uses or does not; nothing counts on an item that has no counter.
- Brogue CE: `item->charges` is read only for item kinds that have charges (staffs, wands, charms; `rechargeItemsIncrementally`). Same idea.
- DCSS: wands count charges (`item_def::charges`), other tools do not. Same idea.
- Don't Starve Together (wiki page "Durability"): items with no durability bar never show one. Nothing else taken.
