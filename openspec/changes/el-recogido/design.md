# Design: el-recogido

## References

- **Don't Starve Together** (mirror `components/inventory.lua` `GiveItem` with its `src_pos`, and `widgets/inventorybar.lua` flying the icon from the world spot to the slot): a picked item's icon flies from where it lay. Borrowed: the icon's flight. Rejected: flying into the HUD slot (our bag strip is per peer; the hands read on every peer).
- **Shattered Pixel Dungeon** `sprites/ItemSprite.java` and `actors/hero/Hero.java` `actPickUp` (the item sprite flies to the hero, `GameScene.pickUp`): borrowed the shrink into the hero.
- **Brogue CE** and **DCSS**: a message line only ("you now have..."); our libreta and prompts already carry text, so no message.

## Decisions

- An authority RPC with the item id, the spot and the taker's peer, checked on the client (finite spot, a known peer); the icon is the item's own sprite.
