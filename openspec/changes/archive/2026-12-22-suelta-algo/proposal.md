## Why

Over a thing that does not fit, the game says "No te cabe: suelta algo", and no key did it. A lone player with a full bag could only eat, burn or build their way out of it; in a group they could hand things to someone else, one at a time.

## What Changes

- Holding the give button with no teammate in reach sets the whole selected stack down. Beside a teammate it gives, as before.
- The item line and the full bag's row name the key; the controls card and the keys window show it in solo runs too.

## Impact

- Specs: `crafting-inventory`, `inventory-hud`, `ui-shell`.
- Code: new `set_down.gd`, `inventory_strip.gd`, `coop_session.gd`, `world_item.gd`, `inventory.gd`, `bag_room.gd`. No weight, slot or item number changes.
