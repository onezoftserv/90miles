## Why

`docs/LORE.md`'s table row 3 (the Special Period) still lists `azucar` and the `milordo` recipe as not built, and TASKS §11 keeps them open as the last lore items besides *Pasajeros de pluma*. `docs/ITEMS.md` gives both their numbers (the milordo: +20 thirst, +3 Ánimo once a day, 1 sugar + 1 rain cup, 5 s, no station; the sugar: 1 to 2 in the freighter's galley, stacks to 5), the diary already has the milordo page, and the freighter wreck's follow-ups name "the galley's sugar". None of it exists.

## What Changes

- **Azúcar** (`azucar`): a material, a paper cartucho of brown sugar from the freighter's galley, stacks to 5, never spawned by tag. Its one use, ***Batir*** (Stir, a new `UseAction.MIX`), needs a rain cup in the bag: 5 s, it takes the cup and the sugar and gives a milordo, anywhere, with no bench, as the beach mushroom makes the sleepy bait.
- **Milordo** (`milordo`): a drink, +20 thirst and +3 Ánimo, the Ánimo once a day per player (`ONCE_PER_DAY`, as the grapefruit steak). No water tag, no hunger, no energy, and it never stands a downed teammate up. A seawater cup cannot make it.
- **The galley** of the freighter's hull (`casco_carguero`) lays 1 to 2 sugars beside the pot and the cans.
- Two own-work 16×16 icons. Item icons go from 136 to 138.
- Solo: one offline player picks up the sugar and stirs and drinks a milordo alone; nothing needs a teammate.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `content-data`: ADDED "Sugar and the milordo".
- `crafting-inventory`: ADDED "Stirring an item into another".

## Impact

- **Data:** `items/azucar.tres`, `items/milordo.tres`; one loot row in `pois/casco_carguero.tres`; the *Batir*/*Stir* verb in `hud_text.tres`.
- **Code:** `ItemUseData.UseAction.MIX`, appended (no stored value moves). It runs through the effects like any use.
- **Art:** `tools/art/fixes/items/azucar.png` and `milordo.png` built into `game/assets/art/items/`; `tools/art/item_icons.json`; both `License.txt` files; `tools/art/test_items.py`'s icon count.
- **Tests:** `test_el_milordo.gd` (data, the loot row, the verb), `test_el_milordo_solo.gd` (1 player, offline, through the shell); `test_gear_items.gd` moves the sugar from batch 11's list to the shipped list.
- **Docs:** `docs/LORE.md`'s table, `docs/ITEMS.md`, `docs/CONTENT_MANIFEST.md`, `docs/ISLANDS.md`, `TASKS.md`.
- **Run bot:** no new rule. It may pick the sugar up by the hull; it never stirs it.
